local ADDON_NAME, CW = ...
local L = CW.L

-- Bag window: toolbar (layout, search), grid of item slots, footer (money, free slots, bag slots, bank, sort).
-- Item slots are secure buttons: right-click uses the item through the secure "item" action, so nothing can taint in combat;
-- secure buttons cannot be moved or re-assigned in combat, so a refresh then only repaints what is already there and the
-- real layout is redone when combat ends (PLAYER_REGEN_ENABLED reaches Refresh through the module).
local Theme, Bags = CW.Theme, CW.Bags
local M = Bags.mod
local floor, ceil, max = math.floor, math.ceil, math.max

local V = {}
Bags.View = V

local GAP, PAD, TOP, FOOT, MINW, HEAD_H, STRIP_H = 4, 16, 90, 38, 440, 18, 46
local frame, grid
local cells, heads = {}, {}
local state = { text = "", used = 0, live = nil }

local function inCombat() return InCombatLockdown and InCombatLockdown() end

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

local function paintCell(b, e)
    b.entry = e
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
        local col = db.qualityBorder and (e.quality or 1) >= 2 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[e.quality]
        if qk == "starter" then Theme.SetBorderColor(b, "goldBright")   -- quest items stand out whatever their quality
        elseif qk == "quest" then Theme.SetBorderColor(b, "orange")
        elseif col then b:SetBackdropBorderColor(col.r, col.g, col.b, 1) else Theme.SetBorderColor(b, "border") end
    else
        b.icon:SetTexture(nil)
        b.mark:SetText("")
        b.cd:Clear()
        b.count:SetText("")
        Theme.SetBorderColor(b, "border")
    end
    b:SetAlpha((state.text ~= "" and not Bags.Match(e, state.text)) and 0.25 or 1) -- search: what does not match fades
end

local function pickup(b)
    if not b.readonly and C_Container and C_Container.PickupContainerItem then C_Container.PickupContainerItem(b.bag, b.slot) end
end

local function newCell()
    local b = CreateFrame("Button", nil, grid, "SecureActionButtonTemplate,BackdropTemplate")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetAttribute("useOnKeyDown", false) -- the secure right-click must fire on release like the registered clicks
    b:RegisterForDrag("LeftButton")
    Theme.ApplyBackdrop(b, "bgRow", "border")
    b.bagbg = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.bagbg:SetPoint("TOPLEFT", 3, -3); b.bagbg:SetPoint("BOTTOMRIGHT", -3, 3)
    b.bagbg:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.bagbg:SetDesaturated(true)                       -- grayscale, then tinted by the theme accent (amber / steel blue)
    b.bagbg:SetVertexColor(Theme.Color("gold"))
    b.bagbg:SetAlpha(0.16)
    b.icon = b:CreateTexture(nil, "ARTWORK")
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
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(Theme.Color("goldDim"))
    -- right-click is the secure "item" action (set in assign); left-click and drags are ours
    b:SetScript("PreClick", function(self, button)
        local e = self.entry
        -- at a vendor a right-click sells: done here, and the secure "item" action is muted for this click (restored in PostClick)
        if button == "RightButton" and not self.readonly and e and e.link and MerchantFrame and MerchantFrame:IsShown()
            and C_Container and C_Container.UseContainerItem and not InCombatLockdown() then
            self:SetAttribute("type2", nil); self.muted = true
            C_Container.UseContainerItem(self.bag, self.slot)
            return
        end
        if button ~= "LeftButton" then return end
        if e and e.link and HandleModifiedItemClick and (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(e.link) then return end
        pickup(self)
    end)
    b:SetScript("PostClick", function(self)
        if self.muted then self.muted = nil; self:SetAttribute("type2", "item") end
    end)
    b:SetScript("OnDragStart", pickup)
    b:SetScript("OnReceiveDrag", pickup)
    CW.Tooltip.Bind(b, function(self)
        local e = self.entry
        if not (e and e.link and GameTooltip) then return false end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.readonly then GameTooltip:SetHyperlink(e.link) else GameTooltip:SetBagItem(self.bag, self.slot) end
        GameTooltip:Show()
        return true
    end)
    -- vendor open: the sell cursor (coin) tells that a right-click sells (once on entering, not on every refresh)
    b:HookScript("OnEnter", function(self)
        local sell = (C_Container and C_Container.ShowContainerSellCursor) or ShowContainerSellCursor
        if sell and self.entry and self.entry.link and not self.readonly and MerchantFrame and MerchantFrame:IsShown() then sell(self.bag, self.slot) end
    end)
    b:HookScript("OnLeave", function() if ResetCursor then ResetCursor() end end)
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
    b:SetAttribute("type2", (not readonly) and "item" or nil)
    b:SetAttribute("item", (not readonly) and (e.bag .. " " .. e.slot) or nil)
    b.glow:Hide()
    paintCell(b, e)
    b:Show()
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

local function containers()
    local live = M.db.view ~= "bank"
    if live then return Bags.Scan(Bags.BagIDs()), nil, true end
    local c, data = Bags.FromCache(state.char or Bags.CharKey())
    return c or {}, data, false
end

local function updateFooter(cont, data, live)
    local f = frame
    if live then
        f.title:SetText(L["Bags"])
        f.money:SetText(CW.Loot.Money(GetMoney and GetMoney() or 0))
        local free, total = Bags.Totals(cont)
        f.info:SetText(string.format(L["Free: %d/%d"], free, total))
    else
        f.title:SetText(string.format(L["%s's bank"], data and data.name or "?"))
        f.money:SetText("")
        f.info:SetText(data and string.format(L["Data from %s"], date("%Y-%m-%d %H:%M", data.t)) or L["No bank data yet: open your bank once."])
    end
    f.char:SetShown(not live)
    f.char.text:SetText(data and data.name or "?")
    f.money:SetShown(live); f.moneyHit:SetShown(live); f.bank.text:SetText(live and L["Bank"] or L["Bags"])
    f.sort:SetShown(live)
    f.bagbtn:SetShown(live)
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
        b.icon = b:CreateTexture(nil, "ARTWORK")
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
    local cont, data, live = containers()
    state.live = live
    local sections = Bags.Layout(cont, db.mode)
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
    local strip = frame.strip:IsShown() and live
    frame.strip:SetShown(strip)
    frame:SetSize(max(MINW, gw + 2 * PAD), TOP + y + FOOT + PAD + (strip and STRIP_H or 0))
    paintStrip()
    updateFooter(cont, data, live)
end

--- In combat: repaint the existing slots from a fresh scan, nothing moves.
local function paint()
    bagTex = {}
    local lookup = {}
    for _, c in ipairs(Bags.Scan(Bags.BagIDs())) do
        for slot = 1, c.size do lookup[c.bag .. ":" .. slot] = c.items[slot] end
    end
    for i = 1, state.used do
        local b = cells[i]
        if b and not b.readonly then paintCell(b, lookup[b.bag .. ":" .. b.slot] or { bag = b.bag, slot = b.slot, empty = true }) end
    end
    paintStrip()
end

function V.Refresh(event)
    if not (frame and frame:IsShown()) then return end
    if event == "PLAYER_MONEY" then
        if state.live then frame.money:SetText(CW.Loot.Money(GetMoney and GetMoney() or 0)) end
    elseif inCombat() and state.used > 0 and state.live and M.db.view ~= "bank" then
        paint()
    else
        relayout()
    end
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

local function savePos()
    local point, _, relPoint, x, y = frame:GetPoint()
    M.db.pos = { point = point, relPoint = relPoint, x = x, y = y }
end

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
    f:SetScript("OnDragStart", function(s) s:StartMoving() end)
    f:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); savePos() end)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "border") end
    local p = M.db.pos
    f:SetPoint(p and p.point or "BOTTOMRIGHT", UIParent, p and p.relPoint or "BOTTOMRIGHT", p and p.x or -60, p and p.y or 110)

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
    f:Hide()
    syncModes()
    return f
end

-- The window holds secure item buttons, so Show/Hide are blocked in combat: fake it with alpha, finish when combat ends.
local pendingShown
function V.Show()
    local f = build()
    if inCombat() then pendingShown = true; f:SetAlpha(1) else f:Show() end
end
function V.Hide()
    if not frame then return end
    if inCombat() then pendingShown = false; frame:SetAlpha(0) else frame:Hide() end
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

-- The game's own frames are never closed while we replace them: they stay open but invisible (alpha 0, tiny), so the game
-- believes its bags are open and the next press of the bag key makes it CLOSE them, which closes ours. Closed instead,
-- the game would just open them again at every press. Protected frames cannot be changed in combat: skipped then.
local function mute(f)
    if not f or (InCombatLockdown and InCombatLockdown()) then return end
    f:SetAlpha(0); f:SetScale(0.001)
end

local function muteAll()
    muted = true
    for _, name in ipairs(CONTAINERS) do
        local f = _G[name]
        if f then
            if not f.cwHooked and f.HookScript then
                f.cwHooked = true
                f:HookScript("OnShow", function(self) if muted then mute(self) end end)
            end
            if f:IsShown() then mute(f) end
        end
    end
end

local function unmuteAll()
    muted = false
    if InCombatLockdown and InCombatLockdown() then return end
    for _, name in ipairs(CONTAINERS) do
        local f = _G[name]
        if f then f:SetAlpha(1); f:SetScale(1) end
    end
end

--- Close the game's (invisible) bags so that its idea of what is open matches ours.
local function closeBlizzard()
    if closing or not CloseAllBags or (InCombatLockdown and InCombatLockdown()) then return end
    closing = true
    pcall(CloseAllBags)
    closing = false
end

--- /tw bags state: what is visible, for debugging.
function V.State()
    print("TW bags: ours shown=" .. tostring(V.IsShown()) .. " muted=" .. tostring(muted) .. " combat=" .. tostring(InCombatLockdown and InCombatLockdown()))
    for _, name in ipairs(CONTAINERS) do
        local f = _G[name]
        if f and f:IsShown() then print(string.format("  %s shown alpha=%.2f scale=%.3f", name, f:GetAlpha(), f:GetScale())) end
    end
end

function V.SyncBlizzard() if M.enabled and M.db.replace then closeBlizzard() end end

local function hookBlizzard()
    if hooked or not hooksecurefunc then return end
    hooked = true
    -- ToggleAllBags may call OpenAllBags/CloseAllBags itself: the first hook of a frame records our state from before the
    -- call, and a toggle decides from that (otherwise the inner "open" shows the window and the toggle hides it again).
    local before
    local function on(name, kind)
        return function(...)
            if Bags.debug then print("TW bags hook", name, "shown", tostring(V.IsShown())) end
            if closing or kind == "ignore" or not (M.enabled and M.db.replace) then return end
            if before == nil then
                before = V.IsShown() and true or false
                if C_Timer and C_Timer.After then C_Timer.After(0, function() before = nil end) else before = nil end
            end
            if kind == "toggle" then kind = before and "close" or "open" end
            if Bags.debug then print("TW bags decision", kind, "before", tostring(before)) end
            if kind == "open" then
                V.Show(); muteAll()
            else
                -- the game is closing its own bags (it toggles them one by one): closing them for it here would make it reopen the rest
                V.noSync = true; V.Hide(); V.noSync = false
                -- once the game is done with its loop, make sure none of its bags is left open (even invisible ones)
                if C_Timer and C_Timer.After then
                    C_Timer.After(0.1, function()
                        if V.IsShown() then -- something showed it again: the game asked for a close, so close it for good
                            if Bags.debug then print("TW bags: window was shown again, hiding") end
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
