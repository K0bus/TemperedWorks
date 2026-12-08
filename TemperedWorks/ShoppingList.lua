local ADDON_NAME, CW = ...
local L = CW.L

-- Reagent/price helpers shared by the route editor, the crafting window and the shopping plan.
local SL = {}
CW.ShoppingList = SL

local ipairs, pairs, type, table_sort, math_max = ipairs, pairs, type, table.sort, math.max

local function getCount(itemID)
    if C_Item and C_Item.GetItemCount then return C_Item.GetItemCount(itemID, true) end
    return GetItemCount(itemID, true)
end
SL.GetTotalCount = getCount

local function itemDisplay(itemID)
    local name, icon
    if C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, tex = C_Item.GetItemInfoInstant(itemID)
        icon = tex
    end
    if C_Item and C_Item.GetItemInfo then name = C_Item.GetItemInfo(itemID) end
    return name, icon
end
SL.ItemDisplay = itemDisplay

----------------------------------------------------------------------
-- Recipe data (schematic API, legacy fallback)
----------------------------------------------------------------------
--- Reagents for ONE craft, in slot order: { { itemID, qty }, ... }. Only the open profession has schematics.
function SL.GetRecipeReagentList(recipeID)
    local out = {}
    local T = C_TradeSkillUI
    if not T then return out end
    if T.GetRecipeSchematic then
        local ok, schematic = pcall(T.GetRecipeSchematic, recipeID, false)
        for _, slot in ipairs(ok and schematic and schematic.reagentSlotSchematics or {}) do
            local basic = not Enum or not Enum.CraftingReagentType or slot.reagentType == Enum.CraftingReagentType.Basic
            local first = slot.reagents and slot.reagents[1]
            if basic and first and first.itemID and slot.quantityRequired then
                out[#out + 1] = { itemID = first.itemID, qty = slot.quantityRequired }
            end
        end
    elseif T.GetRecipeReagentInfo then
        local i = 1
        while true do
            local info = T.GetRecipeReagentInfo(recipeID, i)
            if not info then break end
            local id = type(info) == "table" and (info.itemID or info.reagent and info.reagent.itemID)
            if id then out[#out + 1] = { itemID = id, qty = info.quantity or info.count or 1 } end
            i = i + 1
        end
    end
    if #out == 0 and CW.Recipes then
        -- profession window closed (no schematic) or unlearned recipe: use the static data
        local d = CW.Recipes.Data(recipeID)
        for _, r in ipairs(d and d.r or {}) do out[#out + 1] = { itemID = r[1], qty = r[2] } end
    end
    return out
end

--- Reagents for ONE craft: { [itemID] = quantity }.
function SL.GetRecipeReagents(recipeID)
    local out = {}
    for _, r in ipairs(SL.GetRecipeReagentList(recipeID)) do out[r.itemID] = (out[r.itemID] or 0) + r.qty end
    return out
end

--- Crafted item of a recipe: itemID, min and max quantity per craft (nil for enchants etc.).
local outputCache = {}
function SL.GetRecipeOutputRange(recipeID)
    local o = outputCache[recipeID]
    if o then return o.itemID, o.min, o.max end
    local T, itemID, qmin, qmax = C_TradeSkillUI, nil, 1, 1
    if T and T.GetRecipeSchematic then
        local ok, sch = pcall(T.GetRecipeSchematic, recipeID, false)
        if ok and sch then
            itemID = sch.outputItemID
            qmin = sch.quantityMin or 1
            qmax = sch.quantityMax or qmin
        end
    end
    if not itemID and T and T.GetRecipeItemLink and C_Item and C_Item.GetItemInfoInstant then
        local link = T.GetRecipeItemLink(recipeID)
        if link then itemID = C_Item.GetItemInfoInstant(link) end
    end
    if not itemID and CW.Recipes then
        local d = CW.Recipes.Data(recipeID)
        if d and d.out then itemID, qmin, qmax = d.out, d.qty or 1, d.qty or 1 end
    end
    -- Only cache positive answers: schematic data may not be loaded yet.
    if itemID then outputCache[recipeID] = { itemID = itemID, min = qmin, max = qmax } end
    return itemID, qmin, qmax
end

--- Crafted item and AVERAGE quantity per craft.
function SL.GetRecipeOutput(recipeID)
    local id, qmin, qmax = SL.GetRecipeOutputRange(recipeID)
    return id, id and (qmin + qmax) / 2 or nil
end

----------------------------------------------------------------------
-- Prices (Auctionator)
----------------------------------------------------------------------
local CALLER = "TemperedWorks"

function SL.HasPrices()
    local A = _G.Auctionator
    return A and A.API and A.API.v1 and A.API.v1.GetAuctionPriceByItemID and true or false
end

function SL.GetAHPrice(itemID)
    if not SL.HasPrices() then return nil end
    local ok, price = pcall(_G.Auctionator.API.v1.GetAuctionPriceByItemID, CALLER, itemID)
    if ok and price and price > 0 then return price end
end

--- Units of an item on the auction house at the last scan (the most seen on the latest day Auctionator kept), or nil.
--- Not Auctionator's public API: its database history, read under pcall and checked row by row (the shape was read in its source, not seen in game).
function SL.GetSupply(itemID)
    local A = SL.HasPrices() and _G.Auctionator
    local db = A and A.Database
    if type(db) ~= "table" or type(db.GetPriceHistory) ~= "function" then return nil end
    local ok, rows = pcall(db.GetPriceHistory, db, tostring(itemID))
    local row = ok and type(rows) == "table" and rows[1]
    local n = type(row) == "table" and row.available
    return type(n) == "number" and n > 0 and n or nil
end

function SL.GetVendorPrice(itemID)
    local v1 = SL.HasPrices() and _G.Auctionator.API.v1
    if v1 and v1.GetVendorPriceByItemID then
        local ok, vendor = pcall(v1.GetVendorPriceByItemID, CALLER, itemID)
        if ok and vendor and vendor > 0 then return vendor end
    end
end


--- What a reagent costs to buy: the cheaper of auction and vendor. nil when unknown.
function SL.GetBuyPrice(itemID)
    local ah, vendor = SL.GetAHPrice(itemID), SL.GetVendorPrice(itemID)
    if ah and vendor then return math.min(ah, vendor) end
    return ah or vendor
end

function SL.GetAHCut() return (CW.db and CW.db.ahCut) or 0.05 end

--- What a vendor pays for one item (sell price). nil when unknown.
function SL.GetVendorSellPrice(itemID)
    if C_Item and C_Item.GetItemInfo then
        local sell = select(11, C_Item.GetItemInfo(itemID))
        if sell and sell > 0 then return sell end
    end
end

--- Best net value of selling ONE item: auction price minus the cut, or the vendor sell price, whichever is higher.
--- @return value (copper, may be fractional), source ("auction"|"vendor"), or nil when no price is known
function SL.GetSaleValue(itemID)
    local ah, vendor = SL.GetAHPrice(itemID), SL.GetVendorSellPrice(itemID)
    local ahNet = ah and ah * (1 - SL.GetAHCut())
    if ahNet and (not vendor or ahNet >= vendor) then return ahNet, "auction" end
    if vendor then return vendor, "vendor" end
end

----------------------------------------------------------------------
-- Aggregation
----------------------------------------------------------------------
--- The profession's maker of an item when making it beats buying it (prices known), for the route's profession; nil otherwise.
--- `line` = skill line of the route's recipes.
local function makerPicker(line)
    local SC, recs = CW.SelfCraft, CW.RecipeData and CW.RecipeData[line]
    if not (SC and recs and SL.HasPrices()) then return nil end
    local makers = SC.Makers(recs, CW.AutoRoute and CW.AutoRoute.COOLDOWN)
    local ctx = { recs = recs, makers = makers, price = SL.GetBuyPrice, ignored = CW.Prices and CW.Prices.IsIgnored }
    return function(item)
        local mk = makers[item]
        if not mk then return nil end
        local sub = SC.CraftCost(mk.id, ctx)
        local buy = SL.GetBuyPrice(item)
        if sub.missing > 0 or (buy and sub.cost / mk.qty >= buy) then return nil end
        return mk
    end
end

--- Gross needs over the remaining crafts of all unfinished route steps.
--- Uses `remaining` (expected); `useSafe` plans with the RNG-buffered estimate. With prices known, materials the profession
--- makes itself (bolts of cloth) are made when that is cheaper: what the route crafts earlier is used first, the rest is made
--- from its own materials instead of being bought.
--- @return gross { [itemID] = qty }, outputs { [itemID] = qty }, makes { [itemID] = { recipe, crafts, qty } }
function SL:Gross(steps, useSafe)
    local list, line = {}, nil
    for _, step in ipairs(steps or {}) do
        local crafts = step.status ~= "done" and (useSafe and step.safe or step.remaining) or 0
        if crafts and crafts > 0 then
            list[#list + 1] = { recipe = step.recipeID, crafts = crafts }
            if not line then local d = CW.Recipes and CW.Recipes.Data(step.recipeID); line = d and d.line end
        end
    end
    local maker = line and makerPicker(line)
    local env = {
        reagents = function(id)
            local out = {}
            for itemID, qty in pairs(SL.GetRecipeReagents(id)) do out[#out + 1] = { itemID = itemID, qty = qty } end
            table_sort(out, function(a, b) return a.itemID < b.itemID end)
            return out
        end,
        output = SL.GetRecipeOutput,
        maker = maker or function() return nil end,
    }
    return CW.SelfCraft.Allocate(list, env)
end

--- Price a gross-needs table.
--- @return list, summary
---   list[i] = { itemID, name, icon, have, need, unit, cost, buy }
---   summary = { prices, cost, buy, resale, net, unpricedMats, unpricedOutputs }
function SL:PriceList(gross, outputs, makes)
    local hasPrices = SL.HasPrices()
    local summary = { prices = hasPrices, cost = 0, buy = 0, resale = 0, net = 0, unpricedMats = 0, unpricedOutputs = 0 }
    local list = {}
    for itemID, need in pairs(gross) do
        local name, icon = itemDisplay(itemID)
        local have = getCount(itemID)
        local entry = { itemID = itemID, name = name or ("item:" .. itemID), icon = icon, have = have, need = need }
        if hasPrices then
            local unit = SL.GetBuyPrice(itemID) -- cheapest of auction and vendor
            if unit then
                entry.unit, entry.cost, entry.buy = unit, unit * need, unit * math_max(0, need - have)
                summary.cost, summary.buy = summary.cost + entry.cost, summary.buy + entry.buy
            else
                summary.unpricedMats = summary.unpricedMats + 1
            end
        end
        list[#list + 1] = entry
    end

    if hasPrices then
        for itemID, qty in pairs(outputs or {}) do
            local value = SL.GetSaleValue(itemID) -- best of auction (after cut) and vendor
            if value then summary.resale = summary.resale + value * qty else summary.unpricedOutputs = summary.unpricedOutputs + 1 end
        end
        summary.net = summary.cost - summary.resale
    end

    -- materials the profession makes itself: listed (nothing to buy), their own materials are in the list above
    for itemID, m in pairs(makes or {}) do
        local name, icon = itemDisplay(itemID)
        list[#list + 1] = { itemID = itemID, name = name or ("item:" .. itemID), icon = icon, have = getCount(itemID), need = m.crafts * m.qty,
                            make = { recipe = m.recipe, crafts = m.crafts } }
    end

    -- Missing items first, then alphabetical.
    table_sort(list, function(a, b)
        local am, bm = a.have < a.need, b.have < b.need
        if am ~= bm then return am end
        return a.name < b.name
    end)
    return list, summary
end

--- Route materials: gross needs of the steps, priced.
function SL:Compute(steps, useSafe)
    SL.needsCache = nil -- routes may have changed: rebuild cross-profession needs on next tooltip
    local gross, outputs, makes = SL:Gross(steps, useSafe)
    return SL:PriceList(gross, outputs, makes)
end

----------------------------------------------------------------------
-- Needs across all professions (for tooltips): every crafting route + the shopping plan
----------------------------------------------------------------------
local function buildNeeds()
    local map = {}
    local RM = CW.RouteManager
    local useSafe = CW.db and CW.db.useSafeEstimate
    local function add(itemID, label, need)
        map[itemID] = map[itemID] or {}
        table.insert(map[itemID], { profession = label, need = need })
    end
    for _, p in ipairs(RM:GetProfessions()) do
        if RM:GetRoute(p.key) then
            local ev = RM:Evaluate(p.key)
            local gross = SL:Gross(ev.steps, useSafe)
            for itemID, need in pairs(gross) do add(itemID, p.name, need) end
        end
    end
    if CW.Plan then
        for itemID, need in pairs(CW.Plan.Gross()) do add(itemID, L["Shopping list"], need) end
    end
    return map
end

function SL.InvalidateNeeds() SL.needsCache = nil end

--- @return list of { profession, need } (empty when nothing needs the item), total needed
function SL.GetNeedsByItem(itemID)
    local now = GetTime and GetTime() or 0
    if not SL.needsCache or now - (SL.needsStamp or 0) > 5 then
        SL.needsCache, SL.needsStamp = buildNeeds(), now
    end
    local list = SL.needsCache[itemID] or {}
    local total = 0
    for _, n in ipairs(list) do total = total + n.need end
    return list, total
end
