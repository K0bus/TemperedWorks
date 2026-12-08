local ADDON_NAME, CW = ...
local L = CW.L

-- Profession guide logic (pure: no frames, no game calls except through `env` / `ctx`). A guide is the executable form of a
-- profession ROUTE (the player's own route, or the cheapest one AutoRoute finds): Build() turns each route step into what to
-- learn, buy, gather and craft, from the shipped source data (Data/RecipeSources.lua, Data/ReagentSources.lua, trainers) and
-- Questie. It is computed here, in the addon, never by the Data Hub. See Modules/ProfGuide.lua for the widget. Step shapes:
--   { t = "LEARN",  r = recipe, g = trainer group | n = { npc ids } | i = the recipe item to use (bought just before) }
--   { t = "BUY",    i = item, q = count, n = { vendor npc ids } | ah = true }   (ah: bought at the auction house)
--   { t = "GATHER", i = item, q = count, o = { world object ids } }
--   { t = "MAKE",   r = recipe, i = item, q = count in the bags to reach, b = how many to make }   (a material the profession crafts itself)
--   { t = "CRAFT",  r = recipe, u = skill to reach }
--   { t = "MAIL",   items = { { i = item, q = count to hold } } }   (what was bought at the auction house comes by mail)
--   { t = "BANK",   items = { { i = item, q = count to hold } } }   (what you keep in the bank has to come out)
--   { t = "RANK",   k = rank number, cap = the skill cap it raises to, fee = copper, lvl = character level it asks }   (a profession rank, from its trainer)
-- `c` on every step = lowest confidence of the data behind it (0 unknown .. 4 seen in game).
local PG = {}
CW.ProfGuide = PG

local format, ipairs, type = string.format, ipairs, type

--- Icon of each step type (our own artwork, Art/Icon): what the player is asked to do.
PG.ICON = { LEARN = "micro_book", RANK = "micro_book", MAIL = "mail", BANK = "bag", BUY = "micro_store", GATHER = "bag", MAKE = "gear", CRAFT = "micro_prof",
            SELL = "coin_gold", QUEST = "micro_quest", GOTO = "pin" }
--- A recipe learned by doing a quest shows the quest icon.
function PG.IconFor(step)
    if step.t == "BUY" and step.ah then return PG.ICON.SELL end
    return (step.t == "LEARN" and step.qn) and PG.ICON.QUEST or PG.ICON[step.t] or "list"
end

-- confidence of a step (same scale as the Data Hub): 4 seen in game, 2 community data, 1 shipped Classic data, 0 unknown
PG.CONF = { verified = 4, unconfirmed = 2, shipped = 1, unknown = 0 }

--- route = { startSkill, steps = { { id = recipe, to = skill to reach } } }
--- env = { ranks() -> { [rank number] = { fee, skill, level } } | nil, cap() -> the player's current skill cap (75, 150...), (optional: without them no RANK step),
---         thresholds(id) -> { yellow, green, grey }, chance(x, th) -> 0..1, recipe(id) -> { r = { {item, qty} }, ri = { items },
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
                              i = l and l.kind == "item" and l.item or nil, c = l and l.c or PG.CONF.unknown }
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
        local src = env.reagent(item) or { kind = "BUY", ah = true, c = PG.CONF.unknown } -- no gathering: the auction house
        local st = { t = src.kind, i = item, q = n, b = rest ~= n and rest or nil, c = src.c, m = true } -- m: a material (PG.Group may merge it)
        if src.kind == "BUY" then st.n, st.ah = src.n, src.ah else st.o = src.o end
        steps[#steps + 1] = st
        return src.c
    end

    -- Ranks: a step that goes past the skill cap needs the next rank first (learned from its trainer once the skill asks for it, 50
    -- for the second): the step is split there when the skill is not reached yet. Rank k raises the cap to 75 * k.
    local queue = {}
    for i, rs in ipairs(route.steps or {}) do queue[i] = rs end
    local ranks = env.ranks and env.ranks() or nil
    local cap = env.cap and env.cap() or 75
    local qi = 1
    while qi <= #queue do
        local rs = queue[qi]
        local to = rs.to
        local k = cap % 75 == 0 and cap / 75 + 1
        local rk = to and ranks and k and cap < to and ranks[k]
        if rk and rk.skill <= from then
            steps[#steps + 1] = { t = "RANK", k = k, cap = cap + 75, fee = rk.fee, lvl = rk.level, c = PG.CONF.shipped }
            cap = cap + 75
        elseif rk and rk.skill < to then
            table.insert(queue, qi + 1, { id = rs.id, to = to })
            queue[qi] = { id = rs.id, to = rk.skill }
        else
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
            qi = qi + 1
        end
    end
    return steps
end

--- What a click on the guide card does, from what is open now (the card is the step's button, as in Crafter's Journal's banner).
--- ctx = { auction = the auction house is open, merchant = a vendor window is open, trainer = a trainer window is open,
---         profession = the step's profession window is open, has(item) = the bags hold it }.
--- Returns { kind }: "craft" (CRAFT / MAKE with the window open), "open" (the profession window is not open), "auction" (buy it there),
--- "ah-closed" (an auction house purchase with the window closed), "merchant", "trainer", "use" (a recipe item in the bags: use it),
--- "go" (mark the way to the NPC; close enough, target it), "none".
--- An addon cannot open an auction house or a vendor window (no interact call): the closest is marking the NPC and targeting it.
function PG.Action(step, ctx)
    ctx = ctx or {}
    if not step then return { kind = "none" } end
    local t = step.t
    if t == "CRAFT" or t == "MAKE" then return { kind = ctx.profession and "craft" or "open" } end
    if t == "BUY" then
        if step.ah then return { kind = ctx.auction and "auction" or "ah-closed" } end
        return { kind = ctx.merchant and "merchant" or "go" }
    end
    if t == "LEARN" then
        if step.i and ctx.has and ctx.has(step.i) then return { kind = "use" } end
        return { kind = ctx.trainer and "trainer" or "go" }
    end
    if t == "RANK" then return { kind = ctx.trainer and "trainer" or "go" } end
    if t == "MAIL" then return { kind = ctx.mail and "mail" or "go" } end
    if t == "BANK" then return { kind = ctx.bank and "bank" or "bank-closed" } end
    return { kind = "go" }
end

--- Purchases made at the auction house arrive by mail: they count for the guide as soon as they are bought, until they show up in the
--- bags (Crafter's Journal's "on the way"). list = { { item, n, base, t } }: `n` bought at time `t` when the bags held `base`.
--- Returns the credit for `item` and drops what has arrived or expired (`ttl` seconds, a day by default). have(item) = count held now.
function PG.OnWay(list, item, now, have, ttl)
    local left = 0
    for i = #list, 1, -1 do
        local e = list[i]
        if type(e) ~= "table" or not e.item or now - (e.t or 0) > (ttl or 86400) then
            table.remove(list, i)
        else
            local held = have(e.item)
            if held < (e.base or 0) then e.base = held end -- you spent some of what you had
            local credit = (e.n or 0) - math.max(0, held - (e.base or 0))
            if credit <= 0 then table.remove(list, i)
            elseif e.item == item then left = left + credit end
        end
    end
    return left
end

--- What a BANK step takes out of the bank: { { i, n } } = for each item the bags fall short of, what the bank holds up to the need;
--- and `short` = true when the bags and the bank together still fall short. bags(item), bank(item) = counts.
function PG.BankPlan(step, bags, bank)
    local take, short = {}, false
    for _, it in ipairs(step.items or {}) do
        local missing = it.q - (bags(it.i) or 0)
        if missing > 0 then
            local n = math.min(missing, bank(it.i) or 0)
            if n > 0 then take[#take + 1] = { i = it.i, n = n } end
            if n < missing then short = true end
        end
    end
    return take, short
end

--- Buying mode, applied to a built guide: "step" leaves each craft step's purchases where they are; "stage" merges the purchases of a
--- stage (the skills between two profession ranks, a trainer trip apart) into one step per item at the start of the stage; "route" merges
--- them all at the start. Whatever the mode, a MAIL step follows each run of auction house purchases (they arrive by mail).
--- Materials only (`m`): patterns and recipes keep their place. The amount of a merged step is what has to be held at once.
function PG.Group(steps, mode)
    local out = {}
    if mode == "stage" or mode == "route" then
        local groups = { { first = nil, buys = {}, order = {}, rest = {} } }
        for _, st in ipairs(steps) do
            local g = groups[#groups]
            if st.t == "RANK" and mode == "stage" then
                g = { first = st, buys = {}, order = {}, rest = {} }
                groups[#groups + 1] = g
            elseif st.t == "BUY" and st.m then
                local key = st.i .. (st.ah and ":ah" or ":v")
                local b = g.buys[key]
                if not b then
                    b = { t = "BUY", i = st.i, q = 0, ah = st.ah, n = st.n, c = st.c, m = true }
                    g.buys[key] = b
                    g.order[#g.order + 1] = b
                end
                b.q = b.q + (st.b or st.q)
                if st.c and (not b.c or st.c < b.c) then b.c = st.c end
            else
                g.rest[#g.rest + 1] = st
            end
        end
        for _, g in ipairs(groups) do
            if g.first then out[#out + 1] = g.first end
            for _, b in ipairs(g.order) do out[#out + 1] = b end
            for _, st in ipairs(g.rest) do out[#out + 1] = st end
        end
    else
        for i, st in ipairs(steps) do out[i] = st end
    end
    -- after each run of material purchases: a MAIL step when some were bought at the auction house (they come by mail), then a BANK
    -- step (done at once when the bags already hold everything; otherwise it says what to take out of the bank)
    local res, run, ahRun = {}, {}, {}
    local function flush()
        if #ahRun > 0 then res[#res + 1] = { t = "MAIL", items = ahRun, c = PG.CONF.verified } end
        if #run > 0 then res[#res + 1] = { t = "BANK", items = run, c = PG.CONF.verified } end
        run, ahRun = {}, {}
    end
    for _, st in ipairs(out) do
        if st.t == "BUY" and st.m then
            res[#res + 1] = st
            run[#run + 1] = { i = st.i, q = st.b or st.q }
            if st.ah then ahRun[#ahRun + 1] = { i = st.i, q = st.b or st.q } end
        else
            flush()
            res[#res + 1] = st
        end
    end
    flush()
    return res
end

--- Is a step already satisfied? ctx = { skill(line) -> rank, knows(recipe) -> bool, count(item) -> number }.
function PG.StepDone(step, ctx, line)
    if step.t == "LEARN" then return ctx.knows(step.r) and true or false end
    if step.t == "RANK" then return ctx.cap ~= nil and (ctx.cap(line) or 0) >= step.cap end
    if step.t == "MAIL" then -- done when nothing bought at the auction house is still on its way (else: when it is in the bags)
        for _, it in ipairs(step.items or {}) do
            if ctx.onWay then
                if (ctx.onWay(it.i) or 0) > 0 then return false end
            elseif (ctx.bags and ctx.bags(it.i) or 0) < it.q then return false end
        end
        return true
    end
    if step.t == "BANK" then
        if not ctx.bags then return false end
        for _, it in ipairs(step.items or {}) do if (ctx.bags(it.i) or 0) < it.q then return false end end
        return true
    end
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
    if step.t == "BUY" then return format(step.ah and L["Buy %d x %s at the auction house"] or L["Buy %d x %s"], step.b or step.q, it) end
    if step.t == "GATHER" then return format(L["Gather %d x %s"], step.b or step.q, it) end
    if step.t == "MAKE" then return format(L["Make %d x %s (%s)"], step.b or step.q, it, (names.recipe and names.recipe(step.r)) or format(L["recipe %d"], step.r)) end
    if step.t == "CRAFT" then return format(L["Craft %s until skill %d"], r, step.u) end
    if step.t == "RANK" then return format(L["Train the next rank: skill cap %d"], step.cap) end
    if step.t == "MAIL" then
        local parts = {}
        for k, it in ipairs(step.items or {}) do
            if k > 3 then parts[#parts + 1] = "..."; break end
            parts[#parts + 1] = format("%d x %s", it.q, (names.item and names.item(it.i)) or format(L["item %d"], it.i))
        end
        return format(L["Collect your mail: %s"], table.concat(parts, ", "))
    end
    if step.t == "BANK" then
        local function list(entries, field)
            local parts = {}
            for k, e in ipairs(entries) do
                if k > 3 then parts[#parts + 1] = "..."; break end
                parts[#parts + 1] = format("%d x %s", e[field], (names.item and names.item(e.i)) or format(L["item %d"], e.i))
            end
            return table.concat(parts, ", ")
        end
        if names.bags and names.bank then
            local take, short = PG.BankPlan(step, names.bags, names.bank)
            if #take > 0 then return format(L["Take from the bank: %s"], list(take, "n")) end
            if short then return format(L["Get the items in your bags: %s"], list(step.items or {}, "q")) end
        end
        return format(L["Take from the bank: %s"], list(step.items or {}, "q"))
    end
    return step.t
end

--- NPC ids a step points to: its own list, or the NPCs of its trainer group.
function PG.Targets(step, trainerGroups)
    if step.n then return step.n end
    if step.g and trainerGroups then return trainerGroups[step.g] or {} end
    return {}
end

--- Closest of `places` ({ map, x, y }): by `dist` (yards, aligned with places, nil where unknown) first, then, on the player's map, by
--- the straight line in percent of the map, then the first of the list. pos = { map, x, y } of the player (percent) or nil.
function PG.Closest(places, dist, pos)
    local best, bd
    for i, p in ipairs(places or {}) do
        local d = dist and dist[i]
        if not d and pos and pos.map == p.map and pos.x and p.x then
            d = 1e6 + ((p.x - pos.x) ^ 2 + (p.y - pos.y) ^ 2) ^ 0.5 -- (after every place whose distance in yards is known)
        end
        d = d or 1e9 + i
        if not bd or d < bd then best, bd = p, d end
    end
    return best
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
