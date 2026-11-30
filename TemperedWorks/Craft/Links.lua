local ADDON_NAME, CW = ...
local L = CW.L

-- Profession links for chat. The game only builds a trade link while the profession is open, so the link is
-- captured every time the profession data is read and kept per character (charDB.tradeLinks[skillLine]).
local Links = {}
CW.Links = Links

local function say(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

local function build()
    local fn = (C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillListLink) or GetTradeSkillListLink
    if not fn then return end
    local ok, link = pcall(fn)
    if ok and type(link) == "string" and link:find("|Htrade:", 1, true) then return link end
end

--- Store the link of the open profession (no-op when none is open or the client gives no link).
function Links.Capture()
    local key = CW.Recipes.OpenKey()
    if not key or not CW.charDB or CW.Recipes.IsOther() then return end
    local link = build()
    if not link then return end
    CW.charDB.tradeLinks = CW.charDB.tradeLinks or {}
    CW.charDB.tradeLinks[key] = link
end

--- Some trade windows (Cooking, First Aid on several clients) never hand out a trade link. Fall back to a link
--- to the profession's own spell, which shows its tooltip in chat. Needs the spell book, not the open window.
local function spellFallback(key)
    local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
    if not (prof and prof.name) then return end
    local fn = (C_Spell and C_Spell.GetSpellLink) or GetSpellLink
    if not fn then return end
    local ok, link = pcall(fn, prof.name)
    if ok and type(link) == "string" and link ~= "" then return link end
end

function Links.Get(key)
    local saved = CW.charDB and CW.charDB.tradeLinks and CW.charDB.tradeLinks[key]
    if saved then
        -- Keep the shown rank current even if the window was last open at a lower skill (the recipe list inside the
        -- link stays as it was when captured: only the game can rebuild that, from the open window).
        local prof = CW.RouteManager and CW.RouteManager:GetProfession(key)
        if prof and prof.rank and prof.max and prof.max > 0 then
            saved = saved:gsub("(|Htrade:%d+:)%d+:%d+:", "%1" .. prof.rank .. ":" .. prof.max .. ":", 1)
        end
        return saved
    end
    return spellFallback(key)
end

--- Professions without a trade window (Herbalism, Skinning, Fishing) cannot be linked.
function Links.Linkable(key)
    return not CW.Gathering.Get(key) or (CW.RecipeData and CW.RecipeData[key]) ~= nil
end

--- Put the profession link in the chat edit box (the active one, else a freshly opened chat).
function Links.Send(key)
    if not Links.Linkable(key) then say(L["This profession has no link to share."]) return false end
    local link = Links.Get(key)
    if not link then say(L["Open this profession once, then you can link it."]) return false end
    if ChatEdit_InsertLink and ChatEdit_InsertLink(link) then return true end
    if ChatFrame_OpenChat then ChatFrame_OpenChat(link) return true end
    return false
end
