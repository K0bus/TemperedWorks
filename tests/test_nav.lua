local root = os.getenv("CW_ROOT") or ".."
local CW = {}
assert(loadfile(root .. "/TemperedWorks/Nav/Graph.lua"))("x", CW)
local Nav = CW.Nav
local function near(a, b) return math.abs(a - b) < 1e-6 end

-- walking: a 300/400 triangle is 500 yd, * 1.3 / 7 yd/s; another continent = unreachable
assert(near(Nav.WalkSecs({ cont = 1, x = 0, y = 0 }, { cont = 1, x = 300, y = 400 }), 500 * 1.3 / 7))
assert(Nav.WalkSecs({ cont = 1, x = 0, y = 0 }, { cont = 0, x = 1, y = 1 }) == nil)
assert(near(Nav.WalkSecs({ cont = 1, x = 0, y = 0 }, { cont = 1, x = 70, y = 0 }, { speed = 14, detour = 1 }), 5))

-- flight beats a long walk; the path lists the edges used
local places = { A = { cont = 1, x = 0, y = 0 }, B = { cont = 1, x = 7000, y = 0 }, FA = { cont = 1, x = 10, y = 0 }, FB = { cont = 1, x = 6990, y = 0 } }
local g = Nav.NewGraph()
Nav.AddWalking(g, places)
Nav.Link(g, "FA", "FB", 200, "fly", { dest = "FB" })
local dist, prev = Nav.Dijkstra(g, "A")
local path = Nav.Path(prev, "A", "B")
assert(dist.B < 7000 * 1.3 / 7 and #path == 3 and path[2].kind == "fly" and path[1].kind == "walk", "walk, fly, walk")
assert(near(dist.B, (10 + 10) * 1.3 / 7 + 200))

-- one-way edge, and a node nothing reaches
Nav.Link(g, "X", "Y", 5, "boat", nil, true)
local d2 = Nav.Dijkstra(g, "Y")
assert(d2.X == math.huge and Nav.Path(select(2, Nav.Dijkstra(g, "Y")), "Y", "X") == nil)

-- boat joins two continents: the point across the sea is reachable only through it
local g2 = Nav.NewGraph()
Nav.AddWalking(g2, { P = { cont = 1, x = 0, y = 0 }, DockK = { cont = 1, x = 100, y = 0 }, DockE = { cont = 0, x = 0, y = 0 }, Q = { cont = 0, x = 100, y = 0 } })
Nav.Link(g2, "DockK", "DockE", 300 + 120, "boat", { wait = 300 })
local plan = Nav.Plan(g2, "P", { "Q" })
assert(plan and plan.legs[1].edges[2].kind == "boat")
local none, lost = Nav.Plan(Nav.NewGraph(), "P", { "Q" })
assert(none == nil and lost[1] == "Q", "no route is reported with the unreachable point")

-- order: 5 points on a line, visited from the nearest end; fixed keeps the given order; back adds the way home
local g3, pl = Nav.NewGraph(), { S = { cont = 1, x = 0, y = 0 } }
local ids = {}
for i, x in ipairs({ 500, 100, 400, 200, 300 }) do pl["p" .. i] = { cont = 1, x = x, y = 0 }; ids[i] = "p" .. i end
Nav.AddWalking(g3, pl, { detour = 1, speed = 1 })
local best = Nav.Plan(g3, "S", ids)
assert(near(best.total, 500) and best.order[1] == "p2" and best.order[5] == "p1", table.concat(best.order, ","))
local fixed = Nav.Plan(g3, "S", ids, { fixed = true })
assert(fixed.order[1] == "p1" and fixed.total > best.total)
local round = Nav.Plan(g3, "S", ids, { back = true })
assert(near(round.total, 1000) and round.legs[#round.legs].to == "S")

-- more than 8 points: heuristic still visits all once, close to optimal on a line
local g4, p4, ids4 = Nav.NewGraph(), { S = { cont = 1, x = 0, y = 0 } }, {}
for i = 1, 12 do p4["q" .. i] = { cont = 1, x = ((i * 7) % 12 + 1) * 100, y = 0 }; ids4[i] = "q" .. i end
Nav.AddWalking(g4, p4, { detour = 1, speed = 1 })
local big = Nav.Plan(g4, "S", ids4)
assert(#big.order == 12 and big.total == 1200, big.total)
print("test_nav ok")

-- flights: only hops whose two ends are known; the seconds come from the callback
local gf = Nav.NewGraph()
Nav.AddFlights(gf, { [1] = true, [2] = true }, { [10002] = 3000, [20001] = 3000, [10003] = 500, [30001] = 500 }, function(k, y) return y / 30 end)
local df = Nav.Dijkstra(gf, 1)
assert(near(df[2], 100) and df[3] == nil, "node 3 is not known")
assert(near((Nav.Dijkstra(gf, 2))[1], 100), "both directions are separate hops")

-- rides: each way has its own seconds, ends come back as places, a one-way ride has no way back
local gt = Nav.NewGraph()
local ends = Nav.AddLinks(gt, { { id = "t", kind = "boat", a = { cont = 1, x = 0, y = 0 }, b = { cont = 0, x = 0, y = 0 }, ab = 130, ba = 90 },
    { id = "p", kind = "portal", a = { cont = 1, x = 5, y = 5 }, b = { cont = 1, x = 9, y = 9 }, ab = 5 } })
assert(ends["t:a"].cont == 1 and ends["t:b"].cont == 0)
assert(near((Nav.Dijkstra(gt, "t:a"))["t:b"], 130) and near((Nav.Dijkstra(gt, "t:b"))["t:a"], 90))
assert(near((Nav.Dijkstra(gt, "p:a"))["p:b"], 5) and (Nav.Dijkstra(gt, "p:b"))["p:a"] == math.huge, "portal is one way")

-- steps: consecutive walks merge, a flight stays its own step
local gs = Nav.NewGraph()
Nav.Link(gs, "a", "b", 10, "walk"); Nav.Link(gs, "b", "c", 20, "walk"); Nav.Link(gs, "c", "d", 100, "fly", nil, true)
local ps = Nav.Plan(gs, "a", { "d" })
local steps = Nav.Steps(ps)
assert(#steps == 2 and steps[1].kind == "walk" and steps[1].to == "c" and near(steps[1].secs, 30) and steps[2].kind == "fly" and steps[2].to == "d")
print("test_nav phase 3 ok")

-- a walk through two points stays two steps (each point is a stop)
local gp = Nav.NewGraph()
Nav.Link(gp, "s", "p1", 10, "walk"); Nav.Link(gp, "p1", "p2", 10, "walk")
assert(#Nav.Steps(Nav.Plan(gp, "s", { "p1", "p2" }, { fixed = true })) == 2)
print("test_nav stops ok")

-- imported travel data (Data/NavTravel.lua): every ride has two placed ends and positive seconds
do
  local C = {}
  assert(loadfile(root .. "/TemperedWorks/Data/NavTravel.lua"))("x", C)
  local T = C.NavTravel
  assert(#T.transports >= 10 and #T.portals >= 5 and #T.inns >= 30)
  for _, t in ipairs(T.transports) do
    assert(t.id and t.faction >= 1 and t.faction <= 3 and t.ab > 0 and t.ba > 0 and t.waitA >= 0 and t.a[7] and t.b[7], t.id)
  end
  for _, p in ipairs(T.portals) do assert(p.id and p.seconds > 0 and p.a[7] and p.b[7], p.id) end
  for _, i in ipairs(T.inns) do assert(#i.names >= 1 and i.area and i.wx and i.wy, tostring(i.names[1])) end
end
print("test_nav data ok")

-- the hops of one flight are one step
local gq = Nav.NewGraph()
Nav.Link(gq, "a", "b", 10, "fly", nil, true); Nav.Link(gq, "b", "c", 10, "fly", nil, true)
local fs = Nav.Steps(Nav.Plan(gq, "a", { "c" }))
assert(#fs == 1 and fs[1].to == "c" and near(fs[1].secs, 20))
print("test_nav flights ok")

-- bearing: the arrow turns counter-clockwise; world x is north, y is west
do
  local pi = math.pi
  assert(near(Nav.Bearing(0, 0, 100, 0, 0), 0), "target north, facing north: straight ahead")
  assert(near(Nav.Bearing(0, 0, 0, 100, 0), pi / 2), "target west, facing north: to the left")
  assert(near(Nav.Bearing(0, 0, 0, 100, pi / 2), 0), "target west, facing west: straight ahead")
  assert(near(math.abs(Nav.Bearing(0, 0, -100, 0, 0)), pi), "target south, facing north: behind")
  assert(near(Nav.Bearing(0, 0, 0, -100, 0), -pi / 2), "target east, facing north: to the right")
end
print("test_nav bearing ok")

-- smoothing goes the short way round and never overshoots
do
  local pi = math.pi
  assert(near(Nav.Smooth(0, 1, 1, 1), 1) and near(Nav.Smooth(0, 1, 0, 14), 0))
  local a = Nav.Smooth(pi - 0.1, -pi + 0.1, 0.05, 14)
  assert(a > pi - 0.1 and a < pi + 0.1, "crosses the +-pi seam the short way: " .. a)
  local x = 0
  for _ = 1, 200 do x = Nav.Smooth(x, 2, 1 / 60, 14) end
  assert(near(x, 2) or math.abs(x - 2) < 1e-3 and x <= 2)
end
-- clipping a segment to the map square
do
  local x1, y1, x2, y2 = Nav.ClipSegment(0.2, 0.2, 0.4, 0.4)
  assert(near(x1, 0.2) and near(y2, 0.4), "inside stays")
  x1, y1, x2, y2 = Nav.ClipSegment(-1, 0.5, 2, 0.5)
  assert(near(x1, 0) and near(x2, 1) and near(y1, 0.5), "crossing the whole square")
  assert(Nav.ClipSegment(1.5, 1.5, 2, 3) == nil and Nav.ClipSegment(-1, 0.2, -0.5, 0.9) == nil, "outside")
  x1, y1, x2, y2 = Nav.ClipSegment(0.5, 0.5, 1.5, 0.5)
  assert(near(x2, 1) and near(x1, 0.5), "leaving through the right edge")
end
-- dots: evenly spaced, the phase slides them along
do
  local d = Nav.Dots(0, 0, 100, 0, 10, 0)
  assert(#d == 11 and near(d[2][1], 10))
  d = Nav.Dots(0, 0, 100, 0, 10, 3)
  assert(near(d[1][1], 3) and #d == 10)
  assert(#Nav.Dots(5, 5, 5, 5, 10, 0) == 0)
end
print("test_nav geometry ok")

-- smooth outlines: a lone point is a closed loop round it, far points are separate loops, close ones melt into one
do
  local R = 1
  local function loop(segs, cx, cy) -- every endpoint at about the same distance from the centre, and the segments join end to end
    local lo, hi = math.huge, 0
    for _, s in ipairs(segs) do
      for _, d in ipairs({ math.sqrt((s[1] - cx) ^ 2 + (s[2] - cy) ^ 2), math.sqrt((s[3] - cx) ^ 2 + (s[4] - cy) ^ 2) }) do lo, hi = math.min(lo, d), math.max(hi, d) end
    end
    return lo, hi
  end
  local one = Nav.Contours({ { 0, 0 } }, R, { 0.3, 0.8 })
  assert(#one == 2 and #one[1] >= 8 and #one[2] >= 6 and #one[2] <= #one[1], "a lone point: an outer and a smaller inner loop, thinned: " .. #one[1] .. " " .. #one[2])
  assert(#one[1] < 40, "the loop is thinned, not one segment per grid cell: " .. #one[1])
  local lo, hi = loop(one[1], 0, 0)
  assert(math.abs(lo - 0.67) < 0.05 and math.abs(hi - 0.67) < 0.05, "the 0.3 level of a lone point lies at 0.67 R: " .. lo .. " " .. hi)
  local lo2 = loop(one[2], 0, 0)
  assert(lo2 < lo, "a higher level lies further in")
  local far = Nav.Contours({ { 0, 0 }, { 10, 0 } }, R, { 0.3 })
  assert(math.abs(#far[1] - 2 * #one[1]) <= 4, "two far points: two loops: " .. #far[1])
  local near = Nav.Contours({ { 0, 0 }, { 0.8, 0 } }, R, { 0.3 })
  assert(#near[1] > 0 and #near[1] < 2 * #one[1], "two near points melt into one outline")
  assert(#Nav.Contours({}, R, { 0.3 })[1] == 0, "no points, no outline")
end

-- the loops of an outline answer "inside?" exactly like the drawn line: the centre is in, far away is out, a hole is out
do
  local out, loops = Nav.Contours({ { 0, 0 } }, 1, { 0.3 })
  assert(Nav.InLoops(loops[1], 0, 0) and Nav.InLoops(loops[1], 0.5, 0) and not Nav.InLoops(loops[1], 0.9, 0) and not Nav.InLoops(loops[1], 5, 5), "inside a lone point's outline (edge at 0.67)")
  local two = select(2, Nav.Contours({ { 0, 0 }, { 10, 0 } }, 1, { 0.3 }))
  assert(Nav.InLoops(two[1], 10.2, 0) and not Nav.InLoops(two[1], 5, 0), "two separate areas")
end

-- distance to an outline: a lone point's loop lies at 0.67 R, so its centre is ~0.67 away and a point at 2 R is ~1.33 away
do
  local loops = select(2, Nav.Contours({ { 0, 0 } }, 1, { 0.3 }))[1]
  assert(math.abs(Nav.LoopDistance(loops, 0, 0) - 0.67) < 0.06, "centre to edge")
  assert(math.abs(Nav.LoopDistance(loops, 2, 0) - 1.33) < 0.06, "outside to edge")
  assert(Nav.LoopDistance({}, 0, 0) == math.huge)
end
