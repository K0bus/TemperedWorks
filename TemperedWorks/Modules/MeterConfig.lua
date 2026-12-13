local ADDON_NAME, CW = ...
local L = CW.L

-- Meter settings window: the list of meter windows on the left (add, duplicate, delete), every setting of the selected
-- window on the right (content, modes, size, columns, bars, text, background). Changes apply live; the selected window
-- stays visible while this is open, even if its mode or visibility would hide it.
local Theme = CW.Theme
local P = CW.Meter
local C = {}
CW.MeterConfig = C

local CreateFrame, format, max = CreateFrame, string.format, math.max
local f, selected
local LEFT_W, ROW_H = 180, 28

function C.Previewing(id)
    return f and f:IsShown() and selected == id or false
end

local function cfg() return selected and P:GetWindow(selected) end

local function apply()
    local w = cfg()
    if not w then return end
    if CW.MeterWindow then CW.MeterWindow.Apply(w); CW.MeterWindow.UpdateAll() end
    C.RefreshList()
end

----------------------------------------------------------------------
-- Option rows
----------------------------------------------------------------------
-- Each option: { label, type, key | get/set, ... }; `when(w)` hides it when it does not apply.
local function colorPick(current, set)
    if not ColorPickerFrame then return end
    local c = current or { 1, 1, 1 }
    local function pick() set({ ColorPickerFrame:GetColorRGB() }) end
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({ r = c[1], g = c[2], b = c[3], swatchFunc = pick, cancelFunc = function() set({ c[1], c[2], c[3] }) end })
    else
        ColorPickerFrame.func, ColorPickerFrame.cancelFunc = pick, function() set({ c[1], c[2], c[3] }) end
        ColorPickerFrame:SetColorRGB(c[1], c[2], c[3])
        ColorPickerFrame:Show()
    end
end

local function metricChoices()
    local out = {}
    for _, m in ipairs(P.AvailableMetrics()) do out[#out + 1] = { m.key, m.label } end
    return out
end

local function scopeChoices()
    local out = {}
    for _, s in ipairs(P.SCOPES) do out[#out + 1] = { s[1], s[2] } end
    local w = cfg()
    if w and type(w.scope) == "number" then out[#out + 1] = { w.scope, P.ScopeLabel(w.scope) } end
    return out
end

local function fontChoices()
    local out = { { "default", L["Game font"] } }
    for _, c in ipairs(Theme.FontChoices and Theme.FontChoices() or {}) do out[#out + 1] = c end
    return out
end

local function textureChoices()
    local out = {}
    for _, t in ipairs(Theme.BAR_TEXTURES) do out[#out + 1] = { t[1], t[2] } end
    return out
end

local OPTIONS = {
    { section = L["Content"] },
    { label = L["Name"], type = "text", key = "name", hint = L["Empty = the metric's name."] },
    { label = L["Display"], type = "choice", key = "style", choices = function() return { { "bars", L["Ranked bars"] }, { "personal", L["Personal summary"] } } end },
    { label = L["Metric"], type = "choice", key = "metric", choices = metricChoices, when = function(w) return w.style == "bars" end },
    { label = L["Fights"], type = "choice", key = "scope", choices = scopeChoices,
      hint = L["Current fight, everything since the last reset, or every fight of the instance you are in."] },
    { label = L["Summary lines"], type = "metrics", key = "personal", when = function(w) return w.style == "personal" end },

    { section = L["When to show it"] },
    { label = L["Solo"], type = "mode", mode = "solo" },
    { label = L["Group"], type = "mode", mode = "party" },
    { label = L["Raid"], type = "mode", mode = "raid" },
    { label = L["Visibility"], type = "choice", key = "vis", choices = function() return CW.MeterWindow.VIS end },

    { section = L["Size and position"] },
    { label = L["Width"], type = "number", key = "w", min = 120, max = 900, step = 10 },
    { label = L["Height"], type = "number", key = "h", min = 50, max = 1000, step = 10 },
    { label = L["Scale (%)"], type = "number", min = 50, max = 200, step = 5,
      get = function(w) return math.floor((w.scale or 1) * 100 + 0.5) end, set = function(w, v) w.scale = v / 100 end },
    { label = L["Lock the window"], type = "check", key = "locked", hint = L["Locked: no moving or resizing (Edit Mode still moves it)."] },

    { section = L["Rows"] },
    { label = L["Row height"], type = "number", key = "rowH", min = 10, max = 40 },
    { label = L["Row spacing"], type = "number", key = "spacing", min = 0, max = 10 },
    { label = L["Show the rank"], type = "check", key = "showRank", when = function(w) return w.style == "bars" end },
    { label = L["Show the spec or class icon"], type = "check", key = "showIcon", when = function(w) return w.style == "bars" end },
    { label = L["Show the amount"], type = "check", key = "showTotal", when = function(w) return w.style == "bars" end },
    { label = L["Show the per-second rate"], type = "check", key = "showRate", when = function(w) return w.style == "bars" end },
    { label = L["Show the percentage"], type = "check", key = "showPct", when = function(w) return w.style == "bars" end,
      hint = L["Only out of combat: the game hides the numbers from addons during a fight."] },
    { label = L["Always show my row"], type = "check", key = "pinMe", when = function(w) return w.style == "bars" end,
      hint = L["When you are below the visible rows, your row replaces the last one."] },
    { label = L["Numbers"], type = "choice", key = "numFmt", choices = function() return { { "short", L["Short (12.3K)"] }, { "full", L["Full (12 345)"] } } end },

    { section = L["Bars"], when = function(w) return w.style == "bars" end },
    { label = L["Bar texture"], type = "choice", key = "texture", choices = textureChoices, when = function(w) return w.style == "bars" end },
    { label = L["Bar colour"], type = "choice", key = "colorBy", when = function(w) return w.style == "bars" end,
      choices = function() return { { "class", L["Class colour"] }, { "metric", L["Metric colour"] }, { "custom", L["Custom colour"] } } end },
    { label = L["Custom colour"], type = "color", key = "barColor", when = function(w) return w.style == "bars" and w.colorBy == "custom" end },
    { label = L["Bar opacity (%)"], type = "number", min = 10, max = 100, step = 5, when = function(w) return w.style == "bars" end,
      get = function(w) return math.floor((w.barAlpha or 0.85) * 100 + 0.5) end, set = function(w, v) w.barAlpha = v / 100 end },
    { label = L["Class-coloured names"], type = "check", key = "nameClassColor", when = function(w) return w.style == "bars" end },

    { section = L["Text"] },
    { label = L["Font"], type = "choice", key = "font", choices = fontChoices },
    { label = L["Font size"], type = "number", key = "fontSize", min = 7, max = 20 },
    { label = L["Outline"], type = "check", key = "outline" },

    { section = L["Window"] },
    { label = L["Background colour"], type = "color", key = "bgColor" },
    { label = L["Background opacity (%)"], type = "number", min = 0, max = 100, step = 5,
      get = function(w) return math.floor((w.bgAlpha or 0.75) * 100 + 0.5) end, set = function(w, v) w.bgAlpha = v / 100 end },
    { label = L["Border"], type = "check", key = "border" },
    { label = L["Title bar"], type = "check", key = "header", hint = L["Hidden: right-click the window for its menu."] },
    { label = L["Footer (total, duration)"], type = "check", key = "footer" },
}
C.OPTIONS = OPTIONS

local function getv(o, w)
    if o.get then return o.get(w) end
    return w[o.key]
end
local function setv(o, w, v)
    if o.set then o.set(w, v) else w[o.key] = v end
    apply()
    if o.type == "choice" and (o.key == "style" or o.key == "colorBy") then C.Refresh() end
end

local function metricsEditor(parent)
    -- one checkbox per metric, in two columns
    local box = CreateFrame("Frame", nil, parent)
    box.cbs = {}
    local list = P.AvailableMetrics()
    for i, m in ipairs(list) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local cb = Theme.CreateCheckbox(box, nil, function(on)
            local w = cfg()
            if not w then return end
            local out = {}
            for _, mm in ipairs(list) do
                local keep = false
                for _, k in ipairs(w.personal) do if k == mm.key then keep = true end end
                if mm.key == m.key then keep = on end
                if keep then out[#out + 1] = mm.key end
            end
            w.personal = out
            apply()
        end)
        cb:SetPoint("TOPLEFT", col * 170, -row * 22)
        cb.text = Theme.CreateFontString(box, 11, "text")
        cb.text:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        cb.text:SetText(m.label)
        cb.key = m.key
        box.cbs[#box.cbs + 1] = cb
    end
    box:SetSize(340, math.ceil(#list / 2) * 22)
    function box:SetValue(v)
        for _, cb in ipairs(self.cbs) do
            local on = false
            for _, k in ipairs(v or {}) do if k == cb.key then on = true end end
            cb:SetChecked(on)
        end
    end
    return box
end

local function buildControl(parent, o)
    local ctl
    if o.type == "check" then
        ctl = Theme.CreateCheckbox(parent, nil, function(on) local w = cfg(); if w then setv(o, w, on) end end)
    elseif o.type == "mode" then
        ctl = Theme.CreateCheckbox(parent, nil, function(on) local w = cfg(); if w then w.modes[o.mode] = on; apply() end end)
        function ctl:SetValue(_, w) self:SetChecked(w.modes[o.mode]) end
    elseif o.type == "choice" then
        ctl = Theme.CreateDropdown(parent, 200, o.choices, function(v) local w = cfg(); if w then setv(o, w, v) end end)
    elseif o.type == "number" then
        ctl = Theme.CreateStepper(parent, o.min, o.max, function(n) local w = cfg(); if w then setv(o, w, n) end end, o.step)
    elseif o.type == "text" then
        ctl = Theme.CreateEditBox(parent, 200, 22)
        ctl:SetMaxLetters(40)
        local function commit(self_) local w = cfg(); if w and self_.loaded then setv(o, w, self_:GetText()) end end
        ctl:HookScript("OnEditFocusLost", commit)
        ctl:HookScript("OnEnterPressed", commit)
        function ctl:SetValue(v) self.loaded = false; self:SetText(v or ""); self.loaded = true end
    elseif o.type == "color" then
        ctl = Theme.CreateButton(parent, 60, 22, "")
        ctl.swatch = ctl:CreateTexture(nil, "OVERLAY")
        ctl.swatch:SetTexture(Theme.WHITE)
        ctl.swatch:SetPoint("TOPLEFT", 3, -3); ctl.swatch:SetPoint("BOTTOMRIGHT", -3, 3)
        function ctl:SetValue(v) v = v or { 1, 1, 1 }; self.swatch:SetVertexColor(v[1], v[2], v[3]) end
        ctl:SetScript("OnClick", function(self_)
            local w = cfg()
            if not w then return end
            colorPick(getv(o, w), function(c) setv(o, w, c); self_:SetValue(c) end)
        end)
    elseif o.type == "metrics" then
        ctl = metricsEditor(parent)
    end
    if ctl.SetChecked and not ctl.SetValue then function ctl:SetValue(v) self:SetChecked(v) end end
    return ctl
end

local function buildOptions(content)
    local rows = {}
    for _, o in ipairs(OPTIONS) do
        local r = CreateFrame("Frame", nil, content)
        r.opt = o
        if o.section then
            r:SetHeight(30)
            r.label = Theme.CreateTitle(r, 13, "goldBright")
            r.label:SetPoint("BOTTOMLEFT", 0, 6)
            r.label:SetText(o.section)
            r.line = Theme.CreateDivider(r, "border")
            r.line:SetPoint("BOTTOMLEFT", 0, 2); r.line:SetPoint("BOTTOMRIGHT", 0, 2)
        else
            r.label = Theme.CreateFontString(r, 12, "text")
            r.label:SetPoint("TOPLEFT", 4, -6)
            r.label:SetText(o.label)
            r.ctl = buildControl(r, o)
            if o.type == "metrics" then
                r.ctl:SetPoint("TOPLEFT", 4, -26)
                r:SetHeight(30 + r.ctl:GetHeight())
            else
                r.ctl:SetPoint("TOPRIGHT", -4, -3)
                r:SetHeight(ROW_H)
                r.label:SetPoint("RIGHT", r.ctl, "LEFT", -8, 0)
                r.label:SetWordWrap(false)
            end
            if o.hint then
                r:EnableMouse(true)
                r:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText(o.label, 1, 0.82, 0)
                    GameTooltip:AddLine(o.hint, 0.9, 0.9, 0.9, true); GameTooltip:Show()
                end)
                r:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
        end
        rows[#rows + 1] = r
    end
    return rows
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local function build()
    f = CreateFrame("Frame", "TemperedWorksMeterConfig", UIParent, "BackdropTemplate")
    f:SetSize(640, 560)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "border") end
    Theme.CloseOnEscape(f)
    f:SetScript("OnHide", function() if CW.MeterWindow then CW.MeterWindow.UpdateAll() end end)

    f.title = Theme.CreateTitle(f, 18, "goldBright")
    f.title:SetPoint("TOPLEFT", 18, -16)
    f.title:SetText(L["Damage meter windows"])
    f.close = Theme.CreateIconButton(f, 22, "x", L["Close"])
    f.close:SetPoint("TOPRIGHT", -12, -12)
    f.close:SetScript("OnClick", function() f:Hide() end)
    f.note = Theme.CreateFontString(f, 11, "muted")
    f.note:SetPoint("TOPLEFT", 18, -42)
    f.note:SetPoint("TOPRIGHT", -18, -42)
    f.note:SetText(L["Right-click a meter for its quick menu. Edit Mode (or /tw hud) moves every window at once."])

    -- left: windows
    local left = CreateFrame("Frame", nil, f, "BackdropTemplate")
    left:SetPoint("TOPLEFT", 16, -64)
    left:SetPoint("BOTTOMLEFT", 16, 54)
    left:SetWidth(LEFT_W)
    Theme.Surface(left, "bgRow", "border")
    f.left = left
    f.items = {}

    local add = Theme.CreatePrimaryButton(f, LEFT_W, 24, L["New window"])
    add:SetPoint("BOTTOMLEFT", 16, 24)
    add:SetScript("OnClick", function() local w = P:AddWindow(); selected = w.id; apply(); C.Refresh() end)
    local dup = Theme.CreateButton(f, 110, 24, L["Duplicate"])
    dup:SetPoint("BOTTOMLEFT", 16 + LEFT_W + 12, 24)
    dup:SetScript("OnClick", function() local w = cfg(); if w then local n = P:AddWindow(w); selected = n.id; apply(); C.Refresh() end end)
    local del = Theme.CreateButton(f, 110, 24, L["Delete"])
    del:SetPoint("LEFT", dup, "RIGHT", 8, 0)
    del:SetScript("OnClick", function()
        local w = cfg()
        if not w then return end
        P:RemoveWindow(w.id)
        selected = P.db.windows[1] and P.db.windows[1].id
        if CW.MeterWindow then CW.MeterWindow.UpdateAll() end
        C.Refresh()
    end)
    f.del = del
    local recap = Theme.CreateButton(f, 120, 24, L["Combat recap"])
    recap:SetPoint("BOTTOMRIGHT", -16, 24)
    recap:SetScript("OnClick", function() if CW.MeterRecap then CW.MeterRecap.Open() end end)

    -- right: options of the selected window
    local scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", left, "TOPRIGHT", 12, 0)
    scroll:SetPoint("BOTTOMRIGHT", -24, 54)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(400, 10)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(self, w) content:SetWidth(w) end)
    Theme.SmoothScroll(scroll, content, 60)
    f.scroll, f.content = scroll, content
    f.rows = buildOptions(content)
    f.empty = Theme.CreateFontString(f, 12, "muted")
    f.empty:SetPoint("TOPLEFT", scroll, "TOPLEFT", 4, -8)
    f.empty:SetText(L["No meter window. Click New window to add one."])
end

local function listItem(i)
    local b = f.items[i]
    if b then return b end
    b = CreateFrame("Button", nil, f.left)
    b:SetHeight(36)
    b:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 38)
    b:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * 38)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints(); b.hl:SetTexture(Theme.WHITE)
    b.hl:SetVertexColor(Theme.Color("goldDim"))
    b.name = Theme.CreateFontString(b, 12, "text")
    b.name:SetPoint("TOPLEFT", 8, -5); b.name:SetPoint("TOPRIGHT", -6, -5)
    b.name:SetWordWrap(false)
    b.sub = Theme.CreateFontString(b, 10, "muted")
    b.sub:SetPoint("BOTTOMLEFT", 8, 5); b.sub:SetPoint("BOTTOMRIGHT", -6, 5)
    b.sub:SetWordWrap(false)
    b:SetScript("OnClick", function(self) selected = self.id; C.Refresh(); if CW.MeterWindow then CW.MeterWindow.UpdateAll() end end)
    b:SetScript("OnEnter", function(self) if self.id ~= selected then self.hl:Show() end end)
    b:SetScript("OnLeave", function(self) self.hl:SetShown(self.id == selected) end)
    f.items[i] = b
    return b
end

local MODE_SHORT = { solo = L["Solo"], party = L["Group"], raid = L["Raid"] }

function C.RefreshList()
    if not (f and f:IsShown()) then return end
    local list = P.db.windows or {}
    for i, w in ipairs(list) do
        local b = listItem(i)
        b.id = w.id
        b.name:SetText(CW.MeterWindow.Title(w))
        b.name:SetTextColor(Theme.Color(w.id == selected and "goldBright" or "text"))
        local modes = {}
        for _, mo in ipairs(P.MODES) do if w.modes[mo[1]] then modes[#modes + 1] = MODE_SHORT[mo[1]] end end
        b.sub:SetText((#modes > 0 and table.concat(modes, ", ") or L["never shown"]) .. "  ·  " .. P.ScopeLabel(w.scope))
        b.hl:SetShown(w.id == selected)
        b:Show()
    end
    for i = #list + 1, #f.items do f.items[i]:Hide() end
end

function C.Refresh()
    if not (f and f:IsShown()) then return end
    if not cfg() then selected = P.db.windows and P.db.windows[1] and P.db.windows[1].id end
    C.RefreshList()
    local w = cfg()
    f.empty:SetShown(w == nil)
    f.del:SetEnabled(w ~= nil)
    local y = 0
    for _, r in ipairs(f.rows) do
        local o = r.opt
        local show = w ~= nil and (not o.when or o.when(w))
        r:SetShown(show)
        if show then
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -y)
            r:SetPoint("TOPRIGHT", -4, -y)
            y = y + r:GetHeight()
            if r.ctl then r.ctl:SetValue(o.type == "mode" and nil or getv(o, w), w) end
        end
    end
    f.content:SetHeight(max(10, y + 10))
end

function C.Open(id)
    if not P.enabled then
        if CW.Modules.SetEnabled then CW.Modules.SetEnabled("Meter", true) end
    end
    if not f then build() end
    if id then selected = id end
    f:Show()
    f:Raise()
    C.Refresh()
    if CW.MeterWindow then CW.MeterWindow.UpdateAll() end
end

function C.Close() if f then f:Hide() end end
function C.IsShown() return f and f:IsShown() or false end
