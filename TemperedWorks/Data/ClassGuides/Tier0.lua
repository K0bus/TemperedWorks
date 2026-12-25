-- Tier 0 (Dungeon Set 1) pieces per class, the always-available alternative to the Tier 0.5 questline pieces. Hand-written from Forever guides; schema: docs/advisor/guides-de-classe.md
local ADDON_NAME, CW = ...

CW.ClassTier0 = CW.ClassTier0 or {}

CW.ClassTier0.DRUID = { set = "Wildheart Raiment",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "3 pieces: +30 Attack Power.",
        "4 pieces: When struck in combat, has a 5% chance to increase your movement speed by 10% for 8 sec. Can only occur once every 60 sec.",
        "5 pieces: Chance on spellcast to restore 200 Mana, on melee attack to regenerate 20 Energy over 5 sec, and when struck by a melee attack to generate 10 Rage.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16720, name = "Wildheart Cowl", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16718, name = "Wildheart Spaulders", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Gizrul the Slavener" },
        { slot = "Chest", id = 16706, name = "Wildheart Vest", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16714, name = "Wildheart Bracers", kind = "dungeon", where = "Stratholme" },
        { slot = "Gloves", id = 16717, name = "Wildheart Gloves", kind = "dungeon", where = "Stratholme", boss = "The Unforgiven" },
        { slot = "Belt", id = 16716, name = "Wildheart Belt", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Legs", id = 16719, name = "Wildheart Kilt", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16715, name = "Wildheart Boots", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Mother Smolderweb" },
    } }

CW.ClassTier0.HUNTER = { set = "Beaststalker Armor",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: +30 Attack Power.",
        "4 pieces: When struck in combat, has a 8% chance to remove a Root effect from yourself. Can only occur once every 60 sec.",
        "5 pieces: Your melee and ranged autoattacks have a 5% chance to energize you for 200 mana.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16677, name = "Beaststalker's Cap", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16679, name = "Beaststalker's Mantle", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Overlord Wyrmthalak" },
        { slot = "Chest", id = 16674, name = "Beaststalker's Tunic", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16681, name = "Beaststalker's Bindings", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Pyroguard Emberseer" },
        { slot = "Gloves", id = 16676, name = "Beaststalker's Gloves", kind = "dungeon", where = "Lower Blackrock Spire", boss = "War Master Voone" },
        { slot = "Belt", id = 16680, name = "Beaststalker's Belt", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Legs", id = 16678, name = "Beaststalker's Pants", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16675, name = "Beaststalker's Boots", kind = "dungeon", where = "Stratholme", boss = "Nerub'enkan" },
    } }

CW.ClassTier0.MAGE = { set = "Magister's Regalia",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "4 pieces: When struck in combat has a 2% chance of freezing the attacker in place for 3 sec. Can only occur once every 60 sec.",
        "5 pieces: Your spellcasts have a 5% chance to energize you for 200 mana.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16686, name = "Magister's Crown", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16689, name = "Magister's Mantle", kind = "dungeon", where = "Scholomance", boss = "Ras Frostwhisper" },
        { slot = "Chest", id = 16688, name = "Magister's Robes", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16683, name = "Magister's Bindings", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Gloves", id = 16684, name = "Magister's Gloves", kind = "dungeon", where = "Scholomance", boss = "Doctor Theolen Krastinov" },
        { slot = "Belt", id = 16685, name = "Magister's Belt", kind = "dungeon", where = "Scholomance", boss = "Doctor Theolen Krastinov" },
        { slot = "Legs", id = 16687, name = "Magister's Leggings", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16682, name = "Magister's Boots", kind = "dungeon", where = "Stratholme", boss = "Hearthsinger Forresten" },
    } }

CW.ClassTier0.PALADIN = { set = "Lightforge Armor",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "4 pieces: When struck by a harmful spell, has a 7% chance of Silencing the caster for 3 sec. Can only occur once every 60 sec.",
        "5 pieces: Chance on melee autoattack and spellcast to increase your damage and healing done by magical spells and effects by up to 65 for 10 sec.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16727, name = "Lightforge Helm", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16729, name = "Lightforge Spaulders", kind = "dungeon", where = "Upper Blackrock Spire", boss = "The Beast" },
        { slot = "Chest", id = 16726, name = "Lightforge Breastplate", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16722, name = "Lightforge Bracers", kind = "dungeon", where = "Scholomance", boss = "The Ravenian" },
        { slot = "Gloves", id = 16724, name = "Lightforge Gauntlets", kind = "dungeon", where = "Stratholme", boss = "Balnazzar" },
        { slot = "Belt", id = 16723, name = "Lightforge Belt", kind = "dungeon", where = "Stratholme", boss = "Timmy the Cruel" },
        { slot = "Legs", id = 16728, name = "Lightforge Legplates", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16725, name = "Lightforge Boots", kind = "dungeon", where = "Stratholme", boss = "Balnazzar" },
    } }

CW.ClassTier0.PRIEST = { set = "Vestments of the Devout",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "4 pieces: When struck in combat has a 2% chance of shielding the wearer in a protective shield which will absorb 488 damage. Can only occur once every 60 sec.",
        "5 pieces: Your spellcasts have a 5% chance to energize you for 200 mana.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16693, name = "Devout Crown", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16695, name = "Devout Mantle", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Solakar Flamewreath" },
        { slot = "Chest", id = 16690, name = "Devout Robe", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16697, name = "Devout Bracers", kind = "dungeon", where = "Stratholme / Scholomance" },
        { slot = "Gloves", id = 16692, name = "Devout Gloves", kind = "dungeon", where = "Stratholme", boss = "Archivist Galford" },
        { slot = "Belt", id = 16696, name = "Devout Belt", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin" },
        { slot = "Legs", id = 16694, name = "Devout Skirt", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16691, name = "Devout Sandals", kind = "dungeon", where = "Stratholme", boss = "Maleki the Pallid" },
    } }

CW.ClassTier0.ROGUE = { set = "Shadowcraft Armor",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: +30 Attack Power.",
        "4 pieces: When struck in combat, has a 5% chance to remove a Snare effect from yourself. Can only occur once every 60 sec.",
        "5 pieces: Chance on melee attack to restore 20 Energy.",
        "6 pieces: Restores 15 health per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16707, name = "Shadowcraft Cap", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16708, name = "Shadowcraft Spaulders", kind = "dungeon", where = "Stratholme", boss = "Cannon Master Willey" },
        { slot = "Chest", id = 16721, name = "Shadowcraft Tunic", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16710, name = "Shadowcraft Bracers", kind = "dungeon", where = "Scholomance", boss = "Instructor Malicia" },
        { slot = "Gloves", id = 16712, name = "Shadowcraft Gloves", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Shadow Hunter Vosh'gajin" },
        { slot = "Belt", id = 16713, name = "Shadowcraft Belt", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Legs", id = 16709, name = "Shadowcraft Pants", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16711, name = "Shadowcraft Boots", kind = "dungeon", where = "Scholomance", boss = "Rattlegore" },
    } }

CW.ClassTier0.SHAMAN = { set = "The Elements",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "4 pieces: When struck in melee combat, has a 5% chance of Disarming the attacker for 4 sec. Can only occur once every 60 sec.",
        "5 pieces: Chance on melee autoattack and spellcast to increase your damage and healing done by magical spells and effects by up to 65 for 10 sec.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16667, name = "Coif of Elements", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16669, name = "Pauldrons of Elements", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand" },
        { slot = "Chest", id = 16666, name = "Vest of Elements", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16671, name = "Bindings of Elements", kind = "dungeon", where = "Stratholme" },
        { slot = "Gloves", id = 16672, name = "Gauntlets of Elements", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Pyroguard Emberseer" },
        { slot = "Belt", id = 16673, name = "Cord of Elements", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Legs", id = 16668, name = "Kilt of Elements", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16670, name = "Boots of Elements", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Highlord Omokk" },
    } }

CW.ClassTier0.WARLOCK = { set = "Dreadmist Raiment",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: Increases damage and healing done by magical spells and effects by up to 18.",
        "4 pieces: When struck in combat has a 2% chance of causing the attacker to flee in terror for 2 sec. Can only occur once every 60 sec.",
        "5 pieces: Your spellcasts have a 5% chance to heal you for 270 to 330.",
        "6 pieces: Restores 8 mana per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16698, name = "Dreadmist Mask", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16701, name = "Dreadmist Mantle", kind = "dungeon", where = "Scholomance", boss = "Jandice Barov" },
        { slot = "Chest", id = 16700, name = "Dreadmist Robe", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16703, name = "Dreadmist Bracers", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Gloves", id = 16705, name = "Dreadmist Wraps", kind = "dungeon", where = "Scholomance", boss = "Lorekeeper Polkelt" },
        { slot = "Belt", id = 16702, name = "Dreadmist Belt", kind = "dungeon", where = "Scholomance", boss = "Kirtonos the Herald" },
        { slot = "Legs", id = 16699, name = "Dreadmist Leggings", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16704, name = "Dreadmist Sandals", kind = "dungeon", where = "Stratholme", boss = "Baroness Anastari" },
    } }

CW.ClassTier0.WARRIOR = { set = "Battlegear of Valor",
    bonuses = {
        "2 pieces: +8 All Resistances.",
        "3 pieces: +15 Strength.",
        "4 pieces: When struck in combat, has a 10% chance to remove a Disarm effect from yourself. Can only occur once every 60 sec.",
        "5 pieces: Chance on melee attack to heal for 88 to 132 and generate 10 Rage.",
        "6 pieces: Restores 15 health per 5 sec.",
    },
    items = {
        { slot = "Head", id = 16731, name = "Helm of Valor", kind = "dungeon", where = "Scholomance", boss = "Darkmaster Gandling" },
        { slot = "Shoulders", id = 16733, name = "Spaulders of Valor", kind = "dungeon", where = "Upper Blackrock Spire", boss = "Warchief Rend Blackhand" },
        { slot = "Chest", id = 16730, name = "Breastplate of Valor", kind = "dungeon", where = "Upper Blackrock Spire", boss = "General Drakkisath" },
        { slot = "Wrist", id = 16735, name = "Bracers of Valor", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Quartermaster Zigris" },
        { slot = "Gloves", id = 16737, name = "Gauntlets of Valor", kind = "dungeon", where = "Stratholme", boss = "Ramstein the Gorger" },
        { slot = "Belt", id = 16736, name = "Belt of Valor", kind = "dungeon", where = "Stratholme" },
        { slot = "Legs", id = 16732, name = "Legplates of Valor", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
        { slot = "Boots", id = 16734, name = "Boots of Valor", kind = "dungeon", where = "Scholomance", boss = "Kirtonos the Herald" },
    } }
