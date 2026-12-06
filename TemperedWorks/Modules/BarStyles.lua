local ADDON_NAME, CW = ...
local L = CW.L

-- BarStyles: design presets for the action bars. A style is a snapshot of the look settings of Buttons (icon edge, per-bar edges, state glow)
-- and Cooldowns (font, colours, position, sweep); texts and behaviour options are left alone. Built-in styles list only what differs from
-- the modules' defaults; the player's own are saved in Buttons' account settings (db.styles) as full snapshots.
local BS = {}
CW.BarStyles = BS

local EXCLUDE = { -- settings that are not "look"
    Buttons = { shortKeys = true, hideKeys = true, hideNames = true, keySize = true, styles = true },
    Cooldowns = { minDuration = true },
}

local function copy(v)
    if type(v) ~= "table" then return v end
    local c = {}
    for k, x in pairs(v) do c[k] = copy(x) end
    return c
end

local function keysOf(name)
    local m, out = CW.Modules.Get(name), {}
    for k in pairs(m and m.def.defaults or {}) do if not EXCLUDE[name][k] then out[#out + 1] = k end end
    table.sort(out)
    return out
end

BS.BUILTIN = {
    { name = L["Forge frame"], buttons = {}, cooldowns = {} },
    { name = L["Mist"], buttons = { shape = "disc", glow = 6 }, cooldowns = {} },
    { name = L["Ink"], buttons = { shape = "ink", glow = 8, glowAlpha = 80, activeColor = { 1, 0.7, 0.2 } },
      cooldowns = { font = "morpheus", size = 16, anchor = "CENTER", swipeAlpha = 70 } },
    { name = L["Clean steel"], buttons = { shape = "square", glow = 4, glowAlpha = 60, activeColor = { 0.6, 0.8, 1 }, equippedColor = { 0.7, 0.9, 1 } },
      cooldowns = { font = "narrow", size = 11, anchor = "BOTTOMRIGHT", offsetX = -2, offsetY = 2, edge = true, swipeAlpha = 60 } },
    { name = L["Soft glow"], buttons = { shape = "soft", glow = 10, glowAlpha = 80 },
      cooldowns = { anchor = "BOTTOM", offsetY = 4, outline = true } },
}

--- The current look of both modules, as a style table { Buttons = { key = value }, Cooldowns = { ... } }.
function BS.Capture()
    local s = {}
    for name in pairs(EXCLUDE) do
        local m = CW.Modules.Get(name)
        s[name] = {}
        if m and m.db then for _, k in ipairs(keysOf(name)) do s[name][k] = copy(m.db[k]) end end
    end
    return s
end

--- Writes a style over the modules' settings (keys it does not list go back to the module defaults) and re-applies them.
function BS.Apply(style)
    for name in pairs(EXCLUDE) do
        local m = CW.Modules.Get(name)
        if m and m.db then
            local vals = style[name] or {}
            for _, k in ipairs(keysOf(name)) do
                local v = vals[k]
                if v == nil then v = m.def.defaults[k] end
                m.db[k] = copy(v)
            end
            if m.Apply then pcall(m.Apply, m) end
        end
    end
end

--- The full values a style gives each module (listed keys, the module defaults for the rest): { Buttons = {...}, Cooldowns = {...} }.
function BS.Resolve(style)
    local out = {}
    for name in pairs(EXCLUDE) do
        local m, vals = CW.Modules.Get(name), style[name] or {}
        out[name] = {}
        for _, k in ipairs(keysOf(name)) do
            local v = vals[k]
            if v == nil then v = m.def.defaults[k] end
            out[name][k] = copy(v)
        end
    end
    return out
end

local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

--- True when the modules' current look is exactly this style.
function BS.Matches(style) return same(BS.Capture(), BS.Resolve(style)) end

local function userStyles() return CW.Modules.Get("Buttons").db.styles end

--- List of { name, style, builtin } : the built-in styles, then the player's own by name.
function BS.List()
    local out = {}
    for _, b in ipairs(BS.BUILTIN) do out[#out + 1] = { name = b.name, style = { Buttons = b.buttons, Cooldowns = b.cooldowns }, builtin = true } end
    local names = {}
    for n in pairs(userStyles()) do names[#names + 1] = n end
    table.sort(names)
    for _, n in ipairs(names) do out[#out + 1] = { name = n, style = userStyles()[n] } end
    return out
end

--- Saves the current look under `name` (an existing own style of that name is replaced). Returns false for an empty name.
function BS.Save(name)
    name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return false end
    userStyles()[name] = BS.Capture()
    return true
end

function BS.Delete(name) userStyles()[name] = nil end
