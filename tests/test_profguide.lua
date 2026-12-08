local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Craft/SelfCraft.lua"))("x", CW)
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
assert(kinds() == "LEARN,BUY,GATHER,CRAFT,BUY,LEARN,BUY,CRAFT,CRAFT", kinds())   -- 12 is already known: no LEARN, and has no reagents here
assert(built[1].r == 10 and built[1].n[2] == 4 and built[1].c == 1, "trainer learn keeps the NPC ids")
assert(built[2].i == 100 and built[2].q == 39 and built[2].n[1] == 1, "BUY: crafts x quantity, vendor ids: " .. tostring(built[2].q))
assert(built[3].i == 101 and built[3].q == 78 and built[3].o[1] == 9, "GATHER: x2 per craft")
assert(built[4].t == "CRAFT" and built[4].r == 10 and built[4].u == 20 and built[4].c == 2, "a craft carries the lowest confidence of its reagents")
assert(built[5].t == "BUY" and built[5].i == 900 and built[5].n[1] == 7 and built[6].t == "LEARN" and built[6].r == 11 and built[6].n == nil, "a recipe item is bought, then used")
assert(built[7].c == 0 and built[8].c == 0, "a reagent with no known source is flagged unknown (confidence 0)")
assert(built[7].t == "BUY" and built[7].ah == true and built[7].n == nil, "no gathering: a reagent with no source is bought at the auction house")
assert(PG.Describe(built[7], {}) == "Buy 40 x item 102 at the auction house" or PG.Describe(built[7], {}):find("at the auction house"), PG.Describe(built[7], {}))
assert(PG.IconFor(built[7]) == "coin_gold" and PG.IconFor(built[2]) == "micro_store", "an auction house purchase has its own icon")
assert(#PG.Targets(built[7], nil) == 0, "no NPC to walk to")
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
-- Self-made materials (a tailor makes its own bolts of cloth): the cheaper of buying and making, and nothing bought twice
local SC = CW.SelfCraft
local recs = {
  [1] = { low = 1, r = { { 10, 2 } }, out = 100, qty = 1 },              -- bolt = 2 cloth
  [2] = { low = 1, r = { { 100, 2 }, { 11, 1 } }, out = 200 },           -- bag = 2 bolts + thread
  [3] = { low = 1, r = { { 100, 1 } }, out = 300, ri = { 9 } },          -- needs a recipe item: never a maker
  [4] = { low = 1, r = { { 100, 1 } }, out = 400 },
}
local mk = SC.Makers(recs, { [4] = true })
assert(mk[100] and mk[100].id == 1 and mk[100].qty == 1 and not mk[300] and not mk[400], "makers: no recipe-item recipes, no excluded ones")
local prices = { [10] = 100, [100] = 500, [11] = 50 }
local ctx = { recs = recs, makers = mk, price = function(i) return prices[i] end }
local bag = SC.CraftCost(2, ctx)
assert(bag.cost == 2 * 200 + 50 and bag.missing == 0 and bag.via[100].recipe == 1, "making the bolts (200 each) beats buying them (500): " .. bag.cost)
prices[100] = 150
assert(SC.CraftCost(2, ctx).cost == 2 * 150 + 50 and next(SC.CraftCost(2, ctx).via) == nil, "buying wins when the bolt is cheaper than its cloth")
prices[100], prices[10] = nil, nil
assert(SC.CraftCost(2, ctx).missing == 1, "no price for the bolt nor its cloth: one material missing")
local loopRecs = { [1] = { low = 1, r = { { 6, 1 } }, out = 5 }, [2] = { low = 1, r = { { 5, 1 } }, out = 6 } }
local lc = SC.CraftCost(1, { recs = loopRecs, makers = SC.Makers(loopRecs), price = function() return nil end })
assert(lc.missing == 1, "two recipes that make each other's material do not loop forever")
assert(SC.Used(recs)[100] and SC.Used(recs)[10] and not SC.Used(recs)[200])

local grecs = {
  [1] = { r = { { 10, 2 } }, out = 100, qty = 1 },
  [2] = { r = { { 100, 2 }, { 11, 1 } }, out = 200 },
}
local genv = {
  thresholds = function() return { yellow = 100, green = 110, grey = 120 } end,   -- orange all along: one craft per point
  chance = function() return 1 end,
  recipe = function(id) return grecs[id] end,
  known = function() return false end,
  learn = function() return { kind = "trainer", n = { 3 }, c = 1 } end,
  reagent = function(item) return { kind = "BUY", n = { 1 }, c = 2 } end,
  maker = function(item) if item == 100 then return { id = 1, qty = 1 } end end,
}
local g = PG.Build({ startSkill = 1, steps = { { id = 1, to = 11 }, { id = 2, to = 16 }, { id = 2, to = 21 } } }, genv)
local seq = {}; for _, st in ipairs(g) do seq[#seq + 1] = st.t .. (st.i and (":" .. st.i) or "") end
-- 10 bolts crafted while levelling (step 1); bags 1-5 eat 10 of them (no purchase); bags 6-10 need 10 more: made, not bought
assert(table.concat(seq, " ") == "LEARN BUY:10 CRAFT LEARN BUY:11 CRAFT BUY:10 MAKE:100 BUY:11 CRAFT", table.concat(seq, " "))
local make = g[8]
assert(make.t == "MAKE" and make.r == 1 and make.b == 10 and make.q == 10, "make the missing bolts")
assert(g[7].i == 10 and g[7].q == 20 and g[7].b == nil, "cloth for those bolts: 2 per bolt")
assert(g[5].i == 11 and g[5].q == 5, "thread for the first five bags")
assert(PG.Describe(make, { recipe = function() return "Bolt" end, item = function() return "Cloth bolt" end }) == "Make 10 x Cloth bolt (Bolt)")
assert(PG.StepDone(make, { count = function() return 10 end, skill = function() return 0 end, knows = function() return false end }, 1))
-- Allocate: what the route crafts earlier covers later needs; the rest is made (not bought) when that is cheaper
local arecs = {
  [1] = { { itemID = 10, qty = 2 } },                          -- bolt = 2 cloth
  [2] = { { itemID = 100, qty = 2 }, { itemID = 11, qty = 1 } }, -- bag = 2 bolts + thread
}
local aenv = { reagents = function(id) return arecs[id] end,
               output = function(id) if id == 1 then return 100, 1 end if id == 2 then return 200, 1 end end,
               maker = function(item) if item == 100 then return { id = 1, qty = 1 } end end }
local route = { { recipe = 1, crafts = 10 }, { recipe = 2, crafts = 5 }, { recipe = 2, crafts = 5 } }
local gr, outs, mks = SC.Allocate(route, aenv)
assert(gr[10] == 40 and gr[11] == 10 and gr[100] == nil, "cloth for the 10 bolts levelled on and the 10 made later; no bolt bought: " .. tostring(gr[10]))
assert(mks[100].recipe == 1 and mks[100].crafts == 10, "the 10 bolts missing for the last bags are made")
assert(outs[100] == nil and outs[200] == 10, "outputs: the bags; the bolts were all used by the route")
aenv.maker = function() return nil end                          -- bolts cheaper to buy: the old behaviour, minus what the route made
gr, outs, mks = SC.Allocate(route, aenv)
assert(gr[100] == 10 and gr[10] == 20 and next(mks) == nil, "bought: 10 bolts (the other 10 came from the route's own crafts)")
aenv.maker = function(item) if item == 100 then return { id = 1, qty = 1 } end end
gr, outs, mks = SC.Allocate({ { recipe = 2, crafts = 3 } }, aenv)
assert(gr[10] == 12 and gr[11] == 3 and mks[100].crafts == 6, "a route that never crafts bolts still makes the ones it needs")
-- resale: the bolts the route goes on to use are not "for sale"; only what is left over is
aenv.maker = function() return nil end
gr, outs = SC.Allocate({ { recipe = 1, crafts = 10 }, { recipe = 2, crafts = 3 } }, aenv)   -- 10 bolts, 6 used by the bags, 4 left; 3 bags
assert(outs[100] == 4 and outs[200] == 3, "resale counts the 4 bolts left, not the 6 used: " .. tostring(outs[100]))
gr, outs = SC.Allocate({ { recipe = 1, crafts = 10 }, { recipe = 2, crafts = 5 } }, aenv)   -- exactly used up
assert(outs[100] == nil and outs[200] == 5, "no resale for bolts that are all used")
-- step icons (our own artwork) and quest learning
assert(PG.IconFor({ t = "LEARN" }) == "micro_book" and PG.IconFor({ t = "BUY" }) == "micro_store" and PG.IconFor({ t = "GATHER" }) == "bag"
  and PG.IconFor({ t = "MAKE" }) == "gear" and PG.IconFor({ t = "CRAFT" }) == "micro_prof" and PG.IconFor({ t = "SELL" }) == "coin_gold")
assert(PG.IconFor({ t = "LEARN", qn = "A Quest" }) == "micro_quest" and PG.IconFor({ t = "???" }) == "list")
local qenv = { thresholds = genv.thresholds, chance = genv.chance, recipe = genv.recipe, known = function() return false end,
               learn = function() return { kind = "quest", qn = "Dadanga is Hungry!", c = 2 } end, reagent = genv.reagent, maker = function() end }
local qs = PG.Build({ startSkill = 1, steps = { { id = 2, to = 3 } } }, qenv)
assert(qs[1].t == "LEARN" and qs[1].qn == "Dadanga is Hungry!" and qs[1].n == nil)
assert(PG.Describe(qs[1], {}) == "Learn recipe 2 (quest: Dadanga is Hungry!)")
-- a position we cannot mark is not a target
assert(PG.Nearest({ 1 }, function() return { map = 5 } end, nil) == nil, "an NPC without coordinates cannot be marked")

-- ranks: a step past the skill cap gets a RANK step first, split where the skill asks for it
do
  local renv = setmetatable({ ranks = function() return { [2] = { fee = 450, skill = 50, level = 10 }, [3] = { fee = 4500, skill = 125, level = 20 } } end,
                              cap = function() return 75 end }, { __index = env })
  local function seq(b) local k = {}; for _, st in ipairs(b) do k[#k + 1] = st.t == "CRAFT" and ("C" .. st.u) or st.t == "RANK" and ("R" .. st.cap) or nil end; return table.concat(k, ",") end
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 60 }, { id = 12, to = 90 } } }, renv)) == "C60,R150,C90", seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 60 }, { id = 12, to = 90 } } }, renv)))
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 40 }, { id = 12, to = 90 } } }, renv)) == "C40,C50,R150,C90", "split where the rank can be learned")
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 70 } } }, renv)) == "C70", "under the cap: nothing to train")
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 200 } } }, renv)) == "C50,R150,C125,R225,C200", seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 200 } } }, renv)))
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 100 } } }, setmetatable({ cap = function() return 150 end }, { __index = renv }))) == "C100", "already trained")
  assert(seq(PG.Build({ startSkill = 1, steps = { { id = 12, to = 100 } } }, env)) == "C100", "no rank data: no RANK step")
  local rank = PG.Build({ startSkill = 1, steps = { { id = 12, to = 60 }, { id = 12, to = 90 } } }, renv)[2]
  assert(rank.t == "RANK" and rank.fee == 450 and rank.lvl == 10 and rank.k == 2 and rank.cap == 150)
  assert(PG.StepDone(rank, { cap = function() return 150 end }, 171) and not PG.StepDone(rank, { cap = function() return 75 end }, 171))
  assert(PG.Describe(rank, {}) == "Train the next rank: skill cap 150")
end


-- click on the card: what a step does from what is open
do
  local A = PG.Action
  local function kind(step, ctx) return A(step, ctx).kind end
  assert(kind({ t = "CRAFT", r = 1, u = 50 }, { profession = true }) == "craft" and kind({ t = "CRAFT", r = 1, u = 50 }, {}) == "open")
  assert(kind({ t = "MAKE", r = 1, i = 2, q = 5, b = 5 }, { profession = true }) == "craft")
  assert(kind({ t = "BUY", i = 5, q = 3, ah = true }, { auction = true }) == "auction" and kind({ t = "BUY", i = 5, q = 3, ah = true }, {}) == "ah-closed")
  assert(kind({ t = "BUY", i = 5, q = 3, n = { 7 } }, { merchant = true }) == "merchant" and kind({ t = "BUY", i = 5, q = 3, n = { 7 } }, {}) == "go")
  assert(kind({ t = "LEARN", r = 1, n = { 7 } }, { trainer = true }) == "trainer" and kind({ t = "LEARN", r = 1, n = { 7 } }, {}) == "go")
  assert(kind({ t = "LEARN", r = 1, i = 900 }, { has = function(i) return i == 900 end }) == "use", "the recipe item is in the bags: use it")
  assert(kind({ t = "LEARN", r = 1, i = 900 }, { has = function() return false end }) == "go")
  assert(kind({ t = "RANK", k = 2, cap = 150 }, { trainer = true }) == "trainer" and kind({ t = "RANK", k = 2, cap = 150 }, {}) == "go")
  assert(kind(nil, {}) == "none" and kind({ t = "GATHER", i = 1, q = 1 }, {}) == "go")
  -- the LEARN step of a pattern recipe carries the item
  local b = PG.Build({ startSkill = 1, steps = { { id = 11, to = 40 } } }, env)
  local learn; for _, st in ipairs(b) do if st.t == "LEARN" then learn = st end end
  assert(learn and learn.i == 900, "LEARN keeps the recipe item")
end


-- purchases on their way by mail
do
  local bags = { [5] = 10, [6] = 0 }
  local have = function(i) return bags[i] or 0 end
  local list = { { item = 5, n = 20, base = 10, t = 1000 }, { item = 6, n = 4, base = 0, t = 1000 } }
  assert(PG.OnWay(list, 5, 1100, have) == 20 and PG.OnWay(list, 6, 1100, have) == 4, "bought, not yet arrived: credit")
  bags[5] = 25   -- 15 of the 20 arrived
  assert(PG.OnWay(list, 5, 1200, have) == 5, "what arrived leaves the credit")
  bags[5] = 30
  assert(PG.OnWay(list, 5, 1300, have) == 0 and #list == 1, "all arrived: the entry goes")
  bags[6] = 0; assert(PG.OnWay(list, 6, 1000 + 86401, have) == 0 and #list == 0, "expired")
  local spent = { { item = 5, n = 10, base = 10, t = 0 } }
  bags[5] = 4    -- you used some of your stock after buying
  assert(PG.OnWay(spent, 5, 10, have) == 10 and spent[1].base == 4, "using stock does not eat the credit")
end


-- buying modes and the mail step
do
  local function buy(i, q, ah) return { t = "BUY", i = i, q = q, ah = ah, m = true, c = 2, n = not ah and { 7 } or nil } end
  local steps = {
    { t = "RANK", k = 2, cap = 150 },                              -- (stage 1 starts before it: the first group has no RANK)
    buy(1, 10, true), buy(2, 4, true), { t = "CRAFT", r = 10, u = 30 },
    buy(1, 6, true), buy(3, 2), { t = "CRAFT", r = 11, u = 60 },
    { t = "RANK", k = 3, cap = 225 },
    buy(1, 5, true), { t = "CRAFT", r = 12, u = 90 },
  }
  local function seq(list) local k = {}; for _, st in ipairs(list) do k[#k + 1] = st.t == "BUY" and ("B" .. st.i .. "x" .. st.q .. (st.ah and "a" or "v")) or st.t == "MAIL" and "M" or st.t == "BANK" and "K" or st.t == "RANK" and ("R" .. st.cap) or ("C" .. st.u) end return table.concat(k, " ") end
  assert(seq(PG.Group(steps, "step")) == "R150 B1x10a B2x4a M K C30 B1x6a B3x2v M K C60 R225 B1x5a M K C90", seq(PG.Group(steps, "step")))
  assert(seq(PG.Group(steps, "stage")) == "R150 B1x16a B2x4a B3x2v M K C30 C60 R225 B1x5a M K C90", seq(PG.Group(steps, "stage")))
  assert(seq(PG.Group(steps, "route")) == "B1x21a B2x4a B3x2v M K R150 C30 C60 R225 C90", seq(PG.Group(steps, "route")))
  assert(seq(PG.Group(steps, nil)) == seq(PG.Group(steps, "step")), "no mode: step")
  local grouped = PG.Group(steps, "stage")
  assert(grouped[2].m and grouped[2].c == 2, "a merged step keeps the lowest confidence")
  local mail, bank = grouped[5], grouped[6]
  assert(mail.t == "MAIL" and #mail.items == 2 and mail.items[1].i == 1 and mail.items[1].q == 16, "the mail step lists what was bought at the auction house")
  local held = { [1] = 5, [2] = 4 }
  local ctx = { bags = function(i) return held[i] or 0 end }
  assert(not PG.StepDone(mail, ctx, 1), "the items are still in the mail")
  held[1] = 16
  assert(PG.StepDone(mail, ctx, 1) and not PG.StepDone(mail, {}, 1), "done once they are in the bags")
  assert(PG.Describe(mail, { item = function(i) return "Thing" .. i end }) == "Collect your mail: 16 x Thing1, 4 x Thing2")
  assert(PG.IconFor(mail) == "mail" and PG.Action(mail, { mail = true }).kind == "mail" and PG.Action(mail, {}).kind == "go")
  assert(#PG.Group({}, "stage") == 0, "an empty guide stays empty")
  -- BANK: one per run of purchases, with every item of the run
  assert(bank.t == "BANK" and #bank.items == 3 and bank.items[3].i == 3 and bank.items[3].q == 2)
  local bagsHeld, bankHeld = { [1] = 5, [2] = 4, [3] = 2 }, { [1] = 11 }
  local bctx = { bags = function(i) return bagsHeld[i] or 0 end }
  assert(not PG.StepDone(bank, bctx, 1), "item 1 is short in the bags")
  bagsHeld[1] = 16; assert(PG.StepDone(bank, bctx, 1) and not PG.StepDone(bank, {}, 1))
  bagsHeld[1] = 5
  local take, short = PG.BankPlan(bank, bctx.bags, function(i) return bankHeld[i] or 0 end)
  assert(#take == 1 and take[1].i == 1 and take[1].n == 11 and not short, "take what the bank holds up to the need")
  bankHeld[1] = 4
  take, short = PG.BankPlan(bank, bctx.bags, function(i) return bankHeld[i] or 0 end)
  assert(take[1].n == 4 and short, "the bank holds too little: the rest has to be got elsewhere")
  local nm = { item = function(i) return "Thing" .. i end, bags = bctx.bags, bank = function(i) return bankHeld[i] or 0 end }
  assert(PG.Describe(bank, nm) == "Take from the bank: 4 x Thing1", PG.Describe(bank, nm))
  nm.bank = function() return 0 end
  assert(PG.Describe(bank, nm) == "Get the items in your bags: 16 x Thing1, 4 x Thing2, 2 x Thing3", PG.Describe(bank, nm))
  assert(PG.Describe(bank, { item = nm.item }):find("Take from the bank"), "without counts: the whole list")
  assert(PG.IconFor(bank) == "bag" and PG.Action(bank, { bank = true }).kind == "bank" and PG.Action(bank, {}).kind == "bank-closed")
  -- MAIL is done once nothing is on its way, whatever sits in the bank
  assert(PG.StepDone(mail, { onWay = function() return 0 end, bags = function() return 0 end }, 1), "nothing on its way")
  assert(not PG.StepDone(mail, { onWay = function(i) return i == 2 and 3 or 0 end }, 1), "something still on its way")
end

print("profguide ok")
