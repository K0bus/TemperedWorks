local ADDON_NAME, CW = ...
local L = CW.L

-- Class trainer: every class spell and rank a class trainer sells (level, price, which trainers), for your class or
-- any other. Shipped base = Data/ClassTrainers.lua (Classic values); every trainer window you open replaces them
-- with this client's own numbers and remembers where the trainer stands. The window is UI/TrainerView.lua.
local CT = {}
CW.ClassTrainer = CT

local format, ipairs, pairs, pcall = string.format, ipairs, pairs, pcall

CT.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

function CT.PlayerClass() return UnitClass and select(2, UnitClass("player")) or nil end

local function store()
    if not CW.db then return nil end
    CW.db.classTrainer = CW.db.classTrainer or { spells = {}, npcs = {} }
    return CW.db.classTrainer
end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end

local function spellIcon(id)
    if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
    if GetSpellTexture then return GetSpellTexture(id) end
end

----------------------------------------------------------------------
-- Reputation discount: a trainer of a faction (a capital city) sells cheaper to Friendly (5%) .. Exalted (20%)
----------------------------------------------------------------------
local DISCOUNT = { [5] = 0.05, [6] = 0.10, [7] = 0.15, [8] = 0.20 }

--- Discount (0..0.2) your standing with faction `fid` gives at that faction's trainers.
function CT.Discount(fid)
    if not (fid and fid > 0 and GetFactionInfoByID) then return 0 end
    local ok, _, _, standing = pcall(GetFactionInfoByID, fid)
    return ok and DISCOUNT[standing] or 0
end

local function mySide() return UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "H" or "A" end

--- The best discount among the trainers of `class` you can use (your faction's), 0 when none is known.
function CT.BestDiscount(class)
    local d = CW.ClassTrainerData
    local cd, best, side = d and d[class], 0, mySide()
    for _, g in pairs(cd and cd.groups or {}) do
        for _, id in ipairs(g) do
            local n = d.npcs[id]
            if n and (n[3] == "" or n[3] == side) then best = math.max(best, CT.Discount(n[4])) end
        end
    end
    return best
end

----------------------------------------------------------------------
-- Spells: { key, name, icon, level, ranks = { { id, rank, level, cost, state, live } }, next, todo, cost }
----------------------------------------------------------------------
--- Spell groups of `class`, lowest level first. state: "known" | "available" (level reached) | "locked".
--- Only your own class can be "known"; the shipped Classic values are replaced by what a trainer visit saw.
function CT.Groups(class)
    local d = CW.ClassTrainerData and CW.ClassTrainerData[class]
    local live = (store() or { spells = {} }).spells
    local byKey, out, seen = {}, {}, {}
    local function add(id, key, rank, level, cost)
        seen[id] = true
        local g = byKey[key]
        if not g then g = { key = key, ranks = {} }; byKey[key] = g; out[#out + 1] = g end
        local lv = live[id]
        g.ranks[#g.ranks + 1] = { id = id, rank = rank, level = lv and lv.level or level, cost = lv and lv.cost or cost, live = lv and true or false }
    end
    for _, s in ipairs(d and d.spells or {}) do add(s[1], s[2], s[3], s[4], s[5]) end
    for id, lv in pairs(live) do -- spells new in this client: the trainer window showed them, the shipped base does not know them
        if lv.class == class and lv.name and not seen[id] then add(id, lv.name, lv.rank or 0, lv.level or 0, lv.cost or 0) end
    end
    local mine, plevel = class == CT.PlayerClass(), UnitLevel("player") or 1
    local disc = CT.BestDiscount(class)
    for _, g in ipairs(out) do
        for _, r in ipairs(g.ranks) do r.base, r.cost = r.cost, math.floor(r.cost * (1 - disc) + 0.5) end
        table.sort(g.ranks, function(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.level < b.level end)
        g.name, g.icon = spellName(g.ranks[1].id) or g.key, spellIcon(g.ranks[1].id)
        g.level, g.todo, g.cost = g.ranks[1].level, 0, 0
        local knownAbove = false
        for i = #g.ranks, 1, -1 do -- a rank is known when it, or a higher one, is
            local r = g.ranks[i]
            knownAbove = knownAbove or (mine and CW.Spells.Known(r.id))
            r.state = knownAbove and "known" or (r.level <= plevel and "available" or "locked")
        end
        for _, r in ipairs(g.ranks) do
            if r.state ~= "known" then
                g.todo, g.cost = g.todo + 1, g.cost + r.cost
                g.next = g.next or r
            end
        end
    end
    table.sort(out, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.name < b.name end)
    return out
end

--- todo count, todo cost, available-now count, available-now cost (copper).
function CT.Totals(groups)
    local n, cost, an, acost = 0, 0, 0, 0
    for _, g in ipairs(groups) do
        for _, r in ipairs(g.ranks) do
            if r.state ~= "known" then n, cost = n + 1, cost + r.cost end
            if r.state == "available" then an, acost = an + 1, acost + r.cost end
        end
    end
    return n, cost, an, acost
end

----------------------------------------------------------------------
-- Trainers: { id, npc, sub, map, x, y, zone, dist } for a class, the player's faction only, nearest first
----------------------------------------------------------------------
function CT.Trainers(class)
    local d = CW.ClassTrainerData
    local cd = d and d[class]
    local ids = {}
    for _, g in pairs(cd and cd.groups or {}) do for _, id in ipairs(g) do ids[id] = true end end
    local db = store() or { npcs = {} }
    for id, n in pairs(db.npcs) do if n.class == class then ids[id] = true end end
    local side = mySide()
    local pmap, px, py = CW.Sources.Position()
    local out = {}
    for id in pairs(ids) do
        local info = d and d.npcs[id]
        if not (info and info[3] ~= "" and info[3] ~= side) then -- the other faction's trainers are not for you
            local e = { id = id, npc = info and info[1] or "?", sub = info and info[2] or "", disc = info and CT.Discount(info[4]) or 0 }
            local at = db.npcs[id] or CW.Sources.NpcPlace(id)
            if at then e.npc, e.map, e.x, e.y, e.zone = at.npc or e.npc, at.map, at.x, at.y, at.zone end
            e.dist = (not e.x and 2000) or (e.map ~= pmap and 1000) or (px and math.sqrt((e.x - px) ^ 2 + (e.y - py) ^ 2)) or 500
            out[#out + 1] = e
        end
    end
    table.sort(out, function(a, b) if a.dist ~= b.dist then return a.dist < b.dist end return a.npc < b.npc end)
    return out
end

----------------------------------------------------------------------
-- Trainer window scan
----------------------------------------------------------------------
local function api(name)
    local c = C_ClassTrainer and C_ClassTrainer[name]
    return c or _G[name]
end

--- Read the open trainer window: prices and levels (this client's numbers) of your class's spells, and the trainer's place.
--- Returns the number of class spells seen (0 for a profession trainer, which records nothing here).
function CT.Scan()
    local count, info, cost = api("GetNumTrainerServices"), api("GetTrainerServiceInfo"), api("GetTrainerServiceCost")
    local db, class = store(), CT.PlayerClass()
    local d = CW.ClassTrainerData and CW.ClassTrainerData[class]
    if not (count and info and db and d) then return 0 end
    local index = {}
    for _, s in ipairs(d.spells) do
        local n = spellName(s[1])
        if n then index[n .. "#" .. s[3]] = s[1] end
    end
    local levelApi, linkApi = api("GetTrainerServiceLevelReq"), api("GetTrainerServiceItemLink")
    local disc = 0 -- the window shows prices after this trainer's reputation discount: store the undiscounted one
    for _, u in ipairs({ "npc", "target" }) do
        if UnitExists and UnitExists(u) and UnitGUID then
            local _, _, _, _, _, id = strsplit("-", UnitGUID(u)) -- (select(6, ...) would pass extra values to tonumber)
            local info = CW.ClassTrainerData.npcs[tonumber(id) or 0]
            disc = info and CT.Discount(info[4]) or 0
            break
        end
    end
    local found, extra = 0, {}
    for i = 1, count() do
        local name, sub, kind = info(i)
        if name and kind ~= "header" then
            local rank = tonumber(type(sub) == "string" and sub:match("%d+")) or 0
            local c = math.floor((cost and cost(i) or 0) / (1 - disc) + 0.5)
            local okL, lvl = pcall(function() return levelApi and levelApi(i) end)
            local id = index[name .. "#" .. rank]
            local entry = { cost = c, level = okL and tonumber(lvl) or nil }
            if id then
                entry.level = entry.level or (db.spells[id] and db.spells[id].level)
                db.spells[id] = entry
                found = found + 1
            else
                local okK, link = pcall(function() return linkApi and linkApi(i) end)
                local sid = okK and type(link) == "string" and tonumber(link:match("spell:(%d+)"))
                if sid then entry.name, entry.rank, entry.class = name, rank, class; extra[sid] = entry end
            end
        end
    end
    if found == 0 then return 0 end
    for sid, e in pairs(extra) do e.level = e.level or 0; db.spells[sid] = e end
    for _, u in ipairs({ "npc", "target" }) do -- where this trainer stands (kept for the map button)
        if UnitExists and UnitExists(u) and UnitGUID then
            local _, _, _, _, _, npcId = strsplit("-", UnitGUID(u))
            npcId = tonumber(npcId)
            if npcId then
                local map, x, y = CW.Sources.Position()
                db.npcs[npcId] = { npc = UnitName(u), map = map, x = x, y = y, class = class }
            end
            break
        end
    end
    return found
end

----------------------------------------------------------------------
-- Lower ranks on the action bars: { slot, from, to } for each button holding a rank below the highest one you know
----------------------------------------------------------------------
function CT.Outdated()
    local out = {}
    local class = CT.PlayerClass()
    if not (GetActionInfo and class) then return out end
    local best, rankOf = {}, {} -- spell id -> id of the highest known rank / index of this rank in its group
    for _, g in ipairs(CT.Groups(class)) do
        local top
        for i, r in ipairs(g.ranks) do if r.state == "known" then top = r end end
        for i, r in ipairs(g.ranks) do rankOf[r.id] = top and r.rank < top.rank and top.id or nil end
    end
    for slot = 1, 180 do
        local kind, id = GetActionInfo(slot)
        if kind == "spell" and rankOf[id] then out[#out + 1] = { slot = slot, from = id, to = rankOf[id] } end
    end
    return out
end

--- Put the highest rank where a lower one sat. Not in combat: the action bars are protected then. Returns the count.
function CT.ApplyUpgrades()
    if InCombatLockdown and InCombatLockdown() then return 0 end
    local pickup = C_Spell and C_Spell.PickupSpell or PickupSpell
    if not (pickup and PlaceAction) then return 0 end
    local n = 0
    for _, o in ipairs(CT.Outdated()) do
        ClearCursor()
        pickup(o.to)
        PlaceAction(o.slot)
        ClearCursor()
        n = n + 1
    end
    return n
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("ClassTrainer", {
    category = "advisor", order = 5,
    title = L["Class trainer"],
    desc = L["Every spell and rank your class trainer sells, with level, price and where the trainers are (/tw trainer), and a Trainer tab and an optional reskin for the game's spell book."],
    icon = "list",
    defaults = { remind = false, ranks = true, book = true, skin = false, tab = true }, -- book/skin/tab: the spell book part (SpellBook.lua)
    options = {
        { key = "remind", basic = true, group = L["Class trainer"], type = "check", label = L["Remind me on level up"], hint = L["A notification when your new level lets you learn spells at the trainer, with their total price. Click it to open the list."] },
        { key = "ranks", basic = true, group = L["Class trainer"], type = "check", label = L["Offer to replace lower ranks on the bars"], hint = L["When you learn a higher rank, a notification offers to replace the lower ranks still on your action bars; click it to do so (never in combat, never macros)."] },
        { key = "book", basic = true, group = L["Spell book"], type = "check", label = L["Spell book features"], hint = L["The Trainer tab and the reskin below, in the game's spell book."] },
        { key = "tab", basic = true, group = L["Spell book"], type = "check", label = L["Trainer tab in the spell book"], hint = L["A tab next to the book's own tabs that shows what your class trainer sells."] },
        { key = "skin", basic = true, group = L["Spell book"], type = "check", label = L["Reskin the spell book frame"], hint = L["Replaces the frame, the parchment and the dark text with the current theme. The spells and tabs stay the game's; turn it off if it looks wrong."] },
    },
})

CT.mod = M

function M:Open(class)
    CW.MainFrame:OpenTrainer(class)
end

M:On("TRAINER_SHOW", function()
    if CT.Scan() > 0 then CW.MainFrame:Refresh() end
end)

M:On("PLAYER_LEVEL_UP", function(self, _, level)
    if not self.db.remind then return end
    C_Timer.After(1, function() -- the new spells are known to the client a moment after the level up
        local _, _, n, cost = CT.Totals(CT.Groups(CT.PlayerClass()))
        if n > 0 then
            CW.Toast.Show({ key = "classTrainer", title = format(L["Level %d"], tonumber(level) or UnitLevel("player")), duration = 12,
                text = format(L["%d spell(s) to learn at your trainer (%s)"], n, CW.MaterialsPanel.Money(cost)),
                onClick = function() M:Open() end })
        end
    end)
end)

M:On("LEARNED_SPELL_IN_TAB", function(self)
    if not self.db.ranks then return end
    C_Timer.After(1, function()
        local n = #CT.Outdated()
        if n > 0 then
            CW.Toast.Show({ key = "classTrainerRanks", title = L["Higher rank learned"], duration = 15,
                text = format(L["Click to replace %d lower ranks on your bars."], n),
                onClick = function() CT.ApplyUpgrades(); CW.MainFrame:Refresh() end })
        end
    end)
end)

M.CT = CT
