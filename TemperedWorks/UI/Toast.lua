local ADDON_NAME, CW = ...
local L = CW.L

-- Notification toasts for modules: CW.Toast.Show{ key, title, text, icon, duration, onClick }.
-- At most MAX_VISIBLE at once (the rest wait in a queue); a toast with a `key` that is already showing is
-- updated in place instead of stacking. Hover pauses the timer, click dismisses (and calls onClick).
local Theme = CW.Theme
local Toast = {}
CW.Toast = Toast

local CreateFrame = CreateFrame
local MAX_VISIBLE, W, H, GAP = 4, 300, 58, 6
local FADE_IN, FADE_OUT, DEFAULT_TIME = 0.2, 0.4, 6

local anchor, driver
local pool, active, queue = {}, {}, {}
Toast._active = active -- exposed for tests

local function getAnchor()
    if not anchor then
        anchor = CW.HUD.Create("toast", { w = W, h = H, point = "TOP", x = 0, y = -160, panel = false,
            label = L["Notifications"] })
    end
    return anchor
end

local function newToast()
    local t = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    t:SetSize(W, H)
    t:SetFrameStrata("DIALOG")
    Theme.Surface(t, "bgRow", "border")
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(34, 34)
    t.icon:SetPoint("LEFT", 12, 0)
    t.title = Theme.CreateFontString(t, 12, "sand")
    t.title:SetPoint("TOPLEFT", t.icon, "TOPRIGHT", 10, -1)
    t.title:SetPoint("RIGHT", t, "RIGHT", -12, 0)
    t.title:SetWordWrap(false)
    t.text = Theme.CreateFontString(t, 11, "muted")
    t.text:SetPoint("TOPLEFT", t.title, "BOTTOMLEFT", 0, -3)
    t.text:SetPoint("RIGHT", t, "RIGHT", -12, 0)
    t.text:SetWordWrap(true)
    t.text:SetMaxLines(2)
    t:SetScript("OnEnter", function(self) self.hover = true; Theme.SetBorderColor(self, "gold") end)
    t:SetScript("OnLeave", function(self) self.hover = false; Theme.SetBorderColor(self, "border") end)
    t:SetScript("OnClick", function(self)
        local cb = self.onClick
        Toast.Dismiss(self)
        if cb then cb() end
    end)
    return t
end

local function layout()
    local a = getAnchor()
    for i, t in ipairs(active) do
        t:ClearAllPoints()
        t:SetPoint("TOP", a, "TOP", 0, -(i - 1) * (H + GAP))
    end
end

local function fill(t, o)
    t.key, t.onClick = o.key, o.onClick
    t.title:SetText(o.title or "")
    t.text:SetText(o.text or "")
    t.icon:SetTexture(o.icon or Theme.Art.logoSmall)
    t.icon:SetVertexColor(1, 1, 1) -- pooled: undo a previous tint
    if not o.icon then Theme.Tint(t.icon, "logoSmall") end
    t.left = o.duration or DEFAULT_TIME
    t.total = t.left
end

local function onUpdate(_, elapsed)
    for i = #active, 1, -1 do
        local t = active[i]
        if not t.hover then t.left = t.left - elapsed end
        local age = t.total - t.left
        local a = 1
        if age < FADE_IN then a = age / FADE_IN end
        if t.left < FADE_OUT then a = math.max(0, t.left / FADE_OUT) end
        t:SetAlpha(math.max(0, math.min(1, a)))
        if t.left <= 0 then Toast.Dismiss(t) end
    end
end

local function activate(o)
    local t = table.remove(pool) or newToast()
    fill(t, o)
    t.hover = false
    t:SetAlpha(0)
    t:Show()
    active[#active + 1] = t
    layout()
    if not driver then driver = CreateFrame("Frame") end
    driver:SetScript("OnUpdate", CW.Modules.Wrap("Toast animate", onUpdate))
end

function Toast.Show(o)
    o = o or {}
    if o.key then
        for _, t in ipairs(active) do
            if t.key == o.key then fill(t, o); return end
        end
        for i, q in ipairs(queue) do
            if q.key == o.key then queue[i] = o; return end
        end
    end
    if #active < MAX_VISIBLE then activate(o) else queue[#queue + 1] = o end
end

function Toast.Dismiss(t)
    for i, x in ipairs(active) do
        if x == t then table.remove(active, i) break end
    end
    t:Hide()
    t.key, t.onClick = nil, nil
    pool[#pool + 1] = t
    if #queue > 0 and #active < MAX_VISIBLE then activate(table.remove(queue, 1)) end
    layout()
    if #active == 0 and driver then driver:SetScript("OnUpdate", nil) end
end

function Toast.Count() return #active, #queue end
