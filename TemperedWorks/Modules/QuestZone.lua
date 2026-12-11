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
                    done = isComplete == 1, watched = order[i] ~= nil, order = order[i] }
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
                    done = ql.IsComplete and ql.IsComplete(info.questID) or false, watched = order[info.questID] ~= nil, order = order[info.questID] }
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
    return link and box and ChatEdit_InsertLink and ChatEdit_InsertLink(link) or false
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
