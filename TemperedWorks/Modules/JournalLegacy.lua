local ADDON_NAME, CW = ...
local L = CW.L

-- Journal, Home and Guides pages: which dungeons and raids you have cleared (the Heritage "Spelunker" challenges read from the game,
-- else tracked here), quest statistics, a small set of own achievements, and the progress of the guides' quest chains.
-- Raids: only the ones that are out are listed (data/Legacy.lua), Hyjal Summit and Barrow Deeps are added by name.
local J = CW.Modules.Get("Journal")
local LG = CW.Legacy
local format, ipairs, pairs = string.format, ipairs, pairs

local function fold(s) return (CW.Settings and CW.Settings.Fold or string.lower)(s or "") end
local function now() return GetServerTime and GetServerTime() or time() end

----------------------------------------------------------------------
-- Raids that are out
----------------------------------------------------------------------
--- Adds the raids of LG.RAIDS the generated data lacks (by name) and marks every listed raid with its opening time.
function J.AddExtras(data)
    local byId = {}
    for _, inst in ipairs(data.instances) do byId[inst.id] = inst end
    for _, r in ipairs(LG.RAIDS) do
        local inst = byId[r.id]
        if not inst and r.en then
            for _, i in ipairs(data.instances) do if i.raid and i.en == r.en then inst = i; break end end -- the data may have it by now
        end
        if not inst and r.en then
            inst = { id = r.id, raid = true, min = 60, max = 60, en = r.en, fr = r.fr, bosses = {} }
            for n, name in ipairs(r.bosses or {}) do inst.bosses[n] = { id = r.id * 100 + n, en = name } end -- synthetic ids: matched by name
            data.instances[#data.instances + 1] = inst
        end
        if inst then inst.open, inst.conq = r.open, r.names end
    end
end

--- A raid is listed when it is out or about to be (it has an opening time); the others wait for "Show content without data".
function J.RaidListed(inst) return inst.open ~= nil end
--- "Opens on 10/12 00:00": the opening in the player's own time zone (the global release is 15:00 PST, midnight in France).
function J.OpenText(inst) return format(L["Opens on %s"], date("%d/%m %H:%M", inst.open)) end
--- Has the raid opened yet?
function J.Opened(inst) return inst.open ~= nil and now() >= inst.open end

----------------------------------------------------------------------
-- Cleared instances: remembered for the account (the game's Heritage challenges are read first when they can be)
----------------------------------------------------------------------
--- Key of the cleared mark of an instance, or of one of its parts (J.db.cleared["189:CATHEDRAL"]).
function J.ClearedKey(instId, partKey) return partKey and (instId .. ":" .. partKey) or instId end

--- Own record only (the game's challenges are read apart): is part `partKey` of instance `instId` cleared?
function J.IsPartCleared(instId, partKey) return (J.db.cleared or {})[J.ClearedKey(instId, partKey)] ~= nil end

--- Own record: is the instance cleared? A multi-part instance (CW.Dungeons) is when every required part is; the instance mark
--- alone is not trusted there (an older save set it with the last boss of the list, which can be one wing's).
local function ownCleared(instId)
    local D = CW.Dungeons
    if D and D.IsMultiPart(instId) then
        for _, key in ipairs(D.RequiredParts(instId)) do if not J.IsPartCleared(instId, key) then return false end end
        return true
    end
    return (J.db.cleared or {})[instId] ~= nil
end

--- A kill of `boss` in `inst`: a raid is cleared when every boss is down, a dungeon with its last boss; a multi-part dungeon (Dire Maul,
--- Stratholme, Scarlet Monastery, Blackrock Spire, Maraudon) part by part, with the part's final bosses (rares and summons never decide),
--- and the instance once every required part is. true when something is new (a part or the instance).
function J.CheckCleared(inst, boss)
    if not J.db then return false end
    local D = CW.Dungeons
    local multi = not inst.raid and D and D.IsMultiPart(inst.id)
    if not multi and (J.db.cleared or {})[inst.id] then return false end
    local ok
    if inst.raid then
        ok = #inst.bosses > 0
        local kills, lockouts = J.cdb.kills, J.Lockouts()
        for _, b in ipairs(inst.bosses) do if not J.BossKilled(inst, b, kills, lockouts) then ok = false; break end end
    elseif multi then
        local pk = boss and D.PartOfBoss(inst.id, boss.id)
        local final = pk and D.FinalOf(inst.id, pk)
        if not final or J.IsPartCleared(inst.id, pk) then return false end
        local kills = J.cdb.kills and J.cdb.kills[inst.id]
        for _, id in ipairs(final) do if not (kills and kills[id]) then return false end end
        J.db.cleared = J.db.cleared or {}
        J.db.cleared[J.ClearedKey(inst.id, pk)] = now()
        if ownCleared(inst.id) then J.db.cleared[inst.id] = now() end
        return true
    else
        ok = boss == inst.bosses[#inst.bosses] -- shortcut: the last boss of the list ends the run, upgrade if a dungeon's order differs
    end
    if ok then J.db.cleared = J.db.cleared or {}; J.db.cleared[inst.id] = now() end
    return ok
end

----------------------------------------------------------------------
-- The game's own challenges (Heritage): read like achievements, by name, as the client lists them
----------------------------------------------------------------------
local apiCache
--- { [folded name] = { done, crit = { { text, done } } } } of the challenges in LG, read from the achievement API (empty without it).
local function readAchievements()
    if apiCache then return apiCache end
    local out, want = {}, {}
    for _, t in ipairs(LG.TIERS) do for _, n in ipairs(t.names) do want[fold(n)] = true end end
    for _, r in ipairs(LG.RAIDS) do for _, n in ipairs(r.names or {}) do want[fold(n)] = true end end
    if GetCategoryList and GetCategoryNumAchievements and GetAchievementInfo then
        pcall(function()
            for _, cat in ipairs(GetCategoryList() or {}) do
                for i = 1, GetCategoryNumAchievements(cat) or 0 do
                    local id, name, _, completed = GetAchievementInfo(cat, i)
                    if name and want[fold(name)] then
                        local a = { id = id, done = completed and true or false, crit = {} }
                        for c = 1, (GetAchievementNumCriteria and GetAchievementNumCriteria(id) or 0) do
                            local text, _, done = GetAchievementCriteriaInfo(id, c)
                            if text and text ~= "" then a.crit[#a.crit + 1] = { text = text, done = done and true or false } end
                        end
                        out[fold(name)] = a
                    end
                end
            end
        end)
    end
    apiCache = out
    return out
end

--- Forget what was read (the achievement list changed, the window opens again).
function J.LegacyRefresh() apiCache = nil; J.legacyIndex = nil end

local function findAch(names)
    local a = readAchievements()
    for _, n in ipairs(names or {}) do if a[fold(n)] then return a[fold(n)] end end
end

local function instByName(data, id)
    for _, inst in ipairs(data.instances) do if inst.id == id then return inst end end
end

--- Display name of a challenge entry: its instance names ("a / b" for an "or"), the wing after a colon.
local function entryName(data, e)
    local names = {}
    for _, id in ipairs(e.ids) do
        local inst = instByName(data, id)
        names[#names + 1] = inst and J.Name(inst) or ("#" .. id)
    end
    local s = table.concat(names, " / ")
    if e.wing then s = s .. ": " .. (LG.WINGS[e.wing] or e.wing) end
    return s
end

--- Whole words of `s` between spaces (so "east" never matches inside "northeast"), folded.
local function words(s) local w = fold(s):gsub("[^%w\128-\255]+", " "); return " " .. w:gsub("^%s+", ""):gsub("%s+$", "") .. " " end
local function hasPhrase(hay, phrase) return phrase ~= nil and phrase ~= "" and hay:find(words(phrase), 1, true) ~= nil end

--- Does an achievement criterion text name this entry's instance (and its wing)? The wing is matched by the part's labels of
--- CW.Dungeons (localized full label, short label, aliases) and the wing names of LG, as whole words.
local function criterionHit(inst, text, wing)
    local hay = words(text)
    local D, partKey = CW.Dungeons, wing and LG.WING_PART[wing]
    local part = partKey and D and D.PartByKey(inst.id, partKey)
    if part and hasPhrase(hay, part.label) then return true end
    if not (hasPhrase(hay, inst.en) or (inst.fr and hasPhrase(hay, inst.fr))) then return false end
    if not wing then return true end
    local cands = { LG.WINGS[wing], wing }
    if part then
        cands[#cands + 1] = part.short
        for _, w in ipairs(part.words or {}) do cands[#cands + 1] = w end
    end
    for _, c in ipairs(cands) do if hasPhrase(hay, c) then return true end end
    return false
end

--- Done state of an entry: the game's criterion when one matches (instance name, and the wing's), else our own record
--- (per wing for a wing entry, per instance otherwise).
local function entryDone(data, e, ach)
    local own = false
    local partKey = e.wing and LG.WING_PART[e.wing]
    for _, id in ipairs(e.ids) do
        if partKey then
            if J.IsPartCleared(id, partKey) then own = true end
        elseif ownCleared(id) then own = true end
    end
    for _, c in ipairs(ach and ach.crit or {}) do
        for _, id in ipairs(e.ids) do
            local inst = instByName(data, id)
            if inst and criterionHit(inst, c.text, e.wing) then return c.done, true end
        end
    end
    return own, false
end

--- The dungeon challenges with their state: { { tier, name, entries = { { name, done } }, n, total, done, api } }.
function J.Challenges()
    local data = J.Data()
    if not data then return {} end
    local out = {}
    for _, tier in ipairs(LG.TIERS) do
        local ach = findAch(tier.names)
        local row = { tier = tier, name = tier.name, entries = {}, n = 0, total = #tier.dungeons, api = ach ~= nil }
        for _, e in ipairs(tier.dungeons) do
            local done = entryDone(data, e, ach)
            row.entries[#row.entries + 1] = { name = entryName(data, e), done = done }
            if done then row.n = row.n + 1 end
        end
        row.done = (ach and ach.done) or row.n == row.total
        out[#out + 1] = row
    end
    return out
end

--- Is the instance cleared: the game says so (a challenge entry or the Conqueror challenge) or we saw it.
function J.IsCleared(inst)
    if ownCleared(inst.id) then return true end
    if inst.conq then
        local ach = findAch(inst.conq)
        return ach ~= nil and ach.done
    end
    if not J.legacyIndex then
        J.legacyIndex = {}
        local per = {}
        for _, row in ipairs(J.Challenges()) do
            for i, e in ipairs(row.tier.dungeons) do
                for _, id in ipairs(e.ids) do
                    local p = per[id] or { all = true }
                    per[id] = p
                    if not row.entries[i].done then p.all = false end
                end
            end
        end
        for id, p in pairs(per) do J.legacyIndex[id] = p.all end
    end
    return J.legacyIndex[inst.id] == true
end

----------------------------------------------------------------------
-- Statistics and achievements
----------------------------------------------------------------------
--- Pure: the figures of the home page from the data and a quest counter `open(instId) -> open, total` (nil without Questie).
function J.Stats(data, isCleared, open, challenges)
    local s = { dungeons = 0, cleared = 0, raids = 0, raidsCleared = 0, questsDone = 0, questsTotal = 0, perfect = 0, perfectOf = 0, hasQuests = false,
        points = 0, maxPoints = 0 }
    for _, inst in ipairs(data.instances) do
        if inst.raid then
            if J.RaidListed(inst) then
                s.raids = s.raids + 1
                if isCleared(inst) then s.raidsCleared = s.raidsCleared + 1 end
            end
        elseif not J.IsFuture(inst) then
            s.dungeons = s.dungeons + 1
            if isCleared(inst) then s.cleared = s.cleared + 1 end
            local n, total = open(inst.id)
            if n and total and total > 0 then
                s.hasQuests = true
                s.questsDone, s.questsTotal = s.questsDone + (total - n), s.questsTotal + total
                s.perfectOf = s.perfectOf + 1
                if n == 0 then s.perfect = s.perfect + 1 end
            end
        end
    end
    for _, row in ipairs(challenges or {}) do
        s.maxPoints = s.maxPoints + 1
        if row.done then s.points = s.points + 1 end
        s[row.tier.key] = row.done
    end
    s.maxPoints = s.maxPoints + s.raids
    s.points = s.points + s.raidsCleared
    return s
end

-- Own achievements: { key, name, desc, prog(stats) -> value, goal }. Unlocked for good once reached.
local function count(min, field) return function(s) return s[field], min end end
J.TROPHIES = {
    { key = "d1", name = L["First Steps"], desc = L["Clear a dungeon."], prog = count(1, "cleared") },
    { key = "d5", name = L["Delver"], desc = L["Clear 5 dungeons."], prog = count(5, "cleared") },
    { key = "d15", name = L["Cave Dweller"], desc = L["Clear 15 dungeons."], prog = count(15, "cleared") },
    { key = "dall", name = L["Completionist"], desc = L["Clear every dungeon."], prog = function(s) return s.cleared, math.max(s.dungeons, 1) end },
    { key = "novice", name = L["Novice Spelunker"], desc = L["Complete the Novice Spelunker challenge."], prog = function(s) return s.novice and 1 or 0, 1 end },
    { key = "experienced", name = L["Experienced Spelunker"], desc = L["Complete the Experienced Spelunker challenge."], prog = function(s) return s.experienced and 1 or 0, 1 end },
    { key = "master", name = L["Master Spelunker"], desc = L["Complete the Master Spelunker challenge."], prog = function(s) return s.master and 1 or 0, 1 end },
    { key = "q25", name = L["Errand Runner"], desc = L["Complete 25 dungeon quests."], prog = count(25, "questsDone"), quests = true },
    { key = "q100", name = L["Quest Hoarder"], desc = L["Complete 100 dungeon quests."], prog = count(100, "questsDone"), quests = true },
    { key = "qall", name = L["Scribe of the Deeps"], desc = L["Complete every dungeon quest."], prog = function(s) return s.questsDone, math.max(s.questsTotal, 1) end, quests = true },
    { key = "p1", name = L["Tidy Delver"], desc = L["Finish all the quests of one dungeon."], prog = count(1, "perfect"), quests = true },
    { key = "p5", name = L["Perfectionist"], desc = L["Finish all the quests of 5 dungeons."], prog = count(5, "perfect"), quests = true },
    { key = "pall", name = L["Flawless Archive"], desc = L["Finish all the quests of every dungeon that has some."], prog = function(s) return s.perfect, math.max(s.perfectOf, 1) end, quests = true },
    { key = "r1", name = L["Raid Initiate"], desc = L["Clear a raid."], prog = count(1, "raidsCleared") },
    { key = "rall", name = L["Conqueror"], desc = L["Clear every raid that is out."], prog = function(s) return s.raidsCleared, math.max(s.raids, 1) end },
    { key = "att", name = L["Dragon's Attunement"], desc = L["Get the Drakefire Amulet."], prog = function(s) return s.attuned and 1 or 0, 1 end },
}

--- Pure: { value, goal, unlocked } of a trophy for the figures `s` and what is already unlocked (`got`).
function J.TrophyState(t, s, got)
    local v, goal = t.prog(s)
    return v, goal, (got and got[t.key]) ~= nil or v >= goal
end

local function questOpen(instId) return J.OpenCount(instId, UnitLevel and UnitLevel("player") or 1) end

--- The figures for the home page (reads the game; quest counts need Questie).
function J.HomeStats()
    local data = J.Data()
    if not data then return nil end
    local s = J.Stats(data, J.IsCleared, questOpen, J.Challenges())
    local g = LG.GUIDES[1]
    s.attuned = (GetItemCount and GetItemCount(g.amulet) or 0) > 0
    s.trophies = 0
    return s
end

--- Records the trophies the figures reach; a toast for the new ones (one for all when there are many). Returns the number of new ones.
function J.CheckTrophies(s)
    local got = J.db.trophies
    if not got then got = {}; J.db.trophies = got end
    local new, first = 0, nil
    for _, t in ipairs(J.TROPHIES) do
        local _, _, ok = J.TrophyState(t, s, nil)
        if ok and not got[t.key] and not (t.quests and not s.hasQuests) then
            got[t.key] = now()
            new = new + 1
            first = first or t
        end
    end
    if new > 0 and CW.Toast then
        CW.Toast.Show({ key = "journalTrophy", title = L["Journal achievement"], duration = 8,
            text = new == 1 and first.name or format(L["%d achievements unlocked"], new) })
    end
    return new
end

----------------------------------------------------------------------
-- Guides: progress of a quest chain
----------------------------------------------------------------------
local function questDone(id) return C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(id) or false end
local function inLog(id) return C_QuestLog and C_QuestLog.GetLogIndexForQuestID and (C_QuestLog.GetLogIndexForQuestID(id) or 0) > 0 or false end

--- Title of a quest: the client's, English fallback.
function J.QuestTitle(id, fallback)
    local t = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(id)
    if t and t ~= "" then return t end
    return fallback
end

--- Pure: state of a step from `done(id)` and `log(id)`: "done", "log" (a quest of it is in your log), "part" (some quests done) or "todo".
function J.StepState(step, done, log)
    local n = 0
    for _, id in ipairs(step.q) do if done(id) then n = n + 1 end end
    if n == #step.q then return "done", n end
    for _, id in ipairs(step.q) do if log(id) then return "log", n end end
    return n > 0 and "part" or "todo", n
end

--- The steps of a guide for a side with their state, the first step still to do marked `next`, and the steps done.
function J.GuideSteps(guide, side, done, log)
    local out, nDone, nextSet = {}, 0, false
    for i, step in ipairs(guide[side] or {}) do
        local st, n = J.StepState(step, done or questDone, log or inLog)
        local row = { step = step, state = st, n = n, index = i }
        if st == "done" then nDone = nDone + 1 elseif not nextSet then row.next = true; nextSet = true end
        out[#out + 1] = row
    end
    return out, nDone
end

--- The quest of a step to act on: the first one not done yet (the last when all are).
function J.StepTarget(step, done)
    for _, id in ipairs(step.q) do if not (done or questDone)(id) then return id end end
    return step.q[#step.q]
end

--- Objectives of the quests of a step that are in your log: { { text, finished } }.
function J.StepObjectives(step)
    local out = {}
    for _, id in ipairs(step.q) do
        if inLog(id) and C_QuestLog.GetQuestObjectives then
            for _, o in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
                if o.text and o.text ~= "" then out[#out + 1] = { text = o.text, finished = o.finished and true or false } end
            end
        end
    end
    return out
end

--- Questie's view of a quest as the journal's quest rows have it ({ id, name, starterId, starterKind, starter }), where it starts
--- or (`finish`) where it is handed in. nil without Questie or a known creature / object.
function J.QuestRef(id, finish)
    local DB = J.Qmod("QuestieDB")
    if not (DB and DB.QueryQuestSingle) then return nil end
    local by = DB.QueryQuestSingle(id, finish and "finishedBy" or "startedBy")
    local kind, npc = "npc", by and by[1] and by[1][1]
    if not npc then kind, npc = "object", by and by[2] and by[2][1] end
    if not npc and not finish then kind, npc = "item", by and by[3] and by[3][1] end
    if not npc then return nil end
    local fn = kind == "item" and DB.QueryItemSingle or kind == "object" and DB.QueryObjectSingle or DB.QueryNPCSingle
    return { id = id, name = DB.QueryQuestSingle(id, "name"), starterId = npc, starterKind = kind, starter = fn and fn(npc, "name") or nil }
end

--- Show where to go for a step on the map (Questie's icons), or with `waypoint` as a TomTom / built-in waypoint: where its next quest
--- starts, or where to hand it in once it is in your log.
function J.StepGo(step, waypoint)
    local id = J.StepTarget(step)
    local q = J.QuestRef(id, inLog(id))
    if not q then
        print("|cffd4af37TemperedWorks:|r " .. (J.Qmod("QuestieDB") and L["Questie has no location for this quest."] or L["Install Questie to see where to go."]))
        return false
    end
    if waypoint then return J.Waypoint(q) end
    return J.ShowOnMap(q)
end

--- Your side's key in the guide ("Alliance" or "Horde").
function J.Side() return UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "Horde" or "Alliance" end

----------------------------------------------------------------------
-- /tw journal legacy: what this client offers, to wire the Heritage reader to the real API
----------------------------------------------------------------------
function J.LegacyDump(say)
    local found = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and (k:lower():find("heritage", 1, true) or k:lower():find("legacy", 1, true)) then
            found[#found + 1] = k .. " (" .. type(v) .. ")"
            if type(v) == "table" and k:find("^C_") then
                for m in pairs(v) do found[#found + 1] = "   " .. k .. "." .. tostring(m) end
            end
        end
    end
    table.sort(found)
    say(format("Heritage / Legacy names in _G: %d", #found))
    for _, l in ipairs(found) do say(l) end
    J.LegacyRefresh()
    for _, row in ipairs(J.Challenges()) do
        say(format("%s: %s, %d/%d%s", row.name, row.api and "read from the achievement list" or "NOT in the achievement list", row.n, row.total, row.done and " (done)" or ""))
    end
    for k, a in pairs(readAchievements()) do
        say(format("achievement %s id=%s done=%s criteria=%d", k, tostring(a.id), tostring(a.done), #a.crit))
        for _, c in ipairs(a.crit) do say("   " .. c.text .. (c.done and " [x]" or " [ ]")) end
    end
end

-- Quests, bags and the lockouts change while the page is open.
local function changed() if CW.JournalPages then CW.JournalPages.Changed() end end
J:On("QUEST_LOG_UPDATE", changed)
J:On("QUEST_TURNED_IN", changed)
J:On("BAG_UPDATE_DELAYED", changed)
