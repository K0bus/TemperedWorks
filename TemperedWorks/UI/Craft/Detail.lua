local ADDON_NAME, CW = ...
local L = CW.L

-- Recipe detail panel: icon/name/star, follow checkbox, description, requirements, reagents (have/need,
-- bags/bank, "count in cost"), add to list/route, price block (buy/sell/profit/ROI), Create / Create All.
local Theme = CW.Theme
local D = {}
CW.CraftDetail = D

local CreateFrame, ipairs, format, math_max, math_min = CreateFrame, ipairs, string.format, math.max, math.min
local REAG_H = 38
local SRC_H, SRC_MAX = 18, 150 -- height of a source row / of the whole box
local R, P, SL

local f, icon, outQty, nameFs, star, follow, desc, req, cd, reagScroll, reagContent, reagHeader, reagBar
local addStepper, addBtn, routeBtn, priceBlock, createBtn, allBtn, craftStepper, noteFs, sourceBox
local reagRows = {}
local skillBlock, stockFs
D.entry = nil

local function money(c) return CW.MaterialsPanel.Money(c) end

----------------------------------------------------------------------
-- Difficulty bar: orange / yellow / green / grey ranges of the recipe, a marker on the player's skill
----------------------------------------------------------------------
local SEG = { "orange", "yellow", "green", "grey" }
local BAR_H = 8

local function layoutSkillBar(b)
    local W, fr = b.bar:GetWidth(), b.fr
    if not fr or not W or W <= 0 then return end
    for i = 1, 4 do
        local s = b.seg[i]
        s:ClearAllPoints()
        s:SetPoint("TOPLEFT", b.bar, "TOPLEFT", fr[i] * W, 0)
        s:SetPoint("BOTTOMRIGHT", b.bar, "TOPLEFT", fr[i + 1] * W, -BAR_H)
    end
    for j = 1, 3 do
        b.num[j]:ClearAllPoints()
        b.num[j]:SetPoint("TOP", b.bar, "TOPLEFT", fr[j + 1] * W, -(BAR_H + 3))
    end
    b.mark:ClearAllPoints()
    b.mark:SetPoint("CENTER", b.bar, "TOPLEFT", (b.markAt or 0) * W, -BAR_H / 2)
end

local function createSkillBlock(parent, anchor)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(46)
    b:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
    b:SetPoint("RIGHT", parent, "RIGHT", -16, 0)
    b.label = Theme.CreateFontString(b, 11, "muted")
    b.label:SetPoint("TOPLEFT", 0, 0)
    b.bar = CreateFrame("Frame", nil, b)
    b.bar:SetPoint("TOPLEFT", b.label, "BOTTOMLEFT", 0, -5)
    b.bar:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b.bar:SetHeight(BAR_H)
    b.seg, b.num = {}, {}
    for i, key in ipairs(SEG) do
        local t = b.bar:CreateTexture(nil, "ARTWORK")
        t:SetTexture(Theme.WHITE)
        t:SetVertexColor(Theme.Color(key))
        b.seg[i] = t
    end
    for j = 1, 3 do b.num[j] = Theme.CreateFontString(b.bar, 10, "muted") end
    b.mark = b.bar:CreateTexture(nil, "OVERLAY")
    b.mark:SetTexture(Theme.WHITE)
    b.mark:SetSize(3, BAR_H + 6)
    b.mark:SetVertexColor(1, 1, 1)
    b.bar:SetScript("OnSizeChanged", function() layoutSkillBar(b) end)
    return b
end

--- Fill the bar for recipe `id` at `skill` (nil = unknown); false when the recipe has no thresholds.
local function setSkillBar(b, id, skill)
    local t = R.Thresholds(id)
    if not t then b.fr = nil; return false end
    local y, g, r = t.yellow, t.green, t.grey
    local s0 = math_max(0, y - (g - y))
    local total = (r + (r - g)) - s0
    if total <= 0 then b.fr = nil; return false end
    b.fr = { 0, (y - s0) / total, (g - s0) / total, (r - s0) / total, 1 }
    b.num[1]:SetText(tostring(y)); b.num[2]:SetText(tostring(g)); b.num[3]:SetText(tostring(r))
    b.markAt = skill and math_min(1, math_max(0, (skill - s0) / total)) or nil
    b.mark:SetShown(skill ~= nil)
    b.label:SetText(skill and format(L["Your skill: %d"], skill) or L["Skill levels"])
    layoutSkillBar(b)
    return true
end

----------------------------------------------------------------------
-- Reagent rows
----------------------------------------------------------------------
local function createReagent(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    r:SetHeight(REAG_H - 2)
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.check = Theme.CreateCheckbox(r, nil, function(checked)
        P.SetIgnored(r.itemID, not checked)
        D:Refresh()
    end)
    r.check:SetPoint("LEFT", 8, 0)
    r.check:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Count in the cost"])
        GameTooltip:AddLine(L["Untick a reagent you already own to leave it out of the cost and profit."], 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    r.check:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "border"); GameTooltip:Hide() end)
    r.icon = Theme.CreateIconFrame(r, 28)
    r.icon:SetPoint("LEFT", r.check, "RIGHT", 8, 0)
    r.bank = Theme.CreateFontString(r, 12, "muted")
    r.bank:SetPoint("RIGHT", -14, 0)
    r.bank:SetWidth(44)
    r.bank:SetJustifyH("RIGHT")
    r.bags = Theme.CreateFontString(r, 12, "muted")
    r.bags:SetPoint("RIGHT", r.bank, "LEFT", -10, 0)
    r.bags:SetWidth(44)
    r.bags:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r.bags, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.need = Theme.CreateFontString(r, 11, "text")
    r.need:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 0)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self) self:SetBackdropColor(Theme.Color("bgRowHover")); CW.Tooltip.Item(self, self.itemID, "ANCHOR_LEFT") end)
    r:SetScript("OnLeave", function(self) self:SetBackdropColor(Theme.Color("bgRow")); CW.Tooltip.Hide() end)
    return r
end

----------------------------------------------------------------------
-- Price block
----------------------------------------------------------------------
local function createPriceBlock(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(92)
    b.lines = {}
    local labels = { L["Buy for"], L["Sell for"], L["Profit"] }
    for i, text in ipairs(labels) do
        local l = Theme.CreateFontString(b, 12, "gold")
        l:SetText(text .. " :")
        l:SetPoint("TOPLEFT", 0, -(i - 1) * 20)
        local v = Theme.CreateFontString(b, 12, "text")
        v:SetPoint("TOPRIGHT", 0, -(i - 1) * 20)
        v:SetJustifyH("RIGHT")
        b.lines[i] = { label = l, value = v }
    end
    b.roi = Theme.CreateFontString(b, 11, "muted")
    b.roi:SetPoint("TOPRIGHT", 0, -62)
    b.roi:SetJustifyH("RIGHT")
    b.cut = Theme.CreateFontString(b, 10, "muted")
    b.cut:SetPoint("TOPLEFT", b.lines[3].label, "BOTTOMLEFT", 0, -6)
    b.hit = CreateFrame("Frame", nil, b)
    b.hit:SetAllPoints()
    b.hit:EnableMouse(true)
    b.hit:SetScript("OnEnter", function(self)
        local c = D.entry and P.Craft(D.entry.id)
        if not c then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L["Cost breakdown"])
        for _, row in ipairs(c.rows) do
            local name = SL.ItemDisplay(row.itemID) or ("item:" .. row.itemID)
            local right = row.total and money(row.total) or L["no price"]
            if not row.counted then right = L["not counted"] end
            GameTooltip:AddDoubleLine(format("%dx %s", row.qty, name), right, 1, 1, 1, 0.8, 0.8, 0.8)
        end
        GameTooltip:Show()
    end)
    b.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function setPrices(entry)
    local c = P.Craft(entry.id)
    local LN = priceBlock.lines
    if not c then
        for _, l in ipairs(LN) do l.label:Hide(); l.value:Hide() end
        priceBlock.roi:SetText(""); priceBlock.cut:SetText(L["Install Auctionator to see buy / sell / profit."])
        priceBlock.cut:SetPoint("TOPLEFT", priceBlock, "TOPLEFT", 0, 0)
        return
    end
    priceBlock.cut:SetPoint("TOPLEFT", LN[3].label, "BOTTOMLEFT", 0, -6)
    for _, l in ipairs(LN) do l.label:Show(); l.value:Show() end
    LN[1].value:SetText(c.cost > 0 and money(c.cost) or "-")
    LN[1].value:SetTextColor(Theme.Color(c.missing > 0 and "muted" or "text"))
    LN[2].label:SetText(c.saleSource == "vendor" and L["Sell to vendor :"] or L["Sell for :"])
    LN[2].value:SetText(c.sale and money(c.sale) or L["no price"])
    LN[2].value:SetTextColor(Theme.Color(c.sale and "text" or "muted"))
    if c.profit then
        local key = c.profit >= 0 and "done" or "remaining"
        LN[3].value:SetText((c.profit < 0 and "-" or "") .. money(math.abs(c.profit)))
        LN[3].value:SetTextColor(Theme.Color(key))
        if c.roi then
            priceBlock.roi:SetText(format(L["(ROI %.0f%%)"], c.roi))
            priceBlock.roi:SetTextColor(Theme.Color(P.ROIColor(c.roi)))
        else
            priceBlock.roi:SetText("")
        end
    else
        LN[3].value:SetText("-")
        LN[3].value:SetTextColor(Theme.Color("muted"))
        priceBlock.roi:SetText(c.missing > 0 and format(c.missing > 1 and L["%d reagents without price"] or L["%d reagent without price"], c.missing) or "")
        priceBlock.roi:SetTextColor(Theme.Color("muted"))
    end
    priceBlock.cut:SetText(c.saleSource == "vendor" and L["Vendor price beats the auction house"]
        or format(L["After the %d%% auction house cut"], SL.GetAHCut() * 100))
end

----------------------------------------------------------------------
-- Build
----------------------------------------------------------------------
local function say(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

function D:Create(parent)
    R, P, SL = CW.Recipes, CW.Prices, CW.ShoppingList
    f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    self.frame = f
    Theme.Surface(f, "bgTop", "border")

    icon = Theme.CreateIconFrame(f, 56)
    icon:SetPoint("TOPLEFT", 16, -16)
    icon:EnableMouse(true)
    icon:SetScript("OnEnter", function(self) if D.entry then CW.Tooltip.Recipe(self, D.entry.id) end end)
    icon:SetScript("OnLeave", CW.Tooltip.Hide)
    outQty = Theme.CreateFontString(icon, 11, "text", "OVERLAY")
    outQty:SetPoint("BOTTOMRIGHT", -3, 3)
    outQty:SetJustifyH("RIGHT")

    nameFs = Theme.CreateFontString(f, 18, "text")
    nameFs:SetPoint("LEFT", icon, "RIGHT", 14, 8)
    nameFs:SetWordWrap(false)

    star = Theme.CreateIconButton(f, 20, "*", L["Favorite"], "auctionhouse-icon-favorite")
    star:SetScript("OnClick", function()
        if not D.entry then return end
        CW.Favorites.Toggle(D.entry.id, D.entry.favorite)
        CW.RecipesTab:Rebuild()
        D:Refresh()
    end)
    star:SetPoint("LEFT", nameFs, "RIGHT", 8, 0)

    follow = Theme.CreateCheckbox(f, L["Follow recipe"], function(on)
        if D.entry and C_TradeSkillUI and C_TradeSkillUI.SetRecipeTracked then
            pcall(C_TradeSkillUI.SetRecipeTracked, D.entry.id, on, false)
        end
    end)
    follow:SetPoint("TOPRIGHT", -16, -18)

    local meta = Theme.CreateFontString(f, 11, "muted")
    meta:SetPoint("LEFT", icon, "RIGHT", 14, -14)
    meta:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    meta:SetWordWrap(false)
    self.meta = meta
    local metaHit = CreateFrame("Frame", nil, f)
    metaHit:SetPoint("TOPLEFT", meta, "TOPLEFT", 0, 2)
    metaHit:SetPoint("BOTTOMRIGHT", meta, "BOTTOMRIGHT", 0, -2)
    metaHit:EnableMouse(true)
    metaHit:SetScript("OnEnter", function(self) if D.entry and not D.entry.learned then CW.Tooltip.Source(self, D.entry.id, "ANCHOR_LEFT") end end)
    metaHit:SetScript("OnLeave", CW.Tooltip.Hide)

    desc = Theme.CreateFontString(f, 12, "text")
    desc:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -12)
    desc:SetPoint("RIGHT", -16, 0)
    desc:SetWordWrap(true)
    desc:SetJustifyV("TOP")
    desc:SetHeight(34)

    req = Theme.CreateFontString(f, 11, "remaining")
    req:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -4)
    req:SetPoint("RIGHT", -16, 0)
    req:SetWordWrap(true)
    cd = Theme.CreateFontString(f, 11, "muted")
    cd:SetPoint("TOPLEFT", req, "BOTTOMLEFT", 0, -2)

    skillBlock = createSkillBlock(f, cd)
    stockFs = Theme.CreateFontString(f, 11, "muted")
    stockFs:SetPoint("TOPLEFT", skillBlock, "BOTTOMLEFT", 0, -6)
    stockFs:SetPoint("RIGHT", -16, 0)
    stockFs:SetWordWrap(false)
    stockFs:SetJustifyH("LEFT")

    reagHeader = Theme.CreateFontString(f, 12, "gold")
    reagHeader:SetPoint("TOPLEFT", stockFs, "BOTTOMLEFT", 0, -12) -- follows the blocks above, whichever are empty
    reagHeader:SetText(L["Reagents :"])
    -- column headers are anchored to the reagent list so they line up with the row columns
    local hBank = Theme.CreateFontString(f, 10, "muted")
    hBank:SetWidth(44)
    hBank:SetJustifyH("RIGHT")
    hBank:SetText(L["Bank"])
    local hBags = Theme.CreateFontString(f, 10, "muted")
    hBags:SetWidth(44)
    hBags:SetJustifyH("RIGHT")
    hBags:SetText(L["Bags"])
    self.hBank, self.hBags = hBank, hBags

    -- bottom block: craft row, price block, add row (bottom-up)
    craftStepper = Theme.CreateStepper(f, 1, 999, nil)
    craftStepper:SetPoint("BOTTOMRIGHT", -16, 16)
    createBtn = Theme.CreatePrimaryButton(f, 100, 26, L["Create"])
    createBtn:SetPoint("RIGHT", craftStepper, "LEFT", -10, 0)
    createBtn:SetScript("OnClick", function()
        if D.entry then R.Craft(D.entry.id, craftStepper:GetValue()) end
    end)
    allBtn = Theme.CreateButton(f, 130, 26, L["Craft all (0)"])
    allBtn:SetPoint("BOTTOMLEFT", 16, 16)
    allBtn:SetScript("OnClick", function()
        if D.entry then
            local n = R.Craftable(D.entry.id)
            if n > 0 then R.Craft(D.entry.id, n) end
        end
    end)

    priceBlock = createPriceBlock(f)
    priceBlock:SetPoint("BOTTOMLEFT", 16, 56)
    priceBlock:SetPoint("BOTTOMRIGHT", -16, 56)

    addStepper = Theme.CreateStepper(f, 1, 999, nil)
    addStepper:SetPoint("BOTTOMRIGHT", -16, 156)
    addBtn = Theme.CreateButton(f, 120, 22, L["Add to list"])
    addBtn:SetPoint("RIGHT", addStepper, "LEFT", -10, 0)
    addBtn:SetScript("OnClick", function()
        if not D.entry then return end
        local n = addStepper:GetValue()
        CW.Plan.Add(D.entry, n, CW.RecipesTab.key, (CW.RouteManager:GetProfession(CW.RecipesTab.key) or {}).name)
        say(format(L["%d x %s added to the shopping list."], n, D.entry.name))
        CW.MainFrame:Refresh()
    end)
    routeBtn = Theme.CreateButton(f, 110, 22, L["Add to route"])
    routeBtn:SetPoint("RIGHT", addBtn, "LEFT", -8, 0)
    routeBtn:SetScript("OnClick", function()
        if not D.entry then return end
        local key, RM = CW.RecipesTab.key, CW.RouteManager
        if not RM:GetRoute(key) then RM:CreateRoute(key) end
        RM:AddStep(key, D.entry)
        say(format(L["%s added to your route."], D.entry.name))
        CW.MainFrame:Refresh()
    end)

    -- unlearned recipe: where to get it (type, requirements, remembered NPCs / zones)
    sourceBox = CreateFrame("Frame", nil, f, "BackdropTemplate")
    Theme.Surface(sourceBox, "bg", "border")
    sourceBox:Hide()
    sourceBox.title = Theme.CreateFontString(sourceBox, 10, "gold")
    sourceBox.title:SetPoint("TOPLEFT", 10, -8)
    sourceBox.title:SetText(CW.Upper(L["Where to get it"]))
    -- scrolling list: info lines, then "Trained by / Sold by / Dropped by" with one clickable row per NPC
    sourceBox.scroll = CreateFrame("ScrollFrame", nil, sourceBox)
    sourceBox.scroll:SetPoint("TOPLEFT", sourceBox.title, "BOTTOMLEFT", 0, -6)
    sourceBox.scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    sourceBox.content = CreateFrame("Frame", nil, sourceBox.scroll)
    sourceBox.content:SetSize(1, 1)
    sourceBox.scroll:SetScrollChild(sourceBox.content)
    sourceBox.scroll:SetScript("OnSizeChanged", function(_, w) sourceBox.content:SetWidth(w) end)
    sourceBox.scroll:EnableMouseWheel(true)
    Theme.SmoothScroll(sourceBox.scroll, sourceBox.content, SRC_H * 2)
    sourceBox.rows = {}

    reagScroll = CreateFrame("ScrollFrame", nil, f)
    reagScroll:SetPoint("TOPLEFT", reagHeader, "BOTTOMLEFT", 0, -8)
    reagScroll:SetPoint("BOTTOMRIGHT", addStepper, "TOPRIGHT", 0, 10)
    hBank:SetPoint("BOTTOMRIGHT", reagScroll, "TOPRIGHT", -14, 4)
    hBags:SetPoint("BOTTOMRIGHT", reagScroll, "TOPRIGHT", -(14 + 44 + 10), 4)
    reagContent = CreateFrame("Frame", nil, reagScroll)
    reagContent:SetSize(1, 1)
    reagScroll:SetScrollChild(reagContent)
    reagScroll:SetScript("OnSizeChanged", function(_, w) reagContent:SetWidth(w) end)
    reagScroll:EnableMouseWheel(true)
    Theme.SmoothScroll(reagScroll, reagContent, REAG_H)

    -- thin gold scrollbar (same look as VirtualList), shown only when the reagents overflow
    reagBar = CreateFrame("Slider", nil, f)
    reagBar:SetOrientation("VERTICAL")
    reagBar:SetWidth(8)
    reagBar:SetPoint("TOPRIGHT", reagScroll, "TOPRIGHT", 12, 0)
    reagBar:SetPoint("BOTTOMRIGHT", reagScroll, "BOTTOMRIGHT", 12, 0)
    local track = reagBar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(Theme.WHITE)
    track:SetVertexColor(Theme.Color("border"))
    reagBar:SetThumbTexture(Theme.WHITE)
    reagBar:GetThumbTexture():SetSize(8, 28)
    reagBar:GetThumbTexture():SetVertexColor(Theme.Color("gold"))
    reagBar:SetScript("OnValueChanged", function(_, v)
        if not reagBar.updating then reagScroll:SetVerticalScroll(v) end
    end)
    reagScroll:SetScript("OnVerticalScroll", function(_, v)
        reagBar.updating = true; reagBar:SetValue(v); reagBar.updating = false
    end)
    reagBar:Hide()

    self.empty = Theme.CreateFontString(f, 13, "muted")
    self.empty:SetPoint("CENTER")
    self.empty:SetText(L["Select a recipe."])
    return f
end

----------------------------------------------------------------------
-- Data binding
----------------------------------------------------------------------
local function fmtCooldown(sec)
    if sec >= 86400 then return format(L["%.1f days"], sec / 86400) end
    if sec >= 3600 then return format(L["%.1f hours"], sec / 3600) end
    return format(L["%d min"], math.ceil(sec / 60))
end

function D:SetRecipe(entry)
    self.entry = entry
    reagScroll:SetVerticalScroll(0)
    self:Refresh()
end

function D:Refresh()
    local e = self.entry
    local show = e ~= nil
    reagBar:Hide()
    for _, child in ipairs({ icon, nameFs, star, follow, desc, req, cd, skillBlock, stockFs, reagHeader, self.hBank, self.hBags, reagScroll,
                             addStepper, addBtn, routeBtn, priceBlock, createBtn, allBtn, craftStepper }) do
        child:SetShown(show)
    end
    self.empty:SetShown(not show)
    if not show then sourceBox:Hide() return end

    icon.tex:SetTexture(e.icon)
    local _, qmin, qmax = R.Output(e.id)
    outQty:SetText(qmin and (qmin == qmax and (qmin > 1 and tostring(qmin) or "") or format("%d-%d", qmin, qmax)) or "")
    nameFs:SetText(e.name)
    nameFs:SetTextColor(Theme.Color(R.DifficultyColor(e)))
    local fav = CW.Favorites.IsFavorite(e.id, e.favorite)
    star:SetAlpha(fav and 1 or 0.45)
    Theme.SetBorderColor(star, fav and "gold" or "border")
    local tracked = C_TradeSkillUI and C_TradeSkillUI.IsRecipeTracked and select(2, pcall(C_TradeSkillUI.IsRecipeTracked, e.id, false))
    follow:SetChecked(tracked and true or false)
    follow:SetShown(e.learned and not CW.RecipesTab.offline)

    if e.learned then
        self.meta:SetText("")
    else
        local src = R.SourceSummary(e.id)
        self.meta:SetText(L["Not learned"] .. (src ~= "" and ("  -  " .. src) or ""))
    end
    local descText = R.Description(e.id) or ""
    desc:SetText(descText)
    desc:SetHeight(descText ~= "" and 34 or 1)
    local reqLines = {}
    for _, r in ipairs(R.Requirements(e.id)) do
        if r.met == false then reqLines[#reqLines + 1] = format(L["Requires: %s"], r.name or "?") end
    end
    req:SetText(table.concat(reqLines, "\n"))
    local cool = R.Cooldown(e.id)
    cd:SetText(cool and format(L["Cooldown: %s"], fmtCooldown(cool)) or "")

    -- difficulty bar (the marker only for our own profession) and the stock of the crafted item
    local prof = not R.IsOther() and CW.RouteManager:GetProfession(CW.RecipesTab.key)
    -- nothing left to level at the top rank (300/300; 125/125 still has a rank to train): no difficulty bar
    local maxed = prof and prof.max >= CW.AutoRoute.TARGET and prof.rank >= prof.max
    local hasBar = not maxed and setSkillBar(skillBlock, e.id, prof and prof.rank or nil)
    skillBlock:SetShown(hasBar)
    skillBlock:SetHeight(hasBar and 46 or 1)
    local outID = R.Output(e.id)
    if outID then
        local bags, bank = R.Counts(outID)
        local line = format(L["Owned: %d in bags, %d in bank"], bags, bank)
        local price = CW.ShoppingList.GetAHPrice(outID)
        if price then line = line .. "  -  " .. format(L["Auction price: %s"], money(price)) end
        stockFs:SetText(line)
    else
        stockFs:SetText("")
    end

    -- Reagents
    local reagents = R.Reagents(e.id)
    local totalH = 0
    for i, rg in ipairs(reagents) do
        local row = reagRows[i]
        if not row then row = createReagent(reagContent); reagRows[i] = row end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -(i - 1) * REAG_H)
        row:SetPoint("TOPRIGHT", 0, -(i - 1) * REAG_H)
        row.itemID = rg.itemID
        local name, ic = SL.ItemDisplay(rg.itemID)
        local bags, bank, total = R.Counts(rg.itemID)
        row.icon.tex:SetTexture(ic or 134400)
        row.name:SetText(name or ("item:" .. rg.itemID))
        local ok = bags >= rg.qty
        row.need:SetText(format("%d/%d", bags, rg.qty))
        row.need:SetTextColor(Theme.Color(ok and "done" or "remaining"))
        row.bags:SetText(tostring(bags))
        row.bank:SetText(tostring(bank))
        row.check:SetChecked(not P.IsIgnored(rg.itemID))
        row:Show()
        totalH = totalH + REAG_H
    end
    for i = #reagents + 1, #reagRows do reagRows[i]:Hide() end
    reagContent:SetHeight(math_max(1, totalH))
    -- scrollbar sits in a gutter taken from the list's right edge only when needed
    local maxScroll = math_max(0, totalH - reagScroll:GetHeight())
    reagScroll:SetPoint("BOTTOMRIGHT", addStepper, "TOPRIGHT", maxScroll > 0 and -12 or 0, 10)
    reagBar:SetMinMaxValues(0, maxScroll)
    reagBar:SetShown(show and maxScroll > 0)
    reagScroll:SetVerticalScroll(math_min(reagScroll:GetVerticalScroll(), maxScroll))

    local craftable = R.Craftable(e.id)
    allBtn.text:SetText(format(L["Craft all (%d)"], craftable))
    -- tradeskills cannot be cast in combat
    local can = e.learned and craftable > 0 and not CW.RecipesTab.offline and not (InCombatLockdown and InCombatLockdown())
    for _, b in ipairs({ createBtn, allBtn }) do b:SetEnabled(can); b:SetAlpha(can and 1 or 0.4) end
    craftStepper:SetShown(e.learned); createBtn:SetShown(e.learned); allBtn:SetShown(e.learned)
    routeBtn:SetShown(e.learned)
    setPrices(e)
    D:ApplyViewing(R.IsOther())
end

--- Someone else's profession: nothing to craft, follow, favorite or add; the price block moves down.
local SECTION_TITLE = { trainer = L["Trained by:"], vendor = L["Sold by:"], drop = L["Dropped by:"], quest = L["Quest reward:"] }

--- Items of the "Where to get it" box: { type = "text"|"header"|"source"|"hint", text | entry }.
local function sourceItems(e)
    local items = {}
    local src = R.Source(e.id)
    if not src then return items end
    if src.kind == "item" then
        local info = R.RecipeItemInfo(src.items[1])
        local text = info.name or L["Recipe item"]
        if info.bindText ~= "" then text = text .. " (" .. info.bindText .. ")" end
        items[#items + 1] = { type = "text", text = text }
        for _, r in ipairs(R.SourceRequirements(e.id)) do items[#items + 1] = { type = "text", text = r, warn = true } end
        if info.price then items[#items + 1] = { type = "text", text = format(L["Auction price: %s"], money(info.price)) } end
    end
    if src.kind == "trainer" then
        local t = CW.Sources.TrainerInfo(e.id)
        if t and t.req and t.req > 0 then
            items[#items + 1] = { type = "text", text = format(L["Trainer asks for skill %d."], t.req), warn = true }
        end
    end
    local known = CW.Sources.For(e.id)
    for _, kind in ipairs({ "trainer", "vendor", "drop", "quest" }) do
        local group = {}
        for _, s in ipairs(known) do if s.kind == kind then group[#group + 1] = s end end
        if #group > 0 then
            items[#items + 1] = { type = "header", text = SECTION_TITLE[kind] }
            for _, s in ipairs(group) do items[#items + 1] = { type = "source", entry = s } end
        end
    end
    if #known == 0 then
        items[#items + 1] = { type = "hint", text = src.kind == "trainer" and L["No trainer recorded yet: visit one and TemperedWorks remembers it."]
            or L["No NPC recorded yet: visit a vendor or trainer, or loot the recipe, and TemperedWorks remembers it."] }
    end
    return items
end

local function createSourceRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(SRC_H)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetTexture(Theme.WHITE)
    r.hl:SetVertexColor(0.83, 0.69, 0.22, 0.16)
    r.hl:Hide()
    r.pin = Theme.CreateIcon(r, "pin", 12, "gold")
    r.pin:SetPoint("LEFT", 2, 0)
    r.verified = Theme.CreateIcon(r, "check", 12, "done") -- the source was checked (seen in game, or confirmed in the Data Hub)
    r.verified:SetPoint("RIGHT", -4, 0)
    r.text = Theme.CreateFontString(r, 11, "text")
    r.text:SetPoint("LEFT", 20, 0)
    r.text:SetPoint("RIGHT", -4, 0)
    r.text:SetJustifyH("LEFT")
    r.text:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if self.entry then
            self.hl:Show()
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self.entry.npc or "?")
            GameTooltip:AddLine(self.entry.x and L["Click to set a waypoint."] or L["No coordinates recorded for this NPC."], 0.8, 0.8, 0.8, true)
            local v = CW.Sources.Verification(self.entry)
            if v == "verified" then GameTooltip:AddLine(L["Verified source"], Theme.Color("done"))
            elseif v == "unconfirmed" then GameTooltip:AddLine(L["Not confirmed yet"], Theme.Color("muted")) end
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) self.hl:Hide(); GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self)
        local en = self.entry
        if not en then return end
        if not CW.Sources.SetWaypoint(en) then say(L["Could not place a map marker."]) end
    end)
    return r
end

--- Fill the "Where to get it" box; returns its height.
local function fillSourceBox(e)
    local items = sourceItems(e)
    local y = 0
    for i, it in ipairs(items) do
        local r = sourceBox.rows[i]
        if not r then r = createSourceRow(sourceBox.content); sourceBox.rows[i] = r end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.entry = nil
        local h = SRC_H
        r.pin:Hide()
        r.verified:Hide()
        r:EnableMouse(false)
        if it.type == "source" then
            r.entry = it.entry
            r:EnableMouse(true)
            r.text:SetText(CW.Sources.Describe(it.entry))
            local can = it.entry.x ~= nil
            r.text:SetTextColor(Theme.Color(can and "text" or "muted"))
            r.pin:SetShown(can)
            r.text:ClearAllPoints()
            r.text:SetPoint("LEFT", 20, 0)
            local ok = CW.Sources.Verification(it.entry) == "verified"
            r.verified:SetShown(ok)
            r.text:SetPoint("RIGHT", ok and -20 or -4, 0)
        else
            r.text:ClearAllPoints()
            r.text:SetPoint("LEFT", 2, 0)
            r.text:SetPoint("RIGHT", -4, 0)
            r.text:SetText(it.text)
            r.text:SetTextColor(Theme.Color(it.type == "header" and "gold" or (it.warn and "remaining") or (it.type == "hint" and "muted") or "text"))
            if it.type == "header" then y = y + 4 end
        end
        r:Show()
        y = y + h
    end
    for i = #items + 1, #sourceBox.rows do sourceBox.rows[i]:Hide() end
    sourceBox.content:SetHeight(math_max(1, y))
    sourceBox.scroll:SetVerticalScroll(0)
    return y
end

--- Layout that depends on the mode: someone else's profession (no buttons, price block lower) and the
--- "Where to get it" box shown for unlearned recipes. The reagent list ends above whichever is on top.
function D:ApplyViewing(other)
    if other then
        for _, w in ipairs({ star, follow, addStepper, addBtn, routeBtn, createBtn, allBtn, craftStepper }) do w:Hide() end
    end
    for _, row in ipairs(reagRows) do if row:IsShown() then row.check:SetShown(not other) end end
    self.viewing = other
    local bottom = other and 16 or 56
    priceBlock:ClearAllPoints()
    priceBlock:SetPoint("BOTTOMLEFT", 16, bottom)
    priceBlock:SetPoint("BOTTOMRIGHT", -16, bottom)

    local e = self.entry
    local showBox = e ~= nil and not e.learned
    sourceBox:SetShown(showBox)
    local limit = other and priceBlock or addStepper
    if showBox then
        local h = fillSourceBox(e)
        sourceBox:ClearAllPoints()
        sourceBox:SetPoint("BOTTOMLEFT", 16, bottom + (other and 100 or 130))
        sourceBox:SetPoint("BOTTOMRIGHT", -16, bottom + (other and 100 or 130))
        -- leave room for the reagent list: the box may not climb over the column headers
        local maxH = SRC_MAX
        local top, bottomY = reagHeader:GetBottom(), f:GetBottom()
        if top and bottomY then maxH = math_max(110, math_min(SRC_MAX, top - bottomY - (bottom + (other and 100 or 130)) - 70)) end
        sourceBox:SetHeight(math_min(maxH, 34 + h))
        limit = sourceBox
    end
    reagScroll:ClearAllPoints()
    reagScroll:SetPoint("TOPLEFT", reagHeader, "BOTTOMLEFT", 0, -8)
    reagScroll:SetPoint("BOTTOMRIGHT", limit, "TOPRIGHT", 0, 10)
end
