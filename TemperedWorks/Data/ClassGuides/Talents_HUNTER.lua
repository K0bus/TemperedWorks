-- Talent builds (HUNTER): the "Talent Point Order" of the Method WoW Forever class guides, written by hand. Schema: docs/advisor/guides-de-classe.md (section Talents)
local ADDON_NAME, CW = ...

CW.ClassTalents = CW.ClassTalents or {}
CW.ClassTalents.HUNTER = CW.ClassTalents.HUNTER or {}

CW.ClassTalents.HUNTER.BEASTMASTERY = {
    { name = "Optimal Beast Mastery Talents",
      order = {
        { 10, 19552, "Deadly Aspects" }, { 11, 19552, "Deadly Aspects" }, { 12, 19552, "Deadly Aspects" }, { 13, 19552, "Deadly Aspects" }, { 14, 19552, "Deadly Aspects" }, { 15, 1223755, "Focused Fire" },
        { 16, 1223755, "Focused Fire" }, { 17, 24443, "Improved Revive Pet" }, { 18, 24443, "Improved Revive Pet" }, { 19, 19583, "Endurance Training" }, { 20, 19596, "Bestial Swiftness" }, { 21, 19616, "Unleashed Fury" },
        { 22, 19616, "Unleashed Fury" }, { 23, 19616, "Unleashed Fury" }, { 24, 19616, "Unleashed Fury" }, { 25, 1293241, "Summon Hawk" }, { 26, 19616, "Unleashed Fury" }, { 27, 19598, "Ferocity" },
        { 28, 19598, "Ferocity" }, { 29, 19598, "Ferocity" }, { 30, 19577, "Intimidation" }, { 31, 19598, "Ferocity" }, { 32, 19598, "Ferocity" }, { 33, 19590, "Bestial Discipline" },
        { 34, 19590, "Bestial Discipline" }, { 35, 19621, "Frenzy" }, { 36, 19621, "Frenzy" }, { 37, 19621, "Frenzy" }, { 38, 19621, "Frenzy" }, { 39, 19621, "Frenzy" },
        { 40, 19574, "Bestial Wrath" }, { 41, 19426, "Lethal Attacks" }, { 42, 19426, "Lethal Attacks" }, { 43, 19426, "Lethal Attacks" }, { 44, 19426, "Lethal Attacks" }, { 45, 19426, "Lethal Attacks" },
        { 46, 1223984, "Careful Aim" }, { 47, 1223984, "Careful Aim" }, { 48, 1223984, "Careful Aim" }, { 49, 1223984, "Careful Aim" }, { 50, 1223984, "Careful Aim" }, { 51, 19498, "Hawk Eye" },
        { 52, 19498, "Hawk Eye" }, { 53, 19498, "Hawk Eye" }, { 54, 415405, "Rapid Killing" }, { 55, 415405, "Rapid Killing" }, { 56, 1299346, "Trueshot Aura" }, { 57, 19485, "Mortal Shots" },
        { 58, 19485, "Mortal Shots" }, { 59, 19485, "Mortal Shots" }, { 60, 19485, "Mortal Shots" },
      } },
}

CW.ClassTalents.HUNTER.MARKSMANSHIP = {
    { name = "Lone Wolf Marksmanship",
      order = {
        { 10, 19426, "Lethal Attacks" }, { 11, 19426, "Lethal Attacks" }, { 12, 19426, "Lethal Attacks" }, { 13, 19426, "Lethal Attacks" }, { 14, 19426, "Lethal Attacks" }, { 15, 1223984, "Careful Aim" },
        { 16, 1223984, "Careful Aim" }, { 17, 1223984, "Careful Aim" }, { 18, 1223984, "Careful Aim" }, { 19, 1223984, "Careful Aim" }, { 20, 415370, "Lone Wolf" }, { 21, 19498, "Hawk Eye" },
        { 22, 19498, "Hawk Eye" }, { 23, 19498, "Hawk Eye" }, { 24, 415405, "Rapid Killing" }, { 25, 1299346, "Trueshot Aura" }, { 26, 415405, "Rapid Killing" }, { 27, 19485, "Mortal Shots" },
        { 28, 19485, "Mortal Shots" }, { 29, 19485, "Mortal Shots" }, { 30, 19485, "Mortal Shots" }, { 31, 19485, "Mortal Shots" }, { 32, 1223987, "Rapid Recuperation" }, { 33, 1223987, "Rapid Recuperation" },
        { 34, 19461, "Barrage" }, { 35, 19507, "Ranged Weapon Specialization" }, { 36, 19507, "Ranged Weapon Specialization" }, { 37, 19507, "Ranged Weapon Specialization" }, { 38, 19507, "Ranged Weapon Specialization" }, { 39, 19507, "Ranged Weapon Specialization" },
        { 40, 1310687, "Sniper Shot" }, { 41, 19461, "Barrage" }, { 42, 19461, "Barrage" }, { 43, 19552, "Deadly Aspects" }, { 44, 19552, "Deadly Aspects" }, { 45, 19552, "Deadly Aspects" },
        { 46, 19552, "Deadly Aspects" }, { 47, 19552, "Deadly Aspects" }, { 48, 24293, "Improved Tracking" }, { 49, 24293, "Improved Tracking" }, { 50, 24293, "Improved Tracking" }, { 51, 24293, "Improved Tracking" },
        { 52, 24293, "Improved Tracking" }, { 53, 19184, "Entrapment" }, { 54, 19184, "Entrapment" }, { 55, 19184, "Entrapment" }, { 56, 19184, "Entrapment" }, { 57, 19184, "Entrapment" },
        { 58, 19290, "Surefooted" }, { 59, 19290, "Surefooted" }, { 60, 19290, "Surefooted" },
      } },
    { name = "Pet Build",
      order = {
        { 10, 19426, "Lethal Attacks" }, { 11, 19426, "Lethal Attacks" }, { 12, 19426, "Lethal Attacks" }, { 13, 19426, "Lethal Attacks" }, { 14, 19426, "Lethal Attacks" }, { 15, 1223984, "Careful Aim" },
        { 16, 1223984, "Careful Aim" }, { 17, 1223984, "Careful Aim" }, { 18, 1223984, "Careful Aim" }, { 19, 1223984, "Careful Aim" }, { 20, 19498, "Hawk Eye" }, { 21, 19498, "Hawk Eye" },
        { 22, 19498, "Hawk Eye" }, { 23, 415405, "Rapid Killing" }, { 24, 415405, "Rapid Killing" }, { 25, 1299346, "Trueshot Aura" }, { 26, 19485, "Mortal Shots" }, { 27, 19485, "Mortal Shots" },
        { 28, 19485, "Mortal Shots" }, { 29, 19485, "Mortal Shots" }, { 30, 19485, "Mortal Shots" }, { 31, 19461, "Barrage" }, { 32, 19461, "Barrage" }, { 33, 19461, "Barrage" },
        { 34, 1223987, "Rapid Recuperation" }, { 35, 19507, "Ranged Weapon Specialization" }, { 36, 19507, "Ranged Weapon Specialization" }, { 37, 19507, "Ranged Weapon Specialization" }, { 38, 19507, "Ranged Weapon Specialization" }, { 39, 19507, "Ranged Weapon Specialization" },
        { 40, 1310687, "Sniper Shot" }, { 41, 1223987, "Rapid Recuperation" }, { 42, 19552, "Deadly Aspects" }, { 43, 19552, "Deadly Aspects" }, { 44, 19552, "Deadly Aspects" }, { 45, 19552, "Deadly Aspects" },
        { 46, 19552, "Deadly Aspects" }, { 47, 1223755, "Focused Fire" }, { 48, 1223755, "Focused Fire" }, { 49, 24443, "Improved Revive Pet" }, { 50, 24443, "Improved Revive Pet" }, { 51, 19583, "Endurance Training" },
        { 52, 19616, "Unleashed Fury" }, { 53, 19616, "Unleashed Fury" }, { 54, 19616, "Unleashed Fury" }, { 55, 19616, "Unleashed Fury" }, { 56, 19616, "Unleashed Fury" }, { 57, 19596, "Bestial Swiftness" },
        { 58, 19416, "Efficiency" }, { 59, 19416, "Efficiency" }, { 60, 19416, "Efficiency" },
      } },
}

CW.ClassTalents.HUNTER.SURVIVAL = {
    { name = "Ranged / Melee Weaving",
      order = {
        { 10, 24293, "Improved Tracking" }, { 11, 24293, "Improved Tracking" }, { 12, 24293, "Improved Tracking" }, { 13, 24293, "Improved Tracking" }, { 14, 24293, "Improved Tracking" }, { 15, 19159, "Savage Strikes" },
        { 16, 19159, "Savage Strikes" }, { 17, 19255, "Survivalist" }, { 18, 19255, "Survivalist" }, { 19, 19255, "Survivalist" }, { 20, 19263, "Deterrence" }, { 21, 19290, "Surefooted" },
        { 22, 19290, "Surefooted" }, { 23, 19290, "Surefooted" }, { 24, 19239, "Clever Traps" }, { 25, 1310627, "Predator's Edge" }, { 26, 1310627, "Predator's Edge" }, { 27, 1310627, "Predator's Edge" },
        { 28, 1310627, "Predator's Edge" }, { 29, 1310627, "Predator's Edge" }, { 30, 1317257, "Strider Kick" }, { 31, 1310532, "Expose Prey" }, { 32, 1310532, "Expose Prey" }, { 33, 440529, "Resourcefulness" },
        { 34, 440529, "Resourcefulness" }, { 35, 19426, "Lethal Attacks" }, { 36, 19426, "Lethal Attacks" }, { 37, 19426, "Lethal Attacks" }, { 38, 19426, "Lethal Attacks" }, { 39, 19426, "Lethal Attacks" },
        { 40, 1223984, "Careful Aim" }, { 41, 1223984, "Careful Aim" }, { 42, 1223984, "Careful Aim" }, { 43, 1223984, "Careful Aim" }, { 44, 1223984, "Careful Aim" }, { 45, 19552, "Deadly Aspects" },
        { 46, 19552, "Deadly Aspects" }, { 47, 19552, "Deadly Aspects" }, { 48, 19552, "Deadly Aspects" }, { 49, 19552, "Deadly Aspects" }, { 50, 1223755, "Focused Fire" }, { 51, 1223755, "Focused Fire" },
        { 52, 24443, "Improved Revive Pet" }, { 53, 24443, "Improved Revive Pet" }, { 54, 19583, "Endurance Training" }, { 55, 19616, "Unleashed Fury" }, { 56, 19616, "Unleashed Fury" }, { 57, 19616, "Unleashed Fury" },
        { 58, 19616, "Unleashed Fury" }, { 59, 19616, "Unleashed Fury" }, { 60, 19239, "Clever Traps" },
      } },
    { name = "Full Melee",
      order = {
        { 10, 24293, "Improved Tracking" }, { 11, 24293, "Improved Tracking" }, { 12, 24293, "Improved Tracking" }, { 13, 24293, "Improved Tracking" }, { 14, 24293, "Improved Tracking" }, { 15, 19159, "Savage Strikes" },
        { 16, 19159, "Savage Strikes" }, { 17, 19295, "Deflection" }, { 18, 19295, "Deflection" }, { 19, 19295, "Deflection" }, { 20, 19263, "Deterrence" }, { 21, 19290, "Surefooted" },
        { 22, 19290, "Surefooted" }, { 23, 19290, "Surefooted" }, { 24, 19295, "Deflection" }, { 25, 19306, "Counterattack" }, { 26, 1310627, "Predator's Edge" }, { 27, 1310627, "Predator's Edge" },
        { 28, 1310627, "Predator's Edge" }, { 29, 1310627, "Predator's Edge" }, { 30, 1317257, "Strider Kick" }, { 31, 1310532, "Expose Prey" }, { 32, 1310532, "Expose Prey" }, { 33, 440529, "Resourcefulness" },
        { 34, 440529, "Resourcefulness" }, { 35, 19552, "Deadly Aspects" }, { 36, 19552, "Deadly Aspects" }, { 37, 19552, "Deadly Aspects" }, { 38, 19552, "Deadly Aspects" }, { 39, 19552, "Deadly Aspects" },
        { 40, 1223755, "Focused Fire" }, { 41, 1223755, "Focused Fire" }, { 42, 24443, "Improved Revive Pet" }, { 43, 24443, "Improved Revive Pet" }, { 44, 19583, "Endurance Training" }, { 45, 19616, "Unleashed Fury" },
        { 46, 19616, "Unleashed Fury" }, { 47, 19616, "Unleashed Fury" }, { 48, 19616, "Unleashed Fury" }, { 49, 19616, "Unleashed Fury" }, { 50, 1293241, "Summon Hawk" }, { 51, 19426, "Lethal Attacks" },
        { 52, 19426, "Lethal Attacks" }, { 53, 19426, "Lethal Attacks" }, { 54, 19426, "Lethal Attacks" }, { 55, 19426, "Lethal Attacks" }, { 56, 1223984, "Careful Aim" }, { 57, 1223984, "Careful Aim" },
        { 58, 1223984, "Careful Aim" }, { 59, 1223984, "Careful Aim" }, { 60, 1223984, "Careful Aim" },
      } },
}
