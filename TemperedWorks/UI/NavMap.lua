local ADDON_NAME, CW = ...
local L = CW.L

-- The Navigation route drawn on the world map: dots marching along the walking steps (the current one starts at the
-- player), solid lines for flights, boats, zeppelins, portals and the hearthstone, an icon on each, a marker on the
-- points to reach. It lives on the map's canvas, so it follows the map's zoom and pan.
-- The frame is made with no parent and set under the canvas afterwards: Forever's gamepad interface hooks CreateFrame and
-- rebuilds the map's button list in the caller's code when the parent is the open map, which taints the map (as Polestar's
-- own map frames do too). No Button and no mouse script on it, for the same reason.
--   * a world position (continent, x, y) becomes a map position with C_Map.GetMapPosFromWorldPos for the map shown;
--     the part of a line outside the map is cut (Nav.ClipSegment); a line with an end the map does not show is skipped.
local Theme = CW.Theme
local M = {}
CW.NavMap = M

local DOT, SPACING, ICON = 4, 12, 18
local ICON_OF = { fly = "flight", boat = "boat", zeppelin = "boat", airship = "boat", tram = "boat", portal = "portal", hearth = "hearth" }
local COLOR_OF = { walk = "walk", fly = "fly", boat = "ride", zeppelin = "ride", airship = "ride", tram = "ride", portal = "magic", hearth = "magic" }

local overlay
local pool = { line = {}, dot = {}, icon = {}, glow = {}, blob = {} } -- reused objects; `used` counts what this redraw took
local used = { line = 0, dot = 0, icon = 0, glow = 0, blob = 0 }

local function canvas()
    local wm = _G.WorldMapFrame
    if not wm then return nil end
    return (wm.GetCanvas and wm:GetCanvas()) or (wm.ScrollContainer and wm.ScrollContainer.Child) or nil
end

local function take(kind)
    used[kind] = used[kind] + 1
    local o = pool[kind][used[kind]]
    if not o then
        if kind == "line" then o = overlay:CreateLine(nil, "OVERLAY")
        elseif kind == "dot" then o = overlay:CreateTexture(nil, "OVERLAY"); o:SetSize(DOT, DOT); o:SetRotation(math.pi / 4)
        elseif kind == "blob" then o = overlay:CreateTexture(nil, "OVERLAY", nil, -1); o:SetTexture(Theme.Art.glow)
        elseif kind == "glow" then o = overlay:CreateTexture(nil, "OVERLAY", nil, 1); o:SetTexture(Theme.Art.glow); o:SetBlendMode("ADD")
        else o = overlay:CreateTexture(nil, "OVERLAY", nil, 2) end
        pool[kind][used[kind]] = o
    end
    o:Show()
    return o
end

local function release()
    for kind, list in pairs(pool) do
        for i = used[kind] + 1, #list do list[i]:Hide() end
        used[kind] = 0
    end
end

--- Map position (0..1, may lie outside) of a place on the map `mapID`, nil when the map cannot place it.
local function onMap(mapID, p)
    if not (p and C_Map and C_Map.GetMapPosFromWorldPos and CreateVector2D) then return nil end
    local ok, _, v = pcall(C_Map.GetMapPosFromWorldPos, p.cont, CreateVector2D(p.x, p.y), mapID)
    if ok and v then return v:GetXY() end
end

local function icon(name, x, y, size, r, g, b, a)
    local t = take("icon")
    t:SetTexture(Theme.IconPath(name))
    t:SetSize(size, size)
    t:SetVertexColor(r, g, b)
    t:SetAlpha(a or 1)
    t:ClearAllPoints()
    t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
end

--- Soft pulsing halo behind the flight icon (the point to take the flight at): breathes in size and brightness.
local function glow(x, y, size, r, g, b, live)
    local t = take("glow")
    local s = math.sin(GetTime() * 3.5)
    t:SetSize(size * (2.6 + 0.35 * s), size * (2.6 + 0.35 * s))
    t:SetVertexColor(r, g, b)
    t:SetAlpha((live and 0.95 or 0.5) * (0.7 + 0.3 * s))
    t:ClearAllPoints()
    t:SetPoint("CENTER", overlay, "TOPLEFT", x, -y)
end

--- Draw one segment of the route. `live`: the step the player is on (brighter, dots flowing towards the target).
local function segment(nav, kind, a, b, conv, live, phase)
    local r, g, bl = nav:Color(COLOR_OF[kind] or "walk")
    local alpha = live and 1 or 0.65
    local x1, y1, x2, y2 = a[1], a[2], b[1], b[2]
    local cx1, cy1, cx2, cy2 = CW.Nav.ClipSegment(x1, y1, x2, y2)
    if not cx1 then return end
    local px1, py1 = conv(cx1, cy1)
    local px2, py2 = conv(cx2, cy2)
    if kind == "walk" then
        for _, d in ipairs(CW.Nav.Dots(px1, py1, px2, py2, SPACING, live and phase or 0)) do
            local t = take("dot")
            t:SetColorTexture(r, g, bl, alpha)
            t:ClearAllPoints()
            t:SetPoint("CENTER", overlay, "TOPLEFT", d[1], -d[2])
        end
    else
        local l = take("line")
        l:SetColorTexture(r, g, bl, alpha)
        l:SetThickness(nav.db.lineWidth or 3)
        l:SetStartPoint("TOPLEFT", overlay, px1, -py1)
        l:SetEndPoint("TOPLEFT", overlay, px2, -py2)
        local name = ICON_OF[kind]
        if kind == "fly" then glow((px1 + px2) / 2, (py1 + py2) / 2, ICON, r, g, bl, live) end
        if name then icon(name, (px1 + px2) / 2, (py1 + py2) / 2, ICON, r, g, bl, alpha) end
    end
end

--- The area where a quest objective is found (M.zone = { { map, x, y (percent) } }, set by the dungeon guide): a soft accent-coloured
--- blob on every spawn, overlapping into one zone like the game's own quest areas. Placed on any map of the continent.
local function drawZone(mapID, conv, w, k)
    local N = CW.Modules.Get("Navigation")
    local r, g, b = Theme.Color("goldBright") -- the brightest accent: the zone has to stand out on any map
    local size = w * k * 0.05
    local hit = false
    local pulse = 0.55 + 0.15 * math.sin(GetTime() * 3)
    local cx, cy = GetCursorPosition()
    local os = overlay:GetEffectiveScale()
    local mx, my = cx / os - (overlay:GetLeft() or 0), (overlay:GetTop() or 0) - cy / os -- the cursor in the overlay's own coordinates
    local hover = overlay:IsMouseOver()
    for _, p in ipairs(M.zone) do
        local nx, ny
        if p.map == mapID then nx, ny = p.x / 100, p.y / 100
        else
            local pl = N and N.Place and N.Place(p.map, p.x / 100, p.y / 100)
            nx, ny = onMap(mapID, pl)
        end
        if nx and nx > -0.05 and nx < 1.05 and ny > -0.05 and ny < 1.05 then
            local t = take("blob")
            local px, py = conv(nx, ny)
            t:SetSize(size, size)
            t:SetVertexColor(r, g, b)
            t:SetAlpha(pulse)
            t:ClearAllPoints()
            t:SetPoint("CENTER", overlay, "TOPLEFT", px, -py)
            if hover and (mx - px) ^ 2 + (my - py) ^ 2 < (size * 0.4) ^ 2 then hit = true end
        end
    end
    -- hover: what the zone is. The overlay takes no mouse (see the top of the file), so the cursor is compared by hand.
    local info = M.zoneInfo
    if hit and info then
        GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR")
        GameTooltip:SetText(info.text or "", Theme.Color("goldBright"))
        if info.quest then GameTooltip:AddLine(format(L["Quest: %s"], info.quest), 1, 1, 1, true) end
        GameTooltip:AddLine(L["Where to find it (from Questie)."], 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
        M.tipShown = true
    elseif M.tipShown then M.HideTip() end
end

--- Hide the zone's tooltip if it is the one on screen.
function M.HideTip()
    if M.tipShown then M.tipShown = false; GameTooltip:Hide() end
end

--- Redraw the whole route for the map shown.
function M.Redraw()
    local nav = CW.Modules.Get("Navigation")
    local wm = _G.WorldMapFrame
    release()
    local wantRoute = nav and nav.enabled and nav.route and nav.db.mapRoute
    if not M.zone then M.HideTip() end
    if not (wm and wm.GetMapID and (wantRoute or M.zone)) then return end
    local mapID = wm:GetMapID()
    local c = canvas()
    if c and overlay:GetFrameStrata() ~= c:GetFrameStrata() then overlay:SetFrameStrata(c:GetFrameStrata()) end -- a reparent can reset it
    local r = wantRoute and nav.route
    local w, h = c and c:GetWidth(), c and c:GetHeight()
    if not (mapID and w and w > 0 and overlay:GetLeft() and c:GetLeft()) then return end
    -- the overlay is not in the canvas: place a canvas fraction by the canvas' own screen position and scale
    local os, cs = overlay:GetEffectiveScale(), c:GetEffectiveScale()
    local ox = (c:GetLeft() * cs - overlay:GetLeft() * os) / os
    local oy = (overlay:GetTop() * os - c:GetTop() * cs) / os
    local k = cs / os
    local function conv(nx, ny) return ox + nx * w * k, oy + ny * h * k end
    if M.zone then drawZone(mapID, conv, w, k) end
    if not r then return end
    local phase = (GetTime() * 14) % SPACING -- dots flow towards the target
    M.last = { map = mapID, w = w, h = h, steps = {} }
    for i = r.i, #r.steps do
        local st = r.steps[i]
        local from = (i == r.i and st.kind == "walk" and nav.look and nav.look.me) or r.places[st.from]
        local ax, ay = onMap(mapID, from)
        local bx, by = onMap(mapID, r.places[st.to])
        M.last.steps[#M.last.steps + 1] = format("%s %s -> %s", st.kind, ax and format("%.3f,%.3f", ax, ay) or "off-map", bx and format("%.3f,%.3f", bx, by) or "off-map")
        if ax and bx then segment(nav, st.kind, { ax, ay }, { bx, by }, conv, i == r.i, phase) end
        -- the end of a step: the target in use is a pulsing star, a point of the user's a pin
        if bx and bx >= 0 and bx <= 1 and by >= 0 and by <= 1 then
            local cr, cg, cb = nav:Color("arrow")
            local sx, sy = conv(bx, by)
            if i == r.i then
                icon("star", sx, sy, ICON + 4 + 3 * math.sin(GetTime() * 5), cr, cg, cb)
            elseif tostring(st.to):sub(1, 1) == "p" then
                icon("pin", sx, sy, ICON - 2, cr, cg, cb, 0.8)
            end
        end
    end
end

-- Minimap: dots from the player (the centre) towards the current step, cut at the rim, a star where it ends.
-- shortcut: outdoor zoom radii and a round minimap; indoors the dots are a little off, a square minimap shows them in a circle.
local MINI_YARDS = { [0] = 466.67, 400, 333.33, 266.67, 200, 133.33 } -- diameter of the minimap in yards, per zoom
local mini, miniDots, miniStar = nil, {}, nil

local function redrawMini()
    for _, t in ipairs(miniDots) do t:Hide() end
    miniStar:Hide()
    local nav = CW.Modules.Get("Navigation")
    local look = nav and nav.enabled and nav.route and nav.db.miniRoute and nav.look
    if not (look and look.me and look.pl and look.me.cont == look.pl.cont) then return end
    local st = nav.route.steps[nav.route.i]
    if not (st and st.kind == "walk") then return end
    local R = Minimap:GetWidth() / 2
    local yards = (MINI_YARDS[Minimap:GetZoom() or 0] or MINI_YARDS[3]) / 2
    local dx, dy = look.pl.x - look.me.x, look.pl.y - look.me.y -- world x is north, y is west
    local sx, sy = -dy / yards * R, dx / yards * R
    local facing = GetPlayerFacing and GetPlayerFacing()
    if facing and GetCVar and GetCVar("rotateMinimap") == "1" then
        local c, s = math.cos(facing), math.sin(facing)
        sx, sy = sx * c + sy * s, -sx * s + sy * c
    end
    local len = math.sqrt(sx * sx + sy * sy)
    local rim = R * 0.9
    local r, g, b = nav:Color("walk")
    local ex, ey = sx, sy
    if len > rim then ex, ey = sx / len * rim, sy / len * rim end
    local dots = CW.Nav.Dots(0, 0, ex, ey, 7, (GetTime() * 10) % 7)
    for i, d in ipairs(dots) do
        local t = miniDots[i]
        if not t then t = mini:CreateTexture(nil, "OVERLAY"); t:SetSize(3, 3); t:SetRotation(math.pi / 4); miniDots[i] = t end
        t:SetColorTexture(r, g, b, 0.9)
        t:ClearAllPoints()
        t:SetPoint("CENTER", mini, "CENTER", d[1], d[2])
        t:Show()
    end
    local cr, cg, cb = nav:Color("arrow")
    miniStar:SetVertexColor(cr, cg, cb)
    miniStar:ClearAllPoints()
    miniStar:SetPoint("CENTER", mini, "CENTER", ex, ey)
    miniStar:Show()
end

local function ensureMini()
    if mini or not (_G.Minimap and Minimap.GetZoom) then return end
    mini = CreateFrame("Frame") -- no parent first, see the top of the file
    mini:SetParent(Minimap)
    mini:SetAllPoints(Minimap)
    mini:SetFrameStrata(Minimap:GetFrameStrata())
    mini:SetFrameLevel(Minimap:GetFrameLevel() + 20)
    miniStar = mini:CreateTexture(nil, "OVERLAY", nil, 2)
    miniStar:SetTexture(Theme.IconPath("star"))
    miniStar:SetSize(14, 14)
    local acc = 0
    mini:SetScript("OnUpdate", CW.Modules.Wrap("NavMap minimap", function(_, dt)
        acc = acc + dt
        if acc < 0.05 then return end
        acc = 0
        redrawMini()
    end))
end

--- Build the overlay once the world map exists. Cheap to call often.
function M.Ensure()
    ensureMini()
    if overlay then return end
    local c = canvas()
    if not (c and c.CreateTexture) then return end
    local wm = _G.WorldMapFrame
    local view = wm.ScrollContainer or c:GetParent()
    overlay = CreateFrame("Frame")
    overlay:SetParent(wm) -- over the whole map window (a child of the canvas ended up under it), clipped to the map view
    overlay:SetAllPoints(view)
    overlay:SetFrameStrata(wm:GetFrameStrata())
    overlay:SetFrameLevel(wm:GetFrameLevel() + 500)
    overlay:SetClipsChildren(true)
    overlay:SetScript("OnUpdate", CW.Modules.Wrap("NavMap redraw", M.Redraw)) -- every frame: a throttled redraw trails behind zooming and panning
    M.overlay = overlay
end

--- /tw nav map: why the route is, or is not, on the map.
function M.Diagnose(say)
    local nav = CW.Modules.Get("Navigation")
    local wm = _G.WorldMapFrame
    say(format("WorldMapFrame %s, GetCanvas %s, canvas %s", tostring(wm ~= nil), tostring(wm and wm.GetCanvas ~= nil), tostring(canvas() ~= nil)))
    say(format("overlay %s%s, map option %s, route %s", tostring(overlay ~= nil), overlay and format(" (%.0f x %.0f, shown %s)", overlay:GetWidth() or 0, overlay:GetHeight() or 0, tostring(overlay:IsShown())) or "",
        tostring(nav and nav.db.mapRoute), tostring(nav and nav.route ~= nil)))
    if overlay then
        say(format("overlay: effective alpha %s, effective scale %s, level %s, strata %s (canvas %s), visible %s", tostring(overlay:GetEffectiveAlpha()), tostring(overlay:GetEffectiveScale()),
            tostring(overlay:GetFrameLevel()), tostring(overlay:GetFrameStrata()), tostring(canvas() and canvas():GetFrameStrata()), tostring(overlay:IsVisible())))
        local f, depth = overlay:GetParent(), 0
        while f and depth < 7 do -- who is above it: alpha / shown / name of each parent
            say(format("  parent %d: %s alpha %s shown %s level %s", depth + 1, tostring(f:GetName() or f:GetObjectType()), tostring(f:GetAlpha()), tostring(f:IsShown()), tostring(f:GetFrameLevel())))
            f, depth = f:GetParent(), depth + 1
        end
    end
    local c = canvas()
    if c and c.GetChildren then -- what else lives in the canvas, and above or below the overlay
        for i, ch in ipairs({ c:GetChildren() }) do
            if i > 12 then break end
            say(format("  canvas child %d: %s %s level %s strata %s shown %s", i, tostring(ch:GetName() or ch:GetObjectType()), ch == overlay and "(overlay)" or "", tostring(ch:GetFrameLevel()), tostring(ch:GetFrameStrata()), tostring(ch:IsShown())))
        end
    end
    local top = wm and wm.GetFrameStrata and wm:GetFrameStrata()
    say(format("WorldMapFrame strata %s level %s", tostring(top), tostring(wm and wm:GetFrameLevel())))
    say(format("OpenMapAPI %s, Leatrix_Maps %s", tostring(_G.OpenMapAPI ~= nil), tostring(_G.LeaMapsDB ~= nil or _G.Leatrix_Maps ~= nil)))
    local l = M.last
    if not l then say("no redraw yet (open the world map with a route going)"); return end
    say(format("last redraw: map %s, canvas %.0f x %.0f, lines %d, dots %d, icons %d", tostring(l.map), l.w, l.h, used.line, used.dot, used.icon))
    for _, t in ipairs(l.steps) do say("  " .. t) end
end
