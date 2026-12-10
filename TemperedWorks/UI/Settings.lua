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

-- Icons of the page list (Art/Icon keys, drawn from the design sheets by Tools/build_art.py SETTINGS_ICONS).
-- MODULE_ICON: one per optional module, by module name. PAGE_ICON: the generic names pages and sub-pages used before.
local MODULE_ICON = {
    AuctionHouse = "solid_nav_money_bag", Advisor = "solid_nav_advisor_hood", Auras = "solid_status_favorite_star", Bags = "solid_fantasy_winged_chest",
    BuffReminder = "solid_status_warning", Buttons = "solid_actions_grid_layout", CastBar = "solid_ui_refresh",
    Chat = "solid_nav_chat_wing", ClassTrainer = "solid_fantasy_knight_helm", Comfort = "solid_status_heart", Cooldowns = "solid_nav_clock",
    CraftCooldowns = "solid_actions_duplicate", Dungeon = "solid_fantasy_skull_tome", DungeonGuide = "solid_fantasy_shield_wings", Gear = "solid_ui_settings_gear",
    Guide = "solid_nav_treasure_map", Guides = "solid_nav_notebook_tag", InfoBar = "solid_ui_menu_sliders", Journal = "solid_actions_codex_book",
    Loot = "solid_nav_download", Meter = "solid_ui_chevron_up", Minimap = "solid_fantasy_horse_mount", Nameplates = "solid_fantasy_swords_crest",
    Navigation = "solid_ui_arrow_forward", Notices = "solid_status_notify_bell", Pacing = "solid_nav_calendar", ProfGuide = "solid_fantasy_spellbook_star",
    QuestTracker = "solid_fantasy_quest_scroll", RepBar = "solid_fantasy_banner_guild", Skin = "solid_actions_edit_pencil", TalentRoutes = "solid_fantasy_talent_tree",
    Tonic = "solid_nav_funnel_drop", Tooltip = "solid_status_info", TomTomSkin = "solid_ui_home", Tracker = "solid_ui_search",
    UnitFrames = "solid_actions_image", Visibility = "solid_status_eye_show", ZoneBanner = "solid_actions_link_chain", ZoneGuide = "solid_nav_treasure_map",
}
local PAGE_ICON = {
    gear = "solid_ui_settings_gear", coin_gold = "solid_nav_money_bag", pin = "solid_nav_treasure_map", star = "solid_status_favorite_star",
    list = "solid_actions_sliders", arrow = "solid_ui_arrow_forward", chat = "solid_nav_chat_wing", check = "solid_status_check",
}

local CreateFrame, ipairs, pairs, format = CreateFrame, ipairs, pairs, string.format
local PAD, ROW_H, NAV_W, HEAD_H, NAV_ITEM_H, BAR_H, RESULT_STEP = 24, 58, 188, 66, 32, 36, 46

local f
local controls, moduleBoxes, moduleOptions = {}, {}, {}
local pages, pageById, navButtons = {}, {}, {}
S.controls = controls

-- Sidebar groups, in display order. A module picks one with `category = <key>` in its definition (none: "other").
S.GROUPS = {
    { "addon", L["Addon"] }, { "advisor", L["Advisor and guides"] }, { "economy", L["Crafting and economy"] }, { "world", L["Quests and exploration"] },
    { "combat", L["Combat and group"] }, { "items", L["Loot and inventory"] }, { "interface", L["Appearance"] }, { "other", L["Other"] },
}
local groupTitle = {}
for _, g in ipairs(S.GROUPS) do groupTitle[g[1]] = g[2] end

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
    return setmetatable({ frame = frame, y = -8, rows = {}, items = {} }, Builder)
end

function Builder:section(text)
    self.y = self.y - 10 -- breathing room above every section title
    local fs = Theme.CreateSectionLabel(self.frame, text)
    fs:SetPoint("TOPLEFT", PAD, self.y)
    self.y = self.y - 28
    self.sectionText = text
    self.items[#self.items + 1] = { kind = "section", obj = fs }
end

--- Stack the items again from the top, skipping hidden rows (r.hidden) and the sections left empty. Only for pages built
--- purely with the builder: pages with hand-placed content (module `extra` pages) are never re-laid out.
function Builder:relayout()
    local y, items = -8, self.items
    local function rowVisible(i) -- a section shows when a row before the next section does
        for j = i + 1, #items do
            local it = items[j]
            if it.kind == "section" then return false end
            if it.kind == "row" and not it.obj.hidden then return true end
        end
        return false
    end
    local prevShown = false
    for i, it in ipairs(items) do
        local o = it.obj
        if it.kind == "section" then
            local vis = rowVisible(i)
            o:SetShown(vis)
            if vis then y = y - 10; o:ClearAllPoints(); o:SetPoint("TOPLEFT", PAD, y); y = y - 28 end
            prevShown = vis
        elseif it.kind == "row" then
            local vis = not o.hidden
            o:SetShown(vis)
            if vis then
                o:ClearAllPoints(); o:SetPoint("TOPLEFT", PAD, y); o:SetPoint("TOPRIGHT", -PAD, y)
                y = y - (o.rowH or ROW_H)
            end
            prevShown = vis
        else -- note: follows the row before it
            o:SetShown(prevShown)
            if prevShown then
                o:ClearAllPoints(); o:SetPoint("TOPLEFT", PAD, y + 4); o:SetPoint("RIGHT", self.frame, "RIGHT", -PAD, 0)
                y = y - 34
            end
        end
    end
    self.y = y
    self.frame.contentHeight = -y + PAD
    self.frame:SetHeight(self.frame.contentHeight)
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
    r.label, r.hintText, r.section = label, hint, self.sectionText
    self.y = self.y - ROW_H
    self.rows[#self.rows + 1] = r
    self.items[#self.items + 1] = { kind = "row", obj = r }
    return r
end

--- A free block `h` pixels tall (a preview, an editor); `make(frame)` fills it. Laid out like a row.
function Builder:block(h, make)
    local pg = self.pinTo
    if pg then -- a pinned preview: lives above the scrolling area, so it stays visible while the page scrolls
        local r = CreateFrame("Frame", nil, S.pin)
        r:SetPoint("TOPLEFT", PAD, -6)
        r:SetPoint("TOPRIGHT", -PAD, -6)
        r:SetHeight(h)
        r.rowH = h
        make(r)
        r:Hide()
        pg.pinFrame, pg.pinH = r, h + 12
        return r
    end
    local r = CreateFrame("Frame", nil, self.frame)
    r:SetPoint("TOPLEFT", PAD, self.y)
    r:SetPoint("TOPRIGHT", -PAD, self.y)
    r:SetHeight(h)
    r.rowH = h
    make(r)
    self.y = self.y - h
    self.items[#self.items + 1] = { kind = "row", obj = r }
    return r
end

function Builder:note()
    local fs = Theme.CreateFontString(self.frame, 11, "remaining")
    fs:SetPoint("TOPLEFT", PAD, self.y + 4)
    fs:SetPoint("RIGHT", self.frame, "RIGHT", -PAD, 0)
    fs:SetWordWrap(true)
    self.y = self.y - 34
    self.items[#self.items + 1] = { kind = "note", obj = fs }
    return fs
end

function Builder:check(key, label, hint, onChange)
    local r = self:row(label, hint, function(rw)
        local cb = Theme.CreateCheckbox(rw, nil, function(on)
            CW.db[key] = on
            if onChange then onChange(on) end
            refreshAll()
        end)
        cb:SetPoint("RIGHT", 0, 0)
        controls[key] = cb
        return cb
    end)
    r.key, r.onChange = key, onChange
    return r
end

function Builder:stepper(key, label, hint, minV, maxV, toStore, step)
    local r = self:row(label, hint, function(rw)
        local st = Theme.CreateStepper(rw, minV, maxV, function(n)
            CW.db[key] = toStore and toStore(n) or n
            refreshAll()
        end, step)
        st:SetPoint("RIGHT", 0, 0)
        controls[key] = st
        return st
    end)
    r.key = key
    return r
end

function Builder:finish()
    self.frame.contentHeight = -self.y + PAD
    self.frame:SetHeight(self.frame.contentHeight)
end

----------------------------------------------------------------------
-- Edge picker: a sample icon through each edge mask, in a modal with large previews
----------------------------------------------------------------------
local SAMPLE = "Interface\\Icons\\Spell_Fire_FlameBolt"

local function newPreview(parent, size)
    local pv = CreateFrame("Frame", nil, parent)
    pv:SetSize(size, size)
    pv.icon = pv:CreateTexture(nil, "ARTWORK")
    pv.icon:SetAllPoints()
    pv.icon:SetTexture(SAMPLE)
    pv.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if pv.CreateMaskTexture then pv.mask = pv:CreateMaskTexture(); pv.mask:SetAllPoints(pv.icon) end
    pv.eq = Theme.CreateFontString(pv, 16, "remaining")
    pv.eq:SetPoint("CENTER"); pv.eq:SetText("=")
    return pv
end

--- art = the Theme.Art key of the mask (nil: the plain square icon); same = "same as the global choice" (no icon).
local function paintPreview(pv, art, same)
    pv.icon:SetShown(not same); pv.eq:SetShown(same and true or false)
    if not pv.mask then return end
    if art then
        pv.mask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        if not pv.masked then pv.masked = true; pcall(pv.icon.AddMaskTexture, pv.icon, pv.mask) end
    elseif pv.masked then
        pv.masked = nil
        pcall(pv.icon.RemoveMaskTexture, pv.icon, pv.mask)
    end
end

local picker
local COLS, CARD_W, CARD_H, CARD_GAP = 4, 112, 132, 8
local function openShapePicker(o, current, onPick)
    local parent = _G.TemperedWorksSettingsFrame or f or UIParent -- CW.MainFrame is a table, not a frame
    if not picker then
        local dim = CreateFrame("Button", nil, parent)
        dim:SetAllPoints(parent)
        dim:SetFrameLevel(parent:GetFrameLevel() + 40)
        dim.bg = dim:CreateTexture(nil, "BACKGROUND")
        dim.bg:SetAllPoints(); dim.bg:SetTexture(Theme.WHITE); dim.bg:SetVertexColor(0, 0, 0, 0.6)
        dim:EnableMouse(true)
        dim:SetScript("OnClick", function() dim:Hide() end)
        local p = CreateFrame("Frame", nil, dim, "BackdropTemplate")
        p:SetPoint("CENTER")
        p:SetFrameLevel(dim:GetFrameLevel() + 2)
        p:EnableMouse(true)
        Theme.Surface(p, "bg", "gold")
        p.title = Theme.CreateFontString(p, 14, "goldBright")
        p.title:SetPoint("TOPLEFT", 16, -14)
        p.close = Theme.CreateButton(p, 90, 24, CLOSE or "Close")
        p.close:SetScript("OnClick", function() dim:Hide() end)
        picker = { dim = dim, p = p, cards = {} }
    end
    local p = picker.p
    p.title:SetText(o.label)
    local rows = math.ceil(#o.choices / COLS)
    p:SetSize(COLS * (CARD_W + CARD_GAP) + CARD_GAP + 24, 56 + rows * (CARD_H + CARD_GAP) + 44)
    p.close:ClearAllPoints(); p.close:SetPoint("BOTTOMRIGHT", -16, 12)
    for _, c in ipairs(picker.cards) do c:Hide() end
    for i, ch in ipairs(o.choices) do
        local c = picker.cards[i]
        if not c then
            c = Theme.CreateButton(p, CARD_W, CARD_H, "")
            c.stage = CreateFrame("Frame", nil, c, "BackdropTemplate") -- a dark tile, like a bar behind the icon
            c.stage:SetPoint("TOP", 0, -6); c.stage:SetSize(CARD_W - 12, CARD_W - 12)
            Theme.Surface(c.stage, "bg", "border")
            c.pv = newPreview(c.stage, CARD_W - 28)
            c.pv:SetPoint("CENTER")
            c.label = Theme.CreateFontString(c, 11, "text")
            c.label:SetPoint("BOTTOM", 0, 6); c.label:SetWidth(CARD_W - 8)
            picker.cards[i] = c
        end
        local col, row = (i - 1) % COLS, math.floor((i - 1) / COLS)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", 12 + CARD_GAP + col * (CARD_W + CARD_GAP), -46 - row * (CARD_H + CARD_GAP))
        paintPreview(c.pv, o.art[ch[1]], ch[1] == "inherit")
        c.label:SetText(ch[2])
        Theme.SetBorderColor(c, ch[1] == current and "gold" or "border")
        c:SetScript("OnClick", function() picker.dim:Hide(); onPick(ch[1]) end)
        c:Show()
    end
    picker.dim:Show()
end

----------------------------------------------------------------------
-- Sound picker: a modal list of sounds, each with a play button to hear it before choosing
----------------------------------------------------------------------
local sounds
local SND_W, SND_ROW, SND_GAP = 360, 30, 4
local function openSoundPicker(m, o, current, onPick)
    local parent = _G.TemperedWorksSettingsFrame or f or UIParent
    if not sounds then
        local dim = CreateFrame("Button", nil, parent)
        dim:SetAllPoints(parent)
        dim:SetFrameLevel(parent:GetFrameLevel() + 40)
        dim.bg = dim:CreateTexture(nil, "BACKGROUND")
        dim.bg:SetAllPoints(); dim.bg:SetTexture(Theme.WHITE); dim.bg:SetVertexColor(0, 0, 0, 0.6)
        dim:EnableMouse(true)
        dim:SetScript("OnClick", function() dim:Hide() end)
        local p = CreateFrame("Frame", nil, dim, "BackdropTemplate")
        p:SetPoint("CENTER")
        p:SetFrameLevel(dim:GetFrameLevel() + 2)
        p:EnableMouse(true)
        Theme.Surface(p, "bg", "gold")
        p.title = Theme.CreateFontString(p, 14, "goldBright")
        p.title:SetPoint("TOPLEFT", 16, -14)
        p.hint = Theme.CreateFontString(p, 11, "muted")
        p.hint:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -4)
        p.close = Theme.CreateButton(p, 90, 24, CLOSE or "Close")
        p.close:SetScript("OnClick", function() dim:Hide() end)
        sounds = { dim = dim, p = p, rows = {} }
    end
    local p = sounds.p
    p.title:SetText(o.label)
    p.hint:SetText(L["Click the arrow to listen, click a line to choose."])
    local listed = {}
    for _, ch in ipairs(o.choices) do if ch[1] ~= "custom" then listed[#listed + 1] = ch end end
    local extra = o.customKey and 78 or 0 -- room for the custom sound box
    p:SetSize(SND_W + 32, 70 + #listed * (SND_ROW + SND_GAP) + 44 + extra)
    p.close:ClearAllPoints(); p.close:SetPoint("BOTTOMRIGHT", -16, 12)
    for _, r in ipairs(sounds.rows) do r:Hide() end
    for i, ch in ipairs(listed) do
        local r = sounds.rows[i]
        if not r then
            r = Theme.CreateButton(p, SND_W, SND_ROW, "")
            r.text:ClearAllPoints(); r.text:SetPoint("LEFT", 14, 0); r.text:SetJustifyH("LEFT")
            r.play = Theme.CreateButton(r, 34, SND_ROW - 6, "")
            r.play:SetPoint("RIGHT", -3, 0)
            r.play.icon = Theme.CreateIcon(r.play, "arrow", 14, "goldBright")
            r.play.icon:SetPoint("CENTER")
            sounds.rows[i] = r
        end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 16, -62 - (i - 1) * (SND_ROW + SND_GAP))
        r.text:SetText(ch[2])
        Theme.SetBorderColor(r, ch[1] == current and "gold" or "border")
        r.play:SetShown(ch[1] ~= "none")
        r.play:SetScript("OnClick", function() if o.play then o.play(ch[1]) end end)
        r:SetScript("OnClick", function() sounds.dim:Hide(); onPick(ch[1]) end)
        r:Show()
    end
    if o.customKey then
        if not p.customLabel then
            p.customLabel = Theme.CreateFontString(p, 11, "text")
            p.customBox = Theme.CreateEditBox(p, SND_W - 144, 24)
            p.customBox:SetMaxLetters(300)
            p.customPlay = Theme.CreateButton(p, 34, 24, "")
            p.customPlay.icon = Theme.CreateIcon(p.customPlay, "arrow", 14, "goldBright")
            p.customPlay.icon:SetPoint("CENTER")
            p.customUse = Theme.CreateButton(p, 90, 24, L["Use"])
        end
        local y = -62 - #listed * (SND_ROW + SND_GAP) - 6
        p.customLabel:ClearAllPoints(); p.customLabel:SetPoint("TOPLEFT", 16, y)
        p.customLabel:SetText(L["Custom sound: SoundKit id, file:id or file path"])
        p.customBox:ClearAllPoints(); p.customBox:SetPoint("TOPLEFT", 16, y - 18)
        p.customPlay:ClearAllPoints(); p.customPlay:SetPoint("LEFT", p.customBox, "RIGHT", 6, 0)
        p.customUse:ClearAllPoints(); p.customUse:SetPoint("LEFT", p.customPlay, "RIGHT", 6, 0)
        p.customBox:SetText(m.db[o.customKey] or "")
        Theme.SetBorderColor(p.customUse, current == "custom" and "gold" or "border")
        p.customPlay:SetScript("OnClick", function() if o.play then o.play("custom", p.customBox:GetText()) end end)
        p.customUse:SetScript("OnClick", function()
            m.db[o.customKey] = p.customBox:GetText()
            sounds.dim:Hide(); onPick("custom")
        end)
        p.customLabel:Show(); p.customBox:Show(); p.customPlay:Show(); p.customUse:Show()
    elseif p.customLabel then
        p.customLabel:Hide(); p.customBox:Hide(); p.customPlay:Hide(); p.customUse:Hide()
    end
    sounds.dim:Show()
end

----------------------------------------------------------------------
-- Blacklist: a modal of ticked presets plus a box for custom words
----------------------------------------------------------------------
local blacklist
local BL_W, BL_ROW = 380, 26
local function openBlacklist(m, o)
    local parent = _G.TemperedWorksSettingsFrame or f or UIParent
    if not blacklist then
        local dim = CreateFrame("Button", nil, parent)
        dim:SetAllPoints(parent)
        dim:SetFrameLevel(parent:GetFrameLevel() + 40)
        dim.bg = dim:CreateTexture(nil, "BACKGROUND")
        dim.bg:SetAllPoints(); dim.bg:SetTexture(Theme.WHITE); dim.bg:SetVertexColor(0, 0, 0, 0.6)
        dim:EnableMouse(true)
        dim:SetScript("OnClick", function() dim:Hide() end)
        local p = CreateFrame("Frame", nil, dim, "BackdropTemplate")
        p:SetPoint("CENTER")
        p:SetFrameLevel(dim:GetFrameLevel() + 2)
        p:EnableMouse(true)
        Theme.Surface(p, "bg", "gold")
        p.title = Theme.CreateFontString(p, 14, "goldBright")
        p.title:SetPoint("TOPLEFT", 16, -14)
        p.hint = Theme.CreateFontString(p, 11, "muted")
        p.hint:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -4)
        p.wordsLabel = Theme.CreateFontString(p, 11, "text")
        p.words = Theme.CreateEditBox(p, BL_W, 24)
        p.words:SetMaxLetters(500)
        p.close = Theme.CreateButton(p, 90, 24, CLOSE or "Close")
        p.close:SetScript("OnClick", function() dim:Hide() end)
        blacklist = { dim = dim, p = p, rows = {} }
    end
    local p = blacklist.p
    local n = #o.items
    p.title:SetText(o.label)
    p.hint:SetText(L["Tick the errors you never want to see here."])
    p:SetSize(BL_W + 32, 64 + n * BL_ROW + 96)
    for _, r in ipairs(blacklist.rows) do r:Hide() end
    m.db[o.key] = m.db[o.key] or {}
    for i, it in ipairs(o.items) do
        local r = blacklist.rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p)
            r:SetSize(BL_W, BL_ROW)
            r.cb = Theme.CreateCheckbox(r)
            r.cb:SetPoint("LEFT", 0, 0)
            r.text = Theme.CreateFontString(r, 12, "text")
            r.text:SetPoint("LEFT", 26, 0)
            blacklist.rows[i] = r
        end
        r:ClearAllPoints(); r:SetPoint("TOPLEFT", 16, -56 - (i - 1) * BL_ROW)
        r.text:SetText(it[2])
        local v = m.db[o.key][it[1]]
        if v == nil then v = it[3] end
        r.cb:SetChecked(v)
        r.cb.onChange = nil
        r.cb:SetScript("OnClick", function(self)
            self:SetChecked(not self.checked)
            m.db[o.key][it[1]] = self.checked
            m:Changed(o.key)
        end)
        r:Show()
    end
    p.wordsLabel:ClearAllPoints(); p.wordsLabel:SetPoint("TOPLEFT", 16, -64 - n * BL_ROW)
    p.wordsLabel:SetText(L["Custom words (comma-separated)"])
    p.words:ClearAllPoints(); p.words:SetPoint("TOPLEFT", p.wordsLabel, "BOTTOMLEFT", 0, -4)
    p.words:SetText(m.db[o.wordsKey] or "")
    local function commit(self)
        m.db[o.wordsKey] = self:GetText()
        m:Changed(o.wordsKey)
    end
    p.words:SetScript("OnEditFocusLost", function(self) Theme.SetBorderColor(self, "border"); commit(self) end)
    p.words:SetScript("OnEnterPressed", function(self) commit(self); self:ClearFocus() end)
    p.close:ClearAllPoints(); p.close:SetPoint("BOTTOMRIGHT", -16, 12)
    blacklist.dim:Show()
end

----------------------------------------------------------------------
-- Design presets: apply a ready-made look to the bars and cooldowns, save the current one
----------------------------------------------------------------------
local styles
local STYLE_W, STYLE_ROW, PV_ICON = 520, 34, 40

-- a sample button: an icon in the style's edge shape, a glow behind it, an optional cooldown number
local function newSample(parent)
    local sm = CreateFrame("Frame", nil, parent)
    sm:SetSize(PV_ICON, PV_ICON)
    sm.glow = sm:CreateTexture(nil, "BACKGROUND", nil, -2)
    sm.glow:SetTexture(Theme.WHITE)
    sm.icon = newPreview(sm, PV_ICON)
    sm.icon:SetAllPoints()
    sm.dark = sm:CreateTexture(nil, "OVERLAY")
    sm.dark:SetAllPoints(); sm.dark:SetTexture(Theme.WHITE); sm.dark:SetVertexColor(0, 0, 0, 0)
    sm.num = sm:CreateFontString(nil, "OVERLAY")
    sm.cap = Theme.CreateFontString(sm, 10, "remaining")
    sm.cap:SetPoint("TOP", sm, "BOTTOM", 0, -3)
    if sm.CreateMaskTexture then
        sm.glowMask = sm:CreateMaskTexture()
        pcall(sm.glow.AddMaskTexture, sm.glow, sm.glowMask)
        sm.darkMask = sm:CreateMaskTexture(); sm.darkMask:SetAllPoints()
        pcall(sm.dark.AddMaskTexture, sm.dark, sm.darkMask)
    end
    return sm
end

--- b, c = the resolved Buttons / Cooldowns values; glow = a colour table or nil; cd = nil or the colour of a sample cooldown number.
local function paintSample(sm, b, c, caption, glow, cd, number)
    local art = CW.Modules.Get("Buttons").SHAPE_ART[b.shape]
    paintPreview(sm.icon, art, false)
    sm.cap:SetText(caption)
    if glow and b.stateGlow and sm.glowMask then
        local pad = math.floor(b.glow * PV_ICON / 45 + 0.5)
        for _, r in ipairs({ sm.glow, sm.glowMask }) do
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", -pad, pad); r:SetPoint("BOTTOMRIGHT", pad, -pad)
        end
        sm.glowMask:SetTexture(Theme.Art[art or "featherSquare"], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        sm.glow:SetVertexColor(glow[1], glow[2], glow[3], b.glowAlpha / 100)
        sm.glow:Show()
    else
        sm.glow:Hide()
    end
    if cd then
        if sm.darkMask then sm.darkMask:SetTexture(Theme.Art[art or "featherSquare"], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE") end
        sm.dark:SetVertexColor(0, 0, 0, c.swipe and c.swipeAlpha / 100 or 0)
        local font = CW.Modules.Get("Cooldowns").FONTS[c.font] or STANDARD_TEXT_FONT
        sm.num:SetFont(font, c.size, c.outline and "OUTLINE" or "")
        sm.num:ClearAllPoints(); sm.num:SetPoint(c.anchor, sm, c.anchor, c.offsetX, c.offsetY)
        sm.num:SetTextColor(cd[1], cd[2], cd[3]); sm.num:SetText(number); sm.num:Show()
    else
        sm.dark:SetVertexColor(0, 0, 0, 0); sm.num:Hide()
    end
end

local function showStylePreview(e)
    local pv = styles.pv
    local r = CW.BarStyles.Resolve(e.style)
    local b, c = r.Buttons, r.Cooldowns
    pv.title:SetText(e.name)
    paintSample(pv.s[1], b, c, L["Normal"])
    paintSample(pv.s[2], b, c, L["Active"], b.activeColor)
    paintSample(pv.s[3], b, c, L["Equipped"], b.equippedColor)
    paintSample(pv.s[4], b, c, L["Proc"], b.procColor)
    paintSample(pv.s[5], b, c, L["Cooldown"], nil, c.minuteColor, "12")
    paintSample(pv.s[6], b, c, L["Almost ready"], nil, c.soonColor, "3")
    pv:Show()
end

local function fillStyles()
    local list = CW.BarStyles.List()
    local p = styles.p
    p:SetSize(STYLE_W + 32, 56 + #list * (STYLE_ROW + 4) + 56)
    for _, r in ipairs(styles.rows) do r:Hide() end
    for i, e in ipairs(list) do
        local r = styles.rows[i]
        if not r then
            r = CreateFrame("Frame", nil, p, "BackdropTemplate")
            r:SetSize(STYLE_W, STYLE_ROW)
            r:EnableMouse(true)
            Theme.Surface(r, "bg", "border")
            r.name = Theme.CreateFontString(r, 12, "text")
            r.name:SetPoint("LEFT", 10, 0)
            r.mark = Theme.CreateFontString(r, 11, "goldBright")
            r.mark:SetPoint("LEFT", r.name, "RIGHT", 10, 0)
            r.apply = Theme.CreatePrimaryButton(r, 80, 24, L["Apply"])
            r.apply:SetPoint("RIGHT", -6, 0)
            r.del = Theme.CreateButton(r, 80, 24, L["Delete"])
            r.del:SetPoint("RIGHT", r.apply, "LEFT", -6, 0)
            r.exp = Theme.CreateButton(r, 80, 24, L["Export..."])
            r.exp:SetPoint("RIGHT", r.del, "LEFT", -6, 0)
            for _, w in ipairs({ r, r.apply, r.del, r.exp }) do -- a child button takes the hover from the row: all three show the preview
                w:HookScript("OnEnter", function() showStylePreview(r.entry) end)
                w:HookScript("OnLeave", function() styles.pv:Hide() end)
            end
            styles.rows[i] = r
        end
        r.entry = e
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 16, -46 - (i - 1) * (STYLE_ROW + 4))
        r.name:SetText(e.name)
        local current = CW.BarStyles.Matches(e.style)
        r.mark:SetText(current and ("\226\156\147 " .. L["In use"]) or "") -- check mark (UTF-8)
        Theme.SetBorderColor(r, current and "gold" or "border")
        r.apply:SetScript("OnClick", function()
            CW.BarStyles.Apply(e.style)
            S:Refresh()
            fillStyles()
            styles.status:SetText(format(L["%s applied"], e.name))
            local stamp = e.name .. GetTime()
            styles.stamp = stamp
            if C_Timer and C_Timer.After then C_Timer.After(2.5, function() if styles.stamp == stamp then styles.status:SetText("") end end) end
        end)
        r.exp:SetScript("OnClick", function()
            styles.dim:Hide() -- the copy box sits under this panel's dimmer otherwise
            CW.ReportView.Show(e.name, CW.BarStyles.Export(e.name, e.style))
        end)
        r.del:SetShown(not e.builtin)
        r.del:SetScript("OnClick", function() CW.BarStyles.Delete(e.name); fillStyles() end)
        r:Show()
    end
end

function S.OpenStyles()
    local parent = _G.TemperedWorksSettingsFrame or f or UIParent
    if not styles then
        local dim = CreateFrame("Button", nil, parent)
        dim:SetAllPoints(parent)
        dim:SetFrameLevel(parent:GetFrameLevel() + 40)
        dim.bg = dim:CreateTexture(nil, "BACKGROUND")
        dim.bg:SetAllPoints(); dim.bg:SetTexture(Theme.WHITE); dim.bg:SetVertexColor(0, 0, 0, 0.6)
        dim:EnableMouse(true)
        dim:SetScript("OnClick", function() dim:Hide() end)
        local p = CreateFrame("Frame", nil, dim, "BackdropTemplate")
        p:SetPoint("CENTER", -110, 0)
        p:SetFrameLevel(dim:GetFrameLevel() + 2)
        p:EnableMouse(true)
        Theme.Surface(p, "bg", "gold")
        p.title = Theme.CreateFontString(p, 14, "goldBright")
        p.title:SetPoint("TOPLEFT", 16, -14)
        p.title:SetText(L["Design presets"])
        p.close = Theme.CreateButton(p, 90, 24, CLOSE or "Close")
        p.close:SetPoint("BOTTOMRIGHT", -16, 14)
        p.close:SetScript("OnClick", function() dim:Hide() end)
        p.save = Theme.CreateButton(p, 180, 24, L["Save the current look..."])
        p.save:SetPoint("BOTTOMLEFT", 16, 14)
        p.save:SetScript("OnClick", function()
            dim:Hide() -- the name prompt is a modal of its own
            CW.RouteDialogs.Prompt(parent, L["Name of the preset"], "", function(name)
                CW.BarStyles.Save(name)
                S.OpenStyles()
            end)
        end)
        p.import = Theme.CreateButton(p, 110, 24, L["Import..."])
        p.import:SetPoint("LEFT", p.save, "RIGHT", 6, 0)
        p.import:SetScript("OnClick", function()
            dim:Hide() -- the paste box is a modal of its own
            CW.ReportView.Ask(L["Import a design preset"], function(text)
                local e, err = CW.BarStyles.Import(text)
                if e then CW.BarStyles.SaveImported(e) else print("|cffd4af37TemperedWorks:|r " .. err) end
                S.OpenStyles()
            end)
        end)
        local status = Theme.CreateFontString(p, 11, "goldBright")
        status:SetPoint("BOTTOM", p, "BOTTOM", 0, 44)
        -- the hover preview, to the right of the list
        local pv = CreateFrame("Frame", nil, p, "BackdropTemplate")
        pv:SetSize(3 * PV_ICON + 2 * 30 + 32, 2 * (PV_ICON + 30) + 70)
        pv:SetPoint("TOPLEFT", p, "TOPRIGHT", 8, 0)
        Theme.Surface(pv, "bg", "border")
        pv.title = Theme.CreateFontString(pv, 13, "goldBright")
        pv.title:SetPoint("TOPLEFT", 16, -14)
        pv.s = {}
        for i = 1, 6 do
            local sm = newSample(pv)
            local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
            sm:SetPoint("TOPLEFT", 26 + col * (PV_ICON + 30), -52 - row * (PV_ICON + 34))
            pv.s[i] = sm
        end
        pv:Hide()
        styles = { dim = dim, p = p, rows = {}, status = status, pv = pv }
    end
    fillStyles()
    styles.status:SetText("")
    styles.dim:Show()
end

----------------------------------------------------------------------
-- Module option controls
----------------------------------------------------------------------
local function moduleOption(B, m, o)
    local r = B:row(o.label, o.hint, function(rw)
        local ctl
        if o.type == "check" then
            ctl = Theme.CreateCheckbox(rw, nil, function(on)
                m.db[o.key] = on
                m:Changed(o.key)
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
                m:Changed(o.key)
            end)
        elseif o.type == "texture" then
            -- a row of bar swatches (the real textures, in the module's neutral grey), the chosen one framed in gold
            ctl = CreateFrame("Frame", nil, rw)
            ctl:SetSize(224, 22)
            ctl.swatches = {}
            for i, t in ipairs(Theme.BAR_TEXTURES) do
                local sw = Theme.CreateButton(ctl, 34, 22, "")
                sw:SetPoint("LEFT", (i - 1) * 38, 0)
                sw.bar = sw:CreateTexture(nil, "ARTWORK")
                sw.bar:SetPoint("TOPLEFT", 3, -4); sw.bar:SetPoint("BOTTOMRIGHT", -3, 4)
                sw.bar:SetTexture(Theme.BarTexture(t[1]))
                sw.bar:SetVertexColor(Theme.Color("done"))
                sw.id = t[1]
                sw:SetScript("OnClick", function(self_)
                    m.db[o.key] = self_.id
                    ctl:SetValue(self_.id)
                    m:Changed(o.key)
                end)
                sw:SetScript("OnEnter", function(self_)
                    GameTooltip:SetOwner(self_, "ANCHOR_TOP"); GameTooltip:SetText(t[2]); GameTooltip:Show()
                end)
                sw:SetScript("OnLeave", function() GameTooltip:Hide() end)
                ctl.swatches[i] = sw
            end
            function ctl:SetValue(v)
                v = v or o.default or "gloss"
                for _, sw in ipairs(self.swatches) do Theme.SetBorderColor(sw, sw.id == v and "gold" or "border") end
            end
        elseif o.type == "action" then
            ctl = Theme.CreateButton(rw, 200, 24, o.button or o.label)
            function ctl:SetValue() end
            ctl:SetScript("OnClick", function() o.run() end)
        elseif o.type == "shape" then
            -- one button showing the current edge; it opens a modal with large previews of every choice
            ctl = Theme.CreateButton(rw, 220, 36, "")
            ctl.text:ClearAllPoints(); ctl.text:SetPoint("LEFT", 46, 0)
            ctl.pv = newPreview(ctl, 28)
            ctl.pv:SetPoint("LEFT", 6, 0)
            function ctl:SetValue(v)
                v = v or o.choices[1][1]
                self.value = v
                paintPreview(self.pv, o.art[v], v == "inherit")
                for _, ch in ipairs(o.choices) do if ch[1] == v then self.text:SetText(ch[2]) end end
            end
            ctl:SetScript("OnClick", function(self_)
                openShapePicker(o, self_.value, function(v)
                    m.db[o.key] = v
                    self_:SetValue(v)
                    m:Changed(o.key)
                end)
            end)
        elseif o.type == "blacklist" then
            -- a button opening a modal: ticked presets (o.items = { id, label, default }) and custom words (db[o.wordsKey])
            ctl = Theme.CreateButton(rw, 220, 26, L["Configure..."])
            function ctl:SetValue() end
            ctl:SetScript("OnClick", function() openBlacklist(m, o) end)
        elseif o.type == "sound" then
            -- one button showing the chosen sound; it opens a modal list where each sound can be played first
            ctl = Theme.CreateButton(rw, 220, 26, "")
            function ctl:SetValue(v)
                v = v or o.choices[1][1]
                self.value = v
                for _, ch in ipairs(o.choices) do if ch[1] == v then self.text:SetText(ch[2]) end end
                if v == "custom" and o.customKey and (m.db[o.customKey] or "") ~= "" then self.text:SetText(L["Custom"] .. ": " .. m.db[o.customKey]) end
            end
            ctl:SetScript("OnClick", function(self_)
                openSoundPicker(m, o, self_.value, function(v)
                    m.db[o.key] = v
                    self_:SetValue(v)
                    m:Changed(o.key)
                end)
            end)
        elseif o.type == "text" then
            -- free text (e.g. a comma-separated list), saved when the box loses focus or Enter is pressed
            ctl = Theme.CreateEditBox(rw, 220, 22)
            ctl:SetMaxLetters(500)
            function ctl:SetValue(v) self:SetText(v or "") end
            local function commit(self_)
                m.db[o.key] = self_:GetText()
                m:Changed(o.key)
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
                    m:Changed(o.key)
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
                m:Changed(o.key)
            end, o.step)
        end
        ctl:SetPoint("RIGHT", 0, 0)
        moduleOptions[#moduleOptions + 1] = { mod = m, opt = o, ctl = ctl }
        return ctl
    end, (o.type == "choice" or o.type == "shape" or o.type == "action" or o.type == "text" or o.type == "texture" or o.type == "sound" or o.type == "blacklist") and 224 or nil)
    r.opt, r.mod = o, m
    return r
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local function addPage(page)
    page.icon = PAGE_ICON[page.icon] or page.icon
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
    B:row(L["Profession colours"], L["Colour of each profession card in the hub. Click a square to change it, right-click to reset it."], function(rw)
        local box = CreateFrame("Frame", nil, rw)
        box:SetSize(12 * 26, 22)
        box:SetPoint("RIGHT", 0, 0)
        local names = { [164] = L["Blacksmithing"], [165] = L["Leatherworking"], [171] = L["Alchemy"], [185] = L["Cooking"],
            [186] = L["Mining"], [197] = L["Tailoring"], [202] = L["Engineering"], [333] = L["Enchanting"], [129] = L["First Aid"],
            [182] = L["Herbalism"], [393] = L["Skinning"], [356] = L["Fishing"] }
        local keys = { 164, 165, 171, 185, 186, 197, 202, 333, 129, 182, 393, 356 }
        local function refresh()
            if CW.HubView and CW.HubView.Refresh then CW.HubView:Refresh() end
        end
        for i, key in ipairs(keys) do
            local sw = Theme.CreateButton(box, 22, 22, "")
            sw.fill = sw:CreateTexture(nil, "OVERLAY")
            sw.fill:SetTexture(Theme.WHITE)
            sw.fill:SetPoint("TOPLEFT", 4, -4); sw.fill:SetPoint("BOTTOMRIGHT", -4, 4)
            sw:SetPoint("LEFT", (i - 1) * 26, 0)
            local function paint() local t = Theme.BannerRGB(key); sw.fill:SetVertexColor(t[1] / 255, t[2] / 255, t[3] / 255) end
            local function set(r, g, b)
                CW.db.bannerTints = CW.db.bannerTints or {}
                CW.db.bannerTints[key] = { r, g, b }
                paint(); refresh()
            end
            sw:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            sw:SetScript("OnClick", function(_, btn)
                if btn == "RightButton" then
                    if CW.db.bannerTints then CW.db.bannerTints[key] = nil end
                    paint(); refresh() return
                end
                if not ColorPickerFrame then return end
                local t = Theme.BannerRGB(key)
                local r0, g0, b0 = t[1] / 255, t[2] / 255, t[3] / 255
                local function pick() set(ColorPickerFrame:GetColorRGB()) end
                if ColorPickerFrame.SetupColorPickerAndShow then -- modern client
                    ColorPickerFrame:SetupColorPickerAndShow({ r = r0, g = g0, b = b0, swatchFunc = pick, cancelFunc = function() set(r0, g0, b0) end })
                else -- classic API
                    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = pick, function() set(r0, g0, b0) end
                    ColorPickerFrame:SetColorRGB(r0, g0, b0)
                    ColorPickerFrame:Show()
                end
            end)
            sw:SetScript("OnEnter", function(self_) GameTooltip:SetOwner(self_, "ANCHOR_TOP"); GameTooltip:SetText(names[key]); GameTooltip:Show() end)
            sw:SetScript("OnLeave", function() GameTooltip:Hide() end)
            paint()
        end
        return box
    end, 12 * 26 + 8)
    local themeRow = B:row(L["Theme"], L["Colours and artwork of the whole addon. Takes effect after /reload."], function(rw)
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
    themeRow.key = "theme"
    themeRow.onChange = function()
        for _, t in ipairs(Theme.THEMES) do if t.id == CW.db.theme then themeRow.control.text:SetText(t.title) end end
    end
    local accentRow = B:row(L["Accent colour"], L["Recolours the gold of borders, buttons and titles: the colour of a class or your own (pick Custom colour, or the square beside the list). Takes effect after /reload."], function(rw)
        local box = CreateFrame("Frame", nil, rw)
        box:SetSize(232, 22)
        box:SetPoint("RIGHT", 0, 0) -- a row control anchors itself
        local function applied() print("|cffd4af37TemperedWorks:|r " .. L["Theme changed: type /reload to apply it."]) end
        local function hexOf() return type(CW.db.accentColor) == "string" and CW.db.accentColor:match("^%x%x%x%x%x%x$") or "C88E23" end
        local function rgbOf() local h = hexOf(); return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 end
        box.swatch = Theme.CreateButton(box, 28, 22, "")
        box.swatch.fill = box.swatch:CreateTexture(nil, "OVERLAY")
        box.swatch.fill:SetTexture(Theme.WHITE)
        box.swatch.fill:SetPoint("TOPLEFT", 4, -4); box.swatch.fill:SetPoint("BOTTOMRIGHT", -4, 4)
        box.swatch:SetPoint("RIGHT", 0, 0)
        box.dropdown = Theme.CreateDropdown(box, 198, Theme.AccentChoices, function(v)
            CW.db.accent = v
            local r, g, b = Theme.ClassRGB(v) -- a class: the picker's colour becomes the class colour, so it opens from there
            if r then CW.db.accentColor = format("%02X%02X%02X", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5)) end
            box:Sync()
            applied()
        end)
        box.dropdown:SetPoint("RIGHT", box.swatch, "LEFT", -6, 0)
        function box:Sync()
            self.swatch.fill:SetVertexColor(rgbOf())
            self.dropdown:SetValue(CW.db.accent or "")
        end
        -- the game's colour picker (RGB); picking selects the custom colour
        box.swatch:SetScript("OnClick", function()
            if not ColorPickerFrame then return end
            local r0, g0, b0 = rgbOf()
            local function set(r, g, b)
                CW.db.accentColor = format("%02X%02X%02X", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
                CW.db.accent = "custom"
                box:Sync()
            end
            local function pick() set(ColorPickerFrame:GetColorRGB()) end
            if ColorPickerFrame.SetupColorPickerAndShow then -- modern client
                ColorPickerFrame:SetupColorPickerAndShow({ r = r0, g = g0, b = b0, swatchFunc = pick, cancelFunc = function() set(r0, g0, b0) end })
            else -- classic API
                ColorPickerFrame.func, ColorPickerFrame.cancelFunc = pick, function() set(r0, g0, b0) end
                ColorPickerFrame:SetColorRGB(r0, g0, b0)
                ColorPickerFrame:Show()
            end
            applied()
        end)
        box.swatch:SetScript("OnEnter", function(self_) GameTooltip:SetOwner(self_, "ANCHOR_TOP"); GameTooltip:SetText(L["Custom colour"]); GameTooltip:Show() end)
        box.swatch:SetScript("OnLeave", function() GameTooltip:Hide() end)
        box:Sync()
        return box
    end, 250)
    accentRow.key = "accent"
    accentRow.onChange = function() accentRow.control:Sync() end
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
    B:section(L["Automatic route"])
    B:check("autoLadder", L["Raise prices with the quantity"],
        L["The automatic route assumes that buying a lot of one material pushes its price up, from the number of units on the auction house at the last scan (estimate)."])
    B:check("autoNoGreen", L["Avoid green recipes"],
        L["The automatic route picks an orange or yellow recipe whenever there is one, even if it costs more."])
    B:stepper("travelGoldPerHour", L["Value of your time (gold per hour)"],
        L["Prices the trips to trainers in the automatic route (needs Shortest Path Forever). 0 shows the trips without pricing them."], 0, 500)
    B:stepper("craftGoldPerHour", L["Value of crafting time (gold per hour)"],
        L["Prices the time of each craft (its cast time) in the automatic route, so it stops choosing a recipe that needs hundreds of crafts for a tiny profit. 0 ignores the time."], 0, 500)
end

----------------------------------------------------------------------
-- Presets page: ready-made, import / export, the player's own
----------------------------------------------------------------------
--- A button that asks for a second click before running `action` (applying a preset asks for a /reload).
local function confirmButton(parent, w, label, action)
    local b = Theme.CreateButton(parent, w, 22, label)
    local armed
    b:SetScript("OnClick", function()
        if armed then armed = nil; b.text:SetText(label); action(); return end
        armed = true
        b.text:SetText(L["Click again to confirm"])
        C_Timer.After(4, function() if armed then armed = nil; b.text:SetText(label) end end)
    end)
    return b
end

local function applyPreset(data)
    if data then CW.Presets.Apply(data) end -- writes, then asks for /reload
end

local function failure(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

local function showImport()
    CW.ReportView.Ask(L["Import a preset"], function(text)
        local data, res = CW.Presets.Import(text)
        if not data then failure(res); return end
        local summary = format(L["Preset checked: %d modules, %d settings, %d positions.\nApplying it replaces them (then type /reload); the previous setup can be restored with Undo."], res.modules, res.settings, res.positions)
        if res.layout then summary = summary .. "\n" .. format(L["It carries the Edit Mode layout \"%s\"."], res.layout) end
        CW.ReportView.Show(L["Import a preset"], summary, { { label = L["Apply"], onClick = function() applyPreset(data) end } })
    end)
end

local PRESET_ROW_H = 40
local function buildPresets(_, B, page)
    B:section(L["Ready-made presets"])
    for _, def in ipairs(CW.Presets.shipped) do
        B:row(def.title, def.desc, function(rw)
            local b = confirmButton(rw, 170, L["Apply"], function()
                local data, err = CW.Presets.LoadShipped(def)
                if data then applyPreset(data) else failure(err) end
            end)
            b:SetPoint("RIGHT", 0, 0)
            return b
        end, 190)
    end
    B:section(L["Share"])
    B:row(L["Export the current setup"], L["Modules, settings, widget positions and theme as one text to copy. Nothing from your characters."], function(rw)
        local b = Theme.CreateButton(rw, 170, 22, L["Export..."])
        b:SetScript("OnClick", function() CW.ReportView.Show(L["Export the current setup"], CW.Presets.Encode(CW.Presets.Wrap(nil))) end)
        b:SetPoint("RIGHT", 0, 0)
        return b
    end, 190)
    B:row(L["Game layout (Edit Mode)"], L["A preset can carry one of your Edit Mode layouts. It is added to the game's layouts when the preset is applied; pick it there afterwards."], function(rw)
        local b = Theme.CreateButton(rw, 200, 22, "")
        b:SetScript("OnClick", function()
            local names = CW.Presets.LayoutNames()
            if #names == 0 then return end
            local cur, nextName = CW.db.presetLayout, names[1]
            for i, n in ipairs(names) do if n == cur then nextName = names[i + 1] end end -- past the last one: none
            CW.db.presetLayout = nextName
            S:RefreshPresets()
        end)
        b:SetPoint("RIGHT", 0, 0)
        page.layoutBtn = b
        return b
    end, 220)
    B:row(L["Import a preset"], L["Paste a preset text you received. It is checked first; nothing changes until you confirm."], function(rw)
        local b = Theme.CreateButton(rw, 170, 22, L["Import..."])
        b:SetScript("OnClick", showImport)
        b:SetPoint("RIGHT", 0, 0)
        return b
    end, 190)
    page.undoRow = B:row(L["Undo the last preset"], L["Puts back the setup that was there before the last preset was applied."], function(rw)
        local b = confirmButton(rw, 170, L["Undo"], function() CW.Presets.Undo() end)
        b:SetPoint("RIGHT", 0, 0)
        return b
    end, 190)
    B:section(L["My presets"])
    B:row(L["Save the current setup"], L["Type a name. A preset with the same name is replaced."], function(rw)
        local box = Theme.CreateEditBox(rw, 200, 22)
        box:SetMaxLetters(40)
        local save = Theme.CreateButton(rw, 90, 22, L["Save"])
        save:SetPoint("RIGHT", 0, 0)
        box:SetPoint("RIGHT", save, "LEFT", -8, 0)
        save:SetScript("OnClick", function()
            if CW.Presets.Save(box:GetText()) then box:SetText(""); S:RefreshPresets() end
        end)
        return save
    end, 330)
    page.listTop, page.pool = B.y, {}
    page.empty = Theme.CreateFontString(page.frame, 12, "muted")
    page.empty:SetPoint("TOPLEFT", PAD, B.y - 4)
    page.empty:SetText(L["No preset of your own yet."])
    page.onOpen = function() S:RefreshPresets() end
end

local function presetRow(page)
    local r = CreateFrame("Frame", nil, page.frame)
    r:SetHeight(PRESET_ROW_H)
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("LEFT", 0, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", -330, 0)
    r.name:SetWordWrap(false)
    r.del = confirmButton(r, 80, L["Delete"], function() CW.Presets.Delete(r.preset); S:RefreshPresets() end)
    r.del:SetPoint("RIGHT", 0, 0)
    r.exp = Theme.CreateButton(r, 90, 22, L["Export..."])
    r.exp:SetPoint("RIGHT", r.del, "LEFT", -6, 0)
    r.exp:SetScript("OnClick", function() CW.ReportView.Show(r.preset, CW.Presets.Export(r.preset)) end)
    r.apply = confirmButton(r, 110, L["Apply"], function()
        local data, err = CW.Presets.Load(r.preset)
        if data then applyPreset(data) else failure(err) end
    end)
    r.apply:SetPoint("RIGHT", r.exp, "LEFT", -6, 0)
    return r
end

function S:RefreshPresets()
    local page = pageById.presets
    if not (page and page.pool) then return end
    local names, y = CW.Presets.Names(), page.listTop
    for i, name in ipairs(names) do
        local r = page.pool[i] or presetRow(page)
        page.pool[i] = r
        r.preset = name
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, y)
        r:SetPoint("TOPRIGHT", -PAD, y)
        local p = CW.db.presets[name]
        r.name:SetText(name .. ((p and p.data and p.data.editmode) and ("  |cff8a8a8a" .. L["(+ Edit Mode layout)"] .. "|r") or ""))
        r:Show()
        y = y - PRESET_ROW_H
    end
    for i = #names + 1, #page.pool do page.pool[i]:Hide() end
    page.empty:SetShown(#names == 0)
    page.undoRow:SetAlpha(CW.Presets.HasBackup() and 1 or 0.4)
    if page.layoutBtn then
        local has = #CW.Presets.LayoutNames() > 0
        page.layoutBtn.text:SetText(CW.db.presetLayout or (has and L["None"] or L["Not available"]))
    end
    page.frame.contentHeight = -y + PAD + (#names == 0 and 24 or 0)
    page.frame:SetHeight(page.frame.contentHeight)
    if self.scroll and self.pageId == "presets" then self.updateThumb() end
end

--- Layout page: behaviour switches, then one row per registered element (HUD widgets and attached windows), rebuilt on opening
--- because modules create their widgets when they are enabled.
local LAYOUT_ROW_H = 40
local function buildLayout(_, B, page)
    B:section(L["Behaviour"])
    B:check("hudLockCombat", L["Lock widgets in combat"], L["Widgets and windows cannot be dragged while you are in combat."])
    B:row(L["Reset every position"], L["Puts every widget and window back to its default place."], function(rw)
        local b = Theme.CreateButton(rw, 150, 22, L["Reset all"])
        b:SetScript("OnClick", function() CW.HUD.ResetAll(); S:RefreshLayout() end)
        b:SetPoint("RIGHT", 0, 0)
        return b
    end)
    B:section(L["Positions"])
    page.listTop, page.pool = B.y, {}
    page.empty = Theme.CreateFontString(page.frame, 12, "muted")
    page.empty:SetPoint("TOPLEFT", PAD, B.y - 4)
    page.empty:SetText(L["No widget yet: turn on a module that has one."])
    page.onOpen = function() S:RefreshLayout() end
end

local function layoutRow(page)
    local r = CreateFrame("Frame", nil, page.frame)
    r:SetHeight(LAYOUT_ROW_H)
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("LEFT", 0, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", -300, 0)
    r.name:SetWordWrap(false)
    r.reset = Theme.CreateButton(r, 90, 22, L["Reset"])
    r.reset:SetPoint("RIGHT", 0, 0)
    r.reset:SetScript("OnClick", function() if r.e then CW.HUD.Reset(r.e.name); S:RefreshLayout() end end)
    r.scale = Theme.CreateStepper(r, 50, 200, function(n) if r.e and r.e.frame.overlay then CW.HUD.SetScale(r.e.frame, n / 100) end end, 5)
    r.scale:SetPoint("RIGHT", r.reset, "LEFT", -12, 0)
    return r
end

--- Fill the Layout page with the elements registered right now.
function S:RefreshLayout()
    local page = pageById.layout
    if not (page and page.pool) then return end
    local list, y = CW.HUD.List(), page.listTop
    for i, e in ipairs(list) do
        local r = page.pool[i] or layoutRow(page)
        page.pool[i] = r
        r.e = e
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", PAD, y)
        r:SetPoint("TOPRIGHT", -PAD, y)
        r.name:SetText(e.label .. (e.window and ("  |cff8a8a8a" .. L["(window)"] .. "|r") or ""))
        local scalable = e.frame.overlay ~= nil -- fixed elements (the info bar) are placed and sized by their module
        r.scale:SetShown(scalable)
        r.reset:SetShown(not e.fixed)
        if scalable then r.scale:SetValue(math.floor((e.frame:GetScale() or 1) * 100 + 0.5)) end
        r:Show()
        y = y - LAYOUT_ROW_H
    end
    for i = #list + 1, #page.pool do page.pool[i]:Hide() end
    page.empty:SetShown(#list == 0)
    page.frame.contentHeight = -y + PAD + (#list == 0 and 24 or 0)
    page.frame:SetHeight(page.frame.contentHeight)
    if self.scroll and self.pageId == "layout" then self.updateThumb() end
end

--- Page of a module. `sub` (an entry of the module's `subpages`: { title, icon, desc, groups = {option groups}, extra = bool })
--- builds a sub-page; without it, the module's main page (switch + every option group no sub-page claims).
function S.SetModule(m, on)
    CW.Modules.SetEnabled(m.name, on)
    if CW.MainFrame.UpdateNav then CW.MainFrame:UpdateNav() end
    m:Changed()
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
        -- a sub-page's `extra` may be its own function (several editors in one module); `true` uses the module's `def.extra`
        local extraFn = sub and (type(sub.extra) == "function" and sub.extra or m.def.extra)
        if sub and sub.extraFirst and extraFn then
            B.pinTo = sub.pinned and page or nil -- `pinned = true` on the sub-page: the block stays above the scroll
            extraFn(B, m)
            B.pinTo = nil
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
        if sub and sub.extra and not sub.extraFirst and extraFn then extraFn(B, m) end
        page.optionRows = {}
        for i = first, #B.rows do
            local r = B.rows[i]
            page.optionRows[#page.optionRows + 1] = r
            if r.opt and r.opt.basic then page.hasBasic = true end -- Simple mode keeps only these on this page
        end
    end
end

----------------------------------------------------------------------
-- Navigation
----------------------------------------------------------------------
local function buildPage(self, p)
    local B = newBuilder(p.frame)
    p.build(self, B, p)
    B:finish()
    p.builder, p.rows = B, B.rows
end

----------------------------------------------------------------------
-- Modified-from-default, Simple / Advanced, reset
----------------------------------------------------------------------
local function deepEq(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not deepEq(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = deepCopy(x) end
    return t
end

--- has, default value of the setting a row edits (rows that edit nothing, like the module switch, have none).
local function defaultOf(r)
    if r.opt then
        local d = r.mod.def.defaults and r.mod.def.defaults[r.opt.key]
        return d ~= nil, d
    end
    if r.key then
        local d = CW.DEFAULTS and CW.DEFAULTS[r.key]
        return d ~= nil, d
    end
    return false
end

local function rowModified(r)
    local has, d = defaultOf(r)
    if not has then return false end
    local v
    if r.opt then v = r.mod.db and r.mod.db[r.opt.key] else v = CW.db and CW.db[r.key] end
    return v ~= nil and not deepEq(v, d)
end
S.RowModified = rowModified

local function isSimple() return CW.db and CW.db.settingsMode == "simple" end

--- Hide the rows Simple mode or the "modified" filter leaves out, count the modified ones, stack the page again.
local function applyPage(p)
    if not (p.builder and p.rows) then return end
    local simple, only, n = isSimple() and p.hasBasic, S.modifiedOnly, 0
    for _, r in ipairs(p.rows) do
        local mod = rowModified(r)
        if mod then n = n + 1 end
        r.hiddenBySimple = simple and r.opt and not r.opt.basic or false
        r.hidden = r.hiddenBySimple or (only and not mod) or false
    end
    p.modifiedCount = n
    if not p.lazy then p.builder:relayout() end -- hand-placed pages keep their layout
end

function S:ApplyFilters()
    for _, p in ipairs(pages) do applyPage(p) end
    local cur = pageById[self.pageId]
    if cur and self.scroll then
        cur.frame:SetHeight(cur.frame.contentHeight or 1)
        self.updateThumb()
    end
    self:UpdateBar()
end

function S:SetMode(simple)
    CW.db.settingsMode = simple and "simple" or "advanced"
    self:ApplyFilters()
end

local function resetOption(m, o)
    local d = m.def.defaults and m.def.defaults[o.key]
    if d ~= nil then m.db[o.key] = deepCopy(d) end
end

--- Put the settings of a page back to their defaults: the options of a module page, the settings of a core page, or (on a
--- module's main page when it has sub-pages) every option of the module. Nothing else the module stores is touched.
function S:ResetPage(page)
    if not page then return end
    local touched, core = {}, false
    if page.module and not page.parent and #(page.module.def.subpages or {}) > 0 then
        for _, o in ipairs(page.module.def.options or {}) do resetOption(page.module, o) end
        touched[page.module] = true
    else
        for _, r in ipairs(page.rows or {}) do
            local has, d = defaultOf(r)
            if has and r.opt then resetOption(r.mod, r.opt); touched[r.mod] = true
            elseif has then
                CW.db[r.key] = deepCopy(d); core = true
                if r.onChange then pcall(r.onChange, d) end
            end
        end
    end
    for m in pairs(touched) do pcall(m.Changed, m) end
    if core then refreshAll() end
    self:Refresh()
    self:ApplyFilters()
end

----------------------------------------------------------------------
-- Search: every setting row of every page, by label, hint, section, page and module name
----------------------------------------------------------------------
local FOLD = { ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["î"] = "i", ["ï"] = "i",
    ["ô"] = "o", ["û"] = "u", ["ù"] = "u", ["ç"] = "c", ["œ"] = "oe",
    ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["À"] = "a", ["Â"] = "a", ["Î"] = "i", ["Ô"] = "o", ["Û"] = "u", ["Ç"] = "c", ["Œ"] = "oe" } -- lower() leaves UTF-8 capitals alone
local function fold(t)
    t = (t or ""):lower()
    for k, v in pairs(FOLD) do t = t:gsub(k, v) end
    return t
end
S.Fold = fold

local index
local function buildIndex(self)
    for _, p in ipairs(pages) do -- pages built on first opening are built now, so none hides a setting
        if p.pending then
            p.pending = nil
            local ok, err = pcall(buildPage, self, p)
            if not ok then CW.Errors.Record("Settings", err, "search") end
        end
    end
    index = {}
    for _, p in ipairs(pages) do
        for _, r in ipairs(p.rows or {}) do
            if r.label and not r.label:find("^%s*$") then
                index[#index + 1] = { page = p, row = r, hay = fold(table.concat({ r.label, r.hintText or "", r.section or "", p.title or "", groupTitle[p.group] or "",
                    p.module and p.module.title or "" }, " ")) }
            end
        end
    end
    self:ApplyFilters()
end

--- Rows matching every word of `text`, in page order (at most `limit`).
function S:Search(text, limit)
    if not index then buildIndex(self) end
    local words = {}
    for w in fold(text):gmatch("%S+") do words[#words + 1] = w end
    local out = {}
    if #words == 0 then return out end
    for _, e in ipairs(index) do
        local ok = true
        for _, w in ipairs(words) do if not e.hay:find(w, 1, true) then ok = false break end end
        if ok then
            out[#out + 1] = e
            if #out >= (limit or 30) then break end
        end
    end
    return out
end

--- Open the page of a row, scroll to it and flash it.
function S:GoTo(page, row)
    if row.hiddenBySimple then self:SetMode(false) end -- the setting exists in Advanced mode only
    if S.modifiedOnly and row.hidden then S.modifiedOnly = false; self:ApplyFilters() end
    self:OpenPage(page.id)
    local _, _, _, _, y = row:GetPoint(1)
    if y then self.scroll:SetVerticalScroll(math.max(0, math.min(math.max(0, (page.frame.contentHeight or 0) - self.scroll:GetHeight()), -y - 30))) end
    self.updateThumb()
    if self.flash then
        self.flash:ClearAllPoints()
        self.flash:SetAllPoints(row)
        self.flash:SetParent(row)
        self.flash:Show()
        local tag = (self.flashTag or 0) + 1
        self.flashTag = tag
        C_Timer.After(2, function() if self.flashTag == tag then self.flash:Hide() end end)
    end
end

function S:ShowResults(text)
    local res = self.results
    local list = (text and #text >= 2) and self:Search(text, 100) or {}
    res:SetShown(text ~= nil and #text >= 2)
    -- only the rows that fit inside the panel: the rest is announced, the search is to be narrowed
    local fit = math.max(1, math.min(#res.rows, math.floor(((res:GetHeight() or 0) - 40) / RESULT_STEP)))
    for i, b in ipairs(res.rows) do
        local e = i <= fit and list[i] or nil
        b:SetShown(e ~= nil)
        if e then
            b.entry = e
            b.name:SetText(e.row.label)
            local where = e.page.parent and (e.page.module.title .. " > " .. e.page.title) or e.page.title
            if groupTitle[e.page.group] and e.page.module then where = groupTitle[e.page.group] .. " > " .. where end
            if e.row.section and e.row.section ~= where then where = where .. " > " .. e.row.section end
            b.where:SetText(where)
        end
    end
    res.empty:SetShown(text ~= nil and #text >= 2 and #list == 0)
    res.more:SetShown(#list > fit)
    if #list > fit then res.more:SetText(format(L["%d more: type more words to narrow the search."], #list - fit)) end
end

function S:OpenPage(id)
    local page = pageById[id] or pages[1]
    if not page or not self.scroll then return end
    self.pageId = page.id
    if page.builder and page.stale and page.stale() then -- its data changed since it was built (a scale added in Pawn): build it anew
        page.frame:Hide()
        if page.pinFrame then page.pinFrame:Hide(); page.pinFrame, page.pinH = nil, nil end
        page.frame = CreateFrame("Frame", nil, self.scroll)
        page.frame:SetSize(1, 1)
        page.builder, page.rows, page.pending, index = nil, nil, true, nil
    end
    if page.pending then -- built on first opening, once the addons it reads from (Pawn) have filled their data
        page.pending = nil
        buildPage(self, page)
        self:Refresh()
    end
    for _, p in ipairs(pages) do
        p.frame:SetShown(p == page)
        if p.pinFrame then p.pinFrame:SetShown(p == page) end
    end
    self.pin:SetHeight(page.pinH or 1)
    self.pin:SetShown(page.pinH and true or false)
    self.scroll:SetPoint("TOPLEFT", self.bar, "BOTTOMLEFT", 0, -(page.pinH or 0)) -- same anchor point: replaces the previous one
    applyPage(page)
    if page.onOpen then page.onOpen() end
    for pid, b in pairs(navButtons) do b:SetActive(pid == page.id) end
    if self.nav then self:LayoutNav() end
    self.title:SetText(page.title)
    self.desc:SetText(page.desc or "")
    self.scroll:SetScrollChild(page.frame)
    page.frame:SetWidth(math.max(1, self.scroll:GetWidth() or 1))
    page.frame:SetHeight(page.frame.contentHeight or 1)
    self.scroll:SetVerticalScroll(0)
    self.updateThumb()
    if self.results then self.results:Hide(); self.search:SetText("") end
    self:UpdateBar()
end

local navLabels, navHeads = {}, {}

local function foldTable() CW.db.settingsFold = CW.db.settingsFold or {}; return CW.db.settingsFold end
-- Folded unless the player opened it; only the Addon group starts open.
local function isFolded(g) local v = foldTable()[g]; if v == nil then return g ~= "addon" end return v end

--- Group header text: "+" while the group is folded, "-" while open.
local function headText(g, open) navLabels[g]:SetText(CW.Upper((open and "- " or "+ ") .. groupTitle[g])) end

local function buildNav(self, nav)
    self.nav = nav
    nav = self.navList
    for _, p in ipairs(pages) do
        local g = p.group
        if g and not navLabels[g] then
            navLabels[g] = Theme.CreateSectionLabel(nav, groupTitle[g])
            local hb = CreateFrame("Button", nil, nav) -- the whole header folds / unfolds the group
            hb:SetSize(NAV_W - 12, 20)
            hb:SetPoint("LEFT", navLabels[g], "LEFT", -4, 0)
            hb:SetScript("OnClick", function() local t = foldTable(); t[g] = not isFolded(g); S:LayoutNav() end)
            navHeads[g] = hb
        end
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
    local shown = {} -- a folded group stays open while it holds the current page
    for g in pairs(navLabels) do shown[g] = not isFolded(g) or (cur and cur.group == g) or false end
    for _, p in ipairs(pages) do
        local b = navButtons[p.id]
        if p.group ~= lastGroup then -- header first: a folded group still shows it
            lastGroup = p.group
            if p.group then
                y = y - 8
                navLabels[p.group]:ClearAllPoints()
                navLabels[p.group]:SetPoint("TOPLEFT", 14, y)
                headText(p.group, shown[p.group])
                y = y - 22
            end
        end
        if (p.parent and not open[p.parent]) or (p.group and not shown[p.group]) then
            b:Hide()
        else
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
    Theme.SmoothScroll(navScroll, navList, 40)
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

    -- tool bar: search, Simple / Advanced, modified filter, reset
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", head, "BOTTOMRIGHT", 0, 0)
    bar:SetHeight(BAR_H)
    self.bar = bar
    local search = Theme.CreateEditBox(bar, 190, 24)
    search:SetPoint("LEFT", PAD, 0)
    search:SetMaxLetters(60)
    search.ph = Theme.CreateFontString(search, 11, "muted")
    search.ph:SetPoint("LEFT", 8, 0)
    search.ph:SetText(L["Search the settings..."])
    search:SetScript("OnTextChanged", function(e)
        e.ph:SetShown(e:GetText() == "")
        S:ShowResults(e:GetText())
    end)
    search:SetScript("OnEscapePressed", function(e) e:SetText(""); e:ClearFocus() end)
    self.search = search
    local reset = Theme.CreateButton(bar, 150, 24, "")
    reset:SetPoint("RIGHT", -PAD, 0)
    local armed
    reset:SetScript("OnClick", function()
        local page = pageById[S.pageId]
        if not armed then -- two clicks: the first only asks
            armed = true
            reset.text:SetText(L["Click again to confirm"])
            C_Timer.After(4, function() if armed then armed = nil; S:UpdateBar() end end)
            return
        end
        armed = nil
        S:ResetPage(page)
    end)
    self.resetBtn = reset
    local modBtn = Theme.CreateButton(bar, 120, 24, "")
    modBtn:SetPoint("RIGHT", reset, "LEFT", -8, 0)
    modBtn:SetScript("OnClick", function() S.modifiedOnly = not S.modifiedOnly; S:ApplyFilters() end)
    self.modBtn = modBtn
    local modeBtn = Theme.CreateButton(bar, 120, 24, "")
    modeBtn:SetPoint("RIGHT", modBtn, "LEFT", -8, 0)
    modeBtn:SetScript("OnClick", function() S:SetMode(not isSimple()) end)
    self.modeBtn = modeBtn
    function self:UpdateBar()
        armed = nil
        local page = pageById[self.pageId]
        modeBtn.text:SetText(isSimple() and L["Mode: Simple"] or L["Mode: Advanced"])
        local n = page and page.modifiedCount or 0
        modBtn.text:SetText(S.modifiedOnly and format(L["Modified only (%d)"], n) or format(L["Modified: %d"], n))
        modBtn.text:SetTextColor(Theme.Color(S.modifiedOnly and "goldBright" or "text"))
        local hasSettings = page and page.rows and #page.rows > 0 and page.resettable ~= false
        reset:SetShown(hasSettings and true or false)
        local whole = page and page.module and not page.parent and #(page.module.def.subpages or {}) > 0
        reset.text:SetText(whole and L["Reset this module"] or L["Reset this page"])
    end

    -- scrollable page area
    local scroll = CreateFrame("ScrollFrame", nil, f)
    local pin = CreateFrame("Frame", nil, f) -- a preview pinned above the scrolling page (height 0 when the page has none)
    pin:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 0)
    pin:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    pin:SetHeight(1) -- never 0: a zero-size frame has no rectangle
    pin:Hide()
    S.pin, self.pin = pin, pin
    scroll:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 0) -- moved below the pinned preview by OpenPage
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
    Theme.SmoothWheel(scroll, function() return scroll:GetVerticalScroll() end, function(v) scroll:SetVerticalScroll(v) end,
        function() local c = curFrame(); return math.max(0, (c and c:GetHeight() or 0) - scroll:GetHeight()) end, 48, 0.5)
    self.updateThumb = updateThumb

    -- search results: a list laid over the page area; a click opens the page at the setting
    local res = CreateFrame("Frame", nil, f, "BackdropTemplate")
    res:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
    res:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 0, 0)
    res:SetFrameLevel(scroll:GetFrameLevel() + 20)
    Theme.Surface(res, "bg", "bg")
    res:EnableMouse(true)
    res:Hide()
    res.rows = {}
    for i = 1, 12 do
        local b = CreateFrame("Button", nil, res)
        b:SetHeight(44)
        b:SetPoint("TOPLEFT", PAD, -8 - (i - 1) * RESULT_STEP)
        b:SetPoint("TOPRIGHT", -PAD, -8 - (i - 1) * RESULT_STEP)
        b.name = Theme.CreateFontString(b, 13, "text")
        b.name:SetPoint("TOPLEFT", 8, -6)
        b.name:SetPoint("RIGHT", b, "RIGHT", -8, 0)
        b.name:SetWordWrap(false)
        b.where = Theme.CreateFontString(b, 11, "muted")
        b.where:SetPoint("TOPLEFT", b.name, "BOTTOMLEFT", 0, -4)
        b.where:SetPoint("RIGHT", b, "RIGHT", -8, 0)
        b.where:SetWordWrap(false)
        b.hl = b:CreateTexture(nil, "BACKGROUND")
        b.hl:SetAllPoints()
        b.hl:SetTexture(Theme.WHITE)
        b.hl:SetVertexColor(Theme.Color("goldDim"))
        b.hl:Hide()
        b:SetScript("OnEnter", function(x) x.hl:Show() end)
        b:SetScript("OnLeave", function(x) x.hl:Hide() end)
        b:SetScript("OnClick", function(x) if x.entry then S:GoTo(x.entry.page, x.entry.row) end end)
        res.rows[i] = b
    end
    res:SetClipsChildren(true)
    res.more = Theme.CreateFontString(res, 11, "muted")
    res.more:SetPoint("BOTTOMLEFT", PAD, 10)
    res.more:Hide()
    res.empty = Theme.CreateFontString(res, 12, "muted")
    res.empty:SetPoint("TOPLEFT", PAD, -16)
    res.empty:SetText(L["No setting matches."])
    self.results = res
    local flash = CreateFrame("Frame", nil, f, "BackdropTemplate")
    Theme.ApplyBackdrop(flash, "goldDim", "gold")
    flash:Hide()
    self.flash = flash

    -- page list: core pages first, then one per module
    pages, pageById, navButtons = {}, {}, {}
    addPage({ id = "general", group = "addon", title = L["General"], icon = "gear", build = buildGeneral,
        desc = L["Crafting window, minimap button and window appearance."] })
    addPage({ id = "prices", group = "addon", title = L["Prices"], icon = "coin_gold", build = buildPrices,
        desc = L["Auction house cut and how profit is shown (needs Auctionator)."] })
    addPage({ id = "routes", group = "addon", title = L["Routes"], icon = "pin", build = buildRoutes,
        desc = L["How leveling routes estimate crafts, materials and costs."] })
    addPage({ id = "presets", group = "addon", title = L["Presets"], icon = "star", build = buildPresets, lazy = true, resettable = false,
        desc = L["Save, share and restore your whole setup: modules, settings, widget positions and theme."] })
    addPage({ id = "layout", group = "addon", title = L["Layout"], icon = "list", build = buildLayout, lazy = true,
        desc = L["Every movable widget and window: scale and reset. Drag them while the game's Edit Mode is open."] })
    local sorted = {} -- `order` in a module's definition puts it first in its group (default 100, then load order)
    for i, m in ipairs(CW.Modules.List()) do if not m.def.parent then sorted[#sorted + 1] = { m = m, i = i } end end -- children live on their parent's page
    table.sort(sorted, function(x, y)
        local ox, oy = x.m.def.order or 100, y.m.def.order or 100
        if ox ~= oy then return ox < oy end
        return x.i < y.i
    end)
    for i, e in ipairs(sorted) do sorted[i] = e.m end
    for _, g in ipairs(S.GROUPS) do for _, m in ipairs(sorted) do
        local cat = groupTitle[m.def.category] and m.def.category or "other"
        if cat == g[1] and g[1] ~= "addon" then
            local main = { id = "mod:" .. m.name, title = m.title, icon = MODULE_ICON[m.name] or m.def.icon or "star", group = cat,
                module = m, desc = m.desc, build = buildModule(m) }
            addPage(main)
            for i, sp in ipairs(m.def.subpages or {}) do -- a module can split its settings into sub-pages under its entry
                addPage({ id = main.id .. ":" .. i, title = sp.title, icon = sp.icon or "list", group = cat, parent = main.id,
                    module = m, desc = sp.desc, lazy = sp.extra, stale = sp.stale, build = buildModule(m, sp) })
            end
        end
    end end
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
        elseif mo.opt.type == "color" or mo.opt.type == "text" or mo.opt.type == "texture" or mo.opt.type == "shape" or mo.opt.type == "sound" or mo.opt.type == "blacklist" then mo.ctl:SetValue(v)
        else mo.ctl:SetValue(v or mo.opt.min) end
    end
    for key, c in pairs(controls) do
        if key == "hudEditing" then
            c:SetChecked(CW.HUD.editing)
        elseif c.GetChecked then
            local v = CW.db[key]
            if key == "replaceBlizzard" or key == "listProfit" or key == "showMinimap" or key == "hudLockCombat" then v = v ~= false end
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
