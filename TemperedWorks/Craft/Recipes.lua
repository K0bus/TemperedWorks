local ADDON_NAME, CW = ...
local L = CW.L

-- Recipe data layer for the open profession: collection, categories, reagents, counts, craftable amounts.
-- Everything API-facing is pcall-wrapped: several calls are undocumented or can throw on the Forever client.
local R = {}
CW.Recipes = R

local ipairs, pairs, pcall, table_sort, math_min, math_floor = ipairs, pairs, pcall, table.sort, math.min, math.floor
local SL

R.entries, R.byID, R.key = {}, {}, nil
R.offline, R.assumeAll = false, false
R.version = 0 -- bumped on every Collect so views know when to rebuild
R.DIFF_COLORS = { [0] = "orange", [1] = "yellow", [2] = "green", [3] = "grey" } -- relativeDifficulty

local function T() return C_TradeSkillUI end

----------------------------------------------------------------------
-- Static recipe data (Data/Recipes.lua, generated): thresholds, reagents, output for any recipe
----------------------------------------------------------------------
local index
--- Static record of a recipe spell: { line, low, high, cat, out, qty, r = { {itemID, count}, ... } }
function R.Data(spellID)
    if not index then
        index = {}
        for line, recs in pairs(CW.RecipeData or {}) do
            for id, d in pairs(recs) do d.line = line; index[id] = d end
        end
    end
    return index[spellID]
end

--- Skill thresholds { yellow, green, grey } of a recipe (orange is anything below yellow), or nil.
function R.Thresholds(spellID)
    local d = R.Data(spellID)
    if not d then return nil end
    return { yellow = d.low, green = math_floor((d.low + d.high) / 2), grey = d.high }
end

--- relativeDifficulty (0 orange, 1 yellow, 2 green, 3 grey) at `skill`, or nil without data.
function R.DifficultyAt(spellID, skill)
    local t = R.Thresholds(spellID)
    if not t or not skill then return nil end
    if skill < t.yellow then return 0 end
    if skill < t.green then return 1 end
    if skill < t.grey then return 2 end
    return 3
end

----------------------------------------------------------------------
-- Where a recipe comes from
----------------------------------------------------------------------
R.BIND_TEXT = { [0] = "", [1] = L["Bind on pickup"], [2] = L["Bind on equip"], [3] = L["Bind on use"], [4] = L["Quest item"] }

--- { kind = "item", items = { itemID, ... } } when a recipe item teaches it, else { kind = "trainer" }.
--- (The game tables say HOW a recipe is learned, not which NPC or zone.)
function R.Source(spellID)
    local d = R.Data(spellID)
    if not d then return nil end
    if d.ri then return { kind = "item", items = d.ri } end
    return { kind = "trainer" }
end

--- Name, bind type and auction price of a recipe item (name/bind nil until the item data has loaded).
function R.RecipeItemInfo(itemID)
    local name, bind
    if C_Item and C_Item.GetItemInfo then
        local info = { C_Item.GetItemInfo(itemID) }
        name, bind = info[1], info[14]
    end
    if not name and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, itemID) end
    return {
        itemID = itemID, name = name, bind = bind, bindText = bind and R.BIND_TEXT[bind] or "",
        price = CW.ShoppingList and CW.ShoppingList.GetAHPrice(itemID),
    }
end

--- What it takes to learn from a recipe item (generated: required skill / level / reputation).
function R.ItemRequirements(itemID)
    return CW.RecipeItems and CW.RecipeItems[itemID] or nil
end

--- Your standing with a faction as the game's 1-based index (4 Neutral, 6 Honored, 8 Exalted), or nil when the game does not say
--- (GetFactionInfoByID is absent from this client: C_Reputation.GetFactionDataByID is the way; `reaction` is read from its documented structure, not yet seen in game).
function R.StandingID(factionID)
    if not (C_Reputation and C_Reputation.GetFactionDataByID) then return nil end
    local ok, d = pcall(C_Reputation.GetFactionDataByID, factionID)
    return ok and type(d) == "table" and type(d.reaction) == "number" and d.reaction or nil
end

--- "Honored with Argent Dawn" from a faction id and the 0-based standing stored in the data.
function R.ReputationText(factionID, standing)
    local name
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, d = pcall(C_Reputation.GetFactionDataByID, factionID)
        name = ok and type(d) == "table" and d.name or nil
    end
    name = name or (GetFactionInfoByID and (GetFactionInfoByID(factionID))) or format(L["faction %d"], factionID)
    local label = _G["FACTION_STANDING_LABEL" .. (standing + 1)] or tostring(standing)
    return format(L["%s with %s"], label, name or format(L["faction %d"], factionID))
end

--- Requirement lines for learning the recipe from its item: skill, level, reputation.
function R.SourceRequirements(spellID)
    local out = {}
    local src = R.Source(spellID)
    local info = src and src.kind == "item" and R.ItemRequirements(src.items[1])
    if not info then return out end
    if info.skill then out[#out + 1] = format(L["Skill %d required"], info.skill) end
    if info.lvl then out[#out + 1] = format(L["Level %d required"], info.lvl) end
    if info.f then out[#out + 1] = format(L["Reputation: %s"], R.ReputationText(info.f, info.rep)) end
    return out
end

--- One-line summary for the detail panel and the list.
function R.SourceSummary(spellID)
    local src = R.Source(spellID)
    if not src then return "" end
    if src.kind == "trainer" then return L["Profession trainer"] end
    local info = R.RecipeItemInfo(src.items[1])
    local text = info.name or L["Recipe item"]
    if info.bindText ~= "" then text = text .. " (" .. info.bindText .. ")" end
    return text
end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end

--- Entry for a recipe known only from static data (not learned / not returned by the API).
local function dataEntry(id, d, skill)
    local name = spellName(id)
    if not name then
        if C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, id) end
        R.pendingNames = true
    end
    local icon
    if d.out and C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, tex = C_Item.GetItemInfoInstant(d.out)
        icon = tex
    end
    if not icon and C_Spell and C_Spell.GetSpellTexture then icon = C_Spell.GetSpellTexture(id) end
    return {
        id = id, spellID = id, name = name or format(L["Recipe %d"], id), icon = icon, learned = false,
        categoryID = d.cat or 0, difficulty = R.DifficultyAt(id, skill), fromData = true,
    }
end

--- Entries for every recipe of profession `key` in the static data, learned or not (window need not be open).
function R.DataEntries(key)
    local out, recs = {}, CW.RecipeData and CW.RecipeData[key]
    local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
    for id, d in pairs(recs or {}) do out[#out + 1] = dataEntry(id, d, prof and prof.rank) end
    return out
end

--- Recipes selectable for a route step: learned (cached while the window was open) + all static ones.
function R.PickerList(key)
    local cached = CW.RouteManager:GetCachedRecipes(key) or {}
    local list, seen = {}, {}
    for _, e in ipairs(cached) do list[#list + 1] = e; seen[e.id] = true end
    for _, e in ipairs(R.DataEntries(key)) do if not seen[e.id] then list[#list + 1] = e end end
    if #list == 0 then return nil end
    table_sort(list, function(a, b) return a.name < b.name end)
    return list
end

----------------------------------------------------------------------
-- Collection
----------------------------------------------------------------------
local catCache = {}
function R.CategoryInfo(catID)
    if catCache[catID] then return catCache[catID].name, catCache[catID].order end
    local name, order
    if catID and catID ~= 0 and T() and T().GetCategoryInfo then
        local ok, info = pcall(T().GetCategoryInfo, catID)
        if ok and info then name, order = info.name, info.uiOrder end
    end
    name = name or L["Other"]
    order = order or 9999
    if catID == 0 or name ~= L["Other"] then catCache[catID] = { name = name, order = order } end
    return name, order
end

--- Key (skillLine id) of the profession whose window is open, or nil.
function R.OpenKey()
    local t = T()
    if not (t and t.GetBaseProfessionInfo) then return nil end
    local ok, base = pcall(t.GetBaseProfessionInfo)
    if ok and base and base.professionID and base.professionID ~= 0 then return base.professionID, base end
end

--- True when the open profession window shows someone else's (a profession link, or a guild member's):
--- their recipes, not ours. Route, shopping list and our saved data do not apply to it.
function R.IsOther()
    local t = T()
    if not (t and R.OpenKey()) then return false end
    for _, name in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild" }) do
        if t[name] then
            local ok, v = pcall(t[name])
            if ok and v then return true end
        end
    end
    return false
end

--- Offline view of profession `key` (window closed): learned recipes saved the last time it was open,
--- plus everything else from the static data. Without a saved list we cannot tell what is learned, so
--- `assumeAll` makes the list show every recipe.
function R.CollectOffline(key)
    local list, byID = {}, {}
    local cache = CW.charDB and CW.charDB.recipeCache and CW.charDB.recipeCache[key]
    local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
    local skill = prof and prof.rank
    for _, c in ipairs(cache and cache.recipes or {}) do
        local e = {
            id = c.id, spellID = c.spellID or c.id, name = c.name, icon = c.icon, learned = c.learned ~= false,
            categoryID = c.categoryID or (R.Data(c.id) or {}).cat or 0, favorite = c.favorite,
            difficulty = R.DifficultyAt(c.id, skill),
        }
        list[#list + 1] = e
        byID[e.id] = e
    end
    R.pendingNames = false
    for id, d in pairs(CW.RecipeData and CW.RecipeData[key] or {}) do
        if not byID[id] then
            local e = dataEntry(id, d, skill)
            list[#list + 1] = e
            byID[id] = e
        end
    end
    R.key, R.offline, R.assumeAll = key, true, cache == nil
    R.entries, R.byID = list, byID
    R.version = R.version + 1
    return #list > 0
end

--- Re-read after a data event: the open profession, or the offline view we are showing.
function R.Refresh()
    if R.OpenKey() then return R.Collect() end
    if R.offline and R.key then return R.CollectOffline(R.key) end
end

--- Re-read the open profession's recipes. Returns true when a profession is open and has recipes.
function R.Collect()
    local key = R.OpenKey()
    local t = T()
    -- No profession window open: keep what we have (never wipe the offline view).
    if not key or not t or not t.GetAllRecipeIDs then return false end
    R.key, R.offline, R.assumeAll = key, false, false
    local ok, ids = pcall(t.GetAllRecipeIDs)
    if not ok or not ids then return false end
    local list, byID = {}, {}
    for _, id in ipairs(ids) do
        local okI, info = pcall(t.GetRecipeInfo, id)
        if okI and info and info.name then
            local e = {
                id = id, spellID = info.spellID or id, name = info.name, icon = info.icon,
                learned = info.learned ~= false, categoryID = info.categoryID or 0,
                difficulty = info.relativeDifficulty, favorite = info.favorite,
            }
            list[#list + 1] = e
            byID[id] = e
        end
    end
    -- Recipes the API does not return (not learned): add them from the static data.
    R.pendingNames = false
    local recs = CW.RecipeData and CW.RecipeData[key]
    local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
    for id, d in pairs(recs or {}) do
        if not byID[id] then
            local e = dataEntry(id, d, prof and prof.rank)
            list[#list + 1] = e
            byID[id] = e
        end
    end
    R.entries, R.byID = list, byID
    R.version = R.version + 1
    return #list > 0
end

----------------------------------------------------------------------
-- Reagents, output, counts
----------------------------------------------------------------------
local reagentCache = {}
--- { { itemID, qty }, ... } for one craft (cached once non-empty: reagents never change).
function R.Reagents(recipeID)
    SL = SL or CW.ShoppingList
    local c = reagentCache[recipeID]
    if c then return c end
    local list = SL.GetRecipeReagentList(recipeID)
    if #list > 0 then reagentCache[recipeID] = list end
    return list
end

--- itemID, minQty, maxQty
function R.Output(recipeID)
    SL = SL or CW.ShoppingList
    return SL.GetRecipeOutputRange(recipeID)
end

--- bags, bank, total (bank = total - bags)
function R.Counts(itemID)
    if not (C_Item and C_Item.GetItemCount) then return 0, 0, 0 end
    local bags = C_Item.GetItemCount(itemID, false, false, true) or 0
    local total = C_Item.GetItemCount(itemID, true, false, true) or bags
    return bags, math.max(0, total - bags), total
end

--- How many crafts the bags allow (Forever reports numAvailable = 0, so derive it).
function R.Craftable(recipeID)
    local list = R.Reagents(recipeID)
    if #list == 0 then return 0 end
    local best
    for _, r in ipairs(list) do
        local bags = R.Counts(r.itemID)
        local n = math_floor(bags / r.qty)
        best = best and math_min(best, n) or n
    end
    return best or 0
end

function R.DifficultyColor(entry)
    return R.DIFF_COLORS[entry.difficulty] or "muted"
end

----------------------------------------------------------------------
-- Category tree -> flat rows for the list
----------------------------------------------------------------------
--- State of collapsed groups: charDB.collapsed[profKey][rowKey] = true
local function collapsedTable()
    local db = CW.charDB
    db.collapsed = db.collapsed or {}
    db.collapsed[R.key or 0] = db.collapsed[R.key or 0] or {}
    return db.collapsed[R.key or 0]
end

function R.ToggleCollapsed(rowKey)
    local c = collapsedTable()
    c[rowKey] = not c[rowKey] or nil
end

--- @param opts { search = string, match = function(entry) -> bool }
--- @return rows: { type = "group"|"category"|"recipe", key, name, count, collapsed, entry }
function R.BuildRows(opts)
    opts = opts or {}
    local collapsed = collapsedTable()
    local searching = opts.search and opts.search ~= ""
    local groups = { learned = {}, unlearned = {} }
    for _, e in ipairs(R.entries) do
        if not opts.match or opts.match(e) then
            local g = e.learned and groups.learned or groups.unlearned
            g[e.categoryID] = g[e.categoryID] or {}
            table.insert(g[e.categoryID], e)
        end
    end

    local rows = {}
    for _, gdef in ipairs({ { "learned", L["Learned"] }, { "unlearned", L["Not learned"] } }) do
        local cats, total = {}, 0
        for catID, list in pairs(groups[gdef[1]]) do
            local name, order = R.CategoryInfo(catID)
            table_sort(list, function(a, b) return a.name < b.name end)
            cats[#cats + 1] = { id = catID, name = name, order = order, list = list }
            total = total + #list
        end
        if total > 0 then
            table_sort(cats, function(a, b)
                if a.order ~= b.order then return a.order < b.order end
                return a.name < b.name
            end)
            local gkey = "g:" .. gdef[1]
            local gCollapsed = collapsed[gkey] and not searching
            rows[#rows + 1] = { type = "group", key = gkey, name = gdef[2], count = total, collapsed = gCollapsed }
            if not gCollapsed then
                for _, cat in ipairs(cats) do
                    local ckey = "c:" .. gdef[1] .. ":" .. cat.id
                    local cCollapsed = collapsed[ckey] and not searching
                    rows[#rows + 1] = { type = "category", key = ckey, name = cat.name, count = #cat.list, collapsed = cCollapsed }
                    if not cCollapsed then
                        for _, e in ipairs(cat.list) do rows[#rows + 1] = { type = "recipe", entry = e } end
                    end
                end
            end
        end
    end
    return rows
end

----------------------------------------------------------------------
-- Detail data
----------------------------------------------------------------------
function R.Description(recipeID)
    local t = T()
    if t and t.GetRecipeDescription and R.byID[recipeID] and R.byID[recipeID].fromData then
        if C_Spell and C_Spell.GetSpellDescription then
            local d = C_Spell.GetSpellDescription(recipeID)
            if d and d ~= "" then return d end
        end
        return nil
    end
    if t and t.GetRecipeDescription then
        local ok, text = pcall(t.GetRecipeDescription, recipeID, {})
        if ok and type(text) == "string" and text ~= "" then return text end
    end
end

--- { { name, met }, ... }
function R.Requirements(recipeID)
    local t = T()
    if t and t.GetRecipeRequirements then
        local ok, list = pcall(t.GetRecipeRequirements, recipeID)
        if ok and type(list) == "table" then return list end
    end
    return {}
end

--- seconds remaining (nil when none)
function R.Cooldown(recipeID)
    local t = T()
    if t and t.GetRecipeCooldown then
        local ok, cd = pcall(t.GetRecipeCooldown, recipeID)
        if ok and cd and cd > 0 then return cd end
    end
end

--- Craft `count` times. Returns true when the call went through. With `key` (skillLine), refuses unless that
--- profession's window is the open one: CraftRecipe silently does nothing otherwise.
function R.Craft(recipeID, count, key)
    local t = T()
    if not (t and t.CraftRecipe) then return false end
    -- shortcut: no "window open" test, OpenKey() can be empty while the window is open (seen on Forever); the client decides
    if key and R.IsOther() then return false, "closed" end
    local ok, err = pcall(t.CraftRecipe, recipeID, count or 1)
    return ok, err
end
