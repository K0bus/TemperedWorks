local ADDON_NAME, CW = ...
local L = CW.L

-- Reusable materials/cost panel: title, ready counter, scrolling item list with prices and a cost summary.
--   local mp = CW.MaterialsPanel.Create(parent, { title, subtitle, emptyText, noteResale = true })
--   mp.frame (anchor it yourself), mp:SetData(items, summary), mp:Reset()
local Theme = CW.Theme
local MP = {}
CW.MaterialsPanel = MP

local CreateFrame, ipairs, format, math_max, math_min = CreateFrame, ipairs, string.format, math.max, math.min
local MAT_H, MAT_STEP = 34, 36

--- Exact amount: gold, silver and copper with coin icons (nothing is rounded to the silver).
function MP.Money(copper)
    copper = math.floor((copper or 0) + 0.5)
    local neg = copper < 0
    if neg then copper = -copper end
    local g, sv, c = math.floor(copper / 10000), math.floor((copper % 10000) / 100), copper % 100
    local function coin(n, tex) return format("%d|TInterface\\MoneyFrame\\%s:12:12:2:0|t", n, tex) end
    local out
    if g > 0 then
        out = coin(g, "UI-GoldIcon") .. " " .. coin(sv, "UI-SilverIcon") .. " " .. coin(c, "UI-CopperIcon")
    elseif sv > 0 then
        out = coin(sv, "UI-SilverIcon") .. " " .. coin(c, "UI-CopperIcon")
    else
        out = coin(c, "UI-CopperIcon")
    end
    return (neg and "-" or "") .. out
end
local money = MP.Money

local function createMatRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    r:SetHeight(MAT_H)
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.icon = Theme.CreateIconFrame(r, 26)
    r.icon:SetPoint("LEFT", 4, 0)
    r.cost = Theme.CreateFontString(r, 11, "text")
    r.cost:SetPoint("TOPRIGHT", -8, -6)
    r.cost:SetJustifyH("RIGHT")
    r.unit = Theme.CreateFontString(r, 10, "muted")
    r.unit:SetPoint("BOTTOMRIGHT", -8, 5)
    r.unit:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 11, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r.cost, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.count = Theme.CreateFontString(r, 10, "text")
    r.count:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 0)
    r.count:SetPoint("RIGHT", r.unit, "LEFT", -8, 0)
    r.count:SetJustifyH("LEFT")
    r.count:SetWordWrap(false)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        self:SetBackdropColor(Theme.Color("bgRowHover"))
        CW.Tooltip.Item(self, self.itemID)
        if self.holders and #self.holders > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["In other characters' banks:"], 1, 0.82, 0)
            for _, h in ipairs(self.holders) do GameTooltip:AddDoubleLine(h.name, h.count, 1, 1, 1, 1, 1, 1) end
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) self:SetBackdropColor(Theme.Color("bgRow")); CW.Tooltip.Hide() end)
    return r
end

function MP.Create(parent, opts)
    opts = opts or {}
    local mp = { rows = {} }
    local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    mp.frame = panel
    Theme.Surface(panel, "bgTop", "border")

    panel.title = Theme.CreateFontString(panel, 14, "goldBright")
    panel.title:SetPoint("TOPLEFT", 14, -14)
    panel.title:SetText(opts.title or L["Materials"])
    panel.summary = Theme.CreateFontString(panel, 11, "muted")
    panel.summary:SetPoint("TOPRIGHT", -14, -17)
    panel.summary:SetJustifyH("RIGHT")
    panel.bar = Theme.CreateProgressBar(panel, 5, "done")
    panel.bar:SetPoint("TOPLEFT", 14, -38)
    panel.bar:SetPoint("TOPRIGHT", -14, -38)
    panel.sub = Theme.CreateFontString(panel, 10, "muted")
    panel.sub:SetPoint("TOPLEFT", panel.bar, "BOTTOMLEFT", 0, -8)
    panel.sub:SetPoint("RIGHT", -14, 0)
    panel.sub:SetText(opts.subtitle or L["Stock includes bank."])

    -- Cost summary (fixed at the bottom)
    local sum = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    sum:SetPoint("BOTTOMLEFT", 14, 14)
    sum:SetPoint("BOTTOMRIGHT", -14, 14)
    sum:SetHeight(158)
    Theme.Surface(sum, "bg", "border")
    mp.sumRows = {}
    -- rows: materials cost, still to buy, resale, learning (only when the caller passes summary.learn), net cost
    local labels = { L["Materials cost"], L["Still to buy"], L["Resale value"], L["Learning"], L["Net cost"] }
    for i, text in ipairs(labels) do
        local r = {}
        local big = i == 5
        r.label = Theme.CreateFontString(sum, big and 13 or 11, big and "goldBright" or "muted")
        r.value = Theme.CreateFontString(sum, big and 13 or 11, "text")
        r.label:SetText(text)
        r.value:SetJustifyH("RIGHT")
        mp.sumRows[i] = r
    end
    mp.sum = sum
    mp.divider = Theme.CreateDivider(sum, "border")
    -- Put the rows from the top; the learning row only takes room when it is shown, and the box grows with it.
    function mp:Place(withLearn)
        local y = 12
        for i, r in ipairs(self.sumRows) do
            local big = i == 5
            if i == 4 and not withLearn then
                r.label:Hide(); r.value:Hide()
            else
                if big then
                    self.divider:ClearAllPoints()
                    self.divider:SetPoint("TOPLEFT", 12, -(y - 4)); self.divider:SetPoint("TOPRIGHT", -12, -(y - 4))
                    y = y + 10
                end
                r.label:ClearAllPoints(); r.value:ClearAllPoints()
                r.label:SetPoint("TOPLEFT", 12, -y); r.value:SetPoint("TOPRIGHT", -12, -y)
                r.label:Show(); r.value:Show()
                y = y + 21
            end
        end
        self.sum:SetHeight(withLearn and 179 or 158)
    end
    mp.note = Theme.CreateFontString(sum, 10, "muted")
    mp.note:SetPoint("BOTTOMLEFT", 12, 10)
    mp.note:SetPoint("BOTTOMRIGHT", -12, 10)
    mp.note:SetWordWrap(true)
    mp.note:SetJustifyV("BOTTOM")

    local mats = CreateFrame("ScrollFrame", nil, panel)
    mats:SetPoint("TOPLEFT", 14, -78)
    mats:SetPoint("BOTTOMRIGHT", sum, "TOPRIGHT", 0, 10)
    mats.content = CreateFrame("Frame", nil, mats)
    mats.content:SetSize(1, 1)
    mats:SetScrollChild(mats.content)
    mats:SetScript("OnSizeChanged", function(_, w) mats.content:SetWidth(w) end)
    mats:EnableMouseWheel(true)
    Theme.SmoothScroll(mats, mats.content, 56)
    mats.empty = Theme.CreateFontString(mats, 11, "muted")
    mats.empty:SetPoint("TOPLEFT", 0, -4)
    mats.empty:SetPoint("RIGHT", 0, 0)
    mats.empty:SetWordWrap(true)
    mats.empty:SetText(opts.emptyText or L["Nothing to buy."])
    mp.panel, mp.mats = panel, mats

    function mp:Reset() mats:SetVerticalScroll(0) end

    local function setSummary(summary)
        local rows = mp.sumRows
        if not summary.prices then
            for _, r in ipairs(rows) do r.label:Hide(); r.value:Hide() end
            mp.divider:Hide()
            mp.note:SetText(L["Install or enable Auctionator to see prices and the net cost."])
            mp.note:SetTextColor(Theme.Color("muted"))
            return
        end
        mp:Place(summary.learn ~= nil)
        mp.divider:Show()
        rows[1].value:SetText(money(summary.cost))
        rows[2].value:SetText(money(summary.buy))
        rows[3].value:SetText(summary.resale > 0 and ("-" .. money(summary.resale)) or "-")
        rows[3].value:SetTextColor(Theme.Color(summary.resale > 0 and "done" or "muted"))
        if summary.learn then
            rows[4].value:SetText(summary.learn > 0 and money(summary.learn) or "-")
            rows[4].value:SetTextColor(Theme.Color(summary.learn > 0 and "text" or "muted"))
        end
        local profit = summary.net < 0
        rows[5].label:SetText(profit and L["Net profit"] or L["Net cost"])
        rows[5].label:SetTextColor(Theme.Color(profit and "done" or "goldBright"))
        rows[5].value:SetText(money(math.abs(summary.net)))
        local unpriced = summary.unpricedMats + summary.unpricedOutputs
        if unpriced > 0 then
            mp.note:SetText(format(unpriced > 1 and L["%d items without a known price are not counted."] or L["%d item without a known price is not counted."], unpriced))
            mp.note:SetTextColor(Theme.Color("remaining"))
        else
            mp.note:SetText(format(L["Resale uses the better of the auction price (minus the %d%% cut) and the vendor price."],
                CW.ShoppingList.GetAHCut() * 100))
            mp.note:SetTextColor(Theme.Color("muted"))
        end
    end

    function mp:SetData(items, summary)
        local ready = 0
        for i, it in ipairs(items) do
            local r = mp.rows[i]
            if not r then r = createMatRow(mats.content); mp.rows[i] = r end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -((i - 1) * MAT_STEP))
            r:SetPoint("TOPRIGHT", 0, -((i - 1) * MAT_STEP))
            local ok = it.have >= it.need
            if ok then ready = ready + 1 end
            r.itemID = it.itemID
            r.icon.tex:SetTexture(it.icon or 134400)
            r.name:SetText(it.name)
            r.name:SetTextColor(Theme.Color(ok and "muted" or "text"))
            r.holders = not ok and CW.Bags and CW.Bags.Holders and CW.Bags.Holders(it.itemID) or nil
            local txt = it.make and format(L["To make: %d (have %d)"], it.need, it.have) or format("%d / %d", it.have, it.need)
            if r.holders and #r.holders > 0 then
                local parts = {}
                for j = 1, math_min(#r.holders, 3) do parts[j] = r.holders[j].name .. " " .. r.holders[j].count end
                txt = txt .. "  |cff8fbf8f" .. L["Bank:"] .. " " .. table.concat(parts, ", ") .. "|r"
            end
            r.count:SetText(txt)
            r.count:SetTextColor(Theme.Color(ok and "done" or "remaining"))
            if it.make then
                r.cost:SetText(L["crafted"]); r.cost:SetTextColor(Theme.Color("muted")); r.unit:SetText("")
            elseif summary.prices then
                r.cost:SetText(it.cost and money(it.cost) or L["no price"])
                r.cost:SetTextColor(Theme.Color(it.cost and "text" or "muted"))
                r.unit:SetText(it.unit and (money(it.unit) .. " ea") or "")
            else
                r.cost:SetText(""); r.unit:SetText("")
            end
            r:Show()
        end
        for i = #items + 1, #mp.rows do mp.rows[i]:Hide() end
        mats.content:SetHeight(math_max(1, #items * MAT_STEP))
        mats.empty:SetShown(#items == 0)
        panel.summary:SetText(#items > 0 and format(L["%d / %d ready"], ready, #items) or "")
        panel.bar:SetProgress(ready, #items)
        panel.bar:SetShown(#items > 0)
        setSummary(summary)
        local maxScroll = math_max(0, mats.content:GetHeight() - mats:GetHeight())
        if mats:GetVerticalScroll() > maxScroll then mats:SetVerticalScroll(maxScroll) end
    end

    return mp
end
