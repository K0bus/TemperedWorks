local ADDON_NAME, CW = ...
local L = CW.L

-- Minimap clock: a sub-module of the Minimap module (Modules/Minimap.lua merges `defaults`, `options` and the `subpage` below into
-- its own settings and calls Apply / Tick / Release with its db). A themed plate on the minimap showing the time (serif title font
-- by default) and optionally the date under it. Parented to the minimap, so it follows it. Keys are all prefixed "clock".
local Theme = CW.Theme
local format = string.format

local C = {}
CW.MinimapClock = C

--- Pure: "14:05" / "2:05 PM" (+ ":09" with seconds). `h` 0-23, `m`, `s` 0-59; `h24` true for the 24 h clock.
function C.Format(h, m, s, h24, seconds)
    local suffix = ""
    if not h24 then
        suffix = h >= 12 and " PM" or " AM"
        h = h % 12; if h == 0 then h = 12 end
    end
    local txt = h24 and format("%02d:%02d", h, m) or format("%d:%02d", h, m)
    if seconds then txt = txt .. format(":%02d", s) end
    return txt .. suffix
end

-- shortcut: realm time has no seconds of its own, the local ones are shown; fine unless the realm clock is not on a whole-minute offset.
local function now(source)
    local t = date("*t")
    if source == "realm" and GetGameTime then
        local h, m = GetGameTime()
        return h, m, t.sec, t
    end
    return t.hour, t.min, t.sec, t
end

local SOURCES = { { "local", L["Local time"] }, { "realm", L["Realm time"] } }
local FORMATS = { { "24", L["24 hours"] }, { "12", L["12 hours (AM/PM)"] } }
local COLORS = { { "theme", L["Follow the theme"] }, { "custom", L["Custom colours"] } }
local OUTLINES = { { "", L["None"] }, { "OUTLINE", L["Thin"] }, { "THICKOUTLINE", L["Thick"] } }
local G = L["Clock"]

C.defaults = { clockOn = false, clockSource = "local", clockFormat = "24", clockSeconds = false, clockDate = true, clockPlate = true,
    clockSize = 18, clockFont = "serif", clockOutline = "", clockColors = "theme",
    clockTimeColor = { 1, 0.82, 0.2 }, clockDateColor = { 0.64, 0.58, 0.47 }, clockX = 0, clockY = -86 }
C.options = {
    { key = "clockOn", basic = true, group = G, type = "check", label = L["Show the minimap clock"], hint = L["A clean plate on the minimap showing the time, and optionally the date. The game's own clock is hidden while it is on."] },
    { key = "clockSource", basic = true, group = G, type = "choice", choices = SOURCES, label = L["Time source"], hint = L["Your computer's time, or the realm's."] },
    { key = "clockFormat", basic = true, group = G, type = "choice", choices = FORMATS, label = L["Time format"], hint = L["24 hours or 12 hours with AM/PM."] },
    { key = "clockSeconds", group = G, type = "check", label = L["Show seconds"], hint = L["Adds the seconds to the time."] },
    { key = "clockDate", basic = true, group = G, type = "check", label = L["Show the date"], hint = L["A small line with the day and date under the time."] },
    { key = "clockFont", group = G, type = "choice", choices = Theme.FontChoices(), label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
    { key = "clockSize", basic = true, group = G, type = "number", min = 12, max = 40, step = 1, label = L["Time text size"], hint = L["Size of the time; the date is drawn smaller."] },
    { key = "clockOutline", group = G, type = "choice", choices = OUTLINES, label = L["Outline"], hint = L["Outline around the letters."] },
    { key = "clockPlate", basic = true, group = G, type = "check", label = L["Plate behind the text"], hint = L["A themed panel behind the time; off leaves only the text."] },
    { key = "clockColors", basic = true, group = G, type = "choice", choices = COLORS, label = L["Colours"], hint = L["Follow the theme's gold and grey, or pick your own."] },
    { key = "clockTimeColor", group = G, type = "color", label = L["Time colour"], hint = L["Used when the colours are custom."] },
    { key = "clockDateColor", group = G, type = "color", label = L["Date colour"], hint = L["Used when the colours are custom."] },
    { key = "clockX", group = G, type = "number", min = -400, max = 400, step = 1, label = L["Horizontal position"], hint = L["From the minimap's centre; positive is right. Shift-drag the clock to move it."] },
    { key = "clockY", basic = true, group = G, type = "number", min = -400, max = 400, step = 1, label = L["Vertical position"], hint = L["From the minimap's centre; positive is up. Shift-drag the clock to move it."] },
}
C.subpage = { title = L["Clock"], icon = "list", groups = { G }, desc = L["A themed clock on the minimap: time, date, font, colours and position."] }

local f, lastTxt, lastDate

local function build(db)
    if f then return f end
    f = CreateFrame("Frame", "TemperedWorksMinimapClock", Minimap, "BackdropTemplate")
    f:SetFrameStrata("MEDIUM")
    f:SetFrameLevel(Minimap:GetFrameLevel() + 6)
    Theme.Surface(f, "bg", "border")
    f.time = f:CreateFontString(nil, "OVERLAY")
    f.date = f:CreateFontString(nil, "OVERLAY")
    for _, fs in ipairs({ f.time, f.date }) do
        fs:SetJustifyH("CENTER"); fs:SetShadowOffset(1, -1); fs:SetShadowColor(0, 0, 0, 0.6)
    end
    -- shift-drag moves it; the offsets land in the settings (same convention as the skin's minimap buttons)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(fr)
        if not (IsShiftKeyDown and IsShiftKeyDown()) then return end
        fr:SetScript("OnUpdate", function()
            local cx, cy = GetCursorPosition()
            local sc, mx, my = Minimap:GetEffectiveScale(), Minimap:GetCenter()
            if not (mx and my and sc) then return end
            db.clockX, db.clockY = math.floor(cx / sc - mx + 0.5), math.floor(cy / sc - my + 0.5)
            fr:ClearAllPoints(); fr:SetPoint("CENTER", Minimap, "CENTER", db.clockX, db.clockY)
        end)
    end)
    f:SetScript("OnDragStop", function(fr) fr:SetScript("OnUpdate", nil) end)
    return f
end

--- Colours from the theme or the settings (cheap, so it also runs each tick: a theme change is picked up).
local function colors(db)
    if db.clockColors == "custom" then
        local t, d = db.clockTimeColor or { 1, 1, 1 }, db.clockDateColor or { 1, 1, 1 }
        f.time:SetTextColor(t[1], t[2], t[3]); f.date:SetTextColor(d[1], d[2], d[3])
    else
        f.time:SetTextColor(Theme.Color("goldBright")); f.date:SetTextColor(Theme.Color("muted"))
    end
end

--- Size, anchors and fonts from the settings.
local function layout(db)
    local fr = build(db)
    local size = db.clockSize or 18
    local path = Theme.FontPath(db.clockFont) or STANDARD_TEXT_FONT
    local flags = db.clockOutline or ""
    local dsize = math.max(9, math.floor(size * 0.55))
    for _, fs in ipairs({ fr.time, fr.date }) do
        local sz = fs == fr.time and size or dsize
        if fs:SetFont(path, sz, flags) == false then fs:SetFont(STANDARD_TEXT_FONT, sz, flags) end
    end
    -- widest text keeps the plate steady while the digits change
    local h24 = db.clockFormat == "24"
    fr.time:SetText(C.Format(h24 and 23 or 10, 59, 59, h24, db.clockSeconds))
    local tw = fr.time:GetStringWidth() or size * 3
    fr.date:SetShown(db.clockDate)
    local h = size + 10 + (db.clockDate and dsize + 3 or 0)
    local w = math.max(tw + 20, 60)
    fr:SetSize(w, h)
    fr.time:SetWidth(w); fr.date:SetWidth(w)
    fr.time:ClearAllPoints(); fr.time:SetPoint("TOP", fr, "TOP", 0, -5)
    fr.date:ClearAllPoints(); fr.date:SetPoint("BOTTOM", fr, "BOTTOM", 0, 4)
    fr:ClearAllPoints()
    fr:SetPoint("CENTER", Minimap, "CENTER", db.clockX or 0, db.clockY or -86)
    -- plate off: only the text stays (skinned frames keep their art in child textures)
    if fr.skin then
        fr.skin:SetShown(db.clockPlate)
    elseif db.clockPlate then
        Theme.SetFill(fr, "bg"); Theme.SetBorderColor(fr, "border")
    else
        fr:SetBackdropColor(0, 0, 0, 0); fr:SetBackdropBorderColor(0, 0, 0, 0)
    end
    colors(db)
    lastTxt, lastDate = nil, nil
end

--- Is the clock wanted (module enabled and the sub-module switched on)? Used by the Minimap module to hide the game's own clock.
function C.Wanted(enabled, db) return (enabled and db.clockOn and Minimap) and true or false end

--- Show / hide and relayout from the settings (called when the Minimap module refreshes).
function C.Apply(enabled, db)
    if C.Wanted(enabled, db) then
        layout(db); f:Show(); C.Tick(db)
    elseif f then
        f:Hide()
    end
end

--- Text update from the Minimap module's ticker.
function C.Tick(db)
    if not (f and f:IsShown()) then return end
    local h, m, s, t = now(db.clockSource)
    local txt = C.Format(h, m, s, db.clockFormat == "24", db.clockSeconds)
    if txt ~= lastTxt then lastTxt = txt; f.time:SetText(txt) end
    if db.clockDate then
        local d = date("%a %d %b", time(t))
        if d ~= lastDate then lastDate = d; f.date:SetText(d) end
    end
    colors(db)
end
