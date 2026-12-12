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
local mini -- the minimap layer (made by ensureMini)
M.perf = { n = 0, t = 0, max = 0, mn = 0, mt = 0, mmax = 0 } -- ms spent per frame (Diagnose prints and resets it)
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

--- The tooltip of the quests under the cursor (`list` = { { p = first spawn, objs, order } }), on the map or the minimap.
-- The tooltip's owner is one of our frames (the overlay, the minimap layer), never UIParent: an owner of UIParent reads as a world tooltip
-- (units under the mouse), which the Tooltip module's "hide in combat" hides.
local function showHeatTip(list, owner, frame)
        local Q = CW.QuestTracker
        local key = owner .. tostring(Q and Q.logCache and Q.logCache.t) -- the same quests under the cursor: keep the tooltip, rebuilt when the quest log changes (the counts)
        local cur = GameTooltip:IsShown() and GameTooltip:GetOwner()
        if cur and cur ~= frame and cur ~= UIParent and not (M.tipShown and M.tipOwner == owner) then return end -- a pin's own tooltip: leave it
        for _, ent in ipairs(list) do key = key .. "|" .. ent.p.q .. #ent.order end
        if M.tipShown and M.tipOwner == owner and M.tipKey == key and cur == frame then return end -- still ours, same content
        M.tipKey = key
        table.sort(list, function(a, b) return a.p.q < b.p.q end)
        GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")
        GameTooltip:SetText(L["Quests in this area"], Theme.Color("goldBright"))
        local Log = CW.QuestTracker and CW.QuestTracker.Log
        local VERB = { npc = L["Kill %s"], object = L["Use %s"], item = L["Collect %s"] }
        for _, ent in ipairs(list) do
            local p = ent.p
            GameTooltip:AddLine((p.lv and p.lv > 0 and format("[%d] ", p.lv) or "") .. p.q, 1, 1, 1, true)
            -- the objectives found here: the log's own line (with its count) when it names the objective, else "Kill X" and the like
            local lines = Log and p.e and Log.Objectives(p.e) or {}
            for _, name in ipairs(ent.order) do
                local text, done
                for _, o in ipairs(lines) do
                    if o.text and o.text:find(name, 1, true) then text, done = o.text, o.done; break end
                end
                text = text or format(VERB[ent.objs[name]] or "%s", name)
                if done then GameTooltip:AddLine("   " .. text, 0.5, 0.8, 0.5, true) else GameTooltip:AddLine("   " .. text, 0.8, 0.8, 0.8, true) end
            end
        end
        GameTooltip:Show()
        M.tipShown, M.tipOwner = true, owner
end

local RING_R = 0.6 -- field radius as a share of a blob
local RING_LEVELS = { 0.3, 0.5, 0.7, 0.9 } -- field levels traced: the edge, then lines going in
local RING_HUES = { { 1, 0.5, 0.1 }, { 0.2, 0.8, 1 }, { 0.9, 0.3, 0.9 }, { 0.5, 1, 0.3 }, { 1, 0.9, 0.2 }, { 0.4, 0.5, 1 } } -- one per quest when outlined separately
local RING_LOOK = { { 2, 0.95, 0.5 }, { 4, 0.3, 0.45 }, { 6, 0.2, 0.4 }, { 8, 0.12, 0.35 } } -- thickness, alpha, green of each: the gradient

local BLOB_YARDS = 200 -- diameter of a spawn's blob in yards: the same on a zone map and on a continent map
local widths = {}

--- Diameter of a blob as a fraction of the width of map `mapID` (0.05 when the client gives no size), never under 0.006 so it stays visible.
local function blobFrac(mapID)
    local w = widths[mapID]
    if w == nil then
        local ok, ww = pcall(function() return C_Map and C_Map.GetMapWorldSize and (C_Map.GetMapWorldSize(mapID)) end)
        w = ok and type(ww) == "number" and ww > 0 and ww or false
        widths[mapID] = w
    end
    return w and math.max(0.006, math.min(0.12, BLOB_YARDS / w)) or 0.05
end

--- Quest heat map (M.heat = { { map, x, y (percent) } } of the quests' objectives, set by the quest tracker): one soft blob per spawn,
--- so where the spawns of several quests overlap the colour builds up, plus (option) a smooth outline with a gradient going in.
--- It lives in a layer of its own (a child of the overlay): the textures and lines are placed once, relative to the layer, and a pan or
--- a zoom only moves and scales the layer; it is rebuilt when the data, the map or the window changes, and a moment after a zoom
--- has stopped (so lines keep their width). (A child of the map's canvas was tried: it drew under the map.)
local floor = math.floor
local hs = { tex = {}, lines = {}, pts = {}, pins = {}, exact = {} }

--- Level of the highest map tile frame +1: a frame of the canvas at that level draws over the terrain and under the game's own pins
--- (the pins and the quest areas sit far above). nil when the client does not show them.
local function tileLevel()
    local wm = _G.WorldMapFrame
    local pool = wm and wm.ScrollContainer and wm.ScrollContainer.detailLayerPool
    if not (pool and pool.EnumerateActive) then return nil end
    local lvl
    local ok = pcall(function()
        for f in pool:EnumerateActive() do
            local l = f:GetFrameLevel()
            if not lvl or l > lvl then lvl = l end
        end
    end)
    return ok and lvl and lvl + 1 or nil
end

--- Lowest frame level among the map's shown pins (the game's quest markers, Questie's...), nil when there are none.
local function pinLevel()
    local wm = _G.WorldMapFrame
    if not (wm and wm.EnumerateAllPins) then return nil end
    local lvl
    pcall(function()
        for pin in wm:EnumerateAllPins() do
            if pin:IsShown() then
                local l = pin:GetFrameLevel()
                if not lvl or l < lvl then lvl = l end
            end
        end
    end)
    return lvl
end

--- The level for the heat layer: over the tiles, under the pins. When a pin sits right on the tiles' level + 1, the layer takes the
--- tiles' own level (same level as the tiles but made after them, it draws over them; the pins come after it).
local function layerLevel()
    local tl = tileLevel() -- tiles + 1
    if not tl then return nil end
    local pl = pinLevel()
    hs.tileL, hs.pinL = tl - 1, pl
    if pl and pl <= tl then return tl - 1 end
    return tl
end

-- Two ways to host the layer. "canvas": a child of the map canvas at the tiles' level + 1, so the game's own pan and zoom move it and the
-- pins stay over it (positions in canvas units, nothing to do while the map moves). "overlay": a child of our overlay (above every pin),
-- moved and scaled by us each frame; used when the tile level cannot be found. U = what a canvas fraction is multiplied by.
local function layerOf()
    if not hs.layer then
        local c = canvas()
        local lvl = c and layerLevel()
        local f
        if lvl then
            f = CreateFrame("Frame") -- no parent first: Forever's gamepad interface hooks CreateFrame
            f:SetParent(c)
            f:SetFrameStrata(c:GetFrameStrata())
            f:SetFrameLevel(lvl)
            f:SetAllPoints(c)
            hs.mode = "canvas"
        else
            f = CreateFrame("Frame", nil, overlay)
            f:SetSize(1, 1)
            hs.mode = "overlay"
        end
        hs.layer = f
    end
    return hs.layer
end

local function rebuildHeat(mapID, w, h, k, frac)
    local layer = layerOf()
    if hs.mode == "canvas" then local lvl = layerLevel(); if lvl and layer:GetFrameLevel() ~= lvl then layer:SetFrameLevel(lvl) end end
    local U = hs.mode == "canvas" and 1 or k -- canvas units, or reference pixels at this zoom
    local size = w * U * frac
    local aspect = h / w
    local pts, cpts, n = {}, {}, 0
    local byq, qorder, exact = {}, {}, {}
    local buckets, order, bsize = {}, {}, frac * 0.3 -- spawns within a third of a blob share one texture (overdraw is what costs)
    for _, p in ipairs(M.heat) do
        local nx, ny
        -- only the spawns of the map shown (none projected from other maps: a continent map shows none)
        if p.map == mapID then nx, ny = p.x / 100, p.y / 100 end
        if nx and p.one then -- one exact place (a boss, an object): a marker on the spot, no area round it
            if nx > -0.05 and nx < 1.05 and ny > -0.05 and ny < 1.05 then exact[#exact + 1] = { nx = nx, ny = ny, p = p } end
        elseif nx and nx > -0.2 and nx < 1.2 and ny > -0.2 and ny < 1.2 then
            local cp = { nx, ny * aspect }
            cpts[#cpts + 1] = cp
            local qn = p.q or "?"
            local gq = byq[qn]
            if not gq then gq = {}; byq[qn] = gq; qorder[#qorder + 1] = qn end
            gq[#gq + 1] = cp
            if nx > -0.05 and nx < 1.05 and ny > -0.05 and ny < 1.05 then
                pts[#pts + 1] = { nx = nx, ny = ny * aspect, p = p }
                local bk = floor(nx / bsize) * 100003 + floor(ny / bsize)
                local bu = buckets[bk]
                if not bu then bu = { x = 0, y = 0, n = 0 }; buckets[bk] = bu; order[#order + 1] = bu end
                bu.x, bu.y, bu.n = bu.x + nx, bu.y + ny, bu.n + 1
            end
        end
    end
    for _, bu in ipairs(order) do
        n = n + 1
        local t = hs.tex[n]
        if not t then
            t = layer:CreateTexture(nil, "OVERLAY", nil, -2)
            t:SetTexture(Theme.Art.glow)
            t:SetVertexColor(1, 0.45, 0.05) -- a saturated orange: gold washed out on the light terrain
            hs.tex[n] = t
        end
        t:SetAlpha(math.min(0.75, 1 - 0.78 ^ bu.n)) -- as many stacked blobs of 0.22 as it stands for
        t:SetSize(size, size)
        t:SetPoint("CENTER", layer, "TOPLEFT", bu.x / bu.n * w * U, -bu.y / bu.n * h * U)
        t:Show()
    end
    for i = n + 1, #hs.tex do hs.tex[i]:Hide() end
    table.sort(qorder)
    local pinSize = 20 / (hs.mode == "canvas" and k or 1) -- the same size on screen at any zoom
    for i, e in ipairs(exact) do
        local t = hs.pins[i]
        if not t then
            t = layer:CreateTexture(nil, "OVERLAY", nil, 3)
            t:SetTexture(Theme.IconPath("star"))
            hs.pins[i] = t
        end
        local hue
        for qi, qn in ipairs(qorder) do if qn == (e.p.q or "?") then hue = M.heatRingQuest and RING_HUES[(qi - 1) % #RING_HUES + 1] end end
        t:SetVertexColor((hue or { 1, 0.85, 0.2 })[1], (hue or { 1, 0.85, 0.2 })[2], (hue or { 1, 0.85, 0.2 })[3])
        t:SetSize(pinSize, pinSize)
        t:SetPoint("CENTER", layer, "TOPLEFT", e.nx * w * U, -e.ny * h * U)
        t:Show()
    end
    for i = #exact + 1, #hs.pins do hs.pins[i]:Hide() end
    hs.exact = exact
    -- outline: traced always (the hover tests the inside of the outer line), the inner levels only when it is drawn
    local m = 0
    local ring = M.heatRing and CW.Nav and CW.Nav.Contours
    local per = M.heatRingQuest and true or false
    table.sort(qorder)
    local R = RING_R * frac -- 0.6 of a blob: the 0.3 level lies at 0.4 of it, the edge of the glow
    if CW.Nav and CW.Nav.Contours then
        local c = hs.ring
        if not (c and c.heat == M.heat and c.map == mapID and c.aspect == aspect and c.frac == frac and c.per == per and (c.full or not ring)) then
            local sets, loops = {}, {}
            if per then for i, qn in ipairs(qorder) do sets[i] = byq[qn] end else sets[1] = cpts end
            local lv = ring and RING_LEVELS or { RING_LEVELS[1] }
            for i, set in ipairs(sets) do
                local levels, lps = CW.Nav.Contours(set, R, lv)
                for _, segs in ipairs(levels) do
                    for _, sg in ipairs(segs) do sg[2], sg[4] = sg[2] / aspect, sg[4] / aspect end
                end
                sets[i], loops[i] = levels, lps[1] -- the loops stay in the units of the field (y times the aspect)
            end
            c = { heat = M.heat, map = mapID, aspect = aspect, frac = frac, per = per, full = ring and true or false, sets = sets, loops = loops }
            hs.ring = c
        end
        hs.loops = c.loops
        if ring then
            for qi, levels in ipairs(c.sets) do
                local hue = per and RING_HUES[(qi - 1) % #RING_HUES + 1]
                for li, segs in ipairs(levels) do
                    local look = RING_LOOK[li]
                    for _, sg in ipairs(segs) do
                        m = m + 1
                        local l = hs.lines[m]
                        if not l then l = layer:CreateLine(nil, "OVERLAY"); hs.lines[m] = l end
                        if hue then l:SetColorTexture(hue[1], hue[2], hue[3], look[2]) else l:SetColorTexture(1, look[3], 0.1, look[2]) end
                        l:SetThickness(hs.mode == "canvas" and look[1] / k or look[1]) -- the canvas scales lines: divided by the zoom they keep their width
                        l:SetStartPoint("TOPLEFT", layer, sg[1] * w * U, -sg[2] * h * U)
                        l:SetEndPoint("TOPLEFT", layer, sg[3] * w * U, -sg[4] * h * U)
                        l:Show()
                    end
                end
            end
        end
    end
    for i = m + 1, #hs.lines do hs.lines[i]:Hide() end
    hs.pts, hs.kref, hs.size, hs.nTex, hs.nLines = pts, k, size, n, m
    hs.qorder, hs.R, hs.aspect, hs.per = qorder, R, aspect, per
    hs.sig = { heat = M.heat, map = mapID, w = w, h = h, frac = frac, ring = ring and true or false, per = per }
    hs.kSeen, hs.s, hs.ax, hs.ay = nil, nil, nil, nil
    hs.rebuilds = (hs.rebuilds or 0) + 1
end

local function drawHeat(mapID, ox, oy, w, h, k, zoneHit)
    local frac = blobFrac(mapID)
    local sg = hs.sig
    local ring = (M.heatRing and CW.Nav and CW.Nav.Contours) and true or false
    local per = (M.heatRingQuest and true) or false
    if not (sg and sg.heat == M.heat and sg.map == mapID and sg.w == w and sg.h == h and sg.frac == frac and sg.ring == ring and sg.per == per) then
        rebuildHeat(mapID, w, h, k, frac)
    elseif (hs.mode ~= "canvas" or hs.nLines > 0 or #hs.exact > 0) and math.abs(k / hs.kref - 1) > 0.005 then -- zooming: rebuilt once the zoom has settled (overlay: it was scaled meanwhile; canvas: for the lines' width)
        local now = GetTime()
        if hs.kSeen ~= k then hs.kSeen, hs.kT = k, now
        elseif now - hs.kT > 0.3 then rebuildHeat(mapID, w, h, k, frac) end
    end
    local layer = layerOf()
    if hs.mode == "overlay" then
        local s = k / hs.kref
        if hs.s ~= s then layer:SetScale(s); hs.s = s end
        local ax, ay = ox / s, -oy / s -- offsets of a scaled frame count in its own units
        if hs.ax ~= ax or hs.ay ~= ay then layer:ClearAllPoints(); layer:SetPoint("TOPLEFT", overlay, "TOPLEFT", ax, ay); hs.ax, hs.ay = ax, ay end
    end
    if not layer:IsShown() then layer:Show() end
    -- hover: the quests whose circle is under the cursor (the overlay takes no mouse: compared by hand); not while dragging the map
    if not overlay:IsMouseOver() or zoneHit or (IsMouseButtonDown and IsMouseButtonDown("LeftButton")) then
        if M.tipShown and M.tipOwner == "heat" then M.HideTip() end
        return
    end
    local cx, cy = GetCursorPosition()
    local os = overlay:GetEffectiveScale()
    local mx, my = cx / os - (overlay:GetLeft() or 0), (overlay:GetTop() or 0) - cy / os -- the cursor in the overlay's own coordinates
    local cxn, cyn = (mx - ox) / (w * k), (my - oy) / (h * k) * hs.aspect -- in the units of the loops (the same either way: canvas fractions)
    local R2 = hs.R * hs.R
    local names, list = {}, {}
    for _, e in ipairs(hs.exact) do -- the exact places first: the marker under the cursor
        local sx, sy = ox + e.nx * w * k, oy + e.ny * h * k
        if (mx - sx) ^ 2 + (my - sy) ^ 2 < 12 * 12 then
            local p = e.p
            local qn = p.q or "?"
            local ent = names[qn]
            if not ent then ent = { p = p, objs = {}, order = {} }; names[qn] = ent; list[#list + 1] = ent end
            if p.o and not ent.objs[p.o] then ent.objs[p.o] = p.k; ent.order[#ent.order + 1] = p.o end
        end
    end
    local function add(qn) -- the objectives of quest qn found round the cursor
        for _, sp in ipairs(hs.pts) do
            local p = sp.p
            if p.q == qn and (sp.nx - cxn) ^ 2 + (sp.ny - cyn) ^ 2 < R2 then
                local ent = names[qn]
                if not ent then ent = { p = p, objs = {}, order = {} }; names[qn] = ent; list[#list + 1] = ent end
                if p.o and not ent.objs[p.o] then ent.objs[p.o] = p.k; ent.order[#ent.order + 1] = p.o end
            end
        end
    end
    -- inside the drawn outline: the quest's own circle (outline per quest), or the joint one (then every quest with spawns near the cursor)
    if hs.per then
        for i, qn in ipairs(hs.qorder) do
            if hs.loops[i] and CW.Nav.InLoops(hs.loops[i], cxn, cyn) then add(qn) end
        end
    elseif hs.loops[1] and CW.Nav.InLoops(hs.loops[1], cxn, cyn) then
        for _, qn in ipairs(hs.qorder) do add(qn) end
    end
    if #list > 0 then showHeatTip(list, "heat", overlay)
    elseif M.tipShown and M.tipOwner == "heat" then M.HideTip() end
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
        GameTooltip:SetOwner(overlay, "ANCHOR_CURSOR") -- not UIParent: that reads as a world tooltip, hidden in combat by the Tooltip module
        GameTooltip:SetText(info.text or "", Theme.Color("goldBright"))
        if info.quest then GameTooltip:AddLine(format(L["Quest: %s"], info.quest), 1, 1, 1, true) end
        GameTooltip:AddLine(L["Where to find it (from Questie)."], 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
        M.tipShown, M.tipOwner = true, "zone"
    elseif M.tipShown and M.tipOwner == "zone" then M.HideTip() end
    return hit
end

--- Hide the zone's tooltip if it is the one on screen.
function M.HideTip()
    M.tipKey = nil
    if M.tipShown then
        M.tipShown = false
        local o = GameTooltip:GetOwner()
        if o == overlay or o == mini or o == UIParent then GameTooltip:Hide() end -- someone else's tooltip stays
    end
end

--- Redraw the whole route for the map shown.
function M.Redraw()
    local nav = CW.Modules.Get("Navigation")
    local wm = _G.WorldMapFrame
    release()
    if not M.heat and hs.layer and hs.layer:IsShown() then hs.layer:Hide() end
    local wantRoute = nav and nav.enabled and nav.route and nav.db.mapRoute
    if not M.zone and M.tipOwner == "zone" then M.HideTip() end
    if not M.heat and M.tipOwner == "heat" then M.HideTip() end
    if not (wm and wm.GetMapID and (wantRoute or M.zone or M.heat)) then return end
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
    local zoneHit = M.zone and drawZone(mapID, conv, w, k)
    if M.heat then drawHeat(mapID, ox, oy, w, h, k, zoneHit) end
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
--- Half the minimap's width in yards: the game's own view radius when it has one, else from the zoom level (a client without
--- Minimap:GetZoom gets the middle zoom).
local function miniYards()
    local cm = _G.C_Minimap
    if cm and cm.GetViewRadius then
        local ok, r = pcall(cm.GetViewRadius)
        if ok and type(r) == "number" and r > 0 then return r end
    end
    local z = Minimap.GetZoom and Minimap:GetZoom()
    return (MINI_YARDS[z or 3] or MINI_YARDS[3]) / 2
end
local miniDots, miniStar = {}, nil

local miniHeat = {}

--- Quest heat on the minimap: a blob per spawn within the minimap's range, placed from the player's world position.
local miniLines, miniPins = {}, {}

--- Part of the segment (ax,ay)-(bx,by) inside the circle of radius rc round the origin, or nil when none of it is.
local function clipCircle(ax, ay, bx, by, rc)
    local ia, ib = ax * ax + ay * ay <= rc * rc, bx * bx + by * by <= rc * rc
    if ia and ib then return ax, ay, bx, by end
    local dx, dy = bx - ax, by - ay
    local a = dx * dx + dy * dy
    if a < 1e-9 then return nil end
    local b = 2 * (ax * dx + ay * dy)
    local c = ax * ax + ay * ay - rc * rc
    local disc = b * b - 4 * a * c
    if disc <= 0 then return nil end
    local sq = math.sqrt(disc)
    local t1, t2 = (-b - sq) / (2 * a), (-b + sq) / (2 * a)
    local t0, t3 = math.max(0, t1), math.min(1, t2)
    if t0 >= t3 then return nil end
    return ax + dx * t0, ay + dy * t0, ax + dx * t3, ay + dy * t3
end

--- Outlines of the quest areas in world yards, round the player: traced (Nav.Contours) from the spawns within 700 yards, again when the
--- player has walked 250 yards or the quests / options changed. The same field and radius as on the map: 0.6 of a blob.
local function miniRings(me)
    local st = M.miniRing
    local per, full = M.heatRingQuest and true or false, M.heatRing and true or false
    if st and st.heat == M.heat and st.cont == me.cont and st.per == per and (st.full or not full) and (st.cx - me.x) ^ 2 + (st.cy - me.y) ^ 2 < 250 ^ 2 then return st end
    if not (CW.Nav and CW.Nav.Contours) then return nil end
    local byq, qorder, spawns = {}, {}, {}
    for _, p in ipairs(M.heat) do
        local w = p.w
        if w and not p.one and w.cont == me.cont and (w.x - me.x) ^ 2 + (w.y - me.y) ^ 2 < 700 ^ 2 then
            local qn = p.q or "?"
            local g = byq[qn]
            if not g then g = {}; byq[qn] = g; qorder[#qorder + 1] = qn end
            g[#g + 1] = { w.x, w.y }
            spawns[#spawns + 1] = { x = w.x, y = w.y, p = p }
        end
    end
    table.sort(qorder)
    local sets, loops = {}, {}
    if per then for i, qn in ipairs(qorder) do sets[i] = byq[qn] end
    else
        local all = {}
        for _, qn in ipairs(qorder) do for _, pt in ipairs(byq[qn]) do all[#all + 1] = pt end end
        sets[1] = all
    end
    local R = RING_R * BLOB_YARDS
    local lv = full and { RING_LEVELS[1], RING_LEVELS[2] } or { RING_LEVELS[1] }
    for i, set in ipairs(sets) do
        local levels, lps = CW.Nav.Contours(set, R, lv)
        sets[i], loops[i] = levels, lps[1]
    end
    st = { heat = M.heat, cont = me.cont, per = per, full = full, cx = me.x, cy = me.y, qorder = qorder, sets = sets, loops = loops, spawns = spawns, R = R }
    M.miniRing = st
    return st
end

--- Is the player in the computed area of quest `questID` (the same field and level as the circles), `margin` yards round its edge
--- included? true / false, or nil when the heat map has no spawn of that quest near the player (the caller falls back on the game's
--- own test). Traced per quest in world yards from the spawns within 700 yards, again after 250 yards walked.
function M.QuestAreaInside(questID, margin)
    local N = CW.Modules.Get("Navigation")
    if not (M.heat and questID and N and N.PlayerPlace and CW.Nav and CW.Nav.Contours) then return nil end
    local now = GetTime()
    if not M.areaMeT or now - M.areaMeT > 0.2 then M.areaMe, M.areaMeT = N.PlayerPlace(), now end
    local me = M.areaMe
    if not me then return nil end
    local st = M.areaRings
    if not (st and st.heat == M.heat and st.cont == me.cont and (st.cx - me.x) ^ 2 + (st.cy - me.y) ^ 2 < 250 ^ 2) then
        local byId = {}
        for _, p in ipairs(M.heat) do
            if p.w == nil then p.w = N.Place(p.map, p.x / 100, p.y / 100) or false end
            local w, id = p.w, p.e and p.e.id
            if w and id and w.cont == me.cont and (w.x - me.x) ^ 2 + (w.y - me.y) ^ 2 < 700 ^ 2 then
                local g = byId[id]
                if not g then g = {}; byId[id] = g end
                g[#g + 1] = { w.x, w.y }
            end
        end
        local loops = {}
        for id, pts in pairs(byId) do loops[id] = select(2, CW.Nav.Contours(pts, RING_R * BLOB_YARDS, { RING_LEVELS[1] }))[1] end
        st = { heat = M.heat, cont = me.cont, cx = me.x, cy = me.y, loops = loops }
        M.areaRings = st
    end
    local lp = st.loops[questID]
    if not lp or #lp == 0 then return nil end
    if CW.Nav.InLoops(lp, me.x, me.y) then return true end
    return (margin or 0) > 0 and CW.Nav.LoopDistance(lp, me.x, me.y) <= margin
end

local function redrawMiniHeat()
    local shown = 0
    local dbg = M.miniDbg
    if not dbg then dbg = {}; M.miniDbg = dbg end
    dbg.heat, dbg.opt, dbg.placed, dbg.cont, dbg.range = M.heat and #M.heat or 0, M.heatMini and true or false, 0, 0, 0
    local N = CW.Modules.Get("Navigation")
    local now = GetTime()
    if not (M.heat and M.heatMini and N and N.PlayerPlace) then M.miniMe = nil
    elseif not M.miniMeT or now - M.miniMeT > 0.05 then M.miniMe, M.miniMeT = N.PlayerPlace(), now end -- the position twice a frame is waste: 20 a second
    local me = M.miniMe
    dbg.me = me and format("cont %s %.0f,%.0f", tostring(me.cont), me.x, me.y) or "none"
    if me then
        local R = Minimap:GetWidth() / 2
        local yards = miniYards()
        local facing = GetPlayerFacing and GetPlayerFacing()
        local c, s = 1, 0
        if facing and GetCVar and GetCVar("rotateMinimap") == "1" then c, s = math.cos(facing), math.sin(facing) end
        local size = math.max(14, 55 * R / yards)
        dbg.R, dbg.yards, dbg.size = R, yards, size
        local hover = Minimap:IsMouseOver()
        local full = M.heatRing and true or false
        local npin, hits, hx, hy = 0, nil, nil, nil
        if hover then
            local cx, cy = GetCursorPosition()
            local es, mcx, mcy = mini:GetEffectiveScale(), mini:GetCenter()
            if mcx then hx, hy = cx / es - mcx, cy / es - mcy end
        end
        for _, p in ipairs(M.heat) do
            if p.w == nil then p.w = N.Place(p.map, p.x / 100, p.y / 100) or false end -- world position, once
            local w = p.w
            if w then dbg.placed = dbg.placed + 1 end
            if w and w.cont == me.cont then
                dbg.cont = dbg.cont + 1
                local dx, dy = w.x - me.x, w.y - me.y -- world x is north, y is west
                local sx, sy = -dy / yards * R, dx / yards * R
                sx, sy = sx * c + sy * s, -sx * s + sy * c
                if sx * sx + sy * sy < (R * 0.95) ^ 2 then
                    if p.one then -- one exact place: a marker on the spot instead of an area
                        npin = npin + 1
                        local t = miniPins[npin]
                        if not t then
                            t = mini:CreateTexture(nil, "OVERLAY", nil, 3); t:SetTexture(Theme.IconPath("star")); t:SetSize(14, 14); miniPins[npin] = t
                        end
                        t:SetPoint("CENTER", mini, "CENTER", sx, sy)
                        t:Show()
                        if hover and hx and (hx - sx) ^ 2 + (hy - sy) ^ 2 < 9 * 9 then
                            hits = hits or {}
                            hits[#hits + 1] = p
                        end
                    else
                        shown = shown + 1
                        dbg.range = shown
                        local t = miniHeat[shown]
                        if not t then
                            t = mini:CreateTexture(nil, "ARTWORK"); t:SetTexture(Theme.Art.glow); t:SetVertexColor(1, 0.45, 0.05); t:SetAlpha(0.3)
                            miniHeat[shown] = t
                        end
                        if t.sz ~= size then t:SetSize(size, size); t.sz = size end
                        t:SetPoint("CENTER", mini, "CENTER", sx, sy)
                        t:Show()
                    end
                end
            end
        end
        for i = npin + 1, #miniPins do miniPins[i]:Hide() end
        -- outlines (option) and the hover, both from the traced areas
        local nl = 0
        local st = (full or hover) and miniRings(me)
        local rc = R * 0.95
        local function to(wx, wy) -- world yards to the minimap's own units
            local qx, qy = -(wy - me.y) / yards * R, (wx - me.x) / yards * R
            return qx * c + qy * s, -qx * s + qy * c
        end
        if st and M.heatRing then
            for qi, levels in ipairs(st.sets) do
                local hue = st.per and RING_HUES[(qi - 1) % #RING_HUES + 1]
                for li, segs in ipairs(levels) do
                    local look = RING_LOOK[li]
                    for _, sg in ipairs(segs) do
                        local ax, ay = to(sg[1], sg[2])
                        local bx, by = to(sg[3], sg[4])
                        local x1, y1, x2, y2 = clipCircle(ax, ay, bx, by, rc)
                        if x1 then
                            nl = nl + 1
                            local l = miniLines[nl]
                            if not l then l = mini:CreateLine(nil, "OVERLAY"); miniLines[nl] = l end
                            if hue then l:SetColorTexture(hue[1], hue[2], hue[3], look[2]) else l:SetColorTexture(1, look[3], 0.1, look[2]) end
                            l:SetThickness(math.min(look[1], 3))
                            l:SetStartPoint("CENTER", mini, x1, y1)
                            l:SetEndPoint("CENTER", mini, x2, y2)
                            l:Show()
                        end
                    end
                end
            end
        end
        for i = nl + 1, #miniLines do miniLines[i]:Hide() end
        local list
        if hover and st then
            local cx, cy = GetCursorPosition()
            local es, mcx, mcy = mini:GetEffectiveScale(), mini:GetCenter()
            if mcx then
                local ux, uy = cx / es - mcx, cy / es - mcy
                local qx, qy = ux * c - uy * s, ux * s + uy * c -- undo the rotation
                local wx, wy = me.x + qy / R * yards, me.y - qx / R * yards
                local names, R2 = {}, st.R * st.R
                list = {}
                for _, p in ipairs(hits or {}) do -- the exact places under the cursor
                    local qn = p.q or "?"
                    local ent = names[qn]
                    if not ent then ent = { p = p, objs = {}, order = {} }; names[qn] = ent; list[#list + 1] = ent end
                    if p.o and not ent.objs[p.o] then ent.objs[p.o] = p.k; ent.order[#ent.order + 1] = p.o end
                end
                local function add(qn)
                    for _, sp in ipairs(st.spawns) do
                        local p = sp.p
                        if (p.q or "?") == qn and (sp.x - wx) ^ 2 + (sp.y - wy) ^ 2 < R2 then
                            local ent = names[qn]
                            if not ent then ent = { p = p, objs = {}, order = {} }; names[qn] = ent; list[#list + 1] = ent end
                            if p.o and not ent.objs[p.o] then ent.objs[p.o] = p.k; ent.order[#ent.order + 1] = p.o end
                        end
                    end
                end
                if st.per then
                    for i, qn in ipairs(st.qorder) do if st.loops[i] and CW.Nav.InLoops(st.loops[i], wx, wy) then add(qn) end end
                elseif st.loops[1] and CW.Nav.InLoops(st.loops[1], wx, wy) then
                    for _, qn in ipairs(st.qorder) do add(qn) end
                end
            end
        end
        if list and #list > 0 then showHeatTip(list, "miniheat", mini)
        elseif M.tipOwner == "miniheat" then M.HideTip() end
    elseif M.tipOwner == "miniheat" then M.HideTip() end
    for i = shown + 1, #miniHeat do miniHeat[i]:Hide() end
    if not me then
        for i = 1, #miniPins do miniPins[i]:Hide() end
        for i = 1, #miniLines do miniLines[i]:Hide() end
    end
end

local function redrawMini()
    for _, t in ipairs(miniDots) do t:Hide() end
    miniStar:Hide()
    local nav = CW.Modules.Get("Navigation")
    local look = nav and nav.enabled and nav.route and nav.db.miniRoute and nav.look
    if not (look and look.me and look.pl and look.me.cont == look.pl.cont) then return end
    local st = nav.route.steps[nav.route.i]
    if not (st and st.kind == "walk") then return end
    local R = Minimap:GetWidth() / 2
    local yards = miniYards()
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
    if mini or not _G.Minimap then return end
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
        local t0 = debugprofilestop()
        redrawMiniHeat() -- every frame: the facing and the zoom move with the minimap, a throttled one would step
        local pf = M.perf
        acc = acc + dt
        if acc >= 0.05 then acc = 0; redrawMini() end
        local d = debugprofilestop() - t0
        pf.mn, pf.mt = pf.mn + 1, pf.mt + d
        if d > pf.mmax then pf.mmax = d end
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
    -- every frame, and after the map's own update: its scroll container moves and zooms the canvas in its OnUpdate, so a redraw run
    -- before it (the overlay's own OnUpdate) trails one frame behind while panning and zooming
    local redraw = CW.Modules.Wrap("NavMap redraw", function()
        local t = debugprofilestop()
        M.Redraw()
        local d = debugprofilestop() - t
        local pf = M.perf
        pf.n, pf.t = pf.n + 1, pf.t + d
        if d > pf.max then pf.max = d end
    end)
    if view and view.HookScript then view:HookScript("OnUpdate", redraw)
    else overlay:SetScript("OnUpdate", redraw) end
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
    local pf = M.perf
    say(format("per frame: world map %.3f ms avg, %.2f ms worst over %d frames; minimap %.3f ms avg, %.2f ms worst over %d frames; layer rebuilt %d times",
        pf.n > 0 and pf.t / pf.n or 0, pf.max, pf.n, pf.mn > 0 and pf.mt / pf.mn or 0, pf.mmax, pf.mn, hs.rebuilds or 0))
    pf.n, pf.t, pf.max, pf.mn, pf.mt, pf.mmax = 0, 0, 0, 0, 0, 0
    local d = M.miniDbg
    if d then
        say(format("minimap heat: %d points, option %s, player %s; world position found for %d, same continent %d, in range %d; minimap radius %.0f px = %.0f yards, blob %.0f px; mini frame %s",
            d.heat or 0, tostring(d.opt), tostring(d.me), d.placed or 0, d.cont or 0, d.range or 0, d.R or 0, d.yards or 0, d.size or 0,
            mini and format("shown %s, visible %s, %d blobs", tostring(mini:IsShown()), tostring(mini:IsVisible()), #miniHeat) or "not built"))
    else say("minimap heat: never ran (the minimap frame is not built, or no quest points)") end
    say(format("tiles level %s, lowest pin level %s, QuestPOIFrame level %s", tostring(hs.tileL), tostring(hs.pinL), tostring(_G.QuestPOIFrame and QuestPOIFrame:GetFrameLevel())))
    say(format("heat layer: %s mode, level %s, %d blobs, %d exact markers, %d outline lines, built at scale %.3f", tostring(hs.mode), hs.layer and tostring(hs.layer:GetFrameLevel()) or "-", hs.nTex or 0, #hs.exact, hs.nLines or 0, hs.kref or 0))
    local cv = canvas()
    if cv then say(format("canvas: size %.0f x %.0f, effective scale %.3f, scale %.3f; overlay effective scale %.3f", cv:GetWidth() or 0, cv:GetHeight() or 0, cv:GetEffectiveScale() or 0, cv:GetScale() or 0, overlay and overlay:GetEffectiveScale() or 0)) end
    local l = M.last
    if not l then say("no redraw yet (open the world map with a route going)"); return end
    say(format("last redraw: map %s, canvas %.0f x %.0f, lines %d, dots %d, icons %d", tostring(l.map), l.w, l.h, used.line, used.dot, used.icon))
    for _, t in ipairs(l.steps) do say("  " .. t) end
end
