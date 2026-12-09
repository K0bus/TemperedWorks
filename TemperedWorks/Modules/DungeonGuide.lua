local ADDON_NAME, CW = ...
local L = CW.L

-- DungeonGuide: the order in which to do the quests of a dungeon, as a step-by-step guide shown in a HUD widget. Quests come from
-- the Journal (J.Quests, prerequisites included). The plan is pure (DG.Plan): pick up everything that can be picked up, place by
-- place (nearest next, so no trip is made twice), do the prerequisites' hand-ins, go into the dungeon once for all its quests, then
-- hand in. Steps are done by themselves when the quest log says so. Saved per character.
--   { t = "TAKE" | "TURN", q = quest id, name, place = { key, map, x, y, npc, inside } | nil }
--   { t = "DUNGEON", qs = { quest ids }, names = { ... }, place = the entrance }
local Theme = CW.Theme
local format, ipairs = string.format, ipairs

local DG = {}
CW.DungeonGuide = DG

--- Pure: the steps for `quests` (J.Quests rows plus `a` / `b`, the places where each starts / is handed in).
--- env = { level, pos = place the player stands at | nil, dungeon = entrance place, dist(a, b) -> number }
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
    local function outside()
        local any = false
        while true do
            local acts = actions()
            if #acts == 0 then return any end
            local best
            for _, a in ipairs(acts) do
                local d = dist(a.p)
                if not best or d < best.d then best = { d = d, key = a.p and a.p.key or "?" } end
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
    if step.t == "DO" then return format(L["%s (quest: %s)"], step.text or "", step.name) end
    return format(L["Complete in %s: %s"], dungeonName or "", table.concat(step.names or {}, ", "))
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("DungeonGuide", {
    category = "advisor", order = 5,
    title = L["Dungeon guide"],
    desc = L["Step-by-step order for the quests of a dungeon (prerequisites included), with a waypoint to each step. Started from the Journal."],
    icon = "list",
    defaults = { waypoint = true, lock = false, background = true, auto = false, zone = true },
    charDefaults = { inst = nil, name = nil, i = 1, steps = nil, kills = {} },
    options = {
        { key = "lock", basic = true, group = L["Dungeon guide"], type = "check", label = L["Lock the widget in place"], hint = L["Stops dragging the guide widget. It can still be moved in layout edit mode."] },
        { key = "background", basic = true, group = L["Dungeon guide"], type = "check", label = L["Show the background"], hint = L["Off: the widget is transparent (text and buttons only)."] },
        { key = "auto", basic = true, group = L["Dungeon guide"], type = "check", label = L["Take and hand in the guide's quests automatically"],
          hint = L["Accepts and hands in only the quests of the running guide when you talk to their NPC (hold Shift to do it by hand). Does nothing while the Comfort option for every quest is on."] },
        { key = "zone", basic = true, group = L["Dungeon guide"], type = "check", label = L["Show the objective area on the map"],
          hint = L["Draws, on the world map, the area where the current step's creatures or objects are found, in the accent colour (needs Questie)."] },
        { key = "waypoint", group = L["Dungeon guide"], type = "check", label = L["Set a waypoint for each step"], hint = L["Marks the next step on the map (needs Questie for NPC positions)."] },
    },
})
CW.DungeonGuideModule = M

local box
local WIDTH, BTN_H, PORTRAIT = 280, 22, 32
local QUEST_ICON = { TAKE = "quest_take", TURN = "quest_turn" } -- our own 32 px markers, shown 1:1 so they stay sharp

local function context()
    local QL = C_QuestLog
    return {
        completed = function(id) return QL and QL.IsQuestFlaggedCompleted and QL.IsQuestFlaggedCompleted(id) or false end,
        inLog = function(id) return QL and QL.GetLogIndexForQuestID and (QL.GetLogIndexForQuestID(id) or 0) > 0 or false end,
        ready = function(id) return QL and QL.IsComplete and QL.IsComplete(id) or false end,
        objective = function(step) local o = M.LogObjective(step); if o then return o.finished and true or false end end,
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

--- Where the player stands, as a place for Plan.
local function here()
    local map, x, y = CW.Sources.Position()
    return map and x and { map = map, x = x, y = y } or nil
end

--- Build the guide of instance `inst` (a Journal entry) and start it. Returns true, or false and why ("quests" | "entrance" | "empty").
function M:Start(inst)
    local J = CW.Modules.Get("Journal")
    local level = UnitLevel and UnitLevel("player") or 1
    local list = J and J.Quests(inst.id, level)
    if not list then return false, "quests" end
    local entrance = J.Entrance(inst.id, J.Name(inst))
    if not entrance then return false, "entrance" end
    entrance.key, entrance.inside = "dungeon" .. inst.id, true
    for _, q in ipairs(list) do
        q.a, q.b = J.QuestPlace(q), J.QuestPlace(q, true)
        q.o = q.status ~= "done" and J.Objectives(q.id) or {}
        local spots = { { q, "a" }, { q, "b" } }
        for _, o in ipairs(q.o) do spots[#spots + 1] = { o, "place" } end
        for _, sp in ipairs(spots) do
            local holder, k = sp[1], sp[2]
            local p = holder[k]
            if p and p.inside then
                -- a spawn in THIS dungeon is "at the dungeon"; another dungeon's entrance is an ordinary place
                if p.map == entrance.map and p.x == entrance.x and p.y == entrance.y then holder[k] = entrance else p.inside = false end
            end
        end
    end
    local steps = DG.Plan(list, { level = level, pos = here(), dungeon = entrance, dist = distance })
    if #steps == 0 then return false, "empty" end
    self.cdb.inst, self.cdb.name, self.cdb.i, self.cdb.steps = inst.id, J.Name(inst), 1, steps
    self.qset, self.cdb.kills = nil, {}
    self:Update()
    if self.db.waypoint then self:Waypoint(true) end -- the first step's point (Update only marks the ones it moves to)
    return true
end

--- What the Guide button of the Journal does: switches the module on when needed, builds and shows the guide, tells why when it cannot.
function M:Open(inst)
    if not self.enabled then CW.Modules.SetEnabled("DungeonGuide", true) end
    local ok, why = self:Start(inst)
    local say = function(t) print("|cffd4af37TemperedWorks:|r " .. t) end
    if not ok then
        say(why == "quests" and L["Install Questie to see the quests."]
            or why == "entrance" and L["No known entrance for this instance (Questie is needed)."]
            or L["No quest to do in this instance."])
        return false
    end
    say(format(L["Dungeon guide started: %s."], self.cdb.name))
    if box then box:Show() end
    return true
end

function M:Stop() self.cdb.inst, self.cdb.name, self.cdb.i, self.cdb.steps, self.qset = nil, nil, 1, nil, nil; self:Refresh() end

--- Waypoint to the current step's place. `quiet`: no message when there is nothing to mark.
function M:Waypoint(quiet)
    local step = self.cdb.steps and self.cdb.steps[self.cdb.i or 1]
    local p = step and step.place
    if step and step.t == "DUNGEON" and IsInInstance and IsInInstance() then return false end -- already inside
    if not quiet and step and step.t == "DO" and step.target then -- Questie's own icons for the objective, on a click only (it opens the map)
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

----------------------------------------------------------------------
-- Step list: every step, the current one lit; a click jumps to it
----------------------------------------------------------------------
local listFrame

function M:Jump(i)
    local steps = self.cdb.steps
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, i))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

local function createListRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.check = Theme.CreateIcon(r, "check", 12, "done")
    r.check:SetPoint("RIGHT", -6, 0)
    r.text = Theme.CreateFontString(r, 11, "text")
    r.text:SetPoint("LEFT", 6, 0)
    r.text:SetPoint("RIGHT", r.check, "LEFT", -4, 0)
    r.text:SetWordWrap(false)
    r.text:SetJustifyH("LEFT")
    r:SetScript("OnClick", function(self) if self.index then M:Jump(self.index) end end)
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "bgRow") end)
    return r
end

local function bindListRow(r, step, index)
    local cur = M.cdb.i or 1
    r.index = index
    r.text:SetText(format("%d. %s", index, DG.Describe(step, M.cdb.name)))
    r.text:SetTextColor(Theme.Color(index == cur and "goldBright" or index < cur and "muted" or "text"))
    r.check:SetShown(index < cur)
    r:SetBackdropColor(Theme.Color(index == cur and "goldDim" or "bgRow"))
end

function M:RefreshList()
    if not (listFrame and listFrame:IsShown()) then return end
    local steps = self.cdb.steps or {}
    listFrame.list:SetItems(steps)
    listFrame.list:Refresh()
    listFrame.title:SetText(format(L["Guide steps (%d)"], #steps))
end

function M:ToggleList()
    if not listFrame then
        listFrame = CreateFrame("Frame", "TemperedWorksDungeonGuideSteps", UIParent, "BackdropTemplate")
        listFrame:SetSize(360, 320)
        listFrame:SetFrameStrata("DIALOG")
        Theme.Surface(listFrame, "bg", "border")
        listFrame.title = Theme.CreateFontString(listFrame, 12, "goldBright")
        listFrame.title:SetPoint("TOPLEFT", 10, -9)
        local close = Theme.CreateIconButton(listFrame, 20, "x", L["Close"], "common-icon-redx")
        close:SetPoint("TOPRIGHT", -6, -6)
        close:SetScript("OnClick", function() listFrame:Hide() end)
        listFrame.list = CW.VirtualList.Create(listFrame, 26, createListRow, bindListRow)
        listFrame.list.frame:SetPoint("TOPLEFT", 8, -32)
        listFrame.list.frame:SetPoint("BOTTOMRIGHT", -8, 8)
        tinsert(UISpecialFrames, "TemperedWorksDungeonGuideSteps")
        listFrame:Hide()
    end
    if listFrame:IsShown() then listFrame:Hide(); return end
    listFrame:ClearAllPoints()
    listFrame:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -4)
    listFrame:Show()
    self:RefreshList()
    listFrame.list:ScrollTo(math.max(1, (self.cdb.i or 1) - 2))
end

function M:Move(delta)
    local steps = self.cdb.steps
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, (self.cdb.i or 1) + delta))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

local function iconButton(parent, icon, tip, onClick, double, flip)
    local b = Theme.CreateButton(parent, 26, BTN_H)
    b.icons = {}
    for k = 1, double and 2 or 1 do
        local t = Theme.CreateIcon(b, icon, double and 12 or 14, "text")
        t:SetPoint("CENTER", double and (k == 1 and -3.5 or 3.5) or 0, 0)
        if flip then t:SetRotation(math.pi) end
        b.icons[k] = t
    end
    b:SetScript("OnClick", onClick)
    b:HookScript("OnEnter", function(self)
        for _, t in ipairs(self.icons) do t:SetVertexColor(Theme.Color("goldBright")) end
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(tip); GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function(self)
        for _, t in ipairs(self.icons) do t:SetVertexColor(Theme.Color("text")) end
        GameTooltip:Hide()
        if self.bare and not self.skin then self:SetBackdropBorderColor(0, 0, 0, 0) end -- Theme's leave script put the border back
    end)
    return b
end

--- Panel on or off (transparent): the buttons lose their own background too, keeping the icons and a hover highlight; the text gets a shadow.
function M:ApplyLook()
    if not box then return end
    local on = self.db.background ~= false
    CW.HUD.SetBackground(box, on)
    for _, b in ipairs({ box.back, box.skip, box.list, box.map, box.stop, box.target }) do
        b.bare = not on
        if b.skin then b.skin:SetShown(on)
        else
            b:SetBackdropColor(Theme.Color("bgRow")); b:SetBackdropBorderColor(Theme.Color("border"))
            if not on then b:SetBackdropColor(0, 0, 0, 0); b:SetBackdropBorderColor(0, 0, 0, 0) end
        end
    end
    for _, fs in ipairs({ box.title, box.step, box.hint }) do
        fs:SetShadowColor(0, 0, 0, on and 0 or 1)
        fs:SetShadowOffset(on and 0 or 1, on and 0 or -1)
    end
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
    if not (box and box.targetAct) then return end
    if InCombatLockdown and InCombatLockdown() then self.pendingTarget = true; return end
    self.pendingTarget = nil
    local names = step and step.t == "DO" and step.target and step.target.kind ~= "object" and self:TargetNames(step) or {}
    box.target:SetShown(#names > 0); box.targetAct:SetShown(#names > 0)
    if #names == 0 then return end
    -- the first name found stays targeted; the skull is set by the macro itself (SetRaidTarget is protected, forbidden to an addon)
    local lines, tail = { "/cleartarget" }, "/tm [harm,nodead] 8"
    for _, n in ipairs(names) do
        local try = table.concat(lines, "\n") .. "\n/target [noexists] " .. n .. "\n" .. tail
        if #try > 250 then break end -- a macro holds 255 characters
        lines[#lines + 1] = "/target [noexists] " .. n
    end
    lines[#lines + 1] = tail
    box.targetAct:SetAttribute("macrotext", table.concat(lines, "\n"))
end

M:On("PLAYER_REGEN_ENABLED", function(self) if self.pendingTarget or self.pendingRefresh then self.pendingRefresh = nil; self:Refresh() end end)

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

-- Kills are counted from the corpses you loot: the combat log cannot be listened to by addons (registering it is forbidden), and
-- every kill of a drop farm is looted anyway. shortcut: a corpse with nothing to loot is not counted; a corpse is counted once.
M:On("LOOT_OPENED", function(self)
    if not (self.cdb.steps and GetNumLootItems and GetLootSourceInfo) then return end
    self.seen = self.seen or {}
    for slot = 1, GetNumLootItems() do
        local info = { GetLootSourceInfo(slot) }
        for k = 1, #info, 2 do -- guid, quantity, guid, quantity...
            local guid = info[k]
            if type(guid) == "string" and not self.seen[guid] then
                if self.seenCount == 200 then self.seen, self.seenCount = {}, 0 end -- bounded memory
                self.seen[guid], self.seenCount = true, (self.seenCount or 0) + 1
                self:OnKill(guid)
            end
        end
    end
end)

--- The objective area of the current step on the world map (NavMap draws it): only for a "do" step, only when the option is on.
function M:UpdateZone()
    local NM = CW.NavMap
    if not NM then return end
    local steps = self.cdb.steps
    local step = steps and self.db.zone and self.enabled and steps[self.cdb.i or 1]
    local key = step and step.t == "DO" and step.target and (step.q .. ":" .. step.target.kind .. step.target.id) or nil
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
    if not box then return end
    -- the target button is secure, which protects the whole widget: no show / hide / resize in combat (redone when it ends)
    if InCombatLockdown and InCombatLockdown() then self.pendingRefresh = true; return end
    local steps = self.cdb.steps
    if not steps then box:SetShown(CW.HUD.editing and true or false); return end
    local i = self.cdb.i or 1
    box.title:SetText(format(L["%s guide: step %d of %d"], self.cdb.name or "", math.min(i, #steps), #steps))
    local step = steps[i]
    if step then
        local text = DG.Describe(step, self.cdb.name)
        local o = step.t == "DO" and M.LogObjective(step)
        if o and (o.numRequired or 0) > 0 then -- progress of the objective, from the quest log
            text = text .. "  " .. Theme.Hex(o.finished and "done" or "goldBright") .. format("%d/%d", o.numFulfilled or 0, o.numRequired) .. "|r"
        end
        box.step:SetText(text)
        local line, colour = self:DoLine(step)
        box.hint:SetText(line or (step.place and "" or L["Position unknown"]))
        box.hint:SetTextColor(Theme.Color(Theme.Palette[colour] and colour or "muted")) -- an unknown key must never break the refresh
    else
        box.step:SetText(L["Guide finished."]); box.hint:SetText("")
    end
    local icon = step and (QUEST_ICON[step.t] or nil)
    box.portrait.tex:SetTexture(Theme.IconPath(icon or (step and "pin" or "check")))
    box.portrait.tex:SetVertexColor(Theme.Color(icon and "goldBright" or step and "gold" or "done"))
    local sh = math.max(PORTRAIT, (box.step:GetStringHeight() or 14) + 2 + (box.hint:GetStringHeight() or 10))
    box:SetHeight(6 + 14 + 6 + sh + 8 + BTN_H + 6)
    box:Show()
    self:ApplyTarget(step)
    self:RefreshList()
end

function M:OnEnable()
    if not box then
        box = CW.HUD.Create("dungeonguide", { w = WIDTH, h = 100, point = "TOPLEFT", x = 20, y = -340, label = L["Dungeon guide"] })
        box.title = Theme.CreateFontString(box, 11, "gold")
        box.title:SetPoint("TOPLEFT", 8, -6); box.title:SetPoint("TOPRIGHT", -8, -6)
        box.title:SetJustifyH("LEFT"); box.title:SetWordWrap(false)
        -- what the step asks: a gold ! to take a quest, a gold ? to hand one in
        box.portrait = CreateFrame("Frame", nil, box) -- no border or fill: the markers sit on the panel, or on nothing when transparent
        box.portrait:SetSize(PORTRAIT, PORTRAIT)
        box.portrait:SetPoint("TOPLEFT", box.title, "BOTTOMLEFT", 0, -6)
        box.portrait.tex = box.portrait:CreateTexture(nil, "ARTWORK")
        box.portrait.tex:SetAllPoints()
        box.step = Theme.CreateFontString(box, 12, "text")
        box.step:SetPoint("TOPLEFT", box.portrait, "TOPRIGHT", 8, -2); box.step:SetPoint("RIGHT", box, "RIGHT", -8, 0)
        box.step:SetJustifyH("LEFT"); box.step:SetWordWrap(true)
        box.hint = Theme.CreateFontString(box, 10, "muted")
        box.hint:SetPoint("TOPLEFT", box.step, "BOTTOMLEFT", 0, -2)
        box.back = iconButton(box, "chevron_right", L["Previous step"], function() M:Move(-1) end, true, true)
        box.back:SetPoint("BOTTOMLEFT", 8, 6)
        box.skip = iconButton(box, "chevron_right", L["Skip this step"], function() M:Move(1) end, true)
        box.skip:SetPoint("BOTTOMLEFT", 38, 6)
        box.list = iconButton(box, "list", L["Steps of the guide"], function() M:ToggleList() end)
        box.list:SetPoint("BOTTOMLEFT", 68, 6)
        box.list:HookScript("OnEnter", function() -- the next steps under the tooltip, without opening the list
            local steps = M.cdb.steps
            if not steps then return end
            local i = M.cdb.i or 1
            GameTooltip:AddLine(" ")
            for k = i, math.min(#steps, i + 3) do
                local cur = k == i
                GameTooltip:AddLine(format("%d. %s", k, DG.Describe(steps[k], M.cdb.name)), cur and 1 or 0.7, cur and 0.82 or 0.7, cur and 0 or 0.7, true)
            end
            GameTooltip:Show()
        end)
        -- target the nearest creature of the objective and mark it with a skull: a secure macro button over a plain icon button
        box.target = iconButton(box, "role_skull", L["Target the nearest one and mark it with a skull"], function() end)
        box.target:SetPoint("BOTTOMRIGHT", -68, 6)
        box.targetAct = CreateFrame("Button", nil, box, "SecureActionButtonTemplate")
        box.targetAct:SetAllPoints(box.target)
        box.targetAct:SetFrameLevel(box.target:GetFrameLevel() + 5)
        box.targetAct:RegisterForClicks("AnyUp", "AnyDown") -- the secure action fires on key down when ActionButtonUseKeyDown is on
        box.targetAct:SetAttribute("type", "macro")
        box.targetAct:SetScript("OnEnter", function(self)
            for _, t in ipairs(box.target.icons) do t:SetVertexColor(Theme.Color("goldBright")) end
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Target the nearest one and mark it with a skull"]); GameTooltip:Show()
        end)
        box.targetAct:SetScript("OnLeave", function() for _, t in ipairs(box.target.icons) do t:SetVertexColor(Theme.Color("text")) end; GameTooltip:Hide() end)
        box.target:Hide(); box.targetAct:Hide()
        box.stop = iconButton(box, "cross", L["Stop the guide"], function() M:Stop() end)
        box.stop:SetPoint("BOTTOMRIGHT", -8, 6)
        box.map = iconButton(box, "pin", L["Mark on the map"], function() M:Waypoint() end)
        box.map:SetPoint("BOTTOMRIGHT", -38, 6)
        -- the step text is a button: a click marks its point on the map
        box.click = CreateFrame("Button", nil, box)
        box.click:SetPoint("TOPLEFT", box.step, "TOPLEFT", -2, 2)
        box.click:SetPoint("BOTTOMRIGHT", box.hint, "BOTTOMRIGHT", 2, -2)
        box.click:SetPoint("RIGHT", box, "RIGHT", -6, 0)
        box.click:SetScript("OnClick", function() M:Waypoint() end)
        box.click:SetScript("OnEnter", function(self)
            box.step:SetTextColor(Theme.Color("goldBright"))
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Click to mark this step on the map."]); GameTooltip:Show()
        end)
        box.click:SetScript("OnLeave", function() box.step:SetTextColor(Theme.Color("text")); GameTooltip:Hide() end)
        local function dragStart() if M.db.lock or CW.HUD.editing or not CW.HUD.CanMove(box) then return end box:StartMoving() end
        local function dragStop() box:StopMovingOrSizing(); CW.HUD.SavePosition(box) end
        box:EnableMouse(true)
        box:RegisterForDrag("LeftButton")
        box:SetScript("OnDragStart", dragStart)
        box:SetScript("OnDragStop", dragStop)
        box.click:RegisterForDrag("LeftButton")
        box.click:SetScript("OnDragStart", dragStart)
        box.click:SetScript("OnDragStop", dragStop)
    end
    self:ApplyLook()
    self:Update()
end
function M:OnOption() if self.enabled then self:ApplyLook() end end
function M:OnDisable() if box then box:Hide() end; self.zoneKey = nil; if CW.NavMap then CW.NavMap.zone = nil end end

for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED" }) do M:On(ev, function(self) self:Update() end) end

----------------------------------------------------------------------
-- Automatic take / hand-in: only the quests of the running guide
----------------------------------------------------------------------
--- The quest ids to handle now, or nil: guide running, option on, Shift not held, and the Comfort option (every quest) off so the
--- two never act on the same dialog.
local function mine(self)
    if not (self.db.auto and self.cdb.steps) or (IsShiftKeyDown and IsShiftKeyDown()) then return nil end
    local comfort = CW.Modules.Get("Comfort")
    if comfort and comfort.enabled and comfort.db.quests then return nil end
    self.qset = self.qset or DG.QuestSet(self.cdb.steps)
    return self.qset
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
