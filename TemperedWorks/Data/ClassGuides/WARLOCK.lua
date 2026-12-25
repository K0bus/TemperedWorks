-- Class guide data (WARLOCK): Method WoW Forever class guides (https://www.method.gg/wow-forever/class-guides), written by hand from the pages. Schema: docs/advisor/guides-de-classe.md
local ADDON_NAME, CW = ...

CW.ClassGuides = CW.ClassGuides or {}
CW.ClassGuides.WARLOCK = CW.ClassGuides.WARLOCK or {}

local W = CW.ClassGuides.WARLOCK
local REP_AB = "League of Arathor / The Defilers, Exalted"
local REP_WSG = "Warsong Outriders / Silverwing Sentinels, Exalted"
local UBRS, LBRS, BRS, BRD, DM = "Upper Blackrock Spire", "Lower Blackrock Spire", "Blackrock Spire", "Blackrock Depths", "Dire Maul"

-- Affliction and Demonology share the same Method gear tables.
local function shadowSets()
    return {
        { id = "preraid", name = "Pre-Raid BIS", items = {
            { slot = "Head", id = 22267, name = "Spellweaver's Turban", kind = "dungeon", where = UBRS, boss = "General Drakkisath" },
            { slot = "Neck", id = 18691, name = "Dark Advisor's Pendant", kind = "dungeon", where = "Scholomance", boss = "Vectus" },
            { slot = "Shoulders", id = 227808, name = "Rugged Mantle of the Timbermaw", kind = "craft", where = "Tailoring" },
            { slot = "Back", id = 272411, name = "Arcanoweave Cloak", kind = "currency", where = "Tarnished Undermine Real" },
            { slot = "Chest", id = 14153, name = "Robe of the Void", kind = "craft", where = "Tailoring" },
            { slot = "Wrist", id = 19595, name = "Dryad's Wrist Bindings", kind = "rep", where = REP_WSG },
            { slot = "Gloves", id = 18407, name = "Felcloth Gloves", kind = "craft", where = "Tailoring" },
            { slot = "Belt", id = 18405, name = "Belt of the Archmage", kind = "craft", where = "Tailoring" },
            { slot = "Legs", id = 22747, name = "Outrider's Silk Leggings", kind = "rep", where = REP_WSG },
            { slot = "Boots", id = 10247, name = "Master's Boots of Shadow Wrath", kind = "world", where = "World Drop" },
            { slot = "Ring1", id = 12543, name = "Songstone of Ironforge", kind = "quest", where = "The Princess's Surprise (Blackrock Depths quest)" },
            { slot = "Ring2", id = 22433, name = "Don Mauricio's Band of Domination", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
            { slot = "Trinket1", id = 18467, name = "Royal Seal of Eldre'Thalas", kind = "quest", where = "Harnessing Shadows" },
            { slot = "Trinket2", id = 272438, name = "Weakness Analyzer", kind = "currency", where = "Tarnished Undermine Real" },
            { slot = "Weapon", id = 20069, name = "Ironbark Staff", kind = "rep", where = REP_AB },
            { slot = "MainHand", id = 18372, name = "Blade of the New Moon", kind = "dungeon", where = DM, boss = "Immol'thar" },
            { slot = "OffHand", id = 19309, name = "Tome of Shadow Force", kind = "rep", where = REP_AB },
        } },
        { id = "alt", name = "Alternatives", items = {
            { slot = "Head", id = 18727, name = "Crimson Felt Hat", kind = "dungeon", where = "Stratholme", boss = "Magistrate Barthilas" },
            { slot = "Neck", id = 22403, name = "Nacreous Shell Necklace", kind = "dungeon", where = "Stratholme", boss = "Cannon Master Willey" },
            { slot = "Shoulders", id = 19050, name = "Mantle of the Timbermaw", kind = "craft", where = "Tailoring" },
            { slot = "Back", id = 11623, name = "Spritecaster Cape", kind = "dungeon", where = BRD, boss = "Houndmaster Grebmar" },
            { slot = "Chest", id = 14136, name = "Robe of Winter Night", kind = "craft", where = "Tailoring" },
            { slot = "Wrist", id = 13409, name = "Tearfall Bracers of Shadow Wrath", kind = "dungeon", where = "Stratholme", boss = "The Unforgiven" },
            { slot = "Gloves", id = 13253, name = "Hands of Power", kind = "dungeon", where = BRS, boss = "Quartermaster Zigris" },
            { slot = "Belt", id = 254087, name = "Black Waistcord", kind = "craft", where = "Tailoring" },
            { slot = "Legs", id = 22342, name = "Leggings of Torment", kind = "dungeon", where = UBRS, boss = "Lord Valthalak" },
            { slot = "Boots", id = 11822, name = "Omnicast Boots", kind = "dungeon", where = BRD, boss = "Golem Lord Argelmach" },
            { slot = "Ring1", id = 272406, name = "Channeler's Ring", kind = "currency", where = "Tarnished Undermine Real" },
            { slot = "Ring2", id = 13001, name = "Maiden's Circle", kind = "world", where = "World Drop (BoE)" },
            { slot = "Trinket1", id = 12930, name = "Briarwood Reed", kind = "dungeon", where = BRS, boss = "Jed Runewatcher" },
            { slot = "Trinket2", id = 13968, name = "Eye of the Beast", kind = "quest", where = "General Drakkisath's Demise / For The Horde!" },
            { slot = "MainHand", id = 287034, name = "Grove Subjugator's Blade", kind = "world", where = "World Drop (BoE)" },
            { slot = "OffHand", id = 18316, name = "Obsidian Bauble", kind = "dungeon", where = DM, boss = "Pusillin" },
        } },
    }
end

local function commonEnchants()
    return {
        { "Weapon", "Formula: Enchant 2H Weapon - Spellblasting (alt: Enchant Weapon - Spell Power)", 274394 },
        { "Head", "Hoodoo Hex", 19788 },
        { "Shoulders", "Power of the Scourge", 23545 },
        { "Back", "Enchant Cloak - Subtlety (alt: Greater Resistance)", 25084 },
        { "Chest", "Enchant Chest - Major Intellect (alt: Greater Stats)", 20028 },
        { "Wrist", "Formula: Enchant Bracer - Greater Spellpower (alt: Superior Intellect)", 274401 },
        { "Gloves", "Enchant Gloves - Shadow Power", 25073 },
        { "Legs", "Mystic Thick Armor Kit", 252462 },
        { "Boots", "Enchant Boots - Minor Speed (alt: Greater Stamina)", 13890 },
        { "Neck", "Enchant Necklace - Spell Power", 1249057 },
    }
end

local function commonConsumables(includeFood)
    return {
        { id = 274274, name = "Flask of Natural Aggression", note = "Best for Hyjal Summit and Barrow Deeps raids." },
        { id = 13512, name = "Flask of Supreme Power", note = "Default flask for other raids and content." },
        { id = 9264, name = "Elixir of Shadow Power", note = "Large damage increase; elixirs can be stacked in Forever." },
        { id = 13454, name = "Greater Arcane Elixir", note = "Large damage increase." },
        { id = 250937, name = "Major Spellblasting Potion", note = "Damage potion." },
        { id = 20008, name = "Living Action Potion", note = "Keep a stack for survival." },
        { id = 18253, name = "Major Rejuvenation Potion", note = "Keep a stack for survival." },
        { id = 13935, name = "Baked Salmon", note = "Best food." },
        { id = 13933, name = "Lobster Stew", note = "Best food." },
        { id = 12662, name = "Demonic Rune", note = "Converts health into mana off the global cooldown." },
    }
end

local PREBOSS = {
    { "Summon the Succubus / Incubus as your pet." },
    { "Apply a Greater Spellstone to your weapon.", 17729 },
    { "Use a Soulstone on a healer.", 16893 },
    { "Make sure you have a Healthstone.", 5509 },
    { "With several Warlocks, agree on who applies which curse." },
}

W.AFFLICTION = {
    role = "DPS",
    name = "Affliction",
    url = "https://www.method.gg/wow-forever/class-guides/affliction-warlock",
    intro = "A damage-over-time playstyle. In Forever DoTs can crit and their crit damage can be buffed (for example through Pandemic). You apply and maintain your DoTs, fill with Shadow Bolt, Wrack or the wand, and manage mana with Life Tap.",
    strengths = {
        "Amazing utility: Soulstone, Fear, Healthstone and curses",
        "Great cleave damage without needing stacked targets",
        "Tanky with Demon Armor, Drain Life and Death Coil",
        "Easier mana management with Life Tap",
    },
    weaknesses = { "Poor mobility (no movement skill)", "Pet-dependent", "DoTs are not for everyone" },
    stats = {
        { "Hit", "Up to 17%. DoTs do not benefit from Haste, which makes it much less valuable." },
        { "Spell Damage" },
        { "Shadow Spell Damage" },
        { "Spell Piercing", "Until 0 resistance." },
        { "Critical Strike Chance" },
        { "Intellect" },
        { "Haste" },
        { "MP5" },
        { "Spirit" },
    },
    gear = {
        status = "partial",
        sets = shadowSets(),
    },
    rotation = {
        intro = "Apply and maintain DoTs as much as possible, using Nightfall procs, then fill with Shadow Bolt, Wrack or Wand. There is no pandemic refresh window, so let DoTs run their full duration before reapplying them.",
        sections = {
            { name = "Before the boss", steps = PREBOSS },
            { name = "Priority", steps = {
                { "Use Attack with your Succubus/Incubus if it is not on the boss; move it manually out of bad effects." },
                { "Apply your assigned curse." },
                { "Cast Shadow Bolt on Nightfall procs.", 11661 },
                { "Cast Amplify Curse.", 18288 },
                { "Cast Bane of Agony.", 11713 },
                { "Cast Corruption.", 172 },
                { "Cast Siphon Life.", 18265 },
                { "Cast Immolate.", 25309 },
                { "Cast Shadow Bolt or Wrack as filler (or Wand).", 11661 },
                { "Cast Life Tap when below 30% mana.", 11689 },
            } },
        },
        playstyle = {
            "Keep every DoT active and use Nightfall procs whenever they appear. Always pair Amplify Curse with Bane of Agony. Use Drain Life when your health gets low.",
            "Only Life Tap if you will use the mana; with less than 1 minute of fight left do not Life Tap, so you end the fight on as little mana as possible.",
        },
    },
    tips = {
        "No pandemic timer: let DoTs fall off before reapplying them.",
        "Always use Amplify Curse with Bane of Agony.",
        "Do not Life Tap in the last minute of a fight.",
    },
    enchants = commonEnchants(),
    consumables = commonConsumables(),
    races = { "Human", "Orc", "Undead", "Gnome", "Troll" },
}

W.DEMONOLOGY = {
    role = "DPS",
    name = "Demonology",
    url = "https://www.method.gg/wow-forever/class-guides/demonology-warlock",
    intro = "Demonology is all about the demons: your pet deals a large share of your damage and you can switch to the Voidwalker to tank when soloing. If the pet dies you lose a lot of damage and survivability.",
    strengths = {
        "Amazing utility: Soulstone, Fear, Healthstone and curses",
        "Very tanky with Demon Armor and Soul Link",
        "Easy mana management with Life Tap",
        "Has execute damage",
    },
    weaknesses = { "Exceptionally pet dependent", "No movement skill" },
    stats = {
        { "Hit", "Up to 17%." },
        { "Spell Damage" },
        { "Fire / Shadow Spell Damage", "Depends on whether you play the Fire Brand or Shadow Brand build." },
        { "Spell Piercing", "Until 0 resistance." },
        { "Critical Strike Chance" },
        { "Haste" },
        { "Intellect" },
        { "MP5" },
        { "Spirit" },
    },
    statsNote = "Method is unsure how much haste gear will be available and how good it will be.",
    gear = {
        status = "partial",
        sets = shadowSets(),
    },
    rotation = {
        intro = "Maintain Bane of Doom and Immolate, use Shadow Bolt or Searing Pain as filler and Soul Fire to execute. Three variants: Fire Brand, Shadow Brand and Execute.",
        sections = {
            { name = "Before the boss", steps = {
                { "Summon the Succubus/Incubus or Imp as your pet and sacrifice the other one." },
                { "Apply Soul Link.", 19028 },
                { "Apply Demon Armor.", 706 },
                { "Apply a Greater Firestone or Greater Spellstone to your weapon.", 13700 },
                { "Use a Soulstone on a healer.", 16893 },
                { "Make sure you have a Healthstone.", 5509 },
                { "With several Warlocks, agree on who applies which curse." },
                { "Pre-cast Soul Fire (it has travel time) so it lands as the pull happens, and cast Immolate before it hits.", 17924 },
            } },
            { name = "Fire Brand", steps = {
                { "Apply Bane of Doom if it will last its full duration.", 603 },
                { "Apply Corruption.", 11672 },
                { "Apply Immolate.", 25309 },
                { "Cast Soul Fire on Decimation procs.", 17924 },
                { "Cast Searing Pain.", 17923 },
                { "Cast Life Tap when below 30% mana.", 11689 },
            } },
            { name = "Shadow Brand", steps = {
                { "Apply Bane of Doom if it will last its full duration.", 603 },
                { "Apply Corruption.", 11672 },
                { "Apply Immolate.", 25309 },
                { "Cast Soul Fire on Decimation procs.", 17924 },
                { "Cast Searing Pain to apply Demonic Brand whenever it is missing.", 1293695 },
                { "Cast Shadow Bolt.", 686 },
                { "Cast Life Tap when below 30% mana.", 11689 },
            } },
            { name = "Execute", steps = {
                { "Follow the Shadow Brand rotation above 35% boss health: Bane of Doom, Corruption, Immolate, Searing Pain for Demonic Brand, then Shadow Bolt.", 603 },
                { "At 35% boss health, cast Demonic Sacrifice on your Succubus.", 18788 },
                { "Cast Fel Domination.", 18708 },
                { "Cast Summon Imp.", 688 },
                { "Below 35%, cast Searing Pain instead of Shadow Bolt.", 17923 },
                { "Cast Soul Fire on Decimation procs.", 17924 },
                { "Cast Life Tap when below 30% mana.", 11689 },
            } },
        },
        playstyle = {
            "Only Life Tap if you will use the mana; with less than 1 minute of fight left do not Life Tap, so you end the fight on as little mana as possible.",
        },
    },
    tips = {
        "Shadow Brand or Fire Brand: the matching spell damage is worth more, so gear and enchants follow your build.",
        "Do not Life Tap in the last minute of a fight.",
        "Keep your pet alive: losing it costs a lot of damage and survivability.",
    },
    enchants = commonEnchants(),
    consumables = commonConsumables(),
    races = { "Human", "Orc", "Undead", "Troll", "Gnome" },
}

W.DESTRUCTION = {
    role = "DPS",
    name = "Destruction",
    url = "https://www.method.gg/wow-forever/class-guides/destruction-warlock",
    intro = "Destruction has a ton of instant casts and lets you rain fire on your enemies. Many abilities interact with Immolate, so keep its uptime high; the rotation is built around casting Incinerate as much as possible.",
    strengths = {
        "Amazing utility: Soulstone, Fear, Healthstone and curses",
        "Great cleave damage without needing adjacent targets",
        "Tanky with Demon Armor and Death Coil",
        "Easier mana management with Life Tap",
        "Exceptional AoE with Hellfire and Rain of Fire",
    },
    weaknesses = { "No movement skill", "Pet dependent", "The cleave rotation can feel a little clunky" },
    stats = {
        { "Hit", "Up to 17%." },
        { "Spell Piercing", "Until 0 resistance." },
        { "Spell Damage" },
        { "Haste" },
        { "Fire Spell Damage" },
        { "Shadow Spell Damage" },
        { "Critical Strike Chance", "Less valuable, as the talent tree already gives a lot." },
        { "Intellect" },
        { "MP5" },
        { "Spirit" },
    },
    statsNote = "Method is unsure how much haste gear will be available and will update when more is known.",
    gear = {
        status = "partial",
        sets = {
            { id = "preraid", name = "Pre-Raid BIS", items = {
                { slot = "Head", id = 22267, name = "Spellweaver's Turban", kind = "dungeon", where = UBRS, boss = "General Drakkisath" },
                { slot = "Neck", id = 18691, name = "Dark Advisor's Pendant", kind = "dungeon", where = "Scholomance", boss = "Vectus" },
                { slot = "Shoulders", id = 227808, name = "Rugged Mantle of the Timbermaw", kind = "craft", where = "Tailoring" },
                { slot = "Back", id = 272411, name = "Arcanoweave Cloak", kind = "currency", where = "Tarnished Undermine Real" },
                { slot = "Chest", id = 14153, name = "Robe of the Void", kind = "craft", where = "Tailoring" },
                { slot = "Wrist", id = 18497, name = "Sublime Wristguards", kind = "dungeon", where = DM, boss = "Guard Mol'dar or Guard Slip'kik" },
                { slot = "Gloves", id = 18408, name = "Inferno Gloves", kind = "craft", where = "Tailoring" },
                { slot = "Belt", id = 18405, name = "Belt of the Archmage", kind = "craft", where = "Tailoring" },
                { slot = "Legs", id = 13170, name = "Skyshroud Leggings", kind = "dungeon", where = LBRS, boss = "Highlord Omokk" },
                { slot = "Boots", id = 22231, name = "Kayser's Boots of Precision", kind = "dungeon", where = LBRS, boss = "War Master Voone" },
                { slot = "Ring1", id = 12543, name = "Songstone of Ironforge", kind = "quest", where = "The Princess's Surprise (Blackrock Depths quest)" },
                { slot = "Ring2", id = 22433, name = "Don Mauricio's Band of Domination", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
                { slot = "Trinket1", id = 18467, name = "Royal Seal of Eldre'Thalas", kind = "quest", where = "Harnessing Shadows" },
                { slot = "Trinket2", id = 272438, name = "Weakness Analyzer", kind = "currency", where = "Tarnished Undermine Real" },
                { slot = "Weapon", id = 944, name = "Elemental Mage Staff", kind = "world", where = "World Drop (BoE)" },
                { slot = "Ranged", id = 13938, name = "Bonecreeper Stylus", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
            } },
            { id = "alt", name = "Alternatives", items = {
                { slot = "Head", id = 18727, name = "Crimson Felt Hat", kind = "dungeon", where = "Stratholme", boss = "Magistrate Barthilas" },
                { slot = "Neck", id = 22403, name = "Nacreous Shell Necklace", kind = "dungeon", where = "Stratholme", boss = "Cannon Master Willey" },
                { slot = "Shoulders", id = 19050, name = "Mantle of the Timbermaw", kind = "craft", where = "Tailoring" },
                { slot = "Back", id = 11623, name = "Spritecaster Cape", kind = "dungeon", where = BRD, boss = "Houndmaster Grebmar" },
                { slot = "Chest", id = 280057, name = "Robes of Dark Summons", kind = "craft", where = "Tailoring" },
                { slot = "Wrist", id = 13409, name = "Tearfall Bracers of Firey Wrath", kind = "dungeon", where = "Stratholme", boss = "The Unforgiven" },
                { slot = "Gloves", id = 18408, name = "Inferno Gloves", kind = "craft", where = "Tailoring" },
                { slot = "Belt", id = 11662, name = "Ban'thok Sash", kind = "dungeon", where = BRD, boss = "Ok'thor the Breaker" },
                { slot = "Legs", id = 13170, name = "Skyshroud Leggings", kind = "dungeon", where = LBRS, boss = "Highlord Omokk" },
                { slot = "Boots", id = 22231, name = "Kayser's Boots of Precision", kind = "dungeon", where = LBRS, boss = "War Master Voone" },
                { slot = "Ring1", id = 272406, name = "Channeler's Ring", kind = "currency", where = "Tarnished Undermine Real" },
                { slot = "Ring2", id = 22339, name = "Rune Band of Wizardry", kind = "dungeon", where = UBRS, boss = "Lord Valthalak" },
                { slot = "Trinket1", id = 12930, name = "Briarwood Reed", kind = "dungeon", where = BRS, boss = "Jed Runewatcher" },
                { slot = "Trinket2", id = 13968, name = "Eye of the Beast", kind = "quest", where = "General Drakkisath's Demise / For The Horde!" },
                { slot = "MainHand", id = 287034, name = "Grove Subjugator's Blade", kind = "dungeon", where = "Blackmaw Hold" },
                { slot = "OffHand", id = 22253, name = "Tome of the Lost", kind = "dungeon", where = UBRS, boss = "General Drakkisath" },
                { slot = "Ranged", id = 13938, name = "Bonecreeper Stylus", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
            } },
        },
    },
    rotation = {
        intro = "Focus on casting Incinerate as much as possible while keeping Immolate up. You need a healthy supply of Soul Shards for Shadowburn. Three variants: single target, cleave and AoE.",
        sections = {
            { name = "Before the boss", steps = {
                { "Summon the Succubus / Incubus as your pet." },
                { "Apply a Greater Firestone to your weapon.", 13700 },
                { "Use a Soulstone on a healer.", 16893 },
                { "Make sure you have a Healthstone.", 5509 },
                { "With several Warlocks, agree on who applies which curse." },
            } },
            { name = "Single Target", steps = {
                { "Pre-pull: cast Incinerate from a distance so it lands as the pull happens.", 412758 },
                { "Pre-pull: send the pet to attack, then cast Immolate just before the tank pulls.", 348 },
                { "Apply your assigned curse." },
                { "Cast Bane of Doom if the fight will last its full duration.", 603 },
                { "Cast Bane of Agony and Amplify Curse if less than 1 minute remains and Bane of Doom is not active.", 11712 },
                { "Cast Immolate if it is not active.", 348 },
                { "Cast Corruption if it is not active.", 1223963 },
                { "Cast Conflagrate while Immolate is active.", 1293817 },
                { "Cast Shadowburn.", 17877 },
                { "Life Tap if your mana is under 30%.", 11687 },
                { "Cast Incinerate while Immolate is active.", 412758 },
            } },
            { name = "Cleave", steps = {
                { "Pre-pull: cast Incinerate from a distance, send the pet, then Immolate just before the pull.", 412758 },
                { "Apply your assigned curse to your assigned target." },
                { "Cast Bane of Havoc on the secondary target.", 1225228 },
                { "Cast Bane of Doom on the main target if the fight will last its full duration.", 603 },
                { "Cast Bane of Agony with Amplify Curse on the main target if less than 1 minute remains and Bane of Doom is not active.", 11712 },
                { "Cast Immolate if it is not active on both enemies.", 348 },
                { "Cast Corruption if it is not active on both enemies.", 1223963 },
                { "Cast Conflagrate on the main target while Immolate is active.", 1293817 },
                { "Cast Shadowburn on the main target.", 17877 },
                { "Life Tap if your mana is under 30%.", 11687 },
                { "Cast Incinerate while Immolate is active.", 412758 },
            } },
            { name = "AoE", steps = {
                { "Cast Bane of Havoc on a main target if it has a lot more health.", 1225228 },
                { "Put Corruption on up to 10 targets that will live more than 15 seconds.", 1223963 },
                { "Put Bane of Agony on up to 10 targets that will live more than 15 seconds.", 11712 },
                { "Cast Rain of Fire or Hellfire if you are healthy enough.", 19474 },
                { "Life Tap if your mana is under 30%.", 11687 },
            } },
        },
        playstyle = {
            "Only Life Tap if you will use the mana; with less than 1 minute of fight left do not Life Tap, so you end the fight on as little mana as possible.",
        },
    },
    tips = {
        "Keep Immolate up: Conflagrate and Incinerate depend on it.",
        "Keep Soul Shards in your bags for Shadowburn.",
        "Do not Life Tap in the last minute of a fight.",
    },
    enchants = commonEnchants(),
    consumables = commonConsumables(),
    races = { "Orc", "Human", "Undead", "Troll", "Gnome" },
}
