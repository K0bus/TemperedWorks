-- Leveling 1-60 in WoW Forever, from the Forever guides (not read from the game). Hand-written; the texts are in Data/LevelingGuide.lua.
-- zones[faction] = rows { min, max, zones = { names }, dungeons = { names } } in level order.
-- dungeons = { id, name, min, max (level range), b1, b2 (best levels to run it), new, a / h = { quests, xp, plus } for Alliance / Horde }
--   `plus` = some quests have no recorded XP, so the real total is higher; a / h nil = no quest for that faction there.
local ADDON_NAME, CW = ...
local L = CW.L

local Z = {
    elwynn = L["Elwynn Forest"], dun = L["Dun Morogh"], teldrassil = L["Teldrassil"], zephras = L["Zephras Isle"],
    westfall = L["Westfall"], loch = L["Loch Modan"], darkshore = L["Darkshore"], redridge = L["Redridge Mountains"],
    wetlands = L["Wetlands"], duskwood = L["Duskwood"], ashenvale = L["Ashenvale"], hillsbrad = L["Hillsbrad Foothills"],
    durotar = L["Durotar"], mulgore = L["Mulgore"], tirisfal = L["Tirisfal Glades"], barrens = L["The Barrens"],
    silverpine = L["Silverpine Forest"], stonetalon = L["Stonetalon Mountains"], needles = L["Thousand Needles"],
    arathi = L["Arathi Highlands"], desolace = L["Desolace"], stv = L["Stranglethorn Vale"], alterac = L["Alterac Mountains"],
    riverglades = L["Riverglades"], shendralas = L["Shen'dralas"], dustwallow = L["Dustwallow Marsh"], badlands = L["Badlands"],
    swamp = L["Swamp of Sorrows"], tanaris = L["Tanaris"], feralas = L["Feralas"], hinterlands = L["The Hinterlands"],
    searing = L["Searing Gorge"], ungoro = L["Un'Goro Crater"], felwood = L["Felwood"], azshara = L["Azshara"],
    blasted = L["Blasted Lands"], steppes = L["Burning Steppes"], wpl = L["Western Plaguelands"], epl = L["Eastern Plaguelands"],
    winterspring = L["Winterspring"], silithus = L["Silithus"], hyjal = L["Mount Hyjal"],
}
local D = {
    hall = L["The Hall of Thanes"], rfc = L["Ragefire Chasm"], ruins = L["Ruins of Lordaeron"], wc = L["Wailing Caverns"],
    dm = L["The Deadmines"], sfk = L["Shadowfang Keep"], bfd = L["Blackfathom Deeps"], stock = L["The Stockade"],
    exc = L["Excavation Site: Wetlands"], dal = L["City of Dalaran"], gnome = L["Gnomeregan"], rfk = L["Razorfen Kraul"],
    sm = L["Scarlet Monastery"], drowned = L["The Drowned City"], rfd = L["Razorfen Downs"], kroldok = L["Krol'dok Stronghold"],
    ulda = L["Uldaman"], zf = L["Zul'Farrak"], mara = L["Maraudon"], alcaz = L["Alcaz Prison"], temple = L["The Temple of Atal'Hakkar"],
    brd = L["Blackrock Depths"], blackmaw = L["Blackmaw Hold"], lbrs = L["Lower Blackrock Spire"], shaper = L["Shaper's Terrace"],
    endgame = L["Dire Maul, Scholomance, Stratholme, Upper Blackrock Spire"],
}

CW.LevelingGuide = {
    zones = {
        alliance = {
            { 1, 12, { Z.elwynn, Z.dun, Z.teldrassil, Z.zephras }, {} },
            { 12, 18, { Z.westfall, Z.loch, Z.darkshore }, { D.hall } },
            { 18, 21, { Z.redridge, Z.westfall }, { D.dm } },
            { 21, 25, { Z.wetlands }, { D.bfd } },
            { 24, 27, { Z.duskwood, Z.ashenvale }, { D.stock } },
            { 27, 30, { Z.wetlands, Z.hillsbrad, Z.duskwood }, { D.exc } },
        },
        horde = {
            { 1, 12, { Z.durotar, Z.mulgore, Z.tirisfal, Z.zephras }, {} },
            { 12, 16, { Z.barrens, Z.silverpine }, { D.rfc } },
            { 16, 21, { Z.barrens }, { D.ruins } },
            { 21, 25, { Z.barrens, Z.stonetalon }, { D.wc, D.sfk } },
            { 25, 28, { Z.ashenvale }, { D.bfd } },
            { 28, 30, { Z.needles }, { D.exc, D.dal, D.rfk } },
        },
        both = {
            { 30, 40, { Z.arathi, Z.desolace, Z.stv, Z.alterac, Z.needles }, { D.sm, D.rfk, D.gnome, D.dal, D.drowned } },
            { 35, 45, { Z.riverglades, Z.shendralas, Z.dustwallow, Z.badlands, Z.swamp }, { D.kroldok, D.rfd, D.ulda } },
            { 40, 50, { Z.tanaris, Z.feralas, Z.hinterlands, Z.searing }, { D.zf, D.mara, D.alcaz } },
            { 48, 55, { Z.ungoro, Z.felwood, Z.azshara, Z.blasted }, { D.temple, D.brd } },
            { 50, 60, { Z.steppes, Z.wpl, Z.epl, Z.winterspring, Z.silithus }, { D.lbrs, D.blackmaw, D.shaper } },
            { 55, 60, { Z.hyjal }, { D.endgame } },
        },
    },
    dungeons = {
        { id = "hall", name = D.hall, min = 13, max = 18, b1 = 14, b2 = 17, new = true, a = { 5, 13300 }, h = { 2, 5250 } },
        { id = "rfc", name = D.rfc, min = 13, max = 18, b1 = 13, b2 = 15, h = { 5, 12750 } },
        { id = "ruins", name = D.ruins, min = 15, max = 20, b1 = 17, b2 = 19, new = true, a = { 4, 22500 }, h = { 6, 29800 } },
        { id = "wc", name = D.wc, min = 17, max = 24, b1 = 18, b2 = 22, a = { 5, 17550 }, h = { 7, 25150 } },
        { id = "dm", name = D.dm, min = 17, max = 26, b1 = 18, b2 = 22, a = { 8, 19125, true } },
        { id = "sfk", name = D.sfk, min = 22, max = 30, b1 = 22, b2 = 25, a = { 2 }, h = { 4, 19800, true } },
        { id = "bfd", name = D.bfd, min = 24, max = 32, b1 = 23, b2 = 26, a = { 5, 22850, true }, h = { 6, 23750, true } },
        { id = "stock", name = D.stock, min = 24, max = 32, b1 = 25, b2 = 28, a = { 6, 30450 } },
        { id = "exc", name = D.exc, min = 26, max = 31, b1 = 27, b2 = 30, new = true, a = { 7, 39300 }, h = { 4, 22800 } },
        { id = "dal", name = D.dal, min = 28, max = 33, b1 = 30, b2 = 33, new = true, a = { 4, 37600 }, h = { 4, 37600 } },
        { id = "gnome", name = D.gnome, min = 29, max = 38, b1 = 30, b2 = 34, a = { 13, 54000, true }, h = { 8, 27600, true } },
        { id = "rfk", name = D.rfk, min = 29, max = 38, b1 = 29, b2 = 33, a = { 5, 27450, true }, h = { 5, 27700, true } },
        { id = "sm", inst = 189, name = D.sm, min = 30, max = 46, b1 = 32, b2 = 42, a = { 4, 20350, true }, h = { 6, 29750, true } },
        { id = "drowned", name = D.drowned, min = 35, max = 40, b1 = 37, b2 = 40, new = true, a = { 5, 48250 }, h = { 5, 47650 } },
        { id = "rfd", name = D.rfd, min = 37, max = 46, b1 = 38, b2 = 42, a = { 6, 36230 }, h = { 8, 49480 } },
        { id = "kroldok", name = D.kroldok, min = 40, max = 45, b1 = 41, b2 = 44, new = true, a = { 9, 61500 }, h = { 5, 37350 } },
        { id = "ulda", name = D.ulda, min = 41, max = 51, b1 = 42, b2 = 46, a = { 17, 55730, true }, h = { 12, 35950, true } },
        { id = "zf", name = D.zf, min = 44, max = 54, b1 = 45, b2 = 48, a = { 9, 51750 }, h = { 8, 46500 } },
        { id = "mara", inst = 349, name = D.mara, min = 46, max = 55, b1 = 47, b2 = 50, a = { 9, 51800 }, h = { 10, 63700 } },
        { id = "alcaz", name = D.alcaz, min = 48, max = 53, b1 = 50, b2 = 53, new = true, a = { 5, 46900 }, h = { 5, 36200 } },
        { id = "temple", name = D.temple, min = 50, max = 60, b1 = 51, b2 = 54, a = { 10, 35350, true }, h = { 11, 39250, true } },
        { id = "brd", name = D.brd, min = 52, max = 60, b1 = 53, b2 = 58, a = { 17, 105850 }, h = { 19, 127350 } },
        { id = "blackmaw", name = D.blackmaw, min = 55, max = 60, b1 = 57, b2 = 60, new = true, a = { 9, 86060, true }, h = { 9, 89360, true } },
        { id = "lbrs", inst = 229, part = "LBRS", name = D.lbrs, min = 55, max = 60, b1 = 57, b2 = 60, a = { 22, 167350 }, h = { 20, 159100 } },
        { id = "shaper", name = D.shaper, min = 58, max = 60, b1 = 58, b2 = 60, new = true, a = { 3, 52950 }, h = { 3, 41900 } },
        { id = "endgame", insts = { 429, 289, 329, 229 }, name = D.endgame, -- aggregate row: Dire Maul, Scholomance, Stratholme, UBRS (UBRS = part "UBRS" of 229); no single link
           min = 54, max = 60, b1 = 60, b2 = 60 },
    },
    -- the experience curve (same as Classic)
    xp = { total = 4084700, level2 = 400, level60 = 209800, marks = { { 30, 12 }, { 40, 28 }, { 48, 50 } } }, -- level, % of the total needed to reach it
}
