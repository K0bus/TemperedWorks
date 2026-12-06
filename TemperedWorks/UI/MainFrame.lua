local ADDON_NAME, CW = ...
local L = CW.L

-- Window shell: header (title / back / close), two views (Hub, Route editor), docking, persistence.
local Theme = CW.Theme
local MainFrame = {}
CW.MainFrame = MainFrame

local CreateFrame, UIParent, tinsert = CreateFrame, UIParent, tinsert

local FRAME_W, FRAME_H = 900, 620
local HEADER_H = 52
local SIDE_W, SIDE_H, SIDE_GAP, SIDE_TUCK = 84, 70, 10, 8

-- One real window per section: "main" (hub / professions / admin), "advisor" (with the gear views in its Equipment tab), "settings".
local frame -- the main (professions) window; Takeover and the side tabs hang on it
local windows, views = {}, {}
local VIEW_WIN = { hub = "main", profession = "main", admin = "main", advisor = "advisor", trainer = "trainer", settings = "settings" }
local WIN_VIEWS = { main = { "hub", "profession", "admin" }, advisor = { "advisor" }, trainer = { "trainer" }, settings = { "settings" } }
local curWin -- window whose view is being shown / refreshed: SetTitle writes there
MainFrame.currentView, MainFrame.currentKey = "hub", nil -- state of the main window

----------------------------------------------------------------------
-- Navigation
----------------------------------------------------------------------
local function showView(name, key, tab)
    local w = windows[VIEW_WIN[name]]
    w.view, w.key = name, key
    if w == windows.main then MainFrame.currentView, MainFrame.currentKey = name, key end
    for _, n in ipairs(WIN_VIEWS[VIEW_WIN[name]]) do views[n].frame:SetShown(n == name) end
    w.frame.back:SetShown(w == windows.main and name ~= "hub")
    if w == windows.main then
        if CW.RecipePicker then CW.RecipePicker:Close() end
        if name ~= "profession" and CW.OwnerPanel then CW.OwnerPanel:SetViewing(false) end
    end
    curWin = w
    views[name]:Show(key, tab)
    curWin = nil
    MainFrame:RefreshSideTabs()
end

function MainFrame:ShowHub() self:Create(); showView("hub") end
--- Open a profession (tab optional: "recipes" | "route" | "shopping" | "guide" | "spells").
function MainFrame:OpenProfession(key, tab) self:Create(); showView("profession", key, tab); if not frame:IsShown() then frame:Show() end end

function MainFrame:OpenSettings() self:Create(); showView("settings"); windows.settings.frame:Show() end
function MainFrame:OpenAdmin() self:Create(); showView("admin"); frame:Show() end
--- The leveling guide is the Quests sub-tab of the Advisor's Leveling tab (module Guide: the zones and Questie's quests).
function MainFrame:OpenGuide()
    self:Create()
    if not CW.Modules.IsEnabled("Guide") then return end
    CW.AdvisorView.mode, CW.LevelingView.mode = "level", "quests"
    showView("advisor")
    windows.advisor.frame:Show()
end
--- The gear views live in the Advisor window's Equipment tab: open it on the gear view that was last asked for (CW.GearView.mode).
function MainFrame:OpenGear()
    self:Create()
    if not CW.Modules.IsEnabled("Gear") then return end
    CW.AdvisorView.mode = "gear"
    CW.EquipmentView:Goto(CW.GearView.mode)
    showView("advisor")
    windows.advisor.frame:Show()
end

--- The dungeon and raid journal is the Advisor's Journal tab (module Journal).
function MainFrame:OpenJournal()
    self:Create()
    CW.AdvisorView.mode = "journal"
    showView("advisor")
    windows.advisor.frame:Show()
end
--- Hide the Advisor window; true when it was shown.
function MainFrame:HideAdvisor()
    local w = windows.advisor
    if w and w.frame:IsShown() then w.frame:Hide(); return true end
end

--- The Advisor window opens even when the module is off: it then offers to turn it on.
function MainFrame:OpenAdvisor()
    self:Create()
    showView("advisor")
    windows.advisor.frame:Show()
end

--- The class trainer window (module Class trainer); `class` is a class token such as "MAGE", default your own.
function MainFrame:OpenTrainer(class)
    self:Create()
    if not CW.Modules.IsEnabled("ClassTrainer") then return end
    showView("trainer", class)
    windows.trainer.frame:Show()
end

function MainFrame:SetTitle(text)
    local f = (curWin or windows.main or {}).frame
    if not f then return end
    f.title:SetText(CW.Upper(text or ""))
    f.subtitle:SetShown(text ~= "TemperedWorks")
end

----------------------------------------------------------------------
-- Profession side tabs: one per known profession, docked on the window's left flank (profession view only)
----------------------------------------------------------------------
-- Inactive tabs live in their own frame one strata below the window, so the window covers their right end (they
-- look tucked behind it). The active tab is a second button parented to the window, above its border.
local backTabs, frontTabs = {}, {}

local function placeTab(t, parentFrame, i, tuck)
    t:ClearAllPoints()
    t:SetPoint("TOPRIGHT", frame, "TOPLEFT", tuck, -70 - (i - 1) * (SIDE_H + SIDE_GAP))
    t:SetScript("OnClick", function(self) if self.key and self.key ~= MainFrame.currentKey then MainFrame:OpenProfession(self.key) end end)
end

function MainFrame:RefreshSideTabs()
    if not frame or not frame.sideBack then return end
    local key = MainFrame.currentView == "profession" and MainFrame.currentKey or nil
    local profs = key and not CW.ProfessionView.ViewingOther(key) and CW.RouteManager:GetProfessions() or {}
    local visible = #profs > 0 and frame:IsShown()
    frame.sideBack:SetShown(visible)
    frame.sideFront:SetShown(#profs > 0)
    for i, p in ipairs(profs) do
        local b, f = backTabs[i], frontTabs[i]
        if not b then
            b = Theme.CreateSideTab(frame.sideBack, SIDE_W, SIDE_H)
            placeTab(b, frame.sideBack, i, SIDE_TUCK)
            backTabs[i] = b
            f = Theme.CreateSideTab(frame.sideFront, SIDE_W + 2, SIDE_H)
            placeTab(f, frame.sideFront, i, SIDE_TUCK + 1)
            f:SetActive(true)
            frontTabs[i] = f
        end
        for _, t in ipairs({ b, f }) do
            t.key = p.key; t:SetProfession(p.key, p.name)
            if not t.opener then -- same one-click cast as the hub cards
                t.opener = CW.Takeover.AttachOpener(t, function() if t.key ~= MainFrame.currentKey then MainFrame:OpenProfession(t.key) end end)
            end
            t.opener:SetOpen(p.openSpell or p.name)
        end
        local active = p.key == key
        b:SetShown(not active); f:SetShown(active)
        if not active then b:SetActive(false) end
    end
    for i = #profs + 1, #backTabs do backTabs[i]:Hide(); frontTabs[i]:Hide() end
end

function MainFrame:Refresh()
    if not frame then return end
    for _, w in pairs(windows) do
        if w.frame:IsShown() and w.view then
            curWin = w
            views[w.view]:Refresh(w.key)
            curWin = nil
        end
    end
    if not frame:IsShown() then return end
    MainFrame:RefreshSideTabs()
    if CW.RecipePicker then CW.RecipePicker:Refresh() end
end

----------------------------------------------------------------------
-- Position
----------------------------------------------------------------------
local function posStore(id)
    if not CW.db then return nil end
    if id == "main" then return CW.db, "position", "winSize" end
    CW.db.windows = CW.db.windows or {}
    CW.db.windows[id] = CW.db.windows[id] or {}
    return CW.db.windows[id], "position", "winSize"
end

local function savePosition(w)
    local t, pk, sk = posStore(w.id)
    if not t then return end
    local point, _, relPoint, x, y = w.frame:GetPoint()
    t[pk] = { point = point, relPoint = relPoint, x = x, y = y }
    t[sk] = { w = w.frame:GetWidth(), h = w.frame:GetHeight() }
end

local function restorePosition(w)
    local t, pk, sk = posStore(w.id)
    local p = t and t[pk]
    if t and t[sk] then w.frame:SetSize(t[sk].w, t[sk].h) end
    w.frame:ClearAllPoints()
    if p then
        w.frame:SetPoint(p.point, UIParent, p.relPoint, p.x, p.y)
    else
        w.frame:SetPoint("CENTER", UIParent, "CENTER", w.id == "main" and 0 or 30, w.id == "main" and 0 or -30)
    end
end

----------------------------------------------------------------------
-- Construction
----------------------------------------------------------------------
--- A focused edit box swallows the keyboard (movement, bindings, chat keys) until Enter / Escape: the profession window used to
--- leave one focused (the recipe search, a skill box, the Blizzard window's own search) so nothing but typing worked. These give the
--- keys back when the player clicks elsewhere, and when the window opens or closes.
local function isInside(frame, root)
    while frame do
        if frame == root then return true end
        frame = frame.GetParent and frame:GetParent() or nil
    end
    return false
end

local function keyboardFocus()
    local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
    return focus and focus.ClearFocus and focus or nil
end

local function installKeyRelease(f, id)
    -- `/tw keys` showed TemperedWorksFrame capturing the keyboard AND keeping every key (the window is implicitly protected, so the game
    -- ignores SetPropagateKeyboardInput on it): movement and bindings did nothing while it was open. So the window captures no
    -- keyboard at all. Escape is left to the game: with a profession open, Blizzard's own (invisible) profession window is the panel
    -- Escape closes, and Takeover closes ours with it; for our other windows, the game menu opening while one is shown means Escape
    -- was meant for it (an override binding on Escape was tried: it took, but its click did nothing).
    f:EnableKeyboard(false)
    f:SetScript("OnKeyDown", nil)
    if GameMenuFrame and GameMenuFrame.HookScript then
        GameMenuFrame:HookScript("OnShow", function()
            if not f:IsShown() then return end
            f:Hide()
            C_Timer.After(0, function()
                if GameMenuFrame:IsShown() and not (InCombatLockdown and InCombatLockdown()) then GameMenuFrame:Hide() end
            end)
        end)
    end
    -- opening: an edit box of ours, or of the hidden Blizzard profession window, must not start with the keyboard
    f:HookScript("OnShow", function()
        C_Timer.After(0, function()
            local focus = keyboardFocus()
            if focus and (isInside(focus, f) or (_G.ProfessionsFrame and isInside(focus, _G.ProfessionsFrame))) then focus:ClearFocus() end
        end)
    end)
    f:HookScript("OnHide", function()
        local focus = keyboardFocus()
        if focus and isInside(focus, f) then focus:ClearFocus() end
    end)
    -- a click that is not on the focused box (a row, a button, the background) ends the typing
    local ev = CreateFrame("Frame")
    if pcall(ev.RegisterEvent, ev, "GLOBAL_MOUSE_DOWN") then
        ev:SetScript("OnEvent", function()
            if not f:IsShown() then return end
            local focus = keyboardFocus()
            if not (focus and isInside(focus, f)) then return end
            local under = GetMouseFoci and GetMouseFoci() or { GetMouseFocus and GetMouseFocus() or nil }
            for _, o in ipairs(under) do if o == focus then return end end
            focus:ClearFocus()
        end)
    end
end

local function makeWindow(id, globalName)
    local f = CreateFrame("Frame", globalName, UIParent, "BackdropTemplate")
    local w = { id = id, frame = f }
    f:SetSize(FRAME_W, FRAME_H)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    f:SetResizeBounds(760, 480, 1400, 960)
    f:EnableMouse(true)
    local art = Theme.ApplyWindow(f)
    if not art then
        Theme.ApplyBackdrop(f, "bg", "border")
        Theme.AddGradient(f, "bgTop", "bg")
    end
    local inset = art and 6 or 1
    Theme.CloseOnEscape(f)
    installKeyRelease(f, id)
    f:Hide()

    local header = CreateFrame("Frame", nil, f)
    header:SetPoint("TOPLEFT", inset, -inset)
    header:SetPoint("TOPRIGHT", -inset, -inset)
    header:SetHeight(HEADER_H)
    f.header = header
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() f:StartMoving() end)
    header:SetScript("OnDragStop", function() f:StopMovingOrSizing(); savePosition(w) end)

    local left = art and 22 or 8
    local logo
    if art then
        logo = header:CreateTexture(nil, "ARTWORK")
        logo:SetTexture(Theme.Art.logoSmall)
        Theme.Tint(logo, "logoSmall")
        logo:SetSize(40, 40)
        logo:SetPoint("LEFT", left, 0)
        f.logo = logo
    end

    f.back = Theme.CreateButton(header, 26, 22, "")
    f.back:SetPoint("LEFT", logo or header, logo and "RIGHT" or "LEFT", logo and 8 or left, 0)
    f.back:SetScript("OnClick", function() MainFrame:ShowHub() end)
    if art then
        local bi = Theme.CreateIcon(f.back, "back", 14, "text")
        bi:SetPoint("CENTER")
    else
        f.back.text:SetText("<")
    end
    f.back:Hide()

    f.title = Theme.CreateTitle(header, 22, "sand")
    f.title:SetPoint("CENTER", header, "CENTER", 0, 5)
    f.title:SetJustifyH("CENTER")
    f.title:SetText("TEMPEREDWORKS")
    f.subtitle = Theme.CreateFontString(header, 9, "gold")
    f.subtitle:SetPoint("TOP", f.title, "BOTTOM", 0, -2)
    f.subtitle:SetJustifyH("CENTER")
    f.subtitle:SetText("TEMPEREDWORKS")
    f.subtitle:Hide()

    local close = Theme.CreateButton(header, 22, 22, art and "" or "x")
    close:SetPoint("RIGHT", art and -22 or -8, 0)
    if art then
        local ci = Theme.CreateIcon(close, "cross", 12, "text")
        ci:SetPoint("CENTER")
    end
    close:SetScript("OnClick", function() f:Hide() end)
    if id == "advisor" then -- the module's settings sit next to the close button
        local set = Theme.CreateButton(header, 110, 22, L["Settings"])
        set:SetPoint("RIGHT", close, "LEFT", -8, 0)
        set:SetScript("OnClick", function() MainFrame:OpenSettings(); CW.Settings:OpenPage("mod:Advisor") end)
    end
    if id == "settings" then -- the changelog sits next to the close button
        local news = Theme.CreateButton(header, 110, 22, L["What's new"])
        news:SetPoint("RIGHT", close, "LEFT", -8, 0)
        news:SetScript("OnClick", function() CW.Changelog.Show() end)
    end

    if art then
        local dfr = CreateFrame("Frame", nil, f) -- above the content so the seam stays visible
        dfr:SetFrameLevel(f:GetFrameLevel() + 25)
        dfr:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 16, 8)
        dfr:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -16, 8)
        dfr:SetHeight(16)
        local div = Theme.CreateOrnament(dfr)
        div:SetAllPoints()
    else
        local div = Theme.CreateDivider(f, "border")
        div:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
        div:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
    end

    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -12)
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -inset, inset)
    f.content = content
    w.content = content

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMRIGHT", art and -9 or -2, art and 9 or 2)
    grip:SetFrameLevel(f:GetFrameLevel() + 20)
    local gt = grip:CreateTexture(nil, "OVERLAY")
    gt:SetAllPoints()
    gt:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    gt:SetVertexColor(Theme.Color("muted"))
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() f:StopMovingOrSizing(); savePosition(w) end)

    windows[id] = w
    return w
end

function MainFrame:Create()
    if frame then return frame end

    local main = makeWindow("main", "TemperedWorksFrame")
    frame = main.frame
    local advisorWin = makeWindow("advisor", "TemperedWorksAdvisorFrame")
    local trainerWin = makeWindow("trainer", "TemperedWorksTrainerFrame")
    local setWin = makeWindow("settings", "TemperedWorksSettingsFrame")

    -- profession tabs on the left flank: behind the window (inactive, one strata lower) / in front of it (active)
    frame.sideBack = CreateFrame("Frame", nil, UIParent)
    frame.sideBack:SetFrameStrata("HIGH") -- the window is DIALOG: it covers the tabs' right ends
    frame.sideBack:SetSize(1, 1)
    frame.sideBack:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.sideBack:Hide()
    frame.sideFront = CreateFrame("Frame", nil, frame)
    frame.sideFront:SetSize(1, 1)
    frame.sideFront:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.sideFront:SetFrameLevel(frame:GetFrameLevel() + 35) -- above the border overlay (+30)
    frame.sideFront:Hide()
    frame:HookScript("OnShow", function() MainFrame:RefreshSideTabs() end)
    frame:HookScript("OnHide", function() frame.sideBack:Hide() end)
    frame:SetClampRectInsets(SIDE_W - SIDE_TUCK, 0, 0, 0)

    CW.HubView:Create(main.content)
    CW.ProfessionView:Create(main.content)
    CW.AdminView:Create(main.content)
    CW.Settings:Create(setWin.content)
    CW.AdvisorView:Create(advisorWin.content)
    CW.TrainerView:Create(trainerWin.content)
    views.hub, views.profession, views.settings, views.admin = CW.HubView, CW.ProfessionView, CW.Settings, CW.AdminView
    views.advisor = CW.AdvisorView
    views.trainer = CW.TrainerView
    CW.RecipePicker:Create(frame, main.content)

    for _, w in pairs(windows) do restorePosition(w) end
    showView("hub")
    showView("settings")
    showView("advisor")
    showView("trainer")
    return frame
end

function MainFrame:Toggle()
    self:Create()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        self:Refresh()
    end
end

function MainFrame:GetFrame() return frame end
function MainFrame:GetWindow(id) return windows[id] and windows[id].frame end
