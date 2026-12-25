-- French names of the parts of the multi-entrance instances (Data/Dungeons.lua). English stays the fallback.
-- "Lower/Upper Blackrock Spire", "Dire Maul East/West/North", "Graveyard", "Library", "Armory", "Cathedral", "Lower", "Upper", "East", "West", "North"
-- already live in frFR.lua and are reused as they are.
local ADDON_NAME, CW = ...
if (GetLocale and GetLocale()) ~= "frFR" then return end
local L = CW.L

L["Stratholme (Living side)"] = "Stratholme (côté vivant)"
L["Stratholme (Undead side)"] = "Stratholme (côté mort-vivant)"
L["Living side"] = "Côté vivant"
L["Undead side"] = "Côté mort-vivant"
L["Scarlet Monastery: Graveyard"] = "Monastère écarlate : Cimetière"
L["Scarlet Monastery: Library"] = "Monastère écarlate : Bibliothèque"
L["Scarlet Monastery: Armory"] = "Monastère écarlate : Armurerie"
L["Scarlet Monastery: Cathedral"] = "Monastère écarlate : Cathédrale"
L["Maraudon (Orange)"] = "Maraudon (orange)"
L["Maraudon (Purple)"] = "Maraudon (violet)"
L["Maraudon (Inner)"] = "Maraudon (intérieur)"
L["Orange"] = "Orange"
L["Purple"] = "Violet"
L["Inner"] = "Intérieur"
-- same texts as the guide locale files (Guides_*.lua) so frFR.lua-only checks find them
L["Dire Maul West"] = "Hache-Tripes ouest"
L["Dire Maul North"] = "Hache-tripes nord"
L["Part: %s"] = "Partie : %s"

-- Journal: part selector and instance list
L["All parts"] = "Toutes les parties"
L["%d parts"] = "%d parties"

-- Changelog 1.188.0
L["Multi-entrance dungeons: parts"] = "Donjons à plusieurs entrées : parties"
L["Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery and Maraudon are split in parts (gates and wings) in the Journal, the dungeon guide, the gear loot and the Advisor, with a part selector in the Journal."] = "Stratholme, le Pic Rochenoire, Hache-tripes, le Monastère écarlate et Maraudon sont séparés en parties (portes et ailes) dans le Journal, le guide de donjon, le butin d'équipement et le Conseiller, avec un sélecteur de partie dans le Journal."
