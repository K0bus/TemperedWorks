local ADDON_NAME, CW = ...
local L = CW.L

-- Buttons: the look of the game's action buttons. Short key names ("S1", "C-F", "M4"), optional hidden key and macro texts, and a thin
-- themed border around each icon. The buttons are only restyled: never moved, hidden or replaced (the game keeps them secure).
local Theme = CW.Theme
local gsub, find = string.gsub, string.find

local B = CW.Modules.Register("Buttons", {
    category = "interface",
    title = L["Action buttons"],
    desc = L["Short key names, optional hidden key and macro texts and a themed border on the game's action buttons."],
    icon = "star",
    default = false,
    defaults = { shortKeys = true, hideKeys = false, hideNames = false, border = true, keySize = 12 },
    options = {
        { key = "shortKeys", basic = true, group = L["Texts"], type = "check", label = L["Short key names"], hint = L["Shift-1 becomes S1, Ctrl-F becomes C-F, mouse buttons M4..."] },
        { key = "hideKeys", basic = true, group = L["Texts"], type = "check", label = L["Hide key names"], hint = L["No key text on the buttons."] },
        { key = "hideNames", basic = true, group = L["Texts"], type = "check", label = L["Hide macro names"], hint = L["No macro name on the buttons."] },
        { key = "keySize", group = L["Texts"], type = "number", min = 8, max = 20, step = 1, label = L["Key text size"], hint = L["Size of the key text."] },
        { key = "border", basic = true, group = L["Appearance"], type = "check", label = L["Themed border"], hint = L["A thin border in the theme's colour around each icon."] },
    },
})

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
    if db.border and not btn.twBorder and CreateFrame and btn.CreateTexture then
        local f = CreateFrame("Frame", nil, btn, "BackdropTemplate")
        f:SetAllPoints(btn.icon or btn)
        f:EnableMouse(false)
        f:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
        btn.twBorder = f
    end
    if btn.twBorder then
        btn.twBorder:SetShown(db.border)
        if db.border then btn.twBorder:SetBackdropBorderColor(Theme.Color("border")) end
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

function B:OnEnable() self:Apply() end
if hooksecurefunc and _G.ActionButton_UpdateHotkeys then
    hooksecurefunc("ActionButton_UpdateHotkeys", function(btn) if B.enabled and map and btn then pcall(restyle, B, btn) end end)
end
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_BINDINGS", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORMS" }) do
    B:On(ev, function(self) self:Apply() end)
end
