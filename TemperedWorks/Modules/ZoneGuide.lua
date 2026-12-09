local ADDON_NAME, CW = ...
local L = CW.L

-- ZoneGuide: every quest of a zone as one step-by-step route, started from the Advisor (Leveling > Quests, a zone unfolded) or
-- /tw zguide. Quests come from Questie (its Journey groups them by zone), places from the Journal's Questie helpers. The plan is
-- pure (ZG.Plan) and holds two priorities at once:
--   1. the lowest quest level first (a level 5 quest before a level 8 one), in the zone first (a hand-in in a city comes last);
--   2. unless something else is on the way: an action near you, or one that makes only a short detour on the road to the lowest one,
--      is done first, the nearest first. Everything at the place you reach (one camp, one quest hub) is done while there.
-- The player's level is followed as quests are handed in (Questie's quest XP, Classic XP curve), so a quest that needs a level you do
-- not have yet comes in once the plan reaches it. Steps use the dungeon guide's shape and its "done" rules (DG.StepDone):
--   { t = "TAKE" | "TURN", q, name, lv, at, route, place }   { t = "DO", q, name, text, tname, target, lv, at, route, place }
-- `lv` the quest level, `at` the level the plan expects you to be, `route` true when done because it is on the way.
local Theme = CW.Theme
local format, ipairs = string.format, ipairs

local ZG = {}
CW.ZoneGuide = ZG

-- XP from a level to the next (Classic curve: 400 at 1, 209 800 at 59), for the level the plan expects. Only an estimate: kills
-- give XP too, so the plan is behind your real level, and it is built again when you level up with quests waiting on it.
ZG.XP_TO_NEXT = { 400, 900, 1400, 2100, 2800, 3600, 4500, 5400, 6500, 7600, 8800, 10100, 11400, 12900, 14400, 16000, 17700, 19400,
    21300, 23200, 25200, 27300, 29400, 31700, 34000, 36400, 38900, 41400, 44300, 47400, 50800, 54500, 58600, 62800, 67100, 71600, 76100,
    80800, 85700, 90700, 95800, 101000, 106300, 111800, 117500, 123200, 129100, 135100, 141200, 147500, 153900, 160400, 167100, 173900,
    180800, 187900, 195000, 202300, 209800 }

--- Pure: level and XP once `gain` XP is added; `need(level)` = XP to the next level (nil: the level cap, XP stops there).
function ZG.AddXP(level, xp, gain, need)
    xp = xp + (gain or 0)
    while true do
        local n = need(level)
        if not n or xp < n then break end
        xp, level = xp - n, level + 1
    end
    return level, xp
end

--- Pure: worth of the quests, in XP per distance. Each quest costs its own trip (start, objectives in order, hand-in; legs shorter
--- than `near` are free, at least FLOOR yards in all) plus WORK yards per objective (the time spent killing or gathering, as yards
--- walked: without it a quest handed in next to its giver looks endlessly better than one with something to do), and gives its XP
--- at your level. A chain counts as one: a quest is worth its best
--- rate alone or with the best chain it opens (xp and trips added). Kept: in your log, XP unknown (cannot be judged), or a rate of at
--- least `pct` % of the zone's median rate (quests alone). Returns { [id] = { xp, cost, rate, best, keep, unlock } }, the median, and
--- the ids left out (not worth the trip, or waiting on a quest left out).
--- shortcut: objectives are visited in their listed order, a trip shared with other quests is counted for each of them.
local FLOOR, WORK = 100, 300 -- WORK: about 45 seconds at running speed per objective
ZG.WORK = WORK
function ZG.Worth(quests, env, pct)
    local near, work = env.near or 60, env.work or WORK
    -- env.wdist (optional): like dist, but nil when the distance is not known (a map the game cannot place): such a leg costs
    -- nothing rather than the "very far" figure env.dist gives it
    local measure = env.wdist or env.dist
    local by, kids, info = {}, {}, {}
    for _, q in ipairs(quests) do
        by[q.id] = q
        for _, list in ipairs({ q.single or {}, q.group or {} }) do
            for _, p in ipairs(list) do kids[p] = kids[p] or {}; table.insert(kids[p], q) end
        end
    end
    local rates = {}
    for _, q in ipairs(quests) do
        local pts = {}
        if q.status ~= "log" then pts[#pts + 1] = { q.a, "start" } end
        if not q.ready then for _, o in ipairs(q.o or {}) do pts[#pts + 1] = { o.place, "objective" } end end
        pts[#pts + 1] = { q.b, "end" }
        local cost, last, far, unknown = 0, nil, nil, 0
        for _, pt in ipairs(pts) do
            local p = pt[1]
            if p then
                if last then
                    local d = measure(last, p)
                    if d == nil then unknown = unknown + 1
                    elseif d > near then
                        cost = cost + d
                        if not far or d > far.d then far = { d = d, map = p.map, what = pt[2] } end
                    end
                end
                last = p
            end
        end
        if not q.ready then cost = cost + work * #(q.o or {}) end
        cost = math.max(FLOOR, cost)
        local xp = env.questXP and env.questXP(q, env.level or 1) or nil
        info[q.id] = { xp = xp, cost = cost, rate = xp and xp / cost or nil, far = far, unknown = unknown > 0 and unknown or nil }
        if xp and q.status ~= "log" then rates[#rates + 1] = xp / cost end
    end
    table.sort(rates)
    local median = #rates > 0 and rates[math.floor((#rates + 1) / 2)] or nil
    -- best rate of a quest with the chain it opens: { xp, cost, rate } (rate huge when some XP is unknown on the way)
    local memo, busy = {}, {}
    local function best(q, depth)
        if memo[q.id] then return memo[q.id] end
        local i = info[q.id]
        if not i.xp then memo[q.id] = { xp = 0, cost = i.cost, rate = math.huge }; return memo[q.id] end
        local b = { xp = i.xp, cost = i.cost, rate = i.rate }
        busy[q.id] = true
        if depth < 12 then
            for _, c in ipairs(kids[q.id] or {}) do
                if not busy[c.id] then
                    local cb = best(c, depth + 1)
                    local r = cb.rate == math.huge and math.huge or (i.xp + cb.xp) / (i.cost + cb.cost)
                    if r > b.rate then b = { xp = i.xp + cb.xp, cost = i.cost + cb.cost, rate = r } end
                end
            end
        end
        busy[q.id] = nil
        memo[q.id] = b
        return b
    end
    local min = (median and pct and pct > 0) and median * pct / 100 or nil
    for _, q in ipairs(quests) do
        local i = info[q.id]
        i.best = best(q, 0).rate
        i.keep = q.status == "log" or q.status == "done" or not min or i.best >= min
        i.unlock = i.keep and min and q.status ~= "log" and i.rate and i.rate < min or nil
    end
    -- a quest whose prerequisite is left out cannot be taken: out too
    local changed = true
    while changed do
        changed = false
        for _, q in ipairs(quests) do
            local i = info[q.id]
            if i.keep and q.status ~= "log" and q.status ~= "done" then
                local single, anyIn = q.single or {}, false
                for _, p in ipairs(single) do if not by[p] or info[p].keep then anyIn = true end end
                local ok = #single == 0 or anyIn
                for _, p in ipairs(q.group or {}) do if by[p] and not info[p].keep then ok = false end end
                if not ok then i.keep = false; changed = true end
            end
        end
    end
    local out = {}
    for _, q in ipairs(quests) do if not info[q.id].keep then out[#out + 1] = q.id end end
    return info, median, out, min
end

local KIND_ORDER = { TURN = 1, TAKE = 2, DO = 3 } -- at one place: hand in first (it may open the next quest), then take, then do

--- Pure: the steps for `quests`: { id, name, level, req, status ("avail" | "log" | "next" | "done"), single, group (prerequisite ids
--- still to do: any one of `single`, all of `group`), excl (quests that cannot be taken with it), ready (its objectives are done),
--- a / b (where it starts / is handed in: { key, map, x, y, npc } | nil), o = { { text, kind, id, name, place } } }.
--- env = { level, xp, need(level) -> XP to next | nil, questXP(q, level) -> XP | nil, pos = place | nil, dist(a, b) -> yards,
---         home(place) -> true when in the zone, near (yards: "here", default 60), detour (share of the road, default 0.35) }.
--- env.worth (optional, %): quests not worth their trip are left out first (ZG.Worth); steps carry `xp` and `unlock` (kept only for
--- the quest it opens).
--- Returns steps, skipped (quest ids not placed), waiting (those of them that need a level the plan does not reach), worthless (left out
--- by the worth rule).
--- shortcut: distances are straight lines (no paths, no cliffs), and only quest XP moves the expected level.
function ZG.Plan(quests, env)
    local by, done, taken, dropped, did = {}, {}, {}, {}, {}
    for _, q in ipairs(quests) do
        by[q.id] = q
        if q.status == "done" then done[q.id] = true elseif q.status == "log" then taken[q.id] = true end
        did[q.id] = {}
        if q.ready then for i in ipairs(q.o or {}) do did[q.id][i] = true end end
    end
    local worth, worthless, report = nil, {}, nil
    if env.worth and env.worth > 0 then
        local median, min
        worth, median, worthless, min = ZG.Worth(quests, env, env.worth)
        report = { info = worth, median = median, min = min }
        for _, id in ipairs(worthless) do dropped[id] = true end
    end
    local lvl, xp, need = env.level or 1, env.xp or 0, env.need or function() return nil end
    local near, detour = env.near or 60, env.detour or 0.35
    local pos, steps = env.pos, {}
    local function dist(a, b) if not (a and b) then return 0 end return env.dist(a, b) end
    local function home(p) return not p or not env.home or env.home(p) end
    local function met(q)
        local single = q.single or {}
        if #single > 0 then
            local any = false
            for _, p in ipairs(single) do if done[p] then any = true end end
            if not any then return false end
        end
        for _, p in ipairs(q.group or {}) do if not done[p] then return false end end
        return true
    end
    local function left(q)
        local out = {}
        for i in ipairs(q.o or {}) do if not did[q.id][i] then out[#out + 1] = i end end
        return out
    end
    local function actions()
        local out = {}
        for _, q in ipairs(quests) do
            if not done[q.id] and not dropped[q.id] then
                if not taken[q.id] then
                    if q.a and met(q) and (q.req or 0) <= lvl then out[#out + 1] = { k = "TAKE", q = q, p = q.a } end
                else
                    local l = left(q)
                    for _, i in ipairs(l) do out[#out + 1] = { k = "DO", q = q, p = q.o[i].place, i = i } end
                    if #l == 0 then out[#out + 1] = { k = "TURN", q = q, p = q.b } end
                end
            end
        end
        return out
    end
    local function emit(a, route)
        local q = a.q
        if done[q.id] or dropped[q.id] then return end
        if a.k == "TAKE" and taken[q.id] then return end
        if a.k == "DO" and did[q.id][a.i] then return end
        local st = { t = a.k, q = q.id, name = q.name, lv = q.level or q.req, at = lvl, route = route or nil, place = a.p }
        if a.k == "TAKE" and worth then st.xp, st.unlock = worth[q.id].xp, worth[q.id].unlock end
        if a.k == "TAKE" then
            taken[q.id] = true
            for _, x in ipairs(q.excl or {}) do if not taken[x] then dropped[x] = true end end -- one of them only
        elseif a.k == "DO" then
            local o = q.o[a.i]
            st.text, st.tname = o.text, o.name
            if o.kind ~= "area" then st.target = { kind = o.kind, id = o.id } end
            did[q.id][a.i] = true
        else
            done[q.id] = true
            lvl, xp = ZG.AddXP(lvl, xp, env.questXP and env.questXP(q, lvl) or 0, need)
        end
        steps[#steps + 1] = st
        if a.p then pos = a.p end
    end
    for _ = 1, 4000 do -- each round emits at least one step: this only bounds a broken input
        local acts = actions()
        if #acts == 0 then break end
        local target
        for _, a in ipairs(acts) do
            a.d, a.home, a.lv = (pos and a.p) and dist(pos, a.p) or 0, home(a.p), a.q.level or a.q.req or 0
            if not target or (a.home and not target.home)
                or (a.home == target.home and (a.lv < target.lv or (a.lv == target.lv and a.d < target.d))) then target = a end
        end
        -- on the way: a place in the zone near you, or one whose detour on the road to the target is short; the nearest goes first
        local chosen = target
        if target.p then
            for _, a in ipairs(acts) do
                if a ~= target and a.p and a.home and a.d < chosen.d then
                    local via = a.d + dist(a.p, target.p)
                    if a.d <= near or via <= target.d * (1 + detour) + near then chosen = a end
                end
            end
        end
        local route = chosen ~= target and chosen.lv > target.lv
        if not chosen.p then emit(chosen, route) -- nowhere known: on its own, the plan does not move
        else
            local here = { chosen }
            for _, a in ipairs(acts) do if a ~= chosen and a.p and dist(a.p, chosen.p) <= near then here[#here + 1] = a end end
            local at = chosen.p
            table.sort(here, function(x, y)
                if KIND_ORDER[x.k] ~= KIND_ORDER[y.k] then return KIND_ORDER[x.k] < KIND_ORDER[y.k] end
                local dx, dy = dist(at, x.p), dist(at, y.p)
                if dx ~= dy then return dx < dy end
                return x.q.id < y.q.id
            end)
            for _, a in ipairs(here) do emit(a, a.lv > target.lv and a ~= target) end
        end
    end
    local skipped, waiting = {}, {}
    for _, q in ipairs(quests) do
        if not done[q.id] and not dropped[q.id] then
            skipped[#skipped + 1] = q.id
            if not taken[q.id] and (q.req or 0) > lvl then waiting[#waiting + 1] = q.id end
        end
    end
    return steps, skipped, waiting, worthless, report
end

--- Pure: names with their count once ("A, B (x2)"), in first-seen order (two quests can share a name: other versions of it).
function ZG.Names(list)
    local n, order = {}, {}
    for _, name in ipairs(list) do
        if not n[name] then order[#order + 1] = name end
        n[name] = (n[name] or 0) + 1
    end
    for i, name in ipairs(order) do if n[name] > 1 then order[i] = format("%s (x%d)", name, n[name]) end end
    return table.concat(order, ", ")
end

--- Pure: the lines of /tw zguide why: the zone's median and threshold, then every quest judged, best first:
--- "kept|out|opens  Name: 1234 XP, 2300 yd, 54 XP/100 yd (chain 80)". `report` from ZG.Plan, `quests` its input.
local FAR_LEG = 5000 -- a leg this long is named in /tw zguide why (yards)
function ZG.WhyLines(report, quests, mapName)
    local out = {}
    if not (report and report.median) then return { L["No worth computed (option at 0, or no quest XP known)."] } end
    out[1] = format(L["Zone median: %.0f XP per 100 yards; threshold: %.0f."], report.median * 100, (report.min or 0) * 100)
    local rows = {}
    for _, q in ipairs(quests) do if report.info[q.id] then rows[#rows + 1] = { q = q, i = report.info[q.id] } end end
    table.sort(rows, function(a, b)
        local function key(i) return (i.xp and i.best and i.best ~= math.huge) and i.best or -1 end -- XP unknown: last
        local ra, rb = key(a.i), key(b.i)
        if ra ~= rb then return ra > rb end
        return a.q.id < b.q.id
    end)
    for _, r in ipairs(rows) do
        local i = r.i
        local tag = not i.keep and L["out"] or (i.unlock and L["opens"] or L["kept"])
        local line
        if not i.xp then line = format(L["%s: XP unknown, %d yd"], r.q.name, i.cost)
        else
            line = format(L["%s: %d XP, %d yd, %.0f XP/100 yd"], r.q.name, i.xp, i.cost, i.rate * 100)
            if i.best and i.best ~= math.huge and i.best > i.rate then line = line .. format(L[" (chain %.0f)"], i.best * 100) end
        end
        if i.far and i.far.d >= FAR_LEG then
            local what = ({ start = L["start"], objective = L["objective"], ["end"] = L["hand-in"] })[i.far.what] or ""
            line = line .. format(L["; longest leg %d yd (%s) on %s"], i.far.d, what, mapName and mapName(i.far.map) or ("#" .. tostring(i.far.map)))
        end
        if i.unknown then line = line .. format(L["; %d legs of unknown distance"], i.unknown) end
        out[#out + 1] = format("[%s] %s", tag, line)
    end
    return out
end

--- Pure: the text of a step.
function ZG.Describe(step)
    local who = step.place and step.place.npc and step.place.npc ~= "" and (" (" .. step.place.npc .. ")") or ""
    if step.t == "TAKE" then return format(L["Take %s"], step.name) .. who end
    if step.t == "TURN" then return format(L["Turn in %s"], step.name) .. who end
    if step.text then return format(L["%s (quest: %s)"], step.text, step.name) end
    return format(L["Finish %s"], step.name)
end

--- Pure: the hint line of a step: the quest's level, the level the plan expects you to be when it is not yours, and "on the way".
function ZG.Hint(step, level)
    local parts = { format(L["Quest level %d"], step.lv or 0) }
    if step.xp then parts[#parts + 1] = format(L["%s XP"], step.xp) end
    if step.unlock then parts[#parts + 1] = L["opens a better quest"] end
    if step.at and step.at > (level or 0) then parts[#parts + 1] = format(L["expected at level %d"], step.at) end
    if step.route then parts[#parts + 1] = L["on the way"] end
    if not step.place then parts[#parts + 1] = L["Position unknown"] end
    return table.concat(parts, "  ·  ")
end

----------------------------------------------------------------------
-- Questie: the quests of a zone
----------------------------------------------------------------------
--- Pure: is objective place `p` out of reach of the zone (another continent, or a map the game cannot place)? Such a place is a
--- spawn of the same creature / object somewhere else (an object used in several zones, a sub-zone spawn the map does not know):
--- the objective is kept without a place rather than sending the route across the world. `place(map, x, y)` -> { cont } | nil
--- (Navigation's N.Place, x and y in 0..1). An objective on another map of the same continent is kept.
function ZG.Away(zoneMap, p, place)
    if not (p and place) or p.map == zoneMap then return false end
    local z = place(zoneMap, 0.5, 0.5)
    if not z then return false end -- the zone itself cannot be placed: nothing to compare with
    local o = place(p.map, (p.x or 0) / 100, (p.y or 0) / 100)
    return not o or o.cont ~= z.cont
end

--- Distance in yards when the game can tell it: same continent (Navigation's world positions) or same map (a rough figure from the
--- map percent); 1e5 between continents; nil when a map cannot be placed (the rentability then leaves that leg out).
function ZG.KnownDistance(a, b)
    if a.key and a.key == b.key then return 0 end
    if a.map == b.map then return CW.DungeonGuide.Distance(a, b) end
    local N = CW.Modules.Get("Navigation")
    local pa = N and N.Place and N.Place(a.map, a.x / 100, a.y / 100)
    local pb = N and N.Place and N.Place(b.map, b.x / 100, b.y / 100)
    if not (pa and pb) then return nil end
    if pa.cont ~= pb.cont then return 1e5 end
    return ((pa.x - pb.x) ^ 2 + (pa.y - pb.y) ^ 2) ^ 0.5
end

--- Is quest `id` repeatable (reputation hand-ins: almost no XP, and never "done")? Questie's IsRepeatable, else its specialFlags bit 1.
local function repeatable(DB, id)
    if DB.IsRepeatable then local ok, r = pcall(DB.IsRepeatable, id); if ok then return r and true or false end end
    local f = DB.QueryQuestSingle(id, "specialFlags")
    return type(f) == "number" and f % 2 == 1
end
--- The quests of zone `zone` (a Guide.ZONES entry) the plan works on, or nil and why ("questie" | "empty"). Kept: those in your log,
--- those Questie says you can take (whatever their level: up to `ahead` levels above yours), those that wait only on quests of
--- the same list. Left out: repeatable quests, dungeon quests, group quests unless `group`, quests a profession or reputation gates.
function ZG.Collect(zone, level, ahead, group)
    local Gd, J = CW.Modules.Get("Guide"), CW.Modules.Get("Journal")
    if not (Gd and J and J.Qmod and Gd.QuestieState() == "ready") then return nil, "questie" end
    local ok, res = pcall(function()
        local DB, Jy, A, Z = J.Qmod("QuestieDB"), J.Qmod("QuestieJourney"), J.Qmod("ActiveQuests"), J.Qmod("ZoneDB")
        local complete, active, Q = Questie.db.char.complete or {}, A.GetAll() or {}, DB.QueryQuestSingle
        local QL = C_QuestLog
        local rows, set = {}, {}
        local function open(list)
            local out = {}
            for _, p in ipairs(list or {}) do if p and p > 0 and not complete[p] then out[#out + 1] = p end end
            return out
        end
        for id in pairs(Jy.zoneMap[zone.area] or {}) do
            if not complete[id] and not repeatable(DB, id) and not (DB.IsDungeonQuest and DB.IsDungeonQuest(id))
                and (group or not (DB.IsGroupQuest and DB.IsGroupQuest(id))) then
                local req, status = Q(id, "requiredLevel") or 0, nil
                local single, group2 = {}, {}
                if active[id] then status = "log"
                elseif req <= level + ahead then
                    if DB.IsDoable(id) then status = "avail"
                    elseif not (Q(id, "requiredSkill") or Q(id, "requiredMinRep") or Q(id, "requiredMaxRep")) then
                        local s0 = Q(id, "preQuestSingle") or {}
                        single, group2 = open(s0), open(Q(id, "preQuestGroup"))
                        if #single < #s0 then single = {} end -- one of them is done: that condition is met
                        if #single + #group2 > 0 then status = "next" end
                    end
                end
                if status then
                    local ref = J.QuestRef(id) or { id = id }
                    rows[#rows + 1] = { id = id, name = Q(id, "name") or ("#" .. id), level = Q(id, "questLevel") or req, req = req, status = status,
                        single = single, group = group2, excl = Q(id, "exclusiveTo"), starterId = ref.starterId, starterKind = ref.starterKind, starter = ref.starter,
                        ready = status == "log" and QL and QL.IsComplete and QL.IsComplete(id) or nil }
                    set[id] = true
                end
            end
        end
        -- a quest that waits on one outside the list can never be taken here: out, and what waited on it too
        local changed = true
        while changed do
            changed = false
            for _, q in ipairs(rows) do
                if set[q.id] and q.status == "next" then
                    local okAny = #q.single == 0
                    for _, p in ipairs(q.single) do if set[p] then okAny = true end end
                    local okAll = true
                    for _, p in ipairs(q.group) do if not set[p] then okAll = false end end
                    if not (okAny and okAll) then set[q.id] = nil; changed = true end
                end
            end
        end
        local out = {}
        for _, q in ipairs(rows) do
            if set[q.id] then
                if q.status ~= "log" then q.a = J.QuestPlace(q, false, zone.map) end
                q.b = J.QuestPlace(q, true, zone.map) -- a receiver standing in several zones: this one
                q.o = q.ready and {} or J.Objectives(q.id, zone.map)
                -- an area to reach (explore): Questie's triggerEnd = { text, { [areaId] = { { x, y } } } }
                local te = Q(q.id, "triggerEnd")
                if not q.ready and type(te) == "table" and type(te[2]) == "table" and Z and Z.GetUiMapIdByAreaId then
                    for area, pts in pairs(te[2]) do
                        local map, xy = Z:GetUiMapIdByAreaId(area), pts[1]
                        if map and xy and xy[1] then
                            q.o[#q.o + 1] = { text = type(te[1]) == "string" and te[1] or q.name, kind = "area", id = area,
                                place = { key = "area" .. q.id, map = map, x = xy[1], y = xy[2] } }
                            break
                        end
                    end
                end
                local N = CW.Modules.Get("Navigation")
                local place = N and N.Place
                for _, o in ipairs(q.o) do
                    if o.place and (o.place.inside or ZG.Away(zone.map, o.place, place)) then o.place = nil end -- inside a dungeon / elsewhere: no route there
                end
                out[#out + 1] = q
            end
        end
        table.sort(out, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.id < b.id end)
        return out
    end)
    if not ok then return nil, "questie" end
    if #res == 0 then return nil, "empty" end
    return res
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("ZoneGuide", {
    parent = "Guides", -- its widget and its options are the Guides module's
    category = "advisor", order = 6,
    title = L["Zone guide"],
    desc = L["Every quest of a zone in one route: the lowest levels first, the others when they are on the way. Started from the Advisor (Leveling > Quests)."],
    icon = "list",
    charDefaults = { area = nil, name = nil, i = 1, steps = nil, waiting = nil, worthless = nil },
})
CW.ZoneGuideModule = M

local QUEST_ICON = { TAKE = "quest_take", TURN = "quest_turn" }
local DGM = CW.DungeonGuideModule
local DG = CW.DungeonGuide
-- the dungeon guide's target button works on any step of this shape: its methods run on this module (own cache, same options)
M.TargetNames, M.NpcSet, M.ApplyTarget = DGM.TargetNames, DGM.NpcSet, DGM.ApplyTarget

local function context()
    local QL = C_QuestLog
    return {
        completed = function(id) return QL and QL.IsQuestFlaggedCompleted and QL.IsQuestFlaggedCompleted(id) or false end,
        inLog = function(id) return QL and QL.GetLogIndexForQuestID and (QL.GetLogIndexForQuestID(id) or 0) > 0 or false end,
        ready = function(id) return QL and QL.IsComplete and QL.IsComplete(id) or false end,
        objective = function(step) local o = DGM.LogObjective(step); if o then return o.finished and true or false end end,
    }
end

local function playerLevel() return UnitLevel and UnitLevel("player") or 1 end

--- The zone entry (Guide.ZONES) of area `area`.
local function zoneOf(area)
    local Gd = CW.Modules.Get("Guide")
    for _, z in ipairs(Gd and Gd.ZONES or {}) do if z.area == area then return z end end
end

--- Build the guide of zone `zone` (a Guide.ZONES entry) and start it. Returns true, or false and why ("questie" | "empty").
function M:Start(zone)
    local Gd = CW.Modules.Get("Guide")
    local level = playerLevel()
    local ahead = Gd and Gd.db and Gd.db.ahead or 5
    local quests, why = ZG.Collect(zone, level, ahead, self.db.groupQuests)
    if not quests then return false, why end
    local cur = UnitXP and UnitXP("player") or 0
    local steps, _, waiting, worthless, report = ZG.Plan(quests, {
        worth = self.db.zoneWorth, near = 60,
        level = level, xp = cur,
        need = function(l)
            if l == level and UnitXPMax then local n = UnitXPMax("player"); if n and n > 0 then return n end end
            return ZG.XP_TO_NEXT[l]
        end,
        questXP = function(q, l) return Gd.QuestXP(q.id, l) end,
        pos = DG.Here(), dist = DG.Distance, wdist = ZG.KnownDistance,
        home = function(p) return p.map == zone.map end,
    })
    if #steps == 0 then return false, "empty" end
    local c = self.cdb
    c.area, c.name, c.i, c.steps = zone.area, Gd.Name(zone), 1, steps
    local w = {}
    for _, id in ipairs(waiting) do for _, q in ipairs(quests) do if q.id == id then w[#w + 1] = q.req; break end end end
    c.waiting = #w > 0 and w or nil -- required levels of the quests the plan could not reach yet
    local names = {}
    for _, id in ipairs(worthless) do for _, q in ipairs(quests) do if q.id == id then names[#names + 1] = q.name; break end end end
    c.worthless = #names > 0 and names or nil -- left out as not worth their trip (the start message lists them)
    self.why = ZG.WhyLines(report, quests, function(map) -- /tw zguide why (this session only)
        local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
        return format("%s (%d)", info and info.name or "?", map)
    end)
    self.qset = nil
    CW.Guides:Activate(self)
    self:Update()
    if self.db.waypoint then self:Waypoint(true) end
    return true
end

local function say(t) print("|cffd4af37TemperedWorks:|r " .. t) end

--- What the Advisor's button does: switches Guides on when needed, builds and shows the guide, tells why when it cannot.
function M:Open(zone)
    if not self.enabled then CW.Modules.SetEnabled("Guides", true) end
    local ok, why = self:Start(zone)
    if not ok then
        say(why == "questie" and L["Install Questie to see the quests."] or L["No quest to do in this zone for now."])
        return false
    end
    say(format(L["Zone guide started: %s (%d steps)."], self.cdb.name, #self.cdb.steps))
    local out = self.cdb.worthless
    if out then
        say(format(L["Left out, not worth the trip (%d): %s"], #out, ZG.Names(out)))
        say(L["/tw zguide why: the XP and distance of every quest."])
    end
    return true
end

function M:Stop()
    local c = self.cdb
    c.area, c.name, c.i, c.steps, c.waiting, c.worthless, self.qset = nil, nil, 1, nil, nil, nil, nil
    self:Refresh()
end

--- Is the guide running on zone `area`?
function M:Running(area) return self.cdb.steps ~= nil and (area == nil or self.cdb.area == area) end

--- The quest ids of the running guide ({ [id] = true }), nil when it does not run (the automatic take / hand-in reads it).
function M:QuestSet()
    if not self.cdb.steps then return nil end
    self.qset = self.qset or DG.QuestSet(self.cdb.steps)
    return self.qset
end

function M:Waypoint(quiet)
    local step = self.cdb.steps and self.cdb.steps[self.cdb.i or 1]
    local p = step and step.place
    if not quiet and step and step.t == "DO" and step.target then -- Questie's own icons for the objective, on a click only (it opens the map)
        local J = CW.Modules.Get("Journal")
        if J and J.ShowOnMap then pcall(J.ShowOnMap, { starterKind = step.target.kind, starterId = step.target.id }) end
    end
    if p and CW.Sources.SetWaypoint({ map = p.map, x = p.x, y = p.y, npc = p.npc or step.text or step.name or self.cdb.name }) then return true end
    if not quiet and step then say(L["No NPC position known for this step (Questie is needed)."]) end
    return false
end

function M:Update()
    local steps = self.cdb.steps
    if steps then
        local i = DG.Resume(steps, self.cdb.i, context())
        if i ~= self.cdb.i then
            self.cdb.i = i
            if self.db.waypoint then self:Waypoint(true) end
        end
    end
    self:Refresh()
end

function M:Jump(i)
    local steps = self.cdb.steps
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, i))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

function M:Move(delta) self:Jump((self.cdb.i or 1) + delta) end

--- The objective area of the current step on the world map (NavMap), when this guide is the one shown.
function M:UpdateZone()
    local NM = CW.NavMap
    if not NM then return end
    local act = CW.Guides.Active()
    if act and act.mod ~= self then self.zoneKey = false; return end
    local steps = self.cdb.steps
    local step = steps and self.db.zone and self.enabled and steps[self.cdb.i or 1]
    local key = step and step.t == "DO" and step.target and (step.q .. ":" .. step.target.kind .. step.target.id) or nil
    if key == self.zoneKey then if key then NM.Ensure() end return end
    self.zoneKey = key
    if not key then NM.zone = nil; return end
    local J = CW.Modules.Get("Journal")
    local spawns = J and J.ObjectiveSpawns(step.target) or {}
    local area = self.cdb.area
    local z = area and zoneOf(area)
    if z then -- the spawns of this zone only, when it has some
        local here = {}
        for _, s in ipairs(spawns) do if s.map == z.map then here[#here + 1] = s end end
        if #here > 0 then spawns = here end
    end
    NM.zone = #spawns > 0 and spawns or nil
    NM.zoneInfo = { text = step.text, quest = step.name }
    NM.Ensure()
end

function M:Refresh()
    self:UpdateZone()
    CW.Guides:Refresh()
end

function M:OnInit() self.db = CW.Guides.db end -- the options are the Guides module's

function M:OnEnable()
    CW.Guides.Register(self, {
        steps = function() return M.cdb.steps end,
        index = function() return M.cdb.i end,
        title = function(i, n) return format(L["%s guide: step %d of %d"], M.cdb.name or "", i, n) end,
        describe = function(step)
            local text = ZG.Describe(step)
            local cur = M.cdb.steps and M.cdb.steps[M.cdb.i or 1]
            local o = step == cur and step.t == "DO" and DGM.LogObjective(step)
            if o and (o.numRequired or 0) > 0 then
                text = text .. "  " .. Theme.Hex(o.finished and "done" or "goldBright") .. format("%d/%d", o.numFulfilled or 0, o.numRequired) .. "|r"
            end
            return text
        end,
        hint = function(step) return ZG.Hint(step, playerLevel()), step.route and "goldBright" or "muted" end,
        icon = function(step)
            local q = QUEST_ICON[step.t]
            return { tex = Theme.IconPath(q or "pin"), tint = q and "goldBright" or "gold" }
        end,
        listIcon = function(step) return Theme.IconPath(QUEST_ICON[step.t] or "pin") end,
        canMap = function(step) return step.place ~= nil end,
        onMove = function(d) M:Move(d) end,
        onJump = function(i) M:Jump(i) end,
        onMap = function() M:Waypoint() end,
        onStop = function() M:Stop() end,
        -- the dungeon guide's target button (it registers it): shown again here for a creature or a quest giver
        after = function(step) M:ApplyTarget(step); M:UpdateZone() end,
    })
    self:Update()
end
function M:OnOption() self.zoneKey = nil; self:Refresh() end
function M:OnDisable() self.zoneKey = nil; CW.Guides:Refresh() end

for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED" }) do M:On(ev, function(self) self:Update() end) end

--- A level up: when quests were waiting on a level now reached, the plan is built again from where you are.
M:On("PLAYER_LEVEL_UP", function(self, _, level)
    local c = self.cdb
    if not (c.steps and c.waiting) then return end
    level = level or playerLevel()
    local reached = false
    for _, req in ipairs(c.waiting) do if req <= level then reached = true end end
    local zone = reached and zoneOf(c.area)
    if not zone then return end
    local function rebuild()
        if self:Start(zone) then say(format(L["Zone guide rebuilt: new quests at level %d."], level)) end
    end
    if C_Timer and C_Timer.After then C_Timer.After(1, rebuild) else rebuild() end -- Questie updates what you can take first
end)

--- /tw zguide: the guide of the zone you are in; /tw zguide stop.
CW.Modules.RegisterCommand(M, "zguide", function(self, arg)
    if arg == "stop" then self:Stop(); say(L["Zone guide stopped."]); return end
    if arg == "why" then
        if not self.why then say(L["Start a zone guide first (the details are kept until the next /reload)."]); return end
        for _, line in ipairs(self.why) do say(line) end
        return
    end
    local Gd = CW.Modules.Get("Guide")
    local map = Gd and Gd.CurrentMap()
    for _, z in ipairs(Gd and Gd.ZONES or {}) do
        if z.map == map then self:Open(z); return end
    end
    say(L["This zone has no zone guide."])
end)
