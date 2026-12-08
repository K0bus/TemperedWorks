-- /tw apiscan: Collect() on a synthetic client, and Run() storing the result in the database
local root = os.getenv("CW_ROOT") or ".."
local CW = { db = {}, locale = "enUS" }
assert(loadfile(root .. "/TemperedWorks/ApiScan.lua"))("x", CW)
local AS = CW.ApiScan

local methods = { SetAlpha = function() end, Show = function() end, Cheat = 5 }
local function widget() return setmetatable({}, { __index = methods }) end
local G = {
    C_Fake = { A = function() end, B = function() end, K = 5 }, C_Empty = {}, NotNamespace = { X = function() end },
    Plain = function() end, MyAddonFunc = function() end, number = 3, [1] = function() end,
    Enum = { Quality = { Poor = 0, Common = 1, Label = "x" }, Bad = 7 },
}
local e = {
    G = G, issecurevariable = function(_, k) return k ~= "MyAddonFunc" end, getmetatable = getmetatable, UIParent = {},
    CreateFrame = function() local f = widget(); f.CreateTexture = function() return widget() end; return f end,
    names = { "C_Fake.A", "C_Fake.Nope", "Plain", "Missing", "C_Absent.X", "number" },
}
local r = AS.Collect(e)
local lines = {}
for l in r.funcs:gmatch("[^\n]+") do lines[l] = true end
assert(lines["C_Fake.A"] and lines["C_Fake.B"] and lines["Plain"], "namespaced and Blizzard global functions are listed")
assert(not lines["C_Fake.K"] and not lines["MyAddonFunc"] and not lines["NotNamespace.X"], "non-functions, addon globals and plain tables are not")
assert(r.counts.globals == 1 and r.counts.addonGlobals == 1 and r.counts.namespaces == 2 and r.counts.members == 2, "counts")
assert(r.enums.Quality == "Common=1,Poor=0" and r.enums.Bad == nil, "enums: numeric members only, sorted")
assert(r.methods.Frame == "SetAlpha\nShow", "widget methods come from the metatable __index, functions only: " .. tostring(r.methods.Frame))
assert(r.counts.widgets >= 1)
assert(r.insecure == "MyAddonFunc", "insecure global functions are listed apart: " .. tostring(r.insecure))
assert(r.resolved == "C_Fake.A=function\nC_Fake.Nope=nil\nPlain=function\nMissing=nil\nC_Absent.X=nil\nnumber=number", r.resolved)

-- without issecurevariable every global function is listed
e.issecurevariable = nil
assert(AS.Collect(e).funcs:find("MyAddonFunc", 1, true))

-- Run stores the stamped result; Clear removes it
GetBuildInfo = function() return "1.60.1", "71309", "Dec 5 2026", 16001 end
local said = {}
local function say(m) said[#said + 1] = m end
AS.Run(say)
local d = CW.db.apiscan
assert(d and d.build.version == "1.60.1" and d.build.toc == 16001 and d.locale == "enUS" and type(d.funcs) == "string", "stored")
assert(said[1]:find("apiscan: client 1.60.1", 1, true), said[1])
AS.Clear(say); assert(CW.db.apiscan == nil)
print("apiscan ok")
