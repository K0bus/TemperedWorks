local ADDON_NAME, CW = ...

-- Craft economics: cost of reagents, sale value after the AH cut, profit and ROI.
local P = {}
CW.Prices = P

local math_floor = math.floor
local cache = {}

function P.Invalidate() cache = {} end

--- Reagents the player ticked off "Count in the cost" (e.g. ones already owned) are excluded.
function P.IsIgnored(itemID)
    return CW.charDB.ignoreInCost and CW.charDB.ignoreInCost[itemID] or false
end

function P.SetIgnored(itemID, ignored)
    CW.charDB.ignoreInCost = CW.charDB.ignoreInCost or {}
    CW.charDB.ignoreInCost[itemID] = ignored or nil
    P.Invalidate()
end

--- @return nil without a price source, else
--- { cost, sale, profit, roi, missing, made, rows = { {itemID, qty, unit, total, counted} } }
function P.Craft(recipeID)
    local SL = CW.ShoppingList
    if not SL.HasPrices() then return nil end
    local c = cache[recipeID]
    if c then return c end

    local cost, missing, rows = 0, 0, {}
    for _, r in ipairs(CW.Recipes.Reagents(recipeID)) do
        local counted = not P.IsIgnored(r.itemID)
        local unit = SL.GetBuyPrice(r.itemID)
        local total = unit and unit * r.qty or nil
        if counted then
            if total then cost = cost + total else missing = missing + 1 end
        end
        rows[#rows + 1] = { itemID = r.itemID, qty = r.qty, unit = unit, total = total, counted = counted }
    end

    local outID, qmin, qmax = CW.Recipes.Output(recipeID)
    local made = outID and (qmin + qmax) / 2 or 1
    local unit, source
    if outID then unit, source = SL.GetSaleValue(outID) end -- best of auction (after cut) and vendor
    local sale = unit and unit * made or nil
    local vendorUnit = outID and SL.GetVendorSellPrice(outID) -- what a vendor pays: the sure part of the resale
    local vendorSale = vendorUnit and vendorUnit * made or nil

    local res = { cost = cost, sale = sale, vendorSale = vendorSale, saleSource = source, missing = missing, made = made, rows = rows }
    if sale and missing == 0 then
        res.profit = sale - cost
        if cost > 0 then res.roi = res.profit / cost * 100 end
    end
    cache[recipeID] = res
    return res
end

--- Palette key for an ROI value: negative red, weak muted, medium yellow, strong green.
function P.ROIColor(roi)
    local grey = (CW.db and CW.db.roiGreyBelow) or 10
    local green = (CW.db and CW.db.roiGreenFrom) or 30
    if roi < 0 then return "remaining" end
    if roi < grey then return "muted" end
    if roi < green then return "yellow" end
    return "done"
end
