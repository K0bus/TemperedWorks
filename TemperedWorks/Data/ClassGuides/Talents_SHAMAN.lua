-- Talent builds (SHAMAN): the "Talent Point Order" of the Method WoW Forever class guides, written by hand. Schema: docs/advisor/guides-de-classe.md (section Talents)
local ADDON_NAME, CW = ...

CW.ClassTalents = CW.ClassTalents or {}
CW.ClassTalents.SHAMAN = CW.ClassTalents.SHAMAN or {}

CW.ClassTalents.SHAMAN.ELEMENTAL = {
    { name = "Fire Nova", order = {
        { 10, 16035, "Concussion" }, { 11, 16035, "Concussion" }, { 12, 16035, "Concussion" }, { 13, 16035, "Concussion" },
        { 14, 16035, "Concussion" }, { 15, 16578, "Elemental Alacrity" }, { 16, 16578, "Elemental Alacrity" }, { 17, 16578, "Elemental Alacrity" },
        { 18, 16038, "Call of Flame" }, { 19, 16038, "Call of Flame" }, { 20, 16164, "Elemental Focus" }, { 21, 16038, "Call of Flame" },
        { 22, 16039, "Convection" }, { 23, 16039, "Convection" }, { 24, 16039, "Convection" }, { 25, 16086, "Trial by Fire" },
        { 26, 16086, "Trial by Fire" }, { 27, 29062, "Eye of the Storm" }, { 28, 29062, "Eye of the Storm" }, { 29, 29062, "Eye of the Storm" },
        { 30, 408438, "Lightning Overload" }, { 31, 408438, "Lightning Overload" }, { 32, 408438, "Lightning Overload" }, { 33, 16120, "Call of Thunder" },
        { 34, 16039, "Convection" }, { 35, 16089, "Elemental Fury" }, { 36, 16089, "Elemental Fury" }, { 37, 16089, "Elemental Fury" },
        { 38, 16089, "Elemental Fury" }, { 39, 16089, "Elemental Fury" }, { 40, 16166, "Lightning Mastery" }, { 41, 17485, "Ancestral Knowledge" },
        { 42, 17485, "Ancestral Knowledge" }, { 43, 17485, "Ancestral Knowledge" }, { 44, 17485, "Ancestral Knowledge" }, { 45, 17485, "Ancestral Knowledge" },
        { 46, 16255, "Thundering Strikes" }, { 47, 16255, "Thundering Strikes" }, { 48, 16255, "Thundering Strikes" }, { 49, 16255, "Thundering Strikes" },
        { 50, 16255, "Thundering Strikes" }, { 51, 1223030, "Shamanistic Focus" }, { 52, 16179, "Tidal Focus" }, { 53, 16179, "Tidal Focus" },
        { 54, 16179, "Tidal Focus" }, { 55, 16179, "Tidal Focus" }, { 56, 16179, "Tidal Focus" }, { 57, 1223033, "Mindfulness" },
        { 58, 1223033, "Mindfulness" }, { 59, 1223033, "Mindfulness" }, { 60, 16039, "Convection" },
    } },
    { name = "Standard (Single Target)", order = {
        { 10, 16035, "Concussion" }, { 11, 16035, "Concussion" }, { 12, 16035, "Concussion" }, { 13, 16035, "Concussion" },
        { 14, 16035, "Concussion" }, { 15, 16578, "Elemental Alacrity" }, { 16, 16578, "Elemental Alacrity" }, { 17, 16578, "Elemental Alacrity" },
        { 18, 16038, "Call of Flame" }, { 19, 16038, "Call of Flame" }, { 20, 16164, "Elemental Focus" }, { 21, 16038, "Call of Flame" },
        { 22, 16039, "Convection" }, { 23, 16039, "Convection" }, { 24, 16039, "Convection" }, { 25, 29062, "Eye of the Storm" },
        { 26, 29062, "Eye of the Storm" }, { 27, 29062, "Eye of the Storm" }, { 28, 16039, "Convection" }, { 29, 16039, "Convection" },
        { 30, 408438, "Lightning Overload" }, { 31, 408438, "Lightning Overload" }, { 32, 408438, "Lightning Overload" }, { 33, 16120, "Call of Thunder" },
        { 34, 28999, "Elemental Reach" }, { 35, 16089, "Elemental Fury" }, { 36, 16089, "Elemental Fury" }, { 37, 16089, "Elemental Fury" },
        { 38, 16089, "Elemental Fury" }, { 39, 16089, "Elemental Fury" }, { 40, 16166, "Lightning Mastery" }, { 41, 16255, "Thundering Strikes" },
        { 42, 16255, "Thundering Strikes" }, { 43, 16255, "Thundering Strikes" }, { 44, 16255, "Thundering Strikes" }, { 45, 16255, "Thundering Strikes" },
        { 46, 17485, "Ancestral Knowledge" }, { 47, 17485, "Ancestral Knowledge" }, { 48, 17485, "Ancestral Knowledge" }, { 49, 17485, "Ancestral Knowledge" },
        { 50, 17485, "Ancestral Knowledge" }, { 51, 1223030, "Shamanistic Focus" }, { 52, 16179, "Tidal Focus" }, { 53, 16179, "Tidal Focus" },
        { 54, 16179, "Tidal Focus" }, { 55, 16179, "Tidal Focus" }, { 56, 16179, "Tidal Focus" }, { 57, 1223033, "Mindfulness" },
        { 58, 1223033, "Mindfulness" }, { 59, 1223033, "Mindfulness" }, { 60, 28999, "Elemental Reach" },
    } },
}

CW.ClassTalents.SHAMAN.ENHANCEMENT = {
    { name = "Recommended Build", order = {
        { 10, 16255, "Thundering Strikes" }, { 11, 16255, "Thundering Strikes" }, { 12, 16255, "Thundering Strikes" }, { 13, 16255, "Thundering Strikes" },
        { 14, 16255, "Thundering Strikes" }, { 15, 415140, "Mental Dexterity" }, { 16, 415140, "Mental Dexterity" }, { 17, 415140, "Mental Dexterity" },
        { 18, 17485, "Ancestral Knowledge" }, { 19, 17485, "Ancestral Knowledge" }, { 20, 1223030, "Shamanistic Focus" }, { 21, 16266, "Elemental Weapons" },
        { 22, 16266, "Elemental Weapons" }, { 23, 16266, "Elemental Weapons" }, { 24, 17485, "Ancestral Knowledge" }, { 25, 17364, "Stormstrike" },
        { 26, 16256, "Flurry" }, { 27, 16256, "Flurry" }, { 28, 16256, "Flurry" }, { 29, 16256, "Flurry" },
        { 30, 1223031, "Improved Stormstrike" }, { 31, 1223031, "Improved Stormstrike" }, { 32, 16268, "Spirit Weapons" }, { 33, 30812, "Mental Quickness" },
        { 34, 30812, "Mental Quickness" }, { 35, 408498, "Maelstrom Weapon" }, { 36, 408498, "Maelstrom Weapon" }, { 37, 408498, "Maelstrom Weapon" },
        { 38, 408498, "Maelstrom Weapon" }, { 39, 408498, "Maelstrom Weapon" }, { 40, 425336, "Rage of the Farseer" }, { 41, 16035, "Concussion" },
        { 42, 16035, "Concussion" }, { 43, 16035, "Concussion" }, { 44, 16035, "Concussion" }, { 45, 16035, "Concussion" },
        { 46, 30160, "Elemental Devastation" }, { 47, 30160, "Elemental Devastation" }, { 48, 30160, "Elemental Devastation" }, { 49, 16038, "Call of Flame" },
        { 50, 16038, "Call of Flame" }, { 51, 16164, "Elemental Focus" }, { 52, 16038, "Call of Flame" }, { 53, 16040, "Reverberation" },
        { 54, 16040, "Reverberation" }, { 55, 16040, "Reverberation" }, { 56, 16086, "Trial by Fire" }, { 57, 16086, "Trial by Fire" },
        { 58, 16256, "Flurry" }, { 59, 17485, "Ancestral Knowledge" }, { 60, 17485, "Ancestral Knowledge" },
    } },
    { name = "Extra Hit & Mana Regen",
      order = {
        { 10, 16255, "Thundering Strikes" }, { 11, 16255, "Thundering Strikes" }, { 12, 16255, "Thundering Strikes" }, { 13, 16255, "Thundering Strikes" },
        { 14, 16255, "Thundering Strikes" }, { 15, 415140, "Mental Dexterity" }, { 16, 415140, "Mental Dexterity" }, { 17, 415140, "Mental Dexterity" },
        { 18, 17485, "Ancestral Knowledge" }, { 19, 17485, "Ancestral Knowledge" }, { 20, 1223030, "Shamanistic Focus" }, { 21, 16266, "Elemental Weapons" },
        { 22, 16266, "Elemental Weapons" }, { 23, 16266, "Elemental Weapons" }, { 24, 17485, "Ancestral Knowledge" }, { 25, 17364, "Stormstrike" },
        { 26, 16256, "Flurry" }, { 27, 16256, "Flurry" }, { 28, 16256, "Flurry" }, { 29, 16256, "Flurry" },
        { 30, 1223031, "Improved Stormstrike" }, { 31, 16268, "Spirit Weapons" }, { 32, 1223031, "Improved Stormstrike" }, { 33, 16179, "Tidal Focus" },
        { 34, 16179, "Tidal Focus" }, { 35, 16179, "Tidal Focus" }, { 36, 16179, "Tidal Focus" }, { 37, 16179, "Tidal Focus" },
        { 38, 1223033, "Mindfulness" }, { 39, 1223033, "Mindfulness" }, { 40, 1223033, "Mindfulness" }, { 41, 30812, "Mental Quickness" },
        { 42, 30812, "Mental Quickness" }, { 43, 408498, "Maelstrom Weapon" }, { 44, 408498, "Maelstrom Weapon" }, { 45, 408498, "Maelstrom Weapon" },
        { 46, 408498, "Maelstrom Weapon" }, { 47, 408498, "Maelstrom Weapon" }, { 48, 425336, "Rage of the Farseer" }, { 49, 16256, "Flurry" },
        { 50, 16035, "Concussion" }, { 51, 16035, "Concussion" }, { 52, 16035, "Concussion" }, { 53, 16035, "Concussion" },
        { 54, 16035, "Concussion" }, { 55, 30160, "Elemental Devastation" }, { 56, 30160, "Elemental Devastation" }, { 57, 30160, "Elemental Devastation" },
        { 58, 16038, "Call of Flame" }, { 59, 16038, "Call of Flame" }, { 60, 16164, "Elemental Focus" },
      } },
}

CW.ClassTalents.SHAMAN.RESTORATION = {
    { name = "Deep Resto Build", order = {
        { 10, 16179, "Tidal Focus" }, { 11, 16179, "Tidal Focus" }, { 12, 16179, "Tidal Focus" }, { 13, 16179, "Tidal Focus" },
        { 14, 16179, "Tidal Focus" }, { 15, 1223033, "Mindfulness" }, { 16, 1223033, "Mindfulness" }, { 17, 1223033, "Mindfulness" },
        { 18, 16173, "Totemic Focus" }, { 19, 16173, "Totemic Focus" }, { 20, 408510, "Water Shield" }, { 21, 16176, "Ancestral Healing" },
        { 22, 16176, "Ancestral Healing" }, { 23, 16176, "Ancestral Healing" }, { 24, 16173, "Totemic Focus" }, { 25, 16190, "Mana Tide Totem" },
        { 26, 16187, "Restorative Totems" }, { 27, 16187, "Restorative Totems" }, { 28, 16187, "Restorative Totems" }, { 29, 16187, "Restorative Totems" },
        { 30, 29206, "Healing Way" }, { 31, 29206, "Healing Way" }, { 32, 29206, "Healing Way" }, { 33, 16188, "Nature's Swiftness" },
        { 34, 16187, "Restorative Totems" }, { 35, 16178, "Purification" }, { 36, 16178, "Purification" }, { 37, 16178, "Purification" },
        { 38, 16178, "Purification" }, { 39, 16178, "Purification" }, { 40, 408521, "Riptide" }, { 41, 16182, "Improved Healing Wave" },
        { 42, 16182, "Improved Healing Wave" }, { 43, 16182, "Improved Healing Wave" }, { 44, 16182, "Improved Healing Wave" }, { 45, 16182, "Improved Healing Wave" },
        { 46, 16173, "Totemic Focus" }, { 47, 16173, "Totemic Focus" }, { 48, 16194, "Tidal Mastery" }, { 49, 16194, "Tidal Mastery" },
        { 50, 16194, "Tidal Mastery" }, { 51, 16194, "Tidal Mastery" }, { 52, 16194, "Tidal Mastery" }, { 53, 17485, "Ancestral Knowledge" },
        { 54, 17485, "Ancestral Knowledge" }, { 55, 17485, "Ancestral Knowledge" }, { 56, 17485, "Ancestral Knowledge" }, { 57, 17485, "Ancestral Knowledge" },
        { 58, 16181, "Healing Focus" }, { 59, 16181, "Healing Focus" }, { 60, 16181, "Healing Focus" },
    } },
}
