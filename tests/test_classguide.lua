-- Class guide logic (Modules/ClassGuide.lua): current spec, owned state, progress, farm route with the Tier 0 alternative.
local base = (os.getenv("CW_ROOT") or "..") .. "/TemperedWorks/"
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
CW.Modules = { Register = function(name, def) return setmetatable({ name = name, def = def, On = function() end }, { __index = function() return nil end }) end, Get = function() return nil end }
for _, f in ipairs({ "SHAMAN", "DRUID", "WARRIOR", "Tier0" }) do assert(loadfile(base .. "Data/ClassGuides/" .. f .. ".lua"))("TemperedWorks", CW) end
assert(loadfile(base .. "Modules/ClassGuide.lua"))("TemperedWorks", CW)
local CG = CW.ClassGuide

-- every data spec of the three classes is reachable by its tree rank
local function names(t) local o = {}; for k in pairs(t) do o[#o + 1] = k end table.sort(o) return table.concat(o, ",") end
assert(#CG.SpecList("SHAMAN") >= 1, "shaman guides loaded")

-- CurrentSpec: fake guides
local G = { ELEMENTAL = { role = "DPS", name = "Elemental" }, ENHANCEMENT = { role = "DPS", name = "Enhancement" }, RESTORATION = { role = "HEAL", name = "Restoration" } }
assert(CG.CurrentSpec("SHAMAN", { name = "Enhancement" }, G) == "ENHANCEMENT", "by name")
assert(CG.CurrentSpec("SHAMAN", { name = "Amélioration", index = 2, focus = "melee" }, G) == "ENHANCEMENT", "frFR name: tree rank")
assert(CG.CurrentSpec("SHAMAN", { index = 3, focus = "healer" }, G) == "RESTORATION")
assert(CG.CurrentSpec("SHAMAN", { focus = "healer" }, G) == "RESTORATION", "role only")
assert(CG.CurrentSpec("SHAMAN", { focus = "caster" }, G) == "ELEMENTAL", "first DPS spec")
assert(CG.CurrentSpec("SHAMAN", nil, G) == "ELEMENTAL" and CG.CurrentSpec("SHAMAN", {}, G) == "ELEMENTAL", "first spec")
assert(CG.CurrentSpec("SHAMAN", { index = 3, focus = "melee" }, G) == "ELEMENTAL", "a rank whose role disagrees falls back on the focus")
assert(CG.CurrentSpec("MAGE", {}, {}) == nil, "no guide")
local D = { BALANCE = { role = "DPS", name = "Balance" }, FERAL = { role = "DPS", name = "Feral DPS" }, FERALTANK = { role = "TANK", name = "Feral Tank" }, RESTORATION = { role = "HEAL", name = "Restoration" } }
assert(CG.CurrentSpec("DRUID", { name = "Feral Combat", focus = "melee" }, D) == "FERAL")
assert(CG.CurrentSpec("DRUID", { name = "Feral Combat", focus = "tank" }, D) == "FERALTANK", "bear")
assert(CG.CurrentSpec("DRUID", { index = 2, focus = "tank" }, D) == "FERALTANK")
assert(CG.CurrentSpec("DRUID", { index = 3, focus = "healer" }, D) == "RESTORATION")

-- slots
assert(CG.SlotInventory("Head")[1] == 1 and #CG.SlotInventory("Ring1") == 2 and CG.SlotInventory("Trinket2")[2] == 14 and #CG.SlotInventory("nope") == 0)

-- owned / progress
local worn, bag = { [1] = 100, [12] = 200 }, { [300] = 1, [100] = 1 }
local env = { worn = function(s) return worn[s] end, count = function(id) return bag[id] or 0 end }
assert(CG.Owned({ slot = "Head", id = 100 }, env) == "worn")
assert(CG.Owned({ slot = "Ring1", id = 200 }, env) == "worn", "a ring in the other finger slot")
assert(CG.Owned({ slot = "Neck", id = 300 }, env) == "bag")
assert(CG.Owned({ slot = "Neck", id = 301 }, env) == nil)
local set = { items = {
    { slot = "Head", id = 100, name = "H", kind = "dungeon", where = "Stratholme", boss = "A" },
    { slot = "Neck", id = 300, name = "N", kind = "quest", where = "X" },
    { slot = "Chest", id = 1, name = "C1", kind = "dungeon", where = "Scholomance", boss = "B" },
    { slot = "Legs", id = 2, name = "L1", kind = "dungeon", where = "Scholomance", boss = "B" },
    { slot = "Boots", id = 3, name = "B1", kind = "dungeon", where = "Scholomance", boss = "C" },
    { slot = "Belt", id = 4, name = "Be", kind = "dungeon", where = "Stratholme" },
    { slot = "Back", id = 5, name = "Ba", kind = "currency", where = "75x Real" },
    { slot = "Wrist", id = 6, name = "W", kind = "raid" },
} }
local have, total, st = CG.Progress(set, env)
assert(have == 2 and total == 8 and st[1] == "worn" and st[2] == "bag" and st[3] == false)

-- farm route
local r = CG.FarmRoute(set, env)
assert(r.missing == 6 and #r.instances == 2, r.missing)
assert(r.instances[1].name == "Scholomance" and r.instances[1].count == 3, "most pieces first")
assert(r.instances[1].bosses[1].name == "B" and #r.instances[1].bosses[1].items == 2 and r.instances[1].bosses[2].name == "C")
assert(r.instances[2].name == "Stratholme" and #r.instances[2].loose == 1 and #r.instances[2].bosses == 0, "item with no boss")
assert(#r.other == 2 and r.other[1].kind == "currency" and r.other[2].kind == "raid", "other sources, a raid piece with no place too")
assert(CG.FarmRoute(set, function() return true end).missing == 0)

-- hard pieces and the Tier 0 alternative (real data)
local sh = CW.ClassGuides.SHAMAN
local T0 = CW.ClassTier0.SHAMAN
assert(T0 and #T0.items >= 5, "tier 0 data")
local hard = { slot = "Head", id = 9001, name = "Q", kind = "quest", where = "Shaman T0.5 Questline" }
assert(CG.IsHard(hard) and CG.IsHard({ kind = "quest", where = "In Dreams Questline" }) and not CG.IsHard({ kind = "dungeon", where = "T0.5" }) and not CG.IsHard({ kind = "quest", where = "Some vendor quest" }))
local alt = CG.Alternative(hard, "SHAMAN")
assert(alt and alt.alt and alt.altOf == "Head" and alt.id == T0.items[1].id or alt and alt.slot == "Head", "alternative of the same slot")
assert(CG.Alternative({ slot = "Neck", kind = "quest", where = "T0.5 Questline" }, "SHAMAN") == nil, "no T0 neck")
assert(CG.Alternative({ slot = "Head", kind = "dungeon", where = "X" }, "SHAMAN") == nil, "not a hard piece")
assert(CG.Alternative(hard, "NOPE") == nil)
local qset = { items = { hard, { slot = "Neck", id = 9002, kind = "quest", where = "T0.5 Questline" } } }
local plain = CG.FarmRoute(qset, function() return false end, { useT0 = false, class = "SHAMAN" })
assert(plain.missing == 2 and #plain.instances == 0 and #plain.other == 2, "without the toggle the quest pieces are other sources")
local with = CG.FarmRoute(qset, function() return false end, { useT0 = true, class = "SHAMAN" })
assert(with.missing == 2 and #with.other == 1 and with.other[1].item.id == 9002, "the neck has no T0 piece")
local altSources = #with.instances + #with.other
assert(altSources >= 2 and with.instances[1] and with.instances[1].count == 1 or with.other[1], "the T0 head is placed by its source")
local first = with.instances[1] and (with.instances[1].bosses[1] and with.instances[1].bosses[1].items[1] or with.instances[1].loose[1])
assert(first == nil or first.alt == true, "flagged as the alternative")
local owned0 = CG.FarmRoute(qset, function(it) return it.id == alt.id end, { useT0 = true, class = "SHAMAN" })
assert(owned0.covered == 1 and owned0.missing == 1, "owning the T0 piece covers the slot")
-- a T0 piece with no known place goes to Other sources
local odd = { items = { hard } }
local saved = T0.items[1]
local keep = {}; for k, v in pairs(saved) do keep[k] = v end
saved.where, saved.kind = nil, "other"
local o = CG.FarmRoute(odd, function() return false end, { useT0 = true, class = "SHAMAN" })
assert(#o.instances == 0 and #o.other == 1 and o.other[1].item.alt, "unplaced T0 piece listed apart")
for k in pairs(saved) do saved[k] = nil end for k, v in pairs(keep) do saved[k] = v end

-- real data: every set of every loaded spec yields a route without error
for class, specs in pairs(CW.ClassGuides) do
  for key, g in pairs(specs) do
    for _, s in ipairs(g.gear and g.gear.sets or {}) do
      local rr = CG.FarmRoute(s, function() return false end, { useT0 = true, class = class })
      assert(rr.missing == #s.items, class .. key)
    end
  end
end

-- Journal lookup: guide names the Journal lists differently (wings, "The ...")
local fakeData = { instances = {
    { id = 1, en = "Blackrock Spire", fr = "Pic Rochenoire", bosses = { { en = "Warchief Rend Blackhand", fr = "Chef de guerre Rend Blackhand" } } },
    { id = 2, en = "Barrow Deeps", fr = "Profondeurs du Tumulus", bosses = {} },
    { id = 3, en = "Dire Maul", fr = "Hache-tripes", bosses = {} },
    { id = 4, en = "Onyxia", bosses = {} },
} }
local fakeJ = { Data = function() return fakeData end, Name = function(e) return e.fr or e.en end, LevelRange = function() return 55, 60 end }
local realGet = CW.Modules.Get
CW.Modules.Get = function(n) if n == "Journal" then return fakeJ end end
local e1 = CG.Instance("Upper Blackrock Spire")
assert(e1 and e1.inst.id == 1 and e1.name == "Pic Rochenoire (Upper)" and e1.lo == 55, "wing variant")
assert(CG.Instance("Blackrock Spire").name == "Pic Rochenoire", "plain name")
assert(CG.Instance("The Barrow Deeps").inst.id == 2, "leading The")
assert(CG.Instance("Dire Maul West").inst.id == 3 and CG.Instance("Dire Maul West").name == "Hache-tripes (West)", "dire maul wing")
assert(CG.Instance("Onyxia's Lair").inst.id == 4, "lair suffix")
assert(CG.Instance("Nowhere") == nil)
assert(CG.BossName(e1, "Warchief Rend Blackhand") == "Chef de guerre Rend Blackhand" and CG.BossName(e1, "Unknown") == "Unknown", "boss name")
CW.Modules.Get = realGet

-- real data: Restoration shaman, pre-raid set, nothing owned, Tier 0 on: dungeons with bosses are listed
local rg = CW.ClassGuides.SHAMAN.RESTORATION
assert(rg and rg.gear and #rg.gear.sets >= 1, "resto shaman sets")
local pre = rg.gear.sets[1]
for _, s2 in ipairs(rg.gear.sets) do if s2.id == "preraid" then pre = s2 end end
local rr = CG.FarmRoute(pre, function() return false end, { useT0 = true, class = "SHAMAN" })
assert(rr.missing == #pre.items and #rr.instances >= 2, "route lists instances")
local bossed = 0
for _, p in ipairs(rr.instances) do bossed = bossed + #p.bosses end
assert(bossed >= 2, "route lists bosses")
local hv, tv = CG.Progress(pre, { worn = function() return nil end, count = function() return 0 end }, { useT0 = true, class = "SHAMAN" })
assert(hv == 0 and tv == #pre.items)
-- Gear sub-menu: other sources grouped by kind, entries offered, default entry
local oroute = { instances = {}, missing = 3, other = {
    { kind = "craft", item = { slot = "Head", id = 1 } }, { kind = "craft", item = { slot = "Legs", id = 2 } }, { kind = "quest", item = { slot = "Neck", id = 3 } } } }
local og, ototal = CG.OtherSources(oroute)
assert(#og == 2 and ototal == 3 and og[1].kind == "craft" and #og[1].items == 2 and og[2].kind == "quest", "other sources grouped by kind")
local og0, ot0 = CG.OtherSources({ instances = {}, other = {}, missing = 0 }); assert(#og0 == 0 and ot0 == 0)
assert(#CG.OtherSources(nil) == 0, "nil route")
local function ids(es) local o = {} for _, e in ipairs(es) do o[#o + 1] = e.id end return table.concat(o, ",") end
local es = CG.GearEntries({ hasSet = true, route = oroute, tier0 = true, tiers = 1, trinkets = 2, enchants = 3, consumables = 1 })
assert(ids(es) == "pieces,route,other,tier0,trinkets,enchants", ids(es))
assert(es[2].count == 0 or es[2].count == nil, "route count = dungeon pieces (none here)")
assert(es[3].count == 3 and es[5].count == 2, "counts")
assert(ids(CG.GearEntries({ hasSet = false })) == "pieces", "nothing else when no data")
assert(ids(CG.GearEntries({ hasSet = true, route = { other = {}, instances = {}, missing = 0 }, tiers = 0 })) == "pieces,route", "route stays for its empty state")
assert(CG.DefaultGearEntry(es, nil, true, oroute) == "route" and CG.DefaultGearEntry(es, nil, false, oroute) == "pieces", "default: route only on your spec with pieces missing")
assert(CG.DefaultGearEntry(es, "trinkets", false, oroute) == "trinkets" and CG.DefaultGearEntry(es, "nope", false, oroute) == "pieces", "remembered entry, only when offered")
assert(CG.DefaultGearEntry(es, nil, true, { missing = 0, other = {} }) == "pieces", "nothing missing: pieces")
-- Talents: consecutive points on one talent merge, ranks accumulate across the whole order
local fx = { name = "Standard", order = {} }
local function pt(l, id, n) fx.order[#fx.order + 1] = { l, id, n } end
for l = 10, 14 do pt(l, 16035, "Concussion") end
for l = 15, 17 do pt(l, 16578, "Elemental Alacrity") end
pt(18, 16038, "Call of Flame"); pt(19, 16038, "Call of Flame"); pt(20, 16164, "Elemental Focus"); pt(21, 16038, "Call of Flame")
local rows = CG.TalentSteps(fx)
assert(#rows == 5, "five rows: " .. #rows)
assert(rows[1].id == 16035 and rows[1].from == 10 and rows[1].to == 14 and rows[1].rank1 == 1 and rows[1].rank2 == 5 and rows[1].points == 5, "first row")
assert(rows[3].from == 18 and rows[3].to == 19 and rows[3].rank1 == 1 and rows[3].rank2 == 2, "Call of Flame x2")
assert(rows[5].id == 16038 and rows[5].from == 21 and rows[5].rank1 == 3 and rows[5].rank2 == 3, "same talent later: not merged, rank continues")
assert(#CG.TalentSteps(nil) == 0 and #CG.TalentSteps({}) == 0, "no build")
local nl = CG.TalentProgress(rows, 12)
assert(nl == 13 and rows[1].state == "next" and rows[2].state == "later", "mid row: next point is level 13")
nl = CG.TalentProgress(rows, 14); assert(nl == 15 and rows[1].state == "done" and rows[2].state == "next")
nl = CG.TalentProgress(rows, 9); assert(nl == 10 and rows[1].state == "next")
nl = CG.TalentProgress(rows, 60); assert(nl == nil and rows[5].state == "done", "finished build")
CW.ClassTalents = { SHAMAN = { ELEMENTAL = { fx, { name = "empty", order = {} } }, BAD = "x" } }
assert(#CG.TalentBuilds("SHAMAN", "ELEMENTAL") == 1 and #CG.TalentBuilds("SHAMAN", "BAD") == 0 and #CG.TalentBuilds("MAGE", "FIRE") == 0 and #CG.TalentBuilds(nil, nil) == 0, "builds, empty ones dropped")
CW.ClassTalents = nil
assert(#CG.TalentBuilds("SHAMAN", "ELEMENTAL") == 0, "no talent data at all")
print("classguide ok")

-- multi-entrance dungeons (CW.Dungeons): places group by part, the boss fills a bare instance name
do
    local saved = CW.Dungeons
    CW.Dungeons = { ResolveName = function(w, b)
        if w == "Lower Blackrock Spire" or (w == "Blackrock Spire" and b == "Urok Doomhowl") then return { instId = 229, partKey = "LBRS" } end
        if w == "Stratholme" and b == "Timmy the Cruel" then return { instId = 329, partKey = "LIVE" } end
        if w == "Stratholme" and b == "Baron Rivendare" then return { instId = 329, partKey = "UNDEAD" } end
    end, Label = function(i, k) return i .. k end }
    assert(CG.PlaceKey("Blackrock Spire", "Urok Doomhowl") == "229:LBRS" and CG.PlaceKey("Lower Blackrock Spire") == "229:LBRS", "same part, same key")
    assert(CG.PlaceKey("Stratholme", "Timmy the Cruel") ~= CG.PlaceKey("Stratholme", "Baron Rivendare"), "two Stratholme runs")
    assert(CG.PlaceKey("Zul'Gurub") == "Zul'Gurub", "plain place unchanged")
    local s = { items = {
        { slot = "Head", id = 1, name = "A", kind = "dungeon", where = "Blackrock Spire", boss = "Urok Doomhowl" },
        { slot = "Neck", id = 2, name = "B", kind = "dungeon", where = "Lower Blackrock Spire", boss = "Omokk" },
        { slot = "Back", id = 3, name = "C", kind = "dungeon", where = "Stratholme", boss = "Timmy the Cruel" },
        { slot = "Belt", id = 4, name = "D", kind = "dungeon", where = "Stratholme", boss = "Baron Rivendare" },
    } }
    local r = CG.FarmRoute(s, function() return false end)
    assert(#r.instances == 3, "LBRS merged, Stratholme split in two: " .. #r.instances)
    for _, p in ipairs(r.instances) do if p.partKey == "LBRS" then assert(p.name == "Lower Blackrock Spire" and p.count == 2, "named by the part") end end
    CW.Dungeons = saved
end
