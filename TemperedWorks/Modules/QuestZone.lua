local ADDON_NAME, CW = ...
local L = CW.L

-- QuestZone: quest log adapter (classic API, with the modern C_QuestLog as a fallback) and the zone rules of the quest
-- tracker module: track the quests of the current zone automatically and keep them first. "First" means first in the
-- game's own watch list, which is the order the tracker draws; nothing is reordered on screen by us.
local Q = CW.QuestTracker
local M = Q.mod
local ipairs, pairs, type, tonumber, max = ipairs, pairs, type, tonumber, math.max

local Log = {}
Q.Log = Log

----------------------------------------------------------------------
-- Pure planning (tested offline)
----------------------------------------------------------------------

--- Which quests the tracker should hold, in order.
--- entries: { key, zone, watched = bool, order = watch position or nil }; `zone` = the current zone name; `cap` = watch limit;
--- o: autoTrack, zonePriority, untrackOthers, dismissed = { [key] = true } (quests the player untracked on purpose),
--- here = { [questID] = true } quests with a point on the map the player is on (they count as the current zone too).
--- Returns the ordered list of keys.
function Q.PlanWatches(entries, zone, cap, o)
    local watched = {}
    for _, e in ipairs(entries) do if e.watched then watched[#watched + 1] = e end end
    table.sort(watched, function(a, b) return (a.order or 0) < (b.order or 0) end)
    local function inZone(e) return zone and zone ~= "" and (e.zone == zone or (o.here and e.id and o.here[e.id]) or false) end
    local list, seen = {}, {}
    local function add(e)
        if not seen[e.key] and #list < cap then seen[e.key] = true; list[#list + 1] = e.key end
    end
    local function keepOld()
        for _, e in ipairs(watched) do if not o.untrackOthers or inZone(e) then add(e) end end
    end
    local function addZone()
        if not o.autoTrack then return end
        for _, e in ipairs(entries) do
            if inZone(e) and not (o.dismissed and o.dismissed[e.key]) then add(e) end
        end
    end
    if o.zonePriority then
        for _, e in ipairs(watched) do if inZone(e) then add(e) end end
        addZone()
        keepOld()
    else
        keepOld()
        addZone()
    end
    return list
end

----------------------------------------------------------------------
-- Quest log adapter
----------------------------------------------------------------------

--- Every quest of the log (headers are zones, not entries): { idx, key, title, level, zone, done, watched, order }.
function Log.Entries()
    local c = Q.logCache -- read-only for every caller; shortcut: 15 s safety expiry in case a quest changes without its event
    if c and GetTime() - c.t < 15 then return c.list end
    local out = Log.Build()
    Q.logCache = { t = GetTime(), list = out }
    return out
end

--- XP a finished quest gives (nil if unknown). Retail-style API takes the id; the older one reads the selected log entry.
local function rewardXP(idx, id)
    if _G.C_QuestLog and C_QuestLog.GetQuestLogRewardXP and id then return C_QuestLog.GetQuestLogRewardXP(id) end
    if not GetQuestLogRewardXP then return nil end
    if _G.C_QuestLog then return GetQuestLogRewardXP(id) end
    if not (SelectQuestLogEntry and GetQuestLogSelection) then return nil end
    local old = GetQuestLogSelection()
    SelectQuestLogEntry(idx)
    local xp = GetQuestLogRewardXP()
    if old and old > 0 then SelectQuestLogEntry(old) end
    return xp
end

local TAG_DUNGEON = 81 -- Enum.QuestTag.Dungeon

--- Elite / dungeon flags of a quest from its tag: elite, dungeon (both nil when the client gives no tag).
local function tagFlags(questID)
    local ql = _G.C_QuestLog
    if not (questID and ql and ql.GetQuestTagInfo) then return nil, nil end
    local ok, info = pcall(ql.GetQuestTagInfo, questID)
    if not ok or type(info) ~= "table" then return nil, nil end
    local dungeon = info.tagID == TAG_DUNGEON or (Enum and Enum.QuestTag and info.tagID == Enum.QuestTag.Dungeon) or nil
    return (info.isElite or info.tagID == 1) and true or nil, dungeon
end

function Log.Build()
    local out, zone = {}, nil
    local ql = _G.C_QuestLog
    if GetNumQuestLogEntries and GetQuestLogTitle then
        local order = {}
        for n = 1, (GetNumQuestWatches and GetNumQuestWatches() or 0) do
            local i = GetQuestIndexForWatch and GetQuestIndexForWatch(n)
            if i then order[i] = n end
        end
        for i = 1, GetNumQuestLogEntries() do
            local title, level, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
            if isHeader then zone = title
            elseif title then
                out[#out + 1] = { idx = i, key = questID or title, id = questID or (_G.C_QuestLog and C_QuestLog.GetQuestIDForLogIndex and C_QuestLog.GetQuestIDForLogIndex(i)), title = title, level = level, zone = zone,
                    done = isComplete == 1, failed = isComplete == -1 or nil, watched = order[i] ~= nil, order = order[i] }
                out[#out].elite, out[#out].dungeon = tagFlags(out[#out].id)
                if isComplete == 1 then out[#out].xp = rewardXP(i, out[#out].id) end
            end
        end
    elseif ql and ql.GetNumQuestLogEntries and ql.GetInfo then
        local order = {}
        for n = 1, (ql.GetNumQuestWatches and ql.GetNumQuestWatches() or 0) do
            local id = ql.GetQuestIDForQuestWatchIndex and ql.GetQuestIDForQuestWatchIndex(n)
            if id then order[id] = n end
        end
        for i = 1, ql.GetNumQuestLogEntries() do
            local info = ql.GetInfo(i)
            if info and info.isHeader then zone = info.title
            elseif info and info.questID then
                out[#out + 1] = { idx = i, key = info.questID, id = info.questID, title = info.title, level = info.level, zone = zone,
                    done = ql.IsComplete and ql.IsComplete(info.questID) or false, failed = ql.IsFailed and ql.IsFailed(info.questID) or nil, watched = order[info.questID] ~= nil, order = order[info.questID] }
                out[#out].elite, out[#out].dungeon = tagFlags(info.questID)
                if out[#out].done then out[#out].xp = rewardXP(i, info.questID) end
            end
        end
    end
    return out
end

--- Quests that have a point on the map the player is on: { [questID] = true }, nil when the client gives no answer.
function Log.OnMap()
    if not (_G.C_Map and C_Map.GetBestMapForUnit and _G.C_QuestLog and C_QuestLog.GetQuestsOnMap) then return nil end
    local map = C_Map.GetBestMapForUnit("player")
    if not map then return nil end
    local ok, list = pcall(C_QuestLog.GetQuestsOnMap, map)
    if not ok or type(list) ~= "table" then return nil end
    local set = {}
    for _, q in ipairs(list) do if q.questID then set[q.questID] = true end end
    return set
end

function Log.Watch(e)
    Q.logCache = nil -- the watch list changes now, its event comes later
    if AddQuestWatch then AddQuestWatch(e.idx)
    elseif _G.C_QuestLog and C_QuestLog.AddQuestWatch then C_QuestLog.AddQuestWatch(e.id) end
end

function Log.Unwatch(e)
    Q.logCache = nil
    if RemoveQuestWatch then RemoveQuestWatch(e.idx)
    elseif _G.C_QuestLog and C_QuestLog.RemoveQuestWatch then C_QuestLog.RemoveQuestWatch(e.id) end
end

--- Places where quest `e` is worked on, as { map, x, y (percent), o = name }: Questie's objective spawns when it has them, else the
--- quest's own point on the map the player stands on (C_QuestLog.GetQuestsOnMap, fractions turned into percent).
function Log.QuestPlaces(e)
    local out = {}
    local J = e.id and CW.Modules.Get("Journal")
    if J and J.QuestSpawns then
        local ok, list = pcall(J.QuestSpawns, e.id)
        if ok and type(list) == "table" then
            for _, s in ipairs(list) do out[#out + 1] = { map = s.map, x = s.x, y = s.y, o = s.o } end
        end
    end
    if #out == 0 and e.id and _G.C_Map and C_Map.GetBestMapForUnit and _G.C_QuestLog and C_QuestLog.GetQuestsOnMap then
        local map = C_Map.GetBestMapForUnit("player")
        local ok, list = pcall(C_QuestLog.GetQuestsOnMap, map)
        if map and ok and type(list) == "table" then
            for _, q in ipairs(list) do
                if q.questID == e.id and q.x and q.y then out[#out + 1] = { map = map, x = q.x * 100, y = q.y * 100 } end
            end
        end
    end
    return out
end

--- Start Shortest Path Forever guidance to the quickest place of `places` that it can reach. SPF answers "accepted" even for a place it
--- cannot route to (instance, other continent), so each place is measured first (Travel.Warm: one estimate per frame, SPF's rule) and
--- only a measured one is sent. `done(ok, reason, secs)` once decided; reason: "spf", "place", "unreachable".
function Log.GuidePlaces(list, title, done)
    local T = CW.Travel
    if not (T and T.Available()) then return done(false, "spf") end
    local places, seen = {}, {}
    for _, p in ipairs(list) do
        local k = string.format("%s:%.1f:%.1f", tostring(p.map), p.x or 0, p.y or 0)
        if not seen[k] and #places < 12 then seen[k] = true; places[#places + 1] = p end
    end
    if #places == 0 then return done(false, "place") end
    T.Warm(places, function()
        local best = T.BestCached(places)
        if best and T.Navigate(best.place, title) then return done(true, nil, best.secs) end
        done(false, "unreachable")
    end)
end

--- Guidance to where quest `e` is worked on.
function Log.Guide(e, done) return Log.GuidePlaces(Log.QuestPlaces(e), e.title, done) end

local giverCache = {}
--- Where quest `e` starts (Questie): { npc, zone, place = { map, x, y, npc } | nil }, nil without Questie data. Cached per quest.
function Log.Giver(e)
    if not e.id then return nil end
    local c = giverCache[e.id]
    if c ~= nil then return c or nil end
    local J = CW.Modules.Get("Journal")
    if not (J and J.QuestRef and J.QuestPlace) then return nil end -- not cached: Questie may not be ready yet
    local ok, ref = pcall(J.QuestRef, e.id)
    if not (ok and ref) then giverCache[e.id] = false; return nil end
    local ok2, place = pcall(J.QuestPlace, ref, false)
    if not ok2 then place = nil end
    local zone
    if place and _G.C_Map and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(place.map)
        zone = info and info.name
    end
    c = { npc = ref.starter, zone = zone, place = place }
    giverCache[e.id] = c
    return c
end

--- Quests left to take again (abandoned after a failure), per character: { [questID] = { name, npc, zone, place, t } }.
function Log.RetakeList()
    M.cdb.retake = M.cdb.retake or {}
    return M.cdb.retake
end

--- Abandon failed quest `e` (the caller confirmed), remember where to take it again and guide there. `say(msg)` reports a failure.
function Log.Retake(e, say)
    local g = Log.Giver(e)
    Log.Abandon(e)
    Q.logCache = nil
    if e.id then
        Log.RetakeList()[e.id] = { name = e.title, npc = g and g.npc, zone = g and g.zone, place = g and g.place, t = (time or os.time)() }
    end
    if g and g.place then
        Log.GuidePlaces({ g.place }, g.npc or e.title, function(ok, why)
            if not ok and say then say(why) end
        end)
    elseif say then say("place") end
end

-- a quest taken again leaves the list
Q.Listen("QUEST_ACCEPTED", function(_, a, b)
    local id = b or a
    local r = M.cdb and M.cdb.retake
    if r and id then r[id] = nil end
end)

-- Failure notice: once per quest and character; what is already failed at the first look is only noted, not announced.
local failDirty
Q.Listen("QUEST_LOG_UPDATE", function() failDirty = true end)
M:Every(2, function()
    if not failDirty then return end
    failDirty = false
    local seen = M.cdb.seenFailed
    if not seen then seen = {}; M.cdb.seenFailed = seen end
    local first = not M.cdb.failSeeded
    local now = {}
    for _, e in ipairs(Log.Entries()) do
        if e.failed and e.id then
            now[e.id] = true
            if not seen[e.id] then
                seen[e.id] = true
                if not first and M.db.failToast and CW.Toast then
                    CW.Toast.Show({ key = "questfail-" .. e.id, title = L["Quest failed"], text = string.format(L["%s - click to take it again."], e.title), duration = 12,
                        onClick = function() if Q.List and Q.List.Retake then Q.List.Retake(e) end end })
                end
            end
        end
    end
    for id in pairs(seen) do if not now[id] then seen[id] = nil end end -- no longer failed (taken again, abandoned): can announce again
    M.cdb.failSeeded = true
end)

--- Clickable quest link ("[[level] Title]" like the game's own), or nil without an id.
function Log.Link(e)
    if not e.id then return nil end
    -- the game's own link first (exact colour, "[[level] Title]" label); the hand-made one only as a fallback
    local fn = (_G.C_QuestLog and C_QuestLog.GetQuestLink) or _G.GetQuestLink
    local ok, own = pcall(fn or error, e.id)
    if ok and type(own) == "string" and own:find("|H", 1, true) then return own end
    return string.format("|cffffff00|Hquest:%d:%d|h[%s]|h|r", e.id, e.level or 0, e.title or "?")
end

--- Put the link in the open chat edit box; false when none is open.
function Log.LinkToChat(e)
    local link = Log.Link(e)
    local box = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    -- a box that merely exists (hidden, or without the keyboard) is not "open": the shift-click then untracks instead
    if box and ((box.IsShown and not box:IsShown()) or (box.HasFocus and not box:HasFocus())) then box = nil end
    return link and box and ChatEdit_InsertLink and ChatEdit_InsertLink(link) and true or false
end

local function selectQuest(e)
    if SelectQuestLogEntry then SelectQuestLogEntry(e.idx)
    elseif _G.C_QuestLog and C_QuestLog.SetSelectedQuest then C_QuestLog.SetSelectedQuest(e.id) end
end

function Log.Share(e)
    selectQuest(e)
    if QuestLogPushQuest then QuestLogPushQuest() end
end

--- Abandon (the caller confirms first).
function Log.Abandon(e)
    selectQuest(e)
    if SetAbandonQuest then SetAbandonQuest(); if AbandonQuest then AbandonQuest() end
    elseif _G.C_QuestLog and C_QuestLog.SetAbandonQuest then C_QuestLog.SetAbandonQuest(); C_QuestLog.AbandonQuest() end
end

--- Objectives of a quest: { text, cur, max, done }.
function Log.Objectives(e)
    local out = {}
    if GetNumQuestLeaderBoards and GetQuestLogLeaderBoard then
        for j = 1, (GetNumQuestLeaderBoards(e.idx) or 0) do
            local text, _, finished = GetQuestLogLeaderBoard(j, e.idx)
            if type(text) == "string" then
                local a, b = text:match("(%d+)%s*/%s*(%d+)")
                out[#out + 1] = { text = text, cur = tonumber(a) or (finished and 1 or 0), max = tonumber(b) or 1, done = finished and true or false }
            end
        end
    elseif _G.C_QuestLog and C_QuestLog.GetQuestObjectives and e.id then
        for _, o in ipairs(C_QuestLog.GetQuestObjectives(e.id) or {}) do
            out[#out + 1] = { text = o.text or "", cur = o.numFulfilled or 0, max = max(o.numRequired or 1, 1), done = o.finished and true or false }
        end
    end
    return out
end

local function watchCap()
    return MAX_WATCHABLE_QUESTS or (Constants and Constants.QuestWatchConsts and Constants.QuestWatchConsts.MAX_QUEST_WATCHES) or 5
end

----------------------------------------------------------------------
-- Sync
----------------------------------------------------------------------
local busy, dirty
local planned = {}     -- keys we placed on the last sync
local dismissed = {}   -- shortcut: remembered until /reload only; upgrade by saving it per character

--- The player untracked this quest on purpose: the zone rules never put it back (Undismiss when they track it again).
function Log.Dismiss(e) dismissed[e.key] = true; planned[e.key] = nil end
function Log.Undismiss(e) dismissed[e.key] = nil end

--- Apply the zone rules to the game's watch list. `force` also runs when the module's zone options are all off.
function Q.Sync(force)
    local db = M.db
    if busy or not M.enabled or not db then return end
    if not (force or db.autoTrack or db.zonePriority or db.untrackOthers) then return end
    local zone = GetRealZoneText and GetRealZoneText() or ""
    if zone == "" then return end
    local entries = Log.Entries()
    local byKey = {}
    for _, e in ipairs(entries) do byKey[e.key] = e end
    -- a quest we put there that is gone now was untracked by the player: do not put it back
    for key in pairs(planned) do
        if byKey[key] and not byKey[key].watched then dismissed[key] = true end
    end
    for key in pairs(dismissed) do if not byKey[key] then dismissed[key] = nil end end
    planned = {}

    local plan = Q.PlanWatches(entries, zone, watchCap(), { autoTrack = db.autoTrack, zonePriority = db.zonePriority,
        untrackOthers = db.untrackOthers, dismissed = dismissed, here = db.useMap and Log.OnMap() or nil })
    for _, k in ipairs(plan) do planned[k] = true end

    -- Only add what is missing and remove what must go: never re-add everything "to reorder" (the game's watch order is not
    -- ours to rely on, and that loop untracked and tracked the same quests forever). Display order is the own tracker's job.
    local wanted = planned
    local adds, drops = {}, {}
    for _, k in ipairs(plan) do if not byKey[k].watched then adds[#adds + 1] = byKey[k] end end
    for _, e in ipairs(entries) do if e.watched and not wanted[e.key] then drops[#drops + 1] = e end end
    if #adds == 0 and #drops == 0 then return end

    busy = true
    local ok, err = pcall(function()
        for _, e in ipairs(drops) do Log.Unwatch(e) end
        for _, e in ipairs(adds) do Log.Watch(e) end
    end)
    busy = false
    if not ok then error(err, 0) end
end

-- Events fire in bursts: note that a sync is due, run it from the module's light ticker.
local function markDirty() dirty = true end
for _, ev in ipairs({ "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "QUEST_ACCEPTED", "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED" }) do
    Q.Listen(ev, markDirty)
end
M:Every(1.5, function()
    if dirty then dirty = false; Q.Sync() end
end)
