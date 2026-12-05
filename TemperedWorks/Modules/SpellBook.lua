local ADDON_NAME, CW = ...
local L = CW.L

-- Spell book: the game's own book (PlayerSpellsFrame > SpellBookFrame, never replaced: dragging, casting and tooltips stay
-- Blizzard's) with an extra tab in its tab row that swaps the pages for the class trainer list (UI/TrainerView.lua), and an
-- optional reskin of the window chrome. Reskin = the frame's border art made transparent (alpha 0, never Hide) with a themed
-- panel behind it; undone when switched off. The parchment is dimmed away and the dark ink lightened (re-applied a few times a second while the book is open).
local Theme = CW.Theme
local SB = {}
CW.SpellBook = SB

local M = CW.Modules.Register("SpellBook", {
    category = "interface",
    title = L["Spell book"],
    desc = L["Adds a Trainer tab to the game's spell book (the spells and ranks your trainer sells, inside the book) and can reskin the book's frame with the TemperedWorks theme."],
    icon = "list",
    defaults = { skin = false, tab = true },
    options = {
        { key = "tab", basic = true, group = L["Spell book"], type = "check", label = L["Trainer tab in the spell book"], hint = L["A tab next to the book's own tabs that shows what your class trainer sells (needs the Class trainer module)."] },
        { key = "skin", basic = true, group = L["Spell book"], type = "check", label = L["Reskin the spell book frame"], hint = L["Replaces the frame, the parchment and the dark text with the current theme. The spells and tabs stay the game's; turn it off if it looks wrong."] },
    },
})

local format = string.format
local psf, book, pane, tabBtn, deco, inner
local skinned = {} -- our overlay frames on the game's buttons / portrait
local faded = {}

local function maxLevel(f)
    local lv = f:GetFrameLevel()
    for _, c in ipairs({ f:GetChildren() }) do lv = math.max(lv, maxLevel(c)) end
    return lv
end

local tints = {} -- [texture] = { r, g, b, a } before a divider was recoloured
local inks = {} -- [fontstring] = { r, g, b, a } before it was lightened
local driver

local function fade(o) -- the game raises some of this art again when it repopulates: called on every pass
    if not (o and o.SetAlpha and o.GetAlpha) then return end
    if faded[o] == nil then faded[o] = o:GetAlpha() end
    o:SetAlpha(0)
end

-- shortcut: textures are told apart by size, not by name (unknown on this client): wide and short = a divider (recoloured to
-- the theme border), wide and taller = a glow / wash / band (faded). Upgrade to named parts once /tw spellbook shows them.
local function sweep(f)
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then
            local w, h = r:GetSize()
            if w and h and w > 0 and h > 0 then
                if h <= 30 and w > 80 then
                    if not tints[r] then tints[r] = { r:GetVertexColor() } end
                    r:SetVertexColor(Theme.Color("border"))
                elseif w >= 150 and h >= 20 then
                    fade(r)
                end
            end
        end
    end
end

--- Dark parchment ink -> the theme's light text, on every font string under `f` (the pages, spell names, headings).
local function lighten(f, depth)
    if depth > 7 or (f.IsForbidden and f:IsForbidden()) then return end
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "FontString" and r.GetTextColor then
            local cr, cg, cb, ca = r:GetTextColor()
            if cr + cg + cb < 1.6 then -- dark ink only: keeps red / green / gold state colours
                inks[r] = inks[r] or { cr, cg, cb, ca }
                r:SetTextColor(Theme.Color("text"))
            end
        end
    end
    if f.Backplate and f.Button then fade(f.Backplate) end -- the parchment plate behind each spell
    sweep(f)
    for _, c in ipairs({ f:GetChildren() }) do lighten(c, depth + 1) end
end

--- The inner panel (and our trainer pane) start right under the tab buttons, on the pages' rectangle.
local function placeInner()
    local paged = book and book.PagedSpellsFrame
    if not paged then return end
    -- full width and height of the window (the pages' own rectangle is inset), from the tab buttons down
    local off, tb, pt = -48, tabBtn and tabBtn:GetBottom(), psf:GetTop()
    if tb and pt then off = math.max(-120, math.min(0, tb - pt)) end
    for _, f in ipairs({ inner, pane }) do
        if f then
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", psf, "TOPLEFT", 0, off)
            f:SetPoint("BOTTOMRIGHT", psf, "BOTTOMRIGHT", 0, 0)
        end
    end
end

--- A game button (close, maximize) dressed with the theme: its own art made transparent, a themed square with our icon on top.
local function skinButton(b, icon, rotation)
    if not (b and b.GetRegions) then return end -- (a dropdown may be a plain frame, without button textures)
    for _, g in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
        fade(b[g] and b[g](b))
    end
    for _, r in ipairs({ b:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then fade(r) end
    end
    local function fadeKids(host, depth) -- art held by descendants (a dropdown's arrow)
        for _, c in ipairs({ host:GetChildren() }) do
            if c ~= skinned[b] then
                for _, r in ipairs({ c:GetRegions() }) do
                    if r.GetObjectType and r:GetObjectType() == "Texture" then fade(r) end
                end
                if depth < 3 then fadeKids(c, depth + 1) end
            end
        end
    end
    fadeKids(b, 1)
    local f = skinned[b]
    if not f then
        f = CreateFrame("Frame", nil, b, "BackdropTemplate")
        f:SetFrameLevel(b:GetFrameLevel() + 5) -- above the button's own children
        f:SetAllPoints(b)
        f:EnableMouse(false)
        Theme.Surface(f, "bgRow", "border")
        f.icon = Theme.CreateIcon(f, icon, 12, "text")
        f.icon:SetPoint("CENTER")
        if rotation then f.icon:SetRotation(rotation) end
        b:HookScript("OnEnter", function() Theme.SetBorderColor(f, "gold") end)
        b:HookScript("OnLeave", function() Theme.SetBorderColor(f, "border") end)
        skinned[b] = f
    end
    f.icon:SetVertexColor(Theme.Color(b.IsEnabled and not b:IsEnabled() and "muted" or "text")) -- dimmed when disabled (first / last page)
    f:Show()
end

--- The search box: its own art made transparent, a themed field behind it, gold border while typing.
local function skinSearch(sbx)
    for _, r in ipairs({ sbx:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" and r ~= sbx.SearchIcon and r ~= sbx.searchIcon then fade(r) end
    end
    local f = skinned[sbx]
    if not f then
        f = CreateFrame("Frame", nil, book, "BackdropTemplate")
        f:SetFrameLevel(math.max(0, sbx:GetFrameLevel() - 1))
        f:SetPoint("TOPLEFT", sbx, "TOPLEFT", -2, 0)
        f:SetPoint("BOTTOMRIGHT", sbx, "BOTTOMRIGHT", 0, 0)
        Theme.Surface(f, "bg", "border")
        sbx:HookScript("OnEditFocusGained", function() Theme.SetBorderColor(f, "gold") end)
        sbx:HookScript("OnEditFocusLost", function() Theme.SetBorderColor(f, "border") end)
        skinned[sbx] = f
    end
    if sbx.SetTextColor then sbx:SetTextColor(Theme.Color("text")) end
    if sbx.Instructions and sbx.Instructions.SetTextColor then sbx.Instructions:SetTextColor(Theme.Color("muted")) end
    f:Show()
end

--- The round book portrait at the window's corner: replaced by a themed square with the book icon.
local function skinPortrait()
    local pc = psf.PortraitContainer
    if not pc then return end
    fade(pc)
    local f = skinned[pc]
    if not f then
        f = CreateFrame("Frame", nil, psf)
        f:SetFrameLevel(psf:GetFrameLevel() + 20)
        f:SetSize(52, 52) -- the medallion is delivered at this size (no mipmaps); inside the window, not overhanging it
        f:SetPoint("TOPLEFT", psf, "TOPLEFT", 8, -8)
        f.tex = f:CreateTexture(nil, "ARTWORK")
        f.tex:SetAllPoints()
        f.tex:SetTexture(Theme.Art.bookMedallion)
        skinned[pc] = f
    end
    f:Show()
end

--- The search options button beside the search box, when it is not the usual named part: a button anchored to the search box.
local function searchOptions()
    local sbx = book.SearchBox
    for _, host in ipairs({ book, psf }) do
        for _, c in ipairs({ host:GetChildren() }) do
            if c ~= sbx and c.GetObjectType and c:GetObjectType() == "Button" and c.GetPoint then
                for i = 1, c:GetNumPoints() do
                    if select(2, c:GetPoint(i)) == sbx then return c end
                end
            end
        end
    end
end

local function skinChrome()
    skinButton(psf.CloseButton, "cross")
    local mm = psf.MaximizeMinimizeButton or psf.MaxMinButtonFrame
    if mm then
        skinButton(mm.MaximizeButton, "plus")
        skinButton(mm.MinimizeButton, "minus")
    end
    skinPortrait()
    if book.SearchBox then skinSearch(book.SearchBox) end
    skinButton(book.SettingsDropdown or book.SearchOptionsDropdown or psf.SearchOptionsDropdown or searchOptions(), "chevron_down")
    local pc = book.PagedSpellsFrame and book.PagedSpellsFrame.PagingControls
    if pc then
        skinButton(pc.PrevPageButton, "chevron_right", math.pi)
        skinButton(pc.NextPageButton, "chevron_right")
    end
end

local function restyle()
    if not (book and M.enabled and M.db.skin) then return end
    for _, k in ipairs({ "BookBGLeft", "BookBGRight", "BookBGHalved", "TopBar", "BookCornerFlipbook" }) do fade(book[k]) end
    if not inner then -- the same framed inner panel as the trainer pane, behind the game's own pages
        inner = CreateFrame("Frame", nil, book, "BackdropTemplate")
        inner:SetFrameLevel(math.max(0, book.PagedSpellsFrame:GetFrameLevel() - 1))
        Theme.Surface(inner, "bg", "border")
    end
    inner:Show()
    placeInner()
    skinChrome()
    sweep(book)
    sweep(psf)
    lighten(book.PagedSpellsFrame, 0)
end

local function skinOn()
    if not psf then return end
    fade(psf.NineSlice)
    restyle()
    if driver then driver:Show() end
    if not deco then
        deco = CreateFrame("Frame", nil, psf, "BackdropTemplate")
        deco:SetAllPoints(psf)
        deco:SetFrameLevel(math.max(0, psf:GetFrameLevel() - 1))
        Theme.Surface(deco, "bg", "border")
    end
    deco:Show()
end

local function skinOff()
    for o, a in pairs(faded) do o:SetAlpha(a) end
    faded = {}
    for r, c in pairs(inks) do r:SetTextColor(c[1], c[2], c[3], c[4]) end
    inks = {}
    for r, c in pairs(tints) do r:SetVertexColor(c[1], c[2], c[3], c[4]) end
    tints = {}
    if inner then inner:Hide() end
    for _, f in pairs(skinned) do f:Hide() end
    if driver then driver:Hide() end
    if deco then deco:Hide() end
end

local function setOpen(on)
    if not pane then return end
    local search = book.SearchBox
    local sf = search and skinned[search]
    if sf then sf:SetAlpha(on and 0 or 1) end -- the themed field behind the search box goes with it
    if on then
        placeInner()
        pane:SetFrameLevel(maxLevel(book.PagedSpellsFrame) + 1)
        pane:Show()
        if search then search:SetAlpha(0) end
    else
        pane:Hide()
        if search then search:SetAlpha(1) end
    end
    if tabBtn then Theme.SetBorderColor(tabBtn, on and "gold" or "border") end
end

--- Sit right after the last visible tab of the book's tab row.
local function placeTab()
    local ts = book.CategoryTabSystem
    local last
    for _, t in ipairs(ts and ts.tabs or {}) do if t:IsShown() then last = t end end
    tabBtn:ClearAllPoints()
    if last then tabBtn:SetPoint("LEFT", last, "RIGHT", 6, 0) else tabBtn:SetPoint("TOPLEFT", book, "TOPLEFT", 16, -8) end
end

local function build()
    if book then return end
    psf = _G.PlayerSpellsFrame
    local sb = psf and psf.SpellBookFrame
    if not (sb and sb.PagedSpellsFrame) then return end
    book = sb
    pane = CreateFrame("Frame", nil, book, "BackdropTemplate")
    Theme.Surface(pane, "bg", "border")
    pane:EnableMouse(true)
    pane:Hide()
    pane:SetScript("OnShow", function() CW.TrainerView:Attach(pane) end)
    pane:SetScript("OnHide", function() CW.TrainerView:Detach() end)

    tabBtn = CreateFrame("Button", nil, book, "BackdropTemplate")
    tabBtn:SetSize(36, 36)
    Theme.Surface(tabBtn, "bgRow", "border")
    tabBtn.icon = tabBtn:CreateTexture(nil, "ARTWORK")
    tabBtn.icon:SetPoint("TOPLEFT", 3, -3); tabBtn.icon:SetPoint("BOTTOMRIGHT", -3, 3)
    tabBtn.icon:SetTexture(Theme.Art.logoSmall)
    tabBtn:SetScript("OnClick", function() setOpen(not pane:IsShown()) end)
    tabBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L["Class trainer"])
        GameTooltip:AddLine(L["The spells and ranks your trainer sells."], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    tabBtn:SetScript("OnLeave", GameTooltip_Hide)

    -- Full <-> half size: re-place the inner panel at once and again once the game has laid the tabs out (no wait for the ticker)
    local function replace() placeInner(); C_Timer.After(0, placeInner); C_Timer.After(0.1, placeInner) end
    psf:HookScript("OnSizeChanged", replace)
    book:HookScript("OnSizeChanged", replace)
    driver = CreateFrame("Frame", nil, book) -- ticks only while the book is shown and the skin on
    driver:Hide()
    local t = 0
    driver:SetScript("OnUpdate", function(_, dt) t = t + dt; if t > 0.4 then t = 0; restyle() end end)
    book:HookScript("OnShow", function() SB:Apply() end)
    book:HookScript("OnHide", function() setOpen(false) end)
    local ts = book.CategoryTabSystem
    if ts and ts.SetTab then hooksecurefunc(ts, "SetTab", function() setOpen(false) end) end -- a native tab was picked
end

--- Apply the options: the tab, the reskin.
function SB:Apply()
    build()
    if not book then return end
    if M.enabled and M.db.skin then skinOn() else skinOff() end
    local wantTab = M.enabled and M.db.tab and CW.Modules.IsEnabled("ClassTrainer")
    tabBtn:SetShown(wantTab and true or false)
    if wantTab then placeTab() else setOpen(false) end
    placeInner()
end
M.OnOption = function() SB:Apply() end

local hooked
local function whenLoaded()
    if hooked then return end
    hooked = true
    if EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded("Blizzard_PlayerSpells", function() SB:Apply() end)
    else
        SB:Apply()
    end
end
function M:OnEnable() whenLoaded(); SB:Apply() end
function M:OnDisable() skinOff(); if pane then setOpen(false) end; if tabBtn then tabBtn:Hide() end end

--- /tw spellbook: the frame's named parts, to see what this client's book is made of.
function SB.Dump()
    local out = {}
    local function walk(o, name, depth)
        if depth > 2 or type(o) ~= "table" then return end
        local keys = {}
        for k, v in pairs(o) do
            if type(k) == "string" and type(v) == "table" and v.GetObjectType then keys[#keys + 1] = k end
        end
        table.sort(keys)
        for _, k in ipairs(keys) do
            local v = o[k]
            out[#out + 1] = string.rep("  ", depth) .. name .. "." .. k .. " (" .. v:GetObjectType() .. ")"
            walk(v, k, depth + 1)
        end
    end
    walk(_G.PlayerSpellsFrame, "PlayerSpellsFrame", 0)
    local sbx = book and book.SearchBox
    for _, host in ipairs({ book, psf }) do -- unnamed children (buttons next to the search box)
        for i, c in ipairs(host and { host:GetChildren() } or {}) do
            local rel = select(2, c:GetPoint(1))
            out[#out + 1] = format("child %d of %s: %s %s%s", i, host == book and "SpellBookFrame" or "PlayerSpellsFrame", c:GetObjectType(),
                tostring(c:GetName()), rel == sbx and sbx and " (anchored to SearchBox)" or "")
        end
    end
    if #out == 0 then out[1] = "PlayerSpellsFrame not loaded (open the spell book once)" end
    CW.ReportView.Show("PlayerSpellsFrame", table.concat(out, "\n"))
end
