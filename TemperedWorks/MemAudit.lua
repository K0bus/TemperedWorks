local ADDON_NAME, CW = ...

-- /tw mem: memory audit over time. Samples this addon's memory (KB) on a ticker, then prints a report in the
-- copyable window to paste for analysis.
--   /tw mem start [seconds]  begin sampling (default 10 s)   /tw mem stop   /tw mem   (report)
--   /tw mem mark <text>      label what you just did (opened bags, entered a raid...) with a sample
--   /tw mem gc               full garbage collection + sample: what survives is real, the rest was garbage
--   /tw mem reset            drop the samples
local Mem = {}
CW.MemAudit = Mem

local MAX = 720 -- samples kept; the oldest go first
local samples, ticker, interval = {}, nil, 10
local format = string.format

local function addonKB()
    local upd = (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage) or UpdateAddOnMemoryUsage
    local get = (C_AddOns and C_AddOns.GetAddOnMemoryUsage) or GetAddOnMemoryUsage
    if not (upd and get) then return nil end
    upd()
    return get(ADDON_NAME)
end

local function sample(label)
    samples[#samples + 1] = { t = GetTime(), kb = addonKB(), lua = collectgarbage("count"), label = label }
    if #samples > MAX then table.remove(samples, 1) end
end

local function report()
    local n = #samples
    if n == 0 then return "No samples. /tw mem start, play a while, then /tw mem." end
    local out, first, last = {}, samples[1], samples[n]
    local key = last.kb and "kb" or "lua"
    local span = last.t - first.t
    local lo, hi, floor = first[key], first[key]
    for _, s in ipairs(samples) do
        lo, hi = math.min(lo, s[key]), math.max(hi, s[key])
        if s.label == "gc" then floor = math.min(floor or s[key], s[key]) end
    end
    local mods = {}
    for _, m in ipairs(CW.Modules.List()) do if m.enabled then mods[#mods + 1] = m.name end end
    local meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    out[#out + 1] = format("TemperedWorks %s | %s | %d samples every %ds over %.1f min",
        meta and meta(ADDON_NAME, "Version") or "?", GetLocale(), n, interval, span / 60)
    out[#out + 1] = "metric: " .. (last.kb and "addon memory (KB)" or "global Lua memory (KB, addon API missing)")
    out[#out + 1] = format("start %.0f  end %.0f  min %.0f  max %.0f  net %+.0f KB (%+.1f KB/min)  after-gc floor %s",
        first[key], last[key], lo, hi, last[key] - first[key], span > 0 and (last[key] - first[key]) / (span / 60) or 0,
        floor and format("%.0f", floor) or "n/a")
    out[#out + 1] = "modules on: " .. table.concat(mods, ", ")
    out[#out + 1] = "\n  t(s)    addon KB     delta   Lua KB   note"
    local step = math.max(1, math.ceil(n / 60)) -- keep the report short; marks and gc rows are always shown
    for i, s in ipairs(samples) do
        if s.label or i % step == 0 or i == 1 or i == n then
            local prev = samples[i - 1]
            out[#out + 1] = format("%6.0f %10s %9s %8.0f   %s", s.t - first.t, s.kb and format("%.0f", s.kb) or "-",
                prev and prev[key] and format("%+.0f", s[key] - prev[key]) or "", s.lua, s.label or "")
        end
    end
    return table.concat(out, "\n")
end

local function stop()
    if ticker then ticker:Cancel(); ticker = nil end
end

--- `sub` and `rest` come from the text after "/tw mem".
function Mem.Command(sub, rest, say)
    if sub == "start" then
        stop()
        interval = math.max(1, tonumber(rest) or 10)
        sample("start")
        ticker = C_Timer.NewTicker(interval, function() sample() end)
        say(format("mem: sampling every %ds. /tw mem mark <text> to label, /tw mem when done.", interval))
    elseif sub == "stop" then
        stop(); sample("stop")
        say("mem: stopped, " .. #samples .. " samples. /tw mem for the report.")
    elseif sub == "mark" then
        sample(rest ~= "" and rest or "mark")
        say("mem: marked")
    elseif sub == "gc" then
        collectgarbage("collect"); collectgarbage("collect")
        sample("gc")
        say(format("mem: after full gc %.0f KB", samples[#samples].kb or samples[#samples].lua))
    elseif sub == "reset" then
        samples = {}
        say("mem: reset")
    else
        CW.ReportView.Show("TemperedWorks memory", report())
    end
end
