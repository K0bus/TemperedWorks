local ADDON_NAME, CW = ...
local L = CW.L

-- QuestJourney: a "Journey" section of the own quest tracker showing what Shortest Path Forever is guiding you through (its own
-- tracker section lives in the game's tracker, which this module makes invisible): the destination and time left, then the steps
-- from the one under way on. Click pauses / resumes, right click skips the step, shift-click stops it (only a journey started by an
-- addon can be steered: SPF lets only the owner do it). Read from SPF's public API (Craft/Travel.lua), NOT yet seen working in game.
local Q = CW.QuestTracker
local M = Q.mod
local T = CW.Travel
local format, min, floor, tostring, tonumber, type = string.format, math.min, math.floor, tostring, tonumber, type

local J = {}
Q.Journey = J

local cur, stale, subscribed = nil, true, false

-- Icon of each kind of step (SPF's leg.mode); a teleport step with a spell or item gets its own icon on a button instead.
local MODE_ICON = { walk = "walk", flight = "flight", boat = "boat", zeppelin = "flight", lift = "tram", tram = "tram", portal = "portal", passage = "portal", teleport = "teleport" }
function J.ModeIcon(mode) return MODE_ICON[mode] or "arrow" end

local function hexOf(key)
    local r, g, b = CW.Theme.Color(key)
    return format("|cff%02x%02x%02x", floor((r or 1) * 255 + .5), floor((g or 1) * 255 + .5), floor((b or 1) * 255 + .5))
end

--- Pure: a Lua pattern that finds the argument of a game string such as "Use %s" (nil when the client has no such string).
local function patternOf(global)
    if type(global) ~= "string" or not global:find("%%s") then return nil end
    return "^" .. global:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", "(.+)") .. "$"
end

--- The action of a teleport step by its words ("Use <item>", "Cast <spell>", the game's own strings, as SPF words them):
--- { type = "item" | "spell", value = name, icon, tip } or nil. The name is what a secure button takes as `item` / `spell`.
function J.CastOf(text)
    if type(text) ~= "string" then return nil end
    local item = patternOf(_G.USE_ITEM) and text:match(patternOf(_G.USE_ITEM))
    if item then
        local icon
        if C_Item and C_Item.GetItemInfoInstant then icon = select(5, C_Item.GetItemInfoInstant(item)) end
        if icon then
            return { type = "item", value = item, icon = icon or 134400, tip = format(L["Click to use %s"], item) }
        end
    end
    local spell = patternOf(_G.CAST_SPELL) and text:match(patternOf(_G.CAST_SPELL))
    if spell then
        local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spell)
        if info then return { type = "spell", value = spell, icon = info.iconID, tip = format(L["Click to cast %s"], spell) } end
    end
    return nil
end

--- Pure: the rows of the section for journey `j` (T.Journey's answer), showing at most `max` steps. Colours come from the theme, the
--- place of the goal is lit in the step that ends at it, the times stay quiet.
function J.Rows(j, max)
    local rows = {}
    if type(j) ~= "table" or type(j.goal) ~= "table" then return rows end
    max = max or 5
    local Theme = CW.Theme
    local gold, quiet = hexOf("goldBright"), hexOf("muted")
    local goal = tostring(j.goal.title or L["Destination"])
    rows[1] = { name = goal, head = true, key = "jhead", icon = "pin", iconColor = { Theme.Color("goldBright") }, color = { Theme.Color("goldBright") } }
    local legs = type(j.legs) == "table" and j.legs or {}
    for i = 1, min(#legs, max) do
        local leg = legs[i]
        local text = tostring(leg.text or leg.mode or "?")
        local from, to = text:find(goal, 1, true)
        if from then text = text:sub(1, from - 1) .. gold .. goal .. "|r" .. text:sub(to + 1) end -- the destination stands out in its step
        local secs = tonumber(leg.seconds)
        if secs and secs > 0 then text = text .. " " .. quiet .. "(" .. T.Format(secs) .. ")|r" end
        local row = { name = text, key = "jleg" .. i, icon = J.ModeIcon(leg.mode), dead = i > 1 }
        if i == 1 then
            local todo = M.db and M.db.todoColor
            row.color = todo and { todo[1], todo[2], todo[3] } or { Theme.Color("white") }
            row.iconColor = { Theme.Color("goldBright") }
            row.cast = J.CastOf(leg.text) -- the step under way can be done from here: a button uses the item or casts the spell
        end
        rows[#rows + 1] = row
    end
    if #legs > max then rows[#rows + 1] = { name = format(L["+ %d more steps"], #legs - max), dead = true, key = "jmore" } end
    if j.guided == false then rows[#rows + 1] = { name = L["Guidance paused"], key = "jpause", icon = "zzz", color = { Theme.Color("orange") }, iconColor = { Theme.Color("orange") } } end
    return rows
end

local function read()
    if stale then
        stale = false
        cur = T.Journey()
    end
    return cur
end

local function touch()
    stale = true
    if Q.List and Q.List.Dirty then Q.List.Dirty() end
end

local function click(button)
    local j = cur
    if not (j and j.owner) then return end
    if IsShiftKeyDown and IsShiftKeyDown() then T.Cancel(j.owner)
    elseif button == "RightButton" then T.SkipLeg(j.owner)
    elseif j.guided == false then T.Resume(j.owner)
    else T.Pause(j.owner) end
    touch()
end

Q.Providers[#Q.Providers + 1] = function()
    local db = M.db
    if not (db and db.showJourney and T and T.Available()) then return nil end
    if not subscribed then subscribed = T.Subscribe(touch) end
    local j = read()
    if not j then return nil end
    local left = tonumber(j.secondsLeft)
    local sec = { title = L["Journey"], order = 2, rows = J.Rows(j, db.journeySteps or 5), count = left and left > 0 and T.Format(left) or nil }
    if j.owner then
        sec.click = click
        sec.tip = { L["Journey"], L["Click: pause or resume the guidance."], L["Right click: skip this step."], L["Shift-click: stop the journey."] }
    end
    return sec
end

--- SPF's own tracker section (in the game's column, which this module does not hide) repeats what the Journey section says: SPF's own
--- "journeyTracker" setting turns it off while ours is shown, and back on afterwards (only if we turned it off: db.spfHidden).
--- The arrow, the pins and the map line keep guiding. `restore` forces it back on (module turned off).
function J.Sync(restore)
    local spf = _G.ShortestPathForeverDB
    local db = M.db
    if type(spf) ~= "table" or not db then return end
    local want = not restore and M.enabled and db.custom and db.showJourney and db.hideSpfTracker and T.Available()
    if want and spf.journeyTracker ~= false then
        spf.journeyTracker = false; db.spfHidden = true
    elseif not want and db.spfHidden then
        spf.journeyTracker = true; db.spfHidden = false
    end
end

-- SPF tells us when the journey changes, not when the seconds tick: a slow refresh keeps the times fresh while one is under way.
M:Every(3, function()
    J.Sync()
    if not (M.db and M.db.showJourney) then return end
    if cur then touch() elseif not subscribed and T and T.Available() then touch() end
end)

--- /tw quests probe: what SPF answers for the journey, to settle the shapes read from its source.
function J.Probe(say)
    say("SPF: " .. tostring(T and T.Available()))
    local a = _G.ShortestPathForever and _G.ShortestPathForever.API
    say(format("SPF API: %s, version %s, Journey: %s, Subscribe: %s, Pause: %s, SkipLeg: %s", type(a), tostring(a and a.version), type(a and a.Journey), type(a and a.Subscribe), type(a and a.Pause), type(a and a.SkipLeg)))
    local j, reason = T.Journey()
    if not j then return say("journey: none (" .. tostring(reason) .. ")") end
    say(format("journey: owner %s, goal %s (map %s, %s, %s), index %s, guided %s, secondsLeft %s, legs %d", tostring(j.owner), tostring(j.goal.title),
        tostring(j.goal.map), tostring(j.goal.x), tostring(j.goal.y), tostring(j.index), tostring(j.guided), tostring(j.secondsLeft), #(j.legs or {})))
    for i, leg in ipairs(j.legs or {}) do
        if i > 6 then break end
        say(format("  leg %d: mode %s, seconds %s, text %s, from %s, to %s", i, tostring(leg.mode), tostring(leg.seconds), tostring(leg.text),
            leg.from and tostring(leg.from.map) or "nil", leg.to and tostring(leg.to.map) or "nil"))
    end
end
