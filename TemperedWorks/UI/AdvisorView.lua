local ADDON_NAME, CW = ...
local L = CW.L

-- Advisor window (/tw advice, minimap menu), seven tabs, each its own view: Home (UI/HomeView.lua: your character, where to go,
-- crates in your bags, suggestions), Leveling (UI/LevelingView.lua), Professions (UI/ProfsView.lua), Equipment (UI/EquipmentView.lua), Journal (UI/JournalView.lua: dungeons and raids), Class guide (UI/ClassGuideView.lua) and Crates (UI/CratesView.lua). The on-screen widget is optional; this window is not.
local Theme = CW.Theme
local V = {}
CW.AdvisorView = V

local CreateFrame = CreateFrame
local PAD = 14
local f
V.mode = "now"

local function views() return { now = CW.HomeView, level = CW.LevelingView, profs = CW.ProfsView, gear = CW.EquipmentView, journal = CW.JournalView, class = CW.ClassGuideView, crates = CW.CratesView } end

function V:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f
    f.tabBar = Theme.CreateTabBar(f, { { id = "now", label = L["Home"] }, { id = "level", label = L["Leveling"] }, { id = "profs", label = L["Professions"] }, { id = "gear", label = L["Equipment"] }, { id = "journal", label = L["Journal"] }, { id = "class", label = L["Class guide"] }, { id = "crates", label = L["Crates"] } },
        function(id) V.mode = id; V:Refresh() end, { minW = 96 })
    local top = -(f.tabBar.height + 4)
    f.summary = Theme.CreateFontString(f, 13, "sand")
    f.summary:SetPoint("TOPLEFT", PAD, top - 10)
    f.action = Theme.CreatePrimaryButton(f, 130, 22, "")
    f.action:SetPoint("TOPRIGHT", -PAD, top - 6)
    f.action:Hide()
    CW.HomeView:Create(f, PAD, top - 4, function(tab, subTab)
        V.mode = tab
        if subTab then CW.LevelingView.mode = subTab end
        V:Refresh()
    end)
    CW.CratesView:Create(f, PAD, top) -- right under the tab bar: its sub-tabs belong to it
    CW.LevelingView:Create(f, PAD, top)
    CW.ProfsView:Create(f, PAD, top - 4)
    CW.EquipmentView:Create(f, PAD, top - 4)
    CW.JournalView:Create(f, PAD, top - 4)
    CW.ClassGuideView:Create(f, PAD, top - 4)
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

function V:Refresh()
    if not f then return end
    f.tabBar:SetActive(V.mode)
    local A = CW.Modules.Get("Advisor")
    local on = (A and A.enabled) or V.mode == "gear" or V.mode == "journal" or V.mode == "class" -- these tabs have their own modules (Gear, Journal, ClassGuide)
    for id, v in pairs(views()) do v.frame:SetShown(on and id == V.mode) end
    f.summary:SetText(on and "" or Theme.Hex("muted") .. L["The Advisor module is turned off."])
    f.action.text:SetText(L["Turn on"])
    f.action:SetScript("OnClick", function() CW.Modules.SetEnabled("Advisor", true); V:Show() end)
    f.action:SetShown(not on)
    if on then views()[V.mode]:Refresh(A) end
end
