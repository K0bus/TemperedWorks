local ADDON_NAME, CW = ...
local L = CW.L

-- Waylaid crates, inside the Advisor window's "Crates" tab. Three sub-tabs:
--   Overview  one banner per category (plants, ore...), one card per crate rank with every lot, its price and the cheapest marked
--   Table     every lot of every crate on one thin line, sortable
--   Rewards   the reputation ranks, what favor buys (items, then recipes per profession), prices and ranks needed
--   Guide     what the system is and how to get favor cheaply (Data/SupplyCratesGuide.lua)
-- Prices come from the Advisor (A.CrateEval): Auctionator, cheapest lot, refund, Performance Bonus.
local Theme = CW.Theme
local V = {}
CW.CratesView = V

local CreateFrame, ipairs, format, floor, ceil, max = CreateFrame, ipairs, string.format, math.floor, math.ceil, math.max
local GAP, PER_ROW, ROW_H, LOT_H, HEAD_H = 8, 4, 18, 19, 48
local sub, status, hubScroll, hubContent, tableScroll, tableContent, guideScroll, guideContent, rewScroll, rewContent
local heads, cards, trows, hdrs, gcards = {}, {}, {}, {}, {}
local rew = { labels = {}, ranks = {}, items = {}, profs = {}, recipes = {}, heads = {} } -- Rewards sub-tab widgets
V.mode, V.sort, V.desc = "hub", "pf", false
V.open = {} -- profession skill line -> its recipe list is unfolded in the Rewards tab

-- category -> banner skill line (tint + silhouette), kinds it holds (plants split in two from the expert rank)
local CATS = {
    { id = "plants", line = 182, title = L["Plants"], kinds = { "plants", "earthyPlants", "floweringPlants" } },
    { id = "ore", line = 186, title = L["Ore"], kinds = { "ore" } },
    { id = "textiles", line = 197, title = L["Textiles"], kinds = { "textiles" } },
    { id = "curiosities", line = 333, title = L["Curiosities"], kinds = { "curiosities" } },
    { id = "fabrics", line = 165, title = L["Cloth and hides"], kinds = { "fabrics" } },
    { id = "ingots", line = 164, title = L["Bars"], kinds = { "ingots" } },
    { id = "parts", line = 202, title = L["Engineering parts"], kinds = { "parts" } },
}
local KIND_CAT, KIND_NAME = {}, { earthyPlants = L["Earthy plants"], floweringPlants = L["Flowering plants"] }
for i, c in ipairs(CATS) do for _, k in ipairs(c.kinds) do KIND_CAT[k] = i end end
local RANK = { L["Apprentice"], L["Journeyman"], L["Expert"], L["Artisan"] }
local LEVEL = { 10, 10, 20, 35 }

local function money(c) return CW.Loot and CW.Loot.Money and CW.Loot.Money(c) or tostring(floor(c or 0)) end

--- Lot prices on the cards drop the copper once there is gold: the item name gets the room.
local function lotMoney(c)
    if c >= 10000 then c = floor(c / 100) * 100 end
    return money(c)
end

local function itemName(id)
    local n = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)
    if not n and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end -- the name arrives with GET_ITEM_INFO_RECEIVED
    return n or ("#" .. id)
end

-- the game's item quality colours (grey, white, green, blue, purple, orange): fixed by the game, not by our theme
local QUALITY_HEX = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000" }

--- The game's own item name (localized) from the item id, in its quality colour; `fallback` until the client has loaded the item
--- (it fires GET_ITEM_INFO_RECEIVED then, which redraws the view through V:Dirty). `quality` = the one we know, used when the client has none.
local function gameName(id, fallback, quality)
    local name, _, q = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)
    if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    local hex = QUALITY_HEX[tonumber(q) or quality or -1]
    name = name or fallback
    return hex and ("|cff" .. hex .. name .. "|r") or name
end

--- Pure: is the recipe known, from the lines of the item's tooltip? The game writes "Already known" (ITEM_SPELL_KNOWN) on a
--- recipe you have learned. nil when the tooltip has no lines (item not loaded): we cannot tell.
function V.KnownFromLines(lines, knownText)
    if not (lines and #lines > 1 and knownText) then return nil end
    for _, ln in ipairs(lines) do
        if ln.leftText == knownText then return true end
    end
    return false
end

local knownCache = {} -- itemID -> true/false, cleared each time the window is opened
function V.IsKnown(itemID)
    local c = knownCache[itemID]
    if c ~= nil then return c end
    local T = C_TooltipInfo and C_TooltipInfo.GetItemByID
    if not T then return nil end
    local ok, data = pcall(T, itemID)
    local known = ok and data and V.KnownFromLines(data.lines, ITEM_SPELL_KNOWN)
    if known ~= nil then knownCache[itemID] = known end
    return known
end

local function itemIcon(id)
    return (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function lotTip(self)
    if not self.itemID then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink("item:" .. self.itemID)
    GameTooltip:Show()
end

----------------------------------------------------------------------
-- Data (pure: the Advisor's evaluation, plus each lot's own price and cost per favor)
----------------------------------------------------------------------
--- One entry per crate, in the data's order: { crate, cat, e = CrateEval or nil, favor, lots = { { id, qty, unit, total, pf, best } } }.
function V.Build(A, data, price, bonus, cratePrice)
    local out = {}
    for _, crate in ipairs(data.crates) do
        local e = A.CrateEval(data, crate, price, bonus, cratePrice and cratePrice(crate.id))
        local base = data.favor[crate.fam][crate.rank]
        local favor = base and base * (1 + (bonus or 0) / 100)
        local ent = { crate = crate, cat = KIND_CAT[crate.kind], e = e, favor = favor, lots = {} }
        for _, lot in ipairs(crate.lots) do
            local unit = price(lot[1])
            local total = unit and unit * lot[2]
            local pf = total and favor and (total + (cratePrice and cratePrice(crate.id) or 0) - base * data.refundPerFavor) / favor
            ent.lots[#ent.lots + 1] = { id = lot[1], qty = lot[2], unit = unit, total = total, pf = pf, best = e and e.lot == lot or false }
        end
        out[#out + 1] = ent
    end
    return out
end

local function favorText(favor)
    return favor and format(L["%s favor"], format("%g", favor)) or "?"
end

local function perFavorText(e)
    if e and e.perFavor then return format(L["%s / favor"], money(max(0, e.perFavor))) end
    return e and L["Reward unknown"] or L["No price"]
end

----------------------------------------------------------------------
-- Overview
----------------------------------------------------------------------
local function newHead()
    local h = CreateFrame("Frame", nil, hubContent, "BackdropTemplate")
    if not Theme.ApplyBanner(h) then
        Theme.ApplyBackdrop(h, "bgRow", "border")
        Theme.AddGradient(h, "bgTop", "bgRow")
    end
    local padL = h.banner and 56 or 16
    h.title = Theme.CreateFontString(h, 16, "sand")
    h.title:SetPoint("LEFT", padL, 0)
    h.best = Theme.CreateFontString(h, 12, "goldBright")
    h.best:SetPoint("RIGHT", -18, 0)
    h.best:SetJustifyH("RIGHT")
    return h
end

local function newLot(card)
    local r = CreateFrame("Button", nil, card)
    r:SetHeight(LOT_H)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetTexture(Theme.WHITE)
    r.bg:SetAllPoints()
    r.bg:SetVertexColor(Theme.Color("goldDim"))
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(14, 14)
    r.icon:SetPoint("LEFT", 6, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.price = Theme.CreateFontString(r, 11, "muted")
    r.price:SetPoint("RIGHT", -6, 0)
    r.price:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 11, "muted")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetPoint("RIGHT", r.price, "LEFT", -6, 0)
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", lotTip)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

local function newCard()
    local c = CreateFrame("Frame", nil, hubContent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.rank = Theme.CreateFontString(c, 13, "sand")
    c.rank:SetPoint("TOPLEFT", 12, -10)
    c.sub = Theme.CreateFontString(c, 10, "muted")
    c.sub:SetPoint("TOPLEFT", 12, -27)
    c.favor = Theme.CreateFontString(c, 12, "goldBright")
    c.favor:SetPoint("TOPRIGHT", -12, -11)
    c.favor:SetJustifyH("RIGHT")
    c.div = Theme.CreateDivider(c, "border")
    c.div:SetPoint("TOPLEFT", 10, -44)
    c.div:SetPoint("TOPRIGHT", -10, -44)
    c.lots = {}
    c.cost = Theme.CreateFontString(c, 13, "goldBright")
    c.cost:SetPoint("BOTTOMLEFT", 12, 9)
    return c
end

local function layoutHub()
    local A = V.A
    if not (A and hubContent) then return end
    local W = max(300, hubContent:GetWidth() or 0)
    local per = W < 640 and 3 or PER_ROW
    local cw = floor((W - (per - 1) * GAP) / per)
    local SL = CW.ShoppingList
    local ents = V.Build(A, CW.SupplyCrates, SL.GetBuyPrice, A.db.crateBonus, A.db.crateCount and SL.GetAHPrice or nil)
    local y, nCard = 0, 0
    for ci, cat in ipairs(CATS) do
        local mine, nLots, best = {}, 0, nil
        for _, e in ipairs(ents) do
            if e.cat == ci then
                mine[#mine + 1] = e
                nLots = max(nLots, #e.lots)
                if e.e and e.e.perFavor and (not best or e.e.perFavor < best) then best = e.e.perFavor end
            end
        end
        local h = heads[ci] or newHead()
        heads[ci] = h
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", 0, -y)
        h:SetPoint("TOPRIGHT", 0, -y)
        h:SetHeight(HEAD_H)
        if h.banner then Theme.SetBanner(h, cat.line) end
        h.title:SetText(cat.title)
        h.best:SetText(best and format(L["from %s / favor"], money(max(0, best))) or "")
        h:Show()
        y = y + HEAD_H + GAP
        local cardH = 78 + nLots * LOT_H
        for i, e in ipairs(mine) do
            nCard = nCard + 1
            local c = cards[nCard] or newCard()
            cards[nCard] = c
            local col, row = (i - 1) % per, floor((i - 1) / per)
            c:SetSize(cw, cardH)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", col * (cw + GAP), -(y + row * (cardH + GAP)))
            local cr = e.crate
            c.rank:SetText(RANK[cr.rank])
            c.sub:SetText(KIND_NAME[cr.kind] and format(L["Level %d - %s"], LEVEL[cr.rank], KIND_NAME[cr.kind]) or format(L["Level %d"], LEVEL[cr.rank]))
            c.favor:SetText(favorText(e.favor))
            c.favor:SetTextColor(Theme.Color(e.favor and "goldBright" or "muted"))
            c.cost:SetText(perFavorText(e.e))
            for li, lot in ipairs(e.lots) do
                local r = c.lots[li] or newLot(c)
                c.lots[li] = r
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 6, -(50 + (li - 1) * LOT_H))
                r:SetPoint("TOPRIGHT", -6, -(50 + (li - 1) * LOT_H))
                r.itemID = lot.id
                r.icon:SetTexture(itemIcon(lot.id))
                r.name:SetText(format("%d x %s", lot.qty, itemName(lot.id)))
                r.price:SetText(lot.total and lotMoney(lot.total) or "-")
                r.bg:SetShown(lot.best)
                r.name:SetTextColor(Theme.Color(lot.best and "text" or "muted"))
                r.price:SetTextColor(Theme.Color(lot.best and "done" or "muted"))
                r:Show()
            end
            for li = #e.lots + 1, #c.lots do c.lots[li]:Hide() end
            c:Show()
        end
        y = y + ceil(#mine / per) * (cardH + GAP) + 6
    end
    for i = nCard + 1, #cards do cards[i]:Hide() end
    hubContent:SetHeight(max(1, y))
end

----------------------------------------------------------------------
-- Table: one thin line per lot
----------------------------------------------------------------------
-- key, label, width (0 = takes what is left), alignment
local COLS = {
    { "cat", L["Category"], 112, "LEFT" }, { "rank", L["Rank"], 80, "LEFT" }, { "lvl", L["Lvl"], 32, "RIGHT" },
    { "fav", L["Favor"], 44, "RIGHT" }, { "item", L["Item"], 0, "LEFT" }, { "qty", L["Qty"], 34, "RIGHT" },
    { "unit", L["Unit"], 86, "RIGHT" }, { "total", L["Lot"], 90, "RIGHT" }, { "pf", L["Per favor"], 96, "RIGHT" },
}

local function layoutTable()
    local A = V.A
    if not (A and tableContent) then return end
    local W = max(400, tableContent:GetWidth() or 0)
    local fixed = 0
    for _, c in ipairs(COLS) do fixed = fixed + c[3] + 6 end
    local xs, ws, x = {}, {}, 0
    for i, c in ipairs(COLS) do
        ws[i] = c[3] > 0 and c[3] or max(80, W - fixed)
        xs[i] = x
        x = x + ws[i] + 6
    end
    for i, c in ipairs(COLS) do hdrs[i].text:SetTextColor(Theme.Color(V.sort == c[1] and "sand" or "muted")) end

    local SL = CW.ShoppingList
    local rows = {}
    for _, e in ipairs(V.Build(A, CW.SupplyCrates, SL.GetBuyPrice, A.db.crateBonus, A.db.crateCount and SL.GetAHPrice or nil)) do
        local cr = e.crate
        for li, lot in ipairs(e.lots) do
            rows[#rows + 1] = { cat = KIND_NAME[cr.kind] or CATS[e.cat].title, rank = RANK[cr.rank],
                lvl = LEVEL[cr.rank], fav = e.favor, item = itemName(lot.id), qty = lot.qty, unit = lot.unit, total = lot.total, pf = lot.pf,
                best = lot.best, order = e.cat * 1000 + cr.rank * 100 + li, id = lot.id }
        end
    end
    local key, desc = V.sort, V.desc
    table.sort(rows, function(a, b)
        local va, vb = a[key], b[key]
        if key == "cat" then va, vb = a.order, b.order end
        if va == nil or vb == nil then
            if va == vb then return a.order < b.order end
            return va ~= nil -- nothing (no price, no reward) always last
        end
        if va == vb then return a.order < b.order end
        if desc then return va > vb end
        return va < vb
    end)

    for i, r in ipairs(rows) do
        local row = trows[i]
        if not row then
            row = CreateFrame("Button", nil, tableContent)
            row:SetHeight(ROW_H)
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetTexture(Theme.WHITE)
            row.bg:SetAllPoints()
            row.cells = {}
            for ci, c in ipairs(COLS) do
                local fs = Theme.CreateFontString(row, 11, "text")
                fs:SetJustifyH(c[4])
                fs:SetWordWrap(false)
                row.cells[ci] = fs
            end
            row:SetScript("OnEnter", lotTip)
            row:SetScript("OnLeave", function() GameTooltip:Hide() end)
            trows[i] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -((i - 1) * ROW_H))
        row:SetPoint("TOPRIGHT", 0, -((i - 1) * ROW_H))
        row.itemID = r.id
        row.bg:SetShown(r.best or i % 2 == 0)
        row.bg:SetVertexColor(Theme.Color(r.best and "goldDim" or "bgRow"))
        local vals = { r.cat, r.rank, tostring(r.lvl), r.fav and format("%g", r.fav) or "?", r.item, tostring(r.qty),
            r.unit and money(r.unit) or "-", r.total and money(r.total) or "-", r.pf and money(max(0, r.pf)) or "-" }
        for ci, fs in ipairs(row.cells) do
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", row, "LEFT", xs[ci], 0)
            fs:SetWidth(ws[ci])
            fs:SetText(vals[ci])
            fs:SetTextColor(Theme.Color(r.best and (COLS[ci][1] == "total" and "done" or "text") or "muted"))
        end
        row:Show()
    end
    for i = #rows + 1, #trows do trows[i]:Hide() end
    tableContent:SetHeight(max(1, #rows * ROW_H))
    V.xs, V.ws = xs, ws
    for i, h in ipairs(hdrs) do
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", V.tableHead, "TOPLEFT", xs[i], 0)
        h:SetWidth(ws[i])
    end
end

----------------------------------------------------------------------
-- Rewards: ranks, items, recipes per profession (Data/SupplyCratesRewards.lua)
----------------------------------------------------------------------
local function horde() return UnitFactionGroup and UnitFactionGroup("player") == "Horde" end

local function thousands(n)
    local s = tostring(n)
    while true do
        local r, k = s:gsub("^(-?%d+)(%d%d%d)", "%1 %2")
        s = r
        if k == 0 then return s end
    end
end

local layoutRewards

local function newRewardItem()
    local r = CreateFrame("Button", nil, rewContent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r:SetHeight(40)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(26, 26)
    r.icon:SetPoint("LEFT", 8, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.cost = Theme.CreateFontString(r, 13, "goldBright")
    r.cost:SetPoint("RIGHT", -12, 0)
    r.cost:SetWidth(110)
    r.cost:SetJustifyH("RIGHT")
    r.rank = Theme.CreateFontString(r, 11, "sand")
    r.rank:SetPoint("RIGHT", r.cost, "LEFT", -8, 0)
    r.rank:SetWidth(84)
    r.rank:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r.rank, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.note = Theme.CreateFontString(r, 10, "muted")
    r.note:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 1)
    r.note:SetPoint("RIGHT", r.rank, "LEFT", -8, 0)
    r.note:SetWordWrap(false)
    r:SetScript("OnEnter", lotTip)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

local function newRewardProf()
    local h = CreateFrame("Button", nil, rewContent, "BackdropTemplate")
    h:SetScript("OnClick", function(self)
        V.open[self.line] = not V.open[self.line] or nil
        layoutRewards()
    end)
    if not Theme.ApplyBanner(h) then
        Theme.ApplyBackdrop(h, "bgRow", "border")
        Theme.AddGradient(h, "bgTop", "bgRow")
    end
    local padL = h.banner and 56 or 16
    h.title = Theme.CreateFontString(h, 15, "sand")
    h.title:SetPoint("TOPLEFT", padL, -11)
    h.sub = Theme.CreateFontString(h, 11, "muted")
    h.sub:SetPoint("BOTTOMLEFT", padL, 11)
    h.sub:SetWordWrap(false)
    h.chev = Theme.CreateIcon(h, "chevron_right", 12, "gold")
    h.chev:SetPoint("RIGHT", -14, 0)
    h.tiers = Theme.CreateFontString(h, 12, "text")
    h.tiers:SetPoint("RIGHT", h.chev, "LEFT", -10, 0)
    h.tiers:SetJustifyH("RIGHT")
    h.sub:SetPoint("RIGHT", h.tiers, "LEFT", -12, 0)
    return h
end

local function newRecipeHead()
    local h = CreateFrame("Frame", nil, rewContent)
    h:SetHeight(16)
    h.cost = Theme.CreateFontString(h, 10, "muted")
    h.cost:SetPoint("RIGHT", -12, 0)
    h.cost:SetWidth(70)
    h.cost:SetJustifyH("RIGHT")
    h.rank = Theme.CreateFontString(h, 10, "muted")
    h.rank:SetPoint("RIGHT", h.cost, "LEFT", -8, 0)
    h.rank:SetWidth(80)
    h.rank:SetJustifyH("RIGHT")
    h.skill = Theme.CreateFontString(h, 10, "muted")
    h.skill:SetPoint("RIGHT", h.rank, "LEFT", -8, 0)
    h.skill:SetWidth(84)
    h.skill:SetJustifyH("RIGHT")
    h.name = Theme.CreateFontString(h, 10, "muted")
    h.name:SetPoint("LEFT", 28, 0)
    h.skill:SetText(CW.Upper(L["Skill"]))
    h.rank:SetText(CW.Upper(L["Rank"]))
    h.cost:SetText(CW.Upper(L["Favor"]))
    h.name:SetText(CW.Upper(L["Recipe"]))
    return h
end

local function newRecipeRow()
    local r = CreateFrame("Button", nil, rewContent)
    r:SetHeight(ROW_H)
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetTexture(Theme.WHITE)
    r.bg:SetAllPoints()
    r.bg:SetVertexColor(Theme.Color("bgRow"))
    r.cost = Theme.CreateFontString(r, 11, "goldBright")
    r.cost:SetPoint("RIGHT", -12, 0)
    r.cost:SetWidth(70)
    r.cost:SetJustifyH("RIGHT")
    r.rank = Theme.CreateFontString(r, 11, "sand")
    r.rank:SetPoint("RIGHT", r.cost, "LEFT", -8, 0)
    r.rank:SetWidth(80)
    r.rank:SetJustifyH("RIGHT")
    r.skill = Theme.CreateFontString(r, 11, "muted")
    r.skill:SetPoint("RIGHT", r.rank, "LEFT", -8, 0)
    r.skill:SetWidth(84)
    r.skill:SetJustifyH("RIGHT")
    r.check = Theme.CreateIcon(r, "check", 11, "done")
    r.check:SetPoint("LEFT", 10, 0)
    r.check:Hide()
    r.name = Theme.CreateFontString(r, 11, "text")
    r.name:SetPoint("LEFT", 28, 0)
    r.name:SetPoint("RIGHT", r.skill, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", lotTip)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

function layoutRewards()
    local data = CW.SupplyCratesRewards
    if not (data and rewContent) then return end
    local W = max(300, rewContent:GetWidth() or 0)
    local y = 0
    local function label(i, text)
        local fs = rew.labels[i]
        if not fs then fs = Theme.CreateSectionLabel(rewContent, text); rew.labels[i] = fs end
        fs:SetText(CW.Upper(text))
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", 2, -y)
        y = y + 20
    end

    label(1, L["Reputation ranks"])
    local n = #data.ranks
    local fac = data.faction[horde() and 2 or 1]
    local val = V.Standing(fac)
    local top = data.ranks[n][2]
    if not rew.bar then
        rew.bar = Theme.CreateProgressBar(rewContent, 14, "gold")
        rew.faction = Theme.CreateFontString(rewContent, 12, "sand")
        rew.value = Theme.CreateFontString(rewContent, 12, "goldBright")
        rew.value:SetJustifyH("RIGHT")
        rew.ticks, rew.rname, rew.rnum = {}, {}, {}
        for i = 1, n do
            rew.rname[i] = Theme.CreateFontString(rewContent, 12, "muted")
            rew.rnum[i] = Theme.CreateFontString(rewContent, 10, "muted")
            if i > 1 then
                local t = rew.bar:CreateTexture(nil, "OVERLAY", nil, 3)
                t:SetTexture(Theme.WHITE)
                t:SetSize(2, 20)
                rew.ticks[i] = t
            end
        end
    end
    rew.faction:ClearAllPoints()
    rew.faction:SetPoint("TOPLEFT", 2, -y)
    rew.faction:SetText(horde() and L["Durotar Supply and Logistics"] or L["Azeroth Commerce Authority"])
    rew.value:ClearAllPoints()
    rew.value:SetPoint("TOPRIGHT", rewContent, "TOPLEFT", W - 2, -y)
    rew.value:SetText(val and format("%s / %s", thousands(val), thousands(top)) or L["Reputation not discovered yet"])
    y = y + 20
    -- equal-width segments between the ranks: the notches sit at the thresholds, the fill runs through the segment you are in
    local frac = 0
    if val then
        for i = 1, n - 1 do
            local lo, hi = data.ranks[i][2], data.ranks[i + 1][2]
            if val >= hi then frac = i / (n - 1) elseif val >= lo then frac = (i - 1 + (val - lo) / (hi - lo)) / (n - 1) break end
        end
    end
    for i = 1, n do
        local x = floor((i - 1) / (n - 1) * W)
        local reached = val and val >= data.ranks[i][2]
        local nm, nu = rew.rname[i], rew.rnum[i]
        nm:ClearAllPoints(); nu:ClearAllPoints()
        local a1 = i == 1 and "TOPLEFT" or (i == n and "TOPRIGHT" or "TOP")
        nm:SetPoint(a1, rewContent, "TOPLEFT", x, -y)
        nu:SetPoint(a1, rewContent, "TOPLEFT", x, -(y + 36))
        nm:SetText(data.ranks[i][1])
        nm:SetTextColor(Theme.Color(reached and "sand" or "muted"))
        nu:SetText(thousands(data.ranks[i][2]))
        nu:SetTextColor(Theme.Color(reached and "goldBright" or "muted"))
        if rew.ticks[i] then
            rew.ticks[i]:ClearAllPoints()
            rew.ticks[i]:SetPoint("CENTER", rew.bar, "LEFT", x, 0)
            rew.ticks[i]:SetVertexColor(Theme.Color(reached and "sand" or "border"))
        end
    end
    y = y + 18
    rew.bar:ClearAllPoints()
    rew.bar:SetPoint("TOPLEFT", 0, -y)
    rew.bar:SetPoint("TOPRIGHT", 0, -y)
    rew.bar:SetProgress(frac, 1)
    y = y + 20
    y = y + 18 -- the thresholds row
    rew.hint = rew.hint or Theme.CreateFontString(rewContent, 11, "muted")
    rew.hint:SetWidth(W - 4)
    rew.hint:SetWordWrap(true)
    rew.hint:SetText(L["Crates pay favor, not reputation. It comes from your first crate, craftsman commissions and Forged Delivery Receipts."])
    rew.hint:ClearAllPoints()
    rew.hint:SetPoint("TOPLEFT", 2, -y)
    y = y + max(14, rew.hint:GetStringHeight() or 14) + 12

    label(2, L["Items and utilities"])
    for i, it in ipairs(data.items) do
        local r = rew.items[i] or newRewardItem()
        rew.items[i] = r
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.itemID = type(it.id) == "table" and it.id[horde() and 2 or 1] or it.id
        r.icon:SetTexture(itemIcon(r.itemID))
        r.name:SetText(gameName(r.itemID, it.name))
        r.note:SetText(it.note)
        r.rank:SetText(data.ranks[it.rank][1])
        r.cost:SetText(format(L["%s favor"], thousands(it.cost)))
        r:Show()
        y = y + 40 + 4
    end
    y = y + 10

    label(3, L["Recipes"])
    local nHead, nRow = 0, 0
    local ranks = { data.ranks[1][1], data.ranks[2][1], data.ranks[3][1] }
    for i, p in ipairs(data.professions) do
        local h = rew.profs[i] or newRewardProf()
        rew.profs[i] = h
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", 0, -y)
        h:SetPoint("TOPRIGHT", 0, -y)
        h:SetHeight(HEAD_H + 6)
        if h.banner then Theme.SetBanner(h, p.line) end
        h.title:SetText(p.name)
        local nKnown, canTell = 0, false
        for _, rc in ipairs(CW.SupplyCratesRecipes and CW.SupplyCratesRecipes[p.line] or {}) do
            local kn = V.IsKnown(rc[1])
            if kn ~= nil then canTell = true end
            if kn then nKnown = nKnown + 1 end
        end
        h.sub:SetText(canTell and format(L["%d recipes, %d learned - sold by %s"], p.count, nKnown, p.vendor[horde() and 2 or 1])
            or format(L["%d recipes - sold by %s"], p.count, p.vendor[horde() and 2 or 1]))
        local parts = {}
        for ti, costs in ipairs(p.tiers) do
            parts[#parts + 1] = format("%s%s|r %s%s|r", Theme.Hex("muted"), ranks[ti], Theme.Hex("goldBright"), table.concat(costs, ", "))
        end
        h.tiers:SetText(table.concat(parts, "   "))
        h.line = p.line
        h.chev:SetTexture(Theme.IconPath(V.open[p.line] and "chevron_down" or "chevron_right"))
        h:Show()
        y = y + HEAD_H + 6 + GAP
        local list = V.open[p.line] and CW.SupplyCratesRecipes and CW.SupplyCratesRecipes[p.line]
        if list then
            nHead = nHead + 1
            local hd = rew.heads[nHead] or newRecipeHead()
            rew.heads[nHead] = hd
            hd:ClearAllPoints()
            hd:SetPoint("TOPLEFT", 0, -y)
            hd:SetPoint("TOPRIGHT", 0, -y)
            hd:Show()
            y = y + 18
            for i, rc in ipairs(list) do
                nRow = nRow + 1
                local r = rew.recipes[nRow] or newRecipeRow()
                rew.recipes[nRow] = r
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", 0, -y)
                r:SetPoint("TOPRIGHT", 0, -y)
                r.itemID = rc[1]
                r.bg:SetShown(i % 2 == 0)
                r.name:SetText(gameName(rc[1], rc[5], rc[7]))
                local kn = V.IsKnown(rc[1])
                r.check:SetShown(kn == true)
                r.rank:SetAlpha(kn and 0.5 or 1); r.skill:SetAlpha(kn and 0.5 or 1); r.cost:SetAlpha(kn and 0.5 or 1)
                r.skill:SetText(tostring(rc[4]))
                r.rank:SetText(ranks[rc[3]])
                r.cost:SetText(rc[2] > 0 and thousands(rc[2]) or money(rc[6]))
                r:Show()
                y = y + ROW_H
            end
            y = y + GAP + 4
        end
    end
    for i = nHead + 1, #rew.heads do rew.heads[i]:Hide() end
    for i = nRow + 1, #rew.recipes do rew.recipes[i]:Hide() end
    rewContent:SetHeight(max(1, y))
end

----------------------------------------------------------------------
-- Guide: one card per section, bullets that wrap
----------------------------------------------------------------------
local function newGuideCard()
    local c = CreateFrame("Frame", nil, guideContent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.title = Theme.CreateFontString(c, 14, "sand")
    c.title:SetPoint("TOPLEFT", 14, -12)
    c.div = Theme.CreateDivider(c, "border")
    c.div:SetPoint("TOPLEFT", 12, -34)
    c.div:SetPoint("TOPRIGHT", -12, -34)
    c.bullets = {}
    return c
end

local function layoutGuide()
    local data = CW.SupplyCratesGuide
    if not (data and guideContent) then return end
    local W = max(300, guideContent:GetWidth() or 0)
    local y = 0
    for i, sec in ipairs(data) do
        local c = gcards[i] or newGuideCard()
        gcards[i] = c
        c.title:SetText(sec.title)
        local yy = 44
        for bi, text in ipairs(sec.bullets) do
            local b = c.bullets[bi]
            if not b then
                b = { dot = c:CreateTexture(nil, "ARTWORK"), fs = Theme.CreateFontString(c, 12, "text") }
                b.dot:SetTexture(Theme.WHITE)
                b.dot:SetSize(4, 4)
                b.dot:SetVertexColor(Theme.Color("gold"))
                b.fs:SetJustifyV("TOP")
                b.fs:SetWordWrap(true)
                c.bullets[bi] = b
            end
            b.fs:SetWidth(W - 56)
            b.fs:SetText(text)
            b.fs:ClearAllPoints()
            b.fs:SetPoint("TOPLEFT", 32, -yy)
            b.dot:ClearAllPoints()
            b.dot:SetPoint("TOPLEFT", 18, -(yy + 5))
            b.dot:Show(); b.fs:Show()
            yy = yy + max(14, b.fs:GetStringHeight() or 14) + 7
        end
        for bi = #sec.bullets + 1, #c.bullets do c.bullets[bi].dot:Hide(); c.bullets[bi].fs:Hide() end
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", 0, -y)
        c:SetPoint("TOPRIGHT", 0, -y)
        c:SetHeight(yy + 6)
        c:Show()
        y = y + yy + 6 + GAP
    end
    guideContent:SetHeight(max(1, y))
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
--- Your reputation (absolute standing: 0 at the start of Neutral) with a faction id, or nil when the game does not know it yet.
function V.Standing(factionID)
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local d = C_Reputation.GetFactionDataByID(factionID)
        return d and d.currentStanding
    end
    if GetFactionInfoByID then return select(6, GetFactionInfoByID(factionID)) end
end

function V:Create(parent, pad, anchorTop)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f

    sub = Theme.CreateSubTabs(f, { { id = "hub", label = L["Overview"] }, { id = "table", label = L["Table"] }, { id = "rewards", label = L["Rewards"] }, { id = "guide", label = L["Guide"] } },
        function(id) V.mode = id; V:Refresh() end)
    status = Theme.CreateFontString(f, 11, "muted")
    status:SetPoint("TOPLEFT", 4, -(sub.height + 8))

    local top = sub.height + 28
    hubScroll = CreateFrame("ScrollFrame", nil, f)
    hubScroll:SetPoint("TOPLEFT", 0, -top)
    hubScroll:SetPoint("BOTTOMRIGHT", 0, 0)
    hubContent = CreateFrame("Frame", nil, hubScroll)
    hubContent:SetSize(1, 1)
    hubScroll:SetScrollChild(hubContent)
    hubScroll:EnableMouseWheel(true)
    Theme.SmoothScroll(hubScroll, hubContent, 70)
    hubScroll:SetScript("OnSizeChanged", function(_, w) hubContent:SetWidth(w); layoutHub() end)

    V.tableHead = CreateFrame("Frame", nil, f)
    V.tableHead:SetPoint("TOPLEFT", 0, -top)
    V.tableHead:SetPoint("TOPRIGHT", 0, -top)
    V.tableHead:SetHeight(ROW_H)
    for i, c in ipairs(COLS) do
        local h = CreateFrame("Button", nil, V.tableHead)
        h:SetHeight(ROW_H)
        h.text = Theme.CreateFontString(h, 10, "muted")
        h.text:SetAllPoints()
        h.text:SetJustifyH(c[4])
        h.text:SetText(CW.Upper(c[2]))
        h:SetScript("OnClick", function()
            if V.sort == c[1] then V.desc = not V.desc else V.sort, V.desc = c[1], false end
            V:Refresh()
        end)
        hdrs[i] = h
    end
    local line = Theme.CreateDivider(V.tableHead, "border")
    line:SetPoint("BOTTOMLEFT", 0, -2)
    line:SetPoint("BOTTOMRIGHT", 0, -2)

    tableScroll = CreateFrame("ScrollFrame", nil, f)
    tableScroll:SetPoint("TOPLEFT", 0, -(top + ROW_H + 6))
    tableScroll:SetPoint("BOTTOMRIGHT", 0, 0)
    tableContent = CreateFrame("Frame", nil, tableScroll)
    tableContent:SetSize(1, 1)
    tableScroll:SetScrollChild(tableContent)
    tableScroll:EnableMouseWheel(true)
    Theme.SmoothScroll(tableScroll, tableContent, ROW_H * 3)
    tableScroll:SetScript("OnSizeChanged", function(_, w) tableContent:SetWidth(w); layoutTable() end)

    rewScroll = CreateFrame("ScrollFrame", nil, f)
    rewScroll:SetPoint("TOPLEFT", 0, -(sub.height + 8))
    rewScroll:SetPoint("BOTTOMRIGHT", 0, 0)
    rewContent = CreateFrame("Frame", nil, rewScroll)
    rewContent:SetSize(1, 1)
    rewScroll:SetScrollChild(rewContent)
    rewScroll:EnableMouseWheel(true)
    Theme.SmoothScroll(rewScroll, rewContent, 70)
    rewScroll:SetScript("OnSizeChanged", function(_, w) rewContent:SetWidth(w); layoutRewards() end)

    guideScroll = CreateFrame("ScrollFrame", nil, f)
    guideScroll:SetPoint("TOPLEFT", 0, -(sub.height + 8))
    guideScroll:SetPoint("BOTTOMRIGHT", 0, 0)
    guideContent = CreateFrame("Frame", nil, guideScroll)
    guideContent:SetSize(1, 1)
    guideScroll:SetScrollChild(guideContent)
    guideScroll:EnableMouseWheel(true)
    Theme.SmoothScroll(guideScroll, guideContent, 70)
    guideScroll:SetScript("OnSizeChanged", function(_, w) guideContent:SetWidth(w); layoutGuide() end)
    sub:SetActive(V.mode)
    return f
end

--- Redraw the visible sub-tab; `A` = the Advisor module (settings and evaluation).
function V:Refresh(A)
    if not self.frame then return end
    if A then knownCache = {} end -- opened or redrawn by the Advisor window: read what you know again
    V.A = A or V.A
    sub:SetActive(V.mode)
    local hub, tbl = V.mode == "hub", V.mode == "table"
    hubScroll:SetShown(hub)
    tableScroll:SetShown(tbl)
    V.tableHead:SetShown(tbl)
    rewScroll:SetShown(V.mode == "rewards")
    guideScroll:SetShown(V.mode == "guide")
    if not (V.A and CW.ShoppingList.HasPrices()) then status:SetText(Theme.Hex("remaining") .. L["Auctionator is needed for the prices."])
    else status:SetText(L["Cost of a favor: cheapest lot, minus the money the crate pays back."]) end
    if tbl and CW.ShoppingList.HasPrices() then status:SetText(L["Tinted line: the cheapest lot of its crate, the one the Overview shows. Click a header to sort."]) end
    status:SetShown(hub or tbl)
    if hub then layoutHub() elseif tbl then layoutTable() elseif V.mode == "rewards" then layoutRewards() else layoutGuide() end
end

--- Item names arrive late: redraw once they have, not once per item.
function V:Dirty()
    if not (self.frame and self.frame:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Refresh() end)
end
