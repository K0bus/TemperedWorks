local ADDON_NAME, CW = ...
local L = CW.L

-- List filters (saved per profession) and the search predicate (recipe name OR reagent name).
local Fl = {}
CW.Filters = Fl

Fl.DEFS = {
    { key = "favorites", label = L["Favorites"] },
    { key = "haveMaterials", label = L["Have materials"] },
    { key = "hasSkillUp", label = L["Has skill-up"] },
    { key = "profitable", label = L["Profitable"] },
    { key = "showUnlearned", label = L["Show unlearned recipes"] },
}

function Fl.Get(profKey)
    CW.charDB.filters = CW.charDB.filters or {}
    CW.charDB.filters[profKey or 0] = CW.charDB.filters[profKey or 0] or {}
    return CW.charDB.filters[profKey or 0]
end

function Fl.Toggle(profKey, key)
    local f = Fl.Get(profKey)
    f[key] = not f[key] or nil
end

function Fl.Active(profKey)
    local n = 0
    for _, d in ipairs(Fl.DEFS) do if Fl.Get(profKey)[d.key] then n = n + 1 end end
    return n
end

local function nameMatches(entry, q)
    if entry.name:lower():find(q, 1, true) then return true end
    for _, r in ipairs(CW.Recipes.Reagents(entry.id)) do
        local name = CW.ShoppingList.ItemDisplay(r.itemID)
        if name and name:lower():find(q, 1, true) then return true end
    end
    return false
end

--- Build the predicate used by Recipes.BuildRows.
function Fl.Predicate(profKey, search)
    local f = Fl.Get(profKey)
    local q = search and search:lower() or ""
    return function(e)
        if not e.learned and not f.showUnlearned and not CW.Recipes.assumeAll then return false end
        if q ~= "" and not nameMatches(e, q) then return false end
        if f.favorites and not CW.Favorites.IsFavorite(e.id, e.favorite) then return false end
        if e.learned then
            if f.haveMaterials and CW.Recipes.Craftable(e.id) <= 0 then return false end
            if f.hasSkillUp and e.difficulty == 3 then return false end
            if f.profitable then
                local c = CW.Prices.Craft(e.id)
                if not (c and c.profit and c.profit > 0) then return false end
            end
        end
        return true
    end
end
