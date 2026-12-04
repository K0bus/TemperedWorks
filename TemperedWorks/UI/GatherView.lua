local ADDON_NAME, CW = ...
local L = CW.L

-- Gathering guide (Herbalism, Mining, Skinning, Fishing): one card per skill range listing what to gather
-- and where. The range matching the current skill is highlighted and scrolled into view.
local Theme = CW.Theme
local GV = {}
CW.GatherView = GV

local CreateFrame, ipairs, format, math_max, math_min = CreateFrame, ipairs, string.format, math.max, math.min
local PAD, GAP = 14, 8
local HEAD_H, ENTRY_H, ENTRY_GAP = 40, 46, 4

local DIFF_LABEL = {
    orange = L["Orange: skill-up guaranteed"],
    yellow = L["Yellow: skill-up likely"],
    green = L["Green: skill-up unlikely"],
    grey = L["Grey: no more skill-ups, move to the next tier"],
}

local f, scroll, content, ov
local cards = {}

----------------------------------------------------------------------
-- Localized names
----------------------------------------------------------------------
local function itemInfo(entry)
    local name, icon = entry.name, entry.icon
    if entry.item and C_Item then
        if C_Item.GetItemInfo then name = C_Item.GetItemInfo(entry.item) or name end
        if C_Item.GetItemInfoInstant then
            local _, _, _, _, tex = C_Item.GetItemInfoInstant(entry.item)
            icon = tex or icon
        end
    end
    return name, icon
end

local function zoneNames(zones)
    local out = {}
    for _, z in ipairs(zones) do
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(z[1])
        out[#out + 1] = (info and info.name) or z[2]
    end
    return table.concat(out, "  -  ")
end

----------------------------------------------------------------------
-- "What you can gather": icon grid, the skill needed under each icon (colour = skill-up odds)
----------------------------------------------------------------------
local CELL, CELL_GAP, CELL_H = 38, 12, 58

local function heading(parent, text)
    local fs = Theme.CreateFontString(parent, 15, "goldBright")
    fs:SetText(text)
    local line = Theme.CreateDivider(parent, "border")
    line:SetPoint("LEFT", fs, "RIGHT", 10, 0)
    line:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
    return fs
end

local function showEntryTip(self)
    local e = self.entry
    if not e then return end
    if e.item then
        CW.Tooltip.Item(self, e.item)
    else
        CW.Tooltip.Text(self, e.name, { format(L["Required skill: %d"], e.min), zoneNames(e.zones) })
    end
end

local function createCell(grid)
    local c = CreateFrame("Frame", nil, grid)
    c:SetSize(CELL, CELL_H)
    c.icon = Theme.CreateIconFrame(c, CELL)
    c.icon:SetPoint("TOP", 0, 0)
    c.min = Theme.CreateFontString(c, 11, "muted")
    c.min:SetPoint("TOP", c.icon, "BOTTOM", 0, -4)
    c:EnableMouse(true)
    c:SetScript("OnEnter", showEntryTip)
    c:SetScript("OnLeave", CW.Tooltip.Hide)
    return c
end

local function layoutGrid(grid)
    local n = #grid.list
    local cols = math_max(1, math.floor((grid:GetWidth() + CELL_GAP) / (CELL + CELL_GAP)))
    for i, c in ipairs(grid.cells) do
        if i <= n then
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", col * (CELL + CELL_GAP), -row * (CELL_H + 6))
            c:Show()
        else
            c:Hide()
        end
    end
    grid:SetHeight(math_max(1, math.ceil(n / cols) * (CELL_H + 6)))
end

--- A wrapping grid of `entries` (see Gathering data); `skill` colours the numbers. Call grid:Set(entries, skill).
local function createGrid(parent)
    local grid = CreateFrame("Frame", nil, parent)
    grid.cells, grid.list = {}, {}
    function grid:Set(entries, skill)
        self.list = entries
        for i, e in ipairs(entries) do
            local c = self.cells[i]
            if not c then c = createCell(self); self.cells[i] = c end
            c.entry = e
            local _, icon = itemInfo(e)
            local diff = CW.Gathering.GetDifficulty(skill, e)
            c.icon.tex:SetTexture(icon or 134400)
            c.icon.tex:SetDesaturated(not diff)
            c.min:SetText(e.min)
            c.min:SetTextColor(Theme.Color(diff or "remaining"))
        end
        layoutGrid(self)
    end
    grid:SetScript("OnSizeChanged", function(self) if #self.list > 0 then layoutGrid(self) end end)
    return grid
end

--- Flat, de-duplicated list of the entries of a guide, by required skill.
local function allEntries(guide)
    local out, seen = {}, {}
    for _, r in ipairs(guide.ranges) do
        for _, e in ipairs(r.entries) do
            local k = e.item or e.name
            if not seen[k] then seen[k] = true; out[#out + 1] = e end
        end
    end
    table.sort(out, function(a, b) return a.min < b.min end)
    return out
end

----------------------------------------------------------------------
-- "Where to level": one card per skill range
----------------------------------------------------------------------
local ICON_S, ZB_H = 28, 24

local function createCard(parent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.range = Theme.CreateFontString(c, 16, "goldBright")
    c.range:SetPoint("TOPLEFT", 14, -12)
    c.status = Theme.CreateFontString(c, 11, "muted")
    c.status:SetPoint("TOPLEFT", c.range, "BOTTOMLEFT", 0, -3)
    c.icons, c.zones = {}, {}
    c.note = Theme.CreateFontString(c, 11, "muted")
    c.note:SetJustifyH("LEFT")
    c.note:SetWordWrap(true)
    return c
end

local function zoneButton(c, i)
    local b = c.zones[i]
    if b then return b end
    b = Theme.CreateButton(c, 80, ZB_H)
    b.pin = Theme.CreateIcon(b, "pin", 12, "gold")
    b.pin:SetPoint("LEFT", 8, 0)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", b.pin, "RIGHT", 6, 0)
    b:SetScript("OnClick", function(self) if self.map and OpenWorldMap then pcall(OpenWorldMap, self.map) end end)
    c.zones[i] = b
    return b
end

--- Fill and lay out a card for a given width; sets its height.
local function bindCard(c, range, state, skill, width)
    local active = state == "active"
    Theme.SetFill(c, active and "goldDim" or "bgRow")
    Theme.SetBorderColor(c, active and "gold" or "border")
    c.range:SetText(format("%d - %d", range.from, range.to))
    c.range:SetTextColor(Theme.Color(state == "done" and "muted" or "goldBright"))
    c.status:SetText(active and L["You are here"] or state == "done" and L["Done"] or L["Upcoming"])
    c.status:SetTextColor(Theme.Color(active and "goldBright" or state == "done" and "done" or "muted"))

    local left = 124
    for j, entry in ipairs(range.entries) do
        local ic = c.icons[j]
        if not ic then
            ic = CreateFrame("Frame", nil, c)
            ic:SetSize(ICON_S, ICON_S)
            ic.icon = Theme.CreateIconFrame(ic, ICON_S)
            ic.icon:SetAllPoints()
            ic:EnableMouse(true)
            ic:SetScript("OnEnter", showEntryTip)
            ic:SetScript("OnLeave", CW.Tooltip.Hide)
            c.icons[j] = ic
        end
        local _, icon = itemInfo(entry)
        ic.entry = entry
        ic.icon.tex:SetTexture(icon or 134400)
        ic.icon.tex:SetDesaturated(skill < entry.min)
        ic:ClearAllPoints()
        ic:SetPoint("TOPLEFT", left + (j - 1) * (ICON_S + 6), -12)
        ic:Show()
    end
    for j = #range.entries + 1, #c.icons do c.icons[j]:Hide() end

    -- zone buttons (union of the entries' zones), wrapped
    local seen, zl = {}, {}
    for _, entry in ipairs(range.entries) do
        for _, z in ipairs(entry.zones) do
            if not seen[z[1]] then seen[z[1]] = true; zl[#zl + 1] = z end
        end
    end
    local x, y, avail = 0, ICON_S + 22, math_max(100, width - left - 14)
    for i, z in ipairs(zl) do
        local b = zoneButton(c, i)
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(z[1])
        b.text:SetText((info and info.name) or z[2])
        local w = (b.text:GetStringWidth() or 60) + 38
        b:SetWidth(w)
        if x > 0 and x + w > avail then x, y = 0, y + ZB_H + 6 end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", left + x, -y)
        b.map = z[1]
        b:Show()
        x = x + w + 8
    end
    for i = #zl + 1, #c.zones do c.zones[i]:Hide() end
    y = y + ZB_H + 8
    if range.note then
        c.note:ClearAllPoints()
        c.note:SetPoint("TOPLEFT", left, -y)
        c.note:SetWidth(avail)
        c.note:SetText(range.note)
        c.note:Show()
        y = y + (c.note:GetStringHeight() or 12) + 6
    else
        c.note:Hide()
    end
    c:SetHeight(math_max(60, y + 8))
end

----------------------------------------------------------------------
-- View
----------------------------------------------------------------------
function GV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    ov = CreateFrame("Frame", nil, f, "BackdropTemplate")
    ov:SetPoint("TOPLEFT", PAD, -PAD)
    ov:SetPoint("TOPRIGHT", -PAD, -PAD)
    ov:SetHeight(76)
    Theme.Surface(ov, "bgTop", "border")
    ov.title = Theme.CreateFontString(ov, 14, "goldBright")
    ov.title:SetPoint("TOPLEFT", 14, -12)
    ov.skill = Theme.CreateFontString(ov, 12, "text")
    ov.skill:SetPoint("TOPRIGHT", -14, -14)
    ov.skill:SetJustifyH("RIGHT")
    ov.bar = Theme.CreateProgressBar(ov, 8, "gold")
    ov.bar:SetPoint("TOPLEFT", 14, -36)
    ov.bar:SetPoint("TOPRIGHT", -14, -36)
    ov.hint = Theme.CreateFontString(ov, 11, "muted")
    ov.hint:SetPoint("BOTTOMLEFT", 14, 12)
    ov.legend = Theme.CreateFontString(ov, 11, "muted")
    ov.legend:SetPoint("BOTTOMRIGHT", -14, 12)
    ov.legend:SetJustifyH("RIGHT")
    ov.legend:SetText(format(L["%sOrange|r  %sYellow|r  %sGreen|r  %sGrey|r   skill-up odds"], Theme.Hex("orange"),
        Theme.Hex("yellow"), Theme.Hex("green"), Theme.Hex("grey")))
    ov.hint:SetPoint("RIGHT", ov.legend, "LEFT", -12, 0)
    ov.hint:SetWordWrap(false)

    scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", ov, "BOTTOMLEFT", 0, -10)
    scroll:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    content.h1 = heading(content, L["What you can gather"])
    content.grid = createGrid(content)
    content.h2 = heading(content, L["Where to level"])
    scroll:SetScript("OnSizeChanged", function(_, w)
        local changed = math.abs(content:GetWidth() - w) > 1
        content:SetWidth(w)
        if changed and f:IsShown() and GV.key then GV:Refresh() end -- zone buttons wrap by width
    end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math_max(0, content:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math_min(maxScroll, math_max(0, self:GetVerticalScroll() - delta * 70)))
    end)
    return f
end

function GV:Show(key)
    self.key = key
    local prof = CW.RouteManager:GetProfession(key)
    CW.MainFrame:SetTitle(prof and prof.name or L["Gathering"])
    scroll:SetVerticalScroll(0)
    self:Refresh()
    self:ScrollToCurrent()
    C_Timer.After(0, function() if GV.key == key and f:IsShown() then GV:ScrollToCurrent() end end)
end

--- Center the current range card (last card when the guide is complete).
function GV:ScrollToCurrent()
    local n = self.cardCount or 0
    if n == 0 then return end
    local card = cards[self.currentIndex or n]
    if not card then return end
    local top = self.tops and self.tops[self.currentIndex or n] or 0
    local view = scroll:GetHeight()
    local offset = top - (view - card:GetHeight()) / 2
    local maxScroll = math_max(0, content:GetHeight() - view)
    scroll:SetVerticalScroll(math_min(maxScroll, math_max(0, offset)))
end

function GV:Refresh()
    local guide = CW.Gathering.Get(self.key)
    local prof = CW.RouteManager:GetProfession(self.key)
    if not guide or not prof then CW.MainFrame:ShowHub() return end
    local skill = prof.rank

    local idx = CW.Gathering.GetCurrent(self.key, skill)
    self.currentIndex = idx
    ov.title:SetText(guide.title)
    ov.skill:SetText(format(L["Skill %d / %d"], skill, prof.max))
    ov.bar:SetProgress(skill, prof.max)
    if idx then
        local names = {}
        for _, entry in ipairs(guide.ranges[idx].entries) do
            if skill >= entry.min then names[#names + 1] = (itemInfo(entry)) or entry.name end
        end
        ov.hint:SetText(#names > 0 and format(L["Right now: %s"], table.concat(names, ", ")) or L["Right now: nothing available yet at your skill"])
    else
        ov.hint:SetText(L["Guide complete - you have reached the top of this guide."])
    end

    self.tops, self.cardCount = {}, #guide.ranges
    local w = math_max(300, content:GetWidth())
    content.h1:ClearAllPoints()
    content.h1:SetPoint("TOPLEFT", 2, 0)
    content.grid:ClearAllPoints()
    content.grid:SetPoint("TOPLEFT", 2, -30)
    content.grid:SetPoint("TOPRIGHT", -2, -30)
    content.grid:SetHeight(1)
    content.grid:Set(allEntries(guide), skill)
    local y = 30 + content.grid:GetHeight() + 14
    content.h2:ClearAllPoints()
    content.h2:SetPoint("TOPLEFT", 2, -y)
    y = y + 30
    for i, range in ipairs(guide.ranges) do
        local c = cards[i]
        if not c then c = createCard(content); cards[i] = c end
        local state = (idx == nil or i < idx) and "done" or (i == idx and "active" or "pending")
        bindCard(c, range, state, skill, w)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", 0, -y)
        c:SetPoint("TOPRIGHT", 0, -y)
        c:Show()
        self.tops[i] = y
        y = y + c:GetHeight() + GAP
    end
    for i = #guide.ranges + 1, #cards do cards[i]:Hide() end
    content:SetHeight(math_max(1, y))
end

----------------------------------------------------------------------
-- Loot tab of the crafting professions: what to gather for the materials (same grid, no levelling cards)
----------------------------------------------------------------------
local LV = {}
CW.LootView = LV
local lf, lscroll, lcontent

function LV:Create(parent)
    lf = CreateFrame("Frame", nil, parent)
    lf:SetAllPoints(parent)
    self.frame = lf
    lscroll = CreateFrame("ScrollFrame", nil, lf)
    lscroll:SetPoint("TOPLEFT", PAD, -PAD)
    lscroll:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    lcontent = CreateFrame("Frame", nil, lscroll)
    lcontent:SetSize(1, 1)
    lscroll:SetScrollChild(lcontent)
    lscroll:SetScript("OnSizeChanged", function(_, w) lcontent:SetWidth(w) end)
    lscroll:EnableMouseWheel(true)
    lscroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math_max(0, lcontent:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math_min(maxScroll, math_max(0, self:GetVerticalScroll() - delta * 70)))
    end)
    lcontent.grids = {}
    return lf
end

function LV:Show(key)
    self.key = key
    self:Refresh()
end

function LV:Refresh()
    local y = 0
    local sources = CW.Gathering.FeedsFrom(self.key)
    for i, src in ipairs(sources) do
        local guide = CW.Gathering.Get(src)
        local prof = CW.RouteManager:GetProfession(src)
        local g = lcontent.grids[i]
        if not g then
            g = { head = heading(lcontent, ""), grid = createGrid(lcontent) }
            lcontent.grids[i] = g
        end
        g.head:SetText(guide.title)
        g.head:ClearAllPoints()
        g.head:SetPoint("TOPLEFT", 2, -y)
        g.grid:ClearAllPoints()
        g.grid:SetPoint("TOPLEFT", 2, -(y + 30))
        g.grid:SetPoint("TOPRIGHT", -2, -(y + 30))
        g.grid:Set(allEntries(guide), prof and prof.rank or 0)
        g.head:Show(); g.grid:Show()
        y = y + 30 + g.grid:GetHeight() + 16
    end
    for i = #sources + 1, #lcontent.grids do lcontent.grids[i].head:Hide(); lcontent.grids[i].grid:Hide() end
    lcontent:SetHeight(math_max(1, y))
end
