local ADDON_NAME, CW = ...
local L = CW.L

-- Quick sale: next to the auction house's Sell tab, a preview of selling the selected commodity at the CURRENT lowest price (matching it, never
-- undercutting): quantity, unit price, total, deposit, duration, and one "Confirm" click that posts it. The price comes from the loaded listings,
-- Auctionator's estimate when nobody sells it. Commodities only (reagents and the like), like the shopping list tab; other items are left to the game.
local Theme = CW.Theme
local AS = {}
CW.AuctionSell = AS
local pcall, format, floor = pcall, string.format, math.floor

local M = CW.Modules.Register("AuctionSell", {
    category = "economy",
    title = L["Auction house quick sale"],
    desc = L["Next to the auction house's Sell tab: the current lowest price, the total and deposit, and one Confirm click to post a commodity."],
    default = false,
    defaults = { duration = 2 },
    options = {
        { key = "duration", basic = true, group = L["Sale"], type = "choice", choices = { { 1, L["12 hours"] }, { 2, L["24 hours"] }, { 3, L["48 hours"] } },
          label = L["Duration"], hint = L["How long the auction lasts."] },
    },
})

--- Pure: how far the lowest listing is from the usual price (Auctionator's estimate), in whole percent (negative = cheaper than usual); nil when unknown.
function AS.VsUsual(unit, usual)
    if not (unit and usual and usual > 0) then return nil end
    local d = (unit - usual) / usual * 100
    return d >= 0 and floor(d + 0.5) or -floor(-d + 0.5)
end

--- Pure: what a sale amounts to. unit/vendor in copper per item; cut = the auction house's share (0.05). Returns { total, net, deposit, belowVendor }.
function AS.Plan(unit, qty, deposit, vendor, cut)
    local total = unit * qty
    return { total = total, deposit = deposit or 0, net = floor(total * (1 - (cut or 0))), belowVendor = vendor ~= nil and unit < vendor }
end

local AH = function() return _G.C_AuctionHouse end
local panel
local state = {} -- itemID, loc, unit, source ("listings" | "estimate"), stage = searching | ready | none

local function money(c) return CW.MaterialsPanel.Money(floor(c + 0.5)) end

--- The commodity selected in the game's Sell tab: ItemLocation, itemID or nil.
local function selected()
    local hf = _G.AuctionHouseFrame
    local cf = hf and hf.CommoditiesSellFrame
    if not (cf and cf:IsShown() and cf.GetItem) then return nil end
    local ok, loc = pcall(cf.GetItem, cf)
    if not (ok and loc and loc.IsValid and loc:IsValid()) then return nil end
    local id = C_Item and C_Item.GetItemID and C_Item.GetItemID(loc)
    return loc, id, cf
end

local function quantity(cf, loc)
    local q
    if cf.QuantityInput and cf.QuantityInput.GetQuantity then local ok, v = pcall(cf.QuantityInput.GetQuantity, cf.QuantityInput); q = ok and v end
    if not (type(q) == "number" and q >= 1) then q = AH().GetAvailablePostCount and AH().GetAvailablePostCount(loc) or 1 end
    return q
end

local function render()
    if not panel then return end
    local loc, id, cf = selected()
    if not (M.enabled and id and state.itemID == id) then panel:Hide() return end
    panel:Show()
    local name = C_Item.GetItemInfo(id) or tostring(id)
    panel.item:SetText(name)
    if state.stage == "searching" then panel.line:SetText(L["Looking up the price..."]); panel.btn:Disable() panel.warn:SetText("") return end
    if not state.unit then panel.line:SetText(L["No listing and no price estimate: set a price in the game's Sell tab."]); panel.btn:Disable() panel.warn:SetText("") return end
    local qty = quantity(cf, loc)
    local ok, dep = pcall(AH().CalculateCommodityDeposit, id, M.db.duration, qty)
    local vendor = CW.ShoppingList.GetVendorSellPrice(id)
    local p = AS.Plan(state.unit, qty, ok and dep or 0, vendor, CW.ShoppingList.GetAHCut())
    state.qty, state.plan = qty, p
    panel.line:SetText(format(L["%dx at %s each (%s)"], qty, money(state.unit), state.source == "listings" and L["lowest listing"] or L["Auctionator estimate"]))
    panel.sum:SetText(format(L["Total %s, you keep %s after the cut, deposit %s"], money(p.total), money(p.net), money(p.deposit)))
    local usual = state.source == "listings" and AS.VsUsual(state.unit, CW.ShoppingList.GetAHPrice(id))
    local note = p.belowVendor and L["Below the vendor price: a vendor would pay more."] or ""
    if usual and math.abs(usual) >= 10 then
        note = (note ~= "" and note .. " " or "") .. format(usual < 0 and L["The lowest listing is %d%% under the usual price."] or L["The lowest listing is %d%% over the usual price."], math.abs(usual))
    end
    panel.warn:SetText(note)
    panel.btn:Enable()
end

local function lookup(id)
    state.itemID, state.loc, state.unit, state.source, state.stage = id, nil, nil, nil, "searching"
    local C = AH()
    if not (C and C.SendSearchQuery and C.MakeItemKey) then state.stage = "none"; return end
    C.SendSearchQuery(C.MakeItemKey(id), {}, true)
end

local function build()
    local hf = _G.AuctionHouseFrame
    if panel or not hf then return end
    panel = CreateFrame("Frame", nil, hf, "BackdropTemplate")
    panel:SetSize(280, 120)
    panel:SetPoint("TOPLEFT", hf, "TOPRIGHT", 4, -60)
    Theme.Surface(panel, "bg", "border")
    panel:Hide()
    panel.item = Theme.CreateFontString(panel, 13, "goldBright"); panel.item:SetPoint("TOPLEFT", 10, -10); panel.item:SetPoint("RIGHT", -10, 0); panel.item:SetWordWrap(false)
    panel.line = Theme.CreateFontString(panel, 11, "text"); panel.line:SetPoint("TOPLEFT", panel.item, "BOTTOMLEFT", 0, -6); panel.line:SetPoint("RIGHT", -10, 0); panel.line:SetWordWrap(false)
    panel.sum = Theme.CreateFontString(panel, 11, "muted"); panel.sum:SetPoint("TOPLEFT", panel.line, "BOTTOMLEFT", 0, -4); panel.sum:SetPoint("RIGHT", -10, 0); panel.sum:SetWordWrap(true)
    panel.warn = Theme.CreateFontString(panel, 11, "orange"); panel.warn:SetPoint("TOPLEFT", panel.sum, "BOTTOMLEFT", 0, -4); panel.warn:SetPoint("RIGHT", -10, 0)
    panel.btn = Theme.CreateButton(panel, 120, 24, L["Confirm sale"])
    panel.btn:SetPoint("BOTTOMRIGHT", -10, 10)
    panel.btn:SetScript("OnClick", function() AS.Post() end)
end

--- Post the previewed sale: one click, the exact quantity and unit price shown.
function AS.Post()
    local loc, id = selected()
    if not (loc and id == state.itemID and state.unit and state.qty) then return end
    local ok, err = pcall(AH().PostCommodity, loc, M.db.duration, state.qty, state.unit)
    if not ok then CW.Errors.Note(M, err) return end
    CW.Toast.Show({ key = "ahSell", title = "TemperedWorks", text = format(L["Posted %dx at %s each."], state.qty, money(state.unit)), duration = 6 })
    state.itemID = nil
end

M:On("AUCTION_HOUSE_SHOW", function(self) self.open = true; build() end)
M:On("AUCTION_HOUSE_CLOSED", function(self) self.open = false; state.itemID = nil; if panel then panel:Hide() end end)
M:On("COMMODITY_SEARCH_RESULTS_UPDATED", function(self, _, id)
    if id ~= state.itemID or state.stage ~= "searching" then return end
    local info = AH().GetCommoditySearchResultInfo(id, 1)
    if info and info.unitPrice then
        state.unit, state.source = info.unitPrice, "listings"
    else
        state.unit, state.source = CW.ShoppingList.GetAHPrice(id), "estimate" -- nobody sells it: Auctionator's estimate, if any
    end
    state.stage = "ready"
    render()
end)
M:Every(0.5, function(self)
    if not (self.open and panel) then return end
    local _, id = selected()
    if id and id ~= state.itemID then lookup(id) elseif not id then state.itemID = nil end
    render()
end)
