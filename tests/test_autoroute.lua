local root = os.getenv("CW_ROOT") or ".."
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
format = format or string.format
for _, f in ipairs({ "Calculator", "RouteManager", "Craft/Travel", "Craft/AutoRoute" }) do
  assert(loadfile(root .. "/TemperedWorks/" .. f .. ".lua"))("x", CW)
end
local AR = CW.AutoRoute

-- Solve: cheap recipe A (1-60), dear B (1-120), C only from 55 (to 200)
local function th(y, g) return { yellow = y, green = math.floor((y + g) / 2), grey = g } end
local cands = {
  { id = 1, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0 },
  { id = 2, from = 1, thresholds = th(60, 120), cost = 1000, acquire = 0 },
  { id = 3, from = 55, thresholds = th(100, 200), cost = 50, acquire = 5000 },
}
local res = AR.Solve(cands, 120)
assert(res and res.steps[1].id == 1 and res.steps[#res.steps].to == 120, "chain reaches the target")
for i = 2, #res.steps do assert(res.steps[i].from == res.steps[i - 1].to, "steps are contiguous") end
assert(res.total == res.craftCost + res.acquireCost)
-- the acquisition cost (5000) is paid only if the recipe is used
local cheap = AR.Solve({ cands[1], cands[2], { id = 3, from = 55, thresholds = th(100, 200), cost = 1, acquire = 1e9 } }, 120)
for _, s in ipairs(cheap.steps) do assert(s.id ~= 3, "never worth its acquisition cost") end
-- gap: nothing covers skill 60 onwards
local r2, err, best = AR.Solve({ cands[1] }, 120)
assert(r2 == nil and err == "gap" and best == 60, tostring(best))

-- negative net cost (profitable craft) is allowed and preferred
local prof = AR.Solve({ { id = 1, from = 1, thresholds = th(30, 60), cost = -50, acquire = 0 },
                        { id = 2, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0 } }, 60)
assert(prof.steps[1].id == 1 and prof.craftCost < 0)
assert(AR.COOLDOWN[17187] and AR.COOLDOWN[18560])

-- green risk: a cheap recipe that is green for most of 1-40 is left earlier once noGreen is set, for the orange one
do
  local a = { id = 10, from = 1, thresholds = { yellow = 1, green = 1, grey = 50 }, cost = 30, acquire = 0 }
  local b = { id = 11, from = 1, thresholds = th(100, 200), cost = 100, acquire = 0 }
  local plain = AR.Solve({ a, b }, 40, { noGreen = false })
  local wary = AR.Solve({ a, b }, 40, { noGreen = true })
  assert(plain.steps[1].id == 10 and wary.steps[1].id == 10, "both start with the cheap recipe")
  assert(wary.steps[1].to < plain.steps[1].to, "noGreen leaves the green recipe earlier: " .. wary.steps[1].to .. " vs " .. plain.steps[1].to)
  assert(wary.craftCost > plain.craftCost, "and pays for it; the reported cost stays the expected one")
end

-- zigzag: A, B for 2 points, A again folds into A when it costs next to nothing
do
  local A = { id = 20, from = 1, thresholds = th(100, 200), cost = 10, acquire = 0 }
  local B = { id = 21, from = 1, thresholds = th(100, 200), cost = 9.99, acquire = 0 }
  -- B clearly cheaper over a stretch longer than ZIGZAG_STEPS stays
  local B2 = { id = 22, from = 30, thresholds = th(100, 200), cost = 1, acquire = 0 }
  local r2 = AR.Solve({ A, B2 }, 100)
  assert(#r2.steps == 2 and r2.steps[2].id == 22, "a real saving keeps its own step")
  -- Smooth on a hand-made zigzag: B (2 points) between two stretches of A
  local rA = { c = A, score = {}, acquire = 0, from = 1, to = 100 }
  local rB = { c = B, score = {}, acquire = 5000, from = 1, to = 100 }
  for x = 1, 99 do rA.score[x] = 10; rB.score[x] = 9 end
  local segs = { { r = rA, from = 1, to = 40 }, { r = rB, from = 40, to = 42 }, { r = rA, from = 42, to = 100 } }
  AR.Smooth(segs, 1000)
  assert(#segs == 1 and segs[1].to == 100, "B (saves 2 copper, costs a whole acquisition) is folded away")
  segs = { { r = rA, from = 1, to = 40 }, { r = rB, from = 40, to = 42 }, { r = rA, from = 42, to = 100 } }
  rB.acquire = 0; rB.score = {}
  for x = 1, 99 do rB.score[x] = -1000 end
  AR.Smooth(segs, 1000)
  assert(#segs == 3, "a big saving survives smoothing")
end

-- trips: a trainer trip is priced only with a time value, and counted once per trainer
do
  local T0 = { id = 30, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0, travel = 600, place = 1 }
  local T1 = { id = 31, from = 40, thresholds = th(60, 120), cost = 10, acquire = 0, travel = 600, place = 1 }
  local free = AR.Solve({ T0, T1 }, 120)
  assert(free.travelSecs == 600, "same trainer: one trip, got " .. tostring(free.travelSecs))
  local far = { id = 32, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0, travel = 3600, place = 2 }
  local near = { id = 33, from = 1, thresholds = th(30, 60), cost = 10.5, acquire = 0, travel = 10, place = 3 }
  assert(AR.Solve({ far, near }, 60).steps[1].id == 32, "unpriced travel never changes the choice")
  assert(AR.Solve({ far, near }, 60, { timeValue = 1 }).steps[1].id == 33, "priced travel favours the near trainer")
end

-- Travel: fake Shortest Path Forever
do
  local T = CW.Travel
  assert(not T.Available() and T.Seconds({ map = 1, x = 1, y = 1 }) == nil)
  local calls = 0
  _G.ShortestPathForever = { API = { version = 2,
    Estimate = function(fm, fx, fy, tm, tx, ty)
      calls = calls + 1
      assert(fm == "player" and fx == nil and fy == nil and tx <= 1 and ty <= 1, "origin is the live player, coordinates are fractions")
      if tm == 99 then return nil, "unreachable" end
      return tx * 1000
    end,
    Navigate = function(owner, m, x, y, title) return owner == "TemperedWorks" and x == 0.5 end,
    Cancel = function() end } }
  T.Clear()
  local p1, p2, p3 = { map = 1, x = 50, y = 10, id = 7 }, { map = 1, x = 20, y = 10, id = 8 }, { map = 99, x = 5, y = 5, id = 9 }
  assert(T.Available() and T.Seconds(p1) == 500 and T.Seconds(p1) == 500 and calls == 1, "estimates are cached")
  assert(T.Pick({ p1, p2, p3 }).place == p2, "quickest wins; unreachable places are skipped")
  assert(T.BestCached({ p1, p3 }).place == p1)
  -- Pick measures the nearest in a straight line, not the first of the list: the vendor in your own city is found
  local far, near = {}, { map = 1, x = 12, y = 11, id = 100 }
  for i = 1, 8 do far[#far + 1] = { map = 2, x = 90, y = 5, id = i } end -- other map, large x: the fake estimates x * 1000
  far[#far + 1] = near
  assert(T.Pick(far, { map = 1, x = 10, y = 10 }).place == near, "the one on the player's map is among those measured")
  assert(T.Pick(far, nil).place ~= near, "without a position the list order stands")
  local yards = {}; for i = 1, #far do yards[i] = i == #far and 50 or 5000 + i end
  assert(T.Pick(far, nil, yards).place == near, "distances in yards put the near one among those measured")
  assert(T.Navigate(p1, "X") and not T.Navigate(p2, "X"))
  local warmed
  T.Clear(); calls = 0
  T.Warm({ p1, p2, p1 }, function(changed) warmed = changed end)
  assert(warmed == true and calls == 2, "Warm measures each place once")
  assert(T.Format(30) == "~30 s" and T.Format(600) == "~10 min" and T.Format(3900) == "~1 h 05 min", T.Format(3900))
  _G.ShortestPathForever = nil
  local done
  T.Warm({ p1 }, function(c) done = c end)
  assert(done == false, "without SPF Warm answers at once")
end


-- reputation gate and cooldowns seen in game
do
  CW.Recipes = { StandingID = function(f) return f == 529 and 5 or nil end } -- Friendly with 529, nothing known about others
  assert(AR.RepLocked({ f = 529, rep = 5 }) == true, "Honored needed, Friendly held")
  assert(AR.RepLocked({ f = 529, rep = 4 }) == false, "Friendly needed, Friendly held")
  assert(AR.RepLocked({ f = 576, rep = 6 }) == false, "standing unknown: not locked, only unsure")
  assert(AR.RepLocked({ buy = 5 }) == false and AR.RepLocked(nil) == false)
  CW.db = {}
  assert(not AR.COOLDOWN[99999])
  CW.db.seenCooldowns = { [99999] = true }
  assert(AR.COOLDOWN[99999] and AR.COOLDOWN[17187] and not AR.COOLDOWN[1], "seen cooldowns join the static list")
  CW.db = nil
end

-- quantity prices: the multiplier grows with the need against the listed supply
do
  assert(AR.LadderFactor(1, 100) == 1 and AR.LadderFactor(50, nil) == 1 and AR.LadderFactor(50, 0) == 1, "no figure, no markup")
  local half, all, over = AR.LadderFactor(50, 100), AR.LadderFactor(100, 100), AR.LadderFactor(200, 100)
  assert(half > 1 and all > half and over > all, "monotonic: " .. half .. " " .. all .. " " .. over)
  assert(math.abs(all - 1.25) < 1e-9, "the whole supply averages +25 %: " .. all)
  assert(math.abs(over - (1.25 * 100 + 100 * 1.5 * 1.5) / 200) < 1e-9, "beyond the supply: " .. over)
  -- LadderFactors: auction items with a supply figure; vendor-cheaper items are left alone
  CW.ShoppingList = {
    GetAHPrice = function(i) return i == 3 and 50 or 100 end,
    GetVendorPrice = function(i) return i == 2 and 80 or nil end,
    GetSupply = function(i) return 100 end,
  }
  local recs = { [7] = { r = { { 1, 2 }, { 2, 2 }, { 3, 1 } } } }
  local f = AR.LadderFactors({ steps = { { id = 7, crafts = 100 } } }, recs)
  assert(f[1] and f[1] > 1.2 and f[2] == nil and f[3] and f[3] < f[1], "item 2 is cheaper at the vendor; item 3 needs less")
  assert(AR.LadderFactors({ steps = { { id = 7, crafts = 1 } } }, recs) == nil, "a small need moves nothing")
  -- sale side: what you sell falls below 1 (never under 0.3); a product the route uses itself is not sold
  local recs2 = { [8] = { r = { { 1, 1 } }, out = 50, qty = 1 }, [9] = { r = { { 1, 1 } }, out = 51, qty = 1 } }
  local _, sale = AR.LadderFactors({ steps = { { id = 8, crafts = 200 }, { id = 9, crafts = 200 } } }, recs2,
    function(id) return id == 9 and { intermediate = true } or nil end)
  assert(sale and sale[50] and sale[50] < 0.8 and sale[50] >= 0.3 and sale[51] == nil, "item 50 is sold, 51 is used on the way")
  -- intermediates: a material made on the way asks for the maker's reagents, not for itself
  local recs3 = { [10] = { r = { { 60, 2 } } }, [11] = { r = { { 70, 3 } }, out = 60, qty = 1 } }
  local buy = AR.LadderFactors({ steps = { { id = 10, crafts = 100 } } }, recs3,
    function(id) return id == 10 and { via = { [60] = { recipe = 11, qty = 1 } } } or nil end)
  assert(buy and buy[70] and buy[60] == nil, "bolts made on the way: the cloth is what is bought")
end

-- tools: bought once however many recipes need them; a tool already in the route is free for the search
do
  local H = { id = 40, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0, tools = { [162] = 5000 } }
  local H2 = { id = 41, from = 1, thresholds = th(60, 120), cost = 10, acquire = 0, tools = { [162] = 5000 } }
  local r = AR.Solve({ H, H2 }, 120)
  assert(r.toolsCost == 5000 and r.toolCats[162] == 5000, "two recipes, one hammer")
  assert(r.total == r.craftCost + r.acquireCost + 5000)
  -- a plain recipe is cheaper than a tool recipe until the tool is already paid for
  local plain = { id = 42, from = 1, thresholds = th(30, 60), cost = 10.4, acquire = 0 }
  local solve = function(paid) return AR.Solve({ plain, { id = 43, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0, tools = { [162] = 5000 } } }, 60, { paid = paid }) end
  assert(solve({}).steps[1].id == 42, "the tool is not worth 5000 for a 0.4 saving")
  local paid = solve({ [162] = true })
  assert(paid.steps[1].id == 43 and paid.toolsCost == 5000, "already in the route: free to the search, still reported")
  -- ToolCost: carrying one is free, else the cheapest item, else a flagged guess
  CW.RecipeTools = { cat = { [162] = { 5956, 285280 } } }
  CW.ShoppingList = { GetBuyPrice = function(i) return i == 285280 and 900 or (i == 5956 and 1500 or nil) end }
  C_Item = { GetItemCount = function(i) return 0 end }
  assert(AR.ToolCost(162) == 900)
  C_Item.GetItemCount = function(i) return i == 5956 and 1 or 0 end
  assert(AR.ToolCost(162) == 0, "owned")
  CW.RecipeTools = { cat = { [14] = { 6219 } } }
  local cost, guess = AR.ToolCost(14)
  assert(cost == 20000 and guess == true, "no price: a flagged guess")
  CW.RecipeTools, CW.ShoppingList, C_Item = nil, nil, nil
end

-- quests that teach recipes, and cooldown data
do
  CW.RecipeQuests = { [11452] = { { q = 2203, name = "H", races = 178, lvl = 40 }, { q = 2501, name = "A", races = 77, lvl = 40 } },
                      [19435] = { { q = 6032, name = "All", races = 255, lvl = 50 } }, [9957] = { { q = 2756, name = "Horde", races = 178, lvl = 40 } } }
  UnitFactionGroup = function() return "Alliance" end
  assert(AR.QuestFor(11452).q == 2501 and AR.QuestFor(19435).q == 6032, "the quest of the player's side")
  assert(AR.QuestFor(9957) == false, "only the other faction's quest teaches it")
  assert(AR.QuestFor(1) == nil, "no quest")
  UnitFactionGroup = function() return "Horde" end
  assert(AR.QuestFor(11452).q == 2203)
  UnitFactionGroup = nil
  assert(AR.QuestFor(9957).q == 2756, "unknown faction: no filter")
  CW.RecipeQuests = nil
  CW.RecipeCooldowns = { [500] = { secs = 80000, group = 310 }, [501] = { secs = 4000 } }
  assert(AR.COOLDOWN[500] and AR.COOLDOWN[501] and not AR.COOLDOWN[502], "data clocks join the static list")
  assert(AR.CooldownGroup(500) == 310 and AR.CooldownGroup(501) == nil and AR.CooldownGroup(502) == nil)
  CW.RecipeCooldowns = nil
end

-- Route library
CW.charDB = { routes = {}, recipeCache = {} }
local RM = CW.RouteManager
CW.charDB.routes[171] = { startSkill = 1, steps = { { recipeID = 1, targetSkill = 10 } } } -- legacy: no library yet
local names, cur = RM:GetRouteNames(171)
assert(#names == 1 and cur == "Main route" and CW.charDB.routes[171].steps[1])
assert(RM:AddRoute(171, "  Fast  ") == "Fast" and RM:GetRoute(171).steps[1] == nil)
assert(RM:AddRoute(171, "Fast") == "Fast 2")
RM:SwitchRoute(171, "Main route")
assert(RM:GetRoute(171).steps[1].recipeID == 1 and select(2, RM:GetRouteNames(171)) == "Main route")
RM:SetAutoRoute(171, "Auto: trainer", { { id = 7, to = 50 }, { id = 8, to = 75 } })
assert(#RM:GetRoute(171).steps == 2 and select(2, RM:GetRouteNames(171)) == "Auto: trainer")
RM:SetAutoRoute(171, "Auto: trainer", { { id = 9, to = 40 } }) -- same name: replaced, not duplicated
assert(#RM:GetRoute(171).steps == 1 and #RM:GetRouteNames(171) == 4)
RM:DeleteRoute(171)
names, cur = RM:GetRouteNames(171)
assert(#names == 3 and cur == "Main route" and RM:GetRoute(171).steps[1].recipeID == 1)
-- no table is shared between routes and the library (saved variables would duplicate it)
for _, r in pairs(CW.charDB.routeLib[171].store) do assert(r ~= CW.charDB.routes[171]) end
-- deleting the only route leaves a clean slate; a new route replaces the ghost name
local solo = { routes = {}, recipeCache = {} }; CW.charDB = solo
RM:CreateRoute(129); RM:DeleteRoute(129); assert(RM:GetRoute(129) == nil)
assert(RM:AddRoute(129, "A") == "A" and #RM:GetRouteNames(129) == 1)
-- the guide route: built from Data/ProfRoutes.lua, first in the list, read-only, never deleted
CW.ProfRoutes = { [164] = { steps = {
  { 1, 55, 54, "X", {}, {}, 1, 5997, 3101 }, { 55, 65, 10, "Y", {}, {}, 1, 2455, 3171 },
  { 60, 65, 1, "Inside the previous range", {}, {}, 1, 1, 9 }, { 65, 90, 27, "No recipe id", {}, {}, 1, 3 }, { 90, 120, 30, "W", {}, {}, 2, 2458, 3172 } } } }
CW.charDB = { routes = {}, recipeCache = {} }
local fnames, fcur = RM:GetRouteNames(164)
assert(#fnames == 2 and fnames[1] == "Guide route" and fcur == "Main route", "guide route listed first")
assert(RM:HasFixed(164) and not RM:HasFixed(129) and not RM:IsFixed(164))
RM:UseFixed(164)
local fr = RM:GetRoute(164)
assert(RM:IsFixed(164) and #fr.steps == 3 and fr.steps[2].targetSkill == 65 and fr.steps[3].recipeID == 3172, "folded steps, recipe ids")
RM:DeleteRoute(164); RM:AddStep(164, { id = 1 }); RM:SetStepTarget(164, 1, 99); RM:RemoveStep(164, 1); RM:SplitStep(164, 1); RM:SwapRecipes(164, 1, 2); RM:SetStartSkill(164, 50)
fr = RM:GetRoute(164)
assert(#fr.steps == 3 and fr.steps[1].targetSkill == 55 and fr.startSkill == 1 and #RM:GetRouteNames(164) == 2, "the guide route cannot be changed or deleted")
RM:SetAutoRoute(164, "Guide route", { { id = 5, to = 10 } })
assert(#RM:GetRoute(164).steps == 3, "an auto route never overwrites it")
assert(RM:AddRoute(164, "Guide route") == "Guide route 2" and not RM:IsFixed(164), "no second route can take its name")
print("autoroute ok")

-- Questie provider (fake LibQuestieDB): vendors, drops, quest rewards; other faction's NPCs left out
CW.RecipeItems = { [900] = { buy = 250 } }
CW.Recipes = { Data = function(id) return id == 55 and { ri = { 900 } } or nil end }
CW.db = { sources = { item = {}, spell = {} } }
UnitFactionGroup = function() return "Alliance" end
C_Map = { GetAreaInfo = function(a) return a == 12 and "Elwynn Forest" or nil end,
          GetMapInfo = function(id) if id == 37 then return { name = "Elwynn Forest" } end end }
assert(loadfile(root .. "/TemperedWorks/Craft/Sources.lua"))("x", CW)
local S = CW.Sources
assert(not S.HasQuestie() and #S.QuestieItem(900) == 0, "no Questie: nothing, not cached")
local npcs = { [1] = { "Vendor Bob", { [12] = { { 40, 50 }, { 41, 51 }, { 90, 90 } } }, 12, "AH" },
               [2] = { "Horde Hank", { [12] = { { 1, 1 } } }, 12, "H" }, [3] = { "Boss", { [12] = { { 5, 5 } } }, 12, "A" } }
LibQuestieDB = {
  RequireContract = function() return true end,
  Npc = { GetAll = function(id) return npcs[id] end },
  Item = { GetAll = function() return { { 1, 2 }, { 3 }, { 77 } } end },
  Quest = { GetAll = function() return { "Help Bob", { { 1 } } } end },
}
local src = S.QuestieItem(900)
assert(#src == 3, #src)                                   -- Bob (vendor), Boss (drop), the quest; Hank is Horde
assert(src[1].kind == "vendor" and src[1].npc == "Vendor Bob" and src[1].cost == 250 and src[1].map == 37)
assert(src[1].x == 41 and src[1].y == 51, "spawn nearest the centre of the spawns")
assert(src[2].kind == "vendor" or src[2].kind == "drop")
local kinds = {}; for _, e in ipairs(src) do kinds[e.kind] = (kinds[e.kind] or 0) + 1 end
assert(kinds.vendor == 1 and kinds.drop == 1 and kinds.quest == 1, "one each")
-- full vendor list of an item (not the 4 of QuestieItem), other faction left out
for id = 4, 14 do npcs[id] = { "Vendor " .. id, { [12] = { { id, id } } }, 12, "AH" } end
LibQuestieDB.Item.GetAll = function(id)
  if id == 901 then return { { 1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14 } } end
  return { { 1, 2 }, { 3 }, { 77 } }
end
local all = S.Vendors(901)
assert(#all == 12 and all[1].npc == "Vendor Bob" and all[1].kind == "vendor", "every vendor of the item, Horde Hank left out: " .. #all)
assert(S.Vendors(901) == all, "cached")
-- the nearest of several places: yards first, then the player's map in percent, then the list order
local PGc = loadfile(root .. "/TemperedWorks/Craft/ProfGuide.lua")
local CWg = { L = CW.L }; PGc("x", CWg)
local places = { { map = 1, x = 90, y = 90 }, { map = 2, x = 5, y = 5 }, { map = 1, x = 11, y = 10 } }
assert(CWg.ProfGuide.Closest(places, { 5000, 120, nil }, nil) == places[2], "yards when known")
assert(CWg.ProfGuide.Closest(places, nil, { map = 1, x = 10, y = 10 }) == places[3], "percent on the player's map")
assert(CWg.ProfGuide.Closest(places, nil, nil) == places[1] and CWg.ProfGuide.Closest({}, nil, nil) == nil, "list order, or nothing")
print("questie ok")

-- Trainers: shipped base, then a visit overrides it; groups resolve to NPC ids
CW.TrainerData = { spells = { [100] = { 40, 100, 1 } }, groups = { [1] = { 11, 12 } }, npcs = { [11] = { "Tom", "Alchemy Trainer" }, [12] = { "Ann", "" } }, ranks = {} }
local ti = S.TrainerInfo(100)
assert(ti.req == 40 and ti.fee == 100 and #ti.npcs == 2 and not ti.live)
assert(S.TrainerInfo(101) == nil)
CW.db.sources.trainerLive = { [100] = { req = 25, fee = 80 } }
ti = S.TrainerInfo(100)
assert(ti.req == 25 and ti.fee == 80 and ti.live and #ti.npcs == 2, "a visit wins over the Classic values")
CW.Recipes.Data = function(id) return id == 100 and {} or nil end
LibQuestieDB = nil
local ents = S.For(100)
assert(#ents == 2 and ents[1].kind == "trainer" and ents[1].cost == 80 or ents[1].cost == 100, "no Questie: shipped names, no position")
print("trainers ok")

-- Trainers placed by Questie keep their position (map, x, y)
LibQuestieDB = {
  RequireContract = function() return true end,
  Npc = { GetAll = function(id) return npcs[id] end },
  Item = { GetAll = function() return {} end }, Quest = { GetAll = function() return nil end },
  Support = { Get = function() return { private = { areaIdToUiMapId = "return { [12] = 37 }", subZoneToParentZone = "return {}" } } end },
}
CW.TrainerData.groups[1] = { 1 }
S.ResolveZone = function() return nil end -- the map must come from Questie's table, not from a name
local placed = S.For(100)
assert(#placed == 1 and placed[1].kind == "trainer" and placed[1].map == 37 and placed[1].x == 41 and placed[1].y == 51
  and placed[1].cost == 80, "trainer keeps map and position")
print("placed ok")

-- An entry known by name only (imported: zone text, no position) is placed by Questie through the NPC name
LibQuestieDB.Npc.IdsByName = function(name) return name == "Vendor Bob" and { 1 } or nil end
CW.db.sources.spell[100] = { { kind = "trainer", npc = "Vendor Bob", zone = "Elwynn Forest", manual = true },
                             { kind = "trainer", npc = "Nobody", zone = "Nowhere", manual = true } }
local named = S.For(100)
local bob, nobody
for _, e in ipairs(named) do if e.npc == "Vendor Bob" then bob = e elseif e.npc == "Nobody" then nobody = e end end
assert(bob and bob.x == 41 and bob.map == 37, "placed by name")
assert(nobody and not nobody.x, "unknown NPC stays as it is")
assert(CW.db.sources.spell[100][1].x == nil, "the saved entry is not edited")
print("by-name ok")

-- A shipped entry carries the NPC id: placed by id, shown in the client's language, and not listed twice next to Questie's own
S.Setup = S.Setup
CW.db.sources.spell[100] = nil
CW.RecipeSourcesSeed = { spell = { [100] = { { kind = "trainer", npc = "Vendor Bob (English)", id = 1, origin = "wowhead_ext" } } } }
local byid = S.For(100)
local nbob = 0
for _, e in ipairs(byid) do if e.id == 1 or e.npc == "Vendor Bob" then nbob = nbob + 1; assert(e.x == 41 and e.map == 37, "placed by id"); assert(e.npc == "Vendor Bob", "client-language name") end end
assert(nbob >= 1 and #byid == 1, "no duplicate for the same NPC: " .. #byid)
CW.RecipeSourcesSeed = nil
print("by-id ok")

-- verified / unconfirmed: what the player saw is verified, shipped and Questie entries are not confirmed, older entries say nothing
assert(S.Verification({ confirmed = true, origin = "wowhead_ext" }) == "verified" and S.Verification({ origin = "questie" }) == "unconfirmed"
  and S.Verification({ kind = "trainer" }) == nil)
CW.db.sources = { item = {}, spell = {} }
assert(S.Record("spell", 777, { kind = "trainer", npc = "Seen Sam" }))
local rec = CW.db.sources.spell[777][1]
assert(rec.origin == "ingame" and rec.confirmed == true and S.Verification(rec) == "verified")
local exported = S.Export()
assert(exported:find('npc = "Seen Sam"', 1, true) and exported:find("confirmed = true", 1, true) and exported:find('origin = "ingame"', 1, true), "flags survive an export")
print("verified ok")

-- scanner: the NPC / object id comes from the GUID, plus the build and the time (what the Data Hub needs)
strsplit = strsplit or function(sep, str) local out = {}; for part in (str .. sep):gmatch("(.-)" .. sep) do out[#out + 1] = part end; return unpack(out) end
time = time or os.time
GetBuildInfo = function() return "1.60.1", "71091" end
CW.db.sources = { item = {}, spell = {} }
CW.RecipeItems = { [900] = {}, [901] = {} }
UnitExists = function(u) return u == "target" end; UnitName = function() return "Boar" end
UnitGUID = function() return "Creature-0-1-1-1-2640-0000ABCD" end
GetNumLootItems = function() return 2 end
GetLootSlotLink = function(i) return "|cff|Hitem:" .. (899 + i) .. ":0|h[x]|h|r" end
GetLootSourceInfo = function(i) return i == 1 and "Creature-0-1-1-1-2640-0000ABCD" or "GameObject-0-1-1-1-55-0000ABCD", 1 end
assert(S.ScanLoot() == 2)
local d1, d2 = CW.db.sources.item[900][1], CW.db.sources.item[901][1]
assert(d1.id == 2640 and d1.obj == nil and d2.obj == 55 and d2.id == nil, "creature id / object id from the loot source")
assert(d1.build == "1.60.1.71091" and d1.origin == "ingame" and d1.confirmed == true and d1.at ~= nil)
-- an entry saved before 1.68 (no id, no origin) is upgraded when the player sees it again
CW.db.sources.item[902] = { { kind = "vendor", npc = "Old Vendor" } }
assert(S.Record("item", 902, { kind = "vendor", npc = "Old Vendor", id = 77 }) == false)
local up = CW.db.sources.item[902][1]
assert(up.id == 77 and up.origin == "ingame" and up.confirmed == true and up.build == "1.60.1.71091", "old entry upgraded")
-- the modern client has no GetMerchantItemInfo: the price comes from C_MerchantFrame.GetItemInfo (this used to raise an error)
GetMerchantItemInfo = nil
C_MerchantFrame = { GetItemInfo = function() return { price = 4200 } end }
CW.RecipeItems[903] = {}
GetMerchantNumItems = function() return 1 end
GetMerchantItemLink = function() return "|cff|Hitem:903:0|h[x]|h|r" end
assert(S.ScanMerchant() == 1)
local mv = CW.db.sources.item[903][1]
assert(mv.kind == "vendor" and mv.cost == 4200 and mv.id == 2640 and mv.npc == "Boar", "vendor recorded without GetMerchantItemInfo")
-- the same vendor from the shipped seed and from the player's own scan is listed once, with the position and the verified flag
CW.Recipes.Data = function(id) if id == 910 then return { line = 171, low = 1, ri = { 911 } } end end
CW.RecipeSourcesSeed = { item = { [911] = { { kind = "vendor", npc = "Gorhak", id = 253139, origin = "wowhead_ext" } } } }
CW.db.sources.item[911] = { { kind = "vendor", npc = "Gorhak", id = 253139, map = 1443, x = 66.2, y = 79.4, origin = "ingame", confirmed = true } }
local gor = S.For(910)
assert(#gor == 1 and gor[1].x == 66.2 and gor[1].confirmed == true, "one entry, placed and verified: " .. #gor)
CW.db.sources.item[911][2] = { kind = "vendor", npc = "Gorhak", map = 1444, x = 1, y = 2, origin = "ingame", confirmed = true } -- same name, another map: kept apart
assert(#S.For(910) == 2, "same name on another map stays separate")
CW.RecipeSourcesSeed = nil
print("scan ids ok")

-- Forever's own trainers: found by id range + trainer flag + English title, matched by profession and rank
CW.Recipes.Data = function(id) if id == 100 or id == 101 then return { line = 171, low = 150, ri = nil } end end
CW.TrainerData = { spells = { [100] = { 200, 9000, 1 } }, groups = { [1] = { 11 } }, npcs = { [11] = { "Old Master", "Master Alchemist" } }, ranks = {} }
CW.db.sources.spell = {}
npcs[250000] = { "Shurome", { [12] = { { 60, 60 } } }, 12, "AH" }
npcs[250001] = { "Journeyman Joe", { [12] = { { 10, 10 } } }, 12, "AH" }
local flags = { [250000] = 16, [250001] = 16, [5] = 16 }
local raws = { [250000] = "Master Alchemist", [250001] = "Journeyman Alchemist" }
LibQuestieDB.Npc.GetAllIds = function() return { 5, 250000, 250001 } end
LibQuestieDB.Npc.npcFlags = function(id) return flags[id] end
LibQuestieDB.Npc.GetRaw = function(id) return raws[id] end
LibQuestieDB.Npc.subName = function(id) return raws[id] end
LibQuestieDB.Enum = { npcFlags = { TRAINER = 16 } }
bit = bit or { band = function(a, b) local r, m = 0, 1 while a > 0 and b > 0 do if a % 2 == 1 and b % 2 == 1 then r = r + m end a, b, m = (a - a % 2) / 2, (b - b % 2) / 2, m * 2 end return r end }
C_Timer = { After = function(_, f) f() end }
local first = S.For(100)
local second = S.For(100)
local names2 = {}; for _, e in ipairs(second) do names2[e.npc] = e end
assert(names2["Shurome"] and names2["Shurome"].x == 60, "Forever Master Alchemist teaches what the Classic one does")
assert(not names2["Journeyman Joe"], "a Journeyman does not inherit Master recipes")
assert(second[1].npc == "Shurome", "Forever's own come first")
-- a recipe new in Forever (no shipped data): rank guessed from the yellow start (150 -> Expert and above)
local fresh = S.For(101)
local fn = {}; for _, e in ipairs(fresh) do fn[e.npc] = true end
assert(fn["Shurome"] and not fn["Journeyman Joe"], "rank from yellow start")
print("forever trainers ok")

do -- crafting time is priced: many crafts for a tiny profit lose to a few paid ones
  local th = { yellow = 1, green = 2, grey = 40 }
  local many = { id = 1, thresholds = th, cost = -2, from = 1, acquire = 0, source = "trainer" }
  local few = { id = 2, thresholds = { yellow = 35, green = 38, grey = 41 }, cost = 30, from = 1, acquire = 0, source = "trainer" }
  assert(AR.Solve({ many, few }, 30, {}).steps[1].id == 1, "without time pricing the profit recipe wins")
  assert(AR.Solve({ many, few }, 30, { craftTimeValue = 50 }).steps[1].crafts <= 10, "priced craft time cuts the long grind")
  assert(AR.Solve({ many, few }, 30, {}).steps[1].crafts > 40, "the grind is whole without it")
  assert(AR.Solve({ few }, 30, {}).craftSecs > 0, "craft time reported")
end

do -- each recipe's own cast time is priced and summed
  local th = { yellow = 35, green = 38, grey = 41 }
  local slow = { id = 1, thresholds = th, cost = 10, from = 1, acquire = 0, source = "trainer", secs = 13 }
  local fast = { id = 2, thresholds = th, cost = 12, from = 1, acquire = 0, source = "trainer", secs = 4 }
  assert(AR.Solve({ slow, fast }, 30, {}).steps[1].id == 1, "cheaper wins without time pricing")
  local r = AR.Solve({ slow, fast }, 30, { craftTimeValue = 5 })
  assert(r.steps[1].id == 2 and r.craftSecs == 29 * 4, "the slow recipe loses once its cast time is priced")
end
