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
    if timer then rows[#rows + 1] = { name = L["Time"] .. ": " .. timer } end
    if inst then
        local list, done = J.BossRows(inst)
        rows[#rows + 1] = { name = ("%s  %d/%d"):format(L["Bosses"], done, #list), head = true }
        for _, r in ipairs(list) do rows[#rows + 1] = { name = "- " .. r.name, dead = r.dead, sub = true } end
    end
    if gains then
        rows[#rows + 1] = { name = L["Gains"], head = true }
        for _, r in ipairs(gains) do rows[#rows + 1] = r end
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
