-- Tier 0.5 questline (Dungeon Set 2) in WoW Forever, from the Forever guides (not read from the game). Used by UI/EquipmentView.lua; texts in Data/EquipmentText.lua.
-- steps[i] = { n, part, q = quest ids (any one turned in = done: Forever re-numbered a few), name }; materials = { ids (alternatives), n (0 = several) };
-- classes[TOKEN] = { set, rows = { { spec, bracers, belt+gloves, boots+legs+shoulders, helm+chest } } } with each slot = { {itemID, English name}, ... }.
local ADDON_NAME, CW = ...
local L = CW.L

CW.Equipment = {
    level = 58,
    steps = {
        { n = 1, part = 1, q = { 84147 }, name = L["An Earnest Proposition"] },
        { n = 2, part = 1, q = { 8922 }, name = L["A Supernatural Device"] },
        { n = 3, part = 1, q = { 8921 }, name = L["The Ectoplasmic Distiller"] },
        { n = 4, part = 1, q = { 8924 }, name = L["Hunting for Ectoplasm"] },
        { n = 5, part = 1, q = { 8925 }, name = L["A Portable Power Source"] },
        { n = 6, part = 1, q = { 8928 }, name = L["A Shifty Merchant"] },
        { n = 7, part = 1, q = { 8977, 8978 }, name = L["Return to Deliana"] },
        { n = 8, part = 1, q = { 84163 }, name = L["Just Compensation"] },
        { n = 9, part = 2, q = { 8929 }, name = L["In Search of Anthion"] },
        { n = 10, part = 2, q = { 8945 }, name = L["Dead Man's Plea"] },
        { n = 11, part = 2, q = { 8946 }, name = L["Proof of Life"] },
        { n = 12, part = 2, q = { 8947 }, name = L["Anthion's Strange Request"] },
        { n = 13, part = 2, q = { 8948 }, name = L["Anthion's Old Friend"] },
        { n = 14, part = 2, q = { 8949 }, name = L["Falrin's Vendetta"] },
        { n = 15, part = 2, q = { 8950 }, name = L["The Instigator's Enchantment"] },
        { n = 16, part = 2, q = { 9015 }, name = L["The Challenge"] },
        { n = 17, part = 2, q = { 84182, 9022 }, name = L["Anthion's Parting Words"] },
        { n = 18, part = 3, q = { 8960 }, name = L["Bodley's Unfortunate Fate"] },
        { n = 19, part = 3, q = { 8961 }, name = L["Three Kings of Flame"] },
        { n = 20, part = 3, q = { 8962 }, name = L["Components of Importance"] },
        { n = 21, part = 3, q = { 8966 }, name = L["The Left Piece of Lord Valthalak's Amulet"] },
        { n = 22, part = 3, q = { 8970 }, name = L["I See Alcaz Island In Your Future..."] },
        { n = 23, part = 3, q = { 8985 }, name = L["More Components of Importance"] },
        { n = 24, part = 3, q = { 8989 }, name = L["The Right Piece of Lord Valthalak's Amulet"] },
        { n = 25, part = 3, q = { 8994 }, name = L["Final Preparations"] },
        { n = 26, part = 3, q = { 8995 }, name = L["Mea Culpa, Lord Valthalak"] },
        { n = 27, part = 3, q = { 8996 }, name = L["Return to Bodley"] },
        { n = 28, part = 3, q = { 8997 }, name = L["Back to the Beginning"] },
        { n = 29, part = 3, q = { 84197, 84195 }, name = L["Saving the Best for Last"] },
    },
    materials = {
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
        { ids = {  }, n = 0 },
    },
    names = {
    },
    classes = {
        DRUID = { set = L["Feralheart Raiment"], rows = {
            { L["Balance"], { { 226775, "Feralheart Wraps" } }, { { 226772, "Feralheart Sash" }, { 226777, "Feralheart Hands" } }, { { 226774, "Feralheart Galoshes" }, { 226779, "Feralheart Kilt" }, { 226778, "Feralheart Spaulders" } }, { { 226773, "Feralheart Cowl" }, { 226776, "Feralheart Vest" } } },
            { L["Feral DPS"], { { 226788, "Feralheart Bands" } }, { { 226789, "Feralheart Girdle" }, { 226793, "Feralheart Fists" } }, { { 226794, "Feralheart Walkers" }, { 226791, "Feralheart Trousers" }, { 226790, "Feralheart Epaulets" } }, { { 226792, "Feralheart Cap" }, { 226795, "Feralheart Tunic" } } },
            { L["Feral Tank"], { { 226796, "Feralheart Wristguards" } }, { { 226797, "Feralheart Waistguard" }, { 226802, "Feralheart Grips" } }, { { 226803, "Feralheart Treads" }, { 226799, "Feralheart Legguards" }, { 226798, "Feralheart Pauldrons" } }, { { 226801, "Feralheart Faceguard" }, { 226804, "Feralheart Armor" } } },
            { L["Restoration"], { { 226782, "Feralheart Bindings" } }, { { 226780, "Feralheart Cord" }, { 226784, "Feralheart Gauntlets" } }, { { 226781, "Feralheart Sandals" }, { 226787, "Feralheart Pants" }, { 226785, "Feralheart Mantle" } }, { { 226786, "Feralheart Headdress" }, { 226783, "Feralheart Embrace" } } },
        } },
        HUNTER = { set = L["Beastmaster Armor"], rows = {
            { L["All specs"], { { 226885, "Beastmaster's Bindings" } }, { { 226888, "Beastmaster's Belt" }, { 226883, "Beastmaster's Gauntlets" } }, { { 226881, "Beastmaster's Treads" }, { 226882, "Beastmaster's Pants" }, { 226884, "Beastmaster's Mantle" } }, { { 226887, "Beastmaster's Cap" }, { 226886, "Beastmaster's Tunic" } } },
        } },
        MAGE = { set = L["Sorcerer's Regalia"], rows = {
            { L["All specs"], { { 226929, "Sorcerer's Bindings" } }, { { 226934, "Sorcerer's Belt" }, { 226930, "Sorcerer's Gauntlets" } }, { { 226931, "Sorcerer's Sandals" }, { 226933, "Sorcerer's Leggings" }, { 226936, "Sorcerer's Mantle" } }, { { 226935, "Sorcerer's Crown" }, { 226932, "Sorcerer's Robes" } } },
        } },
        PALADIN = { set = L["Soulforge Armor"], rows = {
            { L["Holy"], { { 226977, "Soulforge Bindings" } }, { { 226978, "Soulforge Cord" }, { 226982, "Soulforge Fists" } }, { { 226983, "Soulforge Treads" }, { 226980, "Soulforge Leggings" }, { 226979, "Soulforge Epaulets" } }, { { 226981, "Soulforge Crown" }, { 226984, "Soulforge Embrace" } } },
            { L["Protection"], { { 226985, "Soulforge Wristguards" } }, { { 226986, "Soulforge Waistguard" }, { 226990, "Soulforge Handguards" } }, { { 226991, "Soulforge Sabatons" }, { 226988, "Soulforge Legguards" }, { 226987, "Soulforge Pauldrons" } }, { { 226989, "Soulforge Faceguard" }, { 226992, "Soulforge Chestguards" } } },
            { L["Retribution"], { { 226970, "Soulforge Bracers" } }, { { 226971, "Soulforge Belt" }, { 226975, "Soulforge Gauntlets" } }, { { 226974, "Soulforge Warboots" }, { 226972, "Soulforge Legplates" }, { 226969, "Soulforge Spaulders" } }, { { 226976, "Soulforge Greathelm" }, { 226973, "Soulforge Breastplate" } } },
        } },
        PRIEST = { set = L["Vestments of the Virtuous"], rows = {
            { L["Discipline and Holy"], { { 226949, "Virtuous Bracers" } }, { { 226948, "Virtuous Belt" }, { 226950, "Virtuous Mitts" } }, { { 226952, "Virtuous Sandals" }, { 226946, "Virtuous Skirt" }, { 226951, "Virtuous Mantle" } }, { { 226947, "Virtuous Crown" }, { 226945, "Virtuous Robe" } } },
            { L["Shadow"], { { 226953, "Virtuous Wraps" } }, { { 226954, "Virtuous Cord" }, { 226958, "Virtuous Hands" } }, { { 226959, "Virtuous Slippers" }, { 226956, "Virtuous Leggings" }, { 226955, "Virtuous Epaulets" } }, { { 226957, "Virtuous Cowl" }, { 226960, "Virtuous Gown" } } },
        } },
        ROGUE = { set = L["Darkmantle Armor"], rows = {
            { L["All specs"], { { 226830, "Darkmantle Bracers" } }, { { 226832, "Darkmantle Belt" }, { 226828, "Darkmantle Grips" } }, { { 226831, "Darkmantle Footpads" }, { 226827, "Darkmantle Pants" }, { 226826, "Darkmantle Spaulders" } }, { { 226829, "Darkmantle Cap" }, { 226825, "Darkmantle Tunic" } } },
        } },
        SHAMAN = { set = L["The Five Thunders"], rows = {
            { L["Elemental"], { { 227001, "Bindings of The Five Thunders" } }, { { 227008, "Cord of The Five Thunders" }, { 227006, "Gauntlets of The Five Thunders" } }, { { 227007, "Slippers of The Five Thunders" }, { 227005, "Kilt of The Five Thunders" }, { 227003, "Pauldrons of The Five Thunders" } }, { { 227002, "Coif of The Five Thunders" }, { 227004, "Vest of The Five Thunders" } } },
            { L["Enhancement"], { { 227017, "Bands of The Five Thunders" } }, { { 227018, "Girdle of The Five Thunders" }, { 227022, "Fists of The Five Thunders" } }, { { 227023, "Treads of The Five Thunders" }, { 227020, "Legplates of The Five Thunders" }, { 227019, "Spaulders of The Five Thunders" } }, { { 227021, "Face of The Five Thunders" }, { 227024, "Chain of The Five Thunders" } } },
            { L["Restoration"], { { 227009, "Bracers of The Five Thunders" } }, { { 227010, "Sash of The Five Thunders" }, { 227014, "Grasp of The Five Thunders" } }, { { 227015, "Greaves of The Five Thunders" }, { 227012, "Leggings of The Five Thunders" }, { 227011, "Mantle of The Five Thunders" } }, { { 227013, "Crown of The Five Thunders" }, { 227016, "Tunic of The Five Thunders" } } },
        } },
        WARLOCK = { set = L["Deathmist Raiment"], rows = {
            { L["All specs"], { { 226907, "Deathmist Bracers" } }, { { 226905, "Deathmist Belt" }, { 226911, "Deathmist Wraps" } }, { { 226908, "Deathmist Sandals" }, { 226910, "Deathmist Leggings" }, { 226912, "Deathmist Mantle" } }, { { 226909, "Deathmist Mask" }, { 226906, "Deathmist Robe" } } },
        } },
        WARRIOR = { set = L["Battlegear of Heroism"], rows = {
            { L["Arms and Fury"], { { 226863, "Bracers of Heroism" } }, { { 226864, "Belt of Heroism" }, { 226861, "Gauntlets of Heroism" } }, { { 226857, "Battleboots of Heroism" }, { 226859, "Legplates of Heroism" }, { 226858, "Spaulders of Heroism" } }, { { 226860, "Crown of Heroism" }, { 226862, "Breastplate of Heroism" } } },
            { L["Protection"], { { 226865, "Wristguards of Heroism" } }, { { 226866, "Waistguard of Heroism" }, { 226870, "Handguards of Heroism" } }, { { 226871, "Sabatons of Heroism" }, { 226868, "Legguards of Heroism" }, { 226867, "Pauldrons of Heroism" } }, { { 226869, "Faceguard of Heroism" }, { 226872, "Chestguard of Heroism" } } },
        } },
    },
}
