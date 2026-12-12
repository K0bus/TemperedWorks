local ADDON_NAME, CW = ...
local L = CW.L

-- Movable on-screen widgets for modules. Positions persist (TemperedWorksDB.hud). While HUD editing is on
-- (/tw hud), every widget shows a gold overlay and can be dragged; otherwise widgets ignore the mouse.
local Theme = CW.Theme
local HUD = {}
CW.HUD = HUD

local CreateFrame, UIParent = CreateFrame, UIParent

local frames = {}
HUD.frames = frames
HUD.editing = false

local function savePosition(f)
    if not (CW.db and CW.db.hud) then return end
    local point, _, relPoint, x, y = f:GetPoint()
    local l, t = f:GetLeft(), f:GetTop()
    if f.hudTop and l and t then point, relPoint, x, y = "TOPLEFT", "BOTTOMLEFT", l, t end -- top anchor: a taller widget grows downward
    CW.db.hud[f.hudName] = { point = point, relPoint = relPoint, x = x, y = y, scale = f:GetScale() }
end

local function restorePosition(f)
    if not HUD.CanMove(f) then return end -- the game refuses to move a protected frame in combat
    local p = CW.db and CW.db.hud and CW.db.hud[f.hudName]
    -- a saved entry without a usable anchor (old/imported/corrupt data) would make SetPoint throw: use the default instead
    if type(p) ~= "table" or type(p.point) ~= "string" or type(p.x) ~= "number" or type(p.y) ~= "number" then p = f.hudDefault end
    if p.scale then f:SetScale(p.scale) end -- offsets are in the widget's own scale: it comes first
    f:ClearAllPoints()
    f:SetPoint(p.point, UIParent, p.relPoint or p.point, p.x, p.y)
end

--- Pure: scale a widget gets when its bottom-right corner is dragged to `cursorX` (UIParent units), its left edge at `left`
--- (UIParent units) and its unscaled width `width`; clamped to min..max and rounded to 5 %.
function HUD.ScaleFromCursor(cursorX, left, width, min, max)
    local s = (cursorX - left) / width
    s = math.max(min, math.min(max, s))
    return math.floor(s * 20 + 0.5) / 20
end

--- Pure: how far a widget (left `l`, right `r`, top `t`, in its own units, scale `s`) sticks out of a `sw` x `sh` screen, as the shift
--- to apply in screen units (positive x = move left, positive y = move down), 0 when it fits.
function HUD.ClampShift(l, r, t, s, sw, sh)
    local dx = 0
    if l * s < 0 then dx = l * s elseif r * s > sw then dx = r * s - sw end
    local dy = t * s > sh and t * s - sh or 0
    return dx, dy
end

--- Pull a widget back inside the screen when a size or scale change pushed it out, and remember where it went.
function HUD.Clamp(f)
    local l, r, t = f:GetLeft(), f:GetRight(), f:GetTop()
    if not (l and r and t) then return end
    local s = f:GetScale() or 1
    local dx, dy = HUD.ClampShift(l, r, t, s, UIParent:GetWidth(), UIParent:GetHeight())
    if dx == 0 and dy == 0 then return end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (l * s - dx) / s, (t * s - dy) / s)
    savePosition(f)
end

--- Scale a widget keeping its top-left corner where it is (its offsets are in its own scale), and remember it.
function HUD.SetScale(f, s)
    local cur = f:GetScale() or 1
    if not s or math.abs(cur - s) < 0.001 then return end
    local l, t = f:GetLeft(), f:GetTop()
    f:SetScale(s)
    if l and t then
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l * cur / s, t * cur / s)
    end
    savePosition(f)
end

HUD.SavePosition = savePosition

--- Combat rule for every movable element: protected frames cannot be moved by addons in combat, and by default (setting
--- "Lock widgets in combat") nothing is dragged while you fight.
function HUD.CanMove(f)
    if not (InCombatLockdown and InCombatLockdown()) then return true end
    if f.IsProtected and f:IsProtected() then return false end
    return CW.db and CW.db.hudLockCombat == false
end

--- Register an existing frame (a window with its own look, like the bag window) in the layout: its position is stored with
--- the widgets', listed in Settings > Layout and reset with them. opts: label, point/relPoint/x/y (default place).
--- Dragging stays the frame's own: call HUD.SavePosition(frame) when it stops, and test HUD.CanMove(frame) when it starts.
function HUD.Attach(f, name, opts)
    opts = opts or {}
    if frames[name] == f then return f end
    f.hudName, f.hudLabel, f.hudWindow = name, opts.label or name, true
    f.hudDefault = { point = opts.point or "CENTER", relPoint = opts.relPoint, x = opts.x or 0, y = opts.y or 0 }
    frames[name] = f
    restorePosition(f)
    return f
end

--- Every registered element, sorted by label: { name, label, frame, window (own drag), fixed (placed by its module) }.
function HUD.List()
    local out = {}
    for name, f in pairs(frames) do
        out[#out + 1] = { name = name, label = f.hudLabel or name, frame = f, window = f.hudWindow, fixed = not f.overlay and not f.hudWindow }
    end
    table.sort(out, function(a, b) return a.label == b.label and a.name < b.name or a.label < b.label end)
    return out
end

--- Back to the default place for every element a module does not place itself.
function HUD.ResetAll()
    for name, f in pairs(frames) do
        if f.overlay or f.hudWindow then HUD.Reset(name) end
    end
end

--- Create (or return) the widget `name`. opts: w, h, point/relPoint/x/y (default position), label (shown while
--- editing), panel (false = no background). Returns a plain frame to fill with your own content.
function HUD.Create(name, opts)
    if frames[name] then return frames[name] end
    opts = opts or {}
    local f = CreateFrame("Frame", "TemperedWorksHUD" .. name, UIParent, "BackdropTemplate")
    f.hudName = name
    f.hudLabel = opts.label or name
    f.hudTop = opts.top
    f.hudResize = opts.resize
    f.hudScalable = opts.resize and true or false
    f.hudDefault = { point = opts.point or "CENTER", relPoint = opts.relPoint, x = opts.x or 0, y = opts.y or 0 }
    f:SetSize(opts.w or 160, opts.h or 40)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    if opts.panel ~= false then
        if Theme.CanSlice() then
            f:SetBackdrop(nil)
            f.fill = Theme.Slice(f, Theme.Art.hudBg, 12, "BACKGROUND", -6)       -- background only: HUD.SetOpacity fades this
            f.edge = Theme.Slice(f, Theme.Art.hudBorder, 12, "BACKGROUND", -5)  -- border stays solid
        else
            Theme.ApplyBackdrop(f, "bgRow", "border")
        end
    end

    -- opts.fixed: placed by its own module (e.g. the info bar), so no drag overlay
    if not opts.fixed then
        local ov = CreateFrame("Frame", nil, f, "BackdropTemplate")
        ov:SetAllPoints()
        ov:SetFrameLevel(f:GetFrameLevel() + 20)
        Theme.ApplyBackdrop(ov, "goldDim", "gold")
        ov:EnableMouse(true)
        ov:RegisterForDrag("LeftButton")
        ov:SetScript("OnDragStart", function() if HUD.CanMove(f) then f:StartMoving() end end)
        ov:SetScript("OnMouseDown", function() HUD.Select(f) end)
        ov:SetScript("OnDragStop", function() f:StopMovingOrSizing(); HUD.SnapFrame(f); savePosition(f); HUD.RefreshInspector() end)
        ov.text = Theme.CreateFontString(ov, 11, "goldBright")
        ov.text:SetPoint("CENTER")
        ov.text:SetText(opts.label or name)
        ov:Hide()
        if opts.resize then -- a corner grip while editing: drag it to scale the widget (opts.resize = { min, max, onChange(scale) })
            local r = opts.resize
            local g = CreateFrame("Button", nil, ov, "BackdropTemplate")
            g:SetSize(14, 14)
            g:SetPoint("BOTTOMRIGHT", 0, 0)
            Theme.ApplyBackdrop(g, "goldBright", "gold")
            g:SetScript("OnMouseDown", function()
                local s0 = f:GetScale() or 1
                local L, T = (f:GetLeft() or 0) * s0, (f:GetTop() or 0) * s0
                g:SetScript("OnUpdate", function()
                    local cx = GetCursorPosition() / UIParent:GetEffectiveScale()
                    local s = HUD.ScaleFromCursor(cx, L, f:GetWidth(), r.min or 0.5, r.max or 2)
                    if s ~= f:GetScale() then
                        f:SetScale(s)
                        f:ClearAllPoints()
                        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", L / s, T / s)
                    end
                end)
            end)
            g:SetScript("OnMouseUp", function()
                g:SetScript("OnUpdate", nil)
                savePosition(f)
                if r.onChange then r.onChange(f:GetScale()) end
            end)
            ov.grip = g
        end
        f.overlay = ov
        ov:SetShown(HUD.editing)
    end

    frames[name] = f
    restorePosition(f)
    return f
end

function HUD.Get(name) return frames[name] end

--- Outline the real UI element(s) a settings control talks about: a pulsing gold frame with a name tag around the bounding
--- box of `frames` (nothing shown when none is visible). HUD.Highlight(nil) clears it. Returns whether something is shown.
local outlines = {}
local function outline(n)
    local o = outlines[n]
    if o then return o end
    o = CreateFrame("Frame", nil, UIParent)
    o:SetFrameStrata("FULLSCREEN_DIALOG")
    o.fill = o:CreateTexture(nil, "BACKGROUND")
    o.fill:SetAllPoints()
    o.fill:SetColorTexture(Theme.Color("gold"))
    o.fill:SetAlpha(0.16)
    o.edges = {}
    for i = 1, 4 do
        local e = o:CreateTexture(nil, "OVERLAY")
        e:SetColorTexture(Theme.Color("goldBright"))
        o.edges[i] = e
    end
    local e = o.edges
    e[1]:SetPoint("TOPLEFT"); e[1]:SetPoint("TOPRIGHT"); e[1]:SetHeight(2)
    e[2]:SetPoint("BOTTOMLEFT"); e[2]:SetPoint("BOTTOMRIGHT"); e[2]:SetHeight(2)
    e[3]:SetPoint("TOPLEFT"); e[3]:SetPoint("BOTTOMLEFT"); e[3]:SetWidth(2)
    e[4]:SetPoint("TOPRIGHT"); e[4]:SetPoint("BOTTOMRIGHT"); e[4]:SetWidth(2)
    o.tagBg = o:CreateTexture(nil, "ARTWORK")
    o.tagBg:SetColorTexture(Theme.Color("bg"))
    o.tagBg:SetAlpha(0.85)
    o.tag = Theme.CreateFontString(o, 11, "goldBright", "OVERLAY")
    o.tag:SetPoint("TOPLEFT", 6, -5)
    o.tagBg:SetPoint("TOPLEFT", 2, -2)
    o.tagBg:SetPoint("BOTTOMRIGHT", o.tag, "BOTTOMRIGHT", 4, -3)
    o:SetScript("OnUpdate", function(self) self:SetAlpha(0.75 + 0.25 * math.sin((GetTime and GetTime() or 0) * 5)) end)
    outlines[n] = o
    return o
end

local function place(o, frames, label)
    local l, b, r, t
    if frames and CW.Skin then l, b, r, t = CW.Skin.Bounds(frames) end
    if not l then o:Hide(); return false end
    o:ClearAllPoints()
    o:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l - 4, b - 4)
    o:SetSize(math.max(8, r - l + 8), math.max(8, t - b + 8))
    o.tag:SetText(label or "")
    o.tagBg:SetShown(label ~= nil and label ~= "")
    o:Show()
    return true
end

local function hideFrom(n) for i = n, #outlines do outlines[i]:Hide() end end

function HUD.Highlight(frames, label)
    local shown = frames and place(outline(1), frames, label) or false
    hideFrom(2)
    if not shown and outlines[1] then outlines[1]:Hide() end
    return shown
end

--- One outline per element: items = { { frames = {...}, label = "name" }, ... }. Returns how many are shown.
function HUD.HighlightEach(items)
    local n = 0
    for _, it in ipairs(items or {}) do
        if n >= 40 then break end
        local o = outline(n + 1)
        if place(o, it.frames, it.label) then n = n + 1 end
    end
    hideFrom(n + 1)
    return n
end

--- Opacity (0-1) of a widget's background only; the border, text and bars are untouched.
function HUD.SetOpacity(f, a)
    if not f then return end
    a = math.max(0, math.min(1, a or 1))
    if f.bgHidden then return end
    if f.fill then
        f.fill:SetAlpha(a)
    elseif f.SetBackdropColor then
        local r, g, b = Theme.Color("bgRow")
        f:SetBackdropColor(r, g, b, a)
    end
end

--- Show or hide the whole panel (fill and border) of a widget; the content stays.
function HUD.SetBackground(f, on)
    if not f then return end
    f.bgHidden = not on
    if f.fill then
        f.fill:SetShown(on and true or false)
        f.edge:SetShown(on and true or false)
    elseif f.SetBackdropColor then
        if on then
            f:SetBackdropColor(Theme.Color("bgRow"))
            f:SetBackdropBorderColor(Theme.Color("border"))
        else
            f:SetBackdropColor(0, 0, 0, 0)
            f:SetBackdropBorderColor(0, 0, 0, 0)
        end
    end
end

--- Back to the default place.
function HUD.Reset(name)
    local f = frames[name]
    if not f then return end
    if CW.db and CW.db.hud then CW.db.hud[name] = nil end
    restorePosition(f)
end

function HUD.SetEditing(on)
    HUD.editing = on and true or false
    for _, f in pairs(frames) do
        if f.overlay then f.overlay:SetShown(HUD.editing) end
    end
    if not HUD.editing then HUD.Select(nil) end
end

function HUD.ToggleEditing() HUD.SetEditing(not HUD.editing); return HUD.editing end

--- The game's Edit Mode drives ours: widgets become draggable while it is open. /tw hud stays as a manual switch.
function HUD.HookEditMode()
    local m = EditModeManagerFrame
    if HUD.hooked or not (m and m.HookScript) then return end
    HUD.hooked = true
    m:HookScript("OnShow", function() HUD.SetEditing(true) end)
    m:HookScript("OnHide", function() HUD.SetEditing(false) end)
    if m:IsShown() then HUD.SetEditing(true) end
end

----------------------------------------------------------------------
-- Grid and alignment
----------------------------------------------------------------------
local SNAP = 8 -- pixels within which an edge or centre sticks to another

local function snapAxis(pos, size, targets, screen, spacing)
    local best, bestD = nil, SNAP + 1
    local function try(v)
        local d = math.abs(v - pos)
        if d < bestD then best, bestD = v, d end
    end
    try(screen / 2 - size / 2)
    for _, t in ipairs(targets) do
        local s, e = t[1], t[1] + t[2]
        try(s); try(e); try(s - size); try(e - size); try((s + e) / 2 - size / 2)
    end
    if best then return best end
    if spacing and spacing > 0 then return math.floor(pos / spacing + 0.5) * spacing end
    return pos
end

--- Pure: snap a widget (left, bottom, w, h) to the edges/centres of `others` ({ l, b, w, h }) and the screen centre,
--- else to the grid `spacing` (nil = no grid). Alignment wins over the grid. Returns left, bottom.
function HUD.Snap(l, b, w, h, others, screenW, screenH, spacing)
    local xs, ys = {}, {}
    for _, o in ipairs(others) do xs[#xs + 1] = { o[1], o[3] }; ys[#ys + 1] = { o[2], o[4] } end
    return snapAxis(l, w, xs, screenW, spacing), snapAxis(b, h, ys, screenH, spacing)
end

--- Spacing of the game's Edit Mode grid while it is shown (nil otherwise).
local function gridSpacing()
    local m = EditModeManagerFrame
    if not (HUD.editing and m and m.Grid and m.Grid:IsShown()) then return nil end
    local ok, v = pcall(function() return m.GetGridSpacing and m:GetGridSpacing() end)
    return (ok and type(v) == "number" and v > 0) and v or 20
end

function HUD.SnapFrame(f)
    local l, b = f:GetLeft(), f:GetBottom()
    if not (l and b) then return end
    local others = {}
    for _, o in pairs(frames) do
        if o ~= f and o:IsShown() and o:GetLeft() then
            others[#others + 1] = { o:GetLeft(), o:GetBottom(), o:GetWidth(), o:GetHeight() }
        end
    end
    local nl, nb = HUD.Snap(l, b, f:GetWidth(), f:GetHeight(), others, UIParent:GetWidth(), UIParent:GetHeight(), gridSpacing())
    f:ClearAllPoints()
    f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", nl, nb)
end

----------------------------------------------------------------------
-- Inspector: click an element while editing to select it, then type its position and scale, nudge it with the arrow keys
-- (Shift = 10 px) or reset it.
----------------------------------------------------------------------
--- Move a widget so its bottom-left corner sits at (x, y) screen units, and remember it.
function HUD.MoveTo(f, x, y)
    if not HUD.CanMove(f) then return end
    local s = f:GetScale() or 1
    f:ClearAllPoints()
    f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / s, y / s)
    HUD.Clamp(f)
    savePosition(f)
end

function HUD.MoveBy(f, dx, dy)
    local l, b = f:GetLeft(), f:GetBottom()
    if not (l and b) then return end
    local s = f:GetScale() or 1
    HUD.MoveTo(f, l * s + dx, b * s + dy)
end

local inspector
HUD.selected = nil

function HUD.RefreshInspector()
    local i, f = inspector, HUD.selected
    if not (i and f) then return end
    local l, b = f:GetLeft(), f:GetBottom()
    local s = f:GetScale() or 1
    i.title:SetText(f.hudLabel or f.hudName)
    if l and b then i.x:SetValue(math.floor(l * s + 0.5)); i.y:SetValue(math.floor(b * s + 0.5)) end
    i.scale:SetValue(math.floor(s * 100 + 0.5))
    i.scale:SetShown(f.hudScalable and true or false)
    i.scaleLabel:SetShown(f.hudScalable and true or false)
end

local function buildInspector()
    local i = CreateFrame("Frame", "TemperedWorksHUDInspector", UIParent, "BackdropTemplate")
    i:SetSize(250, 176)
    i:SetPoint("TOP", UIParent, "TOP", 0, -140)
    i:SetFrameStrata("DIALOG")
    i:SetMovable(true); i:SetClampedToScreen(true); i:EnableMouse(true)
    i:RegisterForDrag("LeftButton")
    i:SetScript("OnDragStart", i.StartMoving)
    i:SetScript("OnDragStop", i.StopMovingOrSizing)
    Theme.Surface(i, "bgRow", "gold")
    i.title = Theme.CreateFontString(i, 13, "goldBright")
    i.title:SetPoint("TOPLEFT", 12, -10)
    i.title:SetPoint("RIGHT", -34, 0)
    i.hint = Theme.CreateFontString(i, 10, "muted")
    i.hint:SetPoint("TOPLEFT", i.title, "BOTTOMLEFT", 0, -3)
    i.hint:SetText(L["Drag the element, type a position, or use the arrow keys (Shift = 10 px)."])
    i.hint:SetPoint("RIGHT", -12, 0)
    i.hint:SetWordWrap(true)
    local close = Theme.CreateButton(i, 22, 22, "x")
    close:SetPoint("TOPRIGHT", -6, -6)
    close:SetScript("OnClick", function() HUD.Select(nil) end)
    local function field(label, x, y, maxV, onChange)
        local fs = Theme.CreateFontString(i, 11, "text")
        fs:SetPoint("TOPLEFT", x, y - 4)
        fs:SetText(label)
        local st = Theme.CreateStepper(i, 0, maxV, onChange, 1)
        st:SetPoint("TOPLEFT", x + 16, y)
        return st, fs
    end
    local function cur(fn) local f = HUD.selected; if f then fn(f) end end
    i.x = field("X", 12, -62, 6000, function(v) cur(function(f) HUD.MoveTo(f, v, (f:GetBottom() or 0) * (f:GetScale() or 1)); HUD.RefreshInspector() end) end)
    i.y = field("Y", 130, -62, 4000, function(v) cur(function(f) HUD.MoveTo(f, (f:GetLeft() or 0) * (f:GetScale() or 1), v); HUD.RefreshInspector() end) end)
    i.scale, i.scaleLabel = field(L["Scale"], 12, -92, 200, function(v) cur(function(f) HUD.SetScale(f, v / 100); if f.hudResize and f.hudResize.onChange then f.hudResize.onChange(f:GetScale()) end; HUD.RefreshInspector() end) end)
    i.scale.min = 50
    local function nudge(label, x, y, dx, dy)
        local b = Theme.CreateButton(i, 26, 24, label)
        b:SetPoint("TOPLEFT", x, y)
        b:SetScript("OnClick", function()
            local n = IsShiftKeyDown and IsShiftKeyDown() and 10 or 1
            cur(function(f) HUD.MoveBy(f, dx * n, dy * n); HUD.RefreshInspector() end)
        end)
        return b
    end
    nudge("<", 140, -124, -1, 0); nudge("v", 170, -124, 0, -1); nudge("^", 200, -124, 0, 1); nudge(">", 230 - 4, -124, 1, 0)
    local reset = Theme.CreateButton(i, 110, 24, L["Reset"])
    reset:SetPoint("TOPLEFT", 12, -124)
    reset:SetScript("OnClick", function() cur(function(f) HUD.Reset(f.hudName); HUD.RefreshInspector() end) end)
    i:EnableKeyboard(true)
    i:SetScript("OnKeyDown", function(self, key)
        local dx, dy = 0, 0
        if key == "LEFT" then dx = -1 elseif key == "RIGHT" then dx = 1 elseif key == "UP" then dy = 1 elseif key == "DOWN" then dy = -1 end
        if (dx ~= 0 or dy ~= 0) and HUD.selected then
            self:SetPropagateKeyboardInput(false)
            local n = IsShiftKeyDown and IsShiftKeyDown() and 10 or 1
            HUD.MoveBy(HUD.selected, dx * n, dy * n)
            HUD.RefreshInspector()
        else
            self:SetPropagateKeyboardInput(true)
        end
    end)
    i:Hide()
    return i
end

--- Select a widget (nil = none): its overlay turns bright and the inspector shows it.
function HUD.Select(f)
    local prev = HUD.selected
    if prev and prev.overlay then Theme.SetBorderColor(prev.overlay, "gold") end
    HUD.selected = f
    if not f then if inspector then inspector:Hide() end return end
    inspector = inspector or buildInspector()
    if f.overlay then Theme.SetBorderColor(f.overlay, "goldBright") end
    inspector:Show()
    HUD.RefreshInspector()
end
