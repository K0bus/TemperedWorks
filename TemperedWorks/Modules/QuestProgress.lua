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
local held, unitName -- held: the window is kept up by a matching target; unitName is defined with the triggers below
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
        r.g = CreateFrame("Frame", nil, f) -- one container per line: it fades and slides in as a whole
        r.g:SetSize(W - 20, ROW_H)
        r.g:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -(28 + (i - 1) * ROW_H))
        r.label = Theme.CreateFontString(r.g, 11, "text")
        r.label:SetPoint("TOPLEFT", r.g, "TOPLEFT", 0, 0)
        r.label:SetPoint("TOPRIGHT", r.g, "TOPRIGHT", 0, 0)
        r.label:SetWordWrap(false)
        r.label:SetJustifyH("LEFT")
        r.anim = Q.Anim.New(r.g, 11)
        r.bar, r.count = r.anim.bar, r.anim.count
        r.bar:SetWidth(W - 76)
        r.bar:SetPoint("TOPLEFT", r.label, "BOTTOMLEFT", 0, -3)
        r.count:SetPoint("LEFT", r.bar, "RIGHT", 8, 0)
        f.rows[i] = r
    end
    f:SetAlpha(0)
    f:Hide()
    frame = f
    return f
end

--- Opacity of the window's background and border (HUD.SetOpacity only does the background).
local function panelOpacity(f, a)
    a = max(0, min(1, a))
    if f.fill then
        f.fill:SetAlpha(a)
        if f.edge then f.edge:SetAlpha(a) end
    elseif f.SetBackdropColor then
        local r, g, b = Theme.Color("bgRow")
        f:SetBackdropColor(r, g, b, a)
        local br, bg, bb = Theme.Color("border")
        f:SetBackdropBorderColor(br, bg, bb, a)
    end
end

--- Fill the window: `title` and a list of { text, cur, max, done }.
local function fill(title, objs, delay)
    local f, db = build(), M.db
    HUD.SetScale(f, (db.popupScale or 100) / 100)
    panelOpacity(f, (db.popupOpacity or 100) / 100) -- background and border; the text and bars keep their own opacity
    setFont(f.title, db.popupSize + 2)
    f.title:SetText(title)
    local n = min(#objs, MAX_ROWS)
    for i = 1, MAX_ROWS do
        local r, o = f.rows[i], objs[i]
        r.g:SetShown(i <= n)
        if i > n then Q.Anim.Hide(r.anim) end
        if i <= n then
            setFont(r.label, db.popupSize); setFont(r.count, db.popupSize)
            r.label:SetText(Q.Label(o.text))
            Q.Anim.Set(r.anim, title .. "|" .. Q.Label(o.text), o.cur, o.max, o.done, delay, db.popupSparks)
        end
    end
    f:SetHeight(34 + n * ROW_H)
end

--- Lines of the window appear one after the other: the title fades in, then each row fades and slides down.
local function revealWindow(f, n)
    local R, now = Q.Reveal, GetTime() + 0.1
    R.fixed = {}
    R.Add(R.fixed, { t0 = now, delay = 0, els = { { obj = f.title } } })
    for i = 1, n do
        local r = f.rows[i]
        R.Add(R.fixed, { t0 = now, delay = i * R.STAGGER, els = { { obj = r.g, pts = { { "TOPLEFT", f, "TOPLEFT", 10, -(28 + (i - 1) * ROW_H) } } } } })
    end
end

function M:ShowProgress(entry, objs)
    if not self.db.popup then return end
    if inList() then
        listData = { title = entry.title, objs = objs or Log.Objectives(entry) }
        M.shownKey, M.shownEntry = entry.key, entry
        startT = GetTime()
        refreshList()
        return
    end
    local fresh = not (frame and frame:IsShown() and startT)
    objs = objs or Log.Objectives(entry)
    fill(entry.title, objs, 0.3)
    M.shownKey, M.shownEntry = entry.key, entry
    startT = GetTime()
    frame:SetAlpha(0)
    frame:Show()
    if fresh then revealWindow(frame, min(#objs, MAX_ROWS)) end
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

--- While you target (or point at) a creature the shown quest asks for, the window stays up; once that target is lost, changed or
--- dead, it lingers `popupLinger` seconds and then fades as usual.
local function holdByTarget(self)
    local entry = M.shownEntry
    if not (startT and entry and self.db.popupTarget) then held = false; return end
    local on = false
    for _, unit in ipairs({ "target", "mouseover" }) do
        local n = unitName(unit)
        if n then
            for _, o in ipairs(Log.Objectives(entry)) do
                if Q.Matches(o, n) then on = true; break end
            end
        end
        if on then break end
    end
    local now, hold = GetTime(), self.db.popupHold or 6
    if on then
        held = true
        startT = now - 0.3 -- past the fade-in, back at the start of the hold
    elseif held then
        held = false
        -- what is left of the display time becomes the linger, unless more was left already
        startT = max(startT, now - 0.2 - hold + (self.db.popupLinger or 2))
    end
end

function M:AnimateProgress()
    holdByTarget(self)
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

function unitName(unit)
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
            for _, o in ipairs(objs) do Q.Anim.Remember(e.title .. "|" .. Q.Label(o.text), o.cur) end -- after the window took the old ones: the next rise animates
            seen[e.key] = true
        end
    end
    for k in pairs(snap) do if not seen[k] then snap[k] = nil end end
end)
