local ADDON_NAME, CW = ...
local L = CW.L

-- Loot window: fast loot (takes every slot as soon as the loot opens) and a compact replacement window that shows the
-- value of each item. The game's own loot frame is only made transparent (alpha 0), never hidden: hiding it closes the loot.
local Theme, Loot = CW.Theme, CW.Loot
local M = Loot.mod

local LF = { rows = {} }
Loot.Frame = LF

local ROW_H, MAX_ROWS, WIDTH = 24, 20, 260
local frame

--- Take every slot, last first (the list does not shift under us).
function LF.TakeAll()
    for i = (GetNumLootItems and GetNumLootItems() or 0), 1, -1 do LootSlot(i) end
end

-- The game's frame is made invisible, never hidden or re-parented (either one fires its OnHide, which closes the loot):
-- alpha 0 and a tiny scale (the game re-applies the alpha when it shows the frame, so it is set again on every show).
local hiding, hooked
local function blizzard(alpha)
    if not LootFrame then return end
    hiding = alpha == 0
    if not hooked and LootFrame.HookScript then
        hooked = true
        LootFrame:HookScript("OnShow", function(f) if hiding then f:SetAlpha(0); f:SetScale(0.001) end end)
    end
    LootFrame:SetAlpha(alpha)
    LootFrame:SetScale(hiding and 0.001 or 1)
end

local DEST_ROWS = 4

local function isUnique(bag, slot)
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem and ITEM_UNIQUE) then return false end
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    if not data then return false end
    if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(data) end
    for _, line in ipairs(data.lines or {}) do
        if type(line.leftText) == "string" and line.leftText:find(ITEM_UNIQUE, 1, true) then return true end
    end
    return false
end

--- The `n` cheapest bag items that may be destroyed (no quest items, no unique ones, nothing locked), cheapest first.
--- Unpriced items count as expensive: they are the likeliest to matter.
function LF.Cheapest(n)
    local all = {}
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.hyperlink and not info.isLocked and info.itemID then
                local classID = C_Item and C_Item.GetItemInfoInstant and select(6, C_Item.GetItemInfoInstant(info.itemID))
                if classID ~= 12 then -- 12 = quest item
                    local count = info.stackCount or 1
                    local unit = CW.ShoppingList and CW.ShoppingList.GetSaleValue(info.itemID)
                    all[#all + 1] = { bag = bag, slot = slot, link = info.hyperlink, count = count, icon = info.iconFileID,
                        value = unit and unit * count or nil }
                end
            end
        end
    end
    table.sort(all, function(a, b) return (a.value or math.huge) < (b.value or math.huge) end)
    local out = {}
    for _, e in ipairs(all) do
        if #out >= n then break end
        if not isUnique(e.bag, e.slot) then out[#out + 1] = e end -- tooltips are read only for the few that matter
    end
    return out
end

local function destroy(e)
    if not (e and C_Container.PickupContainerItem) then return end
    C_Container.PickupContainerItem(e.bag, e.slot)
    local kind = GetCursorInfo and GetCursorInfo()
    if kind == "item" then DeleteCursorItem() elseif ClearCursor then ClearCursor() end
    -- the freed slot lets the remaining loot in
    C_Timer.After(0.3, function() if LF.open then LF.TakeAll(); LF.Refresh() end end)
end

local function build()
    if frame then return frame end
    local f = CreateFrame("Frame", "TemperedWorksLootFrame", UIParent, "BackdropTemplate")
    f:SetSize(WIDTH, 60)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true) -- also covers the game's (transparent) loot buttons underneath
    Theme.Surface(f, "bgRow", "border")
    f.destHead = Theme.CreateFontString(f, 11, "orange"); f.destHead:SetText(L["Bags full: destroy an item to make room"]); f.destHead:Hide()
    f.dest = {}
    for i = 1, DEST_ROWS do
        local r = CreateFrame("Button", nil, f)
        r:SetSize(WIDTH - 12, ROW_H)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(ROW_H - 4, ROW_H - 4); r.icon:SetPoint("LEFT", 2, 0)
        r.text = Theme.CreateFontString(r, 12, "text"); r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0); r.text:SetWordWrap(false)
        r.right = Theme.CreateFontString(r, 11, "sand"); r.right:SetPoint("RIGHT", -4, 0)
        r.text:SetPoint("RIGHT", r.right, "LEFT", -6, 0)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 0.2, 0.2, 0.18) -- red: this destroys
        r:RegisterForClicks("LeftButtonUp")
        r:SetScript("OnClick", function(self) destroy(self.entry) end)
        r:SetScript("OnEnter", function(self)
            if self.entry and GameTooltip then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(L["Click to destroy this item"]); GameTooltip:Show() end
        end)
        r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        r:Hide()
        f.dest[i] = r
    end
    f.title = Theme.CreateFontString(f, 12, "goldBright"); f.title:SetPoint("TOPLEFT", 10, -8); f.title:SetText(L["Loot"])
    f.all = Theme.CreateButton(f, 80, 20, L["Take all"]); f.all:SetPoint("TOPRIGHT", -8, -5)
    f.all:SetScript("OnClick", LF.TakeAll)
    for i = 1, MAX_ROWS do
        local r = CreateFrame("Button", nil, f)
        r:SetSize(WIDTH - 12, ROW_H)
        r:SetPoint("TOPLEFT", 6, -28 - (i - 1) * ROW_H)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(ROW_H - 4, ROW_H - 4); r.icon:SetPoint("LEFT", 2, 0)
        r.text = Theme.CreateFontString(r, 12, "text"); r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0); r.text:SetWordWrap(false)
        r.right = Theme.CreateFontString(r, 11, "sand"); r.right:SetPoint("RIGHT", -4, 0)
        r.text:SetPoint("RIGHT", r.right, "LEFT", -6, 0)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.08)
        r:RegisterForClicks("LeftButtonUp")
        r:SetScript("OnClick", function(self) if self.slot then LootSlot(self.slot) end end)
        r:Hide()
        LF.rows[i] = r
    end
    f:SetScript("OnHide", function() if LF.open and CloseLoot then CloseLoot() end end) -- Esc or last slot taken
    Theme.CloseOnEscape(f)
    f:Hide()
    frame = f
    return f
end

--- Fill the rows from the open loot; returns how many slots still hold something.
function LF.Refresh()
    local f = build()
    local shown = 0
    for slot = 1, (GetNumLootItems and GetNumLootItems() or 0) do
        local icon, name, qty = GetLootSlotInfo(slot)
        if icon and name and shown < MAX_ROWS then
            shown = shown + 1
            local r = LF.rows[shown]
            r.slot = slot
            r.icon:SetTexture(icon)
            local link = GetLootSlotLink and GetLootSlotLink(slot)
            local info = link and Loot.ItemInfo(link, qty)
            r.text:SetText(((link or name):gsub("\n", " ")) .. ((qty or 1) > 1 and (" x" .. qty) or ""))
            r.right:SetText(info and info.value and Loot.Money(info.value * (qty or 1)) or "")
            r:Show()
        end
    end
    for i = shown + 1, MAX_ROWS do LF.rows[i].slot = nil; LF.rows[i]:Hide() end
    local h = 36 + math.max(shown, 1) * ROW_H
    local list = (LF.full and shown > 0) and LF.Cheapest(DEST_ROWS) or {}
    f.destHead:SetShown(#list > 0)
    if #list > 0 then
        local y = -(28 + shown * ROW_H + 6)
        f.destHead:ClearAllPoints(); f.destHead:SetPoint("TOPLEFT", 10, y)
        h = h + 22 + #list * ROW_H
        for i, r in ipairs(f.dest) do
            local e = list[i]
            r.entry = e
            if e then
                r:ClearAllPoints(); r:SetPoint("TOPLEFT", 6, y - 16 - (i - 1) * ROW_H)
                r.icon:SetTexture(e.icon)
                r.text:SetText(e.link .. (e.count > 1 and (" x" .. e.count) or ""))
                r.right:SetText(e.value and Loot.Money(e.value) or "?")
                r:Show()
            else r:Hide() end
        end
    else
        for _, r in ipairs(f.dest) do r.entry = nil; r:Hide() end
    end
    f:SetHeight(h)
    if shown == 0 then f:Hide() end
    return shown
end

local function place()
    local f = build()
    local x, y = GetCursorPosition()
    local s = UIParent:GetEffectiveScale()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s - 30, y / s + 20)
end

local function showOurs()
    place()
    if LF.Refresh() > 0 then frame:Show() end
end

-- The game's frame stays invisible for as long as this module replaces it (restoring it between loots made it flash).
local function sync()
    local db = M.db
    blizzard((M.enabled and (db.fastLoot or db.customFrame)) and 0 or 1)
end

--- After a fast loot: whatever is still in the loot (bags full...) is shown in our window.
local function settle()
    if LF.open and LF.fast then LF.fast = false; showOurs() end
end

Loot.Handle("LOOT_OPENED", function(self)
    local db = self.db
    LF.open = true
    local fast = db.fastLoot and not (IsModifiedClick and IsModifiedClick("AUTOLOOTTOGGLE"))
    if not (fast or db.customFrame) then return end
    sync()
    if fast then
        LF.fast = true
        LF.TakeAll()
        -- slots clear asynchronously: what is still there after a moment is shown instead
        C_Timer.After(0.4, settle)
    else
        showOurs()
    end
end)

-- a full bag refuses the item right away: no need to wait
Loot.Handle("UI_ERROR_MESSAGE", function(self, _, msg)
    if not (LF.open and msg == ERR_INV_FULL) then return end
    LF.full = true
    if LF.fast then C_Timer.After(0.1, settle) elseif frame and frame:IsShown() then LF.Refresh() end
end)

Loot.Handle("LOOT_SLOT_CLEARED", function()
    if frame and frame:IsShown() then LF.Refresh() end
end)

Loot.Handle("LOOT_CLOSED", function()
    LF.open, LF.fast, LF.full = false, false, false
    if frame then frame:Hide() end
end)

Loot.Hook("enable", function() build(); sync() end)
Loot.Hook("option", sync)
Loot.Hook("disable", function() LF.open = false; if frame then frame:Hide() end blizzard(1) end)
