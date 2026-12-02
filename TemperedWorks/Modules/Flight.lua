local ADDON_NAME, CW = ...
local L = CW.L

-- Flight timer: a borderless HUD widget while on a flight path. A winged mark rides a bar towards the destination
-- with the remaining time. The client gives no flight duration, so the time is route length / speed:
--   * lengths: flown yards of every flight-path hop (Data/FlightRoutes.lua, from the game's TaxiPath data, the same
--     table the other Forever flight timers use), summed over the hops of the chosen route;
--   * speed: 30.4 yd/s (fitted to measured flights), corrected by every flight you finish (internal aggregator);
--   * a route you flew before uses its own measured time (stored without the Frequent Flier perk, +20 % speed).
-- The flight map shows each destination's time in its tooltip. An estimate not yet confirmed by a real flight is shown with a "~". A landing request ends the route at the next stop
-- (timer and name follow) and that flight teaches nothing. A reload mid-flight shows the elapsed time only: the client
-- gives no destination or progress for a flight under way.
local Theme = CW.Theme
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

local F = CW.Modules.Register("Flight", {
    category = "world",
    title = L["Flight timer"],
    desc = L["Flight path time left from route lengths and the speed learned on your own flights, shown as a winged mark riding a bar."],
    icon = "flight",
    defaults = { width = 260, routes = {} },
    presetSkip = { routes = true }, -- learned flight times belong to the account, not to a look
    options = {
        { key = "width", group = L["Widget"], type = "number", min = 160, max = 480, step = 20, label = L["Flight timer width"], hint = L["Width of the flight timer in pixels."] },
    },
})

local DEFAULT_SPEED = 30.4 -- yards per second
local KEEP = 10            -- samples that weigh in a route's average: older flights fade out
local OUTLIER = 0.3        -- a flight 30 % off a well-known average is ignored (disconnect, lag)
local MIN_FLIGHT = 5       -- seconds: shorter is not a real flight
local KEY = 10000          -- hop key: fromNodeID * KEY + toNodeID

----------------------------------------------------------------------
-- Aggregator (pure: tested offline)
----------------------------------------------------------------------
function F.Speed(db) return db.speed or DEFAULT_SPEED end

--- Yards of a route given as { fromNodeID, toNodeID } hops; nil when a hop is missing from the data.
function F.RouteYards(hops, routes)
    local sum = 0
    for _, h in ipairs(hops) do
        local y = h[1] and h[2] and routes[h[1] * KEY + h[2]]
        if not y then return nil end
        sum = sum + y
    end
    return sum > 0 and sum or nil
end

--- Record a finished flight (`secs` flown with speed multiplier `mult`). The route keeps its time as if flown without the
--- perk; the global speed moves a quarter of the way to what this flight measured (a flight a third off is bad data).
--- Returns false when the sample was rejected.
function F.Record(db, key, secs, yards, mult)
    mult = mult or 1
    if not key or secs < MIN_FLIGHT then return false end
    local base = secs * mult
    local r = db.routes[key]
    if r and r.n >= 3 and abs(base - r.mean) > r.mean * OUTLIER then return false end
    if not r then r = { n = 0, mean = base }; db.routes[key] = r end
    r.n = r.n + 1
    r.mean = r.mean + (base - r.mean) / min(r.n, KEEP)
    if yards and yards > 0 then
        local measured, speed = yards / base, F.Speed(db)
        if measured > speed * 0.75 and measured < speed * 1.33 then db.speed = speed + (measured - speed) * 0.25 end
    end
    return true
end

--- Seconds for a route: secs, exact (flown before). nil when neither a flown time nor a length is known.
function F.Estimate(db, key, yards, mult)
    mult = mult or 1
    local r = key and db.routes[key]
    if r then return r.mean / mult, true end
    if yards and yards > 0 then return yards / (F.Speed(db) * mult), false end
end

--- Early landing: the flight stops at the next stop on the way. `stops` = { { name, yards } } (yards flown to reach each
--- stop), `yards` the full route, `total` its seconds, `elapsed` seconds flown. Returns the new total seconds and the
--- stop's name, or nil when there is no stop to land at.
function F.Retarget(stops, yards, total, elapsed)
    if not (stops and yards and total and total > 0) then return nil end
    local flown = elapsed / total * yards
    for _, s in ipairs(stops) do
        if s.yards and s.yards > flown then return total * s.yards / yards, s.name end
    end
end

function F.Format(sec)
    sec = max(0, floor((sec or 0) + 0.5))
    return string.format("%d:%02d", floor(sec / 60), sec % 60)
end

----------------------------------------------------------------------
-- Game glue
----------------------------------------------------------------------
local function short(name) return (name or ""):match("^[^,]+") or name or "" end

--- Frequent Flier (Adventure Legacy tree 1188, node 110300): flight path mounts 20 % faster.
local function speedMult()
    local ok, v = pcall(function()
        local cfg = C_Traits.GetConfigIDByTreeID(1188)
        local node = cfg and C_Traits.GetNodeInfo(cfg, 110300)
        return node and node.activeRank or 0
    end)
    return (ok and v and v > 0) and 1.2 or 1
end

--- Route chosen on the taxi map -> { key, dest, yards }, read when the flight is picked.
local function routeOf(index)
    return pcall(function()
        local idAt, from = {}, nil
        for _, n in ipairs(C_TaxiMap.GetAllTaxiNodes(GetTaxiMapID())) do idAt[n.slotIndex] = n.nodeID end
        for i = 1, NumTaxiNodes() do
            if TaxiNodeGetType(i) == "CURRENT" then from = i; break end
        end
        local hops, stops = {}, {}
        for hop = 1, GetNumRoutes(index) do
            local toSlot = TaxiGetNodeSlot(index, hop, false)
            hops[hop] = { idAt[TaxiGetNodeSlot(index, hop, true)], idAt[toSlot] }
            stops[hop] = { name = short(TaxiNodeName(toSlot)), yards = F.RouteYards(hops, CW.FlightRoutes) }
        end
        local a, b = idAt[from], idAt[index]
        return { key = a and b and (a * KEY + b), dest = short(TaxiNodeName(index)), yards = F.RouteYards(hops, CW.FlightRoutes),
            stops = stops, hops = #hops, clicked = GetTime() }
    end)
end

local function onTake(index)
    local ok, p = routeOf(index)
    if ok then F.pending = p end
end

--- Flight map: the time of a destination goes in its tooltip (the current node and unreachable ones have no route).
local function onHover(button)
    if not F.enabled then return end
    local ok, r = routeOf(button:GetID())
    if not (ok and r.hops > 0) then return end
    local total, exact = F.Estimate(F.db, r.key, r.yards, speedMult())
    if not total then return end
    GameTooltip:AddLine(string.format(L["Flight time: %s"], (exact and "" or "~") .. F.Format(total)), 1, 1, 1)
    GameTooltip:Show()
end
F.OnTake = onTake -- hooked once, when the module is first enabled

--- Landing requested mid-flight: the timer and the route end at the next stop and nothing is learned from the flight.
local function onEarly()
    local fl, t = F.flight, GetTime()
    if not (fl and F.start) then return end
    fl.early = true
    local total = fl.total or F.Estimate(F.db, fl.key, fl.yards, F.mult)
    local newTotal, name = F.Retarget(fl.stops, fl.yards, total, t - F.start)
    if newTotal then fl.total, fl.dest = newTotal, name end
end
F.OnEarly = onEarly

function F:OnEnable()
    if not self.hooked then
        self.hooked = true
        hooksecurefunc("TakeTaxiNode", onTake)
        hooksecurefunc("TaxiRequestEarlyLanding", onEarly)
        if TaxiNodeOnButtonEnter then hooksecurefunc("TaxiNodeOnButtonEnter", onHover) end
    end
    self:Build()
    self:Apply()
end
function F:OnDisable() if self.frame then self.frame:Hide() end end

function F:Build()
    if self.frame then return end
    local f = CW.HUD.Create("flight", { w = 260, h = 50, point = "TOP", x = 0, y = -180, label = L["Flight timer"], panel = false })
    f.dest = Theme.CreateFontString(f, 13, "goldBright")
    f.dest:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
    f.dest:SetPoint("TOPLEFT", 0, 0)
    f.eta = Theme.CreateFontString(f, 13, "sand")
    f.eta:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
    f.eta:SetPoint("TOPRIGHT", 0, 0)
    f.eta:SetJustifyH("RIGHT")
    f.bar = Theme.CreateProgressBar(f, 8, "gold")
    f.bar:SetPoint("BOTTOMLEFT", 0, 12)
    f.bar:SetPoint("BOTTOMRIGHT", 0, 12)
    -- the bar is a child frame, so the mark lives in a frame above it (a texture of `f` would draw behind the bar)
    local over = CreateFrame("Frame", nil, f)
    over:SetAllPoints()
    over:SetFrameLevel(f.bar:GetFrameLevel() + 5)
    f.mark = Theme.CreateIcon(over, "flight", 24, "goldBright", "OVERLAY")
    self.frame = f
end

function F:Apply()
    if self.frame then self.frame:SetWidth(self.db.width or 260) end
end
F.OnOption = F.Apply

function F:Draw(ratio, dest, text)
    local f = self.frame
    f.dest:SetText(dest)
    f.eta:SetText(text)
    f.bar:SetProgress(ratio, 1)
    f.mark:ClearAllPoints()
    f.mark:SetPoint("CENTER", f.bar, "LEFT", 2 + (f:GetWidth() - 4) * ratio, 0)
end

F:Every(0.1, function(self)
    local f = self.frame
    if not f then return end
    local on = UnitOnTaxi("player") and true or false
    local t = GetTime()
    if on and not self.start then
        -- a click the server refused leaves `pending` behind: a takeoff minutes later must not use it
        local p = F.pending
        self.start, self.flight = t, (p and t - p.clicked < 5) and p or nil
        self.mult = speedMult()
        F.pending = nil
    elseif not on and self.start then
        local fl = self.flight
        if fl and fl.key and not fl.early then F.Record(self.db, fl.key, t - self.start, fl.yards, self.mult) end
        self.start, self.flight = nil, nil
    end
    if on then
        local fl = self.flight or {}
        local elapsed = t - self.start
        local total, exact = F.Estimate(self.db, fl.key, fl.yards, self.mult)
        if fl.total then total = fl.total end
        if total then
            self:Draw(min(0.99, elapsed / total), fl.dest or "", (exact and "" or "~") .. F.Format(total - elapsed))
        else
            self:Draw(0, fl.dest or "", F.Format(elapsed)) -- unknown route: elapsed time
        end
        f:Show()
    elseif CW.HUD.editing then
        self:Draw(0.45, L["Flight timer"], "1:05")
        f:Show()
    else
        f:Hide()
    end
end)

--- /tw flights [reset]
CW.Modules.RegisterCommand(F, "flights", function(self, arg, _, say)
    if arg == "reset" then
        self.db.routes, self.db.speed = {}, nil
        say(L["Flight times forgotten."])
        return
    end
    local n = 0
    for _ in pairs(self.db.routes) do n = n + 1 end
    say(string.format(L["%d flight route(s) learned."], n))
end)
