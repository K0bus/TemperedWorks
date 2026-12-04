local ADDON_NAME, CW = ...
local L = CW.L

-- Profitability tab: every recipe of the profession, learned or not, with what a craft costs, what it sells for and
-- the profit and return on investment (Craft/Prices.lua, after the auction cut). Sortable, with two filters.
local Theme = CW.Theme
local R, P = CW.Recipes, CW.Prices
local PT = {}
CW.ProfitTab = PT

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local PAD, ROW_H, HEAD_H = 14, 26, 24
local COLS = { -- fixed columns, right to left from the edge: key, width, label
    { "roi", 64, L["ROI"] }, { "profit", 104, L["Profit"] }, { "sale", 104, L["Sells for"] },
    { "cost", 104, L["Cost"] }, { "skill", 56, L["Skill"] },
}

local f, list, empty, note, head
local heads = {}

local function state()
    CW.charDB.profitTab = CW.charDB.profitTab or { sort = "roi", desc = true }
    return CW.charDB.profitTab
end

local function money(c) return CW.MaterialsPanel.Money(c) end

--- Rows for profession `key` under the filters/sort of `st`: { e, cost, sale, profit, roi, skill }.
function PT.Build(key, st)
    local out = {}
    for _, e in ipairs(R.PickerList(key) or {}) do
        if e.learned or not st.learnedOnly then
            local c = P.Craft(e.id)
            local d = R.Data(e.id)
            local row = { e = e, skill = d and d.low, cost = c and c.cost, sale = c and c.sale,
                          profit = c and c.profit, roi = c and c.roi }
            if not st.profitableOnly or (row.profit and row.profit > 0) then out[#out + 1] = row end
        end
    end
    local k, desc = st.sort or "roi", st.desc
    table.sort(out, function(a, b)
        local x, y
        if k == "name" then x, y = a.e.name, b.e.name else x, y = a[k], b[k] end
        if x == nil or y == nil then
            if x == y then return a.e.name < b.e.name end
            return x ~= nil -- unpriced rows sink, whatever the direction
        end
        if x == y then return a.e.name < b.e.name end
        if desc then return x > y end
        return x < y
    end)
    return out
end

----------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------
local function createRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    r:SetHeight(ROW_H)
    Theme.Surface(r, "bgRow", "bgRow")
    r.icon = Theme.CreateIconFrame(r, ROW_H - 6)
    r.icon:SetPoint("LEFT", 6, 0)
    local x = -PAD
    r.cols = {}
    for _, c in ipairs(COLS) do
        local fs = Theme.CreateFontString(r, 11, "text")
        fs:SetPoint("RIGHT", x, 0)
        fs:SetWidth(c[2] - 8)
        fs:SetJustifyH("RIGHT")
        r.cols[c[1]] = fs
        x = x - c[2]
    end
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.cols.skill, "LEFT", -8, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        if self.recipeID then CW.Tooltip.Recipe(self, self.recipeID) end
    end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "bgRow"); CW.Tooltip.Hide() end)
    r:SetScript("OnClick", function(self)
        if not self.recipeID then return end
        CW.RecipesTab.selected = self.recipeID -- the Recipes tab opens on it (when its filters show it)
        CW.ProfessionView:SelectTab("recipes")
    end)
    return r
end

local function bindRow(r, row)
    local e = row.e
    r.recipeID = e.id
    r.icon.tex:SetTexture(e.icon or 134400)
    r.name:SetText(e.name)
    r.name:SetTextColor(Theme.Color(R.DifficultyColor(e)))
    r:SetAlpha(e.learned and 1 or 0.65)
    r.cols.skill:SetText(row.skill and tostring(row.skill) or "")
    r.cols.skill:SetTextColor(Theme.Color("muted"))
    r.cols.cost:SetText(row.cost and money(row.cost) or "-")
    r.cols.sale:SetText(row.sale and money(row.sale) or "-")
    if row.profit then
        r.cols.profit:SetText((row.profit < 0 and "-" or "") .. money(math.abs(row.profit)))
        r.cols.profit:SetTextColor(Theme.Color(row.profit >= 0 and "done" or "remaining"))
    else
        r.cols.profit:SetText("-"); r.cols.profit:SetTextColor(Theme.Color("muted"))
    end
    if row.roi then
        r.cols.roi:SetText(format("%d%%", math.floor(row.roi + 0.5)))
        r.cols.roi:SetTextColor(Theme.Color(P.ROIColor(row.roi)))
    else
        r.cols.roi:SetText("-"); r.cols.roi:SetTextColor(Theme.Color("muted"))
    end
end

----------------------------------------------------------------------
-- Tab
----------------------------------------------------------------------
local function setSort(key)
    local st = state()
    if st.sort == key then st.desc = not st.desc else st.sort, st.desc = key, key ~= "name" and key ~= "skill" and key ~= "cost" end
    PT:Refresh()
end

function PT:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    local title = Theme.CreateFontString(f, 14, "goldBright")
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetText(L["Profitability"])
    local st = state()
    local learned = Theme.CreateCheckbox(f, L["Learned only"], function(on) state().learnedOnly = on; PT:Refresh() end)
    learned:SetPoint("TOPRIGHT", -PAD, -PAD)
    learned:SetChecked(st.learnedOnly)
    local gain = Theme.CreateCheckbox(f, L["Profitable only"], function(on) state().profitableOnly = on; PT:Refresh() end)
    gain:SetPoint("RIGHT", learned.label, "LEFT", -18, 0)
    gain:SetChecked(st.profitableOnly)
    self.learnedBox, self.gainBox = learned, gain

    head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", PAD, -PAD - 28)
    head:SetPoint("TOPRIGHT", -PAD, -PAD - 28)
    head:SetHeight(HEAD_H)
    local x = 0
    local function headBtn(key, label, width, anchorLeft)
        local b = CreateFrame("Button", nil, head)
        b:SetHeight(HEAD_H)
        if width then b:SetWidth(width) end
        b.text = Theme.CreateFontString(b, 11, "gold")
        b.text:SetAllPoints()
        b.text:SetJustifyH(anchorLeft and "LEFT" or "RIGHT")
        b.label, b.key = label, key
        b:SetScript("OnClick", function() setSort(key) end)
        heads[key] = b
        return b
    end
    for _, c in ipairs(COLS) do
        local b = headBtn(c[1], c[3], c[2] - 8)
        b:SetPoint("RIGHT", head, "RIGHT", x, 0)
        x = x - c[2]
    end
    local nameHead = headBtn("name", L["Recipe"], nil, true)
    nameHead:SetPoint("LEFT", head, "LEFT", ROW_H + 8, 0)
    nameHead:SetPoint("RIGHT", heads.skill, "LEFT", -8, 0)

    list = CW.VirtualList.Create(f, ROW_H + 3, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -4)
    list.frame:SetPoint("BOTTOMRIGHT", -PAD, PAD)

    empty = Theme.CreateFontString(f, 13, "muted")
    empty:SetPoint("CENTER", list.frame, "CENTER", 0, 0)
    empty:SetWidth(420)
    empty:SetJustifyH("CENTER")
    return f
end

function PT:Show(key) self.key = key; self:Refresh() end

function PT:Refresh()
    local key = self.key
    if not (f and key) then return end
    local st = state()
    for k, b in pairs(heads) do
        local on = st.sort == k
        b.text:SetText(b.label .. (on and (st.desc and " v" or " ^") or ""))
        b.text:SetTextColor(Theme.Color(on and "goldBright" or "gold"))
    end
    self.learnedBox:SetChecked(st.learnedOnly)
    self.gainBox:SetChecked(st.profitableOnly)
    if not CW.ShoppingList.HasPrices() then
        list:SetItems({}, true)
        empty:SetText(L["Needs Auctionator to price the recipes."])
        empty:Show()
        return
    end
    local rows = PT.Build(key, st)
    list:SetItems(rows, true)
    empty:SetText(L["No recipe matches these filters."])
    empty:SetShown(#rows == 0)
end
