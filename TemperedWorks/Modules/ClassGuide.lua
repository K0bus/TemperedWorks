local ADDON_NAME, CW = ...
local L = CW.L

-- ClassGuide: the logic behind the Advisor's "Class guide" tab (UI/ClassGuideView.lua), data in Data/ClassGuides/<CLASS>.lua
-- (CW.ClassGuides[CLASS][SPEC], schema in docs/advisor/guides-de-classe.md). Pure parts (unit-tested in tests/test_classguide.lua):
--   CG.CLASSES, CG.SPECS[class]     every class and its spec keys, in the order of the game's talent trees
--   CG.CurrentSpec(class, d)        the guide spec key of the spec you play (tree rank, name, then focus / role, then the first)
--   CG.SlotInventory(slot)          inventory slot ids a guide slot can be worn in
--   CG.Owned(item, env)             "worn" | "bag" | nil
--   CG.Progress(set, env)           have, total, states[i] for each item of a set
--   CG.FarmRoute(set, env)          the missing items grouped by instance and boss, the other sources apart
--   CG.OtherSources / CG.GearEntries / CG.DefaultGearEntry   what the Gear sub-menu offers
-- The module only listens to the game (bags, worn pieces, item info) to redraw the view.
local format, ipairs, pairs, type, tonumber = string.format, ipairs, pairs, type, tonumber

local CG = CW.Modules.Register("ClassGuide", {
    category = "items",
    title = L["Class guides"],
    desc = L["Method's guides for every class and spec in the Advisor: stat priority, gear sets with what you already own and a farm route, rotation and tips."],
    defaults = { useT0 = true },
    options = {
        { key = "useT0", basic = true, group = L["Class guides"], type = "check", label = L["Use Tier 0 instead of Tier 0.5"],
          hint = L["The farm route offers the Tier 0 dungeon piece in place of each missing Tier 0.5 questline piece. The Tier 0 alternative is always shown in the gear list."] },
    },
})
CW.ClassGuide = CG

CG.CLASSES = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }
-- spec keys in the order of the game's talent trees (the order Specs.FocusFromTrees ranks them in)
CG.SPECS = {
    DRUID = { "BALANCE", "FERAL", "RESTORATION", "FERALTANK" }, HUNTER = { "BEASTMASTERY", "MARKSMANSHIP", "SURVIVAL" },
    MAGE = { "ARCANE", "FIRE", "FROST" }, PALADIN = { "HOLY", "PROTECTION", "RETRIBUTION" }, PRIEST = { "DISCIPLINE", "HOLY", "SHADOW" },
    ROGUE = { "ASSASSINATION", "COMBAT", "SUBTLETY" }, SHAMAN = { "ELEMENTAL", "ENHANCEMENT", "RESTORATION" },
    WARLOCK = { "AFFLICTION", "DEMONOLOGY", "DESTRUCTION" }, WARRIOR = { "ARMS", "FURY", "PROTECTION" },
}
CG.ROLE_OF_FOCUS = { melee = "DPS", caster = "DPS", hunter = "DPS", healer = "HEAL", tank = "TANK" }

--- The guide of a spec, or nil (data not written yet).
function CG.Guide(class, spec)
    local C = CW.ClassGuides and CW.ClassGuides[class]
    return C and C[spec] or nil
end

--- The spec keys of a class that have a guide, in tree order.
function CG.SpecList(class)
    local out = {}
    for _, key in ipairs(CG.SPECS[class] or {}) do if CG.Guide(class, key) then out[#out + 1] = key end end
    return out
end

local function fold(s) return (tostring(s or ""):lower():gsub("[%s%-_']", "")) end

--- Pure: the guide spec key for a class and what the game says about the player's spec.
--- d = { index = rank of the talent tree (1-3), name = tree / specialization name, focus = "melee" | "caster" | "healer" | "tank" | "hunter" }.
--- Order: the tree rank (language independent), then the name against the guide's English `name`, then the role of the focus
--- (the first spec of that role), then the first spec. `guides` defaults to the shipped data. nil when the class has no guide.
function CG.CurrentSpec(class, d, guides)
    local C = guides or (CW.ClassGuides and CW.ClassGuides[class])
    local order = CG.SPECS[class]
    if not (C and order) then return nil end
    local list = {}
    for _, key in ipairs(order) do if C[key] then list[#list + 1] = key end end
    if #list == 0 then return nil end
    d = d or {}
    local role = CG.ROLE_OF_FOCUS[d.focus or ""]
    local function roleOK(key) return not role or not C[key].role or C[key].role == role end
    local function pick(cands) -- among several matches the one of the right role, else the first
        for _, key in ipairs(cands) do if roleOK(key) then return key end end
        return cands[1]
    end
    if d.name then -- the guide names the spec the way the game does ("Feral Combat" -> Feral)
        local n, cands = fold(d.name), {}
        local w1 = fold(tostring(d.name):match("%S+"))
        for _, key in ipairs(list) do
            local g = fold(C[key].name)
            local gw = fold(tostring(C[key].name or ""):match("%S+"))
            if g ~= "" and (g == n or g:find(n, 1, true) or n:find(g, 1, true) or (gw ~= "" and gw == w1)) then cands[#cands + 1] = key end
        end
        if #cands > 0 then return pick(cands) end
    end
    if tonumber(d.index) then
        local key = order[d.index]
        if key and C[key] then
            -- a druid's second tree is the cat and the bear: the tank role picks the bear
            if role == "TANK" and class == "DRUID" and key == "FERAL" and C.FERALTANK then return "FERALTANK" end
            if roleOK(key) then return key end
        end
    end
    if role then
        for _, key in ipairs(list) do if C[key].role == role then return key end end
    end
    return list[1]
end

-- slot of the guide -> inventory slot ids it can be worn in
local INV = {
    Head = { 1 }, Neck = { 2 }, Shoulders = { 3 }, Back = { 15 }, Chest = { 5 }, Wrist = { 9 }, Gloves = { 10 }, Belt = { 6 },
    Legs = { 7 }, Boots = { 8 }, Ring1 = { 11, 12 }, Ring2 = { 11, 12 }, Trinket1 = { 13, 14 }, Trinket2 = { 13, 14 },
    Weapon = { 16, 17 }, MainHand = { 16 }, OffHand = { 17 }, Ranged = { 18 }, Relic = { 18 },
}
function CG.SlotInventory(slot) return INV[slot] or {} end

--- Where the player is: { worn = function(invSlot) -> item id, count = function(itemId) -> number in bags and bank }.
function CG.GameEnv()
    return {
        worn = function(slot)
            if GetInventoryItemID then return GetInventoryItemID("player", slot) end
            local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
            return link and tonumber(link:match("item:(%d+)")) or nil
        end,
        count = function(id)
            local c = (C_Item and C_Item.GetItemCount) or GetItemCount
            return c and c(id, true) or 0
        end,
    }
end

--- "worn" when you wear the item (in a slot it fits), "bag" when you own it in your bags or bank, else nil.
function CG.Owned(item, env)
    env = env or CG.GameEnv()
    for _, s in ipairs(CG.SlotInventory(item.slot)) do
        if env.worn(s) == item.id then return "worn" end
    end
    if (env.count(item.id) or 0) > 0 then return "bag" end
    return nil
end

--- Pure: how many items of the set you own (worn or in a bag), the total, and the state of each ("worn" | "bag" | false).
--- opts = { useT0 = true, class = "SHAMAN" }: a Tier 0.5 piece you do not own counts as covered when you own its Tier 0 piece.
function CG.Progress(set, env, opts)
    env = env or CG.GameEnv()
    local have, states = 0, {}
    for i, it in ipairs(set.items) do
        local st = CG.Owned(it, env)
        if not st and opts and opts.useT0 then
            local alt = CG.Alternative(it, opts.class)
            if alt then st = CG.Owned(alt, env) end
        end
        states[i] = st or false
        if st then have = have + 1 end
    end
    return have, #set.items, states
end

--- True for a piece that comes from a long quest chain (Tier 0.5 and the like): the pieces we offer a Tier 0 alternative for.
function CG.IsHard(item)
    if not item or item.kind ~= "quest" then return false end
    local w = tostring(item.where or ""):lower()
    return (w:find("t0.5", 1, true) or w:find("questline", 1, true) or w:find("set 0.5", 1, true)) and true or false
end

--- The Tier 0 piece of the same slot as a hard piece, flagged { alt = true, altOf = slot }, or nil (not a hard piece, no T0 piece).
--- `tier0` defaults to CW.ClassTier0[class].
function CG.Alternative(item, class, tier0)
    if not CG.IsHard(item) then return nil end
    local T = tier0 or (CW.ClassTier0 and CW.ClassTier0[class])
    if not (T and T.items) then return nil end
    for _, t in ipairs(T.items) do
        if t.slot == item.slot then
            local copy = {}
            for k, v in pairs(t) do copy[k] = v end
            copy.alt, copy.altOf = true, item.slot
            return copy
        end
    end
end

local DUNGEON_KIND = { dungeon = true, raid = true }

--- Pure: the grouping key of a guide place. Multi-entrance dungeons (Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery,
--- Maraudon: CW.Dungeons) resolve to "<instanceId>:<partKey>" using the boss when the place string only names the instance, so
--- "Blackrock Spire" + Urok Doomhowl and "Lower Blackrock Spire" are one place. Else the place string itself. Second result: the resolution.
function CG.PlaceKey(where, boss)
    local D = CW.Dungeons
    if D and D.ResolveName and where then
        local ok, r = pcall(D.ResolveName, where, boss)
        if ok and type(r) == "table" and r.instId and r.partKey then return r.instId .. ":" .. r.partKey, r end
    end
    return where
end

--- Pure: the farm route of a set. Every item you do not own is placed:
---   instances = { { name, kind, count, bosses = { { name, items } }, loose = { items without a known boss } } }
---     ordered by missing pieces (most first), then name; the bosses likewise
---   other = { { kind, where, item } } for quests, crafts, vendors, currencies, reputation, world and PvP, ordered by kind then where
---   missing = number of items you do not own
--- An item is { slot, id, name, kind, where, boss }. `env` as in CG.Owned, or `ownedFn(item)` -> truthy when you own it.
--- opts = { useT0 = true, class = "SHAMAN" }: a missing Tier 0.5 piece is replaced by its Tier 0 piece of the same slot (flagged
--- `alt = true`, `altOf` = the piece it stands in for); one you already own counts as covered (route.covered), not listed.
function CG.FarmRoute(set, env, opts)
    local owned
    if type(env) == "function" then owned = env
    else env = env or CG.GameEnv(); owned = function(it) return CG.Owned(it, env) end end
    local byPlace, order, other, missing, covered = {}, {}, {}, 0, 0
    for _, orig in ipairs(set.items) do
        local it = orig
        local skip = owned(orig) and true or false
        if not skip and opts and opts.useT0 then
            local alt = CG.Alternative(orig, opts.class)
            if alt then
                if owned(alt) then skip, covered = true, covered + 1
                else it = alt end
            end
        end
        if not skip then
            missing = missing + 1
            if DUNGEON_KIND[it.kind] and it.where and it.where ~= "" then
                local key, res = CG.PlaceKey(it.where, it.boss)
                local p = byPlace[key]
                if not p then p = { name = it.where, kind = it.kind, count = 0, bossIdx = {}, bosses = {}, loose = {} }; byPlace[key] = p; order[#order + 1] = p end
                if res and res.partKey and not p.partKey then p.partKey, p.instId = res.partKey, res.instId end
                if it.boss and it.boss ~= "" and not p.hintBoss then p.hintBoss = it.boss end
                -- prefer a place string that names the part itself ("Lower Blackrock Spire") over a bare instance name
                if res and res.partKey and p.name ~= it.where then
                    local own = CG.PlaceKey(it.where)
                    if own ~= it.where and not select(2, CG.PlaceKey(p.name)) then p.name = it.where end
                end
                p.count = p.count + 1
                if it.boss and it.boss ~= "" then
                    local b = p.bossIdx[it.boss]
                    if not b then b = { name = it.boss, items = {} }; p.bossIdx[it.boss] = b; p.bosses[#p.bosses + 1] = b end
                    b.items[#b.items + 1] = it
                else
                    p.loose[#p.loose + 1] = it
                end
            else
                other[#other + 1] = { kind = it.kind or "other", where = it.where, item = it }
            end
        end
    end
    for _, p in ipairs(order) do
        p.bossIdx = nil
        table.sort(p.bosses, function(a, b) if #a.items ~= #b.items then return #a.items > #b.items end return a.name < b.name end)
    end
    table.sort(order, function(a, b) if a.count ~= b.count then return a.count > b.count end return a.name < b.name end)
    table.sort(other, function(a, b)
        if a.kind ~= b.kind then return a.kind < b.kind end
        if (a.where or "") ~= (b.where or "") then return (a.where or "") < (b.where or "") end
        return a.item.slot < b.item.slot
    end)
    return { instances = order, other = other, missing = missing, covered = covered }
end

--- Pure: the pieces of a route that are not in a dungeon, grouped by kind (the route sorts them by kind already).
--- Returns { { kind, items = { item, ... } }, ... }, total.
function CG.OtherSources(route)
    local groups, byKind, total = {}, {}, 0
    for _, o in ipairs(route and route.other or {}) do
        local k = o.kind or "other"
        local gr = byKind[k]
        if not gr then gr = { kind = k, items = {} }; byKind[k] = gr; groups[#groups + 1] = gr end
        gr.items[#gr.items + 1] = o.item
        total = total + 1
    end
    return groups, total
end

--- Pure: the entries of the Gear sub-menu that have something to show, in menu order: { { id, count }, ... } (count nil = none).
--- ctx = { hasSet, route (CG.FarmRoute result), tier0 (bool: a Tier 0 set is known), tiers, trinkets, enchants, consumables (counts) }.
CG.GEAR_ENTRIES = { "pieces", "route", "other", "tier0", "trinkets", "enchants" }
function CG.GearEntries(ctx)
    local out = {}
    local route = ctx.route
    local nOther = route and #route.other or 0
    local function add(id, count) out[#out + 1] = { id = id, count = count and count > 0 and count or nil } end
    add("pieces")
    if ctx.hasSet and route then add("route", route.missing - nOther) end
    if nOther > 0 then add("other", nOther) end
    if ctx.tier0 or (ctx.tiers or 0) > 0 then add("tier0") end
    if (ctx.trinkets or 0) > 0 then add("trinkets", ctx.trinkets) end
    if (ctx.enchants or 0) + (ctx.consumables or 0) > 0 then add("enchants") end
    return out
end

--- Pure: the entry to open. The remembered one when it is still offered; else the farm route when you play the shown spec and
--- something is missing; else the pieces.
function CG.DefaultGearEntry(entries, remembered, mine, route)
    local has = {}
    for _, e in ipairs(entries) do has[e.id] = true end
    if remembered and has[remembered] then return remembered end
    if mine and has.route and route and route.missing > 0 then return "route" end
    return "pieces"
end

----------------------------------------------------------------------
-- What the game says about the player
----------------------------------------------------------------------
--- The class token of the player.
function CG.PlayerClass()
    local _, token = UnitClass("player")
    return token
end

--- The guide spec key of the spec the player plays now (Specializations module when it knows, else the first spec), or nil.
function CG.Current(class)
    class = class or CG.PlayerClass()
    local d
    local S = CW.Specs
    if S and S.Active and S.Detect then
        local ok, res = pcall(function()
            local g = S.Active()
            local det = S.Detect(g) or {}
            local t = S.FocusFromTrees and S.TreePoints and S.FocusFromTrees(class, S.TreePoints(g))
            return { name = det.name, index = t and t.index, focus = (S.Focus and S.Focus(g)) or det.focus }
        end)
        if ok then d = res end
        if d and d.focus == "auto" then d.focus = nil end
    end
    return CG.CurrentSpec(class, d)
end

-- Names the guides use that the Journal lists differently: wings and "The ..." variants fold onto the Journal's instance.
local WING = { upper = "Upper", lower = "Lower", west = "West", north = "North", east = "East" }

--- The candidate Journal names (folded) of an English guide place name, with the wing it points at (or nil).
local function instanceCandidates(name)
    local out = { { fold(name) } }
    local n = tostring(name)
    local stripped = n:gsub("^[Tt]he%s+", "")
    if stripped ~= n then out[#out + 1] = { fold(stripped) } end
    local pre, rest = stripped:match("^(%a+)%s+(.+)$")
    if pre and (pre:lower() == "upper" or pre:lower() == "lower") then out[#out + 1] = { fold(rest), WING[pre:lower()] } end
    local base, post = stripped:match("^(.-)%s+(%a+)$")
    if base and post and WING[post:lower()] then out[#out + 1] = { fold(base), WING[post:lower()] } end
    local poss = stripped:match("^(.-)'s Lair$") -- "Onyxia's Lair" / "Onyxia"
    if poss then out[#out + 1] = { fold(poss) } end
    return out
end

--- The Journal entry (instance) of an English instance name, with its localized name and level range: { inst, name, lo, hi, wing } or nil.
--- Tolerates "The Barrow Deeps", "Upper / Lower Blackrock Spire", "Dire Maul West" and the like (the localized name then carries the wing).
function CG.Instance(name, boss)
    local J = CW.Modules.Get("Journal")
    if not (J and J.Data and J.Name and name) then return nil end
    local ok, data = pcall(J.Data)
    if not (ok and type(data) == "table" and data.instances) then return nil end
    -- a multi-entrance dungeon: the part (wing, gate...) comes from CW.Dungeons, with its own localized label
    local _, res = CG.PlaceKey(name, boss)
    if res then
        for _, inst in ipairs(data.instances) do
            if inst.id == res.instId then
                local lo, hi
                if J.LevelRange then local ok2, a, b = pcall(J.LevelRange, inst); if ok2 then lo, hi = a, b end end
                return { inst = inst, name = CW.Dungeons.Label(res.instId, res.partKey) or J.Name(inst), lo = lo, hi = hi, part = res.partKey }
            end
        end
    end
    for _, cand in ipairs(instanceCandidates(name)) do
        for _, inst in ipairs(data.instances) do
            if fold(inst.en) == cand[1] then
                local lo, hi
                if J.LevelRange then local ok2, a, b = pcall(J.LevelRange, inst); if ok2 then lo, hi = a, b end end
                local nm = J.Name(inst)
                if cand[2] then nm = nm .. " (" .. L[cand[2]] .. ")" end
                return { inst = inst, name = nm, lo = lo, hi = hi, wing = cand[2] }
            end
        end
    end
end

--- Localized name of a boss of a Journal instance given its English name, else the English name.
function CG.BossName(entry, en)
    local J = CW.Modules.Get("Journal")
    if entry and entry.inst and J and J.Name then
        local want = fold(en)
        for _, b in ipairs(entry.inst.bosses or {}) do if fold(b.en) == want then return J.Name(b) end end
    end
    return en
end

--- True when the instance's lowest level is above the player's.
function CG.IsLater(entry, level)
    return entry and entry.lo and level and entry.lo > level or false
end

----------------------------------------------------------------------
-- Talent builds (Data/ClassGuides/Talents_<CLASS>.lua: CW.ClassTalents[CLASS][SPEC] = { { name, note, order = { {level, id, name}, ... } }, ... })
----------------------------------------------------------------------
--- The builds of a spec in data order ({} when there is none: the Talents page is then hidden).
function CG.TalentBuilds(class, spec)
    local c = CW.ClassTalents and CW.ClassTalents[class]
    local b = c and spec and c[spec]
    if type(b) ~= "table" then return {} end
    local out = {}
    for _, build in ipairs(b) do
        if type(build) == "table" and type(build.order) == "table" and #build.order > 0 then out[#out + 1] = build end
    end
    return out
end

--- Merge consecutive points on the same talent into rows { id, name, from, to, points, rank1, rank2 } (levels and the
--- cumulative rank gained: Call of Flame at 18-19 then again at 21 gives ranks 1-2, then 3-3).
function CG.TalentSteps(build)
    local rows, got = {}, {}
    for _, p in ipairs(build and build.order or {}) do
        local level, id, name = p[1], p[2], p[3]
        got[id] = (got[id] or 0) + 1
        local last = rows[#rows]
        if last and last.id == id and level == last.to + 1 then
            last.to, last.points, last.rank2 = level, last.points + 1, got[id]
        else
            rows[#rows + 1] = { id = id, name = name, from = level, to = level, points = 1, rank1 = got[id], rank2 = got[id] }
        end
    end
    return rows
end

--- Tag each row for a player of `level`: state "done" (all points spent), "next" (holds the point of level+1), "later";
--- returns the level of the next point (nil when the build is finished).
function CG.TalentProgress(rows, level)
    local nextLevel
    for _, r in ipairs(rows) do
        if level and r.to <= level then r.state = "done"
        elseif not nextLevel then r.state = "next"; nextLevel = level and math.max(r.from, level + 1) or r.from
        else r.state = "later" end
    end
    return nextLevel
end

----------------------------------------------------------------------
-- Events: redraw the view when your pieces change
----------------------------------------------------------------------
local function dirty()
    local V = CW.ClassGuideView
    if V and V.Dirty then V:Dirty() end
end
CG:On("BAG_UPDATE_DELAYED", dirty)
CG:On("PLAYER_EQUIPMENT_CHANGED", dirty)
CG:On("GET_ITEM_INFO_RECEIVED", dirty)
CG:On("PLAYER_LEVEL_UP", dirty)
