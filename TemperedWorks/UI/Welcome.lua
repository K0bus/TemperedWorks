local ADDON_NAME, CW = ...
local L = CW.L

-- First-run assistant (also /tw welcome): language and theme, overlapping addons, a preset, a short tour, the commands to remember.
-- Nothing is changed until "Finish"; then the preset and the theme are applied together and the interface reloads once.
local Theme = CW.Theme
local W = {}
CW.Welcome = W

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local FRAME_W, FRAME_H, PAD = 580, 430, 26

-- addon -> what of TemperedWorks it overlaps with (shown in step 2)
local CONFLICTS = {
    { "NaowhForever_Professions", L["the profession window"] },
    { "ElvUI", L["the interface skin, chat, bags and information bar"] },
    { "Bagnon", L["bags"] }, { "AdiBags", L["bags"] }, { "Baganator", L["bags"] }, { "ArkInventory", L["bags"] }, { "BetterBags", L["bags"] },
    { "Details", L["damage meters"] }, { "Skada", L["damage meters"] }, { "Recount", L["damage meters"] },
    { "Leatrix_Plus", L["the comfort options"] }, { "SexyMap", L["the minimap skin"] }, { "Prat-3.0", L["chat"] },
    { "TitanPanel", L["the information bar"] }, { "ChocolateBar", L["the information bar"] }, { "Bazooka", L["the information bar"] },
}

local function loaded(name)
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    local ok, v = pcall(fn, name)
    return ok and v and true or false
end

local f, step, body
W.choice = {}

local steps = {}

local function text(parent, size, colorKey)
    local fs = Theme.CreateFontString(parent, size or 12, colorKey or "text")
    fs:SetWordWrap(true)
    fs:SetJustifyV("TOP")
    return fs
end

local function paint(btn, on) -- a chosen option is drawn in gold
    btn.text:SetTextColor(Theme.Color(on and "goldBright" or "text"))
    Theme.SetBorderColor(btn, on and "gold" or "border")
end

steps[1] = { title = L["Welcome"], build = function(p)
    local t = text(p, 13)
    t:SetPoint("TOPLEFT", 0, 0)
    t:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    t:SetText(L["TemperedWorks plans your professions and replaces the pieces of the interface you choose. This takes a minute and changes nothing until the last step."])
    local lang = text(p, 12, "muted")
    lang:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -16)
    lang:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    lang:SetText(format(L["The addon follows the game's language (%s)."], CW.locale or "enUS"))
    local lbl = text(p, 13, "sand")
    lbl:SetPoint("TOPLEFT", lang, "BOTTOMLEFT", 0, -22)
    lbl:SetText(L["Theme"])
    p.themeBtns = {}
    local prev
    for _, th in ipairs(Theme.THEMES) do
        local b = Theme.CreateButton(p, 200, 28, th.title)
        if prev then b:SetPoint("LEFT", prev, "RIGHT", 10, 0) else b:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -8) end
        b:SetScript("OnClick", function() W.choice.theme = th.id; W.UpdateStep() end)
        b.themeId = th.id
        p.themeBtns[#p.themeBtns + 1] = b
        prev = b
    end
    local note = text(p, 11, "muted")
    note:SetPoint("TOPLEFT", p.themeBtns[1], "BOTTOMLEFT", 0, -10)
    note:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    note:SetText(L["The theme applies after the interface reloads at the end."])
end, show = function(p)
    for _, b in ipairs(p.themeBtns) do paint(b, b.themeId == (W.choice.theme or CW.db.theme)) end
end }

steps[2] = { title = L["Other addons"], build = function(p)
    p.t = text(p, 12)
    p.t:SetPoint("TOPLEFT", 0, 0)
    p.t:SetPoint("RIGHT", p, "RIGHT", 0, 0)
end, show = function(p)
    local lines = {}
    for _, c in ipairs(CONFLICTS) do
        if loaded(c[1]) then lines[#lines + 1] = format(L["%s is loaded: it also covers %s."], c[1], c[2]) end
    end
    if #lines == 0 then
        p.t:SetText(L["No overlapping addon detected."])
    else
        p.t:SetText(table.concat(lines, "\n\n") .. "\n\n" .. L["Running both works, but one of the two should be turned off for each of these. TemperedWorks modules can be switched off in Settings > Modules; /tw replace off gives the game's profession window back."])
    end
end }

steps[3] = { title = L["Start from a preset"], build = function(p)
    local t = text(p, 12)
    t:SetPoint("TOPLEFT", 0, 0)
    t:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    t:SetText(L["A preset decides which modules are on. You can change everything later in Settings, and save your own presets."])
    p.btns = {}
    local prev
    local list = { { id = nil, title = L["Keep my current settings"], desc = L["Nothing changes."] } }
    for _, def in ipairs(CW.Presets.shipped) do list[#list + 1] = { id = def.id, title = def.title, desc = def.desc, def = def } end
    for i, e in ipairs(list) do
        local b = Theme.CreateButton(p, 250, 28, e.title)
        if prev then b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -6) else b:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -16) end
        b:SetScript("OnClick", function() W.choice.preset = e.def; W.choice.presetId = e.id; W.UpdateStep() end)
        b.entry = e
        local d = text(p, 11, "muted")
        d:SetPoint("LEFT", b, "RIGHT", 12, 0)
        d:SetPoint("RIGHT", p, "RIGHT", 0, 0)
        d:SetWordWrap(false)
        d:SetText(e.desc)
        p.btns[i] = b
        prev = b
    end
end, show = function(p)
    for _, b in ipairs(p.btns) do paint(b, b.entry.id == W.choice.presetId) end
end }

steps[4] = { title = L["A quick tour"], build = function(p)
    local t = text(p, 12)
    t:SetPoint("TOPLEFT", 0, 0)
    t:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    t:SetText(L["Hub: one card per profession with your skill and the next step of its route.\n\nRoute tab: pick a recipe for each skill range; the estimate of crafts, materials and cost follows, and \"Craft\" starts the right number.\n\nRecipes tab: replaces the game's profession window, with search, filters, favourites and prices (Auctionator).\n\nShopping list: the materials your queued recipes still need, also in the auction house."])
    local open = Theme.CreateButton(p, 260, 26, L["Open the TemperedWorks window"])
    open:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -16)
    open:SetScript("OnClick", function() CW.MainFrame:Toggle() end)
end }

steps[5] = { title = L["Good to know"], build = function(p)
    local t = text(p, 12)
    t:SetPoint("TOPLEFT", 0, 0)
    t:SetPoint("RIGHT", p, "RIGHT", 0, 0)
    t:SetText(L["/tw opens the window.\n/tw settings opens the settings (with a search box).\n/tw welcome shows this assistant again.\n/tw selftest checks the addon against your game; /tw errors lists its errors.\n\nWidgets move while the game's Edit Mode is open. The minimap button opens the settings (left) or a menu (right)."])
end }

local function render()
    local s = steps[step]
    for i, st in ipairs(steps) do if st.frame then st.frame:SetShown(i == step) end end
    if not s.frame then
        s.frame = CreateFrame("Frame", nil, body)
        s.frame:SetAllPoints(body)
        s.build(s.frame)
    end
    s.frame:Show()
    if s.show then s.show(s.frame) end
    f.title:SetText(s.title)
    f.count:SetText(format(L["Step %d of %d"], step, #steps))
    f.back:SetShown(step > 1)
    f.next.text:SetText(step == #steps and L["Finish"] or L["Next"])
end

function W.UpdateStep() if f and f:IsShown() then render() end end

--- Apply the choices (preset and theme together), remember the assistant is done, reload when something needs it.
function W.Finish()
    local changed = false
    local def = W.choice.preset
    if def then
        local data = CW.Presets.LoadShipped(def)
        if data then CW.Presets.Apply(data, { noReload = true }); changed = true end
    end
    if W.choice.theme and W.choice.theme ~= CW.db.theme then CW.db.theme = W.choice.theme; changed = true end
    CW.db.onboarded = CW.Migrations.LATEST
    W.choice = {}
    f:Hide()
    if changed and ReloadUI then ReloadUI() end
end

local function build()
    f = CreateFrame("Frame", "TemperedWorksWelcome", UIParent, "BackdropTemplate")
    f:SetSize(FRAME_W, FRAME_H)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    Theme.Surface(f, "bgTop", "gold")
    Theme.CloseOnEscape(f)
    f.title = Theme.CreateTitle(f, 20, "goldBright")
    f.title:SetPoint("TOPLEFT", PAD, -22)
    f.count = Theme.CreateFontString(f, 11, "muted")
    f.count:SetPoint("TOPRIGHT", -PAD, -28)
    local line = Theme.CreateDivider(f, "border")
    line:SetPoint("TOPLEFT", PAD, -58)
    line:SetPoint("TOPRIGHT", -PAD, -58)
    body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", PAD, -74)
    body:SetPoint("BOTTOMRIGHT", -PAD, 64)
    f.back = Theme.CreateButton(f, 110, 28, L["Back"])
    f.back:SetPoint("BOTTOMLEFT", PAD, 20)
    f.back:SetScript("OnClick", function() W.Back() end)
    f.next = Theme.CreatePrimaryButton(f, 130, 28, L["Next"])
    f.next:SetPoint("BOTTOMRIGHT", -PAD, 20)
    f.next:SetScript("OnClick", function() W.Next() end)
    f.skip = Theme.CreateButton(f, 150, 28, L["Skip the assistant"])
    f.skip:SetPoint("RIGHT", f.next, "LEFT", -10, 0)
    f.skip:SetScript("OnClick", function() CW.db.onboarded = CW.Migrations.LATEST; W.choice = {}; f:Hide() end)
end

function W.Next() if step == #steps then W.Finish() else step = step + 1; render() end end
function W.Back() step = math.max(1, step - 1); render() end
function W.Step() return step end

function W.Show()
    if not f then build() end
    step = 1
    f:Show()
    render()
end

--- Once, a few seconds after login, when the assistant was never finished or skipped.
function W.Maybe()
    if CW.db and not CW.db.onboarded and not (InCombatLockdown and InCombatLockdown()) then W.Show() end
end
