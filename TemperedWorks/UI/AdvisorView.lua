local ADDON_NAME, CW = ...
local L = CW.L

-- Advisor window (/tw advice, minimap menu): everything the Advisor knows, in four tabs: all the suggestions, the recipes you can
-- craft now, what a vendor would buy, and where to level (zones and dungeons). The on-screen widget is optional; this window is not.
local Theme = CW.Theme
local V = {}
CW.AdvisorView = V

local CreateFrame, ipairs, format, max, min = CreateFrame, ipairs, string.format, math.max, math.min
local PAD, ROW_H, HEAD_H, GAP = 14, 50, 28, 4
local f, scroll, content
local rows = {}
V.mode = "now"

local function money(c) return CW.Loot and CW.Loot.Money and CW.Loot.Money(c) or tostring(math.floor(c or 0)) end

local function newRow()
    local r = CreateFrame("Frame", nil, content, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.title = Theme.CreateFontString(r, 13, "text")
    r.title:SetPoint("TOPLEFT", 12, -8)
    r.title:SetPoint("RIGHT", r, "RIGHT", -190, 0)
    r.title:SetWordWrap(false)
    r.text = Theme.CreateFontString(r, 11, "muted")
    r.text:SetPoint("BOTTOMLEFT", 12, 8)
    r.text:SetPoint("RIGHT", r, "RIGHT", -190, 0)
    r.text:SetWordWrap(false)
    r.right = Theme.CreateFontString(r, 12, "goldBright")
    r.right:SetPoint("RIGHT", r, "RIGHT", -100, 0)
    r.right:SetJustifyH("RIGHT")
    r.btn = Theme.CreateButton(r, 80, 24, "")
    r.btn:SetPoint("RIGHT", -10, 0)
    r.btn:SetScript("OnClick", function()
        local A = CW.Modules.Get("Advisor")
        if A and r.act then A:Act(r.act) end
    end)
    return r
end

----------------------------------------------------------------------
-- What each tab lists
----------------------------------------------------------------------
local function note(text) return { { header = true, title = Theme.Hex("muted") .. text } } end

local TABS = {}

function TABS.now(A)
    local out = {}
    for _, s in ipairs(A.list or {}) do out[#out + 1] = { title = s.title, text = s.text, label = s.label, act = s.act } end
    if #out == 0 then return note(L["Nothing to suggest right now."]) end
    return out
end

function TABS.crafts(A)
    if not (A.db.craft or A.db.profit) then return note(L["Turn on \"What to craft now\" or \"Profitable crafts\" in the settings."]) end
    local c = {}
    for _, e in ipairs(A.cands or {}) do c[#c + 1] = e end
    if #c == 0 then return note(L["No recipe you know can be made from your bags and still gives skill-ups."]) end
    table.sort(c, function(a, b)
        if a.p ~= b.p then return a.p > b.p end
        return (a.profit or -1e12) > (b.profit or -1e12)
    end)
    local out = {}
    for _, e in ipairs(c) do
        out[#out + 1] = { title = e.name, text = format(L["%s: %d%% chance of a skill-up, %d possible."], e.prof, math.floor(e.p * 100 + 0.5), e.n),
            right = e.profit and format("%s (%d%%)", money(e.profit), math.floor(e.roi or 0)) or "", label = L["Craft"],
            act = { "craft", e.id, min(e.n, 20), e.key, e.prof } }
    end
    return out
end

function TABS.sell(A)
    if not A.db.sell then return note(L["Turn on \"What to sell\" in the settings."]) end
    local g = CW.Modules.Get("Gear")
    if not (g and g.enabled) then return note(L["The Gear module is needed to tell upgrades from the rest."]) end
    if not A.merchant then return note(L["Open a vendor to see what it would buy."]) end
    local out = {}
    for _, it in ipairs(A.sellList or {}) do out[#out + 1] = { title = it.link, text = format(L["Quality %d"], it.quality), right = money(it.vendor) } end
    if #out == 0 then return note(L["Nothing to sell: no piece of gear that is not an upgrade."]) end
    return out
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
function V:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f
    f.tabBar = Theme.CreateTabBar(f, { { id = "now", label = L["Suggestions"] }, { id = "crafts", label = L["Crafts"] },
        { id = "sell", label = L["Selling"] }, { id = "level", label = L["Leveling"] }, { id = "crates", label = L["Crates"] } },
        function(id) V.mode = id; scroll:SetVerticalScroll(0); V:Refresh() end)
    local TOP = f.tabBar.height + PAD
    f.summary = Theme.CreateFontString(f, 13, "sand")
    f.summary:SetPoint("TOPLEFT", PAD, -TOP)
    f.action = Theme.CreatePrimaryButton(f, 130, 22, "")
    f.action:SetPoint("TOPRIGHT", -PAD, -TOP + 4)
    f.action:Hide()

    scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", PAD, -(TOP + 34))
    scroll:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    Theme.SmoothScroll(scroll, content, ROW_H)
    scroll:SetScript("OnSizeChanged", function(_, w) content:SetWidth(w) end)
    CW.CratesView:Create(f, PAD, -(f.tabBar.height + 4)) -- right under the tab bar: its sub-tabs belong to it
    CW.LevelingView:Create(f, PAD, -(f.tabBar.height + 4))
    f.tabBar:SetActive(V.mode)
    return f
end

function V:Show()
    CW.MainFrame:SetTitle(L["Advisor"])
    f.tabBar:SetActive(V.mode)
    local A = CW.Modules.Get("Advisor")
    if A and A.enabled then A:Refresh() end -- opening the window re-reads the game
    self:Refresh()
end

local function layout(items)
    local y = 0
    for i, it in ipairs(items) do
        local r = rows[i] or newRow()
        rows[i] = r
        local h = it.header and HEAD_H or ROW_H
        r:SetHeight(h)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        r.title:SetText(it.title or "")
        r.text:SetText(it.text or "")
        r.right:SetText(it.right or "")
        r.act = it.act
        r.btn:SetShown(it.act ~= nil)
        if it.label then r.btn.text:SetText(it.label) end
        r:Show()
        y = y + h + GAP
    end
    for i = #items + 1, #rows do rows[i]:Hide() end
    content:SetHeight(max(1, y))
end

function V:Refresh()
    if not f then return end
    f.tabBar:SetActive(V.mode)
    local A = CW.Modules.Get("Advisor")
    if not (A and A.enabled) then
        f.summary:SetText(Theme.Hex("muted") .. L["The Advisor module is turned off."])
        f.action.text:SetText(L["Turn on"])
        f.action:SetScript("OnClick", function() CW.Modules.SetEnabled("Advisor", true); V:Show() end)
        f.action:Show()
        CW.CratesView.frame:Hide()
        CW.LevelingView.frame:Hide()
        scroll:Show()
        layout({})
        return
    end
    f.action:Hide()
    local crates, level = V.mode == "crates", V.mode == "level" -- their own sub-tabs and scrolling (UI/CratesView.lua, UI/LevelingView.lua)
    scroll:SetShown(not (crates or level))
    CW.CratesView.frame:SetShown(crates)
    CW.LevelingView.frame:SetShown(level)
    if crates or level then
        f.summary:SetText("")
        local sub = crates and CW.CratesView or CW.LevelingView
        sub:Refresh(A)
        return
    end
    local n = #(A.list or {})
    f.summary:SetText(format(L["%s%d|r suggestion(s) right now"], Theme.Hex("goldBright"), n))
    local items = TABS[V.mode](A)
    if V.mode == "sell" and #(A.sellList or {}) > 0 then
        f.summary:SetText(format(L["%s%d|r pieces to sell for %s"], Theme.Hex("goldBright"), #A.sellList, money(A.sellTotal or 0)))
        f.action.text:SetText(L["Sell all"])
        f.action:SetScript("OnClick", function() A:Act({ "sell" }) end)
        f.action:Show()
    end
    layout(items)
end
