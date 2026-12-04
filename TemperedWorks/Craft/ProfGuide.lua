local ADDON_NAME, CW = ...
local L = CW.L

-- Profession guide logic (pure: no frames, no game calls except through `env` / `ctx`). A guide is the executable form of a
-- profession ROUTE (the player's own route, or the cheapest one AutoRoute finds): Build() turns each route step into what to
-- learn, buy, gather and craft, from the shipped source data (Data/RecipeSources.lua, Data/ReagentSources.lua, trainers) and
-- Questie. It is computed here, in the addon, never by the Data Hub. See Modules/ProfGuide.lua for the widget. Step shapes:
--   { t = "LEARN",  r = recipe, g = trainer group | n = { npc ids } }
--   { t = "BUY",    i = item, q = count, n = { vendor npc ids } }
--   { t = "GATHER", i = item, q = count, o = { world object ids } }
--   { t = "MAKE",   r = recipe, i = item, q = count in the bags to reach, b = how many to make }   (a material the profession crafts itself)
--   { t = "CRAFT",  r = recipe, u = skill to reach }
-- `c` on every step = lowest confidence of the data behind it (0 unknown .. 4 seen in game).
local PG = {}
CW.ProfGuide = PG

local format, ipairs, type = string.format, ipairs, type

--- Icon of each step type (our own artwork, Art/Icon): what the player is asked to do.
PG.ICON = { LEARN = "micro_book", BUY = "micro_store", GATHER = "bag", MAKE = "gear", CRAFT = "micro_prof",
            SELL = "coin_gold", QUEST = "micro_quest", GOTO = "pin" }
--- A recipe learned by doing a quest shows the quest icon.
function PG.IconFor(step) return (step.t == "LEARN" and step.qn) and PG.ICON.QUEST or PG.ICON[step.t] or "list" end

-- confidence of a step (same scale as the Data Hub): 4 seen in game, 2 community data, 1 shipped Classic data, 0 unknown
PG.CONF = { verified = 4, unconfirmed = 2, shipped = 1, unknown = 0 }

--- route = { startSkill, steps = { { id = recipe, to = skill to reach } } }
--- env = { thresholds(id) -> { yellow, green, grey }, chance(x, th) -> 0..1, recipe(id) -> { r = { {item, qty} }, ri = { items },
---           out = item made, qty = how many },
---         known(id) -> bool, learn(id) -> { kind = "trainer" | "item", item?, n? = { npc ids }, c } | nil,
---         reagent(item) -> { kind = "BUY" | "GATHER", n? | o? = { ids }, c },
---         maker(item, skill) -> { id = recipe, qty = made per craft } | nil   -- the profession makes it itself, and that is the better way }
--- Returns the step list, in route order: LEARN, BUY, GATHER, MAKE (a material the profession crafts itself) and CRAFT.
--- What a craft produces is kept in stock and used by later steps before anything is bought, so a material you level on
--- (bolts of cloth) is not bought again further on.
function PG.Build(route, env)
    local steps, learned, stock = {}, {}, {}
    local from = route.startSkill or 1

    local function learn(id)
        if learned[id] or env.known(id) then learned[id] = true; return end
        learned[id] = true
        local l = env.learn(id)
        if l and l.kind == "item" then steps[#steps + 1] = { t = "BUY", i = l.item, q = 1, n = l.n, c = l.c } end
        steps[#steps + 1] = { t = "LEARN", r = id, n = l and l.kind == "trainer" and l.n or nil, qn = l and l.kind == "quest" and l.qn or nil,
                              c = l and l.c or PG.CONF.unknown }
    end

    -- get `n` of `item` for a craft at `skill`: stock first, then make it (when that is better) or buy / gather it
    local function need(item, n, skill, depth)
        local have = stock[item] or 0
        local use = math.min(have, n)
        stock[item] = have - use
        local rest = n - use
        if rest <= 0 then return 4 end
        local mk = depth < 2 and env.maker and env.maker(item, skill)
        if mk then
            local crafts = math.ceil(rest / mk.qty)
            learn(mk.id)
            local conf = 4
            for _, rg in ipairs((env.recipe(mk.id) or {}).r or {}) do
                local c = need(rg[1], crafts * rg[2], skill, depth + 1)
                if c < conf then conf = c end
            end
            steps[#steps + 1] = { t = "MAKE", r = mk.id, i = item, q = n, b = rest, c = conf }
            stock[item] = (stock[item] or 0) + crafts * mk.qty - rest
            return conf
        end
        local src = env.reagent(item) or { kind = "GATHER", c = PG.CONF.unknown }
        local st = { t = src.kind, i = item, q = n, b = rest ~= n and rest or nil, c = src.c }
        if src.kind == "BUY" then st.n = src.n else st.o = src.o end
        steps[#steps + 1] = st
        return src.c
    end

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
            learn(rs.id)
            local conf = 4
            for _, rg in ipairs(d and d.r or {}) do
                local c = need(rg[1], crafts * rg[2], from, 0)
                if c < conf then conf = c end
            end
            steps[#steps + 1] = { t = "CRAFT", r = rs.id, u = to, c = conf }
            if d and d.out then stock[d.out] = (stock[d.out] or 0) + crafts * (d.qty or 1) end
            from = to
        end
    end
    return steps
end

--- Is a step already satisfied? ctx = { skill(line) -> rank, knows(recipe) -> bool, count(item) -> number }.
function PG.StepDone(step, ctx, line)
    if step.t == "LEARN" then return ctx.knows(step.r) and true or false end
    if step.t == "CRAFT" then return (ctx.skill(line) or 0) >= step.u end
    if step.t == "BUY" or step.t == "GATHER" or step.t == "MAKE" then return (ctx.count(step.i) or 0) >= step.q end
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
    if step.t == "LEARN" then return step.qn and format(L["Learn %s (quest: %s)"], r, step.qn) or format(L["Learn %s"], r) end
    if step.t == "BUY" then return format(L["Buy %d x %s"], step.b or step.q, it) end
    if step.t == "GATHER" then return format(L["Gather %d x %s"], step.b or step.q, it) end
    if step.t == "MAKE" then return format(L["Make %d x %s (%s)"], step.b or step.q, it, (names.recipe and names.recipe(step.r)) or format(L["recipe %d"], step.r)) end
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
        if p and p.map and p.x then -- a position we can mark
            local d
            if pos and pos.map == p.map and pos.x then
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
