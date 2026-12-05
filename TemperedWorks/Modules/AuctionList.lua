local ADDON_NAME, CW = ...
local L = CW.L

-- Auction house tab "Shopping list": the missing materials of the shopping list, with a Search / Buy / Confirm button per item.
-- Commodities (reagents) only, through C_AuctionHouse; other items just say so. Every purchase takes explicit clicks:
-- Search (shows the quote) -> Buy (asks the exact price) -> Confirm (pays that price).
local Theme = CW.Theme
local AL = {}
CW.AuctionList = AL

local ipairs, pcall, format, math_min = ipairs, pcall, string.format, math.min
local ROW_H = 46

local mod = CW.Modules.Register("AuctionList", {
    category = "economy",
    title = L["Auction house shopping list"],
    desc = L["Adds a Shopping list tab to the auction house to search and buy the missing materials of your list."],
})

local AH = function() return _G.C_AuctionHouse end
local panel, list, summary, empty, searchBox, qtyBox, backBtn
local results -- free search results (items for the list) or nil = the shopping list
local cur -- { itemID, qty, stage = searching|quoted|starting|confirm|buying|item|error, unit, total, got }

--- Missing materials of the shopping list: { { itemID, name, icon, need, have, missing, unit } } (unit = Auctionator estimate).
function AL.Missing()
    local gross, outputs = CW.Plan.Gross()
    local items = CW.ShoppingList:PriceList(gross, outputs)
    local out = {}
    for _, it in ipairs(items) do
        if it.have < it.need then
            it.missing = it.need - it.have
            out[#out + 1] = it
        end
    end
    return out
end

--- Pure: list items from the auction house's browse results ({ { itemKey = { itemID }, minPrice, totalQuantity } }): one row per item,
--- `qty` wanted, the cheapest price as the unit price. `info(itemID)` gives name, icon (may be nil: shown by id until the client knows it).
function AL.FromBrowse(rows, qty, info, max)
    local out = {}
    for _, r in ipairs(rows or {}) do
        local id = r.itemKey and r.itemKey.itemID
        if id and #out < (max or 40) then
            local name, icon = info(id)
            out[#out + 1] = { itemID = id, name = name or ("Item " .. id), icon = icon, need = qty, have = 0, missing = qty, unit = r.minPrice, search = true, stock = r.totalQuantity }
        end
    end
    return out
end

--- Cheapest listings of the loaded commodity results covering `qty`: total price, quantity covered, all results loaded.
function AL.Quote(itemID, qty)
    local C = AH()
    local total, got = 0, 0
    for i = 1, C.GetNumCommoditySearchResults(itemID) do
        local info = C.GetCommoditySearchResultInfo(itemID, i)
        if info and got < qty then
            local take = math_min(info.quantity, qty - got)
            total, got = total + take * info.unitPrice, got + take
        end
    end
    return total, got, C.HasFullCommoditySearchResults(itemID)
end

--- Is a vendor cheaper than this auction quote? Auctionator knows the vendor price of an item; QuestieDB says who sells it.
--- @return nil when the auction is as cheap or cheaper (or no vendor price is known), else { unit = vendor price, ah = auction unit, src = vendor entry or nil }
function AL.VendorBeats(itemID, total, got)
    if not (total and got and got > 0) then return nil end
    local vendor = CW.ShoppingList.GetVendorPrice(itemID)
    local ah = total / got
    if not (vendor and vendor < ah) then return nil end
    local src
    for _, e in ipairs(CW.Sources.QuestieItem(itemID)) do
        if e.kind == "vendor" and (not src or (e.x and not src.x)) then src = e end
    end
    return { unit = vendor, ah = ah, src = src }
end

local function say(text) CW.Toast.Show({ key = "ahList", title = "TemperedWorks", text = text, duration = 6 }) end

local function refresh()
    if not (panel and panel:IsShown()) then return end
    local items = results or AL.Missing()
    list:SetItems(items, true)
    empty:SetText(results and L["Nothing found."] or L["Nothing to buy: your shopping list is covered."])
    empty:SetShown(#items == 0)
    backBtn:SetShown(results ~= nil)
    if results then summary:SetText(format(L["%d items found"], #items)) return end
    local cost = 0
    for _, it in ipairs(items) do cost = cost + (it.unit and it.unit * it.missing or 0) end
    summary:SetText(#items > 0 and (format(L["%d items to buy"], #items) .. (cost > 0 and ("  -  " .. CW.MaterialsPanel.Money(cost)) or "")) or "")
end

local function buttonLabel(it)
    if not cur or cur.itemID ~= it.itemID then return L["Search"] end
    local s = cur.stage
    if s == "vendor" then return L["Find the NPC"] end
    if s == "quoted" then return L["Buy"] end
    if s == "confirm" then return L["Confirm"] end
    if s == "error" or s == "item" then return L["Search"] end
    return "..."
end

--- "Buy anyway": the player overrides the vendor check; the quote is already loaded, go straight to the purchase.
local function onForce(btn)
    local C = AH()
    local it = btn.item
    if not (it and cur and cur.itemID == it.itemID and cur.stage == "vendor" and cur.got) then return end
    cur.force, cur.stage = true, "starting"
    C.StartCommoditiesPurchase(it.itemID, cur.got)
    list:Refresh()
end

local function onClick(btn)
    local it, C = btn.item, AH()
    if not it then return end
    local mine = cur and cur.itemID == it.itemID
    if mine and cur.stage == "vendor" then
        -- refused here: show the way to the vendor instead
        local src = cur.vendor.src
        if src and CW.Sources.SetWaypoint(src) then
            say(format(L["Waypoint set: %s."], CW.Sources.Describe(src)))
        else
            say(src and format(L["Go to %s."], CW.Sources.Describe(src)) or L["A vendor sells it cheaper: check a merchant."])
        end
    elseif mine and cur.stage == "quoted" then
        cur.stage = "starting"
        C.StartCommoditiesPurchase(it.itemID, cur.got)
    elseif mine and cur.stage == "confirm" then
        cur.stage = "buying"
        C.ConfirmCommoditiesPurchase(it.itemID, cur.got)
    elseif not cur or cur.itemID ~= it.itemID or cur.stage == "error" or cur.stage == "item" then
        if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then
            say(L["The auction house is busy, try again in a moment."]); return
        end
        cur = { itemID = it.itemID, qty = it.missing, stage = "searching" }
        local sorts = Enum and Enum.AuctionHouseSortOrder and { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } } or {}
        C.SendSearchQuery(C.MakeItemKey(it.itemID), sorts, true)
    end
    list:Refresh()
end

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = Theme.CreateIconFrame(r, 32)
    r.icon:SetPoint("LEFT", 8, 0)
    r.btn = Theme.CreatePrimaryButton(r, 96, 26, L["Search"])
    r.btn:SetPoint("RIGHT", -8, 0)
    r.btn:SetScript("OnClick", onClick)
    r.force = Theme.CreateButton(r, 96, 26, L["Buy anyway"]) -- only while a vendor is cheaper
    r.force:SetPoint("RIGHT", r.btn, "LEFT", -6, 0)
    r.force:SetScript("OnClick", onForce)
    r.force:Hide()
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.btn, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r, 10, "muted")
    r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 0)
    r.sub:SetPoint("RIGHT", r.btn, "LEFT", -8, 0)
    r.sub:SetWordWrap(false)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        CW.Tooltip.Item(self, self.itemID)
        if not (cur and cur.itemID == self.itemID and cur.stage == "vendor") then return end
        -- refused purchase: the vendors that sell it, with their price and place
        local v, money = cur.vendor, CW.MaterialsPanel.Money
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["Cheaper at a vendor"], 1, 0.35, 0.3)
        GameTooltip:AddLine(format(L["Vendor price: %s each. Auction: %s each."], money(v.unit), money(math.floor(v.ah + 0.5))), 0.9, 0.9, 0.9, true)
        local shown = 0
        for _, e in ipairs(CW.Sources.QuestieItem(self.itemID)) do
            if e.kind == "vendor" and shown < 4 then
                shown = shown + 1
                GameTooltip:AddLine(CW.Sources.Describe(e), 0.8, 0.8, 0.8, true)
            end
        end
        if shown == 0 then GameTooltip:AddLine(L["No vendor location known."], 0.6, 0.6, 0.6, true) end
        GameTooltip:AddLine(L["Find the NPC: waypoint. Buy anyway: buy at the auction."], 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", CW.Tooltip.Hide)
    return r
end

local function bindRow(r, it)
    r.itemID, r.btn.item, r.force.item = it.itemID, it, it
    local vendorStage = cur and cur.itemID == it.itemID and cur.stage == "vendor"
    r.force:SetShown(vendorStage and true or false)
    local edge = vendorStage and r.force or r.btn
    r.name:SetPoint("RIGHT", edge, "LEFT", -8, 0)
    r.sub:SetPoint("RIGHT", edge, "LEFT", -8, 0)
    r.icon.tex:SetTexture(it.icon or 134400)
    r.name:SetText(it.name)
    r.btn.text:SetText(buttonLabel(it))
    local text = it.search and format(L["Wanted %d"], it.missing) or format(L["Missing %d (%d / %d)"], it.missing, it.have, it.need)
    if cur and cur.itemID == it.itemID then
        local s = cur.stage
        if s == "vendor" then
            local v = cur.vendor
            text = Theme.Hex("remaining") .. format(L["Cheaper at a vendor: %s each instead of %s. Not bought here."],
                CW.MaterialsPanel.Money(v.unit), CW.MaterialsPanel.Money(math.floor(v.ah + 0.5)))
                .. (v.src and ("  -  " .. CW.Sources.Describe(v.src)) or "") .. "|r"
        elseif s == "quoted" then text = format(L["%d for %s - Buy to continue"], cur.got, CW.MaterialsPanel.Money(cur.total))
        elseif s == "confirm" then text = format(L["Confirm: %d for %s"], cur.got, CW.MaterialsPanel.Money(cur.total))
        elseif s == "item" then text = L["Not a commodity: buy it from the Buy tab."]
        elseif s == "error" then text = cur.err or L["Purchase failed."] end
    elseif it.unit then
        text = text .. "  -  " .. CW.MaterialsPanel.Money(it.unit) .. " " .. L["ea"]
    end
    r.sub:SetText(text)
end

--- Real tab of the auction house, built like Auctionator's (LibAHTab): Blizzard's tab template, chained after the last tab.
--- With LibAHTab present (Auctionator ships it) we share its chain; otherwise the same few steps are done here.
function AL.CreateTab(hf, panel, label, key)
    local lib = _G.LibStub and _G.LibStub("LibAHTab-1-0", true)
    if lib and lib.CreateTab then
        lib:CreateTab("TemperedWorks" .. key, panel, label, label)
        return
    end
    local offset = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) and 3 or -14
    local tab = CreateFrame("Button", "TemperedWorks" .. key .. "Tab", hf, "AuctionHouseFrameDisplayModeTabTemplate")
    tab:SetPoint("TOPLEFT", AL.lastTab or hf.Tabs[#hf.Tabs], "TOPRIGHT", offset, 0) -- our tabs chain one after the other
    AL.lastTab = tab
    tab:SetText(label)
    PanelTemplates_TabResize(tab, 20, nil, 70)
    PanelTemplates_DeselectTab(tab)
    panel:Hide()
    tab:SetScript("OnClick", function()
        hf:SetDisplayMode({})
        hf.displayMode = nil
        for _, t in ipairs(hf.Tabs) do PanelTemplates_DeselectTab(t) end
        PanelTemplates_SelectTab(tab)
        hf:SetTitle(label)
        panel:Show()
    end)
    hooksecurefunc(hf, "SetDisplayMode", function(_, mode)
        if mode ~= nil and #mode > 0 then panel:Hide(); PanelTemplates_DeselectTab(tab) end
    end)
end

local function build()
    local hf = _G.AuctionHouseFrame
    if panel or not hf then return end
    panel = CreateFrame("Frame", nil, hf, "BackdropTemplate")
    panel:SetPoint("TOPLEFT", 8, -58)
    panel:SetPoint("BOTTOMRIGHT", -8, 30)
    panel:SetFrameLevel(hf:GetFrameLevel() + 40)
    panel:EnableMouse(true)
    Theme.Surface(panel, "bg", "border")
    panel:Hide()

    local title = Theme.CreateFontString(panel, 14, "goldBright")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText(L["Shopping list"])
    summary = Theme.CreateFontString(panel, 11, "muted")
    summary:SetPoint("TOPRIGHT", -14, -15)
    empty = Theme.CreateFontString(panel, 12, "muted")
    empty:SetPoint("CENTER")
    empty:SetText(L["Nothing to buy: your shopping list is covered."])
    -- free search: a name and how many you want; Enter searches, "Shopping list" goes back
    searchBox = Theme.CreateEditBox(panel, 220, 24)
    searchBox:SetPoint("TOPLEFT", 14, -38)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); AL.Search(self:GetText()) end)
    local ql = Theme.CreateFontString(panel, 11, "muted"); ql:SetPoint("LEFT", searchBox, "RIGHT", 12, 0); ql:SetText(L["Quantity"])
    qtyBox = Theme.CreateEditBox(panel, 56, 24, true)
    qtyBox:SetPoint("LEFT", ql, "RIGHT", 6, 0)
    qtyBox:SetText("1")
    qtyBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); AL.Search(searchBox:GetText()) end)
    backBtn = Theme.CreateButton(panel, 120, 24, L["Shopping list"])
    backBtn:SetPoint("LEFT", qtyBox, "RIGHT", 12, 0)
    backBtn:SetScript("OnClick", function() results, cur = nil, nil; searchBox:SetText(""); refresh() end)
    backBtn:Hide()
    list = CW.VirtualList.Create(panel, ROW_H + 4, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", 14, -70)
    list.frame:SetPoint("BOTTOMRIGHT", -14, 14)

    AL.CreateTab(hf, panel, L["Shopping list"], "Shopping")
    panel:SetScript("OnShow", refresh)
    panel:SetScript("OnHide", function() cur = nil end)
end

--- Search the auction house by name (empty = back to the shopping list); the results arrive as events.
function AL.Search(text)
    text = strtrim and strtrim(text or "") or (text or "")
    if text == "" then results, cur = nil, nil; refresh() return end
    local C = AH()
    if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then say(L["The auction house is busy, try again in a moment."]) return end
    AL.searching = true
    local sorts = Enum and Enum.AuctionHouseSortOrder and { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } } or {}
    C.SendBrowseQuery({ searchString = text, sorts = sorts, filters = {}, itemClassFilters = {} })
end

local function browseResults()
    if not AL.searching then return end
    local C = AH()
    local qty = math.max(1, tonumber(qtyBox and qtyBox:GetText()) or 1)
    results = AL.FromBrowse(C.GetBrowseResults and C.GetBrowseResults() or {}, qty, function(id)
        local name, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(id)
        return name, icon
    end)
    cur = nil
    refresh()
end
mod:On("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", browseResults)
mod:On("AUCTION_HOUSE_BROWSE_RESULTS_ADDED", browseResults)
mod:On("GET_ITEM_INFO_RECEIVED", function() if results then browseResults() end end)

mod:On("AUCTION_HOUSE_SHOW", function()
    build()
end)
mod:On("AUCTION_HOUSE_CLOSED", function() cur, results, AL.searching = nil, nil, nil end)
mod:On("BAG_UPDATE_DELAYED", function() refresh() end)

mod:On("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, _, itemID)
    if not (cur and cur.itemID == itemID and cur.stage == "searching") then return end
    local total, got, full = AL.Quote(itemID, cur.qty)
    if got < cur.qty and not full then AH().RequestMoreCommoditySearchResults(itemID); return end
    local beat = got > 0 and AL.VendorBeats(itemID, total, got)
    if got == 0 then cur.stage, cur.err = "error", L["No listing found."]
    elseif beat then cur.stage, cur.vendor, cur.total, cur.got = "vendor", beat, total, got -- refused unless the player forces it
    else cur.stage, cur.total, cur.got = "quoted", total, got end
    refresh()
end)
mod:On("ITEM_SEARCH_RESULTS_UPDATED", function()
    if cur and cur.stage == "searching" then cur.stage = "item"; refresh() end
end)
mod:On("COMMODITY_PRICE_UPDATED", function(_, _, _, total)
    if cur and cur.stage == "starting" then
        -- last check on the exact price the game asks: a vendor cheaper than that cancels the purchase
        local beat = not cur.force and AL.VendorBeats(cur.itemID, total, cur.got)
        if beat then
            pcall(AH().CancelCommoditiesPurchase, cur.itemID)
            cur.stage, cur.vendor = "vendor", beat
        else
            cur.stage, cur.total = "confirm", total
        end
        refresh()
    end
end)
mod:On("COMMODITY_PRICE_UNAVAILABLE", function()
    if cur then cur.stage, cur.err = "error", L["The price changed, search again."]; refresh() end
end)
mod:On("COMMODITY_PURCHASE_SUCCEEDED", function()
    cur = nil
    refresh()
end)
mod:On("COMMODITY_PURCHASE_FAILED", function()
    if cur then cur.stage, cur.err = "error", L["Purchase failed."]; refresh() end
end)
