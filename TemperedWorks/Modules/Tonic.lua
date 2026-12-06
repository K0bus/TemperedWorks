local ADDON_NAME, CW = ...
local L = CW.L

-- SurvivalTonic: two fixed slots (food on the left, drink on the right), one click uses the best item of that kind; warns when your
-- stock runs low, and tells you when a vendor sells something better than what you carry.
--
-- Items are found by their item class (Consumable > Food & Drink, language independent); only the tooltip's "Use:" line is
-- read for the amount restored, and the word "mana" tells a drink from a food. The click button is a secure button:
-- its target only changes out of combat. Bind it with a macro:  /click TemperedWorksTonicButton
local Theme = CW.Theme
local format, floor, max, min = string.format, math.floor, math.max, math.min

local T = CW.Modules.Register("Tonic", {
    category = "items",
    title = L["Food and drink"],
    desc = L["One-click best food or drink for your health and mana, low stock and vendor alerts."],
    icon = "star",
    defaults = { showWidget = true, bandages = true, bandagePriority = false, spareBuffFood = true, showWhen = "always", needBelow = 60, dishAlert = "off", lowStock = 10, vendorAlert = true, showBackground = true, opacity = 85 },
    options = {
        { key = "showWidget", basic = true, group = L["Button"], type = "check", label = L["Show the food and drink button"], hint = L["The click button with your best food or drink and your stock."] },
        { key = "showWhen", basic = true, group = L["Button"], type = "choice", label = L["Show the button"],
          hint = L["Always, or only when your health or mana is low (or a dish is ready, see below)."],
          choices = { { "always", L["Always"] }, { "needed", L["When needed"] } } },
        { key = "needBelow", basic = true, group = L["Button"], type = "number", min = 10, max = 95, step = 5, label = L["Needed below (%)"],
          hint = L["With \"When needed\": the button appears when health or mana falls under this percentage."] },
        { key = "dishAlert", group = L["Button"], type = "choice", label = L["Show for a dish"],
          hint = L["With \"When needed\": also appear when you carry a \"well fed\" dish and are not fed yet."],
          choices = { { "off", L["Never"] }, { "dungeon", L["In dungeons"] }, { "everywhere", L["Everywhere"] } } },
        { key = "spareBuffFood", group = L["Choice of item"], type = "check", label = L["Keep \"well fed\" dishes"],
          hint = L["The button skips dishes that give a stat buff, so they are not wasted while questing. They are still used when nothing else is left."] },
        { key = "bandages", group = L["Choice of item"], type = "check", label = L["Use bandages when out of food"],
          hint = L["The health slot offers your best bandage (used on yourself) when you carry no food."] },
        { key = "bandagePriority", group = L["Choice of item"], type = "check", label = L["Bandages before food"],
          hint = L["The health slot offers your bandages first and keeps food for when you have no bandage left."] },
        { key = "lowStock", basic = true, group = L["Alerts"], type = "number", min = 0, max = 60, step = 5, label = L["Low stock warning"], hint = L["Warn when you carry fewer than this many (0 turns it off)."] },
        { key = "vendorAlert", group = L["Alerts"], type = "check", label = L["Alert for better vendor items"], hint = L["Notification when a vendor sells food or drink better than yours that you can use."] },
        { key = "showBackground", group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text and the bar, without panel or border."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget backgrounds (not the text or the bar)."] },
    },
})

local LOW_COOLDOWN = 600 -- seconds between two low-stock warnings of the same kind

----------------------------------------------------------------------
-- Describing items
----------------------------------------------------------------------
--- Parse a tooltip "Use:" line: returns kind ("food" | "drink") and the amount restored, or nil.
function T.ParseUse(line)
    if not line or line == "" then return nil end
    local token = line:match("(%d[%d%s\194\160%.,]*)")
    local amount = token and tonumber((token:gsub("%D", "")))
    if not amount or amount <= 0 then return nil end
    local lower = line:lower()
    local drink = lower:find("mana", 1, true) or lower:find("maná", 1, true)
    return drink and "drink" or "food", amount
end

local scanner
--- Text of every tooltip line produced by `fill(tip)` (hidden scanner tooltip).
function T.GetLines(fill)
    if not scanner then
        scanner = CreateFrame("GameTooltip", "TemperedWorksScanTip", nil, "GameTooltipTemplate")
    end
    scanner:SetOwner(UIParent, "ANCHOR_NONE")
    scanner:ClearLines()
    fill(scanner)
    local out = {}
    for i = 1, scanner:NumLines() do
        local fs = _G["TemperedWorksScanTipTextLeft" .. i]
        out[#out + 1] = fs and fs:GetText() or ""
    end
    return out
end

--- The "Use:" line among tooltip lines.
function T.UseLine(lines)
    local prefix = ITEM_SPELL_TRIGGER_ONUSE or "Use:"
    for i = 2, #lines do
        if lines[i]:sub(1, #prefix) == prefix then return lines[i] end
    end
end

local cache = {}
local function itemInfo(id)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    return fn(id)
end

--- { id, kind, amount, level, icon, name } for a food/drink item, false for anything else, nil while the client has
--- not loaded the item yet (try again later).
function T.Describe(id, lines)
    if cache[id] ~= nil then return cache[id] end
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, icon, classID, subClassID = instant(id)
    if classID == nil then return nil end
    if classID ~= 0 or (subClassID ~= 5 and subClassID ~= 7) then cache[id] = false; return false end
    local name, _, _, _, level = itemInfo(id)
    if not name then return nil end
    lines = lines or T.GetLines(function(tip) tip:SetHyperlink("item:" .. id) end)
    local kind, amount = T.ParseUse(T.UseLine(lines))
    if not kind then cache[id] = false; return false end
    if subClassID == 7 then kind = "bandage" end -- Bandage subclass: heals health, whatever the line says
    local buff = false
    local tag = L["well fed"]:lower()
    for i = 2, #lines do
        if lines[i]:lower():find(tag, 1, true) then buff = true; break end
    end
    cache[id] = { id = id, kind = kind, amount = amount, level = level or 0, icon = icon, name = name, buff = buff }
    return cache[id]
end
function T.ForgetCache() cache = {} end

--- Higher is better: the required level decides, then the amount restored.
function T.Rank(item) return item.level * 1e6 + item.amount end

----------------------------------------------------------------------
-- Inventory and choice
----------------------------------------------------------------------
--- { { id, count }, ... } for everything in the bags.
function T.BagItems()
    local out, counts = {}, {}
    local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local getInfo = C_Container and C_Container.GetContainerItemInfo
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, numSlots(bag) or 0 do
            local id, count
            if getInfo then
                local info = getInfo(bag, slot)
                if info then id, count = info.itemID, info.stackCount end
            elseif GetContainerItemInfo then
                local _, c, _, _, _, _, _, _, _, itemID = GetContainerItemInfo(bag, slot)
                id, count = itemID, c
            end
            if id then counts[id] = (counts[id] or 0) + (count or 1) end
        end
    end
    for id, c in pairs(counts) do out[#out + 1] = { id = id, count = c } end
    return out
end

--- Scan the bags: self.inv = { food = { items }, drink = { items } } (usable ones first), totals per kind.
function T:Rescan()
    local inv = { food = {}, drink = {}, bandage = {}, special = { food = {}, drink = {}, bandage = {} }, total = { food = 0, drink = 0, bandage = 0 }, buffTotal = 0,
        pending = false }
    local spare = self.db.spareBuffFood ~= false
    local level = UnitLevel("player") or 1
    for _, it in ipairs(self.BagItems()) do
        local d = self.Describe(it.id)
        if d == nil then
            inv.pending = true
        elseif d and (d.kind ~= "bandage" or self.db.bandages ~= false) then
            local special = spare and d.buff
            if special then
                inv.buffTotal = inv.buffTotal + it.count
            else
                inv.total[d.kind] = inv.total[d.kind] + it.count
            end
            if d.buff and d.level <= level then
                if not inv.dish or self.Rank(d) > self.Rank(inv.dish) then inv.dish = d end
            end
            if d.level <= level then
                local pool = special and inv.special[d.kind] or inv[d.kind]
                pool[#pool + 1] = { item = d, count = it.count }
            end
        end
    end
    for _, kind in ipairs({ "food", "drink", "bandage" }) do
        table.sort(inv[kind], function(a, b) return self.Rank(a.item) > self.Rank(b.item) end)
        table.sort(inv.special[kind], function(a, b) return self.Rank(a.item) > self.Rank(b.item) end)
    end
    self.inv = inv
    self.scans = (self.scans or 0) + 1
    return inv
end

--- Best plain item of a kind; "well fed" dishes only when no plain one is left.
function T:Best(kind)
    local inv = self.inv
    local e = inv and inv[kind] and (inv[kind][1] or inv.special[kind][1])
    return e and e.item, e and e.count
end

--- Is a vendor offer better than what we carry? Returns true when it is usable and out-ranks our best of that kind.
function T:BetterThanOwned(d, level)
    if not d or d.level > level then return false end
    if d.buff and self.db.spareBuffFood ~= false then return false end -- dishes are not part of the daily pick
    local mine = self:Best(d.kind)
    return not mine or self.Rank(d) > self.Rank(mine)
end

--- Which kinds are running low (count below the threshold), given the totals.
function T:LowKinds(hasMana)
    local low = self.db.lowStock or 0
    local out = {}
    if low <= 0 or not self.inv then return out end
    if self.inv.total.food < low then out[#out + 1] = "food" end
    if hasMana and self.inv.total.drink < low then out[#out + 1] = "drink" end
    return out
end

----------------------------------------------------------------------
-- Game glue
----------------------------------------------------------------------
-- The client may hand addons "secret" numbers (current health/power): they can be displayed but not computed on or
-- compared. Everything below reads values through `readable` and degrades gracefully when they are hidden.
local function readable(v)
    return type(v) == "number" and not (issecretvalue and issecretvalue(v))
end

local function hasManaBar()
    local mana = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
    local m = UnitPowerMax("player", mana)
    if readable(m) then return m > 0 end
    local _, class = UnitClass("player") -- values hidden: fall back on the class
    return class ~= "WARRIOR" and class ~= "ROGUE"
end

--- Do you already carry the "well fed" buff? (false when the client hides the auras)
function T.WellFed()
    local tag = L["well fed"]:lower()
    for i = 1, 40 do
        local ok, name = pcall(function()
            if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
                local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
                return a and a.name or nil
            elseif UnitBuff then
                return (UnitBuff("player", i))
            end
        end)
        if not ok then return false end
        if not name then return false end
        if type(name) == "string" and not (issecretvalue and issecretvalue(name)) and name:lower():find(tag, 1, true) then
            return true
        end
    end
    return false
end

--- Do you carry the "Recently Bandaged" debuff (11196)? A new bandage would be refused. (false when the client hides auras)
function T.RecentlyBandaged()
    local ok, found = pcall(function()
        if C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then return C_UnitAuras.GetPlayerAuraBySpellID(11196) end
        if AuraUtil and AuraUtil.FindAuraByName then return GetSpellInfo and AuraUtil.FindAuraByName(GetSpellInfo(11196), "player", "HARMFUL") end
    end)
    return ok and found and true or false
end

local function inDungeon()
    if not IsInInstance then return false end
    local inside, kind = IsInInstance()
    return inside and (kind == "party" or kind == "raid") and true or false
end

----------------------------------------------------------------------
-- "When needed" with hidden values: the client will not let us read health/mana, but it can turn a percentage into an
-- opacity through a curve (1 below the threshold, 0 above) that we hand straight to SetAlpha.
----------------------------------------------------------------------
function T.CanGate()
    return (UnitHealthPercent and UnitPowerPercent and C_CurveUtil and C_CurveUtil.CreateCurve) and true or false
end

--- Curve output (health, mana) for the current values: `hi` below the threshold, `lo` above. Used as opacity (1/0) and
--- as the click area width (36/0.001). Returns hi,hi (always visible) if the client refuses.
function T:GateAlpha(hasMana, hi, lo)
    hi, lo = hi or 1, lo or 0
    local th = (self.db.needBelow or 60) / 100
    local ok, a1, a2 = pcall(function()
        self.curves = self.curves or {}
        local key = hi .. ":" .. lo
        local c = self.curves[key]
        if not c or c.th ~= th then
            local curve = C_CurveUtil.CreateCurve()
            if Enum and Enum.LuaCurveType and Enum.LuaCurveType.Linear and curve.SetType then curve:SetType(Enum.LuaCurveType.Linear) end
            curve:AddPoint(0, hi)
            curve:AddPoint(math.max(0, th - 0.01), hi)
            curve:AddPoint(th, lo)
            curve:AddPoint(1, lo)
            c = { curve = curve, th = th }
            self.curves[key] = c
        end
        local h = UnitHealthPercent("player", false, c.curve)
        local m = hasMana and UnitPowerPercent("player", 0, false, c.curve) or lo
        return h, m
    end)
    if not ok then return hi, hi end
    return a1, a2
end

--- Should the button be visible? `needed`: health or mana under the threshold (true when the client hides them).
function T:ShouldShow(needed, dishReady, dungeon)
    if self.db.showWhen ~= "needed" then return true end
    if needed then return true end
    local mode = self.db.dishAlert
    return dishReady and (mode == "everywhere" or (mode == "dungeon" and dungeon)) and true or false
end

--- Health and mana as fractions (0-1), or nil when the client hides them.
local function fractions()
    local hp, hpMax = UnitHealth("player"), UnitHealthMax("player")
    local pw, pwMax = UnitPower("player", 0), UnitPowerMax("player", 0)
    local fh = readable(hp) and readable(hpMax) and hpMax > 0 and (hp / hpMax) or nil
    local fm = readable(pw) and readable(pwMax) and pwMax > 0 and (pw / pwMax) or nil
    return fh, fm
end
local function now() return GetTime() end

function T:OnEnable()
    self.lastLow = {}
    self.scans = 0
    self:BuildWidget()
    self:ApplyOptions()
    self:Rescan()
    self:Refresh()
end

function T:OnDisable()
    if self.frame then self.frame:Hide() end
end

local function rescanSoon(self)
    if self.rescanPending or not C_Timer then return end
    self.rescanPending = true
    C_Timer.After(0.3, function()
        self.rescanPending = false
        if not self.enabled then return end
        self:Rescan()
        self:CheckLow()
        self:Refresh()
    end)
end
T:On("BAG_UPDATE_DELAYED", rescanSoon)
T:On("PLAYER_LEVEL_UP", rescanSoon)
T:On("GET_ITEM_INFO_RECEIVED", function(self) if self.inv and self.inv.pending then rescanSoon(self) end end)
T:On("PLAYER_ENTERING_WORLD", rescanSoon)
T:On("PLAYER_REGEN_ENABLED", function(self) self:Refresh() end) -- apply what could not change during combat
T:Every(0.5, function(self) self:Refresh() end)

function T:CheckLow()
    if (self.scans or 0) < 2 or not self.db.lowStock or self.db.lowStock <= 0 then return end -- first scan = login noise
    local t = now()
    for _, kind in ipairs(self:LowKinds(hasManaBar())) do
        if not self.lastLow[kind] or t - self.lastLow[kind] > LOW_COOLDOWN then
            self.lastLow[kind] = t
            local n = self.inv.total[kind]
            CW.Toast.Show({ key = "tonic-low-" .. kind, title = L["Low stock"], duration = 8,
                icon = self.lastIcon,
                text = format(kind == "food" and L["Only %d food left."] or L["Only %d drinks left."], n) })
        end
    end
end

----------------------------------------------------------------------
-- Vendors
----------------------------------------------------------------------
function T:ScanMerchant()
    if not self.db.vendorAlert or not GetMerchantNumItems then return end
    local level = UnitLevel("player") or 1
    local best = {}
    for i = 1, GetMerchantNumItems() do
        local link = GetMerchantItemLink and GetMerchantItemLink(i)
        local id = link and tonumber(link:match("item:(%d+)"))
        if id then
            local d = self.Describe(id, self.GetLines(function(tip) tip:SetMerchantItem(i) end))
            if d and self:BetterThanOwned(d, level) and (not best[d.kind] or self.Rank(d) > self.Rank(best[d.kind])) then
                best[d.kind] = d
            end
        end
    end
    for _, kind in ipairs({ "food", "drink" }) do
        local d = best[kind]
        if d then
            CW.Toast.Show({ key = "tonic-vendor-" .. kind, title = L["Better at this vendor"], duration = 10, icon = d.icon,
                text = format(L["%s (level %d) beats what you carry."], d.name, d.level) })
        end
    end
end
T:On("MERCHANT_SHOW", function(self) self:ScanMerchant() end)

----------------------------------------------------------------------
-- Widget: two fixed slots, food on the left and drink on the right (no drink slot without a mana bar)
----------------------------------------------------------------------
local SLOT_W, SLOT_H, GAP = 140, 52, 4

local function buildSlot(f, i, kind)
    local s = { kind = kind }
    local v = CreateFrame("Frame", nil, f, "BackdropTemplate")
    v:SetSize(SLOT_W, SLOT_H)
    v:SetPoint("LEFT", f, "LEFT", (i - 1) * (SLOT_W + GAP), 0)
    v:SetFrameLevel(f:GetFrameLevel() + 1)
    if Theme.CanSlice() then
        v:SetBackdrop(nil)
        v.fill = Theme.Slice(v, Theme.Art.hudBg, 12, "BACKGROUND", -6)
        v.edge = Theme.Slice(v, Theme.Art.hudBorder, 12, "BACKGROUND", -5)
    else
        Theme.ApplyBackdrop(v, "bgRow", "border")
    end
    s.view = v
    s.icon = v:CreateTexture(nil, "ARTWORK")
    s.icon:SetSize(32, 32)
    s.icon:SetPoint("TOPLEFT", v, "TOPLEFT", 8, -7)
    s.icon:SetTexture(Theme.IconPath("meal_off")) -- struck-through food/drink glyph until an item is chosen
    s.icon:SetVertexColor(0.5, 0.48, 0.44, 1)
    s.count = Theme.CreateFontString(v, 11, "text", "OVERLAY")
    s.count:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    s.count:SetPoint("BOTTOMRIGHT", s.icon, "BOTTOMRIGHT", -2, 2)
    s.name = Theme.CreateFontString(v, 12, "text")
    s.name:SetPoint("TOPLEFT", s.icon, "TOPRIGHT", 8, -1)
    s.name:SetPoint("RIGHT", v, "RIGHT", -8, 0)
    s.name:SetWordWrap(false)
    s.stock = Theme.CreateFontString(v, 10, "muted")
    s.stock:SetPoint("BOTTOMLEFT", s.icon, "BOTTOMRIGHT", 8, 1)
    s.stock:SetPoint("RIGHT", v, "RIGHT", -8, 0)
    s.stock:SetWordWrap(false)
    -- health (food) or mana (drink) under the icon: SetValue takes the client's hidden values as they are
    local bar = CreateFrame("StatusBar", nil, v)
    bar:SetPoint("BOTTOMLEFT", v, "BOTTOMLEFT", 8, 6)
    bar:SetPoint("BOTTOMRIGHT", v, "BOTTOMRIGHT", -8, 6)
    bar:SetHeight(4)
    bar:SetStatusBarTexture(Theme.WHITE)
    bar:SetStatusBarColor(Theme.Color(kind == "food" and "remaining" or "rested"))
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints()
    bar.bg:SetTexture(Theme.WHITE)
    bar.bg:SetVertexColor(0, 0, 0, 0.45)
    s.bar = bar

    local btn = CreateFrame("Button", i == 1 and "TemperedWorksTonicButton" or "TemperedWorksTonicButton2", f, "SecureActionButtonTemplate")
    btn:SetSize(SLOT_W, SLOT_H)
    btn:SetPoint("LEFT", f, "LEFT", (i - 1) * (SLOT_W + GAP), 0)
    btn:SetFrameLevel(f:GetFrameLevel() + 10)
    btn:RegisterForClicks("AnyUp", "AnyDown")
    btn:SetAttribute("type", "macro")
    btn.itemID = false -- "not applied yet": the first Refresh always sets it, even with nothing to use
    btn:SetScript("OnEnter", function(self_)
        GameTooltip:SetOwner(self_, "ANCHOR_RIGHT")
        if self_.itemID then GameTooltip:SetHyperlink("item:" .. self_.itemID)
        else GameTooltip:SetText(kind == "food" and L["Food"] or L["Drink"]) end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["Click to use"], 0.7, 0.7, 0.7)
        GameTooltip:AddLine("/click " .. self_:GetName(), 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    s.button = btn
    btn.icon, btn.count = s.icon, s.count
    -- When the client hides health and mana, "when needed" cannot hide the slot: it turns the slot transparent and
    -- covers it with a mouse-eating frame while its value is fine. The cover is anchored to the fill of an invisible
    -- status bar whose value comes straight from a percentage curve (the client accepts secret values there).
    local sb = CreateFrame("StatusBar", nil, f)
    sb:SetSize(SLOT_W, SLOT_H)
    sb:SetPoint("LEFT", f, "LEFT", (i - 1) * (SLOT_W + GAP), 0)
    sb:SetStatusBarTexture(Theme.WHITE)
    sb:SetMinMaxValues(0, 1)
    sb:SetValue(0) -- 0 = nothing covered
    local tex = sb:GetStatusBarTexture()
    if tex and tex.SetAlpha then tex:SetAlpha(0) end
    local cover = CreateFrame("Frame", nil, f)
    cover:SetFrameLevel(f:GetFrameLevel() + 15)
    cover:SetPoint("TOPLEFT", tex, "TOPLEFT")
    cover:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT")
    cover:EnableMouse(true)
    cover.bar = sb
    s.cover = cover
    return s
end

function T:BuildWidget()
    if self.frame then return end
    local f = CW.HUD.Create("tonic", { w = 2 * SLOT_W + GAP, h = SLOT_H, point = "BOTTOMLEFT", x = 24, y = 220, label = L["Food and drink"], panel = false })
    f.slots = { buildSlot(f, 1, "food"), buildSlot(f, 2, "drink") }
    f.button = f.slots[1].button
    f.name, f.stock = f.slots[1].name, f.slots[1].stock
    self.frame = f
end

function T:ApplyOptions()
    local f = self.frame
    if not f then return end
    f:SetShown(self.enabled and self.db.showWidget and true or false)
    for _, s in ipairs(f.slots) do
        CW.HUD.SetBackground(s.view, self.db.showBackground ~= false)
        CW.HUD.SetOpacity(s.view, (self.db.opacity or 85) / 100)
    end
    self:Refresh()
end
T.OnOption = T.ApplyOptions

local function stockText(self, s)
    local inv = self.inv
    local low = self.db.lowStock or 0
    local n = inv.total[s.kind]
    local color = (low > 0 and n < low) and Theme.Hex("remaining") or Theme.Hex("muted")
    local text = color .. (s.kind == "food" and L["Food"] or L["Drink"]) .. " " .. n .. "|r"
    if s.kind == "food" and (inv.buffTotal or 0) > 0 then text = text .. "   " .. Theme.Hex("muted") .. L["Dishes"] .. " " .. inv.buffTotal .. "|r" end
    if s.kind == "food" and (inv.total.bandage or 0) > 0 then text = text .. "   " .. Theme.Hex("muted") .. L["Bandages"] .. " " .. inv.total.bandage .. "|r" end
    return text
end

--- "low" (needs it now), "fine", or "gate" (value hidden: let the client's curve decide) for one health/mana value.
local function need(v, th, always, canGate)
    if always then return "low" end
    if v ~= nil then return v < th and "low" or "fine" end
    return canGate and "gate" or "low"
end

--- Point the buttons at the right items (out of combat only) and refresh the texts.
function T:Refresh()
    local f = self.frame
    if not f or not self.inv then return end
    local inCombat = InCombatLockdown and InCombatLockdown()
    local hasMana = hasManaBar()
    local hp, mana = fractions()
    local th = (self.db.needBelow or 60) / 100
    local always, editing = self.db.showWhen ~= "needed", CW.HUD.editing
    local canGate = self.CanGate()
    local st = { need(hp, th, always, canGate), need(mana, th, always, canGate) }
    -- a "well fed" dish takes the food slot when it is worth offering and the food slot is not already asking for food
    local dish
    if not always and self.db.dishAlert ~= "off" and self.inv.dish and st[1] ~= "low" and (self.db.dishAlert == "everywhere" or inDungeon())
        and not self.WellFed() then
        dish, st[1] = self.inv.dish, "low"
    end
    local aHP, aMana, cHP, cMana
    if st[1] == "gate" or st[2] == "gate" then
        aHP, aMana = self:GateAlpha(hasMana)
        cHP, cMana = self:GateAlpha(hasMana, 0, 1)
    end
    local gateA, gateC = { aHP, aMana }, { cHP, cMana }
    local anyShown, undecided = editing and true or false, false
    for i, s in ipairs(f.slots) do
        local a, c = 1, 0 -- opacity of the slot; cover of its click area (1 = covered)
        if st[i] == "fine" and not editing then a, c = 0, 1
        elseif st[i] == "gate" and not editing then a, c = gateA[i], gateC[i] end
        if i == 2 and not hasMana then a, c = 0, 1 end
        s.view:SetAlpha(a)
        if not pcall(s.cover.bar.SetValue, s.cover.bar, c) then s.cover.bar:SetValue(0) end
        -- can the opacity just applied be read back as a plain number? then the widget can really be hidden
        local ok, r = pcall(s.view.GetAlpha, s.view)
        if i == 2 and not hasMana then -- no drink slot
        elseif ok and readable(r) then anyShown = anyShown or r > 0.5
        else undecided = true end
        -- the bar under the icon: current value against the maximum (both may be hidden values)
        pcall(function()
            if i == 1 then s.bar:SetMinMaxValues(0, UnitHealthMax("player")); s.bar:SetValue(UnitHealth("player"))
            else s.bar:SetMinMaxValues(0, UnitPowerMax("player", 0)); s.bar:SetValue(UnitPower("player", 0)) end
        end)
    end
    if not inCombat and f.hasMana ~= hasMana then
        f.hasMana = hasMana
        f:SetWidth(hasMana and (2 * SLOT_W + GAP) or SLOT_W)
        f.slots[2].button:SetShown(hasMana)
        f.slots[2].cover:SetShown(hasMana)
        f.slots[2].view:SetShown(hasMana)
    end
    local show = self.enabled and self.db.showWidget and (anyShown or undecided)
    if (show and true or false) ~= f:IsShown() and not inCombat then f:SetShown(show and true or false) end
    for _, s in ipairs(f.slots) do
        local item -- (not "a and b or c": a missing food item must not fall through to the drink)
        if s.kind == "food" then 
            local first, second = "food", "bandage"
            if self.db.bandagePriority then first, second = second, first end
            if self.RecentlyBandaged() then -- no bandage while the debuff is up
                if first == "bandage" then first = second end
                if second == "bandage" then second = nil end
            end
            item = dish or self:Best(first) or (second and self:Best(second))
        elseif hasMana then item = self:Best("drink") end
        local b, id = s.button, item and item.id
        if id ~= b.itemID and not inCombat then -- retried on PLAYER_REGEN_ENABLED
            b.itemID = id
            b:SetAttribute("macrotext", id and ((item.kind == "bandage" and "/use [@player] item:" or "/use item:") .. id) or "")
            if item then
                s.icon:SetTexture(item.icon)
                s.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) -- crop the item icon's own border
                s.icon:SetVertexColor(1, 1, 1, 1)
            else
                s.icon:SetTexture(Theme.IconPath("meal_off")) -- greyed, struck-through food/drink glyph
                s.icon:SetTexCoord(0, 1, 0, 1)
                s.icon:SetVertexColor(0.5, 0.48, 0.44, 1)
            end
        end
        if item then self.lastIcon = item.icon end
        local count = 0
        for _, e in ipairs(item and self.inv[item.kind] or {}) do if e.item.id == id then count = e.count end end
        if item and count == 0 then -- a dish (kept apart) or the fallback pool
            for _, e in ipairs(self.inv.special[item.kind]) do if e.item.id == id then count = e.count end end
        end
        s.count:SetText(id and count > 0 and tostring(count) or "")
        s.name:SetText(item and item.name or L["Nothing to eat or drink"])
        s.stock:SetText(stockText(self, s))
    end
end

--- /tw tonic: what was detected (use it to check the detection on your client).
CW.Modules.RegisterCommand(T, "tonic", function(self, arg, _, say)
    if arg == "vitals" then
        -- what the client lets addons read about health and mana (decides how "when needed" can work)
        local function probe(label, fn)
            local ok, v = pcall(fn)
            local secret = ok and issecretvalue and issecretvalue(v)
            say(format("  %s: %s%s", label, ok and type(v) or ("error " .. tostring(v)), secret and " (SECRET)" or ""))
        end
        say("issecretvalue exists: " .. tostring(issecretvalue ~= nil) .. ", in combat: " .. tostring(InCombatLockdown and InCombatLockdown()))
        probe("UnitHealth", function() return UnitHealth("player") end)
        probe("UnitHealthMax", function() return UnitHealthMax("player") end)
        probe("UnitPower", function() return UnitPower("player", 0) end)
        probe("UnitPowerMax", function() return UnitPowerMax("player", 0) end)
        say("UnitHealthPercent: " .. tostring(UnitHealthPercent ~= nil) .. ", UnitPowerPercent: " .. tostring(UnitPowerPercent ~= nil)
            .. ", C_CurveUtil: " .. tostring(C_CurveUtil ~= nil) .. ", CurveConstants: " .. tostring(CurveConstants ~= nil)
            .. ", SetAlphaFromBoolean: " .. tostring(CreateFrame("Frame").SetAlphaFromBoolean ~= nil))
        if UnitHealthPercent then
            probe("UnitHealthPercent(player)", function() return UnitHealthPercent("player") end)
            if CurveConstants and CurveConstants.ScaleTo100 then
                probe("UnitHealthPercent(.., ScaleTo100)", function() return UnitHealthPercent("player", true, CurveConstants.ScaleTo100) end)
            end
        end
        if T.CanGate() then
            local h, m = T:GateAlpha(true)
            say(format("  gate alpha: health view %s%s, mana view %s%s", type(h), (issecretvalue and issecretvalue(h)) and " (secret)" or "",
                type(m), (issecretvalue and issecretvalue(m)) and " (secret)" or ""))
        end
        if T.frame then
            local bar = T.frame.slots[1].cover.bar
            local okw, errw = pcall(function() local h = T:GateAlpha(true, 0, 1); bar:SetValue(h) end)
            say("  StatusBar:SetValue(secret): " .. (okw and "accepted" or ("REFUSED: " .. tostring(errw))))
            bar:SetValue(0)
            local ok, a = pcall(function() return T.frame.slots[1].view:GetAlpha() end)
            say(format("  GetAlpha after the curve: %s%s", ok and type(a) or ("error " .. tostring(a)),
                (ok and issecretvalue and issecretvalue(a)) and " (SECRET: the button can only be made transparent)" or ""))
        end
        local fh, fm = fractions()
        say(format("  readable fractions: health=%s mana=%s", tostring(fh), tostring(fm)))
        return
    end
    if arg == "debug" then
        -- what the client returns for the bag contents: class of each item and what its tooltip says
        local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
        local slots = {}
        for bag = 0, (NUM_BAG_SLOTS or 4) do slots[#slots + 1] = tostring(numSlots(bag) or "?") end
        say("slots per bag: " .. table.concat(slots, ","))
        local items = T.BagItems()
        say(format("%d distinct items in the bags", #items))
        local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
        local shown = 0
        for i, it in ipairs(items) do
            local _, _, _, _, _, classID, subClassID = instant(it.id)
            if i <= 5 or classID == 0 then
                shown = shown + 1
                if shown > 30 then break end
                local ok, err = pcall(function()
                    local line = ""
                    if classID == 0 then
                        local lines = T.GetLines(function(tip) tip:SetHyperlink("item:" .. it.id) end)
                        local use = T.UseLine(lines)
                        local kind, amount = T.ParseUse(use)
                        line = format("  lines=%d use=[%s] -> %s %s", #lines, tostring(use), tostring(kind), tostring(amount))
                    end
                    say(format("  item %d x%d class %s/%s%s", it.id, it.count, tostring(classID), tostring(subClassID), line))
                end)
                if not ok then say("  item " .. it.id .. ": error " .. tostring(err)) end
            end
        end
        return
    end
    T.ForgetCache()
    local inv = self:Rescan()
    local level = UnitLevel("player") or 1
    say(format(L["Food and drink: %d food, %d drinks carried (level %d)."], inv.total.food, inv.total.drink, level))
    for _, kind in ipairs({ "food", "drink" }) do
        for _, e in ipairs(inv[kind]) do
            say(format("  %s: %s x%d  (lvl %d, %d)", kind, e.item.name, e.count, e.item.level, e.item.amount))
        end
        for _, e in ipairs(inv.special[kind]) do
            say(format("  %s (%s): %s x%d  (lvl %d, %d)", kind, L["Dishes"], e.item.name, e.count, e.item.level, e.item.amount))
        end
    end
    if inv.pending then say(L["Some items are still loading: try again in a moment."]) end
end)
