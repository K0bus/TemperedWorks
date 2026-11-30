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
-- Cards
----------------------------------------------------------------------
local function createEntry(card)
    local r = CreateFrame("Frame", nil, card)
    r:SetHeight(ENTRY_H)
    r.icon = Theme.CreateIconFrame(r, 38)
    r.icon:SetPoint("LEFT", 0, 0)
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 10, -3)
    -- Skill-up odds dot (right edge)
    r.dot = CreateFrame("Frame", nil, r)
    r.dot:SetSize(18, 18)
    r.dot:SetPoint("RIGHT", 0, 0)
    r.dot.tex = r.dot:CreateTexture(nil, "ARTWORK")
    r.dot.tex:SetAllPoints()
    r.dot.tex:SetTexture(Theme.WHITE)
    r.dot.mask = r.dot:CreateMaskTexture()
    r.dot.mask:SetAllPoints()
    r.dot.mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    r.dot.tex:AddMaskTexture(r.dot.mask)
    r.dot:EnableMouse(true)
    r.dot:SetScript("OnEnter", function(self)
        if not self.label then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(self.label)
        GameTooltip:Show()
    end)
    r.dot:SetScript("OnLeave", function() GameTooltip:Hide() end)

    r.tag = Theme.CreateFontString(r, 10, "muted")
    r.tag:SetPoint("TOPRIGHT", -28, -5)
    r.tag:SetJustifyH("RIGHT")
    r.name:SetPoint("RIGHT", r.tag, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.zones = Theme.CreateFontString(r, 11, "muted")
    r.zones:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 10, 2)
    r.zones:SetPoint("RIGHT", -32, 0)
    r.zones:SetWordWrap(false)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        local e = self.entry
        if not e then return end
        if e.item then
            CW.Tooltip.Item(self, e.item)
        else
            CW.Tooltip.Text(self, e.name, { format(L["Required skill: %d"], e.min), zoneNames(e.zones) })
        end
    end)
    r:SetScript("OnLeave", CW.Tooltip.Hide)
    return r
end

local function createCard(parent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.accent = c:CreateTexture(nil, "ARTWORK")
    c.accent:SetTexture(Theme.WHITE)
    c.accent:SetWidth(3)
    c.accent:SetPoint("TOPLEFT", 1, -1)
    c.accent:SetPoint("BOTTOMLEFT", 1, 1)
    c.range = Theme.CreateFontString(c, 16, "goldBright")
    c.range:SetPoint("TOPLEFT", 16, -12)
    c.status = Theme.CreateFontString(c, 11, "muted")
    c.status:SetPoint("TOPRIGHT", -14, -15)
    c.status:SetJustifyH("RIGHT")
    c.divider = Theme.CreateDivider(c, "border")
    c.divider:SetPoint("TOPLEFT", 14, -(HEAD_H - 2))
    c.divider:SetPoint("TOPRIGHT", -14, -(HEAD_H - 2))
    c.entries = {}
    return c
end

local function bindCard(c, i, range, state, skill)
    c.state = state
    local active = state == "active"
    Theme.SetFill(c, active and "goldDim" or "bgRow")
    Theme.SetBorderColor(c, active and "gold" or "border")
    c.accent:SetShown(state ~= "pending")
    c.accent:SetVertexColor(Theme.Color(active and "gold" or "done"))
    c:SetAlpha(state == "done" and 0.6 or 1)
    c.range:SetText(format("%d - %d", range.from, range.to))
    c.range:SetTextColor(Theme.Color(state == "done" and "muted" or "goldBright"))
    if active then
        c.status:SetText(L["You are here"])
        c.status:SetTextColor(Theme.Color("goldBright"))
    elseif state == "done" then
        c.status:SetText(L["Done"])
        c.status:SetTextColor(Theme.Color("done"))
    else
        c.status:SetText(L["Upcoming"])
        c.status:SetTextColor(Theme.Color("muted"))
    end

    for j, entry in ipairs(range.entries) do
        local r = c.entries[j]
        if not r then r = createEntry(c); c.entries[j] = r end
        r:ClearAllPoints()
        local y = -(HEAD_H + 6 + (j - 1) * (ENTRY_H + ENTRY_GAP))
        r:SetPoint("TOPLEFT", 16, y)
        r:SetPoint("TOPRIGHT", -14, y)
        r.entry = entry
        local name, icon = itemInfo(entry)
        local locked = skill < entry.min
        r.icon.tex:SetTexture(icon or 134400)
        r.icon.tex:SetDesaturated(locked)
        r.name:SetText(name or entry.name)
        r.name:SetTextColor(Theme.Color((locked or state == "done") and "muted" or "text"))
        r.tag:SetText(locked and format(L["unlocks at skill %d"], entry.min) or format(L["skill %d+"], entry.min))
        r.tag:SetTextColor(Theme.Color(locked and "remaining" or "muted"))
        r.zones:SetText(zoneNames(entry.zones))
        local diff = CW.Gathering.GetDifficulty(skill, entry)
        if diff then
            r.dot.tex:SetVertexColor(Theme.Color(diff))
            r.dot.label = DIFF_LABEL[diff]
        else
            r.dot.tex:SetVertexColor(Theme.Color("border"))
            r.dot.label = L["Not gatherable yet at your skill"]
        end
        r:Show()
    end
    for j = #range.entries + 1, #c.entries do c.entries[j]:Hide() end
    c:SetHeight(HEAD_H + 10 + #range.entries * (ENTRY_H + ENTRY_GAP))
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
    scroll:SetScript("OnSizeChanged", function(_, w) content:SetWidth(w) end)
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
    local y = 0
    for i, range in ipairs(guide.ranges) do
        local c = cards[i]
        if not c then c = createCard(content); cards[i] = c end
        local state = (idx == nil or i < idx) and "done" or (i == idx and "active" or "pending")
        bindCard(c, i, range, state, skill)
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
