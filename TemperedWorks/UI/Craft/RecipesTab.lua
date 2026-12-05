local ADDON_NAME, CW = ...
local L = CW.L

-- Recipes tab: skill bar, search + filter, category tree (virtual list) on the left, detail panel on the right.
local Theme = CW.Theme
local RT = {}
CW.RecipesTab = RT

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local LIST_W, PAD, ROW_H = 330, 14, 26
local R, P, SL

local f, body, skillBar, skillText, search, filterBtn, list, detail, notOpen, openHolder, openBtn
RT.selected = nil

----------------------------------------------------------------------
-- List rows
----------------------------------------------------------------------
local function createRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.marker = r:CreateTexture(nil, "ARTWORK")
    r.marker:SetTexture(Theme.WHITE)
    r.marker:SetWidth(3)
    r.marker:SetPoint("TOPLEFT", 0, 0)
    r.marker:SetPoint("BOTTOMLEFT", 0, 0)
    r.marker:SetVertexColor(Theme.Color("gold"))
    r.arrow = Theme.CreateIcon(r, "chevron_right", 12, "gold")
    r.star = Theme.CreateButton(r, 14, 14)
    Theme.Unskin(r.star)
    Theme.SetButtonIcon(r.star, "auctionhouse-icon-favorite", "*", nil, 12)
    r.star:SetBackdrop(nil)
    r.star:SetScript("OnClick", function()
        local e = r.item and r.item.entry
        if e then CW.Favorites.Toggle(e.id, e.favorite); RT:Rebuild() end
    end)
    r.count = Theme.CreateFontString(r, 11, "muted")
    r.count:SetPoint("RIGHT", -8, 0)
    r.count:SetJustifyH("RIGHT")
    r.profit = Theme.CreateFontString(r, 10, "muted")
    r.profit:SetPoint("RIGHT", r.count, "LEFT", -8, 0)
    r.profit:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if self.item and self.item.type == "recipe" then
            self:SetBackdropColor(Theme.Color("bgRowHover"))
            CW.Tooltip.Recipe(self, self.item.entry.id, "ANCHOR_RIGHT")
        end
    end)
    r:SetScript("OnLeave", function(self) RT:StyleRow(self); CW.Tooltip.Hide() end)
    r:SetScript("OnClick", function(self)
        local it = self.item
        if not it then return end
        if it.type == "recipe" then
            RT.selected = it.entry.id
            detail:SetRecipe(it.entry)
            list:Refresh()
        else
            R.ToggleCollapsed(it.key)
            RT:Rebuild(true)
        end
    end)
    return r
end

function RT:StyleRow(r)
    local it = r.item
    if not it then return end
    local sel = it.type == "recipe" and RT.selected == it.entry.id
    r:SetBackdropColor(Theme.Color(sel and "goldDim" or (it.type == "recipe" and "bgRow" or "bgTop")))
    Theme.SetBorderColor(r, sel and "gold" or (it.type == "recipe" and "bgRow" or "bgTop"))
end

local function bindRow(r, it)
    local isRecipe = it.type == "recipe"
    local indent = it.type == "group" and 6 or (it.type == "category" and 18 or 32)
    r.arrow:ClearAllPoints()
    r.name:ClearAllPoints()
    r.star:ClearAllPoints()
    r.arrow:SetShown(not isRecipe)
    r.star:SetShown(isRecipe)
    r.marker:Hide()
    if isRecipe then
        local e = it.entry
        r.star:SetPoint("LEFT", 14, 0)
        r.name:SetPoint("LEFT", 34, 0)
        r.name:SetPoint("RIGHT", r.profit, "LEFT", -6, 0)
        r.name:SetText(e.name)
        r.name:SetTextColor(Theme.Color(R.DifficultyColor(e)))
        r.name:SetAlpha(e.learned and 1 or 0.7)
        local fav = CW.Favorites.IsFavorite(e.id, e.favorite)
        r.star:SetAlpha(fav and 1 or 0)
        local craftable = e.learned and R.Craftable(e.id) or 0
        if e.learned then
            r.count:SetText(craftable > 0 and tostring(craftable) or "")
        else
            local src = R.Source(e.id)
            r.count:SetText(src and (src.kind == "trainer" and L["Trainer"] or L["Recipe"]) or "")
        end
        local c = e.learned and P.Craft(e.id)
        if c and c.profit and not (CW.db and CW.db.listProfit == false) then
            r.profit:SetText((c.profit < 0 and "-" or "") .. CW.MaterialsPanel.Money(math.abs(c.profit)))
            r.profit:SetTextColor(Theme.Color(c.profit >= 0 and "done" or "remaining"))
        else
            r.profit:SetText("")
        end
        r.marker:SetShown(RT.routeRecipe == e.id)
    else
        r.arrow:SetPoint("LEFT", indent, 0)
        r.arrow:SetTexture(Theme.IconPath(it.collapsed and "chevron_right" or "chevron_down"))
        r.name:SetPoint("LEFT", indent + 16, 0)
        r.name:SetPoint("RIGHT", -8, 0)
        r.name:SetText(format("%s (%d)", it.name, it.count))
        r.name:SetTextColor(Theme.Color(it.type == "group" and "goldBright" or "gold"))
        r.count:SetText(""); r.profit:SetText("")
    end
    RT:StyleRow(r)
end

----------------------------------------------------------------------
-- Build
----------------------------------------------------------------------
local function openFilterMenu(anchor)
    if not (_G.MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(anchor, function(_, root)
        for _, def in ipairs(CW.Filters.DEFS) do
            local key = def.key
            if root.CreateCheckbox then
                root:CreateCheckbox(def.label, function() return CW.Filters.Get(RT.key)[key] end,
                    function() CW.Filters.Toggle(RT.key, key); RT:Rebuild() end)
            else
                root:CreateButton(def.label, function() CW.Filters.Toggle(RT.key, key); RT:Rebuild() end)
            end
        end
    end)
end

function RT:Create(parent)
    R, P, SL = CW.Recipes, CW.Prices, CW.ShoppingList
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    body = CreateFrame("Frame", nil, f)
    body:SetAllPoints(f)

    -- Skill bar
    skillBar = Theme.CreateProgressBar(body, 20, "gold")
    skillBar:SetPoint("TOPLEFT", PAD, -PAD)
    skillBar:SetPoint("TOPRIGHT", -PAD, -PAD)
    skillText = Theme.CreateFontString(skillBar, 12, "text")
    skillText:SetPoint("CENTER")
    skillText:SetJustifyH("CENTER")

    -- L["Open to craft"]: shown while the profession window is closed (crafting needs it; browsing does not).
    -- Casting the profession is protected: a secure button, in a plain holder so it can be hidden in combat.
    openHolder = CreateFrame("Frame", nil, body)
    openHolder:SetSize(170, 20)
    openHolder:SetPoint("TOPRIGHT", body, "TOPRIGHT", -PAD, -PAD)
    openBtn = Theme.CreateSecureSpellButton(openHolder, 170, 20, L["Open to craft"])
    openBtn:SetPoint("CENTER", openHolder, "CENTER", 0, 0)
    openHolder:Hide()

    -- Search + filter
    filterBtn = Theme.CreateButton(body, 80, 26, L["Filter"])
    filterBtn:SetPoint("TOPLEFT", skillBar, "BOTTOMLEFT", LIST_W - 80, -10)
    filterBtn:SetScript("OnClick", function(self) openFilterMenu(self) end)
    search = Theme.CreateEditBox(body, LIST_W - 90, 26)
    search:SetPoint("TOPLEFT", skillBar, "BOTTOMLEFT", 0, -10)
    search.placeholder = Theme.CreateFontString(search, 11, "muted")
    search.placeholder:SetPoint("LEFT", 8, 0)
    search.placeholder:SetText(L["Search"])
    search:HookScript("OnTextChanged", function(self)
        self.placeholder:SetShown(self:GetText() == "")
        RT:Rebuild()
    end)

    list = CW.VirtualList.Create(body, ROW_H, createRow, bindRow)
    list.frame:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -8)
    list.frame:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", PAD, PAD)
    list.frame:SetWidth(LIST_W)
    self.list = list

    detail = CW.CraftDetail
    detail:Create(body)
    detail.frame:SetPoint("TOPLEFT", skillBar, "BOTTOMLEFT", LIST_W + 12, -10)
    detail.frame:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -PAD, PAD)

    -- Shown only when there is no recipe data at all for this profession
    notOpen = CreateFrame("Frame", nil, f)
    notOpen:SetAllPoints(f)
    notOpen.text = Theme.CreateFontString(notOpen, 13, "muted")
    notOpen.text:SetPoint("CENTER", 0, 30)
    notOpen.text:SetWidth(400)
    notOpen.text:SetJustifyH("CENTER")
    -- Opening a profession casts a spell: only a secure button clicked by the player may do that.
    notOpen.btn = Theme.CreateSecureSpellButton(notOpen, 200, 30, L["Open profession"])
    notOpen.btn:SetPoint("CENTER", notOpen, "CENTER", 0, -26) -- protected frames cannot anchor to FontStrings
    notOpen:Hide()
    return f
end

--- Pick the data source: the open window (live) or saved/static data (window closed).
function RT:Sync()
    local key = self.key
    if R.OpenKey() == key then
        if R.key ~= key or R.offline or #R.entries == 0 then R.Collect() end
    else
        if R.key ~= key or not R.offline then R.CollectOffline(key) end
    end
    self.offline = R.OpenKey() ~= key
end

function RT:Show(key)
    self.key = key
    self:Refresh(true)
end

--- Rebuild the visible rows (search/filter/collapse changed).
function RT:Rebuild(keepScroll)
    if not self.key then return end
    local searchText = search:GetText()
    local rows = R.BuildRows({ search = searchText, match = CW.Filters.Predicate(self.key, searchText) })
    list:SetItems(rows, keepScroll)
    self.builtVersion = R.version
    -- keep a valid selection
    if not (self.selected and R.byID[self.selected]) then
        self.selected = nil
        for _, row in ipairs(rows) do if row.type == "recipe" then self.selected = row.entry.id; break end end
        detail:SetRecipe(self.selected and R.byID[self.selected] or nil)
    end
end

function RT:Refresh(rebuild)
    local key = self.key
    if not key then return end
    self:Sync()
    local prof = CW.RouteManager:GetProfession(key)
    local other = R.IsOther()
    CW.OwnerPanel:SetViewing(other)
    if other then -- someone else's profession: their name and skill, not ours
        local _, base = R.OpenKey()
        prof = { name = (base and base.professionName) or (prof and prof.name) or L["Profession"],
                 rank = base and base.skillLevel or 0, max = base and base.maxSkillLevel or 0 }
    end
    local hasData = #R.entries > 0
    notOpen:SetShown(not hasData)
    body:SetShown(hasData)
    openHolder:SetShown(hasData and self.offline)
    if prof then openBtn:SetSpell(prof.openSpell or prof.name); notOpen.btn:SetSpell(prof.openSpell or prof.name) end
    if not hasData then
        notOpen.text:SetText(format(L["No recipe data for %s yet.\nOpen the profession once so TemperedWorks can read its recipes."],
            prof and prof.name or L["this profession"]))
        return
    end
    -- the skill bar leaves room for the L["Open to craft"] button while the window is closed
    skillBar:ClearAllPoints()
    skillBar:SetPoint("TOPLEFT", PAD, -PAD)
    skillBar:SetPoint("TOPRIGHT", -PAD - (self.offline and 180 or 0), -PAD)
    if prof then
        skillBar:SetProgress(prof.rank, prof.max)
        local suffix = ""
        if self.offline then suffix = "  -  " .. (R.assumeAll and L["open once to detect your learned recipes"] or L["saved recipes"]) end
        skillText:SetText(format("%s  %d/%d%s", prof.name, prof.rank, prof.max, suffix))
    end
    P.Invalidate()
    -- route marker: recipe of the active route step
    local ev = CW.RouteManager:Evaluate(key)
    self.routeRecipe = ev.active and ev.steps[ev.active] and ev.steps[ev.active].recipeID or nil
    local f = CW.Filters.Get(key)
    if rebuild or self.builtVersion ~= R.version or f.haveMaterials or f.profitable then
        self:Rebuild(true)
    else
        list:Refresh()
    end
    detail:Refresh()
end
