local ADDON_NAME, CW = ...
local L = CW.L

-- Data of the Journal's Home and Guides pages (Wowhead Forever guides, 2026-12): the Heritage (Legacy) challenges about
-- dungeons, the raids that are out, and the Onyxia's Lair attunement chain. Quest titles are not kept here: the client gives them.
local LG = {}
CW.Legacy = LG

-- Spelunker challenges. `names` = the achievement-like name in English and French (matched against the game's own list);
-- each entry is a dungeon (several instance ids = "or"), a wing of one when `wing` is set.
LG.TIERS = {
    { key = "novice", name = L["Novice Spelunker"], names = { "Novice Spelunker", "Spéléologue novice" }, dungeons = {
        { ids = { 389, 3065 } }, { ids = { 43 } }, { ids = { 33 } }, { ids = { 2999 } }, { ids = { 36 } }, { ids = { 2998 } },
    } },
    { key = "experienced", name = L["Experienced Spelunker"], names = { "Experienced Spelunker", "Spéléologue expérimenté" }, dungeons = {
        { ids = { 2959 } }, { ids = { 90 } }, { ids = { 189 }, wing = "Graveyard" }, { ids = { 189 }, wing = "Armory" }, { ids = { 47 } },
        { ids = { 48 } }, { ids = { 2970 } }, { ids = { 189 }, wing = "Library" }, { ids = { 189 }, wing = "Cathedral" }, { ids = { 3039 } },
    } },
    { key = "master", name = L["Master Spelunker"], names = { "Master Spelunker", "Spéléologue expert" }, dungeons = {
        { ids = { 129 } }, { ids = { 209 } }, { ids = { 2994 } }, { ids = { 230 } }, { ids = { 229 }, wing = "Lower" }, { ids = { 289 } },
        { ids = { 329 }, wing = "Dead" }, { ids = { 429 }, wing = "North" }, { ids = { 3001 } }, { ids = { 70 } }, { ids = { 349 } },
        { ids = { 109 } }, { ids = { 2974 } }, { ids = { 229 }, wing = "Upper" }, { ids = { 329 }, wing = "Live" },
        { ids = { 429 }, wing = "East" }, { ids = { 429 }, wing = "West" },
    } },
}
-- the wings' names as the game writes them (L keys, the journal data has one instance for all wings)
LG.WINGS = { Graveyard = L["Graveyard"], Armory = L["Armory"], Library = L["Library"], Cathedral = L["Cathedral"], Lower = L["Lower"],
    Upper = L["Upper"], Dead = L["Dead"], Live = L["Live"], North = L["North"], East = L["East"], West = L["West"] }

-- wing token of a challenge entry -> part key of CW.Dungeons (the cleared marks of the journal are kept per part)
LG.WING_PART = { Graveyard = "GRAVEYARD", Armory = "ARMORY", Library = "LIBRARY", Cathedral = "CATHEDRAL", Lower = "LBRS", Upper = "UBRS",
    Dead = "UNDEAD", Live = "LIVE", North = "NORTH", East = "EAST", West = "WEST" }

-- Instances with a picture for the journal banner (TemperedWorks_Journal/Banners/<id>.tga, Tools/build_banners.py prints the list).
LG.BANNERS = { [33] = true, [34] = true, [36] = true, [43] = true, [47] = true, [48] = true, [70] = true, [90] = true, [109] = true, [129] = true,
    [189] = true, [209] = true, [229] = true, [230] = true, [289] = true, [329] = true, [349] = true, [389] = true, [429] = true, [2959] = true,
    [2998] = true, [2999] = true, [3065] = true }

-- Raids that are out. `open` = when they open (2026-12-09 15:00 PST, the global release), `names` = the Conqueror challenge.
-- Hyjal Summit and Barrow Deeps are not in the generated journal data (no loot is public): they are added by name, with synthetic ids
-- (a boss is matched by its name until the real encounter ids are known).
local OPEN = 1796857200
LG.RAIDS = {
    { id = 249, open = OPEN, names = { "Conqueror of the Lair" } },
    { id = 900001, open = OPEN, en = "Hyjal Summit", fr = "Sommet d'Hyjal", names = { "Conqueror of the Wilds" }, bosses = {
        "Bandalar", "Time-Lost Battalion", "Old Gloomlurker", "Kathris the Haunted", "Elder Minderel", "Council of Thorns", "The Wild King",
        "Ancient of Decay", "Sylvestris Dusksong", "Gharalis the Abyssal", "Anara Chillwind", "Tracker Stillwind", "Nythus the Dreambound" } },
    { id = 900002, open = OPEN, en = "Barrow Deeps", names = { "Conqueror of the Deeps" }, bosses = {
        "Chillhowl", "Khalith the Dreadspinner", "Amethrax", "Ravus and Darlissa", "Elder Tangleclaw", "Well of Sorrow",
        "Del'lynar Songwood", "Sonya Darkhallow" } },
}

-- Guides tab. A step = the quests it holds (ids, in order); a step is done when all are, in progress when one is in the log.
-- title = English fallback of the first quest (the client gives the real title).
LG.GUIDES = {
    { key = "onyxia", name = L["Onyxia's Lair attunement"], inst = 249, amulet = 16309, seal = 12344,
      intro = {
        L["Every raider needs the Drakefire Amulet in their bags (it does not have to be worn). It is the reward of a long faction quest chain."],
        L["The chain can be started before level 60 and takes many hours. Several steps need a group in Blackrock Depths and Blackrock Spire."],
        L["Opening the door to Upper Blackrock Spire needs the Seal of Ascension on one player of the group; they can leave afterwards."],
      },
      Alliance = {
        { q = { 4182 }, title = "Dragonkin Menace", where = L["Burning Steppes - Helendis Riverhorn, Morgan's Vigil"],
          note = L["Slay 15 Black Broodlings, 10 Black Dragonspawn, 4 Black Wyrmkin and a Black Drake in the east. The last three may need a group."] },
        { q = { 4183, 4184, 4185, 4186, 4223, 4224 }, title = "The True Masters", where = L["Burning Steppes, Redridge Mountains, Stormwind"],
          note = L["Six quests of the same name: carry messages to Solomon in Lakeshire, Bolvar in Stormwind, back, then to Ragged John."] },
        { q = { 4241 }, title = "Marshal Windsor", where = L["Blackrock Depths - detention block"],
          note = L["Enter Blackrock Depths and find Marshal Windsor in a cell, to the right shortly after the entrance."] },
        { q = { 4242 }, title = "Abandoned Hope", where = L["Burning Steppes - Marshal Maxwell"],
          note = L["Bring the bad news back to Maxwell. No follow-up now, but it lets you loot the item of the next quest."] },
        { q = { 4264 }, title = "A Crumpled Up Note", where = L["Blackrock Depths and its entrance"],
          note = L["The note drops from mobs in or near Blackrock Depths (the Quarry Slaves outside are easy). Hand it in to Windsor in his cell."] },
        { q = { 4282 }, title = "A Shred of Hope", where = L["Blackrock Depths - General Angerforge, Golem Lord Argelmach"],
          note = L["Kill both bosses and loot Windsor's Lost Information from each, then return to Windsor."] },
        { q = { 4322 }, title = "Jail Break!", where = L["Blackrock Depths - Marshal Windsor"],
          note = L["Escort quest: keep the whole group on the same stage and protect Windsor. Then see Maxwell in Burning Steppes."] },
        { q = { 6402 }, title = "Stormwind Rendezvous", where = L["Stormwind - city gates, Squire Rowe"],
          note = L["Speak with Squire Rowe to call Reginald Windsor. If someone is already doing it, wait for them to finish."] },
        { q = { 6403 }, title = "The Great Masquerade", where = L["Stormwind - from the gates to the Keep"],
          note = L["Escort Windsor to the Keep. Katrana Prestor reveals herself as Onyxia: tag the guards to get the credit."] },
        { q = { 6501 }, title = "The Dragon's Eye", where = L["Stormwind Keep, then Winterspring - Mazthoril"],
          note = L["Go through the Mazthoril cave (strong elites) to the rune that teleports you to Haleh. Group up, sneak or corpse run."] },
        { q = { 6502 }, title = "Drakefire Amulet", where = L["Upper Blackrock Spire - General Drakkisath"],
          note = L["Kill Drakkisath, loot his blood and hand it in to Haleh in Winterspring for the Drakefire Amulet."] },
      },
      Horde = {
        { q = { 4903 }, title = "Warlord's Command", where = L["Badlands - Warlord Goretooth, Kargath"],
          note = L["In Lower Blackrock Spire kill Highlord Omokk, War Master Voone and Overlord Wyrmthalak, and loot the Important Blackrock Documents."] },
        { q = { 4941 }, title = "Eitrigg's Wisdom", where = L["Orgrimmar - Eitrigg, then Thrall"],
          note = L["Speak with Eitrigg in the Valley of Wisdom, then with Thrall nearby."] },
        { q = { 4974 }, title = "For The Horde!", where = L["Upper Blackrock Spire - Warchief Rend Blackhand"],
          note = L["Kill Rend Blackhand, loot his head and bring it to Thrall in Orgrimmar."] },
        { q = { 6566 }, title = "What the Wind Carries", where = L["Orgrimmar - Thrall"],
          note = L["Listen to Thrall."] },
        { q = { 6567 }, title = "The Champion of the Horde", where = L["Desolace - Rexxar on the road"],
          note = L["Rexxar walks from Stonetalon to the Twin Colossals in Feralas. Run north from the Colossals to meet him."] },
        { q = { 6568 }, title = "The Testament of Rexxar", where = L["Western Plaguelands - Myranda the Hag"],
          note = L["Take Rexxar's Testament to Myranda the Hag, south of the region near Chillwind Camp."] },
        { q = { 6569 }, title = "Oculus Illusions", where = L["Upper Blackrock Spire - Black Dragonspawn"],
          note = L["Collect 20 Black Dragonspawn Eyes from the black dragonkin of Upper Blackrock Spire, then see Myranda."] },
        { q = { 6570 }, title = "Emberstrife", where = L["Dustwallow Marsh - Emberstrife's Den"],
          note = L["Enter the den in the south, put on the Amulet of Draconic Subversion and speak with Emberstrife."] },
        { q = { 6584, 6582, 6583, 6585 }, title = "The Test of Skulls", where = L["Tanaris, Winterspring, Swamp of Sorrows, Wetlands"],
          note = L["Kill four dragons, all needing a group: Chronalis, Scryer, Somnus, then Axtroz (the fourth only once the others are done)."] },
        { q = { 6601 }, title = "Ascension...", where = L["Desolace - Rexxar"],
          note = L["The disguise does not work in Blackrock Spire: show the Dull Drakefire Amulet to Rexxar."] },
        { q = { 6602 }, title = "Blood of the Black Dragon Champion", where = L["Upper Blackrock Spire - General Drakkisath"],
          note = L["Kill Drakkisath, loot his blood and bring it to Rexxar for the Drakefire Amulet."] },
      },
    },
}
