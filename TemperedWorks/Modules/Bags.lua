local ADDON_NAME, CW = ...
local L = CW.L

-- Bags: replacement bag window (BagsView.lua) with three layouts (merged, per bag, by category) and a cache of every
-- character's bank (TemperedWorksDB.bankCache) that can be browsed from anywhere. This file owns the module, the data
-- (scan, layout, search, cache: pure, no frames) and the event fan-out.
local Bags = {}
CW.Bags = Bags

----------------------------------------------------------------------
-- Containers
----------------------------------------------------------------------
-- The reagent bag (retail-style clients) has its own container id right after the four bags; the bank bags come after it.
local function reagentID()
    local id = Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag
    if id then return id end
    if (NUM_REAGENTBAG_SLOTS or 0) > 0 then return (NUM_BAG_SLOTS or 4) + 1 end
end

--- The keyring's container id, or nil when the client has none. On Forever (build 1.60.1) Enum.BagIndex.Keyring = -1,
--- the id older clients gave the bank (BANK_CONTAINER is nil there); classic-era clients name it KEYRING_CONTAINER (-2).
function Bags.KeyringID()
    local id = KEYRING_CONTAINER or (Enum and Enum.BagIndex and Enum.BagIndex.Keyring)
    if id and id ~= BANK_CONTAINER then return id end
end

--- Does this character have a keyring to show? (HasKey is what the game's own key ring button asks.)
function Bags.HasKeyring()
    if not Bags.KeyringID() then return false end
    if HasKey then return HasKey() and true or false end
    return true
end

function Bags.KeyIDs() return Bags.HasKeyring() and { Bags.KeyringID() } or {} end

function Bags.BagIDs()
    local t = {}
    for id = 0, NUM_BAG_SLOTS or 4 do t[#t + 1] = id end
    local r = reagentID()
    if r then t[#t + 1] = r end
    return t
end

--- Special containers (reagent bag, herb bag...) that merged layouts keep apart.
function Bags.IsSpecial(c) return (c.family or 0) ~= 0 or (not c.readonly and c.bag == reagentID()) end

local function firstBankBag() return (reagentID() or (NUM_BAG_SLOTS or 4)) + 1 end

function Bags.BankIDs()
    -- the bank's main slots: BANK_CONTAINER, else -1 unless -1 is the keyring (Forever: the bank is its bags only)
    local main = BANK_CONTAINER or (Bags.KeyringID() ~= -1 and -1 or nil)
    local t = { main }
    local first = firstBankBag()
    for id = first, first + (NUM_BANKBAGSLOTS or 7) - 1 do t[#t + 1] = id end
    local rb = Enum and Enum.BagIndex and Enum.BagIndex.Reagentbank
    if rb then t[#t + 1] = rb end
    return t
end

--- Display name of a container: the bag's own name when it is equipped, a generic one otherwise (cached banks).
function Bags.BagName(bag)
    if bag == 0 then return L["Backpack"] end
    if bag == Bags.KeyringID() then return L["Keys"] end
    if bag == (BANK_CONTAINER or -1) then return L["Bank"] end
    local n = C_Container and C_Container.GetBagName and C_Container.GetBagName(bag)
    if bag == reagentID() then return n or L["Reagent bag"] end
    return n or (bag >= firstBankBag() and L["Bank bag"] .. " " .. (bag - firstBankBag() + 1) or L["Bag"] .. " " .. bag)
end

local function slotsOf(bag)
    local n = (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag)) or 0
    if n == 0 and bag == Bags.KeyringID() and GetKeyRingSize then n = GetKeyRingSize() or 0 end -- keyring: its own size call on older clients
    return n
end

function Bags.ItemID(link) return link and tonumber(link:match("item:(%d+)")) end
function Bags.NameOf(link) return link and link:match("%[(.-)%]") or "" end

--- Class of an item (0 consumable, 2 weapon, 4 armor, 7 trade goods, 12 quest...) from its id alone: always cached.
local function classOf(id)
    if not (id and C_Item and C_Item.GetItemInfoInstant) then return end
    return select(6, C_Item.GetItemInfoInstant(id))
end

--- Live scan: { { bag, size, items = { [slot] = entry }, free } } ; an entry is { bag, slot, link, itemID, count, quality, icon, locked }.
function Bags.Scan(ids)
    local out = {}
    for _, bag in ipairs(ids) do
        local size = slotsOf(bag)
        if size > 0 then
            local fam = C_Container.GetContainerNumFreeSlots and select(2, C_Container.GetContainerNumFreeSlots(bag))
            local c = { bag = bag, size = size, items = {}, free = 0, name = Bags.BagName(bag), family = fam or 0, -- family ~= 0: special bag (herbs, reagents...)
                keyring = bag == Bags.KeyringID() or nil }
            for slot = 1, size do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.hyperlink then
                    c.items[slot] = { bag = bag, slot = slot, link = info.hyperlink, itemID = info.itemID or Bags.ItemID(info.hyperlink),
                        count = info.stackCount or 1, quality = info.quality or 1, icon = info.iconFileID, locked = info.isLocked,
                        readable = info.isReadable, noValue = info.hasNoValue }
                else
                    c.free = c.free + 1
                end
            end
            out[#out + 1] = c
        end
    end
    return out
end

----------------------------------------------------------------------
-- Categories
----------------------------------------------------------------------
-- Order = order of the sections. `classes` are item class ids; quality 0 is always junk.
Bags.CATEGORIES = {
    { key = "quest", title = L["Quest"], classes = { [12] = true, [13] = true } },
    { key = "weapon", title = L["Weapons"], classes = { [2] = true } },
    { key = "armor", title = L["Armor"], classes = { [4] = true } },
    { key = "consumable", title = L["Consumables"], classes = { [0] = true } },
    { key = "trade", title = L["Trade goods"], classes = { [7] = true, [5] = true, [3] = true, [9] = true } },
    { key = "misc", title = L["Miscellaneous"], classes = {} }, -- everything else
    { key = "junk", title = L["Junk"], classes = {} },
}

function Bags.Category(e)
    if (e.quality or 1) == 0 then return "junk" end
    local cl = classOf(e.itemID)
    for _, c in ipairs(Bags.CATEGORIES) do
        if cl and c.classes[cl] then return c.key end
    end
    return "misc"
end

----------------------------------------------------------------------
-- Search and layout
----------------------------------------------------------------------
--- Does the item match the search text (case-insensitive substring of its name)? Empty text matches everything.
--- "starter" (an item that begins a quest), "quest" (a quest item) or nil. The starter flag needs the live bag slot.
function Bags.QuestKind(e, readonly)
    if not (e and e.itemID) then return nil end
    if not readonly and C_Container and C_Container.GetContainerItemQuestInfo and e.bag and e.slot then
        local q = C_Container.GetContainerItemQuestInfo(e.bag, e.slot)
        if q then
            if q.questID and not q.isActive then return "starter" end
            if q.isQuestItem or q.questID then return "quest" end
        end
    end
    local class = C_Item and C_Item.GetItemInfoInstant and select(6, C_Item.GetItemInfoInstant(e.itemID))
    return class == 12 and "quest" or nil
end

--- Name, item type ("Armor") or subtype ("Herb"), case-insensitive, in the client's language.
function Bags.Match(e, text)
    if not text or text == "" then return true end
    if not e.link then return false end
    local t = text:lower()
    if Bags.NameOf(e.link):lower():find(t, 1, true) then return true end
    if not (e.itemID and C_Item and C_Item.GetItemInfoInstant) then return false end
    local _, kind, sub = C_Item.GetItemInfoInstant(e.itemID)
    return (type(kind) == "string" and kind:lower():find(t, 1, true) ~= nil) or (type(sub) == "string" and sub:lower():find(t, 1, true) ~= nil)
end

--- Sections to draw: { { title, right, cells = { entry | { bag, slot, empty = true } } } }.
--- merged = one grid, bags = one section per container, category = items grouped by kind + one cell standing for the free slots.
function Bags.Layout(containers, mode)
    local keys, rest = {}, {}
    for _, c in ipairs(containers) do if c.keyring then keys[#keys + 1] = c else rest[#rest + 1] = c end end
    local sections = Bags.LayoutItems(rest, mode)
    -- the keyring: always its own section at the end, whatever the layout (keys only fit there); compact: the keys it
    -- holds, in slot order, then one free slot to drop a new key on (32 slots for a handful of keys is mostly void)
    for _, c in ipairs(keys) do
        local s = { title = L["Keys"], right = (c.size - c.free) .. "/" .. c.size, cells = {}, keyring = true }
        local firstFree
        for slot = 1, c.size do
            if c.items[slot] then s.cells[#s.cells + 1] = c.items[slot]
            else firstFree = firstFree or { bag = c.bag, slot = slot, empty = true } end
        end
        if firstFree then s.cells[#s.cells + 1] = firstFree end
        sections[#sections + 1] = s
    end
    return sections
end

function Bags.LayoutItems(containers, mode)
    local sections = {}
    if mode == "bags" then
        for _, c in ipairs(containers) do
            local s = { title = c.name or ("#" .. c.bag), right = (c.size - c.free) .. "/" .. c.size, cells = {} }
            for slot = 1, c.size do s.cells[slot] = c.items[slot] or { bag = c.bag, slot = slot, empty = true } end
            sections[#sections + 1] = s
        end
        return sections
    end
    local free, firstFree = 0, nil
    local items = {}
    for _, c in ipairs(containers) do
        for slot = 1, c.size do
            local e = c.items[slot]
            if e then items[#items + 1] = e
            else
                free = free + 1
                firstFree = firstFree or { bag = c.bag, slot = slot, empty = true }
            end
        end
    end
    if mode == "category" then
        local by = {}
        for _, e in ipairs(items) do
            local k = Bags.Category(e)
            by[k] = by[k] or {}
            by[k][#by[k] + 1] = e
        end
        for _, cat in ipairs(Bags.CATEGORIES) do
            local list = by[cat.key]
            if list then
                table.sort(list, function(a, b)
                    if (a.quality or 1) ~= (b.quality or 1) then return (a.quality or 1) > (b.quality or 1) end
                    local na, nb = Bags.NameOf(a.link), Bags.NameOf(b.link)
                    if na ~= nb then return na < nb end
                    return (a.bag * 1000 + a.slot) < (b.bag * 1000 + b.slot)
                end)
                sections[#sections + 1] = { title = cat.title, right = tostring(#list), cells = list }
            end
        end
        if firstFree then sections[#sections + 1] = { title = L["Free slots"], right = tostring(free), cells = { firstFree } } end
        return sections
    end
    -- merged: native order, free slots included (positions stay stable); special bags (reagents...) stay apart in their own section
    local cells = {}
    local apart = {}
    for _, c in ipairs(containers) do
        if Bags.IsSpecial(c) then
            apart[#apart + 1] = c
        else
            for slot = 1, c.size do cells[#cells + 1] = c.items[slot] or { bag = c.bag, slot = slot, empty = true } end
        end
    end
    local freeMain = 0
    for _, c in ipairs(containers) do if not Bags.IsSpecial(c) then freeMain = freeMain + c.free end end
    sections[1] = { cells = cells, right = freeMain .. "/" .. #cells }
    for _, c in ipairs(apart) do
        local s = { title = c.name, right = (c.size - c.free) .. "/" .. c.size, cells = {} }
        for slot = 1, c.size do s.cells[slot] = c.items[slot] or { bag = c.bag, slot = slot, empty = true } end
        sections[#sections + 1] = s
    end
    return sections
end

--- "bag:size,..." of a scan: equal signatures mean the same slots in the same places (a repaint is enough).
function Bags.Signature(containers)
    local t = {}
    -- the keyring's compact section moves with its number of keys: count them in, so a new key relayouts
    for i, c in ipairs(containers) do t[i] = c.bag .. ":" .. c.size .. (c.keyring and (":" .. (c.size - c.free)) or "") end
    return table.concat(t, ",")
end

function Bags.Totals(containers)
    local free, total = 0, 0
    for _, c in ipairs(containers) do if not c.keyring then free, total = free + c.free, total + c.size end end
    return free, total
end

----------------------------------------------------------------------
-- Sort: the game's own when the client has it, else ours (one move per tick, replanned each time so a locked or
-- changed slot never breaks it). Special bags are left alone: a wrong item there would stay on the cursor.
----------------------------------------------------------------------
local function catIndex(e)
    local k = Bags.Category(e)
    for i, c in ipairs(Bags.CATEGORIES) do if c.key == k then return i end end
    return #Bags.CATEGORIES + 1
end

local function before(a, b)
    if a.cat ~= b.cat then return a.cat < b.cat end
    if (a.quality or 1) ~= (b.quality or 1) then return (a.quality or 1) > (b.quality or 1) end
    if a.name ~= b.name then return a.name < b.name end
    if a.count ~= b.count then return a.count > b.count end
    return a.link < b.link
end

local function stackSize(id)
    if not (id and C_Item) then return 1 end
    if C_Item.GetItemMaxStackSizeByID then return C_Item.GetItemMaxStackSizeByID(id) or 1 end
    return C_Item.GetItemInfo and select(8, C_Item.GetItemInfo(id)) or 1
end

--- Pure: the next move { src, dst } (each { bag, slot }) towards the sorted order, or nil when sorted.
--- First partial stacks of the same item merge (later onto earlier), then the order: category, quality (best first),
--- name, stack size. Each move fills a stack or fixes one position for good, so it ends.
function Bags.NextMove(containers)
    local slots, items = {}, {}
    for _, c in ipairs(containers) do
        if (c.family or 0) == 0 then
            for s = 1, c.size do
                local e = c.items[s]
                slots[#slots + 1] = { bag = c.bag, slot = s, e = e }
                if e then e.cat, e.name = catIndex(e), Bags.NameOf(e.link); items[#items + 1] = e end
            end
        end
    end
    for i, a in ipairs(slots) do
        local e = a.e
        if e and e.itemID and e.count < stackSize(e.itemID) then
            for j = i + 1, #slots do
                local o = slots[j].e
                if o and o.itemID == e.itemID and o.count < stackSize(o.itemID) then return slots[j], a end
            end
        end
    end
    table.sort(items, before)
    local function same(x, y) return x and y and x.link == y.link and x.count == y.count end
    for i, want in ipairs(items) do
        if not same(slots[i].e, want) then
            for j = i + 1, #slots do
                if same(slots[j].e, want) then return slots[j], slots[i] end
            end
        end
    end
end

-- While sorting, the view shows a loader and bag events are muted; one redraw when it ends (Bags.OnSort(false)).
local function setSorting(on)
    Bags.sorting = on
    if Bags.OnSort then Bags.OnSort(on) end
    if not on and Bags.Refresh then Bags.Refresh() end
end

--- Native sort is async and fires a burst of events: it ends when the events go quiet (or after 8 s at most).
local quietGen, nativeStart = 0, 0
function Bags.Quiet()
    if not Bags.native then return end
    quietGen = quietGen + 1
    local g = quietGen
    C_Timer.After(GetTime() - nativeStart > 8 and 0 or 0.6, function()
        if g ~= quietGen or not Bags.native then return end
        Bags.native = false
        setSorting(false)
    end)
end

function Bags.Sort()
    if Bags.sorting then return end
    if C_Container.SortBags then
        Bags.native, nativeStart = true, GetTime()
        setSorting(true)
        C_Container.SortBags()
        Bags.Quiet() -- ends the loader even if no event follows
        return
    end
    if GetCursorInfo and GetCursorInfo() and ClearCursor then ClearCursor() end
    setSorting(true)
    local calls = 0
    local function step()
        if not Bags.sorting then return end
        if (InCombatLockdown and InCombatLockdown()) or (UnitIsDead and UnitIsDead("player")) then setSorting(false) return end
        calls = calls + 1
        local cont = Bags.Scan(Bags.BagIDs())
        for _, c in ipairs(cont) do
            for _, e in pairs(c.items) do
                if e.locked and calls < 600 then C_Timer.After(0.1, step) return end -- wait for the server
            end
        end
        local src, dst
        if calls < 600 then src, dst = Bags.NextMove(cont) end
        if not src then
            if GetCursorInfo and GetCursorInfo() and ClearCursor then ClearCursor() end
            setSorting(false)
            return
        end
        C_Container.PickupContainerItem(src.bag, src.slot)
        C_Container.PickupContainerItem(dst.bag, dst.slot)
        C_Timer.After(0.15, step)
    end
    step()
end

----------------------------------------------------------------------
-- Cache: TemperedWorksDB.bankCache[key] = { t, name, class, bank = { [bag] = { n = size, [slot] = { link, count } } }, bags = same shape }
-- (bags are saved on every bag change: other characters' bags count in the search and in the holders' tooltip)
----------------------------------------------------------------------
function Bags.CharKey()
    return (GetRealmName and GetRealmName() or "?") .. "-" .. (UnitName and UnitName("player") or "?")
end

local function cacheTable()
    CW.db.bankCache = CW.db.bankCache or {}
    return CW.db.bankCache
end

local function pack(containers)
    local out = {}
    for _, c in ipairs(containers) do
        local p = { n = c.size }
        for slot, e in pairs(c.items) do p[slot] = { e.link, e.count } end
        out[c.bag] = p
    end
    return out
end

--- Store the bank of this character (call while the bank is open: out of it the bank bags read as empty).
function Bags.Snapshot()
    local containers = Bags.Scan(Bags.BankIDs())
    if #containers == 0 then return false end
    local _, class = UnitClass("player")
    local c = cacheTable()
    c[Bags.CharKey()] = { t = time(), name = UnitName("player"), class = class, bank = pack(containers), bags = c[Bags.CharKey()] and c[Bags.CharKey()].bags }
    return true
end

--- Store this character's bags (the bank stays as it was last seen).
function Bags.SnapshotBags()
    local c, key = cacheTable(), Bags.CharKey()
    local _, class = UnitClass("player")
    local data = c[key] or { t = time(), bank = {} }
    local ids = Bags.BagIDs()
    for _, id in ipairs(Bags.KeyIDs()) do ids[#ids + 1] = id end -- keys count in /tw bank and the holders too
    data.name, data.class, data.bags = UnitName("player"), class, pack(Bags.Scan(ids))
    c[key] = data
end

--- Sorted keys of the characters with a cached bank.
function Bags.Characters()
    local keys = {}
    for k in pairs(cacheTable()) do keys[#keys + 1] = k end
    table.sort(keys)
    return keys
end

function Bags.Forget(key)
    cacheTable()[key] = nil
    if CW.db.bagGold then CW.db.bagGold[key] = nil end
end

--- Gold of this character, kept for the tooltip of every character's gold.
function Bags.SaveMoney()
    if not (CW.db and GetMoney) then return end
    local _, class = UnitClass("player")
    CW.db.bagGold = CW.db.bagGold or {}
    CW.db.bagGold[Bags.CharKey()] = { name = UnitName("player"), class = class, money = GetMoney() }
end

--- What a set of containers is worth: grey items at the vendor, the rest at auction (vendor price when unpriced) and at the vendor.
function Bags.Worth(containers)
    local w, SL = { junk = 0, ah = 0, vendor = 0 }, CW.ShoppingList
    if not (SL and SL.GetVendorSellPrice and SL.GetSaleValue) then return w end
    for _, c in ipairs(containers) do
        for _, e in pairs(c.items) do
            local id, n = e.itemID, e.count or 1
            if id then
                local v = SL.GetVendorSellPrice(id) or 0
                if (e.quality or 1) == 0 then
                    w.junk = w.junk + v * n
                else
                    w.vendor = w.vendor + v * n
                    w.ah = w.ah + (SL.GetSaleValue(id) or v) * n
                end
            end
        end
    end
    return w
end

--- A cached bank (or, with what = "bags", the cached bags) in the same shape as Scan, or nil.
function Bags.FromCache(key, what)
    local data = cacheTable()[key]
    if not data then return nil end
    local src = data[what or "bank"] or {}
    local ids = {}
    for bag in pairs(src) do ids[#ids + 1] = bag end
    table.sort(ids)
    local out = {}
    for _, bag in ipairs(ids) do
        local p = src[bag]
        local c = { bag = bag, size = p.n, items = {}, free = 0, readonly = true, name = Bags.BagName(bag), keyring = bag == Bags.KeyringID() or nil }
        for slot = 1, p.n do
            local s = p[slot]
            if s then
                local id = Bags.ItemID(s[1])
                local info = C_Item and C_Item.GetItemInfo and { C_Item.GetItemInfo(s[1]) }
                local icon = C_Item and C_Item.GetItemInfoInstant and select(5, C_Item.GetItemInfoInstant(id or 0))
                c.items[slot] = { bag = bag, slot = slot, link = s[1], itemID = id, count = s[2], icon = icon,
                    quality = info and tonumber(info[3]) or 1, readonly = true }
            else
                c.free = c.free + 1
            end
        end
        out[#out + 1] = c
    end
    return out, data
end

--- Everyone's bank and bag rows holding something that matches `text`: { { char, link, count } }.
function Bags.Find(text)
    local out = {}
    for _, key in ipairs(Bags.Characters()) do
        for _, what in ipairs({ "bags", "bank" }) do
            for _, c in ipairs(Bags.FromCache(key, what) or {}) do
                for _, e in pairs(c.items) do
                    if Bags.Match(e, text) then out[#out + 1] = { char = cacheTable()[key].name or key, link = e.link, count = e.count } end
                end
            end
        end
    end
    return out
end

--- Other characters' cached banks and bags holding `itemID`: { { name, count } } by count, biggest first (this character is already in the game's own count).
function Bags.Holders(itemID)
    local out, me = {}, Bags.CharKey()
    for key, data in pairs(cacheTable()) do
        if key ~= me then
            local n = 0
            for _, src in ipairs({ data.bank or {}, data.bags or {} }) do
                for _, p in pairs(src) do
                    for slot = 1, p.n or 0 do
                        local s = p[slot]
                        if s and Bags.ItemID(s[1]) == itemID then n = n + (s[2] or 1) end
                    end
                end
            end
            if n > 0 then out[#out + 1] = { name = data.name or key, count = n } end
        end
    end
    table.sort(out, function(x, y) return x.count > y.count end)
    return out
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("Bags", {
    category = "items",
    title = L["Bags"],
    desc = L["A bag window in three layouts (merged, per bag, by category), a button to replace your bags, and a cache of every character's bank you can browse from anywhere."],
    icon = "bag",
    default = false,
    defaults = { mode = "merged", view = "bags", columns = 10, size = 36, qualityBorder = true, upgradeArrow = true, extraButton = true, extraArea = true, extraStarter = true, extraWatched = false, extraSkipTracked = false, replace = true, cache = true, keys = false, pos = false },
    presetSkip = { pos = true },
    options = {
        { key = "replace", basic = true, group = L["Window"], type = "check", label = L["Replace the game's bags"], hint = L["Opening bags (B, the bag buttons, vendors, the bank) shows this window instead of the game's."] },
        { key = "mode", basic = true, group = L["Window"], type = "choice", label = L["Layout"], hint = L["Merged: one grid. Per bag: a section for each bag. Categories: items grouped by kind."],
          choices = { { "merged", L["Merged"] }, { "bags", L["Per bag"] }, { "category", L["Categories"] } } },
        { key = "columns", basic = true, group = L["Window"], type = "number", min = 6, max = 20, step = 1, label = L["Columns"], hint = L["Slots per row."] },
        { key = "size", basic = true, group = L["Window"], type = "number", min = 28, max = 48, step = 2, label = L["Slot size"], hint = L["Size of each item slot, in pixels."] },
        { key = "qualityBorder", basic = true, group = L["Window"], type = "check", label = L["Quality borders"], hint = L["Colours the border of each item by its quality."] },
        { key = "upgradeArrow", basic = true, group = L["Window"], type = "check", label = L["Upgrade arrows"], hint = L["Marks with a green arrow the items that beat what you wear. Needs the Gear module; with Pawn installed, your Pawn scales decide."] },
        { key = "extraButton", group = L["Window"], type = "check", label = L["Extra button"], hint = L["Shows a button for quest items you must use on a target or in a zone, even with the bags closed. Move it with /tw hud."] },
        { key = "extraArea", group = L["Window"], type = "check", label = L["Extra button only in the quest area"], hint = L["A quest item's extra button appears only while you are in its quest's area (the blue zone on the minimap), with the margin set in the quest tracker. Without area data it falls back to the quest's zone."] },
        { key = "extraStarter", group = L["Window"], type = "check", label = L["Extra button: quest starters"], hint = L["Also shows items that start a quest, while you can use them and the quest is not already done."] },
        { key = "extraWatched", group = L["Window"], type = "check", label = L["Extra button: tracked quests only"], hint = L["Hides the items of quests you do not track."] },
        { key = "extraSkipTracked", group = L["Window"], type = "check", label = L["Extra button: not what the tracker shows"], hint = L["Hides the items the quest tracker already shows a button for."] },
        { key = "keys", basic = true, group = L["Window"], type = "check", label = L["Show the keyring"], hint = L["Adds a Keys section at the bottom of the bags (also the key button in the window's footer)."] },
        { key = "cache", basic = true, group = L["Bank"], type = "check", label = L["Remember the bank"], hint = L["Saves what your bank holds each time you close it, to browse it from anywhere with /tw bank."] },
    },
})
Bags.mod = M

local hooks = { enable = {}, disable = {}, option = {}, refresh = {} }
function Bags.Hook(kind, fn) local l = hooks[kind]; l[#l + 1] = fn end
local function run(kind, ...) for _, fn in ipairs(hooks[kind]) do local ok, err = pcall(fn, ...); if not ok then geterrorhandler()(err) end end end
function Bags.Refresh(ev, ...) run("refresh", ev, ...) end
function M:OnEnable() Bags.SaveMoney(); run("enable") end
function M:OnDisable() run("disable") end
function M:OnOption(key) run("option", key) end

-- the bank only reads true while it is open
local bankOpen = false
Bags.IsBankOpen = function() return bankOpen end
local function save() if bankOpen and M.db.cache then Bags.Snapshot() end end

M:On("BANKFRAME_OPENED", function() bankOpen = true; save(); run("refresh") end)
M:On("BANKFRAME_CLOSED", function() save(); bankOpen = false; run("refresh") end)
M:On("PLAYERBANKSLOTS_CHANGED", function() save(); run("refresh") end)
for _, ev in ipairs({ "BAG_UPDATE_DELAYED", "BAG_CONTAINER_UPDATE", "ITEM_LOCK_CHANGED", "PLAYER_MONEY", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "BAG_NEW_ITEMS_UPDATED", "BAG_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED_INDOORS", "QUEST_ACCEPTED", "QUEST_LOG_UPDATE", "QUEST_REMOVED", "QUEST_TURNED_IN" }) do
    M:On(ev, function(_, ...)
        if ev == "BAG_UPDATE_DELAYED" then save(); if M.db.cache then Bags.SnapshotBags() end elseif ev == "PLAYER_MONEY" then Bags.SaveMoney() end
        -- each sort move fires several lock/update events: a full relayout per event is the freeze; Sort redraws once at the end
        if Bags.sorting and ev ~= "PLAYER_MONEY" then Bags.Quiet() return end
        run("refresh", ev, ...)
    end)
end

-- /tw bags toggles the window; /tw bank opens the cached banks, or lists who holds an item: /tw bank <text>
CW.Modules.RegisterCommand(M, "bags", function(self, arg)
    if arg == "trace" or arg == "trace off" then -- prints every open/close/toggle call of the game's bags (diagnostics)
        if Bags.View and Bags.View.Trace then Bags.View.Trace(arg == "trace") end
        return
    end
    if Bags.Toggle then Bags.Toggle() end
end)
CW.Modules.RegisterCommand(M, "bank", function(self, arg, _, say)
    if arg == "" then
        if Bags.OpenBank then Bags.OpenBank() end
        return
    end
    local found = Bags.Find(arg)
    if #found == 0 then say(L["Nothing matching in the cached banks."]) return end
    for i, r in ipairs(found) do
        if i > 20 then say("...") break end
        say(string.format("%s: %s x%d", r.char, r.link, r.count or 1))
    end
end)
