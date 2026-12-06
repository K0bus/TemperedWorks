local ADDON_NAME, CW = ...
local L = CW.L

-- One route per profession (per character). Route = { startSkill, steps = { step... } }
-- step = { recipeID, name, icon, targetSkill, thresholds?, skillGain? }
-- A step's range is [previous target (or startSkill), targetSkill).
local RM = {}
CW.RouteManager = RM

local ipairs, type, math_max, math_min, math_floor = ipairs, type, math.max, math.min, math.floor
local table_sort, table_remove, table_insert = table.sort, table.remove, table.insert

-- Recipe APIs expose only a relative colour, not skill thresholds, so a step may carry explicit
-- `thresholds = {yellow, green, grey}`. Otherwise these offsets from the step's start are used.
RM.DEFAULT_OFFSETS = { yellow = 15, green = 25, grey = 35 }
RM.DEFAULT_SPAN = 25 -- default range length for a freshly added step

----------------------------------------------------------------------
-- Professions
----------------------------------------------------------------------
--- Spell whose cast opens the profession's window: the first ability of its spell-book entry. Same as the profession's
--- name for crafts; for Herbalism / Fishing it is the crafting ability ("Gardening", "Baiting"), not the gathering one.
function RM.OpenSpellName(name, numAbilities, offset)
    local fn = (C_SpellBook and C_SpellBook.GetSpellBookItemName) or GetSpellBookItemName
    if fn and (tonumber(numAbilities) or 0) >= 1 and tonumber(offset) then
        local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or "spell"
        local ok, n = pcall(fn, offset + 1, bank)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    return name
end

function RM:GetProfessions()
    local out = {}
    if not GetProfessions then return out end
    local idx = { GetProfessions() }
    for i = 1, 6 do
        if idx[i] then
            local name, icon, rank, maxRank, numAbilities, offset, line = GetProfessionInfo(idx[i])
            if name then
                out[#out + 1] = { key = line or name, name = name, icon = icon, rank = rank or 0, max = maxRank or 0, primary = i <= 2,
                    openSpell = RM.OpenSpellName(name, numAbilities, offset) }
            end
        end
    end
    return out
end

function RM:GetProfession(key)
    for _, p in ipairs(self:GetProfessions()) do
        if p.key == key then return p end
    end
end

----------------------------------------------------------------------
-- Routes
----------------------------------------------------------------------
function RM:Init()
    CW.charDB.routes = CW.charDB.routes or {}
    CW.charDB.recipeCache = CW.charDB.recipeCache or {}
end

function RM:GetRoute(key) return CW.charDB.routes[key] end

-- Several routes per profession: charDB.routeLib[key] = { names = { ordered }, current = name, store = { name = route } }.
-- routes[key] always holds the CURRENT route (every other function keeps working on it); the others sit in
-- store. Never the same table in both places: saved variables would duplicate it.
-- The guide route: one fixed route per crafting profession, built from Data/ProfRoutes.lua, always first in the list. It is rebuilt
-- from the data once per session (never trusted from the saved variables), cannot be edited or deleted.
local function buildFixed(key)
    local data = CW.ProfRoutes and CW.ProfRoutes[key]
    if not (data and data.steps) then return end
    local route, last = { startSkill = 1, steps = {}, fixed = true }, 0
    for _, st in ipairs(data.steps) do -- st[9] = recipe id; a step with none, or starting inside the previous range, is folded into it
        if st[9] and st[2] > last then
            route.steps[#route.steps + 1] = { recipeID = st[9], targetSkill = st[2] }
            last = st[2]
        end
    end
    return #route.steps > 0 and route or nil
end

local ensured = {}
local function ensureFixed(key, l)
    local route = buildFixed(key)
    if not route then return end
    local name = L["Guide route"]
    local old = l.fixedName
    if old and old ~= name then -- the client language changed: rename the entry
        for i, v in ipairs(l.names) do if v == old then l.names[i] = name end end
        if l.current == old then l.current = name end
        l.store[name], l.store[old] = l.store[old], nil
    end
    local present
    for _, v in ipairs(l.names) do if v == name then present = true end end
    if not present then table.insert(l.names, 1, name) end
    l.fixedName = name
    if l.current == name then CW.charDB.routes[key] = route else l.store[name] = route end
end

local function lib(key)
    CW.charDB.routeLib = CW.charDB.routeLib or {}
    local l = CW.charDB.routeLib[key]
    if not l then
        l = { names = { L["Main route"] }, current = L["Main route"], store = {} }
        CW.charDB.routeLib[key] = l
    end
    if not ensured[key] then ensured[key] = true; ensureFixed(key, l) end
    return l
end

--- Does this profession have a guide route (the eight crafting professions)?
function RM:HasFixed(key) return lib(key).fixedName ~= nil end

--- Make the guide route the current one.
function RM:UseFixed(key)
    local l = lib(key)
    if l.fixedName then self:SwitchRoute(key, l.fixedName) end
end

--- Is the current route of this profession the addon's fixed guide route (read-only)?
function RM:IsFixed(key)
    local l = lib(key)
    return l.fixedName ~= nil and l.current == l.fixedName
end

function RM:GetRouteNames(key)
    local l = lib(key)
    return l.names, l.current
end

local function uniqueName(l, base)
    local name, n = base, 2
    local function taken() for _, v in ipairs(l.names) do if v == name then return true end end end
    while taken() do name = base .. " " .. n; n = n + 1 end
    return name
end

--- Make route `name` the current one.
function RM:SwitchRoute(key, name)
    local l = lib(key)
    if name == l.current or not l.store[name] then return end
    if CW.charDB.routes[key] then l.store[l.current] = CW.charDB.routes[key] end
    CW.charDB.routes[key], l.store[name] = l.store[name], nil
    l.current = name
end

--- New empty route (named after `name`, made unique) and switch to it. Returns the final name.
function RM:AddRoute(key, name)
    local l = lib(key)
    if CW.charDB.routes[key] then
        l.store[l.current] = CW.charDB.routes[key]
    else -- the current route was deleted: its name would be an empty ghost
        for i, v in ipairs(l.names) do if v == l.current then table_remove(l.names, i) break end end
    end
    local clean = name and name:gsub("^%s+", ""):gsub("%s+$", "")
    name = uniqueName(l, (clean and clean ~= "") and clean or L["Route"])
    l.names[#l.names + 1] = name
    l.current = name
    self:CreateRoute(key)
    return name
end

--- Fill route `name` (created when missing, replaced when present) with auto-route steps and switch to it.
function RM:SetAutoRoute(key, name, steps)
    local l = lib(key)
    if name == l.fixedName then return end -- the guide route is never overwritten
    local exists
    for _, v in ipairs(l.names) do if v == name then exists = true end end
    if not exists then self:AddRoute(key, name) else self:SwitchRoute(key, name) end
    local route = self:CreateRoute(key)
    for _, st in ipairs(steps) do
        route.steps[#route.steps + 1] = { recipeID = st.id, name = st.name, icon = st.icon, targetSkill = st.to }
    end
end

function RM:CreateRoute(key)
    -- Routes always start at skill 1 (steps below the current skill show as done); the start can be raised in the route view.
    lib(key)
    CW.charDB.routes[key] = { startSkill = 1, steps = {} }
    return CW.charDB.routes[key]
end

--- Delete the current route; another one (if any) becomes current.
function RM:DeleteRoute(key)
    if self:IsFixed(key) then return false end
    local l = lib(key)
    CW.charDB.routes[key] = nil
    if #l.names <= 1 then return end
    for i, v in ipairs(l.names) do if v == l.current then table_remove(l.names, i) break end end
    local nxt = l.names[1]
    CW.charDB.routes[key], l.store[nxt] = l.store[nxt], nil
    l.current = nxt
end

function RM:SetStartSkill(key, v)
    if self:IsFixed(key) then return end
    local route = self:GetRoute(key)
    if not route or not v then return end
    route.startSkill = math_max(1, math_floor(v))
    self:Normalize(route)
end

--- Keep targets strictly increasing.
function RM:Normalize(route)
    local prev = route.startSkill or 1
    for _, s in ipairs(route.steps) do
        if s.targetSkill <= prev then s.targetSkill = prev + 1 end
        prev = s.targetSkill
    end
end

function RM:AddStep(key, entry)
    if self:IsFixed(key) then return end
    local route = self:GetRoute(key)
    if not route or not entry then return end
    local last = route.steps[#route.steps]
    local from = last and last.targetSkill or route.startSkill or 1
    route.steps[#route.steps + 1] = {
        recipeID = entry.id, name = entry.name, icon = entry.icon, targetSkill = from + RM.DEFAULT_SPAN,
    }
end

function RM:SetStepRecipe(key, i, entry)
    if self:IsFixed(key) then return end
    local s = self:GetRoute(key) and self:GetRoute(key).steps[i]
    if s and entry then s.recipeID, s.name, s.icon, s.thresholds = entry.id, entry.name, entry.icon, nil end
end

function RM:SetStepTarget(key, i, to)
    if self:IsFixed(key) then return end
    local route = self:GetRoute(key)
    local s = route and route.steps[i]
    if not s or not to then return end
    s.targetSkill = math_floor(to)
    -- Re-clamp: this step above its start, later steps above this one.
    local from = i == 1 and (route.startSkill or 1) or route.steps[i - 1].targetSkill
    if s.targetSkill <= from then s.targetSkill = from + 1 end
    self:Normalize(route)
end

--- Swap the recipes of two adjacent ranges (ranges themselves stay in place).
function RM:SwapRecipes(key, i, j)
    if self:IsFixed(key) then return end
    local steps = self:GetRoute(key).steps
    if not steps[i] or not steps[j] then return end
    for _, f in ipairs({ "recipeID", "name", "icon", "thresholds", "skillGain" }) do
        steps[i][f], steps[j][f] = steps[j][f], steps[i][f]
    end
end

--- Split a range in two; the new second half starts with the same recipe.
function RM:SplitStep(key, i)
    if self:IsFixed(key) then return end
    local route = self:GetRoute(key)
    local s = route and route.steps[i]
    if not s then return end
    local from = i == 1 and (route.startSkill or 1) or route.steps[i - 1].targetSkill
    if s.targetSkill - from < 2 then return end
    local copy = { recipeID = s.recipeID, name = s.name, icon = s.icon, targetSkill = s.targetSkill,
                   thresholds = s.thresholds, skillGain = s.skillGain }
    s.targetSkill = from + math_floor((s.targetSkill - from) / 2)
    table_insert(route.steps, i + 1, copy)
end

function RM:RemoveStep(key, i)
    if self:IsFixed(key) then return end
    local route = self:GetRoute(key)
    if route and route.steps[i] then table_remove(route.steps, i) end
end

----------------------------------------------------------------------
-- Recipe cache (the recipe list is only readable while a profession window is open)
----------------------------------------------------------------------
function RM:CacheRecipes()
    local T = C_TradeSkillUI
    if not (CW.charDB and T and T.GetAllRecipeIDs and T.GetBaseProfessionInfo) then return false end
    if CW.Recipes.IsOther() then return false end -- someone else's profession: never save it as ours
    local base = T.GetBaseProfessionInfo()
    local key = base and base.professionID
    if not key then return false end
    local ids = T.GetAllRecipeIDs()
    if not ids or #ids == 0 then return false end
    local list = {}
    for _, id in ipairs(ids) do
        local info = T.GetRecipeInfo(id)
        if info and info.name then
            list[#list + 1] = { id = id, name = info.name, icon = info.icon, learned = info.learned and true or false,
                                categoryID = info.categoryID, spellID = info.spellID, favorite = info.favorite }
        end
    end
    if #list == 0 then return false end
    table_sort(list, function(a, b) return a.name < b.name end)
    CW.charDB.recipeCache[key] = { name = base.professionName, recipes = list }
    return true
end

function RM:GetCachedRecipes(key)
    local c = CW.charDB.recipeCache[key]
    return c and c.recipes or nil
end

local function recipeDisplay(recipeID)
    local info = C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipeID)
    if info then return info.name, info.icon end
end

----------------------------------------------------------------------
-- Evaluation
----------------------------------------------------------------------
local function thresholdsFor(step, from)
    if step.thresholds then return step.thresholds end
    local real = CW.Recipes and CW.Recipes.Thresholds(step.recipeID) -- exact, from the game tables
    if real then return real end
    local o = RM.DEFAULT_OFFSETS
    return { yellow = from + o.yellow, green = from + o.green, grey = from + o.grey }
end

--- Evaluate a profession's route against the character's current skill.
--- @return table { route, current, max, steps = { {status, fromSkill, targetSkill, remaining, safe, err, ...} }, active }
function RM:Evaluate(key)
    local prof = self:GetProfession(key)
    local route = self:GetRoute(key)
    local result = { route = route, current = prof and prof.rank or 0, max = prof and prof.max or 0, steps = {} }
    if not route then return result end

    local activeFound = false
    local prevTarget = route.startSkill or 1
    for i, step in ipairs(route.steps) do
        local from = prevTarget
        local e = { index = i, recipeID = step.recipeID, name = step.name, icon = step.icon,
                    fromSkill = from, targetSkill = step.targetSkill }
        if not e.name then
            step.name, step.icon = recipeDisplay(step.recipeID)
            e.name, e.icon = step.name, step.icon
        end
        e.name = e.name or string.format(L["Recipe %s"], tostring(step.recipeID))

        if result.current >= step.targetSkill then
            e.status, e.remaining = "done", 0
        else
            e.status = activeFound and "pending" or "active"
            if e.status == "active" then result.active = i end
            activeFound = true
            local start = (e.status == "active") and math_max(result.current, from) or from
            local est, err = CW.Calculator.Estimate(start, step.targetSkill, thresholdsFor(step, from), step.skillGain)
            if est then e.remaining, e.safe = est.expected, est.safeEstimate else e.err = err end
        end
        result.steps[i] = e
        prevTarget = step.targetSkill
    end
    return result
end

--- Evaluate and push into the visible view. Called (debounced) from events.
function RM:Refresh()
    if CW.db and CW.MainFrame and CW.MainFrame:GetFrame() then CW.MainFrame:Refresh() end
end

----------------------------------------------------------------------
-- Click to select in the profession window
----------------------------------------------------------------------
function RM:SelectStep(step)
    if not step or not step.recipeID or not C_TradeSkillUI then return end
    local fn = C_TradeSkillUI.SelectRecipe or C_TradeSkillUI.OpenRecipe
    if fn then fn(step.recipeID) end
end
