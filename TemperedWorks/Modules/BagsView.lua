local ADDON_NAME, CW = ...
local L = CW.L

-- Bag window: toolbar (layout, search), grid of item slots, footer (money, free slots, bag slots, bank, sort).
-- Item slots are Blizzard's ContainerFrameItemButtonTemplate (like Bagnon): the game's own code does every click.
-- They are created before combat (PLAYER_REGEN_DISABLED) so none is made in lockdown. If the window ever turns out
-- protected (frame:IsProtected()), a refresh in combat only repaints and the layout waits for PLAYER_REGEN_ENABLED.
-- Events repaint what changed; only a change of the bags' sizes (or the category layout) redoes the whole layout.
local Theme, Bags = CW.Theme, CW.Bags
local M = Bags.mod
local floor, ceil, max = math.floor, math.ceil, math.max

local V = {}
Bags.View = V

local GAP, PAD, TOP, FOOT, MINW, HEAD_H, STRIP_H = 4, 16, 90, 38, 440, 18, 46
local frame, grid
local cells, heads = {}, {}
local state = { text = "", used = 0, live = nil, pos = {} }

local function inCombat() return InCombatLockdown and InCombatLockdown() end
-- in combat AND the window is protected: nothing may move, show or hide (the template is not protected, so normally false)
local function locked() return inCombat() and frame ~= nil and frame.IsProtected ~= nil and frame:IsProtected() and true or false end

----------------------------------------------------------------------
-- Item slot
----------------------------------------------------------------------
-- icon of the bag a slot belongs to (merged layout: a faint watermark behind the slot); cached per layout pass
local bagTex = {}
local function bagTexture(bag)
    local t = bagTex[bag]
    if t == nil then
        local inv = bag > 0 and ((C_Container and C_Container.ContainerIDToInventoryID and C_Container.ContainerIDToInventoryID(bag))
            or (ContainerIDToInventoryID and ContainerIDToInventoryID(bag)))
        t = bag == 0 and "Interface\\Buttons\\Button-Backpack-Up" or (inv and GetInventoryItemTexture and GetInventoryItemTexture("player", inv)) or false
        bagTex[bag] = t
    end
    return t or nil
end

local function shown(t, on) if type(t) == "table" and t.SetShown then t:SetShown(on and true or false) end end

local function paintCell(b, e)
    b.entry = e
    b.hasItem, b.readable = e.link and true or nil, e.readable -- read by Blizzard's template (clicks, cursor)
    local db = M.db
    local wm = ((db.mode == "merged" or db.mode == "bags") and not b.readonly) and bagTexture(b.bag)
    b.bagbg:SetTexture(wm)
    b.bagbg:SetShown(wm and true or false)
    if e.link then
        b.icon:SetTexture(e.icon)
        b.icon:SetAlpha(e.locked and 0.4 or 1)
        b.count:SetText((e.count or 1) > 1 and tostring(e.count) or "")
        local s, d, en = 0, 0, 1
        if not b.readonly and C_Container and C_Container.GetContainerItemCooldown then s, d, en = C_Container.GetContainerItemCooldown(b.bag, b.slot) end
        if s and d and d > 0 and en ~= 0 then b.cd:SetCooldown(s, d) else b.cd:Clear() end
        local qk = Bags.QuestKind(e, b.readonly)
        b.mark:SetText(qk == "starter" and "!" or "")
        shown(b.JunkIcon, (e.quality or 1) == 0 and not e.noValue)
        local new = not b.readonly and C_NewItems and C_NewItems.IsNewItem and C_NewItems.IsNewItem(b.bag, b.slot)
        shown(b.NewItemTexture, new)
        if new and type(b.NewItemTexture) == "table" then
            b.NewItemTexture:SetAtlas((NEW_ITEM_ATLAS_BY_QUALITY and NEW_ITEM_ATLAS_BY_QUALITY[e.quality]) or "bags-glow-white")
            if type(b.newitemglowAnim) == "table" then b.newitemglowAnim:Play() end
        end
        local gear = db.upgradeArrow and not b.readonly and CW.Modules.Get("Gear")
        local up = gear and gear.IsBagUpgrade and gear:IsBagUpgrade(e.link)
        if up then b.up:SetTexture(Theme.IconPath(up == 3 and "upgrade_off" or up == 2 and "upgrade_pref" or "upgrade")) end
        shown(b.up, up)
        local col = db.qualityBorder and (e.quality or 1) >= 2 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[e.quality]
        if qk == "starter" then Theme.SetBorderColor(b, "goldBright")   -- quest items stand out whatever their quality
        elseif qk == "quest" then Theme.SetBorderColor(b, "orange")
        elseif col then b:SetBackdropBorderColor(col.r, col.g, col.b, 1) else Theme.SetBorderColor(b, "border") end
    else
        b.icon:SetTexture(nil)
        b.mark:SetText("")
        b.cd:Clear()
        b.count:SetText("")
        shown(b.JunkIcon, false); shown(b.NewItemTexture, false); shown(b.up, false)
        Theme.SetBorderColor(b, "border")
    end
    b:SetAlpha((state.text ~= "" and not Bags.Match(e, state.text)) and 0.25 or 1) -- search: what does not match fades
end

-- One parent frame per bag: Blizzard's ContainerFrameItemButtonTemplate reads the bag from its parent's ID and the slot from its own ID.
-- The template does all the clicking (pick up, use, sell, spell targeting such as Disenchant, split, links), the way Bagnon/Baganator do.
local bagParents = {}
local function bagParent(bag)
    local p = bagParents[bag]
    if not p then
        p = CreateFrame("Frame", nil, grid)
        p:SetAllPoints(grid); p:SetID(bag)
        bagParents[bag] = p
    end
    return p
end

-- Cached items (another character, a closed bank): a plain button laid over the slot takes the hover and the clicks,
-- so the template never acts on a bag that is not there (Bagnon's Item.Dummy).
local dummy
local function cachedTip(d)
    local b = d:GetParent()
    local link = b and b.entry and b.entry.link
    if not link then return end
    GameTooltip:SetOwner(d, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(link)
    GameTooltip:Show()
end
local function attachDummy(b)
    if not dummy then
        dummy = CreateFrame("Button")
        dummy:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        dummy:SetScript("OnEnter", cachedTip)
        dummy:SetScript("OnShow", cachedTip)
        dummy:SetScript("OnClick", function(d)
            local e = d:GetParent() and d:GetParent().entry
            if e and e.link and HandleModifiedItemClick then HandleModifiedItemClick(e.link) end
        end)
        dummy:SetScript("OnLeave", function(d) GameTooltip:Hide(); d:Hide() end)
    end
    dummy:Hide()
    dummy:SetParent(b)
    dummy:SetAllPoints(b)
    dummy:SetFrameLevel(b:GetFrameLevel() + 10)
    dummy:Show()
end

--- Hover on a live slot: the game's own item tooltip (compare with Shift, sell cursor at a vendor...), as Bagnon does.
local function liveTip(b)
    if b.bag == (BANK_CONTAINER or -1) and b.bag ~= Bags.KeyringID() and BankButtonIDToInvSlotID then -- the bank's main slots are inventory slots
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
        GameTooltip:SetInventoryItem("player", BankButtonIDToInvSlotID(b.slot))
        GameTooltip:Show()
        return
    end
    -- never call Blizzard's OnEnter/OnUpdate from here: run by an addon it taints the button, and the next right click
    -- (UseContainerItem, protected) is then blocked with ADDON_ACTION_FORBIDDEN
    GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
    GameTooltip:SetBagItem(b.bag, b.slot)
    GameTooltip:Show()
    -- at a vendor: coin cursor, as Blizzard's OnUpdate did (ShowContainerSellCursor is not protected, safe to call)
    if MerchantFrame and MerchantFrame:IsShown() and not (CursorHasItem and CursorHasItem()) and not b.readonly then
        local show = (C_Container and C_Container.ShowContainerSellCursor) or ShowContainerSellCursor
        if show then show(b.bag, b.slot) end
    end
end

local function newCell()
    local b = CreateFrame("Button", nil, bagParent(0), "ContainerFrameItemButtonTemplate,BackdropTemplate")
    -- hide the template's own art: the skin below replaces it
    for _, t in ipairs({ b.GetNormalTexture and b:GetNormalTexture(), b.GetPushedTexture and b:GetPushedTexture() }) do
        if type(t) == "table" then t:SetAlpha(0) end
    end
    for _, k in ipairs({ "Count", "Highlight", "IconQuestTexture", "JunkIcon", "UpgradeIcon", "BattlepayItemTexture", "NewItemTexture", "flash", "ExtendedSlot", "BagIndicator", "EmptyBagIcon", "Cooldown", "IconBorder" }) do
        if type(b[k]) == "table" and b[k].Hide then b[k]:Hide() end
    end
    Theme.ApplyBackdrop(b, "bgRow", "border")
    b.bagbg = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.bagbg:SetPoint("TOPLEFT", 3, -3); b.bagbg:SetPoint("BOTTOMRIGHT", -3, 3)
    b.bagbg:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.bagbg:SetDesaturated(true)                       -- grayscale, then tinted by the theme accent (amber / steel blue)
    b.bagbg:SetVertexColor(Theme.Color("gold"))
    b.bagbg:SetAlpha(0.16)
    if type(b.icon) ~= "table" then b.icon = b:CreateTexture(nil, "ARTWORK") end
    b.icon:SetPoint("TOPLEFT", 1, -1); b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.glow = b:CreateTexture(nil, "OVERLAY")
    b.glow:SetAllPoints()
    b.glow:SetColorTexture(Theme.Color("goldBright"))
    b.glow:SetAlpha(0.35)
    b.glow:Hide()
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints(b.icon)
    b.count = Theme.CreateFontString(b, 11, "white", "OVERLAY")
    b.count:SetPoint("BOTTOMRIGHT", -2, 2)
    b.mark = Theme.CreateFontString(b, 26, "yellow", "OVERLAY") -- big yellow "!" on an item that starts a quest
    b.mark:SetPoint("TOPLEFT", 3, 0)
    b.up = b:CreateTexture(nil, "OVERLAY", nil, 3) -- green arrow: a piece that beats what you wear (Gear module)
    b.up:SetTexture(Theme.IconPath("upgrade"))
    b.up:SetSize(21, 21)
    b.up:SetPoint("TOPRIGHT", -1, -1)
    b.up:Hide()
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(Theme.Color("goldDim"))
    CW.Tooltip.Bind(b, function(self)
        local e = self.entry
        if not (e and e.link and GameTooltip) then return false end
        if self.readonly then attachDummy(self) return true end
        liveTip(self)
        -- hovered: no longer new (the glow goes)
        if C_NewItems and C_NewItems.IsNewItem and C_NewItems.IsNewItem(self.bag, self.slot) and C_NewItems.RemoveNewItem then
            C_NewItems.RemoveNewItem(self.bag, self.slot); shown(self.NewItemTexture, false)
        end
        return true
    end)
    b:HookScript("OnLeave", function() if ResetCursor then ResetCursor() end end)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp") -- the template does it in OnLoad; repeated in case this client's does not
    b:RegisterForDrag("LeftButton") -- same: drag an item out, drop one on a slot (full or empty) to move / swap / merge
    -- the template's drag handlers when it has them; otherwise pick up / put down the slot's item ourselves
    local function pickup(self)
        if self.readonly or not (C_Container and C_Container.PickupContainerItem) then return end
        C_Container.PickupContainerItem(self:GetBagID(), self:GetID())
    end
    if not b:GetScript("OnDragStart") then b:SetScript("OnDragStart", pickup) end
    if not b:GetScript("OnReceiveDrag") then b:SetScript("OnReceiveDrag", pickup) end
    return b
end

--- Put entry `e` in a slot at (x, y) of the grid. Out of combat only (secure attributes, size and anchors).
local function assign(i, e, x, y, readonly)
    local b = cells[i]
    if not b then b = newCell(); cells[i] = b end
    local s = M.db.size
    b:SetSize(s, s)
    b.mark:SetFont(STANDARD_TEXT_FONT, math.floor(s * 0.75), "THICKOUTLINE")
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", grid, "TOPLEFT", x, -y)
    b.bag, b.slot, b.readonly = e.bag, e.slot, readonly
    b:SetParent(bagParent(readonly and 99 or e.bag)) -- 99: no such bag (the dummy takes the clicks anyway)
    b:SetID(e.slot)
    b.glow:Hide()
    paintCell(b, e)
    b:Show()
end

--- Create (hidden) every slot the bags and the open bank can need, so none is created in combat (Bagnon's EnsureButtons).
function V.EnsureCells()
    if not grid and V.Build then V.Build() end
    if not grid then return end
    local n = 0
    for _, ids in ipairs({ Bags.BagIDs(), M.db.keys and Bags.KeyIDs() or {}, Bags.IsBankOpen() and Bags.BankIDs() or {} }) do
        for _, bag in ipairs(ids) do n = n + ((C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag)) or 0) end
    end
    for i = #cells + 1, n do cells[i] = newCell(); cells[i]:Hide() end
end

--- Light up every slot of one bag (hovering its bag slot); nil clears.
function V.GlowBag(bag)
    for i = 1, state.used do
        local b = cells[i]
        b.glow:SetShown(bag ~= nil and not b.readonly and b.bag == bag)
    end
end

----------------------------------------------------------------------
-- Layout
----------------------------------------------------------------------
local function head(i)
    local h = heads[i]
    if not h then
        h = { left = Theme.CreateFontString(grid, 11, "sand"), right = Theme.CreateFontString(grid, 11, "muted") }
        heads[i] = h
    end
    return h
end

--- What the window shows: kind "bags" (live), "bank" (live: this character at the banker) or "cache" (read only).
local function liveBank() return Bags.IsBankOpen() and (state.char or Bags.CharKey()) == Bags.CharKey() end
--- Bags shown: the four bags (and the reagent bag), plus the keyring when the key button is on.
local function bagIDs()
    local ids = Bags.BagIDs()
    if M.db.keys then for _, id in ipairs(Bags.KeyIDs()) do ids[#ids + 1] = id end end
    return ids
end
local function containers()
    if M.db.view ~= "bank" then return Bags.Scan(bagIDs()), nil, "bags" end
    if liveBank() then return Bags.Scan(Bags.BankIDs()), nil, "bank" end
    local c, data = Bags.FromCache(state.char or Bags.CharKey())
    return c or {}, data, "cache"
end

local function updateFooter(cont, data, kind)
    local f = frame
    local live = kind == "bags"
    if kind == "bank" then
        f.title:SetText(string.format(L["%s's bank"], UnitName("player") or "?"))
        f.money:SetText(CW.Loot.Money(GetMoney and GetMoney() or 0))
        local free, total = Bags.Totals(cont)
        f.info:SetText(string.format(L["Free: %d/%d"], free, total))
    elseif live then
        f.title:SetText(L["Bags"])
        f.money:SetText(CW.Loot.Money(GetMoney and GetMoney() or 0))
        local free, total = Bags.Totals(cont)
        f.info:SetText(string.format(L["Free: %d/%d"], free, total))
    else
        f.title:SetText(string.format(L["%s's bank"], data and data.name or "?"))
        f.money:SetText("")
        f.info:SetText(data and string.format(L["Data from %s"], date("%Y-%m-%d %H:%M", data.t)) or L["No bank data yet: open your bank once."])
    end
    f.char:SetShown(kind == "cache")
    f.char.text:SetText(data and data.name or "?")
    f.money:SetShown(kind ~= "cache"); f.moneyHit:SetShown(kind ~= "cache"); f.bank.text:SetText(live and L["Bank"] or L["Bags"])
    f.sort:SetShown(live)
    f.bagbtn:SetShown(live)
    local keys = live and Bags.HasKeyring()
    f.keybtn:SetShown(keys)
    if keys then
        f.keybtn.tex:SetVertexColor(Theme.Color(M.db.keys and "goldBright" or "muted"))
        Theme.SetBorderColor(f.keybtn, M.db.keys and "gold" or "border")
    end
    local A = live and Bags.IsBankOpen() and CW.Modules.Get("Advisor")
    local plan = A and A.enabled and A.db.bank and A:BankPlan()
    local showOff = plan and (#plan.pick > 0 or #plan.stay > 0) and true or false
    f.offbtn:SetShown(showOff)
    if showOff then
        f.offbtn:ClearAllPoints()
        f.offbtn:SetPoint("RIGHT", keys and f.keybtn or f.bagbtn, "LEFT", -4, 0)
        f.offbtn:SetAlpha(#plan.pick > 0 and 1 or 0.5) -- only set pieces: nothing to store, the tooltip says why
    end
end

-- Round bag slots (like the info bar's): the backpack big, equipped bags medium, the reagent bag medium, another colour and apart.
local BIG, SMALL, DOCK_GAP, APART = 34, 34, 6, 16
local function bagSlotButtons()
    if frame.strip.buttons then return frame.strip.buttons end
    local out, x = {}, 0
    for _, bag in ipairs(Bags.BagIDs()) do
        local main, reagent = bag == 0, bag > (NUM_BAG_SLOTS or 4)
        local size = main and BIG or SMALL
        if reagent then x = x + APART end
        local b = CreateFrame("Button", nil, frame.strip)
        b:SetSize(size, size)
        b:SetPoint("LEFT", frame.strip, "LEFT", x, 0)
        x = x + size + DOCK_GAP
        if type(b.icon) ~= "table" then b.icon = b:CreateTexture(nil, "ARTWORK") end
        b.icon:SetAllPoints()
        if b.CreateMaskTexture then
            local mask = b:CreateMaskTexture()
            if mask then
                mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                mask:SetAllPoints(b)
                pcall(b.icon.AddMaskTexture, b.icon, mask)
            end
        end
        b.ring = b:CreateTexture(nil, "OVERLAY")
        b.ring:SetTexture(Theme.Art.bagRing)
        b.ring:SetPoint("TOPLEFT", -2, 2); b.ring:SetPoint("BOTTOMRIGHT", 2, -2)
        b.ring:SetVertexColor(Theme.Color(main and "goldBright" or (reagent and "done" or "gold")))
        b.bag = bag
        b.inv = bag > 0 and ((C_Container and C_Container.ContainerIDToInventoryID and C_Container.ContainerIDToInventoryID(bag))
            or (ContainerIDToInventoryID and ContainerIDToInventoryID(bag))) or nil
        local function swap(self)
            if not self.inv then return end
            if CursorHasItem and CursorHasItem() then PutItemInBag(self.inv) else PickupBagFromSlot(self.inv) end
        end
        b:RegisterForDrag("LeftButton")
        b:SetScript("OnClick", swap); b:SetScript("OnReceiveDrag", swap); b:SetScript("OnDragStart", swap)
        b:SetScript("OnEnter", function(self)
            V.GlowBag(self.bag)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if not self.inv then GameTooltip:SetText(L["Backpack"])
            elseif not GameTooltip:SetInventoryItem("player", self.inv) then GameTooltip:SetText(L["Empty bag slot"]) end
            GameTooltip:AddLine(self.inv and L["Drop a bag here to replace it."] or "", 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() V.GlowBag(nil); GameTooltip:Hide() end)
        out[bag] = b
    end
    frame.strip:SetSize(max(x - DOCK_GAP, 1), BIG)
    frame.strip.buttons = out
    return out
end

local function paintStrip()
    if not (frame.strip:IsShown()) then return end
    for bag, b in pairs(bagSlotButtons()) do
        local tex = bag == 0 and "Interface\\Buttons\\Button-Backpack-Up" or (b.inv and GetInventoryItemTexture and GetInventoryItemTexture("player", b.inv)) or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag"
        b.icon:SetTexture(tex)
    end
end

local function relayout()
    bagTex = {}
    local db = M.db
    local cont, data, kind = containers()
    local live = kind ~= "cache"
    state.live, state.kind, state.sig = live, kind, nil
    local sections = Bags.Layout(cont, db.mode)
    state.pos = {}
    local cols, step = db.columns, db.size + GAP
    local y, used, nh = 0, 0, 0
    for _, s in ipairs(sections) do
        if s.title then
            nh = nh + 1
            local h = head(nh)
            h.left:ClearAllPoints(); h.left:SetPoint("TOPLEFT", grid, "TOPLEFT", 0, -y)
            h.right:ClearAllPoints(); h.right:SetPoint("TOPLEFT", grid, "TOPLEFT", cols * step - GAP - 40, -y)
            h.left:SetText(s.title); h.right:SetText(s.right or ""); h.right:SetWidth(40); h.right:SetJustifyH("RIGHT")
            h.left:Show(); h.right:Show()
            y = y + HEAD_H
        end
        for i, e in ipairs(s.cells) do
            used = used + 1
            assign(used, e, ((i - 1) % cols) * step, y + floor((i - 1) / cols) * step, not live)
            state.pos[e.bag .. ":" .. e.slot] = cells[used]
        end
        y = y + ceil(#s.cells / cols) * step + (s.title and 6 or 0)
    end
    for i = used + 1, #cells do cells[i].entry = nil; cells[i]:Hide() end
    for i = nh + 1, #heads do heads[i].left:Hide(); heads[i].right:Hide() end
    state.used = used
    frame.empty:SetShown(used == 0)
    if used == 0 then y = 24 end
    local gw = cols * step - GAP
    grid:SetSize(gw, max(y, 1))
    local strip = frame.strip:IsShown() and kind == "bags"
    frame.strip:SetShown(strip)
    frame:SetSize(max(MINW, gw + 2 * PAD), TOP + y + FOOT + PAD + (strip and STRIP_H or 0))
    paintStrip()
    updateFooter(cont, data, kind)
    state.sig = Bags.Signature(cont)
end

--- Repaint the existing slots from a fresh scan, nothing moves (positions are stable unless the sizes change).
local function paint(cont)
    bagTex = {}
    local lookup = {}
    for _, c in ipairs(cont) do
        for slot = 1, c.size do lookup[c.bag .. ":" .. slot] = c.items[slot] end
    end
    for i = 1, state.used do
        local b = cells[i]
        if b and not b.readonly then paintCell(b, lookup[b.bag .. ":" .. b.slot] or { bag = b.bag, slot = b.slot, empty = true }) end
    end
    paintStrip()
    local free, total = Bags.Totals(cont)
    frame.info:SetText(string.format(L["Free: %d/%d"], free, total))
end

-- events that only touch the extra button (BagsExtra.lua), never this window
local IGNORE = { PLAYER_TARGET_CHANGED = true, ZONE_CHANGED = true, ZONE_CHANGED_NEW_AREA = true, ZONE_CHANGED_INDOORS = true,
    PLAYER_REGEN_DISABLED = true }
-- events that change how slots look, not what is where
local REPAINT = { TW_UPGRADES = true, BAG_UPDATE_COOLDOWN = true, QUEST_ACCEPTED = true, QUEST_LOG_UPDATE = true, QUEST_REMOVED = true, QUEST_TURNED_IN = true,
    BAG_NEW_ITEMS_UPDATED = true }

function V.Refresh(event, arg1, arg2)
    if event == "PLAYER_REGEN_DISABLED" then V.EnsureCells() end
    if not (frame and frame:IsShown()) or IGNORE[event] then return end
    if event == "PLAYER_MONEY" then
        if state.live then frame.money:SetText(CW.Loot.Money(GetMoney and GetMoney() or 0)) end
        return
    end
    if event == "ITEM_LOCK_CHANGED" and arg1 and arg2 then -- one slot (a bag slot itself has no slot number)
        local b = state.pos and state.pos[arg1 .. ":" .. arg2]
        if b and b.entry and b.entry.link and not b.readonly then
            local info = C_Container.GetContainerItemInfo(arg1, arg2)
            b.entry.locked = info and info.isLocked
            b.icon:SetAlpha(b.entry.locked and 0.4 or 1)
        end
        return
    end
    if event and state.live and state.used > 0 then
        local cont = containers()
        -- same containers and sizes: repaint in place (no relayout: the category layout moves items, so it always relayouts)
        if locked() or REPAINT[event] or (M.db.mode ~= "category" and Bags.Signature(cont) == state.sig) then return paint(cont) end
    end
    if locked() then return end
    relayout()
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
--- Hover on the gold: every character's gold, then what the bags would fetch (grey items at the vendor; the rest at auction / vendor).
function V.MoneyTip(self)
    local money = CW.Loot.Money
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L["Gold"])
    local keys, total = {}, 0
    for k, g in pairs(CW.db.bagGold or {}) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return CW.db.bagGold[a].money > CW.db.bagGold[b].money end)
    for _, k in ipairs(keys) do
        local g = CW.db.bagGold[k]
        total = total + g.money
        GameTooltip:AddDoubleLine(g.name or k, money(g.money), 1, 1, 1)
    end
    if #keys > 1 then GameTooltip:AddDoubleLine(L["Total"], money(total), 1, 0.82, 0) end
    local w = Bags.Worth(Bags.Scan(Bags.BagIDs()))
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(L["Grey items (vendor)"], money(w.junk), 0.8, 0.8, 0.8)
    GameTooltip:AddDoubleLine(L["Other items: auction"], money(w.ah), 0.8, 0.8, 0.8)
    GameTooltip:AddDoubleLine(L["Other items: vendor"], money(w.vendor), 0.8, 0.8, 0.8)
    local bank = Bags.FromCache(Bags.CharKey())
    if bank then
        local bw = Bags.Worth(bank)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["Bank (last visit)"])
        GameTooltip:AddDoubleLine(L["Auction"], money(bw.ah + bw.junk), 0.8, 0.8, 0.8)
        GameTooltip:AddDoubleLine(L["Vendor"], money(bw.vendor + bw.junk), 0.8, 0.8, 0.8)
    end
    GameTooltip:Show()
end

local function savePos() CW.HUD.SavePosition(frame) end -- shared layout store (Settings > Layout)

local function setSel(b, on)
    b.sel = on
    b.text:SetTextColor(Theme.Color(on and "goldBright" or "text"))
    Theme.SetBorderColor(b, on and "gold" or "border")
end

local function syncModes()
    for _, b in ipairs(frame.modes) do
        setSel(b, M.db.mode == b.mode)
        if M.db.mode == b.mode then frame.modeBtn.text:SetText(b.label) end
    end
end

local function build()
    if frame then return frame end
    local f = CreateFrame("Frame", "TemperedWorksBags", UIParent, "BackdropTemplate")
    frame = f
    f:SetFrameStrata("HIGH")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(s) if CW.HUD.CanMove(s) then s:StartMoving() end end)
    f:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); savePos() end)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "border") end
    CW.HUD.Attach(f, "bagswindow", { label = L["Bags"], point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -60, y = 110 })

    f.title = Theme.CreateTitle(f, 22, "sand")
    f.title:SetPoint("TOPLEFT", PAD + 4, -PAD - 6)
    f.close = Theme.CreateIconButton(f, 20, "x", L["Close"], "common-icon-redx")
    f.close:SetPoint("TOPRIGHT", -PAD + 2, -PAD + 2)
    f.close:SetScript("OnClick", function() f:Hide() end)

    -- layout: a small dropdown at the right of the search bar
    f.modeBtn = Theme.CreateButton(f, 112, 22, "")
    f.modeBtn:SetPoint("TOPRIGHT", -PAD, -52)
    f.modeBtn.text:ClearAllPoints(); f.modeBtn.text:SetPoint("LEFT", 8, 0); f.modeBtn.text:SetJustifyH("LEFT")
    f.modeBtn.arrow = Theme.CreateIcon(f.modeBtn, "chevron_down", 10, "muted")
    f.modeBtn.arrow:SetPoint("RIGHT", -6, 0)
    f.menu = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.menu:SetFrameStrata("DIALOG")
    f.menu:SetSize(112, 3 * 22 + 6)
    f.menu:SetPoint("TOPRIGHT", f.modeBtn, "BOTTOMRIGHT", 0, -2)
    Theme.ApplyBackdrop(f.menu, "bg", "border")
    f.menu:Hide()
    f.modes = {}
    for k, def in ipairs({ { "merged", L["Merged"] }, { "bags", L["Per bag"] }, { "category", L["Categories"] } }) do
        local b = Theme.CreateButton(f.menu, 106, 20, def[2])
        b.mode, b.label = def[1], def[2]
        b:SetPoint("TOPLEFT", 3, -3 - (k - 1) * 22)
        b:SetScript("OnLeave", function(self) setSel(self, self.sel) end)
        b:SetScript("OnClick", function(self) M.db.mode = self.mode; f.menu:Hide(); syncModes(); V.Refresh() end)
        f.modes[#f.modes + 1] = b
    end
    f.modeBtn:SetScript("OnClick", function() f.menu:SetShown(not f.menu:IsShown()) end)
    f.search = Theme.CreateEditBox(f, 100, 22)
    f.search:SetPoint("TOPLEFT", PAD, -52)
    f.search:SetPoint("RIGHT", f.modeBtn, "LEFT", -6, 0)
    f.search:SetScript("OnTextChanged", function(self)
        state.text = self:GetText() or ""
        for i = 1, state.used do if cells[i].entry then paintCell(cells[i], cells[i].entry) end end
    end)
    f.searchHint = Theme.CreateFontString(f.search, 11, "muted")
    f.searchHint:SetPoint("LEFT", 6, 0)
    f.searchHint:SetText(L["Search"])
    f.search:HookScript("OnEditFocusGained", function() f.searchHint:Hide() end)
    f.search:HookScript("OnEditFocusLost", function(self) f.searchHint:SetShown((self:GetText() or "") == "") end)

    grid = CreateFrame("Frame", nil, f)
    grid:SetPoint("TOPLEFT", PAD, -TOP)
    f.empty = Theme.CreateFontString(grid, 12, "muted")
    f.empty:SetPoint("TOPLEFT", 0, 0)
    f.empty:SetText(L["No bank data yet: open your bank once."])
    f.empty:Hide()

    -- footer
    f.money = Theme.CreateFontString(f, 12, "sand")
    f.money:SetPoint("BOTTOMLEFT", PAD, PAD)
    f.moneyHit = CreateFrame("Button", nil, f)
    f.moneyHit:SetPoint("TOPLEFT", f.money, "TOPLEFT", -2, 2); f.moneyHit:SetPoint("BOTTOMRIGHT", f.money, "BOTTOMRIGHT", 2, -2)
    f.moneyHit:SetScript("OnEnter", V.MoneyTip)
    f.moneyHit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.info = Theme.CreateFontString(f, 11, "muted")
    f.info:SetPoint("BOTTOMLEFT", PAD, PAD + 18)
    f.char = Theme.CreateButton(f, 150, 22, "")
    f.char:SetPoint("BOTTOMLEFT", PAD, PAD - 4)
    f.char:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    f.char:SetScript("OnClick", function(_, button)
        local keys, cur = Bags.Characters(), state.char or Bags.CharKey()
        if button == "RightButton" and IsShiftKeyDown() then
            Bags.Forget(cur); state.char = nil; V.Refresh(); return
        end
        for i, k in ipairs(keys) do if k == cur then state.char = keys[i % #keys + 1]; break end end
        if not state.char or state.char == cur then state.char = keys[1] end
        V.Refresh()
    end)
    f.char:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L["Click: next character"]); GameTooltip:AddLine(L["Shift + right-click: forget this character"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f.char:HookScript("OnLeave", function() GameTooltip:Hide() end)

    -- loader over the grid while sorting (Bags.OnSort); eats clicks so nothing is picked up mid-sort
    f.busy = CreateFrame("Frame", nil, f)
    f.busy:SetPoint("TOPLEFT", PAD, -TOP)
    f.busy:SetPoint("BOTTOMRIGHT", -PAD, PAD + 24)
    f.busy:SetFrameLevel(f:GetFrameLevel() + 50)
    f.busy:EnableMouse(true)
    f.busy.bg = f.busy:CreateTexture(nil, "BACKGROUND")
    f.busy.bg:SetAllPoints()
    f.busy.bg:SetColorTexture(Theme.Color("bg"))
    f.busy.img = f.busy:CreateTexture(nil, "ARTWORK")
    f.busy.img:SetSize(64, 64)
    f.busy.img:SetPoint("CENTER", 0, 10)
    Theme.PlayAnim(f.busy, f.busy.img, "goblin")
    f.busy.text = Theme.CreateFontString(f.busy, 12, "sand")
    f.busy.text:SetPoint("TOP", f.busy.img, "BOTTOM", 0, -4)
    f.busy.text:SetText(L["Sorting"] .. "...")
    f.busy:Hide()

    f.sort = Theme.CreateButton(f, 60, 22, L["Sort"])
    f.sort:SetPoint("BOTTOMRIGHT", -PAD, PAD - 4)
    f.sort:SetScript("OnClick", Bags.Sort)
    f.bank = Theme.CreateButton(f, 70, 22, L["Bank"])
    f.bank:SetPoint("RIGHT", f.sort, "LEFT", -4, 0)
    f.bank:SetScript("OnClick", function()
        M.db.view = M.db.view == "bank" and "bags" or "bank"
        state.char = state.char or Bags.CharKey()
        V.Refresh()
    end)
    f.bagbtn = Theme.CreateButton(f, 24, 22)
    f.bagbtn:SetPoint("RIGHT", f.bank, "LEFT", -4, 0)
    f.bagbtn.tex = Theme.CreateIcon(f.bagbtn, "bag", 14, "gold", "ARTWORK")
    f.bagbtn.tex:SetPoint("CENTER")
    f.bagbtn:SetScript("OnClick", function() f.strip:SetShown(not f.strip:IsShown()); V.Refresh() end)
    f.bagbtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Replace a bag"]); GameTooltip:Show()
    end)
    f.bagbtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
    -- keyring: a section at the bottom of the bags (option "keys"); the button shows whether it is on
    f.keybtn = Theme.CreateButton(f, 24, 22)
    f.keybtn:SetPoint("RIGHT", f.bagbtn, "LEFT", -4, 0)
    f.keybtn.tex = Theme.CreateIcon(f.keybtn, "key", 14, "muted", "ARTWORK")
    f.keybtn.tex:SetPoint("CENTER")
    f.keybtn:SetScript("OnClick", function() M.db.keys = not M.db.keys; V.EnsureCells(); V.Refresh() end)
    f.keybtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(M.db.keys and L["Hide the keys"] or L["Show the keys"]); GameTooltip:Show()
    end)
    f.keybtn:HookScript("OnLeave", function(self) GameTooltip:Hide(); if M.db.keys then Theme.SetBorderColor(self, "gold") end end)
    -- at the banker: store the pieces only your other spec wears (Advisor's plan; hidden when there is none)
    f.offbtn = Theme.CreateButton(f, 24, 22)
    f.offbtn.tex = Theme.CreateIcon(f.offbtn, "upgrade_off", 16, nil, "ARTWORK")
    f.offbtn.tex:SetPoint("CENTER")
    f.offbtn:SetScript("OnClick", function()
        local A = CW.Modules.Get("Advisor")
        if A and A.enabled then A:StoreOffSpec() end
    end)
    f.offbtn:HookScript("OnEnter", function(self)
        local A = CW.Modules.Get("Advisor")
        local plan = A and A.enabled and A:BankPlan()
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L["Store your other spec's gear"])
        for _, l in ipairs(plan and plan.tip or {}) do GameTooltip:AddLine(l[1], l[2], l[3], l[4]) end
        GameTooltip:Show()
    end)
    f.offbtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
    f.offbtn:Hide()
    f.strip = CreateFrame("Frame", nil, f)
    f.strip:SetPoint("BOTTOMLEFT", PAD, PAD + 34)
    f.strip:SetSize(34 * #Bags.BagIDs(), BIG)
    f.strip:Hide()

    f:SetScript("OnShow", function() syncModes(); V.Refresh() end)
    -- Like Bagnon: no keyboard capture at all, Escape goes through the game's UISpecialFrames list.
    if UISpecialFrames then tinsert(UISpecialFrames, "TemperedWorksBags") end
    -- HookScript, not SetScript: a hook cannot taint the game menu Escape path (SpellStopCasting), a replaced handler can
    f:HookScript("OnHide", function()
        f.menu:Hide()
        if V.noSync then return end
        -- deferred: Escape reaches us from the game's secure path, closing the game's bags from here would taint it
        if C_Timer and C_Timer.After then C_Timer.After(0, V.SyncBlizzard) else V.SyncBlizzard() end
    end)
    -- the window is created shown: this first Hide must not close the game's bags (OnHide syncs them), or after a reload
    -- the game believes its bags are closed while ours are open, and the next press of the bag key does nothing
    V.noSync = true; f:Hide(); V.noSync = false
    syncModes()
    return f
end

V.Build = build

-- Should the window be protected after all, Show/Hide are blocked in combat: fake it with alpha, finish when combat ends.
local pendingShown
function V.Show()
    local f = build()
    local gear = CW.Modules.Get("Gear")
    if gear and gear.OnBagsShown then gear:OnBagsShown() end
    if locked() then pendingShown = true; f:SetAlpha(1) else f:Show() end
end
function V.Hide()
    if not frame then return end
    if locked() then pendingShown = false; frame:SetAlpha(0) else frame:Hide() end
end
function V.Toggle() if V.IsShown() then V.Hide() else V.Show() end end
function V.EndCombat()
    if pendingShown == nil or not frame then return end
    local show = pendingShown; pendingShown = nil
    frame:SetAlpha(1)
    if show then frame:Show() else frame:Hide() end
end
function V.IsShown()
    if pendingShown ~= nil then return pendingShown end
    return frame and frame:IsShown()
end
function Bags.Toggle() V.Toggle() end
function Bags.OpenBank()
    M.db.view = "bank"
    state.char = state.char or Bags.CharKey()
    V.Show(); V.Refresh()
end

----------------------------------------------------------------------
-- Replacing the game's bags: its open/close functions are hooked (never replaced: no taint), then its frames are closed.
----------------------------------------------------------------------
local hooked, closing, muted
local CONTAINERS = { "ContainerFrameCombinedBags" }
for i = 1, 13 do CONTAINERS[#CONTAINERS + 1] = "ContainerFrame" .. i end

-- The game's own frames are never closed while we replace them: they stay open (IsShown) under a hidden parent, so the
-- game believes its bags are open and the next press of the bag key makes it CLOSE them, which closes ours. Closed
-- instead, the game would just open them again at every press. Reparenting is what Bagnon does; it also works in combat
-- (these frames are not protected; one that is would be skipped until the next open).
local hiddenParent
local function mute(f)
    if not f or (f.IsProtected and f:IsProtected() and inCombat()) then return end
    hiddenParent = hiddenParent or CreateFrame("Frame")
    hiddenParent:Hide()
    if f:GetParent() ~= hiddenParent then f.twParent = f:GetParent(); f:SetParent(hiddenParent) end
end

local function muteAll()
    muted = true
    for _, name in ipairs(CONTAINERS) do mute(_G[name]) end
end

local function unmuteAll()
    muted = false
    for _, name in ipairs(CONTAINERS) do
        local f = _G[name]
        if f and f.twParent and not (f.IsProtected and f:IsProtected() and inCombat()) then f:SetParent(f.twParent); f.twParent = nil end
    end
end

--- Close the game's (invisible) bags so that its idea of what is open matches ours.
local function closeBlizzard()
    if closing or not CloseAllBags or (InCombatLockdown and InCombatLockdown()) then return end
    closing = true
    pcall(CloseAllBags)
    closing = false
end

function V.Trace(on) V.trace = on and true or false end
function V.SyncBlizzard() if M.enabled and M.db.replace then closeBlizzard() end end

local function hookBlizzard()
    if hooked or not hooksecurefunc then return end
    hooked = true
    -- ToggleAllBags may call OpenAllBags/CloseAllBags itself: the first hook of a frame records our state from before the
    -- call, and a toggle decides from that (otherwise the inner "open" shows the window and the toggle hides it again).
    local before
    local function on(name, kind)
        return function(...)
            if V.trace then print(string.format("|cff66ccffTW bags|r %s kind=%s closing=%s shown=%s before=%s", name, kind, tostring(closing), tostring(V.IsShown()), tostring(before))) end
            if closing or kind == "ignore" or not (M.enabled and M.db.replace) then return end
            if before == nil then
                before = V.IsShown() and true or false
                if C_Timer and C_Timer.After then C_Timer.After(0, function() before = nil end) else before = nil end
            end
            if kind == "toggle" then kind = before and "close" or "open" end
            if kind == "open" then
                V.Show(); muteAll()
            else
                -- the game is closing its own bags (it toggles them one by one): closing them for it here would make it reopen the rest
                V.noSync = true; V.Hide(); V.noSync = false
                -- once the game is done with its loop, make sure none of its bags is left open (even invisible ones)
                if C_Timer and C_Timer.After then
                    C_Timer.After(0.1, function()
                        if V.IsShown() then -- something showed it again: the game asked for a close, so close it for good
                            V.noSync = true; V.Hide(); V.noSync = false
                        end
                        closeBlizzard()
                    end)
                end
            end
        end
    end
    for name, kind in pairs({ OpenAllBags = "open", OpenBackpack = "open", OpenBag = "open", CloseAllBags = "close", CloseBackpack = "close",
        CloseBag = "ignore", ToggleAllBags = "toggle", ToggleBackpack = "toggle", ToggleBag = "toggle" }) do
        if _G[name] then hooksecurefunc(name, on(name, kind)) end
    end
end

Bags.Hook("enable", function() hookBlizzard() end)
Bags.Hook("disable", function() V.Hide(); unmuteAll() end)
Bags.OnSort = function(on) if frame and frame.busy then frame.busy:SetShown(on) end end
Bags.Hook("option", function() if not M.db.replace then unmuteAll() end; if frame then syncModes(); V.Refresh() end end)
Bags.Hook("refresh", function(ev) if ev == "PLAYER_REGEN_ENABLED" then V.EndCombat() end; V.Refresh(ev) end)
