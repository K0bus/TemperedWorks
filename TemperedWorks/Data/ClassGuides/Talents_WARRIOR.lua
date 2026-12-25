-- Talent builds (WARRIOR): the "Talent Point Order" of the Method WoW Forever class guides, written by hand. Schema: docs/advisor/guides-de-classe.md (section Talents)
local ADDON_NAME, CW = ...

CW.ClassTalents = CW.ClassTalents or {}
CW.ClassTalents.WARRIOR = CW.ClassTalents.WARRIOR or {}

CW.ClassTalents.WARRIOR.ARMS = {
    { name = "Standard Arms", order = {
        { 10, 12286, "Improved Rend" }, { 11, 12286, "Improved Rend" }, { 12, 12286, "Improved Rend" }, { 13, 12282, "Improved Heroic Strike" }, { 14, 12282, "Improved Heroic Strike" },
        { 15, 12295, "Improved Tactical Mastery" }, { 16, 12295, "Improved Tactical Mastery" }, { 17, 12295, "Improved Tactical Mastery" }, { 18, 12290, "Improved Overpower" }, { 19, 12290, "Improved Overpower" },
        { 20, 12296, "Anger Management" }, { 21, 12834, "Deep Wounds" }, { 22, 12834, "Deep Wounds" }, { 23, 12834, "Deep Wounds" }, { 24, 12282, "Improved Heroic Strike" },
        { 25, 12163, "Two-Handed Weapon Specialization" }, { 26, 12163, "Two-Handed Weapon Specialization" }, { 27, 12163, "Two-Handed Weapon Specialization" }, { 28, 16493, "Impale" }, { 29, 16493, "Impale" },
        { 30, 1310222, "Spearing Strike" }, { 31, 12292, "Sweeping Strikes" }, { 32, 1289682, "Bloodthrill" }, { 33, 1289682, "Bloodthrill" }, { 34, 1290261, "Weaponmaster" },
        { 35, 1290261, "Weaponmaster" }, { 36, 1290261, "Weaponmaster" }, { 37, 1290261, "Weaponmaster" }, { 38, 1290261, "Weaponmaster" }, { 39, 12862, "Improved Slam" },
        { 40, 12862, "Improved Slam" }, { 41, 12294, "Mortal Strike" }, { 42, 12320, "Cruelty" }, { 43, 12320, "Cruelty" }, { 44, 12320, "Cruelty" },
        { 45, 12320, "Cruelty" }, { 46, 12320, "Cruelty" }, { 47, 12322, "Unbridled Wrath" }, { 48, 12322, "Unbridled Wrath" }, { 49, 12322, "Unbridled Wrath" },
        { 50, 12322, "Unbridled Wrath" }, { 51, 12322, "Unbridled Wrath" }, { 52, 12317, "Enrage" }, { 53, 12317, "Enrage" }, { 54, 12317, "Enrage" },
        { 55, 12317, "Enrage" }, { 56, 12317, "Enrage" }, { 57, 1329555, "Reckless Swings" }, { 58, 20502, "Improved Execute" }, { 59, 20502, "Improved Execute" },
        { 60, 1323964, "Lingering Rage" },
    } },
}

CW.ClassTalents.WARRIOR.FURY = {
    { name = "Standard Raid Build", order = {
        { 10, 12320, "Cruelty" }, { 11, 12320, "Cruelty" }, { 12, 12320, "Cruelty" }, { 13, 12320, "Cruelty" }, { 14, 12320, "Cruelty" },
        { 15, 12322, "Unbridled Wrath" }, { 16, 12322, "Unbridled Wrath" }, { 17, 12322, "Unbridled Wrath" }, { 18, 12322, "Unbridled Wrath" }, { 19, 12322, "Unbridled Wrath" },
        { 20, 1323963, "Furious Precision" }, { 21, 1323963, "Furious Precision" }, { 22, 1323963, "Furious Precision" }, { 23, 12317, "Enrage" }, { 24, 12317, "Enrage" },
        { 25, 23584, "Dual Wield Specialization" }, { 26, 23584, "Dual Wield Specialization" }, { 27, 23584, "Dual Wield Specialization" }, { 28, 23584, "Dual Wield Specialization" }, { 29, 23584, "Dual Wield Specialization" },
        { 30, 1329555, "Reckless Swings" }, { 31, 20502, "Improved Execute" }, { 32, 20502, "Improved Execute" }, { 33, 12328, "Death Wish" }, { 34, 20500, "Improved Berserker Rage" },
        { 35, 12319, "Flurry" }, { 36, 12319, "Flurry" }, { 37, 12319, "Flurry" }, { 38, 1310315, "Improved Whirlwind" }, { 39, 1310315, "Improved Whirlwind" },
        { 40, 23881, "Bloodthirst" }, { 41, 12286, "Improved Rend" }, { 42, 12286, "Improved Rend" }, { 43, 12286, "Improved Rend" }, { 44, 12282, "Improved Heroic Strike" },
        { 45, 12282, "Improved Heroic Strike" }, { 46, 12282, "Improved Heroic Strike" }, { 47, 12295, "Improved Tactical Mastery" }, { 48, 12295, "Improved Tactical Mastery" }, { 49, 12295, "Improved Tactical Mastery" },
        { 50, 12290, "Improved Overpower" }, { 51, 12290, "Improved Overpower" }, { 52, 12834, "Deep Wounds" }, { 53, 12834, "Deep Wounds" }, { 54, 12834, "Deep Wounds" },
        { 55, 12296, "Anger Management" }, { 56, 16493, "Impale" }, { 57, 16493, "Impale" }, { 58, 20500, "Improved Berserker Rage" }, { 59, 12317, "Enrage" },
        { 60, 12317, "Enrage" },
    } },
}

CW.ClassTalents.WARRIOR.PROTECTION = {
    { name = "Standard Raid Build", order = {
        { 10, 12298, "Shield Specialization" }, { 11, 12298, "Shield Specialization" }, { 12, 12298, "Shield Specialization" }, { 13, 12298, "Shield Specialization" }, { 14, 12298, "Shield Specialization" },
        { 15, 12297, "Anticipation" }, { 16, 12297, "Anticipation" }, { 17, 12297, "Anticipation" }, { 18, 12297, "Anticipation" }, { 19, 12297, "Anticipation" },
        { 20, 12797, "Improved Revenge" }, { 21, 12797, "Improved Revenge" }, { 22, 12797, "Improved Revenge" }, { 23, 1310316, "Master of Defense" }, { 24, 1310316, "Master of Defense" },
        { 25, 12975, "Last Stand" }, { 26, 12792, "Defiance" }, { 27, 12792, "Defiance" }, { 28, 12792, "Defiance" }, { 29, 1310317, "Vanguard" },
        { 30, 12809, "Concussion Blow" }, { 31, 12312, "Improved Shield Wall" }, { 32, 12312, "Improved Shield Wall" }, { 33, 29787, "Focused Rage" }, { 34, 29787, "Focused Rage" },
        { 35, 16538, "Bastion" }, { 36, 16538, "Bastion" }, { 37, 16538, "Bastion" }, { 38, 16538, "Bastion" }, { 39, 16538, "Bastion" },
        { 40, 23922, "Shield Slam" }, { 41, 16462, "Deflection" }, { 42, 16462, "Deflection" }, { 43, 16462, "Deflection" }, { 44, 16462, "Deflection" },
        { 45, 16462, "Deflection" }, { 46, 12286, "Improved Rend" }, { 47, 12286, "Improved Rend" }, { 48, 12286, "Improved Rend" }, { 49, 12834, "Deep Wounds" },
        { 50, 12834, "Deep Wounds" }, { 51, 12834, "Deep Wounds" }, { 52, 16493, "Impale" }, { 53, 16493, "Impale" }, { 54, 12295, "Improved Tactical Mastery" },
        { 55, 12295, "Improved Tactical Mastery" }, { 56, 12295, "Improved Tactical Mastery" }, { 57, 12296, "Anger Management" }, { 58, 12320, "Cruelty" }, { 59, 12320, "Cruelty" },
        { 60, 12320, "Cruelty" },
    } },
    { name = "Standard Dungeon Build", order = {
        { 10, 12320, "Cruelty" }, { 11, 12320, "Cruelty" }, { 12, 12320, "Cruelty" }, { 13, 12320, "Cruelty" },
        { 14, 12320, "Cruelty" }, { 15, 12322, "Unbridled Wrath" }, { 16, 12322, "Unbridled Wrath" }, { 17, 12322, "Unbridled Wrath" },
        { 18, 12322, "Unbridled Wrath" }, { 19, 12322, "Unbridled Wrath" }, { 20, 12317, "Enrage" }, { 21, 12317, "Enrage" },
        { 22, 12317, "Enrage" }, { 23, 12317, "Enrage" }, { 24, 12317, "Enrage" }, { 25, 12298, "Shield Specialization" },
        { 26, 12298, "Shield Specialization" }, { 27, 12298, "Shield Specialization" }, { 28, 12298, "Shield Specialization" }, { 29, 12298, "Shield Specialization" },
        { 30, 12797, "Improved Revenge" }, { 31, 12797, "Improved Revenge" }, { 32, 12797, "Improved Revenge" }, { 33, 12287, "Improved Thunder Clap" },
        { 34, 12287, "Improved Thunder Clap" }, { 35, 12287, "Improved Thunder Clap" }, { 36, 1310316, "Master of Defense" }, { 37, 1310316, "Master of Defense" },
        { 38, 12792, "Defiance" }, { 39, 12792, "Defiance" }, { 40, 12792, "Defiance" }, { 41, 12975, "Last Stand" },
        { 42, 1310317, "Vanguard" }, { 43, 12311, "Improved Shield Bash" }, { 44, 12311, "Improved Shield Bash" }, { 45, 12809, "Concussion Blow" },
        { 46, 29787, "Focused Rage" }, { 47, 29787, "Focused Rage" }, { 48, 12312, "Improved Shield Wall" }, { 49, 16538, "Bastion" },
        { 50, 16538, "Bastion" }, { 51, 16538, "Bastion" }, { 52, 16538, "Bastion" }, { 53, 16538, "Bastion" },
        { 54, 12312, "Improved Shield Wall" }, { 55, 23922, "Shield Slam" }, { 56, 12323, "Piercing Howl" }, { 57, 29787, "Focused Rage" },
        { 58, 16462, "Deflection" }, { 59, 16462, "Deflection" }, { 60, 1329555, "Reckless Swings" },
    } },
}
