-- Learning list of a route: ranks, trainer recipes, patterns, quests; each recipe once, done steps skipped, total priced.
format = string.format
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }), db = {} }
local root = (os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/"
for _, f in ipairs({ "Calculator", "Craft/SelfCraft", "Craft/AutoRoute", "Craft/Learning" }) do assert(loadfile(root .. f .. ".lua"))("x", CW) end
CW.Travel = { Available = function() return false end }
CW.RecipeData = { [171] = {
  [1] = { low = 1, high = 30, r = {} },                                   -- basic: known from the start (yellow under 50, no trainer)
  [2] = { low = 70, high = 120, r = {} },                                 -- trainer recipe
  [3] = { low = 80, high = 130, r = {}, ri = { 900 } },                   -- pattern
  [4] = { low = 60, high = 100, r = {} },                                 -- quest
  [5] = { low = 90, high = 140, r = {} },                                 -- learned already
} }
CW.RecipeItems = { [900] = { buy = 700 } }
CW.RecipeQuests = { [4] = { { q = 1, name = "Q", races = 255, lvl = 40 } } }
CW.TrainerData = { ranks = { [171] = { [2] = { 450, 50, 10 }, [3] = { 5000, 125, 20 } } }, spells = { [2] = { 70, 900 } }, groups = {} }
CW.Sources = { TrainerInfo = function(id) local b = CW.TrainerData.spells[id]; if b then return { req = b[1], fee = b[2], npcs = {} } end end }
CW.Recipes = { Thresholds = function(id) local d = CW.RecipeData[171][id]; return { yellow = d.low, green = math.floor((d.low + d.high) / 2), grey = d.high } end }
CW.ShoppingList = { GetBuyPrice = function(i) return i == 900 and 650 or nil end }
local max, known = 75, { [5] = true }
CW.RouteManager = {
  GetCachedRecipes = function() local out = {}; for id in pairs(known) do out[#out + 1] = { id = id, learned = true } end return out end,
  GetProfession = function() return { max = max } end,
}
local function step(id, from, to, status) return { recipeID = id, fromSkill = from, targetSkill = to, status = status or "pending" } end
local steps = { step(1, 1, 50), step(2, 50, 90), step(3, 90, 130), step(2, 130, 140), step(4, 140, 160), step(5, 160, 200) }
local r = CW.Learning.For(171, steps)
local function kinds(i) local k = {}; for _, e in ipairs(r.before[i]) do k[#k + 1] = e.kind end return table.concat(k, ",") end
assert(kinds(1) == "", "a basic recipe asks for nothing: " .. kinds(1))
assert(kinds(2) == "rank,trainer", "step 2 crosses the cap of 75, then its trainer recipe: " .. kinds(2))
assert(r.before[2][1].cap == 150 and r.before[2][1].cost == 450 and r.before[2][2].cost == 900)
assert(kinds(3) == "item" and r.before[3][1].cost == 650 and r.before[3][1].item == 900, "the cheaper of auction and recipe price")
assert(kinds(4) == "", "a recipe is learned once")
assert(kinds(5) == "rank,quest" or kinds(5) == "quest", "step 5: " .. kinds(5))
assert(kinds(6) == "", "learned already")
-- the rank before step 5: cap is 150 after step 2, step 5 goes to 160 -> rank 3
assert(kinds(5) == "rank,quest")
assert(r.total == 450 + 900 + 650 + 5000, r.total)
assert(r.unpriced == 0)
-- a done step asks for nothing and a profession already at 150 needs no first rank
max = 150
local r2 = CW.Learning.For(171, { step(2, 50, 90, "done"), step(3, 90, 130) })
assert(#r2.before[1] == 0 and #r2.before[2] == 1 and r2.total == 650)
-- a pattern with no price is counted as unpriced
CW.RecipeItems[900] = {}; CW.ShoppingList.GetBuyPrice = function() return nil end
local r3 = CW.Learning.For(171, { step(3, 90, 130) })
assert(r3.unpriced == 1 and r3.total == 0)
print("learning ok")
