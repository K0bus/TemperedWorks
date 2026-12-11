local ADDON_NAME, CW = ...
local L = CW.L

-- QuestProgress: a small window with a progress bar per objective, shown while you work on a tracked quest: when you target
-- or point at a creature an objective asks for, and when a count goes up. The game gives no distance to quest objectives,
-- so "approaching" is read from the target. Positioned like the other HUD widgets (drag it while the widgets are unlocked).
local Theme, HUD = CW.Theme, CW.HUD
local Q = CW.QuestTracker
local M, Log = Q.mod, Q.Log
local format, ipairs, pairs, max, min = string.format, ipairs, pairs, math.max, math.min

local W, ROW_H, MAX_ROWS = 280, 34, 4

----------------------------------------------------------------------
-- Pure helpers (tested offline)
----------------------------------------------------------------------

--- "Young Wolf slain: 3/10" -> "Young Wolf slain".
function Q.Label(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", ""))
end

--- True when an unfinished objective's text names this creature.
function Q.Matches(obj, name)
    if type(name) ~= "string" or name == "" or obj.done then return false end
    return obj.text:lower():find(name:lower(), 1, true) ~= nil
end

--- True when any count went up compared with the last seen counts (`prev` = list of numbers, nil = first sight).
function Q.Gained(prev, objs)
    if not prev then return false end
    for i, o in ipairs(objs) do if o.cur > (prev[i] or 0) then return true end end
    return false
end

--- Opacity of the window `t` seconds after it opened: quick fade in, hold, slow fade out.
function Q.PopupAlpha(t, hold)
    local IN, OUT = 0.2, 0.6
    if t < 0 then return 0 end
    if t < IN then return t / IN end
    if t < IN + hold then return 1 end
    local o = (t - IN - hold) / OUT
    return o >= 1 and 0 or 1 - o
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local frame, startT
local listData -- { title, objs } while the progress shows as a section of the quest list

local setFont = Q.SetFont

--- True when the progress is drawn inside the own quest tracker instead of the floating window.
local function inList() return M.db.popupInList and M.db.custom end

local function refreshList()
    if Q.List then Q.List.Refresh() end
end

local function build()
    if frame then return frame end
    local f = HUD.Create("questprogress", { w = W, h = 80, point = "RIGHT", x = -60, y = 0, label = L["Quest progress"],
        resize = { min = 0.5, max = 2, onChange = Q.OnResize("popupScale") } })
    f.title = Theme.CreateFontString(f, 13, "goldBright")
    f.title:SetPoint("TOPLEFT", 10, -8)
    f.title:SetPoint("RIGHT", f, "RIGHT", -10, 0)
    f.title:SetWordWrap(false)
    f.rows = {}
    for i = 1, MAX_ROWS do
        local r = {}
        r.label = Theme.CreateFontString(f, 11, "text")
        r.label:SetPoint("TOPLEFT", 10, -(28 + (i - 1) * ROW_H))
        r.label:SetPoint("RIGHT", f, "RIGHT", -10, 0)
        r.label:SetWordWrap(false)
        r.label:SetJustifyH("LEFT")
        r.bar = Theme.CreateProgressBar(f, 8, "gold")
        r.bar:SetWidth(W - 76)
        r.bar:SetPoint("TOPLEFT", r.label, "BOTTOMLEFT", 0, -3)
        r.count = Theme.CreateFontString(f, 11, "muted")
        r.count:SetPoint("LEFT", r.bar, "RIGHT", 8, 0)
        f.rows[i] = r
    end
    f:SetAlpha(0)
    f:Hide()
    frame = f
    return f
end

--- Fill the window: `title` and a list of { text, cur, max, done }.
local function fill(title, objs)
    local f, db = build(), M.db
    HUD.SetScale(f, (db.popupScale or 100) / 100)
    setFont(f.title, db.popupSize + 2)
    f.title:SetText(title)
    local n = min(#objs, MAX_ROWS)
    for i = 1, MAX_ROWS do
        local r, o = f.rows[i], objs[i]
        r.label:SetShown(i <= n); r.bar:SetShown(i <= n); r.count:SetShown(i <= n)
        if i <= n then
            setFont(r.label, db.popupSize); setFont(r.count, db.popupSize)
            r.label:SetText(Q.Label(o.text))
            r.count:SetText(format("%d/%d", o.cur, o.max))
            r.bar.fill:SetVertexColor(Theme.Color(o.done and "done" or "gold"))
            r.bar:SetProgress(o.done and o.max or o.cur, o.max)
        end
    end
    f:SetHeight(34 + n * ROW_H)
end

function M:ShowProgress(entry, objs)
    if not self.db.popup then return end
    if inList() then
        listData = { title = entry.title, objs = objs or Log.Objectives(entry) }
        M.shownKey = entry.key
        startT = GetTime()
        refreshList()
        return
    end
    fill(entry.title, objs or Log.Objectives(entry))
    M.shownKey = entry.key
    startT = GetTime()
    frame:SetAlpha(0)
    frame:Show()
end

--- Keep the window up (and its bars current) while it still shows `entry`: called while you stand in that quest's area.
function M:HoldProgress(entry)
    if not (startT and M.shownKey == entry.key) then return end
    if inList() then
        listData = { title = entry.title, objs = Log.Objectives(entry) }
        startT = GetTime() - 0.3
        refreshList()
        return
    end
    fill(entry.title, Log.Objectives(entry))
    startT = GetTime() - 0.3 -- past the fade-in, back at the start of the hold
end

--- Preview with sample data (and the HUD edit mode sample).
function Q.Preview()
    M.shownKey = nil
    if inList() then
        listData = { title = L["Sample quest"], objs = { { text = L["Young Wolf slain: 3/10"], cur = 3, max = 10, done = false },
            { text = L["Wolf Meat: 8/8"], cur = 8, max = 8, done = true } } }
        startT = GetTime()
        refreshList()
        return
    end
    fill(L["Sample quest"], { { text = L["Young Wolf slain: 3/10"], cur = 3, max = 10, done = false },
        { text = L["Wolf Meat: 8/8"], cur = 8, max = 8, done = true } })
    startT = GetTime()
    frame:SetAlpha(0)
    frame:Show()
end

function M:AnimateProgress()
    if inList() then
        if frame and frame:IsShown() then frame:SetAlpha(0); frame:Hide() end
        if listData and not (startT and GetTime() - startT < 0.2 + (self.db.popupHold or 6)) then
            listData, startT = nil, nil
            refreshList()
        end
        return
    elseif listData then
        listData, startT = nil, nil -- switched back to the window: forget the list section
        refreshList()
    end
    if not frame then return end
    if HUD.editing then
        if not frame.sample then frame.sample = true; Q.Preview() end
        frame:SetAlpha(1); frame:Show()
        return
    elseif frame.sample then
        frame.sample = false; frame:SetAlpha(0); frame:Hide()
    end
    if not startT then return end
    local a = Q.PopupAlpha(GetTime() - startT, self.db.popupHold or 6)
    frame:SetAlpha(a)
    if a <= 0 then frame:Hide(); startT = nil end
end
M:Every(0.1, function(self) self:AnimateProgress() end)

-- Section of the own quest tracker: one bar per objective, after the dungeon section (order 1) and before the quests.
table.insert(Q.Providers, function()
    if not (M.enabled and M.db.popup and inList()) then return nil end
    local d = listData
    if not d and HUD.editing then -- edit mode: a sample so the section can be placed
        d = { title = L["Sample quest"], objs = { { text = L["Young Wolf slain: 3/10"], cur = 3, max = 10, done = false },
            { text = L["Wolf Meat: 8/8"], cur = 8, max = 8, done = true } } }
    end
    if not d then return nil end
    local rows = {}
    for i, o in ipairs(d.objs) do
        if i > MAX_ROWS then break end
        rows[#rows + 1] = { name = Q.Label(o.text), bar = { cur = o.done and o.max or o.cur, max = o.max, done = o.done } }
    end
    return { title = d.title, order = 1, rows = rows }
end)

----------------------------------------------------------------------
-- Triggers
----------------------------------------------------------------------
local lastName
local snap = {} -- quest key -> counts last seen

--- A tracked quest with an unfinished objective naming `name` shows the window.
local function checkName(self, name)
    if not name or name == lastName then return end
    lastName = name
    for _, e in ipairs(Log.Entries()) do
        if e.watched and not e.done then
            local objs = Log.Objectives(e)
            for _, o in ipairs(objs) do
                if Q.Matches(o, name) then return self:ShowProgress(e, objs) end
            end
        end
    end
end

local function unitName(unit)
    if not (UnitExists and UnitExists(unit)) or (UnitIsPlayer and UnitIsPlayer(unit)) or (UnitIsDead and UnitIsDead(unit)) then return nil end
    local name = UnitName and UnitName(unit)
    if type(name) ~= "string" or (issecretvalue and issecretvalue(name)) then return nil end
    return name
end

Q.Listen("PLAYER_TARGET_CHANGED", function(self)
    if self.db.popupTarget then
        local n = unitName("target")
        if n then checkName(self, n) else lastName = nil end
    end
end)
Q.Listen("UPDATE_MOUSEOVER_UNIT", function(self)
    if self.db.popupTarget then checkName(self, unitName("mouseover")) end
end)

--- The first look at the log only records the counts; later changes show the quest that advanced.
Q.Listen("QUEST_LOG_UPDATE", function(self)
    local seen = {}
    for _, e in ipairs(Log.Entries()) do
        if e.watched then
            local objs = Log.Objectives(e)
            local counts = {}
            for i, o in ipairs(objs) do counts[i] = o.cur end
            if self.db.popupProgress and Q.Gained(snap[e.key], objs) then self:ShowProgress(e, objs) end
            snap[e.key] = counts
            seen[e.key] = true
        end
    end
    for k in pairs(snap) do if not seen[k] then snap[k] = nil end end
end)
