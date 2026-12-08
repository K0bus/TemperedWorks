local ADDON_NAME, CW = ...

-- /tw apiscan: lists what THIS client really exposes (C_* functions, Blizzard's global functions, the methods of the main widget
-- types, the Enum tables) and keeps it in TemperedWorksDB.apiscan. After a /reload the SavedVariables file holds it:
-- Tools/import_apiscan.py turns it into tests/fixtures/api_scan.json, which Tools/gen_api_reference.py compares with Blizzard's
-- API documentation (docs/blizzard-api/reference). English on purpose: a developer tool, like /tw selftest.
-- It also resolves every name of CW.ApiList (what the addon itself calls: frames, constants and addons' globals included) and
-- lists the insecure (addon-defined or tainted) global functions. /tw apiscan clear drops the data (about half a megabyte).
local AS = {}
CW.ApiScan = AS

local type, pairs, ipairs, pcall, tostring = type, pairs, ipairs, pcall, tostring
local sort, concat, format = table.sort, table.concat, string.format

-- widget type -> how to make one (`f` is a plain frame already made; regions and animations hang off it)
local WIDGETS = {
    { "Frame", function(e, f) return f end },
    { "Button", function(e) return e.CreateFrame("Button", nil, e.UIParent) end },
    { "CheckButton", function(e) return e.CreateFrame("CheckButton", nil, e.UIParent) end },
    { "EditBox", function(e) return e.CreateFrame("EditBox", nil, e.UIParent) end },
    { "ScrollFrame", function(e) return e.CreateFrame("ScrollFrame", nil, e.UIParent) end },
    { "Slider", function(e) return e.CreateFrame("Slider", nil, e.UIParent) end },
    { "StatusBar", function(e) return e.CreateFrame("StatusBar", nil, e.UIParent) end },
    { "Cooldown", function(e) return e.CreateFrame("Cooldown", nil, e.UIParent) end },
    { "Model", function(e) return e.CreateFrame("Model", nil, e.UIParent) end },
    { "MessageFrame", function(e) return e.CreateFrame("MessageFrame", nil, e.UIParent) end },
    { "Texture", function(e, f) return f:CreateTexture() end },
    { "MaskTexture", function(e, f) return f:CreateMaskTexture() end },
    { "FontString", function(e, f) return f:CreateFontString() end },
    { "Line", function(e, f) return f:CreateLine() end },
    { "AnimationGroup", function(e, f) return f:CreateAnimationGroup() end },
    { "Animation", function(e, f) return f:CreateAnimationGroup():CreateAnimation() end },
}

local function sortedKeys(set)
    local t = {}
    for k in pairs(set) do t[#t + 1] = k end
    sort(t)
    return t
end

--- Pure: `e` = { G = the global table, issecurevariable, getmetatable, CreateFrame, UIParent, names = optional list to resolve }.
--- Returns { funcs = "C_X.Y\nGlobalName\n...", insecure = "...", methods = { Frame = "SetAlpha\n..." }, enums = { Name = "A=0,B=1" },
--- resolved = "Name=function\n...", counts = {...} }. A global function goes to `funcs` when issecurevariable says Blizzard defined it
--- and untouched, else to `insecure` (an addon's own function, or a Blizzard one an addon replaced or tainted).
function AS.Collect(e)
    local G, names, bad, c = e.G, {}, {}, { globals = 0, addonGlobals = 0, namespaces = 0, members = 0, enums = 0, widgets = 0 }
    for k, v in pairs(G) do
        if type(k) == "string" then
            local tv = type(v)
            if tv == "function" then
                local secure = true
                if e.issecurevariable then
                    local ok, s = pcall(e.issecurevariable, G, k)
                    if ok then secure = s and true or false end
                end
                if secure then names[k] = true; c.globals = c.globals + 1 else bad[k] = true; c.addonGlobals = c.addonGlobals + 1 end
            elseif tv == "table" and k:match("^C_") then
                c.namespaces = c.namespaces + 1
                for m, mv in pairs(v) do
                    if type(m) == "string" and type(mv) == "function" then names[k .. "." .. m] = true; c.members = c.members + 1 end
                end
            end
        end
    end
    local enums = {}
    if type(G.Enum) == "table" then
        for name, t in pairs(G.Enum) do
            if type(name) == "string" and type(t) == "table" then
                local items = {}
                for m, val in pairs(t) do
                    if type(m) == "string" and type(val) == "number" then items[#items + 1] = m .. "=" .. val end
                end
                sort(items)
                enums[name] = concat(items, ",")
                c.enums = c.enums + 1
            end
        end
    end
    local methods = {}
    local okHost, host = pcall(e.CreateFrame, "Frame", nil, e.UIParent)
    if okHost and host then
        for _, w in ipairs(WIDGETS) do
            local ok, obj = pcall(w[2], e, host)
            if ok and obj then
                local okMt, mt = pcall(e.getmetatable, obj)
                local idx = okMt and type(mt) == "table" and mt.__index
                if type(idx) == "table" then
                    local set = {}
                    for m, mv in pairs(idx) do
                        if type(m) == "string" and type(mv) == "function" then set[m] = true end
                    end
                    methods[w[1]] = concat(sortedKeys(set), "\n")
                    c.widgets = c.widgets + 1
                end
            end
        end
        pcall(host.Hide, host)
    end
    local resolved = {}
    for _, name in ipairs(e.names or {}) do
        local head, field = name:match("^([^.]+)%.(.+)$")
        local v
        if head then
            local t = G[head]
            if type(t) == "table" then v = t[field] end
        else
            v = G[name]
        end
        resolved[#resolved + 1] = name .. "=" .. type(v)
    end
    return { funcs = concat(sortedKeys(names), "\n"), insecure = concat(sortedKeys(bad), "\n"), methods = methods, enums = enums,
        resolved = concat(resolved, "\n"), counts = c }
end

--- /tw apiscan: collect, stamp with the client build, keep in the database.
function AS.Run(say)
    local e = { G = _G, issecurevariable = _G.issecurevariable, getmetatable = getmetatable, CreateFrame = CreateFrame, UIParent = UIParent, names = CW.ApiList }
    local ok, res = pcall(AS.Collect, e)
    if not ok then say("apiscan failed: " .. tostring(res)) return end
    local b = { GetBuildInfo() }
    res.build = { version = b[1], build = b[2], date = b[3], toc = b[4] }
    res.locale, res.t = CW.locale, time and time() or 0
    CW.db.apiscan = res
    local c = res.counts
    say(format("apiscan: client %s (%s), %d function names (%d C_ members in %d namespaces, %d Blizzard globals; %d addon globals not listed), %d widget types, %d enums.",
        tostring(b[1]), tostring(b[2]), c.members + c.globals, c.members, c.namespaces, c.globals, c.addonGlobals, c.widgets, c.enums))
    if not _G.issecurevariable then say("apiscan: issecurevariable is missing: every global function was listed, addon globals included.") end
    say("apiscan: /reload (or log out) writes it to WTF/Account/<account>/SavedVariables/TemperedWorks.lua, then run Tools/import_apiscan.py on that file. /tw apiscan clear removes the data.")
end

function AS.Clear(say)
    CW.db.apiscan = nil
    say("apiscan: data removed (/reload to shrink the SavedVariables file).")
end
