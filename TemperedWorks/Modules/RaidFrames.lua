local ADDON_NAME, CW = ...
local L = CW.L

-- Raid frames: the compact version of the unit frames. Plain rectangles in the same forge style (health bar, name, role, raid marker,
-- range dimming), for the raid and, if chosen, for a party of five in place of the large party frames. The frames come from secure group
-- headers (SecureGroupHeaderTemplate): the game itself creates, fills, sorts and moves them as the roster changes, in combat too, one
-- header per raid group (a column each) or one for everybody, plus one for a party. Our code only describes the headers out of combat and
-- draws each button (UI\RaidTemplate.xml calls TemperedWorksRaid_OnLoad). Health, name and power can be secret values: they only go to
-- bars and texts.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type, max, ceil, floor = string.format, ipairs, pairs, pcall, type, math.max, math.ceil, math.floor

local R = CW.Modules.Register("RaidFrames", {
    category = "combat",
    title = L["Raid frames"],
    desc = L["Compact frames for the raid (and for your party if you prefer): a health bar, name, role and range per member, in the same style as the unit frames."],
    icon = "star",
    default = false,
    defaults = { showRaid = true, inParty = false, width = 84, height = 38, perColumn = 5, gap = 2, showName = true, showRole = true, showPower = false,
        showAbsorb = true, barTexture = "gloss", sortByGroup = true, anchor = "left", healthText = "none", classColor = true, dimRange = true, rangeAlpha = 45, hideBlizzard = true },
    options = {
        { key = "showRaid", basic = true, group = L["Frames"], type = "check", label = L["Raid frames"], hint = L["Shown while you are in a raid. Drag them while the game's Edit Mode is open."] },
        { key = "inParty", basic = true, group = L["Frames"], type = "check", label = L["Use them in a party too"], hint = L["In a party of five the compact frames replace the large party frames of the unit frames."] },
        { key = "sortByGroup", basic = true, group = L["Frames"], type = "check", label = L["One column per raid group"], hint = L["In a raid, each group of five gets its own column, groups in order. Otherwise the members follow the raid list. Out of combat only: the game does not let addons move these frames in a fight, so a change waits for its end."] },
        { key = "anchor", basic = true, group = L["Frames"], type = "choice", choices = { { "left", L["Left"] }, { "right", L["Right"] } }, label = L["Anchor side"], hint = L["The frames line up against the left or the right edge of the block, so columns that appear or vanish grow away from that edge."] },
        { key = "width", group = L["Frames"], type = "number", min = 50, max = 160, step = 2, label = L["Width"], hint = L["Width of one frame, in pixels."] },
        { key = "height", group = L["Frames"], type = "number", min = 20, max = 70, step = 2, label = L["Height"], hint = L["Height of one frame, in pixels."] },
        { key = "perColumn", group = L["Frames"], type = "number", min = 1, max = 10, step = 1, label = L["Frames per column"], hint = L["How many frames before the next column starts. 5 gives one column per group of five."] },
        { key = "gap", group = L["Frames"], type = "number", min = 0, max = 8, step = 1, label = L["Gap"], hint = L["Space between frames, in pixels."] },
        { key = "showName", basic = true, group = L["Content"], type = "check", label = L["Name"], hint = L["The member's name on the bar."] },
        { key = "showRole", basic = true, group = L["Content"], type = "check", label = L["Group role"], hint = L["A small round capsule with the role (tank, healer, damage) at the left of the frame."] },
        { key = "healthText", group = L["Content"], type = "choice", choices = { { "none", L["None"] }, { "percent", L["Percent"] } }, label = L["Health text"], hint = L["What is written on the health bar."] },
        { key = "showPower", group = L["Content"], type = "check", label = L["Power bar"], hint = L["A thin bar under the health: mana, rage, energy."] },
        { key = "showAbsorb", group = L["Content"], type = "check", label = L["Absorb bar"], hint = L["A thin bar for the shields on the unit."] },
        { key = "barTexture", basic = true, group = L["Content"], type = "texture", default = "gloss", label = L["Bar texture"], hint = L["The look of the health bars: flat, glossy, smooth, glass, striped or brushed."] },
        { key = "classColor", group = L["Content"], type = "check", label = L["Class colours"], hint = L["Colours the health bars by class."] },
        { key = "dimRange", basic = true, group = L["Range"], type = "check", label = L["Dim members out of range"], hint = L["Uses the healing spell of the unit frames' range option, else the game's group range (about 40 yards)."] },
        { key = "rangeAlpha", group = L["Range"], type = "number", min = 10, max = 90, step = 5, label = L["Out of range opacity (%)"], hint = L["How visible the frame of a member out of range stays."] },
        { key = "hideBlizzard", basic = true, group = L["Game frames"], type = "check", label = L["Hide the game's raid frames"], hint = L["Moves the game's own raid and party frames out of sight (and puts them back when this is off)."] },
    },
})

local MAX_GROUPS, MAX_RAID_UNITS = 8, 40
local box
local headers = {}            -- "g1".."g8" (one per raid group), "all" (everybody in one block), "party"
local btns, byUnit = {}, {}   -- every button the headers made, and unit token -> button
local ROLE_ATLAS = { TANK = "roleicon-tiny-tank", HEALER = "roleicon-tiny-healer", DAMAGER = "roleicon-tiny-dps" }
local ROLE_SHEET_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
local ROLE_SHEET = { TANK = { 0, 19 / 64, 22 / 64, 41 / 64 }, HEALER = { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, DAMAGER = { 20 / 64, 39 / 64, 22 / 64, 41 / 64 } }

local function inCombat() return InCombatLockdown and InCombatLockdown() end

----------------------------------------------------------------------
-- One compact frame: the header makes the button, this draws it
----------------------------------------------------------------------
local function setBar(bar, value, maxValue)
    pcall(bar.SetMinMaxValues, bar, 0, maxValue)
    pcall(bar.SetValue, bar, value)
end

local function classColor(unit)
    local _, token = UnitClass(unit)
    local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    if c then return c.r, c.g, c.b end
end

local function updateRole(b, db)
    local role
    if db.showRole and UnitGroupRolesAssigned and b.unit then
        local ok, r = pcall(function() local v = UnitGroupRolesAssigned(b.unit); return ROLE_ATLAS[v] and v or nil end)
        role = ok and r or nil
    end
    if not role then b.role:Hide(); b.roleBadge:Hide(); b.roleText:SetText(""); return end
    b.roleBadge:Show()
    b.roleText:SetText("")
    b.role:SetTexCoord(0, 1, 0, 1)
    local known = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(ROLE_ATLAS[role])
    if known and pcall(b.role.SetAtlas, b.role, ROLE_ATLAS[role]) then
        b.role:Show()
    else
        b.role:SetTexture(ROLE_SHEET_FILE)
        b.role:SetTexCoord(unpack(ROLE_SHEET[role]))
        b.role:Show()
    end
end

function R:UpdateButton(b)
    local unit = b.unit
    if not (unit and UnitExists(unit)) then return end
    local db = self.db
    setBar(b.health, UnitHealth(unit), UnitHealthMax(unit))
    local r, g, bl
    if db.classColor then r, g, bl = classColor(unit) end
    if r then b.health:SetStatusBarColor(r, g, bl) else b.health:SetStatusBarColor(Theme.Color("done")) end
    b.name:SetShown(db.showName)
    if db.showName then b.name:SetText((UnitName(unit))) end
    b.absorb:SetShown(db.showAbsorb and true or false)
    if db.showAbsorb and UnitGetTotalAbsorbs then setBar(b.absorb, UnitGetTotalAbsorbs(unit), UnitHealthMax(unit)) end
    b.power:SetShown(db.showPower and true or false)
    if db.showPower then
        setBar(b.power, UnitPower(unit), UnitPowerMax(unit))
        local _, token = UnitPowerType(unit)
        local pc = token and PowerBarColor and PowerBarColor[token]
        local UF = CW.Modules.Get("UnitFrames") -- the mana colour is the unit frames' option
        local mc = token == "MANA" and UF and UF.db and UF.db.manaColor
        if mc then b.power:SetStatusBarColor(mc[1], mc[2], mc[3])
        elseif pc then b.power:SetStatusBarColor(pc.r, pc.g, pc.b) else b.power:SetStatusBarColor(Theme.Color("rested")) end
    end
    if db.healthText == "percent" and UnitHealthPercent then
        pcall(b.hp.SetFormattedText, b.hp, "%.0f%%", UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100))
    else
        b.hp:SetText("")
    end
    local dead, off = UnitIsDead(unit), not UnitIsConnected(unit)
    b.status:SetText(dead and L["Dead"] or (off and L["Offline"] or ""))
    pcall(function()
        local i = GetRaidTargetIndex(unit)
        if i then SetRaidTargetIconTexture(b.raid, i); b.raid:Show() else b.raid:Hide() end
    end)
    updateRole(b, db)
    -- a thin red border while the member is in combat
    pcall(b.SetBackdropBorderColor, b, Theme.Color((UnitAffectingCombat and UnitAffectingCombat(unit)) and "remaining" or "border"))
end

function R:Update(unit)
    local b = byUnit[unit]
    if b then self:UpdateButton(b) end
end

--- Draw one button (called by the template's OnLoad, also for buttons the game creates in combat). The unit comes later, from the header.
local function style(b)
    if b.twStyled then return end
    b.twStyled = true
    if _G.ClickCastFrames then _G.ClickCastFrames[b] = true end
    Theme.ApplyBackdrop(b, "bgRow", "border")
    local lvl = b:GetFrameLevel()
    b.health = CreateFrame("StatusBar", nil, b)
    b.health:SetFrameLevel(lvl + 1)
    b.health:SetPoint("TOPLEFT", 1, -1); b.health:SetPoint("BOTTOMRIGHT", -1, 1)
    b.health:SetStatusBarTexture(Theme.BarTexture(R.db and R.db.barTexture))
    b.health:SetMinMaxValues(0, 1); b.health:SetValue(0)
    b.absorb = CreateFrame("StatusBar", nil, b.health)
    b.absorb:SetFrameLevel(lvl + 3)
    b.absorb:SetPoint("BOTTOMLEFT", 0, 0); b.absorb:SetPoint("BOTTOMRIGHT", 0, 0)
    b.absorb:SetHeight(3)
    b.absorb:SetStatusBarTexture(Theme.WHITE)
    b.absorb:SetStatusBarColor(1, 1, 1, 0.9)
    b.absorb:SetMinMaxValues(0, 1); b.absorb:SetValue(0)
    b.power = CreateFrame("StatusBar", nil, b.health)
    b.power:SetFrameLevel(lvl + 3)
    b.power:SetPoint("BOTTOMLEFT", 0, 3); b.power:SetPoint("BOTTOMRIGHT", 0, 3)
    b.power:SetHeight(4)
    b.power:SetStatusBarTexture(Theme.WHITE)
    b.power:SetMinMaxValues(0, 1); b.power:SetValue(0)
    b.texts = CreateFrame("Frame", nil, b)
    b.texts:SetFrameLevel(lvl + 6)
    b.texts:SetAllPoints(b)
    b.name = Theme.CreateFontString(b.texts, 11, "text")
    b.name:SetPoint("CENTER", b, "CENTER", 0, 3)
    b.name:SetWordWrap(false)
    b.hp = Theme.CreateFontString(b.texts, 10, "white")
    b.hp:SetPoint("BOTTOM", b, "BOTTOM", 0, 6)
    b.status = Theme.CreateFontString(b.texts, 10, "grey")
    b.status:SetPoint("BOTTOM", b, "BOTTOM", 0, 6)
    b.roleBadge = b.texts:CreateTexture(nil, "OVERLAY", nil, 3)
    b.roleBadge:SetTexture(Theme.Art.unitLevel)
    Theme.Tint(b.roleBadge, "unitLevel")
    b.roleBadge:SetSize(16, 16)
    b.roleBadge:SetPoint("TOPLEFT", b, "TOPLEFT", -3, 3)
    b.roleBadge:Hide()
    b.role = b.texts:CreateTexture(nil, "OVERLAY", nil, 5)
    b.role:SetSize(11, 11)
    b.role:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
    b.roleText = Theme.CreateFontString(b.texts, 9, "white", "OVERLAY")
    b.roleText:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
    b.raid = b.texts:CreateTexture(nil, "OVERLAY", nil, 4)
    b.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    b.raid:SetSize(14, 14)
    b.raid:SetPoint("TOPRIGHT", b, "TOPRIGHT", -1, -1)
    b.raid:Hide()
    b:SetScript("OnEnter", function(self)
        if GameTooltip and GameTooltip.SetUnit and self.unit then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); pcall(GameTooltip.SetUnit, GameTooltip, self.unit); GameTooltip:Show() end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- the header gives the button its unit through an attribute: follow it
    b:HookScript("OnAttributeChanged", function(self, name, value)
        if name ~= "unit" then return end
        if self.unit and byUnit[self.unit] == self then byUnit[self.unit] = nil end
        self.unit = type(value) == "string" and value or nil
        if self.unit then byUnit[self.unit] = self; if R.enabled then R:UpdateButton(self) end end
    end)
    local u = b:GetAttribute("unit")
    if u then b.unit = u; byUnit[u] = b end
    btns[#btns + 1] = b
end

_G.TemperedWorksRaid_OnLoad = style

--- Dim the frames of members out of range (the unit frames' heal spell when there is one, else the game's group range).
function R:UpdateRange()
    local db = self.db
    local UF = CW.Modules.Get("UnitFrames")
    local spell = db.dimRange and UF and UF.HealSpell and UF:HealSpell()
    for _, b in ipairs(btns) do
        local unit = b.unit
        if unit and b:IsShown() and UnitExists(unit) then
            local out = false
            if db.dimRange then
                pcall(function()
                    local r
                    if spell and C_Spell and C_Spell.IsSpellInRange then r = C_Spell.IsSpellInRange(spell, unit)
                    elseif spell and IsSpellInRange then r = IsSpellInRange(spell, unit) end
                    if r == nil then r = UnitInRange(unit) end
                    out = (r == false or r == 0)
                end)
            end
            local away = UnitIsDead(unit) or not UnitIsConnected(unit)
            b:SetAlpha(away and 0.55 or (out and db.rangeAlpha / 100 or 1))
        end
    end
end

function R:UpdateAll()
    for _, b in ipairs(btns) do self:UpdateButton(b) end
    self:UpdateRange()
end

----------------------------------------------------------------------
-- The headers
----------------------------------------------------------------------
local function makeHeader(key)
    local h = CreateFrame("Frame", "TemperedWorksRaidHeader" .. key, box, "SecureGroupHeaderTemplate")
    h:SetAttribute("template", "TemperedWorksRaidUnitTemplate")
    h:SetAttribute("templateType", "Button")
    h:SetAttribute("point", "TOP")
    h:SetAttribute("sortMethod", "INDEX")
    h:SetAttribute("showSolo", false)
    h:SetAttribute("showPlayer", false)
    headers[key] = h
    return h
end

--- Describe every header from the options: which units, how they stack, how big a button is. Only out of combat (the headers are protected).
function R:Configure()
    local db = self.db
    local w, h, gap, per = db.width, db.height, db.gap, db.perColumn
    local right = db.anchor == "right"
    local size = format("self:SetWidth(%d) self:SetHeight(%d)", w, h)
    local grouped = db.showRaid and db.sortByGroup
    for _, key in ipairs({ "g1", "g2", "g3", "g4", "g5", "g6", "g7", "g8", "all", "party" }) do
        local hd = headers[key]
        hd:SetAttribute("initialConfigFunction", size)
        hd:SetAttribute("yOffset", -gap)
        hd:SetAttribute("columnSpacing", gap)
        hd:SetAttribute("unitsPerColumn", per)
        hd:SetAttribute("maxColumns", ceil(MAX_RAID_UNITS / per))
        hd:SetAttribute("columnAnchorPoint", right and "RIGHT" or "LEFT")
        hd:ClearAllPoints()
    end
    for g = 1, MAX_GROUPS do -- one header per raid group, chained side by side: an empty group leaves no column
        local hd = headers["g" .. g]
        hd:SetAttribute("showRaid", grouped and true or false)
        hd:SetAttribute("showParty", false)
        hd:SetAttribute("groupFilter", tostring(g))
        hd:SetAttribute("groupBy", nil)
        hd:SetAttribute("maxColumns", 1)
        hd:SetAttribute("unitsPerColumn", 5)
        if g == 1 then
            if right then hd:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, 0) else hd:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0) end
        elseif right then
            hd:SetPoint("TOPRIGHT", headers["g" .. (g - 1)], "TOPLEFT", -gap, 0)
        else
            hd:SetPoint("TOPLEFT", headers["g" .. (g - 1)], "TOPRIGHT", gap, 0)
        end
        hd:SetShown(grouped and true or false)
    end
    local all = headers.all
    all:SetAttribute("showRaid", (db.showRaid and not db.sortByGroup) and true or false)
    all:SetAttribute("showParty", false)
    all:SetAttribute("groupFilter", nil)
    if right then all:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, 0) else all:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0) end
    all:SetShown((db.showRaid and not db.sortByGroup) and true or false)
    local party = headers.party
    party:SetAttribute("showRaid", false)
    party:SetAttribute("showParty", db.inParty and true or false)
    party:SetAttribute("showPlayer", db.inParty and true or false)
    party:SetAttribute("maxColumns", ceil(5 / per))
    if right then party:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, 0) else party:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0) end
    party:SetShown(db.inParty and true or false)
    -- buttons that already exist keep their old size: resize them, restyle them
    local tex = Theme.BarTexture(db.barTexture)
    for _, b in ipairs(btns) do
        b:SetSize(w, h)
        b.health:SetStatusBarTexture(tex)
    end
    local cols = db.sortByGroup and MAX_GROUPS or ceil(MAX_RAID_UNITS / per)
    box:SetSize(cols * (w + gap) - gap, per * (h + gap) - gap)
    if CW.HUD.Clamp then CW.HUD.Clamp(box) end
end

local hiddenParent
local origParent = {}
local BLIZZ = { "CompactRaidFrameContainer", "CompactRaidFrameManager", "CompactPartyFrame" }

local function blizzard(hide)
    for _, name in ipairs(BLIZZ) do
        local fr = _G[name]
        if fr then
            if hide then
                if not hiddenParent then hiddenParent = CreateFrame("Frame"); hiddenParent:Hide() end
                if not origParent[fr] then origParent[fr] = fr:GetParent() end
                fr:SetParent(hiddenParent)
            elseif origParent[fr] then
                fr:SetParent(origParent[fr])
                origParent[fr] = nil
            end
        end
    end
end

--- The large party frames of the unit frames step aside when ours take the party's place.
local function tellUnitFrames()
    local UF = CW.Modules.Get("UnitFrames")
    if UF and UF.enabled and UF.OnOption then UF:OnOption() end
end

function R:Setup()
    self.pending = nil
    local db = self.db
    if not box then
        box = CW.HUD.Create("raid_frames", { w = 420, h = 200, point = "TOPLEFT", relPoint = "TOPLEFT", x = 20, y = -200, panel = false, label = L["Raid frames"] })
        box:SetFrameStrata("BACKGROUND")
        for g = 1, MAX_GROUPS do makeHeader("g" .. g) end
        makeHeader("all")
        makeHeader("party")
    end
    box:Show()
    self:Configure()
    blizzard(db.hideBlizzard)
    self:UpdateAll()
    tellUnitFrames()
end

function R:Teardown()
    self.pending = nil
    if box then
        for _, hd in pairs(headers) do hd:SetAttribute("showRaid", false); hd:SetAttribute("showParty", false); hd:SetAttribute("showPlayer", false); hd:Hide() end
        box:Hide()
    end
    blizzard(false)
    tellUnitFrames()
end

local function retryTeardown()
    if not R.enabled then
        if inCombat() then C_Timer.After(2, retryTeardown) else R:Teardown() end
    end
end

function R:OnEnable() if inCombat() then self.pending = "setup" else self:Setup() end end
function R:OnDisable()
    if box then box:Hide() end -- hiding the container hides the headers at once, even in combat
    if inCombat() then C_Timer.After(2, retryTeardown) else self:Teardown() end
end
function R:OnOption() if inCombat() then self.pending = "setup" else self:Setup() end end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_ABSORB_AMOUNT_CHANGED",
    "UNIT_NAME_UPDATE", "UNIT_CONNECTION", "UNIT_FLAGS" }) do
    R:On(ev, function(self, _, unit) if byUnit[unit] then self:Update(unit) end end)
end
R:On("GROUP_ROSTER_UPDATE", function(self) if box then self:UpdateAll() end end)
R:On("PLAYER_ROLES_ASSIGNED", function(self) self:UpdateAll() end)
R:On("RAID_TARGET_UPDATE", function(self) self:UpdateAll() end)
R:On("PLAYER_ENTERING_WORLD", function(self) if not inCombat() then self:Setup() end end)
R:On("PLAYER_REGEN_DISABLED", function(self) if box then self:UpdateAll() end end)
R:On("PLAYER_REGEN_ENABLED", function(self) if self.pending then self:Setup() end; if box then self:UpdateAll() end end)
R:Every(0.5, function(self) if box then self:UpdateRange() end end)
