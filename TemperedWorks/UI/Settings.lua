local ADDON_NAME, CW = ...
local L = CW.L

-- Settings view: a sidebar (core pages, then one page per optional module) and a structured pane on the right
-- (page header, then sections of rows). Reached from the header L["Settings"] button and the minimap button.
--
-- Modules describe their page in their definition: `icon` (name from Art/Icon), `title`, `desc`, and `options`
-- (each option may carry `group` = localized section title; consecutive options share a section).
local Theme = CW.Theme
local S = {}
CW.Settings = S

local CreateFrame, ipairs, pairs, format = CreateFrame, ipairs, pairs, string.format
local PAD, ROW_H, NAV_W, HEAD_H, NAV_ITEM_H = 24, 58, 188, 66, 32

local f
local controls, moduleBoxes, moduleOptions = {}, {}, {}
local pages, pageById, navButtons = {}, {}, {}
S.controls = controls

local function refreshAll()
    CW.Theme.ApplyOpacity()
    CW.Prices.Invalidate()
    CW.ShoppingList.InvalidateNeeds()
    CW.MainFrame:Refresh()
end

----------------------------------------------------------------------
-- Page builder: sections and rows stacked from the top of a page frame
----------------------------------------------------------------------
local Builder = {}
Builder.__index = Builder

local function newBuilder(frame)
    return setmetatable({ frame = frame, y = -8, rows = {} }, Builder)
end

function Builder:section(text)
    self.y = self.y - 10 -- breathing room above every section title
    local fs = Theme.CreateSectionLabel(self.frame, text)
    fs:SetPoint("TOPLEFT", PAD, self.y)
    self.y = self.y - 28
end

--- Row: label + description on the left, control created by `make(row)` on the right.
function Builder:row(label, hint, make, rightW)
    rightW = rightW or 170
    local r = CreateFrame("Frame", nil, self.frame)
    r:SetPoint("TOPLEFT", PAD, self.y)
    r:SetPoint("TOPRIGHT", -PAD, self.y)
    r:SetHeight(ROW_H)
    local l = Theme.CreateFontString(r, 13, "text")
    l:SetPoint("TOPLEFT", 0, -2)
    l:SetPoint("RIGHT", r, "RIGHT", -rightW, 0)
    l:SetWordWrap(false)
    l:SetText(label)
    if hint then
        local h = Theme.CreateFontString(r, 11, "muted")
        h:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -8)
        h:SetPoint("RIGHT", r, "RIGHT", -rightW, 0)
        h:SetWordWrap(true)
        if h.SetMaxLines then h:SetMaxLines(2) end
        h:SetText(hint)
        r.hint = h
    end
    r.control = make(r)
    self.y = self.y - ROW_H
    self.rows[#self.rows + 1] = r
    return r
end

function Builder:note()
    local fs = Theme.CreateFontString(self.frame, 11, "remaining")
    fs:SetPoint("TOPLEFT", PAD, self.y + 4)
    fs:SetPoint("RIGHT", self.frame, "RIGHT", -PAD, 0)
    fs:SetWordWrap(true)
    self.y = self.y - 34
    return fs
end

function Builder:check(key, label, hint, onChange)
    return self:row(label, hint, function(rw)
        local cb = Theme.CreateCheckbox(rw, nil, function(on)
            CW.db[key] = on
            if onChange then onChange(on) end
            refreshAll()
        end)
        cb:SetPoint("RIGHT", 0, 0)
        controls[key] = cb
        return cb
    end)
end

function Builder:stepper(key, label, hint, minV, maxV, toStore, step)
    return self:row(label, hint, function(rw)
        local st = Theme.CreateStepper(rw, minV, maxV, function(n)
            CW.db[key] = toStore and toStore(n) or n
            refreshAll()
        end, step)
        st:SetPoint("RIGHT", 0, 0)
        controls[key] = st
        return st
    end)
end

function Builder:finish()
    self.frame.contentHeight = -self.y + PAD
    self.frame:SetHeight(self.frame.contentHeight)
end

----------------------------------------------------------------------
-- Module option controls
----------------------------------------------------------------------
local function moduleOption(B, m, o)
    return B:row(o.label, o.hint, function(rw)
        local ctl
        if o.type == "check" then
            ctl = Theme.CreateCheckbox(rw, nil, function(on)
                m.db[o.key] = on
                if m.OnOption then m:OnOption(o.key) end
            end)
        elseif o.type == "choice" then
            ctl = Theme.CreateButton(rw, 200, 22, "")
            function ctl:SetValue(v)
                self.value = v
                for _, ch in ipairs(o.choices) do if ch[1] == v then self.text:SetText(ch[2]) end end
            end
            ctl:SetScript("OnClick", function(self_)
                local nextIdx = 1
                for i, ch in ipairs(o.choices) do if ch[1] == self_.value then nextIdx = i % #o.choices + 1 end end
                self_:SetValue(o.choices[nextIdx][1])
                m.db[o.key] = self_.value
                if m.OnOption then m:OnOption(o.key) end
            end)
        elseif o.type == "text" then
            -- free text (e.g. a comma-separated list), saved when the box loses focus or Enter is pressed
            ctl = Theme.CreateEditBox(rw, 220, 22)
            ctl:SetMaxLetters(500)
            function ctl:SetValue(v) self:SetText(v or "") end
            local function commit(self_)
                m.db[o.key] = self_:GetText()
                if m.OnOption then m:OnOption(o.key) end
            end
            ctl:HookScript("OnEditFocusLost", commit)
            ctl:HookScript("OnEnterPressed", commit)
        elseif o.type == "color" then
            -- value = { r, g, b } (0-1); the swatch opens the game's colour picker
            ctl = Theme.CreateButton(rw, 60, 22, "")
            ctl.swatch = ctl:CreateTexture(nil, "OVERLAY")
            ctl.swatch:SetTexture(Theme.WHITE)
            ctl.swatch:SetPoint("TOPLEFT", 3, -3); ctl.swatch:SetPoint("BOTTOMRIGHT", -3, 3)
            function ctl:SetValue(v)
                v = v or { 1, 1, 1 }
                self.swatch:SetVertexColor(v[1], v[2], v[3])
            end
            ctl:SetScript("OnClick", function(self_)
                local c = m.db[o.key] or { 1, 1, 1 }
                local function set(r, g, b)
                    m.db[o.key] = { r, g, b }
                    self_:SetValue(m.db[o.key])
                    if m.OnOption then m:OnOption(o.key) end
                end
                if not ColorPickerFrame then return end
                local function pick() set(ColorPickerFrame:GetColorRGB()) end
                if ColorPickerFrame.SetupColorPickerAndShow then -- modern client
                    ColorPickerFrame:SetupColorPickerAndShow({ r = c[1], g = c[2], b = c[3], swatchFunc = pick,
                        cancelFunc = function() set(c[1], c[2], c[3]) end })
                else -- classic API
                    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = pick, function() set(c[1], c[2], c[3]) end
                    ColorPickerFrame:SetColorRGB(c[1], c[2], c[3])
                    ColorPickerFrame:Show()
                end
            end)
        else
            ctl = Theme.CreateStepper(rw, o.min, o.max, function(n)
                m.db[o.key] = n
                if m.OnOption then m:OnOption(o.key) end
            end, o.step)
        end
        ctl:SetPoint("RIGHT", 0, 0)
        moduleOptions[#moduleOptions + 1] = { mod = m, opt = o, ctl = ctl }
        return ctl
    end, (o.type == "choice" or o.type == "text") and 220 or nil)
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local function addPage(page)
    pages[#pages + 1] = page
    pageById[page.id] = page
end

local function buildGeneral(S_, B)
    B:section(L["Crafting window"])
    B:check("replaceBlizzard", L["Replace Blizzard's profession window"],
        L["Open TemperedWorks instead of the default window. Turn off to get the default window back."],
        function(on) CW.Takeover.SetReplacing(on) end)
    S_.notice = B:note()

    B:section(L["Interface"])
    B:check("showMinimap", L["Show the minimap button"], L["Left-click opens TemperedWorks, right-click opens settings, drag to move it."],
        function() CW.Minimap.Apply() end)
    B:stepper("windowOpacity", L["Window opacity (%)"], L["How opaque the window background is. Raise it if the text is hard to read over bright scenery."],
        30, 100, function(n) return n / 100 end, 5)
    B:row(L["Theme"], L["Colours and artwork of the whole addon. Takes effect after /reload."], function(rw)
        local b = Theme.CreateButton(rw, 200, 22, "")
        local function title() for _, t in ipairs(Theme.THEMES) do if t.id == CW.db.theme then return t.title end end return Theme.THEMES[1].title end
        b.text:SetText(title())
        b:SetScript("OnClick", function()
            local n = 1
            for i, t in ipairs(Theme.THEMES) do if t.id == CW.db.theme then n = i % #Theme.THEMES + 1 end end
            CW.db.theme = Theme.THEMES[n].id
            b.text:SetText(title())
            print("|cffd4af37TemperedWorks:|r " .. L["Theme changed: type /reload to apply it."])
        end)
        b:SetPoint("RIGHT", 0, 0)
        return b
    end, 220)
    if #CW.Modules.List() > 0 then
        B:row(L["Move the on-screen widgets"], L["Drag the widgets of the modules, then turn this off to lock them."], function(rw)
            local cb = Theme.CreateCheckbox(rw, nil, function(on) CW.HUD.SetEditing(on) end)
            cb:SetPoint("RIGHT", 0, 0)
            controls.hudEditing = cb
            return cb
        end)
    end
end

local function buildPrices(_, B)
    B:section(L["Auction house"])
    B:stepper("ahCut", L["Auction house cut (%)"], L["Deducted from the sale value of crafted items."], 0, 20,
        function(n) return n / 100 end)
    B:section(L["Profit and ROI"])
    B:check("listProfit", L["Show profit in the recipe list"], L["Adds the profit of each recipe next to its name."])
    B:stepper("roiGreyBelow", L["ROI shown grey below (%)"], L["Weak returns are greyed out."], 0, 500)
    B:stepper("roiGreenFrom", L["ROI shown green from (%)"], L["Strong returns are highlighted in green."], 0, 1000)
end

local function buildRoutes(_, B)
    B:section(L["Estimates"])
    B:check("useSafeEstimate", L["Plan materials with the safe estimate"],
        L["Uses the +18% RNG-buffered number of crafts for materials and costs."])
end

--- Page of a module. `sub` (an entry of the module's `subpages`: { title, icon, desc, groups = {option groups}, extra = bool })
--- builds a sub-page; without it, the module's main page (switch + every option group no sub-page claims).
function S.SetModule(m, on)
    CW.Modules.SetEnabled(m.name, on)
    if CW.MainFrame.UpdateNav then CW.MainFrame:UpdateNav() end
    if m.OnOption then m:OnOption() end
    S:Refresh()
end

local function buildModule(m, sub)
    return function(_, B, page)
        local onSub = {} -- option groups that live on a sub-page
        for _, sp in ipairs(m.def.subpages or {}) do for _, g in ipairs(sp.groups or {}) do onSub[g] = true end end
        local mine = {}
        for _, g in ipairs(sub and sub.groups or {}) do mine[g] = true end
        if not sub then
            B:row(L["Enable this module"], m.desc, function(rw)
                local cb = Theme.CreateCheckbox(rw, nil, function(on) S.SetModule(m, on) end)
                cb:SetPoint("RIGHT", 0, 0)
                moduleBoxes[m.name] = cb
                return cb
            end)
        end
        local first = #B.rows + 1
        local group, started
        for _, o in ipairs(m.def.options or {}) do
            local here
            if sub then here = o.group and mine[o.group] else here = not (o.group and onSub[o.group]) end
            if here then
                if not started or o.group ~= group then
                    group, started = o.group, true
                    B:section(group or L["Options"])
                end
                moduleOption(B, m, o)
            end
        end
        if sub and sub.extra and m.def.extra then m.def.extra(B, m) end
        page.optionRows = {}
        for i = first, #B.rows do page.optionRows[#page.optionRows + 1] = B.rows[i] end
    end
end

----------------------------------------------------------------------
-- Navigation
----------------------------------------------------------------------
local function buildPage(self, p)
    local B = newBuilder(p.frame)
    p.build(self, B, p)
    B:finish()
end

function S:OpenPage(id)
    local page = pageById[id] or pages[1]
    if not page or not self.scroll then return end
    self.pageId = page.id
    if page.pending then -- built on first opening, once the addons it reads from (Pawn) have filled their data
        page.pending = nil
        buildPage(self, page)
        self:Refresh()
    end
    for _, p in ipairs(pages) do p.frame:SetShown(p == page) end
    for pid, b in pairs(navButtons) do b:SetActive(pid == page.id) end
    if self.nav then self:LayoutNav() end
    self.title:SetText(page.title)
    self.desc:SetText(page.desc or "")
    self.scroll:SetScrollChild(page.frame)
    page.frame:SetWidth(math.max(1, self.scroll:GetWidth() or 1))
    page.frame:SetHeight(page.frame.contentHeight or 1)
    self.scroll:SetVerticalScroll(0)
    self.updateThumb()
end

local navLabels = {}

local function buildNav(self, nav)
    self.nav = nav
    nav = self.navList
    for _, p in ipairs(pages) do
        if p.group and not navLabels[p.group] then navLabels[p.group] = Theme.CreateSectionLabel(nav, p.group) end
        local b = Theme.CreateNavButton(nav, NAV_W - 12, NAV_ITEM_H)
        b:SetItem(p.icon, p.title)
        if p.parent then b:SetIndent(16) end
        b:SetScript("OnClick", function()
            -- Shift-click on a module's entry switches it on without opening its page first
            if p.module and not p.parent and IsShiftKeyDown() and not CW.Modules.IsEnabled(p.module.name) then S.SetModule(p.module, true) end
            S:OpenPage(p.id)
        end)
        navButtons[p.id] = b
    end
end

--- Stack the sidebar entries. A module's sub-pages are only listed while its main page or one of them is open.
function S:LayoutNav()
    local y, lastGroup = -14, nil
    local cur = pageById[self.pageId]
    local open = cur and { [cur.parent or cur.id] = true } or {}
    for _, p in ipairs(pages) do
        local b = navButtons[p.id]
        if p.parent and not open[p.parent] then
            b:Hide()
        else
            if p.group ~= lastGroup then
                lastGroup = p.group
                if p.group then
                    y = y - 8
                    navLabels[p.group]:ClearAllPoints()
                    navLabels[p.group]:SetPoint("TOPLEFT", 14, y)
                    y = y - 22
                end
            end
            b:Show()
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", 6, y)
            y = y - NAV_ITEM_H - 2
        end
    end
    -- the list scrolls when it is taller than the sidebar
    self.navList:SetHeight(-y + 6)
    local maxS = math.max(0, -y + 6 - self.navScroll:GetHeight())
    if self.navScroll:GetVerticalScroll() > maxS then self.navScroll:SetVerticalScroll(maxS) end
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
function S:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    -- sidebar
    local nav = CreateFrame("Frame", nil, f)
    nav:SetPoint("TOPLEFT", 0, 0)
    nav:SetPoint("BOTTOMLEFT", 0, 0)
    nav:SetWidth(NAV_W)
    local navScroll = CreateFrame("ScrollFrame", nil, nav)
    navScroll:SetAllPoints(nav)
    local navList = CreateFrame("Frame", nil, navScroll)
    navList:SetSize(NAV_W, 1)
    navScroll:SetScrollChild(navList)
    navScroll:EnableMouseWheel(true)
    navScroll:SetScript("OnMouseWheel", function(sf, delta)
        local maxS = math.max(0, navList:GetHeight() - sf:GetHeight())
        sf:SetVerticalScroll(math.max(0, math.min(maxS, sf:GetVerticalScroll() - delta * 40)))
    end)
    self.navScroll, self.navList = navScroll, navList
    local sep = f:CreateTexture(nil, "ARTWORK")
    sep:SetTexture(Theme.WHITE)
    sep:SetWidth(1)
    sep:SetVertexColor(Theme.Color("border"))
    sep:SetPoint("TOPLEFT", nav, "TOPRIGHT", 0, -6)
    sep:SetPoint("BOTTOMLEFT", nav, "BOTTOMRIGHT", 0, 6)

    -- page header
    local head = CreateFrame("Frame", nil, f)
    head:SetPoint("TOPLEFT", nav, "TOPRIGHT", 1, 0)
    head:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    head:SetHeight(HEAD_H)
    self.title = Theme.CreateTitle(head, 18, "sand")
    self.title:SetPoint("TOPLEFT", PAD, -14)
    self.desc = Theme.CreateFontString(head, 11, "muted")
    self.desc:SetPoint("TOPLEFT", self.title, "BOTTOMLEFT", 0, -5)
    self.desc:SetPoint("RIGHT", head, "RIGHT", -PAD, 0)
    self.desc:SetWordWrap(false)
    local line = Theme.CreateDivider(head, "border")
    line:SetPoint("BOTTOMLEFT", PAD, 0)
    line:SetPoint("BOTTOMRIGHT", -PAD, 0)

    -- scrollable page area
    local scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    self.scroll = scroll
    local thumb = f:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(Theme.WHITE)
    thumb:SetWidth(4)
    thumb:SetVertexColor(Theme.Color("gold"))
    thumb:SetAlpha(0.6)
    local function curFrame() return pageById[S.pageId] and pageById[S.pageId].frame end
    local function updateThumb()
        local c = curFrame()
        if not c then thumb:Hide(); return end
        local viewH, contentH = scroll:GetHeight(), c:GetHeight()
        local maxS = math.max(0, contentH - viewH)
        thumb:SetShown(maxS > 0)
        if maxS > 0 then
            local h = math.max(24, viewH * viewH / contentH)
            thumb:SetHeight(h)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -4, -(scroll:GetVerticalScroll() / maxS * (viewH - h)) - 2)
        end
    end
    scroll:SetScript("OnSizeChanged", function(_, w)
        local c = curFrame()
        if c then c:SetWidth(w) end
        updateThumb()
    end)
    scroll:SetScript("OnVerticalScroll", updateThumb)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self_, delta)
        local c = curFrame()
        local maxS = math.max(0, (c and c:GetHeight() or 0) - self_:GetHeight())
        self_:SetVerticalScroll(math.max(0, math.min(maxS, self_:GetVerticalScroll() - delta * 48)))
    end)
    self.updateThumb = updateThumb

    -- page list: core pages first, then one per module
    pages, pageById, navButtons = {}, {}, {}
    addPage({ id = "general", title = L["General"], icon = "gear", build = buildGeneral,
        desc = L["Crafting window, minimap button and window appearance."] })
    addPage({ id = "prices", title = L["Prices"], icon = "coin_gold", build = buildPrices,
        desc = L["Auction house cut and how profit is shown (needs Auctionator)."] })
    addPage({ id = "routes", title = L["Routes"], icon = "pin", build = buildRoutes,
        desc = L["How leveling routes estimate crafts, materials and costs."] })
    for _, m in ipairs(CW.Modules.List()) do
        local main = { id = "mod:" .. m.name, title = m.title, icon = m.def.icon or "star", group = L["Modules"],
            module = m, desc = m.desc, build = buildModule(m) }
        addPage(main)
        for i, sp in ipairs(m.def.subpages or {}) do -- a module can split its settings into sub-pages under its entry
            addPage({ id = main.id .. ":" .. i, title = sp.title, icon = sp.icon or "list", group = L["Modules"], parent = main.id,
                module = m, desc = sp.desc, lazy = sp.extra, build = buildModule(m, sp) })
        end
    end
    for _, p in ipairs(pages) do
        p.frame = CreateFrame("Frame", nil, scroll)
        p.frame:SetSize(1, 1)
        p.frame:Hide()
        if p.lazy then p.pending = true else buildPage(self, p) end
    end
    navLabels = {}
    buildNav(self, nav)
    self:OpenPage(self.pageId or "general")
    return f
end

function S:Show()
    CW.MainFrame:SetTitle(L["Settings"])
    self:OpenPage(self.pageId or "general")
    self:Refresh()
end

function S:Refresh()
    for name, cb in pairs(moduleBoxes) do cb:SetChecked(CW.Modules.IsEnabled(name)) end
    for _, p in ipairs(pages) do
        if p.module then
            local on = CW.Modules.IsEnabled(p.module.name)
            local b = navButtons[p.id]
            if b and not p.parent then b:SetState(on) end
            for _, r in ipairs(p.optionRows or {}) do r:SetAlpha(on and 1 or 0.4) end
        end
    end
    for _, mm in ipairs(CW.Modules.List()) do for _, fn in ipairs(mm.settingsRefresh or {}) do fn() end end
    for _, mo in ipairs(moduleOptions) do
        local v = mo.mod.db and mo.mod.db[mo.opt.key]
        if mo.ctl.GetChecked then mo.ctl:SetChecked(v)
        elseif mo.opt.type == "choice" then mo.ctl:SetValue(v or mo.opt.choices[1][1])
        elseif mo.opt.type == "color" or mo.opt.type == "text" then mo.ctl:SetValue(v)
        else mo.ctl:SetValue(v or mo.opt.min) end
    end
    for key, c in pairs(controls) do
        if key == "hudEditing" then
            c:SetChecked(CW.HUD.editing)
        elseif c.GetChecked then
            local v = CW.db[key]
            if key == "replaceBlizzard" or key == "listProfit" or key == "showMinimap" then v = v ~= false end
            c:SetChecked(v)
        else
            local v = CW.db[key]
            if key == "ahCut" then v = math.floor((v or 0.05) * 100 + 0.5) end
            if key == "windowOpacity" then v = math.floor((v or 0.7) * 100 + 0.5) end
            c:SetValue(v or c.min)
        end
    end
    local msgs = {}
    local naowh = CW.Takeover.IsAddOnLoaded("NaowhForever_Professions")
    if naowh then msgs[#msgs + 1] = L["NaowhForever_Professions is enabled and also covers the profession window: disable it for TemperedWorks to take over."] end
    if self.notice then self.notice:SetText(table.concat(msgs, "\n")) end
end
