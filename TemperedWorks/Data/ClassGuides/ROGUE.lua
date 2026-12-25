-- Class guide data (ROGUE): Method WoW Forever class guides (https://www.method.gg/wow-forever/class-guides), written by hand from the pages. Schema: docs/advisor/guides-de-classe.md
local ADDON_NAME, CW = ...

CW.ClassGuides = CW.ClassGuides or {}
CW.ClassGuides.ROGUE = CW.ClassGuides.ROGUE or {}

local R = CW.ClassGuides.ROGUE
local T05 = "Tier 0.5 Quest Chain: "
local TUR = "Tarnished Undermine Reals"
local function I(slot, id, name, kind, where, boss)
    return { slot = slot, id = id, name = name, kind = kind, where = where, boss = boss }
end

-- Shared across the three specs (identical on every Method page)
local STATS = {
    { "Weapon Damage", "By far the biggest outright increase: many abilities scale with weapon damage and the specs are auto-attack focused." },
    { "Hit and Expertise", "Removes missed and dodged attacks, which raises damage potential." },
    { "Agility", "Primary stat: Attack Power, auto-attack damage and a little Critical Strike." },
    { "Critical Strike", "Chance to deal 200% damage." },
    { "Strength", "Also gives Attack Power but no Critical Strike; slightly worse than Agility." },
    { "Stamina", "Health only; take it when it costs nothing else." },
}
local STATS_NOTE = "Weapon Damage > Hit = Expertise > Agility > Critical Strike > Strength > Stamina. When looking for upgrades, prioritise Hit Chance and Agility."
local ENCHANTS = {
    { "Head", "Core Armor Kit" },
    { "Neck", "Enchant Necklace - Agility", 1249059 },
    { "Back", "Enchant Cloak - Agility", 1219587 },
    { "Chest", "Enchant Chest - Greater Stats", 20025 },
    { "Wrist", "Enchant Bracer - Superior Agility", 1248599 },
    { "Gloves", "Enchant Gloves - Superior Agility", 25080 },
    { "Legs", "Core Armor Kit" },
    { "Boots", "Enchant Boots - Minor Speed", 13890 },
    { "Main Hand", "Enchant Weapon - Crusader", 20034 },
    { "Off Hand", "Enchant Weapon - Agility", 23800 },
}
local CONSUMABLES = {
    { id = 274273, name = "Flask of Natural Accuracy", note = "Flask" },
    { id = 13452, name = "Elixir of the Mongoose", note = "Elixir" },
    { id = 250943, name = "Major Frenzy Potion", note = "Potion" },
    { id = 13928, name = "Grilled Squid", note = "Food" },
    { id = 7676, name = "Thistle Tea", note = "Misc" },
    { id = 2892, name = "Deadly Poison", note = "Weapon buff, with Instant Poison" },
    { id = 6947, name = "Instant Poison", note = "Weapon buff, with Deadly Poison" },
    { id = 18262, name = "Elemental Sharpening Stone", note = "Apply to your weapons in addition to poisons" },
    { id = 14530, name = "Heavy Runecloth Bandage", note = "Vital defensive consumable in raid encounters" },
    { id = 13446, name = "Major Healing Potion", note = "Best healing potion; use together with the bandage" },
}
local RACES = { "Gnome", "Orc" }
local COMMON_TIPS = {
    "Aim for 100% Slice and Dice uptime, never overcap Energy and never waste Combo Points.",
    "Use your cooldowns as often and as effectively as you can.",
    "With a Warrior in the group you do not need to cast Expose Armor.",
    "Use Deadly Poison and Instant Poison on your weapons; other poisons see little use outside PvP.",
    "Vanish re-applies Garrote; only use Garrote if the target will survive its whole duration. Cheap Shot from Stealth can reduce incoming damage, and Sap no longer breaks Stealth.",
    "Evasion mitigates damage on big pulls or when you pull threat, Feint helps another player retake aggro, Sprint does not break Stealth, and Kick, Gouge and Cheap Shot lock down dangerous enemies.",
    "Gnome (Alliance): Eureka! gives an on-demand damage boost and lowers the Energy cost of the next 3 damaging abilities. Orc (Horde): Blood Fury gives on-demand Attack Power. Method says any race is viable.",
    "Professions: Leatherworking (with Skinning) for gear upgrades and armor kits; Engineering (with Mining) for grenades, repair bot and utility.",
}
local function tips(extra)
    local t = {}
    for _, v in ipairs(extra or {}) do t[#t + 1] = v end
    for _, v in ipairs(COMMON_TIPS) do t[#t + 1] = v end
    return t
end

R.ASSASSINATION = {
    role = "DPS",
    name = "Assassination",
    url = "https://www.method.gg/wow-forever/class-guides/assassination-rogue",
    intro = "Traditional combo-point rotation: build with Mutilate or Sinister Strike, keep Slice and Dice up and spend the excess on Eviscerate. Method gives two builds: Mutilate and Combat Venom.",
    strengths = {
        "Poison focused: poison damage bypasses armor",
        "Suffers the least from applying Expose Armor",
        "Survivability: Evasion, Vanish and Feint",
    },
    weaknesses = {
        "Suffers from extended downtime",
        "Nature immunity: the spec loses viability on encounters that include it",
        "With Expose Armor matching Sunder Armor, little outside raw damage to help earn a raid spot",
    },
    stats = STATS,
    statsNote = STATS_NOTE,
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS (Mutilate)", items = {
                I("Head", 226829, "Darkmantle Cap", "quest", T05 .. "Part 4"),
                I("Neck", 15411, "Mark of Fordring", "quest", "In Dreams"),
                I("Shoulders", 15058, "Stormshroud Shoulders", "craft", "Leatherworking"),
                I("Back", 272414, "Howler's Furs", "currency", TUR),
                I("Chest", 226825, "Darkmantle Tunic", "quest", T05 .. "Part 4"),
                I("Wrist", 226830, "Darkmantle Bracers", "quest", T05 .. "Part 1"),
                I("Gloves", 21278, "Stormshroud Gloves", "craft", "Leatherworking"),
                I("Belt", 272395, "Assassin's Waistguard", "currency", TUR),
                I("Legs", 15057, "Stormshroud Pants", "craft", "Leatherworking"),
                I("Boots", 226831, "Darkmantle Footpads", "quest", T05 .. "Part 3"),
                I("Ring1", 19325, "Don Julio's Band", "rep", "Alterac Valley, Exalted"),
                I("Ring2", 272408, "Cutthroat's Signet", "currency", TUR),
                I("Trinket1", 11815, "Hand of Justice", "dungeon", "Blackrock Depths", "Emperor Dagran Thaurissan"),
                I("Trinket2", 22321, "Heart of Wyrmthalak", "dungeon", "Blackrock Spire", "Overlord Wyrmthalak"),
                I("MainHand", 12590, "Felstriker", "dungeon", "Blackrock Spire", "Warchief Rend Blackhand"),
                I("OffHand", 18392, "Distracting Dagger", "dungeon", "Dire Maul", "Prince Tortheldrin"),
                I("Ranged", 18323, "Satyr's Bow", "dungeon", "Dire Maul", "Zevrim Thornhoof"),
            } },
            { id = "alternatives", name = "Pre-Raid Alternatives", items = {
                I("Head", 16707, "Shadowcraft Cap", "dungeon", "Scholomance", "Darkmaster Gandling"),
                I("Neck", 22150, "Beads of Ogre Might", "quest", "Dire Maul (quest reward)"),
                I("Shoulders", 16708, "Shadowcraft Spaulders", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Back", 13340, "Cape of the Black Baron", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Chest", 252483, "Dawn Armor", "craft", "Leatherworking"),
                I("Wrist", 16710, "Shadowcraft Bracers", "dungeon", "Scholomance (BoE drop)"),
                I("Gloves", 15063, "Devilsaur Gauntlets", "craft", "Leatherworking"),
                I("Belt", 16713, "Shadowcraft Belt", "dungeon", "Blackrock Spire", "Quartermaster Zigris"),
                I("Legs", 15062, "Devilsaur Leggings", "craft", "Leatherworking"),
                I("Boots", 16711, "Shadowcraft Boots", "dungeon", "Scholomance", "Rattlegore"),
                I("Ring1", 17713, "Blackstone Ring", "dungeon", "Maraudon", "Princess Theradras"),
                I("Ring2", 18500, "Tarnished Elven Ring", "dungeon", "Dire Maul", "Gordok Tribute"),
                I("Trinket1", 13965, "Blackhand's Breadth", "quest", "Blackrock Spire (quest reward)"),
                I("Trinket2", 280065, "Behemoth Bones", "dungeon", "Blackmaw Hold", "Blackmaw Behemoth"),
                I("MainHand", 12709, "Pip's Skinner", "dungeon", "Blackrock Spire", "The Beast"),
                I("OffHand", 13368, "Bonescraper", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Ranged", 280020, "Deep Jungle Rifle", "dungeon", "The Shaper's Terrace", "Thunderhoof"),
            } },
            { id = "combatvenom", name = "Combat Venom weapons", items = {
                I("MainHand", 22384, "Persuader", "craft", "Blacksmithing"),
                I("OffHand", 871, "Flurry Axe", "world", "World drop (BoE)"),
            } },
        },
    },
    rotation = {
        intro = "Resource and buff management: build Combo Points with Mutilate (or Sinister Strike on the Combat Venom build) and spend them on Slice and Dice and Eviscerate. Apply Deadly Poison and Instant Poison before combat.",
        sections = {
            { name = "Mutilate opener", steps = {
                { "Mutilate", 399956 },
                { "Vanish, then Garrote", 1857 },
                { "Shank", 1329549 },
                { "Slice and Dice", 6774 },
                { "Cold Blood, then Eviscerate at 5 Combo Points", 14177 },
            } },
            { name = "Mutilate rotation", steps = {
                { "Use Vanish to apply Garrote", 1857 },
                { "Maintain Slice and Dice with 1 Combo Point", 6774 },
                { "Cast Mutilate as your primary Combo Point builder", 399956 },
                { "Use Shank as often as possible without wasting Energy", 1329549 },
                { "Cast Eviscerate at 5 Combo Points", 31016 },
            } },
            { name = "Combat Venom opener", steps = {
                { "Blade Flurry", 13877 },
                { "Sinister Strike", 11294 },
                { "Vanish, then Garrote", 1857 },
                { "Shank", 1329549 },
                { "Slice and Dice", 6774 },
                { "Cold Blood, then Eviscerate at 5 Combo Points", 14177 },
            } },
            { name = "Combat Venom rotation", steps = {
                { "Use Vanish to apply Garrote", 1857 },
                { "Maintain Slice and Dice with as few Combo Points as possible", 6774 },
                { "Cast Sinister Strike as your primary Combo Point builder", 11294 },
                { "Use Shank as often as possible without wasting Energy", 1329549 },
                { "Cast Eviscerate at 5 Combo Points", 31016 },
            } },
        },
        playstyle = {
            "Combat Venom prefers non-dagger weapons (Persuader and Flurry Axe) with Sinister Strike as the builder.",
        },
    },
    tips = tips({ "Method marks the full BIS, tier set and trinket sections as work in progress; the gear shown is the pre-raid list for the Mutilate build." }),
    enchants = ENCHANTS,
    consumables = CONSUMABLES,
    races = RACES,
}

R.COMBAT = {
    role = "DPS",
    name = "Combat",
    url = "https://www.method.gg/wow-forever/class-guides/combat-rogue",
    intro = "Traditional combo-point rotation: build with Sinister Strike or Backstab, keep Slice and Dice up and spend the excess on Eviscerate. Method gives two builds: Sinister Strike and Backstab.",
    strengths = {
        "Auto-attack focused: little reliance on poison or bleed uptime",
        "Strong cleave profile",
        "Strong burst windows",
        "Survivability: Evasion, Vanish and Feint",
    },
    weaknesses = {
        "Suffers from downtime",
        "With Expose Armor matching Sunder Armor, little outside raw damage to help earn a raid spot",
    },
    stats = STATS,
    statsNote = STATS_NOTE,
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS (Sinister Strike)", items = {
                I("Head", 226829, "Darkmantle Cap", "quest", T05 .. "Part 4"),
                I("Neck", 15411, "Mark of Fordring", "quest", "In Dreams"),
                I("Shoulders", 226826, "Darkmantle Spaulders", "quest", T05 .. "Part 3"),
                I("Back", 272414, "Howler's Furs", "currency", TUR),
                I("Chest", 252483, "Dawn Armor", "craft", "Leatherworking"),
                I("Wrist", 226830, "Darkmantle Bracers", "quest", T05 .. "Part 1"),
                I("Gloves", 15063, "Devilsaur Gauntlets", "craft", "Leatherworking"),
                I("Belt", 272395, "Assassin's Waistguard", "currency", TUR),
                I("Legs", 15062, "Devilsaur Leggings", "craft", "Leatherworking"),
                I("Boots", 226831, "Darkmantle Footpads", "quest", T05 .. "Part 3"),
                I("Ring1", 19325, "Don Julio's Band", "rep", "Alterac Valley, Exalted"),
                I("Ring2", 272408, "Cutthroat's Signet", "currency", TUR),
                I("Trinket1", 11815, "Hand of Justice", "dungeon", "Blackrock Depths", "Emperor Dagran Thaurissan"),
                I("Trinket2", 22321, "Heart of Wyrmthalak", "dungeon", "Blackrock Spire", "Overlord Wyrmthalak"),
                I("MainHand", 22384, "Persuader", "craft", "Blacksmithing"),
                I("OffHand", 871, "Flurry Axe", "world", "World drop (BoE)"),
                I("Ranged", 18323, "Satyr's Bow", "dungeon", "Dire Maul", "Zevrim Thornhoof"),
            } },
            { id = "alternatives", name = "Pre-Raid Alternatives", items = {
                I("Head", 16707, "Shadowcraft Cap", "dungeon", "Scholomance", "Darkmaster Gandling"),
                I("Neck", 22150, "Beads of Ogre Might", "quest", "Dire Maul (quest reward)"),
                I("Shoulders", 16708, "Shadowcraft Spaulders", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Back", 13340, "Cape of the Black Baron", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Chest", 252483, "Dawn Armor", "craft", "Leatherworking"),
                I("Wrist", 16710, "Shadowcraft Bracers", "dungeon", "Scholomance (BoE drop)"),
                I("Gloves", 15063, "Devilsaur Gauntlets", "craft", "Leatherworking"),
                I("Belt", 16713, "Shadowcraft Belt", "dungeon", "Blackrock Spire", "Quartermaster Zigris"),
                I("Legs", 15062, "Devilsaur Leggings", "craft", "Leatherworking"),
                I("Boots", 16711, "Shadowcraft Boots", "dungeon", "Scholomance", "Rattlegore"),
                I("Ring1", 17713, "Blackstone Ring", "dungeon", "Maraudon", "Princess Theradras"),
                I("Ring2", 18500, "Tarnished Elven Ring", "dungeon", "Dire Maul", "Gordok Tribute"),
                I("Trinket1", 13965, "Blackhand's Breadth", "quest", "Blackrock Spire (quest reward)"),
                I("Trinket2", 280065, "Behemoth Bones", "dungeon", "Blackmaw Hold", "Blackmaw Behemoth"),
                I("MainHand", 280012, "Talon of Tor'Rel", "dungeon", "The Shaper's Terrace", "Tor'Rel"),
                I("OffHand", 12783, "Heartseeker", "craft", "Blacksmithing"),
                I("Ranged", 280020, "Deep Jungle Rifle", "dungeon", "The Shaper's Terrace", "Thunderhoof"),
            } },
            { id = "backstab", name = "Backstab weapons (daggers)", items = {
                I("MainHand", 12590, "Felstriker", "dungeon", "Blackrock Spire", "Warchief Rend Blackhand"),
                I("OffHand", 18392, "Distracting Dagger", "dungeon", "Dire Maul", "Prince Tortheldrin"),
            } },
        },
    },
    rotation = {
        intro = "Resource and buff management: build Combo Points with Sinister Strike or Backstab and spend them on Slice and Dice and Eviscerate. Apply Deadly Poison and Instant Poison before combat.",
        sections = {
            { name = "Sinister Strike opener", steps = {
                { "Blade Flurry", 13877 },
                { "Sinister Strike", 11294 },
                { "Vanish, then Garrote", 1285372 },
                { "Shank", 1329549 },
                { "Slice and Dice", 6774 },
                { "Adrenaline Rush", 13750 },
                { "Cold Blood, then Eviscerate at 5 Combo Points", 14177 },
            } },
            { name = "Sinister Strike rotation", steps = {
                { "Use Vanish to re-apply Garrote", 1285372 },
                { "Maintain Slice and Dice with as few Combo Points as possible", 6774 },
                { "Use Shank as often as possible without overcapping Energy", 1329549 },
                { "Cast Sinister Strike as your primary Combo Point builder", 11294 },
                { "Cast Eviscerate at 5 Combo Points", 31016 },
            } },
            { name = "Backstab opener", steps = {
                { "Blade Flurry", 13877 },
                { "Backstab", 11281 },
                { "Vanish, then Garrote", 1285372 },
                { "Shank", 1329549 },
                { "Slice and Dice", 6774 },
                { "Adrenaline Rush", 13750 },
                { "Cold Blood, then Eviscerate at 5 Combo Points", 14177 },
            } },
            { name = "Backstab rotation", steps = {
                { "Use Vanish to re-apply Garrote", 1285372 },
                { "Maintain Slice and Dice with as few Combo Points as possible", 6774 },
                { "Use Shank as often as possible without overcapping Energy", 1329549 },
                { "Cast Sinister Strike as your primary Combo Point builder (as printed on Method)", 11294 },
                { "Cast Eviscerate at 4 Combo Points to avoid overcapping from Puncturing Wounds", 31016 },
            } },
        },
        playstyle = {
            "The Backstab build cannot be played without daggers.",
        },
    },
    tips = tips({ "Method marks the full BIS, tier set and trinket sections as work in progress; the gear shown is the pre-raid list for the Sinister Strike build." }),
    enchants = ENCHANTS,
    consumables = CONSUMABLES,
    races = RACES,
}

R.SUBTLETY = {
    role = "DPS",
    name = "Subtlety",
    url = "https://www.method.gg/wow-forever/class-guides/subtlety-rogue",
    intro = "Traditional combo-point rotation built around Backstab-style builders; most Combo Points go to Slice and Dice and Rupture, the excess to Eviscerate. Spends more time dipping in and out of Stealth with Vanish and needs 100% Hemorrhage uptime. Method gives two builds: Deathmark and Hemo Seal Fate.",
    strengths = {
        "Bleed focused: does not suffer from extended downtime",
        "Survivability: Evasion, Vanish and Feint",
    },
    weaknesses = {
        "Bleed immunity: the spec loses viability on encounters that include it",
        "With Expose Armor matching Sunder Armor, little outside raw damage to help earn a raid spot",
    },
    stats = STATS,
    statsNote = STATS_NOTE,
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS (all builds)", items = {
                I("Head", 226829, "Darkmantle Cap", "quest", T05 .. "Part 4"),
                I("Neck", 15411, "Mark of Fordring", "quest", "In Dreams"),
                I("Shoulders", 15058, "Stormshroud Shoulders", "craft", "Leatherworking"),
                I("Back", 272414, "Howler's Furs", "currency", TUR),
                I("Chest", 226825, "Darkmantle Tunic", "quest", T05 .. "Part 4"),
                I("Wrist", 226830, "Darkmantle Bracers", "quest", T05 .. "Part 1"),
                I("Gloves", 21278, "Stormshroud Gloves", "craft", "Leatherworking"),
                I("Belt", 272395, "Assassin's Waistguard", "currency", TUR),
                I("Legs", 15057, "Stormshroud Pants", "craft", "Leatherworking"),
                I("Boots", 226831, "Darkmantle Footpads", "quest", T05 .. "Part 3"),
                I("Ring1", 19325, "Don Julio's Band", "rep", "Alterac Valley, Exalted"),
                I("Ring2", 272408, "Cutthroat's Signet", "currency", TUR),
                I("Trinket1", 11815, "Hand of Justice", "dungeon", "Blackrock Depths", "Emperor Dagran Thaurissan"),
                I("Trinket2", 22321, "Heart of Wyrmthalak", "dungeon", "Blackrock Spire", "Overlord Wyrmthalak"),
                I("MainHand", 12590, "Felstriker", "dungeon", "Blackrock Spire", "Warchief Rend Blackhand"),
                I("OffHand", 18392, "Distracting Dagger", "dungeon", "Dire Maul", "Prince Tortheldrin"),
                I("Ranged", 18323, "Satyr's Bow", "dungeon", "Dire Maul", "Zevrim Thornhoof"),
            } },
            { id = "alternatives", name = "Pre-Raid Alternatives", items = {
                I("Head", 16707, "Shadowcraft Cap", "dungeon", "Scholomance", "Darkmaster Gandling"),
                I("Neck", 22150, "Beads of Ogre Might", "quest", "Dire Maul (quest reward)"),
                I("Shoulders", 16708, "Shadowcraft Spaulders", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Back", 13340, "Cape of the Black Baron", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Chest", 252483, "Dawn Armor", "craft", "Leatherworking"),
                I("Wrist", 16710, "Shadowcraft Bracers", "dungeon", "Scholomance (BoE drop)"),
                I("Gloves", 15063, "Devilsaur Gauntlets", "craft", "Leatherworking"),
                I("Belt", 16713, "Shadowcraft Belt", "dungeon", "Blackrock Spire", "Quartermaster Zigris"),
                I("Legs", 15062, "Devilsaur Leggings", "craft", "Leatherworking"),
                I("Boots", 16711, "Shadowcraft Boots", "dungeon", "Scholomance", "Rattlegore"),
                I("Ring1", 17713, "Blackstone Ring", "dungeon", "Maraudon", "Princess Theradras"),
                I("Ring2", 18500, "Tarnished Elven Ring", "dungeon", "Dire Maul", "Gordok Tribute"),
                I("Trinket1", 13965, "Blackhand's Breadth", "quest", "Blackrock Spire (quest reward)"),
                I("Trinket2", 280065, "Behemoth Bones", "dungeon", "Blackmaw Hold", "Blackmaw Behemoth"),
                I("MainHand", 12709, "Pip's Skinner", "dungeon", "Blackrock Spire", "The Beast"),
                I("OffHand", 13368, "Bonescraper", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Ranged", 280020, "Deep Jungle Rifle", "dungeon", "The Shaper's Terrace", "Thunderhoof"),
            } },
        },
    },
    rotation = {
        intro = "Resource and buff management: build Combo Points with Hemorrhage and Shank, spend them on Slice and Dice, Rupture and Eviscerate (or Death Mark on the Deathmark build). Apply Deadly Poison and Instant Poison before combat.",
        sections = {
            { name = "Deathmark opener", steps = {
                { "Pre-cast Premeditation", 14183 },
                { "Slice and Dice", 6774 },
                { "Vanish, then Garrote", 1857 },
                { "Preparation", 14185 },
                { "Death Mark", 1316709 },
                { "Hemorrhage", 16511 },
                { "Shank", 1329549 },
                { "Rupture", 11275 },
            } },
            { name = "Deathmark rotation", steps = {
                { "Re-apply Garrote with Ghostly Strike, and Vanish when Ghostly Strike misses", 14278 },
                { "Maintain Slice and Dice with as few Combo Points as possible", 6774 },
                { "Maintain Rupture by casting it with 3 Combo Points", 11275 },
                { "Cast Death Mark with 5 Combo Points", 1316709 },
                { "Use Shank as often as possible without overcapping Energy", 1329549 },
                { "Cast Hemorrhage as your primary Combo Point builder", 16511 },
            } },
            { name = "Hemo Seal Fate opener", steps = {
                { "Pre-cast Premeditation", 14183 },
                { "Slice and Dice", 6774 },
                { "Vanish, then Garrote", 1857 },
                { "Hemorrhage", 16511 },
                { "Shank", 1329549 },
                { "Rupture", 11275 },
                { "Cold Blood, then Eviscerate at 5 Combo Points", 14177 },
            } },
            { name = "Hemo Seal Fate rotation", steps = {
                { "Re-apply Garrote with Ghostly Strike, and Vanish when Ghostly Strike misses", 14278 },
                { "Maintain Slice and Dice with as few Combo Points as possible", 6774 },
                { "Maintain Rupture by casting it with 3 Combo Points", 11275 },
                { "Use Shank as often as possible without overcapping Energy", 1329549 },
                { "Cast Hemorrhage as your primary Combo Point builder", 16511 },
                { "Cast Eviscerate with excess Combo Points", 31016 },
            } },
        },
        playstyle = {
            "Without a Warrior, casting Expose Armor would cost Rupture uptime.",
            "As Tri-Spec Ambush, you never cast Ambush out of Stealth.",
        },
    },
    tips = tips({ "Method marks the full BIS, tier set and trinket sections as work in progress; the gear shown is the pre-raid list, usable for all builds." }),
    enchants = ENCHANTS,
    consumables = CONSUMABLES,
    races = RACES,
}
