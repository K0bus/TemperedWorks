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

local f, icon, outQty, nameFs, star, follow, desc, req, cd, reagScroll, reagContent, reagHeader
local addStepper, addBtn, routeBtn, priceBlock, createBtn, allBtn, craftStepper, noteFs, sourceBox
local reagRows = {}
D.entry = nil

local function money(c) return CW.MaterialsPanel.Money(c) end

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

    reagHeader = Theme.CreateFontString(f, 12, "gold")
    reagHeader:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -88)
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
    sourceBox.scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math_max(0, sourceBox.content:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math_min(maxScroll, math_max(0, self:GetVerticalScroll() - delta * SRC_H * 2)))
    end)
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
    reagScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math_max(0, reagContent:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math_min(maxScroll, math_max(0, self:GetVerticalScroll() - delta * REAG_H)))
    end)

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
    for _, child in ipairs({ icon, nameFs, star, follow, desc, req, cd, reagHeader, self.hBank, self.hBags, reagScroll,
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
    desc:SetText(R.Description(e.id) or "")
    local reqLines = {}
    for _, r in ipairs(R.Requirements(e.id)) do
        if r.met == false then reqLines[#reqLines + 1] = format(L["Requires: %s"], r.name or "?") end
    end
    req:SetText(table.concat(reqLines, "\n"))
    local cool = R.Cooldown(e.id)
    cd:SetText(cool and format(L["Cooldown: %s"], fmtCooldown(cool)) or "")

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
