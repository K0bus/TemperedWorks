local ADDON_NAME, CW = ...
local L = CW.L

-- Auction house tab "To sell": the commodities in your bags, one thin row each, grouped by category. Each row says whether the auction (after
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
--- Returns the flat list: a { header } entry per category (by `order`, then name), then its items best total gain first, then by name.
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
            local ga, gb = (a.gain or -1e12) * a.count, (b.gain or -1e12) * b.count
            if ga ~= gb then return ga > gb end
            return a.name < b.name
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
local COMMODITY_FALLBACK = { [0] = true, [5] = true, [7] = true, [9] = true } -- when the client cannot tell: consumables, reagents, trade goods, recipes

local function money(c) return CW.MaterialsPanel.Money(floor(c + 0.5)) end

--- Commodities in the bags, merged by item: { itemID, name, icon, count, loc, category, order, market, vendor, v = Verdict }.
function SL.Gather()
    local C, merged, out = C_Container, {}, {}
    if not C then return out end
    local status = AH() and AH().GetItemCommodityStatus
    for bag = 0, NUM_BAG_SLOTS or 4 do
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
                    local commodity = ok and st ~= nil and st == (Enum and Enum.ItemCommodityStatus and Enum.ItemCommodityStatus.Commodity or 2) or (not ok and COMMODITY_FALLBACK[classID or -1])
                    if commodity then
                        local name = C_Item.GetItemInfo(info.itemID)
                        m = { itemID = info.itemID, name = name or ("Item " .. info.itemID), icon = info.iconFileID, count = info.stackCount or 1, loc = loc,
                            class = classID or 15 }
                        merged[info.itemID] = m; out[#out + 1] = m
                    end
                end
            end
        end
    end
    local cut, minGain = CW.ShoppingList.GetAHCut(), M.db and M.db.minGain or 0
    for _, m in ipairs(out) do
        m.category = (GetItemClassInfo and GetItemClassInfo(m.class)) or tostring(m.class)
        m.order = m.class == 7 and 0 or m.class
        m.market = prices[m.itemID] or CW.ShoppingList.GetAHPrice(m.itemID)
        m.checked = prices[m.itemID] ~= nil
        m.vendor = CW.ShoppingList.GetVendorSellPrice(m.itemID)
        m.v = SL.Verdict(m.market, m.vendor, cut, minGain)
        m.gain = m.v.gain
    end
    return out
end

local function refresh()
    if not (panel and panel:IsShown()) then return end
    local items = SL.Gather()
    local rows = SL.Group(items)
    list:SetItems(rows, true)
    empty:SetShown(#items == 0)
    local n = 0
    for _, it in ipairs(items) do if it.v.verdict == "auction" then n = n + 1 end end
    summary:SetText(#items > 0 and format(L["%d items, %d better at the auction"], #items, n) or "")
end

local function label(it)
    if it.v.verdict == "vendor" then return nil end
    if cur and cur.itemID == it.itemID then
        if cur.stage == "confirm" then return L["Confirm"] end
        if cur.stage == "checking" then return "..." end
    end
    return it.checked and L["Sell"] or L["Check"]
end

local function onClick(btn)
    local it, C = btn.item, AH()
    if not it or it.header then return end
    if cur and cur.itemID == it.itemID and cur.stage == "confirm" then
        local ok, err = pcall(C.PostCommodity, it.loc, M.db.duration, cur.qty, prices[it.itemID])
        if not ok then CW.Errors.Note(M, err) end
        CW.Toast.Show({ key = "ahSellList", title = "TemperedWorks", text = format(L["Posted %dx at %s each."], cur.qty, money(prices[it.itemID])), duration = 6 })
        cur, prices[it.itemID] = nil, nil
    elseif it.checked and it.v.verdict ~= "vendor" then
        cur = { itemID = it.itemID, stage = "confirm", qty = it.count } -- the row now shows the exact sale
    else
        if C.IsThrottledMessageSystemReady and not C.IsThrottledMessageSystemReady() then
            CW.Toast.Show({ key = "ahSellList", title = "TemperedWorks", text = L["The auction house is busy, try again in a moment."], duration = 5 }) return
        end
        cur = { itemID = it.itemID, stage = "checking" }
        C.SendSearchQuery(C.MakeItemKey(it.itemID), {}, true)
    end
    refresh()
end

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(ROW_H)
    r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetColorTexture(Theme.Color("bgRow"))
    r.head = Theme.CreateFontString(r, 11, "goldBright"); r.head:SetPoint("LEFT", 8, 0)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(18, 18); r.icon:SetPoint("LEFT", 8, 0); r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.btn = Theme.CreateButton(r, 84, 20, L["Check"]); r.btn:SetPoint("RIGHT", -6, 0); r.btn:SetScript("OnClick", onClick)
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
    if cur and cur.itemID == it.itemID and cur.stage == "confirm" then
        local ok, dep = pcall(AH().CalculateCommodityDeposit, it.itemID, M.db.duration, cur.qty)
        text = Theme.Hex("goldBright") .. format(L["Sell %dx for %s (deposit %s)"], cur.qty, money(prices[it.itemID] * cur.qty), money(ok and dep or 0)) .. "|r"
    elseif v.verdict == "auction" then
        text = Theme.Hex("done") .. (v.gain and format(L["Auction: +%s each over the vendor"], money(v.gain)) or L["Auction (no vendor price)"]) .. "|r"
    elseif v.verdict == "vendor" then
        text = Theme.Hex("remaining") .. L["Better at a vendor"] .. "|r"
    else
        text = L["No price known"]
    end
    r.verdict:SetText(text)
    local lb = label(it)
    r.btn:SetShown(lb ~= nil)
    if lb then r.btn.text:SetText(lb) end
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
    summary = Theme.CreateFontString(panel, 11, "muted"); summary:SetPoint("TOPRIGHT", -14, -15)
    local cols = Theme.CreateFontString(panel, 10, "muted"); cols:SetPoint("TOPLEFT", 14, -34)
    cols:SetText(L["Marked ~: Auctionator estimate. Check looks up the real lowest listing."])
    empty = Theme.CreateFontString(panel, 12, "muted"); empty:SetPoint("CENTER"); empty:SetText(L["No commodity to sell in your bags."])
    list = CW.VirtualList.Create(panel, ROW_H + 2, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", 14, -52)
    list.frame:SetPoint("BOTTOMRIGHT", -14, 14)
    CW.AuctionList.CreateTab(hf, panel, L["To sell"], "Sell")
    panel:SetScript("OnShow", refresh)
    panel:SetScript("OnHide", function() cur = nil end)
end

M:On("AUCTION_HOUSE_SHOW", function() build() end)
M:On("AUCTION_HOUSE_CLOSED", function() cur = nil; prices = {} end)
M:On("BAG_UPDATE_DELAYED", function() refresh() end)
M:On("GET_ITEM_INFO_RECEIVED", function() refresh() end)
M:On("COMMODITY_SEARCH_RESULTS_UPDATED", function(_, _, id)
    if not (cur and cur.itemID == id and cur.stage == "checking") then return end
    local info = AH().GetCommoditySearchResultInfo(id, 1)
    cur = nil
    if info and info.unitPrice then prices[id] = info.unitPrice end
    refresh()
end)
