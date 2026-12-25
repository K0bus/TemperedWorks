-- Talent builds (DRUID): the "Talent Point Order" of the Method WoW Forever class guides, written by hand. Schema: docs/advisor/guides-de-classe.md (section Talents)
local ADDON_NAME, CW = ...

CW.ClassTalents = CW.ClassTalents or {}
CW.ClassTalents.DRUID = CW.ClassTalents.DRUID or {}

CW.ClassTalents.DRUID.BALANCE = {
    { name = "Core Build",
      order = {
        { 10, 17063, "Nature's Focus" }, { 11, 17063, "Nature's Focus" }, { 12, 17063, "Nature's Focus" }, { 13, 17063, "Nature's Focus" },
        { 14, 17063, "Nature's Focus" }, { 15, 17069, "Naturalist" }, { 16, 17069, "Naturalist" }, { 17, 17069, "Naturalist" },
        { 18, 17069, "Naturalist" }, { 19, 17069, "Naturalist" }, { 20, 17106, "Reflection" }, { 21, 17106, "Reflection" },
        { 22, 17106, "Reflection" }, { 23, 16814, "Starlight Wrath" }, { 24, 16814, "Starlight Wrath" }, { 25, 16814, "Starlight Wrath" },
        { 26, 1223081, "Genesis" }, { 27, 16814, "Starlight Wrath" }, { 28, 1223081, "Genesis" }, { 29, 1223081, "Genesis" },
        { 30, 16814, "Starlight Wrath" }, { 31, 1223081, "Genesis" }, { 32, 1223081, "Genesis" }, { 33, 16845, "Moonglow" },
        { 34, 16845, "Moonglow" }, { 35, 16845, "Moonglow" }, { 36, 16821, "Moon and Stars" }, { 37, 16821, "Moon and Stars" },
        { 38, 1223082, "Nature's Majesty" }, { 39, 1223082, "Nature's Majesty" }, { 40, 16819, "Nature's Reach" }, { 41, 16819, "Nature's Reach" },
        { 42, 1223083, "Nature's Splendor" }, { 43, 16909, "Vengeance" }, { 44, 16909, "Vengeance" }, { 45, 16909, "Vengeance" },
        { 46, 16909, "Vengeance" }, { 47, 16909, "Vengeance" }, { 48, 408248, "Eclipse" }, { 49, 408248, "Eclipse" },
        { 50, 16880, "Nature's Grace" }, { 51, 408248, "Eclipse" }, { 52, 5570, "Insect Swarm" }, { 53, 24858, "Moonkin Form" } } },
}

CW.ClassTalents.DRUID.FERAL = {
    { name = "Mono Cat / Pure Dps",
      order = {
        { 10, 16934, "Ferocity" }, { 11, 16934, "Ferocity" }, { 12, 16934, "Ferocity" }, { 13, 16934, "Ferocity" },
        { 14, 16934, "Ferocity" }, { 15, 17056, "Furor" }, { 16, 17056, "Furor" }, { 17, 17056, "Furor" },
        { 18, 17002, "Feral Swiftness" }, { 19, 17002, "Feral Swiftness" }, { 20, 16966, "Shredding Attacks" }, { 21, 16966, "Shredding Attacks" },
        { 22, 16966, "Shredding Attacks" }, { 23, 16998, "Savage Fury" }, { 24, 16998, "Savage Fury" }, { 25, 1238122, "Feral Charge" },
        { 26, 16942, "Sharpened Claws" }, { 27, 16942, "Sharpened Claws" }, { 28, 16972, "Predatory Strikes" }, { 29, 16972, "Predatory Strikes" },
        { 30, 16972, "Predatory Strikes" }, { 31, 1328613, "Predatory Discipline" }, { 32, 16958, "Blood Frenzy" }, { 33, 16958, "Blood Frenzy" },
        { 34, 1223242, "Natural Instinct" }, { 35, 1223242, "Natural Instinct" }, { 36, 17007, "Leader of the Pack" }, { 37, 1223246, "Rend and Tear" },
        { 38, 1223246, "Rend and Tear" }, { 39, 1223246, "Rend and Tear" }, { 40, 1223246, "Rend and Tear" }, { 41, 1322605, "Shifting Power" },
        { 42, 17003, "Heart of the Wild" }, { 43, 17003, "Heart of the Wild" }, { 44, 17003, "Heart of the Wild" }, { 45, 17003, "Heart of the Wild" },
        { 46, 17003, "Heart of the Wild" }, { 47, 1223081, "Genesis" }, { 48, 1223081, "Genesis" }, { 49, 1223081, "Genesis" },
        { 50, 1223081, "Genesis" }, { 51, 1223081, "Genesis" }, { 52, 1223082, "Nature's Majesty" }, { 53, 1223082, "Nature's Majesty" },
        { 54, 16819, "Nature's Reach" }, { 55, 16819, "Nature's Reach" }, { 56, 17069, "Naturalist" }, { 57, 17069, "Naturalist" },
        { 58, 17069, "Naturalist" }, { 59, 17069, "Naturalist" }, { 60, 17069, "Naturalist" } } },
    { name = "Cat / Bear Hybrid",
      order = {
        { 10, 16934, "Ferocity" }, { 11, 16934, "Ferocity" }, { 12, 16934, "Ferocity" }, { 13, 16934, "Ferocity" },
        { 14, 16934, "Ferocity" }, { 15, 17002, "Feral Swiftness" }, { 16, 17002, "Feral Swiftness" }, { 17, 16947, "Feral Instinct" },
        { 18, 16947, "Feral Instinct" }, { 19, 16947, "Feral Instinct" }, { 20, 16998, "Savage Fury" }, { 21, 16998, "Savage Fury" },
        { 22, 1238122, "Feral Charge" }, { 23, 16942, "Sharpened Claws" }, { 24, 16942, "Sharpened Claws" }, { 25, 1328617, "Lacerate" },
        { 26, 16972, "Predatory Strikes" }, { 27, 16972, "Predatory Strikes" }, { 28, 16972, "Predatory Strikes" }, { 29, 1328613, "Predatory Discipline" },
        { 30, 17007, "Leader of the Pack" }, { 31, 1223242, "Natural Instinct" }, { 32, 1223242, "Natural Instinct" }, { 33, 16929, "Thick Hide" },
        { 34, 16929, "Thick Hide" }, { 35, 1223246, "Rend and Tear" }, { 36, 1223246, "Rend and Tear" }, { 37, 1223246, "Rend and Tear" },
        { 38, 1223246, "Rend and Tear" }, { 39, 16929, "Thick Hide" }, { 40, 407995, "Primal Bite" }, { 41, 1322605, "Shifting Power" },
        { 42, 17003, "Heart of the Wild" }, { 43, 17003, "Heart of the Wild" }, { 44, 17003, "Heart of the Wild" }, { 45, 17003, "Heart of the Wild" },
        { 46, 17003, "Heart of the Wild" }, { 47, 17069, "Naturalist" }, { 48, 17069, "Naturalist" }, { 49, 17069, "Naturalist" },
        { 50, 17069, "Naturalist" }, { 51, 17069, "Naturalist" }, { 52, 1223081, "Genesis" }, { 53, 1223081, "Genesis" },
        { 54, 1223081, "Genesis" }, { 55, 1223081, "Genesis" }, { 56, 1223081, "Genesis" }, { 57, 1223082, "Nature's Majesty" },
        { 58, 1223082, "Nature's Majesty" }, { 59, 16819, "Nature's Reach" }, { 60, 16819, "Nature's Reach" } } },
}

CW.ClassTalents.DRUID.FERALTANK = {
    { name = "Main Bear Spec",
      order = {
        { 10, 17003, "Heart of the Wild" }, { 11, 17003, "Heart of the Wild" }, { 12, 17003, "Heart of the Wild" }, { 13, 17003, "Heart of the Wild" },
        { 14, 17003, "Heart of the Wild" }, { 15, 17069, "Naturalist" }, { 16, 17069, "Naturalist" }, { 17, 17069, "Naturalist" },
        { 18, 17069, "Naturalist" }, { 19, 17069, "Naturalist" }, { 20, 16934, "Ferocity" }, { 21, 16934, "Ferocity" },
        { 22, 16934, "Ferocity" }, { 23, 16934, "Ferocity" }, { 24, 16934, "Ferocity" }, { 25, 17002, "Feral Swiftness" },
        { 26, 17002, "Feral Swiftness" }, { 27, 16947, "Feral Instinct" }, { 28, 16947, "Feral Instinct" }, { 29, 16947, "Feral Instinct" },
        { 30, 16929, "Thick Hide" }, { 31, 16929, "Thick Hide" }, { 32, 16929, "Thick Hide" }, { 33, 16942, "Sharpened Claws" },
        { 34, 16942, "Sharpened Claws" }, { 35, 1238122, "Feral Charge" }, { 36, 16998, "Savage Fury" }, { 37, 16998, "Savage Fury" },
        { 38, 16966, "Shredding Attacks" }, { 39, 16966, "Shredding Attacks" }, { 40, 16966, "Shredding Attacks" }, { 41, 16972, "Predatory Strikes" },
        { 42, 16972, "Predatory Strikes" }, { 43, 16972, "Predatory Strikes" }, { 44, 1328617, "Lacerate" }, { 45, 1328613, "Predatory Discipline" },
        { 46, 1223242, "Natural Instinct" }, { 47, 1223242, "Natural Instinct" }, { 48, 17007, "Leader of the Pack" }, { 49, 1223246, "Rend and Tear" },
        { 50, 1223246, "Rend and Tear" }, { 51, 1223246, "Rend and Tear" }, { 52, 1223246, "Rend and Tear" }, { 53, 1223246, "Rend and Tear" },
        { 54, 407995, "Primal Bite" }, { 55, 1322605, "Shifting Power" }, { 56, 417051, "Natural Reaction" }, { 57, 417051, "Natural Reaction" },
        { 58, 417051, "Natural Reaction" }, { 59, 417051, "Natural Reaction" }, { 60, 417051, "Natural Reaction" } } },
}

CW.ClassTalents.DRUID.RESTORATION = {
    { name = "Suggested Resto Build",
      order = {
        { 10, 1223081, "Genesis" }, { 11, 1223081, "Genesis" }, { 12, 1223081, "Genesis" }, { 13, 1223081, "Genesis" },
        { 14, 1223081, "Genesis" }, { 15, 1223082, "Nature's Majesty" }, { 16, 1223082, "Nature's Majesty" }, { 17, 16845, "Moonglow" },
        { 18, 16845, "Moonglow" }, { 19, 16845, "Moonglow" }, { 20, 1223083, "Nature's Splendor" }, { 21, 17063, "Nature's Focus" },
        { 22, 17063, "Nature's Focus" }, { 23, 17063, "Nature's Focus" }, { 24, 17063, "Nature's Focus" }, { 25, 17063, "Nature's Focus" },
        { 26, 17003, "Heart of the Wild" }, { 27, 17003, "Heart of the Wild" }, { 28, 17003, "Heart of the Wild" }, { 29, 17003, "Heart of the Wild" },
        { 30, 17003, "Heart of the Wild" }, { 31, 17069, "Naturalist" }, { 32, 17069, "Naturalist" }, { 33, 17069, "Naturalist" },
        { 34, 17069, "Naturalist" }, { 35, 17069, "Naturalist" }, { 36, 17106, "Reflection" }, { 37, 17106, "Reflection" },
        { 38, 17106, "Reflection" }, { 39, 17104, "Gift of Nature" }, { 40, 17104, "Gift of Nature" }, { 41, 17104, "Gift of Nature" },
        { 42, 17104, "Gift of Nature" }, { 43, 17104, "Gift of Nature" }, { 44, 1328621, "Bloom" }, { 45, 17111, "Improved Rejuvenation" },
        { 46, 17111, "Improved Rejuvenation" }, { 47, 17111, "Improved Rejuvenation" }, { 48, 18562, "Swiftmend" }, { 49, 1309631, "Living Spirit" },
        { 50, 1309631, "Living Spirit" }, { 51, 1309631, "Living Spirit" }, { 52, 17116, "Nature's Swiftness" }, { 53, 17123, "Improved Tranquility" },
        { 54, 17123, "Improved Tranquility" }, { 55, 17074, "Improved Regrowth" }, { 56, 17074, "Improved Regrowth" }, { 57, 17074, "Improved Regrowth" },
        { 58, 17074, "Improved Regrowth" }, { 59, 17074, "Improved Regrowth" }, { 60, 408120, "Wild Growth" } } },
}
