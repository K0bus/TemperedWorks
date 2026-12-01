local ADDON_NAME, CW = ...
local L = CW.L

-- Raid frames: the compact version of the unit frames. Plain rectangles in the same forge style (health bar, name, role, raid marker,
-- range dimming), for the 40 raid members and, if chosen, for a party of five in place of the large party frames. Every button is a secure
-- unit button of a fixed unit (raid1..raid40, or player and party1..party4): it follows its unit by itself, in combat too. Which set is
-- on screen is decided by the game (a visibility state driver on two containers), so a roster change in combat needs no addon work.
-- Health, name and power can be secret values: they only go to bars and texts. Frames are built and arranged out of combat only.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type, max, ceil, floor = string.format, ipairs, pairs, pcall, type, math.max, math.ceil, math.floor

local R = CW.Modules.Register("RaidFrames", {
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

local PARTY_SET = { "player", "party1", "party2", "party3", "party4" }
local MAX_RAID = 40
local box, raidBox, partyBox
local btns, byUnit = {}, {}   -- every button, and unit token -> button
local ROLE_ATLAS = { TANK = "roleicon-tiny-tank", HEALER = "roleicon-tiny-healer", DAMAGER = "roleicon-tiny-dps" }
local ROLE_SHEET_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
local ROLE_SHEET = { TANK = { 0, 19 / 64, 22 / 64, 41 / 64 }, HEALER = { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, DAMAGER = { 20 / 64, 39 / 64, 22 / 64, 41 / 64 } }
local ROLE_LETTER = { TANK = "T", HEALER = "H", DAMAGER = "D" }

local function inCombat() return InCombatLockdown and InCombatLockdown() end

----------------------------------------------------------------------
-- One compact frame
----------------------------------------------------------------------
local function build(unit, parent)
    local b = CreateFrame("Button", nil, parent, "SecureUnitButtonTemplate,BackdropTemplate")
    b:SetAttribute("unit", unit)
    b:SetAttribute("type1", "target"); b:SetAttribute("type2", "togglemenu")
    b:SetAttribute("*type1", "target"); b:SetAttribute("*type2", "togglemenu") -- see UnitFrames: the game's click bindings take the plain clicks
    b:RegisterForClicks("AnyUp")
    b:EnableMouse(true)
    if _G.ClickCastFrames then _G.ClickCastFrames[b] = true end
    b.unit = unit
    Theme.ApplyBackdrop(b, "bgRow", "border")
    local lvl = b:GetFrameLevel()
    b.health = CreateFrame("StatusBar", nil, b)
    b.health:SetFrameLevel(lvl + 1)
    b.health:SetPoint("TOPLEFT", 1, -1); b.health:SetPoint("BOTTOMRIGHT", -1, 1)
    b.health:SetStatusBarTexture(Theme.BarTexture("gloss"))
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
    b.roleBadge:SetSize(16, 16)
    b.roleBadge:SetPoint("TOPLEFT", b, "TOPLEFT", -3, 3)
    b.roleBadge:Hide()
    b.role = b.texts:CreateTexture(nil, "OVERLAY", nil, 5)
    b.role:SetSize(11, 11)
    b.role:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
    b.roleText = Theme.CreateFontString(b.texts, 9, "white", "OVERLAY")
    b.roleText:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
    b.raid = b.texts:CreateTexture(nil, "OVERLAY", nil, 4)
    b.raid:SetSize(14, 14)
    b.raid:SetPoint("TOPRIGHT", b, "TOPRIGHT", -1, -1)
    b.raid:Hide()
    b:SetScript("OnEnter", function(self)
        if GameTooltip and GameTooltip.SetUnit then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); pcall(GameTooltip.SetUnit, GameTooltip, self.unit); GameTooltip:Show() end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    btns[#btns + 1] = b
    byUnit[unit] = b
    return b
end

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
    if db.showRole and UnitGroupRolesAssigned then
        local ok, r = pcall(function() local v = UnitGroupRolesAssigned(b.unit); return ROLE_ATLAS[v] and v or nil end)
        role = ok and r or nil
    end
    if not (role and ROLE_ATLAS[role]) then b.role:Hide(); b.roleBadge:Hide(); b.roleText:SetText(""); return end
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

function R:Update(unit)
    local b = byUnit[unit]
    if not (b and UnitExists(unit)) then return end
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
end

--- Dim the frames of members out of range (the unit frames' heal spell when there is one, else the game's group range).
function R:UpdateRange()
    local db = self.db
    local UF = CW.Modules.Get("UnitFrames")
    local spell = db.dimRange and UF and UF.HealSpell and UF:HealSpell()
    for _, b in ipairs(btns) do
        if b:IsShown() and UnitExists(b.unit) then
            local out = false
            if db.dimRange then
                pcall(function()
                    local r
                    if spell and C_Spell and C_Spell.IsSpellInRange then r = C_Spell.IsSpellInRange(spell, b.unit)
                    elseif spell and IsSpellInRange then r = IsSpellInRange(spell, b.unit) end
                    if r == nil then r = UnitInRange(b.unit) end
                    out = (r == false or r == 0)
                end)
            end
            local away = UnitIsDead(b.unit) or not UnitIsConnected(b.unit)
            b:SetAlpha(away and 0.55 or (out and db.rangeAlpha / 100 or 1))
        end
    end
end

function R:UpdateAll()
    for _, b in ipairs(btns) do self:Update(b.unit) end
    self:UpdateRange()
end

----------------------------------------------------------------------
-- Layout, visibility, the game's frames
----------------------------------------------------------------------
local slots = {} -- the 40 raid buttons: slot k shows whichever raid member is k-th in the arrangement

local function put(b, parent, db, col, row)
    local x, y = col * (db.width + db.gap), row * (db.height + db.gap)
    b:ClearAllPoints()
    if db.anchor == "right" then b:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -x, -y) else b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y) end
end

--- Give each slot its raid member and its place: by group (one column per group of five, in group order) or in roster order. Changing a
--- secure button's unit or place is only possible out of combat; in combat this waits for the end of the fight.
function R:SortRaid()
    if inCombat() then self.pending = self.pending or "sort" return end
    local db = self.db
    local n = (IsInRaid and IsInRaid() and GetNumGroupMembers) and GetNumGroupMembers() or 0
    local members = {}
    for i = 1, n do
        local _, _, sub = GetRaidRosterInfo(i)
        members[#members + 1] = { i = i, sub = tonumber(sub) or 1 }
    end
    if db.sortByGroup then table.sort(members, function(a, c) if a.sub ~= c.sub then return a.sub < c.sub end return a.i < c.i end) end
    for i = 1, MAX_RAID do byUnit["raid" .. i] = nil end
    local per, col, row, last = db.perColumn, 0, 0, nil
    for k, m in ipairs(members) do
        local b = slots[k]
        local unit = "raid" .. m.i
        b:SetAttribute("unit", unit); b.unit = unit; byUnit[unit] = b
        if db.sortByGroup then
            if last and m.sub ~= last then col, row = col + 1, 0 end
            last = m.sub
            if row >= per then col, row = col + 1, 0 end
        else
            col, row = floor((k - 1) / per), (k - 1) % per
        end
        put(b, raidBox, db, col, row)
        row = row + 1
    end
    for k = n + 1, MAX_RAID do -- the unused slots point at units that do not exist: the game hides them
        local b = slots[k]
        local unit = "raid" .. k
        b:SetAttribute("unit", unit); b.unit = unit; byUnit[unit] = b
        b:SetSize(db.width, db.height)
        put(b, raidBox, db, 0, 0)
    end
    for k = 1, n do slots[k]:SetSize(db.width, db.height) end
end

function R:Layout()
    local db = self.db
    for i, u in ipairs(PARTY_SET) do
        local b = byUnit[u]
        b:SetSize(db.width, db.height)
        put(b, partyBox, db, floor((i - 1) / db.perColumn), (i - 1) % db.perColumn)
    end
    self:SortRaid()
    local tex = Theme.BarTexture(db.barTexture)
    for _, b in ipairs(btns) do b.health:SetStatusBarTexture(tex) end
    local cols = db.sortByGroup and 8 or ceil(MAX_RAID / db.perColumn)
    box:SetSize(cols * (db.width + db.gap) - db.gap, db.perColumn * (db.height + db.gap) - db.gap)
    if CW.HUD.Clamp then CW.HUD.Clamp(box) end
end

local function driver(frame, on, cond)
    if not RegisterStateDriver then frame:SetShown(on and true or false) return end
    UnregisterStateDriver(frame, "visibility")
    if on then RegisterStateDriver(frame, "visibility", cond) else frame:Hide() end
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
        raidBox = CreateFrame("Frame", nil, box)
        raidBox:SetAllPoints(box)
        partyBox = CreateFrame("Frame", nil, box)
        partyBox:SetAllPoints(box)
        for i = 1, MAX_RAID do slots[i] = build("raid" .. i, raidBox) end
        for _, u in ipairs(PARTY_SET) do build(u, partyBox) end
        for _, b in ipairs(btns) do RegisterUnitWatch(b) end
    end
    box:Show()
    self:Layout()
    driver(raidBox, db.showRaid, "[group:raid] show; hide")
    driver(partyBox, db.inParty, "[group:raid] hide; [group:party] show; hide")
    blizzard(db.hideBlizzard)
    self:UpdateAll()
    tellUnitFrames()
end

function R:Teardown()
    self.pending = nil
    if box then
        driver(raidBox, false)
        driver(partyBox, false)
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
    if box then box:Hide() end -- hiding the container hides the secure buttons at once, even in combat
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
R:On("GROUP_ROSTER_UPDATE", function(self) if box then self:SortRaid(); self:UpdateAll() end end)
R:On("PLAYER_ROLES_ASSIGNED", function(self) self:UpdateAll() end)
R:On("RAID_TARGET_UPDATE", function(self) self:UpdateAll() end)
R:On("PLAYER_ENTERING_WORLD", function(self) if not inCombat() then self:Setup() end end)
R:On("PLAYER_REGEN_ENABLED", function(self)
    local p = self.pending
    if p == "setup" then self:Setup() elseif p == "sort" then self.pending = nil; self:SortRaid(); self:UpdateAll() end
end)
R:Every(0.5, function(self) if box then self:UpdateRange() end end)
