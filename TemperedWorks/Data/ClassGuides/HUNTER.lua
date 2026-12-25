-- Class guide data (HUNTER): Method WoW Forever class guides (https://www.method.gg/wow-forever/class-guides), written by hand from the pages. Schema: docs/advisor/guides-de-classe.md
local ADDON_NAME, CW = ...

CW.ClassGuides = CW.ClassGuides or {}
CW.ClassGuides.HUNTER = CW.ClassGuides.HUNTER or {}

-- Gear shared by the three specs (same Method pre-raid tables; only the weapon slots differ per spec).
local function gearSets(preWeapons, altWeapons)
    local pre = {
        { slot = "Head", id = 252605, name = "Black Dragonscale Helm", kind = "craft", where = "Leatherworking" },
        { slot = "Neck", id = 15411, name = "Mark of Fordring", kind = "quest", where = "In Dreams" },
        { slot = "Shoulders", id = 18742, name = "Stratholme Militia Shoulderguard", kind = "dungeon", where = "Stratholme" },
        { slot = "Back", id = 13340, name = "Cape of the Black Baron", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Chest", id = 252483, name = "Dawn Armor", kind = "craft", where = "Leatherworking" },
        { slot = "Wrist", id = 22011, name = "Beastmaster's Bindings", kind = "quest", where = "Tier 0.5 quest chain, part 1" },
        { slot = "Gloves", id = 15063, name = "Devilsaur Gauntlets", kind = "craft", where = "Leatherworking" },
        { slot = "Belt", id = 22232, name = "Marksman's Girdle", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Urok Doomhowl" },
        { slot = "Legs", id = 15062, name = "Devilsaur Leggings", kind = "craft", where = "Leatherworking" },
        { slot = "Boots", id = 13967, name = "Windreaver Greaves", kind = "dungeon", where = "Scholomance", boss = "Kirtonos the Herald" },
    }
    for _, it in ipairs(preWeapons) do pre[#pre + 1] = it end
    pre[#pre + 1] = { slot = "Ranged", id = 19107, name = "Bloodseeker", kind = "world", where = "World drop (BoE)" }
    pre[#pre + 1] = { slot = "Ring1", id = 272408, name = "Cutthroat's Signet", kind = "currency", where = "75x Tarnished Undermine Real" }
    pre[#pre + 1] = { slot = "Ring2", id = 19325, name = "Don Julio's Band", kind = "rep", where = "Alterac Valley, Exalted (+ 75 gold)" }
    pre[#pre + 1] = { slot = "Trinket1", id = 13965, name = "Blackhand's Breadth", kind = "quest", where = "For The Horde! / General Drakkisath's Demise" }
    pre[#pre + 1] = { slot = "Trinket2", id = 22321, name = "Heart of Wyrmthalak", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak" }

    local alt = {
        { slot = "Head", id = 18421, name = "Backwood Helm", kind = "quest", where = "The Treasure of the Shen'dralar" },
        { slot = "Neck", id = 19534, name = "Scout's Medallion / Sentinel's Medallion", kind = "rep", where = "Warsong Outriders (Horde) / Silverwing Sentinels (Alliance), Honored" },
        { slot = "Shoulders", id = 18686, name = "Bone Golem Shoulders", kind = "dungeon", where = "Scholomance", boss = "Rattlegore" },
        { slot = "Back", id = 18511, name = "Shifting Cloak", kind = "craft", where = "Leatherworking" },
        { slot = "Chest", id = 22060, name = "Beastmaster's Tunic", kind = "quest", where = "Tier 0.5 quest chain, part 4" },
        { slot = "Wrist", id = 18375, name = "Bracers of the Eclipse", kind = "dungeon", where = "Dire Maul West", boss = "Prince Tortheldrin" },
        { slot = "Gloves", id = 18349, name = "Gauntlets of Accuracy", kind = "dungeon", where = "Dire Maul West", boss = "Illyanna Ravenoak" },
        { slot = "Belt", id = 272397, name = "Ranger's Belt", kind = "currency", where = "100x Tarnished Undermine Real" },
        { slot = "Legs", id = 12963, name = "Blademaster Leggings", kind = "dungeon", where = "Upper Blackrock Spire", boss = "The Beast" },
        { slot = "Boots", id = 16711, name = "Shadowcraft Boots", kind = "dungeon", where = "Scholomance", boss = "Rattlegore" },
    }
    for _, it in ipairs(altWeapons) do alt[#alt + 1] = it end
    alt[#alt + 1] = { slot = "Ranged", id = 12653, name = "Riphook", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin" }
    alt[#alt + 1] = { slot = "Ring1", id = 18500, name = "Tarnished Elven Ring", kind = "dungeon", where = "Dire Maul North", boss = "Tribute Chest" }
    alt[#alt + 1] = { slot = "Ring2", id = 17713, name = "Blackstone Ring", kind = "dungeon", where = "Maraudon", boss = "Princess Theradras" }
    alt[#alt + 1] = { slot = "Trinket1", id = 260205, name = "Highborne Research Tablet", kind = "quest", where = "Your Final Reward" }
    alt[#alt + 1] = { slot = "Trinket2", id = 280071, name = "Flamebreak Talisman", kind = "dungeon", where = "Blackmaw Hold", boss = "Unbound Spirit" }

    return {
        { id = "preraid", name = "Pre-Raid BIS", items = pre },
        { id = "alternatives", name = "Pre-Raid Alternatives", items = alt },
    }
end

local WEAPON_ENCHANT = "Enchant 2H Weapon - Agility + SAF-T Ultra Precision Scope (alt: 2x Enchant Weapon - Agility + Biznicks 247x128 Accurascope)"
local CONSUMABLES = {
    { id = 274274, name = "Flask of Natural Aggression", note = "Best flask." },
    { id = 274273, name = "Flask of Natural Accuracy", note = "Alternative flask." },
    { id = 250328, name = "Elixir of Cunning", note = "Best elixir." },
    { id = 13452, name = "Elixir of the Mongoose", note = "Alternative elixir." },
    { id = 13932, name = "Poached Sunscale Salmon", note = "Best food." },
    { id = 13934, name = "Mightfish Steak", note = "Alternative food." },
    { id = 250943, name = "Major Frenzy Potion", note = "Best potion." },
    { id = 250955, name = "Potion of Beast Slaying", note = "Alternative potion." },
}
local function enchants(weapon)
    return {
        { "Weapon", weapon },
        { "Head", "Lesser Arcanum of Voracity", 11647 },
        { "Back", "Enchant Cloak - Agility (alt: Enchant Cloak - Subtlety)", 1219587 },
        { "Chest", "Enchant Chest - Greater Stats (alt: Enchant Chest - Stats)", 20025 },
        { "Wrist", "Enchant Bracer - Superior Agility (alt: Greater Agility)", 1248599 },
        { "Gloves", "Enchant Gloves - Superior Agility (alt: Enchant Gloves - Agility)", 25080 },
        { "Legs", "Lesser Arcanum of Voracity", 11647 },
        { "Boots", "Enchant Boots - Minor Speed (alt: Enchant Boots - Greater Agility)", 13890 },
        { "Neck", "Enchant Necklace - Agility", 1249059 },
    }
end

local HUNTER_STATS = {
    { "Agility", "Best offensive stat; pets inherit 100% of your Critical Strike chance." },
    { "Intellect", "Mana, and with Careful Aim it converts 100% into Attack Power (then equal to Agility)." },
    { "Strength" },
}
local HUNTER_STATS_NOTE = "Without Careful Aim: Agility > Strength > Intellect. Attack Power (pet inherits 10% of your highest source) and Stamina / Armor (pet inherits 30% of Armor, 2 pet Health per Stamina) are also valuable."
local PET_TIP = "Tame a boar: Charge builds good initial aggro, it is tanky and eats almost anything. Late in the game, when mobs have more armor, consider a Tallstrider for Dust Cloud."
local TRAPS_TIP = "Traps can be used in combat in WoW Forever and share one cooldown, so keep them for defensive situations; do not pull threat with Explosive or Immolation Trap if your pet cannot hold it."
local DEFENSIVE_TIP = "Few defensives: Feign Death, Frost Trap, Wing Clip, Concussive Shot and Disengage get you out of trouble when you pull threat."
local MANA_TIP = "Mana is the real skill check: do not spend it on Serpent Sting when its duration does not justify the cost; vs bosses you can layer DoTs and use all cooldowns."
local PROF_TIP = "Professions: Leatherworking + Skinning for PvE (strong crafted blues from level 10); Engineering + Mining for PvP."

CW.ClassGuides.HUNTER.BEASTMASTERY = {
    role = "DPS",
    name = "Beast Mastery",
    url = "https://www.method.gg/wow-forever/class-guides/beast-mastery-hunter",
    intro = "The easiest and strongest Hunter spec. Pets now scale with you (100% of your crit, 10% of your highest Attack Power source, 30% of your armor), and the new Summon Hawk (level 25) becomes your most used spell.",
    strengths = { "One of the fastest levelling classes", "Easy to play", "High mobility", "High burst damage", "Pets with abilities for every situation (Dismember, Furious Howl, Dust Cloud)", "High self reliance / sustain", "Strong in open world PvP" },
    weaknesses = { "Deadzone (5-8 yards) can be annoying", "Pet management is hard at first", "Mana issues if you spam your buttons", "Ammo + food dependent, less inventory space" },
    stats = HUNTER_STATS,
    statsNote = HUNTER_STATS_NOTE,
    gear = {
        status = "partial",
        sets = gearSets({
            { slot = "Weapon", id = 250619, name = "Legionite Glaive", kind = "craft", where = "Blacksmithing" },
        }, {
            { slot = "Weapon", id = 22314, name = "Huntsman's Harpoon", kind = "dungeon", where = "Dire Maul East", boss = "Isalien" },
        }),
        trinkets = {
            { id = 22321, name = "Heart of Wyrmthalak", note = "One of the two best trinkets." },
            { id = 13965, name = "Blackhand's Breadth", note = "One of the two best trinkets." },
            { id = 18473, name = "Royal Seal of Eldre'Thalas", note = "Strong alternative." },
            { id = 280071, name = "Flamebreak Talisman", note = "Strong alternative." },
            { id = 260205, name = "Highborne Research Tablet", note = "Strong alternative." },
        },
    },
    rotation = {
        intro = "No fixed rotation: press what is off cooldown, but watch your mana. Main buttons are Multi-Shot, Arcane Shot / Summon Hawk (shared cooldown) and Aimed Shot, with Bestial Wrath and Rapid Fire as the big cooldown windows.",
        sections = {
            { name = "Before Pull", steps = {
                { "Apply Hunter's Mark on the target", 1130 },
                { "Feed your pet so it deals maximum damage" },
                { "Make sure Trueshot Aura is active", 1299346 },
            } },
            { name = "On Pull", steps = {
                { "Send in your pet" },
                { "Bestial Wrath", 19574 },
                { "Rapid Fire + racial", 3045 },
                { "Aimed Shot", 20900 },
                { "Arcane Shot / Summon Hawk (keep the Hawk DoT up)", 1293241 },
                { "Multi-Shot", 2643 },
                { "Repeat, using Bestial Wrath, Rapid Fire and racial on cooldown while watching mana" },
            } },
        },
        playstyle = { MANA_TIP },
        cooldowns = {
            { "Bestial Wrath", "Use on pull and on every cooldown together with Rapid Fire and your racial." },
            { "Rapid Fire", "Use with Bestial Wrath and your racial for the burst window." },
        },
    },
    tips = {
        PET_TIP, TRAPS_TIP, DEFENSIVE_TIP,
        "Intimidation (level 30) helps keep threat on your pet.",
        PROF_TIP,
    },
    enchants = enchants(WEAPON_ENCHANT),
    consumables = CONSUMABLES,
    races = { "Night Elf", "Orc", "Skyborne", "Troll", "Human" },
}

CW.ClassGuides.HUNTER.MARKSMANSHIP = {
    role = "DPS",
    name = "Marksmanship",
    url = "https://www.method.gg/wow-forever/class-guides/marksmanship-hunter",
    intro = "Likely the best endgame Hunter spec: quick burst damage with Mortal Shots, Ranged Weapon Specialization and Barrage, plus Sniper Shot (level 40) as a big power spike. Playable with your pet or alone with Lone Wolf.",
    strengths = { "Easy to play", "High burst damage and great mobility", "Pets with abilities for every situation", "Can be played with or without a pet", "Good self reliance / sustain with a pet", "Strong in open world PvP" },
    weaknesses = { "Deadzone (5-8 yards) can be annoying", "Mana issues if you spam your buttons", "Ammo + food dependent, less inventory space", "Pulling threat off the pet / tank is common if you do too much damage" },
    stats = HUNTER_STATS,
    statsNote = HUNTER_STATS_NOTE,
    gear = {
        status = "partial",
        sets = gearSets({
            { slot = "Weapon", id = 250619, name = "Legionite Glaive", kind = "craft", where = "Blacksmithing" },
        }, {
            { slot = "Weapon", id = 22314, name = "Huntsman's Harpoon", kind = "dungeon", where = "Dire Maul East", boss = "Isalien" },
        }),
        trinkets = {
            { id = 22321, name = "Heart of Wyrmthalak", note = "One of the two best trinkets." },
            { id = 13965, name = "Blackhand's Breadth", note = "One of the two best trinkets." },
            { id = 18473, name = "Royal Seal of Eldre'Thalas", note = "Strong alternative." },
            { id = 280071, name = "Flamebreak Talisman", note = "Strong alternative." },
            { id = 260205, name = "Highborne Research Tablet", note = "Strong alternative." },
        },
    },
    rotation = {
        intro = "No fixed rotation: press what is off cooldown. Main buttons are Multi-Shot, Arcane Shot and Aimed Shot; from level 40 Sniper Shot is a new opener.",
        sections = {
            { name = "Lone Wolf build", steps = {
                { "Before pull: apply Hunter's Mark", 1130 },
                { "Before pull: make sure Trueshot Aura is active", 1299346 },
                { "Rapid Fire + racial", 3045 },
                { "Sniper Shot", 1310687 },
                { "Arcane Shot", 3044 },
                { "Multi-Shot", 2643 },
                { "Stay at range; use Freezing Trap, Frost Trap and Concussive Shot to keep the mob away", 14308 },
            } },
            { name = "Pet build", steps = {
                { "Before pull: apply Hunter's Mark", 1130 },
                { "Before pull: feed your pet and make sure Trueshot Aura is active", 1299346 },
                { "Send in your pet" },
                { "Rapid Fire + racial", 3045 },
                { "Sniper Shot", 1310687 },
                { "Arcane Shot", 3044 },
                { "Multi-Shot", 2643 },
            } },
        },
        playstyle = {
            MANA_TIP,
            "Without a pet (Lone Wolf) nothing tanks for you: use traps to keep mobs away, otherwise your damage drops a lot.",
        },
    },
    tips = {
        PET_TIP, TRAPS_TIP, DEFENSIVE_TIP, PROF_TIP,
    },
    enchants = enchants(WEAPON_ENCHANT),
    consumables = CONSUMABLES,
    races = { "Night Elf", "Skyborne", "Human", "Troll" },
}

CW.ClassGuides.HUNTER.SURVIVAL = {
    role = "DPS",
    name = "Survival",
    url = "https://www.method.gg/wow-forever/class-guides/survival-hunter",
    intro = "The weakest yet most unique Hunter spec in PvE: full melee or a ranged / melee weaving build (Mongoose Bite, Raptor Strike, Strider Kick, Counterattack). Needs more work for the same damage and only really comes online at level 30.",
    strengths = { "Uses both melee and ranged abilities", "Full melee or ranged / melee weaving", "High mobility", "Pets with abilities for every situation", "High self reliance / sustain", "Solid open world PvP", "Deadzone is less of an issue" },
    weaknesses = { "Pet management is hard at first", "Mana issues if you spam your buttons", "Ammo + food dependent, less inventory space", "Does not truly come online until level 30", "More complicated playstyle than other Hunter specs" },
    stats = HUNTER_STATS,
    statsNote = HUNTER_STATS_NOTE,
    gear = {
        status = "partial",
        sets = gearSets({
            { slot = "MainHand", id = 1728, name = "Teebu's Blazing Longsword", kind = "world", where = "World drop (BoE)" },
            { slot = "OffHand", id = 18392, name = "Distracting Dagger", kind = "dungeon", where = "Dire Maul West", boss = "Prince Tortheldrin" },
        }, {
            { slot = "MainHand", id = 6622, name = "Sword of Zeal", kind = "world", where = "World drop (BoE)" },
            { slot = "OffHand", id = 13368, name = "Bonescraper", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        }),
        trinkets = {
            { id = 22321, name = "Heart of Wyrmthalak", note = "One of the two best trinkets." },
            { id = 13965, name = "Blackhand's Breadth", note = "One of the two best trinkets." },
            { id = 19289, name = "Darkmoon Card: Maelstrom", note = "Strong alternative." },
            { id = 11815, name = "Hand of Justice", note = "Strong alternative." },
            { id = 260205, name = "Highborne Research Tablet", note = "Strong alternative." },
        },
    },
    rotation = {
        intro = "A priority list rather than a fixed rotation. The weaving build deals more damage but is harder; Full Melee is easier with lower damage. Mana runs out fast if you spam.",
        sections = {
            { name = "Ranged / Melee Weaving", steps = {
                { "Before pull: apply Hunter's Mark, feed your pet, check Trueshot Aura and the right tracking", 1130 },
                { "Send in your pet" },
                { "Rapid Fire + racial", 3045 },
                { "Aimed Shot to start combat", 20900 },
                { "Multi-Shot", 2643 },
                { "Raptor Strike and Strider Kick on cooldown", 409748 },
                { "Mongoose Bite whenever you can", 14271 },
                { "Explosive Trap in AoE, Immolation Trap in single target", 14317 },
            } },
            { name = "Full Melee", steps = {
                { "Before pull: apply Hunter's Mark, feed your pet, check Trueshot Aura and the right tracking", 1130 },
                { "Send in your pet" },
                { "Rapid Fire + racial", 3045 },
                { "Aimed Shot to start combat", 20900 },
                { "Multi-Shot", 2643 },
                { "Raptor Strike and Strider Kick on cooldown", 409748 },
                { "Mongoose Bite and Counterattack whenever you can", 14271 },
                { "Explosive Trap in AoE, Immolation Trap in single target", 14317 },
            } },
        },
        playstyle = {
            "When Expose Prey procs, use Mongoose Bite as fast as possible: it does not stack, so another proc before you use it is lost damage.",
            "Improved Tracking: track the creature type you are fighting, otherwise the talent (5% extra damage) is dead.",
            MANA_TIP,
        },
    },
    tips = {
        PET_TIP, "Use your traps as much as possible; " .. TRAPS_TIP, PROF_TIP,
    },
    -- Method's Survival enchant table has its slot labels shifted by one row; mapped here by enchant content.
    enchants = {
        { "Weapon", "Enchant Weapon - Crusader + Enchant Weapon - Agility + SAF-T Ultra Precision Scope (alt: 2x Enchant Weapon - Agility + Biznicks 247x128 Accurascope)", 20034 },
        { "Head", "Arcanum of Rapidity (alt: Lesser Arcanum of Voracity)", 18329 },
        { "Back", "Enchant Cloak - Agility (alt: Enchant Cloak - Subtlety)", 1219587 },
        { "Chest", "Enchant Chest - Greater Stats (alt: Enchant Chest - Stats)", 20025 },
        { "Wrist", "Enchant Bracer - Superior Agility (alt: Greater Agility)", 1248599 },
        { "Gloves", "Enchant Gloves - Superior Agility (alt: Enchant Gloves - Agility)", 25080 },
        { "Legs", "Arcanum of Rapidity (alt: Lesser Arcanum of Voracity)", 18329 },
        { "Boots", "Enchant Boots - Minor Speed (alt: Enchant Boots - Greater Agility)", 13890 },
        { "Neck", "Enchant Necklace - Agility", 1249059 },
    },
    consumables = {
        { id = 274274, name = "Flask of Natural Aggression", note = "Best flask." },
        { id = 274275, name = "Flask of Natural Precision", note = "Alternative flask." },
        { id = 250328, name = "Elixir of Cunning", note = "Best elixir." },
        { id = 13452, name = "Elixir of the Mongoose", note = "Alternative elixir." },
        { id = 13932, name = "Poached Sunscale Salmon", note = "Best food." },
        { id = 13934, name = "Mightfish Steak", note = "Alternative food." },
        { id = 250943, name = "Major Frenzy Potion", note = "Best potion." },
        { id = 250955, name = "Potion of Beast Slaying", note = "Alternative potion." },
    },
    races = { "Night Elf", "Human", "Skyborne", "Troll", "Orc" },
}
