local ADDON_NAME, CW = ...
local L = CW.L

-- Shopping list tab: recipes queued with "Add to list" (crafts editable) + total materials/cost panel.
local Theme = CW.Theme
local ST = {}
CW.ShoppingTab = ST

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local PAD, PANEL_W, ROW_H = 14, 300, 52

local f, list, mp, empty, clearBtn

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = Theme.CreateIconFrame(r, 34)
    r.icon:SetPoint("LEFT", 10, 0)
    r.remove = Theme.CreateIconButton(r, 22, "x", L["Remove from the list"], "common-icon-redx")
    r.remove:SetPoint("RIGHT", -10, 0)
    r.remove:SetScript("OnClick", function() CW.Plan.Remove(r.index); CW.MainFrame:Refresh() end)
    r.stepper = Theme.CreateStepper(r, 1, 9999, function(n) CW.Plan.SetCrafts(r.index, n); CW.MainFrame:Refresh() end)
    r.stepper:SetPoint("RIGHT", r.remove, "LEFT", -12, 0)
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 10, -2)
    r.name:SetPoint("RIGHT", r.stepper, "LEFT", -10, 0)
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r, 10, "muted")
    r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 10, 0)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self) CW.Tooltip.Recipe(self, self.recipeID, "ANCHOR_RIGHT") end)
    r:SetScript("OnLeave", CW.Tooltip.Hide)
    return r
end

local function bindRow(r, e, index)
    r.index, r.recipeID = index, e.recipeID
    r.icon.tex:SetTexture(e.icon or 134400)
    r.name:SetText(e.name)
    r.sub:SetText(e.profName or "")
    r.stepper:SetValue(e.crafts)
end

function ST:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    mp = CW.MaterialsPanel.Create(f, {
        title = L["Shopping list"], subtitle = L["Everything needed for the queued crafts. Stock includes bank."],
        emptyText = L["Add recipes with \"Add to list\" in the Recipes tab."],
    })
    mp.frame:SetWidth(PANEL_W)
    mp.frame:SetPoint("TOPRIGHT", -PAD, -PAD)
    mp.frame:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    self.mp = mp

    clearBtn = Theme.CreateButton(f, 110, 26, L["Clear list"])
    clearBtn:SetPoint("BOTTOMLEFT", PAD, PAD)
    clearBtn:SetScript("OnClick", function(btn)
        if btn.confirm then
            btn.confirm = nil
            CW.Plan.Clear()
            CW.MainFrame:Refresh()
        else
            btn.confirm = true
            btn.text:SetText(L["Click to confirm"])
            btn.text:SetTextColor(Theme.Color("remaining"))
            C_Timer.After(3, function()
                if btn.confirm then btn.confirm = nil; btn.text:SetText(L["Clear list"]); btn.text:SetTextColor(Theme.Color("text")) end
            end)
        end
    end)

    list = CW.VirtualList.Create(f, ROW_H + 4, function(p) return createRow(p) end, bindRow)
    list.frame:SetPoint("BOTTOMLEFT", clearBtn, "TOPLEFT", 0, 10)
    list.frame:SetPoint("TOPRIGHT", mp.frame, "TOPLEFT", -PAD, 0)
    self.list = list

    empty = Theme.CreateFontString(f, 13, "muted")
    empty:SetPoint("CENTER", list.frame, "CENTER", 0, 0)
    empty:SetWidth(360)
    empty:SetJustifyH("CENTER")
    empty:SetText(L["Your shopping list is empty.\nIn the Recipes tab, set a number of crafts and click \"Add to list\"."])
    return f
end

function ST:Show() self.mp:Reset(); self:Refresh() end

function ST:Refresh()
    local entries = CW.Plan.Entries()
    list:SetItems(entries, true)
    empty:SetShown(#entries == 0)
    clearBtn:SetShown(#entries > 0)
    local gross, outputs = CW.Plan.Gross()
    local items, summary = CW.ShoppingList:PriceList(gross, outputs)
    mp:SetData(items, summary)
end
