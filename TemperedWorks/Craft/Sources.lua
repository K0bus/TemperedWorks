local ADDON_NAME, CW = ...
local L = CW.L

-- Where recipes come from, remembered as the player plays: the game data has no NPC or location, so the addon
-- notes what it sees - a vendor selling a recipe item, a trainer offering a profession recipe, a recipe item in
-- loot - with the NPC, the zone and the position. Stored account-wide in TemperedWorksDB.sources, keyed by the
-- recipe spell (trainer) or the recipe item (vendor / drop).
local S = {}
CW.Sources = S

local format, ipairs, pairs, pcall = string.format, ipairs, pairs, pcall
local MAX_PER_KEY = 8

local function store()
    if not CW.db then return nil end
    CW.db.sources = CW.db.sources or { item = {}, spell = {} }
    return CW.db.sources
end

----------------------------------------------------------------------
-- Position
----------------------------------------------------------------------
--- mapID, x, y (0-100, one decimal) of the player, or nil.
function S.Position()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok or not mapID then return nil end
    local ok2, pos = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
    if not ok2 or not pos or not pos.GetXY then return mapID end
    local x, y = pos:GetXY()
    if not x or (x == 0 and y == 0) then return mapID end
    return mapID, math.floor(x * 1000 + 0.5) / 10, math.floor(y * 1000 + 0.5) / 10
end

--- Add (or refresh) a source. `bucket` is "item" or "spell"; entries are unique per kind + NPC + map.
--- Mark an entry as seen by the player now: verified, with the build and the time (what the Data Hub files it under).
local function stampSeen(e)
    e.origin, e.confirmed = "ingame", true
    if time then e.at = time() end
    local ver, num
    if GetBuildInfo then ver, num = GetBuildInfo() end -- (an `and` expression would keep only the first value)
    if ver and num then e.build = ver .. "." .. num end
end

function S.Record(bucket, key, entry)
    local db = store()
    if not db or not key or not entry.kind then return false end
    local list = db[bucket][key]
    if not list then list = {}; db[bucket][key] = list end
    for _, e in ipairs(list) do
        if e.kind == entry.kind and e.npc == entry.npc and e.map == entry.map then
            e.cost, e.x, e.y = entry.cost or e.cost, entry.x or e.x, entry.y or e.y
            if not entry.origin then -- seen again in game: an older entry (no id, no origin) is upgraded and counts as verified
                e.id, e.obj = e.id or entry.id, e.obj or entry.obj
                stampSeen(e)
            end
            return false
        end
    end
    if #list >= MAX_PER_KEY then return false end
    if not entry.origin then stampSeen(entry) end -- typed by hand ("manual") stays unconfirmed
    list[#list + 1] = entry
    return true
end

--- npc id (or game object id) of a GUID like "Creature-0-1-1-1-2640-0000": the 6th field.
local function guidId(guid)
    if type(guid) ~= "string" or not strsplit then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    return tonumber(id), kind
end

--- Name and id of the NPC we are talking to.
local function npcName()
    for _, u in ipairs({ "npc", "target", "questnpc" }) do
        if UnitExists and UnitExists(u) then
            local id = guidId(UnitGUID and UnitGUID(u))
            return UnitName(u), id
        end
    end
end

local function itemIDOf(link)
    return link and tonumber(link:match("item:(%d+)"))
end

----------------------------------------------------------------------
-- Harvesting (each handler is a no-op when the API is missing on this client)
----------------------------------------------------------------------
--- Price in copper of merchant slot `i`: the modern client has C_MerchantFrame.GetItemInfo (a table), older ones GetMerchantItemInfo.
local function merchantPrice(i)
    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
        local ok, info = pcall(C_MerchantFrame.GetItemInfo, i)
        if ok and type(info) == "table" then return info.price end
    end
    if GetMerchantItemInfo then
        local ok, _, _, price = pcall(GetMerchantItemInfo, i)
        if ok then return price end
    end
end

--- /tw sources merchant (with a vendor window open): why a vendor's recipes are, or are not, recorded.
function S.DebugMerchant(say)
    local npc, npcId = npcName()
    say(format("npc: %s id=%s (units tried: npc, target, questnpc)", tostring(npc), tostring(npcId)))
    say(format("API: GetMerchantNumItems=%s GetMerchantItemLink=%s RecipeItems=%s", tostring(GetMerchantNumItems ~= nil),
        tostring(GetMerchantItemLink ~= nil), tostring(CW.RecipeItems ~= nil)))
    if not (GetMerchantNumItems and GetMerchantItemLink) then return end
    local n, known = GetMerchantNumItems(), 0
    for i = 1, n do
        local id = itemIDOf(GetMerchantItemLink(i))
        local isRecipe = id and CW.RecipeItems and CW.RecipeItems[id] ~= nil
        if isRecipe then known = known + 1 end
        if i <= 6 then say(format("  slot %d: item %s recipe item known: %s", i, tostring(id), tostring(isRecipe))) end
    end
    say(format("%d items on sale, %d are recipe items the addon knows", n, known))
    say(format("ScanMerchant -> %d new (0 is normal if they were already recorded)", S.ScanMerchant()))
end

--- Merchant window: every recipe item on sale.
function S.ScanMerchant()
    if not (GetMerchantNumItems and GetMerchantItemLink and CW.RecipeItems) then return 0 end
    local npc, npcId = npcName()
    if not npc then return 0 end
    local map, x, y = S.Position()
    local added = 0
    for i = 1, GetMerchantNumItems() do
        local id = itemIDOf(GetMerchantItemLink(i))
        if id and CW.RecipeItems[id] then
            local price = merchantPrice(i)
            if S.Record("item", id, { kind = "vendor", npc = npc, id = npcId, map = map, x = x, y = y, cost = price }) then added = added + 1 end
        end
    end
    return added
end

local function trainerApi(name)
    local c = C_ClassTrainer and C_ClassTrainer[name]
    return c or _G[name]
end

--- Trainer window: profession recipes offered, matched by name to the recipe data.
function S.ScanTrainer()
    local count, info, cost = trainerApi("GetNumTrainerServices"), trainerApi("GetTrainerServiceInfo"), trainerApi("GetTrainerServiceCost")
    if not (count and info and CW.RecipeData) then return 0 end
    local npc, npcId = npcName()
    if not npc then return 0 end
    local byName = S.NameIndex()
    local map, x, y = S.Position()
    local added = 0
    for i = 1, count() do
        local name = info(i)
        local id = name and byName[name]
        if id then
            local c = cost and cost(i)
            if S.Record("spell", id, { kind = "trainer", npc = npc, id = npcId, map = map, x = x, y = y, cost = c }) then added = added + 1 end
            -- aggregate what this trainer asks, in this client's own numbers (wins over the shipped Classic values)
            local reqApi = trainerApi("GetTrainerServiceSkillReq")
            local okR, _, rank = pcall(function() return reqApi and reqApi(i) end)
            local db = store()
            if db then
                db.trainerLive = db.trainerLive or {}
                local live = db.trainerLive[id] or {}
                live.fee = c or live.fee
                if okR and type(rank) == "number" and rank > 0 then live.req = rank end
                db.trainerLive[id] = live
            end
        end
    end
    return added
end

--- Loot window: recipe items found in a corpse or container.
function S.ScanLoot()
    if not (GetNumLootItems and GetLootSlotLink and CW.RecipeItems) then return 0 end
    local map, x, y = S.Position()
    local added = 0
    for i = 1, GetNumLootItems() do
        local id = itemIDOf(GetLootSlotLink(i))
        if id and CW.RecipeItems[id] then
            local npc = (UnitExists and UnitExists("target") and UnitName("target")) or L["a container"]
            -- the loot source's GUID says exactly what was opened: a creature (npc id) or a world object (object id)
            local srcId, srcKind = guidId(GetLootSourceInfo and GetLootSourceInfo(i))
            local entry = { kind = "drop", npc = npc, map = map, x = x, y = y }
            if srcKind == "Creature" then entry.id = srcId elseif srcKind == "GameObject" then entry.obj = srcId end
            if S.Record("item", id, entry) then added = added + 1 end
        end
    end
    return added
end

local nameIndex
--- Localised recipe name -> recipe spell id (built once, when a trainer window opens).
function S.NameIndex()
    if nameIndex then return nameIndex end
    nameIndex = {}
    for _, recs in pairs(CW.RecipeData or {}) do
        for id in pairs(recs) do
            local n = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
            if n and not nameIndex[n] then nameIndex[n] = id end
        end
    end
    return nameIndex
end

----------------------------------------------------------------------
-- QuestieDB (optional): vendors, drops and quest rewards of a recipe item, read from its public API
----------------------------------------------------------------------
-- LibQuestieDB is the database of the Questie addon (Forever build, corrections applied). Read-only, nothing is
-- copied into our data. Trainers are NOT in it (no trainer -> spell link, requirement or fee): those stay recorded in game.
local QCONTRACT = 2 -- oldest consumer contract the code below is written for
local QMAX = { vendor = 4, drop = 4, quest = 3 }
local qcache = {}

local function questie()
    local db = _G.LibQuestieDB
    if type(db) ~= "table" or type(db.RequireContract) ~= "function" then return nil end
    local ok, fits = pcall(db.RequireContract, QCONTRACT)
    if ok and fits and type(db.Npc) == "table" and type(db.Item) == "table" then return db end
end
function S.HasQuestie() return questie() ~= nil end

local function playerSide()
    local f = UnitFactionGroup and UnitFactionGroup("player")
    return f == "Alliance" and "A" or f == "Horde" and "H" or nil
end

--- { npc, map, x, y, zone } of a Questie NPC: its usual zone, the spawn nearest the centre of its spawns.
-- Questie keeps its area-id -> map tables as Lua source text inside ZoneDB.private (read like Crafter's Journal does).
local zoneTabs
local function luaTable(source)
    local chunk = type(source) == "string" and loadstring and loadstring(source)
    if not chunk then return nil end
    if setfenv then setfenv(chunk, {}) end
    local ok, v = pcall(chunk)
    return ok and type(v) == "table" and v or nil
end
--- uiMapID for a Questie area id (a subzone falls back to its parent zone), or nil.
local function mapOfArea(db, area)
    if not zoneTabs then -- retried while the support data is not there yet (Questie may finish loading later)
        local zdb = type(db.Support) == "table" and type(db.Support.Get) == "function" and db.Support.Get("ZoneDB")
        local p = type(zdb) == "table" and zdb.private
        if type(p) == "table" then
            local a, par = luaTable(p.areaIdToUiMapId), luaTable(p.subZoneToParentZone)
            if a and par then
                zoneTabs = { a = a, par = par, ao = luaTable(p.areaIdToUiMapIdOverride) or {}, po = luaTable(p.subZoneToParentZoneOverride) or {} }
            end
        end
    end
    local z = zoneTabs
    if not z then return nil end
    local map = z.ao[area] or z.a[area]
    local parent = not map and (z.po[area] or z.par[area])
    map = map or (parent and (z.ao[parent] or z.a[parent]))
    return type(map) == "number" and map or nil
end

local npcCache = {}
local function questieNpc(db, id)
    local hit = npcCache[id]
    if hit == nil then
        hit = S.QuestieNpcRaw(db, id) or false
        npcCache[id] = hit
    end
    if not hit then return nil end
    local copy = {} -- callers add fields (kind, cost): never hand out the cached table
    for k, v in pairs(hit) do copy[k] = v end
    return copy
end

--- Where an NPC is, from Questie: { npc, id, map, x, y, zone } or nil (no Questie, unknown, or the other faction's NPC).
function S.NpcPlace(id)
    local db = questie()
    return db and questieNpc(db, id) or nil
end

function S.QuestieNpcRaw(db, id)
    local v = db.Npc.GetAll(id, { "name", "spawns", "zoneID", "friendlyToFaction" })
    if type(v) ~= "table" or type(v[1]) ~= "string" then return nil end
    local side = playerSide()
    if side and (v[4] == "A" or v[4] == "H") and v[4] ~= side then return nil end -- the other faction's NPC
    local e = { npc = v[1], id = id, origin = "questie" }
    local spawns, home = v[2], v[3]
    local area = type(spawns) == "table" and (type(spawns[home]) == "table" and home or next(spawns)) or home
    if area then
        e.map = mapOfArea(db, area)
        if C_Map and C_Map.GetAreaInfo then -- name for display when no map is known (dungeons)
            local ok, name = pcall(C_Map.GetAreaInfo, area)
            if ok and name then e.zone = name end
        end
        if not e.map and e.zone then e.map = S.ResolveZone(e.zone) end
    end
    local list = type(spawns) == "table" and type(area) == "number" and spawns[area]
    if type(list) == "table" and #list > 0 then
        local sx, sy, n = 0, 0, 0
        for _, xy in ipairs(list) do
            if tonumber(xy[1]) and tonumber(xy[2]) then sx, sy, n = sx + xy[1], sy + xy[2], n + 1 end
        end
        local best, bd
        for _, xy in ipairs(list) do
            if tonumber(xy[1]) and tonumber(xy[2]) then
                local d = (xy[1] - sx / n) ^ 2 + (xy[2] - sy / n) ^ 2
                if not bd or d < bd then best, bd = xy, d end
            end
        end
        if best and e.map then e.x, e.y = math.floor(best[1] * 10 + 0.5) / 10, math.floor(best[2] * 10 + 0.5) / 10 end
    end
    return e
end

--- /tw questie [npcID]: what Questie says about an NPC (default: your target) and how the map is resolved (debugging).
function S.QuestieReport(say, npcID)
    local db = questie()
    say("QuestieDB: " .. tostring(db ~= nil) .. (db and (" contract " .. tostring(db.contractVersion)) or ""))
    if not db then return end
    local zdb = type(db.Support) == "table" and type(db.Support.Get) == "function" and db.Support.Get("ZoneDB")
    local p = type(zdb) == "table" and zdb.private
    say(format("ZoneDB=%s private=%s areaIdToUiMapId=%s subZoneToParentZone=%s", tostring(type(zdb)), tostring(type(p)),
        tostring(type(p) == "table" and type(p.areaIdToUiMapId)), tostring(type(p) == "table" and type(p.subZoneToParentZone))))
    if npcID == "all" then -- every shipped trainer: how many Questie places on a map, and why the others fail
        local ok, bad, shown, other = 0, 0, 0, 0
        local side = playerSide()
        for id, npc in pairs(CW.TrainerData and CW.TrainerData.npcs or {}) do
            local e = S.QuestieNpcRaw(db, id)
            local fr = db.Npc.GetAll(id, { "friendlyToFaction" })
            if e and e.map and e.x then ok = ok + 1
            elseif not e and side and fr and (fr[1] == "A" or fr[1] == "H") and fr[1] ~= side then other = other + 1 -- left out on purpose
            elseif e or db.Npc.Exists(id) then
                bad = bad + 1
                if shown < 8 then
                    shown = shown + 1
                    local v = db.Npc.GetAll(id, { "spawns", "zoneID" }) or {}
                    local areas = {}
                    if type(v[1]) == "table" then for a, l in pairs(v[1]) do local f = type(l) == "table" and l[1]; areas[#areas + 1] = format("%s(%s):%s first=%s", tostring(a), type(l) == "table" and #l or "?", tostring(mapOfArea(db, a)), type(f) == "table" and (tostring(f[1]) .. "/" .. tostring(f[2]) .. "/" .. type(f[1])) or tostring(f)) end end
                    say(format("no position: %d %s zoneID=%s->%s spawns=%s", id, npc[1], tostring(v[2]), tostring(v[2] and mapOfArea(db, v[2])), table.concat(areas, ",")))
                end
            end
        end
        say(format("trainers placed: %d, other faction (hidden on purpose): %d, not placed: %d", ok, other, bad))
        return
    end
    if not npcID and UnitGUID and UnitExists and UnitExists("target") then npcID = tonumber((select(6, strsplit("-", UnitGUID("target") or ""))) or "") end
    if not npcID then say("target an NPC or give its id: /tw questie <npcID>") return end
    local v = db.Npc.GetAll(npcID, { "name", "spawns", "zoneID", "friendlyToFaction" })
    if type(v) ~= "table" then say("npc " .. npcID .. ": unknown to Questie") return end
    local area = v[3]
    local spawnAreas = {}
    if type(v[2]) == "table" then for a, l in pairs(v[2]) do spawnAreas[#spawnAreas + 1] = format("%s(%d)", tostring(a), type(l) == "table" and #l or 0) end end
    say(format("npc %d %s zoneID=%s side=%s spawns=%s", npcID, tostring(v[1]), tostring(area), tostring(v[4]), table.concat(spawnAreas, ",")))
    local map = area and mapOfArea(db, area)
    say(format("map for zoneID: %s (%s)", tostring(map), tostring(map and C_Map and C_Map.GetMapInfo(map) and C_Map.GetMapInfo(map).name)))
    local e = S.QuestieNpcRaw(db, npcID)
    say(e and format("entry: map=%s x=%s y=%s zone=%s", tostring(e.map), tostring(e.x), tostring(e.y), tostring(e.zone)) or "entry: nil (other faction?)")
end

--- Every vendor of an item from Questie's own list (the shipped lists keep only a few per side, which is how a guide sent players to
--- far-away NPCs): located, the other faction's left out. { { npc, id, map, x, y, zone } }, or nil without Questie (use the shipped list).
local vendorCache = {}
local VENDORS_MAX = 300
function S.Vendors(itemID)
    local db = questie()
    if not db then return nil end
    local hit = vendorCache[itemID]
    if hit then return hit end
    local out = {}
    pcall(function()
        local v = db.Item.GetAll(itemID, { "vendors" })
        local list = type(v) == "table" and type(v[1]) == "table" and v[1] or {}
        for _, id in ipairs(list) do
            if #out >= VENDORS_MAX then break end
            local e = questieNpc(db, id)
            if e and e.map and e.x and e.y then e.kind = "vendor"; out[#out + 1] = e end
        end
    end)
    vendorCache[itemID] = out
    return out
end

--- The mailboxes of the game (Data/Mailboxes.lua, from Questie's objects) as places: { { npc = "Mailbox", kind = "mailbox", map, x, y } }.
local mailboxes
function S.Mailboxes()
    if not mailboxes then
        mailboxes = {}
        for _, m in ipairs(CW.Mailboxes or {}) do
            mailboxes[#mailboxes + 1] = { npc = L["Mailbox"], kind = "mailbox", map = m[1], x = m[2], y = m[3] }
        end
    end
    return mailboxes
end

--- Straight-line yards from the player to each place of `places` (same continent), an array aligned with it: nil where the client
--- cannot say (another continent, no conversion). Uses the Navigation module's map -> world conversion.
function S.Distances(places)
    local N = CW.Modules and CW.Modules.Get and CW.Modules.Get("Navigation")
    if not (N and N.Place and N.PlayerPlace) then return nil end
    local me = N.PlayerPlace()
    if not me then return nil end
    local out = {}
    for i, p in ipairs(places or {}) do
        local pl = p.map and p.x and N.Place(p.map, p.x / 100, p.y / 100)
        if pl and pl.cont == me.cont then
            local dx, dy = me.x - pl.x, me.y - pl.y
            out[i] = (dx * dx + dy * dy) ^ 0.5
        end
    end
    return out
end

--- Sources of recipe item `itemID` from Questie: { { kind = "vendor"|"drop"|"quest", npc, zone, map, x, y, cost } }.
function S.QuestieItem(itemID)
    local hit = qcache[itemID]
    if hit then return hit end
    local out = {}
    local db = questie()
    if db then
        pcall(function()
            local v = db.Item.GetAll(itemID, { "vendors", "npcDrops", "questRewards" })
            if type(v) ~= "table" then return end
            local info = CW.RecipeItems and CW.RecipeItems[itemID]
            local function each(list, kind, fn)
                local n = 0
                for _, id in ipairs(type(list) == "table" and list or {}) do
                    if n >= QMAX[kind] then break end
                    local e = fn(id)
                    if e then e.kind, e.questie = kind, true; out[#out + 1] = e; n = n + 1 end
                end
            end
            each(v[1], "vendor", function(id)
                local e = questieNpc(db, id)
                if e and info and info.buy and info.buy > 0 then e.cost = info.buy end
                return e
            end)
            each(v[2], "drop", function(id) return questieNpc(db, id) end)
            each(v[3], "quest", function(qid)
                local q = db.Quest and db.Quest.GetAll and db.Quest.GetAll(qid, { "name", "startedBy" })
                if type(q) ~= "table" or type(q[1]) ~= "string" then return nil end
                local starter = type(q[2]) == "table" and type(q[2][1]) == "table" and q[2][1][1]
                local e = starter and questieNpc(db, starter) or {}
                e.npc = e.npc and format("%s (%s)", q[1], e.npc) or q[1]
                return e
            end)
        end)
    end
    if db then qcache[itemID] = out end -- not cached without Questie: it may load later
    return out
end

----------------------------------------------------------------------
-- Trainers: shipped base (Data/Trainers.lua, Classic values) + what the player's own trainer visits taught
----------------------------------------------------------------------
--- { req, fee, npcs = { npc ids }, live = true when a visit confirmed it } for a recipe spell, or nil.
--- A visit (Forever's own numbers) wins over the shipped Classic ones.
function S.TrainerInfo(spellID)
    local db = store()
    local live = db and db.trainerLive and db.trainerLive[spellID]
    local base = CW.TrainerData and CW.TrainerData.spells[spellID]
    if not (live or base) then return nil end
    local npcs = base and CW.TrainerData.groups[base[3]] or {}
    return { req = live and live.req or base and base[1], fee = live and live.fee or base and base[2], npcs = npcs, live = live and true or false }
end

-- An entry without a position (typed or imported by name, or an NPC the shipped base does not know) gets one from
-- Questie by the NPC's name. The first lookup makes Questie index every NPC name (once, a short pause).
local byName = {}
local function locate(e)
    if e.x or not e.npc or e.kind == "quest" then return e end
    local hit
    if e.id then -- shipped entries carry the NPC id: exact, and in the client's language
        local db = questie()
        hit = db and questieNpc(db, e.id) or nil
        if hit and not hit.x then hit = nil end
    end
    local byId = hit ~= nil
    if not hit then hit = byName[e.npc] end
    if hit == nil then
        hit = false
        local db = questie()
        if db and type(db.Npc.IdsByName) == "function" then
            local ok, ids = pcall(db.Npc.IdsByName, e.npc)
            for _, id in ipairs(ok and type(ids) == "table" and ids or {}) do
                local q = questieNpc(db, id)
                if q and q.x then hit = q; break end
            end
        end
        byName[e.npc] = hit
    end
    if not hit then return e end
    local copy = {} -- never edit the saved entry
    for k, v in pairs(e) do copy[k] = v end
    copy.map, copy.x, copy.y, copy.zone = hit.map, hit.x, hit.y, hit.zone
    if byId then copy.npc = hit.npc end
    return copy
end

----------------------------------------------------------------------
-- Forever's own trainers: found in QuestieDB, matched to recipes by profession and rank
----------------------------------------------------------------------
-- The shipped base is Classic: it does not know the NPCs Forever added (Master Mycologist Shurome...). They are NPCs
-- with a high id, the trainer flag and a title like "Master Alchemist". A Forever trainer teaches what the Classic
-- trainers of the same profession and title teach.
-- shortcut: id cut-off and English title words (read from Questie's raw data); a title of another form is missed.
local FOREVER_MIN_NPC = 240000
local PROF_WORDS = {
    [164] = { "Blacksmith", "Armorsmith", "Weaponsmith", "Armor Crafter", "Weapon Crafter" },
    [165] = { "Leatherworker", "Leatherworking", "Leathercrafter" },
    [171] = { "Alchemist", "Alchemy" }, [185] = { "Cook", "Cooking" }, [186] = { "Miner", "Mining" },
    [197] = { "Tailor" }, [202] = { "Engineer" }, [333] = { "Enchanter" },
    [129] = { "First Aid", "Physician", "Surgeon" },
}
local function titleRank(title)
    if title:find("Journeyman") then return 2 elseif title:find("Expert") then return 3
    elseif title:find("Artisan") or title:find("Master") then return 4 end
    return 1
end
local function titleLine(title)
    for line, words in pairs(PROF_WORDS) do
        for _, w in ipairs(words) do if title:find(w, 1, true) then return line end end
    end
end

local forever = { list = {}, scanned = false, started = false }
--- Background scan (a few thousand ids per frame): fills forever.list with { id, line, rank }.
local function scanForever()
    if forever.started then return end
    local db = questie()
    if not (db and type(db.Npc.GetAllIds) == "function" and C_Timer and C_Timer.After) then return end
    forever.started = true
    local ok, ids = pcall(db.Npc.GetAllIds)
    if not ok or type(ids) ~= "table" then return end
    local flag = (db.Enum and db.Enum.npcFlags and db.Enum.npcFlags.TRAINER) or 16
    local i, n = 1, #ids
    local function step()
        local last = math.min(n, i + 1999)
        for k = i, last do
            local id = ids[k]
            if type(id) == "number" and id >= FOREVER_MIN_NPC then
                local flags = db.Npc.npcFlags(id)
                if type(flags) == "number" and bit and bit.band(flags, flag) ~= 0 then
                    local raw = db.Npc.GetRaw and db.Npc.GetRaw(id, "subName")
                    local title = type(raw) == "string" and raw or db.Npc.subName(id)
                    local line = type(title) == "string" and titleLine(title)
                    if line then forever.list[#forever.list + 1] = { id = id, line = line, rank = titleRank(title) } end
                end
            end
        end
        i = last + 1
        if i <= n then
            C_Timer.After(0, step)
        else
            forever.scanned = true
            npcCache = {}
            if CW.MainFrame and CW.MainFrame.Refresh then pcall(CW.MainFrame.Refresh, CW.MainFrame) end
        end
    end
    pcall(step)
end
function S.ForeverTrainers() scanForever(); return forever.list end

local shippedClass
--- { [npc id] = { line, rank } } of the shipped trainers, from their title and the recipes they teach.
local function classesOfShipped()
    if shippedClass then return shippedClass end
    shippedClass = {}
    local td = CW.TrainerData
    if not td then return shippedClass end
    for spellID, v in pairs(td.spells) do
        local d = CW.Recipes.Data(spellID)
        for _, npcID in ipairs(td.groups[v[3]] or {}) do
            local npc = td.npcs[npcID]
            if d and npc and npc[2] ~= "" and not shippedClass[npcID] then shippedClass[npcID] = { line = d.line, rank = titleRank(npc[2]) } end
        end
    end
    return shippedClass
end

--- Forever trainers that teach `spellID`: same profession, and a rank among the shipped trainers' ranks of that recipe;
--- without shipped data (a recipe new in Forever) the rank is guessed from where the recipe turns yellow.
local function foreverTrainersFor(spellID, info)
    local list = S.ForeverTrainers()
    if #list == 0 then return {} end
    local d = CW.Recipes.Data(spellID)
    if not d then return {} end
    local ranks = {}
    if info then
        local cls = classesOfShipped()
        for _, npcID in ipairs(info.npcs) do if cls[npcID] then ranks[cls[npcID].rank] = true end end
    else
        local need = d.low < 75 and 1 or d.low < 150 and 2 or d.low < 225 and 3 or 4
        for r = need, 4 do ranks[r] = true end
    end
    local out = {}
    for _, f in ipairs(list) do if f.line == d.line and ranks[f.rank] then out[#out + 1] = f.id end end
    return out
end

local MAX_TRAINERS = 4
--- Trainer sources of a recipe spell: shipped NPCs plus Forever's own, placed with Questie when it is installed.
local function trainerEntries(spellID)
    local info = S.TrainerInfo(spellID)
    local out = {}
    if not CW.TrainerData then return out end
    local ids = {} -- Forever's own first: the shipped ones are Classic and the list is short
    local d = CW.Recipes.Data(spellID)
    if info or (d and not d.ri) then
        for _, id in ipairs(foreverTrainersFor(spellID, info)) do ids[#ids + 1] = id end
    end
    for _, id in ipairs(info and info.npcs or {}) do ids[#ids + 1] = id end
    local qdb = questie()
    local located, rest = {}, {}
    for _, id in ipairs(ids) do
        local npc = CW.TrainerData.npcs[id]
        local e = qdb and questieNpc(qdb, id)
        if e then
            located[#located + 1] = { kind = "trainer", npc = e.npc, id = e.id, zone = e.zone, map = e.map, x = e.x, y = e.y, cost = info and info.fee, questie = true }
        elseif not qdb and npc then
            rest[#rest + 1] = { kind = "trainer", npc = npc[1], cost = info and info.fee }
        end
    end
    for _, e in ipairs(located) do if #out < MAX_TRAINERS then out[#out + 1] = e end end
    for _, e in ipairs(rest) do if #out < MAX_TRAINERS then out[#out + 1] = e end end
    return out
end

----------------------------------------------------------------------
-- Reading
----------------------------------------------------------------------
--- Known sources of a recipe spell: its trainers plus vendors/drops of its recipe items. Entries shipped in
--- Data/RecipeSources.lua (CW.RecipeSourcesSeed) come first, then the ones remembered or entered in-game.
function S.For(spellID)
    local db = store()
    local out = {}
    local seed = CW.RecipeSourcesSeed
    local d = CW.Recipes.Data(spellID)
    -- Same NPC already listed (shipped, saved in game, Questie): list it once, keep what each knows. Same id counts as the same NPC
    -- even if the shipped name is in another language; same name counts when the places do not contradict each other.
    local function merge(new)
        for i, e in ipairs(out) do
            local same = e.kind == new.kind and ((e.id and e.id == new.id)
                or (e.npc == new.npc and (not e.map or not new.map or e.map == new.map)))
            if same then
                local coords = not e.x and new.x
                local verify = new.confirmed and not e.confirmed
                if coords or verify then
                    local copy = {} -- never edit the saved entry
                    for k, v in pairs(e) do copy[k] = v end
                    if coords then
                        copy.map, copy.x, copy.y, copy.zone = new.map, new.x, new.y, new.zone
                        if e.id and e.id == new.id then copy.npc = new.npc end -- the client's own language
                    end
                    if verify then copy.confirmed = true end
                    out[i] = copy
                end
                return
            end
        end
        out[#out + 1] = new
    end
    local function add(list) for _, e in ipairs(list or {}) do merge(e) end end
    if seed then add(seed.spell and seed.spell[spellID]) end
    if db then add(db.spell[spellID]) end
    for _, t in ipairs(trainerEntries(spellID)) do merge(t) end
    for _, itemID in ipairs(d and d.ri or {}) do
        if seed then add(seed.item and seed.item[itemID]) end
        if db then add(db.item[itemID]) end
        for _, q in ipairs(S.QuestieItem(itemID)) do merge(q) end -- after what was seen in game, no NPC twice
    end
    for i, e in ipairs(out) do out[i] = locate(e) end
    return out
end

--- Where an entry for `spellID` is stored: ("item", first recipe item) for vendors/drops, ("spell", spellID) for trainers.
function S.Bucket(spellID, kind)
    if kind == "trainer" then return "spell", spellID end
    local d = CW.Recipes.Data(spellID)
    return "item", d and d.ri and d.ri[1]
end

----------------------------------------------------------------------
-- Manual entry, export, import (admin view)
----------------------------------------------------------------------
local zoneIndex
--- uiMapID of a zone by its (localised) name, or nil.
function S.ResolveZone(name)
    if not name or name == "" or not (C_Map and C_Map.GetMapInfo) then return nil end
    if not zoneIndex then
        zoneIndex = {}
        for id = 1, 2500 do
            local ok, info = pcall(C_Map.GetMapInfo, id)
            if ok and info and info.name and not zoneIndex[info.name:lower()] then zoneIndex[info.name:lower()] = id end
        end
    end
    return zoneIndex[name:lower()]
end

--- Save an entry typed by hand: { kind, npc, zone, x, y, cost (copper) }. Returns true when stored.
function S.AddManual(spellID, e)
    local bucket, key = S.Bucket(spellID, e.kind)
    if not key or not e.npc or e.npc == "" then return false end
    local entry = { kind = e.kind, npc = e.npc, zone = e.zone ~= "" and e.zone or nil, x = e.x, y = e.y,
                    cost = e.cost and e.cost > 0 and e.cost or nil, manual = true }
    entry.map = e.map or S.ResolveZone(e.zone)
    local list = store()[bucket][key]
    if list then -- replace a previous manual entry for the same NPC
        for i = #list, 1, -1 do if list[i].manual and list[i].npc == entry.npc and list[i].kind == entry.kind then table.remove(list, i) end end
    end
    entry.origin = "manual"
    return S.Record(bucket, key, entry)
end

--- Remove the entries entered by hand (or remembered) for a recipe; shipped seed entries are untouched.
function S.ClearLocal(spellID)
    local db = store()
    if not db then return end
    db.spell[spellID] = nil
    local d = CW.Recipes.Data(spellID)
    for _, itemID in ipairs(d and d.ri or {}) do db.item[itemID] = nil end
end

local function serialize(entry)
    local keys = { "kind", "npc", "id", "obj", "zone", "map", "x", "y", "cost", "confirmed", "origin", "build", "at" }
    local parts = {}
    for _, k in ipairs(keys) do
        local v = entry[k]
        if v ~= nil then parts[#parts + 1] = format(type(v) == "string" and "%s = %q" or "%s = %s", k, type(v) == "string" and v or tostring(v)) end
    end
    return "{ " .. table.concat(parts, ", ") .. " }"
end

--- Lua source of Data/RecipeSources.lua: shipped seed + everything stored in-game (no duplicates).
function S.Export()
    local merged = { item = {}, spell = {} }
    local function put(bucket, t)
        for key, list in pairs(t or {}) do
            for _, e in ipairs(list) do
                local dst = merged[bucket][key] or {}
                merged[bucket][key] = dst
                local dup = false
                for _, x in ipairs(dst) do if x.kind == e.kind and x.npc == e.npc and x.map == e.map then dup = true end end
                if not dup then dst[#dst + 1] = e end
            end
        end
    end
    local seed, db = CW.RecipeSourcesSeed, store()
    if seed then put("item", seed.item); put("spell", seed.spell) end
    if db then put("item", db.item); put("spell", db.spell) end
    local out = { "-- Recipe sources (NPC / zone / coordinates), entered with /tw admin. Do not edit by hand.",
                  "local ADDON_NAME, CW = ...", "", "CW.RecipeSourcesSeed = {" }
    for _, bucket in ipairs({ "item", "spell" }) do
        out[#out + 1] = "    " .. bucket .. " = {"
        local keys = {}
        for k in pairs(merged[bucket]) do keys[#keys + 1] = k end
        table.sort(keys)
        for _, k in ipairs(keys) do
            out[#out + 1] = format("        [%d] = {", k)
            for _, e in ipairs(merged[bucket][k]) do out[#out + 1] = "            " .. serialize(e) .. "," end
            out[#out + 1] = "        },"
        end
        out[#out + 1] = "    },"
    end
    out[#out + 1] = "}"
    return table.concat(out, "\n") .. "\n"
end

--- Merge exported text into the stored sources (the text is run with an empty environment). Returns the count.
function S.Import(text)
    local chunk = loadstring and loadstring(text or "")
    if not chunk then return 0 end
    if setfenv then setfenv(chunk, {}) end
    local tmp = {}
    if not pcall(chunk, "TemperedWorks", tmp) or type(tmp.RecipeSourcesSeed) ~= "table" then return 0 end
    local n = 0
    for _, bucket in ipairs({ "item", "spell" }) do
        for key, list in pairs(tmp.RecipeSourcesSeed[bucket] or {}) do
            for _, e in ipairs(list) do
                if type(e) == "table" and e.kind and tonumber(key) then
                    e.manual = true
                    e.origin = e.origin or "import" -- not seen in game: stays unconfirmed
                    if S.Record(bucket, tonumber(key), e) then n = n + 1 end
                end
            end
        end
    end
    return n
end

--- Recipes of the static data with no known source yet: { { spell, line, item, kind } }.
function S.Missing(lineFilter)
    local out = {}
    for line, recs in pairs(CW.RecipeData or {}) do
        if not lineFilter or lineFilter == line then
            for id, d in pairs(recs) do
                if #S.For(id) == 0 then out[#out + 1] = { spell = id, line = line, item = d.ri and d.ri[1], kind = d.ri and "item" or "trainer" } end
            end
        end
    end
    return out
end

local KIND_LABEL = { vendor = L["Vendor"], trainer = L["Trainer NPC"], drop = L["Drop"], quest = L["Quest reward"] }

local function zoneName(map)
    local info = map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and info.name
end

--- Localized part of a multi-entrance dungeon ("Stratholme (Undead side)") for a source: by creature id when known, else by the zone
--- string of the entry resolved with the boss name (RecipeSources only says "Stratholme"). nil outside such dungeons / without a part.
function S.DungeonPart(e)
    local D = CW.Dungeons
    if not (D and e) then return nil end
    if e.id then
        local inst, pk = D.PartOfNpc(e.id)
        if inst and pk then return D.Label(inst, pk) end
    end
    if e.zone then
        local r = D.ResolveName(e.zone, e.npc)
        if r and r.partKey and not r.conflict then return D.Label(r.instId, r.partKey) end
    end
end

--- "Name  -  Zone (x, y)  -  12g" (no kind prefix: the lists are grouped by kind).
function S.Describe(e)
    local parts = { e.npc or "?" }
    local zone = S.DungeonPart(e) or zoneName(e.map) or e.zone
    if zone then
        parts[#parts + 1] = e.x and format("%s (%.1f, %.1f)", zone, e.x, e.y) or zone
    end
    if e.cost and e.cost > 0 then parts[#parts + 1] = CW.MaterialsPanel and CW.MaterialsPanel.Money(e.cost) or tostring(e.cost) end
    return table.concat(parts, "  -  ")
end

--- Display line with the kind: "Vendor: Name  -  Zone (x, y)  -  12g".
--- "verified" (seen in game, or confirmed in the Data Hub), "unconfirmed" (shipped / Questie / typed by hand: not checked), or nil
--- when the entry says nothing (older saved entries, the shipped Classic trainers).
function S.Verification(e)
    if e.confirmed then return "verified" end
    if e.origin then return "unconfirmed" end
end

function S.Line(e)
    return format("%s: %s", KIND_LABEL[e.kind] or e.kind, S.Describe(e))
end

--- Mark a source on the world map: Shortest Path Forever's route when it is loaded, else TomTom, else the built-in user waypoint.
function S.SetWaypoint(e)
    if not (e and e.map and e.x) then return false end
    if CW.Travel and CW.Travel.Navigate(e, e.npc) then return true end
    if TomTom and TomTom.AddWaypoint then
        TomTom:AddWaypoint(e.map, e.x / 100, e.y / 100, { title = e.npc })
        return true
    end
    if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
        local ok = pcall(function()
            C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(e.map, e.x / 100, e.y / 100))
            if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
        end)
        return ok
    end
    return false
end

--- /tw sources: what is remembered, and which APIs the client offers (to verify them in-game).
function S.Report(say, spellID)
    local seed = CW.RecipeSourcesSeed
    local function count(t) local c = 0; for _ in pairs(t or {}) do c = c + 1 end; return c end
    say(format("shipped seed (Data/RecipeSources.lua): %s, %d item keys, %d spell keys", seed and "loaded" or "NOT LOADED",
        count(seed and seed.item), count(seed and seed.spell)))
    if spellID then -- /tw sources <recipe spell id>: what the addon finds for one recipe
        local d = CW.Recipes.Data(spellID)
        local ri = d and d.ri or {}
        say(format("recipe %d: static data %s, recipe items: %s", spellID, d and "yes" or "NO", #ri > 0 and table.concat(ri, ",") or "none"))
        for _, i in ipairs(ri) do say(format("  seed.item[%d]: %d entries", i, seed and seed.item and seed.item[i] and #seed.item[i] or 0)) end
        local found = S.For(spellID)
        say(format("  Sources.For -> %d entries", #found))
        for _, e in ipairs(found) do say("   " .. S.Line(e)) end
    end
    local db = store()
    local n = 0
    for bucket, t in pairs(db and { item = db.item, spell = db.spell } or {}) do
        for key, list in pairs(t) do
            for _, e in ipairs(list) do
                n = n + 1
                say(format("%s %s: %s", bucket, tostring(key), S.Line(e)))
            end
        end
    end
    say(format("%d sources remembered", n))
    say("QuestieDB: " .. tostring(S.HasQuestie()))
    say(format("API: merchant=%s loot=%s trainer=%s waypoint=%s", tostring(GetMerchantNumItems ~= nil),
        tostring(GetNumLootItems ~= nil), tostring(trainerApi("GetNumTrainerServices") ~= nil),
        tostring(C_Map and C_Map.SetUserWaypoint ~= nil)))
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
function S.Setup()
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "MERCHANT_SHOW", "TRAINER_SHOW", "LOOT_OPENED" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function(_, event)
        if not CW.db then return end
        local ok, added = pcall(function()
            if event == "MERCHANT_SHOW" then return S.ScanMerchant()
            elseif event == "TRAINER_SHOW" then return S.ScanTrainer()
            elseif event == "LOOT_OPENED" then return S.ScanLoot() end
        end)
        if ok and added and added > 0 then CW.MainFrame:Refresh() end
    end)
end
