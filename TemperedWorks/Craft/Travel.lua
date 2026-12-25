local ADDON_NAME, CW = ...

-- Travel time and guidance through Shortest Path Forever (optional: every call answers nil / false without it).
-- API read in the addon source (ShortestPathForever/Core/API.lua, API.version 2), NOT yet seen working in game:
--   API.Estimate("player", nil, nil, map, x, y) -> seconds | nil, reason ("combat" | "loading" | "unreachable" ...)
--   API.Navigate(owner, map, x, y, title) -> boolean      API.Cancel(owner)
-- x, y are fractions 0..1 there; places here are Questie-style percents (0..100), like Sources entries.
-- SPF asks callers for at most one uncached estimate per frame: Warm() spreads them over frames.
local T = {}
CW.Travel = T

T.OWNER = "TemperedWorks"
T.TTL = 120       -- seconds an estimate stays valid (the player moves; route planning does not need more)
T.MAX_PICK = 5    -- Pick(): how many of the nearest candidates are measured by travel time

local cache = {}  -- [key] = { secs = number | false, at = time }
local function now() return GetTime and GetTime() or os.time() end

local function api()
    local a = _G.ShortestPathForever and _G.ShortestPathForever.API
    if type(a) == "table" and type(a.version) == "number" and a.version >= 1 and type(a.Estimate) == "function" then return a end
end

function T.Available() return api() ~= nil end

local function key(p) return format("%d:%.2f:%.2f", p.map, p.x, p.y) end
local function valid(p) return type(p) == "table" and type(p.map) == "number" and type(p.x) == "number" and type(p.y) == "number" end

--- Seconds already measured for a place (no call to SPF), or nil.
function T.Cached(p)
    if not valid(p) then return nil end
    local c = cache[key(p)]
    if c and now() - c.at < T.TTL then return c.secs or nil end
end

--- Seconds from where the player stands to place `p` = { map, x, y (percent) }, or nil, reason. One SPF call when not cached.
function T.Seconds(p)
    if not valid(p) then return nil, "place" end
    local hit = cache[key(p)]
    if hit and now() - hit.at < T.TTL then return hit.secs or nil, hit.secs and nil or "unreachable" end
    local a = api()
    if not a then return nil, "spf" end
    if InCombatLockdown and InCombatLockdown() then return nil, "combat" end
    local ok, secs, reason = pcall(a.Estimate, "player", nil, nil, p.map, p.x / 100, p.y / 100)
    if not ok then return nil, "error" end
    if type(secs) == "number" then
        cache[key(p)] = { secs = secs, at = now() }
        return secs
    end
    -- "unreachable" is an answer worth keeping; loading / combat / unavailable are not
    if reason == "unreachable" then cache[key(p)] = { secs = false, at = now() } end
    return nil, reason or "unavailable"
end

--- Best of `places` by travel time: { place, secs } or nil. The MAX_PICK nearest in a straight line are measured (same map as `pos`
--- first, by distance, then the other maps in list order): measuring the first few of the list instead missed the vendor in the
--- city you stand in. pos = { map, x, y } of the player (percent), or nil; dist = yards to each place (S.Distances), or nil.
function T.Pick(places, pos, dist)
    if not T.Available() then return nil end
    local list = {}
    for i, p in ipairs(places or {}) do
        if valid(p) then
            local d = 1e9 + i
            if dist and dist[i] then d = dist[i] -- yards, from the world map (any map of the same continent)
            elseif pos and pos.map == p.map and pos.x and pos.y then
                local dx, dy = p.x - pos.x, p.y - pos.y
                d = 1e6 + (dx * dx + dy * dy) ^ 0.5 -- percent of the player's map: after every place measured in yards
            end
            list[#list + 1] = { p = p, d = d, i = i }
        end
    end
    table.sort(list, function(a, b) if a.d ~= b.d then return a.d < b.d end return a.i < b.i end)
    local best
    for k = 1, math.min(#list, T.MAX_PICK) do
        local secs = T.Seconds(list[k].p)
        if secs and (not best or secs < best.secs) then best = { place = list[k].p, secs = secs } end
    end
    return best
end

--- Fastest already-measured place of `places` (no call to SPF): { place, secs } or nil. For planners that must not stall a frame.
function T.BestCached(places)
    local best
    for _, p in ipairs(places or {}) do
        local secs = T.Cached(p)
        if secs and (not best or secs < best.secs) then best = { place = p, secs = secs } end
    end
    return best
end

local queue, frame = {}, nil

--- Measure `places` one per frame (SPF's rule), then call done(changed). Without SPF: done(false) at once.
--- A second Warm replaces the pending queue (the player changed profession); the first one's callback is dropped.
function T.Warm(places, done)
    queue = {}
    if not T.Available() then if done then done(false) end return end
    local seen = {}
    for _, p in ipairs(places or {}) do
        if valid(p) and not seen[key(p)] and T.Cached(p) == nil and not (cache[key(p)] and now() - cache[key(p)].at < T.TTL) then
            seen[key(p)] = true
            queue[#queue + 1] = p
        end
    end
    local job = { list = queue, changed = false, done = done }
    queue = job.list
    local function step()
        if queue ~= job.list then return true end -- replaced
        local p = table.remove(queue, 1)
        if not p then if job.done then job.done(job.changed) end return true end
        local secs, reason = T.Seconds(p)
        if secs then job.changed = true
        elseif reason == "combat" or reason == "loading" then queue[#queue + 1] = p; if #queue > 200 then return true end end
        return false
    end
    if not CreateFrame then -- offline tests: no frames, run it all now
        while not step() do end
        return
    end
    frame = frame or CreateFrame("Frame")
    frame:SetScript("OnUpdate", function(self)
        if step() then self:SetScript("OnUpdate", nil) end
    end)
end

--- Start guidance to place `p` with its `title`. true when SPF accepted it.
function T.Navigate(p, title)
    local a = api()
    if not (a and type(a.Navigate) == "function" and valid(p)) then return false end
    local ok, res = pcall(a.Navigate, T.OWNER, p.map, p.x / 100, p.y / 100, title or p.npc)
    return ok and res == true
end

function T.Cancel(owner)
    local a = api()
    if a and type(a.Cancel) == "function" then pcall(a.Cancel, owner or T.OWNER) end
end

--- The journey SPF is following (anyone's): { owner, goal = { map, x, y, title }, legs = { { mode, text, seconds, from, to } } from the
--- leg under way on, index, guided, secondsLeft } (API.Journey, read in the SPF source, not seen in game), or nil, reason.
function T.Journey()
    local a = api()
    if not (a and type(a.Journey) == "function") then return nil, "spf" end
    local ok, j, reason = pcall(a.Journey)
    if not ok then return nil, "error" end
    if type(j) ~= "table" or type(j.goal) ~= "table" then return nil, reason or "none" end
    return j
end

--- Be told (next frame, once per burst) when SPF's guidance starts, changes, moves on a leg or ends. false without SPF.
--- One subscription only: a second call is ignored. Returns true when subscribed.
local unsubscribe
function T.Subscribe(fn)
    if unsubscribe then return true end
    local a = api()
    if not (a and type(a.Subscribe) == "function") then return false end
    local ok, off = pcall(a.Subscribe, fn)
    if not ok then return false end
    unsubscribe = off or true
    return true
end

--- Steer the journey `owner` started (SPF only lets the owner do it, and not in combat). true when SPF did it.
local function steer(name, owner)
    local a = api()
    if not (a and type(a[name]) == "function" and owner) then return false end
    local ok, res = pcall(a[name], owner)
    return ok and res == true
end
--- Is Shortest Path Forever guiding a journey right now (anyone's, the player's own from the map included; paused = no)? false without SPF.
function T.Active()
    local a = api()
    if not (a and type(a.Active) == "function") then return false end
    local ok, res = pcall(a.Active)
    return ok and res == true
end
function T.Pause(owner) return steer("Pause", owner) end
function T.Resume(owner) return steer("Resume", owner) end
function T.SkipLeg(owner) return steer("SkipLeg", owner) end

--- "~45 s", "~12 min", "~1 h 05 min"
function T.Format(secs)
    local L = CW.L
    secs = math.max(0, math.floor(secs + 0.5))
    if secs < 90 then return format(L["~%d s"], secs) end
    local min = math.floor(secs / 60 + 0.5)
    if min < 60 then return format(L["~%d min"], min) end
    return format(L["~%d h %02d min"], math.floor(min / 60), min % 60)
end

function T.Clear() cache, queue = {}, {} end
