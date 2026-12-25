local ADDON_NAME, CW = ...
local L = CW.L

-- DungeonGuide: the order in which to do the quests of a dungeon, as a step-by-step guide shown in a HUD widget. Quests come from
-- the Journal (J.Quests, prerequisites included). The plan is pure (DG.Plan): pick up everything that can be picked up first, place
-- by place (nearest next, so no trip is made twice; a quest's objectives only once nothing is left to take), do the prerequisites' hand-ins, go into the dungeon once for all its quests, then
-- hand in. Steps are done by themselves when the quest log says so. Saved per character.
--   { t = "TAKE" | "TURN", q = quest id, name, place = { key, map, x, y, npc, inside } | nil }
--   { t = "DUNGEON", qs = { quest ids }, names = { ... }, place = the entrance }   (go in: done once inside)
--   { t = "DO", q, name, text, target, place, inside = true, boss } one per objective to do inside, in the order of the bosses (a
--   quest with no objective known: one step without target, done when the quest log says the quest is complete)
local Theme = CW.Theme
local format, ipairs = string.format, ipairs

local DG = {}
CW.DungeonGuide = DG

--- Pure: the steps for `quests` (J.Quests rows plus `a` / `b`, the places where each starts / is handed in).
--- env = { level, pos = place the player stands at | nil, dungeon = entrance place, dist(a, b) -> number,
---         rank(objective) -> number | nil (where it is done in the dungeon: 0 the trash, n the n-th boss), boss(objective) -> name | nil }
--- Returns steps, skipped (ids of the quests the plan could not place: a prerequisite too high, no way to take them).
--- shortcut: an objective's place is where most of its spawns are (not the nearest cluster), and the nearest-next order only knows
--- straight-line distances.
function DG.Plan(quests, env)
    local by, ok, done, taken, complete = {}, {}, {}, {}, {}
    for _, q in ipairs(quests) do by[q.id] = q end
    for _, q in ipairs(quests) do
        ok[q.id] = q.status ~= "done" and (q.req or 0) <= (env.level or 0)
        if q.status == "done" then done[q.id] = true elseif q.status == "log" then taken[q.id] = true end
    end
    -- only the prerequisites Questie lists for this player count (other faction variants are absent from `by`)
    local function met(q, have)
        local anyOf, seen = false, false
        for _, p in ipairs(q.single or {}) do if by[p] then seen = true; if have(p) then anyOf = true end end end
        if seen and not anyOf then return false end
        for _, p in ipairs(q.group or {}) do if by[p] and not have(p) then return false end end
        return true
    end
    local changed = true
    while changed do -- a quest whose chain cannot be done (a prerequisite too high) goes too
        changed = false
        for _, q in ipairs(quests) do
            if ok[q.id] and not met(q, function(p) return done[p] or ok[p] end) then ok[q.id] = false; changed = true end
        end
    end
    local steps, pos = {}, env.pos
    local function inside(p) return p and p.inside end
    local function dist(p) return (pos and p) and env.dist(pos, p) or (p and 0 or 1e9) end
    local function haveDone(p) return done[p] end

    -- objectives (q.o = { { text, kind, id, place } }, from Questie): those with a place outside the dungeon are done on the way
    -- (a DO step each), the others (inside it, or without a known place) are done in the dungeon visit
    local didObj = {} -- [quest id][index] = true
    local function outsideObj(o) return o.place and not o.place.inside end
    local function outsideLeft(q)
        local left = {}
        for i, o in ipairs(q.o or {}) do if outsideObj(o) and not (didObj[q.id] and didObj[q.id][i]) then left[#left + 1] = i end end
        return left
    end
    local function needsDungeon(q) -- a quest of the dungeon with something to do in it (or nothing known: assume it)
        if q.pre then return false end
        if not q.o or #q.o == 0 then return true end
        for _, o in ipairs(q.o) do if not outsideObj(o) then return true end end
        return false
    end
    local function readyToTurn(q) return taken[q.id] and not done[q.id] and #outsideLeft(q) == 0 and (not needsDungeon(q) or complete[q.id]) end

    local function actions() -- what can be done outside the dungeon right now
        local out = {}
        for _, q in ipairs(quests) do
            if ok[q.id] and not done[q.id] then
                if not taken[q.id] then
                    if met(q, haveDone) and not inside(q.a) then out[#out + 1] = { k = "TAKE", q = q, p = q.a } end
                else
                    for _, i in ipairs(outsideLeft(q)) do out[#out + 1] = { k = "DO", q = q, p = q.o[i].place, i = i } end
                    if readyToTurn(q) and not inside(q.b) then out[#out + 1] = { k = "TURN", q = q, p = q.b } end
                end
            end
        end
        return out
    end
    local function emit(k, q, p, i)
        local st = { t = k, q = q.id, name = q.name, place = p }
        if k == "DO" then
            local o = q.o[i]
            st.text, st.tname, st.target = o.text, o.name, { kind = o.kind, id = o.id }
            didObj[q.id] = didObj[q.id] or {}; didObj[q.id][i] = true
        elseif k == "TAKE" then taken[q.id] = true else done[q.id] = true end
        steps[#steps + 1] = st
    end
    -- priority, so every quest is in the log before any is done: 1 take, 2 what opens a quest still to take (a prerequisite's
    -- objectives and hand-in), 3 the rest (the dungeon quests' own objectives and hand-ins). Nearest first within the best tier;
    -- everything at the chosen place is done while there.
    local function opens(id)
        for _, q in ipairs(quests) do
            if ok[q.id] and not done[q.id] and not taken[q.id] then
                for _, p in ipairs(q.single or {}) do if p == id then return true end end
                for _, p in ipairs(q.group or {}) do if p == id then return true end end
            end
        end
        return false
    end
    local function tier(a) return a.k == "TAKE" and 1 or (opens(a.q.id) and 2 or 3) end
    local function outside()
        local any = false
        while true do
            local acts = actions()
            if #acts == 0 then return any end
            local best
            for _, a in ipairs(acts) do
                local t, d = tier(a), dist(a.p)
                if not best or t < best.t or (t == best.t and d < best.d) then best = { t = t, d = d, key = a.p and a.p.key or "?" } end
            end
            for _, a in ipairs(acts) do
                if (a.p and a.p.key or "?") == best.key then emit(a.k, a.q, a.p, a.i); pos = a.p or pos; any = true end
            end
        end
    end
    local function dungeon()
        local any = false
        local ins = {}
        for _, q in ipairs(quests) do
            if ok[q.id] and not done[q.id] and not taken[q.id] and inside(q.a) and met(q, haveDone) then ins[#ins + 1] = q end
        end
        for _, q in ipairs(ins) do emit("TAKE", q, env.dungeon); any = true end
        local todo, names = {}, {}
        for _, q in ipairs(quests) do
            if ok[q.id] and taken[q.id] and not done[q.id] and needsDungeon(q) and not complete[q.id] and #outsideLeft(q) == 0 then
                local texts = {}
                for _, o in ipairs(q.o or {}) do if not outsideObj(o) then texts[#texts + 1] = o.text end end
                todo[#todo + 1] = q
                names[#names + 1] = q.name .. (#texts > 0 and (" (" .. table.concat(texts, ", ") .. ")") or "")
            end
        end
        if #todo > 0 then
            local ids = {}
            for _, q in ipairs(todo) do ids[#ids + 1] = q.id; complete[q.id] = true end
            steps[#steps + 1] = { t = "DUNGEON", qs = ids, names = names, place = env.dungeon }
            pos, any = env.dungeon, true
            -- inside: one step per objective, the trash first then boss by boss; quests with nothing known last
            local rows = {}
            for qi, q in ipairs(todo) do
                local n = 0
                for oi, o in ipairs(q.o or {}) do
                    if not outsideObj(o) then
                        n = n + 1
                        rows[#rows + 1] = { q = q, o = o, qi = qi, oi = oi, rank = env.rank and env.rank(o) or 0 }
                    end
                end
                if n == 0 then rows[#rows + 1] = { q = q, qi = qi, oi = 0, rank = 1e6 } end
            end
            table.sort(rows, function(a, b)
                if a.rank ~= b.rank then return a.rank < b.rank end
                if a.qi ~= b.qi then return a.qi < b.qi end
                return a.oi < b.oi
            end)
            for _, r in ipairs(rows) do
                local st = { t = "DO", q = r.q.id, name = r.q.name, place = env.dungeon, inside = true }
                if r.o then
                    st.text, st.tname, st.target = r.o.text, r.o.name, { kind = r.o.kind, id = r.o.id }
                    st.boss = env.boss and env.boss(r.o) or nil
                end
                steps[#steps + 1] = st
            end
        end
        for _, q in ipairs(quests) do
            if ok[q.id] and readyToTurn(q) and inside(q.b) then emit("TURN", q, env.dungeon); pos, any = env.dungeon, true end
        end
        return any
    end
    for _ = 1, 8 do
        local a, b = outside(), dungeon()
        if not (a or b) then break end
    end
    local skipped = {}
    for _, q in ipairs(quests) do
        if q.status ~= "done" and not done[q.id] and not (taken[q.id] and (complete[q.id] or not needsDungeon(q))) then skipped[#skipped + 1] = q.id end
    end
    return steps, skipped
end

--- Pure: the creature id in a guid ("Creature-0-4379-1-9-1234-..." -> 1234), nil for a player, a secret value or anything else.
function DG.NpcOf(guid)
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then return nil end
    local kind, id = guid:match("^(%a+)%-[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)")
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
    return tonumber(id)
end

--- Pure: the inside steps not done yet, as lines grouped by where they are done ("Trash: ...", "<boss>: ..."), in step order.
function DG.InsideRecap(steps, ctx, trash)
    local lines, at = {}, {}
    for _, st in ipairs(steps or {}) do
        if st.inside and not ctx.completed(st.q) and not DG.StepDone(st, ctx) then
            local where = st.boss or (st.target and trash) or nil
            local what = st.text and format("%s (%s)", st.text, st.name) or st.name
            if where and at[where] then lines[at[where]] = lines[at[where]] .. ", " .. what
            else
                lines[#lines + 1] = where and (where .. " : " .. what) or what
                if where then at[where] = #lines end
            end
        end
    end
    return lines
end

--- Pure: the quest ids a guide handles ({ [id] = true }).
function DG.QuestSet(steps)
    local set = {}
    for _, st in ipairs(steps or {}) do
        if st.q then set[st.q] = true end
        for _, id in ipairs(st.qs or {}) do set[id] = true end
    end
    return set
end

--- Pure: kills to expect to get `need` more drops at `pct` percent per kill (rounded up), nil without a rate.
function DG.Estimate(need, pct)
    if not (pct and pct > 0 and need and need > 0) then return nil end
    return math.ceil(need / (pct / 100))
end

--- Pure: which "unlucky" line (1..3) when you passed the expected kills, or nil. A new line every half again of the estimate.
function DG.Unlucky(kills, est)
    if not (est and kills > est) then return nil end
    return math.min(3, 1 + math.floor((kills - est) / math.max(1, est * 0.5)))
end

--- Pure: is `step` done? ctx = { completed(id), inLog(id), ready(id) } (ready: its objectives are finished).
function DG.StepDone(step, ctx)
    if step.t == "TAKE" then return ctx.completed(step.q) or ctx.inLog(step.q) end
    if step.t == "TURN" then return ctx.completed(step.q) end
    if step.t == "DO" then
        local f = ctx.objective and ctx.objective(step) -- its own objective in the quest log, when it can be told which one
        if f == nil then f = ctx.ready(step.q) end
        return ctx.completed(step.q) or (ctx.inLog(step.q) and f)
    end
    if ctx.inside and ctx.inside() then return true end -- in the dungeon: its own steps follow
    for _, id in ipairs(step.qs or {}) do
        if not (ctx.completed(id) or (ctx.inLog(id) and ctx.ready(id))) then return false end
    end
    return true
end

--- Pure: the first step from `i` on that is not done (#steps + 1 when all are).
function DG.Resume(steps, i, ctx)
    i = math.max(1, i or 1)
    while steps[i] and DG.StepDone(steps[i], ctx) do i = i + 1 end
    return i
end

function DG.Describe(step, dungeonName)
    local who = step.place and step.place.npc and step.place.npc ~= "" and (" (" .. step.place.npc .. ")") or ""
    if step.t == "TAKE" then return format(L["Take %s"], step.name) .. who end
    if step.t == "TURN" then return format(L["Turn in %s"], step.name) .. who end
    if step.t == "DO" then
        if not step.text then return format(L["Finish %s in the dungeon"], step.name) end
        return format(L["%s (quest: %s)"], step.text, step.name)
    end
    return format(L["Complete in %s: %s"], dungeonName or "", table.concat(step.names or {}, ", "))
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("DungeonGuide", {
    parent = "Guides", -- its widget and its options (auto take / hand-in, objective area, look) are the Guides module's
    category = "advisor", order = 5,
    title = L["Dungeon guide"],
    desc = L["Step-by-step order for the quests of a dungeon (prerequisites included), with a waypoint to each step. Started from the Journal."],
    icon = "list",
    charDefaults = { inst = nil, name = nil, i = 1, steps = nil, kills = {} },
})
CW.DungeonGuideModule = M

local PORTRAIT = 32
local QUEST_ICON = { TAKE = "quest_take", TURN = "quest_turn" } -- our own 32 px markers, shown 1:1 so they stay sharp

--- Is the player in the guide's dungeon? (GetInstanceInfo's 8th value is the instance map id the Journal keys its entries by.)
function M:InDungeon()
    if not (self.cdb.inst and IsInInstance and GetInstanceInfo and IsInInstance()) then return false end
    local ok, id = pcall(function() return select(8, GetInstanceInfo()) end)
    if not (ok and id == self.cdb.inst) then return false end
    -- a guide of one part (Dire Maul East...) is "inside" only in that part, when the journal can tell which part the player is in
    local J = self.cdb.part and CW.Modules.Get("Journal")
    local cur = J and J.CurrentPart and J.CurrentPart()
    if cur and cur ~= self.cdb.part then return false end
    return true
end

local function context()
    local QL = C_QuestLog
    return {
        completed = function(id) return QL and QL.IsQuestFlaggedCompleted and QL.IsQuestFlaggedCompleted(id) or false end,
        inLog = function(id) return QL and QL.GetLogIndexForQuestID and (QL.GetLogIndexForQuestID(id) or 0) > 0 or false end,
        ready = function(id) return QL and QL.IsComplete and QL.IsComplete(id) or false end,
        objective = function(step) local o = M.LogObjective(step); if o then return o.finished and true or false end end,
        inside = function() return M:InDungeon() end,
    }
end

local LOG_TYPE = { npc = "monster", item = "item", object = "object" }

--- The quest-log objective of a "do" step: { numFulfilled, numRequired, finished, text }, or nil (quest not in the log, or no way to tell
--- which of its objectives is meant). One objective of that kind is taken as is; several are told apart by the target's name.
function M.LogObjective(step)
    local QL = C_QuestLog
    if not (step and step.target and QL and QL.GetQuestObjectives and QL.GetLogIndexForQuestID and (QL.GetLogIndexForQuestID(step.q) or 0) > 0) then return nil end
    local ok, list = pcall(QL.GetQuestObjectives, step.q)
    if not (ok and type(list) == "table") then return nil end
    local want, cands = LOG_TYPE[step.target.kind], {}
    for _, o in ipairs(list) do if o.type == want then cands[#cands + 1] = o end end
    if #cands == 1 then return cands[1] end
    local name = step.target.kind == "item" and C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(step.target.id) or step.tname
    if name then
        name = name:lower()
        for _, o in ipairs(cands) do if (o.text or ""):lower():find(name, 1, true) then return o end end
    end
end

--- Distance between two places: yards on one continent (Navigation's map -> world conversion), else a rough figure from the map
--- percent, and a large one between maps. Only used to put the places in a sensible order.
local function distance(a, b)
    if a.key and a.key == b.key then return 0 end
    local N = CW.Modules.Get("Navigation")
    local pa = N and N.Place and N.Place(a.map, a.x / 100, a.y / 100)
    local pb = N and N.Place and N.Place(b.map, b.x / 100, b.y / 100)
    if pa and pb and pa.cont == pb.cont then return ((pa.x - pb.x) ^ 2 + (pa.y - pb.y) ^ 2) ^ 0.5 end
    if a.map == b.map then return ((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) ^ 0.5 * 30 end
    return 1e5
end
DG.Distance = distance -- the zone guide orders its places the same way

--- Where the player stands, as a place for Plan.
local function here()
    local map, x, y = CW.Sources.Position()
    return map and x and { map = map, x = x, y = y } or nil
end
DG.Here = here

--- Build the guide of instance `inst` (a Journal entry) and start it. Returns true, or false and why ("quests" | "entrance" | "empty").
--- `partKey` (optional, multi-part instances: Dire Maul East, Stratholme Undead...): the guide of that part only, its own entrance,
--- the quests of that part (J.QuestPart; the ones that tell no part stay), the boss rank inside the part. nil = the whole instance as before.
function M:Start(inst, partKey)
    local J = CW.Modules.Get("Journal")
    local D = CW.Dungeons
    if partKey and not (D and D.PartByKey(inst.id, partKey)) then partKey = nil end
    local level = UnitLevel and UnitLevel("player") or 1
    local list = J and J.Quests(inst.id, level, partKey)
    if not list then return false, "quests" end
    local entrance = J.Entrance(inst.id, J.Name(inst), partKey)
    if not entrance then return false, "entrance" end
    entrance.key, entrance.inside = "dungeon" .. inst.id .. (partKey and (":" .. partKey) or ""), true
    for _, q in ipairs(list) do
        q.a, q.b = J.QuestPlace(q), J.QuestPlace(q, true)
        q.o = q.status ~= "done" and J.Objectives(q.id) or {}
        local spots = { { q, "a" }, { q, "b" } }
        for _, o in ipairs(q.o) do spots[#spots + 1] = { o, "place" } end
        for _, sp in ipairs(spots) do
            local holder, k = sp[1], sp[2]
            local p = holder[k]
            if p and p.inside then
                -- a spawn in THIS dungeon (its area belongs to the instance, not a coordinate match: the wings have their own
                -- entrances) is "at the dungeon"; another dungeon's entrance is an ordinary place
                if p.instId == inst.id and (not partKey or p.part == nil or p.part == partKey) then holder[k] = entrance else p.inside = false end
            end
        end
    end
    -- where an objective is done inside: the boss that is it or drops it (its place in the encounter order inside the part), else the trash
    local bosses = J.PartBosses(inst, partKey) or inst.bosses or {}
    local function bossFor(o)
        local npcs = {}
        if o.kind == "npc" then npcs[o.id] = true
        elseif o.kind == "item" then for _, n in ipairs(J.DropNpcs(o.id)) do npcs[n] = true end end
        for i, b in ipairs(bosses) do if b.npc and npcs[b.npc] then return i, b end end
    end
    local steps = DG.Plan(list, { level = level, pos = here(), dungeon = entrance, dist = distance,
        rank = function(o) return (bossFor(o)) or 0 end,
        boss = function(o) local _, b = bossFor(o); return b and J.Name(b) or nil end })
    if #steps == 0 then return false, "empty" end
    local pname = partKey and D.ShortLabel(inst.id, partKey)
    self.cdb.inst, self.cdb.part, self.cdb.name, self.cdb.i, self.cdb.steps = inst.id, partKey, J.Name(inst) .. (pname and (" - " .. pname) or ""), 1, steps
    self.wasIn, self.bossWatch = self:InDungeon(), nil
    CW.Guides:Activate(self)
    self.qset, self.cdb.kills = nil, {}
    self:Update()
    if self.db.waypoint then self:Waypoint(true) end -- the first step's point (Update only marks the ones it moves to)
    return true
end

--- What the Guide button of the Journal does: switches the module on when needed, builds and shows the guide, tells why when it cannot.
function M:Open(inst, partKey)
    if not self.enabled then CW.Modules.SetEnabled("Guides", true) end
    local ok, why = self:Start(inst, partKey)
    local say = function(t) print("|cffd4af37TemperedWorks:|r " .. t) end
    if not ok then
        say(why == "quests" and L["Install Questie to see the quests."]
            or why == "entrance" and L["No known entrance for this instance (Questie is needed)."]
            or L["No quest to do in this instance."])
        return false
    end
    say(format(L["Dungeon guide started: %s."], self.cdb.name))
    return true
end

function M:Stop() self.cdb.inst, self.cdb.part, self.cdb.name, self.cdb.i, self.cdb.steps, self.qset = nil, nil, nil, 1, nil, nil; self:Refresh() end

--- Waypoint to the current step's place. `quiet`: no message when there is nothing to mark.
function M:Waypoint(quiet)
    local step = self.cdb.steps and self.cdb.steps[self.cdb.i or 1]
    local p = step and step.place
    if step and step.t == "DUNGEON" and IsInInstance and IsInInstance() then return false end -- already inside
    if step and step.inside and self:InDungeon() then return false end -- no map point inside a dungeon
    if not quiet and step and step.t == "DO" and step.target and not step.inside then -- Questie's own icons for the objective, on a click only (it opens the map)
        local J = CW.Modules.Get("Journal")
        if J and J.ShowOnMap then pcall(J.ShowOnMap, { starterKind = step.target.kind, starterId = step.target.id }) end
    end
    if p and CW.Sources.SetWaypoint({ map = p.map, x = p.x, y = p.y, npc = p.npc or step.text or step.name or self.cdb.name }) then return true end
    if not quiet and step then print("|cffd4af37TemperedWorks:|r " .. L["No NPC position known for this step (Questie is needed)."]) end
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

--- Jump to step `i` (the guide is a plan: you may skip ahead or go back).
function M:Jump(i)
    local steps = self.cdb.steps
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, i))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

function M:Move(delta)
    local steps = self.cdb.steps
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, (self.cdb.i or 1) + delta))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

----------------------------------------------------------------------
-- Kills and drop chance of the current "do" step
----------------------------------------------------------------------
local function killKey(step) return step.q .. ":" .. step.target.kind .. step.target.id end

--- The creatures whose kills count for a step: the target itself, or what drops the item.
function M:NpcSet(step)
    self.npcSets = self.npcSets or {}
    local key = killKey(step)
    if not self.npcSets[key] then
        local set = {}
        if step.target.kind == "npc" then set[step.target.id] = true
        elseif step.target.kind == "item" then
            local J = CW.Modules.Get("Journal")
            for _, id in ipairs(J and J.DropNpcs(step.target.id) or {}) do set[id] = true end
        end
        self.npcSets[key] = set
    end
    return self.npcSets[key]
end

--- Best drop chance (percent per kill) Questie knows for the item of a step among the creatures that drop it, nil when it has none.
function M:Rate(step)
    local J = CW.Modules.Get("Journal")
    local best
    for npc in pairs(self:NpcSet(step)) do
        local r = J and J.DropRate(step.target.id, npc)
        if r and (not best or r > best) then best = r end
    end
    return best
end

--- Names to target for a step, best first (at most 4: a macro holds 255 characters): the creature itself, or those that drop the
--- item, the likeliest drop first.
function M:TargetNames(step)
    if step.t == "TAKE" or step.t == "TURN" then -- the quest giver / receiver (a creature; an object or the dungeon has no name to target)
        local p = step.place
        return p and p.kind == "npc" and p.npc and { p.npc } or {}
    end
    local J = CW.Modules.Get("Journal")
    if not J then return {} end
    if step.target.kind == "npc" then
        local n = J.NpcName(step.target.id) or step.tname
        return n and { n } or {}
    end
    local ids = {}
    for npc in pairs(self:NpcSet(step)) do ids[#ids + 1] = npc end
    local rate = {}
    for _, id in ipairs(ids) do rate[id] = J.DropRate(step.target.id, id) or 0 end
    table.sort(ids, function(a, b) if rate[a] ~= rate[b] then return rate[a] > rate[b] end return a < b end)
    local names = {}
    for _, id in ipairs(ids) do
        local n = J.NpcName(id)
        if n then names[#names + 1] = n end
        if #names == 4 then break end
    end
    return names
end

--- The target button follows the step: shown for creatures, with a macro that targets the first of their names found nearby.
--- Secure attributes and show / hide are forbidden in combat: done when it ends.
function M:ApplyTarget(step)
    local ex = CW.Guides.W and CW.Guides.W.extra.target
    if not ex then return end
    if InCombatLockdown and InCombatLockdown() then return end -- the widget refreshes again when combat ends
    local giver = step and (step.t == "TAKE" or step.t == "TURN")
    local kill = step and step.t == "DO" and step.target and step.target.kind ~= "object"
    local names = self.db.target ~= false and (giver or kill) and self:TargetNames(step) or {}
    ex.setShown(#names > 0)
    if #names == 0 then return end
    -- the first name found stays targeted; the mark is set by the macro itself (SetRaidTarget is protected, forbidden to an addon):
    -- a skull on what is to be killed, a star on a quest giver
    local lines, tail = { "/cleartarget" }, giver and "/tm [exists,nodead] 1" or "/tm [harm,nodead] 8"
    for _, n in ipairs(names) do
        local try = table.concat(lines, "\n") .. "\n/target [noexists] " .. n .. "\n" .. tail
        if #try > 250 then break end -- a macro holds 255 characters
        lines[#lines + 1] = "/target [noexists] " .. n
    end
    lines[#lines + 1] = tail
    ex.act:SetAttribute("macrotext", table.concat(lines, "\n"))
end


--- The hint line of a "do" step and its colour: kills so far against what is needed or expected, and the unlucky remark.
function M:DoLine(step)
    if not (step.t == "DO" and step.target and step.target.kind ~= "object") then return nil end
    local kills = self.cdb.kills[killKey(step)] or 0
    local o = M.LogObjective(step)
    if step.target.kind == "npc" then
        return o and format(L["Kills: %d / %d"], kills, o.numRequired) or format(L["Kills: %d"], kills), "muted"
    end
    local rate = self:Rate(step)
    local est = o and DG.Estimate(o.numRequired - o.numFulfilled, rate)
    if not est then return format(L["Kills: %d"], kills), "muted" end
    local line = format(L["Kills: %d / ~%d (%s%% per kill)"], kills, est, (format("%.1f", rate):gsub("%.0$", "")))
    local u = DG.Unlucky(kills, est)
    if u then
        local lines = { L["Unlucky..."], L["Unlucky! RNG is not on your side."], L["Cursed by RNG. Hang in there!"] }
        return line .. "  " .. lines[u], "remaining"
    end
    return line, "muted"
end

--- Count one looted corpse when it is a creature of the current "do" step.
function M:OnKill(guid)
    local steps = self.cdb.steps
    local step = steps and steps[self.cdb.i or 1]
    if not (step and step.t == "DO" and step.target) then return end
    local npc = tonumber((select(6, strsplit("-", guid or ""))))
    if npc and self:NpcSet(step)[npc] then
        local key = killKey(step)
        self.cdb.kills[key] = (self.cdb.kills[key] or 0) + 1
        self:Refresh()
    end
end

--- What the current step asks of creature `npc`: "kill" (its target), "loot" (it drops the item), nil (not its target).
function M:StepKind(npc)
    local step = npc and self.cdb.steps and self.cdb.steps[self.cdb.i or 1]
    if not (step and step.t == "DO" and step.target and step.target.kind ~= "object") then return nil end
    if not self:NpcSet(step)[npc] then return nil end
    return step.target.kind == "npc" and "kill" or "loot"
end

--- Item objectives still to get: { [item id] = step } (quest in the log, objective not finished).
function M:PendingItems()
    local out, ctx = {}, context()
    for _, st in ipairs(self.cdb.steps or {}) do
        if st.t == "DO" and st.target and st.target.kind == "item" and ctx.inLog(st.q) and not DG.StepDone(st, ctx) then out[st.target.id] = st end
    end
    return out
end

local function itemName(st)
    return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(st.target.id) or st.tname or st.text or st.name
end

local npcOf = DG.NpcOf

-- Kills are counted from the corpses you loot: the combat log cannot be listened to by addons (registering it is forbidden), and
-- every kill of a drop farm is looted anyway. shortcut: a corpse with nothing to loot is not counted; a corpse is counted once.
-- The same window tells which quest items of the guide lie in the loot: one still there when it closes is reported (full bags,
-- closed too soon).
M:On("LOOT_OPENED", function(self)
    if not (self.cdb.steps and GetNumLootItems) then return end
    self.seen = self.seen or {}
    local need, left = self:PendingItems(), {}
    for slot = 1, GetNumLootItems() do
        local info = GetLootSourceInfo and { GetLootSourceInfo(slot) } or {}
        for k = 1, #info, 2 do -- guid, quantity, guid, quantity...
            local guid = info[k]
            local npc = npcOf(guid)
            if npc and self.bossWatch and self.bossWatch[npc] then self.bossWatch[npc].looted = true end
            if type(guid) == "string" and npc and not self.seen[guid] then
                if self.seenCount == 200 then self.seen, self.seenCount = {}, 0 end -- bounded memory
                self.seen[guid], self.seenCount = true, (self.seenCount or 0) + 1
                self:OnKill(guid)
            end
        end
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
        if id and need[id] then left[slot] = need[id] end
    end
    self.lootLeft = left
end)
M:On("LOOT_SLOT_CLEARED", function(self, _, slot) if self.lootLeft and slot then self.lootLeft[slot] = nil end end)
M:On("LOOT_CLOSED", function(self)
    local left = self.lootLeft
    self.lootLeft = nil
    if not (left and next(left)) then return end
    local function report() -- a moment later: the slots cleared while closing are gone, the quest log has counted what was taken
        local need, names, seen = self:PendingItems(), {}, {}
        for _, st in pairs(left) do
            if need[st.target.id] and not seen[st.target.id] then seen[st.target.id] = true; names[#names + 1] = itemName(st) end
        end
        if #names == 0 then return end
        CW.Toast.Show({ key = "dgLootLeft", title = L["Quest item left in the loot"], text = table.concat(names, ", "), duration = 10 })
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.5, report) else report() end
end)

--- The boss of the guide's dungeon whose creature id is `npc`, or whose encounter id is `encounter`.
function M:Boss(npc, encounter)
    local J = CW.Modules.Get("Journal")
    local data = J and (J.data or (J.Data and J.Data())) -- loads the Journal data after a /reload inside
    for _, inst in ipairs(data and data.instances or {}) do
        if inst.id == self.cdb.inst then
            for _, b in ipairs(inst.bosses or {}) do
                if (npc and b.npc == npc) or (encounter and b.id == encounter) then return b end
            end
        end
    end
end

--- A boss of the dungeon is down: when it drops a quest item still needed, check a little later that its corpse was looted.
function M:BossDown(b)
    if not (b and b.npc and self:InDungeon()) then return end
    self.bossWatch = self.bossWatch or {}
    if self.bossWatch[b.npc] then return end
    local wants = false
    for _, st in pairs(self:PendingItems()) do if self:NpcSet(st)[b.npc] then wants = true end end
    if not wants then return end
    local J = CW.Modules.Get("Journal")
    self.bossWatch[b.npc] = { name = J and J.Name(b) or b.en, looted = false }
    if C_Timer and C_Timer.After then C_Timer.After(20, function() self:CheckBossLoot(b.npc) end) end
end

--- The loot reminder: the boss is down, its corpse was not opened and the item is still missing (out of combat only: retried).
function M:CheckBossLoot(npc)
    local w = self.bossWatch and self.bossWatch[npc]
    if not w or w.looted or w.warned then return end
    if InCombatLockdown and InCombatLockdown() then
        if C_Timer and C_Timer.After then C_Timer.After(5, function() self:CheckBossLoot(npc) end) end
        return
    end
    local names = {}
    for _, st in pairs(self:PendingItems()) do if self:NpcSet(st)[npc] then names[#names + 1] = itemName(st) end end
    if #names == 0 then return end
    w.warned = true
    CW.Toast.Show({ key = "dgBoss" .. npc, title = format(L["Loot %s"], w.name), text = format(L["Still missing for your quests: %s"], table.concat(names, ", ")), duration = 12 })
end

M:On("BOSS_KILL", function(self, _, id) self:BossDown(self:Boss(nil, id)) end)
M:On("ENCOUNTER_END", function(self, _, id, _, _, _, success) if success == 1 then self:BossDown(self:Boss(nil, id)) end end)
-- without the encounter events: a dead boss still targeted when the fight ends
M:On("PLAYER_REGEN_ENABLED", function(self)
    if not (self.cdb.steps and UnitExists and UnitExists("target") and UnitIsDead and UnitIsDead("target") and UnitGUID) then return end
    local npc = npcOf(UnitGUID("target"))
    if npc then self:BossDown(self:Boss(npc)) end
end)

--- Leaving the dungeon with objectives left: say which.
function M:CheckZone()
    local now = self:InDungeon()
    if self.wasIn and not now and self.cdb.steps then
        self.bossWatch = nil
        local left = DG.InsideRecap(self.cdb.steps, context(), L["Trash"])
        if #left > 0 then
            local shown = {}
            for i = 1, math.min(#left, 5) do shown[i] = "- " .. left[i] end
            if #left > 5 then shown[#shown + 1] = format(L["and %d more"], #left - 5) end
            CW.Toast.Show({ key = "dgLeft", title = format(L["Left to do in %s"], self.cdb.name or ""), text = table.concat(shown, "\n"), duration = 15 })
            print("|cffd4af37TemperedWorks:|r " .. format(L["Left to do in %s"], self.cdb.name or "") .. ": " .. table.concat(left, "; "))
        end
    end
    if now and not self.wasIn and self.cdb.steps then -- walking in: what to do here, by boss
        local lines = DG.InsideRecap(self.cdb.steps, context(), L["Trash"])
        if #lines > 0 then
            local shown = {}
            for i = 1, math.min(#lines, 6) do shown[i] = "- " .. lines[i] end
            if #lines > 6 then shown[#shown + 1] = format(L["and %d more"], #lines - 6) end
            CW.Toast.Show({ key = "dgIn", title = format(L["To do in %s"], self.cdb.name or ""), text = table.concat(shown, "\n"), duration = 15 })
        end
    end
    self.wasIn = now
end
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }) do M:On(ev, function(self) self:CheckZone(); self:Update() end) end

--- The objective area of the current step on the world map (NavMap draws it): only for a "do" step, only when the option is on.
function M:UpdateZone()
    local NM = CW.NavMap
    if not NM then return end
    local act = CW.Guides.Active()
    if act and act.mod ~= self then self.zoneKey = false; return end -- the guide shown owns the map area (false: drawn again when it is back)
    local steps = self.cdb.steps
    local step = steps and self.db.zone and self.enabled and steps[self.cdb.i or 1]
    local key = step and step.t == "DO" and step.target and not step.inside and (step.q .. ":" .. step.target.kind .. step.target.id) or nil
    if key == self.zoneKey then if key then NM.Ensure() end return end -- the map may not have existed yet the first time
    self.zoneKey = key
    if not key then NM.zone = nil; return end
    local J = CW.Modules.Get("Journal")
    local spawns = J and J.ObjectiveSpawns(step.target) or {}
    NM.zone = #spawns > 0 and spawns or nil
    NM.zoneInfo = { text = step.text, quest = step.name }
    NM.Ensure()
end

function M:Refresh()
    self:UpdateZone()
    local step = self.enabled and self.cdb.steps and self.cdb.steps[self.cdb.i or 1]
    local key = step and step.target and killKey(step) or nil
    if key ~= self.markKey then -- the nameplates' quest marker follows the current target
        self.markKey = key
        local N = CW.Modules.Get("Nameplates")
        if N and N.RefreshQuestMarks then N.RefreshQuestMarks() end
    end
    CW.Guides:Refresh()
end
function M:ToggleList() CW.Guides:ToggleList() end
function M:RefreshList() CW.Guides:RefreshList() end

function M:OnInit() self.db = CW.Guides.db end -- the options are the Guides module's

--- This guide hands its callbacks to the Guides module, whose widget shows them (UI/GuideWidget.lua).
function M:OnEnable()
    CW.Guides.Register(self, {
        steps = function() return M.cdb.steps end,
        index = function() return M.cdb.i end,
        title = function(i, n) return format(L["%s guide: step %d of %d"], M.cdb.name or "", i, n) end,
        describe = function(step)
            local text = DG.Describe(step, M.cdb.name)
            local cur = M.cdb.steps and M.cdb.steps[M.cdb.i or 1]
            local o = step == cur and step.t == "DO" and M.LogObjective(step)
            if o and (o.numRequired or 0) > 0 then -- progress of the objective, from the quest log
                text = text .. "  " .. Theme.Hex(o.finished and "done" or "goldBright") .. format("%d/%d", o.numFulfilled or 0, o.numRequired) .. "|r"
            end
            return text
        end,
        hint = function(step)
            local line, colour = M:DoLine(step)
            if step.boss then line = format(L["Boss: %s"], step.boss) .. (line and ("  " .. line) or "") end
            return line or (step.place and "" or L["Position unknown"]), colour
        end,
        icon = function(step)
            local q = QUEST_ICON[step.t] -- a gold ! to take a quest, a gold ? to hand one in
            return { tex = Theme.IconPath(q or "pin"), tint = q and "goldBright" or "gold" }
        end,
        listIcon = function(step) return Theme.IconPath(QUEST_ICON[step.t] or "pin") end,
        onMove = function(d) M:Move(d) end,
        onJump = function(i) M:Jump(i) end,
        onMap = function() M:Waypoint() end,
        onStop = function() M:Stop() end,
        -- target the nearest creature of the objective and mark it with a skull: a secure macro button
        extra = { { key = "target", icon = "role_skull", tip = L["Target the nearest one and mark it (skull to kill, star for a quest giver)"], secure = true } },
        after = function(step) M:ApplyTarget(step); M:UpdateZone() end,
        hideExtra = function() local W = CW.Guides.W; if W then W.extra.target.setShown(false) end end,
        onWidget = function(W) W.extra.target.act:SetAttribute("type", "macro") end,
    })
    self:Update()
end
function M:OnOption() self.zoneKey = nil; self:Refresh() end -- the zone / target options may have changed
function M:OnDisable() self.zoneKey = nil; if CW.NavMap then CW.NavMap.zone = nil end; CW.Guides:Refresh() end

for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED" }) do M:On(ev, function(self) self:Update() end) end

----------------------------------------------------------------------
-- Automatic take / hand-in: only the quests of the running guide
----------------------------------------------------------------------
--- The quest ids to handle now, or nil: a guide running (this one or the zone guide: one handler for both, so a dialog is answered
--- once), option on, Shift not held, and the Comfort option (every quest) off so the two never act on the same dialog.
local function mine(self)
    if not self.db.auto or (IsShiftKeyDown and IsShiftKeyDown()) then return nil end
    local comfort = CW.Modules.Get("Comfort")
    if comfort and comfort.enabled and comfort.db.quests then return nil end
    local Z = CW.ZoneGuideModule
    local zs = Z and Z.enabled and Z:QuestSet() or nil
    if not self.cdb.steps then return zs end
    self.qset = self.qset or DG.QuestSet(self.cdb.steps)
    if not zs then return self.qset end
    local set = {}
    for id in pairs(self.qset) do set[id] = true end
    for id in pairs(zs) do set[id] = true end
    return set
end

local function currentQuest() return GetQuestID and GetQuestID() or 0 end

M:On("QUEST_DETAIL", function(self) local set = mine(self); if set and set[currentQuest()] then AcceptQuest() end end)
M:On("QUEST_PROGRESS", function(self)
    local set = mine(self)
    if set and set[currentQuest()] and IsQuestCompletable() then CompleteQuest() end
end)
M:On("QUEST_COMPLETE", function(self)
    local set = mine(self)
    if set and set[currentQuest()] and GetNumQuestChoices() <= 1 then GetQuestReward(GetNumQuestChoices() > 0 and 1 or 0) end -- several rewards: your choice
end)
M:On("GOSSIP_SHOW", function(self)
    local set, G = mine(self), C_GossipInfo
    if not (set and G) then return end
    for _, q in ipairs(G.GetActiveQuests and G.GetActiveQuests() or {}) do
        if q.isComplete and set[q.questID] then G.SelectActiveQuest(q.questID); return end
    end
    for _, q in ipairs(G.GetAvailableQuests and G.GetAvailableQuests() or {}) do
        if set[q.questID] then G.SelectAvailableQuest(q.questID); return end
    end
end)
M:On("QUEST_GREETING", function(self)
    local set = mine(self)
    if not (set and GetActiveQuestID and GetAvailableQuestID) then return end -- not seen in game: only where the client has them
    for i = 1, GetNumActiveQuests and GetNumActiveQuests() or 0 do
        if set[GetActiveQuestID(i)] and select(2, GetActiveTitle(i)) then SelectActiveQuest(i); return end
    end
    for i = 1, GetNumAvailableQuests and GetNumAvailableQuests() or 0 do
        if set[GetAvailableQuestID(i)] then SelectAvailableQuest(i); return end
    end
end)
