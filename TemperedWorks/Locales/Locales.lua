local ADDON_NAME, CW = ...

-- Localization: the English text is the key. Missing translations fall back to the key itself,
-- so any client language works (unsupported ones just read English). Supported: enUS, frFR.
local L = setmetatable({}, { __index = function(_, key) return key end })
CW.L = L
CW.locale = GetLocale and GetLocale() or "enUS"

-- Upper-case that also handles the accented letters of French (Lua's upper() leaves UTF-8 accents alone).
local ACCENTS = {
    ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["û"] = "Û", ["ù"] = "Ù", ["œ"] = "Œ",
}
function CW.Upper(text)
    text = text:upper()
    for lower, upper in pairs(ACCENTS) do text = text:gsub(lower, upper) end
    return text
end
