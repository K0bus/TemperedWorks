local ADDON_NAME, CW = ...

-- Shopping plan: recipes the player queued with "Add to list". Reagents are snapshotted at add time,
-- because recipe schematics are only readable while that profession's window is open.
local Plan = {}
CW.Plan = Plan

local ipairs, pairs = ipairs, pairs

local function store()
    CW.charDB.plan = CW.charDB.plan or {}
    return CW.charDB.plan
end

function Plan.Entries() return store() end

local function changed()
    CW.ShoppingList.InvalidateNeeds()
end

--- recipe = { id, name, icon }; crafts = number of crafts to queue
function Plan.Add(recipe, crafts, profKey, profName)
    crafts = math.max(1, math.floor(crafts or 1))
    for _, e in ipairs(store()) do
        if e.recipeID == recipe.id then e.crafts = e.crafts + crafts; changed(); return e end
    end
    local outID, qmin, qmax = CW.Recipes.Output(recipe.id)
    local entry = {
        recipeID = recipe.id, name = recipe.name, icon = recipe.icon, crafts = crafts,
        profKey = profKey, profName = profName,
        reagents = CW.Recipes.Reagents(recipe.id),
        outputID = outID, outputQty = outID and (qmin + qmax) / 2 or nil,
    }
    table.insert(store(), entry)
    changed()
    return entry
end

--- Queue the unfinished steps of a route (steps = RouteManager:Evaluate(key).steps). Re-sending replaces the
--- entries of the same route instead of stacking. Returns the number of steps queued.
function Plan.AddRoute(profKey, profName, steps, useSafe)
    local entries = store()
    for i = #entries, 1, -1 do
        if entries[i].fromRoute == profKey then table.remove(entries, i) end
    end
    local n = 0
    for _, s in ipairs(steps or {}) do
        local crafts = s.status ~= "done" and (useSafe and s.safe or s.remaining) or 0
        if crafts and crafts > 0 then
            local e = Plan.Add({ id = s.recipeID, name = s.name, icon = s.icon }, math.ceil(crafts), profKey, profName)
            e.fromRoute = profKey
            n = n + 1
        end
    end
    changed()
    return n
end

function Plan.SetCrafts(i, n)
    local e = store()[i]
    if e then e.crafts = math.max(1, math.floor(n or 1)); changed() end
end

function Plan.Remove(i) if store()[i] then table.remove(store(), i); changed() end end
function Plan.Clear() CW.charDB.plan = {}; changed() end

--- Gross reagent needs { [itemID] = qty } and expected outputs { [itemID] = qty } of the whole plan. What one entry makes and
--- another uses (bolts for bags) is netted: it is neither bought nor counted as resale.
function Plan.Gross()
    local gross, outputs = {}, {}
    for _, e in ipairs(store()) do
        for _, r in ipairs(e.reagents or {}) do gross[r.itemID] = (gross[r.itemID] or 0) + r.qty * e.crafts end
        if e.outputID then outputs[e.outputID] = (outputs[e.outputID] or 0) + (e.outputQty or 1) * e.crafts end
    end
    for item, made in pairs(outputs) do
        local used = math.min(made, gross[item] or 0)
        if used > 0 then
            outputs[item] = made - used
            gross[item] = gross[item] - used
            if outputs[item] <= 0 then outputs[item] = nil end
            if gross[item] <= 0 then gross[item] = nil end
        end
    end
    return gross, outputs
end
