local ADDON_NAME, CW = ...
local L = CW.L

-- Meter windows: one movable, resizable frame per entry of Meter db.windows. Header (metric, scope, buttons), a body of
-- bars (or the personal summary) that scrolls with the mouse wheel, a footer (total, duration, mode). Hover a bar for
-- the player's spells (or death recap), click it for the full recap, right-click anywhere for the window menu.
-- Amounts may be secret values in combat: they only go to SetText / StatusBar (see Meter.lua).
local Theme, HUD = CW.Theme, CW.HUD
local P = CW.Meter
local W = {}
CW.MeterWindow = W

local CreateFrame, format, floor, max, min = CreateFrame, string.format, math.floor, math.max, math.min
local HEAD_H, FOOT_H = 20, 16
local frames = {}
W.frames = frames

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local function fontPath(cfg)
    if cfg.font and cfg.font ~= "default" and Theme.FontPath then return Theme.FontPath(cfg.font) or STANDARD_TEXT_FONT end
    return STANDARD_TEXT_FONT
end

local function setFont(fs, cfg, delta)
    local size = max(6, (cfg.fontSize or 11) + (delta or 0))
    if fs:SetFont(fontPath(cfg), size, cfg.outline and "OUTLINE" or "") == false then fs:SetFont(STANDARD_TEXT_FONT, size, cfg.outline and "OUTLINE" or "") end
end

local function classRGB(class)
    if class == nil or P.IsSecret(class) then return nil end
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
    return nil
end

local function barRGB(cfg, e, m)
    if cfg.colorBy == "custom" then return cfg.barColor[1], cfg.barColor[2], cfg.barColor[3] end
    if cfg.colorBy == "metric" then return Theme.Color(m.color or "gold") end
    local r, g, b = classRGB(e.class)
    if r then return r, g, b end
    return Theme.Color(P.Truthy(e.me) and "goldBright" or "gold")
end

local function shortName(n)
    if n == nil then return "?" end
    if P.IsSecret(n) or type(n) ~= "string" then return n end
    return (n:gsub("%-.*", ""))
end

local function pctText(p)
    if not p then return "" end
    return format("%d%%", floor(p * 100 + 0.5))
end

local function smallButton(parent, icon, tip, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(14, 14)
    b.icon = Theme.CreateIcon(b, icon, 12, "muted")
    b.icon:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self)
        self.icon:SetVertexColor(Theme.Color("goldBright"))
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(tip); GameTooltip:Show()
        W.Hover(parent:GetParent(), true)
    end)
    b:SetScript("OnLeave", function(self) self.icon:SetVertexColor(Theme.Color("muted")); GameTooltip:Hide(); W.Hover(parent:GetParent(), false) end)
    b:SetScript("OnClick", onClick)
    return b
end

----------------------------------------------------------------------
-- Menus (the game's MenuUtil context menu)
----------------------------------------------------------------------
local function menu(anchor, build)
    if not (_G.MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(anchor, function(_, root) build(root) end)
end

local function radio(root, label, get, value, set)
    if root.CreateRadio then
        return root:CreateRadio(label, function() return get() == value end, function() set(value) end)
    end
    return root:CreateButton((get() == value and "> " or "") .. label, function() set(value) end)
end

local function check(root, label, get, toggle)
    if root.CreateCheckbox then return root:CreateCheckbox(label, get, toggle) end
    return root:CreateButton((get() and "[x] " or "[ ] ") .. label, toggle)
end

local function changed(cfg)
    W.Apply(cfg)
    W.UpdateAll()
    if CW.MeterConfig then CW.MeterConfig.Refresh() end
end

local function metricItems(root, cfg)
    for _, m in ipairs(P.AvailableMetrics()) do
        radio(root, m.label, function() return cfg.metric end, m.key, function(v) cfg.metric = v; changed(cfg) end)
    end
end

local function scopeItems(root, cfg)
    local function set(v) cfg.scope = v; W.frames[cfg.id].offset = 0; changed(cfg) end
    for _, s in ipairs(P.SCOPES) do radio(root, s[2], function() return cfg.scope end, s[1], set) end
    local segs = P:Segments()
    if #segs > 0 then
        if root.CreateDivider then root:CreateDivider() end
        if root.CreateTitle then root:CreateTitle(L["Fight history"]) end
        for i, s in ipairs(segs) do
            if i > 25 then break end
            local label = s.name .. (s.duration and ("  " .. P.Clock(s.duration)) or "")
            radio(root, label, function() return cfg.scope end, s.id, set)
        end
    end
end

local REPORT = { { "PARTY", L["Group"] }, { "RAID", L["Raid"] }, { "INSTANCE_CHAT", L["Instance"] }, { "GUILD", L["Guild"] }, { "SAY", L["Say"] } }

--- Report the top `n` of a window to a chat channel (out of combat: the numbers must be readable).
function W.Report(cfg, channel, n)
    if P:InCombat() then UIErrorsFrame:AddMessage(L["Reports are available after the fight."], 1, 0.3, 0.3) return end
    local snap = P:Snapshot(cfg.scope, cfg.metric)
    if snap.secret or snap.empty or not SendChatMessage then return end
    local m = P.Metric(cfg.metric)
    SendChatMessage(format("TemperedWorks - %s (%s)", m.label, P.ScopeLabel(cfg.scope)), channel)
    for i = 1, min(n or 5, #snap.list) do
        local e = snap.list[i]
        local v = P.Format(m.rate and e.ps or e.total, cfg.numFmt, m.rate)
        local extra = m.kind == "amount" and not m.rate and e.ps and (" (" .. P.Format(e.ps, cfg.numFmt, true) .. "/s)") or ""
        SendChatMessage(format("%d. %s  %s%s  %s", i, tostring(shortName(e.name)), v, extra, pctText(e.pct)), channel)
    end
end

function W.OpenMenu(f, anchor)
    local cfg = P:GetWindow(f.id)
    if not cfg then return end
    menu(anchor or f, function(root)
        if root.CreateTitle then root:CreateTitle(W.Title(cfg)) end
        metricItems(root:CreateButton(L["Metric"]), cfg)
        scopeItems(root:CreateButton(L["Fights"]), cfg)
        local st = root:CreateButton(L["Display"])
        radio(st, L["Ranked bars"], function() return cfg.style end, "bars", function(v) cfg.style = v; changed(cfg) end)
        radio(st, L["Personal summary"], function() return cfg.style end, "personal", function(v) cfg.style = v; changed(cfg) end)
        local md = root:CreateButton(L["Show in"])
        for _, mo in ipairs(P.MODES) do
            check(md, mo[2], function() return cfg.modes[mo[1]] end, function() cfg.modes[mo[1]] = not cfg.modes[mo[1]]; changed(cfg) end)
        end
        local vs = root:CreateButton(L["Visibility"])
        for _, v in ipairs(W.VIS) do radio(vs, v[2], function() return cfg.vis end, v[1], function(x) cfg.vis = x; changed(cfg) end) end
        check(root, L["Lock the window"], function() return cfg.locked end, function() cfg.locked = not cfg.locked; changed(cfg) end)
        local rp = root:CreateButton(L["Report to chat"])
        for _, c in ipairs(REPORT) do rp:CreateButton(c[2], function() W.Report(cfg, c[1], 5) end) end
        if root.CreateDivider then root:CreateDivider() end
        root:CreateButton(L["Combat recap"], function() if CW.MeterRecap then CW.MeterRecap.Open({ scope = cfg.scope, metric = cfg.metric }) end end)
        root:CreateButton(L["Configure this window..."], function() if CW.MeterConfig then CW.MeterConfig.Open(cfg.id) end end)
        root:CreateButton(L["New window"], function() local w = P:AddWindow(); W.UpdateAll(); if CW.MeterConfig then CW.MeterConfig.Open(w.id) end end)
        root:CreateButton(L["Reset all meters"], function() P:Reset(); P:Refresh() end)
        root:CreateButton(L["Delete this window"], function() P:RemoveWindow(cfg.id); W.UpdateAll(); if CW.MeterConfig then CW.MeterConfig.Refresh() end end)
    end)
end

W.VIS = { { "always", L["Always"] }, { "combat", L["In combat only"] }, { "instance", L["In instances only"] }, { "hidden", L["Hidden"] } }

----------------------------------------------------------------------
-- Building
----------------------------------------------------------------------
function W.Title(cfg)
    if cfg.name and cfg.name ~= "" then return cfg.name end
    if cfg.style == "personal" then return L["Personal"] end
    return P.Metric(cfg.metric).label
end

--- Fade the header buttons in while the mouse is over the window.
function W.Hover(f, on)
    if not (f and f.head) then return end
    f.hoverCount = max(0, (f.hoverCount or 0) + (on and 1 or -1))
    local shown = f.hoverCount > 0
    for _, b in ipairs(f.head.buttons) do b:SetAlpha(shown and 1 or 0.35) end
    local cfg = P:GetWindow(f.id)
    if f.grip then f.grip:SetShown(shown and cfg and not cfg.locked) end
end

local function hoverScripts(frame, f)
    frame:HookScript("OnEnter", function() W.Hover(f, true) end)
    frame:HookScript("OnLeave", function() W.Hover(f, false) end)
end

local function startMove(f)
    local cfg = P:GetWindow(f.id)
    if not cfg or cfg.locked or HUD.editing or not HUD.CanMove(f) then return end
    f:StartMoving()
    f.moving = true
end

local function stopMove(f)
    if not f.moving then return end
    f.moving = false
    f:StopMovingOrSizing()
    HUD.SnapFrame(f)
    HUD.SavePosition(f)
end

local function newRow(f)
    local r = CreateFrame("Button", nil, f.body)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.track = r:CreateTexture(nil, "BACKGROUND")
    r.track:SetAllPoints()
    r.track:SetTexture(Theme.WHITE)
    r.sb = CreateFrame("StatusBar", nil, r)
    r.sb:SetAllPoints()
    r.sb:SetMinMaxValues(0, 1)
    r.mine = r:CreateTexture(nil, "OVERLAY")
    r.mine:SetTexture(Theme.WHITE)
    r.mine:SetWidth(2)
    r.mine:SetPoint("TOPLEFT"); r.mine:SetPoint("BOTTOMLEFT")
    r.mine:SetVertexColor(Theme.Color("goldBright"))
    local over = CreateFrame("Frame", nil, r)
    over:SetAllPoints()
    over:SetFrameLevel(r.sb:GetFrameLevel() + 2)
    r.icon = over:CreateTexture(nil, "OVERLAY")
    r.rank = over:CreateFontString(nil, "OVERLAY")
    r.name = over:CreateFontString(nil, "OVERLAY")
    r.total = over:CreateFontString(nil, "OVERLAY")
    r.rate = over:CreateFontString(nil, "OVERLAY")
    r.pct = over:CreateFontString(nil, "OVERLAY")
    for _, fs in ipairs({ r.rank, r.name, r.total, r.rate, r.pct }) do
        fs:SetFont(STANDARD_TEXT_FONT, 11, "")
        fs:SetShadowOffset(1, -1); fs:SetShadowColor(0, 0, 0, 0.8)
        fs:SetWordWrap(false)
    end
    r.name:SetJustifyH("LEFT")
    for _, fs in ipairs({ r.total, r.rate, r.pct }) do fs:SetJustifyH("RIGHT") end
    r:SetScript("OnEnter", function(self) W.Hover(f, true); W.ShowTooltip(f, self) end)
    r:SetScript("OnLeave", function() W.Hover(f, false); GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self, button)
        if button == "RightButton" then W.OpenMenu(f) return end
        local cfg = P:GetWindow(f.id)
        if cfg and self.entry and CW.MeterRecap then
            CW.MeterRecap.Open({ scope = cfg.scope, metric = cfg.metric, focus = self.entry.key })
        end
    end)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, d) W.Scroll(f, d) end)
    return r
end

function W.Build(cfg, index)
    local f = frames[cfg.id]
    if f then return f end
    f = HUD.Create("meterw" .. cfg.id, { w = cfg.w, h = cfg.h, top = true, panel = false,
        point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -40 - ((index or 1) - 1) * 270, y = 220,
        label = format(L["Meter window %d"], cfg.id) })
    f.id = cfg.id
    f.offset = 0
    f:SetResizable(true)
    if f.SetResizeBounds then f:SetResizeBounds(120, 50, 900, 1000) elseif f.SetMinResize then f:SetMinResize(120, 50) end
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", startMove)
    f:SetScript("OnDragStop", stopMove)
    f:SetScript("OnMouseUp", function(self, button) if button == "RightButton" and not HUD.editing then W.OpenMenu(self) end end)
    hoverScripts(f, f)

    f.bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    f.bg:SetTexture(Theme.WHITE)
    f.bg:SetAllPoints()
    f.edge = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.edge:SetAllPoints()
    f.edge:SetFrameLevel(f:GetFrameLevel() + 8)
    f.edge:SetBackdrop({ edgeFile = Theme.WHITE, edgeSize = 1 })
    f.edge:SetBackdropBorderColor(Theme.Color("border"))

    -- header
    local h = CreateFrame("Button", nil, f)
    h:SetHeight(HEAD_H)
    h:SetPoint("TOPLEFT", 1, -1); h:SetPoint("TOPRIGHT", -1, -1)
    h:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    h:RegisterForDrag("LeftButton")
    h:SetScript("OnDragStart", function() startMove(f) end)
    h:SetScript("OnDragStop", function() stopMove(f) end)
    h.bg = h:CreateTexture(nil, "BACKGROUND")
    h.bg:SetAllPoints(); h.bg:SetTexture(Theme.WHITE)
    h.bg:SetVertexColor(Theme.Color("bgTop"))
    h.line = Theme.CreateDivider(h, "gold")
    h.line:SetPoint("BOTTOMLEFT"); h.line:SetPoint("BOTTOMRIGHT")
    h.title = h:CreateFontString(nil, "OVERLAY")
    h.title:SetPoint("LEFT", 6, 0)
    h.title:SetWordWrap(false)
    h.title:SetTextColor(Theme.Color("goldBright"))
    h.tag = CreateFrame("Button", nil, h)
    h.tag:SetHeight(14)
    h.tag.text = h.tag:CreateFontString(nil, "OVERLAY")
    h.tag.text:SetPoint("CENTER")
    h.tag.text:SetWordWrap(false)
    h.tag.text:SetTextColor(Theme.Color("muted"))
    h.tag:SetScript("OnClick", function(self) local cfg_ = P:GetWindow(f.id); if cfg_ then menu(self, function(root) scopeItems(root, cfg_) end) end end)
    h.tag:SetScript("OnEnter", function(self)
        W.Hover(f, true); self.text:SetTextColor(Theme.Color("goldBright"))
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Click: choose the fight (current, overall, instance, history)"]); GameTooltip:Show()
    end)
    h.tag:SetScript("OnLeave", function(self) W.Hover(f, false); self.text:SetTextColor(Theme.Color("muted")); GameTooltip:Hide() end)
    h:SetScript("OnClick", function(self, button)
        if HUD.editing then return end
        local cfg_ = P:GetWindow(f.id)
        if not cfg_ then return end
        if button == "RightButton" then W.OpenMenu(f, self) else menu(self, function(root) metricItems(root, cfg_) end) end
    end)
    h:SetScript("OnEnter", function(self)
        W.Hover(f, true)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(L["Click: change the metric"], 0.9, 0.85, 0.7)
        GameTooltip:AddLine(L["Right-click: window menu"], 0.7, 0.7, 0.7)
        GameTooltip:AddLine(L["Drag: move (when unlocked)"], 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    h:SetScript("OnLeave", function() W.Hover(f, false); GameTooltip:Hide() end)
    h.buttons = {}
    local defs = {
        { "solid_ui_settings_gear", L["Configure this window"], function() if CW.MeterConfig then CW.MeterConfig.Open(f.id) end end },
        { "solid_ui_refresh", L["Reset all meters"], function() P:Reset(); P:Refresh() end },
        { "widgets_bars_list", L["Combat recap"], function() local c = P:GetWindow(f.id); if CW.MeterRecap then CW.MeterRecap.Open(c and { scope = c.scope, metric = c.metric }) end end },
    }
    for i, d in ipairs(defs) do
        local b = smallButton(h, d[1], d[2], d[3])
        b:SetPoint("RIGHT", -4 - (i - 1) * 16, 0)
        b:SetAlpha(0.35)
        h.buttons[i] = b
    end
    -- right to left: buttons, the fight tag (sized to its text), the title taking what is left
    h.tag:SetPoint("RIGHT", h.buttons[#defs], "LEFT", -4, 0)
    h.title:SetPoint("RIGHT", h.tag, "LEFT", -4, 0)
    h.title:SetJustifyH("LEFT")
    f.head = h

    -- body
    local body = CreateFrame("Frame", nil, f)
    body:SetClipsChildren(true)
    body:EnableMouse(false)
    f.body = body
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, d) W.Scroll(f, d) end)
    f.scroll = f:CreateTexture(nil, "OVERLAY")
    f.scroll:SetTexture(Theme.WHITE)
    f.scroll:SetWidth(2)
    f.scroll:SetVertexColor(Theme.Color("gold"))
    f.msg = body:CreateFontString(nil, "OVERLAY")
    f.msg:SetFont(STANDARD_TEXT_FONT, 10, "")
    f.msg:SetTextColor(Theme.Color("muted"))
    f.msg:SetPoint("TOPLEFT", 6, -6); f.msg:SetPoint("TOPRIGHT", -6, -6)
    f.msg:SetJustifyH("LEFT")
    f.rows = {}
    f.lines = {}

    -- footer
    local ft = CreateFrame("Frame", nil, f)
    ft:SetHeight(FOOT_H)
    ft:SetPoint("BOTTOMLEFT", 1, 1); ft:SetPoint("BOTTOMRIGHT", -1, 1)
    ft.line = Theme.CreateDivider(ft, "border")
    ft.line:SetPoint("TOPLEFT"); ft.line:SetPoint("TOPRIGHT")
    ft.left = ft:CreateFontString(nil, "OVERLAY")
    ft.left:SetPoint("LEFT", 6, 0)
    ft.right = ft:CreateFontString(nil, "OVERLAY")
    ft.right:SetPoint("RIGHT", -16, 0)
    ft.right:SetJustifyH("RIGHT")
    ft.left:SetPoint("RIGHT", ft.right, "LEFT", -6, 0)
    ft.left:SetWordWrap(false)
    for _, fs in ipairs({ ft.left, ft.right }) do fs:SetTextColor(Theme.Color("muted")) end
    f.foot = ft

    -- resize grip
    local g = CreateFrame("Button", nil, f)
    g:SetSize(12, 12)
    g:SetPoint("BOTTOMRIGHT", -1, 1)
    g:SetFrameLevel(f:GetFrameLevel() + 10)
    g.icon = Theme.CreateIcon(g, "widgets_corner_frame", 12, "gold")
    g.icon:SetAllPoints()
    g:SetScript("OnMouseDown", function()
        local cfg_ = P:GetWindow(f.id)
        if not cfg_ or cfg_.locked or not HUD.CanMove(f) then return end
        f:StartSizing("BOTTOMRIGHT"); f.sizing = true
    end)
    g:SetScript("OnMouseUp", function()
        if not f.sizing then return end
        f.sizing = false
        f:StopMovingOrSizing()
        local cfg_ = P:GetWindow(f.id)
        if cfg_ then cfg_.w, cfg_.h = floor(f:GetWidth() + 0.5), floor(f:GetHeight() + 0.5) end
        HUD.SavePosition(f)
        W.Update(f)
        if CW.MeterConfig then CW.MeterConfig.Refresh() end
    end)
    hoverScripts(g, f)
    g:Hide()
    f.grip = g
    f:SetScript("OnSizeChanged", function(self) if self.sizing then W.Update(self) end end)

    frames[cfg.id] = f
    return f
end

----------------------------------------------------------------------
-- Look (applied when a setting changes)
----------------------------------------------------------------------
function W.Apply(cfg)
    local f = frames[cfg.id]
    if not f then return end
    if not f.sizing then f:SetSize(cfg.w or 260, cfg.h or 170) end
    if cfg.scale and math.abs((f:GetScale() or 1) - cfg.scale) > 0.001 then HUD.SetScale(f, cfg.scale) end
    local c = cfg.bgColor or P.WINDOW_DEFAULTS.bgColor
    f.bg:SetVertexColor(c[1], c[2], c[3], cfg.bgAlpha or 0.75)
    f.edge:SetShown(cfg.border and true or false)
    local h = f.head
    h:SetShown(cfg.header and true or false)
    setFont(h.title, cfg, 1)
    setFont(h.tag.text, cfg, -1)
    f.foot:SetShown(cfg.footer and true or false)
    setFont(f.foot.left, cfg, -1)
    setFont(f.foot.right, cfg, -1)
    f.body:ClearAllPoints()
    f.body:SetPoint("TOPLEFT", 2, cfg.header and -(HEAD_H + 2) or -2)
    f.body:SetPoint("BOTTOMRIGHT", -2, cfg.footer and (FOOT_H + 2) or 2)
    local tex = Theme.BarTexture(cfg.texture)
    for _, r in ipairs(f.rows) do
        r.sb:SetStatusBarTexture(tex)
        for _, fs in ipairs({ r.rank, r.name, r.total, r.rate, r.pct }) do setFont(fs, cfg) end
    end
    for _, r in ipairs(f.rows) do r.layoutKey = nil end
    if f.overlay and f.overlay.text then f.overlay.text:SetText(W.Title(cfg)) end
end

local function rowFor(f, cfg, n)
    local r = f.rows[n]
    if not r then
        r = newRow(f)
        f.rows[n] = r
        r.sb:SetStatusBarTexture(Theme.BarTexture(cfg.texture))
        for _, fs in ipairs({ r.rank, r.name, r.total, r.rate, r.pct }) do setFont(fs, cfg) end
    end
    return r
end

local function layoutRow(r, cfg, n)
    local h, gap = cfg.rowH or 18, cfg.spacing or 1
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", 0, -(n - 1) * (h + gap))
    r:SetPoint("TOPRIGHT", -(4), -(n - 1) * (h + gap))
    r:SetHeight(h)
    local x = 4
    r.icon:ClearAllPoints()
    if cfg.showIcon then
        r.icon:SetSize(h - 2, h - 2); r.icon:SetPoint("LEFT", 1, 0); x = h + 2
    end
    r.rank:ClearAllPoints()
    if cfg.showRank then r.rank:SetPoint("LEFT", x, 0); x = x + (cfg.fontSize or 11) * 1.4 end
    r.rank:SetShown(cfg.showRank and true or false)
    r.pct:ClearAllPoints(); r.rate:ClearAllPoints(); r.total:ClearAllPoints()
    local right, anchor = -4, nil
    local function place(fs, on, width)
        fs:SetShown(on and true or false)
        if not on then return end
        if anchor then fs:SetPoint("RIGHT", anchor, "LEFT", -5, 0) else fs:SetPoint("RIGHT", right, 0) end
        if width then fs:SetWidth(width) end
        anchor = fs
    end
    local fsz = cfg.fontSize or 11
    place(r.pct, cfg.showPct, fsz * 3)
    place(r.rate, cfg.showRate, nil)
    place(r.total, cfg.showTotal, nil)
    r.name:ClearAllPoints()
    r.name:SetPoint("LEFT", x, 0)
    if anchor then r.name:SetPoint("RIGHT", anchor, "LEFT", -6, 0) else r.name:SetPoint("RIGHT", -4, 0) end
end

----------------------------------------------------------------------
-- Data
----------------------------------------------------------------------
local function visibleRows(f, cfg)
    local h = f.body:GetHeight() or 0
    if h <= 0 then h = (cfg.h or 170) - (cfg.header and HEAD_H + 2 or 2) - (cfg.footer and FOOT_H + 2 or 2) end
    return max(1, floor((h + (cfg.spacing or 1)) / ((cfg.rowH or 18) + (cfg.spacing or 1))))
end
W.VisibleRows = visibleRows

--- Pure: which list indexes are drawn: offset window of `vis` rows, the player's row pinned on the last line when out of view.
function W.Slots(count, offset, vis, myIndex, pin)
    local out = {}
    offset = max(0, min(offset or 0, max(0, count - vis)))
    for i = 1, min(vis, count - offset) do out[i] = offset + i end
    if pin and myIndex and #out > 0 and (myIndex < out[1] or myIndex > out[#out]) then out[#out] = myIndex end
    return out, offset
end

function W.Scroll(f, delta)
    local cfg = P:GetWindow(f.id)
    if not cfg or cfg.style ~= "bars" then return end
    local n, vis = f.count or 0, visibleRows(f, cfg)
    local o = max(0, min((f.offset or 0) - delta * (IsShiftKeyDown and IsShiftKeyDown() and vis or 1), max(0, n - vis)))
    if o ~= f.offset then f.offset = o; W.Update(f) end
end

local function iconFor(r, e)
    r.icon:SetTexCoord(0, 1, 0, 1)
    if e.specIcon ~= nil and (P.IsSecret(e.specIcon) or e.specIcon ~= 0) then
        if pcall(r.icon.SetTexture, r.icon, e.specIcon) then return true end
    end
    if e.class and not P.IsSecret(e.class) and r.icon.SetAtlas then
        if pcall(r.icon.SetAtlas, r.icon, "classicon-" .. tostring(e.class):lower()) then return true end
    end
    return false
end

local function fillRow(r, cfg, m, e, rank, snap)
    r.entry = e
    r.sb:SetStatusBarColor(barRGB(cfg, e, m))
    r.sb:SetAlpha(cfg.barAlpha or 0.85)
    local tr, tg, tb = Theme.Color("bgRow")
    r.track:SetVertexColor(tr, tg, tb, 0.5)
    local v = (m.rate and not snap.secret) and e.ps or e.total
    local top = (m.rate and not snap.secret) and (snap.list[1] and snap.list[1].ps) or snap.max
    pcall(r.sb.SetMinMaxValues, r.sb, 0, top or 1)
    pcall(r.sb.SetValue, r.sb, v or 0)
    r.rank:SetText(rank)
    r.name:SetText(shortName(e.name))
    if cfg.nameClassColor then
        local cr, cg, cb = classRGB(e.class)
        if cr then r.name:SetTextColor(cr, cg, cb) else r.name:SetTextColor(Theme.Color("white")) end
    else
        r.name:SetTextColor(Theme.Color("white"))
    end
    local hasRate = m.kind == "amount"
    if m.rate then
        r.total:SetText(P.Format(e.ps, cfg.numFmt, true))
        r.rate:SetText(P.Format(e.total, cfg.numFmt))
    else
        r.total:SetText(P.Format(e.total, cfg.numFmt))
        r.rate:SetText(hasRate and P.Format(e.ps, cfg.numFmt, true) or "")
    end
    r.total:SetTextColor(Theme.Color("sand"))
    r.rate:SetTextColor(Theme.Color("text"))
    r.pct:SetText(pctText(e.pct))
    r.pct:SetTextColor(Theme.Color("muted"))
    r.mine:SetShown(P.Truthy(e.me))
    local hasIcon = cfg.showIcon and iconFor(r, e)
    r.icon:SetShown(hasIcon and true or false)
    r:Show()
end

local function personalLine(f, n)
    local l = f.lines[n]
    if l then return l end
    l = CreateFrame("Frame", nil, f.body)
    l.label = l:CreateFontString(nil, "OVERLAY")
    l.label:SetPoint("LEFT", 4, 0)
    l.value = l:CreateFontString(nil, "OVERLAY")
    l.value:SetPoint("RIGHT", -4, 0)
    l.value:SetJustifyH("RIGHT")
    l.sub = l:CreateFontString(nil, "OVERLAY")
    l.sub:SetPoint("RIGHT", l.value, "LEFT", -8, 0)
    l.sub:SetJustifyH("RIGHT")
    f.lines[n] = l
    return l
end

function W.UpdatePersonal(f, cfg)
    for _, r in ipairs(f.rows) do r:Hide() end
    f.scroll:Hide()
    local h = cfg.rowH or 18
    local shown = 0
    local dur
    for i, key in ipairs(cfg.personal or {}) do
        local m = P.Metric(key)
        local l = personalLine(f, i)
        l:ClearAllPoints()
        l:SetPoint("TOPLEFT", 0, -(i - 1) * (h + (cfg.spacing or 1)))
        l:SetPoint("TOPRIGHT", 0, -(i - 1) * (h + (cfg.spacing or 1)))
        l:SetHeight(h)
        setFont(l.label, cfg); setFont(l.value, cfg); setFont(l.sub, cfg, -1)
        l.label:SetText(m.short)
        l.label:SetTextColor(Theme.Color(i == 1 and "goldBright" or "text"))
        local e, snap = P:Mine(cfg.scope, key)
        dur = dur or snap.duration
        if m.kind == "amount" then
            l.value:SetText(e and P.Format(e.ps, cfg.numFmt, true) or "0")
            l.sub:SetText(e and P.Format(e.total, cfg.numFmt) or "")
        else
            l.value:SetText(e and P.Format(e.total, cfg.numFmt) or "0")
            l.sub:SetText("")
        end
        l.value:SetTextColor(Theme.Color(i == 1 and "goldBright" or "sand"))
        l.sub:SetTextColor(Theme.Color("muted"))
        l:Show()
        shown = i
    end
    for i = shown + 1, #f.lines do f.lines[i]:Hide() end
    f.msg:SetShown(shown == 0)
    if shown == 0 then f.msg:SetText(L["Choose the metrics of this summary in the window settings."]) end
    f.foot.left:SetText(P.ScopeLabel(cfg.scope))
    f.foot.right:SetText(P.Clock(dur))
end

local CTX_LABEL = { solo = L["Solo"], party = L["Group"], raid = L["Raid"] }

function W.Update(f)
    local cfg = P:GetWindow(f.id)
    if not cfg or not f:IsShown() then return end
    local m = P.Metric(cfg.metric)
    f.head.title:SetText(W.Title(cfg))
    local tag = P.ScopeLabel(cfg.scope)
    f.head.tag.text:SetText(tag)
    f.head.tag:SetWidth(max(20, min((f:GetWidth() or 260) * 0.45, (f.head.tag.text:GetStringWidth() or 40) + 8)))
    f.head.tag.text:SetWidth(f.head.tag:GetWidth())
    -- the layout of rows depends on these settings only
    local key = table.concat({ cfg.rowH, cfg.spacing, tostring(cfg.showIcon), tostring(cfg.showRank), tostring(cfg.showPct), tostring(cfg.showRate), tostring(cfg.showTotal), cfg.fontSize }, ":")
    if cfg.style == "personal" then return W.UpdatePersonal(f, cfg) end
    for _, l in ipairs(f.lines) do l:Hide() end

    local snap = P:Snapshot(cfg.scope, cfg.metric)
    f.snap = snap
    local list = snap.list
    f.count = #list
    local vis = visibleRows(f, cfg)
    local myIndex
    for i, e in ipairs(list) do if P.Truthy(e.me) then myIndex = i; break end end
    local slots, off = W.Slots(#list, f.offset, vis, myIndex, cfg.pinMe)
    f.offset = off
    for n, idx in ipairs(slots) do
        local r = rowFor(f, cfg, n)
        if r.layoutKey ~= key then layoutRow(r, cfg, n); r.layoutKey = key end
        fillRow(r, cfg, m, list[idx], idx, snap)
    end
    for n = #slots + 1, #f.rows do f.rows[n]:Hide(); f.rows[n].entry = nil end

    -- message when nothing to draw
    local msg
    if snap.err then msg = snap.err
    elseif snap.empty or #list == 0 then
        msg = cfg.scope == "instance" and snap.stale and L["Instance totals are summed after each fight."] or L["No data for this fight yet."]
    end
    f.msg:SetShown(msg ~= nil)
    if msg then f.msg:SetText(msg) end

    -- scroll indicator
    if #list > vis then
        local bh = f.body:GetHeight() or 0
        local th = max(8, bh * vis / #list)
        f.scroll:ClearAllPoints()
        f.scroll:SetPoint("TOPRIGHT", f.body, "TOPRIGHT", 0, -(bh - th) * (off / max(1, #list - vis)))
        f.scroll:SetHeight(th)
        f.scroll:Show()
    else
        f.scroll:Hide()
    end

    -- footer: total and rate of the group, fight length, mode
    local left = ""
    if snap.total ~= nil and not snap.empty then
        left = P.Cat(L["Total"], " ", P.Format(snap.total, cfg.numFmt))
        local dur = P.Plain(snap.duration)
        local tot = P.Plain(snap.total)
        if m.kind == "amount" and dur and tot and dur > 0 then left = P.Cat(left, "  ·  ", P.Format(tot / dur, cfg.numFmt, true), "/s") end
    end
    if snap.stale then left = P.Cat(left, "  ", L["(after combat)"]) end
    f.foot.left:SetText(left)
    f.foot.right:SetText(P.Clock(snap.duration) .. "  " .. (CTX_LABEL[P:Context()] or ""))
end

----------------------------------------------------------------------
-- Tooltip
----------------------------------------------------------------------
function W.ShowTooltip(f, row)
    local e, cfg = row.entry, P:GetWindow(f.id)
    if not (e and cfg) then return end
    local m = P.Metric(cfg.metric)
    local tt = GameTooltip
    tt:SetOwner(row, "ANCHOR_NONE")
    local x = f:GetCenter() or 0
    if x > (UIParent:GetWidth() or 0) / 2 then tt:SetPoint("TOPRIGHT", f, "TOPLEFT", -4, 0) else tt:SetPoint("TOPLEFT", f, "TOPRIGHT", 4, 0) end
    local r, g, b = classRGB(e.class)
    tt:AddLine(shortName(e.name), r or 1, g or 0.82, b or 0)
    tt:AddDoubleLine(m.label, P.Cat(P.Format(e.total, "full"), e.pct and ("  (" .. pctText(e.pct) .. ")") or nil), 0.8, 0.8, 0.8, 1, 1, 1)
    if m.kind == "amount" then tt:AddDoubleLine(L["Per second"], P.Format(e.ps, "full", true), 0.8, 0.8, 0.8, 1, 1, 1) end
    if row.rank:GetText() then tt:AddDoubleLine(L["Rank"], format("%s / %d", row.rank:GetText(), f.count or 0), 0.8, 0.8, 0.8, 1, 1, 1) end
    local secretNow = f.snap and f.snap.secret
    if m.kind == "deaths" then
        local t = P.Plain(e.deathTime)
        if t then tt:AddDoubleLine(L["Died at"], P.Clock(t), 0.8, 0.8, 0.8, 1, 0.4, 0.4) end
        local evs = P:DeathEvents(e.deathRecapID, 6)
        if #evs > 0 then
            tt:AddLine(" ")
            tt:AddLine(L["Last hits"], 1, 0.82, 0)
            for _, ev in ipairs(evs) do
                local icon = ev.icon and ("|T" .. ev.icon .. ":14:14|t ") or ""
                tt:AddDoubleLine(P.Cat(icon, ev.name or "?", ev.source and "  |cff999999" or nil, ev.source, ev.source and "|r" or nil),
                    P.Format(ev.amount, "full"), 0.9, 0.9, 0.9, 1, 0.5, 0.5)
            end
        end
    else
        local sp = P:Spells(cfg.scope, cfg.metric, e)
        if #sp.list > 0 then
            tt:AddLine(" ")
            tt:AddLine(m.kind == "count" and L["Spells"] or L["Top spells"], 1, 0.82, 0)
            for i = 1, min(8, #sp.list) do
                local s = sp.list[i]
                local icon = s.icon and ("|T" .. s.icon .. ":14:14|t ") or ""
                local name = s.name or s.creature or "?"
                tt:AddDoubleLine(P.Cat(icon, name), P.Cat(P.Format(s.total, cfg.numFmt), s.pct and ("  " .. pctText(s.pct)) or nil), 0.9, 0.9, 0.9, 1, 1, 1)
            end
            if #sp.list > 8 then tt:AddLine(format(L["+ %d more (see the recap)"], #sp.list - 8), 0.6, 0.6, 0.6) end
        end
        secretNow = secretNow or sp.secret
    end
    if secretNow then tt:AddLine(L["Percentages and sorting come back after the fight (the game hides the numbers from addons in combat)."], 0.6, 0.6, 0.6, true) end
    tt:AddLine(" ")
    tt:AddLine(L["Click: open the recap   Wheel: scroll   Right-click: menu"], 0.5, 0.5, 0.5)
    tt:Show()
end

----------------------------------------------------------------------
-- All windows
----------------------------------------------------------------------
function W.UpdateAll()
    if not P.enabled then W.HideAll() return end
    local ctx = P:Context()
    local inCombat = P:InCombat()
    local inInstance = IsInInstance and (IsInInstance()) and true or false
    local alive = {}
    for i, cfg in ipairs(P.db.windows or {}) do
        alive[cfg.id] = true
        local show = P.WindowVisible(cfg, ctx, inCombat, P.afterCombat, inInstance)
        if HUD.editing and cfg.modes[ctx] then show = true end
        if CW.MeterConfig and CW.MeterConfig.Previewing(cfg.id) then show = true end
        local f = frames[cfg.id]
        if show and not f then f = W.Build(cfg, i); W.Apply(cfg) end
        if f then
            f:SetShown(show)
            if show then W.Update(f) end
        end
    end
    for id, f in pairs(frames) do if not alive[id] then f:Hide() end end
end

function W.ApplyAll()
    for _, cfg in ipairs(P.db.windows or {}) do W.Apply(cfg) end
end

function W.HideAll()
    for _, f in pairs(frames) do f:Hide() end
end

function W.Destroy(id)
    local f = frames[id]
    if not f then return end
    f:Hide()
    frames[id] = nil
    if HUD.frames then HUD.frames["meterw" .. id] = nil end
end
