local ADDON_NAME, CW = ...
local L = CW.L

-- Raid frames: the compact version of the unit frames. Plain rectangles in the same forge style (health bar, name, role, raid marker,
-- range dimming, buff and debuff icons), for the raid and, if chosen, for a party of five in place of the large party frames. The frames come from secure group
-- headers (SecureGroupHeaderTemplate): the game itself creates, fills, sorts and moves them as the roster changes, in combat too, one
-- header per raid group (a column each) or one for everybody, plus one for a party. Our code only describes the headers out of combat and
-- draws each button (UI\RaidTemplate.xml calls TemperedWorksRaid_OnLoad). Health, name and power can be secret values: they only go to
-- bars and texts.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type, max, ceil, floor = string.format, ipairs, pairs, pcall, type, math.max, math.ceil, math.floor

local PILE_CHOICES = { { "show", L["Show"] }, { "stack", L["Pile up"] }, { "hide", L["Hide"] } }
local POSITIONS = { { "topleft", L["Top left"] }, { "topright", L["Top right"] }, { "bottomleft", L["Bottom left"] }, { "bottomright", L["Bottom right"] }, { "center", L["Center"] } }

-- A part of the unit frames module (switch `raid`), merged from the former RaidFrames module (Migrations step 11 moves its settings).
-- Its settings live in the unit frames' db under "raid" + the old key (raidWidth...); R.db is a view with the old names.
local U = CW.Modules.Get("UnitFrames")
local R = U:Part("raid")
U.raidPart = R
local KEYS = {}
local RAW_DEFAULTS = { showRaid = true, inParty = false, width = 84, height = 38, perColumn = 5, gap = 2, showName = true, showRole = true, showPower = false,
        showAbsorb = true, barTexture = "gloss", sortByGroup = true, sortRole = true, anchor = "left", healthText = "none", classColor = true, dimRange = true, rangeAlpha = 45, hideBlizzard = true,
        buffs = "mine", buffPos = "topright", buffCount = 3, debuffs = "all", debuffPos = "bottomleft", debuffCount = 3, auraSize = 14, auraTimer = false,
        smallLayout = true, smallMax = 5, smallWidth = 150, smallHeight = 48, smallAuraSize = 18, tooltip = "default",
        totems = "stack", groupAuras = "stack" }
for k, v in pairs(RAW_DEFAULTS) do
    local nk = "raid" .. k:sub(1, 1):upper() .. k:sub(2)
    KEYS[k] = nk
    U.def.defaults[nk] = v
end
U.def.defaults.raid = false
R.db = setmetatable({}, {
    __index = function(_, k) local d = U.db; if d then return d[KEYS[k] or k] end end,
    __newindex = function(_, k, v) U.db[KEYS[k] or k] = v end,
})
local KEYS_SET = {}
for _, nk in pairs(KEYS) do KEYS_SET[nk] = true end
--- Pure: the unit frames' key of a raid frames setting (exposed for the migration test).
function R.Key(k) return KEYS[k] end

local OPTIONS = {
        { key = "raidShowRaid", basic = true, group = L["Raid layout"], type = "check", label = L["Show in a raid"], hint = L["Shown while you are in a raid. Drag them while the game's Edit Mode is open."] },
        { key = "raidInParty", basic = true, group = L["Raid layout"], type = "check", label = L["Use them in a party too"], hint = L["In a party of five the compact frames replace the large party frames of the unit frames."] },
        { key = "raidSortByGroup", basic = true, group = L["Raid layout"], type = "check", label = L["One column per raid group"], hint = L["In a raid, each group of five gets its own column, groups in order. Otherwise the members follow the raid list. Out of combat only: the game does not let addons move these frames in a fight, so a change waits for its end."] },
        { key = "raidSortRole", basic = true, group = L["Raid layout"], type = "check", label = L["Sort by role: tanks, healers, damage"],
          hint = L["In each column (or in the whole block), the tanks come first, then the healers, then the damage dealers. Otherwise the members keep the group order. Out of combat only, like the other layout options."] },
        { key = "raidAnchor", basic = true, group = L["Raid layout"], type = "choice", choices = { { "left", L["Left"] }, { "right", L["Right"] } }, label = L["Anchor side"], hint = L["The frames line up against the left or the right edge of the block, so columns that appear or vanish grow away from that edge."] },
        { key = "raidTooltip", basic = true, group = L["Raid layout"], type = "choice", choices = { { "default", L["Usual place"] }, { "frame", L["Beside the frame"] }, { "ooc", L["Usual place, out of combat"] }, { "none", L["Never"] } },
          label = L["Unit tooltip"], hint = L["Where the member's tooltip appears on hover: at the usual place of the game's tooltips (the anchor of the Tooltip module included), beside the frame, only out of combat, or never."] },
        { key = "raidWidth", group = L["Raid layout"], type = "number", min = 50, max = 160, step = 2, label = L["Width"], hint = L["Width of one frame, in pixels."] },
        { key = "raidHeight", group = L["Raid layout"], type = "number", min = 20, max = 70, step = 2, label = L["Height"], hint = L["Height of one frame, in pixels."] },
        { key = "raidPerColumn", group = L["Raid layout"], type = "number", min = 1, max = 10, step = 1, label = L["Frames per column"], hint = L["How many frames before the next column starts. 5 gives one column per group of five."] },
        { key = "raidGap", group = L["Raid layout"], type = "number", min = 0, max = 8, step = 1, label = L["Gap"], hint = L["Space between frames, in pixels."] },
        { key = "raidSmallLayout", basic = true, group = L["Small group"], type = "check", label = L["Larger frames in a small group"],
          hint = L["With few members (your party, a small raid) the frames take the size below: longer, thicker bars. The switch waits for the end of a fight: the game does not let addons resize these frames in combat."] },
        { key = "raidSmallMax", group = L["Small group"], type = "number", min = 2, max = 15, step = 1, label = L["Up to (members)"], hint = L["The larger size is used while the group has at most this many members, you included."] },
        { key = "raidSmallWidth", group = L["Small group"], type = "number", min = 60, max = 260, step = 2, label = L["Width"], hint = L["Width of one frame, in pixels."] },
        { key = "raidSmallHeight", group = L["Small group"], type = "number", min = 20, max = 90, step = 2, label = L["Height"], hint = L["Height of one frame, in pixels."] },
        { key = "raidSmallAuraSize", group = L["Small group"], type = "number", min = 8, max = 32, step = 1, label = L["Icon size"], hint = L["Size of the buff and debuff icons, in pixels."] },
        { key = "raidShowName", basic = true, group = L["Raid bars and text"], type = "check", label = L["Name"], hint = L["The member's name on the bar."] },
        { key = "raidShowRole", basic = true, group = L["Raid bars and text"], type = "check", label = L["Group role"], hint = L["A small round capsule with the role (tank, healer, damage) at the left of the frame."] },
        { key = "raidHealthText", group = L["Raid bars and text"], type = "choice", choices = { { "none", L["None"] }, { "percent", L["Percent"] } }, label = L["Health text"], hint = L["What is written on the health bar."] },
        { key = "raidShowPower", group = L["Raid bars and text"], type = "check", label = L["Power bar"], hint = L["A thin bar under the health: mana, rage, energy."] },
        { key = "raidShowAbsorb", group = L["Raid bars and text"], type = "check", label = L["Absorb bar"], hint = L["A thin bar for the shields on the unit."] },
        { key = "raidBarTexture", basic = true, group = L["Raid bars and text"], type = "texture", default = "gloss", label = L["Bar texture"], hint = L["The look of the health bars: flat, glossy, smooth, glass, striped or brushed."] },
        { key = "raidClassColor", group = L["Raid bars and text"], type = "check", label = L["Class colours"], hint = L["Colours the health bars by class."] },
        { key = "raidBuffs", basic = true, group = L["Raid auras"], type = "choice", choices = { { "none", L["None"] }, { "mine", L["Cast by you"] }, { "raid", L["For the raid"] }, { "all", L["All"] } },
          label = L["Buffs"], hint = L["Which buffs each frame shows: none, the ones you cast (heals over time, shields), the ones the game picks for raid frames, or all of them."] },
        { key = "raidBuffPos", group = L["Raid auras"], type = "choice", choices = POSITIONS, label = L["Buff position"], hint = L["Where the buff icons sit on the frame."] },
        { key = "raidBuffCount", group = L["Raid auras"], type = "number", min = 1, max = 6, step = 1, label = L["Buffs shown"], hint = L["How many buff icons a frame shows at most."] },
        { key = "raidDebuffs", basic = true, group = L["Raid auras"], type = "choice", choices = { { "none", L["None"] }, { "dispel", L["You can dispel"] }, { "all", L["All"] } },
          label = L["Debuffs"], hint = L["Which debuffs each frame shows: none, only the ones you can dispel, or all of them."] },
        { key = "raidDebuffPos", group = L["Raid auras"], type = "choice", choices = POSITIONS, label = L["Debuff position"], hint = L["Where the debuff icons sit on the frame."] },
        { key = "raidDebuffCount", group = L["Raid auras"], type = "number", min = 1, max = 6, step = 1, label = L["Debuffs shown"], hint = L["How many debuff icons a frame shows at most."] },
        { key = "raidAuraSize", group = L["Raid auras"], type = "number", min = 8, max = 28, step = 1, label = L["Icon size"], hint = L["Size of the buff and debuff icons, in pixels."] },
        { key = "raidAuraTimer", group = L["Raid auras"], type = "check", label = L["Timer numbers"], hint = L["The time left written on each icon. The cooldown spiral shows it anyway."] },
        { key = "raidTotems", basic = true, group = L["Raid auras"], type = "choice", choices = PILE_CHOICES, label = L["Shaman totems"],
          hint = L["The buffs of the shaman totems (Strength of Earth, Mana Spring, Windfury...): shown like the other buffs, piled into one small stack after them, or hidden."] },
        { key = "raidGroupAuras", basic = true, group = L["Raid auras"], type = "choice", choices = PILE_CHOICES, label = L["Group auras"],
          hint = L["The auras a paladin, hunter, druid or warlock pet spreads to the whole group (Devotion Aura, Trueshot Aura, Blood Pact...): shown, piled with the totems, or hidden."] },
        { key = "raidDimRange", basic = true, group = L["Raid range"], type = "check", label = L["Dim members out of range"], hint = L["Like the party frames: a member in another zone is out of range, otherwise the healing spell of the unit frames' range option counts, else the game's group range (about 40 yards)."] },
        { key = "raidRangeAlpha", group = L["Raid range"], type = "number", min = 10, max = 90, step = 5, label = L["Out of range opacity (%)"], hint = L["How visible the frame of a member out of range stays."] },
        { key = "raidHideBlizzard", basic = true, group = L["Game frames"], type = "check", label = L["Hide the game's raid frames"], hint = L["Moves the game's own raid and party frames out of sight (and puts them back when this is off)."] },
}
-- the switch, on the main page under the frames list
for i, o in ipairs(U.def.options) do
    if o.key == "showParty" then
        table.insert(U.def.options, i + 1, { key = "raid", basic = true, group = L["Frames"], type = "check", label = L["Raid frames"],
            hint = L["Compact frames for the raid (and for your party if you prefer): a health bar, name, role, auras and range per member. Set them on the Raid frames page."] })
        break
    end
end
for _, o in ipairs(OPTIONS) do U.def.options[#U.def.options + 1] = o end

local MAX_GROUPS, MAX_RAID_UNITS = 8, 40
local box, pbox              -- the two movable blocks: the raid (raid_frames) and the party (party_frames), each with its own saved place
local headers = {}            -- "g1".."g8" (one per raid group), "all" (everybody in one block), "party"
local btns, byUnit = {}, {}   -- every button the headers made, and unit token -> button
local ROLE_ATLAS = { TANK = "roleicon-tiny-tank", HEALER = "roleicon-tiny-healer", DAMAGER = "roleicon-tiny-dps" }
local ROLE_SHEET_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
local ROLE_SHEET = { TANK = { 0, 19 / 64, 22 / 64, 41 / 64 }, HEALER = { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, DAMAGER = { 20 / 64, 39 / 64, 22 / 64, 41 / 64 } }

local function inCombat() return InCombatLockdown and InCombatLockdown() end

--- Pure: does a group of `n` members get the small group size with the options `db`?
function R.IsSmall(db, n)
    return (db.smallLayout and type(n) == "number" and n > 0 and n <= db.smallMax) and true or false
end

--- Pure: frame width, height and aura icon size for the options `db`, small group or not.
function R.Dims(db, small)
    if small then return db.smallWidth, db.smallHeight, db.smallAuraSize end
    return db.width, db.height, db.auraSize
end

--- Pure: is this button one of the party header's? Only a party (the group:party mode) gets the small size: a raid keeps the
--- raid size even when it holds five or fewer members (a raid waiting for players, a raid of five).
local function isPartyButton(b)
    return headers and headers.party ~= nil and b.GetParent and b:GetParent() == headers.party
end
R.IsPartyButton = isPartyButton

--- Members in the group, you included (1 alone).
local function groupSize()
    local ok, n = pcall(function() return GetNumGroupMembers and GetNumGroupMembers() or 0 end)
    n = ok and n or 0
    return max(n, 1)
end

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

local function updateRole(b, db, sampleRole)
    local role
    if sampleRole then -- the simulated frames of the settings editor
        role = db.showRole and sampleRole or nil
    elseif db.showRole and UnitGroupRolesAssigned and b.unit then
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
    if db.showName then Theme.SetName(b.name, (UnitName(unit))) end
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

----------------------------------------------------------------------
-- Auras: the game's own aura display (CW.AuraGroup, an AuraContainer) per frame, so the icons keep updating in combat and in
-- instances, where addon code cannot read other units' auras. Our code only says which unit, which filter, how many, how big, where.
----------------------------------------------------------------------
local BUFF_FILTER, DEBUFF_FILTER = U.BUFF_FILTER, U.DEBUFF_FILTER

-- Buffs that every member wears at once, noise on a raid frame: the spell ids of the aura each one puts on the members (classic ranks,
-- then the later ones; an id this client does not have just never matches). From memory, not checked in the client: `/tw uf raidauras`
-- lists the spell ids on your friendly target, so a missing one can be added here.
R.TOTEM_IDS = {
    8076, 8162, 8163, 10441, 25362, 25527,                     -- Strength of Earth
    8072, 8156, 8157, 10403, 10404, 10405, 25506, 25507,       -- Stoneskin
    8836, 10626, 25360, 25359,                                 -- Grace of Air
    5677, 10491, 10493, 10494, 25569,                          -- Mana Spring
    5672, 6371, 6372, 10460, 10461, 25566,                     -- Healing Stream
    8516, 10608, 10610, 25583, 25584,                          -- Windfury Totem
    8185, 10534, 10535, 25562,                                 -- Fire Resistance
    8182, 10476, 10477, 25559,                                 -- Frost Resistance
    10596, 10598, 10599, 25573, 25574,                         -- Nature Resistance
    15108, 15109, 15110, 25576,                                -- Windwall
    8178, 25909, 2895, 30708,                                  -- Grounding, Tranquil Air, Wrath of Air, Totem of Wrath
    16191, 17355, 17360, 39609,                                -- Mana Tide
}
R.GROUP_AURA_IDS = {
    465, 10290, 643, 10291, 1032, 10292, 10293, 27149,         -- Devotion Aura
    7294, 10298, 10299, 10300, 10301, 27150,                   -- Retribution Aura
    19746, 20218, 32223,                                       -- Concentration, Sanctity, Crusader Aura
    19876, 19895, 19896, 27151, 19888, 19897, 19898, 27152,    -- Shadow and Frost Resistance Aura
    19891, 19899, 19900, 27153,                                -- Fire Resistance Aura
    19506, 20905, 20906, 27066,                                -- Trueshot Aura
    24932, 24907, 34123,                                       -- Leader of the Pack, Moonkin Aura, Tree of Life
    6307, 7804, 7805, 11766, 11767, 27268,                     -- Blood Pact (imp)
}

--- Pure: the spell id sets the buff strip leaves out and the ones it piles, for the options `db`: exclude, pile (maps id -> true, or nil
--- when empty). A category shown normally is in neither.
function R.PileSets(db)
    local exclude, pile
    for _, c in ipairs({ { db.totems, R.TOTEM_IDS }, { db.groupAuras, R.GROUP_AURA_IDS } }) do
        local mode = c[1]
        if mode == "stack" or mode == "hide" then
            exclude = exclude or {}
            for _, id in ipairs(c[2]) do exclude[id] = true end
            if mode == "stack" then
                pile = pile or {}
                for _, id in ipairs(c[2]) do pile[id] = true end
            end
        end
    end
    return exclude, pile
end

local PILE_MAX = 5
--- Pure: the offset between two icons of the pile (they overlap: each one shows a sliver of the one below) and the room it takes.
function R.PileStep(size) return max(3, floor(size / 4)) end
function R.PileWidth(size) return size + (PILE_MAX - 1) * R.PileStep(size) end

local CORNER = { topleft = "TOPLEFT", topright = "TOPRIGHT", bottomleft = "BOTTOMLEFT", bottomright = "BOTTOMRIGHT", center = "CENTER" }

--- Pure: the anchor point and offsets of an icon strip at `pos` (the strip stays 2 px inside the frame; at the bottom it stays over the
--- absorb line). Exposed for the tests.
function R.AuraAnchor(pos)
    local p = CORNER[pos] or "TOPRIGHT"
    local x = p:find("LEFT", 1, true) and 2 or (p:find("RIGHT", 1, true) and -2 or 0)
    local y = p:find("TOP", 1, true) and -2 or (p:find("BOTTOM", 1, true) and 4 or 0)
    return p, x, y
end

--- Pure: where a strip at `pos` starts its icons and which way it grows (x: 1 right, -1 left; y: 1 up, -1 down). A strip in a right
--- corner fills from the right edge leftwards, at the bottom upwards; the centre one starts at its left.
function R.StripFlow(pos)
    local p = CORNER[pos] or "TOPRIGHT"
    if p == "CENTER" then return "LEFT", 1, -1 end
    return p, p:find("RIGHT", 1, true) and -1 or 1, p:find("BOTTOM", 1, true) and 1 or -1
end

local function placeStrip(b, c, pos, count, size, extra)
    if not c then return end
    local p, x, y = R.AuraAnchor(pos)
    local start, gx, gy = R.StripFlow(pos)
    local width = count * (size + 1) - 1 + (extra or 0)
    pcall(function()
        c:ClearAllPoints()
        c:SetSize(width, size)
        c:SetPoint(p, b, p, x, y)
    end)
    -- the container's flow layout (as oUF sets it): icons start at the strip's own corner and grow inwards
    pcall(c.SetFlowLayoutAnchorPoint, c, start)
    pcall(c.SetFlowLayoutGrowthDirection, c, gx, gy)
    pcall(c.SetFlowLayoutMaximumLineSize, c, width)
end

--- The raid marker steps to the top centre when buffs or debuffs take its top right corner.
local function placeMarker(b, db)
    local taken = (BUFF_FILTER[db.buffs] and db.buffPos == "topright") or (DEBUFF_FILTER[db.debuffs] and db.debuffPos == "topright")
    b.raid:ClearAllPoints()
    if taken then b.raid:SetPoint("TOP", b, "TOP", 0, -1) else b.raid:SetPoint("TOPRIGHT", b, "TOPRIGHT", -1, -1) end
end

--- Create (once) and describe the two icon strips of a frame from the options. Safe in combat: none of this is a secure frame.
local function layoutAuras(b)
    local db = R.db
    if not db then return end
    local lvl = b:GetFrameLevel()
    local _, _, size = R.Dims(db, R.small and isPartyButton(b))
    local style = { timer = db.auraTimer and true or false, timerSize = math.max(7, floor(size * 0.55)), stackSize = math.max(8, floor(size * 0.65)) }
    for _, k in ipairs({ "buff", "debuff" }) do
        local filter = (k == "buff" and BUFF_FILTER or DEBUFF_FILTER)[db[k .. "s"]]
        local key = k .. "C"
        if filter and not b[key] then
            b[key] = CW.AuraGroup(b, b.unit or "player", filter, { max = db[k .. "Count"], size = size, gap = 1, style = style,
                border = k == "debuff" and { 0.8, 0.2, 0.2 } or { 0.35, 0.35, 0.35 } })
            if b[key] then pcall(b[key].SetFrameLevel, b[key], lvl + 4) end -- over the bars, under the name and role
        end
        local c = b[key]
        if c then
            if filter then
                local extra
                if k == "buff" then
                    -- totems and group auras: out of the buff list, and piled in a second group after it (or not shown at all)
                    local exclude, pile = R.PileSets(db)
                    CW.AuraGroupSet(c, { filter = filter, max = db.buffCount, size = size, gap = 1, style = style,
                        candidates = exclude and { excludeSpellIDs = exclude } or {} })
                    if pile and CW.AuraGroupAdd(c, "pile", { border = { Theme.Color("gold") } }) then
                        CW.AuraGroupSetExtra(c, "pile", { enabled = true, filter = filter, max = PILE_MAX, candidates = { includeSpellIDs = pile },
                            spacing = R.PileStep(size) - size, groupSpacing = 2 })
                        extra = 2 + R.PileWidth(size)
                    else
                        CW.AuraGroupSetExtra(c, "pile", { enabled = false })
                    end
                else
                    CW.AuraGroupSet(c, { filter = filter, max = db.debuffCount, size = size, gap = 1, style = style })
                end
                placeStrip(b, c, db[k .. "Pos"], db[k .. "Count"], size, extra)
            end
            pcall(c.SetShown, c, (filter and b.unit) and true or false)
        end
    end
    placeMarker(b, db)
end

--- Rebuild the icons of a frame from the unit's current auras (see CW.AuraGroupRefresh: the game's container goes stale otherwise).
local function refreshAuras(b)
    if b and b.unit then CW.AuraGroupRefresh(b.buffC); CW.AuraGroupRefresh(b.debuffC); CW.AuraGroupRefresh(b.dispel) end
end

--- The dispel outline of a frame, from the unit frames' option (shared by every frame).
local function dispelOptions()
    local d = U.db
    return { mode = d and d.dispelOutline or "dispel", look = "border", thickness = d and d.dispelThickness or 2, level = 5 }
end

function R:RefreshAuras()
    for _, b in ipairs(btns) do refreshAuras(b) end
end

--- The strips follow the unit the header gives the button. The same token can now name another member (the header reshuffled its
--- buttons): SetUnit does nothing then, so the icons are rebuilt every time.
local function auraUnit(b)
    for _, key in ipairs({ "buffC", "debuffC" }) do
        local c = b[key]
        if c then
            if b.unit then pcall(c.SetUnit, c, b.unit); CW.AuraGroupRefresh(c) end
            local db = R.db
            local filter = db and (key == "buffC" and BUFF_FILTER[db.buffs] or key == "debuffC" and DEBUFF_FILTER[db.debuffs])
            pcall(c.SetShown, c, (filter and b.unit) and true or false)
        end
    end
    if b.dispel and b.unit then pcall(b.dispel.SetUnit, b.dispel, b.unit); CW.AuraGroupRefresh(b.dispel) end
end

--- Draw one button (called by the template's OnLoad, also for buttons the game creates in combat). The unit comes later, from the header.
--- Draw one button. `preview`: a simulated frame of the settings editor (a plain frame: no unit, no click, not listed).
local function style(b, preview)
    if b.twStyled then return end
    b.twStyled = true
    if _G.ClickCastFrames and not preview then _G.ClickCastFrames[b] = true end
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
    Theme.HideWhenEmpty(b.absorb)
    b.power = CreateFrame("StatusBar", nil, b.health)
    b.power:SetFrameLevel(lvl + 3)
    b.power:SetPoint("BOTTOMLEFT", 0, 3); b.power:SetPoint("BOTTOMRIGHT", 0, 3)
    b.power:SetHeight(4)
    b.power:SetStatusBarTexture(Theme.WHITE)
    b.power:SetMinMaxValues(0, 1); b.power:SetValue(0)
    b.texts = CreateFrame("Frame", nil, b)
    b.texts:SetFrameLevel(lvl + 6)
    b.texts:SetAllPoints(b)
    b.name = Theme.CreateNameString(b.texts, 11, "text")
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
    if preview then return b end
    b:SetScript("OnEnter", function(self)
        if not (GameTooltip and GameTooltip.SetUnit and self.unit) then return end
        local mode = R.db.tooltip or "default"
        if mode == "none" or (mode == "ooc" and InCombatLockdown and InCombatLockdown()) then return end
        if mode ~= "frame" and GameTooltip_SetDefaultAnchor then GameTooltip_SetDefaultAnchor(GameTooltip, self) else GameTooltip:SetOwner(self, "ANCHOR_RIGHT") end
        pcall(GameTooltip.SetUnit, GameTooltip, self.unit); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self) if GameTooltip and GameTooltip:GetOwner() == self then GameTooltip:Hide() end end)
    -- the header gives the button its unit through an attribute: follow it
    b:HookScript("OnAttributeChanged", function(self, name, value)
        if name ~= "unit" then return end
        if self.unit and byUnit[self.unit] == self then byUnit[self.unit] = nil end
        self.unit = type(value) == "string" and value or nil
        auraUnit(self)
        if self.unit then byUnit[self.unit] = self; if R.enabled then R:UpdateButton(self) end end
    end)
    local u = b:GetAttribute("unit")
    if type(u) == "string" then b.unit = u; byUnit[u] = b end
    b.dispel = CW.DispelGlow(b, b.unit or "player", dispelOptions()) -- under the texts (level + 6), over the bars
    layoutAuras(b)
    btns[#btns + 1] = b
end

_G.TemperedWorksRaid_OnLoad = function(b) style(b) end

--- Dim the frames of members out of range: the same test as the party frames (U.OutOfRange: another zone or map, then the unit frames'
--- heal spell when there is one, else the game's group range). The player's own frame is always in range.
function R:UpdateRange()
    local db = self.db
    local spell = db.dimRange and U:HealSpell()
    local playerMap = db.dimRange and U.PlayerMap() or nil
    for _, b in ipairs(btns) do
        local unit = b.unit
        if unit and b:IsShown() and UnitExists(unit) then
            local okS, me = pcall(UnitIsUnit, unit, "player")
            local out = db.dimRange and not (okS and me == true) and U.OutOfRange(unit, spell, playerMap) or false
            local away = UnitIsDead(unit) or not UnitIsConnected(unit)
            b:SetAlpha(away and 0.55 or (out and db.rangeAlpha / 100 or 1))
            -- back in range (or back online): the game may have stopped sending this member's aura changes while away
            if not db.dimRange then
                playerMap = playerMap or U.PlayerMap()
                out = not (okS and me == true) and U.OutOfRange(unit, nil, playerMap) or false
            end
            local far = (out or not UnitIsConnected(unit)) and true or false
            if b.twFar and not far then refreshAuras(b) end
            b.twFar = far
        end
    end
end

--- A slow sweep that rebuilds a few frames' icons on each tick (every frame about every 5 s): whatever change the game's containers
--- missed does not stay on screen.
local sweep = 0
function R:SweepAuras(n)
    local count = #btns
    if count == 0 then return end
    for _ = 1, math.min(n, count) do
        sweep = sweep % count + 1
        local b = btns[sweep]
        if b:IsVisible() then refreshAuras(b) end
    end
end

function R:UpdateAll()
    for _, b in ipairs(btns) do self:UpdateButton(b) end
    self:UpdateRange()
end

----------------------------------------------------------------------
-- The headers
----------------------------------------------------------------------
local ROLE_RANK = { TANK = 1, HEALER = 2, DAMAGER = 3 }
local ROLE_ORDER = "TANK,HEALER,DAMAGER,NONE"

--- Pure: the order of `n` members with roles `roleOf(i)`, sorted by role (tank, healer, damage, none) inside each block of `per`,
--- the group order kept among equals. Returns a list: slot -> member index. Used by the settings preview; the headers sort themselves.
function R.RoleOrder(n, per, roleOf)
    local out = {}
    for start = 1, n, per do
        local block = {}
        for i = start, math.min(n, start + per - 1) do block[#block + 1] = i end
        table.sort(block, function(a, b)
            local ra, rb = ROLE_RANK[roleOf(a)] or 4, ROLE_RANK[roleOf(b)] or 4
            if ra ~= rb then return ra < rb end
            return a < b
        end)
        for _, i in ipairs(block) do out[#out + 1] = i end
    end
    return out
end

local function makeHeader(key, parent)
    local h = CreateFrame("Frame", "TemperedWorksRaidHeader" .. key, parent or box, "SecureGroupHeaderTemplate")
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
    self.small = R.IsSmall(db, groupSize())
    local w, h = R.Dims(db, false)          -- raid headers: always the raid size, whatever the member count
    local pw, ph = R.Dims(db, self.small)   -- party header: the small group size when it applies
    local gap, per = db.gap, db.perColumn
    local right = db.anchor == "right"
    -- buttons that already exist keep their old size: resize and restyle them first, so the headers lay out (and size themselves) from
    -- the new size when their attributes change below
    local tex = Theme.BarTexture(db.barTexture)
    for _, b in ipairs(btns) do
        if isPartyButton(b) then b:SetSize(pw, ph) else b:SetSize(w, h) end
        b.health:SetStatusBarTexture(tex)
        layoutAuras(b)
        if b.dispel then CW.DispelGlowSet(b.dispel, dispelOptions()) end
    end
    local size = format("self:SetWidth(%d) self:SetHeight(%d)", w, h)
    local psize = format("self:SetWidth(%d) self:SetHeight(%d)", pw, ph)
    local grouped = db.showRaid and db.sortByGroup
    for _, key in ipairs({ "g1", "g2", "g3", "g4", "g5", "g6", "g7", "g8", "all", "party" }) do
        local hd = headers[key]
        hd:SetAttribute("initialConfigFunction", key == "party" and psize or size)
        hd:SetAttribute("yOffset", -gap)
        hd:SetAttribute("columnSpacing", gap)
        hd:SetAttribute("unitsPerColumn", per)
        hd:SetAttribute("maxColumns", ceil(MAX_RAID_UNITS / per))
        hd:SetAttribute("columnAnchorPoint", right and "RIGHT" or "LEFT")
        -- by role: the header groups its units by assigned role in that order (INDEX keeps the raid order among equals)
        hd:SetAttribute("groupingOrder", db.sortRole and ROLE_ORDER or nil)
        hd:SetAttribute("groupBy", db.sortRole and "ASSIGNEDROLE" or nil)
        hd:ClearAllPoints()
    end
    for g = 1, MAX_GROUPS do -- one header per raid group, chained side by side: an empty group leaves no column
        local hd = headers["g" .. g]
        hd:SetAttribute("showRaid", grouped and true or false)
        hd:SetAttribute("showParty", false)
        hd:SetAttribute("groupFilter", tostring(g))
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
    if right then party:SetPoint("TOPRIGHT", pbox, "TOPRIGHT", 0, 0) else party:SetPoint("TOPLEFT", pbox, "TOPLEFT", 0, 0) end
    -- in a raid the party header would show your own subgroup a second time, over its group column: a secure visibility driver hides
    -- it there (it switches in combat too, when the party becomes a raid)
    if RegisterStateDriver then
        if db.inParty then RegisterStateDriver(party, "visibility", "[group:raid] hide; [group:party] show; hide")
        else UnregisterStateDriver(party, "visibility"); party:Hide() end
    else
        party:SetShown((db.inParty and not (IsInRaid and IsInRaid())) and true or false)
    end
    local cols = db.sortByGroup and MAX_GROUPS or ceil(MAX_RAID_UNITS / per)
    box:SetSize(cols * (w + gap) - gap, per * (h + gap) - gap)
    local pcols = max(1, ceil(5 / per)) -- a party: the block only as wide as its few columns
    pbox:SetSize(pcols * (pw + gap) - gap, math.min(per, 5) * (ph + gap) - gap)
    pbox:SetShown(db.inParty and true or false)
    if CW.HUD.Clamp then CW.HUD.Clamp(box); CW.HUD.Clamp(pbox) end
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
        pbox = CW.HUD.Create("party_frames", { w = 160, h = 200, point = "TOPLEFT", relPoint = "TOPLEFT", x = 20, y = -200, panel = false, label = L["Party frames"] })
        pbox:SetFrameStrata("BACKGROUND")
        makeHeader("party", pbox)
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
        if UnregisterStateDriver and headers.party then UnregisterStateDriver(headers.party, "visibility") end
        for _, hd in pairs(headers) do hd:SetAttribute("showRaid", false); hd:SetAttribute("showParty", false); hd:SetAttribute("showPlayer", false); hd:Hide() end
        box:Hide()
        if pbox then pbox:Hide() end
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
function R:OnOption(key)
    if key and not (KEYS_SET[key] or key == "manaColor" or key == "dispelOutline" or key == "dispelThickness") then return end -- a setting of the other unit frames
    if inCombat() then self.pending = "setup" else self:Setup() end
end

----------------------------------------------------------------------
-- Settings editor: simulated raid frames (same drawing code, sample members), laid out like the headers would, repainted on every
-- change and scaled down to fit the panel.
----------------------------------------------------------------------
local SAMPLE = {
    { "Brannoc", "WARRIOR", "TANK" }, { "Elowyn", "PRIEST", "HEALER" }, { "Kazrik", "ROGUE", "DAMAGER" }, { "Mirelle", "MAGE", "DAMAGER" },
    { "Tharn", "DRUID", "HEALER" }, { "Velka", "HUNTER", "DAMAGER" }, { "Ordan", "PALADIN", "TANK" }, { "Syla", "WARLOCK", "DAMAGER" },
    { "Grumak", "SHAMAN", "HEALER" }, { "Ilvane", "MAGE", "DAMAGER" },
}
local SAMPLE_HEALTH = { 100, 82, 64, 100, 45, 91, 23, 100, 70, 55 }
local SAMPLE_BUFF = { "Interface\\Icons\\Spell_Holy_Renew", "Interface\\Icons\\Spell_Nature_Rejuvenation", "Interface\\Icons\\Spell_Holy_PowerWordShield",
    "Interface\\Icons\\Spell_Nature_Regeneration", "Interface\\Icons\\Spell_Holy_WordFortitude", "Interface\\Icons\\Spell_Holy_MagicalSentry" }
local SAMPLE_DEBUFF = { "Interface\\Icons\\Spell_Shadow_ShadowWordPain", "Interface\\Icons\\Spell_Nature_Slow", "Interface\\Icons\\Spell_Shadow_CurseOfTounges",
    "Interface\\Icons\\Ability_Creature_Poison_02", "Interface\\Icons\\Spell_Frost_FrostNova", "Interface\\Icons\\Spell_Shadow_AbominationExplosion" }
local SAMPLE_PILE = { "Interface\\Icons\\Spell_Nature_EarthBindTotem", "Interface\\Icons\\Spell_Nature_ManaRegenTotem", "Interface\\Icons\\Spell_Nature_Windfury",
    "Interface\\Icons\\Spell_Holy_DevotionAura" }
local MEMBER_COUNTS = { 5, 10, 20 }
local rsample = { members = 10 }
R.sample = rsample

--- `pile`: how many piled icons (totems, group auras) follow the `n` icons, overlapping.
local function sampleStrip(b, key, list, n, pos, db, size, pile)
    pile = pile or 0
    b[key] = b[key] or {}
    local icons = b[key]
    size = size or db.auraSize
    local p, x, y = R.AuraAnchor(pos)
    local width = db[key == "sBuffs" and "buffCount" or "debuffCount"] * (size + 1) - 1
    for i = 1, 6 + PILE_MAX do
        local ic = icons[i]
        if not ic then
            ic = CreateFrame("Frame", nil, b, "BackdropTemplate")
            ic:SetFrameLevel(b:GetFrameLevel() + 4)
            Theme.ApplyBackdrop(ic, "bg", key == "sDebuffs" and "remaining" or "border")
            ic.tex = ic:CreateTexture(nil, "ARTWORK")
            ic.tex:SetPoint("TOPLEFT", 1, -1); ic.tex:SetPoint("BOTTOMRIGHT", -1, 1)
            ic.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            icons[i] = ic
        end
        local piled = i > 6 and i - 6 <= pile
        if i <= n or piled then
            ic:SetSize(size, size)
            ic:ClearAllPoints()
            -- same flow as the live strip: from its corner inwards (right corners fill leftwards), the centre strip from its left
            local start, gx = R.StripFlow(pos)
            local left = (p == "CENTER") and -width / 2 or 0
            local off = (i - 1) * (size + 1)
            if piled then off = n * (size + 1) + (n > 0 and 1 or 0) + (i - 7) * R.PileStep(size) end
            ic:SetPoint(start, b, p, x + left + gx * off, y)
            ic:SetFrameLevel(b:GetFrameLevel() + 4 + (piled and (i - 6) or 0))
            Theme.SetBorderColor(ic, piled and "gold" or (key == "sDebuffs" and "remaining" or "border"))
            ic.tex:SetTexture(piled and SAMPLE_PILE[(i - 7) % #SAMPLE_PILE + 1] or list[(i - 1) % #list + 1])
            ic:Show()
        else
            ic:Hide()
        end
    end
end

--- Paint simulated member `i` (1-based) on button `b` with the raid options `db`.
function R.PaintSample(b, i, db, small)
    local m = SAMPLE[(i - 1) % #SAMPLE + 1]
    local name, class, role = m[1], m[2], m[3]
    local hp = SAMPLE_HEALTH[(i - 1) % #SAMPLE_HEALTH + 1]
    local dead, off, out = i == 7, i == 14, (i == 4 or i == 12)
    local w, h, size = R.Dims(db, small)
    b:SetSize(w, h)
    b.health:SetStatusBarTexture(Theme.BarTexture(db.barTexture))
    b.health:SetMinMaxValues(0, 100); b.health:SetValue(dead and 0 or hp)
    local c = db.classColor and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then b.health:SetStatusBarColor(c.r, c.g, c.b) else b.health:SetStatusBarColor(Theme.Color("done")) end
    b.name:SetShown(db.showName and true or false)
    Theme.SetName(b.name, name)
    b.absorb:SetShown(db.showAbsorb and true or false)
    b.absorb:SetMinMaxValues(0, 100); b.absorb:SetValue((i % 4 == 2) and 30 or 0)
    b.power:SetShown(db.showPower and true or false)
    local token = (class == "WARRIOR") and "RAGE" or (class == "ROGUE" and "ENERGY" or "MANA")
    b.power:SetMinMaxValues(0, 100); b.power:SetValue(token == "RAGE" and 30 or 75)
    local UF = CW.Modules.Get("UnitFrames")
    local mc = token == "MANA" and UF and UF.db and UF.db.manaColor
    local pc = PowerBarColor and PowerBarColor[token]
    if mc then b.power:SetStatusBarColor(mc[1], mc[2], mc[3]) elseif pc then b.power:SetStatusBarColor(pc.r, pc.g, pc.b) else b.power:SetStatusBarColor(Theme.Color("rested")) end
    b.hp:SetText((db.healthText == "percent" and not dead and not off) and (hp .. "%") or "")
    b.status:SetText(dead and L["Dead"] or (off and L["Offline"] or ""))
    if i == 1 and SetRaidTargetIconTexture and pcall(SetRaidTargetIconTexture, b.raid, 8) then b.raid:Show() else b.raid:Hide() end
    placeMarker(b, db)
    updateRole(b, db, role)
    pcall(b.SetBackdropBorderColor, b, Theme.Color((i == 3) and "remaining" or "border"))
    local nb = BUFF_FILTER[db.buffs] and math.min(db.buffCount, (i % 3) + (db.buffs == "all" and 2 or 0)) or 0
    local nd = DEBUFF_FILTER[db.debuffs] and ((i % 4 == 1) and math.min(db.debuffCount, db.debuffs == "all" and 2 or 1) or 0) or 0
    local _, pileSet = R.PileSets(db)
    local np = (BUFF_FILTER[db.buffs] and pileSet and i % 2 == 1) and (db.totems == "stack" and 3 or 0) + (db.groupAuras == "stack" and 1 or 0) or 0
    sampleStrip(b, "sBuffs", SAMPLE_BUFF, nb, db.buffPos, db, size, np)
    sampleStrip(b, "sDebuffs", SAMPLE_DEBUFF, nd, db.debuffPos, db, size)
    b:SetAlpha((dead or off) and 0.55 or ((out and db.dimRange) and db.rangeAlpha / 100 or 1))
end

function R.PaintPreview()
    local p = R.preview
    if not p then return end
    local db = R.db
    local n = rsample.members
    local w, h = R.Dims(db, R.IsSmall(db, n))
    local gap = db.gap
    local per = (db.sortByGroup and n > 5) and 5 or db.perColumn
    local cols = math.ceil(n / per)
    local rows = math.min(per, n)
    local right = db.anchor == "right"
    local order = db.sortRole and R.RoleOrder(n, per, function(i) return SAMPLE[(i - 1) % #SAMPLE + 1][3] end) or nil
    for i, b in ipairs(p.btns) do
        if i <= n then
            R.PaintSample(b, order and order[i] or i, db, R.IsSmall(db, n))
            local col, row = floor((i - 1) / per), (i - 1) % per
            b:ClearAllPoints()
            if right then b:SetPoint("TOPRIGHT", p.holder, "TOPRIGHT", -col * (w + gap), -row * (h + gap))
            else b:SetPoint("TOPLEFT", p.holder, "TOPLEFT", col * (w + gap), -row * (h + gap)) end
            b:Show()
        else
            b:Hide()
        end
    end
    local tw, th = cols * (w + gap) - gap, rows * (h + gap) - gap
    p.holder:SetSize(tw, th)
    local aw, ah = (p.panel:GetWidth() or 0) - 24, p.panel:GetHeight() - 56
    local scale = 1
    if aw > 0 and tw > aw then scale = aw / tw end
    if ah > 0 and th * scale > ah then scale = ah / th end
    p.holder:SetScale(scale)
    for _, b in ipairs(p.buttons) do b.refresh() end
end

--- The editor block of the Raid frames sub-page (pinned above its options).
function R.BuildEditor(B)
    B:block(266, function(rw)
        local panel = CreateFrame("Frame", nil, rw, "BackdropTemplate")
        panel:SetPoint("TOPLEFT", 0, 0); panel:SetPoint("TOPRIGHT", 0, 0)
        panel:SetHeight(260)
        Theme.ApplyBackdrop(panel, "bgRow", "border")
        local holder = CreateFrame("Frame", nil, panel)
        holder:SetPoint("TOP", panel, "TOP", 0, -14)
        R.preview = { panel = panel, holder = holder, btns = {}, buttons = {} }
        for i = 1, 20 do R.preview.btns[i] = style(CreateFrame("Frame", nil, holder, "BackdropTemplate"), true) end
        local function cycle(label, x, w, get, step)
            local b = Theme.CreateButton(panel, w, 22, "")
            b:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", x, 8)
            b.refresh = function() b.text:SetText(label .. ": " .. get()) end
            b:SetScript("OnClick", function() step(); R.PaintPreview() end)
            R.preview.buttons[#R.preview.buttons + 1] = b
            return b
        end
        cycle(L["Members"], 10, 140, function() return tostring(rsample.members) end, function()
            for i, c in ipairs(MEMBER_COUNTS) do if c == rsample.members then rsample.members = MEMBER_COUNTS[i % #MEMBER_COUNTS + 1] break end end
        end)
        panel:SetScript("OnSizeChanged", function() R.PaintPreview() end)
        R.PaintPreview()
    end)
end

-- the Raid frames sub-page of the unit frames settings, right after the Editor
table.insert(U.def.subpages, 2, { title = L["Raid frames"], icon = "list", extra = R.BuildEditor, extraFirst = true, pinned = true,
    groups = { L["Raid layout"], L["Small group"], L["Raid bars and text"], L["Raid auras"], L["Raid range"] },
    desc = L["The compact raid frames: see them on simulated members while you set their size, layout, content and auras."] })
U.settingsRefresh = U.settingsRefresh or {}
table.insert(U.settingsRefresh, function() R.PaintPreview() end)

--- /tw uf raidauras: the buffs on your friendly target (else on you) with their spell ids, marked when the raid frames pile or hide
--- them. Out of combat: in a fight the game does not hand the auras to addon code.
function R:DiagnoseAuras(say)
    local unit = (UnitExists("target") and UnitCanAssist and UnitCanAssist("player", "target")) and "target" or "player"
    local totem, group = {}, {}
    for _, id in ipairs(R.TOTEM_IDS) do totem[id] = true end
    for _, id in ipairs(R.GROUP_AURA_IDS) do group[id] = true end
    local list = CW.UnitAuras(unit, "HELPFUL", 40)
    say(format("%s: %d buffs", unit, #list))
    for _, d in ipairs(list) do
        local ok, line = pcall(function()
            local id = d.spellId
            local tag = totem[id] and (" [totem: " .. self.db.totems .. "]") or (group[id] and (" [group aura: " .. self.db.groupAuras .. "]") or "")
            return format("  %s  id=%s%s", tostring(d.name), tostring(id), tag)
        end)
        say(ok and line or "  (secret)")
    end
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_ABSORB_AMOUNT_CHANGED",
    "UNIT_NAME_UPDATE", "UNIT_CONNECTION", "UNIT_FLAGS" }) do
    R:On(ev, function(self, event, unit)
        if not byUnit[unit] then return end
        self:Update(unit)
        if event == "UNIT_CONNECTION" then refreshAuras(byUnit[unit]) end
    end)
end
R:On("GROUP_ROSTER_UPDATE", function(self)
    if not box then return end
    self:RefreshAuras() -- the same unit token can now name another member
    -- the group grew past (or shrank under) the small group size: resize, after the fight if there is one
    if self.enabled and R.IsSmall(self.db, groupSize()) ~= (self.small or false) then
        if inCombat() then self.pending = "setup" else self:Configure() end
    end
    self:UpdateAll()
end)
R:On("PLAYER_ROLES_ASSIGNED", function(self) self:UpdateAll() end)
R:On("RAID_TARGET_UPDATE", function(self) self:UpdateAll() end)
R:On("PLAYER_ENTERING_WORLD", function(self) if not inCombat() then self:Setup() end end)
R:On("PLAYER_REGEN_DISABLED", function(self) if box then self:UpdateAll() end end)
R:On("PLAYER_REGEN_ENABLED", function(self) if self.pending then self:Setup() end; if box then self:UpdateAll(); self:RefreshAuras() end end)
R:Every(0.5, function(self) if box and box:IsShown() then self:UpdateRange(); self:SweepAuras(4) end end)
