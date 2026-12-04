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
function AR.Solve(candidates, target)
    target = target or AR.TARGET
    local C = CW.Calculator
    local list = {}
    for _, c in ipairs(candidates) do
        local t = c.thresholds
        local unit, ok = {}, true
        for x = math_max(1, c.from), math_min(t.grey, target) - 1 do
            local p = C.GetSkillUpChance(x, t)
            if not p or p <= 0 then ok = false; break end
            unit[x] = c.cost / p
        end
        if ok then list[#list + 1] = { c = c, unit = unit, from = math_max(1, c.from), to = math_min(t.grey, target) } end
    end

    local dp, prev = { [1] = 0 }, {}
    for s = 1, target - 1 do
        if dp[s] then
            for _, r in ipairs(list) do
                if r.from <= s and s < r.to then
                    local acc = r.c.acquire + STEP_PENALTY
                    for e = s + 1, r.to do
                        acc = acc + r.unit[e - 1]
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
        segs[#segs + 1] = { r = p.r, from = p.s, to = e }
        e = p.s
    end
    local steps, craftCost, acquireCost, seen = {}, 0, 0, {}
    for i = #segs, 1, -1 do
        local sg = segs[i]
        local crafts, cost = 0, 0
        for x = sg.from, sg.to - 1 do
            crafts = crafts + 1 / C.GetSkillUpChance(x, sg.r.c.thresholds)
            cost = cost + sg.r.unit[x]
        end
        craftCost = craftCost + cost
        if not seen[sg.r.c.id] then seen[sg.r.c.id] = true; acquireCost = acquireCost + sg.r.c.acquire end
        steps[#steps + 1] = { id = sg.r.c.id, from = sg.from, to = sg.to, crafts = math.ceil(crafts), cost = cost,
                              acquire = sg.r.c.acquire, source = sg.r.c.source, unsure = sg.r.c.unsure, missing = sg.r.c.missing,
                              sale = (sg.r.c.sale or 0) * math.ceil(crafts) }
    end
    local saleTotal = 0
    for _, st in ipairs(steps) do saleTotal = saleTotal + st.sale end
    return { steps = steps, craftCost = craftCost, acquireCost = acquireCost, total = craftCost + acquireCost, saleTotal = saleTotal }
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
    local ctx = { recs = recs, makers = CW.SelfCraft.Makers(recs, AR.COOLDOWN), price = SL.GetBuyPrice, ignored = P.IsIgnored }
    local used = CW.SelfCraft.Used(recs)
    for id, d in pairs(recs) do
        local th = R.Thresholds(id)
        local priced = P.Craft(id)
        if th and th.green < th.grey and priced and not AR.COOLDOWN[id] then
            local sc = CW.SelfCraft.CraftCost(id, ctx)
            -- a product the profession uses as a material is not for sale (you go on to use it): no resale credit for it, only
            -- the value of the purchase it saves
            local material = d.out and used[d.out]
            local c = { id = id, thresholds = th, cost = sc.cost + sc.missing * MISSING_COST - (opts and opts.net and not material and priced.sale or 0),
                        sale = material and 0 or priced.sale or 0, missing = sc.missing, acquire = 0, source = "trainer" }
            if material then
                local value = (SL.GetBuyPrice(d.out) or 0) * (d.qty or 1)
                if value > 0 then c.cost, c.intermediate = math_max(0, c.cost - value), true end
            end
            local fee
            c.from, c.source, fee = AR.TrainerFrom(id, d, th, opts and opts.lead, learned[id])
            c.acquire = fee
            local ok = true
            if d.ri then
                c.source = "item"
                if learned[id] then
                    c.acquire, c.source = 0, "learned"
                elseif opts and opts.items then
                    local best
                    for _, itemID in ipairs(d.ri) do
                        local info = CW.RecipeItems and CW.RecipeItems[itemID] or {}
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
                    c.acquire, c.unsure = best.price, best.unsure
                    if best.from then c.from = math_max(1, best.from) end
                else
                    ok = false
                end
            end
            if ok then out[#out + 1] = c end
        end
    end
    return out
end

--- Both recipe sets for the dialog: { trainer = result | nil, trainerErr, items = result | nil, itemsErr }
function AR.Analyze(key, net)
    local out = {}
    for _, mode in ipairs({ "trainer", "items" }) do
        local failed
        for i, lead in ipairs(LEADS) do
            local cands, err = AR.Candidates(key, { items = mode == "items", lead = lead, net = net })
            if not cands then failed = { err }; break end
            local res, e2, best = AR.Solve(cands, AR.TARGET)
            if res then
                local n, crafts, unpriced = 0, 0, 0
                for _, s in ipairs(res.steps) do
                    crafts = crafts + s.crafts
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
