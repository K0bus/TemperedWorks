local ADDON_NAME, CW = ...
local L = CW.L

-- Static leveling guide for gathering professions, skill 1-300.
-- The game API exposes no node skill requirements, so this is shipped data. Best-effort: verify against
-- Wowhead/Classic guides and edit freely (item ids give localized names/icons, map ids give localized zones).
local Gathering = {}
CW.Gathering = Gathering

-- Classic uiMapIDs (localized at runtime via C_Map.GetMapInfo; the English name is the fallback).
local Z = {
    Elwynn = { 1429, "Elwynn Forest" }, DunMorogh = { 1426, "Dun Morogh" }, Teldrassil = { 1438, "Teldrassil" },
    Durotar = { 1411, "Durotar" }, Mulgore = { 1412, "Mulgore" }, Tirisfal = { 1420, "Tirisfal Glades" },
    Westfall = { 1436, "Westfall" }, Barrens = { 1413, "The Barrens" }, LochModan = { 1432, "Loch Modan" },
    Redridge = { 1433, "Redridge Mountains" }, Silverpine = { 1421, "Silverpine Forest" }, Darkshore = { 1439, "Darkshore" },
    Duskwood = { 1431, "Duskwood" }, Wetlands = { 1437, "Wetlands" }, Hillsbrad = { 1424, "Hillsbrad Foothills" },
    Alterac = { 1416, "Alterac Mountains" }, Arathi = { 1417, "Arathi Highlands" }, Stonetalon = { 1442, "Stonetalon Mountains" },
    Ashenvale = { 1440, "Ashenvale" }, Desolace = { 1443, "Desolace" }, STV = { 1434, "Stranglethorn Vale" },
    Hinterlands = { 1425, "The Hinterlands" }, Swamp = { 1435, "Swamp of Sorrows" }, Badlands = { 1418, "Badlands" },
    Searing = { 1427, "Searing Gorge" }, Burning = { 1428, "Burning Steppes" }, Blasted = { 1419, "Blasted Lands" },
    Dustwallow = { 1445, "Dustwallow Marsh" }, Tanaris = { 1446, "Tanaris" }, Feralas = { 1444, "Feralas" },
    UnGoro = { 1449, "Un'Goro Crater" }, Azshara = { 1447, "Azshara" }, Felwood = { 1448, "Felwood" },
    Winterspring = { 1452, "Winterspring" }, Silithus = { 1451, "Silithus" }, WPL = { 1422, "Western Plaguelands" },
    EPL = { 1423, "Eastern Plaguelands" },
}

local function e(item, name, min, ...) return { item = item, name = name, min = min, zones = { ... } } end
local function range(from, to, ...) return { from = from, to = to, entries = { ... } } end

local PELT = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01"
local FISH = "Interface\\Icons\\Trade_Fishing"
local function mob(text, min, ...) return { name = text, min = min, icon = PELT, zones = { ... } } end
local function water(min, text, ...) return { name = text, min = min, icon = FISH, zones = { ... } } end

Gathering.byLine = {
    -- Herbalism
    [182] = { kind = "herb", title = L["Herbs to gather"], ranges = {
        range(1, 50,
            e(2447, "Peacebloom", 1, Z.Elwynn, Z.Mulgore, Z.Westfall, Z.Barrens),
            e(765, "Silverleaf", 1, Z.Elwynn, Z.DunMorogh, Z.Tirisfal, Z.Westfall),
            e(2449, "Earthroot", 15, Z.Mulgore, Z.Barrens, Z.Teldrassil, Z.Tirisfal)),
        range(50, 70,
            e(785, "Mageroyal", 50, Z.Westfall, Z.Barrens, Z.LochModan, Z.Darkshore)),
        range(70, 100,
            e(2450, "Briarthorn", 70, Z.Barrens, Z.Silverpine, Z.Duskwood, Z.Redridge),
            e(3820, "Stranglekelp", 85, Z.Wetlands, Z.STV, Z.Ashenvale, Z.Desolace)),
        range(100, 125,
            e(2453, "Bruiseweed", 100, Z.Stonetalon, Z.Barrens, Z.Ashenvale, Z.Duskwood),
            e(3355, "Wild Steelbloom", 115, Z.STV, Z.Stonetalon, Z.Arathi, Z.Wetlands),
            e(3369, "Grave Moss", 120, Z.Desolace, Z.Duskwood, Z.Wetlands)),
        range(125, 150,
            e(3356, "Kingsblood", 125, Z.STV, Z.Wetlands, Z.Hillsbrad, Z.Ashenvale)),
        range(150, 185,
            e(3357, "Liferoot", 150, Z.Dustwallow, Z.STV, Z.Swamp, Z.Wetlands),
            e(3818, "Fadeleaf", 160, Z.Dustwallow, Z.STV, Z.Arathi, Z.Alterac),
            e(3821, "Goldthorn", 170, Z.STV, Z.Feralas, Z.Arathi, Z.Dustwallow)),
        range(185, 205,
            e(3358, "Khadgar's Whisker", 185, Z.STV, Z.Feralas, Z.Arathi, Z.Dustwallow),
            e(3819, "Wintersbite", 195, Z.Alterac)),
        range(205, 230,
            e(4625, "Firebloom", 205, Z.Tanaris, Z.Searing, Z.Blasted, Z.Badlands),
            e(8831, "Purple Lotus", 210, Z.Azshara, Z.Hinterlands, Z.Feralas, Z.Tanaris),
            e(8836, "Arthas' Tears", 220, Z.EPL, Z.WPL, Z.Felwood)),
        range(230, 250,
            e(8838, "Sungrass", 230, Z.Feralas, Z.Azshara, Z.Hinterlands, Z.UnGoro),
            e(8839, "Blindweed", 235, Z.Swamp, Z.UnGoro),
            e(8845, "Ghost Mushroom", 245, Z.Hinterlands, Z.Desolace)),
        range(250, 270,
            e(8846, "Gromsblood", 250, Z.Felwood, Z.Blasted, Z.Desolace, Z.Ashenvale),
            e(13464, "Golden Sansam", 260, Z.Azshara, Z.UnGoro, Z.EPL, Z.Felwood)),
        range(270, 285,
            e(13463, "Dreamfoil", 270, Z.Azshara, Z.EPL, Z.UnGoro, Z.Felwood),
            e(13465, "Mountain Silversage", 280, Z.Winterspring, Z.EPL, Z.Azshara, Z.UnGoro)),
        range(285, 300,
            e(13466, "Plaguebloom", 285, Z.EPL, Z.WPL, Z.Felwood),
            e(13467, "Icecap", 290, Z.Winterspring)),
    } },

    -- Mining
    [186] = { kind = "ore", title = L["Ore to mine"], ranges = {
        range(1, 65,
            e(2770, "Copper Vein", 1, Z.Elwynn, Z.Durotar, Z.Westfall, Z.LochModan)),
        range(65, 125,
            e(2771, "Tin Vein", 65, Z.Silverpine, Z.Barrens, Z.Redridge),
            e(2775, "Silver Vein", 75, Z.Arathi, Z.Barrens, Z.Hillsbrad, Z.Stonetalon)),
        range(125, 175,
            e(2772, "Iron Deposit", 125, Z.Arathi, Z.Desolace, Z.STV, Z.Alterac),
            e(2776, "Gold Vein", 155, Z.Arathi, Z.Badlands, Z.STV, Z.Tanaris)),
        range(175, 230,
            e(3858, "Mithril Deposit", 175, Z.Hinterlands, Z.Tanaris, Z.Azshara, Z.Desolace)),
        range(230, 245,
            e(7911, "Truesilver Deposit", 230, Z.Winterspring, Z.Hinterlands, Z.Burning, Z.EPL)),
        range(245, 300,
            e(10620, "Thorium Vein", 245, Z.UnGoro, Z.Silithus, Z.Burning, Z.Blasted),
            e(10620, "Rich Thorium Vein", 275, Z.Winterspring, Z.EPL, Z.Azshara, Z.Burning)),
    } },

    -- Skinning (mob based: kill and skin beasts of about skill / 5 level)
    [393] = { kind = "mob", title = L["Beasts to skin"], ranges = {
        range(1, 50,
            mob(L["Beasts, level 1-10"], 1, Z.Elwynn, Z.Durotar, Z.Mulgore, Z.DunMorogh, Z.Teldrassil)),
        range(50, 100,
            mob(L["Beasts, level 10-20"], 50, Z.Westfall, Z.Barrens, Z.LochModan, Z.Darkshore, Z.Silverpine)),
        range(100, 150,
            mob(L["Beasts, level 20-30"], 100, Z.Hillsbrad, Z.Wetlands, Z.Stonetalon, Z.Ashenvale)),
        range(150, 200,
            mob(L["Beasts, level 30-40"], 150, Z.Arathi, Z.STV, Z.Desolace, Z.Alterac)),
        range(200, 250,
            mob(L["Beasts, level 40-50"], 200, Z.Tanaris, Z.Feralas, Z.Badlands, Z.Swamp, Z.Hinterlands)),
        range(250, 300,
            mob(L["Beasts, level 50-60"], 250, Z.UnGoro, Z.WPL, Z.EPL, Z.Winterspring, Z.Felwood, Z.Silithus)),
    } },

    -- Fishing
    [356] = { kind = "water", title = L["Waters to fish"], ranges = {
        range(1, 75,
            water(1, L["Lakes and coasts of starting zones"], Z.Elwynn, Z.Durotar, Z.Mulgore, Z.DunMorogh, Z.Teldrassil, Z.Tirisfal)),
        range(75, 150,
            water(75, L["Waters of level 10-30 zones"], Z.Westfall, Z.Darkshore, Z.Wetlands, Z.Hillsbrad, Z.Barrens)),
        range(150, 225,
            water(150, L["Waters of level 30-45 zones"], Z.STV, Z.Arathi, Z.Desolace, Z.Dustwallow)),
        range(225, 300,
            water(225, L["Waters of level 45-60 zones"], Z.Feralas, Z.Tanaris, Z.Azshara, Z.UnGoro, Z.Winterspring)),
    } },
}

-- Skill-up odds colour of an entry, from its required skill. Offsets above `min` (Classic gathering:
-- orange up to +50, yellow +50, green +75, grey +100). Approximate: adjust here if your client differs.
Gathering.OFFSETS = { yellow = 50, green = 75, grey = 100 }

--- "orange" | "yellow" | "green" | "grey", or nil while the entry is not yet gatherable at `skill`.
function Gathering.GetDifficulty(skill, entry)
    if skill < entry.min then return nil end
    local d, o = skill - entry.min, Gathering.OFFSETS
    if d >= o.grey then return "grey" end
    if d >= o.green then return "green" end
    if d >= o.yellow then return "yellow" end
    return "orange"
end

-- Crafting professions -> the gathering guides that feed them (the loot tab lists what to gather).
local FEEDS = { [171] = { 182 }, [164] = { 186 }, [202] = { 186 }, [165] = { 393 }, [185] = { 356 } }
function Gathering.FeedsFrom(key) return FEEDS[key] or {} end

-- Optional hint under a range of the guide (byLine[key].ranges[i].note).
local NOTES = {
    [182] = { [1] = L["Herbs come back fast in the starting zones - pick what you pass."],
        [2] = L["Darkshore has the most herbs; small loops are enough."] },
    [186] = { [1] = L["Copper is everywhere in the starting zones - follow the roads."] },
}
for key, notes in pairs(NOTES) do
    for i, text in pairs(notes) do Gathering.byLine[key].ranges[i].note = text end
end

--- Guide data for a profession key (skillLine id), or nil for crafting professions.
function Gathering.Get(key) return Gathering.byLine[key] end

--- Index and range of the guide matching `skill`; nil index when the guide is complete.
function Gathering.GetCurrent(key, skill)
    local g = Gathering.byLine[key]
    if not g then return nil end
    for i, r in ipairs(g.ranges) do
        if skill < r.to then return i, r end
    end
    return nil
end
