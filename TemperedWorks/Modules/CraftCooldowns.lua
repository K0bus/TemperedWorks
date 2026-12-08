local ADDON_NAME, CW = ...
local L = CW.L

-- CraftCooldowns: a HUD widget listing the crafts with a long cooldown (transmutes, Mooncloth, Arcanite...) with the time
-- left, and an alert (toast, chat, sound) when one is ready again. The game only gives a recipe's cooldown while its
-- profession window is open: it is read then, and the ready time is saved per character so the widget and the alert work
-- anywhere, in or out of the window. Any recipe seen with a cooldown of at least `minHours` is tracked, not only the
-- known list, so Forever's own additions are caught the first time you open the profession.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, floor, abs = string.format, ipairs, pairs, pcall, math.floor, math.abs

local CC = CW.Modules.Register("CraftCooldowns", {
    category = "economy",
    title = L["Craft cooldowns"],
    desc = L["A widget with the time left on your long-cooldown crafts (transmutes, Mooncloth...) and an alert when one is ready."],
    icon = "star",
    defaults = { minHours = 1, toast = true, chat = true, sound = false, rowSize = 18,
                 fadeIdle = true, idleOpacity = 40, glow = true, glowColor = "gold", glowIntensity = 80, glowPulse = true, glowUnused = false, showHidden = false },
    charDefaults = { cds = {}, hidden = {} },
    options = {
        { key = "toast", basic = true, group = L["Alerts"], type = "check", label = L["Toast when ready"], hint = L["A notification when a craft can be made again."] },
        { key = "chat", basic = true, group = L["Alerts"], type = "check", label = L["Message in chat"], hint = L["The same alert as a chat line."] },
        { key = "sound", group = L["Alerts"], type = "check", label = L["Sound"], hint = L["A short sound with the alert."] },
        { key = "minHours", group = L["Tracking"], type = "number", min = 1, max = 48, step = 1, label = L["Shortest cooldown tracked (hours)"], hint = L["Crafts whose cooldown is shorter are ignored. The known long ones are always tracked."] },
        { key = "showHidden", basic = true, group = L["Tracking"], type = "check", label = L["Show hidden crafts"], hint = L["Right-click a craft in the widget to hide it (no row, no alert, no glow) on this character. With this on, hidden crafts are shown faded and a right-click brings them back."] },
        { key = "fadeIdle", basic = true, group = L["Widget look"], type = "check", label = L["Fade while only cooldowns remain"], hint = L["The widget is drawn fainter while nothing is ready; hovering it shows it fully."] },
        { key = "idleOpacity", group = L["Widget look"], type = "number", min = 10, max = 90, step = 5, label = L["Opacity while faded (%)"], hint = L["How visible the widget stays while every craft is still on cooldown."] },
        { key = "glow", basic = true, group = L["Widget look"], type = "check", label = L["Glow when a craft is ready"], hint = L["A luminous halo around the widget while at least one craft is ready; the fade stops too."] },
        { key = "glowColor", group = L["Widget look"], type = "choice", label = L["Glow colour"], hint = L["The colour of the halo."],
          choices = { { "gold", L["Gold"] }, { "green", L["Green"] }, { "blue", L["Blue"] }, { "white", L["White"] } } },
        { key = "glowIntensity", group = L["Widget look"], type = "number", min = 20, max = 100, step = 10, label = L["Glow intensity (%)"], hint = L["How bright the halo is."] },
        { key = "glowPulse", group = L["Widget look"], type = "check", label = L["Pulsing glow"], hint = L["The halo slowly fades in and out instead of staying steady."] },
        { key = "glowUnused", group = L["Widget look"], type = "check", label = L["Count crafts never made as ready"], hint = L["By default only a craft you have already made (and that came off cooldown) lights the widget up."] },
        { key = "rowSize", group = L["Display"], type = "number", min = 14, max = 30, step = 2, label = L["Row height"], hint = L["Height of one line of the widget, in pixels."] },
    },
})
CW.CraftCooldowns = CC

local box, rows = nil, {}
local WIDTH, PAD = 230, 6

local function glowSize()
    local g = box and box.cdGlow
    if g then g.tex:SetSize(box:GetWidth() * 1.5 + 30, box:GetHeight() * 1.5 + 40) end
end

local function now() return (GetServerTime and GetServerTime()) or time() end

--- "3d 4h", "5h 12m", "20m", "<1m"
function CC.Format(sec)
    sec = floor(sec or 0)
    if sec < 60 then return L["<1m"] end
    local d, h, m = floor(sec / 86400), floor(sec % 86400 / 3600), floor(sec % 3600 / 60)
    if d > 0 then return format("%dd %dh", d, h) end
    if h > 0 then return format("%dh %dm", h, m) end
    return format("%dm", m)
end

--- Remember a recipe's cooldown. `remaining` = seconds left (nil / 0 = ready). A reading within two minutes of what is
--- saved keeps the saved time (and its "already alerted" mark): the game's clock jitters between reads.
function CC.Record(cds, id, name, icon, remaining, at, static)
    local e = cds[id]
    if not e then e = {}; cds[id] = e end
    e.name, e.icon = name or e.name, icon or e.icon
    e.static = static or e.static -- a known long cooldown: never dropped by the "shortest tracked" setting
    e.dur = math.max(e.dur or 0, remaining or 0) -- the longest clock seen: right after a craft it is the whole cooldown
    if remaining and remaining > 0 then
        local ready = at + remaining
        if not e.ready or e.ready == 0 or abs(e.ready - ready) > 120 then e.ready, e.alerted = ready, nil end
    elseif not e.ready or e.ready > at then
        e.ready, e.alerted = 0, nil -- nothing left on the clock: ready (a cooldown reset, or never used)
    end
    return e
end

--- Forget the entries the "shortest cooldown tracked" setting excludes (not the known long ones): `minSec` seconds.
--- An entry saved before durations were kept is judged by the time it has left.
function CC.Prune(cds, minSec, at)
    local n = 0
    for id, e in pairs(cds) do
        local dur = e.dur or ((e.ready and e.ready > at) and (e.ready - at) or 0)
        if not e.static and dur < minSec then cds[id] = nil; n = n + 1 end
    end
    return n
end

--- Entries whose cooldown ended and that were not announced yet: { { id, entry } }, oldest first.
function CC.Due(cds, at, hidden)
    local out = {}
    for id, e in pairs(cds) do
        if not (hidden and hidden[id]) and e.ready and e.ready > 0 and at >= e.ready and e.alerted ~= e.ready then out[#out + 1] = { id = id, entry = e } end
    end
    table.sort(out, function(a, b) return a.entry.ready < b.entry.ready end)
    return out
end

--- Is anything ready to craft? A craft seen on cooldown before counts; one never made only with `unused`.
function CC.HasReady(cds, at, unused, hidden)
    for id, e in pairs(cds) do
        local ready = not (hidden and hidden[id]) and e.ready and e.ready <= at
        if ready and ((e.dur or 0) > 0 or unused) then return true end
    end
    return false
end

local GLOW_COLORS = { gold = { 0.95, 0.78, 0.25 }, green = { 0.35, 1, 0.45 }, blue = { 0.4, 0.7, 1 }, white = { 1, 1, 1 } }

local function sortedList(cds, at, hidden, showHidden)
    local list = {}
    for id, e in pairs(cds) do if showHidden or not (hidden and hidden[id]) then list[#list + 1] = { id = id, e = e, left = (e.ready and e.ready > at) and (e.ready - at) or 0 } end end
    table.sort(list, function(a, b)
        if a.left ~= b.left then return a.left < b.left end -- ready first, then the soonest
        return (a.e.name or "") < (b.e.name or "")
    end)
    return list
end

----------------------------------------------------------------------
-- Reading the game
----------------------------------------------------------------------
local lastScan = 0
--- Read every learned recipe of the open profession; track the long cooldowns. Needs the window open (the game's rule).
function CC:Scan()
    local T = C_TradeSkillUI
    if not (T and T.GetAllRecipeIDs and CW.Recipes.OpenKey() and not CW.Recipes.IsOther()) then return end
    local t = now()
    if t - lastScan < 2 then return end
    lastScan = t
    local cds, min = self.cdb.cds, self.db.minHours * 3600
    local known = CW.AutoRoute and CW.AutoRoute.COOLDOWN or {}
    local ok, ids = pcall(T.GetAllRecipeIDs)
    local changed = false
    for _, id in ipairs(ok and ids or {}) do
        local cd = CW.Recipes.Cooldown(id)
        -- account-wide memory for the route planner: a recipe seen with an hour or more on its clock cannot be repeated
        if cd and cd >= 3600 then
            CW.db.seenCooldowns = CW.db.seenCooldowns or {}
            CW.db.seenCooldowns[id] = true
        end
        if known[id] or cds[id] or (cd and cd >= min) then
            local okI, info = pcall(T.GetRecipeInfo, id)
            if okI and info and info.learned then
                CC.Record(cds, id, info.name, info.icon, cd, t, known[id])
                changed = true
            end
        end
    end
    if changed then self:Refresh() end
end

----------------------------------------------------------------------
-- Alerts
----------------------------------------------------------------------
function CC:Alert(entry)
    local name = entry.name or "?"
    local text = format(L["%s is ready to craft again."], name)
    if self.db.toast and CW.Toast then
        CW.Toast.Show({ key = "craftcd-" .. name, title = L["Craft cooldown"], text = text, icon = entry.icon, duration = 10 })
    end
    if self.db.chat then print("|cffd4af37TemperedWorks:|r " .. text) end
    if self.db.sound and PlaySound then pcall(PlaySound, (SOUNDKIT and SOUNDKIT.READY_CHECK) or "ReadyCheck") end
end

function CC:Check()
    local due = CC.Due(self.cdb.cds, now(), self.cdb.hidden)
    for _, d in ipairs(due) do
        d.entry.alerted = d.entry.ready
        self:Alert(d.entry)
    end
    if #due > 0 then self:Refresh() end
end

----------------------------------------------------------------------
-- Widget
----------------------------------------------------------------------
local function newRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.name = Theme.CreateFontString(r, 11, "text")
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.time = Theme.CreateFontString(r, 11, "muted")
    r.time:SetJustifyH("RIGHT")
    r:EnableMouse(true)
    r:SetScript("OnMouseUp", function(self, btn)
        if btn ~= "RightButton" or not self.cdId then return end
        local h = CC.cdb.hidden
        h[self.cdId] = (not h[self.cdId]) or nil
        CC:Refresh()
    end)
    r:SetScript("OnEnter", function() box.cdHover = true; CC:ApplyLook() end)
    r:SetScript("OnLeave", function() box.cdHover = nil; CC:ApplyLook() end)
    return r
end

--- Opacity (faded while nothing is ready, full on hover or while editing) and the halo.
function CC:ApplyLook()
    if not box then return end
    local db = self.db
    local ready = CC.HasReady(self.cdb.cds, now(), db.glowUnused, self.cdb.hidden)
    local faded = db.fadeIdle and not ready and not box.cdHover and not CW.HUD.editing
    box:SetAlpha(faded and db.idleOpacity / 100 or 1)
    local glow = box.cdGlow
    if glow then
        local show = db.glow and ready
        local c = GLOW_COLORS[db.glowColor] or GLOW_COLORS.gold
        glow.tex:SetVertexColor(c[1], c[2], c[3])
        local top = db.glowIntensity / 100
        glow.tex:SetAlpha(top)
        glow.pulse:SetFromAlpha(top); glow.pulse:SetToAlpha(db.glowPulse and top * 0.35 or top)
        if show then
            if not glow.group:IsPlaying() then glow.group:Play() end
            glow.tex:Show()
        else
            glow.group:Stop()
            glow.tex:Hide()
        end
    end
end

function CC:Refresh()
    if not box then return end
    local at, size = now(), self.db.rowSize
    local list = sortedList(self.cdb.cds, at, self.cdb.hidden, self.db.showHidden)
    for i, item in ipairs(list) do
        local r = rows[i] or newRow(box)
        rows[i] = r
        r:SetHeight(size)
        r.cdId = item.id
        r:SetAlpha(self.cdb.hidden[item.id] and 0.4 or 1)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, -PAD - (i - 1) * size)
        r:SetPoint("TOPRIGHT", -PAD, -PAD - (i - 1) * size)
        r.icon:SetSize(size - 2, size - 2)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", 0, 0)
        r.icon:SetTexture(item.e.icon or 134400)
        r.time:ClearAllPoints()
        r.time:SetPoint("RIGHT", 0, 0)
        r.name:ClearAllPoints()
        r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        r.name:SetPoint("RIGHT", r.time, "LEFT", -6, 0)
        r.name:SetText(item.e.name or "?")
        if item.left == 0 then
            r.time:SetText(L["Ready"]); r.time:SetTextColor(Theme.Color("done"))
        else
            r.time:SetText(CC.Format(item.left)); r.time:SetTextColor(Theme.Color("muted"))
        end
        r:Show()
    end
    for i = #list + 1, #rows do rows[i]:Hide() end
    box:SetSize(WIDTH, #list * size + PAD * 2)
    box:SetShown(#list > 0 or CW.HUD.editing)
    glowSize()
    self:ApplyLook()
end

function CC:OnEnable()
    CC.Prune(self.cdb.cds, self.db.minHours * 3600, now())
    if not box then
        box = CW.HUD.Create("craftcooldowns", { w = WIDTH, h = 40, point = "TOPRIGHT", x = -20, y = -300, label = L["Craft cooldowns"] })
        -- hovering shows it fully; a halo (additive, pulsing) while something is ready
        box:EnableMouse(true)
        box:SetScript("OnEnter", function() box.cdHover = true; CC:ApplyLook() end)
        box:SetScript("OnLeave", function() box.cdHover = nil; CC:ApplyLook() end)
        local tex = box:CreateTexture(nil, "BACKGROUND", nil, -7)
        tex:SetTexture((Theme.Art and Theme.Art.glow) or "Interface\\Buttons\\UI-ActionButton-Border")
        tex:SetBlendMode("ADD")
        tex:SetPoint("CENTER")
        tex:Hide()
        local group = tex:CreateAnimationGroup()
        group:SetLooping("BOUNCE")
        local pulse = group:CreateAnimation("Alpha")
        pulse:SetDuration(1.4); pulse:SetSmoothing("IN_OUT")
        box.cdGlow = { tex = tex, group = group, pulse = pulse }
        if hooksecurefunc then hooksecurefunc(CW.HUD, "SetEditing", function() if CC.enabled then CC:Refresh() end end) end
    end
    self:Refresh()
    C_Timer.After(6, function() if self.enabled then self:Check() end end) -- login: what finished while away
end
function CC:OnDisable() if box then box:Hide() end end
function CC:OnOption()
    if not self.enabled then return end
    CC.Prune(self.cdb.cds, self.db.minHours * 3600, now())
    self:Refresh()
end

for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED" }) do
    CC:On(ev, function(self) C_Timer.After(0.5, function() if self.enabled then self:Scan() end end) end)
end
-- a cooldown craft just made: its clock started, read it (the profession window is open since it was crafted there)
CC:On("UNIT_SPELLCAST_SUCCEEDED", function(self, _, unit, _, spellID)
    if unit ~= "player" then return end
    local known = CW.AutoRoute and CW.AutoRoute.COOLDOWN or {}
    if known[spellID] or self.cdb.cds[spellID] then
        C_Timer.After(1.5, function() if self.enabled then lastScan = 0; self:Scan() end end)
    end
end)
CC:Every(30, function(self) self:Check(); self:Refresh() end)
