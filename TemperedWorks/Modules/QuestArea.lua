local ADDON_NAME, CW = ...
local L = CW.L

-- QuestArea: shows the progress window when you enter the area of a tracked quest (the blue zone the game draws on the
-- minimap and the map), with a margin around it.
--   1. Exact: the game's own "am I inside this quest's blob" test, when the client has it (C_Minimap.IsInsideQuestBlob).
--      It only answers yes/no for where you stand, so the margin is measured from the last place it said yes (a few yards
--      outside the edge still count), plus a short delay before the area counts as left.
--   2. Otherwise: the quest's map point (C_QuestLog.GetQuestsOnMap / QuestPOIGetIconInfo) and a circle around it, the margin
--      in yards added to the circle. The real area's shape is not known there, so the circle is an estimate.
-- `/tw quests probe` says which of the two this client offers.
local Q = CW.QuestTracker
local M, Log = Q.mod, Q.Log
local ipairs, pairs, pcall, sqrt, format = ipairs, pairs, pcall, math.sqrt, string.format

local Area = {}
Q.Area = Area

local BASE_RADIUS = 60 -- yards of the estimated circle around a quest point (tier 2)

----------------------------------------------------------------------
-- Pure helpers (tested offline)
----------------------------------------------------------------------

--- Yards between two map positions (0-1 each) on a map `w` x `h` yards wide.
function Q.Distance(x1, y1, x2, y2, w, h)
    local dx, dy = (x1 - x2) * w, (y1 - y2) * h
    return sqrt(dx * dx + dy * dy)
end

--- Inside the circle of `radius` yards grown by `margin` yards.
function Q.InArea(dist, radius, margin) return dist <= radius + margin end

--- One step of the enter/leave state of a quest area. `st` = { active, t } (nil at first), `inside` = what the game says now,
--- `linger` = seconds the area still counts after you stepped out. Returns the state and whether the area was just entered.
function Q.AreaStep(st, inside, now, linger)
    st = st or { active = false, t = -1e9 }
    if inside then st.t = now end
    local eff = inside or (now - st.t) < linger
    local entered = eff and not st.active
    st.active = eff
    return st, entered
end

----------------------------------------------------------------------
-- Game data
----------------------------------------------------------------------
local function blobFn()
    local m = _G.C_Minimap
    return (m and m.IsInsideQuestBlob) or _G.IsInsideQuestBlob
end
function Area.HasBlob() return blobFn() ~= nil end

--- Where the player is on the current map: { x, y, w, h (yards), points = { [questID] = { x, y } } }; nil without map data.
function Area.Context()
    local C_Map = _G.C_Map
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local map = C_Map.GetBestMapForUnit("player")
    local pos = map and C_Map.GetPlayerMapPosition(map, "player")
    if not pos then return nil end
    local x, y = pos:GetXY()
    local w, h = 0, 0
    if C_Map.GetMapWorldSize then w, h = C_Map.GetMapWorldSize(map) end
    return { map = map, x = x, y = y, w = w or 0, h = h or 0 }
end

--- Quest points of the map, read once and only when a quest needs them (not at all while the blob test answers).
local function points(ctx)
    if not ctx.points then
        ctx.points = {}
        if C_QuestLog and C_QuestLog.GetQuestsOnMap then
            for _, q in ipairs(C_QuestLog.GetQuestsOnMap(ctx.map) or {}) do ctx.points[q.questID] = { x = q.x, y = q.y } end
        end
    end
    return ctx.points
end

--- true / false whether the player is in the quest's area, nil when this client cannot tell. Second result: which method.
local lastIn = {} -- quest id -> where the blob last said "inside" ({ map, x, y })

function Area.Inside(e, ctx, margin)
    local blob = blobFn()
    if blob and e.id then
        local ok, r = pcall(blob, e.id)
        if ok and r ~= nil then
            if r then
                local l = lastIn[e.id] -- table reused: this runs every 0.5 s per quest
                if ctx then
                    if not l then l = {}; lastIn[e.id] = l end
                    l.map, l.x, l.y = ctx.map, ctx.x, ctx.y
                else lastIn[e.id] = nil end
                return true, "blob"
            end
            -- The blob only answers for where you stand, so the margin is measured from the last place it said yes: stepping
            -- a few yards outside the edge still counts. (A margin before the edge is not possible: its shape is unknown.)
            local l = lastIn[e.id]
            if l and ctx and ctx.map == l.map and ctx.w > 0 and Q.InArea(Q.Distance(ctx.x, ctx.y, l.x, l.y, ctx.w, ctx.h), 0, margin) then
                return true, "blob+margin"
            end
            lastIn[e.id] = nil
            return false, "blob"
        end
    end
    if ctx and e.id and ctx.w > 0 then
        local p = points(ctx)[e.id]
        -- QuestPOIGetIconInfo answers for the map the world map shows: not while it may show another zone
        if not p and QuestPOIGetIconInfo and not (WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown()) then
            local _, px, py = QuestPOIGetIconInfo(e.id)
            if px and py and (px ~= 0 or py ~= 0) then p = { x = px, y = py } end
        end
        if p then return Q.InArea(Q.Distance(ctx.x, ctx.y, p.x, p.y, ctx.w, ctx.h), BASE_RADIUS, margin), "point" end
    end
    return nil
end

----------------------------------------------------------------------
-- Trigger
----------------------------------------------------------------------
local states = {}
local primed = false -- the first look after login / a loading screen only records where you stand: no window for areas you were already in
local lastSeen = {}  -- debug: last answer per quest

--- true / false: whether the quest's area is held right now (margin and exit delay included); nil when unknown (no data).
function Area.State(key)
    local s = states[key]
    if s then return s.active end
end

local held = {} -- quest id -> state, for callers that ask on their own schedule (the bags' extra button)

--- Whether the player is in the area of quest `id` (margin and exit delay of the quest tracker's settings included), asked on demand:
--- true / false, or nil when this client cannot tell. Does not depend on the quest being tracked or the module's windows being on.
function Area.Held(id, margin, linger)
    if not id then return nil end
    local inside = Area.Inside({ id = id, key = id }, Area.Context(), margin or 25)
    if inside == nil then held[id] = nil; return nil end
    held[id] = Q.AreaStep(held[id], inside, GetTime(), linger or 3)
    return held[id].active
end

--- One look at every tracked, unfinished quest; shows the window for the first one whose area was just entered, and tells the
--- tracker's item buttons which areas you are in.
function Q.AreaTick(self)
    local db = self.db
    local popups = db.popup and db.popupArea
    local items = db.itemArea ~= "always" or db.itemGlow
    if not (popups or items) then return end
    local ctx, now = Area.Context(), GetTime()
    local seen, first, byKey = {}, nil, {}
    for _, e in ipairs(Log.Entries()) do
        byKey[e.key] = e
        if e.watched and not e.done and e.id then
            local inside, how = Area.Inside(e, ctx, db.areaMargin)
            if Q.areaDebug and lastSeen[e.key] ~= tostring(inside) then
                lastSeen[e.key] = tostring(inside)
                print(format("|cffd4af37TemperedWorks:|r %s -> %s (%s)", e.title, tostring(inside), how or "no data"))
            end
            if inside ~= nil then
                local entered
                states[e.key], entered = Q.AreaStep(states[e.key], inside, now, db.areaLinger)
                if entered and not first then first = e end -- several areas at once: the first quest of the log wins
                seen[e.key] = true
            end
        end
    end
    for k in pairs(states) do if not seen[k] then states[k] = nil end end
    if popups and first and primed then self:ShowProgress(first) end
    primed = true
    -- "stay while inside": the window that shows a quest whose area you are still in does not fade
    local k = self.shownKey
    if popups and db.popupStay and k and states[k] and states[k].active and byKey[k] then self:HoldProgress(byKey[k]) end
    if items and Q.List then Q.List.UpdateItems() end
end
M:Every(0.5, Q.AreaTick)
Q.Listen("PLAYER_ENTERING_WORLD", function() primed = false; states = {} end)

--- Lines for `/tw quests probe`: which area method this client has, and what it says for each tracked quest.
function Q.AreaProbe(say)
    for _, n in ipairs({ "IsInsideQuestBlob", "QuestPOIGetIconInfo" }) do say(format("function %s: %s", n, type(_G[n]))) end
    local m = _G.C_Minimap
    say(format("C_Minimap.IsInsideQuestBlob: %s, C_QuestLog.GetQuestsOnMap: %s, C_Map.GetPlayerMapPosition: %s, C_Map.GetMapWorldSize: %s",
        type(m) == "table" and type(m.IsInsideQuestBlob) or "n/a", type(_G.C_QuestLog) == "table" and type(C_QuestLog.GetQuestsOnMap) or "n/a",
        type(_G.C_Map) == "table" and type(C_Map.GetPlayerMapPosition) or "n/a", type(_G.C_Map) == "table" and type(C_Map.GetMapWorldSize) or "n/a"))
    local ctx = Area.Context()
    say(format("map position: %s", ctx and format("map %s %.3f,%.3f (%d x %d yards)", tostring(ctx.map), ctx.x, ctx.y, ctx.w, ctx.h) or "none"))
    for _, e in ipairs(Log.Entries()) do
        if e.watched and e.id then
            local inside, how = Area.Inside(e, ctx, M.db.areaMargin)
            say(format("  %s: %s (%s)", e.title, tostring(inside), how or "no data"))
        end
    end
end
