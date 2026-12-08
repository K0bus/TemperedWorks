local ADDON_NAME, CW = ...

-- Auto route: the cheapest chain of recipes from skill 1 to 300, from the static recipe data and Auctionator prices.
-- Solve() is pure (unit tested); Candidates() reads the game data; Analyze() runs both recipe sets for the dialog.
local AR = {}
CW.AutoRoute = AR

local pairs, ipairs, math_max, math_min, math_huge = pairs, ipairs, math.max, math.min, math.huge

AR.TARGET = 300
-- shortcut: Data/Trainers.lua covers ~80% of the trainer recipes; for the rest (new in Forever) the requirement is
-- assumed to be half the yellow-to-grey span before the yellow start (right for ~80% of the recipe items, whose real
-- requirement is known).
local function trainerFrom(th, lead) return math_max(1, th.yellow - math.floor((th.grey - th.yellow) * lead)) end
local BASIC_MAX_YELLOW = 50 -- no trainer data and yellow this low: known from the start (as the game gives them)
local LEADS = { 0.5, 1, 1.5, 2 } -- Analyze() widens the estimate until a route exists
local STEP_PENALTY = 1 -- copper per step: of equal cost, fewer steps
-- Bad luck counted in the green band: expected crafts (1/p) plus GREEN_RISK standard deviations (sqrt(1-p)/p). Not calibrated in game.
-- noGreen ("avoid green recipes") makes it so heavy that an orange or yellow recipe wins whenever there is one.
local GREEN_RISK, NO_GREEN_RISK = 0.5, 20
-- A recipe used for 3 points or fewer between two stretches of another recipe is folded into it when that costs under 50 copper or 2 %.
local ZIGZAG_STEPS, ZIGZAG_MIN, ZIGZAG_PCT = 3, 50, 0.02
local CRAFT_SECS = 4 -- one craft's time when Data/RecipeCastTimes has none; the click and the queue add CRAFT_LAG to the cast
local CRAFT_LAG = 1
AR.CRAFT_SECS = CRAFT_SECS
local PROFIT_CRAFTS, CRAFT_COST = 5, 5 -- see Solve: profit counted in full up to 5 crafts per point, 5 copper per extra craft
-- Buying a lot moves the price: Auctionator keeps one price per item, so the ladder is modelled. The price climbs linearly from the
-- listed price to (1 + LADDER_SLOPE) times it over the units listed at the last scan, and what you need beyond that costs
-- (1 + LADDER_SLOPE) * LADDER_OVER times the listed price. Heuristic constants, NOT calibrated against real auction data.
local LADDER_SLOPE, LADDER_OVER = 0.5, 1.5
local MAX_ITER = 3 -- search passes: tools already paid for and quantity prices settle in two or three
-- shortcut: a reagent with no auction price (never listed, or no vendor price) is charged this much (copper) instead of
-- dropping the whole recipe, which left holes in the route; such steps are flagged. Replace with a vendor-price table.
local MISSING_COST = 20000
-- shortcut: static list of the classic recipes with a shared cooldown (transmutes, Arcanite, Mooncloth, Elementium):
-- a route cannot repeat them. Forever may add more; extend here (spell ids).
AR.COOLDOWN = {
    [11479] = true, [11480] = true, [17187] = true, [17559] = true, [17560] = true, [17561] = true, [17562] = true,
    [17563] = true, [17564] = true, [17565] = true, [17566] = true, [18560] = true, [22967] = true,
}

--- candidates = { { id, from, thresholds = {yellow, green, grey}, cost (copper per craft: materials, minus the sale
--- value when the caller asked for net costs, so it can then be negative), sale (copper per craft, informational),
--- acquire (copper, once) } }
--- @return table { steps = { {id, from, to, crafts, cost} }, craftCost, acquireCost, total }
--- or nil, "gap", highestReachableSkill
function AR.Solve(candidates, target, opts)
    target = target or AR.TARGET
    opts = opts or {}
    local C = CW.Calculator
    local risk = opts.noGreen and NO_GREEN_RISK or GREEN_RISK
    local timeValue = opts.timeValue or 0 -- copper per second of travel (0: travel is shown, never priced)
    local craftValue = opts.craftTimeValue or 0 -- copper per second of crafting: 146 linen bags for a few coppers of profit is not a route
    local list = {}
    for _, c in ipairs(candidates) do
        local t = c.thresholds
        -- unit: expected cost per skill point (what the route shows); score: the same plus some bad luck in the green band,
        -- which is what the search minimises (buying again and again for a point that will not come is the real frustration)
        local unit, score, need, ok = {}, {}, {}, true
        local craftTime = craftValue * (c.secs or CRAFT_SECS) -- copper per craft
        for x = math_max(1, c.from), math_min(t.grey, target) - 1 do
            local p = C.GetSkillUpChance(x, t)
            if not p or p <= 0 then ok = false; break end
            -- the materials the recipe makes itself (bolts of cloth for a vest) are crafted too, and each craft of them may give a
            -- point: with g points from them per craft, a skill point needs 1 / (p (1 + g)) crafts of the recipe
            local g = 0
            for _, b in ipairs(c.bonus or {}) do g = g + b.per * (C.GetSkillUpChance(x, b.th) or 0) end
            local crafts = 1 / (p * (1 + g))
            need[x] = crafts
            unit[x] = c.cost * crafts
            score[x] = unit[x]
            if c.cost > 0 and x >= t.green and p < 1 then score[x] = c.cost * (crafts + risk * math.sqrt(1 - p) / p / (1 + g)) end
            -- a profit counts in full up to PROFIT_CRAFTS crafts per point (the market and your time are finite); beyond, each craft
            -- costs CRAFT_COST and the profit is scaled down (Crafter's Journal does the same: a recipe about to turn grey earns nothing)
            if c.cost < 0 and crafts > PROFIT_CRAFTS then score[x] = unit[x] * PROFIT_CRAFTS / crafts + CRAFT_COST * (crafts - PROFIT_CRAFTS) end
            -- an intermediate (bolt of cloth) is a craft you would make anyway to feed the recipes that use it: its time is not extra
            if not c.intermediate then score[x] = score[x] + crafts * craftTime end
        end
        if ok then
            local acquire = c.acquire + (c.travel or 0) * timeValue
            -- a tool is bought once: the ones the previous pass already put in the route (opts.paid) cost nothing here
            for cat, cost in pairs(c.tools or {}) do if not (opts.paid and opts.paid[cat]) then acquire = acquire + cost end end
            list[#list + 1] = { c = c, unit = unit, score = score, need = need, from = math_max(1, c.from), to = math_min(t.grey, target), acquire = acquire }
        end
    end

    local dp, prev = { [1] = 0 }, {}
    for s = 1, target - 1 do
        if dp[s] then
            for _, r in ipairs(list) do
                if r.from <= s and s < r.to then
                    local acc = r.acquire + STEP_PENALTY
                    for e = s + 1, r.to do
                        acc = acc + r.score[e - 1]
                        local v = dp[s] + acc
                        if not dp[e] or v < dp[e] then dp[e], prev[e] = v, { s = s, r = r } end
                    end
                end
            end
        end
    end
    if not dp[target] then
        local best = 1
        for s = 1, target do if dp[s] then best = s end end
        return nil, "gap", best
    end

    local segs, e = {}, target
    while e > 1 do
        local p = prev[e]
        table.insert(segs, 1, { r = p.r, from = p.s, to = e })
        e = p.s
    end
    AR.Smooth(segs, dp[target])

    local steps, craftCost, acquireCost, travelSecs, seen, trips, craftN = {}, 0, 0, 0, {}, {}, 0
    local toolCats, toolsCost = {}, 0
    for _, sg in ipairs(segs) do
        local c = sg.r.c
        local crafts, cost = 0, 0
        for x = sg.from, sg.to - 1 do
            crafts = crafts + sg.r.need[x]
            cost = cost + sg.r.unit[x]
        end
        craftCost = craftCost + cost
        craftN = craftN + math.ceil(crafts) * (c.secs or CRAFT_SECS)
        if not seen[c.id] then
            seen[c.id] = true
            acquireCost = acquireCost + c.acquire
            for cat, cost in pairs(c.tools or {}) do
                if toolCats[cat] == nil then toolCats[cat] = cost; toolsCost = toolsCost + cost end
            end
            -- one trip per trainer, however many of its recipes the route uses
            if c.travel and not (c.place and trips[c.place]) then
                travelSecs = travelSecs + c.travel
                if c.place then trips[c.place] = true end
            end
        end
        steps[#steps + 1] = { id = c.id, from = sg.from, to = sg.to, crafts = math.ceil(crafts), cost = cost,
                              acquire = c.acquire, source = c.source, unsure = c.unsure, missing = c.missing,
                              travel = c.travel, sale = (c.sale or 0) * math.ceil(crafts) }
    end
    local saleTotal = 0
    for _, st in ipairs(steps) do saleTotal = saleTotal + st.sale end
    return { steps = steps, craftSecs = craftN, craftCost = craftCost, acquireCost = acquireCost, travelSecs = travelSecs,
             toolCats = toolCats, toolsCost = toolsCost, total = craftCost + acquireCost + toolsCost, saleTotal = saleTotal }
end

--- Zigzag removal, in place: recipe A, then B for a few points, then A again (Bolt of Runecloth inside a headband) means nothing to the
--- player. The middle is handed back to A when A can cover it and the route gets no more than ZIGZAG_MIN / ZIGZAG_PCT dearer.
--- segs = { { r, from, to } } in order, r = a search entry ({ c, score, from, to, acquire }); total = the search cost of the route.
function AR.Smooth(segs, total)
    local allowed = math_max(ZIGZAG_MIN, ZIGZAG_PCT * math.abs(total or 0))
    for _ = 1, 4 do
        local changed = false
        for i = 2, #segs - 1 do
            local a, b, c = segs[i - 1], segs[i], segs[i + 1]
            if a.r == c.r and b.to - b.from <= ZIGZAG_STEPS and b.r ~= a.r then
                local delta, ok = 0, true
                for x = b.from, b.to - 1 do
                    local sa, sb = a.r.score[x], b.r.score[x]
                    if not sa then ok = false; break end
                    delta = delta + sa - sb
                end
                if ok then
                    local used = 0 -- B's acquisition is saved only when nothing else in the route uses B
                    for _, sg in ipairs(segs) do if sg.r == b.r then used = used + 1 end end
                    delta = delta - 2 * STEP_PENALTY - (used == 1 and b.r.acquire or 0)
                    if delta <= allowed then
                        a.to = c.to
                        table.remove(segs, i + 1)
                        table.remove(segs, i)
                        changed = true
                        break
                    end
                end
            end
        end
        if not changed then break end
    end
end

--- Skill from which a trainer (or starting) recipe can be used, where it comes from and what the trainer charges (copper).
--- Forever lowered some thresholds: never past the yellow start. `learned`: already known, so nothing to pay.
--- @return from, source, fee
function AR.TrainerFrom(id, d, th, lead, learned)
    local t = not d.ri and CW.Sources.TrainerInfo(id)
    if t then return math_max(1, math_min(t.req or 1, th.yellow)), "trainer", (not learned and t.fee) or 0 end
    if not d.ri and th.yellow <= BASIC_MAX_YELLOW then return 1, "basic", 0 end -- no trainer: a recipe known from the start
    return trainerFrom(th, lead or 0.5), "trainer", 0
end

--- Seen with a cooldown of an hour or more (Modules/CraftCooldowns records them account-wide): a route cannot repeat them, like the
--- static list. Read through the metatable so `AR.COOLDOWN[id]` stays the one test everywhere.
setmetatable(AR.COOLDOWN, { __index = function(_, id)
    if CW.RecipeCooldowns and CW.RecipeCooldowns[id] then return true end -- generated from the client's clocks (Data/RecipeCooldowns.lua)
    local seen = CW.db and CW.db.seenCooldowns
    return seen and seen[id] or nil
end })

--- Recipes of the same cooldown group (Transmute...) wait on each other: the group id of a recipe, or nil.
function AR.CooldownGroup(id)
    local c = CW.RecipeCooldowns and CW.RecipeCooldowns[id]
    return c and c.group or nil
end

--- The quest that teaches recipe `id` to this player (Data/RecipeQuests.lua): its entry, false when only the other faction's quest
--- teaches it, nil when no quest does. Race masks: 77 Alliance, 178 Horde, 0 or 255 everyone.
function AR.QuestFor(id)
    local qs = CW.RecipeQuests and CW.RecipeQuests[id]
    if not qs then return nil end
    local f = UnitFactionGroup and UnitFactionGroup("player")
    local mask = (f == "Alliance" and 77) or (f == "Horde" and 178) or nil
    for _, q in ipairs(qs) do
        if q.races == 0 or q.races == 255 or not mask or bit.band(q.races, mask) ~= 0 then return q end
    end
    return false
end

--- true when a recipe item asks for more reputation than the player has (the standing is known and too low): it cannot be bought today.
function AR.RepLocked(info)
    if not (info and info.f and info.rep) then return false end
    local have = CW.Recipes and CW.Recipes.StandingID and CW.Recipes.StandingID(info.f)
    return have ~= nil and have < info.rep + 1
end

--- Where the trainers of recipe `id` are: { { npc, id, map, x, y } } (needs Questie for positions; the shipped trainer groups give the NPCs).
function AR.TrainerPlaces(id)
    local out, info = {}, CW.Sources and CW.Sources.TrainerInfo(id)
    for _, npcID in ipairs(info and info.npcs or {}) do
        local p = CW.Sources.NpcPlace(npcID)
        if p and p.map and p.x then out[#out + 1] = p end
    end
    return out
end

--- Measure the trip to every trainer of profession `key` through Shortest Path Forever, a few per frame; done(changed) afterwards.
function AR.Warm(key, done)
    local places = {}
    for id in pairs(CW.RecipeData and CW.RecipeData[key] or {}) do
        for _, p in ipairs(AR.TrainerPlaces(id)) do places[#places + 1] = p end
    end
    CW.Travel.Warm(places, done)
end

--- Candidate recipes of profession `key`. opts.items: also recipes taught by a recipe item (vendor / loot / quest).
--- @return table, or nil, "data" | "prices"
function AR.Candidates(key, opts)
    local recs = CW.RecipeData and CW.RecipeData[key]
    if not recs then return nil, "data" end
    local SL, P, R = CW.ShoppingList, CW.Prices, CW.Recipes
    if not SL.HasPrices() then return nil, "prices" end
    local learned = {}
    for _, e in ipairs(CW.RouteManager:GetCachedRecipes(key) or {}) do if e.learned then learned[e.id] = true end end
    local level = UnitLevel and UnitLevel("player") or 60
    local out = {}
    -- materials the profession can make itself (bolts of cloth...): the cheaper of buying and making counts, and a recipe whose
    -- product is such a material is leveling you for (at most) free, since you would have to get it anyway
    local factors = opts and opts.factors
    local price = factors and function(item)
        local p = SL.GetBuyPrice(item)
        return p and p * (factors[item] or 1)
    end or SL.GetBuyPrice
    local ctx = { recs = recs, makers = CW.SelfCraft.Makers(recs, AR.COOLDOWN), price = price, ignored = P.IsIgnored }
    local used = CW.SelfCraft.Used(recs)
    for id, d in pairs(recs) do
        local th = R.Thresholds(id)
        local priced = P.Craft(id)
        if th and th.green < th.grey and priced and not AR.COOLDOWN[id] then
            local sc = CW.SelfCraft.CraftCost(id, ctx)
            -- a product the profession uses as a material is not for sale (you go on to use it): no resale credit for it, only
            -- the value of the purchase it saves
            local material = d.out and used[d.out]
            -- selling a lot of one item lowers its price (the mirror of buying a lot): only for what is sold on the auction house.
            -- `net` subtracts only what a vendor pays (the sure resale, as Crafter's Journal does); the auction value stays information
            local saleValue = priced.sale or 0
            if priced.saleSource == "auction" and d.out and opts and opts.saleFactors then saleValue = saleValue * (opts.saleFactors[d.out] or 1) end
            local bonus
            for item, v in pairs(sc.via or {}) do
                local mth, per = CW.Recipes.Thresholds(v.recipe), 0
                for _, rg in ipairs(d.r or {}) do if rg[1] == item then per = per + rg[2] end end
                if mth and per > 0 then bonus = bonus or {}; bonus[#bonus + 1] = { th = mth, per = per / (v.qty or 1) } end
            end
            local cast = CW.RecipeCastTimes and CW.RecipeCastTimes[id]
            local c = { id = id, thresholds = th, bonus = bonus, secs = cast and cast + CRAFT_LAG or nil, cost = sc.cost + sc.missing * MISSING_COST - (opts and opts.net and not material and priced.vendorSale or 0),
                        sale = material and 0 or saleValue, missing = sc.missing, acquire = 0, source = "trainer", via = sc.via }
            if material then
                local value = (price(d.out) or 0) * (d.qty or 1)
                if value > 0 then c.cost, c.intermediate = math_max(0, c.cost - value), true end
            end
            local fee
            c.from, c.source, fee = AR.TrainerFrom(id, d, th, opts and opts.lead, learned[id])
            c.acquire = fee
            if opts and opts.travel and c.source == "trainer" and not learned[id] then
                local best = CW.Travel.BestCached(AR.TrainerPlaces(id))
                if best then c.travel, c.place = best.secs, best.place.id end
            end
            local ok = true
            -- a recipe a quest teaches (no trainer, no scroll) is not a trainer recipe: only the "looted recipes" set has it,
            -- unpriced (the quest's effort is not counted); a quest of the other faction leaves it out
            local quest
            if not d.ri then quest = AR.QuestFor(id) end
            if quest ~= nil and not learned[id] then
                if quest and opts and opts.items then c.source, c.quest, c.acquire, c.unsure, c.travel, c.place = "quest", quest, 0, true, nil, nil
                else ok = false end
            end
            if d.ri then
                c.source = "item"
                if learned[id] then
                    c.acquire, c.source = 0, "learned"
                elseif opts and opts.items then
                    local best
                    for _, itemID in ipairs(d.ri) do
                        local info = CW.RecipeItems and CW.RecipeItems[itemID] or {}
                        if AR.RepLocked(info) then
                            -- more reputation than you have: it cannot be bought today (counted, so the dialog can say so)
                            if opts.stats then opts.stats.repLocked = (opts.stats.repLocked or 0) + 1 end
                        else
                            local known = SL.GetBuyPrice(itemID) -- cheaper of auction and vendor (Auctionator)
                            local price = known or info.buy or 0
                            local vendored -- a vendor sells it (Questie / seen in game): not a drop, and its price is known
                            for _, src in ipairs(CW.Sources.QuestieItem(itemID)) do if src.kind == "vendor" then vendored = true end end
                            if vendored and info.buy and info.buy > 0 then price = math_min(price, info.buy) end
                            local unsure = (not known and not vendored and info.bind == 1) or info.rep ~= nil or (info.lvl or 0) > level
                            if not best or price < best.price then
                                best = { price = price, unsure = unsure, from = info.skill }
                            end
                        end
                    end
                    if best then
                        c.acquire, c.unsure = best.price, best.unsure
                        if best.from then c.from = math_max(1, best.from) end
                    else
                        ok = false
                    end
                else
                    ok = false
                end
            end
            local cats = CW.RecipeTools and CW.RecipeTools.spell[id]
            if ok and cats then
                c.tools = {}
                for _, cat in ipairs(cats) do
                    local cost, guess = AR.ToolCost(cat)
                    c.tools[cat] = cost
                    if guess then c.unsure = true end
                end
            end
            if ok then out[#out + 1] = c end
        end
    end
    return out
end

--- Mean price multiplier for buying `n` units of an item with `supply` units listed (see LADDER_SLOPE). 1 without a supply figure.
function AR.LadderFactor(n, supply)
    if not (n and supply) or n <= 1 or supply <= 0 then return 1 end
    local inside = math_min(n, supply)
    local total = inside * (1 + LADDER_SLOPE * inside / supply / 2) + (n - inside) * (1 + LADDER_SLOPE) * LADDER_OVER
    return total / n
end

--- Price multipliers a route implies, from its total need against the units listed at the last scan:
---   buy[item]  > 1 for what it buys (direct reagents, plus the raw reagents of the materials it makes itself, one level down)
---   sale[item] < 1 for what it sells on the auction house (units crafted of each output; floor 0.3)
--- Items a vendor sells at least as cheaply are left alone, and so are products the route uses itself. Either is nil when nothing moves.
--- candOf(recipe) -> its candidate ({ via = { [item] = { recipe, qty } }, intermediate }), or nil.
function AR.LadderFactors(res, recs, candOf)
    local SL = CW.ShoppingList
    local demand, output = {}, {}
    for _, st in ipairs(res.steps) do
        local d = recs[st.id]
        local cand = candOf and candOf(st.id)
        local via = cand and cand.via
        for _, rg in ipairs(d and d.r or {}) do
            local item, q = rg[1], rg[2]
            local mk = via and via[item]
            local mkd = mk and recs[mk.recipe]
            if mkd then -- made on the way: it is the maker's reagents that are bought
                local made = math.ceil(st.crafts * q / (mk.qty or 1))
                for _, r2 in ipairs(mkd.r or {}) do demand[r2[1]] = (demand[r2[1]] or 0) + made * r2[2] end
            else
                demand[item] = (demand[item] or 0) + st.crafts * q
            end
        end
        if d and d.out and not (cand and cand.intermediate) then output[d.out] = (output[d.out] or 0) + st.crafts * (d.qty or 1) end
    end
    local buy, sale = {}, {}
    local anyBuy, anySale = false, false
    for item, n in pairs(demand) do
        local ah, vendor = SL.GetAHPrice(item), SL.GetVendorPrice(item)
        if ah and not (vendor and vendor <= ah) then
            local k = AR.LadderFactor(n, SL.GetSupply(item))
            if k > 1.02 then buy[item], anyBuy = k, true end
        end
    end
    for item, n in pairs(output) do
        local k = AR.LadderFactor(n, SL.GetSupply(item))
        if k > 1.02 then sale[item], anySale = math_max(0.3, 1 / k), true end
    end
    return anyBuy and buy or nil, anySale and sale or nil
end

--- What a tool category costs: 0 when you carry one of its items (bags and bank), else the cheapest price among them (an unpriced
--- tool costs MISSING_COST and is flagged: second result true).
function AR.ToolCost(cat)
    local items = CW.RecipeTools and CW.RecipeTools.cat[cat] or {}
    local count = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    local best
    for _, item in ipairs(items) do
        local ok, n = pcall(count or function() return 0 end, item, true)
        if ok and (n or 0) > 0 then return 0 end
        local price = CW.ShoppingList.GetBuyPrice(item)
        if price and (not best or price < best) then best = price end
    end
    if best then return best end
    return MISSING_COST, true
end

local function sameKeys(a, b)
    for k in pairs(a) do if not b[k] then return false end end
    for k in pairs(b) do if not a[k] then return false end end
    return true
end
local function closeFactors(a, b)
    a, b = a or {}, b or {}
    for k, v in pairs(a) do if math.abs(v - (b[k] or 1)) > 0.02 then return false end end
    for k, v in pairs(b) do if math.abs(v - (a[k] or 1)) > 0.02 then return false end end
    return true
end

--- One profession and recipe set: candidates + search, repeated (at most MAX_ITER times) until the tools the route buys and the
--- quantity prices it implies stop changing. copts as for Candidates, sopts as for Solve (+ ladder).
--- @return result, or nil, "data" | "prices" | "gap", highestReachableSkill
function AR.Search(key, copts, sopts)
    local recs = CW.RecipeData and CW.RecipeData[key] or {}
    local paid, factors, saleFactors, res = {}, nil, nil, nil
    for _ = 1, MAX_ITER do
        copts.factors, copts.saleFactors, copts.stats = factors, saleFactors, {}
        local cands, err = AR.Candidates(key, copts)
        if not cands then return nil, err end
        local byId = {}
        for _, c in ipairs(cands) do byId[c.id] = c end
        local r, e2, best = AR.Solve(cands, AR.TARGET, setmetatable({ paid = paid }, { __index = sopts }))
        if not r then return nil, e2, best end
        res = r
        res.repLocked = copts.stats.repLocked
        local newPaid = {}
        for cat in pairs(r.toolCats) do newPaid[cat] = true end
        local newF, newS
        if sopts.ladder then newF, newS = AR.LadderFactors(r, recs, function(id) return byId[id] end) end
        if sameKeys(newPaid, paid) and closeFactors(newF, factors) and closeFactors(newS, saleFactors) then break end
        paid, factors, saleFactors = newPaid, newF, newS
    end
    res.ladderItems, res.saleItems = 0, 0
    for _ in pairs(factors or {}) do res.ladderItems = res.ladderItems + 1 end
    for _ in pairs(saleFactors or {}) do res.saleItems = res.saleItems + 1 end
    return res
end

--- Both recipe sets for the dialog: { trainer = result | nil, trainerErr, items = result | nil, itemsErr }
function AR.Analyze(key, net)
    local out = {}
    local db = CW.db or {}
    local sopts = { ladder = db.autoLadder ~= false, noGreen = db.autoNoGreen and true or false, timeValue = (db.travelGoldPerHour or 0) * 10000 / 3600,
                   craftTimeValue = (db.craftGoldPerHour or 10) * 10000 / 3600 }
    local travel = CW.Travel and CW.Travel.Available() or false
    for _, mode in ipairs({ "trainer", "items" }) do
        local failed
        for i, lead in ipairs(LEADS) do
            local res, e2, best = AR.Search(key, { items = mode == "items", lead = lead, net = net, travel = travel }, sopts)
            if not res and e2 ~= "gap" then failed = { e2 }; break end
            if res then
                local n, crafts, unpriced = 0, 0, 0
                res.quests = 0
                for _, s in ipairs(res.steps) do
                    crafts = crafts + s.crafts
                    if s.source == "quest" then res.quests = res.quests + 1 end
                    if s.unsure then n = n + 1 end
                    if (s.missing or 0) > 0 then unpriced = unpriced + 1 end
                end
                res.crafts, res.unsure, res.unpriced, res.relaxed, res.net = crafts, n, unpriced, i > 1, net and true or false
                for _, r in pairs((CW.TrainerData and CW.TrainerData.ranks[key]) or {}) do res.rankCost = (res.rankCost or 0) + r[1] end
                out[mode], failed = res, nil
                break
            end
            failed = { e2, best }
        end
        if failed then out[mode .. "Err"] = failed end
    end
    return out
end
