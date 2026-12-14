-- Fishing data and pure rules: thresholds, catch chance, zone lists, hours/seasons, contest, lures, learning, session.
format = string.format
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }), db = {} }
local root = (os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/"
assert(loadfile(root .. "Data/Fishing.lua"))("x", CW)
local FD = CW.FishingData

-- thresholds: the Classic pairs (minimum / no get-away)
assert(FD.Min(25) == 1 and FD.Min(150) == 55 and FD.Min(425) == 330, "min = full - 95, at least 1")
assert(FD.Bracket(25) == 25 and FD.Bracket(75) == 75 and FD.Bracket(150) == 150 and FD.Bracket(225) == 225)
assert(FD.Bracket(300) == 300 and FD.Bracket(375) == 300 and FD.Bracket(425) == 300 and FD.Bracket(nil) == 25)

-- catch chance
assert(FD.CatchChance(150, 150) == 1 and FD.CatchChance(300, 150) == 1, "at or above the threshold: always")
assert(FD.CatchChance(54, 150) == 0, "under the minimum: junk only")
assert(math.abs(FD.CatchChance(55 + 95 / 2, 150) - 0.5) < 1e-9, "linear between the two")
assert(FD.CatchChance(nil, 150) == nil and FD.CatchChance(100, nil) == nil)
assert(FD.CatchChance(1, 25) == 0 and FD.CatchChance(13, 25) == 0.5, "Dun Morogh: 1 to 25")

-- zones: extras first, waters, no duplicates, every id known
local seenIds = {}
for map, zd in pairs(FD.ZONES) do
  local e = FD.Zone(map)
  assert(e and e.full == zd.full and #e.fish > 0, "zone " .. map)
  local dup = {}
  for _, id in ipairs(e.fish) do
    assert(not dup[id], "duplicate " .. id .. " in zone " .. map); dup[id] = true
    assert(FD.ITEMS[id], "item " .. id .. " has a kind")
    seenIds[id] = true
  end
end
assert(FD.Zone(1432).fish[1] == 6317, "Loch Frenzy first in Loch Modan")
assert(FD.Zone(1413).fish[1] == 6522, "Deviate Fish first in the Barrens")
local durotar = {}
for _, id in ipairs(FD.Zone(1411).fish) do durotar[id] = true end
assert(durotar[6303] and not durotar[6299], "Durotar is sea water only: mackerel, no sickly fish")
assert(FD.Zone(999999) == nil and FD.Zone(nil) == nil)
assert(FD.Zone(1429) == FD.Zone(1429), "cached")
for id in pairs(FD.TIMED) do assert(FD.ITEMS[id], "timed fish " .. id .. " listed") end
for id in pairs(FD.LURES) do assert(not FD.ITEMS[id], "a lure is not a catch") end

-- hours (four 6-hour blocks) and seasons
assert(FD.Window(13759, 3) == "peak" and FD.Window(13759, 8) == "low" and FD.Window(13759, 13) == "none" and FD.Window(13759, 20) == "low")
assert(FD.Window(13760, 3) == "none" and FD.Window(13760, 14) == "peak")
assert(FD.Window(13756, nil, 7) == "peak" and FD.Window(13756, nil, 12) == "none")
assert(FD.Window(13755, nil, 1) == "peak" and FD.Window(13755, nil, 6) == "none")
assert(FD.Window(6291, 3, 1) == nil, "no rule: always")
assert(FD.MinutesUntil(13759, 13, 30) == 18 * 60 - (13 * 60 + 30), "Nightfin back at 18:00")
assert(FD.MinutesUntil(13759, 2, 0) == 0, "available now")
assert(FD.MinutesUntil(13760, 1, 0) == 6 * 60 - 60, "Sunscale back at 6:00")
assert(FD.MinutesUntil(6291, 1, 0) == nil)

-- Stranglethorn contest: Sunday 14-16
local s, m = FD.Contest(1, 14, 30); assert(s == "on" and m == 90)
s, m = FD.Contest(1, 10, 0); assert(s == "soon" and m == 240)
s, m = FD.Contest(7, 22, 0); assert(s == "soon" and m == 2 * 60 + 14 * 60)
assert(FD.Contest(1, 16, 0) == nil and FD.Contest(3, 12, 0) == nil)

-- lures and poles
assert(FD.BestLure({ [6529] = 2, [6532] = 1 }, 150) == 6532, "best bonus first")
assert(FD.BestLure({ [6529] = 2, [6532] = 1 }, 60) == 6529, "Bright Baubles need 100")
assert(FD.BestLure({ [6530] = 1, [6811] = 1 }, 60) == 6530, "same bonus: lowest id, stable")
assert(FD.BestLure({}, 300) == nil)
assert(FD.BestPole({ [6256] = 1, [6367] = 1 }) == 6367 and FD.BestPole({}) == nil)

-- learning: the threshold your casts prove
local rec = FD.NewRecord()
for i = 1, 5 do FD.RecordEscape(rec, 130) end
FD.RecordEscape(rec, 140)
for i = 1, 12 do FD.RecordCatch(rec, { { 6308, 1 } }, 142) end
for i = 1, 10 do FD.RecordCatch(rec, { { 8365, 1 } }, 145) end
local lo, hi = FD.Learned(rec)
assert(lo == 141 and hi == 145, "escape at 140 -> above 140; 20 clean casts reached at 145: " .. tostring(lo) .. " " .. tostring(hi))
assert(FD.Threshold(150, rec) == 145, "shipped 150, proven at most 145")
assert(FD.Threshold(100, rec) == 141, "shipped 100, proven above 140")
local t, learned = FD.Threshold(150, nil); assert(t == 150 and learned == false)
assert(rec.casts == 28 and rec.catches == 22 and rec.escapes == 6)
local obs, n = FD.Observed(rec); assert(math.abs(obs - 22 / 28) < 1e-9 and n == 28)
assert(FD.Observed(FD.NewRecord()) == nil)
assert(math.abs(FD.ItemShare(rec, 6308) - 12 / 22) < 1e-9 and FD.ItemShare(rec, 1) == 0)
assert(FD.ItemShare(FD.NewRecord(), 6308) == nil)
-- casts under an old escape do not count as clean
local r2 = FD.NewRecord()
for i = 1, 30 do FD.RecordCatch(r2, {}, 100) end
FD.RecordEscape(r2, 120)
lo, hi = FD.Learned(r2); assert(lo == 121 and hi == nil, "clean casts at 100 are under the escape at 120")

-- session
local ses = FD.NewSession(1000)
assert(FD.Rates(ses) == nil, "no rate before a minute")
ses.active, ses.catches, ses.value, ses.casts = 1800, 30, 6000, 36
local ch, vh = FD.Rates(ses); assert(ch == 60 and vh == 12000)
assert(FD.CastsPerPoint(ses) == nil and FD.NextPointETA(ses, 0) == nil)
FD.RecordSkillUp(ses, 4); FD.RecordSkillUp(ses, 6)
assert(FD.CastsPerPoint(ses) == 5)
assert(FD.NextPointETA(ses, 2) == 3 * 1800 / 36, "3 casts left at 50 s each")
assert(FD.NextPointETA(ses, 9) == 0)
for i = 1, 10 do FD.RecordSkillUp(ses, i) end
assert(#ses.ups == 6, "only the last points weigh")

assert(FD.Clock(59) == "0:59" and FD.Clock(3725) == "1:02:05" and FD.Clock(-3) == "0:00")
assert(FD.ChanceColor(0) == "remaining" and FD.ChanceColor(0.3) == "orange" and FD.ChanceColor(0.7) == "yellow" and FD.ChanceColor(1) == "green" and FD.ChanceColor(nil) == "muted")
-- zones that catch everything at your skill, hardest first, no cities, the current one left out
local sz = FD.SureZones(150, 3)
assert(#sz == 3 and FD.ZONES[sz[1]].full == 150 and FD.ZONES[sz[3]].full <= 150, "closest to the skill first")
for _, map in ipairs(FD.SureZones(500, 50)) do assert(map < 1453 or map > 1458, "no city") end
assert(#FD.SureZones(10, 3) == 0, "nothing under 25")
local ex = FD.SureZones(150, 1, { [sz[1]] = true }); assert(ex[1] ~= sz[1], "excluded zone skipped")
-- angler's journal
local j = FD.NewJournal()
FD.JournalCast(j); FD.JournalCatch(j, { { 6308, 2 } }, 100, 1440, { [6308] = 2 })
FD.JournalCast(j); FD.JournalEscape(j)
FD.JournalCast(j); FD.JournalCatch(j, { { 6308, 1 }, { 13759, 1 } }, 200, 1432, { [6308] = 1, [13759] = 1 })
local e = j.items[6308]
assert(e.n == 3 and e.first == 100 and e.last == 200 and e.firstMap == 1440 and e.best == 2, "item totals, first, last, best session")
assert(j.totals.casts == 3 and j.totals.catches == 2 and j.totals.escapes == 1, "journal totals")
local bz, bn = FD.BestZone(e); assert(bz == 1440 and bn == 2, "best zone")
assert(FD.Mastery(0) == 0 and FD.Mastery(10) == 1 and select(2, FD.Mastery(10)) == 50 and FD.Mastery(600) == 5 and select(2, FD.Mastery(600)) == nil, "mastery tiers")
FD.JournalSession(j, { active = 1200, catches = 40, value = 5000, points = 3, map = 1440, t = 50 })
FD.JournalSession(j, { active = 300, catches = 50, value = 0, points = 0, map = 1432, t = 60 })
assert(j.records.longest.v == 1200 and j.records.catches.v == 50 and j.records.perHour.v == 120 and j.records.points.v == 3, "session records")
assert(j.totals.sessions == 2 and not j.records.goldHour or j.records.goldHour.v == 15000, "gold per hour only for 10 min+")
local bf = FD.JournalBackfill(FD.NewJournal(), { [1440] = { zone = { casts = 5, catches = 4, escapes = 1, items = { [6308] = 4 } } } })
assert(bf.totals.casts == 5 and bf.items[6308].n == 4 and bf.items[6308].zones[1440] == 4, "backfill from zone records")
local ms = {}
for _, m in ipairs(FD.Milestones(j, 150)) do ms[m.id] = m end
assert(ms.c1.done and not ms.c100.done and ms.c100.have == 2 and ms.night1.done and not ms.night20.done, "milestones")
assert(ms.s150.done and not ms.s225.done and ms.s225.have == 150, "skill milestones")
assert(ms.z3.have == 2 and ms.dall.goal == #FD.Collectible() and ms.rc50.have == 50 and ms.rc50.done, "zones, whole journal, session record")
assert(#FD.GOALS >= 60, "plenty of goals")
local seen = {}
for _, g in ipairs(FD.GOALS) do
    assert(not seen[g.id], "unique goal id " .. g.id); seen[g.id] = true
    assert(g.v or (g.item and FD.ITEMS[g.item]), "goal reads something known: " .. g.id)
    local okCat = false; for _, c in ipairs(FD.GOAL_CATS) do if c == g.cat then okCat = true end end
    assert(okCat, "goal category " .. g.id)
end
-- reached goals are dated once
local new = FD.UpdateGoals(j, 150, 77)
assert(#new > 0 and j.goals.c1 == 77, "reached goals dated")
assert(#FD.UpdateGoals(j, 150, 99) == 0 and j.goals.c1 == 77, "no second time")
for _, id in ipairs(FD.Collectible()) do assert(FD.ITEMS[id] ~= "chest" and FD.ITEMS[id] ~= "clam", "no chest in the collection") end
local zs = FD.ZonesOf(6308); assert(#zs > 0, "zones of a common fish")
print("test_fishing ok")
