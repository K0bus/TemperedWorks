local ADDON_NAME, CW = ...
local L = CW.L

-- Class trainer window (/tw trainer, minimap menu, Hub button): spells and ranks of a class with level and price, and the
-- trainers (nearest first, your faction). Data and scan: Modules/ClassTrainer.lua.
local Theme = CW.Theme
local V = {}
CW.TrainerView = V

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local PAD, ROW_H, TRAIN_W = 14, 38, 250

local f, spellList, trainerList
V.mode = "todo" -- all | todo | avail
V.class = nil
V.open = {} -- [class .. key] = true when the ranks of a spell are unfolded

local STATE_COLOR = { known = "done", available = "goldBright", locked = "muted" }
local function money(c) return CW.MaterialsPanel.Money(c or 0) end

local function createSpellRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(28, 28)
    r.icon:SetPoint("LEFT", 8, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.right = Theme.CreateFontString(r, 12, "goldBright")
    r.right:SetPoint("RIGHT", -10, 0)
    r.right:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.right, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r, 11, "muted")
    r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 0)
    r.sub:SetPoint("RIGHT", r.right, "LEFT", -8, 0)
    r.sub:SetWordWrap(false)
    r:SetScript("OnClick", function(self)
        local it = self.item
        if it and it.group then V.open[V.class .. it.group.key] = not V.open[V.class .. it.group.key]; V:Refresh() end
    end)
    r:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        if self.item and self.item.id then CW.Tooltip.Spell(self, self.item.id) end
    end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "border"); CW.Tooltip.Hide() end)
    return r
end

local function bindSpell(r, it)
    local g, rk = it.group, it.rank
    r.item = { group = it.rank and nil or g, id = (rk or g.next or g.ranks[1]).id }
    local indent = rk and 22 or 0
    r.icon:ClearAllPoints()
    r.icon:SetPoint("LEFT", 8 + indent, 0)
    r.icon:SetTexture(g.icon)
    r.icon:SetSize(rk and 22 or 28, rk and 22 or 28)
    if rk then
        r.name:SetText(Theme.Hex(STATE_COLOR[rk.state]) .. format(rk.rank > 0 and L["Rank %d"] or L["Learn"], rk.rank) .. "|r")
        r.sub:SetText(format(L["Level %d"], rk.level) .. (rk.live and "" or "  " .. Theme.Hex("muted") .. L["(Classic)"] .. "|r"))
        r.right:SetText(rk.state == "known" and Theme.Hex("done") .. L["Learned"] or (rk.state == "locked" and Theme.Hex("muted") or "") .. money(rk.cost))
    else
        local n = g.next
        local fold = V.open[V.class .. g.key] and "- " or "+ "
        r.name:SetText(fold .. g.name)
        if n then
            r.sub:SetText(format(L["Next: %s, level %d"], n.rank > 0 and format(L["Rank %d"], n.rank) or L["Learn"], n.level))
            r.right:SetText((n.state == "locked" and Theme.Hex("muted") or "") .. money(n.cost))
        else
            r.sub:SetText(format(L["%d ranks"], #g.ranks))
            r.right:SetText(Theme.Hex("done") .. L["Learned"])
        end
    end
end

local function createTrainerRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.btn = Theme.CreateButton(r, 44, 22, L["Map"])
    r.btn:SetPoint("RIGHT", -8, 0)
    r.btn:SetScript("OnClick", function() if r.item then CW.Sources.SetWaypoint(r.item) end end)
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("TOPLEFT", 8, -6)
    r.name:SetPoint("RIGHT", r.btn, "LEFT", -6, 0)
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r, 11, "muted")
    r.sub:SetPoint("BOTTOMLEFT", 8, 6)
    r.sub:SetPoint("RIGHT", r.btn, "LEFT", -6, 0)
    r.sub:SetWordWrap(false)
    return r
end

local function bindTrainer(r, e)
    r.item = e.x and e or nil
    r.name:SetText(e.npc)
    local zone = e.map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(e.map)
    zone = zone and zone.name or e.zone
    local tag = e.disc > 0 and format("  %s-%d%%|r", Theme.Hex("done"), e.disc * 100 + 0.5) or ""
    r.sub:SetText((e.x and format("%s (%.0f, %.0f)", zone or "?", e.x, e.y) or (e.sub ~= "" and e.sub or L["Position unknown"])) .. tag)
    r.btn:SetShown(e.x ~= nil)
end

----------------------------------------------------------------------
function V:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f
    f.tabBar = Theme.CreateTabBar(f, { { id = "todo", label = L["To learn"] }, { id = "avail", label = L["Available now"] }, { id = "all", label = L["All"] } },
        function(id) V.mode = id; V:Refresh() end)
    local TOP = f.tabBar.height + PAD
    f.dd = Theme.CreateDropdown(f, 170, function()
        local out = {}
        for _, c in ipairs(CW.ClassTrainer.CLASSES) do out[#out + 1] = { c, LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[c] or c } end
        return out
    end, function(c) V.class = c; V:Refresh() end)
    f.dd:SetPoint("TOPRIGHT", -PAD, -TOP + 4)
    f.summary = Theme.CreateFontString(f, 13, "sand")
    f.summary:SetPoint("TOPLEFT", PAD, -TOP)
    f.summary:SetPoint("RIGHT", f.dd, "LEFT", -8, 0)
    f.summary:SetWordWrap(false)
    f.upgrade = Theme.CreatePrimaryButton(f, 200, 22, "")
    f.upgrade:SetPoint("TOPLEFT", PAD, -(TOP + 24))
    f.upgrade:SetScript("OnClick", function() CW.ClassTrainer.ApplyUpgrades(); V:Refresh() end)
    f.upgrade:Hide()
    f.near = Theme.CreateButton(f, 44, 20, L["Map"])
    f.near:SetPoint("BOTTOMRIGHT", -PAD, PAD - 3)
    f.near:SetScript("OnClick", function(self) if self.place then CW.Sources.SetWaypoint(self.place) end end)
    f.near:Hide()
    f.foot = Theme.CreateFontString(f, 11, "muted")
    f.foot:SetPoint("BOTTOMLEFT", PAD, PAD)
    f.foot:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    f.foot:SetWordWrap(false)
    f.foot:SetText(L["Not taught by a class trainer: quests, pets, demons, racial spells. Prices and levels are Classic values until you open a trainer."])

    spellList = CW.VirtualList.Create(f, ROW_H, createSpellRow, bindSpell)
    f.trainTitle = Theme.CreateSectionLabel(f, L["Trainers"])
    trainerList = CW.VirtualList.Create(f, 44, createTrainerRow, bindTrainer)
    V.home, V.top = parent, TOP
    V:Layout()
    return f
end

--- Full layout (spells left, trainers right) or compact (spell book tab: narrow, only the nearest trainer in the footer).
function V:Layout()
    local TOP = V.top
    local compact = V.attached and (f:GetWidth() or 0) > 0 and f:GetWidth() < 560 -- narrow host: no trainer column
    spellList.frame:ClearAllPoints()
    spellList.frame:SetPoint("TOPLEFT", PAD, -(TOP + 54))
    spellList.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", compact and -PAD or -(TRAIN_W + PAD * 2), PAD + 22)
    f.trainTitle:ClearAllPoints()
    f.trainTitle:SetPoint("TOPLEFT", f, "TOPRIGHT", -(TRAIN_W + PAD), -(TOP + 32))
    trainerList.frame:ClearAllPoints()
    trainerList.frame:SetPoint("TOPRIGHT", -PAD, -(TOP + 54))
    trainerList.frame:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", -(TRAIN_W + PAD), PAD + 22)
    V.compact = compact
    f.trainTitle:SetShown(not compact); trainerList.frame:SetShown(not compact)
end

--- Move the view into another frame (the spell book's trainer tab); Detach puts it back in its window.
function V:Attach(pane)
    if not f then return end
    V.attached = true
    f:SetParent(pane); f:ClearAllPoints(); f:SetAllPoints(pane); f:Show()
    V.class = V.class or CW.ClassTrainer.PlayerClass()
    C_Timer.After(0, function() V:Layout(); V:Refresh() end) -- sizes are known one frame later
    V:Layout(); V:Refresh()
end

function V:Detach()
    if not (f and V.attached) then return end
    V.attached = false
    f:SetParent(V.home); f:ClearAllPoints(); f:SetAllPoints(V.home)
    f:Hide()
    V:Layout()
end

function V:Show(class)
    V:Detach()
    V.class = class or V.class or CW.ClassTrainer.PlayerClass()
    CW.MainFrame:SetTitle(L["Class trainer"])
    self:Refresh()
end

function V:Refresh()
    if not (f and V.class) then return end
    local CT = CW.ClassTrainer
    f.tabBar:SetActive(V.mode)
    f.dd:SetValue(V.class)
    local groups = CT.Groups(V.class)
    local n, cost, an, acost = CT.Totals(groups)
    f.summary:SetText(format(L["%s%d|r to learn (%s)   %s%d|r available now (%s)"], Theme.Hex("goldBright"), n, money(cost), Theme.Hex("goldBright"), an, money(acost)))
    local disc = CT.BestDiscount(V.class)
    if not V.compact then f.foot:SetText(disc > 0 and format(L["Prices include your reputation discount at the best trainer (-%d%%)."], disc * 100 + 0.5) or L["Not taught by a class trainer: quests, pets, demons, racial spells. Prices and levels are Classic values until you open a trainer."]) end
    local items = {}
    for _, g in ipairs(groups) do
        local show = V.mode == "all" or (V.mode == "todo" and g.todo > 0)
        if V.mode == "avail" then for _, r in ipairs(g.ranks) do if r.state == "available" then show = true end end end
        if show then
            items[#items + 1] = { group = g }
            if V.open[V.class .. g.key] then
                for _, r in ipairs(g.ranks) do
                    if V.mode == "all" or (V.mode == "todo" and r.state ~= "known") or (V.mode == "avail" and r.state == "available") then
                        items[#items + 1] = { group = g, rank = r }
                    end
                end
            end
        end
    end
    spellList:SetItems(items, true)
    local trainers = CT.Trainers(V.class)
    trainerList:SetItems(trainers, true)
    local up = V.class == CT.PlayerClass() and #CT.Outdated() or 0
    f.upgrade:SetShown(up > 0)
    f.upgrade.text:SetText(format(L["Replace %d lower ranks on your bars"], up))
    f.near:SetShown(V.compact and trainers[1] and trainers[1].x and true or false)
    f.near.place = trainers[1]
    if V.compact and trainers[1] then f.foot:SetText(format(L["Nearest: %s"], trainers[1].npc)) end
end
