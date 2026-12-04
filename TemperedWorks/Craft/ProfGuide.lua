local ADDON_NAME, CW = ...
local L = CW.L

-- Profession guide logic (pure: no frames, no game calls except through `env` / `ctx`). A guide is the executable form of a
-- profession ROUTE (the player's own route, or the cheapest one AutoRoute finds): Build() turns each route step into what to
-- learn, buy, gather and craft, from the shipped source data (Data/RecipeSources.lua, Data/ReagentSources.lua, trainers) and
-- Questie. It is computed here, in the addon, never by the Data Hub. See Modules/ProfGuide.lua for the widget. Step shapes:
--   { t = "LEARN",  r = recipe, g = trainer group | n = { npc ids } }
--   { t = "BUY",    i = item, q = count, n = { vendor npc ids } }
--   { t = "GATHER", i = item, q = count, o = { world object ids } }
--   { t = "CRAFT",  r = recipe, u = skill to reach }
-- `c` on every step = lowest confidence of the data behind it (0 unknown .. 4 seen in game).
local PG = {}
CW.ProfGuide = PG

local format, ipairs, type = string.format, ipairs, type

-- confidence of a step (same scale as the Data Hub): 4 seen in game, 2 community data, 1 shipped Classic data, 0 unknown
PG.CONF = { verified = 4, unconfirmed = 2, shipped = 1, unknown = 0 }

--- route = { startSkill, steps = { { id = recipe, to = skill to reach } } }
--- env = { thresholds(id) -> { yellow, green, grey }, chance(x, th) -> 0..1, recipe(id) -> { r = { {item, qty} }, ri = { items } },
---         known(id) -> bool, learn(id) -> { kind = "trainer" | "item", item?, n? = { npc ids }, c } | nil,
---         reagent(item) -> { kind = "BUY" | "GATHER", n? | o? = { ids }, c } }
--- Returns the step list (LEARN / BUY / GATHER / CRAFT), in route order.
function PG.Build(route, env)
    local steps, learned = {}, {}
    local from = route.startSkill or 1
    for _, rs in ipairs(route.steps or {}) do
        local to = rs.to
        if to and to > from then
            local th = env.thresholds(rs.id)
            local d = env.recipe(rs.id)
            local crafts = 0
            for x = from, to - 1 do
                local p = th and env.chance(x, th)
                crafts = crafts + ((p and p > 0) and 1 / p or 1)
            end
            crafts = math.ceil(crafts)
            if not learned[rs.id] and not env.known(rs.id) then
                local l = env.learn(rs.id)
                if l and l.kind == "item" then
                    steps[#steps + 1] = { t = "BUY", i = l.item, q = 1, n = l.n, c = l.c }
                end
                steps[#steps + 1] = { t = "LEARN", r = rs.id, n = l and l.kind == "trainer" and l.n or nil, c = l and l.c or PG.CONF.unknown }
            end
            learned[rs.id] = true
            local conf = 4
            for _, rg in ipairs(d and d.r or {}) do
                local src = env.reagent(rg[1]) or { kind = "GATHER", c = PG.CONF.unknown }
                local st = { t = src.kind, i = rg[1], q = crafts * rg[2], c = src.c }
                if src.kind == "BUY" then st.n = src.n else st.o = src.o end
                steps[#steps + 1] = st
                if src.c < conf then conf = src.c end
            end
            steps[#steps + 1] = { t = "CRAFT", r = rs.id, u = to, c = conf }
        end
        if to and to > from then from = to end
    end
    return steps
end

--- Is a step already satisfied? ctx = { skill(line) -> rank, knows(recipe) -> bool, count(item) -> number }.
function PG.StepDone(step, ctx, line)
    if step.t == "LEARN" then return ctx.knows(step.r) and true or false end
    if step.t == "CRAFT" then return (ctx.skill(line) or 0) >= step.u end
    if step.t == "BUY" or step.t == "GATHER" then return (ctx.count(step.i) or 0) >= step.q end
    return false
end

--- Index of the step to show: from `from` on, skipping what is already done. A craft step whose skill the player already
--- has passed ends everything before it (a guide started late, or the profession levelled some other way).
function PG.Resume(steps, from, ctx, line)
    local i = from or 1
    for j = #steps, i, -1 do
        if steps[j].t == "CRAFT" and (ctx.skill(line) or 0) >= steps[j].u then i = j + 1; break end
    end
    while i <= #steps and PG.StepDone(steps[i], ctx, line) do i = i + 1 end
    return i
end

--- One line for a step. names = { recipe = function(id) -> name|nil, item = function(id) -> name|nil }.
function PG.Describe(step, names)
    local r = step.r and ((names.recipe and names.recipe(step.r)) or format(L["recipe %d"], step.r))
    local it = step.i and ((names.item and names.item(step.i)) or format(L["item %d"], step.i))
    if step.t == "LEARN" then return format(L["Learn %s"], r) end
    if step.t == "BUY" then return format(L["Buy %d x %s"], step.q, it) end
    if step.t == "GATHER" then return format(L["Gather %d x %s"], step.q, it) end
    if step.t == "CRAFT" then return format(L["Craft %s until skill %d"], r, step.u) end
    return step.t
end

--- NPC ids a step points to: its own list, or the NPCs of its trainer group.
function PG.Targets(step, trainerGroups)
    if step.n then return step.n end
    if step.g and trainerGroups then return trainerGroups[step.g] or {} end
    return {}
end

--- Closest located NPC among `ids`. place(id) -> { map, x, y, ... } | nil; pos = { map, x, y } of the player (or nil).
--- Another map counts as far away, in list order; with no position the first located one wins.
function PG.Nearest(ids, place, pos)
    local best, bestD
    for k, id in ipairs(ids) do
        local p = place(id)
        if p and p.map then
            local d
            if pos and pos.map == p.map and pos.x and p.x then
                local dx, dy = p.x - pos.x, p.y - pos.y
                d = (dx * dx + dy * dy) ^ 0.5
            else
                d = 1000 + k
            end
            if not best or d < bestD then best, bestD = p, d end
        end
    end
    return best
end
