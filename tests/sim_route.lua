-- Developer tool (not part of run.sh): run the automatic route offline on a real scan.
--   luajit tests/sim_route.lua <CraftersJournal.lua SavedVariables> <skill line> [target skill] [mode: trainer|items] [gross]  (net = vendor-paid resale subtracted, the default; SELLS=file of item<TAB>sell price)
-- Prices come from the "scans" of that file (minimum unit price and units listed), vendor prices from Data/ReagentSources.lua.
-- Prints one tab-separated line per step: recipe, from, to, crafts, cost, acquire, source.
local root = os.getenv("CW_ROOT") or "."
local save, key, target, only, net = arg[1], tonumber(arg[2]), tonumber(arg[3]) or 300, arg[4], arg[5] ~= "gross"
assert(save and key, "usage: sim_route.lua <savedvars> <skill line> [target] [trainer|items] [net]")

format = string.format
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }), db = { ahCut = 0.05 }, charDB = {}, Travel = { Available = function() return false end } }
for _, f in ipairs({ "Calculator", "Data/Recipes", "Data/RecipeTools", "Data/RecipeQuests", "Data/RecipeCooldowns", "Data/RecipeCastTimes", "Data/ReagentSources", "Data/Trainers",
                     "Craft/SelfCraft", "Craft/Prices", "Craft/AutoRoute" }) do
  if f == "Craft/Prices" then -- needs CW.ShoppingList and CW.Recipes first (below)
  else assert(loadfile(root .. "/TemperedWorks/" .. f .. ".lua"))("x", CW) end
  if f == "Data/Trainers" then
    local env = {}
    assert(setfenv(loadfile(save), env))()
    local scans = env.CraftersJournalDB.scans
    local house = scans["gm15-Alliance"] or select(2, next(scans))
    local items = house.items
    local SL = {}
    function SL.HasPrices() return true end
    function SL.GetAHPrice(i) local e = items[i]; return e and e.minUnit end
    function SL.GetVendorPrice(i) local e = CW.ReagentSources[i]; return e and e.p end
    function SL.GetBuyPrice(i) local a, v = SL.GetAHPrice(i), SL.GetVendorPrice(i); if a and v then return math.min(a, v) end return a or v end
    function SL.GetSupply(i) local e = items[i]; return e and e.quantity end
    local sells = {}
    for line in io.lines(os.getenv("SELLS") or "/dev/null") do local i, v = line:match("^(%d+)\t(%d+)"); if i then sells[tonumber(i)] = tonumber(v) end end
    function SL.GetVendorSellPrice(i) return sells[i] end
    function SL.GetAHCut() return 0.05 end
    function SL.GetSaleValue(i) local a = SL.GetAHPrice(i); if a then return a * 0.95, "auction" end end
    CW.ShoppingList = SL
    local index
    CW.Recipes = {
      Data = function(id) if not index then index = {}; for _, recs in pairs(CW.RecipeData) do for rid, d in pairs(recs) do index[rid] = d end end end return index[id] end,
      Thresholds = function(id) local d = CW.Recipes.Data(id); if d then return { yellow = d.low, green = math.floor((d.low + d.high) / 2), grey = d.high } end end,
      Reagents = function(id) local out = {}; for _, r in ipairs(CW.Recipes.Data(id).r or {}) do out[#out + 1] = { itemID = r[1], qty = r[2] } end return out end,
      Output = function(id) local d = CW.Recipes.Data(id); return d.out, d.qty or 1, d.qty or 1 end,
    }
    CW.RouteManager = { GetCachedRecipes = function() return nil end }
    CW.Sources = {
      QuestieItem = function() return {} end, NpcPlace = function() return nil end,
      TrainerInfo = function(id)
        local base = CW.TrainerData and CW.TrainerData.spells[id]
        if base then return { req = base[1], fee = base[2], npcs = CW.TrainerData.groups[base[3]] or {} } end
      end,
    }
    UnitLevel = function() return 40 end
    UnitFactionGroup = function() return "Alliance" end
    assert(loadfile(root .. "/TemperedWorks/Craft/Prices.lua"))("x", CW)
  end
end

local AR = CW.AutoRoute
if os.getenv("NOGREEN") then CW.db.autoNoGreen = true end
if os.getenv("CRAFTGPH") then CW.db.craftGoldPerHour = tonumber(os.getenv("CRAFTGPH")) end
if os.getenv("NOLADDER") then CW.db.autoLadder = false end
AR.TARGET = target
if os.getenv("SHOW") then -- candidates of the listed recipes: SHOW=7630,6686
  local want = {}
  for id in os.getenv("SHOW"):gmatch("%d+") do want[tonumber(id)] = true end
  for _, c in ipairs(AR.Candidates(key, { items = true, lead = 0.5, net = net })) do
    if want[c.id] then
      local t = c.thresholds
      print(format("cand %d yellow %d green %d grey %d from %d cost/craft %.0f acquire %.0f sale %.0f source %s%s", c.id, t.yellow, t.green, t.grey, c.from, c.cost, c.acquire, c.sale or 0, c.source, c.unsure and " unsure" or ""))
    end
  end
end
local res = AR.Analyze(key, net)
for _, mode in ipairs({ "trainer", "items" }) do
  if not only or only == mode then
    local r = res[mode]
    print("## " .. mode .. (r and "" or (" ERR " .. tostring(res[mode .. "Err"] and res[mode .. "Err"][1]))))
    if r then
      for _, s in ipairs(r.steps) do
        print(format("%d\t%d\t%d\t%d\t%.0f\t%.0f\t%s", s.id, s.from, s.to, s.crafts, s.cost, s.acquire or 0, s.source or ""))
      end
      print(format("## craft %.0f acquire %.0f tools %.0f sale %.0f total %.0f", r.craftCost, r.acquireCost, r.toolsCost or 0, r.saleTotal or 0, r.total))
    end
  end
end
