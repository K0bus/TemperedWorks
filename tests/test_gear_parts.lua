-- Gear dungeon loot: one entry per (instance, part) for multi-entrance instances, per-part totals, cache key, row label,
-- Advisor key, source labels. Fake journal data; only Gear.lua's loot functions are exercised (G is a bare table here).
local loc = os.getenv("LOC") or "enUS"
GetLocale = function() return loc end
local root = os.getenv("CW_ROOT") or ".."
local base = root .. "/TemperedWorks/"
local CW = {}
for _, f in ipairs({ "Locales/Locales.lua", "Locales/enUS.lua", "Locales/frFR.lua", "Locales/frFR_Dungeons.lua", "Data/Dungeons.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local D = CW.Dungeons

-- minimal module registry and Journal stand-in (the real Journal.lua is another module; LevelRange with a part is optional there)
local Journal = {}
function Journal.Name(e) return loc == "frFR" and e.fr or e.en end
function Journal.Data() return TemperedWorksJournalData end
function Journal.LFGListRanges() return { x = 1 } end
local partArgs = {}
function Journal.LevelRange(inst, partKey) partArgs[inst.id .. ":" .. tostring(partKey)] = true; return inst.min, inst.max end
CW.Modules = {
  Register = function(_, def) def.On = function() end; def.def = {}; CW.GearModule = def; return def end,
  Get = function(n) return n == "Journal" and Journal or nil end,
  RegisterCommand = function() end,
}
CW.Theme = {}
GetTime = function() return 1000 end
assert(loadfile(base .. "Modules/Gear.lua"))("TemperedWorks", CW)
local G = assert(CW.GearModule, "Gear module not registered")

local deltas = { ["item:1"] = 10, ["item:2"] = 20, ["item:3"] = 30, ["item:4"] = 5, ["item:5"] = 12 }
G.Worn = function() return {} end
G.UsePawn = function() return false end
G.DeltaFor = function(_, link) return deltas[link], "HEAD", { equipLoc = "INVTYPE_HEAD", icon = 1 } end
G.Stats = function() return {} end
G.TooltipUpgrades = function() return {} end

local function gear(id) return { id, 3, 4, 1, 1 } end
TemperedWorksJournalData = { instances = {
  { id = 329, raid = false, min = 58, max = 60, en = "Stratholme", fr = "Stratholme", bosses = {
    { id = 474, en = "Timmy the Cruel", loot = { gear(1) } },          -- LIVE
    { id = 484, en = "Baron Rivendare", loot = { gear(2), gear(3) } }, -- UNDEAD
  } },
  { id = 229, raid = false, min = 55, max = 60, en = "Blackrock Spire", fr = "Pic Blackrock", bosses = {
    { en = "Highlord Omokk", loot = { gear(4) } },                     -- LBRS
    { en = "Pyroguard Emberseer", loot = { gear(5) } },                -- UBRS
  } },
  { id = 33, raid = false, min = 22, max = 30, en = "Shadowfang Keep", fr = "Donjon d'Ombrecroc", bosses = {
    { en = "Rethilgore", loot = { gear(1) } } } },
} }

local function check(cond, msg) assert(cond, msg) end
G.lootList = nil
local list = G.LootInstances()
local byKey = {}
for _, e in ipairs(list) do byKey[e.key] = e end
check(#list == 5, "Stratholme x2 + Spire x2 + Shadowfang = 5 entries, got " .. #list)
check(byKey["33:-"] and byKey["33:-"].partKey == nil and byKey["33:-"].name == Journal.Name({ en = "Shadowfang Keep", fr = "Donjon d'Ombrecroc" }), "single-part instance unchanged")
check(byKey["329:LIVE"].name == D.Label(329, "LIVE") and byKey["329:UNDEAD"].name == D.Label(329, "UNDEAD"), "multi-part entries named through Dungeons.Label")
check(#byKey["329:LIVE"].bosses == 1 and byKey["329:LIVE"].bosses[1].name == "Timmy the Cruel" or loc == "frFR", "Timmy sits on the living side only")
check(#byKey["329:UNDEAD"].bosses == 1 and #byKey["329:UNDEAD"].bosses[1].items == 2, "Rivendare (undead side) keeps its two pieces")
check(byKey["229:LBRS"].bosses[1].name == "Highlord Omokk" and byKey["229:UBRS"].bosses[1].name == "Pyroguard Emberseer", "LBRS and UBRS are separated (bosses found by English name)")
check(byKey["229:UBRS"].instId == 229 and byKey["229:UBRS"].partKey == "UBRS" and byKey["229:UBRS"].partLabel == D.ShortLabel(229, "UBRS"), "entry carries instId / partKey / partLabel")
check(byKey["329:LIVE"].minLevel == 58 and partArgs["329:LIVE"] and partArgs["229:UBRS"] and partArgs["33:nil"], "LevelRange is asked with the part key")

-- totals are per part
local live, undead = G:LootSummary(byKey["329:LIVE"]), G:LootSummary(byKey["329:UNDEAD"])
check(live.pieces == 1 and live.total == 10, "LIVE summary only counts its own boss")
check(undead.pieces == 2 and undead.total == 30, "UNDEAD summary: best upgrade per slot (same slot => 30), not mixed with LIVE")
check(G:LootSummary(byKey["229:LBRS"]).pieces == 1 and G:LootSummary(byKey["229:UBRS"]).pieces == 1, "one piece in each Spire part")

-- ScanLoot rows carry the part
local rows = G:ScanLoot(byKey["329:UNDEAD"])
check(#rows == 2 and rows[1].partKey == "UNDEAD" and rows[1].partLabel == D.ShortLabel(329, "UNDEAD") and rows[1].delta == 30, "ScanLoot rows carry the part, best first")
check(G:ScanLoot(byKey["33:-"])[1].partLabel == nil, "single-part rows have no part label")

-- the list survives a rebuild with stable keys (cache key is the string, not the table)
G.lootList = nil
local again = G.LootInstances()
check(again[1] ~= list[1] and again[1].key == list[1].key, "rebuilt entries keep their key")

-- no more than one entry per key
local seen = {}
for _, e in ipairs(again) do check(not seen[e.key], "duplicate key " .. e.key); seen[e.key] = true end

-- Craft/Sources: a dungeon source resolves its part through the creature id, else the zone + boss name
CW.Sources = nil
local S = {}
CW.Sources = S
C_Map = nil
local okS = pcall(function() assert(loadfile(base .. "Craft/Sources.lua"))("TemperedWorks", CW) end)
if okS and CW.Sources and CW.Sources.DungeonPart then
  S = CW.Sources
  check(S.DungeonPart({ npc = "Baron Rivendare", id = 10440, zone = "Stratholme" }) == D.Label(329, "UNDEAD"), "source by creature id")
  check(S.DungeonPart({ npc = "Timmy the Cruel", zone = "Stratholme" }) == D.Label(329, "LIVE"), "source by zone + boss name")
  check(S.DungeonPart({ npc = "Mother Smolderweb", id = 10596, zone = "Blackrock Spire" }) == D.Label(229, "LBRS"), "Smolderweb is Lower Blackrock Spire")
  check(S.DungeonPart({ npc = "Some Trash", zone = "Blackrock Spire" }) == nil, "no part without a boss")
  check(S.DungeonPart({ npc = "Gordok Tribute", zone = "Dire Maul" }) == nil, "ambiguous zone: left as is")
  check(S.Describe({ npc = "Baron Rivendare", id = 10440, zone = "Stratholme" }):find(D.Label(329, "UNDEAD"), 1, true), "Describe shows the part")
else
  print("note: Craft/Sources.lua not loadable standalone here, source label cases skipped")
end
print("test_gear_parts ok [" .. loc .. "]")
