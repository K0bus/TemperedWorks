local ADDON_NAME, CW = ...

-- Favorites: own per-character store (authoritative), written through to Blizzard's favorite flag.
local F = {}
CW.Favorites = F

local function store()
    CW.charDB.favorites = CW.charDB.favorites or {}
    return CW.charDB.favorites
end

--- `fallback` is the recipe info's own favorite flag, used until the player toggles it here.
function F.IsFavorite(id, fallback)
    local v = store()[id]
    if v == nil then return fallback and true or false end
    return v
end

function F.Set(id, on)
    store()[id] = on and true or false
    if C_TradeSkillUI and C_TradeSkillUI.SetRecipeFavorite then pcall(C_TradeSkillUI.SetRecipeFavorite, id, on and true or false) end
end

function F.Toggle(id, fallback)
    local new = not F.IsFavorite(id, fallback)
    F.Set(id, new)
    return new
end
