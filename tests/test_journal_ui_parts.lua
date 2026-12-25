-- UI helpers of the journal view and pages for multi-part instances (part selector, part resolution, list sub-text, Heritage targets, loot scope).
-- Rendering is not exercised: only the pure helpers, against the real Journal modules and Data.lua.
local loc = os.getenv("LOC") or "enUS"
GetLocale = function() return loc end
local root = os.getenv("CW_ROOT") or ".."
local base = root .. "/TemperedWorks/"
local CW = {}
for _, f in ipairs({ "Locales/Locales.lua", "Locales/enUS.lua", "Locales/frFR.lua", "Locales/frFR_Dungeons.lua", "Data/Dungeons.lua", "Data/Legacy.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local D, LG, L = CW.Dungeons, CW.Legacy, CW.L
assert(loadfile(root .. "/TemperedWorks_Journal/Data.lua"))("TemperedWorks_Journal")

-- ---- minimal environment ---------------------------------------------------------------------------------------------
local registry = {}
CW.Modules = {
  Register = function(name, def)
    def.On = function() end; def.enabled = true; def.db = def.db or {}; def.cdb = def.cdb or {}
    for k, v in pairs(def.defaults or {}) do if def.db[k] == nil then def.db[k] = v end end
    for k, v in pairs(def.charDefaults or {}) do if def.cdb[k] == nil then def.cdb[k] = v end end
    def.Refresh = function() end
    registry[name] = def
    return def
  end,
  Get = function(n) return registry[n] end, RegisterCommand = function() end,
}
CW.QuestTracker = { Providers = {}, Log = nil }
CW.HUD = { Create = function() return setmetatable({}, { __index = function() return function() end end }) end }
CW.Theme = { Hex = function(k) return "|c" .. k .. ":" end }
CW.Guides = { Activate = function() end }
local pos = { map = 1444, x = 64, y = 30 }
CW.Sources = { Position = function() return pos.map, pos.x, pos.y end, SetWaypoint = function(p) CW.lastWaypoint = p; return true end }
format = string.format
time = os.time
GetServerTime = function() return 1000 end
C_Timer = { After = function(_, f) f() end }
print = function() end
UnitLevel = function() return 60 end
SlashCmdList = {}

for _, f in ipairs({ "Modules/Journal.lua", "Modules/JournalBosses.lua", "Modules/JournalLegacy.lua", "UI/JournalView.lua", "UI/JournalPages.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local J, V, P = registry.Journal, CW.JournalView, CW.JournalPages
local data = assert(J.Data())
local byId = {}
for _, inst in ipairs(data.instances) do byId[inst.id] = inst end
local dm, strat, brs, sm, bwd = byId[429], byId[329], byId[229], byId[189], byId[230]
local errs = {}
local function check(c, msg) if not c then errs[#errs + 1] = msg end end

-- part selector choices
local ch = V.PartChoices(dm)
check(ch and #ch == 4 and ch[1].key == nil and ch[1].label == L["All parts"], "Dire Maul: All parts + East/West/North")
check(ch and ch[2].key == "EAST" and ch[3].key == "WEST" and ch[4].key == "NORTH", "choices keep the data's part order")
check(V.PartChoices(bwd) == nil and not V.IsMulti(bwd), "Blackrock Depths is single-part: no selector")
check(#V.PartChoices(sm) == 5 and #V.PartChoices(strat) == 3 and #V.PartChoices(brs) == 3, "Scarlet Monastery 4 parts, Stratholme 2, Blackrock Spire 2")

-- part resolution: keep on reopen, reset on another instance, named part wins, unknown part dropped
check(V.ResolvePart(429, "WEST", 429, nil) == "WEST", "same instance reopened keeps its part")
check(V.ResolvePart(429, "WEST", 329, nil) == nil, "another instance resets to all parts")
check(V.ResolvePart(429, "WEST", 429, "EAST") == "EAST", "a named part wins")
check(V.ResolvePart(nil, nil, 229, "UBRS") == "UBRS", "open on Upper Blackrock Spire")
check(V.ResolvePart(nil, nil, 230, "UBRS") == nil, "a part of another instance is dropped")
check(V.ResolvePart(429, "WEST", 429, "NOPE") == nil, "unknown key dropped")

-- bosses and loot follow the part
local all, east = V.Bosses(dm, nil), V.Bosses(dm, "EAST")
check(#all > #east and #east > 0, "East has fewer bosses than the whole instance")
for _, b in ipairs(east) do check(D.PartOfBoss(429, b.id) == "EAST", "boss " .. tostring(b.en) .. " is East") end
local sc = V.Scope(dm, "EAST")
check(sc ~= dm and sc.id == 429 and #sc.bosses == #east and V.Scope(dm, nil) == dm and V.Scope(dm, "EAST") == sc, "scope: part view cached, whole instance untouched")
local rows = J.LootList(sc)
for _, r in ipairs(rows) do check(D.PartOfBoss(429, r.boss.id) == "EAST", "loot row of an East boss") end
check(#J.LootList(dm) >= #rows, "whole-instance loot holds the part's loot")
check(#V.Bosses(bwd, "EAST") == #bwd.bosses, "single-part instance ignores a part")

-- list sub-text: short labels, cleared marks, "N parts" fallback
check(V.PartsText(bwd) == "" and V.PartsInfo(bwd) == nil, "no sub-text for a single-part instance")
local info = V.PartsInfo(strat, function(_, k) return k == "LIVE" end)
check(#info == 2 and info[1].cleared and not info[2].cleared, "cleared mark per part")
local t = V.PartsText(strat, function() return false end)
check(t:find("muted:", 1, true) and not t:find("done:", 1, true), "uncleared parts are muted")
check(V.PartsText(sm):find("%d") and V.PartsText(sm):find(string.format(L["%d parts"], 4), 1, true), "long label list falls back to '4 parts'")
check(V.PartsText(sm, function() return true end):find("done:", 1, true), "all cleared: green")

-- Heritage challenge target
local id, part = P.EntryTarget({ ids = { 229 }, wing = "Upper" }); check(id == 229 and part == "UBRS", "Upper wing -> UBRS")
id, part = P.EntryTarget({ ids = { 429 }, wing = "West" }); check(id == 429 and part == "WEST", "West wing -> WEST")
id, part = P.EntryTarget({ ids = { 189 }, wing = "Library" }); check(part == "LIBRARY", "Library wing")
id, part = P.EntryTarget({ ids = { 230 } }); check(id == 230 and part == nil, "no wing: whole instance")
for _, tier in ipairs(LG.TIERS) do
  for _, e in ipairs(tier.dungeons) do
    if e.wing then
      local _, pk = P.EntryTarget(e)
      check(pk and D.PartByKey(e.ids[1], pk), "every Heritage wing entry maps to a real part: " .. e.ids[1] .. " " .. e.wing)
    end
  end
end
-- French strings exist
if loc == "frFR" then check(L["All parts"] ~= "All parts" and L["%d parts"] ~= "%d parts", "frFR for the new strings") end

if #errs > 0 then
  for _, m in ipairs(errs) do io.stderr:write("FAIL: " .. m .. "\n") end
  error(#errs .. " journal UI parts check(s) failed")
end
io.stdout:write("journal ui parts ok\n")
