-- Multi-part instances (several entrances / wings), pure data + pure functions. Exposes CW.Dungeons.
--
-- WHY: TemperedWorks_Journal/Data.lua (generated from wago DB2) models Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery and
-- Maraudon as ONE instance each. In game they are several separate runs (own entrance, own bosses, own quests). This file says which
-- part each boss / creature / place name belongs to. Data.lua stays untouched; the mapping lives here and is checked against it by
-- tests/test_dungeons.lua (every boss of Data.lua of a multi-part instance is in exactly one part, every part has a boss).
--
-- ============================== API (stable, no game call, no side effect) ==============================
--   CW.Dungeons.INSTANCES                       ordered array of the multi-part journal instance ids { 189, 229, 329, 349, 429 }
--   CW.Dungeons.IsMultiPart(instId)             -> boolean
--   CW.Dungeons.Parts(instId)                   -> ordered array of part tables, or nil for a single-part / unknown instance (read-only!)
--   CW.Dungeons.PartByKey(instId, key)          -> part table or nil
--   CW.Dungeons.PartOfBoss(instId, boss)        -> partKey, part  (boss = English name, case/punctuation tolerant, or journal encounter id;
--                                                  "A or B" / "A and B" accepted when all names agree) or nil
--   CW.Dungeons.PartOfNpc(npcId)                -> instId, partKey, part or nil (creature ids of the part boss lists, + `alt` ids)
--   CW.Dungeons.ResolveName(name [, boss])      -> { instId = n, partKey = "KEY"|nil [, bossPartKey = , conflict = true] } or nil
--                                                  name = any English place string of the guides ("Lower Blackrock Spire", "UBRS",
--                                                  "Dire Maul West", "Stratholme (Undead)", "Scarlet Monastery - Cathedral",
--                                                  "Holy Bologna: ... (Dire Maul)"). Several instances in one string -> nil (ambiguous).
--                                                  boss (optional) fills partKey when the place string only names the instance
--                                                  ("Stratholme" + "Timmy the Cruel" -> LIVE). If the place names a part and the boss
--                                                  belongs to another one, partKey stays the place's and conflict=true, bossPartKey is set.
--   CW.Dungeons.Label(instId, partKey)          -> localized full name of the part ("Stratholme (Undead side)"); nil if unknown
--   CW.Dungeons.ShortLabel(instId, partKey)     -> localized short name ("Undead side", "East"); nil if unknown
--   CW.Dungeons.Entrance(instId, partKey)       -> { map=zone (English), x=, y= (0-100, may be nil), note=, verified=false } or nil
--   CW.Dungeons.FinalOf(instId, partKey)        -> array of encounter ids that must ALL be down to count the part as cleared (`part.final`), or nil
--   CW.Dungeons.IsOptionalBoss(instId, boss)    -> true for a rare / summon that does not count for the clear (Tsu'zee, Stonespine, Lord Valthalak,
--                                                  Lord Hel'nurath); boss = English name or encounter id; `boss.optional` in the part tables
--   CW.Dungeons.RequiredParts(instId)           -> array of part keys that count for the whole instance to be cleared (parts without `optional`)
--   CW.Dungeons.RegisterInstanceNames(list)     list = journal instances ({ id=, en= }): lets ResolveName find every plain instance name
--                                                  (first registration of a name wins; the built-in aliases always win)
--   CW.Dungeons.SameName[normalizedName]        -> { instId, ... } when two journal instances share an English name (Naxxramas)
-- part table: { key, short, label, bosses = { { id = encounterId|nil, npc = creatureId|nil, alt = {creature ids}, en = "", extra = true|nil,
--               uncertain = true|nil } }, entrance = {...}, lfg = {...}|nil, lfgVerified = false, words = {normalized aliases} }
--   `extra` = a boss/rare the guides name that is NOT a journal encounter; `uncertain` = placement not confirmed beyond one source.
-- Nothing here is verified in game (CLAUDE.md): sources are noted in docs/modules/donjons-multi-entrees.md.
-- ==========================================================================================================
local ADDON_NAME, CW = ...
local L = CW.L

local D = {}
CW.Dungeons = D

local SRC = "wowhead-guide" -- entrance coordinates come from Wowhead's "Dungeon Entrances" guides (not read in game)

-- key order = display order. Boss ids/npcs are the journal's (TemperedWorks_Journal/Data.lua).
local DEF = {
    [329] = { en = "Stratholme", parts = {
        { key = "LIVE", label = L["Stratholme (Living side)"], short = L["Living side"],
          words = { "live", "living", "live side", "living side", "scarlet", "scarlet side", "main gate", "main" },
          entrance = { map = "Eastern Plaguelands", x = 26.9, y = 11.8, note = "Main Gate", verified = false, src = SRC },
          bosses = {
              { id = 473, npc = 10558, en = "Hearthsinger Forresten" }, { id = 474, npc = 10808, en = "Timmy the Cruel" },
              { id = 476, npc = 11032, en = "Malor the Zealous" }, { id = 475, npc = 10997, en = "Cannon Master Willey" },
              { id = 477, npc = 10811, en = "Archivist Galford" }, { id = 478, npc = 10812, alt = { 10813 }, en = "Balnazzar" },
              { id = 472, npc = 10516, en = "The Unforgiven" }, { id = 2797, npc = 11058, en = "Ezra Grimm" },
              { id = 2798, npc = 11143, en = "Postmaster Malown" }, { id = 2799, npc = 10393, en = "Skul" },
              { id = 2796, npc = 11120, en = "Crimson Hammersmith" },
              { en = "Grand Crusader Dathrohan", extra = true }, -- the first form of Balnazzar
              { en = "Jarien and Sothos", extra = true }, { en = "Jarien", extra = true }, { en = "Sothos", extra = true },
          } },
        { key = "UNDEAD", label = L["Stratholme (Undead side)"], short = L["Undead side"],
          words = { "dead", "undead", "dead side", "undead side", "service gate", "service" },
          entrance = { map = "Eastern Plaguelands", x = 43.5, y = 17.8, note = "Service Gate", verified = false, src = SRC },
          bosses = {
              { id = 479, npc = 10436, en = "Baroness Anastari" }, { id = 480, npc = 10437, en = "Nerub'enkan" },
              { id = 481, npc = 10438, en = "Maleki the Pallid" }, { id = 482, npc = 10435, en = "Magistrate Barthilas" },
              { id = 483, npc = 10439, en = "Ramstein the Gorger" }, { id = 484, npc = 10440, en = "Baron Rivendare" },
              { id = 2795, npc = 11121, en = "Black Guard Swordsmith" }, { id = 2800, npc = 10809, en = "Stonespine" },
          } },
    } },
    [229] = { en = "Blackrock Spire", parts = {
        { key = "LBRS", label = L["Lower Blackrock Spire"], short = L["Lower"], words = { "lower", "lbrs", "lower spire" },
          lfg = { 31 }, lfgVerified = false,
          entrance = { map = "Blackrock Mountain", x = 80.3, y = 40.5, note = "Blackrock Spire portal", verified = false, src = SRC },
          bosses = {
              { id = 267, npc = 9196, en = "Highlord Omokk" }, { id = 268, npc = 9236, en = "Shadow Hunter Vosh'gajin" },
              { id = 269, npc = 9237, en = "War Master Voone" }, { id = 270, npc = 10596, en = "Mother Smolderweb" },
              { id = 271, npc = 10584, en = "Urok Doomhowl" }, { id = 272, npc = 9736, en = "Quartermaster Zigris" },
              { id = 274, npc = 10220, en = "Halycon" }, { id = 273, npc = 10268, en = "Gizrul the Slavener" },
              { id = 275, npc = 9568, en = "Overlord Wyrmthalak" },
              { en = "Mor Grayhoof", extra = true }, { en = "Spirestone Lord Magus", extra = true }, { en = "Bannok Grimaxe", extra = true },
          } },
        { key = "UBRS", label = L["Upper Blackrock Spire"], short = L["Upper"], words = { "upper", "ubrs", "upper spire" },
          lfg = { 43 }, lfgVerified = false,
          entrance = { map = "Blackrock Mountain", note = "through Lower Blackrock Spire (door needs the Seal of Ascension)", verified = false, src = SRC },
          bosses = {
              { id = 3062, npc = 9816, en = "Pyroguard Emberseer" }, { id = 3063, npc = 10429, en = "Warchief Rend Blackhand" },
              { id = 3068, npc = 10430, en = "The Beast" }, { id = 3069, npc = 10363, en = "General Drakkisath" },
              { id = 3070, npc = 16042, en = "Lord Valthalak" },
              { en = "Solakar Flamewreath", extra = true }, { en = "Goraluk Anvilcrack", extra = true },
              { en = "Jed Runewatcher", extra = true, uncertain = true }, { en = "Gyth", extra = true },
          } },
    } },
    [429] = { en = "Dire Maul", parts = {
        { key = "EAST", label = L["Dire Maul East"], short = L["East"], words = { "east", "warpwood quarter" },
          entrance = { map = "Feralas", x = 64.8, y = 30.2, note = "Warpwood Quarter", verified = false, src = SRC },
          bosses = {
              { id = 343, npc = 11490, en = "Zevrim Thornhoof" }, { id = 344, npc = 13280, en = "Hydrospawn" },
              { id = 345, npc = 14327, en = "Lethtendris" }, { id = 2792, npc = 14354, en = "Pusillin" },
              { id = 346, npc = 11492, en = "Alzzin the Wildshaper" }, { en = "Isalien", extra = true, uncertain = true },
          } },
        { key = "WEST", label = L["Dire Maul West"], short = L["West"], words = { "west", "capital gardens" },
          entrance = { map = "Feralas", x = 60.2, y = 30.4, note = "Capital Gardens", verified = false, src = SRC },
          bosses = {
              { id = 350, npc = 11489, en = "Tendris Warpwood" }, { id = 347, npc = 11488, en = "Illyanna Ravenoak" },
              { id = 348, npc = 11487, en = "Magister Kalendris" }, { id = 349, npc = 11496, en = "Immol'thar" },
              { id = 361, npc = 11486, en = "Prince Tortheldrin" }, { id = 2793, npc = 14506, en = "Lord Hel'nurath" },
              { id = 2794, npc = 11467, en = "Tsu'zee" },
          } },
        { key = "NORTH", label = L["Dire Maul North"], short = L["North"], words = { "north", "gordok commons", "library" },
          entrance = { map = "Feralas", x = 62.4, y = 24.8, note = "Gordok Commons", verified = false, src = SRC },
          bosses = {
              { id = 362, en = "Guard Mol'dar" }, { id = 363, npc = 14322, en = "Stomper Kreeg" }, { id = 364, en = "Guard Fengus" },
              { id = 365, en = "Guard Slip'kik" }, { id = 366, npc = 14325, en = "Captain Kromcrush" },
              { id = 367, npc = 14324, en = "Cho'Rush the Observer" }, { id = 368, npc = 11501, en = "King Gordok" },
              { en = "Tribute Chest", extra = true }, -- King Gordok's loot chest
          } },
    }, lfgAll = { 33, 35, 37 } },
    [189] = { en = "Scarlet Monastery", parts = {
        { key = "GRAVEYARD", label = L["Scarlet Monastery: Graveyard"], short = L["Graveyard"], words = { "graveyard" },
          entrance = { map = "Tirisfal Glades", x = 82.3, y = 33.4, note = "Graveyard door inside the Monastery", verified = false, src = SRC },
          bosses = { { id = 444, npc = 3983, en = "Interrogator Vishas" }, { id = 2779, npc = 4543, en = "Bloodmage Thalnos" } } },
        { key = "LIBRARY", label = L["Scarlet Monastery: Library"], short = L["Library"], words = { "library" },
          entrance = { map = "Tirisfal Glades", x = 82.3, y = 33.4, note = "Library door inside the Monastery", verified = false, src = SRC },
          bosses = { { id = 446, npc = 3974, en = "Houndmaster Loksey" }, { id = 447, npc = 6487, en = "Arcanist Doan" } } },
        { key = "ARMORY", label = L["Scarlet Monastery: Armory"], short = L["Armory"], words = { "armory" },
          entrance = { map = "Tirisfal Glades", x = 82.3, y = 33.4, note = "Armory door inside the Monastery", verified = false, src = SRC },
          bosses = { { id = 448, npc = 3975, en = "Herod" } } },
        { key = "CATHEDRAL", label = L["Scarlet Monastery: Cathedral"], short = L["Cathedral"], words = { "cathedral" },
          entrance = { map = "Tirisfal Glades", x = 82.3, y = 33.4, note = "Cathedral door inside the Monastery", verified = false, src = SRC },
          bosses = {
              { id = 449, npc = 4542, en = "High Inquisitor Fairbanks" }, { id = 450, npc = 3977, en = "High Inquisitor Whitemane" },
              { en = "Scarlet Commander Mograine", extra = true },
          } },
    } },
    [349] = { en = "Maraudon", parts = {
        { key = "ORANGE", label = L["Maraudon (Orange)"], short = L["Orange"],
          words = { "orange", "orange wing", "foulspore cavern", "foulspore caverns", "foulspore" },
          entrance = { map = "Desolace", x = 29.0, y = 62.5, note = "Orange portal inside the cave", verified = false, src = SRC },
          bosses = { { id = 422, npc = 13282, en = "Noxxion" }, { id = 423, npc = 12258, en = "Razorlash" } } },
        { key = "PURPLE", label = L["Maraudon (Purple)"], short = L["Purple"],
          words = { "purple", "purple wing", "wicked grotto", "shadowshard", "shadowshard side" },
          entrance = { map = "Desolace", x = 29.0, y = 62.5, note = "Purple portal inside the cave", verified = false, src = SRC },
          bosses = { { id = 424, npc = 12236, en = "Lord Vyletongue" }, { en = "Meshlok the Harvester", extra = true } } },
        { key = "INNER", label = L["Maraudon (Inner)"], short = L["Inner"],
          words = { "inner", "inner maraudon", "earthsong falls", "earth song falls" },
          entrance = { map = "Desolace", x = 29.0, y = 62.5, note = "reached from the Orange or Purple wing (Earthsong Falls)", verified = false, src = SRC },
          bosses = {
              { id = 425, npc = 12225, en = "Celebras the Cursed", uncertain = true }, { id = 426, npc = 12203, en = "Landslide" },
              { id = 427, npc = 13601, en = "Tinkerer Gizlock" }, { id = 428, npc = 13596, en = "Rotgrip" },
              { id = 429, npc = 12201, en = "Princess Theradras" },
          } },
    } },
}

D.INSTANCES = { 189, 229, 329, 349, 429 }

-- Clear rules (additions: the part tables above are unchanged). `final` = encounter ids that must all be down for a part to be cleared; a
-- boss in OPTIONAL is a rare / summon that never decides. Order of the bosses is NOT a rule (Whitemane ends the Cathedral, not the monastery).
-- Not verified in game: the West wing is cleared with Immol'thar and Tortheldrin (both gate the wing's loot), Upper Spire with Drakkisath.
local FINAL = {
    [329] = { LIVE = { 478 }, UNDEAD = { 484 } },
    [229] = { LBRS = { 275 }, UBRS = { 3069 } },
    [429] = { EAST = { 346 }, WEST = { 349, 361 }, NORTH = { 368 } },
    [189] = { GRAVEYARD = { 444, 2779 }, LIBRARY = { 446, 447 }, ARMORY = { 448 }, CATHEDRAL = { 449, 450 } },
    [349] = { ORANGE = { 422, 423 }, PURPLE = { 424 }, INNER = { 429 } },
}
local OPTIONAL = { [2793] = true, [2794] = true, [2800] = true, [3070] = true } -- Hel'nurath, Tsu'zee, Stonespine, Lord Valthalak
for instId, def in pairs(DEF) do
    for _, part in ipairs(def.parts) do
        part.final = FINAL[instId] and FINAL[instId][part.key]
        for _, b in ipairs(part.bosses) do if b.id and OPTIONAL[b.id] then b.optional = true end end
    end
end

-- Instances that are NOT split on purpose (documented in docs/modules/donjons-multi-entrees.md): one run whatever the door.
D.SINGLE_NOTES = {
    [230] = "Blackrock Depths: one run; the Molten Core attunement door is a shortcut, not a part.",
    [70] = "Uldaman: front and back doors lead to the same instance.",
    [90] = "Gnomeregan: front door and tram side are the same instance.",
    [43] = "Wailing Caverns: single instance.", [109] = "Sunken Temple: single instance.", [309] = "Zul'Gurub: single raid.",
    [289] = "Scholomance: single instance.",
    [533] = "Naxxramas (raid) and Forever's Naxxramas dungeon (2921, Spirit of Mograine) share the English name: they are two instances.",
}

-- ---- normalization -------------------------------------------------------------------------------------
local function norm(s)
    s = tostring(s or ""):lower():gsub("\226\128[\152\153]", ""):gsub("'", "") -- curly and straight apostrophes vanish
    s = s:gsub("[^%w\128-\255]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return s
end
D.Normalize = norm

-- ---- indexes (built once at load) ----------------------------------------------------------------------
local BOSS_BY_NAME, BOSS_BY_ID, NPC = {}, {}, {}
local PART_BY_KEY, PARTWORD = {}, {}
for instId, def in pairs(DEF) do
    BOSS_BY_NAME[instId], BOSS_BY_ID[instId], PART_BY_KEY[instId], PARTWORD[instId] = {}, {}, {}, {}
    for _, part in ipairs(def.parts) do
        PART_BY_KEY[instId][part.key] = part
        for _, w in ipairs(part.words or {}) do PARTWORD[instId][norm(w)] = part.key end
        PARTWORD[instId][norm(part.key)] = part.key
        for _, b in ipairs(part.bosses) do
            BOSS_BY_NAME[instId][norm(b.en)] = part.key
            if b.id then BOSS_BY_ID[instId][b.id] = part.key end
            if b.npc then NPC[b.npc] = { instId, part.key } end
            for _, a in ipairs(b.alt or {}) do NPC[a] = { instId, part.key } end
        end
    end
end

-- place-name aliases -> { inst, part|nil } (all normalized)
local ALIAS = {}
local function alias(name, inst, part) ALIAS[norm(name)] = { inst = inst, part = part } end
local function instAliases(inst, names) for _, n in ipairs(names) do alias(n, inst) end end
instAliases(329, { "Stratholme", "Strat", "Stratholme Dungeon" })
instAliases(229, { "Blackrock Spire", "BRS", "Blackrock Spire Dungeon" })
instAliases(429, { "Dire Maul", "DM", "Dire Maul Dungeon" })
instAliases(189, { "Scarlet Monastery", "SM", "Monastery" })
instAliases(349, { "Maraudon", "Mara" })
-- single-part instances the guides name (value = journal id; the synthetic ids 9000xx are Legacy.lua's raids that are not in the journal data)
instAliases(230, { "Blackrock Depths", "BRD" })
instAliases(289, { "Scholomance", "Scholo" })
instAliases(70, { "Uldaman" })
instAliases(90, { "Gnomeregan" })
instAliases(43, { "Wailing Caverns" })
instAliases(109, { "Sunken Temple", "Temple of Atal'Hakkar", "The Temple of Atal'Hakkar", "Temple of Hakkar" })
instAliases(309, { "Zul'Gurub" })
instAliases(209, { "Zul'Farrak" })
instAliases(2974, { "Blackmaw Hold" })
instAliases(3001, { "The Shaper's Terrace", "Shaper's Terrace" })
instAliases(249, { "Onyxia's Lair", "Onyxia" })
instAliases(533, { "Naxxramas" }) -- the raid; Forever's dungeon (2921) is reachable by id only
instAliases(900001, { "Hyjal Summit" })
instAliases(900002, { "The Barrow Deeps", "Barrow Deeps" })
-- part aliases (full place names)
local function partAliases(inst, key, names) for _, n in ipairs(names) do alias(n, inst, key) end end
partAliases(229, "LBRS", { "Lower Blackrock Spire", "LBRS", "Lower Spire", "Lower BRS", "Blackrock Spire Lower" })
partAliases(229, "UBRS", { "Upper Blackrock Spire", "UBRS", "Upper Spire", "Upper BRS", "Blackrock Spire Upper" })
partAliases(429, "EAST", { "Dire Maul East", "DM East", "Warpwood Quarter" })
partAliases(429, "WEST", { "Dire Maul West", "DM West", "Capital Gardens" })
partAliases(429, "NORTH", { "Dire Maul North", "DM North", "Gordok Commons", "Dire Maul Library", "Dire Maul library" })
partAliases(329, "LIVE", { "Stratholme Live", "Stratholme Living", "Stratholme Main Gate", "Strat Live", "Stratholme Scarlet side" })
partAliases(329, "UNDEAD", { "Stratholme Undead", "Stratholme Dead", "Stratholme Service Gate", "Strat Undead", "Strat UD", "Stratholme UD" })
partAliases(189, "GRAVEYARD", { "Scarlet Monastery Graveyard", "SM Graveyard", "Scarlet Graveyard" })
partAliases(189, "LIBRARY", { "Scarlet Monastery Library", "SM Library", "Scarlet Library" })
partAliases(189, "ARMORY", { "Scarlet Monastery Armory", "SM Armory", "Scarlet Armory" })
partAliases(189, "CATHEDRAL", { "Scarlet Monastery Cathedral", "SM Cathedral", "Scarlet Cathedral" })
partAliases(349, "ORANGE", { "Maraudon Orange", "Foulspore Cavern", "Foulspore Caverns" })
partAliases(349, "PURPLE", { "Maraudon Purple", "Wicked Grotto" })
partAliases(349, "INNER", { "Inner Maraudon", "Earthsong Falls", "Earth Song Falls" })

-- trailing words that qualify a place without changing it ("X questline", "X (zone drop, BoE)" once the parenthesis is gone ...)
local SUFFIX = { " questline.*$", " quest chain$", " priest quest$", " quest reward$", " quest$", " zone drop$", " boe drop$", " boe$",
    " drop$", " and its entrance$", " entrance$", " dungeon$", " raid$", " chain$" }

local function variants(n)
    local out = { n }
    for _, pat in ipairs(SUFFIX) do
        local s = n:gsub(pat, "")
        if s ~= n and s ~= "" then out[#out + 1] = s end
    end
    return out
end

local function lookup(n)
    for _, v in ipairs(variants(n)) do
        local e = ALIAS[v]
        if e then return e end
    end
end

-- "head - tail", "head, tail" or "head: tail": the head names the instance, the tail may name its part
local function resolveCore(raw)
    local n = norm(raw)
    if n == "" then return nil end
    local e = lookup(n)
    if e then return { inst = e.inst, part = e.part } end
    local head, tail = tostring(raw):match("^(.-)%s+%-%s+(.+)$")
    if not head then head, tail = tostring(raw):match("^([^,:]+)[,:]%s*(.+)$") end
    if head then
        e = lookup(norm(head))
        if e then
            local part = e.part
            if not part and PARTWORD[e.inst] then part = PARTWORD[e.inst][norm(tail)] end
            return { inst = e.inst, part = part }
        end
    end
    return nil
end

local function bossPart(inst, boss)
    if type(boss) == "number" then return BOSS_BY_ID[inst] and BOSS_BY_ID[inst][boss] end
    if boss == nil then return nil end
    local names = BOSS_BY_NAME[inst]
    if not names then return nil end
    local n = norm(boss)
    if names[n] then return names[n] end
    -- "A or B" / "A and B" / "A, B": every named boss must agree
    local found, ok = nil, true
    local any = false
    for piece in (tostring(boss) .. " or "):gsub(" and ", " or "):gsub(", ", " or "):gmatch("(.-) or ") do
        piece = norm(piece)
        if piece ~= "" then
            any = true
            local k = names[piece]
            if not k or (found and found ~= k) then ok = false; break end
            found = k
        end
    end
    if any and ok then return found end
    return nil
end

-- ---- public functions ----------------------------------------------------------------------------------
function D.IsMultiPart(instId) return DEF[instId] ~= nil end

function D.Parts(instId) return DEF[instId] and DEF[instId].parts or nil end

function D.PartByKey(instId, key) return PART_BY_KEY[instId] and PART_BY_KEY[instId][key] or nil end

function D.PartOfBoss(instId, boss)
    local k = bossPart(instId, boss)
    if k then return k, PART_BY_KEY[instId][k] end
end

function D.PartOfNpc(npcId)
    local e = NPC[npcId]
    if e then return e[1], e[2], PART_BY_KEY[e[1]][e[2]] end
end

function D.ResolveName(name, boss)
    if type(name) ~= "string" or name == "" then return nil end
    local base = name:gsub("%s*%b()", "")
    if base:find("%s/%s") then return nil end -- "Stratholme / Scholomance ...": several instances, no single answer
    local inner
    for p in name:gmatch("%((.-)%)") do inner = p end
    local r = resolveCore(base)
    if r then
        if not r.part and inner and PARTWORD[r.inst] then r.part = PARTWORD[r.inst][norm(inner)] end
    elseif inner then
        r = resolveCore(inner)
    end
    if not r then return nil end
    local out = { instId = r.inst, partKey = r.part }
    if boss ~= nil and DEF[r.inst] then
        local bk = bossPart(r.inst, boss)
        if bk then
            if not out.partKey then out.partKey = bk
            elseif out.partKey ~= bk then out.conflict, out.bossPartKey = true, bk end
        end
    end
    return out
end

function D.Label(instId, partKey)
    local p = D.PartByKey(instId, partKey)
    return p and p.label or nil
end

function D.ShortLabel(instId, partKey)
    local p = D.PartByKey(instId, partKey)
    return p and p.short or nil
end

function D.Entrance(instId, partKey)
    local p = D.PartByKey(instId, partKey)
    return p and p.entrance or nil
end

function D.FinalOf(instId, partKey)
    local p = D.PartByKey(instId, partKey)
    return p and p.final or nil
end

function D.IsOptionalBoss(instId, boss)
    local def = DEF[instId]
    if not def then return false end
    local n = type(boss) == "number" and boss or norm(boss)
    for _, part in ipairs(def.parts) do
        for _, b in ipairs(part.bosses) do
            if b.optional and (b.id == n or norm(b.en) == n) then return true end
        end
    end
    return false
end

function D.RequiredParts(instId)
    local def, out = DEF[instId], {}
    if not def then return out end
    for _, part in ipairs(def.parts) do if not part.optional then out[#out + 1] = part.key end end
    return out
end

D.SameName = {}
--- Journal instances ({ id, en }) -> plain instance names resolvable by ResolveName. Built-in aliases always win.
function D.RegisterInstanceNames(list)
    local seen = {}
    for _, inst in ipairs(list or {}) do
        local n = norm(inst.en)
        if n ~= "" then
            seen[n] = seen[n] or {}
            seen[n][#seen[n] + 1] = inst.id
            if not ALIAS[n] then ALIAS[n] = { inst = inst.id } end
        end
    end
    for n, ids in pairs(seen) do if #ids > 1 then D.SameName[n] = ids end end
end
