local ADDON_NAME, CW = ...
local L = CW.L

-- PriceTip: item tooltips show what the item is worth: the auction price (Auctionator's estimate), the vendor's price, and what selling it
-- nets after the auction house's cut, with the better of the two. Auctionator keeps its price history to itself (no public API), so only the
-- current estimate is shown. Without Auctionator the vendor price still shows.
local P = CW.Modules.Register("PriceTip", {
    category = "economy",
    title = L["Price tooltips"],
    desc = L["Item tooltips show the auction price, the vendor price and what selling nets after the cut."],
    default = false,
    defaults = { auction = true, vendor = true, best = true },
    options = {
        { key = "auction", basic = true, group = L["Lines"], type = "check", label = L["Auction price"], hint = L["The auction price estimate (needs Auctionator)."] },
        { key = "vendor", basic = true, group = L["Lines"], type = "check", label = L["Vendor price"], hint = L["What a vendor pays for one."] },
        { key = "best", basic = true, group = L["Lines"], type = "check", label = L["Best way to sell"], hint = L["Auction (after the cut) or vendor, whichever pays more."] },
    },
})

--- Pure: the lines for one item. ah / vendor in copper (nil when unknown); cut = the auction house's share. Returns { { kind, copper, src } }.
function P.Lines(ah, vendor, cut, db)
    local out = {}
    if db.auction and ah then out[#out + 1] = { kind = "auction", copper = ah } end
    if db.vendor and vendor then out[#out + 1] = { kind = "vendor", copper = vendor } end
    if db.best and (ah or vendor) then
        local net = ah and ah * (1 - cut)
        if net and (not vendor or net >= vendor) then out[#out + 1] = { kind = "best", copper = net, src = "auction" }
        else out[#out + 1] = { kind = "best", copper = vendor, src = "vendor" } end
    end
    return out
end

local LABEL = { auction = "Auction price", vendor = "Vendor price" }

local function postCall(tip, data)
    if not (P.enabled and data and data.id) then return end
    local T = Enum and Enum.TooltipDataType
    if not (T and data.type == T.Item) then return end
    local SL = CW.ShoppingList
    local lines = P.Lines(SL.GetAHPrice(data.id), SL.GetVendorSellPrice(data.id), SL.GetAHCut(), P.db)
    if #lines == 0 then return end
    local money = CW.MaterialsPanel.Money
    tip:AddLine(" ")
    for _, l in ipairs(lines) do
        local label = l.kind == "best" and (l.src == "auction" and L["Best: auction, after the cut"] or L["Best: vendor"]) or L[LABEL[l.kind]]
        tip:AddDoubleLine(label, money(math.floor(l.copper + 0.5)), 0.9, 0.7, 0.3, 1, 1, 1)
    end
    tip:Show()
end
P.TooltipPostCall = postCall -- for the tests
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    local T = Enum and Enum.TooltipDataType
    if T and T.Item then pcall(TooltipDataProcessor.AddTooltipPostCall, T.Item, postCall) end
end
