local ADDON_NAME, CW = ...
local L = CW.L

-- /tw selftest: checks the addon against the real client and prints a report meant to be copied and pasted as is.
-- Sections are registered with SelfTest.Register(name, function(add) ... end), add(status, text), status = OK | WARN | FAIL.
-- Report text is English on purpose (it is read by the developer, not the player).
local SelfTest = {}
CW.SelfTest = SelfTest

local pcall, type, pairs, ipairs, tostring, format, table = pcall, type, pairs, ipairs, tostring, string.format, table
local sections = {}

function SelfTest.Register(name, fn) sections[#sections + 1] = { name = name, fn = fn } end

local function addonVersion(name)
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local ok, v = pcall(get, name, "Version")
    return ok and v or nil
end

local function loaded(name)
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    local ok, v = pcall(fn, name)
    return ok and v and true or false
end

--- Does "Name" (a global) or "C_Foo.Bar" (a member of a global table) exist in this client?
local function resolve(name)
    local head, field = name:match("^([^.]+)%.(.+)$")
    if not head then return _G[name] ~= nil end
    local t = _G[head]
    return type(t) == "table" and t[field] ~= nil
end
SelfTest.Resolve = resolve

----------------------------------------------------------------------
-- Sections
----------------------------------------------------------------------
SelfTest.Register("Environment", function(add)
    local db = CW.db or {}
    add("OK", format("addon %s, database version %s (latest %s), theme %s, sliced art %s, locale %s", addonVersion(ADDON_NAME) or "?",
        tostring(db.dbVersion), tostring(CW.Migrations.LATEST), tostring(db.theme), tostring(CW.Theme.CanSlice()), tostring(CW.locale)))
    if db.dbVersion ~= CW.Migrations.LATEST then add("FAIL", "database is not at the latest version: a migration step failed") end
    local names, n = {}, (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
    local info = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
    for i = 1, n do
        local ok, name = pcall(info, i)
        if ok and name and loaded(name) then names[#names + 1] = name end
    end
    table.sort(names)
    add("OK", format("%d addons loaded: %s", #names, table.concat(names, ", ")))
end)

SelfTest.Register("API", function(add)
    local missing, present, list = {}, 0, CW.ApiList or {}
    SelfTest.apiLines = {}
    for _, name in ipairs(list) do
        local ok = resolve(name)
        if ok then present = present + 1 else missing[#missing + 1] = name end
        SelfTest.apiLines[#SelfTest.apiLines + 1] = "api:" .. (ok and "+" or "-") .. name
    end
    add(#list > 0 and "OK" or "FAIL", format("%d of %d referenced game APIs exist in this client", present, #list))
    if #missing > 0 then
        -- missing is normal for optional integrations (other addons' globals): the developer decides from the list
        add("WARN", "absent: " .. table.concat(missing, ", "))
    end
end)

SelfTest.Register("Modules", function(add)
    local disabled = (CW.db and CW.db.autoDisabled) or {}
    for _, mod in ipairs(CW.Modules.List()) do
        local errs = 0
        for _, e in ipairs(CW.Errors.List()) do if e.mod == mod.name then errs = errs + e.n end end
        local status, text = "OK", format("%s: %s", mod.name, mod.enabled and "enabled" or "off")
        if not mod.db then status, text = "FAIL", mod.name .. ": not initialised (no settings table)" end
        if disabled[mod.name] then status, text = "WARN", format("%s: switched off by safe mode (%s)", mod.name, disabled[mod.name].msg or "?") end
        if errs > 0 then status = status == "OK" and "WARN" or status; text = text .. format(", %d error(s) this session", errs) end
        add(status, text)
    end
    local views = { "MainFrame", "HubView", "ProfessionView", "RouteView", "GatherView", "GearView", "GuideView", "AdminView",
        "Settings", "Minimap", "HUD", "Toast", "ReportView" }
    local bad = {}
    for _, v in ipairs(views) do if type(CW[v]) ~= "table" then bad[#bad + 1] = v end end
    add(#bad == 0 and "OK" or "FAIL", #bad == 0 and (#views .. " views and services present") or ("missing: " .. table.concat(bad, ", ")))
end)

SelfTest.Register("Data", function(add)
    local lines, recipes, broken = 0, 0, 0
    for _, rs in pairs(CW.RecipeData or {}) do
        lines = lines + 1
        for _, r in pairs(rs) do
            recipes = recipes + 1
            if type(r.low) ~= "number" or type(r.high) ~= "number" or r.low > r.high then broken = broken + 1 end
        end
    end
    add((recipes > 0 and broken == 0) and "OK" or "FAIL", format("recipes: %d across %d professions, %d malformed (output item is optional: enchants have none)", recipes, lines, broken))
    local hops = 0
    for _, v in pairs(CW.FlightRoutes or {}) do if type(v) == "number" and v > 0 then hops = hops + 1 end end
    add(hops > 0 and "OK" or "FAIL", format("flight hops: %d", hops))
    local spells, bad = 0, 0
    for _, group in pairs(CW.ProfessionSpells or {}) do
        for _, s in ipairs(group) do
            spells = spells + 1
            if type(s.ranks) ~= "table" or #s.ranks == 0 then bad = bad + 1 end
        end
    end
    add(bad == 0 and spells > 0 and "OK" or "FAIL", format("profession spells: %d, %d without ranks", spells, bad))
    add(type(CW.Gathering) == "table" and "OK" or "FAIL", "gathering guide " .. (type(CW.Gathering) == "table" and "present" or "missing"))
    local seed = CW.RecipeSourcesSeed
    add(type(seed) == "table" and "OK" or "FAIL", "recipe sources seed " .. (type(seed) == "table" and "present" or "missing"))
end)

SelfTest.Register("Integrations", function(add)
    local function line(label, isLoaded, extra)
        add("OK", format("%s: %s%s", label, isLoaded and "found" or "not installed", isLoaded and extra and (" (" .. extra .. ")") or ""))
    end
    line("Pawn", type(_G.PawnGetItemData) == "function", addonVersion("Pawn"))
    line("Auctionator", type(_G.Auctionator) == "table" and type(Auctionator.API) == "table", addonVersion("Auctionator"))
    line("Questie", loaded("Questie") or type(_G.Questie) == "table" or type(_G.QuestieLoader) == "table", addonVersion("Questie"))
    line("Details", type(_G.Details) == "table", addonVersion("Details"))
    line("DungeonJournal", loaded("NaowhForever_DungeonJournal") or loaded("DungeonJournal") or type(_G.ForeverDungeonJournal_NS) == "table")
    if loaded("NaowhForever_Professions") then add("WARN", "NaowhForever_Professions is loaded: it covers the profession window like TemperedWorks does") end
end)

-- Probe for presets that would carry the game's own Edit Mode layouts: which C_EditMode functions this client has, and what
-- its layouts look like (read-only: nothing is saved or changed).
SelfTest.Register("Edit Mode", function(add)
    add(type(_G.EditModeManagerFrame) == "table" and "OK" or "WARN", "EditModeManagerFrame " .. (type(_G.EditModeManagerFrame) == "table" and "present" or "absent"))
    if type(_G.C_EditMode) ~= "table" then
        add("WARN", "C_EditMode is absent: the game's layouts cannot be read by an addon here")
        return
    end
    local have, miss = {}, {}
    for _, fn in ipairs({ "GetLayouts", "SaveLayouts", "ConvertLayoutInfoToString", "ConvertStringToLayoutInfo", "SetActiveLayout",
        "OnLayoutAdded", "OnLayoutDeleted", "GetAccountSettings", "IsValidLayoutName" }) do
        if type(C_EditMode[fn]) == "function" then have[#have + 1] = fn else miss[#miss + 1] = fn end
    end
    add("OK", "C_EditMode functions: " .. table.concat(have, ", "))
    if #miss > 0 then add("WARN", "C_EditMode missing: " .. table.concat(miss, ", ")) end
    local pend, res = CW.db and CW.db.layoutPending, CW.db and CW.db.layoutResult
    if pend then add("WARN", format("a preset layout is waiting: %s (/tw layout)", tostring(pend.name))) end
    if res then add(res.ok and "OK" or "WARN", "last preset layout: " .. (res.ok and ("saved as " .. tostring(res.name)) or ("failed: " .. tostring(res.why)))) end
    if type(C_EditMode.GetLayouts) ~= "function" then return end
    local ok, info = pcall(C_EditMode.GetLayouts)
    if not ok or type(info) ~= "table" then add("WARN", "GetLayouts failed: " .. tostring(info)) return end
    local layouts = info.layouts or {}
    add("OK", format("%d layout(s) beyond the presets, active layout index %s", #layouts, tostring(info.activeLayout)))
    for i, l in ipairs(layouts) do
        add("OK", format("layout %d: %s (type %s, %d system(s))", i, tostring(l.layoutName), tostring(l.layoutType), type(l.systems) == "table" and #l.systems or 0))
    end
    local first = layouts[1]
    if first and type(C_EditMode.ConvertLayoutInfoToString) == "function" then
        local ok2, str = pcall(C_EditMode.ConvertLayoutInfoToString, first)
        add(ok2 and type(str) == "string" and "OK" or "WARN", ok2 and format("export string of layout 1: %d characters", #tostring(str)) or ("export failed: " .. tostring(str)))
    end
end)

SelfTest.Register("Errors", function(add)
    local list = CW.Errors.List()
    if #list == 0 then add("OK", "no error recorded this session") return end
    for i = #list, math.max(1, #list - 9), -1 do
        local e = list[i]
        add("FAIL", format("%s x%d: %s", e.mod or "addon", e.n, e.msg))
    end
    if #list > 10 then add("WARN", format("%d older error(s): /tw errors", #list - 10)) end
end)

----------------------------------------------------------------------
-- Report
----------------------------------------------------------------------
--- Run every section (an error inside one is a FAIL line, never a stop) and return the report text.
function SelfTest.Run()
    local out, count = {}, { OK = 0, WARN = 0, FAIL = 0 }
    local build = (GetBuildInfo and { GetBuildInfo() }) or {}
    out[#out + 1] = "== TemperedWorks selftest =="
    out[#out + 1] = format("addon %s | client %s (build %s, interface %s) | locale %s | %s", addonVersion(ADDON_NAME) or "?",
        tostring(build[1]), tostring(build[2]), tostring(build[4]), tostring(CW.locale), date and date("%Y-%m-%d %H:%M") or "")
    for _, s in ipairs(sections) do
        out[#out + 1] = ""
        out[#out + 1] = "-- " .. s.name .. " --"
        local ok, err = pcall(s.fn, function(status, text)
            count[status] = (count[status] or 0) + 1
            out[#out + 1] = format("[%s] %s", status, text)
        end)
        if not ok then
            count.FAIL = count.FAIL + 1
            out[#out + 1] = format("[FAIL] section crashed: %s", tostring(err))
        end
    end
    out[#out + 1] = ""
    out[#out + 1] = format("== %d OK, %d WARN, %d FAIL ==", count.OK, count.WARN, count.FAIL)
    if SelfTest.apiLines and #SelfTest.apiLines > 0 then
        out[#out + 1] = ""
        out[#out + 1] = "-- API reference (machine readable, keep when pasting) --"
        for _, l in ipairs(SelfTest.apiLines) do out[#out + 1] = l end
    end
    SelfTest.counts = count
    return table.concat(out, "\n")
end

function SelfTest.Show()
    CW.ReportView.Show(L["TemperedWorks selftest"], SelfTest.Run(), {
        { label = L["Run again"], onClick = function() SelfTest.Show() end },
    })
end
