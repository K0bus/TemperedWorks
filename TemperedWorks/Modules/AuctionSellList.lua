local ADDON_NAME, CW = ...
local L = CW.L

-- Auction house tab "To sell": the sellable items in your bags (commodities and gear), one thin row each, grouped by category. Each row says whether the auction (after
-- the cut) or a vendor pays more, from Auctionator's estimate; Check looks up the real lowest listing, then Sell / Confirm post the whole stack at
-- that price (matched, never undercut). Every sale takes explicit clicks: Check -> Sell (shows quantity, price, deposit) -> Confirm.
local Theme = CW.Theme
local SL = {}
CW.AuctionSellList = SL
local pcall, format, floor = pcall, string.format, math.floor
local ROW_H = 24

local M = CW.Modules.Register("AuctionSellList", {
    category = "economy",
    title = L["Auction house sell list"],
    desc = L["Adds a To sell tab to the auction house: your commodities by category, auction vs vendor, sold in two clicks."],
    default = false,
    defaults = { duration = 2, minGain = 0 },
    options = {
        { key = "duration", basic = true, group = L["Sale"], type = "choice", choices = { { 1, L["12 hours"] }, { 2, L["24 hours"] }, { 3, L["48 hours"] } },
          label = L["Duration"], hint = L["How long the auction lasts."] },
        { key = "minGain", group = L["Sale"], type = "number", min = 0, max = 100, step = 1, label = L["Minimum gain over the vendor (%)"],
          hint = L["The auction is advised only when it nets at least this much more than the vendor pays."] },
    },
})

--- Pure: where an item sells best. market / vendor in copper per item (nil = unknown), cut = the auction house's share, minGain in percent.
--- Returns { verdict = "auction" | "vendor" | "unknown", net = per item after the cut, gain = net - vendor (nil without a vendor price) }.
function SL.Verdict(market, vendor, cut, minGain)
    local net = market and market * (1 - cut)
    local out = { verdict = "unknown", net = net, gain = net and vendor and net - vendor or nil }
    if net and (not vendor or net >= vendor * (1 + (minGain or 0) / 100)) and net > (vendor or 0) - 1e-9 then out.verdict = "auction"
    elseif vendor then out.verdict = "vendor" end
    return out
end

--- Pure: rows grouped by category. items = { { name, count, category (display name), order (category sort key), gain (per item, may be nil) } }.
--- Returns the flat list: a { header } entry per category (by `order`, then name), then its items alphabetically (rows never move while prices arrive).
function SL.Group(items)
    local cats, order = {}, {}
    for _, it in ipairs(items) do
        local c = cats[it.category]
        if not c then c = { name = it.category, order = it.order or 99, items = {} }; cats[it.category] = c; order[#order + 1] = c end
        c.items[#c.items + 1] = it
    end
    table.sort(order, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.name < b.name end)
    local out = {}
    for _, c in ipairs(order) do
        table.sort(c.items, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return (a.key or 0) .. "" < (b.key or 0) .. "" -- same name (several pieces of gear): stable
        end)
        out[#out + 1] = { header = c.name, n = #c.items }
        for _, it in ipairs(c.items) do out[#out + 1] = it end
    end
    return out
end

local AH = function() return _G.C_AuctionHouse end
local panel, list, summary, empty
local prices = {}   -- itemID -> lowest listing (copper per item), from Check
local cur           -- { itemID, stage = checking | confirm, qty, loc }
local COMMODITY_FALLBACK = { [0] = true, [3] = true, [5] = true, [7] = true, [9] = true, [16] = true } -- when the client cannot tell: consumables, gems, reagents, trade goods, recipes, glyphs

local function money(c) return CW.MaterialsPanel.Money(floor(c + 0.5)) end

--- Sellable things in the bags: commodities merged by item, other items (gear...) one row per slot. Same containers as the bag window.
--- { key, itemID, name, icon, count, loc, isItem, category, order, market, vendor, v = Verdict }.
local function scanBag(st, bag)
    local C, merged, out = C_Container, st.merged, st.out
    local status = AH() and AH().GetItemCommodityStatus
    local E = Enum and Enum.ItemCommodityStatus
    do
        for slot = 1, C.GetContainerNumSlots(bag) or 0 do
            local info = C.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isBound and not info.isLocked then
                local m = merged[info.itemID]
                if m then m.count = m.count + (info.stackCount or 1)
                else
                    local loc = ItemLocation and ItemLocation:CreateFromBagAndSlot(bag, slot)
                    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(info.itemID)
                    local ok, st = false, nil
                    if status and loc then ok, st = pcall(status, loc) end
                    local kind -- "commodity" | "item" | nil (not for sale)
                    if ok and st == (E and E.Commodity or 2) then kind = "commodity"
                    elseif ok and st == (E and E.Item or 1) then kind = "item"
                    elseif COMMODITY_FALLBACK[classID or -1] then kind = "commodity" -- unknown to the client (item data not loaded yet)
                    elseif classID == 2 or classID == 4 then kind = "item" end
                    if kind then
                        local name = C_Item.GetItemInfo(info.itemID)
                        m = { key = kind == "item" and ("i" .. bag .. ":" .. slot) or info.itemID, itemID = info.itemID, name = name or ("Item " .. info.itemID),
                            icon = info.iconFileID, count = info.stackCount or 1, loc = loc, isItem = kind == "item", quality = info.quality or 1 }
                        if kind == "commodity" then merged[info.itemID] = m end
                        out[#out + 1] = m
                    end
                end
            end
        end
    end
end

--- (Re)computes an entry's prices and verdict; cheap, so a click can refresh without rescanning the bags.
function SL.Price(m)
    local cut, minGain = CW.ShoppingList.GetAHCut(), M.db and M.db.minGain or 0
    m.market = prices[m.itemID] or CW.ShoppingList.GetAHPrice(m.itemID)
    m.checked = prices[m.itemID] ~= nil
    m.vendor = CW.ShoppingList.GetVendorSellPrice(m.itemID)
    m.v = SL.Verdict(m.market, m.vendor, cut, minGain)
    m.gain = m.v.gain
end

local function finish(out)
    local titles, index = {}, {}
    if CW.Bags then for i, c in ipairs(CW.Bags.CATEGORIES) do titles[c.key], index[c.key] = c.title, i end end
    for _, m in ipairs(out) do
        local k = CW.Bags and CW.Bags.Category(m) or "misc"
        m.category, m.order = titles[k] or k, index[k] or 99 -- same categories and order as the bag window
        SL.Price(m)
    end
    return out
end

local function bagIDs() return CW.Bags and CW.Bags.BagIDs() or { 0, 1, 2, 3, 4 } end

function SL.Gather()
    local st = { merged = {}, out = {} }
    if not C_Container then return st.out end
    for _, bag in ipairs(bagIDs()) do scanBag(st, bag) end
    return finish(st.out)
end

local busy, scanning
local scan, scanned -- price scan: { queue, total, e, token } | nil ; scanned = done once since the auction house opened
local function updateBusy()
    if not busy then return end
    local on = scanning or scan
    busy:SetShown(on and true or false); busy:EnableMouse(on and true or false) -- the veil blocks the list while the prices are read
    busy.text:SetText(scan and format(L["Scanning prices %d/%d"], scan.total - #scan.queue, scan.total) or (L["Reading your bags"] .. "..."))
end
local last
local function show(items)
    last = items
    local rows = SL.Group(items)
    list:SetItems(rows, true)
    empty:SetShown(#items == 0)
    local n = 0
    for _, it in ipairs(items) do if it.v.verdict == "auction" then n = n + 1 end end
    summary:SetText(#items > 0 and format(L["%d items, %d better at the auction"], #items, n) or "")
end

local refresh
local function redraw()
    if not (panel and panel:IsShown()) then return end
    if not last then return refresh() end
    for _, m in ipairs(last) do SL.Price(m) end
    show(last)
end

--- One bag per frame behind the animated goblin, so the game never freezes while the list is built.
function refresh()
    if not (panel and panel:IsShown()) or scanning then return end
    local ids, st, i = bagIDs(), { merged = {}, out = {} }, 0
    if not (C_Container and C_Timer) then show(SL.Gather()) return end
    scanning = true; updateBusy()
    local function step()
        i = i + 1
        if not panel:IsShown() then scanning = false; updateBusy() return end
        if i > #ids then scanning = false; updateBusy(); show(finish(st.out)); SL.AutoScan() return end
        scanBag(st, ids[i])
        C_Timer.After(0, step)
    end
    C_Timer.After(0, step)
end

-- Event bursts (item info arrives one item at a time) collapse into one rebuild.
local pending
local function refreshSoon()
    if pending or not (panel and panel:IsShown()) then return end
    pending = true
    C_Timer.After(0.4, function() pending = false; refresh() end)
end

local function sendQuery(it)
    local C = AH()
    local okKey, key = false, nil
    if it.isItem and C.GetItemKeyFromItem then okKey, key = pcall(C.GetItemKeyFromItem, it.loc) end -- keeps the item level of this piece
    C.SendSearchQuery(okKey and key or C.MakeItemKey(it.itemID), {}, true)
end

--- Real lowest price of every item, one search at a time (the auction house throttles); each search times out so one silent item never stalls it.
local function scanNext()
    if not scan then return end
    local e = table.remove(scan.queue, 1)
    if not e then scan, scanned = nil, true; updateBusy(); redraw() return end
    scan.token = (scan.token or 0) + 1
    scan.e = nil
    updateBusy()
    local C = AH()
    if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then
        table.insert(scan.queue, 1, e); local tok = scan.token
        scan.waiting = true -- AUCTION_HOUSE_THROTTLED_SYSTEM_READY resumes at once; the timer is only a safety net
        C_Timer.After(1, function() if scan and scan.token == tok then scanNext() end end) return
    end
    scan.e, scan.waiting = e, false
    sendQuery(e)
    local tok = scan.token
    C_Timer.After(2, --[[ no answer = no listing, most likely ]] function() if scan and scan.token == tok then scanNext() end end)
end

function SL.StartScan()
    if scan or not last or #last == 0 or not AH() then return end
    local queue, seen = {}, {}
    -- only what the estimate says is worth auctioning; the rest (vendor wins, or no estimate) is checked per item with Sell
    for _, it in ipairs(last) do
        if it.itemID and it.v and it.v.verdict == "auction" and not seen[it.itemID] then seen[it.itemID] = true; queue[#queue + 1] = it end
    end
    if #queue == 0 then scanned = true return end
    scan = { queue = queue, total = #queue }
    scanNext()
end

--- First opening since the auction house opened: scanning the prices is not optional.
function SL.AutoScan() if not scanned then SL.StartScan() end end

local function scanResult(id, price)
    if not (scan and scan.e and scan.e.itemID == id) then return false end
    if price then prices[id] = price end
    scanNext()
    return true
end

local modal
local function closeModal() cur = nil; if modal then modal:Hide() end end

--- Fills the sale modal from `cur`: checking (price unknown yet), confirm (price known) or none (no listing).
local function updateModal()
    if not (modal and cur) then return end
    local it = cur.it
    modal.icon:SetTexture(it.icon or 134400)
    modal.name:SetText(it.name .. (cur.qty > 1 and ("  x" .. cur.qty) or ""))
    local price = cur.stage == "confirm" and prices[it.itemID]
    if price then
        local ok, dep
        if it.isItem then ok, dep = pcall(AH().CalculateItemDeposit, it.loc, M.db.duration, 1)
        else ok, dep = pcall(AH().CalculateCommodityDeposit, it.itemID, M.db.duration, cur.qty) end
        modal.info:SetText(format(L["Lowest listing: %s each"], money(price)) .. "\n" .. format(L["Sell %dx for %s (deposit %s)"], cur.qty, money(price * cur.qty), money(ok and dep or 0)))
    else
        modal.info:SetText(cur.stage == "none" and L["No listing found."] or (L["Checking"] .. "..."))
    end
    modal.Set(modal.ok, nil, price)
end

local function buildModal()
    modal = CW.AuctionList.CreateModal(panel)
    modal.cancel:SetScript("OnClick", closeModal)
    modal.ok:SetScript("OnClick", function()
        local it, C = cur and cur.it, AH()
        if not (it and cur.stage == "confirm" and prices[it.itemID]) then return end
        local ok, err
        if it.isItem then ok, err = pcall(C.PostItem, it.loc, M.db.duration, 1, nil, prices[it.itemID]) -- buyout only
        else ok, err = pcall(C.PostCommodity, it.loc, M.db.duration, cur.qty, prices[it.itemID]) end
        if not ok then CW.Errors.Note(M, err) end
        CW.Toast.Show({ key = "ahSellList", title = "TemperedWorks", text = format(L["Posted %dx at %s each."], cur.qty, money(prices[it.itemID])), duration = 6 })
        prices[it.itemID] = nil
        closeModal(); redraw()
    end)
    modal:SetScript("OnHide", function() cur = nil end)
end

--- First click: open the sale dialog and look up the real lowest listing at once; Confirm stays disabled until it is known.
local function onClick(btn)
    local it, C = btn.item, AH()
    if not it or it.header then return end
    if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then
        CW.Toast.Show({ key = "ahSellList", title = "TemperedWorks", text = L["The auction house is busy, try again in a moment."], duration = 5 }) return
    end
    if not modal then buildModal() end
    cur = { it = it, key = it.key, itemID = it.itemID, stage = "checking", isItem = it.isItem, qty = it.isItem and 1 or it.count }
    sendQuery(it)
    modal:Show(); updateModal()
end

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(ROW_H)
    r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetColorTexture(Theme.Color("bgRow"))
    r.head = Theme.CreateFontString(r, 11, "goldBright"); r.head:SetPoint("LEFT", 8, 0)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(18, 18); r.icon:SetPoint("LEFT", 8, 0); r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.btn = Theme.CreateButton(r, 84, 20, L["Sell"]); r.btn:SetPoint("RIGHT", -6, 0); r.btn:SetScript("OnClick", onClick)
    r.name = Theme.CreateFontString(r, 11, "text"); r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0); r.name:SetWidth(210); r.name:SetWordWrap(false); r.name:SetJustifyH("LEFT")
    r.count = Theme.CreateFontString(r, 11, "muted"); r.count:SetPoint("LEFT", r.name, "RIGHT", 4, 0); r.count:SetWidth(46); r.count:SetJustifyH("RIGHT")
    r.market = Theme.CreateFontString(r, 11, "text"); r.market:SetPoint("LEFT", r.count, "RIGHT", 10, 0); r.market:SetWidth(120); r.market:SetJustifyH("RIGHT")
    r.vendor = Theme.CreateFontString(r, 11, "muted"); r.vendor:SetPoint("LEFT", r.market, "RIGHT", 10, 0); r.vendor:SetWidth(100); r.vendor:SetJustifyH("RIGHT")
    r.verdict = Theme.CreateFontString(r, 11, "text"); r.verdict:SetPoint("LEFT", r.vendor, "RIGHT", 10, 0); r.verdict:SetPoint("RIGHT", r.btn, "LEFT", -8, 0)
    r.verdict:SetWordWrap(false); r.verdict:SetJustifyH("LEFT")
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self) if self.itemID then CW.Tooltip.Item(self, self.itemID) end end)
    r:SetScript("OnLeave", CW.Tooltip.Hide)
    return r
end

local function bindRow(r, it)
    local header = it.header ~= nil
    r.head:SetShown(header)
    for _, k in ipairs({ "icon", "name", "count", "market", "vendor", "verdict" }) do r[k]:SetShown(not header) end
    r.bg:SetColorTexture(Theme.Color(header and "bgTop" or "bgRow"))
    if header then r.btn:Hide(); r.itemID = nil; r.head:SetText(format("%s (%d)", it.header, it.n)) return end
    r.itemID, r.btn.item = it.itemID, it
    r.icon:SetTexture(it.icon or 134400)
    r.name:SetText(it.name); r.count:SetText("x" .. it.count)
    r.market:SetText(it.market and (money(it.market) .. (it.checked and "" or " ~")) or "-")
    r.vendor:SetText(it.vendor and money(it.vendor) or "-")
    local v = it.v
    local text
    if v.verdict == "auction" then
        text = Theme.Hex("done") .. (v.gain and format(L["Auction: +%s each over the vendor"], money(v.gain)) or L["Auction (no vendor price)"]) .. "|r"
    elseif v.verdict == "vendor" then
        text = Theme.Hex("remaining") .. L["Better at a vendor"] .. "|r"
    else
        text = L["No price known"]
    end
    r.verdict:SetText(text)
    r.btn:SetShown(v.verdict ~= "vendor")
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
    local title = Theme.CreateFontString(panel, 14, "goldBright"); title:SetPoint("TOPLEFT", 14, -12); title:SetText(L["To sell"])
    summary = Theme.CreateFontString(panel, 11, "muted"); summary:SetPoint("TOPRIGHT", -112, -15)
    local scanBtn = Theme.CreateButton(panel, 90, 22, L["Scan"]); scanBtn:SetPoint("TOPRIGHT", -14, -11)
    scanBtn:SetScript("OnClick", SL.StartScan)
    local cols = Theme.CreateFontString(panel, 10, "muted"); cols:SetPoint("TOPLEFT", 14, -34)
    cols:SetText(L["Marked ~: Auctionator estimate. Sell looks up the real lowest listing before you confirm."])
    busy = CreateFrame("Frame", nil, panel)
    busy:SetPoint("TOPLEFT", 14, -52); busy:SetPoint("BOTTOMRIGHT", -14, 14)
    busy:SetFrameLevel(panel:GetFrameLevel() + 20)
    busy.img = busy:CreateTexture(nil, "ARTWORK"); busy.img:SetSize(64, 64); busy.img:SetPoint("CENTER", 0, 10)
    Theme.PlayAnim(busy, busy.img, "goblin")
    busy.text = Theme.CreateFontString(busy, 12, "sand"); busy.text:SetPoint("TOP", busy.img, "BOTTOM", 0, -4); busy.text:SetText(L["Reading your bags"] .. "...")
    busy:Hide()
    empty = Theme.CreateFontString(panel, 12, "muted"); empty:SetPoint("CENTER"); empty:SetText(L["No commodity to sell in your bags."])
    list = CW.VirtualList.Create(panel, ROW_H + 2, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", 14, -52)
    list.frame:SetPoint("BOTTOMRIGHT", -14, 14)
    CW.AuctionList.CreateTab(hf, panel, L["To sell"], "Sell")
    panel:SetScript("OnShow", refresh)
    panel:SetScript("OnHide", closeModal)
end

M:On("AUCTION_HOUSE_SHOW", function() build() end)
M:On("AUCTION_HOUSE_THROTTLED_SYSTEM_READY", function() if scan and scan.waiting then scanNext() end end)
M:On("AUCTION_HOUSE_CLOSED", function() closeModal(); prices, scan, scanned = {}, nil, false; updateBusy() end)
M:On("BAG_UPDATE_DELAYED", refreshSoon)
M:On("GET_ITEM_INFO_RECEIVED", refreshSoon)
M:On("ITEM_SEARCH_RESULTS_UPDATED", function(_, _, itemKey)
    if not (itemKey and itemKey.itemID) then return end
    local info = AH().GetItemSearchResultInfo(itemKey, 1)
    if scanResult(itemKey.itemID, info and info.buyoutAmount) then return end
    if not (cur and cur.isItem and cur.stage == "checking" and itemKey.itemID == cur.itemID) then return end
    if info and info.buyoutAmount then prices[itemKey.itemID] = info.buyoutAmount; cur.stage = "confirm" else cur.stage = "none" end
    updateModal(); redraw()
end)
M:On("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, _, id)
    local info = AH().GetCommoditySearchResultInfo(id, 1)
    if scanResult(id, info and info.unitPrice) then return end
    if not (cur and not cur.isItem and cur.itemID == id and cur.stage == "checking") then return end
    if info and info.unitPrice then prices[id] = info.unitPrice; cur.stage = "confirm" else cur.stage = "none" end
    updateModal(); redraw()
end)
