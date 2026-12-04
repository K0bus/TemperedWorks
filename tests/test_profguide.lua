local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Craft/ProfGuide.lua"))("x", CW)
local PG = CW.ProfGuide

-- Build: a route becomes learn / buy / gather / craft steps (computed here, from the shipped source data)
local recipes = { [10] = { r = { { 100, 1 }, { 101, 2 } } }, [11] = { r = { { 102, 1 } }, ri = { 900 } } }
local th = { [10] = { yellow = 10, green = 15, grey = 20 }, [11] = { yellow = 20, green = 30, grey = 40 } }
local env = {
  thresholds = function(id) return th[id] end,
  chance = function(x, t) return x < t.yellow and 1 or x < t.green and 0.5 or x < t.grey and 0.25 or 0 end,
  recipe = function(id) return recipes[id] end,
  known = function(id) return id == 12 end,
  learn = function(id)
    if id == 11 then return { kind = "item", item = 900, n = { 7 }, c = 2 } end
    return { kind = "trainer", n = { 3, 4 }, c = 1 }
  end,
  reagent = function(item) if item == 100 then return { kind = "BUY", n = { 1, 2 }, c = 2 } elseif item == 101 then return { kind = "GATHER", o = { 9 }, c = 2 } end end,
}
local built = PG.Build({ startSkill = 1, steps = { { id = 10, to = 20 }, { id = 11, to = 40 }, { id = 12, to = 50 } } }, env)
local function kinds() local k = {}; for _, s in ipairs(built) do k[#k + 1] = s.t end; return table.concat(k, ",") end
assert(kinds() == "LEARN,BUY,GATHER,CRAFT,BUY,LEARN,GATHER,CRAFT,CRAFT", kinds())   -- 12 is already known: no LEARN, and has no reagents here
assert(built[1].r == 10 and built[1].n[2] == 4 and built[1].c == 1, "trainer learn keeps the NPC ids")
assert(built[2].i == 100 and built[2].q == 39 and built[2].n[1] == 1, "BUY: crafts x quantity, vendor ids: " .. tostring(built[2].q))
assert(built[3].i == 101 and built[3].q == 78 and built[3].o[1] == 9, "GATHER: x2 per craft")
assert(built[4].t == "CRAFT" and built[4].r == 10 and built[4].u == 20 and built[4].c == 2, "a craft carries the lowest confidence of its reagents")
assert(built[5].t == "BUY" and built[5].i == 900 and built[5].n[1] == 7 and built[6].t == "LEARN" and built[6].r == 11 and built[6].n == nil, "a recipe item is bought, then used")
assert(built[7].c == 0 and built[8].c == 0, "a reagent with no known source is flagged unknown (confidence 0)")
assert(built[9].r == 12 and built[9].u == 50)
local late = PG.Build({ startSkill = 30, steps = { { id = 10, to = 20 }, { id = 11, to = 40 } } }, env)
assert(#late > 0 and late[1].t == "BUY" and late[1].i == 900, "route steps below the start skill are left out")
assert(#PG.Build({ startSkill = 1, steps = {} }, env) == 0)

local steps = {
  { t = "LEARN", r = 10, g = 7, c = 1 },
  { t = "BUY", i = 100, q = 5, n = { 1, 2 }, c = 2 },
  { t = "CRAFT", r = 10, u = 25, c = 1 },
  { t = "LEARN", r = 11, n = { 3 }, c = 0 },
  { t = "GATHER", i = 101, q = 3, o = { 9 }, c = 2 },
  { t = "CRAFT", r = 11, u = 50, c = 0 },
}
local state = { skill = 1, known = {}, items = {} }
local ctx = { skill = function() return state.skill end, knows = function(r) return state.known[r] end, count = function(i) return state.items[i] or 0 end }

assert(PG.Resume(steps, 1, ctx, 171) == 1, "fresh character starts at the first step")
state.known[10] = true
assert(PG.Resume(steps, 1, ctx, 171) == 2, "recipe already known: LEARN skipped")
state.items[100] = 5
assert(PG.Resume(steps, 1, ctx, 171) == 3, "items already in the bags: BUY skipped")
state.skill = 25
assert(PG.Resume(steps, 1, ctx, 171) == 4, "craft target reached: moves on")
state.skill = 60
assert(PG.Resume(steps, 1, ctx, 171) == 7, "skill beyond the whole plan: finished (past the last step)")
state.skill = 30; state.known = {}; state.items = {}
assert(PG.Resume(steps, 1, ctx, 171) == 4, "skill already past a craft step: everything before it is behind us, even unknown LEARN / BUY")
assert(PG.Resume(steps, 5, ctx, 171) == 5, "never goes back before the saved step")

local names = { recipe = function(id) return id == 10 and "Elixir" or nil end, item = function(id) return "Herb" end }
assert(PG.Describe(steps[1], names) == "Learn Elixir" and PG.Describe(steps[2], names) == "Buy 5 x Herb")
assert(PG.Describe(steps[4], names) == "Learn recipe 11" and PG.Describe(steps[6], names) == "Craft recipe 11 until skill 50")

local groups = { [7] = { 20, 21 } }
assert(PG.Targets(steps[1], groups)[2] == 21 and PG.Targets(steps[2], groups)[2] == 2 and #PG.Targets(steps[5], groups) == 0)
local places = { [1] = { map = 5, x = 10, y = 10 }, [2] = { map = 5, x = 50, y = 50 }, [3] = { map = 6, x = 1, y = 1 } }
local place = function(id) return places[id] end
assert(PG.Nearest({ 1, 2 }, place, { map = 5, x = 48, y = 50 }) == places[2], "nearest on the same map")
assert(PG.Nearest({ 3, 1 }, place, { map = 5, x = 0, y = 0 }) == places[1], "same map beats another map")
assert(PG.Nearest({ 3, 2 }, place, nil) == places[3], "no position: the first located NPC")
assert(PG.Nearest({ 9 }, place, nil) == nil)
print("profguide ok")
