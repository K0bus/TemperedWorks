-- Journal / dungeon guide with multi-part instances (Dire Maul wings, Stratholme sides, Scarlet Monastery wings, Blackrock Spire, Maraudon):
-- entrances, spawn areas -> instance / part (no coordinate comparison), quests per part, cleared marks per part, boss list per part,
-- per-part levels, item sources, Heritage criteria by wing, dungeon guide of one part. Standalone: the Journal modules are loaded
-- against a small module registry and a fake Questie (the real client is not available: nothing here proves the game behaves the same).
local loc = os.getenv("LOC") or "enUS"
GetLocale = function() return loc end
local root = os.getenv("CW_ROOT") or ".."
local base = root .. "/TemperedWorks/"
local CW = {}
for _, f in ipairs({ "Locales/Locales.lua", "Locales/enUS.lua", "Locales/frFR.lua", "Locales/frFR_Dungeons.lua", "Data/Dungeons.lua", "Data/Legacy.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local D, LG = CW.Dungeons, CW.Legacy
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
CW.Theme = {}
CW.Guides = { Activate = function() end }
local pos = { map = 1444, x = 64, y = 30 }
CW.Sources = { Position = function() return pos.map, pos.x, pos.y end, SetWaypoint = function(p) CW.lastWaypoint = p; return true end }
format = string.format
time = os.time
GetServerTime = function() return 1000 end
C_Timer = { After = function(_, f) f() end }
print = function() end
UnitLevel = function() return 60 end
SlashCmdList = {}; SLASH_TJ1 = nil

-- ---- fake Questie: Dire Maul wings are sub-areas of the Dire Maul area with their own entrances, Stratholme has a Gauntlet area ---
local AREA = { DM = 2557, EAST = 10022, WEST = 10023, NORTH = 10024, STRAT = 2017, GAUNTLET = 10001, SM = 796, SMCATH = 10040 }
local PARENT = { [10022] = 2557, [10023] = 2557, [10024] = 2557, [10001] = 2017, [10040] = 796 }
local UIMAP = { [357] = 1444, [10022] = 2001, [10023] = 2002, [10024] = 2003, [10001] = 2010, [10040] = 2020, [2557] = 2000, [2017] = 2011, [139] = 1423, [85] = 1420 }
local ENTR = {
  [2557] = { { 357, 62.4, 24.8 }, { 357, 64.8, 30.2 }, { 357, 60.2, 30.4 } },       -- the three doors in the instance's own area
  [10022] = { { 357, 64.7, 30.0 } }, [10023] = { { 357, 60.3, 30.5 } }, [10024] = { { 357, 62.5, 24.9 } },
  [2017] = { { 139, 26.9, 11.8 }, { 139, 43.5, 17.8 } },
  [10001] = { { 139, 30.0, 15.0 } },                                                -- Gauntlet: yet another entrance
  [10040] = { { 85, 82.3, 33.4 } }, [796] = { { 85, 82.3, 33.4 } },
}
local NPC = {
  [900] = { spawns = { [AREA.EAST] = { { 40, 40 } } }, name = "Giver East" },
  [901] = { spawns = { [AREA.WEST] = { { 41, 41 } } }, name = "Giver West" },
  [902] = { spawns = { [AREA.GAUNTLET] = { { 42, 42 } } }, name = "Gauntlet Giver" },
  [903] = { spawns = { [357] = { { 30, 30 } } }, name = "Outside Giver" },
  [904] = { spawns = { [AREA.DM] = { { 43, 43 } } }, name = "Shared Giver" },
  [11490] = { spawns = { [AREA.EAST] = { { 50, 50 } } }, name = "Zevrim" },
  [11489] = { spawns = { [AREA.WEST] = { { 51, 51 } } }, name = "Tendris" },
  [11501] = { spawns = { [AREA.NORTH] = { { 52, 52 } } }, name = "King Gordok" },
  [3977] = { spawns = { [AREA.SMCATH] = { { 53, 53 } } }, name = "Whitemane" },
}
local QUEST = {
  [1] = { startedBy = { { 900 } }, finishedBy = { { 903 } } },                   -- starts in the East wing
  [2] = { startedBy = { { 901 } }, finishedBy = { { 901 } } },                   -- starts in the West wing
  [3] = { startedBy = { { 902 } }, finishedBy = { { 902 } } },                   -- Stratholme Gauntlet
  [4] = { startedBy = { { 903 } }, finishedBy = { { 903 } }, objectives = { { { 11501, "Kill Gordok" } } } }, -- outside giver, North boss
  [5] = { startedBy = { { 904 } }, finishedBy = { { 904 } } },                   -- no part known (instance area)
}
local journey = { zoneMap = { [2557] = { [1] = true, [2] = true, [4] = true, [5] = true }, [2017] = { [3] = true } } }
QuestieLoader = { ImportModule = function(_, n)
  if n == "QuestieDB" then return {
    QuestPointers = {},
    QueryQuestSingle = function(id, k)
      if k == "requiredLevel" or k == "questLevel" then return 50 end
      if k == "name" then return "Quest" .. id end
      return QUEST[id] and QUEST[id][k] end,
    QueryNPCSingle = function(id, k) return NPC[id] and NPC[id][k] end,
    QueryObjectSingle = function() return nil end, QueryItemSingle = function() return nil end,
    IsDoable = function() return true end } end
  if n == "ZoneDB" then return {
    instanceIdToAreaId = { [429] = AREA.DM, [329] = AREA.STRAT, [189] = AREA.SM },
    GetParentZoneId = function(_, z) return PARENT[z] end,
    GetDungeonLocation = function(_, a) return ENTR[a] end,
    GetUiMapIdByAreaId = function(_, a) return UIMAP[a] end } end
  if n == "ActiveQuests" then return { GetAll = function() return {} end } end
  if n == "QuestieJourney" then return journey end end }
Questie = { db = { char = { complete = {} } } }

for _, f in ipairs({ "Modules/Journal.lua", "Modules/JournalBosses.lua", "Modules/JournalLegacy.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local J = registry.Journal
assert(loadfile(base .. "Modules/DungeonGuide.lua"))("TemperedWorks", CW)
local G = registry.DungeonGuide
G.Refresh = function() end -- the widget is not under test
local data = assert(J.Data())
local byId = {}
for _, inst in ipairs(data.instances) do byId[inst.id] = inst end
local dm, strat, sm, brs = byId[429], byId[329], byId[189], byId[229]
local errs = {}
local function check(c, msg) if not c then errs[#errs + 1] = msg end end

-- ---- entrances ----------------------------------------------------------------------------------------------------------------
check(#J.Entrances(429) == 3, "Dire Maul has three entrances in Questie")
local e = J.Entrance(429, "DM", "WEST"); check(e and e.x == 60.2 and e.part == "WEST", "West entrance chosen by the part's own coordinates")
e = J.Entrance(429, "DM", "EAST"); check(e and e.x == 64.8, "East entrance")
e = J.Entrance(429, "DM", "NORTH"); check(e and e.x == 62.4, "North entrance")
e = J.Entrance(429, "DM"); check(e and e.x == 64.8, "no part: the nearest to the player (64, 30)")
pos.x, pos.y = 60, 31; e = J.Entrance(429, "DM"); check(e and e.x == 60.2, "no part: nearest moves with the player"); pos.x, pos.y = 64, 30
e = J.Entrance(329, "S", "UNDEAD"); check(e and e.x == 43.5, "Stratholme undead gate")
e = J.Entrance(329, "S", "LIVE"); check(e and e.x == 26.9, "Stratholme main gate")
check(J.Entrance(4242) == nil and #J.Entrances(4242) == 0, "unknown instance")
check(J.GoToDungeon(dm, "WEST") and CW.lastWaypoint.x == 60.2, "waypoint to the West entrance")

-- ---- areas, places, quest parts ---------------------------------------------------------------------------------------------------
check(J.AreaInstance(AREA.EAST) == 429 and J.AreaInstance(AREA.GAUNTLET) == 329 and J.AreaInstance(357) == nil, "areas -> instance through the parent zone")
check(J.AreaPart(429, AREA.EAST) == "EAST" and J.AreaPart(429, AREA.WEST) == "WEST" and J.AreaPart(429, AREA.NORTH) == "NORTH", "sub-areas -> parts learnt from the bosses")
check(J.AreaPart(429, AREA.DM) == nil and J.AreaPart(329, AREA.GAUNTLET) == nil, "the instance area and the Gauntlet tell no part")
check(J.AreaPart(189, AREA.SMCATH) == "CATHEDRAL", "Scarlet Monastery Cathedral sub-area")
check(J.PartOfUiMap(429, 2002) == "WEST" and J.PartOfUiMap(429, 12345) == nil, "uiMap -> part")
local q1 = { id = 1, starterId = 900, starterKind = "npc" }
local pl = J.QuestPlace(q1)
check(pl and pl.inside and pl.instId == 429 and pl.part == "EAST", "East quest: place is inside Dire Maul, part East (entrance differs from the instance's)")
pl = J.QuestPlace({ id = 3, starterId = 902, starterKind = "npc" })
check(pl and pl.inside and pl.instId == 329 and pl.part == nil, "Gauntlet quest: inside Stratholme (its own entrance), no part")
pl = J.QuestPlace({ id = 4, starterId = 903, starterKind = "npc" })
check(pl and not pl.inside and pl.instId == nil, "an outside giver is not inside")
check(J.QuestPart({ id = 1, starterId = 900, starterKind = "npc" }, 429) == "EAST", "QuestPart: East giver")
check(J.QuestPart({ id = 2, starterId = 901, starterKind = "npc" }, 429) == "WEST", "QuestPart: West giver")
check(J.QuestPart({ id = 4 }, 429) == "NORTH", "QuestPart: objective creature of the North wing, outside giver")
check(J.QuestPart({ id = 5, starterId = 904, starterKind = "npc" }, 429) == nil, "QuestPart: shared quest")
check(J.QuestPart({ id = 3 }, 329) == nil, "QuestPart: Gauntlet quest is shared in Stratholme")
check(J.QuestPart({ id = 1 }, 329) == nil, "QuestPart: other instance asked")

local function ids(list) local o = {}; for _, q in ipairs(list or {}) do o[#o + 1] = q.id end table.sort(o); return table.concat(o, ",") end
check(ids(J.Quests(429, 60)) == "1,2,4,5", "no part: every quest as before")
check(ids(J.Quests(429, 60, "EAST")) == "1,5", "East: its quests and the shared one")
check(ids(J.Quests(429, 60, "WEST")) == "2,5", "West")
check(ids(J.Quests(429, 60, "NORTH")) == "4,5", "North (by the objective)")
local done, total = J.Progress(429, 60, "EAST"); check(total == 2 and done == 0, "progress per part")
local o1, t1 = J.OpenCount(429, 60); local o2, t2 = J.OpenCount(429, 60, "WEST")
check(t1 == 4 and t2 == 2, "open count cached per part")
check(next(J.QuestSet(429, "EAST")) ~= nil and J.QuestSet(429, "EAST")[2] == nil, "QuestSet per part")

-- ---- bosses per part, levels, sources ----------------------------------------------------------------------------------------------------
check(#J.PartBosses(dm, "EAST") == 5 and #J.PartBosses(dm, "WEST") == 7 and #J.PartBosses(dm) == #dm.bosses, "PartBosses")
local sum = 0; for _, p in ipairs(D.Parts(429)) do sum = sum + #J.PartBosses(dm, p.key) end
check(sum == #dm.bosses, "the parts' bosses add up to the instance's")
local rows, nDone = J.BossRows(dm, "EAST"); check(#rows == 5 and nDone == 0, "BossRows of a part")
check(#J.BossRows(dm) == #dm.bosses, "BossRows without part: all")
GetLFGDungeonInfo = function(id) if id == 31 then return nil, nil, nil, 28, nil, 30 end end
local lo = J.LevelRange(brs, "LBRS"); check(lo == 30, "per-part LFG level (lfg 31): got " .. tostring(lo))
local lo2 = J.LevelRange(brs, "UBRS"); check(lo2 ~= 30, "a part without an answer falls back to the instance")
check(select(1, J.LevelRange(brs)) == select(1, J.LevelRange(brs, nil)), "no part: instance behaviour")
J.itemIndex = nil
local fakeItem
for _, b in ipairs(dm.bosses) do if b.loot and b.loot[1] then fakeItem = { b.loot[1][1], b } break end end
if fakeItem then
  local src = J.SourcesOf(fakeItem[1]); local found
  for _, s in ipairs(src or {}) do if s.boss == fakeItem[2] then found = s end end
  check(found and found.part == D.PartOfBoss(429, fakeItem[2].id) and found.partLabel, "SourcesOf adds the part")
end

-- ---- current part (map first, else the last boss killed) --------------------------------------------------------------------------------------
IsInInstance = function() return true end
local instInfo = { "Dire Maul", "party", 1, "", 5, 0, false, 429 }
GetInstanceInfo = function() return unpack(instInfo) end
local uiMap
C_Map = { GetBestMapForUnit = function() return uiMap end }
J.cdb.kills = {}
uiMap = 2002; local cp, ci = J.CurrentPart(); check(cp == "WEST" and ci == dm, "CurrentPart from the map: West")
uiMap = 9999; cp = J.CurrentPart(); check(cp == nil, "unknown map and no kill: unknown part")
J.MarkKill(J.cdb, 429, 2792, 1, true, "EAST"); cp = J.CurrentPart(); check(cp == "EAST", "else the part of the last boss killed")
uiMap = 2003; cp = J.CurrentPart(); check(cp == "NORTH", "the map wins over the kills")
instInfo[8] = 389; GetInstanceInfo = function() return unpack(instInfo) end
check(J.CurrentPart() == nil, "a single-part instance has no part")
instInfo[8] = 429; J.cdb.kills = {}; uiMap = 2001
check(CW.QuestTracker.HereIds ~= nil and (function() local s = CW.QuestTracker.HereIds(); return s and s[1] and not s[2] end)(), "HereIds follow the part")

-- ---- cleared marks per part -------------------------------------------------------------------------------------------------------------------------
J.db.cleared = {}; J.cdb.kills = {}
local function kill(inst, encId) J.MarkKill(J.cdb, inst.id, encId, 1, true); for _, b in ipairs(inst.bosses) do if b.id == encId then return b end end end
check(not J.CheckCleared(sm, kill(sm, 450)) and not J.IsPartCleared(189, "CATHEDRAL"), "Whitemane alone does not clear the Cathedral (Fairbanks too)")
check(J.CheckCleared(sm, kill(sm, 449)) and J.IsPartCleared(189, "CATHEDRAL"), "Fairbanks + Whitemane clear the Cathedral")
check(not J.db.cleared[189] and not J.IsCleared(sm) and not J.IsPartCleared(189, "ARMORY"), "the monastery is not cleared by one wing")
J.CheckCleared(sm, kill(sm, 448)); J.CheckCleared(sm, kill(sm, 444)); J.CheckCleared(sm, kill(sm, 2779))
check(not J.IsCleared(sm), "Graveyard missing the library: not cleared")
J.CheckCleared(sm, kill(sm, 446)); check(J.CheckCleared(sm, kill(sm, 447)), "the last required part clears the instance")
check(J.IsCleared(sm) and J.db.cleared[189], "instance cleared once every wing is")
local tsuzee = kill(dm, 2794); check(not J.CheckCleared(dm, tsuzee) and not J.IsPartCleared(429, "WEST"), "Tsu'zee (rare) never clears Dire Maul West")
kill(dm, 349); check(not J.CheckCleared(dm, byId[429].bosses[1]), "a boss not in a part's final list: nothing")
local tort = kill(dm, 361); check(J.CheckCleared(dm, tort) and J.IsPartCleared(429, "WEST") and not J.IsCleared(dm), "West cleared with Immol'thar and Tortheldrin; DM not yet")
local val = kill(brs, 3070); check(not J.CheckCleared(brs, val) and not J.IsPartCleared(229, "UBRS"), "Lord Valthalak never clears UBRS")
check(J.CheckCleared(brs, kill(brs, 3069)) and J.IsPartCleared(229, "UBRS") and not J.IsCleared(brs), "Drakkisath clears Upper only")
check(not J.CheckCleared(brs, brs.bosses[#brs.bosses]) or true, "no error on repeated calls")
check(not J.CheckCleared(dm, tort), "same part twice: nothing new")
local rfc = byId[389]; J.db.cleared = {}
check(J.CheckCleared(rfc, rfc.bosses[#rfc.bosses]) and J.db.cleared[389], "single-part dungeon: last boss as before")

-- ---- Heritage challenges: wing entries use the per-part flag ---------------------------------------------------------------------------------
J.db.cleared = {}; J.LegacyRefresh()
J.db.cleared["189:CATHEDRAL"] = 1; J.db.cleared["429:EAST"] = 1; J.db.cleared["329:UNDEAD"] = 1
local ch = J.Challenges()
local state = {}
for _, row in ipairs(ch) do for _, en in ipairs(row.entries) do state[en.name] = en.done end end
local function nameOf(id, wing) return J.Name(byId[id]) .. ": " .. LG.WINGS[wing] end
check(state[nameOf(189, "Cathedral")] == true and state[nameOf(189, "Graveyard")] == false, "wing entries: Cathedral done, Graveyard not")
check(state[nameOf(429, "East")] == true and state[nameOf(429, "West")] == false, "Dire Maul East done, West not")
check(state[nameOf(329, "Dead")] == true and state[nameOf(329, "Live")] == false, "Stratholme Dead done, Live not")
-- achievements read from the game: the wing is told by the part labels, as whole words
GetCategoryList = function() return { 1 } end
GetCategoryNumAchievements = function() return #LG.TIERS end
GetAchievementInfo = function(_, i) return i, LG.TIERS[i].names[1], 0, false end
local crit = { { "Dire Maul Northeast", true }, { D.Label(429, "WEST"), true }, { J.Name(byId[329]) .. " - Undead", false }, { J.Name(byId[189]) .. ": " .. LG.WINGS.Library, true } }
GetAchievementNumCriteria = function() return #crit end
GetAchievementCriteriaInfo = function(_, c) return crit[c][1], 0, crit[c][2] end
J.LegacyRefresh(); ch = J.Challenges(); state = {}
for _, row in ipairs(ch) do for _, en in ipairs(row.entries) do state[en.name] = { en.done, row.api } end end
check(state[nameOf(429, "West")] and state[nameOf(429, "West")][1] == true, "criterion 'Dire Maul West' matches the West entry")
check(state[nameOf(429, "East")] and state[nameOf(429, "East")][1] == true, "East stays on our own record: 'Northeast' does not match 'east' (whole words)")
check(state[nameOf(329, "Dead")] and state[nameOf(329, "Dead")][1] == false, "criterion 'Stratholme - Undead' (not done) is read for the Dead entry")
check(state[nameOf(189, "Library")] and state[nameOf(189, "Library")][1] == true, "Library criterion")
GetCategoryList, GetCategoryNumAchievements, GetAchievementInfo, GetAchievementNumCriteria, GetAchievementCriteriaInfo = nil
J.LegacyRefresh()

-- ---- dungeon guide of one part ----------------------------------------------------------------------------------------------------------------------
G.db = { waypoint = false }
check(CW.DungeonGuide ~= nil and G.Start ~= nil, "dungeon guide loaded")
local ok, why = G:Start(dm, "EAST")
check(ok == true, "guide of Dire Maul East starts: " .. tostring(why))
local names = {}; for _, st in ipairs(G.cdb.steps or {}) do if st.q then names[st.q] = true end end
check(names[1] and not names[2] and not names[4], "East guide: its quests only (West and North ones are left out)")
check(G.cdb.part == "EAST" and G.cdb.inst == 429, "guide remembers its part")
local dstep; for _, st in ipairs(G.cdb.steps or {}) do if st.t == "DUNGEON" then dstep = st end end
check(dstep and dstep.place and dstep.place.key == "dungeon429:EAST" and dstep.place.x == 64.8, "the dungeon step is the East entrance with a per-part key")
check(G:Start(dm) == true and G.cdb.part == nil, "no part: whole instance as before")
local names2 = {}; for _, st in ipairs(G.cdb.steps or {}) do if st.q then names2[st.q] = true end end
check(names2[1] and names2[2] and names2[4], "whole-instance guide keeps every quest")
for _, st in ipairs(G.cdb.steps or {}) do if st.t == "DUNGEON" then dstep = st end end
check(dstep and dstep.place and dstep.place.key == "dungeon429", "whole-instance place key unchanged")
-- InDungeon: part guide requires the matching part when known
G:Start(dm, "WEST")
uiMap = 2002; check(G:InDungeon(), "inside: West guide, player in West")
uiMap = 2001; check(not G:InDungeon(), "West guide, player in East: not inside")
uiMap = 9999; check(G:InDungeon(), "part unknown: the instance is enough")

if #errs > 0 then
  for _, m in ipairs(errs) do io.stderr:write("FAIL: " .. m .. "\n") end
  error(#errs .. " journal parts check(s) failed")
end
io.stdout:write("journal parts ok\n")
