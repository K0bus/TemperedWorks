local ADDON_NAME, CW = ...
local L = CW.L

-- Meter: damage / healing / damage-taken meters read from the game's C_DamageMeter. Up to 3 windows (each its own
-- type, click the header to cycle), plus a compact personal view (DPS, HPS, DTPS) that "auto" picks when
-- you are outside a dungeon or raid.
local Theme = CW.Theme
local format, floor, max = string.format, math.floor, math.max
local band = bit and bit.band or function() return 0 end

local P = CW.Modules.Register("Meter", {
    category = "combat",
    title = L["Meters"],
    desc = L["Damage, healing and damage taken meters, plus a compact personal view for solo play."],
    icon = "role_melee",
    defaults = { view = "auto", count = 1, type1 = "damage", type2 = "healing", type3 = "taken", rows = 5,
        autoReset = true, showBackground = true, opacity = 85 },
    options = {
        { key = "view", basic = true, group = L["Display"], type = "choice", label = L["View"],
          hint = L["Auto shows only your own numbers outside dungeons and raids, and the ranked meters inside."],
          choices = { { "auto", L["Auto (personal outside dungeons)"] }, { "bars", L["Always the ranked meters"] }, { "solo", L["Always the personal view"] } } },
        { key = "count", basic = true, group = L["Display"], type = "number", min = 1, max = 3, label = L["Number of meters"], hint = L["How many meter windows to show side by side in the ranked view."] },
        { key = "type1", group = L["Display"], type = "choice", label = L["Meter 1"], choices = {} },
        { key = "type2", group = L["Display"], type = "choice", label = L["Meter 2"], choices = {} },
        { key = "type3", group = L["Display"], type = "choice", label = L["Meter 3"], choices = {} },
        { key = "rows", basic = true, group = L["Display"], type = "number", min = 3, max = 15, label = L["Rows per meter"], hint = L["How many players are listed."] },
        { key = "autoReset", group = L["Tracking"], type = "check", label = L["Reset at each new fight"], hint = L["Turn off to accumulate the numbers until you reset them (right-click a meter)."] },
        { key = "showBackground", basic = true, group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the bars."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the meter backgrounds (not the bars)."] },
    },
})

-- key, label, per-second suffix
local TYPES = {
    { "damage", L["Damage done"], L["DPS"] },
    { "healing", L["Healing done"], L["HPS"] },
    { "taken", L["Damage taken"], L["DTPS"] },
}
P.TYPES = TYPES
for _, o in ipairs(P.def.options) do
    if o.key:match("^type%d$") then
        o.choices = {}
        for _, t in ipairs(TYPES) do o.choices[#o.choices + 1] = { t[1], t[2] } end
    end
end

-- Meter amounts are "secret values" in combat: addon code may not compare or compute with them, only hand them to
-- display APIs (SetText, StatusBar:SetValue, AbbreviateNumbers). Never do arithmetic on Sorted()/Mine() results.
local function secret(v)
    if issecretvalue then return issecretvalue(v) end
    return type(v) == "number" and not pcall(function() return v >= 0 end) -- no such global: a number we cannot compare is secret
end

-- Whole numbers only, no K/M suffix (those carry decimals): 12345 -> "12 345" (locale separators via BreakUpLargeNumbers).
local function fmt(n)
    local function show(v)
        if BreakUpLargeNumbers then return BreakUpLargeNumbers(v) end
        return tostring(v)
    end
    if secret(n) then
        local ok, t = pcall(show, n)
        if ok then return t end
        ok, t = pcall(format, "%d", n)
        return ok and t or ""
    end
    return show(floor((n or 0) + 0.5))
end

----------------------------------------------------------------------
-- Pure logic (no game calls: tested offline)
----------------------------------------------------------------------
-- Blizzard's own damage meter (C_DamageMeter) does the counting; we only read and display it.
local DM = { damage = "DamageDone", healing = "HealingDone", taken = "DamageTaken" }

function P:Reset()
    self.fought, self.since = 0, nil
    if C_DamageMeter and C_DamageMeter.ResetAllCombatSessions then pcall(C_DamageMeter.ResetAllCombatSessions) end
end

local function now() return GetTime and GetTime() or 0 end

--- Seconds of combat counted so far (at least 1, so rates never divide by zero).
function P:Duration()
    return max(1, (self.fought or 0) + (self.since and (now() - self.since) or 0))
end

function P:StartFight()
    if self.db.autoReset and not self.since then self.fought = 0 end
    self.since = self.since or now()
end

function P:EndFight()
    if self.since then self.fought = (self.fought or 0) + (now() - self.since); self.since = nil end
end

--- Entries of one type as Blizzard sorted them (best first): { name, class, total, ps, me }, plus the session's max amount.
function P:Sorted(kind)
    local out, top = {}, 0
    local dm, E = C_DamageMeter, Enum
    if not (dm and dm.GetCombatSessionFromType and E and E.DamageMeterType and E.DamageMeterSessionType) then return out, top end
    local st = E.DamageMeterSessionType[self.db.autoReset and "Current" or "Overall"]
    local ok, session = pcall(dm.GetCombatSessionFromType, st, E.DamageMeterType[DM[kind]])
    if not (ok and type(session) == "table") then return out, top end
    for _, s in ipairs(session.combatSources or {}) do
        out[#out + 1] = { name = s.name, class = s.classFilename, total = s.totalAmount or 0, ps = s.amountPerSecond, me = s.isLocalPlayer }
    end
    self.sessionDuration = session.durationSeconds or session.sessionDuration
    return out, session.maxAmount or (out[1] and out[1].total) or 0
end

--- Total and per-second of one type for the player.
function P:Mine(kind)
    for _, e in ipairs((self:Sorted(kind))) do
        if e.me then return e.total, e.ps end
    end
    return 0, 0
end

--- "bars" or "solo" for the current place.
function P:ResolveView(inInstance)
    local v = self.db.view
    if v == "auto" then return inInstance and "bars" or "solo" end
    return v
end

----------------------------------------------------------------------
-- UI
----------------------------------------------------------------------
local ROW_H = 16

local function color(class)
    local c = class and not secret(class) and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return Theme.Color("gold")
end

local function typeInfo(key)
    for _, t in ipairs(TYPES) do if t[1] == key then return t end end
    return TYPES[1]
end

local function applyLook(w)
    CW.HUD.SetBackground(w, P.db.showBackground ~= false)
    CW.HUD.SetOpacity(w, (P.db.opacity or 85) / 100)
end

function P:BuildWindow(i)
    self.wins = self.wins or {}
    if self.wins[i] then return self.wins[i] end
    local f = CW.HUD.Create("meter" .. i, { w = 250, h = 40, point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -40 - (i - 1) * 260, y = 200, label = format(L["Meter %d"], i) })
    f.title = Theme.CreateFontString(f, 12, "goldBright")
    f.title:SetPoint("TOPLEFT", 10, -8)
    f.sum = Theme.CreateFontString(f, 11, "text")
    f.sum:SetPoint("TOPRIGHT", -10, -9)
    f.sum:SetJustifyH("RIGHT")
    f.rows = {}
    f:EnableMouse(true)
    f:SetScript("OnMouseUp", function(_, button)
        if CW.HUD.editing then return end
        if button == "RightButton" then
            P:Reset(); P:Update()
        else -- cycle this window's type
            local key = "type" .. i
            for n, t in ipairs(TYPES) do
                if t[1] == P.db[key] then P.db[key] = TYPES[n % #TYPES + 1][1]; break end
            end
            P:Update()
        end
    end)
    f:SetScript("OnEnter", function(self_)
        GameTooltip:SetOwner(self_, "ANCHOR_LEFT")
        GameTooltip:AddLine(L["Click: change the meter type"], 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L["Right-click: reset"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self.wins[i] = f
    return f
end

local function getRow(f, n)
    local r = f.rows[n]
    if r then return r end
    r = Theme.CreateProgressBar(f, ROW_H, "gold")
    r:SetPoint("TOPLEFT", 8, -28 - (n - 1) * (ROW_H + 2))
    r:SetPoint("TOPRIGHT", -8, -28 - (n - 1) * (ROW_H + 2))
    r.fill:Hide() -- the themed frame only draws the track; the coloured bar is a StatusBar, which accepts secret values
    local sb = CreateFrame("StatusBar", nil, r)
    sb:SetPoint("TOPLEFT", 2, -2)
    sb:SetPoint("BOTTOMRIGHT", -2, 2)
    sb:SetStatusBarTexture(Theme.CanSlice() and Theme.Art.barFill or Theme.WHITE)
    sb:SetMinMaxValues(0, 1)
    r.sb = sb
    local over = CreateFrame("Frame", nil, sb)
    over:SetAllPoints()
    over:SetFrameLevel(sb:GetFrameLevel() + 2)
    local function fs(point, x)
        local t = Theme.CreateFontString(over, 10, "text")
        t:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
        t:SetPoint(point, x, 0)
        return t
    end
    r.rank = fs("LEFT", 4)
    r.name = fs("LEFT", 18)
    r.val = fs("RIGHT", -4)
    r.val:SetJustifyH("RIGHT")
    r.ps = Theme.CreateFontString(over, 10, "sand")
    r.ps:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    r.ps:SetPoint("RIGHT", r.val, "LEFT", -6, 0)
    r.ps:SetJustifyH("RIGHT")
    f.rows[n] = r
    return r
end

function P:UpdateWindow(i)
    local f = self.wins[i]
    local t = typeInfo(self.db["type" .. i])
    local list, top = self:Sorted(t[1])
    local dur = self:Duration()
    local nrows = self.db.rows or 5
    f.title:SetText(t[2])
    f.sum:SetText(L["Combat"] .. " " .. floor(dur) .. "s")
    for n = 1, nrows do
        local e, r = list[n], getRow(f, n)
        if e then
            r:Show()
            r.sb:SetMinMaxValues(0, top or 1)
            r.sb:SetValue(e.total)
            r.sb:SetStatusBarColor(color(e.class))
            r.rank:SetText(n)
            r.name:SetText(e.name and (secret(e.name) and e.name or e.name:gsub("%-.*", "")) or "?")
            r.val:SetText(fmt(e.total))
            r.ps:SetText(fmt(e.ps))
        else
            r:Hide()
        end
    end
    for n = nrows + 1, #f.rows do f.rows[n]:Hide() end
    f:SetHeight(32 + nrows * (ROW_H + 2))
end

function P:BuildSolo()
    if self.solo then return self.solo end
    local f = CW.HUD.Create("metersolo", { w = 200, h = 82, point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -40, y = 200, label = L["Personal meter"] })
    f.lines, f.totals = {}, {}
    for n, t in ipairs(TYPES) do
        local a = Theme.CreateFontString(f, 12, n == 1 and "goldBright" or "text")
        a:SetPoint("TOPLEFT", 10, -8 - (n - 1) * 20)
        a:SetText(t[3])
        local b = Theme.CreateFontString(f, 12, n == 1 and "goldBright" or "text")
        b:SetPoint("TOPRIGHT", -10, -8 - (n - 1) * 20)
        b:SetJustifyH("RIGHT")
        f.lines[n] = b
        local c = Theme.CreateFontString(f, 10, "sand")
        c:SetPoint("RIGHT", b, "LEFT", -8, 0)
        f.totals[n] = c
    end
    f.foot = Theme.CreateFontString(f, 10, "text")
    f.foot:SetPoint("BOTTOMLEFT", 10, 8)
    f:EnableMouse(true)
    f:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" and not CW.HUD.editing then P:Reset(); P:Update() end
    end)
    self.solo = f
    return f
end

function P:UpdateSolo()
    local f, dur = self.solo, self:Duration()
    for n, t in ipairs(TYPES) do
        local total, ps = self:Mine(t[1])
        f.lines[n]:SetText(fmt(ps))
        f.totals[n]:SetText(fmt(total))
    end
    f.foot:SetText(format(L["Fight: %ds"], floor(dur)))
end

function P:InInstance()
    return IsInInstance and (IsInInstance()) and true or false
end

function P:Update()
    if not self.enabled then return end
    local view = self:ResolveView(self:InInstance())
    local solo = view == "solo"
    if solo then self:BuildSolo() end
    if self.solo then self.solo:SetShown(solo) end
    for i = 1, 3 do
        local show = not solo and i <= (self.db.count or 1)
        if show then self:BuildWindow(i) end
        if self.wins and self.wins[i] then self.wins[i]:SetShown(show) end
        if show then self:UpdateWindow(i); applyLook(self.wins[i]) end
    end
    if solo then self:UpdateSolo(); applyLook(self.solo) end
end
P.OnOption = P.Update

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
function P:OnEnable()
    self.fought = self.fought or 0
    self:Update()
end

function P:OnDisable()
    for _, w in pairs(self.wins or {}) do w:Hide() end
    if self.solo then self.solo:Hide() end
end

P:On("DAMAGE_METER_COMBAT_SESSION_UPDATED", function(self) self.dirty = true end)
P:On("DAMAGE_METER_CURRENT_SESSION_UPDATED", function(self) self.dirty = true end)
P:On("DAMAGE_METER_RESET", function(self) self:Update() end)
P:On("PLAYER_REGEN_DISABLED", function(self) self:StartFight() end)
P:On("PLAYER_REGEN_ENABLED", function(self) self:EndFight(); self:Update() end)
P:On("PLAYER_ENTERING_WORLD", function(self) self:Update() end)
P:Every(0.5, function(self) if self.since or self.dirty then self.dirty = false; self:Update() end end)

CW.Modules.RegisterCommand(P, "meter", function(self, arg, _, say)
    if arg == "reset" then self:Reset(); self:Update(); say(L["Meters reset."]) return end
    local d, v = self:Duration(), {}
    for i, t in ipairs(TYPES) do v[i] = fmt(select(2, self:Mine(t[1]))) end
    say(format(L["DPS %s, HPS %s, DTPS %s over %ds."], v[1], v[2], v[3], floor(d)))
end)
