local ADDON_NAME, CW = ...
local L = CW.L

-- Boss list widget of the Journal module: inside a dungeon or raid, lists its bosses with a killed mark, and can take the
-- place of the own quest tracker. Kills come from BOSS_KILL / ENCOUNTER_END and are kept in the character's settings
-- (survive a /reload); raids also read the saved lockout.
local Theme = CW.Theme
local J = CW.Modules.Get("Journal")
local ipairs = ipairs

local ROW, PAD, KEEP = 16, 10, 3600 -- kills of an instance left for more than an hour are forgotten (the game resets it)

--- Instance of the data the player is in (map id = instance id), nil outside. Pure but for the game calls.
local function current()
    local inside = IsInInstance and IsInInstance()
    if not inside then return nil end
    local name, _, _, _, _, _, _, mapID = GetInstanceInfo()
    local data = J.Data()
    if not (data and mapID) then return nil end
    for _, inst in ipairs(data.instances) do if inst.id == mapID then return inst end end
    for _, inst in ipairs(data.instances) do -- raids added by name (no known map id yet)
        if inst.open and name and (name == inst.en or name == inst.fr) then return inst end
    end
end

--- The boss of `inst` an encounter is: by encounter id, else by name (the added raids have synthetic ids). nil when unknown.
local function bossOf(inst, id, name)
    for _, b in ipairs(inst.bosses) do if b.id == id then return b end end
    if name then
        for _, b in ipairs(inst.bosses) do if name == b.en or name == b.fr then return b end end
    end
end

--- True when the boss list is on screen: the quest list keeps only the instance's quests.
function J.BossesShown() return J.enabled and J.db.bossWidget and current() ~= nil end
CW.QuestTracker.OnlyHere = function() return J.BossesShown() and J.db.replaceQuests end
CW.QuestTracker.HereIds = function() local inst = current(); return inst and J.QuestSet(inst.id) end

--- Boss killed in this run? Marks stored by encounter id, lockouts for raids.
function J.BossKilled(inst, boss, kills, lockouts)
    if kills and kills[inst.id] and kills[inst.id][boss.id] then return true end
    return J.Killed(lockouts or {}, inst, boss) == true
end

--- `elapsed` = seconds since the run started (stored in place of `true` so the list can show the kill time).
function J.MarkKill(cdb, instId, encounterId, now, elapsed)
    cdb.kills = cdb.kills or {}
    local k = cdb.kills[instId] or {}
    cdb.kills[instId] = k
    k[encounterId] = elapsed or true
    k.seen = now
end

local function onKill(self, _, id, name)
    local inst = current()
    local D = CW.Modules.Get("Dungeon")
    local run = D and D:Run()
    local boss = inst and bossOf(inst, id, name)
    if inst and boss then
        J.MarkKill(self.cdb, inst.id, boss.id, time(), run and run.start and math.max(time() - run.start, 0))
        J.CheckCleared(inst, boss)
    elseif inst and id then
        J.MarkKill(self.cdb, inst.id, id, time(), run and run.start and math.max(time() - run.start, 0))
    end
    J.UpdateBosses()
end
J:On("BOSS_KILL", onKill)
J:On("ENCOUNTER_END", function(self, _, id, name, _, _, success) if success == 1 then onKill(self, _, id, name) end end)
J:On("UPDATE_INSTANCE_INFO", function()
    local inst = current()
    if inst and inst.raid then J.CheckCleared(inst) end -- the lockout may say every boss is down
    J.UpdateBosses()
end)

J:On("PLAYER_ENTERING_WORLD", function(self)
    local inst = current()
    if inst then
        local k = self.cdb.kills and self.cdb.kills[inst.id]
        if k and (time() - (k.seen or 0)) > KEEP then self.cdb.kills[inst.id] = nil end
        if RequestRaidInfo then RequestRaidInfo() end
    end
    J.UpdateBosses()
end)

--- Rows { name, dead } of the instance's bosses and the killed count.
function J.BossRows(inst)
    local kills, lockouts, rows, done = J.cdb.kills, J.Lockouts(), {}, 0
    for i, boss in ipairs(inst.bosses) do
        local dead = J.BossKilled(inst, boss, kills, lockouts)
        if dead then done = done + 1 end
        local t = kills and kills[inst.id] and kills[inst.id][boss.id]
        local stamp = type(t) == "number" and (" " .. ("%d:%02d"):format(math.floor(t / 60), math.floor(t) % 60)) or ""
        rows[i] = { name = J.Name(boss) .. stamp, dead = dead }
    end
    return rows, done
end

--- Pure: the "to take here" and "to hand in here" rows of an instance. `list`: { id, name, status, take, give } (take / give: the quest
--- starts / is handed in inside this instance); `log`: { [id] = { done } } (your quest log); `done`: { [id] = true } (handed in);
--- `seen`: { take = {}, give = {} }, the quests listed during this run (filled here), so a quest taken or handed in stays listed,
--- greyed. Returns takeRows, takeDone, takeTotal, giveRows, giveDone, giveTotal; rows: { name, dead, ready }.
function J.HereRows(list, log, done, seen)
    local take, give, td, gd = {}, {}, 0, 0
    for _, q in ipairs(list) do
        local inLog, isDone = log[q.id], done[q.id] and not log[q.id]
        if q.take and (seen.take[q.id] or (not isDone and (inLog or q.status == "avail"))) then
            seen.take[q.id] = true
            local got = inLog or isDone
            if got then td = td + 1 end
            take[#take + 1] = { name = q.name, dead = got and true or false }
        end
        if q.give and (seen.give[q.id] or inLog) then
            seen.give[q.id] = true
            if isDone then gd = gd + 1 end
            give[#give + 1] = { name = q.name, dead = isDone and true or false, ready = inLog and inLog.done or false }
        end
    end
    return take, td, #take, give, gd, #give
end

local here = { places = {}, run = nil } -- places: instance id -> { [quest id] = { take, give } } (fixed); run: { inst, take, give }

--- The instance's quests with where they start and end, cached until your quest log changes (`sig`). nil without Questie.
local function hereList(inst, sig)
    if here.inst == inst.id and here.sig == sig then return here.list end
    local level = UnitLevel and UnitLevel("player") or 1
    local all = J.Quests(inst.id, level)
    if not all then return nil end
    local entrance = J.Entrance(inst.id, J.Name(inst))
    local places = here.places[inst.id] or {}
    here.places[inst.id] = places
    local function inside(p) return p and p.inside and entrance and p.map == entrance.map and p.x == entrance.x and p.y == entrance.y or false end
    local list = {}
    for _, q in ipairs(all) do
        local pl = places[q.id]
        if not pl then
            pl = { take = inside(J.QuestPlace(q)), give = inside(J.QuestPlace(q, true)) }
            places[q.id] = pl
        end
        if pl.take or pl.give then list[#list + 1] = { id = q.id, name = q.name, status = q.status, take = pl.take, give = pl.give } end
    end
    here.inst, here.sig, here.list = inst.id, sig, list
    return list
end

--- Rows of the "quests here" part of the instance section (nil when there is nothing to show).
function J.HereQuestRows(inst)
    if not J.db.hereQuests then return nil end
    local log, ids = {}, {}
    local Log = CW.QuestTracker.Log
    for _, e in ipairs(Log and Log.Entries() or {}) do
        if e.id then log[e.id] = { done = e.done }; ids[#ids + 1] = e.id .. (e.done and "+" or "") end
    end
    table.sort(ids)
    local list = hereList(inst, table.concat(ids, ","))
    if not list or #list == 0 then return nil end
    if not (here.run and here.run.inst == inst.id) then here.run = { inst = inst.id, take = {}, give = {} } end
    local complete = _G.Questie and Questie.db and Questie.db.char and Questie.db.char.complete or {}
    local take, td, tn, give, gd, gn = J.HereRows(list, log, complete, here.run)
    if tn + gn == 0 then return nil end
    local rows = {}
    if tn > 0 then
        rows[#rows + 1] = { name = ("%s  %d/%d"):format(L["To take here"], td, tn), head = true }
        for _, r in ipairs(take) do rows[#rows + 1] = { name = "- " .. r.name .. (r.dead and " - " .. L["taken"] or ""), dead = r.dead, sub = true } end
    end
    if gn > 0 then
        rows[#rows + 1] = { name = ("%s  %d/%d"):format(L["To hand in here"], gd, gn), head = true }
        for _, r in ipairs(give) do
            local tag = r.dead and (" - " .. L["handed in"]) or r.ready and (" - " .. L["ready"]) or ""
            rows[#rows + 1] = { name = "- " .. r.name .. tag, dead = r.dead, ready = r.ready, sub = true }
        end
    end
    return rows
end

--- Boss section drawn inside the own quest tracker (nil outside an instance or when the widget is used instead).
local function integrated()
    local qm = CW.QuestTracker.mod
    return J.db.bossInTracker and qm.enabled and qm.db.custom
end
-- One section for the instance: its name, the run timer, the bosses, then the gains. Either half can be missing.
table.insert(CW.QuestTracker.Providers, function()
    local inst = J.BossesShown() and integrated() and current()
    local D = CW.Modules.Get("Dungeon")
    local runName, timer, gains = nil, nil, nil
    if D and D.TrackerParts then runName, timer, gains = D.TrackerParts() end
    if not (inst or gains) then return nil end
    local rows, title = {}, inst and J.Name(inst) or runName
    -- stable key: the text changes every second and must not replay the reveal animation
    if timer then rows[#rows + 1] = { name = L["Time"] .. ": " .. timer, key = "time" } end
    if inst then
        local list, done = J.BossRows(inst)
        rows[#rows + 1] = { name = ("%s  %d/%d"):format(L["Bosses"], done, #list), head = true }
        for _, r in ipairs(list) do rows[#rows + 1] = { name = "- " .. r.name, dead = r.dead, sub = true } end
        local ok, qrows = pcall(J.HereQuestRows, inst) -- Questie's data may be missing or change shape: never break the section
        if ok and qrows then for _, r in ipairs(qrows) do rows[#rows + 1] = r end end
    end
    if gains then
        rows[#rows + 1] = { name = L["Gains"], head = true }
        for gi, r in ipairs(gains) do r.key = "gain" .. gi; rows[#rows + 1] = r end
    end
    return { title = title or L["Dungeon"], rows = rows }
end)

local frame
local function build()
    local f = CW.HUD.Create("journalbosses", { w = 230, h = 60, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -40, y = -220, label = L["Boss list"] })
    f.title = Theme.CreateFontString(f, 12, "goldBright")
    f.title:SetPoint("TOPLEFT", PAD, -8)
    f.title:SetPoint("RIGHT", f, "RIGHT", -PAD, 0)
    f.title:SetJustifyH("LEFT"); f.title:SetWordWrap(false)
    f.rows = {}
    return f
end

local function paint()
    if not J.enabled then if frame then frame:Hide() end return end
    local inst = J.db.bossWidget and not integrated() and current()
    if not inst then
        if frame then frame:SetShown(CW.HUD.editing and true or false) end
        return
    end
    frame = frame or build()
    CW.HUD.SetBackground(frame, J.db.bossBackground ~= false)
    CW.HUD.SetOpacity(frame, (J.db.bossOpacity or 85) / 100)
    local rows, done = J.BossRows(inst)
    for i, row in ipairs(rows) do
        local r = frame.rows[i]
        if not r then
            r = Theme.CreateFontString(frame, 12, "text")
            r:SetPoint("TOPLEFT", PAD, -(26 + (i - 1) * ROW))
            r:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
            r:SetJustifyH("LEFT"); r:SetWordWrap(false)
            frame.rows[i] = r
        end
        r:SetText((row.dead and "|cff808080" or "") .. row.name .. (row.dead and " - " .. L["killed"] .. "|r" or ""))
        r:Show()
    end
    for i = #inst.bosses + 1, #frame.rows do frame.rows[i]:Hide() end
    frame.title:SetText(("%s  %d/%d"):format(J.Name(inst), done, #inst.bosses))
    frame:SetHeight(32 + #inst.bosses * ROW)
    frame:Show()
end

function J.UpdateBosses()
    paint()
    local List = CW.QuestTracker.List
    if List then List.Refresh() end -- the quest list shows or hides with the boss list
end
J.OnOption, J.OnEnable, J.OnDisable = J.UpdateBosses, J.UpdateBosses, J.UpdateBosses
