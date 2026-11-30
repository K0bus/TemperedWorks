local loc = os.getenv("LOC")
GetLocale = function() return loc end
local CW = {}
local base = (os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/"
for _, f in ipairs({ "Locales/Locales.lua", "Locales/enUS.lua", "Locales/frFR.lua" }) do assert(loadfile(base .. f))("TemperedWorks", CW) end
local L = CW.L
if loc == "frFR" then
  assert(L["Route"] == "Route" and L["Favorites"] == "Favoris" and L["Settings"] == "Réglages")
  assert(CW.Upper("Métiers principaux") == "MÉTIERS PRINCIPAUX", CW.Upper("Métiers principaux"))
  assert(string.format(L["Skill %d / %d"], 5, 300) == "Compétence 5 / 300")
else
  assert(L["Favorites"] == "Favorites" and L["anything unknown"] == "anything unknown")   -- fallback = the English key
  assert(CW.Upper("Primary professions") == "PRIMARY PROFESSIONS")
end
print("loc ok " .. loc)
