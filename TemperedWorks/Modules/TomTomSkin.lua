local ADDON_NAME, CW = ...
local L = CW.L

-- TomTomSkin: dresses the arrow of TomTom (the "crazy arrow", frame TomTomCrazyArrow) like the rest of the interface.
-- TomTom keeps doing everything it does (position, distance, colours, its own options); this module only
--   * hides TomTom's sprite-sheet arrow (alpha 0, never Hide()) and draws a rotated arrow of ours in its place,
--   * puts a TemperedWorks panel behind the arrow and its texts,
--   * restyles the three texts (title, distance, ETA): font, size, colour, outline, visibility.
-- TomTom's arrow is a 9 x 12 sprite sheet (cells of 56 x 42 on a 512 px texture, 108 orientations): the rotation is read back
-- from the texture coordinates TomTom sets each frame, so no TomTom function is called. Everything put back when the module is off.
local Theme = CW.Theme
local floor, max, pi = math.floor, math.max, math.pi

local T = {}
CW.TomTomSkin = T

--- Pure: rotation in radians (counter-clockwise, like Texture:SetRotation) of the sprite cell whose upper-left texture
--- coordinate is (ulx, uly). nil coordinates (arrival texture, not drawn yet) read as "pointing up".
function T.CellAngle(ulx, uly)
    if not (ulx and uly) then return 0 end
    local col, row = floor(ulx * 512 / 56 + 0.5), floor(uly * 512 / 42 + 0.5)
    return ((row * 9 + col) % 108) / 108 * 2 * pi
end

--- Pure: height above and below the 42 px arrow box that the panel must add (title above, up to two lines below).
function T.Margins(db)
    local over = max(0, ((db.arrowSize or 48) - 42) / 2)
    local top = db.showTitle and ((db.titleSize or 12) + 10) or 6
    local lines = (db.showDistance and 1 or 0) + (db.showEta and 1 or 0)
    local bottom = lines > 0 and (lines * ((db.textSize or 11) + 3) + 8) or 6
    return top + over, bottom + over
end

local COLOR_MODES = {
    { "tomtom", L["Follow TomTom's colour"] },
    { "gold", L["Theme gold"] },
    { "custom", L["Custom colour"] },
}
local A, P, X = L["Arrow"], L["Panel"], L["Texts"]

local M = CW.Modules.Register("TomTomSkin", {
    category = "world",
    title = L["TomTom arrow"],
    desc = L["Restyles TomTom's arrow and its texts to match the interface. Needs the TomTom addon."],
    icon = "arrow",
    default = false,
    defaults = {
        arrowSize = 48, colorMode = "tomtom", arrowColor = { 1, 0.82, 0.2 }, reverse = false,
        panel = true, panelOpacity = 80,
        font = "default", outline = true, titleSize = 12, textSize = 11,
        titleColor = { 1, 0.82, 0 }, textColor = { 1, 1, 1 },
        showTitle = true, showDistance = true, showEta = true,
    },
    options = {
        { key = "arrowSize", basic = true, group = A, type = "number", min = 24, max = 96, step = 2, label = L["Arrow size"], hint = L["Size of the arrow in pixels."] },
        { key = "colorMode", basic = true, group = A, type = "choice", choices = COLOR_MODES, label = L["Arrow colour"], hint = L["TomTom turns its arrow from red to green as you get closer; keep that, or use a fixed colour."] },
        { key = "arrowColor", group = A, type = "color", label = L["Custom arrow colour"], hint = L["Used when the arrow colour is set to custom."] },
        { key = "reverse", group = A, type = "check", label = L["Reverse the rotation"], hint = L["Turn this on if the arrow turns the wrong way."] },
        { key = "panel", basic = true, group = P, type = "check", label = L["Panel behind the arrow"], hint = L["A TemperedWorks panel behind the arrow and its texts."] },
        { key = "panelOpacity", group = P, type = "number", min = 0, max = 100, step = 5, label = L["Panel opacity (%)"], hint = L["How opaque the panel is."] },
        { key = "font", group = X, type = "choice", choices = Theme.FontChoices(), label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
        { key = "outline", group = X, type = "check", label = L["Outline"], hint = L["Draw the texts with a thin outline."] },
        { key = "titleSize", group = X, type = "number", min = 8, max = 24, step = 1, label = L["Title size"], hint = L["Size of the waypoint name."] },
        { key = "textSize", group = X, type = "number", min = 8, max = 24, step = 1, label = L["Distance and ETA size"], hint = L["Size of the distance and arrival time lines."] },
        { key = "titleColor", group = X, type = "color", label = L["Title colour"], hint = L["Colour of the waypoint name."] },
        { key = "textColor", group = X, type = "color", label = L["Distance and ETA colour"], hint = L["Colour of the distance and arrival time lines."] },
        { key = "showTitle", basic = true, group = X, type = "check", label = L["Show the title"], hint = L["The waypoint name above the arrow."] },
        { key = "showDistance", basic = true, group = X, type = "check", label = L["Show the distance"], hint = L["The distance under the arrow."] },
        { key = "showEta", group = X, type = "check", label = L["Show the arrival time"], hint = L["The estimated time of arrival under the distance."] },
    },
})
T.mod = M

local f, sk -- TomTom's frame, ours (panel + arrow)
local orig = {} -- what TomTom had, put back when the module turns off
local lastAngle, lastR, lastG, lastB, lastW, tick

local TEXTS = { "title", "status", "tta" }

local function fontPath(db) return Theme.FontPath(db.font) or STANDARD_TEXT_FONT end

--- Re-anchor and restyle everything from the settings.
local function apply()
    if not (f and sk) then return end
    local db = M.db
    local size = db.arrowSize
    local over = max(0, (size - 42) / 2)
    sk.arrow:SetSize(size, size)
    sk.arrow:ClearAllPoints(); sk.arrow:SetPoint("CENTER", f, "CENTER", 0, 0)
    local flags = db.outline and "OUTLINE" or ""
    local path = fontPath(db)
    for _, k in ipairs(TEXTS) do
        local fs = f[k]
        if fs then
            local sz = k == "title" and db.titleSize or db.textSize
            if fs:SetFont(path, sz, flags) == false then fs:SetFont(STANDARD_TEXT_FONT, sz, flags) end
            local c = k == "title" and db.titleColor or db.textColor
            fs:SetTextColor(c[1], c[2], c[3])
            fs:SetJustifyH("CENTER")
            fs:SetAlpha(((k == "title" and db.showTitle) or (k == "status" and db.showDistance) or (k == "tta" and db.showEta)) and 1 or 0)
        end
    end
    if f.title then f.title:ClearAllPoints(); f.title:SetPoint("BOTTOM", f, "TOP", 0, over + 4) end
    if f.status then f.status:ClearAllPoints(); f.status:SetPoint("TOP", f, "BOTTOM", 0, -(over + 4)) end
    if f.tta then
        f.tta:ClearAllPoints()
        if db.showDistance and f.status then f.tta:SetPoint("TOP", f.status, "BOTTOM", 0, -2)
        else f.tta:SetPoint("TOP", f, "BOTTOM", 0, -(over + 4)) end
    end
    local top, bottom = T.Margins(db)
    sk.panel:ClearAllPoints()
    sk.panel:SetPoint("TOP", f, "TOP", 0, top) -- one point per edge: the width follows the texts (see update)
    sk.panel:SetPoint("BOTTOM", f, "BOTTOM", 0, -bottom)
    sk.panel:SetAlpha(db.panelOpacity / 100)
    sk.panel:SetShown(db.panel)
    f.arrow:SetAlpha(0)
    lastAngle, lastR, lastW = nil, nil, nil -- force the next update to redo rotation, colour and width
end

local function arrowColor(db)
    if db.colorMode == "gold" then return Theme.Color("gold") end
    if db.colorMode == "custom" then local c = db.arrowColor; return c[1], c[2], c[3] end
    local r, g, b = f.arrow:GetVertexColor()
    return r, g, b
end

--- After each of TomTom's own updates: copy its rotation and colour onto our arrow, keep its sprite hidden, size the panel.
local function update(_, elapsed)
    local db = M.db
    if not (M.enabled and sk) then return end
    if f.arrow:GetAlpha() ~= 0 then f.arrow:SetAlpha(0) end
    local a = T.CellAngle(f.arrow:GetTexCoord())
    if a ~= lastAngle then
        lastAngle = a
        sk.arrow:SetRotation(db.reverse and -a or a)
    end
    local r, g, b = arrowColor(db)
    if r ~= lastR or g ~= lastG or b ~= lastB then
        lastR, lastG, lastB = r, g, b
        sk.arrow:SetVertexColor(r, g, b)
    end
    tick = (tick or 0) + (elapsed or 0)
    if tick > 0.25 then -- the texts change rarely: the panel width is looked at four times a second
        tick = 0
        local w = max(db.arrowSize, 56)
        for _, k in ipairs(TEXTS) do
            local fs = f[k]
            if fs and fs:GetAlpha() > 0 then w = max(w, fs:GetStringWidth() or 0) end
        end
        w = floor(w + 24)
        if w ~= lastW then lastW = w; sk.panel:SetWidth(w) end
    end
end

--- TomTom's arrow texture: the `arrow` field when it has one, else the first texture of its frame (its path can be a file ID).
local function findArrow(fr)
    if fr.arrow then return fr.arrow end
    if not fr.GetRegions then return end
    for _, r in ipairs({ fr:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then return r end
    end
end

local function attach()
    if sk then return true end
    f = _G.TomTomCrazyArrow
    if not (f and f.CreateTexture and f.HookScript) then return false end
    f.arrow = findArrow(f)
    if not f.arrow then return false end
    for _, k in ipairs(TEXTS) do
        local fs = f[k]
        if fs and fs.GetFont then
            local path, size, flags = fs:GetFont()
            local r, g, b = fs:GetTextColor()
            local p, rel, rp, x, y = fs:GetPoint()
            orig[k] = { path = path, size = size, flags = flags, r = r, g = g, b = b, p = p, rel = rel, rp = rp, x = x, y = y }
        end
    end
    sk = {}
    sk.panel = CreateFrame("Frame", nil, f, "BackdropTemplate")
    sk.panel:SetFrameLevel(max(0, f:GetFrameLevel() - 1)) -- under the arrow and the texts, which live on TomTom's frame
    Theme.Surface(sk.panel, "bg", "border")
    sk.arrow = f:CreateTexture(nil, "OVERLAY", nil, 7)
    sk.arrow:SetTexture(Theme.IconPath("navarrow"))
    f:HookScript("OnUpdate", CW.Modules.Wrap("TomTomSkin update", update))
    return true
end

--- Give TomTom's frame back exactly as it was.
local function restore()
    if not sk then return end
    sk.panel:Hide(); sk.arrow:Hide()
    f.arrow:SetAlpha(1)
    for k, o in pairs(orig) do
        local fs = f[k]
        if fs and o.path then
            fs:SetFont(o.path, o.size, o.flags)
            fs:SetTextColor(o.r, o.g, o.b)
            fs:SetAlpha(1)
            if o.p then fs:ClearAllPoints(); fs:SetPoint(o.p, o.rel, o.rp, o.x, o.y) end
        end
    end
end

function M:OnEnable()
    if attach() then sk.arrow:Show(); apply() end
end
function M:OnDisable() restore() end
function M:OnOption() if sk then apply() end end

-- TomTom may build its frame after this module enabled: look again until it is there.
M:Every(1, function()
    if not sk and attach() then sk.arrow:Show(); apply() end
end)

-- /tw tomtom: a TomTom waypoint for a quick look at the result (TomTom's own /way works too).
CW.Modules.RegisterCommand(M, "tomtom", function(self)
    local fr = _G.TomTomCrazyArrow
    print(string.format("|cffd4af37TemperedWorks:|r module %s, TomTom frame %s, skin %s. Try |cffffffff/way 50 50|r.",
        self.enabled and "on" or "OFF (enable it in Settings > Modules)", fr and "found" or "not found", sk and "attached" or "not attached"))
    if sk then print("  texcoord: " .. table.concat({ fr.arrow:GetTexCoord() }, ", ")) end
    if fr and not sk then
        local n = {}
        for k, v in pairs(fr) do if type(v) == "table" and v.GetObjectType then n[#n + 1] = k .. "=" .. v:GetObjectType() end end
        print("  TomTomCrazyArrow fields: " .. table.concat(n, ", "))
        for i, r in ipairs({ fr.GetRegions and fr:GetRegions() }) do
            print(string.format("  region %d: %s %s", i, tostring(r.GetObjectType and r:GetObjectType()), tostring(r.GetTexture and r:GetTexture() or "")))
        end
    end
end)
