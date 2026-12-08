local ADDON_NAME, CW = ...

-- What a route asks you to learn before you can follow it, with the price: profession ranks (the skill cap), recipes taught by
-- a trainer, recipe items to buy (patterns) and recipes a quest teaches. The route window lists them before the step that needs
-- them and adds their total to the cost. Pure apart from reading the game state through CW.RouteManager / CW.ShoppingList.
local LN = {}
CW.Learning = LN

--- One recipe's learning entry, or nil when nothing has to be learned (known from the start, or a quest of the other faction).
--- { kind = "item", id, item, cost | nil } | { kind = "quest", id, quest, cost = 0 } | { kind = "trainer", id, cost, skill, guess }
function LN.Recipe(key, id)
    local recs = CW.RecipeData and CW.RecipeData[key]
    local d = recs and recs[id]
    if not d then return nil end
    local SL, AR = CW.ShoppingList, CW.AutoRoute
    if d.ri then
        local best, bestItem
        for _, item in ipairs(d.ri) do
            local info = CW.RecipeItems and CW.RecipeItems[item] or {}
            local price = SL.GetBuyPrice(item) or info.buy
            if price and (not best or price < best) then best, bestItem = price, item end
        end
        return { kind = "item", id = id, item = bestItem or d.ri[1], cost = best }
    end
    local quest = AR.QuestFor(id)
    if quest then return { kind = "quest", id = id, quest = quest, cost = 0 } end
    if quest == false then return nil end
    local th = CW.Recipes.Thresholds(id)
    if not th then return nil end
    local skill, source, fee = AR.TrainerFrom(id, d, th, 0.5, false)
    if source ~= "trainer" then return nil end -- known from the start
    return { kind = "trainer", id = id, cost = fee, skill = skill, guess = not (CW.Sources.TrainerInfo and CW.Sources.TrainerInfo(id)) }
end

--- steps = RouteManager:Evaluate(key).steps. Returns { before = { [step index] = { entries } }, total = copper, unpriced = count }.
--- Ranks come first, each recipe once (at its first step), done steps need nothing.
function LN.For(key, steps)
    local RM = CW.RouteManager
    local learned = {}
    for _, e in ipairs(RM:GetCachedRecipes(key) or {}) do if e.learned then learned[e.id] = true end end
    local prof = RM:GetProfession(key)
    local cap = prof and prof.max and prof.max > 0 and prof.max or 75
    local ranks = CW.TrainerData and CW.TrainerData.ranks and CW.TrainerData.ranks[key]
    local out, seen = { before = {}, total = 0, unpriced = 0 }, {}
    local function add(list, e)
        list[#list + 1] = e
        if e.cost then out.total = out.total + e.cost else out.unpriced = out.unpriced + 1 end
    end
    for i, st in ipairs(steps or {}) do
        local list = {}
        if st.status ~= "done" then
            while ranks and cap % 75 == 0 and st.targetSkill > cap and ranks[cap / 75 + 1] do
                local rk = ranks[cap / 75 + 1]
                add(list, { kind = "rank", k = cap / 75 + 1, cap = cap + 75, cost = rk[1], skill = rk[2], level = rk[3] })
                cap = cap + 75
            end
            local id = st.recipeID
            if id and not seen[id] and not learned[id] then
                seen[id] = true
                local e = LN.Recipe(key, id)
                if e then add(list, e) end
            end
        end
        out.before[i] = list
    end
    return out
end
