local ADDON_NAME, CW = ...
local L = CW.L

-- Guide: where to go next. Part 1 = leveling by zone (level bands, faction-aware). When Questie is installed its quest
-- database adds, per zone, how many quests are available now, coming up soon, in your log, or done.
local format = string.format

local G = CW.Modules.Register("Guide", {
    category = "advisor", order = 3,
    title = L["Guide"],
    desc = L["Leveling guide by zone: where to go for your level, with quest counts from Questie when it is installed."],
    icon = "pin",
    defaults = { ahead = 5, showAll = false },
    options = {
        { key = "ahead", group = L["Questie"], type = "number", min = 1, max = 15, step = 1, label = L["Upcoming quests: levels ahead"],
          hint = L["A quest counts as upcoming when it needs at most this many levels more than you have."] },
        { key = "showAll", group = L["Questie"], type = "check", label = L["Show zones outside my level"],
          hint = L["Quests tab of the Advisor's Leveling tab: also list the zones of the rest of the world, to follow your progress there."] },
    },
})

-- uiMapID (localized name at runtime), AreaTable id (Questie's zone key), level band, faction (A / H / nil = both).
-- Best-effort recommended bands for Classic: edit freely.
-- Forever's own zones carry no level band (min nil): it is read from Questie's quests when available.
local function z(key, map, area, min, max, faction) return { key = key, map = map, area = area, min = min, max = max, faction = faction, en = key, forever = min == nil } end
G.ZONES = {
    z("Elwynn Forest", 1429, 12, 1, 10, "A"), z("Dun Morogh", 1426, 1, 1, 10, "A"), z("Teldrassil", 1438, 141, 1, 10, "A"),
    z("Durotar", 1411, 14, 1, 10, "H"), z("Mulgore", 1412, 215, 1, 10, "H"), z("Tirisfal Glades", 1420, 85, 1, 10, "H"),
    z("Westfall", 1436, 40, 10, 20, "A"), z("Loch Modan", 1432, 38, 10, 20, "A"), z("Darkshore", 1439, 148, 10, 20, "A"),
    z("Silverpine Forest", 1421, 130, 10, 20, "H"), z("The Barrens", 1413, 17, 10, 25),
    z("Redridge Mountains", 1433, 44, 15, 25, "A"), z("Stonetalon Mountains", 1442, 406, 15, 27),
    z("Ashenvale", 1440, 331, 18, 30), z("Duskwood", 1431, 10, 18, 30, "A"), z("Wetlands", 1437, 11, 20, 30, "A"),
    z("Hillsbrad Foothills", 1424, 267, 20, 30), z("Thousand Needles", 1441, 400, 25, 35),
    z("Alterac Mountains", 1416, 36, 30, 40), z("Arathi Highlands", 1417, 45, 30, 40), z("Desolace", 1443, 405, 30, 40),
    z("Stranglethorn Vale", 1434, 33, 30, 45), z("Dustwallow Marsh", 1445, 15, 35, 45), z("Badlands", 1418, 3, 35, 45),
    z("Swamp of Sorrows", 1435, 8, 35, 45), z("The Hinterlands", 1425, 47, 40, 50), z("Tanaris", 1446, 440, 40, 50),
    z("Feralas", 1444, 357, 40, 50), z("Searing Gorge", 1427, 51, 43, 50), z("Azshara", 1447, 16, 45, 55),
    z("Blasted Lands", 1419, 4, 45, 55), z("Un'Goro Crater", 1449, 490, 48, 55), z("Felwood", 1448, 361, 48, 55),
    z("Burning Steppes", 1428, 46, 50, 58), z("Western Plaguelands", 1422, 28, 51, 58), z("Winterspring", 1452, 618, 53, 60),
    z("Eastern Plaguelands", 1423, 139, 53, 60), z("Silithus", 1451, 1377, 55, 60),
    -- Forever additions (area ids from Questie's zone data)
    z("Darkspear Islands", 2524, 16606), z("Riverglades", 2548, 16591), z("Zephras Isle", 2521, 16593),
    z("Shen'dralas", 2652, 16651), z("Mount Hyjal", 2482, 616),
}

local SOON, PAST = 10, 5 -- zones listed: current band, up to SOON levels ahead, up to PAST levels behind
local RANK = { now = 1, soon = 2, past = 3, unknown = 4 }

--- Pure: zones for a level and faction ("A" / "H"), most relevant first: your band, then ahead, then just behind.
--- `band(zone)` gives min, max (Forever zones: from Questie); a zone without a band comes last, and only without Questie.
--- `all`: every zone of the faction (to follow progress outside your level), by level.
function G.Build(level, faction, band, all)
    band = band or G.Band
    local out = {}
    for i, zone in ipairs(G.ZONES) do
        if not zone.faction or zone.faction == faction then
            local min, max = band(zone)
            local state = not min and "unknown" or level > max and "past" or (level < min and "soon" or "now")
            local keep = state == "now" or (state == "soon" and min - level <= SOON) or (state == "past" and level - max <= PAST)
            -- unknown band: shown only without Questie data (with it, no quest for you there means not your zone)
            if state == "unknown" then keep = G.QuestieState() ~= "ready" end
            if all then keep = true end
            if keep then
                out[#out + 1] = { zone = zone, state = state, i = i, min = min, max = max }
            end
        end
    end
    table.sort(out, function(a, b)
        if all then
            local ma, mb = a.min or 999, b.min or 999
            if ma ~= mb then return ma < mb end
            return a.i < b.i
        end
        if a.state ~= b.state then return RANK[a.state] < RANK[b.state] end
        local ka, kb = a.state == "past" and -(a.max or 0) or a.min or 0, b.state == "past" and -(b.max or 0) or b.min or 0
        if ka ~= kb then return ka < kb end
        return a.i < b.i
    end)
    return out
end

--- Localized zone name (the client knows it from the map id).
function G.Name(zone)
    local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(zone.map)
    return info and info.name or zone.en
end

--- uiMapID of the player's zone, if it is one of the guide's.
function G.CurrentMap()
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    for _, zone in ipairs(G.ZONES) do if zone.map == map then return map end end
end

----------------------------------------------------------------------
-- Questie
----------------------------------------------------------------------
-- Questie's own modules (QuestieLoader is its global registry). Its Journey already groups every quest by zone
-- (QuestieJourney.zoneMap[areaId] = { [questId] = true }, race/class filtered), so we reuse that instead of scanning.
local function qmod(name)
    local loader = _G.QuestieLoader
    if not (loader and loader.ImportModule) then return nil end
    local ok, mod = pcall(loader.ImportModule, loader, name)
    return ok and mod or nil
end

--- "none" (no Questie / API changed), "loading" (zone data not built yet) or "ready".
function G.QuestieState()
    local DB, J, A = qmod("QuestieDB"), qmod("QuestieJourney"), qmod("ActiveQuests")
    if not (_G.Questie and Questie.db and Questie.db.char and DB and DB.IsDoable and DB.QueryQuestSingle and A and A.GetAll and J) then return "none" end
    return J.zoneMap and "ready" or "loading"
end

local cache, bands = {}, {}
--- Quest data changed (level up, quest log): lists are computed again on next request.
local zoneXP = {}
function G.Invalidate() cache = {}; zoneXP = {} end

local STATUS_RANK = { avail = 1, log = 2, ["next"] = 3, soon = 4 }

-- Prerequisite quests not completed yet (names), or nil when none: Questie's preQuestSingle (any one of them),
-- preQuestGroup (all of them) and parentQuest (must be in your log).
local function unmetPrereqs(DB, id, complete, active)
    local Q, out = DB.QueryQuestSingle, {}
    local function name(q) return Q(q, "name") or ("#" .. q) end
    local single, group, parent = Q(id, "preQuestSingle"), Q(id, "preQuestGroup"), Q(id, "parentQuest")
    if single and #single > 0 then
        local met = false
        for _, q in ipairs(single) do if complete[q] then met = true end end
        if not met then for _, q in ipairs(single) do out[#out + 1] = name(q) end end
    elseif group then
        for _, q in ipairs(group) do if not complete[q] then out[#out + 1] = name(q) end end
    end
    if parent and parent ~= 0 and not active[parent] then out[#out + 1] = name(parent) end
    return #out > 0 and out or nil
end

local function npcName(DB, ref)
    local id = ref and ref[1] and ref[1][1]
    return id and DB.QueryNPCSingle and DB.QueryNPCSingle(id, "name") or nil
end

--- Quests of a zone worth showing, best first: { id, name, level, req, status, preq, starter, finisher, group, dungeon }
--- status: "avail" (doable now), "log", "next" (waits only on other quests), "soon" (a few levels above you);
--- `done` counts the finished ones. nil unless Questie is ready.
function G.Quests(area, level, ahead)
    if G.QuestieState() ~= "ready" then return nil end
    local hit = cache[area]
    if hit ~= nil then return hit or nil end
    local ok, res = pcall(function()
        local DB, A = qmod("QuestieDB"), qmod("ActiveQuests")
        local complete, active = Questie.db.char.complete or {}, A.GetAll() or {}
        local Q = DB.QueryQuestSingle
        local out = { done = 0 }
        for id in pairs(qmod("QuestieJourney").zoneMap[area] or {}) do
            if complete[id] then
                out.done = out.done + 1
            else
                local req, status, preq = Q(id, "requiredLevel") or 0, nil, nil
                if active[id] then
                    status = "log"
                elseif DB.IsDoable(id) then -- IsDoable ignores levels: it covers race, class, prerequisites, reputation
                    status = req <= level and "avail" or (req <= level + ahead and "soon" or nil)
                elseif req <= level + ahead and not (Q(id, "requiredSkill") or Q(id, "requiredMinRep") or Q(id, "requiredMaxRep")) then
                    preq = unmetPrereqs(DB, id, complete, active)
                    status = preq and "next" or nil -- any other blocker (exclusive, spell...) leaves the quest out
                end
                if status then
                    out[#out + 1] = { id = id, name = Q(id, "name") or ("#" .. id), level = Q(id, "questLevel") or req, req = req,
                        status = status, preq = preq, starter = npcName(DB, Q(id, "startedBy")), finisher = npcName(DB, Q(id, "finishedBy")),
                        group = DB.IsGroupQuest and DB.IsGroupQuest(id) or false, dungeon = DB.IsDungeonQuest and DB.IsDungeonQuest(id) or false }
                end
            end
        end
        table.sort(out, function(a, b)
            if a.status ~= b.status then return STATUS_RANK[a.status] < STATUS_RANK[b.status] end
            if a.level ~= b.level then return a.level < b.level end
            return a.name < b.name
        end)
        return out
    end)
    cache[area] = ok and res or false
    return ok and res or nil
end

--- XP of a quest once the player's level is past it: Classic takes 20% off per level beyond 5 above the quest's level (10% left at the end).
function G.ScaleXP(base, questLevel, level)
    local d = (level or 1) - (questLevel or 1)
    if d <= 5 then return base end
    return math.floor(base * (({ [6] = 0.8, [7] = 0.6, [8] = 0.4, [9] = 0.2 })[d] or 0.1))
end

--- XP a quest gives at a level: the game's own number when it knows the quest (your log), else Questie's quest XP data (module QuestXP:
--- its own function, or its { questLevel, xp } rows scaled to your level). nil when nothing knows it.
function G.QuestXP(id, level)
    level = level or (UnitLevel and UnitLevel("player")) or 1
    local ok, v = pcall(function()
        if GetQuestLogRewardXP then
            local x = GetQuestLogRewardXP(id)
            if type(x) == "number" and x > 0 then return x end
        end
        local m = qmod("QuestXP")
        if not m then return nil end
        if m.GetQuestLogRewardXP then
            local x = m.GetQuestLogRewardXP(id, level)
            if type(x) == "number" and x > 0 then return x end
        end
        local row = m.db and m.db[id]
        if row and row[2] then return G.ScaleXP(row[2], row[1] or level, level) end
    end)
    return ok and type(v) == "number" and v or nil
end

--- What is left to earn in a zone: { xp (sum over every quest not done, taken or not), n (those quests), unknown (without XP data) }. nil unless Questie is ready.
function G.ZoneXP(area, level)
    if G.QuestieState() ~= "ready" then return nil end
    local key = area .. ":" .. level
    if zoneXP[key] ~= nil then return zoneXP[key] or nil end
    local ok, res = pcall(function()
        local complete = Questie.db.char.complete or {}
        local out = { xp = 0, n = 0, unknown = 0 }
        for id in pairs(qmod("QuestieJourney").zoneMap[area] or {}) do
            if not complete[id] then
                out.n = out.n + 1
                local x = G.QuestXP(id, level)
                if x then out.xp = out.xp + x else out.unknown = out.unknown + 1 end
            end
        end
        return out
    end)
    zoneXP[key] = ok and res or false
    return ok and res or nil
end

--- Finished quests of a zone, by level: { { id, name, level } } (read on demand, only for the zone being looked at). nil unless Questie is ready.
function G.DoneQuests(area)
    if G.QuestieState() ~= "ready" then return nil end
    local ok, res = pcall(function()
        local DB = qmod("QuestieDB")
        local complete, out = Questie.db.char.complete or {}, {}
        for id in pairs(qmod("QuestieJourney").zoneMap[area] or {}) do
            if complete[id] then out[#out + 1] = { id = id, name = DB.QueryQuestSingle(id, "name") or ("#" .. id), level = DB.QueryQuestSingle(id, "questLevel") or 0 } end
        end
        table.sort(out, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.name < b.name end)
        return out
    end)
    return ok and res or nil
end

--- { avail, soon, ["next"], log, done } for a zone; nil unless Questie is ready.
function G.Counts(area, level, ahead)
    local list = G.Quests(area, level, ahead)
    if not list then return nil end
    local c = { avail = 0, soon = 0, ["next"] = 0, log = 0, done = list.done }
    for _, q in ipairs(list) do c[q.status] = c[q.status] + 1 end
    return c
end

--- Level band of a zone: shipped, or for Forever zones the 10th-90th percentile of its quests' levels in Questie.
function G.Band(zone)
    if zone.min then return zone.min, zone.max end
    local b = bands[zone.area]
    if b == nil then
        b = false
        if G.QuestieState() == "ready" then
            local ok, r = pcall(function()
                local DB, lv = qmod("QuestieDB"), {}
                for id in pairs(qmod("QuestieJourney").zoneMap[zone.area] or {}) do lv[#lv + 1] = DB.QueryQuestSingle(id, "questLevel") or 0 end
                if #lv < 3 then return nil end
                table.sort(lv)
                return { lv[math.max(1, math.floor(#lv * 0.1))], lv[math.ceil(#lv * 0.9)] }
            end)
            b = ok and r or false
        end
        if b or G.QuestieState() == "ready" then bands[zone.area] = b end -- no Questie data yet: ask again later
    end
    if b then return b[1], b[2] end
end

----------------------------------------------------------------------
-- Events: keep the view in step
----------------------------------------------------------------------
local pending
function G:Changed()
    G.Invalidate()
    if pending then return end
    pending = true
    C_Timer.After(1, function() -- quest log events come in bursts: refresh once
        pending = false
        if CW.LevelingView and CW.LevelingView.mode == "quests" then CW.LevelingView:Dirty() end
    end)
end
for _, ev in ipairs({ "PLAYER_LEVEL_UP", "QUEST_LOG_UPDATE", "ZONE_CHANGED_NEW_AREA" }) do G:On(ev, "Changed") end

CW.Modules.RegisterCommand(G, "guide", function() CW.MainFrame:OpenGuide() end)
