local ADDON_NAME, CW = ...

-- Self-made materials: a profession can often craft what another of its recipes needs (a tailor makes bolts of cloth instead of
-- buying them, a blacksmith makes the weights...). Making them is cheaper than buying when the cloth costs less than the bolt,
-- and it levels the profession on the way. Pure helpers on the static recipe data (Data/Recipes.lua: r = reagents, out, qty).
local SC = {}
CW.SelfCraft = SC

local ipairs, pairs = ipairs, pairs
local MAX_DEPTH = 2 -- a material made from a material made from raw ones

--- item -> { id = recipe, qty = items made per craft } for the recipes of one profession (recs = { [recipe] = data }).
--- Recipes that need a recipe item (not learnable at a trainer) and `exclude`d ones (cooldowns) never count as makers;
--- of several makers of an item the one that turns yellow first wins.
function SC.Makers(recs, exclude)
    local makers = {}
    for id, d in pairs(recs or {}) do
        if d.out and not d.ri and not (exclude and exclude[id]) and d.r then
            local cur = makers[d.out]
            if not cur or d.low < recs[cur.id].low or (d.low == recs[cur.id].low and id < cur.id) then
                makers[d.out] = { id = id, qty = d.qty or 1 }
            end
        end
    end
    return makers
end

--- Cost of one craft of recipe `id` when every material is bought or made, whichever is cheaper.
--- ctx = { recs, makers, price(item) -> copper | nil, ignored(item) -> bool | nil }
--- Returns { cost, missing = materials with no price and no maker, via = { [item] = { recipe, qty, unit } } }.
function SC.CraftCost(id, ctx, depth, seen)
    depth, seen = depth or 0, seen or { [id] = true }
    local d = ctx.recs[id]
    local cost, missing, via = 0, 0, {}
    for _, rg in ipairs(d and d.r or {}) do
        local item, qty = rg[1], rg[2]
        if not (ctx.ignored and ctx.ignored(item)) then
            local buy = ctx.price(item)
            local mk = depth < MAX_DEPTH and ctx.makers[item]
            local unit
            if mk and not seen[mk.id] then
                local seen2 = {}
                for k in pairs(seen) do seen2[k] = true end
                seen2[mk.id] = true
                local sub = SC.CraftCost(mk.id, ctx, depth + 1, seen2)
                if sub.missing == 0 then unit = sub.cost / mk.qty end
            end
            if unit and (not buy or unit < buy) then
                cost = cost + unit * qty
                via[item] = { recipe = mk.id, qty = mk.qty, unit = unit }
            elseif buy then
                cost = cost + buy * qty
            else
                missing = missing + 1
            end
        end
    end
    return { cost = cost, missing = missing, via = via }
end

--- Set of the items that some recipe of `recs` uses as a material.
function SC.Used(recs)
    local used = {}
    for _, d in pairs(recs or {}) do
        for _, rg in ipairs(d.r or {}) do used[rg[1]] = true end
    end
    return used
end

--- Needs of a list of crafts, in order, when the profession makes some materials itself.
--- steps = { { recipe, crafts } }; env = { reagents(recipe) -> { { itemID, qty } }, output(recipe) -> item, qty per craft,
---                                          maker(item) -> { id, qty } | nil (nil: buy it) }
--- What an earlier craft produces covers later needs first (a material you level on is not bought again); a material still
--- missing is made, with its own materials, when env.maker says so. Returns
---   gross  { [item] = needed, bought or gathered },
---   outputs { [item] = made by the steps and NOT used by a later craft } (what is left to sell: never count the resale of a material
---   you go on to use), makes { [item] = { recipe, crafts, qty } }
function SC.Allocate(steps, env)
    local gross, outputs, makes, stock = {}, {}, {}, {}
    local function need(item, n, depth)
        local use = math.min(stock[item] or 0, n)
        stock[item] = (stock[item] or 0) - use
        -- the route's own products are the first to be used up: they are no longer for sale
        local sold = math.min(use, outputs[item] or 0)
        if sold > 0 then outputs[item] = outputs[item] - sold end
        n = n - use
        if n <= 0 then return end
        local mk = depth < MAX_DEPTH and env.maker(item)
        if mk then
            local crafts = math.ceil(n / mk.qty)
            local m = makes[item] or { recipe = mk.id, crafts = 0, qty = mk.qty }
            m.crafts = m.crafts + crafts
            makes[item] = m
            stock[item] = (stock[item] or 0) + crafts * mk.qty - n
            for _, rg in ipairs(env.reagents(mk.id)) do need(rg.itemID, crafts * rg.qty, depth + 1) end
        else
            gross[item] = (gross[item] or 0) + n
        end
    end
    for _, st in ipairs(steps) do
        for _, rg in ipairs(env.reagents(st.recipe)) do need(rg.itemID, rg.qty * st.crafts, 0) end
        local out, qty = env.output(st.recipe)
        if out then
            outputs[out] = (outputs[out] or 0) + (qty or 1) * st.crafts
            stock[out] = (stock[out] or 0) + (qty or 1) * st.crafts
        end
    end
    for item, n in pairs(outputs) do if n <= 0 then outputs[item] = nil end end
    return gross, outputs, makes
end
