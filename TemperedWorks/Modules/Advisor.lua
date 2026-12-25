local ADDON_NAME, CW = ...
local L = CW.L

-- Advisor: small decisions made for you, shown as a short list of suggestions (widget) and a few notifications.
--   craft     what to craft now: a recipe you can make from your bags that still gives skill-ups
--   profit    a toast when a recipe you can make right now turns profitable (Auctionator prices)
--   sell      at a vendor: gear that is not an upgrade (needs the Gear module), sold in one click
--   chores    repair, bags almost full, mail waiting, quests ready to turn in
--   leveling  where to go: a zone that fits your level, a dungeon with upgrades for you
-- The decisions are pure functions of plain data (tested offline); the gatherers below read the game and hand them that data.
local Theme = CW.Theme
local format, floor, max, min, ceil = string.format, math.floor, math.max, math.min, math.ceil

local A = CW.Modules.Register("Advisor", {
    category = "advisor", order = 1,
    title = L["Advisor"],
    desc = L["Decisions made for you: what to craft now, profitable crafts, what to sell, errands (repair, bags, mail) and where to level next."],
    icon = "star",
    default = false, -- a new module: off until chosen (the Leveling and Complete presets turn it on)
    defaults = { craft = true, profit = true, sell = true, chores = true, leveling = true, showWidget = true, rows = 3, minChance = 25, minRoi = 30,
        minProfit = 5, sellQuality = 2, bank = true, bagsLow = 4, repairBelow = 35, showBackground = true, opacity = 85, crateBonus = 0, crateCount = true, questToast = true },
    charDefaults = { givers = {}, seenReady = {}, readySeeded = false }, -- givers: questID -> { name, zone }, to say where to turn it in; seenReady: quests already toasted
    options = {
        { key = "craft", basic = true, group = L["Suggestions"], type = "check", label = L["What to craft now"], hint = L["Suggests a recipe you can make from your bags that still gives skill-ups."] },
        { key = "profit", basic = true, group = L["Suggestions"], type = "check", label = L["Profitable crafts"], hint = L["A notification when a recipe you can make now becomes worth selling (needs Auctionator)."] },
        { key = "sell", basic = true, group = L["Suggestions"], type = "check", label = L["What to sell"], hint = L["At a vendor, offers to sell the gear that is not an upgrade (needs the Gear module)."] },
        { key = "bank", basic = true, group = L["Suggestions"], type = "check", label = L["Off-spec gear to the bank"], hint = L["At the bank, offers to store the pieces only your other talent group wears (not those of an equipment set)."] },
        { key = "chores", basic = true, group = L["Suggestions"], type = "check", label = L["Errands"], hint = L["Repair, bags almost full, mail waiting, quests ready to turn in."] },
        { key = "questToast", basic = true, group = L["Suggestions"], type = "check", label = L["Quest ready notifications"], hint = L["A notification when a quest becomes complete. The errand stays in the list."] },
        { key = "leveling", basic = true, group = L["Suggestions"], type = "check", label = L["Where to level"], hint = L["A zone that fits your level and the dungeon with the most upgrades for you."] },
        { key = "showWidget", basic = true, group = L["Widget"], type = "check", label = L["Show the on-screen widget"], hint = L["The short list on your screen. Turn it off to read the suggestions in the Advisor window only (/tw advice); notifications stay."] },
        { key = "rows", basic = true, group = L["Widget"], type = "number", min = 1, max = 5, step = 1, label = L["Suggestions shown"], hint = L["How many suggestions the widget lists at once, best first."] },
        { key = "minChance", group = L["Thresholds"], type = "number", min = 5, max = 100, step = 5, label = L["Minimum skill-up chance (%)"], hint = L["A recipe is suggested only when its chance to raise your skill is at least this."] },
        { key = "minRoi", group = L["Thresholds"], type = "number", min = 5, max = 500, step = 5, label = L["Profitable from ROI (%)"], hint = L["A craft is profitable when its return on the materials reaches this."] },
        { key = "minProfit", group = L["Thresholds"], type = "number", min = 0, max = 500, step = 1, label = L["Minimum profit (gold)"], hint = L["And its profit per craft is at least this many gold."] },
        { key = "sellQuality", group = L["Thresholds"], type = "choice", choices = { { 1, L["Common"] }, { 2, L["Uncommon"] }, { 3, L["Rare"] } },
          label = L["Sell up to quality"], hint = L["The highest quality of gear offered for sale. Grey items stay with the Comfort module."] },
        { key = "bagsLow", group = L["Thresholds"], type = "number", min = 1, max = 20, step = 1, label = L["Bags almost full at (free slots)"], hint = L["The errand appears when this few slots are left."] },
        { key = "repairBelow", group = L["Thresholds"], type = "number", min = 5, max = 90, step = 5, label = L["Repair reminder below (%)"], hint = L["Average durability of your gear under which repairing is suggested."] },
        { key = "crateBonus", group = L["Waylaid crates"], type = "choice", choices = { { 0, L["None"] }, { 5, "5%" }, { 10, "10%" }, { 15, "15%" } },
          label = L["Performance Bonus (heritage talent)"], hint = L["Your rank of the heritage talent: it gives that chance to double the favor of a crate you turn in."] },
        { key = "crateCount", group = L["Waylaid crates"], type = "check", label = L["Count the empty crate's price"],
          hint = L["Adds the auction price of the empty crate to its cost. Turn off if you loot your crates."] },
        { key = "showBackground", group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text, without panel or border."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget background (not the text)."] },
    },
})

local function money(c) return CW.Loot and CW.Loot.Money and CW.Loot.Money(c) or tostring(floor(c or 0)) end

----------------------------------------------------------------------
-- Decisions (pure: plain data in, suggestions out)
----------------------------------------------------------------------
-- A suggestion: { id, prio, title, text, act = { kind, ... } | nil, label = button text }; higher prio first.

--- Best recipe to craft now. cands = { { id, name, key, prof, p = skill-up chance 0-1, n = crafts possible, profit } }.
--- Most likely skill-up first, then the most profitable, then by name.
function A.PickCraft(cands, minChance)
    local best
    for _, c in ipairs(cands) do
        if c.n >= 1 and c.p >= minChance then
            local better = not best or c.p > best.p + 1e-9
            if best and not better and math.abs(c.p - best.p) <= 1e-9 then
                local a, b = c.profit or -1e12, best.profit or -1e12
                better = a > b or (a == b and c.name < best.name)
            end
            if better then best = c end
        end
    end
    return best
end

--- A craft is worth announcing: you can make it now, and its profit and return reach the thresholds (copper).
function A.IsProfitable(c, minRoi, minProfit)
    return c.n >= 1 and c.profit ~= nil and c.roi ~= nil and c.roi >= minRoi and c.profit >= minProfit
end

--- Waylaid crates (Data/SupplyCrates.lua): what filling one costs and what it gives. `price(itemID)` = copper or nil;
--- `crate` = a data row; `bonus` = chance (%) to double the favor; `cratePrice` = copper of the empty crate (nil: not counted).
--- Returns nil without a price for any lot; favor is nil for ranks whose reward is not known yet (artisan).
--- Result: { crate, lot = { itemID, qty }, lotCost, crateCost, refund, net, favor, perFavor } (copper, perFavor = copper per favor).
function A.CrateEval(data, crate, price, bonus, cratePrice)
    local best, bestCost
    for _, lot in ipairs(crate.lots) do
        local unit = price(lot[1])
        if unit and (not bestCost or unit * lot[2] < bestCost) then best, bestCost = lot, unit * lot[2] end
    end
    if not best then return nil end
    local base = data.favor[crate.fam][crate.rank]
    local r = { crate = crate, lot = best, lotCost = bestCost, crateCost = cratePrice or 0 }
    if base then
        r.favor = base * (1 + (bonus or 0) / 100)
        r.refund = base * data.refundPerFavor -- the money does not double, only the favor
        r.net = bestCost + r.crateCost - r.refund
        r.perFavor = r.net / r.favor
    end
    return r
end


--- Gear to sell: weapons and armour of quality 1..maxQuality that are not kept (`upgradeIDs` = set of item ids: upgrades for
--- any tracked spec) nor in an equipment set (`inSet`). Returns list, total.
function A.PickSell(items, upgradeIDs, maxQuality)
    local out, total = {}, 0
    for _, it in ipairs(items) do
        if it.equip and not it.inSet and it.quality >= 1 and it.quality <= maxQuality and (it.vendor or 0) > 0 and not upgradeIDs[it.itemID] then
            out[#out + 1] = it
            total = total + it.vendor
        end
    end
    return out, total
end

--- Bag pieces to store at the bank: gear your other tracked spec would wear (`offspec` = item id -> { group }), outside any
--- equipment set (a set is swapped from the bags). One entry per bag slot.
function A.PickBank(items, offspec)
    local out = {}
    for _, it in ipairs(items) do
        if it.equip and not it.inSet and offspec[it.itemID] then out[#out + 1] = it end
    end
    return out
end

--- Tooltip lines for the sell suggestion: what the click sells, then the pieces kept for another tracked spec.
--- `offspec` = Gear:OffSpecUpgrades() (item id -> { group }); `specs` = CW.Specs or nil. Returns { { text, r, g, b } }.
function A.SellTip(pick, items, offspec, specs)
    local out = { { L["Sold on click:"], 1, 0.82, 0 } }
    for _, it in ipairs(pick) do out[#out + 1] = { "  " .. it.link, 1, 1, 1 } end
    local kept, seen = {}, {}
    for _, it in ipairs(items) do
        local e = offspec and offspec[it.itemID]
        if e and not seen[it.itemID] then
            seen[it.itemID] = true
            local who = specs and specs.Label and specs.Label(e.group) or tostring(e.group)
            kept[#kept + 1] = { "  " .. it.link .. "  (" .. who .. ")", 0.6, 0.8, 1 }
        end
    end
    if #kept > 0 then
        out[#out + 1] = { L["Kept for your other spec:"], 1, 0.82, 0 }
        for _, k in ipairs(kept) do out[#out + 1] = k end
    end
    return out
end

--- Where to turn in: up to 3 distinct "Giver (Zone)" among the ready quests (`ids`), from `givers` (questID -> { name, zone }); nil when none is known.
function A.TurnInWhere(ids, givers)
    local seen, out = {}, {}
    for _, id in ipairs(ids or {}) do
        local g = givers and givers[id]
        if g and g.name then
            local t = g.zone and g.zone ~= "" and format("%s (%s)", g.name, g.zone) or g.name
            if not seen[t] and #out < 3 then seen[t] = true; out[#out + 1] = t end
        end
    end
    return #out > 0 and table.concat(out, ", ") or nil
end

--- Where to level next. zones = Guide entries { name, state = now|soon|past|unknown, min, max, map, here }, best-fitting first;
--- rates = { [zoneName] = XP/h measured this session } or nil. Returns { zone, why = "past"|"soon"|"away"|"rate", cur, curRate } or nil.
--- Inside a zone of your band it stays quiet, unless a band zone you also played yields at least RATE_GAIN times more.
local RATE_GAIN = 1.5
function A.PickZone(zones, rates)
    local cur, best
    for _, z in ipairs(zones) do
        if z.here then cur = cur or z end
        if z.state == "now" and not best then best = z end
    end
    if not best then return nil end
    if cur and cur.state == "now" then
        local cr = rates and rates[cur.name]
        if not cr then return nil end
        local pick
        for _, z in ipairs(zones) do
            local r = z.state == "now" and not z.here and rates[z.name]
            if r and r >= cr * RATE_GAIN and (not pick or r > pick.r) then pick = { zone = z, r = r } end
        end
        return pick and { zone = pick.zone, why = "rate", cur = cur, rate = pick.r, curRate = cr } or nil
    end
    return { zone = best, why = cur and (cur.state == "past" and "past" or cur.state == "soon" and "soon") or "away", cur = cur }
end

--- Errands from plain state: { durability = % or nil, repairBelow, free, bagsLow, mail, ready = quests to turn in, readyIDs, givers }.
function A.Chores(s)
    local out = {}
    if (s.ready or 0) > 0 then
        local where = A.TurnInWhere(s.readyIDs, s.givers)
        out[#out + 1] = { id = "ready", prio = 80, title = format(L["%d quest(s) ready to turn in"], s.ready),
            text = where and format(L["Turn in at: %s"], where) or L["Go back to the quest giver."] }
    end
    if s.durability and s.durability < s.repairBelow then
        out[#out + 1] = { id = "repair", prio = 45, title = format(L["Gear at %d%% durability"], floor(s.durability)), text = L["Repair it at the next vendor."] }
    end
    if s.free and s.free <= s.bagsLow then
        out[#out + 1] = { id = "bags", prio = 40, title = format(L["Bags almost full (%d free)"], s.free), text = L["Sell or drop something soon."] }
    end
    if s.mail then out[#out + 1] = { id = "mail", prio = 30, title = L["You have mail"], text = L["Check a mailbox."] } end
    return out
end

----------------------------------------------------------------------
-- Gatherers (read the game)
----------------------------------------------------------------------
local function idOf(link) return link and tonumber(link:match("item:(%d+)")) end

--- Craft candidates over every profession with room to grow: recipes you know and can make from your bags right now.
local function craftCandidates()
    local out, R, RM = {}, CW.Recipes, CW.RouteManager
    for _, prof in ipairs(RM:GetProfessions()) do
        if prof.rank < prof.max then
            for _, e in ipairs(RM:GetCachedRecipes(prof.key) or {}) do
                if e.learned then
                    local thr = R.Thresholds(e.spellID or e.id)
                    local p = thr and CW.Calculator.GetSkillUpChance(prof.rank, thr)
                    local n = p and p > 0 and R.Craftable(e.id) or 0
                    if n >= 1 then
                        local pr = CW.Prices.Craft(e.id)
                        out[#out + 1] = { id = e.id, name = e.name, icon = e.icon, key = prof.key, prof = prof.name, p = p, n = n,
                            profit = pr and pr.profit, roi = pr and pr.roi }
                    end
                end
            end
        end
    end
    return out
end

local function bagSlots()
    local C = C_Container
    local out = {}
    if not C then return out end
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C.GetContainerNumSlots(bag) or 0 do out[#out + 1] = { bag, slot } end
    end
    return out
end

--- Bag contents as plain data for A.PickSell.
local function bagItems()
    local items, C, SL = {}, C_Container, CW.ShoppingList
    for _, bs in ipairs(bagSlots()) do
        local info = C.GetContainerItemInfo(bs[1], bs[2])
        if info and info.hyperlink and not info.isLocked then
            local id, _, _, _, _, classID = C_Item.GetItemInfoInstant(info.hyperlink)
            local unit = id and SL.GetVendorSellPrice(id)
            if id and unit then
                local equip = classID == 2 or classID == 4
                local inSet = false -- a piece of an equipment set (game's manager) is never sold
                if equip and C.GetContainerItemEquipmentSetInfo then
                    local ok, isIn = pcall(C.GetContainerItemEquipmentSetInfo, bs[1], bs[2])
                    inSet = ok and isIn and true or false
                end
                items[#items + 1] = { bag = bs[1], slot = bs[2], itemID = id, link = info.hyperlink, quality = info.quality or 0,
                    equip = equip, inSet = inSet, vendor = unit * (info.stackCount or 1) }
            end
        end
    end
    return items
end

local function durabilityPct()
    local cur, mx = 0, 0
    for slot = 1, 18 do
        local c, m = GetInventoryItemDurability(slot)
        if c and m and m > 0 then cur, mx = cur + c, mx + m end
    end
    return mx > 0 and cur / mx * 100 or nil
end

local function freeSlots()
    local C, free = C_Container, 0
    for bag = 0, NUM_BAG_SLOTS or 4 do free = free + (C.GetContainerNumFreeSlots(bag) or 0) end
    return free
end

local function readyQuests()
    local Q, ids = C_QuestLog, {}
    for i = 1, Q.GetNumQuestLogEntries() or 0 do
        local info = Q.GetInfo(i)
        if info and not info.isHeader and Q.IsComplete(info.questID) then ids[#ids + 1] = info.questID end
    end
    return ids
end

----------------------------------------------------------------------
-- Suggestions
----------------------------------------------------------------------
local function suggestCraft(self, list, cands)
    local c = A.PickCraft(cands, self.db.minChance / 100)
    if not c then return end
    local n = min(c.n, 20)
    list[#list + 1] = { id = "craft:" .. c.id, prio = 60, icon = c.icon, title = format(L["Craft %dx %s"], n, c.name),
        text = format(L["%s: %d%% chance of a skill-up, materials in your bags."], c.prof, floor(c.p * 100 + 0.5)),
        act = { "craft", c.id, n, c.key, c.prof }, label = L["Craft"] }
end

local function suggestSell(self, list)
    if not self.merchant then return end
    local gear = CW.Modules.Get("Gear")
    if not (gear and gear.enabled) then return end
    if not gear:Ready() then return end -- Pawn not serving values yet: everything would look sellable
    local up = gear:KeepIDs() -- upgrades for the spec you play and for your other tracked spec
    local items = bagItems()
    local pick, total = A.PickSell(items, up, self.db.sellQuality)
    self.sellList, self.sellTotal = pick, total
    if #pick > 0 then
        list[#list + 1] = { id = "sell", prio = 90, title = format(L["Sell %d pieces of gear"], #pick),
            text = format(L["Not upgrades for you: %s at the vendor."], money(total)), act = { "sell" }, label = L["Sell"],
            tip = A.SellTip(pick, items, gear:OffSpecUpgrades(), CW.Specs) }
    end
end

--- Off-spec pieces in the bags: what "store" moves to the bank, the ones that stay (equipment set) and tooltip lines.
--- nil when the Gear module cannot tell yet. Used by the suggestion and by the bag window's button.
function A:BankPlan()
    local gear = CW.Modules.Get("Gear")
    if not (gear and gear.enabled and gear:Ready()) then return nil end
    local off = gear:OffSpecUpgrades()
    local items = bagItems()
    local pick, stay = A.PickBank(items, off), {}
    for _, it in ipairs(items) do if it.equip and it.inSet and off[it.itemID] then stay[#stay + 1] = it end end
    local function line(it) local e = off[it.itemID]; return "  " .. it.link .. "  (" .. (CW.Specs and CW.Specs.Label(e.group) or "") .. ")" end
    local tip = {}
    if #pick > 0 then
        tip[#tip + 1] = { L["Stored on click:"], 1, 0.82, 0 }
        for _, it in ipairs(pick) do tip[#tip + 1] = { line(it), 1, 1, 1 } end
    end
    if #stay > 0 then
        tip[#tip + 1] = { L["In an equipment set, stays in the bags:"], 1, 0.82, 0 }
        for _, it in ipairs(stay) do tip[#tip + 1] = { line(it), 0.7, 0.7, 0.7 } end
    end
    return { pick = pick, stay = stay, tip = tip }
end

--- Move the off-spec pieces (outside sets) into the open bank: using a bag item with the bank open deposits it.
function A:StoreOffSpec()
    local bankOpen = self.bank or (CW.Bags and CW.Bags.IsBankOpen and CW.Bags.IsBankOpen())
    if not bankOpen then return 0 end
    local plan = self:BankPlan()
    if not plan then return 0 end
    for _, it in ipairs(plan.pick) do C_Container.UseContainerItem(it.bag, it.slot) end
    self:Dirty()
    return #plan.pick
end

local function suggestBank(self, list)
    if not self.bank then return end
    local plan = self:BankPlan()
    if not (plan and #plan.pick > 0) then return end
    list[#list + 1] = { id = "bank", prio = 70, title = format(L["Store %d off-spec pieces"], #plan.pick),
        text = L["Your other spec's gear frees your bags."], act = { "bank" }, label = L["Store"], tip = plan.tip }
end

-- One toast per quest, when it becomes complete. The quests already toasted are kept per character
-- (cdb.seenReady), so a /reload or a new login does not announce them again. Nothing is read while the
-- quest log is still empty: at login it fills a moment after the first events, and seeding from an empty
-- log made every quest already complete look new. The first filled read only seeds the list.
function A:ToastReady(ids)
    local Q = C_QuestLog
    local entries = Q and Q.GetNumQuestLogEntries and Q.GetNumQuestLogEntries() or 0
    if entries == 0 then return end
    local cdb = self.cdb
    local seen, first = cdb.seenReady, not cdb.readySeeded
    cdb.readySeeded = true
    local now = {}
    for _, id in ipairs(ids) do
        now[id] = true
        if not seen[id] then
            seen[id] = true
            if not first and self.db.questToast then
                CW.Toast.Show({ key = "ready:" .. id, title = L["Quest ready to turn in"], duration = 8,
                    text = A.TurnInWhere({ id }, cdb.givers) or L["Go back to the quest giver."] })
            end
        end
    end
    for id in pairs(seen) do if not now[id] then seen[id] = nil end end -- turned in, abandoned or no longer complete
end

local function suggestChores(self, list)
    local comfort = CW.Modules.Get("Comfort")
    local autoRepair = comfort and comfort.enabled and comfort.db.repair
    local cost = self.merchant and CanMerchantRepair and CanMerchantRepair() and GetRepairAllCost and GetRepairAllCost() or 0
    local ids = readyQuests()
    self:ToastReady(ids)
    for _, s in ipairs(A.Chores({ durability = durabilityPct(), repairBelow = self.db.repairBelow, free = freeSlots(),
        bagsLow = self.db.bagsLow, mail = HasNewMail and HasNewMail(), ready = #ids, readyIDs = ids, givers = self.cdb.givers })) do
        if s.id == "repair" and cost > 0 and not autoRepair then
            s.prio, s.text, s.act, s.label = 95, format(L["Repair everything for %s."], money(cost)), { "repair" }, L["Repair"]
        end
        list[#list + 1] = s
    end
end

local function suggestLeveling(self, list)
    local level = UnitLevel("player")
    local guide, gear = CW.Modules.Get("Guide"), CW.Modules.Get("Gear")
    if guide and guide.enabled then
        local faction = UnitFactionGroup("player") == "Horde" and "H" or "A"
        local zones, here = guide.Build(level, faction), guide.CurrentMap()
        self.zones = {}
        local pacing = CW.Modules.Get("Pacing")
        local rates
        if pacing and pacing.enabled then -- measured XP/h per zone, matched to the guide's zones by name
            rates = {}
            for _, r in ipairs(pacing:ZoneRates(GetTime())) do rates[r.zone] = r.rate end
        end
        for _, e in ipairs(zones) do
            self.zones[#self.zones + 1] = { name = guide.Name(e.zone), state = e.state, min = e.min, max = e.max, map = e.zone.map, here = here == e.zone.map }
        end
        local pick = here and A.PickZone(self.zones, rates)
        if pick then
            local z, text = pick.zone, nil
            if pick.why == "rate" then
                text = format(L["%d XP/h there against %d here this session."], floor(pick.rate), floor(pick.curRate))
            elseif pick.why == "past" then
                text = format(L["Levels %d-%d: you outgrew %s."], z.min or level, z.max or level, pick.cur.name)
            elseif pick.why == "soon" then
                text = format(L["Levels %d-%d: %s is still too hard."], z.min or level, z.max or level, pick.cur.name)
            else
                text = format(L["Levels %d-%d: better quests and XP than here."], z.min or level, z.max or level)
            end
            list[#list + 1] = { id = "zone", prio = 55, title = format(pick.why == "rate" and L["%s gives more XP"] or L["%s fits your level"], z.name),
                text = text, act = { "map", z.map }, label = L["Map"] }
        end
    end
    if gear and gear.enabled then
        self.dungeonCache = self.dungeonCache or {}
        self.dungeons = {}
        local now, best = GetTime(), nil
        for _, inst in ipairs(gear.LootInstances()) do
            if level >= inst.minLevel - 2 and level <= inst.maxLevel + 3 then
                local c = self.dungeonCache[inst.key or inst.name]
                if not c or now - c.t > 300 then
                    local ok, sum = pcall(gear.LootSummary, gear, inst)
                    c = { t = now, sum = ok and sum or nil }
                    self.dungeonCache[inst.key or inst.name] = c
                end
                if c.sum and not c.sum.loading then
                    self.dungeons[#self.dungeons + 1] = { name = inst.name, key = inst.key, partKey = inst.partKey, pieces = c.sum.pieces, total = c.sum.total, min = inst.minLevel, max = inst.maxLevel }
                    if c.sum.pieces >= 3 and (not best or c.sum.total > best.sum.total) then best = { name = inst.name, key = inst.key, instId = inst.instId, partKey = inst.partKey, sum = c.sum } end
                end
            end
        end
        if best then
            list[#list + 1] = { id = "dungeon", prio = 50, title = format(L["%s has %d upgrades for you"], best.name, best.sum.pieces),
                text = L["The best dungeon for your gear at your level (details in the Gear window)."], act = { "gear" }, label = L["Gear"] }
        end
    end
end

local function suggestProfit(self, cands)
    local now = GetTime()
    if now - (self.lastProfitToast or -1e9) < 300 then return end
    local minProfit = self.db.minProfit * 10000
    for _, c in ipairs(cands) do
        if A.IsProfitable(c, self.db.minRoi, minProfit) and now - (self.alerted[c.id] or -1e9) > 7200 then
            self.alerted[c.id], self.lastProfitToast = now, now
            CW.Toast.Show({ key = "profit:" .. c.id, icon = c.icon, title = L["Profitable craft"], duration = 12,
                text = format(L["%s: +%s each (ROI %d%%), you can make %d now."], c.name, money(c.profit), floor(c.roi), c.n),
                onClick = function() CW.MainFrame:Toggle() end })
            return
        end
    end
end

--- Recompute every suggestion (each aid isolated: an error counts toward safe mode, the others still run).
function A:Refresh()
    if not self.enabled or (InCombatLockdown and InCombatLockdown()) then return end
    local list, cands, db = {}, nil, self.db
    self.zones, self.dungeons = nil, nil -- refilled by "Where to level" when it is on
    local function run(fn, ...)
        local ok, err = pcall(fn, ...)
        if not ok then CW.Errors.Note(self, err) end
    end
    if db.craft or db.profit then
        local ok, res = pcall(craftCandidates)
        if ok then cands = res else CW.Errors.Note(self, res) end
    end
    self.cands = cands
    if cands and db.craft then run(suggestCraft, self, list, cands) end
    if cands and db.profit then run(suggestProfit, self, cands) end
    if db.sell then run(suggestSell, self, list) end
    if db.bank then run(suggestBank, self, list) end
    if db.chores then run(suggestChores, self, list) end
    if db.leveling then run(suggestLeveling, self, list) end
    table.sort(list, function(a, b) if a.prio ~= b.prio then return a.prio > b.prio end return a.id < b.id end)
    self.list = list
    self:Update()
    if CW.MainFrame and CW.MainFrame:GetFrame() then CW.MainFrame:Refresh() end -- the Advisor window, when open
end

----------------------------------------------------------------------
-- Actions
----------------------------------------------------------------------
local function say(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

function A:Act(act)
    local kind = act[1]
    if kind == "craft" then
        local ok = CW.Recipes.Craft(act[2], act[3], act[4])
        if not ok then
            local open = C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill
            if open and pcall(open, act[4]) then say(format(L["Opening %s: click again to craft."], act[5] or "")) else say(L["Open the profession window, then click again."]) end
        end
    elseif kind == "sell" then
        for _, it in ipairs(self.sellList or {}) do C_Container.UseContainerItem(it.bag, it.slot) end
        self.sellList = nil
    elseif kind == "bank" then -- with the bank open, using a bag item moves it into the bank
        self:StoreOffSpec()
    elseif kind == "repair" then
        if RepairAllItems then RepairAllItems() end
    elseif kind == "map" then
        if OpenWorldMap then pcall(OpenWorldMap, act[2]) end
    elseif kind == "gear" then
        CW.MainFrame:OpenGear()
    end
    self:Dirty()
end

----------------------------------------------------------------------
-- Widget
----------------------------------------------------------------------
local ROW_H = 44

function A:BuildWidget()
    if self.frame then return end
    local f = CW.HUD.Create("advisor", { w = 330, h = 60, point = "LEFT", relPoint = "LEFT", x = 30, y = 80, label = L["Advisor"], top = true })
    f.rows = {}
    self.frame = f
end

local function row(f, i)
    local r = f.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, f)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 10, -8 - (i - 1) * ROW_H)
    r:SetPoint("TOPRIGHT", -10, -8 - (i - 1) * ROW_H)
    r.title = Theme.CreateFontString(r, 12, "text")
    r.title:SetPoint("TOPLEFT", 0, -3)
    r.title:SetPoint("RIGHT", r, "RIGHT", -86, 0)
    r.title:SetWordWrap(false)
    r.text = Theme.CreateFontString(r, 11, "muted")
    r.text:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -3)
    r.text:SetPoint("RIGHT", r, "RIGHT", -86, 0)
    r.text:SetWordWrap(false)
    r.btn = Theme.CreateButton(r, 76, 24, "")
    r.btn:SetPoint("RIGHT", 0, 0)
    r.btn:SetScript("OnClick", function() if r.act then A:Act(r.act) end end)
    local function enter(owner)
        if not (r.tip and GameTooltip) then return end
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        for _, l in ipairs(r.tip) do GameTooltip:AddLine(l[1], l[2], l[3], l[4]) end
        GameTooltip:Show()
    end
    local function leave() if GameTooltip then GameTooltip:Hide() end end
    r:EnableMouse(true)
    r:SetScript("OnEnter", enter)
    r:SetScript("OnLeave", leave)
    r.btn:HookScript("OnEnter", enter)
    r.btn:HookScript("OnLeave", leave)
    f.rows[i] = r
    return r
end

function A:Update()
    local f = self.frame
    if not f then return end
    local list, shown = self.list or {}, 0
    for i = 1, self.db.rows do
        local s = list[i]
        local r = row(f, i)
        r:SetShown(s ~= nil)
        if s then
            shown = shown + 1
            r.title:SetText(s.title)
            r.text:SetText(s.text or "")
            r.act, r.tip = s.act, s.tip
            r.btn:SetShown(s.act ~= nil)
            if s.label then r.btn.text:SetText(s.label) end
        end
    end
    for i = self.db.rows + 1, #f.rows do f.rows[i]:Hide() end
    f:SetHeight(16 + max(shown, 1) * ROW_H)
    f:SetShown(self.enabled and self.db.showWidget ~= false and shown > 0)
end

function A:ApplyOptions()
    if not self.frame then return end
    CW.HUD.SetBackground(self.frame, self.db.showBackground ~= false)
    CW.HUD.SetOpacity(self.frame, (self.db.opacity or 85) / 100)
    self:Refresh()
end
A.OnOption = A.ApplyOptions

function A:Dirty()
    if self.pending then return end
    self.pending = true
    C_Timer.After(1, function() self.pending = false; self:Refresh() end)
end

function A:OnEnable()
    self.alerted = self.alerted or {}
    self:BuildWidget()
    self:ApplyOptions()
end
function A:OnDisable() if self.frame then self.frame:Hide() end end

for _, ev in ipairs({ "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "PLAYER_LEVEL_UP", "QUEST_LOG_UPDATE", "UPDATE_INVENTORY_DURABILITY",
    "UPDATE_PENDING_MAIL", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD" }) do
    A:On(ev, function(self) self:Dirty() end)
end
-- Remember who gave each quest (the dialog's NPC) so the errand can say where to go back.
A:On("QUEST_DETAIL", function(self) self.giver = UnitName and UnitName("npc") or nil end)
A:On("QUEST_ACCEPTED", function(self, ...)
    local id = select(select("#", ...), ...) -- (questID) or (logIndex, questID) depending on the client
    if self.giver and type(id) == "number" then self.cdb.givers[id] = { name = self.giver, zone = GetZoneText and GetZoneText() or "" } end
    self.giver = nil
end)
local function forget(self, _, id) if id then self.cdb.givers[id] = nil; self.cdb.seenReady[id] = nil end end
A:On("QUEST_TURNED_IN", forget)
A:On("QUEST_REMOVED", forget)
A:On("MERCHANT_SHOW", function(self) self.merchant = true; self:Dirty() end)
A:On("MERCHANT_CLOSED", function(self) self.merchant = false; self.sellList = nil; self:Dirty() end)
A:On("BANKFRAME_OPENED", function(self) self.bank = true; self:Dirty() end)
A:On("BANKFRAME_CLOSED", function(self) self.bank = false; self:Dirty() end)
A:Every(120, function(self) self:Refresh() end) -- prices move without any event
A:On("GET_ITEM_INFO_RECEIVED", function() if CW.CratesView then CW.CratesView:Dirty() end; if CW.HomeView then CW.HomeView:Dirty() end; if CW.LevelingView then CW.LevelingView:Dirty() end; if CW.ProfsView then CW.ProfsView:Dirty() end; if CW.EquipmentView then CW.EquipmentView:Dirty() end; if CW.RecapView then CW.RecapView:Dirty() end end) -- item names of the crate lots

--- /tw advice list
function A:PrintList(say_)
    self:Refresh()
    if #(self.list or {}) == 0 then say_(L["Nothing to suggest right now."]) return end
    for _, s in ipairs(self.list) do say_(s.title .. " - " .. (s.text or "")) end
end
