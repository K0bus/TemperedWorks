local ADDON_NAME, CW = ...
local L = CW.L

-- Navigation: orders the user's TomTom points into a route (flight path, boat, zeppelin, portal, hearthstone, foot) and guides
-- along it with its own arrow (a movable widget). TomTom is only where the points come from; see docs/PLAN-Navigation.md.
local Theme = CW.Theme
local N = CW.Modules.Register("Navigation", {
    category = "world",
    title = L["Navigation"],
    desc = L["Plans a route through your TomTom points by flight path, boat and foot: /tw nav go. Needs the flight maps opened once to learn your flight paths. Also times your flights."],
    icon = "arrow",
    charDefaults = { known = {} }, -- known: discovered flight nodes { [nodeID] = true }
    presetSkip = { routes = true }, -- learned flight times belong to the account, not to a look
    subpages = { { title = L["Flight timer"], icon = "flight", groups = { L["Flight timer"] },
        desc = L["A bar on screen while you fly, with the time left from route lengths and the speed learned on your own flights."] } },
    defaults = {
        flight = true, width = 260, routes = {}, -- the flight timer part (Flight.lua); `speed` is learned and stored here too
        arrival = 25, detour = 130, reverse = false,
        background = true, panelOpacity = 100, arrowSize = 40, themeColors = true,
        arrowColor = { 1, 0.69, 0 }, titleColor = { 1, 0.69, 0 }, textColor = { 0.93, 0.84, 0.65 },
        mapRoute = true, miniRoute = true, lineWidth = 3, walkColor = { 0.93, 0.84, 0.65 }, flyColor = { 1, 0.69, 0 },
        rideColor = { 0.36, 0.58, 0.84 }, magicColor = { 0.25, 0.75, 0.25 },
    },
    options = {
        { key = "flight", basic = true, group = L["Flight timer"], type = "check", label = L["Flight timer"], hint = L["A winged mark riding a bar towards the destination, with the remaining time, and the time of each destination on the flight map."] },
        { key = "width", group = L["Flight timer"], type = "number", min = 160, max = 480, step = 20, label = L["Flight timer width"], hint = L["Width of the flight timer in pixels."] },
        { key = "arrival", group = L["Navigation"], type = "number", min = 5, max = 100, step = 5, label = L["Arrival distance"], hint = L["Distance in yards at which a step of the route counts as reached."] },
        { key = "detour", group = L["Navigation"], type = "number", min = 100, max = 200, step = 5, label = L["Walking detour (%)"], hint = L["Walking distance is the straight line plus this much, since roads and hills are not known."] },
        { key = "reverse", group = L["Navigation"], type = "check", label = L["Reverse the rotation"], hint = L["Turn this on if the arrow turns the wrong way."] },
        { key = "background", basic = true, group = L["Widget"], type = "check", label = L["Panel behind the arrow"], hint = L["A TemperedWorks panel behind the arrow and its texts."] },
        { key = "panelOpacity", group = L["Widget"], type = "number", min = 0, max = 100, step = 5, label = L["Panel opacity (%)"], hint = L["How opaque the panel is."] },
        { key = "arrowSize", basic = true, group = L["Widget"], type = "number", min = 24, max = 96, step = 2, label = L["Arrow size"], hint = L["Size of the arrow in pixels."] },
        { key = "themeColors", basic = true, group = L["Widget"], type = "check", label = L["Theme colours"], hint = L["Use the colours of the current theme for the arrow, the texts and the map route; turn off to pick your own."] },
        { key = "arrowColor", group = L["Widget"], type = "color", label = L["Arrow colour"], hint = L["Used when theme colours are off."] },
        { key = "titleColor", group = L["Widget"], type = "color", label = L["Title colour"], hint = L["Used when theme colours are off."] },
        { key = "textColor", group = L["Widget"], type = "color", label = L["Distance and ETA colour"], hint = L["Used when theme colours are off."] },
        { key = "mapRoute", basic = true, group = L["Map"], type = "check", label = L["Route on the world map"], hint = L["Draw the route on the world map: dots for walking, solid lines for flights, boats and zeppelins."] },
        { key = "miniRoute", basic = true, group = L["Map"], type = "check", label = L["Route on the minimap"], hint = L["Draw dots from you towards the current step on the minimap."] },
        { key = "lineWidth", group = L["Map"], type = "number", min = 1, max = 8, step = 1, label = L["Line width"], hint = L["Thickness of the route lines on the map."] },
        { key = "walkColor", group = L["Map"], type = "color", label = L["Walking colour"], hint = L["Used when theme colours are off."] },
        { key = "flyColor", group = L["Map"], type = "color", label = L["Flight colour"], hint = L["Used when theme colours are off."] },
        { key = "rideColor", group = L["Map"], type = "color", label = L["Boat and zeppelin colour"], hint = L["Used when theme colours are off."] },
        { key = "magicColor", group = L["Map"], type = "color", label = L["Portal and hearthstone colour"], hint = L["Used when theme colours are off."] },
    },
})

local CONTINENT_MAPS = { 1414, 1415 } -- Kalimdor, Eastern Kingdoms (uiMapIDs read in game)

--- { cont, x, y } in yards for a map position (x, y in 0..1), nil when the client cannot convert it.
function N.Place(map, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local ok, cont, w = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x, y))
    if not (ok and cont and w) then return nil end
    local wx, wy = w:GetXY()
    return { cont = cont, x = wx, y = wy, map = map, mx = x, my = y } -- map/mx/my: where to put a waypoint
end

--- Every flight node of the game: { [nodeID] = { id, name, faction, place } }, positions from Data/NavTravel.lua, names in the
--- client's language when the game lists the node.
function N.TaxiNodes()
    if N.nodes then return N.nodes end
    local out = {}
    for _, t in ipairs((CW.NavTravel or {}).taxi or {}) do
        out[t[1]] = { id = t[1], name = t[9], faction = t[8], place = N.DataPlace(t) }
    end
    if C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap then
        for _, map in ipairs(CONTINENT_MAPS) do
            local ok, list = pcall(C_TaxiMap.GetTaxiNodesForMap, map)
            for _, nd in ipairs(ok and list or {}) do
                if out[nd.nodeID] and nd.name then out[nd.nodeID].name = nd.name end
            end
        end
    end
    if next(out) then N.nodes = out end
    return out
end

--- The taxi map is open: every node it lists is one this character can use (the game omits undiscovered ones; to be
--- confirmed in game, see /tw nav nodes).
function N:OnTaxi()
    local ok, id = pcall(GetTaxiMapID)
    if not (ok and id and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes) then return end
    local ok2, list = pcall(C_TaxiMap.GetAllTaxiNodes, id)
    for _, nd in ipairs(ok2 and list or {}) do self.cdb.known[nd.nodeID] = true end
end
N:On("TAXIMAP_OPENED", "OnTaxi")

----------------------------------------------------------------------
-- Route: TomTom points -> graph -> steps, followed by our own arrow
----------------------------------------------------------------------
local floor, sqrt = math.floor, math.sqrt

function N.PlayerPlace()
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local pos = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    if pos then return N.Place(map, pos:GetXY()) end
end

--- The user's points: TomTom's waypoints, else the game's single user waypoint.
function N.Points()
    local out = {}
    if TomTom and TomTom.waypoints then
        local keys = {}
        for _, set in pairs(TomTom.waypoints) do
            for key, uid in pairs(set) do if type(uid) == "table" then keys[#keys + 1] = { key = key, uid = uid } end end
        end
        table.sort(keys, function(a, b) return a.key < b.key end)
        for _, k in ipairs(keys) do
            local u = k.uid
            out[#out + 1] = { title = u.title or L["Point"], place = N.Place(u[1], u[2], u[3]) }
        end
    elseif C_Map and C_Map.GetUserWaypoint then
        local w = C_Map.GetUserWaypoint()
        if w and w.position then out[1] = { title = L["Point"], place = N.Place(w.uiMapID, w.position:GetXY()) } end
    end
    return out
end


local HEARTHSTONE, HEARTH_CAST = 6948, 15 -- the stone's item id; seconds to cast it and cross the loading screen

--- A place from a data end { name, continent, world x, world y, uiMapID, map x %, map y % }.
function N.DataPlace(e)
    local p = { cont = e[2], x = e[3], y = e[4], map = e[5], mx = e[6] / 100, my = e[7] / 100 }
    -- the map position the client itself gives for that world spot (Forever redrew some maps)
    if C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D then
        local ok, _, v = pcall(C_Map.GetMapPosFromWorldPos, e[2], CreateVector2D(e[3], e[4]), e[5])
        if ok and v then p.mx, p.my = v:GetXY() end
    end
    return p
end

--- The end's name in the client's language (its AreaTable area), the English one when the client has none.
function N.EndName(e)
    local ok, name = pcall(C_Map.GetAreaInfo, e[8])
    return ok and name or e[1]
end

function N.Has(item)
    return ((C_Item and C_Item.GetItemCount and C_Item.GetItemCount(item)) or (GetItemCount and GetItemCount(item)) or 0) > 0
end

function N.CooldownLeft(item)
    local ok, start, dur = pcall(C_Item.GetItemCooldown, item)
    return ok and start and dur and start > 0 and math.max(0, start + dur - GetTime()) or 0
end

--- The inn the hearthstone is bound to: the entry whose name (or the client's name for its area) is GetBindLocation's.
function N.BoundInn(inns)
    local bind = GetBindLocation and GetBindLocation()
    if not bind then return nil end
    for _, inn in ipairs(inns) do
        for _, n in ipairs(inn.names) do if n == bind then return inn end end
        local ok, name = pcall(C_Map.GetAreaInfo, inn.area)
        if ok and name == bind then return inn end
    end
end

local function flightSecs(key, yards)
    local F = CW.Flight
    local secs = F and F.db and F.Estimate(F.db, key, yards)
    return secs or yards / 30.4
end

--- Plan the route. Returns { steps, places, names, total } or nil, message.
function N:Plan(opts)
    local pts = N.Points()
    if #pts == 0 then return nil, L["Navigation: no TomTom point to route."] end
    local start = N.PlayerPlace()
    if not start then return nil, L["Navigation: no position here (instance?)."] end
    local places, names, ids = { START = start }, { START = L["You"] }, {}
    for i, p in ipairs(pts) do
        if not p.place then return nil, format(L["Navigation: %s cannot be placed on the map."], p.title) end
        local id = "p" .. i
        places[id], names[id], ids[i] = p.place, p.title, id
    end
    local known, nodes = self.cdb.known, N.TaxiNodes()
    for id in pairs(known) do
        local nd = nodes[id]
        if nd then places[id], names[id] = nd.place, nd.name:match("^[^,]+") or nd.name end
    end
    local g = CW.Nav.NewGraph()
    local T = CW.NavTravel or { transports = {}, portals = {}, inns = {} }
    local mine = UnitFactionGroup and UnitFactionGroup("player") == "Horde" and 2 or 1
    local rides = {}
    local function end_(e) return N.DataPlace(e) end
    for _, t in ipairs(T.transports) do
        if t.faction == 3 or t.faction == mine then
            rides[#rides + 1] = { id = t.id, kind = t.kind, a = end_(t.a), b = end_(t.b), ab = t.waitA + t.ab, ba = t.waitB + t.ba, an = N.EndName(t.a), bn = N.EndName(t.b) }
        end
    end
    for _, t in ipairs(T.portals) do
        if (not t.faction or t.faction == mine) and (not t.race or (UnitRace and select(2, UnitRace("player")) == t.race)) and (not t.item or N.Has(t.item)) then
            rides[#rides + 1] = { id = t.id, kind = "portal", a = end_(t.a), b = end_(t.b), ab = t.seconds, an = N.EndName(t.a), bn = N.EndName(t.b) }
        end
    end
    for _, r in ipairs(rides) do names[r.id .. ":a"], names[r.id .. ":b"] = r.an, r.bn end
    for id, pl in pairs(CW.Nav.AddLinks(g, rides)) do places[id] = pl end
    local inn = N.BoundInn(T.inns)
    if inn and N.Has(HEARTHSTONE) then
        places.HEARTH, names.HEARTH = N.DataPlace({ inn.names[1], inn.c, inn.wx, inn.wy, inn.map, inn.x, inn.y }), GetBindLocation()
        -- shortcut: the hearthstone is offered from the start only, not again later in the route
        CW.Nav.Link(g, "START", "HEARTH", HEARTH_CAST + N.CooldownLeft(HEARTHSTONE), "hearth", nil, true)
    end
    local speed = (IsMounted and IsMounted() and select(2, GetUnitSpeed("player"))) or 7
    CW.Nav.AddWalking(g, places, { speed = speed, detour = (self.db.detour or 130) / 100 })
    CW.Nav.AddFlights(g, known, CW.FlightRoutes or {}, flightSecs)
    local plan, lost = CW.Nav.Plan(g, "START", ids, opts)
    if not plan then
        local t = {}
        for _, id in ipairs(lost) do t[#t + 1] = names[id] end
        local msg = format(L["Navigation: %s cannot be reached."], table.concat(t, ", "))
        if places[lost[1]].cont ~= start.cont then msg = msg .. " " .. L["Another continent: no boat, zeppelin or portal links it for your faction."] end
        return nil, msg
    end
    return { steps = CW.Nav.Steps(plan), places = places, names = names, total = plan.total }
end

local function stepText(r, st)
    local to = r.names[st.to] or "?"
    if st.kind == "fly" then return format(L["Fly to %s"], to) end
    if st.kind == "hearth" then return format(L["Hearthstone to %s"], to) end
    if st.kind == "portal" then return format(L["Take the portal to %s"], to) end
    if st.kind ~= "walk" then return format(L["Cross to %s"], to) end
    return format(L["Walk to %s"], to)
end

function N:Stop() self.route = nil end

--- Next step, or the end of the route.
function N:Advance(say)
    local r = self.route
    if not r then return end
    r.i = r.i + 1
    if r.i > #r.steps then
        self:Stop()
        if say then say(L["Navigation: arrived."]) end
        return
    end
    if say then say(stepText(r, r.steps[r.i])) end
end

function N:Go(opts, say)
    self:Stop()
    local r, err = self:Plan(opts)
    if not r then say(err); return end
    r.i = 0
    self.route = r
    local F = CW.Flight
    say(format(L["Navigation: route of %d step(s), about %s."], #r.steps, F and F.Format and F.Format(r.total) or floor(r.total) .. "s"))
    for i, st in ipairs(r.steps) do say(format("%d. %s", i, stepText(r, st))) end
    self:Advance()
end

--- Distance (yards) from the player to the current step, nil when unknown (other continent, no position).
function N:StepDistance()
    local r = self.route
    local me, pl = N.PlayerPlace(), r and r.steps[r.i] and r.places[r.steps[r.i].to]
    if me and pl and me.cont == pl.cont then return sqrt((me.x - pl.x) ^ 2 + (me.y - pl.y) ^ 2) end
end

--- Seconds left on the route: the rest of the current step (by distance when it is a walk) plus every later step.
function N:Remaining(d)
    local r = self.route
    local st = r.steps[r.i]
    local left = 0
    for i = r.i + 1, #r.steps do left = left + r.steps[i].secs end
    if st.kind == "walk" and d then return left + math.min(st.secs, d * ((self.db.detour or 130) / 100) / 7) end
    return left + st.secs
end

-- Colour of each part: the theme's, or the user's own.
local THEME_COLOR = { arrow = "goldBright", title = "goldBright", text = "sand", walk = "sand", fly = "goldBright", ride = "rested", magic = "green" }
function N:Color(key)
    if self.db.themeColors then return Theme.Color(THEME_COLOR[key]) end
    local c = self.db[key .. "Color"]
    return c[1], c[2], c[3]
end

--- One check of the route, ten times a second: arrival (a ride lands near its end, not on it, so only walking steps use
--- the setting), the texts, and what the arrow needs (N:SpinArrow turns it every frame).
function N:Tick()
    local r = self.route
    if not r or (UnitOnTaxi and UnitOnTaxi("player")) then return end
    local radius = r.steps[r.i].kind == "walk" and (self.db.arrival or 25) or math.max(self.db.arrival or 25, 60)
    local d = self:StepDistance()
    if d and d <= radius then self:Advance(print); r = self.route; if not r then return end; d = self:StepDistance() end
    local st, f = r.steps[r.i], self.hud
    self.look = { me = N.PlayerPlace(), pl = r.places[st.to], d = d }
    f.title:SetText(stepText(r, st))
    f.info:SetText(format("%s · %s%s", format(L["Step %d/%d"], r.i, #r.steps), d and format(L["%d yd"], floor(d + 0.5)) .. " · " or "", "~" .. N.Clock(self:Remaining(d))))
end

--- Every frame: turn the arrow towards the step, smoothed (the position only updates ten times a second).
function N:SpinArrow(dt)
    local f, look = self.hud, self.look
    local facing = GetPlayerFacing and GetPlayerFacing()
    if not (self.route and look and look.d and look.me and facing) then
        f.arrow:Hide() -- another continent, or no direction: only the text
        self.spin = nil
        return
    end
    local a = CW.Nav.Bearing(look.me.x, look.me.y, look.pl.x, look.pl.y, facing)
    if self.db.reverse then a = -a end
    self.spin = self.spin and CW.Nav.Smooth(self.spin, a, dt) or a
    f.arrow:SetRotation(self.spin)
    f.arrow:Show()
end

function N.Clock(secs) return format("%d:%02d", math.floor(secs / 60), math.floor(secs % 60)) end

function N:Build()
    if self.hud then return end
    local f = CW.HUD.Create("navigation", { w = 280, h = 104, point = "TOP", x = 0, y = -240, label = L["Navigation"] })
    f.arrow = f:CreateTexture(nil, "ARTWORK")
    f.arrow:SetTexture(Theme.IconPath("navarrow"))
    f.arrow:SetPoint("TOP", 0, -8)
    f.title = Theme.CreateFontString(f, 12, "goldBright")
    f.title:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    f.title:SetJustifyH("CENTER")
    f.title:SetWidth(264)
    f.title:SetWordWrap(false)
    f.title:SetPoint("TOP", f.arrow, "BOTTOM", 0, -4)
    f.info = Theme.CreateFontString(f, 11, "sand")
    f.info:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    f.info:SetJustifyH("CENTER")
    f.info:SetPoint("BOTTOM", 0, 8)
    -- a child frame only runs while the widget is shown
    local driver = CreateFrame("Frame", nil, f)
    driver:SetScript("OnUpdate", CW.Modules.Wrap("Navigation arrow", function(_, dt) self:SpinArrow(dt) end))
    self.hud = f
    self:Apply()
end

--- Settings -> look.
function N:Apply()
    local f, db = self.hud, self.db
    if not f then return end
    CW.HUD.SetBackground(f, db.background)
    CW.HUD.SetOpacity(f, db.panelOpacity / 100)
    f.arrow:SetSize(db.arrowSize, db.arrowSize)
    f:SetHeight(db.arrowSize + 64)
    f.arrow:SetVertexColor(self:Color("arrow"))
    f.title:SetTextColor(self:Color("title"))
    f.info:SetTextColor(self:Color("text"))
end
N.OnOption = N.Apply

function N:OnEnable() self:Build(); self:Apply() end

N:Every(0.1, function(self)
    local f = self.hud
    if not f then return end
    if CW.NavMap then CW.NavMap.Ensure() end
    if self.route then
        self:Tick()
        if self.route then f:Show() else f:Hide() end
    elseif CW.HUD.editing then
        f.arrow:Show(); f.arrow:SetRotation(0)
        f.title:SetText(format(L["Walk to %s"], L["Point"]))
        f.info:SetText(format(L["Step %d/%d"], 1, 3) .. " · " .. format(L["%d yd"], 120) .. " · ~2:10")
        f:Show()
    else
        f:Hide()
    end
end)

function N:OnDisable() self:Stop(); if self.hud then self.hud:Hide() end end

CW.Modules.RegisterCommand(N, "nav", function(self, arg, arg2, say, arg3)
    if arg == "here" then
        local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
        local pos = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
        if pos then say(format("{ map = %d, x = %.4f, y = %.4f }", map, pos:GetXY())) else say("no map position here") end
    elseif arg == "nodes" then
        local all, n = N.TaxiNodes(), 0
        for _ in pairs(all) do n = n + 1 end
        local known = 0
        for id in pairs(self.cdb.known) do known = known + 1; say(format("  %d %s", id, all[id] and all[id].name or "?")) end
        say(format("%d flight node(s) in the game, %d known to this character (open a flight master's map to learn more)", n, known))
    elseif arg == "map" then CW.NavMap.Diagnose(say)
    elseif arg == "go" then self:Go({ back = arg2 == "back", fixed = arg2 == "fixed" }, say)
    elseif arg == "stop" then self:Stop(); say(L["Navigation: stopped."])
    elseif arg == "next" then self:Advance(say)
    elseif arg == "status" then
        local r = self.route
        if not r then say("no route") else
            local st, d = r.steps[r.i], self:StepDistance()
            local pl, me = r.places[st.to], N.PlayerPlace()
            say(format("step %d/%d %s (%s), distance %s, facing %s", r.i, #r.steps, st.kind, tostring(r.names[st.to]),
                d and format("%.0f yd", d) or "unknown", tostring(GetPlayerFacing and GetPlayerFacing())))
            say(format("  you:    continent %s, world %s, %s (map %s)", tostring(me and me.cont), me and format("%.0f", me.x) or "?", me and format("%.0f", me.y) or "?", tostring(me and me.map)))
            say(format("  target: continent %s, world %.0f, %.0f (map %s)", tostring(pl.cont), pl.x, pl.y, tostring(pl.map)))
        end
    else say("/tw nav go [fixed|back] | stop | next | status | map | here | nodes") end
end)
