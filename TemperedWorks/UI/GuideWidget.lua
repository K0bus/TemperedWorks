local ADDON_NAME, CW = ...
local L = CW.L

-- GuideWidget: the HUD widget every step-by-step guide shares (profession guide, dungeon guide, the ones to come). It owns the look
-- and the interactions: title, the icon of the step, its text and hint, previous / skip / step list / map pin / stop buttons, a
-- popup list of the steps, dragging, the transparent background, and the combat rule (a widget holding a secure button is
-- protected: nothing is shown, hidden or resized in combat, it is redone when combat ends).
-- It knows nothing of quests or professions: a guide gives it callbacks (see GW.Create) and keeps its own engine (steps, progress).
local Theme = CW.Theme
local format, ipairs = string.format, ipairs
local GW = {}
CW.GuideWidget = GW

local BTN_H = 22

--- Small square button carrying one of our icons (`double`: two chevrons side by side, `flip`: pointing left).
function GW.IconButton(parent, icon, tip, onClick, double, flip)
    local b = Theme.CreateButton(parent, 26, BTN_H)
    b.icons = {}
    for k = 1, double and 2 or 1 do
        local t = Theme.CreateIcon(b, icon, double and 12 or 14, "text")
        t:SetPoint("CENTER", double and (k == 1 and -3.5 or 3.5) or 0, 0)
        if flip then t:SetRotation(math.pi) end
        b.icons[k] = t
    end
    b:SetScript("OnClick", onClick)
    b:HookScript("OnEnter", function(self)
        for _, t in ipairs(self.icons) do t:SetVertexColor(Theme.Color("goldBright")) end
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(tip); GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function(self)
        for _, t in ipairs(self.icons) do t:SetVertexColor(Theme.Color("text")) end
        GameTooltip:Hide()
        if self.bare and not self.skin then self:SetBackdropBorderColor(0, 0, 0, 0) end -- Theme's leave script put the border back
    end)
    return b
end

--- Create the widget of guide module `mod`. `o`:
---   id, label, x, y, width      HUD name, its label while editing, default place (TOPLEFT offsets), width (280)
---   iconSize                    side of the step icon (32)
---   steps() -> list | nil       the running guide's steps (nil: no guide, the widget hides)
---   index() -> number           the current step
---   title(i, n) -> text         the title line
---   describe(step) -> text      the step's text (colour escapes allowed)
---   hint(step) -> text, colour  the line under it (colour = a Theme palette key), optional
---   icon(step) -> { tex, tint = palette key | nil, glyph = icon name | nil, crop = bool }   what the icon slot shows (crop: trim the
---                                 border of an item / spell icon)
---   listIcon(step) -> texture | nil   an icon for each row of the step list
---   canMap(step) -> bool        whether the map pin shows (default: always)
---   onMove(delta), onJump(i), onMap(), onStop()   the buttons' actions
---   onTextClick()               a click on the text (when there is no secure card)
---   card = { click(), tip() -> text | nil }   a secure button over the card (the module sets its attributes on `w.act`)
---   extra = { { key, icon, tip, secure = bool, onClick } }   more buttons next to the pin; w.extra[key] = { btn, act }
---   after(step)                 end of every refresh (the module applies its macros and shows its extra buttons)
---   finished                    text when every step is done
--- Returns w: w.box, w.act, w.extra, w:Refresh(), w:ToggleList(), w:ApplyLook(), w:RefreshList().
function GW.Create(mod, o)
    local w = { o = o, extra = {} }
    local ICON = o.iconSize or 32
    local box = CW.HUD.Create(o.id, { w = o.width or 280, h = 100, point = "TOPLEFT", x = o.x or 20, y = o.y or -240, label = o.label })
    w.box = box
    box.title = Theme.CreateFontString(box, 11, "gold")
    box.title:SetPoint("TOPLEFT", 8, -6); box.title:SetPoint("TOPRIGHT", -8, -6)
    box.title:SetJustifyH("LEFT"); box.title:SetWordWrap(false)

    -- the icon slot: no border or fill (it sits on the panel, or on nothing when transparent); the step kind as a small corner glyph
    box.iconFrame = CreateFrame("Frame", nil, box)
    box.iconFrame:SetSize(ICON, ICON)
    box.iconTex = box.iconFrame:CreateTexture(nil, "ARTWORK")
    box.iconTex:SetAllPoints()
    box.glyph = box.iconFrame:CreateTexture(nil, "OVERLAY")
    box.glyph:SetSize(14, 14)
    box.glyph:SetPoint("BOTTOMRIGHT", 4, -4)
    box.iconFrame:SetPoint("TOPLEFT", box.title, "BOTTOMLEFT", 0, -6)

    box.step = Theme.CreateFontString(box, 12, "text")
    box.step:SetPoint("TOPLEFT", box.iconFrame, "TOPRIGHT", 8, -2); box.step:SetPoint("RIGHT", box, "RIGHT", -8, 0)
    box.step:SetJustifyH("LEFT"); box.step:SetWordWrap(true)
    box.hint = Theme.CreateFontString(box, 10, "muted")
    box.hint:SetPoint("TOPLEFT", box.step, "BOTTOMLEFT", 0, -2)
    box.hint:SetJustifyH("LEFT")

    -- buttons: previous / skip / list on the left; stop, pin and the extras on the right
    box.back = GW.IconButton(box, "chevron_right", L["Previous step"], function() o.onMove(-1) end, true, true)
    box.back:SetPoint("BOTTOMLEFT", 8, 6)
    box.skip = GW.IconButton(box, "chevron_right", L["Skip this step"], function() o.onMove(1) end, true)
    box.skip:SetPoint("BOTTOMLEFT", 38, 6)
    box.list = GW.IconButton(box, "list", L["Steps of the guide"], function() w:ToggleList() end)
    box.list:SetPoint("BOTTOMLEFT", 68, 6)
    box.list:HookScript("OnEnter", function() -- the next steps under the tooltip: a preview without opening the list
        local steps = o.steps()
        if not steps then return end
        local i = o.index() or 1
        GameTooltip:AddLine(" ")
        for k = i, math.min(#steps, i + 3) do
            local cur = k == i
            GameTooltip:AddLine(format("%d. %s", k, o.describe(steps[k])), cur and 1 or 0.7, cur and 0.82 or 0.7, cur and 0 or 0.7, true)
        end
        GameTooltip:Show()
    end)
    box.stop = GW.IconButton(box, "cross", L["Stop the guide"], function() o.onStop() end)
    box.stop:SetPoint("BOTTOMRIGHT", -8, 6)
    box.map = GW.IconButton(box, "pin", L["Mark on the map"], function() o.onMap() end)
    box.map:SetPoint("BOTTOMRIGHT", -38, 6)
    w.buttons = { box.back, box.skip, box.list, box.map, box.stop }

    -- free dragging outside the layout edit mode (which has its own overlay), unless locked in the options
    local function dragStart()
        if mod.db.lock or CW.HUD.editing or not CW.HUD.CanMove(box) then return end
        box:StartMoving()
    end
    local function dragStop() box:StopMovingOrSizing(); CW.HUD.SavePosition(box) end
    box:EnableMouse(true)
    box:RegisterForDrag("LeftButton")
    box:SetScript("OnDragStart", dragStart)
    box:SetScript("OnDragStop", dragStop)

    -- extra buttons: a plain icon button, with a secure button over it when the action needs one (a macro)
    local rx = -68
    for _, e in ipairs(o.extra or {}) do
        local item = {}
        item.btn = GW.IconButton(box, e.icon, e.tip, e.onClick or function() end)
        item.btn:SetPoint("BOTTOMRIGHT", rx, 6)
        rx = rx - 30
        if e.secure then
            local act = CreateFrame("Button", nil, box, "SecureActionButtonTemplate")
            act:SetAllPoints(item.btn)
            act:SetFrameLevel(item.btn:GetFrameLevel() + 5)
            act:RegisterForClicks("AnyUp", "AnyDown") -- the secure action fires on key down when ActionButtonUseKeyDown is on
            act:SetScript("OnEnter", function()
                for _, t in ipairs(item.btn.icons) do t:SetVertexColor(Theme.Color("goldBright")) end
                GameTooltip:SetOwner(act, "ANCHOR_TOP"); GameTooltip:SetText(e.tip); GameTooltip:Show()
            end)
            act:SetScript("OnLeave", function() for _, t in ipairs(item.btn.icons) do t:SetVertexColor(Theme.Color("text")) end; GameTooltip:Hide() end)
            item.act = act
            item.setShown = function(on) item.btn:SetShown(on); act:SetShown(on) end
        else
            item.setShown = function(on) item.btn:SetShown(on) end
        end
        item.setShown(false)
        w.extra[e.key] = item
        w.buttons[#w.buttons + 1] = item.btn
    end

    if o.card then
        -- The card is the step's button: a click does what the step asks. A secure button, so that a click can also cast a spell or
        -- target an NPC (macros), which an addon cannot do by itself; the macros are set out of combat by the module.
        local act = CreateFrame("Button", nil, box, "SecureActionButtonTemplate")
        act:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -22)
        act:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, BTN_H + 12)
        act:RegisterForClicks("AnyUp", "AnyDown")
        act:RegisterForDrag("LeftButton")
        act:SetScript("OnDragStart", dragStart)
        act:SetScript("OnDragStop", dragStop)
        act:HookScript("OnClick", function(_, _, down) if not down then o.card.click() end end) -- Lua part once, on release
        act:SetScript("OnEnter", function(self)
            local text = o.card.tip()
            if not text then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(text, 1, 0.82, 0, 1, true)
            GameTooltip:Show()
        end)
        act:SetScript("OnLeave", function() GameTooltip:Hide() end)
        w.act = act
    elseif o.onTextClick then
        local click = CreateFrame("Button", nil, box)
        click:SetPoint("TOPLEFT", box.step, "TOPLEFT", -2, 2)
        click:SetPoint("BOTTOMRIGHT", box.hint, "BOTTOMRIGHT", 2, -2)
        click:SetPoint("RIGHT", box, "RIGHT", -6, 0)
        click:SetScript("OnClick", o.onTextClick)
        click:SetScript("OnEnter", function(self)
            box.step:SetTextColor(Theme.Color("goldBright"))
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Click to mark this step on the map."]); GameTooltip:Show()
        end)
        click:SetScript("OnLeave", function() box.step:SetTextColor(Theme.Color("text")); GameTooltip:Hide() end)
        click:RegisterForDrag("LeftButton")
        click:SetScript("OnDragStart", dragStart)
        click:SetScript("OnDragStop", dragStop)
    end

    -- combat: redone when it ends
    mod:On("PLAYER_REGEN_ENABLED", function() if w.pending then w.pending = nil; w:Refresh() end end)
    return w
end

--- Panel on or off (the module's `background` option, on by default): off = transparent. The buttons lose their own background too,
--- keeping the icons and a hover highlight, and the texts get a shadow.
function GW.ApplyLook(w, mod)
    local box = w.box
    local on = mod.db.background ~= false
    CW.HUD.SetBackground(box, on)
    for _, b in ipairs(w.buttons) do
        b.bare = not on
        if b.skin then b.skin:SetShown(on)
        else
            b:SetBackdropColor(Theme.Color("bgRow")); b:SetBackdropBorderColor(Theme.Color("border"))
            if not on then b:SetBackdropColor(0, 0, 0, 0); b:SetBackdropBorderColor(0, 0, 0, 0) end
        end
    end
    for _, fs in ipairs({ box.title, box.step, box.hint }) do
        fs:SetShadowColor(0, 0, 0, on and 0 or 1)
        fs:SetShadowOffset(on and 0 or 1, on and 0 or -1)
    end
end

--- Redraw from the guide's callbacks.
function GW.Refresh(w)
    local o, box = w.o, w.box
    local steps = o.steps()
    if not steps then box:SetShown(CW.HUD.editing and true or false); return end
    -- the widget may hold secure buttons, which protects it: no show / hide / resize in combat (redone when it ends)
    if InCombatLockdown and InCombatLockdown() then w.pending = true; return end
    local i = o.index() or 1
    box.title:SetText(o.title(math.min(i, #steps), #steps))
    local step = steps[i]
    local ICON = o.iconSize or 32
    if step then
        box.step:SetText(o.describe(step))
        local line, colour = nil, nil
        if o.hint then line, colour = o.hint(step) end
        box.hint:SetText(line or "")
        box.hint:SetTextColor(Theme.Color(Theme.Palette[colour] and colour or "muted")) -- an unknown key must never break the refresh
        local ic = o.icon(step) or {}
        box.iconTex:SetTexture(ic.tex)
        if ic.crop then box.iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92) else box.iconTex:SetTexCoord(0, 1, 0, 1) end
        if ic.tint then box.iconTex:SetVertexColor(Theme.Color(ic.tint)) else box.iconTex:SetVertexColor(1, 1, 1) end
        if ic.glyph then box.glyph:SetTexture(Theme.IconPath(ic.glyph)); box.glyph:SetVertexColor(Theme.Color("gold")); box.glyph:Show() else box.glyph:Hide() end
    else
        box.step:SetText(o.finished or L["Guide finished."]); box.hint:SetText("")
        box.iconTex:SetTexture(Theme.IconPath("check")); box.iconTex:SetTexCoord(0, 1, 0, 1); box.iconTex:SetVertexColor(Theme.Color("done"))
        box.glyph:Hide()
    end
    local showMap = true
    if o.canMap then showMap = step ~= nil and o.canMap(step) and true or false end
    box.map:SetShown(showMap)
    local sh = math.max(ICON, (box.step:GetStringHeight() or 14) + 2 + (box.hint:GetStringHeight() or 10))
    box:SetHeight(6 + 14 + 6 + sh + 8 + BTN_H + 6)
    box:Show()
    if o.after then o.after(step) end
    w:RefreshList()
end

----------------------------------------------------------------------
-- Step list: every step, the current one lit; a click jumps to it
----------------------------------------------------------------------
local function createListRow(parent, w)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.check = Theme.CreateIcon(r, "check", 12, "done")
    r.check:SetPoint("RIGHT", -6, 0)
    r.text = Theme.CreateFontString(r, 11, "text")
    if w.o.listIcon then
        r.icon = Theme.CreateIconFrame(r, 20)
        r.icon:SetPoint("LEFT", 4, 0)
        r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    else
        r.text:SetPoint("LEFT", 6, 0)
    end
    r.text:SetPoint("RIGHT", r.check, "LEFT", -4, 0)
    r.text:SetWordWrap(false)
    r.text:SetJustifyH("LEFT")
    r:SetScript("OnClick", function(self) if self.index then w.o.onJump(self.index) end end)
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "bgRow") end)
    return r
end

local function bindListRow(r, step, index, w)
    local cur = w.o.index() or 1
    r.index = index
    if r.icon then r.icon.tex:SetTexture(w.o.listIcon(step)) end
    r.text:SetText(format("%d. %s", index, w.o.describe(step)))
    r.text:SetTextColor(Theme.Color(index == cur and "goldBright" or index < cur and "muted" or "text"))
    r.check:SetShown(index < cur)
    r:SetBackdropColor(Theme.Color(index == cur and "goldDim" or "bgRow"))
end

function GW.RefreshList(w)
    local lf = w.listFrame
    if not (lf and lf:IsShown()) then return end
    local steps = w.o.steps() or {}
    lf.list:SetItems(steps)
    lf.list:Refresh()
    lf.title:SetText(format(L["Guide steps (%d)"], #steps))
end

function GW.ToggleList(w)
    if not w.listFrame then
        local name = "TemperedWorks" .. w.o.id .. "Steps"
        local lf = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
        lf:SetSize(360, 320)
        lf:SetFrameStrata("DIALOG")
        Theme.Surface(lf, "bg", "border")
        lf.title = Theme.CreateFontString(lf, 12, "goldBright")
        lf.title:SetPoint("TOPLEFT", 10, -9)
        local close = Theme.CreateIconButton(lf, 20, "x", L["Close"], "common-icon-redx")
        close:SetPoint("TOPRIGHT", -6, -6)
        close:SetScript("OnClick", function() lf:Hide() end)
        lf.list = CW.VirtualList.Create(lf, 26, function(parent) return createListRow(parent, w) end, function(r, step, index) bindListRow(r, step, index, w) end)
        lf.list.frame:SetPoint("TOPLEFT", 8, -32)
        lf.list.frame:SetPoint("BOTTOMRIGHT", -8, 8)
        tinsert(UISpecialFrames, name)
        lf:Hide()
        w.listFrame = lf
    end
    local lf = w.listFrame
    if lf:IsShown() then lf:Hide(); return end
    lf:ClearAllPoints()
    lf:SetPoint("TOPLEFT", w.box, "BOTTOMLEFT", 0, -4)
    lf:Show()
    w:RefreshList()
    lf.list:ScrollTo(math.max(1, (w.o.index() or 1) - 2))
end

-- method style: w:Refresh() ... (functions above take the widget first)
local METHODS = { Refresh = GW.Refresh, RefreshList = GW.RefreshList, ToggleList = GW.ToggleList }
local create = GW.Create
function GW.Create(mod, o)
    local w = create(mod, o)
    for k, f in pairs(METHODS) do w[k] = f end
    w.ApplyLook = function(self) GW.ApplyLook(self, mod) end
    return w
end
