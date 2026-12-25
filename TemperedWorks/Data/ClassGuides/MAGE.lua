-- Class guide data (MAGE): Method WoW Forever class guides (https://www.method.gg/wow-forever/class-guides), written by hand from the pages. Schema: docs/advisor/guides-de-classe.md
local ADDON_NAME, CW = ...

CW.ClassGuides = CW.ClassGuides or {}
CW.ClassGuides.MAGE = CW.ClassGuides.MAGE or {}

-- Compact item row: slot, id, name, kind, where, boss
local function I(slot, id, name, kind, where, boss)
    return { slot = slot, id = id, name = name, kind = kind, where = where, boss = boss }
end
local T05 = "Tier 0.5 questline"
local REAL = "Tarnished Undermine Real"
local STORM = "Stormpike Guard / Frostwolf Clan, Exalted"
local DRAK = "Blackrock Spire questline (General Drakkisath's Demise / For The Horde!)"
local AVQ = "Alterac Valley (Hero of the Stormpike / Hero of the Frostwolf quest)"

local ENCHANTS_COMMON = {
    { "Head", "Arcanum of Focus", 18330 },
    { "Neck", "Enchant Necklace - Spell Power", 1249057 },
    { "Back", "Enchant Cloak - Superior Defense", 20015 },
    { "Chest", "Mystic Rugged Armor Kit", 252487 },
    { "Wrist", "Enchant Bracer - Greater Spellpower", 1220624 },
}
local function enchants(glovesRow)
    local t = {}
    for _, e in ipairs(ENCHANTS_COMMON) do t[#t + 1] = e end
    t[#t + 1] = glovesRow
    t[#t + 1] = { "Legs", "Arcanum of Focus", 18330 }
    t[#t + 1] = { "Boots", "Mystic Rugged Armor Kit", 252487 }
    t[#t + 1] = { "Two-hand weapon", "Enchant 2H Weapon - Spellblasting", 1219580 }
    t[#t + 1] = { "Main hand", "Enchant Weapon - Revelation", 1248805 }
    t[#t + 1] = { "Off hand", "Enchant Off-Hand - Wisdom", 1219579 }
    return t
end

local COMMON_CONS = {
    { id = 250937, name = "Major Spellblasting Potion", note = "DPS potion" },
    { id = 13446, name = "Major Healing Potion", note = "Health potion" },
    { id = 13444, name = "Major Mana Potion", note = "Mana potion" },
    { id = 8008, name = "Mana Ruby", note = "Mana gem" },
    { id = 13454, name = "Greater Arcane Elixir", note = "Elixir (elixirs stack)" },
    { id = 250341, name = "Greater Mageblood Elixir", note = "Elixir" },
    { id = 250335, name = "Elixir of Greater Fortitude", note = "Elixir" },
    { id = 250338, name = "Elixir of Sages", note = "Elixir" },
}
local function consumables(extra, scroll)
    local t = {}
    for _, c in ipairs(COMMON_CONS) do t[#t + 1] = c end
    for _, c in ipairs(extra) do t[#t + 1] = c end
    t[#t + 1] = { id = 13512, name = "Flask of Supreme Power", note = "Flask" }
    t[#t + 1] = { id = 20749, name = "Brilliant Wizard Oil", note = "Weapon oil" }
    t[#t + 1] = { id = 13935, name = "Baked Salmon", note = "Food" }
    t[#t + 1] = { id = 277493, name = "Scroll of Cat Familiar", note = "Scroll" }
    t[#t + 1] = { id = 10305, name = "Scroll of Protection IV", note = "Scroll" }
    t[#t + 1] = scroll
    return t
end

local UTILITY_TIPS = {
    "Blink is the main escape; Polymorph is the baseline dungeon crowd control; Counterspell is the interrupt; Frost Nova roots nearby enemies so you can Blink away.",
    "Mage Armor gives more mana regeneration, Ice Armor more protection: pick by whether mana or survival is limiting.",
    "Fire Ward (strong against Fire mechanics) and Mana Shield are the baseline absorbs.",
    "Arcane Intellect buffs you and anyone you cast it on; Conjure Food and Conjure Water are tradeable; portals for groups, teleports for yourself.",
}

-- Shared pre-raid pieces (identical on the BIS list of all three specs)
local function commonPreRaid()
    return {
        I("Head", 226935, "Sorcerer's Crown", "quest", T05 .. " (part 4)"),
        I("Neck", 22403, "Nacreous Shell Necklace", "dungeon", "Stratholme", "Cannon Master Willey"),
        I("Shoulders", 226936, "Sorcerer's Mantle", "quest", T05 .. " (part 3)"),
        I("Back", 272411, "Arcanoweave Cloak", "currency", "75x " .. REAL),
        I("Chest", 14152, "Robe of the Archmage", "craft", "Tailoring (BoP)"),
        I("Wrist", 226929, "Sorcerer's Bindings", "quest", T05 .. " (part 1)"),
        I("Gloves", 226930, "Sorcerer's Gauntlets", "quest", T05 .. " (part 2)"),
        I("Belt", 18405, "Belt of the Archmage", "craft", "Tailoring (BoE)"),
        I("Legs", 226933, "Sorcerer's Leggings", "quest", T05 .. " (part 3)"),
        I("Boots", 226931, "Sorcerer's Sandals", "quest", T05 .. " (part 3)"),
        I("Ring1", 272406, "Channeler's Ring", "currency", "75x " .. REAL),
        I("Ring2", 22339, "Rune Band of Wizardry", "dungeon", "Upper Blackrock Spire", "Lord Valthalak"),
        I("Trinket1", 272438, "Weakness Analyzer", "currency", "125x " .. REAL),
        I("Trinket2", 13968, "Eye of the Beast", "quest", DRAK),
        I("MainHand", 22383, "Sageblade", "craft", "Blacksmithing (BoE)"),
    }
end
local function withTail(items, ...)
    for _, it in ipairs({ ... }) do items[#items + 1] = it end
    return items
end

-- ARCANE ---------------------------------------------------------------------------------------------------------
CW.ClassGuides.MAGE.ARCANE = {
    role = "DPS",
    name = "Arcane",
    url = "https://www.method.gg/wow-forever/class-guides/arcane-mage",
    intro = "Arcane goes from a niche spec to a proper standalone damage spec in Forever. Arcane Blast is now a stacking buff built by your filler, and Missile Barrage makes Arcane Missiles fast and free when it procs. You build up with Arcane Blast, then spend the buff on your strongest available spell for a burst of damage.",
    strengths = {
        "High burst: powerful spells sent with 4 Arcane Blast stacks inside Arcane Power hit very hard",
        "Consistent damage outside burst windows, less proc-reliant than other specs",
        "High skill ceiling with rewarding damage",
    },
    weaknesses = {
        "Mana hungry: Arcane Blast as a filler is very expensive",
        "Stationary: most abilities are hardcasts (Arcane Blast, Arcane Wrath)",
        "Weak defensives compared to Frost",
    },
    stats = {
        { "Hit", "Up to the cap (17% against raid bosses). Missed spells are a huge DPS loss." },
        { "Spell Damage", "Flat damage increase (Arcane damage), very powerful." },
        { "Critical Strike", "Higher chance for spells to hit harder." },
        { "Spell Piercing", "Useful against Arcane-resistant targets. New in Forever, replaces Spell Penetration." },
        { "Haste", "More casts, especially inside the Arcane Power window." },
        { "Intellect", "More mana and crit chance." },
        { "Spirit", "Mana and health regeneration." },
        { "Stamina", "More health." },
    },
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS", items = withTail(commonPreRaid(),
                I("OffHand", 19315, "Therazane's Touch", "rep", STORM),
                I("Ranged", 13938, "Bonecreeper Stylus", "dungeon", "Scholomance", "Darkmaster Gandling")) },
            { id = "alt", name = "Alternative Pre-Raid", items = {
                I("Head", 22267, "Spellweaver's Turban", "dungeon", "Upper Blackrock Spire", "General Drakkisath"),
                I("Neck", 22403, "Nacreous Shell Necklace", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Shoulders", 19050, "Mantle of the Timbermaw", "craft", "Tailoring (BoE)"),
                I("Back", 272411, "Arcanoweave Cloak", "currency", "75x " .. REAL),
                I("Chest", 280057, "Robes of Dark Summons", "dungeon", "Blackmaw Hold", "Impaan the Imprisoner"),
                I("Wrist", 16683, "Magister's Bindings", "dungeon", "Blackrock Spire (zone drop, BoE)"),
                I("Gloves", 13253, "Hands of Power", "dungeon", "Lower Blackrock Spire", "Quartermaster Zigris"),
                I("Belt", 16685, "Magister's Belt", "dungeon", "Stratholme / Scholomance / Blackrock Spire (zone drop, BoE)"),
                I("Legs", 16687, "Magister's Leggings", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Boots", 22231, "Kayser's Boots of Precision", "dungeon", "Lower Blackrock Spire", "War Master Voone"),
                I("Ring1", 272406, "Channeler's Ring", "currency", "75x " .. REAL),
                I("Ring2", 22339, "Rune Band of Wizardry", "dungeon", "Upper Blackrock Spire", "Lord Valthalak"),
                I("Trinket1", 272438, "Weakness Analyzer", "currency", "125x " .. REAL),
                I("Trinket2", 13968, "Eye of the Beast", "quest", DRAK),
                I("MainHand", 13964, "Witchblade", "dungeon", "Scholomance", "Darkmaster Gandling"),
                I("OffHand", 18316, "Obsidian Bauble", "dungeon", "Dire Maul East", "Pusillin"),
                I("Ranged", 13938, "Bonecreeper Stylus", "dungeon", "Scholomance", "Darkmaster Gandling"),
            } },
        },
    },
    rotation = {
        intro = "Arcane plays a build-and-spend loop: cast Arcane Blast to build a buff, then spend it on a follow-up spell. Missile Barrage gives a free, fast Arcane Missiles to close the combo. The skill is in sequencing casts and not wasting procs.",
        sections = {
            { name = "Arcane / Pyroblast (simple)", steps = {
                { "Arcane Power", 12042 },
                { "Pyroblast with 3 stacks of Heating Up and 4 stacks of Arcane Blast", 11366 },
                { "Fire Blast", 10199 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Presence of Mind for Arcane Wrath or Pyroblast", 12043 },
                { "Arcane Wrath with 4 stacks of Arcane Blast", 1326079 },
                { "Arcane Blast as filler if mana allows", 400574 },
                { "Regen mana when necessary (Mana Ruby, Evocation)", 12051 },
                { "Wand" },
            } },
            { name = "Arcane / Pyroblast (advanced)", steps = {
                { "Arcane Power when you have enough mana and high-damage spells ready", 12042 },
                { "Pyroblast with 3 stacks of Heating Up and Fire Blast ready in under 1.5s", 11366 },
                { "Pyroblast with 3 stacks of Heating Up and under 1.5s left on Heating Up", 11366 },
                { "Pyroblast with 3 stacks of Heating Up and 4 Arcane Blast stacks with over 1.5s left", 11366 },
                { "Fire Blast with fewer than 3 stacks of Heating Up", 10199 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Evocation under 15% mana with over 20s left in the fight", 12051 },
                { "Arcane Blast when you have no Arcane Blast buff", 400574 },
                { "Restore mana when needed" },
                { "Arcane Blast with 3 Heating Up stacks, under 4 Arcane Blast stacks and over 3s left on Heating Up", 400574 },
                { "Presence of Mind with 4 Arcane Blast stacks", 12043 },
                { "Pyroblast with Presence of Mind and 4 Arcane Blast stacks", 11366 },
                { "Arcane Wrath with 4 Arcane Blast stacks (fewer if short on mana)", 1326079 },
                { "Arcane Blast as filler if mana allows", 400574 },
                { "Wand" },
            } },
            { name = "Pure Arcane", steps = {
                { "Arcane Power when you have enough mana and high-damage spells ready", 12042 },
                { "Presence of Mind for Arcane Wrath with 4 Arcane Blast stacks", 12043 },
                { "Arcane Wrath with 4 Arcane Blast stacks", 1326079 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Arcane Blast as filler if mana allows", 400574 },
                { "Wand" },
            } },
            { name = "AoE", steps = {
                { "Spam Arcane Explosion", 10202 },
                { "Optionally pre-cast Flamestrike (high threat, long cast)", 10216 },
            } },
        },
        cooldowns = {
            { "Arcane Power", "Use with enough mana and high-damage spells ready, with 4 Arcane Blast stacks." },
            { "Evocation", "Mana regen when low and enough fight time remains." },
        },
    },
    tips = {
        "Builds on Method: Arcane / Pyroblast and Pure Arcane.",
        "Arcane Subtlety reduces your threat, a minor but useful pickup in dungeons and raids.",
        "Ice Block gives an extra 10 seconds of life, ideally with a HoT up or a healer; Slow Fall needs a Light Feather.",
        UTILITY_TIPS[1], UTILITY_TIPS[2], UTILITY_TIPS[3], UTILITY_TIPS[4],
        "Professions: Tailoring + Enchanting (own crafted gear), Alchemy + Herbalism (potions, flasks) or Engineering + Mining (utility and bonus damage).",
    },
    enchants = enchants({ "Gloves", "Enchant Gloves - Arcane Power", 1213626 }),
    consumables = consumables({}, { id = 277502, name = "Scroll of Imbue Precision", note = "Scroll" }),
    races = { "Gnome", "Skyborne", "Human", "Undead", "Troll" },
}

-- FIRE -----------------------------------------------------------------------------------------------------------
CW.ClassGuides.MAGE.FIRE = {
    role = "DPS",
    name = "Fire",
    url = "https://www.method.gg/wow-forever/class-guides/fire-mage",
    intro = "Fire is a high-damage, stat-dependent spec. Ignite is now entirely personal, and every non-periodic crit adds Heating Up, which shortens Pyroblast cast time for far more frequent Pyroblasts. A lot of crit is needed for the spec to shine, but then it plays smoothly.",
    strengths = {
        "Very high damage potential",
        "Decent, controlled burst with Combustion",
        "Downtime is less punishing because Ignite keeps ticking",
    },
    weaknesses = {
        "Gear dependent: relies heavily on crit for Heating Up and Ignite",
        "Bad at target swapping: on-target debuffs (Improved Scorch, Ignite) are a big part of the damage",
        "Less defensive utility than other Mage specs",
    },
    stats = {
        { "Hit", "Up to the cap (17% against raid bosses). Missed spells are a huge DPS loss." },
        { "Spell Damage", "Flat damage increase (Fire damage), very powerful." },
        { "Critical Strike", "Almost all damage comes from crit through Ignite and Heating Up." },
        { "Haste", "More casts in the same time." },
        { "Spell Piercing", "Useful against Fire-resistant (or Frost-resistant with Frostfire) targets." },
        { "Intellect", "More mana and crit chance." },
        { "Spirit", "Slightly better in the Fireball / Arcane build thanks to Arcane Meditation." },
        { "Stamina", "More health." },
    },
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS", items = withTail(commonPreRaid(),
                I("OffHand", 19311, "Tome of Fiery Arcana", "rep", STORM),
                I("Ranged", 13938, "Bonecreeper Stylus", "dungeon", "Scholomance", "Darkmaster Gandling")) },
            { id = "alt", name = "Alternative Pre-Raid", items = {
                I("Head", 22267, "Spellweaver's Turban", "dungeon", "Upper Blackrock Spire", "General Drakkisath"),
                I("Neck", 22403, "Nacreous Shell Necklace", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Shoulders", 19050, "Mantle of the Timbermaw", "craft", "Tailoring (BoE)"),
                I("Back", 272411, "Arcanoweave Cloak", "currency", "75x " .. REAL),
                I("Chest", 280057, "Robes of Dark Summons", "dungeon", "Blackmaw Hold", "Impaan the Imprisoner"),
                I("Wrist", 18497, "Sublime Wristguards", "dungeon", "Dire Maul (zone drop)"),
                I("Gloves", 18408, "Inferno Gloves", "craft", "Tailoring (BoE)"),
                I("Belt", 11662, "Ban'thok Sash", "dungeon", "Blackrock Depths", "Ok'thor the Breaker"),
                I("Legs", 16687, "Magister's Leggings", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Boots", 13369, "Fire Striders", "dungeon", "Stratholme", "Balnazzar"),
                I("Ring1", 272406, "Channeler's Ring", "currency", "75x " .. REAL),
                I("Ring2", 22339, "Rune Band of Wizardry", "dungeon", "Upper Blackrock Spire", "Lord Valthalak"),
                I("Trinket1", 272438, "Weakness Analyzer", "currency", "125x " .. REAL),
                I("Trinket2", 13968, "Eye of the Beast", "quest", DRAK),
                I("Weapon", 944, "Elemental Mage Staff", "world", "World drop (BoE)"),
                I("Ranged", 13938, "Bonecreeper Stylus", "dungeon", "Scholomance", "Darkmaster Gandling"),
            } },
        },
    },
    rotation = {
        intro = "Fire uses Fire Vulnerability and Heating Up to generate large Pyroblasts for massive damage spikes, with crits adding more damage over time through Ignite. The spec trades utility and defensives for pure damage.",
        sections = {
            { name = "Fireball / Arcane (simple)", steps = {
                { "Restore mana when necessary (Mana Ruby, Evocation)", 12051 },
                { "Combustion", 11129 },
                { "Scorch to maintain 5 stacks of Fire Vulnerability", 10207 },
                { "Arcane Blast to maintain 1 stack of the buff", 400574 },
                { "Pyroblast with 3 stacks of Heating Up", 11366 },
                { "Fire Blast", 10199 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Fireball", 25306 },
            } },
            { name = "Fireball / Arcane (advanced)", steps = {
                { "Mana Ruby at under 80% mana", 8008 },
                { "Evocation at under 10% mana", 12051 },
                { "Combustion when the target has 5 Fire Vulnerability stacks; line it up with racials, potions and lust", 11129 },
                { "Arcane Blast with 3 Heating Up stacks and under 1.5s left on the Arcane Blast buff", 400574 },
                { "Pyroblast with 3 stacks of Heating Up", 11366 },
                { "Scorch when the target has under 5 Fire Vulnerability stacks or under 5s left on it", 10207 },
                { "Fire Blast", 10199 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Arcane Blast with under 1.5s left on its buff", 400574 },
                { "Scorch if Fire Blast is ready after the cast", 10207 },
                { "Fireball", 25306 },
                { "Scorch (Rank 1) with low mana and no Clearcasting from Arcane Concentration", 2948 },
            } },
            { name = "Frostfire + Shatter (simple)", steps = {
                { "Restore mana when necessary (Mana Ruby, Evocation)", 12051 },
                { "Scorch to maintain 5 stacks of Fire Vulnerability", 10207 },
                { "Pyroblast with 3 stacks of Heating Up", 11366 },
                { "Fire Blast with Fingers of Frost", 10199 },
                { "Frostfire Bolt with Fingers of Frost", 1237313 },
                { "Fire Blast", 10199 },
                { "Frostfire Bolt", 1237313 },
            } },
            { name = "Frostfire + Shatter (advanced)", steps = {
                { "Mana Ruby at under 80% mana", 8008 },
                { "Evocation at under 10% mana", 12051 },
                { "Scorch when the target has under 5 Fire Vulnerability stacks or under 11s left, without Fingers of Frost", 10207 },
                { "Scorch when the target has under 5 stacks or under 5s left on Fire Vulnerability", 10207 },
                { "Pyroblast with 3 stacks of Heating Up", 11366 },
                { "Fire Blast with 1 Fingers of Frost stack, or 2 stacks while Frostfire Bolt is in the air", 10199 },
                { "Frostfire Bolt with Fingers of Frost", 1237313 },
                { "Fire Blast", 10199 },
                { "Scorch if Fire Blast is ready after the cast", 10207 },
                { "Scorch with under 11s left on Fire Vulnerability", 10207 },
                { "Frostfire Bolt", 1237313 },
                { "Scorch (Rank 1) with low mana", 2948 },
            } },
        },
        cooldowns = {
            { "Combustion", "Use with 5 Fire Vulnerability stacks, alongside racials, potions and lust." },
        },
    },
    tips = {
        "Builds on Method: Fireball / Arcane and Frostfire + Shatter.",
        "Blast Wave is an AoE daze that helps in dungeon packs.",
        "Frostbite (Frostfire + Shatter only): Frostfire Bolt can freeze targets for extra freezes. Ice Block is also only in that build.",
        "Arcane Subtlety (Fireball / Arcane only) reduces your threat.",
        UTILITY_TIPS[1], UTILITY_TIPS[2], UTILITY_TIPS[3], UTILITY_TIPS[4],
        "Professions: Tailoring + Enchanting, Alchemy + Herbalism or Engineering + Mining.",
    },
    enchants = enchants({ "Gloves", "Mystic Rugged Armor Kit", 252487 }),
    consumables = consumables({ { id = 6373, name = "Elixir of Fire Power", note = "Elixir" } },
        { id = 277500, name = "Scroll of Imbue Greater Flame", note = "Scroll" }),
    races = { "Gnome", "Human", "Troll", "Undead" },
}

-- FROST ----------------------------------------------------------------------------------------------------------
CW.ClassGuides.MAGE.FROST = {
    role = "DPS",
    name = "Frost",
    url = "https://www.method.gg/wow-forever/class-guides/frost-mage",
    intro = "Frost keeps its classic identity with more mechanical depth. Ice Lance and Fingers of Frost give reactive burst: the spec revolves around freezing targets or fishing for Fingers of Frost procs, then casting a high-damage Ice Lance.",
    strengths = {
        "Excellent CC and kiting potential, even in AoE (Frost Nova, Blizzard, Cone of Cold)",
        "Solid damage while moving since Ice Lance is instant cast",
        "Great defensives relative to other Mage specs (Ice Block, Ice Barrier)",
    },
    weaknesses = {
        "Proc dependent: without freezes or Fingers of Frost damage is mediocre",
        "Usually lower raw damage than the other Mage specs",
        "Frost-resistant enemies cost a lot of potential because the damage revolves around freezes",
    },
    stats = {
        { "Hit", "Up to the cap (17% against raid bosses). Missed spells are a huge DPS loss." },
        { "Spell Damage", "Flat damage increase (Frost damage), very powerful." },
        { "Critical Strike", "Ice Shards gives +100% crit damage on Frost spells, so more crit means more of it." },
        { "Haste", "More casts in the same time." },
        { "Intellect", "More mana and crit chance." },
        { "Spell Piercing", "Useful against Frost-resistant targets." },
        { "Spirit", "Slightly better for the Arcane Meditation build." },
        { "Stamina", "More health." },
    },
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS", items = withTail(commonPreRaid(),
                I("OffHand", 19310, "Tome of the Ice Lord", "rep", STORM),
                I("Ranged", 19108, "Wand of Biting Cold", "pvp", AVQ)) },
            { id = "alt", name = "Alternative Pre-Raid", items = {
                I("Head", 22267, "Spellweaver's Turban", "dungeon", "Upper Blackrock Spire", "General Drakkisath"),
                I("Neck", 22403, "Nacreous Shell Necklace", "dungeon", "Stratholme", "Cannon Master Willey"),
                I("Shoulders", 19050, "Mantle of the Timbermaw", "craft", "Tailoring (BoE)"),
                I("Back", 272411, "Arcanoweave Cloak", "currency", "75x " .. REAL),
                I("Chest", 14136, "Robe of Winter Night", "craft", "Tailoring (BoE)"),
                I("Wrist", 16683, "Magister's Bindings", "dungeon", "Blackrock Spire (zone drop, BoE)"),
                I("Gloves", 13253, "Hands of Power", "dungeon", "Lower Blackrock Spire", "Quartermaster Zigris"),
                I("Belt", 11662, "Ban'thok Sash", "dungeon", "Blackrock Depths", "Ok'thor the Breaker"),
                I("Legs", 16687, "Magister's Leggings", "dungeon", "Stratholme", "Baron Rivendare"),
                I("Boots", 16682, "Magister's Boots", "dungeon", "Stratholme", "Hearthsinger Forresten"),
                I("Ring1", 272406, "Channeler's Ring", "currency", "75x " .. REAL),
                I("Ring2", 22339, "Rune Band of Wizardry", "dungeon", "Upper Blackrock Spire", "Lord Valthalak"),
                I("Trinket1", 272438, "Weakness Analyzer", "currency", "125x " .. REAL),
                I("Trinket2", 13968, "Eye of the Beast", "quest", DRAK),
                I("Weapon", 944, "Elemental Mage Staff", "world", "World drop (BoE)"),
                I("Ranged", 19108, "Wand of Biting Cold", "pvp", AVQ),
            } },
        },
    },
    rotation = {
        intro = "Frost revolves around freezing targets or fishing for Fingers of Frost procs before a high-damage Ice Lance. In AoE it stays one of the most survivable specs thanks to Cone of Cold, Frost Nova and Blizzard.",
        sections = {
            { name = "Cone of Cold + Meditation (simple)", steps = {
                { "Maintain Ice Barrier", 11426 },
                { "Restore mana when necessary (Mana Ruby, Evocation)", 12051 },
                { "Ice Lance with Fingers of Frost or on a Frozen target", 1312002 },
                { "Cone of Cold with 5 stacks of Winter's Chill", 10161 },
                { "Frostbolt", 25304 },
            } },
            { name = "Cone of Cold + Meditation (advanced)", steps = {
                { "Maintain Ice Barrier if the fight has over 25s left", 11426 },
                { "Mana Ruby at under 80% mana", 8008 },
                { "Evocation at under 20% mana with over 25s left", 12051 },
                { "Ice Lance with 2 Fingers of Frost stacks, or 1 if a Frostbolt is in flight to the target", 1312002 },
                { "Cone of Cold with 5 stacks of Winter's Chill", 10161 },
                { "Fire Blast if the fight has less time than a Frostbolt cast", 10199 },
                { "Ice Lance if the fight has less time than a Frostbolt cast", 1312002 },
                { "Frostbolt", 25304 },
            } },
            { name = "Incineration Pure ST (simple)", steps = {
                { "Maintain Ice Barrier", 11426 },
                { "Restore mana when necessary (Mana Ruby, Evocation)", 12051 },
                { "Ice Lance with Fingers of Frost or on a Frozen target", 1312002 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Frostbolt", 25304 },
            } },
            { name = "Incineration Pure ST (advanced)", steps = {
                { "Maintain Ice Barrier if the fight has over 25s left", 11426 },
                { "Mana Ruby at under 80% mana", 8008 },
                { "Evocation at under 20% mana with over 25s left", 12051 },
                { "Ice Lance with 2 Fingers of Frost stacks, or 1 if a Frostbolt is in flight to the target", 1312002 },
                { "Arcane Missiles with Missile Barrage", 25345 },
                { "Fire Blast if the fight has less time than a Frostbolt cast", 10199 },
                { "Ice Lance if the fight has less time than a Frostbolt cast", 1312002 },
                { "Frostbolt", 25304 },
            } },
            { name = "Dungeon AoE + ST Blend", steps = {
                { "Follow the Cone of Cold + Meditation rotation, with Arcane Missiles (Missile Barrage) as priority above Frostbolt", 25345 },
            } },
            { name = "AoE (all builds)", steps = {
                { "Flamestrike, if safe (high threat)", 10216 },
                { "Blizzard", 10187 },
                { "Cone of Cold, ideally with Winter's Chill", 10161 },
                { "Arcane Explosion", 10201 },
                { "Frost Nova as a positioning and bonus damage tool", 10230 },
            } },
        },
    },
    tips = {
        "Builds on Method: Cone of Cold + Meditation (raid), Incineration Pure ST, Dungeon AoE + ST Blend.",
        "Frost Nova also creates Frozen targets for Ice Lance and Shatter: use it deliberately, not only as an emergency button. Improved Frost Nova is 1/2 in the dungeon build, 2/2 in the Incineration build, not taken in the CoC build.",
        "Frostbite: chill effects can freeze targets, giving short gaps to get away and damage windows. Cone of Cold and Frostbolt both chill.",
        "Ice Barrier is an instant absorb that also boosts your Frost damage: keep it up in most fights. Cold Snap resets Ice Block for effectively a second one.",
        "Ice Block gives an extra 10 seconds of life, ideally with a HoT up or a healer; Slow Fall needs a Light Feather.",
        "Arcane Subtlety reduces your threat, a minor but useful pickup.",
        UTILITY_TIPS[1], UTILITY_TIPS[2], UTILITY_TIPS[3], UTILITY_TIPS[4],
        "Professions: Tailoring + Enchanting, Alchemy + Herbalism or Engineering + Mining.",
    },
    enchants = enchants({ "Gloves", "Mystic Rugged Armor Kit", 252487 }),
    consumables = consumables({}, { id = 277501, name = "Scroll of Imbue Greater Frost", note = "Scroll" }),
    races = { "Skyborne", "Troll", "Gnome", "Undead" },
}
