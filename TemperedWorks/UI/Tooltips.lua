local ADDON_NAME, CW = ...
local L = CW.L

-- Shared tooltips: the game's own item/spell tooltip plus how many are needed by each profession route.
local Theme = CW.Theme
local format = string.format
local TT = {}
CW.Tooltip = TT

local function appendNeeds(itemID)
    if not itemID then return end
    local list, total = CW.ShoppingList.GetNeedsByItem(itemID)
    if #list == 0 then return end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L["TemperedWorks - needed for your routes"], Theme.Color("gold"))
    table.sort(list, function(a, b) return a.need > b.need end)
    for _, n in ipairs(list) do
        GameTooltip:AddDoubleLine(n.profession, "x" .. n.need, 1, 1, 1, Theme.Color("goldBright"))
    end
    local have = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(itemID, true) or 0
    local ok = have >= total
    local r, g, b = Theme.Color(ok and "done" or "remaining")
    GameTooltip:AddDoubleLine(#list > 1 and L["Total needed"] or L["You have"], format("%d / %d", have, total), 0.7, 0.7, 0.7, r, g, b)
end

--- Item tooltip + needs per profession.
function TT.Item(owner, itemID, anchor)
    if not itemID then return end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    if GameTooltip.SetItemByID then GameTooltip:SetItemByID(itemID) else GameTooltip:SetHyperlink("item:" .. itemID) end
    appendNeeds(itemID)
    GameTooltip:Show()
end

--- Tooltip of what a recipe crafts (falls back to the recipe spell), + needs of the crafted item.
function TT.Recipe(owner, recipeID, anchor)
    if not recipeID then return end
    local itemID = CW.ShoppingList.GetRecipeOutput(recipeID)
    if itemID then TT.Item(owner, itemID, anchor) return end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    if GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(recipeID) else GameTooltip:SetText(format(L["Recipe %d"], recipeID)) end
    GameTooltip:Show()
end

--- The game's own tooltip of a spell.
function TT.Spell(owner, spellID, anchor)
    if not spellID then return end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    if GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(spellID) else GameTooltip:SetText(format(L["Recipe %d"], spellID)) end
    GameTooltip:Show()
end

--- Plain tooltip: title + lines (used for entries that are not items, like skinning/fishing).
function TT.Text(owner, title, lines, anchor)
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    GameTooltip:SetText(title)
    for _, l in ipairs(lines or {}) do GameTooltip:AddLine(l, 0.8, 0.8, 0.8, true) end
    GameTooltip:Show()
end

--- L["Where to learn this recipe"]: trainer, or the recipe item(s) with bind type and auction price.
function TT.Source(owner, spellID, anchor)
    local src = CW.Recipes.Source(spellID)
    if not src then return end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    GameTooltip:SetText(L["Where to learn this recipe"])
    if src.kind == "trainer" then
        GameTooltip:AddLine(L["Taught by a profession trainer (visit your faction's trainer in a major city)."], 0.8, 0.8, 0.8, true)
    else
        for _, id in ipairs(src.items) do
            local info = CW.Recipes.RecipeItemInfo(id)
            GameTooltip:AddDoubleLine(info.name or ("item:" .. id), info.bindText, 1, 1, 1, 0.8, 0.8, 0.8)
            if info.price then
                GameTooltip:AddDoubleLine(L["Auction price"], CW.MaterialsPanel.Money(info.price), 0.7, 0.7, 0.7, 1, 1, 1)
            elseif info.bind == 2 or info.bind == 0 then
                GameTooltip:AddLine(L["Not seen on the auction house."], 0.7, 0.7, 0.7)
            end
            if info.bind == 1 then
                GameTooltip:AddLine(L["Bind on pickup: comes from a drop, a quest or a vendor."], 0.7, 0.7, 0.7, true)
            end
        end
    end
    for _, line in ipairs(CW.Recipes.SourceRequirements(spellID)) do GameTooltip:AddLine(line, 1, 0.82, 0.2, true) end
    for _, s in ipairs(CW.Sources.For(spellID)) do GameTooltip:AddLine(CW.Sources.Line(s), 0.8, 0.8, 0.8, true) end
    GameTooltip:Show()
end

function TT.Hide() GameTooltip:Hide() end

--- Make `owner`'s tooltip live: `fn(owner)` (returns true when it showed one) runs on hover, on every Shift/Ctrl/Alt change and
--- every 0.2 s, so a changed item under a still cursor and the stack price (Shift) update without leaving the button.
function TT.Bind(owner, fn)
    owner.twTip = fn
    owner:SetScript("OnEnter", function(self) if not fn(self) then GameTooltip:Hide() end end)
    owner:SetScript("OnLeave", TT.Hide)
end

local ticker = CreateFrame("Frame")
local acc = 0
local function refresh()
    local o = GameTooltip:IsShown() and GameTooltip:GetOwner()
    if o and o.twTip and o.IsMouseOver and o:IsMouseOver() and not o.twTip(o) then GameTooltip:Hide() end
end
ticker:RegisterEvent("MODIFIER_STATE_CHANGED")
ticker:SetScript("OnEvent", refresh)
ticker:SetScript("OnUpdate", CW.Modules.Wrap("Tooltips refresh", function(_, dt)
    acc = acc + dt
    if acc >= 0.2 then acc = 0; refresh() end
end))
