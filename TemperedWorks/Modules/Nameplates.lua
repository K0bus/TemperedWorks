local ADDON_NAME, CW = ...
local L = CW.L

-- Nameplates: our own health bar, name, cast bar, target highlight, threat colour and your debuffs over the game's nameplates of
-- hostile units. The game's own plate stays (it carries the click and the position); only its art is made invisible. Health, name and
-- threat can be secret values in this client: they only go to bars and texts, and every read of them sits inside a pcall.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type = string.format, ipairs, pairs, pcall, type

local N = CW.Modules.Register("Nameplates", {
    title = L["Nameplates"],
    desc = L["Your own health bar, name, cast bar, threat colour and debuffs on the enemy nameplates."],
    icon = "star",
    default = false,
    defaults = { width = 120, height = 12, showName = true, showText = false, showCast = true, showAuras = true, auraSize = 16, threatColor = true,
        showFriendly = false, hideBlizzard = true, barTexture = "flat", showLevel = true, showClass = true, showAbsorb = true, castIcon = true },
    options = {
        { key = "width", basic = true, group = L["Plates"], type = "number", min = 60, max = 240, step = 10, label = L["Width"], hint = L["Width of the health bar, in pixels."] },
        { key = "height", basic = true, group = L["Plates"], type = "number", min = 6, max = 30, step = 1, label = L["Height"], hint = L["Height of the health bar, in pixels."] },
        { key = "showName", basic = true, group = L["Plates"], type = "check", label = L["Name"], hint = L["The unit's name above the bar."] },
        { key = "showLevel", basic = true, group = L["Plates"], type = "check", label = L["Level"], hint = L["The unit's level above the right end of the bar, coloured by difficulty like the game's own (red for much higher than you, grey for no experience; ?? for a skull)."] },
        { key = "showClass", group = L["Plates"], type = "check", label = L["Elite and rare marker"], hint = L["A gold dragon for elites and bosses, a silver one for rares, at the left end of the bar."] },
        { key = "showAbsorb", group = L["Plates"], type = "check", label = L["Absorb bar"], hint = L["A thin white bar along the bottom of the health bar for the shields on the unit."] },
        { key = "castIcon", group = L["Plates"], type = "check", label = L["Cast icon"], hint = L["The spell's icon at the left of the cast bar."] },
        { key = "barTexture", basic = true, group = L["Plates"], type = "texture", default = "flat", label = L["Bar texture"], hint = L["The look of the health bar: flat, glossy, smooth, glass, striped or brushed."] },
        { key = "showText", group = L["Plates"], type = "check", label = L["Health percent"], hint = L["The health percentage written on the bar."] },
        { key = "showCast", basic = true, group = L["Plates"], type = "check", label = L["Cast bar"], hint = L["A bar under the health bar while the unit casts or channels."] },
        { key = "threatColor", basic = true, group = L["Plates"], type = "check", label = L["Threat colour"], hint = L["The bar turns yellow, orange or red as the unit gets you for target; otherwise it follows its reaction."] },
        { key = "showAuras", group = L["Auras"], type = "check", label = L["Your debuffs"], hint = L["Small icons for the debuffs you put on the unit, with their timers."] },
        { key = "auraSize", group = L["Auras"], type = "number", min = 10, max = 28, step = 2, label = L["Icon size"], hint = L["Size of the debuff icons, in pixels."] },
        { key = "showFriendly", group = L["Plates"], type = "check", label = L["Friendly plates too"], hint = L["Skins the plates of friendly units as well; by default only hostile and neutral ones."] },
        { key = "hideBlizzard", group = L["Plates"], type = "check", label = L["Hide the game's plate art"], hint = L["Makes the game's own health bar and name invisible; our plate replaces them."] },
    },
})

local MAX_AURAS, CAST_H = 5, 10
local frames = {}   -- nameplate frame -> our frame
local byUnit = {}   -- unit token -> our frame
local hideArt = setmetatable({}, { __mode = "k" }) -- game's UnitFrame -> true while it must stay invisible

local function nameplate(unit) return C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit) end

local function newAura(parent)
    local a = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(a, "bg", "remaining")
    a.tex = a:CreateTexture(nil, "ARTWORK")
    a.tex:SetPoint("TOPLEFT", 1, -1); a.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    a.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    a.cd = CreateFrame("Cooldown", nil, a, "CooldownFrameTemplate")
    a.cd:SetAllPoints(a.tex)
    a.cd:SetHideCountdownNumbers(false)
    a:Hide()
    return a
end

local function build(np)
    local f = CreateFrame("Frame", nil, np, "BackdropTemplate")
    f:SetPoint("CENTER", np, "CENTER", 0, 0)
    Theme.ApplyBackdrop(f, "bg", "border")
    f.health = CreateFrame("StatusBar", nil, f)
    f.health:SetPoint("TOPLEFT", 1, -1); f.health:SetPoint("BOTTOMRIGHT", -1, 1)
    f.health:SetStatusBarTexture(Theme.WHITE)
    f.health:SetMinMaxValues(0, 1); f.health:SetValue(1)
    f.texts = CreateFrame("Frame", nil, f)
    f.texts:SetAllPoints(f)
    f.texts:SetFrameLevel(f:GetFrameLevel() + 5)
    f.name = Theme.CreateFontString(f.texts, 11, "text")
    f.name:SetPoint("BOTTOM", f, "TOP", 0, 2)
    f.name:SetWordWrap(false)
    f.pct = Theme.CreateFontString(f.texts, 10, "white")
    f.pct:SetPoint("CENTER", f, "CENTER", 0, 0)
    f.level = Theme.CreateFontString(f.texts, 11, "sand")
    f.level:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 2)
    f.level:SetJustifyH("RIGHT")
    f.name:ClearAllPoints()
    f.name:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 2)
    f.name:SetPoint("BOTTOMRIGHT", f.level, "BOTTOMLEFT", -4, 0)
    f.name:SetJustifyH("LEFT")
    f.absorb = CreateFrame("StatusBar", nil, f.health)
    f.absorb:SetPoint("BOTTOMLEFT", 0, 0); f.absorb:SetPoint("BOTTOMRIGHT", 0, 0)
    f.absorb:SetHeight(2)
    f.absorb:SetStatusBarTexture(Theme.WHITE)
    f.absorb:SetStatusBarColor(1, 1, 1, 0.9)
    f.absorb:SetMinMaxValues(0, 1); f.absorb:SetValue(0)
    f.elite = f.texts:CreateTexture(nil, "OVERLAY")
    f.elite:SetSize(18, 18)
    f.elite:SetPoint("RIGHT", f, "LEFT", -2, 0)
    f.elite:Hide()
    f.raid = f.texts:CreateTexture(nil, "OVERLAY")
    f.raid:SetSize(16, 16)
    f.raid:SetPoint("BOTTOM", f, "TOP", 0, 14)
    f.raid:Hide()
    f.cast = CreateFrame("StatusBar", nil, f, "BackdropTemplate")
    f.cast:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -2); f.cast:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -2)
    f.cast:SetHeight(CAST_H)
    Theme.ApplyBackdrop(f.cast, "bg", "border")
    f.cast:SetStatusBarTexture(Theme.WHITE)
    f.cast:SetStatusBarColor(Theme.Color("gold"))
    f.cast:Hide()
    f.castIcon = f.cast:CreateTexture(nil, "OVERLAY")
    f.castIcon:SetSize(CAST_H + 4, CAST_H + 4)
    f.castIcon:SetPoint("RIGHT", f.cast, "LEFT", -2, 0)
    f.castText = Theme.CreateFontString(f.cast, 9, "white")
    f.castText:SetPoint("LEFT", 3, 0); f.castText:SetPoint("RIGHT", -3, 0)
    f.castText:SetJustifyH("LEFT"); f.castText:SetWordWrap(false)
    f.auras = {}
    for i = 1, MAX_AURAS do f.auras[i] = newAura(f) end
    return f
end

--- Should this unit get our plate? Hostile and neutral by default (UnitCanAttack is not secret), friendly ones on request.
local function wanted(unit, db)
    if UnitCanAttack and UnitCanAttack("player", unit) then return true end
    return db.showFriendly and true or false
end

local function setArt(np, hide)
    local uf = np.UnitFrame
    if not uf then return end
    if hide then
        hideArt[uf] = true
        uf:SetAlpha(0)
    else
        hideArt[uf] = nil
        uf:SetAlpha(1)
    end
end

local hookedFrames = setmetatable({}, { __mode = "k" })
local function hookArt(uf)
    if hookedFrames[uf] then return end
    hookedFrames[uf] = true
    hooksecurefunc(uf, "SetAlpha", function(self, a)
        if hideArt[self] and N.enabled and a ~= 0 then self:SetAlpha(0) end
    end)
end

local function colorBar(f, unit, db)
    local r, g, b = Theme.Color(unit and UnitCanAttack and UnitCanAttack("player", unit) and "remaining" or "done")
    local reaction = UnitReaction and UnitReaction(unit, "player")
    if type(reaction) == "number" then r, g, b = Theme.Color(reaction <= 3 and "remaining" or reaction == 4 and "yellow" or "done") end
    if db.threatColor then
        pcall(function() -- the threat level may be secret: only read inside pcall, only to pick a colour
            local st = UnitThreatSituation("player", unit)
            if st == 3 then r, g, b = 1, 0.15, 0.15
            elseif st == 2 then r, g, b = 1, 0.5, 0.1
            elseif st == 1 then r, g, b = 1, 0.9, 0.2 end
        end)
    end
    f.health:SetStatusBarColor(r, g, b)
end

local function setHealth(f, unit)
    local ok = pcall(f.health.SetMinMaxValues, f.health, 0, UnitHealthMax(unit)) and pcall(f.health.SetValue, f.health, UnitHealth(unit))
    if not ok and UnitHealthPercent then
        pcall(f.health.SetMinMaxValues, f.health, 0, 100)
        pcall(f.health.SetValue, f.health, UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100))
    end
    if N.db.showText and UnitHealthPercent then
        pcall(f.pct.SetFormattedText, f.pct, "%.0f%%", UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100))
    else
        f.pct:SetText("")
    end
end

function N:UpdateTarget(f, unit)
    pcall(function() Theme.SetBorderColor(f, UnitIsUnit(unit, "target") and "goldBright" or "border") end)
end

function N:UpdateCast(unit)
    local f = byUnit[unit]
    if not f then return end
    local dur, channel
    if self.db.showCast then
        dur = UnitCastingDuration and UnitCastingDuration(unit)
        if not dur then dur = UnitChannelDuration and UnitChannelDuration(unit); channel = dur and true end
    end
    if not dur then f.cast:Hide() return end
    local dir = channel and Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime
    if not pcall(f.cast.SetTimerDuration, f.cast, dur, nil, dir) then pcall(f.cast.SetTimerDuration, f.cast, dur) end
    local ok, name, _, tex, _, _, _, _, notInt = pcall(channel and UnitChannelInfo or UnitCastingInfo, unit)
    pcall(f.castText.SetText, f.castText, ok and name or "")
    f.castIcon:SetShown(self.db.castIcon and ok and true or false)
    if ok then pcall(f.castIcon.SetTexture, f.castIcon, tex) end
    f.cast:SetStatusBarColor(Theme.Color("gold"))
    -- a spell that cannot be interrupted turns the bar grey; the flag may be secret, so it is only read inside pcall
    if ok then pcall(function() if notInt then f.cast:SetStatusBarColor(0.6, 0.6, 0.6) end end) end
    f.cast:Show()
end

function N:UpdateAuras(unit)
    local f = byUnit[unit]
    if not f then return end
    local size = self.db.auraSize
    for i, a in ipairs(f.auras) do
        local data
        if self.db.showAuras and C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
            local ok, d = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HARMFUL|PLAYER")
            data = ok and d or nil
        end
        if data then
            a:SetSize(size, size)
            a:ClearAllPoints()
            a:SetPoint("BOTTOMLEFT", f, "TOPLEFT", (i - 1) * (size + 2), self.db.showName and 16 or 2)
            pcall(a.tex.SetTexture, a.tex, data.icon)
            pcall(function()
                local dur = C_UnitAuras.GetAuraDuration and C_UnitAuras.GetAuraDuration(unit, data.auraInstanceID)
                if dur and a.cd.SetCooldownFromDurationObject then a.cd:SetCooldownFromDurationObject(dur) else a.cd:Clear() end
            end)
            a:Show()
        else
            a:Hide()
        end
    end
end

function N:Update(unit)
    local f = byUnit[unit]
    if not (f and UnitExists(unit)) then return end
    setHealth(f, unit)
    colorBar(f, unit, self.db)
    local db = self.db
    local lvl = UnitLevel(unit)
    f.level:SetShown(db.showLevel)
    if db.showLevel then
        f.level:SetText(lvl and lvl > 0 and tostring(lvl) or "??")
        local U = CW.Modules.Get("UnitFrames")
        local ok, r, g, b = pcall(function() return U.LevelColor(lvl) end)
        if ok and r then f.level:SetTextColor(r, g, b) else f.level:SetTextColor(Theme.Color("sand")) end
    end
    local cls = UnitClassification and UnitClassification(unit)
    local elite = cls == "elite" or cls == "worldboss" or cls == "rareelite"
    local rare = cls == "rare" or cls == "rareelite"
    f.elite:SetShown(db.showClass and (elite or rare) and true or false)
    if db.showClass and (elite or rare) then
        local atlas = (elite and not rare) and "nameplates-icon-elite-gold" or "nameplates-icon-elite-silver"
        if not pcall(f.elite.SetAtlas, f.elite, atlas) then f.elite:SetColorTexture(Theme.Color(elite and "goldBright" or "grey")) end
    end
    f.absorb:SetShown(db.showAbsorb and true or false)
    if db.showAbsorb and UnitGetTotalAbsorbs then
        pcall(f.absorb.SetMinMaxValues, f.absorb, 0, UnitHealthMax(unit))
        pcall(f.absorb.SetValue, f.absorb, UnitGetTotalAbsorbs(unit))
    end
    f.name:SetShown(self.db.showName)
    if self.db.showName then f.name:SetText((UnitName(unit))) end
    pcall(function()
        local i = GetRaidTargetIndex(unit)
        if i then SetRaidTargetIconTexture(f.raid, i); f.raid:Show() else f.raid:Hide() end
    end)
    self:UpdateTarget(f, unit)
end

local function attach(unit)
    local np = nameplate(unit)
    if not np then return end
    local uf = np.UnitFrame
    local db = N.db
    if not wanted(unit, db) then
        if uf then setArt(np, false) end
        local f = frames[np]
        if f then f:Hide() end
        return
    end
    local f = frames[np] or build(np)
    frames[np] = f
    byUnit[unit] = f
    f.unit = unit
    f:SetSize(db.width, db.height)
    f.health:SetStatusBarTexture(Theme.BarTexture(db.barTexture))
    f.cast:Hide()
    f:Show()
    if uf then
        if db.hideBlizzard then hookArt(uf) end
        setArt(np, db.hideBlizzard)
    end
    N:Update(unit)
    N:UpdateAuras(unit)
    N:UpdateCast(unit)
end

local function detach(unit)
    local f = byUnit[unit]
    byUnit[unit] = nil
    if f then f:Hide() end
end

function N:Refresh()
    for _, f in pairs(frames) do f:Hide() end
    for unit in pairs(byUnit) do byUnit[unit] = nil end
    if not C_NamePlate or not C_NamePlate.GetNamePlates then return end
    for _, np in ipairs(C_NamePlate.GetNamePlates() or {}) do
        local unit = np.namePlateUnitToken or (np.UnitFrame and np.UnitFrame.unit)
        if unit then attach(unit) end
    end
end

function N:OnEnable() self:Refresh() end

function N:OnDisable()
    for np, f in pairs(frames) do
        f:Hide()
        if np.UnitFrame then setArt(np, false) end
    end
    for unit in pairs(byUnit) do byUnit[unit] = nil end
end

function N:OnOption() if self.enabled then self:Refresh() end end

N:On("NAME_PLATE_UNIT_ADDED", function(_, _, unit) attach(unit) end)
N:On("NAME_PLATE_UNIT_REMOVED", function(_, _, unit) detach(unit) end)
for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_NAME_UPDATE", "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE", "UNIT_FACTION" }) do
    N:On(ev, function(self, _, unit) if byUnit[unit] then self:Update(unit) end end)
end
N:On("PLAYER_TARGET_CHANGED", function(self) for unit, f in pairs(byUnit) do self:UpdateTarget(f, unit) end end)
N:On("RAID_TARGET_UPDATE", function(self) for unit in pairs(byUnit) do self:Update(unit) end end)
N:On("UNIT_AURA", function(self, _, unit) if byUnit[unit] then self:UpdateAuras(unit) end end)
for _, ev in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE" }) do
    N:On(ev, function(self, _, unit) if byUnit[unit] then self:UpdateCast(unit) end end)
end
