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
    -- 0. the areas the heat map computed from Questie's spawns (option, needs the heat map on and the quest in it)
    local NM = CW.NavMap
    if M.db and M.db.areaFromHeat and NM and NM.QuestAreaInside and e.id then
        local r = NM.QuestAreaInside(e.id, margin)
        if r ~= nil then return r, "heat" end
    end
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

----------------------------------------------------------------------
-- Quest heat map on the world map (drawn by NavMap, whatever guide is running) and the button that switches it
----------------------------------------------------------------------
local Heat = {}
Q.Heat = Heat
local HEAT_MAX = 600 -- spawns drawn in all

--- Spawns of the objectives of `entries` (log entries): { { map, x, y } }, thinned to `cap`. Finished quests have none (only a hand-in).
--- `objectivesOf(e)` (optional) = the log's objective lines { text, max, done }: a spawn whose objective is done is left out, and
--- `one` marks an exact place: the only spawn of an objective that asks for a single one (a boss, a lone object; not "8 eyes").
function Heat.Collect(entries, spawnsOf, all, cap, objectivesOf)
    local out = {}
    for _, e in ipairs(entries) do
        if e.id and not e.done and (all or e.watched) then
            local lines = objectivesOf and objectivesOf(e) or {}
            local function line(name)
                if not name then return nil end
                for _, o in ipairs(lines) do if o.text and o.text:find(name, 1, true) then return o end end
            end
            local seen = {}
            for _, s in ipairs(spawnsOf(e.id)) do
                local o = seen[s.o or ""]
                if o == nil then o = line(s.o) or false; seen[s.o or ""] = o end
                if not (o and o.done) then
                    out[#out + 1] = { map = s.map, x = s.x, y = s.y, q = e.title, lv = e.level, e = e, o = s.o, k = s.k, n = s.n,
                        one = (s.n == 1 and o and (o.max or 1) <= 1) or nil }
                end
            end
        end
    end
    if #out > cap then
        local thin, step = {}, #out / cap
        for i = 1, cap do thin[i] = out[math.floor((i - 1) * step) + 1] end
        out = thin
    end
    return out
end

local heatDirty, heatCache = true, {} -- heatCache[questID] = spawns, dropped when the quest log changes its quests

--- Rebuild what NavMap draws: nothing in "vanilla" mode (option off) or without Questie.
function Heat.Update()
    local NM = CW.NavMap
    if not NM then return end
    heatDirty = false
    NM.heatMini = M.db and M.db.heatMini
    NM.heatRing = M.db and M.db.heatRing
    NM.heatRingQuest = M.db and M.db.heatRingQuest
    if not (M.enabled and M.db and M.db.heatmap) then NM.heat = nil; Heat.sig = nil; return end
    local J = CW.Modules.Get("Journal")
    if not (J and J.QuestSpawns) then NM.heat = nil; return end
    local entries, ids = Log.Entries(), {}
    for _, e in ipairs(entries) do
        if e.id and not e.done and (M.db.heatAll or e.watched) then
            local nd = 0 -- a finished objective leaves the map: it changes what is drawn
            for _, o in ipairs(Log.Objectives(e)) do if o.done then nd = nd + 1 end end
            ids[#ids + 1] = e.id .. ":" .. nd
        end
    end
    local sig = table.concat(ids, ",")
    if NM.heat and Heat.sig == sig then return end -- same quests: keep the table, NavMap keeps what it built from it
    Heat.sig = sig
    local list = Heat.Collect(entries, function(id)
        local c = heatCache[id]
        if not c then c = J.QuestSpawns(id); if #c > 0 then heatCache[id] = c end end -- an empty answer (Questie not ready) is not kept
        return c
    end, M.db.heatAll, HEAT_MAX, Log.Objectives)
    NM.heat = #list > 0 and list or nil
    if NM.heat then NM.Ensure() end
end

for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "PLAYER_ENTERING_WORLD" }) do
    Q.Listen(ev, function() heatDirty = true end)
end
M:Every(2, function() if heatDirty then Heat.Update() end end)

--- The game's own blue quest areas on the world map (the markers stay), hidden (alpha 0, never removed: the map owns them) when asked.
local VANILLA_PINS = { "QuestBlobPinTemplate" }
-- The minimap's own blue quest areas: the game gives no getter, so the alphas are put back to its usual values (guessed: 0.25 inside,
-- 0.6 outside, 0.4 ring; to be checked in game). Only touched when the setting changes.
local MINI_BLOB = { { "SetQuestBlobInsideAlpha", 0.25 }, { "SetQuestBlobOutsideAlpha", 0.6 }, { "SetQuestBlobRingAlpha", 0.4 } }
function Heat.ApplyMinimap()
    local mm = _G.Minimap
    if not mm then return end
    local hide = (M.enabled and M.db and M.db.hideVanilla) and true or false
    if hide == (Heat.miniHidden or false) then return end
    Heat.miniHidden = hide
    for _, f in ipairs(MINI_BLOB) do
        if type(mm[f[1]]) == "function" then pcall(mm[f[1]], mm, hide and 0 or f[2]) end
    end
end

function Heat.ApplyVanilla()
    Heat.ApplyMinimap()
    local wm = _G.WorldMapFrame
    if not (wm and wm.EnumeratePinsByTemplate) then return end
    local hide = M.enabled and M.db and M.db.hideVanilla
    if not hide and not Heat.vanillaHidden then return end
    Heat.vanillaHidden = hide and true or false
    for _, tpl in ipairs(VANILLA_PINS) do
        pcall(function()
            for pin in wm:EnumeratePinsByTemplate(tpl) do pin:SetAlpha(hide and 0 or 1) end
        end)
    end
end

--- The button on the world map, stacked with the others (Questie, My Journey) through Krowi_WorldMapButtons when Questie
--- ships it. Left click: our heat map; right click: the game's own blue quest areas.
local mapButton

local function refreshButton()
    if not mapButton then return end
    local on = M.db and M.db.heatmap
    mapButton.Icon:SetDesaturated(not on)
    mapButton.Icon:SetVertexColor(on and 1 or 0.6, on and 0.8 or 0.6, on and 0.3 or 0.6)
    mapButton.Slash:SetShown(M.db and M.db.hideVanilla and true or false)
end

local function buttonTip(self)
    GameTooltip:SetOwner(self, "ANCHOR_NONE")
    GameTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT", 0, 0)
    GameTooltip:SetText("TemperedWorks", 1, 0.82, 0)
    local on, off = L["On"], L["Off"]
    GameTooltip:AddDoubleLine(L["Left click"], format(L["Quest heat map: %s"], M.db.heatmap and on or off), 0.4, 0.7, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine(L["Right click"], format(L["Hide the game's quest areas: %s"], M.db.hideVanilla and on or off), 0.4, 0.7, 1, 1, 1, 1)
    GameTooltip:Show()
end

--- Put the button in the column of the map's buttons. Krowi_WorldMapButtons (Questie's) stacks them from its Buttons list, which only
--- holds the game's own pin button once Questie has added its first one: before that, the button sits under the game's pin button
--- by hand, and joins the list as soon as it is ready (it then comes after the others).
function Heat.PlaceButton()
    local b, wm = mapButton, _G.WorldMapFrame
    if not (b and wm and b:IsShown()) then return end
    local lib = _G.LibStub and LibStub("Krowi_WorldMapButtons-1.4", true)
    if lib and lib.Buttons and lib.HookedDefaultButtons and wm.GetCanvasContainer then
        if not b.inLib then
            b.inLib = true
            b.relativeFrame = wm:GetCanvasContainer()
            table.insert(lib.Buttons, b)
        end
        lib.SetPoints()
        return
    end
    if b.inLib then return end
    local pin
    for _, f in pairs(wm.overlayFrames or {}) do
        if _G.WorldMapTrackingPinButtonMixin and f.OnLoad == WorldMapTrackingPinButtonMixin.OnLoad then pin = f end
    end
    b:ClearAllPoints()
    if pin then b:SetPoint("TOPLEFT", pin, "BOTTOMLEFT", 0, 0)
    else b:SetPoint("TOPLEFT", wm.GetCanvasContainer and wm:GetCanvasContainer() or wm, "TOPLEFT", 3, -36) end
end

function Heat.EnsureButton()
    local wm = _G.WorldMapFrame
    if not wm then return end
    local show = M.enabled and M.db and M.db.heatButton
    if not mapButton then
        if not show then return end
        -- no parent at creation, see the top of UI/NavMap.lua (Forever's gamepad interface hooks CreateFrame)
        local b = CreateFrame("Button", nil, nil)
        b:SetParent(wm)
        b:SetSize(32, 32)
        b:SetFrameStrata("HIGH") -- the strata of the game's own map buttons
        b:SetFrameLevel(wm:GetFrameLevel() + 20)
        local bg = b:CreateTexture(nil, "BACKGROUND")
        bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background"); bg:SetSize(25, 25); bg:SetPoint("TOPLEFT", 2, -4)
        b.Icon = b:CreateTexture(nil, "ARTWORK")
        b.Icon:SetTexture(CW.Theme.IconPath("star")); b.Icon:SetSize(20, 20); b.Icon:SetPoint("TOPLEFT", 7, -6)
        b.Slash = b:CreateTexture(nil, "OVERLAY", nil, 2) -- a bar across the icon while the game's quest areas are hidden
        b.Slash:SetColorTexture(0.9, 0.2, 0.2, 0.9); b.Slash:SetSize(24, 2); b.Slash:SetPoint("CENTER", b.Icon, "CENTER"); b.Slash:SetRotation(math.pi / 4)
        local border = b:CreateTexture(nil, "OVERLAY", nil, 1)
        border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); border:SetSize(54, 54); border:SetPoint("TOPLEFT")
        b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b.Refresh = function() end -- called by Krowi_WorldMapButtons on every map change
        b:SetScript("OnClick", function(self, which)
            if which == "RightButton" then M.db.hideVanilla = not M.db.hideVanilla; Heat.ApplyVanilla()
            else M.db.heatmap = not M.db.heatmap; Heat.Update() end
            refreshButton()
            if GameTooltip:GetOwner() == self then buttonTip(self) end
        end)
        b:SetScript("OnEnter", buttonTip)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        mapButton = b
        mapButton = b
    end
    mapButton:SetShown(show and true or false)
    Heat.PlaceButton()
    refreshButton()
end

local mapHooked
local function hookMap()
    local wm = _G.WorldMapFrame
    if mapHooked or not (wm and wm.HookScript) then return end
    mapHooked = true
    wm:HookScript("OnShow", function() Heat.EnsureButton(); Heat.Update(); Heat.ApplyVanilla() end)
    if hooksecurefunc and wm.OnMapChanged then hooksecurefunc(wm, "OnMapChanged", function() Heat.ApplyVanilla() end) end
end
Q.Listen("PLAYER_ENTERING_WORLD", hookMap)
Q.Listen("ADDON_LOADED", hookMap)
M:Every(0.5, function() -- pins are rebuilt as the map refreshes: keep them hidden
    local wm = _G.WorldMapFrame
    if wm and wm.IsShown and wm:IsShown() then Heat.ApplyVanilla(); Heat.PlaceButton() end -- Questie may add its buttons after us
end)
function Q.Heat.OnOption() Heat.EnsureButton(); Heat.Update(); Heat.ApplyVanilla() end
