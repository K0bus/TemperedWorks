-- Talent builds (WARLOCK): the "Talent Point Order" of the Method WoW Forever class guides, written by hand. Schema: docs/advisor/guides-de-classe.md (section Talents)
local ADDON_NAME, CW = ...

CW.ClassTalents = CW.ClassTalents or {}
CW.ClassTalents.WARLOCK = CW.ClassTalents.WARLOCK or {}

CW.ClassTalents.WARLOCK.AFFLICTION = {
    { name = "Shadow Mastery / Ruin", order = {
        { 10, 18174, "Suppression" }, { 11, 18174, "Suppression" }, { 12, 18174, "Suppression" }, { 13, 18174, "Suppression" },
        { 14, 17810, "Improved Corruption" }, { 15, 17810, "Improved Corruption" }, { 16, 17810, "Improved Corruption" }, { 17, 18174, "Suppression" },
        { 18, 18827, "Improved Bane of Agony" }, { 19, 18827, "Improved Bane of Agony" }, { 20, 427712, "Pandemic" }, { 21, 427712, "Pandemic" },
        { 22, 427712, "Pandemic" }, { 23, 18288, "Amplify Curse" }, { 24, 1310949, "Malevolence" }, { 25, 1310949, "Malevolence" },
        { 26, 1310949, "Malevolence" }, { 27, 1310949, "Malevolence" }, { 28, 1310949, "Malevolence" }, { 29, 18265, "Siphon Life" },
        { 30, 18094, "Nightfall" }, { 31, 18094, "Nightfall" }, { 32, 18271, "Shadow Mastery" }, { 33, 18271, "Shadow Mastery" },
        { 34, 18271, "Shadow Mastery" }, { 35, 18271, "Shadow Mastery" }, { 36, 18271, "Shadow Mastery" }, { 37, 18182, "Improved Life Tap" },
        { 38, 18182, "Improved Life Tap" }, { 39, 17810, "Improved Corruption" }, { 40, 17793, "Improved Shadow Bolt" }, { 41, 17793, "Improved Shadow Bolt" },
        { 42, 17793, "Improved Shadow Bolt" }, { 43, 17793, "Improved Shadow Bolt" }, { 44, 17793, "Improved Shadow Bolt" }, { 45, 17788, "Bane" },
        { 46, 17788, "Bane" }, { 47, 17788, "Bane" }, { 48, 17788, "Bane" }, { 49, 17788, "Bane" },
        { 50, 17778, "Cataclysm" }, { 51, 17778, "Cataclysm" }, { 52, 17959, "Ruin" }, { 53, 17959, "Ruin" },
        { 54, 17959, "Ruin" }, { 55, 17959, "Ruin" }, { 56, 17959, "Ruin" }, { 57, 17927, "Agonizing Flames" },
        { 58, 17927, "Agonizing Flames" }, { 59, 17927, "Agonizing Flames" }, { 60, 17810, "Improved Corruption" },
    } },
    { name = "Wrack", order = {
        { 10, 17810, "Improved Corruption" }, { 11, 17810, "Improved Corruption" }, { 12, 17810, "Improved Corruption" }, { 13, 17810, "Improved Corruption" },
        { 14, 17810, "Improved Corruption" }, { 15, 18174, "Suppression" }, { 16, 18174, "Suppression" }, { 17, 18174, "Suppression" },
        { 18, 18174, "Suppression" }, { 19, 18174, "Suppression" }, { 20, 18182, "Improved Life Tap" }, { 21, 18182, "Improved Life Tap" },
        { 22, 427712, "Pandemic" }, { 23, 427712, "Pandemic" }, { 24, 427712, "Pandemic" }, { 25, 18288, "Amplify Curse" },
        { 26, 18827, "Improved Bane of Agony" }, { 27, 18827, "Improved Bane of Agony" }, { 28, 1310949, "Malevolence" }, { 29, 1310949, "Malevolence" },
        { 30, 18094, "Nightfall" }, { 31, 18094, "Nightfall" }, { 32, 1310949, "Malevolence" }, { 33, 1310949, "Malevolence" },
        { 34, 1310949, "Malevolence" }, { 35, 18271, "Shadow Mastery" }, { 36, 18271, "Shadow Mastery" }, { 37, 18271, "Shadow Mastery" },
        { 38, 18271, "Shadow Mastery" }, { 39, 18271, "Shadow Mastery" }, { 40, 18265, "Siphon Life" }, { 41, 1316697, "Wrack" },
        { 42, 18697, "Demonic Embrace" }, { 43, 18697, "Demonic Embrace" }, { 44, 18697, "Demonic Embrace" }, { 45, 18697, "Demonic Embrace" },
        { 46, 18697, "Demonic Embrace" }, { 47, 18731, "Fel Vitality" }, { 48, 18731, "Fel Vitality" }, { 49, 18731, "Fel Vitality" },
        { 50, 1235316, "Demonic Aegis" }, { 51, 1235316, "Demonic Aegis" }, { 52, 18788, "Demonic Sacrifice" }, { 53, 17793, "Improved Shadow Bolt" },
        { 54, 17793, "Improved Shadow Bolt" }, { 55, 17793, "Improved Shadow Bolt" }, { 56, 17793, "Improved Shadow Bolt" }, { 57, 17793, "Improved Shadow Bolt" },
        { 58, 17804, "Soul Siphon" }, { 59, 17804, "Soul Siphon" }, { 60, 17804, "Soul Siphon" },
    } },
}

CW.ClassTalents.WARLOCK.DEMONOLOGY = {
    { name = "Fire Brand", order = {
        { 10, 18694, "Improved Imp" }, { 11, 18694, "Improved Imp" }, { 12, 18694, "Improved Imp" }, { 13, 18769, "Unholy Power" },
        { 14, 18769, "Unholy Power" }, { 15, 18769, "Unholy Power" }, { 16, 18769, "Unholy Power" }, { 17, 18769, "Unholy Power" },
        { 18, 18731, "Fel Vitality" }, { 19, 18731, "Fel Vitality" }, { 20, 18731, "Fel Vitality" }, { 21, 18788, "Demonic Sacrifice" },
        { 22, 18709, "Master Summoner" }, { 23, 18709, "Master Summoner" }, { 24, 1225214, "Demonic Energies" }, { 25, 440870, "Decimation" },
        { 26, 440870, "Decimation" }, { 27, 1293695, "Demonic Brand" }, { 28, 1293695, "Demonic Brand" }, { 29, 1293695, "Demonic Brand" },
        { 30, 412732, "Demonic Knowledge" }, { 31, 412732, "Demonic Knowledge" }, { 32, 412732, "Demonic Knowledge" }, { 33, 19028, "Soul Link" },
        { 34, 18708, "Fel Domination" }, { 35, 23785, "Master Demonologist" }, { 36, 23785, "Master Demonologist" }, { 37, 23785, "Master Demonologist" },
        { 38, 23785, "Master Demonologist" }, { 39, 23785, "Master Demonologist" }, { 40, 425464, "Demonic Pact" }, { 41, 17788, "Bane" },
        { 42, 17788, "Bane" }, { 43, 17788, "Bane" }, { 44, 17788, "Bane" }, { 45, 17788, "Bane" },
        { 46, 17959, "Ruin" }, { 47, 17959, "Ruin" }, { 48, 17959, "Ruin" }, { 49, 17959, "Ruin" },
        { 50, 17959, "Ruin" }, { 51, 17927, "Agonizing Flames" }, { 52, 17927, "Agonizing Flames" }, { 53, 17927, "Agonizing Flames" },
        { 54, 18119, "Aftermath" }, { 55, 18119, "Aftermath" }, { 56, 18119, "Aftermath" }, { 57, 18119, "Aftermath" },
        { 58, 18119, "Aftermath" }, { 59, 18174, "Suppression" }, { 60, 18174, "Suppression" },
    } },
    { name = "Shadow Brand", order = {
        { 10, 18769, "Unholy Power" }, { 11, 18769, "Unholy Power" }, { 12, 18769, "Unholy Power" }, { 13, 18769, "Unholy Power" },
        { 14, 18769, "Unholy Power" }, { 15, 18731, "Fel Vitality" }, { 16, 18731, "Fel Vitality" }, { 17, 18731, "Fel Vitality" },
        { 18, 18788, "Demonic Sacrifice" }, { 19, 18709, "Master Summoner" }, { 20, 18709, "Master Summoner" }, { 21, 1225214, "Demonic Energies" },
        { 22, 440870, "Decimation" }, { 23, 440870, "Decimation" }, { 24, 1293695, "Demonic Brand" }, { 25, 1293695, "Demonic Brand" },
        { 26, 1293695, "Demonic Brand" }, { 27, 412732, "Demonic Knowledge" }, { 28, 412732, "Demonic Knowledge" }, { 29, 412732, "Demonic Knowledge" },
        { 30, 19028, "Soul Link" }, { 31, 18708, "Fel Domination" }, { 32, 23785, "Master Demonologist" }, { 33, 23785, "Master Demonologist" },
        { 34, 23785, "Master Demonologist" }, { 35, 17788, "Bane" }, { 36, 17788, "Bane" }, { 37, 17788, "Bane" },
        { 38, 17788, "Bane" }, { 39, 17788, "Bane" }, { 40, 17959, "Ruin" }, { 41, 17959, "Ruin" },
        { 42, 17959, "Ruin" }, { 43, 17959, "Ruin" }, { 44, 17959, "Ruin" }, { 45, 17927, "Agonizing Flames" },
        { 46, 17927, "Agonizing Flames" }, { 47, 17927, "Agonizing Flames" }, { 48, 18119, "Aftermath" }, { 49, 18119, "Aftermath" },
        { 50, 18119, "Aftermath" }, { 51, 18119, "Aftermath" }, { 52, 18119, "Aftermath" }, { 53, 18174, "Suppression" },
        { 54, 18174, "Suppression" }, { 55, 18754, "Improved Sayaad" }, { 56, 18754, "Improved Sayaad" }, { 57, 18754, "Improved Sayaad" },
        { 58, 23785, "Master Demonologist" }, { 59, 23785, "Master Demonologist" }, { 60, 425464, "Demonic Pact" },
    } },
    { name = "Execute Build", order = {
        { 10, 18694, "Improved Imp" }, { 11, 18694, "Improved Imp" }, { 12, 18694, "Improved Imp" }, { 13, 18769, "Unholy Power" },
        { 14, 18769, "Unholy Power" }, { 15, 18769, "Unholy Power" }, { 16, 18769, "Unholy Power" }, { 17, 18769, "Unholy Power" },
        { 18, 18731, "Fel Vitality" }, { 19, 18731, "Fel Vitality" }, { 20, 18731, "Fel Vitality" }, { 21, 18788, "Demonic Sacrifice" },
        { 22, 18709, "Master Summoner" }, { 23, 18709, "Master Summoner" }, { 24, 1225214, "Demonic Energies" }, { 25, 440870, "Decimation" },
        { 26, 440870, "Decimation" }, { 27, 1293695, "Demonic Brand" }, { 28, 1293695, "Demonic Brand" }, { 29, 1293695, "Demonic Brand" },
        { 30, 412732, "Demonic Knowledge" }, { 31, 412732, "Demonic Knowledge" }, { 32, 412732, "Demonic Knowledge" }, { 33, 19028, "Soul Link" },
        { 34, 18708, "Fel Domination" }, { 35, 23785, "Master Demonologist" }, { 36, 23785, "Master Demonologist" }, { 37, 23785, "Master Demonologist" },
        { 38, 23785, "Master Demonologist" }, { 39, 23785, "Master Demonologist" }, { 40, 425464, "Demonic Pact" }, { 41, 17793, "Improved Shadow Bolt" },
        { 42, 17793, "Improved Shadow Bolt" }, { 43, 17793, "Improved Shadow Bolt" }, { 44, 17793, "Improved Shadow Bolt" }, { 45, 17788, "Bane" },
        { 46, 17788, "Bane" }, { 47, 17788, "Bane" }, { 48, 17788, "Bane" }, { 49, 17788, "Bane" },
        { 50, 17778, "Cataclysm" }, { 51, 17778, "Cataclysm" }, { 52, 17959, "Ruin" }, { 53, 17959, "Ruin" },
        { 54, 17959, "Ruin" }, { 55, 17959, "Ruin" }, { 56, 17959, "Ruin" }, { 57, 17927, "Agonizing Flames" },
        { 58, 17927, "Agonizing Flames" }, { 59, 17927, "Agonizing Flames" }, { 60, 17793, "Improved Shadow Bolt" },
    } },
}

CW.ClassTalents.WARLOCK.DESTRUCTION = {
    { name = "General Build", order = {
        { 10, 17788, "Bane" }, { 11, 17788, "Bane" }, { 12, 17788, "Bane" }, { 13, 17788, "Bane" },
        { 14, 17788, "Bane" }, { 15, 18119, "Aftermath" }, { 16, 18119, "Aftermath" }, { 17, 18119, "Aftermath" },
        { 18, 18119, "Aftermath" }, { 19, 18119, "Aftermath" }, { 20, 17778, "Cataclysm" }, { 21, 17778, "Cataclysm" },
        { 22, 17778, "Cataclysm" }, { 23, 17959, "Ruin" }, { 24, 17959, "Ruin" }, { 25, 17959, "Ruin" },
        { 26, 17959, "Ruin" }, { 27, 17959, "Ruin" }, { 28, 18174, "Suppression" }, { 29, 18174, "Suppression" },
        { 30, 18174, "Suppression" }, { 31, 18174, "Suppression" }, { 32, 18174, "Suppression" }, { 33, 17810, "Improved Corruption" },
        { 34, 17810, "Improved Corruption" }, { 35, 17810, "Improved Corruption" }, { 36, 17810, "Improved Corruption" }, { 37, 17810, "Improved Corruption" },
        { 38, 18827, "Improved Bane of Agony" }, { 39, 18827, "Improved Bane of Agony" }, { 40, 427712, "Pandemic" }, { 41, 427712, "Pandemic" },
        { 42, 427712, "Pandemic" }, { 43, 1293817, "Conflagrate" }, { 44, 17877, "Shadowburn" }, { 45, 17927, "Agonizing Flames" },
        { 46, 17927, "Agonizing Flames" }, { 47, 17927, "Agonizing Flames" }, { 48, 1225228, "Bane of Havoc" }, { 49, 412751, "Fire and Brimstone" },
        { 50, 412751, "Fire and Brimstone" }, { 51, 412751, "Fire and Brimstone" }, { 52, 426316, "Shadow and Flame" }, { 53, 426316, "Shadow and Flame" },
        { 54, 426316, "Shadow and Flame" }, { 55, 426316, "Shadow and Flame" }, { 56, 426316, "Shadow and Flame" }, { 57, 412758, "Incinerate" },
        { 58, 18182, "Improved Life Tap" }, { 59, 18182, "Improved Life Tap" }, { 60, 18288, "Amplify Curse" },
    } },
}
