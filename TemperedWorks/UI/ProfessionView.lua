local ADDON_NAME, CW = ...
local L = CW.L

-- Profession view: tab bar + the tab contents.
--   crafting professions: Recipes | Route | Shopping list | Profitability      gathering professions: Guide
--   every profession with a known spell (fishing, find herbs, smelting...) also gets Spells
local Theme = CW.Theme
local PV = {}
CW.ProfessionView = PV

local CreateFrame, ipairs = CreateFrame, ipairs
local TAB_H = 42

local f, tabBar, body
local tabs, views = {}, {}

local TAB_DEFS = {
    { id = "recipes", label = L["Recipes"] },
    { id = "route", label = L["Route"] },
    { id = "shopping", label = L["Shopping list"] },
    { id = "profit", label = L["Profitability"] },
    { id = "guide", label = L["Guide"] },
    { id = "loot", label = L["Gathering"] },
    { id = "spells", label = L["Spells"] },
}

function PV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    tabBar = CreateFrame("Frame", nil, f)
    tabBar:SetPoint("TOPLEFT", 0, 0)
    tabBar:SetPoint("TOPRIGHT", 0, 0)
    tabBar:SetHeight(TAB_H)
    if Theme.CanSlice() then
        tabBar.hasBanner = true -- (kept as the "art available" flag: amber glow under the active tab, ornament line)
        local ofr = CreateFrame("Frame", nil, f)
        ofr:SetFrameLevel(f:GetFrameLevel() + 20)
        ofr:SetPoint("BOTTOMLEFT", tabBar, "BOTTOMLEFT", 8, -8)
        ofr:SetPoint("BOTTOMRIGHT", tabBar, "BOTTOMRIGHT", -8, -8)
        ofr:SetHeight(16)
        local line = Theme.CreateOrnament(ofr)
        line:SetAllPoints()
    else
        local line = Theme.CreateDivider(tabBar, "border")
        line:SetPoint("BOTTOMLEFT", 0, 0)
        line:SetPoint("BOTTOMRIGHT", 0, 0)
    end

    for _, def in ipairs(TAB_DEFS) do
        local b = CreateFrame("Button", nil, tabBar)
        b:SetSize(120, TAB_H)
        b.text = Theme.CreateFontString(b, 13, "muted")
        b.text:SetPoint("CENTER", 0, 1)
        b.text:SetJustifyH("CENTER")
        b.text:SetText(CW.Upper(def.label))
        b.underline = b:CreateTexture(nil, "OVERLAY")
        b.underline:SetTexture(Theme.WHITE)
        b.underline:SetHeight(2)
        b.underline:SetPoint("BOTTOMLEFT", 14, 0)
        b.underline:SetPoint("BOTTOMRIGHT", -14, 0)
        b.underline:SetVertexColor(Theme.Color("gold"))
        b.underline:Hide()
        if tabBar.hasBanner then
            b.glow = b:CreateTexture(nil, "BACKGROUND", nil, 2)
            b.glow:SetTexture(Theme.Art.tabGlow)
            Theme.Tint(b.glow, "tabGlow")
            b.glow:SetAllPoints()
            b.glow:Hide()
        end
        b.id = def.id
        b:SetScript("OnClick", function() PV:SelectTab(def.id) end)
        b:SetScript("OnEnter", function(self) if PV.tab ~= self.id then self.text:SetTextColor(Theme.Color("text")) end end)
        b:SetScript("OnLeave", function(self) if PV.tab ~= self.id then self.text:SetTextColor(Theme.Color("muted")) end end)
        tabs[def.id] = b
    end

    body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, 0)
    body:SetPoint("BOTTOMRIGHT", 0, 0)

    CW.RecipesTab:Create(body)
    CW.RouteView:Create(body)
    CW.ShoppingTab:Create(body)
    CW.ProfitTab:Create(body)
    CW.GatherView:Create(body)
    CW.LootView:Create(body)
    CW.SpellsTab:Create(body)
    views.recipes, views.route, views.shopping, views.guide = CW.RecipesTab, CW.RouteView, CW.ShoppingTab, CW.GatherView
    views.spells = CW.SpellsTab
    views.loot = CW.LootView
    views.profit = CW.ProfitTab
    for _, v in pairs(views) do v.frame:Hide() end
    self.frame:Hide()
    return f
end

--- Gathering professions get the Guide first; they also get the crafting tabs when they have recipes
--- (Mining: smelting). Crafting professions: Recipes | Route | Shopping list.
local function baseTabs(key)
    if CW.Gathering.Get(key) then
        local R = CW.Recipes
        local live = R.OpenKey() == key and R.key == key and not R.offline and #R.entries > 0 -- window open with recipes
        local known = (CW.RecipeData and CW.RecipeData[key]) or (CW.charDB.recipeCache and CW.charDB.recipeCache[key])
        return (live or known) and { "guide", "recipes", "route", "shopping", "profit" } or { "guide" }
    end
    if #CW.Gathering.FeedsFrom(key) > 0 then return { "recipes", "route", "shopping", "profit", "loot" } end
    return { "recipes", "route", "shopping", "profit" }
end

--- Someone else's profession (link): their recipes only.
function PV.ViewingOther(key)
    return CW.Recipes.OpenKey() == key and CW.Recipes.IsOther()
end

function PV.AvailableTabs(key)
    if PV.ViewingOther(key) then return { "recipes" } end
    local tabsList = baseTabs(key)
    if #CW.Spells.ForProfession(key) > 0 then tabsList[#tabsList + 1] = "spells" end
    return tabsList
end

local function layoutTabs(available)
    for _, def in ipairs(TAB_DEFS) do tabs[def.id]:Hide() end
    for i, id in ipairs(available) do -- centered under the window title
        local b = tabs[id]
        b:Show()
        b:ClearAllPoints()
        b:SetPoint("TOP", tabBar, "TOP", (i - (#available + 1) / 2) * 124, 0)
    end
end

--- Show a profession; `tab` optional (defaults to the last tab used, else Recipes / Guide).
function PV:Show(key, tab)
    self.key = key
    local prof = CW.RouteManager:GetProfession(key)
    local name = prof and prof.name
    if PV.ViewingOther(key) then
        local _, base = CW.Recipes.OpenKey()
        name = (base and base.professionName) or name
    end
    CW.MainFrame:SetTitle(name or L["Profession"])
    local available = PV.AvailableTabs(key)
    self.available = table.concat(available, ",")
    layoutTabs(available)

    CW.charDB.lastTab = CW.charDB.lastTab or {}
    local want = tab or CW.charDB.lastTab[key]
    local ok = false
    for _, id in ipairs(available) do if id == want then ok = true end end
    self:SelectTab(ok and want or available[1])
end

function PV:SelectTab(id)
    self.tab = id
    if not PV.ViewingOther(self.key) then -- a link must not overwrite the tab we last used on our own profession
        CW.charDB.lastTab = CW.charDB.lastTab or {}
        CW.charDB.lastTab[self.key] = id
    end
    for tid, b in pairs(tabs) do
        local active = tid == id
        b.text:SetTextColor(Theme.Color(active and "sand" or "muted"))
        b.underline:SetShown(active)
        if b.glow then b.glow:SetShown(active) end
    end
    for vid, v in pairs(views) do v.frame:SetShown(vid == id) end
    views[id]:Show(self.key)
end

function PV:Refresh()
    -- recipes may appear after the first show (a gathering profession whose window has recipes)
    if self.key then
        local available = PV.AvailableTabs(self.key)
        local joined = table.concat(available, ",")
        if joined ~= self.available then
            self.available = joined
            layoutTabs(available)
            local ok = false
            for _, id in ipairs(available) do if id == self.tab then ok = true end end
            if not ok then self:SelectTab(available[1]) return end
        end
    end
    if self.tab and views[self.tab] then views[self.tab]:Refresh() end
end
