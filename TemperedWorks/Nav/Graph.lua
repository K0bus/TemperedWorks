local ADDON_NAME, CW = ...

-- Navigation core, pure Lua (no game API, tested offline). Costs are seconds.
--   g = Nav.NewGraph(); Nav.Link(g, a, b, secs, kind, data [, oneway]); Nav.AddWalking(g, places, opts)
--   Nav.Plan(g, start, points, opts) -> { order = {ids}, legs = {{from,to,secs,edges}}, total } | nil, unreachable ids
-- A place is { cont, x, y } in yards (C_Map.GetWorldPosFromMapPos); a walking edge needs the same continent.
local Nav = {}
CW.Nav = Nav

local huge, sqrt = math.huge, math.sqrt

function Nav.NewGraph() return { adj = {}, nodes = {} } end

local function touch(g, id)
    if not g.adj[id] then g.adj[id] = {}; g.nodes[#g.nodes + 1] = id end
end

--- Edge a -> b (and b -> a unless `oneway`). `kind`: walk|fly|boat|portal|hearth, `data` is kept for the display.
function Nav.Link(g, a, b, secs, kind, data, oneway)
    touch(g, a); touch(g, b)
    local e = g.adj[a]; e[#e + 1] = { from = a, to = b, secs = secs, kind = kind, data = data }
    if not oneway then e = g.adj[b]; e[#e + 1] = { from = b, to = a, secs = secs, kind = kind, data = data } end
end

--- Seconds to walk between two places, nil on different continents. opts: speed (yd/s, default 7), detour (default 1.3).
function Nav.WalkSecs(p, q, opts)
    if p.cont ~= q.cont then return nil end
    local dx, dy = p.x - q.x, p.y - q.y
    return sqrt(dx * dx + dy * dy) * ((opts and opts.detour) or 1.3) / ((opts and opts.speed) or 7)
end

--- Walking edges between every pair of `places` ({ [id] = place }) on the same continent.
function Nav.AddWalking(g, places, opts)
    local ids = {}
    for id in pairs(places) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b) return tostring(a) < tostring(b) end) -- stable edge order, stable ties
    for i = 1, #ids do
        touch(g, ids[i])
        for j = i + 1, #ids do
            local s = Nav.WalkSecs(places[ids[i]], places[ids[j]], opts)
            if s then Nav.Link(g, ids[i], ids[j], s, "walk") end
        end
    end
end

--- Shortest times from `src`: dist[id], prevEdge[id]. Linear scan: fine for a few hundred nodes.
function Nav.Dijkstra(g, src)
    local dist, prev, done = {}, {}, {}
    for _, id in ipairs(g.nodes) do dist[id] = huge end
    if not g.adj[src] then return dist, prev end
    dist[src] = 0
    while true do
        local u, best = nil, huge
        for _, id in ipairs(g.nodes) do
            if not done[id] and dist[id] < best then u, best = id, dist[id] end
        end
        if not u then break end
        done[u] = true
        for _, e in ipairs(g.adj[u]) do
            local d = best + e.secs
            if d < dist[e.to] then dist[e.to] = d; prev[e.to] = e end
        end
    end
    return dist, prev
end

--- Edges from `src` to `dst` out of a Dijkstra result.
function Nav.Path(prev, src, dst)
    local out, at = {}, dst
    while at ~= src do
        local e = prev[at]
        if not e then return nil end
        table.insert(out, 1, e)
        at = e.from
    end
    return out
end

--- Best visiting order of `n` points. cost[i][j] = seconds i -> j (index 0 = start). opts.fixed keeps the given order,
--- opts.back adds the way back to the start. Exact up to 8 points; beyond that nearest neighbour + 2-opt.
--- Returns the order (indices) and its total, nil when no complete order is reachable.
function Nav.Order(cost, n, opts)
    local back = opts and opts.back
    local function total(ord)
        local sum, at = 0, 0
        for _, i in ipairs(ord) do sum = sum + cost[at][i]; at = i end
        if back then sum = sum + cost[at][0] end
        return sum
    end
    local ord = {}
    for i = 1, n do ord[i] = i end
    if n <= 1 or (opts and opts.fixed) then
        local t = total(ord)
        return t < huge and ord or nil, t
    end
    if n <= 8 then
        local best, bestT, cur, used = nil, huge, {}, {}
        local function dfs(at, sum)
            if sum >= bestT then return end
            if #cur == n then
                local t = sum + (back and cost[at][0] or 0)
                if t < bestT then best, bestT = { unpack(cur) }, t end
                return
            end
            for i = 1, n do
                if not used[i] then
                    used[i] = true; cur[#cur + 1] = i
                    dfs(i, sum + cost[at][i])
                    cur[#cur] = nil; used[i] = false
                end
            end
        end
        dfs(0, 0)
        return best, bestT
    end
    local at, left, nn = 0, {}, {}
    for i = 1, n do left[i] = true end
    for _ = 1, n do
        local pick, pd = nil, huge
        for i in pairs(left) do if cost[at][i] < pd or (cost[at][i] == pd and pick and i < pick) then pick, pd = i, cost[at][i] end end
        if not pick then return nil, huge end
        nn[#nn + 1] = pick; left[pick] = nil; at = pick
    end
    local t, improved = total(nn), true
    while improved do
        improved = false
        for i = 1, n - 1 do
            for j = i + 1, n do
                local c = { unpack(nn) }
                for k = i, j do c[k] = nn[i + j - k] end
                local ct = total(c)
                if ct < t - 1e-9 then nn, t, improved = c, ct, true end
            end
        end
    end
    return t < huge and nn or nil, t
end

--- Full plan. `points` = { id, id, ... } nodes of the graph. opts: fixed, back (see Order).
--- Returns { order = {pointIds}, legs = { { from, to, secs, edges } }, total } or nil plus the ids no route reaches.
function Nav.Plan(g, start, points, opts)
    local paths, cost = {}, { [0] = {} }
    local ids = { [0] = start }
    for i, p in ipairs(points) do ids[i] = p; cost[i] = {} end
    local lost = {}
    for i = 0, #points do
        local dist, prev = Nav.Dijkstra(g, ids[i])
        paths[i] = prev
        for j = 0, #points do cost[i][j] = i == j and 0 or dist[ids[j]] or huge end
    end
    for i = 1, #points do
        if cost[0][i] == huge then lost[#lost + 1] = points[i] end
    end
    if #lost > 0 then return nil, lost end
    local ord, t = Nav.Order(cost, #points, opts)
    if not ord then return nil, points end
    local legs, at = {}, 0
    for _, i in ipairs(ord) do
        legs[#legs + 1] = { from = ids[at], to = ids[i], secs = cost[at][i], edges = Nav.Path(paths[at], ids[at], ids[i]) }
        at = i
    end
    if opts and opts.back then
        legs[#legs + 1] = { from = ids[at], to = start, secs = cost[at][0], edges = Nav.Path(paths[at], ids[at], start) }
    end
    local names = {}
    for k, i in ipairs(ord) do names[k] = ids[i] end
    return { order = names, legs = legs, total = t }
end

--- One-way flight edges for every hop of `routes` (key = from * key10k + to, value = yards) whose two ends are in `known`
--- ({ [nodeID] = true }). `secsFn(hopKey, yards)` gives the seconds (learned time or length / speed).
function Nav.AddFlights(g, known, routes, secsFn, key10k)
    key10k = key10k or 10000
    for k, yards in pairs(routes) do
        local from, to = math.floor(k / key10k), k % key10k
        if known[from] and known[to] then Nav.Link(g, from, to, secsFn(k, yards), "fly", { from = from, to = to }, true) end
    end
end

--- Rides between two fixed places: boats, zeppelins, trams, portals. Each item { id, kind, a, b, ab, ba } has places a, b
--- ({ cont, x, y }) and the seconds a -> b (`ab`, the wait included) and b -> a (`ba`, nil = one way). The two ends become
--- nodes "id:a" / "id:b"; returns them as places so the caller can add walking edges to them.
function Nav.AddLinks(g, items)
    local ends = {}
    for _, t in ipairs(items) do
        local ia, ib = t.id .. ":a", t.id .. ":b"
        ends[ia], ends[ib] = t.a, t.b
        Nav.Link(g, ia, ib, t.ab, t.kind, t, true)
        if t.ba then Nav.Link(g, ib, ia, t.ba, t.kind, t, true) end
    end
    return ends
end

--- Flatten a plan into steps { kind, from, to, secs, data }: consecutive walking edges merge into one, and so do the hops
--- of one flight (one choice on the flight map), never across a point.
function Nav.Steps(plan)
    local out = {}
    for _, leg in ipairs(plan.legs) do
        local last
        for _, e in ipairs(leg.edges or {}) do
            if (e.kind == "walk" or e.kind == "fly") and last and last.kind == e.kind then
                last.to, last.secs = e.to, last.secs + e.secs
            else
                last = { kind = e.kind, from = e.from, to = e.to, secs = e.secs, data = e.data }
                out[#out + 1] = last
            end
        end
    end
    return out
end

--- Rotation (radians, counter-clockwise like Texture:SetRotation) of an arrow that points from (px, py) to (tx, ty) for a
--- player looking along `facing` (GetPlayerFacing: 0 = north, counter-clockwise). World x is north, y is west.
function Nav.Bearing(px, py, tx, ty, facing)
    return (math.atan2(ty - py, tx - px) - facing + math.pi) % (2 * math.pi) - math.pi
end

--- One step of an angle (radians) toward `target` along the short way round: exponential, `rate` per second. Keeps an arrow
--- smooth when the position or the facing it is computed from only moves in small jumps.
function Nav.Smooth(cur, target, dt, rate)
    local d = (target - cur + math.pi) % (2 * math.pi) - math.pi
    return cur + d * math.min(1, dt * (rate or 14))
end

--- Part of the segment (x1, y1) -> (x2, y2) inside the square 0..1 (Liang-Barsky); nil when it is entirely outside.
function Nav.ClipSegment(x1, y1, x2, y2)
    local t0, t1, dx, dy = 0, 1, x2 - x1, y2 - y1
    for _, e in ipairs({ { -dx, x1 }, { dx, 1 - x1 }, { -dy, y1 }, { dy, 1 - y1 } }) do
        local p, q = e[1], e[2]
        if p == 0 then
            if q < 0 then return nil end
        else
            local r = q / p
            if p < 0 then
                if r > t1 then return nil end
                if r > t0 then t0 = r end
            else
                if r < t0 then return nil end
                if r < t1 then t1 = r end
            end
        end
    end
    return x1 + t0 * dx, y1 + t0 * dy, x1 + t1 * dx, y1 + t1 * dy
end

--- Points every `spacing` along a segment, the first one `phase` (0..spacing) from its start: a dotted line whose dots
--- move when the phase does. At most 400.
function Nav.Dots(x1, y1, x2, y2, spacing, phase)
    local dx, dy = x2 - x1, y2 - y1
    local len, out = math.sqrt(dx * dx + dy * dy), {}
    if len == 0 then return out end
    local s = phase % spacing
    while s <= len and #out < 400 do
        out[#out + 1] = { x1 + dx * s / len, y1 + dy * s / len }
        s = s + spacing
    end
    return out
end

local floor = math.floor

--- Join marching-squares segments into closed loops (matching ends), then thin every loop with Douglas-Peucker (`tol`): same shape,
--- a fifth of the segments. Returns the thinned segments.
local function simplified(segs, tol)
    local q = 1e5
    local function key(x, y) return (floor(x * q + 0.5) + 100000) * 1000003 + floor(y * q + 0.5) + 100000 end
    local at = {}
    for idx, sg in ipairs(segs) do
        local k1, k2 = key(sg[1], sg[2]), key(sg[3], sg[4])
        local l = at[k1]; if not l then l = {}; at[k1] = l end; l[#l + 1] = idx
        l = at[k2]; if not l then l = {}; at[k2] = l end; l[#l + 1] = idx
    end
    local used, out, loops = {}, {}, {}
    local function rdp(px, py, a, b, keep) -- keep[i] = true for the points that stay between a and b
        local stack = { a, b }
        while #stack > 0 do
            local hi, lo = table.remove(stack), table.remove(stack)
            local dx, dy = px[hi] - px[lo], py[hi] - py[lo]
            local len = math.sqrt(dx * dx + dy * dy)
            local far, fd = nil, tol
            for m = lo + 1, hi - 1 do
                local d
                if len < 1e-12 then d = math.sqrt((px[m] - px[lo]) ^ 2 + (py[m] - py[lo]) ^ 2)
                else d = math.abs(dx * (py[lo] - py[m]) - (px[lo] - px[m]) * dy) / len end
                if d > fd then far, fd = m, d end
            end
            if far then keep[far] = true; stack[#stack + 1] = lo; stack[#stack + 1] = far; stack[#stack + 1] = far; stack[#stack + 1] = hi end
        end
    end
    for start = 1, #segs do
        if not used[start] then
            used[start] = true
            local px, py = { segs[start][1], segs[start][3] }, { segs[start][2], segs[start][4] }
            while true do -- walk on from the last point to the unused segment that starts there
                local n = #px
                local nextIdx
                for _, idx in ipairs(at[key(px[n], py[n])] or {}) do if not used[idx] then nextIdx = idx; break end end
                if not nextIdx then break end
                used[nextIdx] = true
                local sg = segs[nextIdx]
                if key(sg[1], sg[2]) == key(px[n], py[n]) then px[n + 1], py[n + 1] = sg[3], sg[4] else px[n + 1], py[n + 1] = sg[1], sg[2] end
            end
            local n = #px
            local keep = { [1] = true, [n] = true }
            if n > 3 and key(px[1], py[1]) == key(px[n], py[n]) then -- a closed loop: split at the point furthest from the start
                local m, fd = 2, -1
                for i = 2, n - 1 do
                    local d = (px[i] - px[1]) ^ 2 + (py[i] - py[1]) ^ 2
                    if d > fd then m, fd = i, d end
                end
                keep[m] = true
                rdp(px, py, 1, m, keep); rdp(px, py, m, n, keep)
            else
                rdp(px, py, 1, n, keep)
            end
            local prev, lx, ly = nil, {}, {}
            for i = 1, n do
                if keep[i] then
                    if prev then out[#out + 1] = { px[prev], py[prev], px[i], py[i] } end
                    prev = i
                    lx[#lx + 1], ly[#ly + 1] = px[i], py[i]
                end
            end
            loops[#loops + 1] = { x = lx, y = ly }
        end
    end
    return out, loops
end

--- Is (x, y) inside the loops (even-odd rule, so a loop inside another is a hole)? `loops` = { { x = {...}, y = {...} } } as Nav.Contours gives.
function Nav.InLoops(loops, x, y)
    local inside = false
    for _, lp in ipairs(loops) do
        local xs, ys = lp.x, lp.y
        local n, j = #xs, #xs
        for i = 1, n do
            if (ys[i] > y) ~= (ys[j] > y) and x < (xs[j] - xs[i]) * (y - ys[i]) / (ys[j] - ys[i]) + xs[i] then inside = not inside end
            j = i
        end
    end
    return inside
end

local PAIRS = { [1] = { 4, 1 }, [2] = { 1, 2 }, [3] = { 4, 2 }, [4] = { 2, 3 }, [5] = { 4, 1, 2, 3 }, [6] = { 1, 3 }, [7] = { 4, 3 },
    [8] = { 3, 4 }, [9] = { 1, 3 }, [10] = { 1, 2, 3, 4 }, [11] = { 2, 3 }, [12] = { 2, 4 }, [13] = { 1, 2 }, [14] = { 4, 1 } }

-- crossing of the level on edge e (1=ab 2=bc 3=cd 4=da) of the cell at px, py with corner values va..vd
local function crossing(e, px, py, c, level, va, vb, vc, vd)
    if e == 1 then return px + c * (level - va) / (vb - va), py
    elseif e == 2 then return px + c, py + c * (level - vb) / (vc - vb)
    elseif e == 3 then return px + c * (level - vd) / (vc - vd), py + c
    else return px, py + c * (level - va) / (vd - va) end
end

--- Smooth outlines of an area made of many points, like the game's quest areas: every point adds a soft bump `(1 - (d/R)^2)^2` (nothing
--- past R) to a field on a grid, and the outline is where the field crosses a level (marching squares, linear interpolation), so close
--- points melt into one rounded shape with no bubbles and no straight stretches. `pts` = { { x, y } } (equal units on both axes),
--- `levels` = field values to trace (a lone point peaks at 1; lower levels lie further out). Returns { [i] = { { x1, y1, x2, y2 } } },
--- the segments of each level, joined end to end and thinned; a second value gives the loops of each level (for Nav.InLoops). Only the cells the points reach are visited. Pure: no game API.
function Nav.Contours(pts, R, levels)
    local out, loopsOf = {}, {}
    for i = 1, #levels do out[i], loopsOf[i] = {}, {} end
    if #pts == 0 then return out, loopsOf end
    local cell, merged, seen = R / 5, {}, {}
    for _, p in ipairs(pts) do -- spawns come by the hundred: one point per R/5 square
        local key = floor(p[1] / cell) .. ":" .. floor(p[2] / cell)
        if not seen[key] then seen[key] = true; merged[#merged + 1] = p end
    end
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(merged) do
        x0, y0, x1, y1 = math.min(x0, p[1]), math.min(y0, p[2]), math.max(x1, p[1]), math.max(y1, p[2])
    end
    x0, y0, x1, y1 = x0 - R, y0 - R, x1 + R, y1 + R
    local c = R / 6
    c = math.max(c, math.max(x1 - x0, y1 - y0) / 400) -- at most 400 cells a side
    local nx, ny = math.ceil((x1 - x0) / c) + 1, math.ceil((y1 - y0) / c) + 1
    local f, active = {}, {}
    local span, R2 = math.ceil(R / c), R * R
    for _, p in ipairs(merged) do
        local ci, cj = floor((p[1] - x0) / c + 0.5), floor((p[2] - y0) / c + 0.5)
        for i = math.max(0, ci - span), math.min(nx - 1, ci + span) do
            for j = math.max(0, cj - span), math.min(ny - 1, cj + span) do
                local dx, dy = x0 + i * c - p[1], y0 + j * c - p[2]
                local t = (dx * dx + dy * dy) / R2
                if t < 1 then
                    local k, idx = 1 - t, j * nx + i
                    f[idx] = (f[idx] or 0) + k * k
                    for ai = i - 1, i do for aj = j - 1, j do -- the four cells this corner belongs to
                        if ai >= 0 and aj >= 0 and ai < nx - 1 and aj < ny - 1 then active[aj * nx + ai] = true end
                    end end
                end
            end
        end
    end
    local cells = {}
    for idx in pairs(active) do cells[#cells + 1] = idx end
    for li, level in ipairs(levels) do
        local segs = {}
        for _, idx in ipairs(cells) do
            local i, j = idx % nx, floor(idx / nx)
            local va, vb, vc, vd = f[idx] or 0, f[idx + 1] or 0, f[idx + nx + 1] or 0, f[idx + nx] or 0
            local m = (va >= level and 1 or 0) + (vb >= level and 2 or 0) + (vc >= level and 4 or 0) + (vd >= level and 8 or 0)
            local pr = PAIRS[m]
            if pr then
                local px, py = x0 + i * c, y0 + j * c
                for k = 1, #pr, 2 do
                    local ax, ay = crossing(pr[k], px, py, c, level, va, vb, vc, vd)
                    local bx, by = crossing(pr[k + 1], px, py, c, level, va, vb, vc, vd)
                    segs[#segs + 1] = { ax, ay, bx, by }
                end
            end
        end
        out[li], loopsOf[li] = simplified(segs, c * 0.3)
    end
    return out, loopsOf
end

--- Shortest distance from (x, y) to the lines of `loops` (as Nav.Contours gives), math.huge without any.
function Nav.LoopDistance(loops, x, y)
    local best = math.huge
    for _, lp in ipairs(loops) do
        local xs, ys = lp.x, lp.y
        local n, j = #xs, #xs
        for i = 1, n do
            local ax, ay, bx, by = xs[j], ys[j], xs[i], ys[i]
            local dx, dy = bx - ax, by - ay
            local len2 = dx * dx + dy * dy
            local t = len2 > 0 and math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / len2)) or 0
            local d = math.sqrt((ax + t * dx - x) ^ 2 + (ay + t * dy - y) ^ 2)
            if d < best then best = d end
            j = i
        end
    end
    return best
end
