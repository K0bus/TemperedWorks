local ADDON_NAME, CW = ...
local L = CW.L

-- Buttons: the look of the game's action buttons. Short key names ("S1", "C-F", "M4"), optional hidden key and macro texts, and a thin
-- themed border around each icon. The buttons are only restyled: never moved, hidden or replaced (the game keeps them secure).
local Theme = CW.Theme
local gsub, find = string.gsub, string.find

local SHAPE_ART = { disc = "featherDisc", square = "featherSquare", ink = "featherInk", side = "featherSide", octagon = "featherOctagon", soft = "featherSoft" }
local SHAPES = { { "none", L["Frame (default)"] }, { "disc", L["Soft vignette"] }, { "square", L["Soft square"] }, { "ink", L["Ink edge"] },
    { "side", L["Side fade"] }, { "octagon", L["Soft octagon"] }, { "soft", L["Wide fade"] } }
-- the game's bars by button name prefix; each can override the global edge
local BARS = {
    { "ActionButton", "main", L["Bar 1"] }, { "MultiBarBottomLeftButton", "bl", L["Bar 2"] }, { "MultiBarBottomRightButton", "br", L["Bar 3"] },
    { "MultiBarRightButton", "right", L["Bar 4"] }, { "MultiBarLeftButton", "left", L["Bar 5"] }, { "MultiBar5Button", "bar6", L["Bar 6"] },
    { "MultiBar6Button", "bar7", L["Bar 7"] }, { "MultiBar7Button", "bar8", L["Bar 8"] }, { "StanceButton", "stance", L["Stance bar"] },
    { "PetActionButton", "pet", L["Pet bar"] },
}
local barId, defaults, options = {}, { shortKeys = true, hideKeys = false, hideNames = false, border = true, keySize = 12, shape = "none", stateGlow = true, shapeSweep = true, activeColor = { 1, 0.82, 0.2 },
    equippedColor = { 0.3, 0.9, 0.4 }, procColor = { 1, 0.5, 0.1 }, glow = 6, glowAlpha = 70, styles = {} }, {}
local perBar = { { "inherit", L["Same as all bars"] } }
for _, sh in ipairs(SHAPES) do perBar[#perBar + 1] = sh end

local base = {
        { key = "stylesOpen", basic = true, group = L["Design presets"], type = "action", label = L["Design presets"], button = L["Presets..."],
          hint = L["Apply a ready-made look to the bars and cooldowns, or save your own."],
          run = function() CW.Settings.OpenStyles() end },
        { key = "shortKeys", basic = true, group = L["Texts"], type = "check", label = L["Short key names"], hint = L["Shift-1 becomes S1, Ctrl-F becomes C-F, mouse buttons M4..."] },
        { key = "hideKeys", basic = true, group = L["Texts"], type = "check", label = L["Hide key names"], hint = L["No key text on the buttons."] },
        { key = "hideNames", basic = true, group = L["Texts"], type = "check", label = L["Hide macro names"], hint = L["No macro name on the buttons."] },
        { key = "keySize", group = L["Texts"], type = "number", min = 8, max = 20, step = 1, label = L["Key text size"], hint = L["Size of the key text."] },
        { key = "border", basic = true, group = L["Appearance"], type = "check", label = L["Themed border"], hint = L["A thin border in the theme's colour around each icon."] },
        { key = "shape", basic = true, group = L["Appearance"], type = "shape", label = L["Icon edge"], art = SHAPE_ART, choices = SHAPES,
          hint = L["Replaces the frame: the spell texture itself fades out towards its edge. Takes the place of the themed border."] },
        { key = "shapeSweep", basic = true, group = L["Appearance"], type = "check", label = L["Sweep follows the edge"],
          hint = L["The recharge sweep takes the shape of the faded icon edge instead of a square."] },
        { key = "stateGlow", basic = true, group = L["States"], type = "check", label = L["Coloured glow"],
          hint = L["With a faded icon edge, the game's square state frames are replaced by a glow in the icon's shape."] },
        { key = "activeColor", basic = true, group = L["States"], type = "color", label = L["Active colour"], hint = L["A spell being cast or a toggled ability."] },
        { key = "equippedColor", basic = true, group = L["States"], type = "color", label = L["Equipped colour"], hint = L["An equipped item on the bar."] },
        { key = "procColor", basic = true, group = L["States"], type = "color", label = L["Proc colour"], hint = L["An ability lit up by a proc."] },
        { key = "glow", group = L["States"], type = "number", min = 2, max = 14, step = 1, label = L["Glow size"], hint = L["How far the glow reaches past the icon, in pixels."] },
        { key = "glowAlpha", group = L["States"], type = "number", min = 20, max = 100, step = 10, label = L["Glow strength (%)"], hint = L["How opaque the glow is."] },
}
for _, o in ipairs(base) do options[#options + 1] = o end
for _, b in ipairs(BARS) do
    barId[b[1]] = b[2]
    defaults["shape_" .. b[2]] = "inherit"
    options[#options + 1] = { key = "shape_" .. b[2], group = L["Icon edge per bar"], type = "shape", label = b[3], art = SHAPE_ART, choices = perBar, size = 26,
        hint = L["Overrides the icon edge for this bar only."] }
end

local B = CW.Modules.Register("Buttons", {
    category = "interface",
    title = L["Action buttons"],
    desc = L["Short key names, optional hidden key and macro texts and a themed border on the game's action buttons."],
    icon = "star",
    default = false,
    defaults = defaults,
    options = options,
})

B.SHAPE_ART = SHAPE_ART -- for the design presets' preview and the Auras module
B.SHAPES = SHAPES

--- Pure: shorten a displayed key. `map` = ordered { { pattern, replacement } } (patterns are Lua patterns).
function B.Short(text, map)
    if not text or text == "" then return text end
    for _, m in ipairs(map) do text = gsub(text, m[1], m[2]) end
    return text
end

local function esc(s) return (gsub(s, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end

--- The substitutions, from the client's own words for the keys (English when a constant is missing).
function B.Map()
    local g = _G
    local function word(const, fallback) return esc(type(g[const]) == "string" and g[const] or fallback) end
    local map = {
        { word("SHIFT_KEY_TEXT", "Shift") .. "%-", "S" }, { word("CTRL_KEY_TEXT", "Ctrl") .. "%-", "C" }, { word("ALT_KEY_TEXT", "Alt") .. "%-", "A" },
        { word("KEY_MOUSEWHEELUP", "Mouse Wheel Up"), "WU" }, { word("KEY_MOUSEWHEELDOWN", "Mouse Wheel Down"), "WD" },
        { word("KEY_NUMPAD0", "Num Pad 0"):gsub("0$", "(%%d)"), "N%1" }, { word("KEY_SPACE", "Spacebar"), "Sp" },
    }
    -- "Button 4" / "Bouton souris 4": the client's word for a mouse button, then its number
    local btn = type(g.KEY_BUTTON4) == "string" and g.KEY_BUTTON4:gsub("%s*%d+$", "") or "Button"
    map[#map + 1] = { esc(btn) .. "%s*(%d+)", "M%1" }
    return map
end

--- Fades the icon's edge with a mask (shape = a SHAPE_ART key), or takes the mask off ("none"). The game's own square frame is dimmed while masked.
local function shapeIcon(btn, shape)
    local icon, art = btn.icon, SHAPE_ART[shape]
    if not (icon and icon.AddMaskTexture and btn.CreateMaskTexture) then return end
    if art and not btn.twMask then
        btn.twMask = btn:CreateMaskTexture()
        if btn.twMask then btn.twMask:SetAllPoints(icon) end
    end
    local mask = btn.twMask
    if not mask then return end
    if art then
        mask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        if not btn.twMasked then btn.twMasked = true; pcall(icon.AddMaskTexture, icon, mask) end -- a texture takes 3 masks at most: once
    elseif btn.twMasked then
        btn.twMasked = nil
        pcall(icon.RemoveMaskTexture, icon, mask)
    end
    local frame = btn.NormalTexture or (btn.GetNormalTexture and btn:GetNormalTexture())
    if frame and frame.SetAlpha then frame:SetAlpha(art and 0 or 1) end
    -- the game's empty-slot art is dimmed above: a faint slot of the same shape shows where to drop while the cursor holds a spell or item
    if art and not btn.twSlot and btn.CreateTexture then
        btn.twSlot = btn:CreateTexture(nil, "BACKGROUND")
        btn.twSlot:SetAllPoints(icon)
        btn.twSlot:SetTexture(Theme.WHITE)
        btn.twSlot:SetVertexColor(1, 1, 1, 0.22)
        pcall(btn.twSlot.AddMaskTexture, btn.twSlot, mask)
    end
    -- state glow: a coloured blob behind the icon, in the same shape, a few pixels larger
    if art and not btn.twGlow and btn.CreateMaskTexture then
        btn.twGlow = btn:CreateTexture(nil, "BACKGROUND", nil, -2)
        btn.twGlow:SetTexture(Theme.WHITE)
        btn.twGlowMask = btn:CreateMaskTexture()
        pcall(btn.twGlow.AddMaskTexture, btn.twGlow, btn.twGlowMask)
        btn.twGlow:Hide()
    end
    if art and btn.twGlow then
        local pad = B.db.glow
        for _, r in ipairs({ btn.twGlow, btn.twGlowMask }) do
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", icon, "TOPLEFT", -pad, pad); r:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", pad, -pad)
        end
        btn.twGlowMask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    end
    btn.twShaped = art ~= nil
    B.ShowSlot(btn)
    B.UpdateState(btn)
end

--- Which state the button shows, by priority: proc, equipped item, active (checked). nil = none.
local function stateKey(btn)
    local o = btn.overlay or btn.SpellActivationAlert
    if o and o.IsShown and o:IsShown() then return "proc" end
    if btn.Border and btn.Border.IsShown and btn.Border:IsShown() then return "equipped" end
    if btn.GetChecked and btn:GetChecked() then return "active" end
end

--- The game's square state art is dimmed on a shaped button and the glow takes its colour from the state.
function B.UpdateState(btn)
    local shaped = btn.twShaped and B.db.stateGlow
    local a = shaped and 0 or 1
    local ck = btn.GetCheckedTexture and btn:GetCheckedTexture()
    local ov = btn.overlay or btn.SpellActivationAlert -- no temp table: this runs for every action button, 5x a second
    if btn.Border and btn.Border.SetAlpha then btn.Border:SetAlpha(a) end
    if ck and ck.SetAlpha then ck:SetAlpha(a) end
    if ov and ov.SetAlpha then ov:SetAlpha(a) end
    if not btn.twGlow then return end
    local key = shaped and stateKey(btn)
    if key then
        local c = B.db[key .. "Color"]
        btn.twGlow:SetVertexColor(c[1], c[2], c[3], B.db.glowAlpha / 100)
        btn.twGlow:Show()
    else
        btn.twGlow:Hide()
    end
end

--- True while the cursor carries a spell, item or macro (the game's grid events keep it current).
B.grid = false
function B.ShowSlot(btn)
    if btn.twSlot then btn.twSlot:SetShown(btn.twShaped and B.grid) end
end

local map
local function restyle(self, btn)
    local db = self.db
    local hk = btn.HotKey
    if hk then
        hk:SetAlpha(db.hideKeys and 0 or 1)
        if not db.hideKeys then
            local ok, t = pcall(hk.GetText, hk)
            if db.shortKeys and ok and t and t ~= "" and t ~= (RANGE_INDICATOR or "") then hk:SetText(B.Short(t, map)) end
            local font, _, flags = hk:GetFont()
            if font then hk:SetFont(font, db.keySize, flags) end
        end
    end
    if btn.Name then btn.Name:SetAlpha(db.hideNames and 0 or 1) end
    local shape = db["shape_" .. (barId[(btn:GetName() or ""):gsub("%d+$", "")] or "")]
    if shape == nil or shape == "inherit" then shape = db.shape end
    local shaped = SHAPE_ART[shape] ~= nil
    shapeIcon(btn, shape)
    -- the recharge sweep is drawn through a texture: our mask gives it the icon's shape, a plain square gives the game's look back
    local name = btn:GetName()
    local cd = btn.cooldown or (name and _G[name .. "Cooldown"])
    if cd and cd.SetSwipeTexture then
        local tex = (shaped and db.shapeSweep) and Theme.Art[SHAPE_ART[shape]] or Theme.WHITE
        pcall(cd.SetSwipeTexture, cd, tex, 0, 0, 0, (CW.Modules.Get("Cooldowns").db.swipeAlpha or 80) / 100)
    end
    if db.border and not shaped and not btn.twBorder and CreateFrame and btn.CreateTexture then
        local f = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        f:SetAllPoints(btn.icon or btn)
        f:EnableMouse(false)
        f:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
        btn.twBorder = f
    end
    if btn.twBorder then
        btn.twBorder:SetShown(db.border and not shaped)
        if db.border and not shaped then btn.twBorder:SetBackdropBorderColor(Theme.Color("border")) end
    end
end

function B:Apply()
    if not self.enabled then return end
    map = map or B.Map()
    CW.EachActionButton(function(btn)
        local ok, err = pcall(restyle, self, btn)
        if not ok then CW.Errors.Note(self, err) end
        if not btn.twHooked and hooksecurefunc and btn.UpdateHotkeys then -- the game rewrites the key text: shorten again after it
            btn.twHooked = true
            hooksecurefunc(btn, "UpdateHotkeys", function() if B.enabled then pcall(restyle, B, btn) end end)
        end
    end)
end
B.OnOption = B.Apply

function B:OnEnable() B.grid = GetCursorInfo and GetCursorInfo() ~= nil or false; self:Apply() end
-- hidden bars are skipped (unused bars hold half the buttons): a button shown again is caught by the next tick
local function tickButton(btn) if btn:IsShown() then pcall(B.UpdateState, btn) end end
B:Every(0.2, function() CW.EachActionButton(tickButton) end)
B:On("ACTIONBAR_SHOWGRID", function() B.grid = true; CW.EachActionButton(B.ShowSlot) end)
B:On("ACTIONBAR_HIDEGRID", function() B.grid = false; CW.EachActionButton(B.ShowSlot) end)
if hooksecurefunc and _G.ActionButton_UpdateHotkeys then
    hooksecurefunc("ActionButton_UpdateHotkeys", function(btn) if B.enabled and map and btn then pcall(restyle, B, btn) end end)
end
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_BINDINGS", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORMS" }) do
    B:On(ev, function(self) self:Apply() end)
end
