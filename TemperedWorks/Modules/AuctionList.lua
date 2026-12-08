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

local mod = CW.AuctionHouse:Part("shopping")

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
    table.sort(out, function(a, b) if a.name ~= b.name then return a.name < b.name end return a.itemID < b.itemID end)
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

--- Shared by the two auction tabs: a dialog over `panel` (veil eats clicks). Fields: icon, name, info, ok, cancel, extra (hidden by default).
function AL.CreateModal(panel)
    local m = CreateFrame("Frame", nil, panel)
    m:SetAllPoints(); m:SetFrameLevel(panel:GetFrameLevel() + 60); m:EnableMouse(true); m:Hide()
    m.veil = m:CreateTexture(nil, "BACKGROUND"); m.veil:SetAllPoints(); m.veil:SetColorTexture(0, 0, 0, 0.6)
    local d = CreateFrame("Frame", nil, m, "BackdropTemplate")
    d:SetSize(420, 150); d:SetPoint("CENTER"); d:SetFrameLevel(m:GetFrameLevel() + 2); d:EnableMouse(true)
    Theme.Surface(d, "bg", "gold")
    m.icon = d:CreateTexture(nil, "ARTWORK"); m.icon:SetSize(28, 28); m.icon:SetPoint("TOPLEFT", 16, -16); m.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    m.name = Theme.CreateFontString(d, 13, "goldBright"); m.name:SetPoint("LEFT", m.icon, "RIGHT", 8, 0); m.name:SetPoint("RIGHT", -16, 0)
    m.name:SetJustifyH("LEFT"); m.name:SetWordWrap(false)
    m.info = Theme.CreateFontString(d, 12, "text"); m.info:SetPoint("TOPLEFT", 16, -56); m.info:SetPoint("RIGHT", -16, 0); m.info:SetJustifyH("LEFT")
    m.ok = Theme.CreatePrimaryButton(d, 110, 24, L["Confirm"]); m.ok:SetPoint("BOTTOMRIGHT", -16, 14)
    m.cancel = Theme.CreateButton(d, 110, 24, L["Cancel"]); m.cancel:SetPoint("RIGHT", m.ok, "LEFT", -8, 0)
    m.extra = Theme.CreateButton(d, 110, 24); m.extra:SetPoint("RIGHT", m.cancel, "LEFT", -8, 0); m.extra:Hide()
    --- button label, enabled?
    function m.Set(b, text, on) if text then b.text:SetText(text) end b:SetEnabled(on and true or false); b:SetAlpha(on and 1 or 0.4) end
    return m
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

local modal
local function closeModal()
    if cur and (cur.stage == "confirm" or cur.stage == "starting") then pcall(AH().CancelCommoditiesPurchase, cur.itemID) end
    cur = nil
    if modal then modal:Hide() end
end

--- Modal content from `cur`: one dialog for the whole purchase (search, quote, final price, confirm).
local function updateModal()
    if not (modal and cur) then return end
    local it, s = cur.it, cur.stage
    local money = CW.MaterialsPanel.Money
    modal.icon:SetTexture(it.icon or 134400)
    modal.name:SetText(it.name .. "  x" .. cur.qty)
    local text, vendor = (s == "starting" and L["Getting the price"] or L["Checking"]) .. "...", s == "vendor"
    if vendor then
        local v = cur.vendor
        text = Theme.Hex("remaining") .. format(L["Cheaper at a vendor: %s each instead of %s. Not bought here."], money(v.unit), money(math.floor(v.ah + 0.5)))
            .. (v.src and ("\n" .. CW.Sources.Describe(v.src)) or "") .. "|r"
    elseif s == "quoted" then text = format(L["%d for %s - Buy to continue"], cur.got, money(cur.total))
    elseif s == "confirm" then text = format(L["Confirm: %d for %s"], cur.got, money(cur.total))
    elseif s == "item" then text = L["Not a commodity: buy it from the Buy tab."]
    elseif s == "error" then text = cur.err or L["Purchase failed."] end
    modal.info:SetText(text)
    modal.extra:SetShown(vendor)
    modal.Set(modal.extra, L["Buy anyway"], vendor)
    modal.Set(modal.ok, vendor and L["Find the NPC"] or s == "quoted" and L["Buy"] or L["Confirm"], vendor or s == "quoted" or s == "confirm")
end

local startPurchase
local function buildModal()
    modal = AL.CreateModal(panel)
    modal.cancel:SetScript("OnClick", closeModal)
    modal:SetScript("OnHide", function() if cur then closeModal() end end)
    modal.ok:SetScript("OnClick", function()
        if not cur then return end
        if cur.stage == "vendor" then
            -- refused here: show the way to the vendor instead
            local src = cur.vendor.src
            if src and CW.Sources.SetWaypoint(src) then say(format(L["Waypoint set: %s."], CW.Sources.Describe(src)))
            else say(src and format(L["Go to %s."], CW.Sources.Describe(src)) or L["A vendor sells it cheaper: check a merchant."]) end
        elseif cur.stage == "quoted" then
            startPurchase()
        elseif cur.stage == "confirm" then
            cur.stage = "buying"
            AH().ConfirmCommoditiesPurchase(cur.itemID, cur.got)
            updateModal()
        end
    end)
    modal.extra:SetScript("OnClick", function() -- "Buy anyway": the quote is loaded, go straight to the purchase
        if not (cur and cur.stage == "vendor" and cur.got) then return end
        cur.force = true
        startPurchase()
    end)
end

--- Search results are in (event, or the timer when the event never came): price the purchase and ask the game for the final price.
--- `final` = take what is loaded even if the game still has more to send.
function AL.OnQuote(itemID, final)
    if not (cur and cur.itemID == itemID and cur.stage == "searching") then return end
    local total, got, full = AL.Quote(itemID, cur.qty)
    if got < cur.qty and not full and not final then AH().RequestMoreCommoditySearchResults(itemID); return end
    local beat = got > 0 and AL.VendorBeats(itemID, total, got)
    if got == 0 then cur.stage, cur.err = "error", L["No listing found."]
    elseif beat then cur.stage, cur.vendor, cur.total, cur.got = "vendor", beat, total, got -- refused unless the player forces it
    else cur.stage, cur.total, cur.got = "quoted", total, got end -- StartCommoditiesPurchase is protected: it needs the player's click
    updateModal()
end

--- Click: ask the game for the final price (protected function, hence a click); gives up with a message when it never answers.
function startPurchase()
    cur.stage = "starting"
    AH().StartCommoditiesPurchase(cur.itemID, cur.got)
    local c = cur
    C_Timer.After(4, function()
        if cur == c and c.stage == "starting" then c.stage, c.err = "error", L["The game did not answer, try again."]; updateModal() end
    end)
    updateModal()
end

--- First click: open the purchase dialog; the quote and the final price are fetched by themselves, Confirm waits for them.
local function onClick(btn)
    local it, C = btn.item, AH()
    if not it then return end
    if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then
        say(L["The auction house is busy, try again in a moment."]); return
    end
    if not modal then buildModal() end
    cur = { it = it, itemID = it.itemID, qty = it.missing, stage = "searching" }
    local sorts = Enum and Enum.AuctionHouseSortOrder and { { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false } } or {}
    C.SendSearchQuery(C.MakeItemKey(it.itemID), sorts, true)
    modal:Show(); updateModal()
    local c = cur
    C_Timer.After(2, function() if cur == c and c.stage == "searching" then AL.OnQuote(c.itemID, true) end end) -- the results event may never come
end

--- Open the purchase of `qty` x `itemID` (what the Buy button of a row does): used by the profession guide.
function AL.Buy(itemID, qty)
    -- the purchase dialog lives inside the Shopping list tab: bring the tab up, or the click would buy into a hidden panel
    if panel and not panel:IsShown() and AL.showTab then AL.showTab() end
    local name, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(itemID)
    onClick({ item = { itemID = itemID, missing = qty, need = qty, have = 0, name = name or ("item " .. itemID), icon = icon } })
end

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = Theme.CreateIconFrame(r, 32)
    r.icon:SetPoint("LEFT", 8, 0)
    r.btn = Theme.CreatePrimaryButton(r, 96, 26, L["Buy"])
    r.btn:SetPoint("RIGHT", -8, 0)
    r.btn:SetScript("OnClick", onClick)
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
    end)
    r:SetScript("OnLeave", CW.Tooltip.Hide)
    return r
end

local function bindRow(r, it)
    r.itemID, r.btn.item = it.itemID, it
    r.icon.tex:SetTexture(it.icon or 134400)
    r.name:SetText(it.name)
    local text = it.search and format(L["Wanted %d"], it.missing) or format(L["Missing %d (%d / %d)"], it.missing, it.have, it.need)
    if it.unit then text = text .. "  -  " .. CW.MaterialsPanel.Money(it.unit) .. " " .. L["ea"] end
    r.sub:SetText(text)
end

--- Real tab of the auction house, built like Auctionator's (LibAHTab): Blizzard's tab template, chained after the last tab.
--- With LibAHTab present (Auctionator ships it) we share its chain; otherwise the same few steps are done here.
--- Makes our tabs stand out from the game's: gold label and glow, gold edge line.
local function accent(tab)
    if type(tab) ~= "table" or not tab.CreateTexture then return end
    local glow = tab:CreateTexture(nil, "OVERLAY"); glow:SetAllPoints(); glow:SetBlendMode("ADD"); glow:SetColorTexture(Theme.Color("gold")); glow:SetAlpha(0.22)
    local line = tab:CreateTexture(nil, "OVERLAY"); line:SetHeight(2); line:SetPoint("BOTTOMLEFT", 6, 2); line:SetPoint("BOTTOMRIGHT", -6, 2)
    line:SetColorTexture(Theme.Color("goldBright"))
    local function paint() local fs = tab.GetFontString and tab:GetFontString(); if fs then fs:SetTextColor(Theme.Color("goldBright")) end end
    paint()
    if hooksecurefunc then
        for _, fn in ipairs({ "PanelTemplates_SelectTab", "PanelTemplates_DeselectTab" }) do
            if _G[fn] then hooksecurefunc(fn, function(t) if t == tab then paint() end end) end
        end
    end
end

function AL.CreateTab(hf, panel, label, key)
    local lib = _G.LibStub and _G.LibStub("LibAHTab-1-0", true)
    if lib and lib.CreateTab then
        local ok, tab = pcall(lib.CreateTab, lib, "TemperedWorks" .. key, panel, label, label)
        AL.showTab = function() if lib.SetSelected then pcall(lib.SetSelected, lib, "TemperedWorks" .. key) end end
        accent(ok and tab or _G["TemperedWorks" .. key .. "Tab"] or (lib.tabs and lib.tabs["TemperedWorks" .. key]))
        return
    end
    local offset = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) and 3 or -14
    local tab = CreateFrame("Button", "TemperedWorks" .. key .. "Tab", hf, "AuctionHouseFrameDisplayModeTabTemplate")
    tab:SetPoint("TOPLEFT", AL.lastTab or hf.Tabs[#hf.Tabs], "TOPRIGHT", offset, 0) -- our tabs chain one after the other
    AL.lastTab = tab
    tab:SetText(label)
    PanelTemplates_TabResize(tab, 20, nil, 70)
    PanelTemplates_DeselectTab(tab)
    accent(tab)
    panel:Hide()
    AL.showTab = function() if tab:GetScript("OnClick") then tab:GetScript("OnClick")(tab) end end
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
    panel:SetScript("OnHide", closeModal)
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
mod:On("AUCTION_HOUSE_CLOSED", function() closeModal(); results, AL.searching = nil, nil end)
mod:On("BAG_UPDATE_DELAYED", function() refresh() end)

mod:On("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, _, itemID) AL.OnQuote(itemID) end)
mod:On("ITEM_SEARCH_RESULTS_UPDATED", function()
    if cur and cur.stage == "searching" then cur.stage = "item"; updateModal() end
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
        updateModal()
    end
end)
mod:On("COMMODITY_PRICE_UNAVAILABLE", function()
    if cur then cur.stage, cur.err = "error", L["The price changed, search again."]; updateModal() end
end)
mod:On("COMMODITY_PURCHASE_SUCCEEDED", function()
    -- the purchase comes by mail: the profession guide counts it as bought from now on
    local c = cur
    local guide = CW.ProfGuideModule
    if c and c.itemID and guide and guide.OnPurchased then pcall(guide.OnPurchased, guide, c.itemID, c.got or c.qty) end
    cur = nil
    if modal then modal:Hide() end
    refresh()
end)
mod:On("COMMODITY_PURCHASE_FAILED", function()
    if cur then cur.stage, cur.err = "error", L["Purchase failed."]; updateModal() end
end)
