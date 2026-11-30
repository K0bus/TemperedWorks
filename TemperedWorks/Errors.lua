local ADDON_NAME, CW = ...
local L = CW.L

-- Error log + safe mode. Modules.lua reports every error it catches here with the module it came from.
-- A module that fails to start, or fails LIMIT times within WINDOW seconds, is switched off (and stays off until
-- re-enabled from /tw errors or Settings > Modules) so one broken module never takes the rest of the addon down.
local Errors = {}
CW.Errors = Errors

local LIMIT, WINDOW, MAX_ENTRIES = 5, 60, 50
Errors.LIMIT, Errors.WINDOW = LIMIT, WINDOW

local entries, byKey = {}, {}
local tostring, ipairs, pairs, table, format = tostring, ipairs, pairs, table, string.format

local function now() return GetTime and GetTime() or 0 end
local function stamp() return date and date("%H:%M:%S") or "" end

--- Store an error (deduplicated by module + first line). `where` names the hook that caught it.
function Errors.Record(modName, err, where)
    err = tostring(err)
    local first = err:match("^[^\n]*")
    local key = (modName or "?") .. "\0" .. first
    local e = byKey[key]
    if e then
        e.n, e.last = e.n + 1, stamp()
        return e
    end
    e = { mod = modName, msg = first, trace = err, where = where, n = 1, first = stamp(), last = stamp() }
    entries[#entries + 1] = e
    byKey[key] = e
    if #entries > MAX_ENTRIES then
        local old = table.remove(entries, 1)
        byKey[(old.mod or "?") .. "\0" .. old.msg] = nil
    end
    return e
end

--- Record an error caught for `mod` and apply safe mode (switch it off after LIMIT errors in WINDOW seconds).
function Errors.Note(mod, err)
    Errors.Record(mod and mod.name, err)
    if not mod or mod.tripping then return end
    local t, n = mod.errTimes or {}, now()
    mod.errTimes = t
    for i = #t, 1, -1 do if n - t[i] > WINDOW then table.remove(t, i) end end
    t[#t + 1] = n
    if #t >= LIMIT then CW.Modules.AutoDisable(mod, "errors") end
end

function Errors.List() return entries end
function Errors.Clear() entries, byKey = {}, {} end

--- Plain-text log, newest first, pasted as is into a bug report.
function Errors.Report()
    local out = {}
    for i = #entries, 1, -1 do
        local e = entries[i]
        out[#out + 1] = format("[%s] %s x%d (first %s, last %s)%s", e.mod or "addon", e.msg, e.n, e.first, e.last,
            e.where and (" via " .. e.where) or "")
        local trace = e.trace:match("\n(.*)")
        if trace then out[#out + 1] = trace end
        out[#out + 1] = ""
    end
    if #out == 0 then out[1] = "No error recorded this session." end
    return table.concat(out, "\n")
end

--- Modules switched off by safe mode, with the first error line that tripped them.
function Errors.Disabled()
    local list = {}
    for name, info in pairs((CW.db and CW.db.autoDisabled) or {}) do list[#list + 1] = { name = name, info = info } end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

--- Also catch the errors of our own files that no module handler saw (UI scripts, slash commands).
--- The previous handler (BugSack, the game's popup…) still runs.
function Errors.Hook()
    if Errors.hooked or not (geterrorhandler and seterrorhandler) then return end
    Errors.hooked = true
    local prev = geterrorhandler()
    seterrorhandler(function(err)
        local s = tostring(err)
        if not Errors.muted and s:find(ADDON_NAME, 1, true) then Errors.Record(nil, s, "global") end
        return prev(err)
    end)
end

function Errors.Show()
    local extras = {}
    for _, d in ipairs(Errors.Disabled()) do
        extras[#extras + 1] = { label = format(L["Re-enable %s"], d.name), onClick = function()
            CW.Modules.SetEnabled(d.name, true)
            Errors.Show()
        end }
    end
    extras[#extras + 1] = { label = L["Clear"], onClick = function() Errors.Clear(); Errors.Show() end }
    CW.ReportView.Show(L["TemperedWorks errors"], Errors.Report(), extras)
end
