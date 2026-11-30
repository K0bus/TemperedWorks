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
function S.Record(bucket, key, entry)
    local db = store()
    if not db or not key or not entry.kind then return false end
    local list = db[bucket][key]
    if not list then list = {}; db[bucket][key] = list end
    for _, e in ipairs(list) do
        if e.kind == entry.kind and e.npc == entry.npc and e.map == entry.map then
            e.cost, e.x, e.y = entry.cost or e.cost, entry.x or e.x, entry.y or e.y
            return false
        end
    end
    if #list >= MAX_PER_KEY then return false end
    list[#list + 1] = entry
    return true
end

local function npcName()
    for _, u in ipairs({ "npc", "target", "questnpc" }) do
        if UnitExists and UnitExists(u) then return UnitName(u) end
    end
end

local function itemIDOf(link)
    return link and tonumber(link:match("item:(%d+)"))
end

----------------------------------------------------------------------
-- Harvesting (each handler is a no-op when the API is missing on this client)
----------------------------------------------------------------------
--- Merchant window: every recipe item on sale.
function S.ScanMerchant()
    if not (GetMerchantNumItems and GetMerchantItemLink and CW.RecipeItems) then return 0 end
    local npc = npcName()
    if not npc then return 0 end
    local map, x, y = S.Position()
    local added = 0
    for i = 1, GetMerchantNumItems() do
        local id = itemIDOf(GetMerchantItemLink(i))
        if id and CW.RecipeItems[id] then
            local _, _, price = GetMerchantItemInfo(i)
            if S.Record("item", id, { kind = "vendor", npc = npc, map = map, x = x, y = y, cost = price }) then added = added + 1 end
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
    local npc = npcName()
    if not npc then return 0 end
    local byName = S.NameIndex()
    local map, x, y = S.Position()
    local added = 0
    for i = 1, count() do
        local name = info(i)
        local id = name and byName[name]
        if id then
            local c = cost and cost(i)
            if S.Record("spell", id, { kind = "trainer", npc = npc, map = map, x = x, y = y, cost = c }) then added = added + 1 end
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
            if S.Record("item", id, { kind = "drop", npc = npc, map = map, x = x, y = y }) then added = added + 1 end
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
-- Reading
----------------------------------------------------------------------
--- Known sources of a recipe spell: its trainers plus vendors/drops of its recipe items. Entries shipped in
--- Data/RecipeSources.lua (CW.RecipeSourcesSeed) come first, then the ones remembered or entered in-game.
function S.For(spellID)
    local db = store()
    local out = {}
    local seed = CW.RecipeSourcesSeed
    local d = CW.Recipes.Data(spellID)
    local function add(list) for _, e in ipairs(list or {}) do out[#out + 1] = e end end
    if seed then add(seed.spell and seed.spell[spellID]) end
    if db then add(db.spell[spellID]) end
    for _, itemID in ipairs(d and d.ri or {}) do
        if seed then add(seed.item and seed.item[itemID]) end
        if db then add(db.item[itemID]) end
    end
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
    local keys = { "kind", "npc", "zone", "map", "x", "y", "cost" }
    local parts = {}
    for _, k in ipairs(keys) do
        local v = entry[k]
        if v ~= nil then parts[#parts + 1] = format(type(v) == "string" and "%s = %q" or "%s = %s", k, v) end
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

local KIND_LABEL = { vendor = L["Vendor"], trainer = L["Trainer NPC"], drop = L["Drop"] }

local function zoneName(map)
    local info = map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and info.name
end

--- "Name  -  Zone (x, y)  -  12g" (no kind prefix: the lists are grouped by kind).
function S.Describe(e)
    local parts = { e.npc or "?" }
    local zone = zoneName(e.map) or e.zone
    if zone then
        parts[#parts + 1] = e.x and format("%s (%.1f, %.1f)", zone, e.x, e.y) or zone
    end
    if e.cost and e.cost > 0 then parts[#parts + 1] = CW.MaterialsPanel and CW.MaterialsPanel.Money(e.cost) or tostring(e.cost) end
    return table.concat(parts, "  -  ")
end

--- Display line with the kind: "Vendor: Name  -  Zone (x, y)  -  12g".
function S.Line(e)
    return format("%s: %s", KIND_LABEL[e.kind] or e.kind, S.Describe(e))
end

--- First source with coordinates (for the waypoint button).
function S.Waypointable(spellID)
    for _, e in ipairs(S.For(spellID)) do
        if e.map and e.x then return e end
    end
end

--- Mark a source on the world map: the built-in user waypoint, or TomTom when it is loaded.
function S.SetWaypoint(e)
    if not (e and e.map and e.x) then return false end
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
function S.Report(say)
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
