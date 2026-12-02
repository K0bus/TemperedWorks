local ADDON_NAME, CW = ...
local L = CW.L

-- SoloPacing: XP/hour over a rolling window, estimated time to the next level, a warning when a zone's yield
-- drops, and a session summary (tooltip, /tw session, and a toast at the next login).
local Theme = CW.Theme
local format, floor, max, min = string.format, math.floor, math.max, math.min

local P = CW.Modules.Register("Pacing", {
    category = "world",
    title = L["XP pacing"],
    desc = L["Time to the next level from your real XP rate, zone yield warnings and a session summary."],
    icon = "arrow",
    defaults = { showWidget = true, showBar = false, barNumbers = false, barRested = false, barQuestXP = true, barQuestZone = true, barWidth = 560, hideVanilla = false, showBackground = true, opacity = 85, window = 10, warnDrop = true },
    options = {
        { key = "showWidget", basic = true, group = L["Widget"], type = "check", label = L["Show the pacing widget"], hint = L["XP per hour and time to the next level, on screen."] },
        { key = "showBar", basic = true, group = L["XP bar"], type = "check", label = L["Show the XP bar"], hint = L["A wide experience bar with level, XP, rested XP, rate and time to level."] },
        { key = "barNumbers", basic = true, group = L["XP bar"], type = "check", label = L["XP numbers on the bar"], hint = L["Show current and needed XP on the bar; otherwise they appear on hover only."] },
        { key = "barRested", group = L["XP bar"], type = "check", label = L["Rested XP on the bar"], hint = L["Show rested XP and resting state on the bar; otherwise they appear on hover only."] },
        { key = "barQuestXP", group = L["XP bar"], type = "check", label = L["XP of completed quests"], hint = L["On the bar: the experience waiting in the quests you completed and can turn in."] },
        { key = "barQuestZone", group = L["XP bar"], type = "check", label = L["XP of completed quests in this zone"], hint = L["On the bar: the same, only for the quests of the zone you are in."] },
        { key = "barWidth", group = L["XP bar"], type = "number", min = 360, max = 900, step = 20, label = L["XP bar width"], hint = L["Width of the XP bar in pixels. Make it wider if the texts overlap."] },
        { key = "hideVanilla", group = L["XP bar"], type = "check", label = L["Hide the game's XP bar"], hint = L["Makes the game's own experience and reputation bars transparent (they keep working); pairs well with the wide XP bar above."] },
        { key = "showBackground", basic = true, group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text and the bar, without panel or border."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget backgrounds (not the text or the bar)."] },
        { key = "window", group = L["Tracking"], type = "number", min = 2, max = 60, label = L["Averaging window (minutes)"], hint = L["XP gained over this period gives the current rate."] },
        { key = "warnDrop", group = L["Tracking"], type = "check", label = L["Warn when a zone's yield drops"], hint = L["Notification when you gain much less XP here than your average in this zone."] },
    },
})

local MIN_SPAN = 60          -- seconds: never extrapolate from less than a minute of play
local DROP_RATIO = 0.5       -- warn below 50 % of the zone average
local DROP_MIN_ZONE_TIME = 600
local DROP_RECENT = 300
local DROP_COOLDOWN = 900

----------------------------------------------------------------------
-- Formatting
----------------------------------------------------------------------
local function fmtNum(n)
    n = floor((n or 0) + 0.5)
    local s = tostring(n)
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (out:gsub("^ ", ""))
end
P.fmtNum = fmtNum

--- 4088 -> "4.1K", 12345 -> "12.3K", 120000 -> "120K", 1234567 -> "1.2M" (decimal comma on French clients).
local DEC = (GetLocale and GetLocale() == "frFR") and "," or "."
local function fmtCompact(n)
    n = n or 0
    local function one(v, suffix)
        local t = v >= 100 and format("%d", floor(v + 0.5)) or format("%.1f", v)
        t = t:gsub("%.0$", ""):gsub("%.", DEC)
        return t .. suffix
    end
    if n >= 1e6 then return one(n / 1e6, "M") end
    if n >= 1e3 then return one(n / 1e3, "K") end
    return tostring(floor(n + 0.5))
end
P.fmtCompact = fmtCompact

local function fmtDuration(sec)
    if not sec or sec ~= sec or sec == math.huge then return "--" end
    if sec < 60 then return "<1 min" end
    local m = floor(sec / 60 + 0.5)
    if m < 60 then return format("%d min", m) end
    return format("%dh%02d", floor(m / 60), m % 60)
end
P.fmtDuration = fmtDuration

----------------------------------------------------------------------
-- Pure logic (no game calls: tested offline)
----------------------------------------------------------------------
--- Start a fresh session. `xp, xpMax, level` are the current values.
function P:Reset(now, xp, xpMax, level, money)
    self.start = nil        -- the session clock starts with the first XP gain (see AddXP)
    self.samples = {}       -- { t, gain, zone }
    self.zones = {}         -- zone -> { xp, time }
    self.totalXP, self.levels = 0, 0
    self.lastXP, self.lastMax, self.lastLevel = xp, xpMax, level
    self.zone, self.zoneSince = self.zone, nil
    self.startMoney = money or 0
    self.lastWarn = nil
end

local function zoneStat(self, zone)
    local z = self.zones[zone]
    if not z then z = { xp = 0, time = 0 }; self.zones[zone] = z end
    return z
end

--- Credit the time spent in the current zone, then switch to `zone`.
function P:SetZone(zone, now)
    if self.start and self.zone and self.zoneSince then
        zoneStat(self, self.zone).time = zoneStat(self, self.zone).time + (now - self.zoneSince)
    end
    self.zone = zone
    self.zoneSince = self.start and now or nil
end

--- New XP reading: records the gain (handles level-ups) and returns it.
function P:AddXP(xp, xpMax, level, now)
    local gain = xp - self.lastXP
    local leveled = xp < self.lastXP or level > self.lastLevel
    if leveled then
        gain = (self.lastMax - self.lastXP) + xp
        self.levels = self.levels + max(1, level - self.lastLevel)
    end
    self.lastXP, self.lastMax, self.lastLevel = xp, xpMax, level
    if gain > 0 then
        if not self.start then self.start, self.zoneSince = now, now end -- first gain: the session begins
        self.samples[#self.samples + 1] = { t = now, gain = gain, zone = self.zone }
        self.totalXP = self.totalXP + gain
        if self.zone then zoneStat(self, self.zone).xp = zoneStat(self, self.zone).xp + gain end
    end
    return gain
end

local function prune(self, now)
    local cut = now - (self.db and self.db.window or 10) * 60
    local s = self.samples
    local n = 0
    while n < #s and s[n + 1].t < cut do n = n + 1 end
    if n > 0 then
        for i = 1, #s - n do s[i] = s[i + n] end
        for i = #s - n + 1, #s do s[i] = nil end
    end
end

--- XP per hour over the rolling window (0 when nothing was gained yet).
function P:Rate(now)
    if not self.start then return 0 end
    prune(self, now)
    local sum = 0
    for _, s in ipairs(self.samples) do sum = sum + s.gain end
    local span = max(MIN_SPAN, min((self.db and self.db.window or 10) * 60, now - self.start))
    return sum / span * 3600
end

--- Seconds until the next level at `rate` XP/h (nil when unknown).
function P:TimeToLevel(rate)
    if not rate or rate <= 0 then return nil end
    return (self.lastMax - self.lastXP) / rate * 3600
end

--- XP/h per zone over the whole session (zones with at least a minute spent).
function P:ZoneRates(now)
    local out = {}
    for zone, z in pairs(self.zones) do
        local t = z.time + ((zone == self.zone and self.zoneSince and self.start) and (now - self.zoneSince) or 0)
        if t >= MIN_SPAN and z.xp > 0 then out[#out + 1] = { zone = zone, xp = z.xp, rate = z.xp / t * 3600, time = t } end
    end
    table.sort(out, function(a, b) return a.rate > b.rate end)
    return out
end

--- Should we warn that the current zone's yield dropped? Returns the recent rate and the zone average, or nil.
function P:CheckDrop(now)
    if not (self.db and self.db.warnDrop) or not self.zone or not self.start then return nil end
    if self.lastWarn and now - self.lastWarn < DROP_COOLDOWN then return nil end
    local z = self.zones[self.zone]
    if not z or z.xp <= 0 then return nil end
    local t = z.time + (now - (self.zoneSince or now))
    if t < DROP_MIN_ZONE_TIME then return nil end
    local recent = 0
    for _, s in ipairs(self.samples) do
        if s.zone == self.zone and s.t >= now - DROP_RECENT then recent = recent + s.gain end
    end
    if recent <= 0 then return nil end -- not playing right now (town, AFK): no false alarm
    local avg = z.xp / t * 3600
    local now5 = recent / DROP_RECENT * 3600
    if now5 < avg * DROP_RATIO then return now5, avg end
end

--- Plain table summarising the session.
function P:Summary(now, money)
    local dur = self.start and (now - self.start) or 0
    return { duration = dur, xp = self.totalXP, levels = self.levels,
        rate = dur >= MIN_SPAN and self.totalXP / dur * 3600 or 0, gold = (money or self.startMoney) - self.startMoney }
end

----------------------------------------------------------------------
-- XP waiting in completed quests
----------------------------------------------------------------------
--- Reward XP of a quest of the log. Some clients answer 0 until the quest is the selected entry: then select it, read, put the
--- previous selection back (the same fallback the quest-reward addons use).
local function questRewardXP(questID, index)
    local ok, v = pcall(function() return GetQuestLogRewardXP and GetQuestLogRewardXP(questID) end)
    if ok and type(v) == "number" and v > 0 then return v end
    if not GetQuestLogRewardXP then return 0 end
    local oldNew = C_QuestLog and C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest()
    local oldLegacy = GetQuestLogSelection and GetQuestLogSelection()
    if C_QuestLog and C_QuestLog.SetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, questID)
    elseif SelectQuestLogEntry and index then pcall(SelectQuestLogEntry, index) end
    local ok2, v2 = pcall(GetQuestLogRewardXP)
    if oldNew and oldNew ~= 0 and C_QuestLog and C_QuestLog.SetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, oldNew)
    elseif oldLegacy and oldLegacy > 0 and SelectQuestLogEntry then pcall(SelectQuestLogEntry, oldLegacy) end
    return (ok2 and type(v2) == "number") and v2 or 0
end

local function questDone(info)
    if info.isComplete then return true end
    return (C_QuestLog.IsComplete and info.questID and C_QuestLog.IsComplete(info.questID)) and true or false
end

--- XP of the quests you completed and can turn in: { xp, count } for the whole log and { zoneXp, zoneCount, zone } for the zone
--- you are in (the quest log groups quests under their zone's header).
function P:QuestXP()
    -- the scan walks the whole quest log (a table per entry from GetInfo): at most every 10 s per zone, not on every 2 s tick
    local t = GetTime and GetTime() or 0
    local c = self.qCache
    if c and c.zone == (self.zone or "") and t - (self.qCacheT or 0) < 10 then return c end
    local out = { xp = 0, count = 0, zoneXp = 0, zoneCount = 0, zone = self.zone or "" }
    self.qCache, self.qCacheT = out, t
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return out end
    local here = {}
    for _, n in ipairs({ (GetRealZoneText and GetRealZoneText()) or "", (GetZoneText and GetZoneText()) or "", self.zone or "" }) do
        if n ~= "" then here[n] = true end
    end
    local header
    for i = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(i)
        if info and info.isHeader then
            header = info.title
        elseif info and info.questID and questDone(info) then
            local xp = questRewardXP(info.questID, i)
            out.xp, out.count = out.xp + xp, out.count + 1
            if header and here[header] then out.zoneXp, out.zoneCount = out.zoneXp + xp, out.zoneCount + 1 end
        end
    end
    return out
end

----------------------------------------------------------------------
-- Game glue
----------------------------------------------------------------------
local function now() return GetTime() end
local function zoneName() return (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or "" end
local function maxLevel() return GetMaxPlayerLevel and GetMaxPlayerLevel() or 60 end
local function money() return GetMoney and GetMoney() or 0 end

function P:OnEnable()
    local t = now()
    self.zone = zoneName()
    self:Reset(t, UnitXP("player") or 0, UnitXPMax("player") or 1, UnitLevel("player") or 1, money())
    self:BuildWidget()
    self:ApplyOptions()
    self:Update()
end

-- The game's own XP / reputation bars: alpha 0 (never Hide(), their code keeps running), original alpha restored.
local VANILLA_XP = { "MainMenuExpBar", "ReputationWatchBar", "StatusTrackingBarManager", "MainMenuBarMaxLevelBar" }
local vanillaAlpha = {}
function P:ApplyVanilla()
    local on = self.enabled and self.db.hideVanilla
    for _, name in ipairs(VANILLA_XP) do
        local f = _G[name]
        if f and f.SetAlpha then
            if on then
                if vanillaAlpha[name] == nil then vanillaAlpha[name] = f:GetAlpha() or 1 end
                if f:GetAlpha() ~= 0 then f:SetAlpha(0) end
            elseif vanillaAlpha[name] ~= nil then
                f:SetAlpha(vanillaAlpha[name]); vanillaAlpha[name] = nil
            end
        end
    end
end
P:Every(2, function(self) self:ApplyVanilla() end) -- the game may show them again (level up, reputation watch)

function P:OnDisable()
    self:ApplyVanilla()
    if self.frame then self.frame:Hide() end
    if self.barFrame then self.barFrame:Hide() end
end

P:On("PLAYER_XP_UPDATE", function(self)
    local before = self.levels
    self:AddXP(UnitXP("player") or 0, UnitXPMax("player") or 1, UnitLevel("player") or 1, now())
    if self.levels ~= before then self:ApplyOptions() end -- hides the widget at the level cap
    self:Update()
end)

P:On("UPDATE_EXHAUSTION", function(self) self:Update() end)
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }) do
    P:On(ev, function(self) self:Update() end)
end
P:On("PLAYER_UPDATE_RESTING", function(self) self:Update() end)

local function onZone(self)
    local z = zoneName()
    if z ~= "" and z ~= self.zone then self:SetZone(z, now()) end
end
P:On("ZONE_CHANGED_NEW_AREA", onZone)
P:On("PLAYER_ENTERING_WORLD", function(self, _, isLogin)
    onZone(self)
    if isLogin and self.cdb.last and self.cdb.last.duration >= 300 and C_Timer then
        local last = self.cdb.last
        C_Timer.After(4, function()
            if not self.enabled then return end
            CW.Toast.Show({ key = "pacing-last", title = L["Last session"], duration = 10,
                text = format(L["%s played, %s XP (%s XP/h)."], fmtDuration(last.duration), fmtNum(last.xp), fmtNum(last.rate)) })
        end)
    end
end)

-- remembered for the next login (SavedVariables are written after this event)
P:On("PLAYER_LOGOUT", function(self)
    local s = self:Summary(now(), money())
    self.cdb.last = { duration = s.duration, xp = s.xp, rate = s.rate, gold = s.gold, levels = s.levels }
end)

P:Every(2, function(self)
    self:Update()
    local recent, avg = self:CheckDrop(now())
    if recent then
        self.lastWarn = now()
        CW.Toast.Show({ key = "pacing-drop", title = L["Yield dropping"], duration = 9,
            text = format(L["%s: %s XP/h now, %d%% of your average here."], self.zone, fmtNum(recent), floor(recent / avg * 100 + 0.5)) })
    end
end)

----------------------------------------------------------------------
-- Widget
----------------------------------------------------------------------
local function restedInfo()
    local rested = GetXPExhaustion and GetXPExhaustion() or 0
    return rested or 0, (IsResting and IsResting()) and true or false
end

--- Tooltip and right-click (restart the session) shared by both displays.
local function attach(f)
    f:EnableMouse(true)
    f:SetScript("OnEnter", function(self_) P:ShowTooltip(self_) end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" and not CW.HUD.editing then
            P:Reset(now(), UnitXP("player") or 0, UnitXPMax("player") or 1, UnitLevel("player") or 1, money())
            P:Update()
        end
    end)
end

--- Compact widget: rate, ETA, rested line and a small bar.
function P:BuildWidget()
    if self.frame then return end
    local f = CW.HUD.Create("pacing", { w = 220, h = 64, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -30, y = -220, label = L["XP pacing"] })
    f.rate = Theme.CreateFontString(f, 13, "goldBright")
    f.rate:SetPoint("TOPLEFT", 12, -9)
    f.eta = Theme.CreateFontString(f, 11, "text")
    f.eta:SetPoint("TOPRIGHT", -12, -11)
    f.eta:SetJustifyH("RIGHT")
    f.rest = Theme.CreateFontString(f, 10, "restedText")
    f.rest:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    f.rest:SetPoint("TOPLEFT", 12, -29)
    f.zzz = Theme.CreateIcon(f, "zzz", 12, "restedText")
    f.zzz:SetPoint("RIGHT", f.bar, "TOPRIGHT", 0, 8)
    f.zzz:Hide()
    f.bar = Theme.CreateProgressBar(f, 8, "gold")
    f.bar:SetPoint("BOTTOMLEFT", 12, 10)
    f.bar:SetPoint("BOTTOMRIGHT", -12, 10)
    attach(f)
    self.frame = f
end

--- Wide XP bar: level, XP, percentage, rested XP, rate and time to level.
function P:BuildBar()
    if self.barFrame then return end
    local f = CW.HUD.Create("pacingbar", { w = 460, h = 40, point = "BOTTOM", x = 0, y = 150, label = L["XP bar"] })
    f.left = Theme.CreateFontString(f, 12, "sand")
    f.left:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    f.left:SetPoint("TOPLEFT", 12, -7)
    f.mid = Theme.CreateFontString(f, 11, "restedText")
    f.mid:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    f.mid:SetPoint("TOP", f, "TOP", 0, -8)
    f.mid:SetJustifyH("CENTER")
    f.zzz = Theme.CreateIcon(f, "zzz", 14, "restedText")
    f.zzz:SetPoint("RIGHT", f.mid, "LEFT", -4, 0)
    f.zzz:Hide()
    f.right = Theme.CreateFontString(f, 11, "text")
    f.right:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    f.right:SetPoint("TOPRIGHT", -12, -8)
    f.right:SetJustifyH("RIGHT")
    -- shown under the bar while hovering it: the XP waiting in completed quests
    f.qline = Theme.CreateFontString(f, 11, "done")
    f.qline:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    f.qline:SetPoint("TOP", f, "BOTTOM", 0, -4)
    f.qline:SetJustifyH("CENTER")
    f.qline:Hide()
    f.bar = Theme.CreateProgressBar(f, 9, "gold")
    f.bar:SetPoint("BOTTOMLEFT", 12, 8)
    f.bar:SetPoint("BOTTOMRIGHT", -12, 8)
    attach(f)
    -- hovering reveals the numbers and the rested XP on the bar itself (the size never changes)
    f:HookScript("OnEnter", function(self_) self_.hover = true; P:Update() end)
    f:HookScript("OnLeave", function(self_) self_.hover = false; P:Update() end)
    self.barFrame = f
end

function P:ApplyBarWidth()
    local bf = self.barFrame
    if not bf then return end
    bf:SetWidth(self.db.barWidth or 560)
end

function P:ApplyOptions()
    local capped = (UnitLevel and UnitLevel("player") or 1) >= maxLevel()
    if self.enabled and self.db.showBar then self:BuildBar() end
    if self.frame then self.frame:SetShown(self.enabled and self.db.showWidget and not capped) end
    if self.barFrame then
        self.barFrame:SetShown(self.enabled and self.db.showBar and not capped)
        self:ApplyBarWidth()
    end
    for _, w in ipairs({ self.frame, self.barFrame }) do
        CW.HUD.SetBackground(w, self.db.showBackground ~= false)
        CW.HUD.SetOpacity(w, (self.db.opacity or 85) / 100)
    end
    self:ApplyVanilla()
    self:Update()
end
P.OnOption = P.ApplyOptions

local function restedText(rested, resting, xpMax)
    local text = ""
    if rested > 0 then text = format(L["Rested %s (%d%%)"], fmtCompact(rested), floor(rested / max(1, xpMax) * 100 + 0.5)) end
    if resting then text = (text ~= "" and (text .. "  ") or "") .. L["Resting"] end
    return text
end

function P:Update()
    local f, bf = self.frame, self.barFrame
    local fShown, bShown = f and f:IsShown(), bf and bf:IsShown()
    if not (fShown or bShown) then return end
    local t = now()
    local rate = self:Rate(t)
    local ttl = self:TimeToLevel(rate)
    local rested, resting = restedInfo()
    local xp, mx, lv = self.lastXP or 0, self.lastMax or 1, self.lastLevel or 1
    if fShown then
        f.rate:SetText(format(L["%s XP/h"], fmtCompact(rate)))
        f.eta:SetText(format(L["Lv %d in %s"], lv + 1, fmtDuration(ttl)))
        f.rest:SetText(restedText(rested, resting, mx))
        f.bar:SetProgress(xp, mx, rested)
        f.bar:SetGlow(resting)
        f.zzz:SetShown(resting)
    end
    if bShown then
        local left = format(L["Lv %d"], lv)
        local reveal = bf.hover -- hovering shows everything, whatever the options say
        if self.db.barNumbers or reveal then left = left .. "   " .. fmtNum(xp) .. " / " .. fmtNum(mx) .. "  (" .. floor(xp / max(1, mx) * 100) .. "%)" end
        bf.left:SetText(left)
        -- the resting state is always visible; the rested XP amount follows the option (or hover)
        bf.mid:SetText((self.db.barRested or reveal) and restedText(rested, resting, mx) or (resting and L["Resting"] or ""))
        bf.right:SetText(format(L["%s XP/h"], fmtCompact(rate)) .. "   " .. fmtDuration(ttl))
        bf.bar:SetProgress(xp, mx, rested)
        bf.bar:SetGlow(resting)
        bf.zzz:SetShown(resting)
        local showAll, showZone = self.db.barQuestXP, self.db.barQuestZone
        if showAll or showZone then
            local q = self:QuestXP()
            self.quest = q
            bf.bar:SetQuest(showAll and q.xp or 0, showZone and q.zoneXp or 0)
            local parts = {}
            if showAll then parts[#parts + 1] = format(L["Completed quests: %s XP (%d) +%d%%"], fmtNum(q.xp), q.count, floor(q.xp / max(1, mx) * 100 + 0.5)) end
            if showZone then parts[#parts + 1] = format(L["%s: %s XP (%d)"], q.zone ~= "" and q.zone or L["This zone"], fmtNum(q.zoneXp), q.zoneCount) end
            bf.qline:SetText(table.concat(parts, "     "))
            bf.qline:SetShown(reveal and true or false)
        else
            bf.bar:SetQuest(0, 0)
            bf.qline:Hide()
        end
    end
end

function P:ShowTooltip(owner)
    local t = now()
    local s = self:Summary(t, money())
    GameTooltip:SetOwner(owner, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetText(L["XP pacing"])
    local xp, mx = self.lastXP or 0, self.lastMax or 1
    GameTooltip:AddDoubleLine(format(L["Lv %d"], self.lastLevel or 1), format("%s / %s (%d%%)", fmtNum(xp), fmtNum(mx), floor(xp / max(1, mx) * 100)), 1, 0.82, 0, 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(L["Session"], self.start and fmtDuration(s.duration) or "--", 0.8, 0.8, 0.8, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["XP gained"], fmtNum(s.xp), 0.8, 0.8, 0.8, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["Session average"], format(L["%s XP/h"], fmtNum(s.rate)), 0.8, 0.8, 0.8, 1, 1, 1)
    if s.levels > 0 then GameTooltip:AddDoubleLine(L["Levels gained"], tostring(s.levels), 0.8, 0.8, 0.8, 1, 1, 1) end
    if GetCoinTextureString and s.gold ~= 0 then
        GameTooltip:AddDoubleLine(L["Gold"], (s.gold < 0 and "-" or "") .. GetCoinTextureString(math.abs(s.gold)), 0.8, 0.8, 0.8, 1, 1, 1)
    end
    if self.db.barQuestXP or self.db.barQuestZone then
        local q = self:QuestXP()
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine(L["Completed quests"], format("%s XP (%d)", fmtNum(q.xp), q.count), 0.8, 0.8, 0.8, 0.4, 0.9, 0.5)
        GameTooltip:AddDoubleLine(q.zone ~= "" and q.zone or L["This zone"], format("%s XP (%d)", fmtNum(q.zoneXp), q.zoneCount), 0.8, 0.8, 0.8, 1, 0.82, 0)
    end
    local rested, resting = restedInfo()
    if rested > 0 or resting then
        GameTooltip:AddLine(" ")
        if rested > 0 then
            GameTooltip:AddDoubleLine(L["Rested XP"], format("%s (%d%%)", fmtNum(rested), floor(rested / max(1, self.lastMax or 1) * 100 + 0.5)), 0.66, 0.82, 1, 1, 1, 1)
        end
        if resting then GameTooltip:AddLine(L["Resting"], 0.66, 0.82, 1) end
    end
    local zones = self:ZoneRates(t)
    if #zones > 0 then
        GameTooltip:AddLine(" ")
        for i = 1, min(3, #zones) do
            GameTooltip:AddDoubleLine(zones[i].zone, format(L["%s XP/h"], fmtNum(zones[i].rate)), 1, 0.82, 0, 1, 1, 1)
        end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L["Right-click: restart the session"], 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

--- /tw session: print the summary.
CW.Modules.RegisterCommand(P, "session", function(self, _, _, say)
    local s = self:Summary(now(), money())
    say(format(L["Session: %s, %s XP (%s XP/h), %d level(s) gained."], fmtDuration(s.duration), fmtNum(s.xp), fmtNum(s.rate), s.levels))
    for i, z in ipairs(self:ZoneRates(now())) do
        if i > 3 then break end
        say(format("  %s: %s XP/h", z.zone, fmtNum(z.rate)))
    end
end)
