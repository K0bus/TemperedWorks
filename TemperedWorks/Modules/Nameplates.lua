local ADDON_NAME, CW = ...
local L = CW.L

-- Nameplates: our own health bar, name, cast bar, target highlight, threat colour and your debuffs over the game's nameplates of
-- hostile units. The game's own plate stays (it carries the click and the position); only its art is made invisible. Health, name and
-- threat can be secret values in this client: they only go to bars and texts, and every read of them sits inside a pcall.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type = string.format, ipairs, pairs, pcall, type

local N = CW.Modules.Register("Nameplates", {
    category = "combat",
    title = L["Nameplates"],
    desc = L["Your own health bar, name, cast bar, threat colour and debuffs on the enemy nameplates."],
    icon = "star",
    default = false,
    defaults = { width = 120, height = 12, showName = true, showText = false, showCast = true, showAuras = true, auraSize = 16, threatColor = true,
        showFriendly = false, hideBlizzard = true, barTexture = "flat", nativeAuras = true, showDispel = true, debuffFilter = "mine", showLevel = true, showClass = true, showAbsorb = true, castIcon = true },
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
        { key = "debuffFilter", group = L["Auras"], type = "choice", choices = { { "mine", L["Mine only"] }, { "all", L["All debuffs"] } }, label = L["Debuffs shown"], hint = L["Only the debuffs you put on the unit, or every debuff on it."] },
        { key = "showDispel", basic = true, group = L["Auras"], type = "check", label = L["Dispellable buffs"], hint = L["The buffs on the unit that you can steal or purge, in gold frames at the right of the bar."] },
        { key = "nativeAuras", group = L["Auras"], type = "check", label = L["Use the game's aura frames"], hint = L["The game's own aura display fills the icons, so they keep updating in combat and in instances, where addons cannot read auras. Turn off to draw them ourselves (they then freeze in an instance fight)."] },
        { key = "auraSize", group = L["Auras"], type = "number", min = 10, max = 28, step = 2, label = L["Icon size"], hint = L["Size of the debuff icons, in pixels."] },
        { key = "showFriendly", group = L["Plates"], type = "check", label = L["Friendly plates too"], hint = L["Skins the plates of friendly units as well; by default only hostile and neutral ones."] },
        { key = "hideBlizzard", group = L["Plates"], type = "check", label = L["Hide the game's plate art"], hint = L["Makes the game's own health bar and name invisible; our plate replaces them."] },
    },
})

local MAX_AURAS, MAX_BUFFS, CAST_H = 5, 3, 10
local frames = {}   -- nameplate frame -> our frame
local byUnit = {}   -- unit token -> our frame
local hideArt = setmetatable({}, { __mode = "k" }) -- game's UnitFrame -> true while it must stay invisible

local function nameplate(unit) return C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit) end

local function newAura(parent, border)
    local a = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(a, "bg", border or "remaining")
    a.tex = a:CreateTexture(nil, "ARTWORK")
    a.tex:SetPoint("TOPLEFT", 1, -1); a.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    a.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    a.cd = CreateFrame("Cooldown", nil, a, "CooldownFrameTemplate")
    a.cd:SetAllPoints(a.tex)
    a.cd:SetHideCountdownNumbers(false)
    a.cd:SetScript("OnCooldownDone", function() a:Hide() end) -- an aura that ran out goes away even when the game hides the aura list (combat in an instance)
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
    f.buffs = {}
    for i = 1, MAX_BUFFS do f.buffs[i] = newAura(f, "gold") end
    local db = N.db
    f.debuffC = CW.AuraGroup(f, "target", "HARMFUL|PLAYER", { max = MAX_AURAS, size = db.auraSize, gap = 2, border = { 0.8, 0.2, 0.2 } })
    f.buffC = CW.AuraGroup(f, "target", "HELPFUL|DISPELLABLE", { max = MAX_BUFFS, size = db.auraSize, gap = 2, border = { 1, 0.82, 0.3 } })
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

local function showAura(a, unit, data)
    pcall(a.tex.SetTexture, a.tex, data.icon)
    pcall(function()
        local dur = C_UnitAuras.GetAuraDuration and C_UnitAuras.GetAuraDuration(unit, data.auraInstanceID)
        if dur and a.cd.SetCooldownFromDurationObject then a.cd:SetCooldownFromDurationObject(dur) else a.cd:Clear() end
    end)
    a:Show()
end

--- Debuffs (yours, or all) above the bar; the buffs you can steal or purge to its right. The flags of an aura can be secret: they are
--- only read inside pcall, and an aura whose flag cannot be read is not shown as dispellable.
--- Point the game's aura containers of a plate at its unit, with the current options.
local function nativeAuras(f, unit, db)
    local on = db.nativeAuras and f.debuffC and f.buffC
    for _, c in ipairs({ f.debuffC, f.buffC }) do
        pcall(function() c:SetUnit(unit); c:SetShown(on and true or false) end)
    end
    if not on then return false end
    local size = db.auraSize
    pcall(function()
        f.debuffC:ClearAllPoints()
        f.debuffC:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, db.showName and 16 or 2)
        f.buffC:ClearAllPoints()
        f.buffC:SetPoint("LEFT", f, "RIGHT", 3, 0)
        f.debuffC:SetShown(db.showAuras and true or false)
        f.buffC:SetShown(db.showDispel and true or false)
    end)
    CW.AuraGroupSet(f.debuffC, { filter = db.debuffFilter == "all" and "HARMFUL" or "HARMFUL|PLAYER", max = MAX_AURAS, size = size, gap = 2 })
    CW.AuraGroupSet(f.buffC, { max = MAX_BUFFS, size = size, gap = 2 })
    return true
end

function N:UpdateAuras(unit, fresh)
    local f = byUnit[unit]
    if not f then return end
    local db = self.db
    if f.taken then -- the game's own aura frame is on this plate: nothing of ours
        for _, c in ipairs({ f.debuffC, f.buffC }) do if c then pcall(c.SetShown, c, false) end end
        for _, a in ipairs(f.auras) do a:Hide() end
        for _, a in ipairs(f.buffs) do a:Hide() end
        return
    end
    if nativeAuras(f, unit, db) then -- the game draws them: ours stay hidden
        for _, a in ipairs(f.auras) do a:Hide() end
        for _, a in ipairs(f.buffs) do a:Hide() end
        return
    end
    local size = db.auraSize
    local C = C_UnitAuras
    local filter = db.debuffFilter == "all" and "HARMFUL" or "HARMFUL|PLAYER"
    local debuffs, readable = {}, true
    if db.showAuras then debuffs, readable = CW.UnitAuras(unit, filter, MAX_AURAS) end
    if not readable and not fresh then return end -- unreadable in combat: keep the icons as they were
    for i, a in ipairs(f.auras) do
        local data = debuffs[i]
        if data and db.showAuras then
            a:SetSize(size, size)
            a:ClearAllPoints()
            a:SetPoint("BOTTOMLEFT", f, "TOPLEFT", (i - 1) * (size + 2), db.showName and 16 or 2)
            showAura(a, unit, data)
        else
            a:Hide()
        end
    end
    local n = 0
    if db.showDispel then
        local helpful, ok = CW.UnitAuras(unit, "HELPFUL", 20)
        if not ok and not fresh then return end
        for _, data in ipairs(helpful) do
            local steal = false
            pcall(function() steal = data.isStealable and true or false end)
            if steal and n < MAX_BUFFS then
                n = n + 1
                local a = f.buffs[n]
                a:SetSize(size, size)
                a:ClearAllPoints()
                a:SetPoint("LEFT", f, "RIGHT", 3 + (n - 1) * (size + 2), 0)
                showAura(a, unit, data)
            end
        end
    end
    for i = n + 1, MAX_BUFFS do f.buffs[i]:Hide() end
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

-- The game's own aura frame of a plate (UnitFrame.AurasFrame: buffs, debuffs, crowd control): the game fills it, in combat and in
-- instances too, where addon code cannot read auras. We only move it onto our plate (what other nameplate addons do) and put it back.
local aurasOwner = setmetatable({}, { __mode = "k" })   -- game's AurasFrame -> our plate while we hold it

local function placeAuras(f, db)
    local af = f.taken
    if not af then return end
    pcall(function()
        af:ClearAllPoints()
        af:SetPoint("BOTTOM", f, "TOP", 0, db.showName and 16 or 2)
    end)
end

local function takeAuras(np, f, db)
    local uf = np.UnitFrame
    local af = uf and uf.AurasFrame
    if not af then return false end
    local ok = pcall(function()
        af:SetParent(f)
        aurasOwner[af] = f
        f.taken = af
        f.takenFrom = uf
    end)
    if not ok then f.taken = nil; return false end
    placeAuras(f, db)
    return true
end

local function releaseAuras(f)
    local af, uf = f.taken, f.takenFrom
    if not af then return end
    f.taken, f.takenFrom = nil, nil
    aurasOwner[af] = nil
    pcall(function()
        af:SetParent(uf) -- no call into the game's own update code from here: it would run under our taint (the game re-anchors the piece itself when the plate is reused)
        af:ClearAllPoints()
        af:SetPoint("TOP", uf, "BOTTOM", 0, 0)
    end)
end

local function attach(unit)
    local np = nameplate(unit)
    if not np then return end
    local uf = np.UnitFrame
    local db = N.db
    if not wanted(unit, db) then
        if uf then setArt(np, false) end
        local f = frames[np]
        if f then releaseAuras(f); f:Hide() end
        return
    end
    local f = frames[np] or build(np)
    frames[np] = f
    f.np = np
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
    releaseAuras(f)
    if db.nativeAuras then takeAuras(np, f, db) end
    N:Update(unit)
    N:UpdateAuras(unit, true)
    N:UpdateCast(unit)
end

local function detach(unit)
    local f = byUnit[unit]
    byUnit[unit] = nil
    if f then releaseAuras(f); f:Hide() end
end

function N:Refresh()
    for _, f in pairs(frames) do releaseAuras(f); f:Hide() end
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
        releaseAuras(f)
        f:Hide()
        if np.UnitFrame then setArt(np, false) end
    end
    for unit in pairs(byUnit) do byUnit[unit] = nil end
end

function N:OnOption() if self.enabled then self:Refresh() end end

-- the game re-anchors its aura frame on its own updates: put it back every half second (a timer, not a hook on the game's code)
N:Every(0.5, function(self)
    for _, f in pairs(frames) do if f.taken and f:IsShown() then placeAuras(f, self.db) end end
end)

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

----------------------------------------------------------------------
-- /tw plates: what the game's own nameplate is made of (to reuse its pieces the way other nameplate addons do)
----------------------------------------------------------------------
local function describe(o)
    if type(o) ~= "table" then return type(o) end
    local ok, t = pcall(function() return o.GetObjectType and o:GetObjectType() or "table" end)
    return ok and t or "table (restricted)"
end

--- Field names of a frame table, sorted, with the type of each: shows where the aura frame, cast bar and health bar live.
local function keys(t, limit)
    local names = {}
    pcall(function() for k, v in pairs(t) do if type(k) == "string" then names[#names + 1] = k .. "=" .. describe(v) end end end)
    table.sort(names)
    local out = {}
    for i = 1, math.min(#names, limit) do out[i] = names[i] end
    return table.concat(out, ", ") .. (#names > limit and (" ... +" .. (#names - limit)) or "")
end

function N:Probe(say)
    say("C_NamePlate: " .. type(C_NamePlate) .. ", GetNamePlateForUnit: " .. type(C_NamePlate and C_NamePlate.GetNamePlateForUnit)
        .. ", C_NamePlateManager: " .. type(C_NamePlateManager) .. ", SetNamePlateSimplified: " .. type(C_NamePlateManager and C_NamePlateManager.SetNamePlateSimplified))
    local np, unit
    for _, u in ipairs({ "target", "nameplate1", "nameplate2" }) do
        local ok, p = pcall(C_NamePlate.GetNamePlateForUnit, u)
        if ok and p then np, unit = p, u break end
    end
    if not np then say(L["No nameplate found: target an enemy whose nameplate is on screen, then repeat the command."]) return end
    say(format("plate of %s: %s, UnitFrame: %s", unit, describe(np), describe(np.UnitFrame)))
    local uf = np.UnitFrame
    if type(uf) ~= "table" then return end
    say("UnitFrame fields: " .. keys(uf, 45))
    for _, name in ipairs({ "AurasFrame", "castBar", "healthBar", "HitTestFrame", "WidgetContainer", "name" }) do
        local o = uf[name]
        local extra = ""
        if name == "castBar" and type(o) == "table" then
            local ok, bt = pcall(function() return tostring(o.barType) end)
            extra = ", barType=" .. (ok and bt or "?")
        end
        if name == "AurasFrame" and type(o) == "table" then
            local ok, n = pcall(function() return o:GetNumChildren() end)
            local ok2, par = pcall(function() return o:GetParent() == uf and "UnitFrame" or "other" end)
            extra = format(", children=%s, parent=%s, fields: %s", ok and tostring(n) or "?", ok2 and par or "?", keys(o, 14))
        end
        say(format("  %s: %s%s", name, describe(o), extra))
    end
    say(format("  in combat: %s", tostring(InCombatLockdown and InCombatLockdown())))
end

CW.Modules.RegisterCommand(N, "plates", function(self, _, _, say) self:Probe(say) end)
