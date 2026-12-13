local ADDON_NAME, CW = ...

-- Class kits: what the ClassKit module shows for each class. Pure data, read by Modules/ClassKit.lua.
--
-- Spells are given by id (any rank) with their English name (settings key, tests, fallback label). At run time the client
-- names the spell in its own language and the spell book adds every rank the character knows with that name, so one id per
-- spell is enough for cooldowns, and aura lists also catch ranks missing here. Ids are from the 1.12 spell list, from memory:
-- NOT verified in the Forever client (see /tw classprobe and docs/projet/PLAN-Classes.md).
--
--   cooldowns = { { id, name, focus? } }     spells with a cooldown, in display order (unknown spells are skipped)
--   reactive  = { { id, name, edge? } }       usable only after an event (dodge, parry, low health): shown while usable
--   procs     = { { name, ids, dur?, edge? } } player buffs shown big while up (dur: seconds, for the urgency clock)
--   timers    = { { name, ids } }             player buffs drawn as duration bars (Slice and Dice...)
--   target    = { { name, ids, stacks? } }    your debuffs on the target, with a faint placeholder while missing
--   pips      = { kind = "combo" | "aura" | "item", ids, max, item, name }
--   bars      = { "swing", "energy", "fiveSec", "autoShot" }
--   states    = { { name, ids } }             one-of auras (seal, aspect, armor, shield): the active one, or a faint reminder
--   forms     = true                          the shapeshift / stance / aura bar
--   totems    = true                          the four totem slots
--   reminders = { { kind = "item"|"ammo"|"pet"|"happiness", item, min, spell, name } }
-- `focus` (melee, tank, healer, caster, hunter) limits an entry to a spec focus (Specs module); nil = every focus.
local K = {}
CW.ClassKits = K

K.WARRIOR = {
    cooldowns = {
        { id = 100, name = "Charge" }, { id = 20252, name = "Intercept" }, { id = 12294, name = "Mortal Strike" },
        { id = 23881, name = "Bloodthirst" }, { id = 23922, name = "Shield Slam" }, { id = 1680, name = "Whirlwind" },
        { id = 2565, name = "Shield Block", focus = "tank" }, { id = 6343, name = "Thunder Clap" }, { id = 6552, name = "Pummel" },
        { id = 72, name = "Shield Bash" }, { id = 355, name = "Taunt", focus = "tank" }, { id = 694, name = "Mocking Blow", focus = "tank" },
        { id = 2687, name = "Bloodrage" }, { id = 18499, name = "Berserker Rage" }, { id = 12292, name = "Death Wish" },
        { id = 12328, name = "Sweeping Strikes" }, { id = 12809, name = "Concussion Blow" }, { id = 5246, name = "Intimidating Shout" },
        { id = 676, name = "Disarm" }, { id = 1719, name = "Recklessness" }, { id = 871, name = "Shield Wall" },
        { id = 20230, name = "Retaliation" }, { id = 12975, name = "Last Stand" }, { id = 1161, name = "Challenging Shout", focus = "tank" },
    },
    reactive = { { id = 7384, name = "Overpower", edge = true }, { id = 6572, name = "Revenge" }, { id = 5308, name = "Execute", edge = true } },
    procs = {
        { name = "Enrage", ids = { 12880, 14201, 14202, 14203, 14204 }, dur = 12 },
        { name = "Flurry", ids = { 12966, 12967, 12968, 12969, 12970 }, dur = 15 },
    },
    timers = { { name = "Death Wish", ids = { 12292 } }, { name = "Recklessness", ids = { 1719 } }, { name = "Shield Wall", ids = { 871 } } },
    target = {
        { name = "Sunder Armor", ids = { 7386, 7405, 8380, 11596, 11597 }, stacks = 5 },
        { name = "Demoralizing Shout", ids = { 1160, 6190, 11554, 11555, 11556 } },
        { name = "Thunder Clap", ids = { 6343, 8198, 8204, 8205, 11580, 11581 } },
        { name = "Rend", ids = { 772, 6546, 6547, 6548, 11572, 11573, 11574 }, focus = "melee" },
        { name = "Hamstring", ids = { 1715, 7372, 7373 }, focus = "melee" },
        { name = "Mortal Strike", ids = { 12294, 21551, 21552, 21553 } },
    },
    bars = { "swing" },
    states = { { name = "Battle Shout", ids = { 6673, 5242, 6192, 11549, 11550, 11551, 25289 } } },
    forms = true,
    edge = "WARRIOR",
}

K.PALADIN = {
    cooldowns = {
        { id = 20271, name = "Judgement" }, { id = 26573, name = "Consecration" }, { id = 879, name = "Exorcism" },
        { id = 20473, name = "Holy Shock" }, { id = 20925, name = "Holy Shield", focus = "tank" }, { id = 853, name = "Hammer of Justice" },
        { id = 20066, name = "Repentance" }, { id = 2878, name = "Turn Undead" }, { id = 20216, name = "Divine Favor" },
        { id = 1044, name = "Blessing of Freedom" }, { id = 1022, name = "Blessing of Protection" }, { id = 6940, name = "Blessing of Sacrifice" },
        { id = 498, name = "Divine Protection" }, { id = 642, name = "Divine Shield" }, { id = 633, name = "Lay on Hands" },
        { id = 19752, name = "Divine Intervention" },
    },
    reactive = { { id = 24275, name = "Hammer of Wrath", edge = true } },
    procs = {
        { name = "Vengeance", ids = { 20050, 20052, 20053, 20054, 20055 }, dur = 8 },
        { name = "Divine Favor", ids = { 20216 } },
    },
    timers = { { name = "Divine Shield", ids = { 642, 1020 } }, { name = "Divine Protection", ids = { 498, 5573 } } },
    target = {
        { name = "Judgement of the Crusader", ids = { 21183, 20188, 20300, 20301, 20302, 20303 } },
        { name = "Judgement of Wisdom", ids = { 20186, 20354, 20355 } },
        { name = "Judgement of Light", ids = { 20185, 20344, 20345, 20346 } },
        { name = "Judgement of Justice", ids = { 20184 } },
        { name = "Hammer of Justice", ids = { 853, 5588, 5589, 10308 } },
    },
    pips = { kind = "aura", name = "Holy Shield", ids = { 20925, 20927, 20928 }, max = 4 },
    bars = { "swing", "fiveSec" },
    states = {
        { name = "Seal", ids = { 21084, 20287, 20288, 20289, 20290, 20291, 20292, 20293, 21082, 20162, 20305, 20306, 20307, 20308,
            20165, 20347, 20348, 20349, 20166, 20356, 20357, 20164, 20375, 20915, 20918, 20919, 20920 } },
        { name = "Blessing", ids = { 19740, 19834, 19835, 19836, 19837, 19838, 25291, 19742, 19850, 19852, 19853, 19854, 25290,
            20217, 1038, 19977, 19978, 19979, 20911, 20912, 20913, 20914, 25782, 25894, 25898, 25895, 25916, 25918, 25899, 25890 } },
    },
    forms = true,
    reminders = { { kind = "item", item = 17033, min = 1, spell = 19752, name = "Symbol of Divinity" } },
    edge = "PALADIN",
}

K.HUNTER = {
    cooldowns = {
        { id = 19434, name = "Aimed Shot" }, { id = 2643, name = "Multi-Shot" }, { id = 3044, name = "Arcane Shot" },
        { id = 1510, name = "Volley" }, { id = 5116, name = "Concussive Shot" }, { id = 19503, name = "Scatter Shot" },
        { id = 19386, name = "Wyvern Sting" }, { id = 20736, name = "Distracting Shot" }, { id = 2973, name = "Raptor Strike" },
        { id = 781, name = "Disengage" }, { id = 1499, name = "Freezing Trap" }, { id = 13809, name = "Frost Trap" },
        { id = 13795, name = "Immolation Trap" }, { id = 13813, name = "Explosive Trap" }, { id = 3045, name = "Rapid Fire" },
        { id = 19574, name = "Bestial Wrath" }, { id = 19577, name = "Intimidation" }, { id = 19263, name = "Deterrence" },
        { id = 5384, name = "Feign Death" },
    },
    reactive = { { id = 1495, name = "Mongoose Bite", edge = true }, { id = 19306, name = "Counterattack" } },
    procs = {
        { name = "Quick Shots", ids = { 6150 }, dur = 12, edge = true },
        { name = "Rapid Fire", ids = { 3045 }, dur = 15 },
    },
    timers = { { name = "Rapid Fire", ids = { 3045 } }, { name = "Bestial Wrath", ids = { 19574 } } },
    target = {
        { name = "Hunter's Mark", ids = { 1130, 14323, 14324, 14325 } },
        { name = "Serpent Sting", ids = { 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295 } },
        { name = "Viper Sting", ids = { 3034, 14279, 14280 } },
        { name = "Scorpid Sting", ids = { 3043, 14275, 14276, 14277 } },
        { name = "Wing Clip", ids = { 2974, 14267, 14268 } },
    },
    bars = { "autoShot", "swing" },
    states = { { name = "Aspect", ids = { 13165, 14318, 14319, 14320, 14321, 14322, 25296, 5118, 13159, 13163, 20043, 20190, 13161, 34074 } } },
    reminders = {
        { kind = "ammo", min = 200, name = "Ammunition" },
        { kind = "pet", name = "Pet" },
        { kind = "happiness", name = "Pet happiness" },
    },
    edge = "HUNTER",
}

K.ROGUE = {
    cooldowns = {
        { id = 1766, name = "Kick" }, { id = 1776, name = "Gouge" }, { id = 408, name = "Kidney Shot" }, { id = 2094, name = "Blind" },
        { id = 14278, name = "Ghostly Strike" }, { id = 1725, name = "Distract" }, { id = 14183, name = "Premeditation" },
        { id = 14177, name = "Cold Blood" }, { id = 13877, name = "Blade Flurry" }, { id = 13750, name = "Adrenaline Rush" },
        { id = 2983, name = "Sprint" }, { id = 5277, name = "Evasion" }, { id = 1856, name = "Vanish" }, { id = 14185, name = "Preparation" },
    },
    reactive = { { id = 14251, name = "Riposte", edge = true } },
    procs = {
        { name = "Cold Blood", ids = { 14177 }, edge = true },
        { name = "Remorseless Attacks", ids = { 14143, 14149 }, dur = 20 },
    },
    timers = {
        { name = "Slice and Dice", ids = { 5171, 6774 } },
        { name = "Blade Flurry", ids = { 13877 } }, { name = "Adrenaline Rush", ids = { 13750 } }, { name = "Evasion", ids = { 5277 } },
    },
    target = {
        { name = "Rupture", ids = { 1943, 8639, 8640, 11273, 11274, 11275 } },
        { name = "Expose Armor", ids = { 8647, 8649, 8650, 11197, 11198 } },
        { name = "Garrote", ids = { 703, 8631, 8632, 8633, 11289, 11290 } },
        { name = "Deadly Poison", ids = { 2818, 2819, 11353, 11354, 25349 }, stacks = 5 },
        { name = "Kidney Shot", ids = { 408, 8643 } },
        { name = "Gouge", ids = { 1776, 1777, 8629, 11285, 11286 } },
    },
    pips = { kind = "combo", max = 5 },
    bars = { "energy", "swing" },
    forms = true,
    reminders = { { kind = "item", item = 5140, min = 1, spell = 1856, name = "Flash Powder" }, { kind = "item", item = 5530, min = 1, spell = 2094, name = "Blinding Powder" } },
    edge = "ROGUE",
}

K.PRIEST = {
    cooldowns = {
        { id = 17, name = "Power Word: Shield" }, { id = 8092, name = "Mind Blast" }, { id = 14914, name = "Holy Fire" },
        { id = 2944, name = "Devouring Plague" }, { id = 15487, name = "Silence" }, { id = 8122, name = "Psychic Scream" },
        { id = 586, name = "Fade" }, { id = 6346, name = "Fear Ward" }, { id = 13908, name = "Desperate Prayer" },
        { id = 14751, name = "Inner Focus" }, { id = 10060, name = "Power Infusion" }, { id = 13896, name = "Feedback" },
        { id = 2651, name = "Elune's Grace" }, { id = 10797, name = "Starshards" },
    },
    procs = {
        { name = "Inner Focus", ids = { 14751 }, edge = true },
        { name = "Spirit Tap", ids = { 15271 }, dur = 15 },
        { name = "Power Infusion", ids = { 10060 }, dur = 15 },
    },
    timers = { { name = "Fear Ward", ids = { 6346 } }, { name = "Power Word: Shield", ids = { 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 } } },
    target = {
        { name = "Shadow Word: Pain", ids = { 589, 594, 970, 992, 2767, 10892, 10893, 10894 } },
        { name = "Vampiric Embrace", ids = { 15286 } },
        { name = "Shadow Vulnerability", ids = { 15258 }, stacks = 5 },
        { name = "Devouring Plague", ids = { 2944, 19276, 19277, 19278, 19279, 19280 } },
        { name = "Holy Fire", ids = { 14914, 15262, 15263, 15264, 15265, 15266, 15267, 15261 } },
    },
    bars = { "fiveSec" },
    states = { { name = "Inner Fire", ids = { 588, 7128, 602, 1006, 10951, 10952 } } },
    forms = true,
    reminders = { { kind = "item", item = 17029, min = 2, spell = 21564, name = "Sacred Candle" } },
    edge = "PRIEST",
}

K.SHAMAN = {
    cooldowns = {
        { id = 8042, name = "Earth Shock" }, { id = 8050, name = "Flame Shock" }, { id = 8056, name = "Frost Shock" },
        { id = 17364, name = "Stormstrike" }, { id = 421, name = "Chain Lightning" }, { id = 16166, name = "Elemental Mastery" },
        { id = 16188, name = "Nature's Swiftness" }, { id = 16190, name = "Mana Tide Totem" }, { id = 8177, name = "Grounding Totem" },
        { id = 1535, name = "Fire Nova Totem" }, { id = 2484, name = "Earthbind Totem" }, { id = 5730, name = "Stoneclaw Totem" },
        { id = 20608, name = "Reincarnation" }, { id = 556, name = "Astral Recall" },
    },
    procs = {
        { name = "Clearcasting", ids = { 16246 }, dur = 15, edge = true },
        { name = "Flurry", ids = { 16257, 16277, 16278, 16279, 16280 }, dur = 15 },
        { name = "Elemental Mastery", ids = { 16166 }, edge = true },
        { name = "Nature's Swiftness", ids = { 16188 } },
    },
    target = {
        { name = "Flame Shock", ids = { 8050, 8052, 8053, 10447, 10448, 29228 } },
        { name = "Frost Shock", ids = { 8056, 8058, 10472, 10473 } },
        { name = "Stormstrike", ids = { 17364 } },
    },
    -- Maelstrom Weapon (Season of Discovery rune): 408505 is the id verified in the Forever client (1.166.1)
    pips = { kind = "aura", name = "Maelstrom Weapon", ids = { 408505, 53817 }, max = 5 },
    bars = { "swing", "fiveSec" },
    states = { { name = "Lightning Shield", ids = { 324, 325, 905, 945, 8134, 10431, 10432 } } },
    totems = true,
    reminders = { { kind = "item", item = 17030, min = 1, spell = 20608, name = "Ankh" } },
    edge = "SHAMAN",
}

K.MAGE = {
    cooldowns = {
        { id = 2136, name = "Fire Blast" }, { id = 122, name = "Frost Nova" }, { id = 120, name = "Cone of Cold" },
        { id = 2139, name = "Counterspell" }, { id = 1953, name = "Blink" }, { id = 11113, name = "Blast Wave" },
        { id = 543, name = "Fire Ward" }, { id = 6143, name = "Frost Ward" }, { id = 11426, name = "Ice Barrier" },
        { id = 12043, name = "Presence of Mind" }, { id = 12042, name = "Arcane Power" }, { id = 11129, name = "Combustion" },
        { id = 12472, name = "Cold Snap" }, { id = 11958, name = "Ice Block" }, { id = 12051, name = "Evocation" },
    },
    procs = {
        { name = "Clearcasting", ids = { 12536 }, dur = 15, edge = true },
        { name = "Presence of Mind", ids = { 12043 }, edge = true },
        { name = "Arcane Power", ids = { 12042 }, dur = 15 },
        { name = "Combustion", ids = { 28682 } },
    },
    timers = { { name = "Ice Barrier", ids = { 11426, 13031, 13032, 13033 } }, { name = "Mana Shield", ids = { 1463, 8494, 8495, 10191, 10192, 10193 } } },
    target = {
        { name = "Fire Vulnerability", ids = { 22959 }, stacks = 5 },
        { name = "Winter's Chill", ids = { 12579 }, stacks = 5 },
        { name = "Ignite", ids = { 12654 } },
        { name = "Polymorph", ids = { 118, 12824, 12825, 12826, 28270, 28271, 28272 } },
        { name = "Frost Nova", ids = { 122, 865, 6131, 10230 } },
    },
    bars = { "fiveSec" },
    states = { { name = "Armor", ids = { 168, 7300, 7301, 7302, 7320, 10219, 10220, 6117, 22782, 22783 } } },
    reminders = {
        { kind = "item", item = 17020, min = 5, spell = 23028, name = "Arcane Powder" },
        { kind = "item", item = 17031, min = 2, spell = 3561, name = "Rune of Teleportation" },
        { kind = "item", item = 8008, min = 1, spell = 10054, name = "Mana Ruby" },
    },
    edge = "MAGE",
}

K.WARLOCK = {
    cooldowns = {
        { id = 6789, name = "Death Coil" }, { id = 5484, name = "Howl of Terror" }, { id = 17877, name = "Shadowburn" },
        { id = 17962, name = "Conflagrate" }, { id = 6353, name = "Soul Fire" }, { id = 603, name = "Curse of Doom" },
        { id = 18288, name = "Amplify Curse" }, { id = 18708, name = "Fel Domination" }, { id = 1122, name = "Inferno" },
        { id = 19244, name = "Spell Lock" }, { id = 19505, name = "Devour Magic" }, { id = 6358, name = "Seduction" },
        { id = 7812, name = "Sacrifice" },
    },
    procs = { { name = "Shadow Trance", ids = { 17941 }, dur = 10, edge = true } },
    timers = { { name = "Sacrifice", ids = { 7812, 19438, 19440, 19441, 19442, 19443 } } },
    target = {
        { name = "Corruption", ids = { 172, 6222, 6223, 7648, 11671, 11672, 25311 } },
        { name = "Curse of Agony", ids = { 980, 1014, 6217, 11711, 11712, 11713 } },
        { name = "Immolate", ids = { 348, 707, 1094, 2941, 11665, 11667, 11668, 25309 } },
        { name = "Siphon Life", ids = { 18265, 18879, 18880, 18881 } },
        { name = "Curse of the Elements", ids = { 1490, 11721, 11722 } },
        { name = "Curse of Shadow", ids = { 17862, 17937 } },
        { name = "Curse of Recklessness", ids = { 704, 7658, 7659, 11717 } },
        { name = "Curse of Doom", ids = { 603 } },
        { name = "Curse of Weakness", ids = { 702, 1108, 6205, 7646, 11707, 11708 } },
        { name = "Curse of Tongues", ids = { 1714, 11719 } },
        { name = "Fear", ids = { 5782, 6213, 6215 } },
        { name = "Banish", ids = { 710, 18647 } },
    },
    pips = { kind = "item", item = 6265, max = 5, name = "Soul Shard" },
    bars = { "fiveSec" },
    states = { { name = "Armor", ids = { 687, 696, 706, 1086, 11733, 11734, 11735 } } },
    reminders = {
        { kind = "item", item = 6265, min = 3, name = "Soul Shard" },
        { kind = "item", item = 5509, min = 1, spell = 6201, name = "Healthstone", any = { 5509, 5510, 5511, 5512, 9421, 19004, 19005, 19006, 19007, 19008, 19009, 19010, 19011, 19012, 19013 } },
        { kind = "pet", name = "Demon" },
    },
    edge = "WARLOCK",
}

K.DRUID = {
    cooldowns = {
        { id = 16857, name = "Faerie Fire (Feral)" }, { id = 5211, name = "Bash" }, { id = 16979, name = "Feral Charge" },
        { id = 6795, name = "Growl", focus = "tank" }, { id = 5209, name = "Challenging Roar", focus = "tank" }, { id = 5229, name = "Enrage" },
        { id = 22842, name = "Frenzied Regeneration" }, { id = 5217, name = "Tiger's Fury" }, { id = 1850, name = "Dash" },
        { id = 8998, name = "Cower" }, { id = 18562, name = "Swiftmend" }, { id = 16914, name = "Hurricane" },
        { id = 22812, name = "Barkskin" }, { id = 17116, name = "Nature's Swiftness" }, { id = 29166, name = "Innervate" },
        { id = 20484, name = "Rebirth" }, { id = 740, name = "Tranquility" },
    },
    procs = {
        { name = "Clearcasting", ids = { 16870 }, dur = 15, edge = true },
        { name = "Nature's Grace", ids = { 16886 }, dur = 15 },
        { name = "Nature's Swiftness", ids = { 17116 } },
        { name = "Innervate", ids = { 29166 }, dur = 20 },
    },
    timers = { { name = "Tiger's Fury", ids = { 5217, 6793, 9845, 9846 } }, { name = "Barkskin", ids = { 22812 } }, { name = "Frenzied Regeneration", ids = { 22842, 22895, 22896 } } },
    target = {
        { name = "Faerie Fire", ids = { 770, 778, 9749, 9907, 16857, 17390, 17391, 17392 } },
        { name = "Rake", ids = { 1822, 1823, 1824, 9904 } },
        { name = "Rip", ids = { 1079, 9492, 9493, 9752, 9894, 9896 } },
        { name = "Moonfire", ids = { 8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 } },
        { name = "Insect Swarm", ids = { 5570, 24974, 24975, 24976, 24977 } },
        { name = "Demoralizing Roar", ids = { 99, 1735, 9490, 9747, 9898 } },
    },
    pips = { kind = "combo", max = 5, power = "ENERGY" },
    bars = { "energy", "fiveSec" },
    states = { { name = "Thorns", ids = { 467, 782, 1075, 8914, 9756, 9910 } } },
    forms = true,
    edge = "DRUID",
}

K.ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

--- Pure: does entry `e` apply to spec focus `focus`?
function K.ForFocus(e, focus)
    local f = e.focus
    if not f or not focus or focus == "auto" then return true end
    if type(f) == "table" then for _, x in ipairs(f) do if x == focus then return true end end return false end
    return f == focus
end

--- Pure: the settings key of an entry of section `section` ("cooldowns:Charge").
function K.Key(section, e) return section .. ":" .. (e.name or tostring(e.id)) end

--- Pure: problems in the data (tests): missing names / ids, duplicate keys, unknown bars.
function K.Validate()
    local bad, BARS = {}, { swing = true, energy = true, fiveSec = true, autoShot = true }
    for _, class in ipairs(K.ORDER) do
        local k = K[class]
        if not k then bad[#bad + 1] = class .. ": no kit" else
            local seen = {}
            for _, section in ipairs({ "cooldowns", "reactive", "procs", "timers", "target", "states" }) do
                for i, e in ipairs(k[section] or {}) do
                    local key = K.Key(section, e)
                    if seen[key] then bad[#bad + 1] = class .. " duplicate " .. key end
                    seen[key] = true
                    if type(e.name) ~= "string" then bad[#bad + 1] = class .. " " .. section .. " #" .. i .. ": no name" end
                    if section == "cooldowns" or section == "reactive" then
                        if type(e.id) ~= "number" then bad[#bad + 1] = class .. " " .. key .. ": no id" end
                    elseif type(e.ids) ~= "table" or #e.ids == 0 then bad[#bad + 1] = class .. " " .. key .. ": no ids" end
                end
            end
            for _, b in ipairs(k.bars or {}) do if not BARS[b] then bad[#bad + 1] = class .. " unknown bar " .. tostring(b) end end
            if not k.edge then bad[#bad + 1] = class .. ": no edge art" end
        end
    end
    return bad
end
