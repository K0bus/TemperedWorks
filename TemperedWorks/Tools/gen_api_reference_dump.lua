-- Dump Blizzard's generated API documentation tables (Blizzard_APIDocumentationGenerated/*.lua) as one JSON array.
-- Usage: luajit gen_api_reference_dump.lua <APIDocumentationGenerated dir> > systems.json   (driven by gen_api_reference.py)
local dir = arg[1]
local systems = {}
-- a few generated files read Enum.* / Constants.* values while loading: give them auto-vivifying stand-ins
local proxy_mt = {}
proxy_mt.__index = function(t, k) local x = setmetatable({}, proxy_mt); rawset(t, k, x); return x end
for _, m in ipairs({ "__add", "__sub", "__mul", "__div", "__mod", "__pow", "__unm" }) do proxy_mt[m] = function() return 0 end end
proxy_mt.__concat = function() return "" end
Enum, Constants = setmetatable({}, proxy_mt), setmetatable({}, proxy_mt)
APIDocumentation = { AddDocumentationTable = function(_, t) systems[#systems + 1] = t end }
local ls = io.popen('ls "' .. dir .. '"')
for f in ls:lines() do
    if f:match("%.lua$") then
        local chunk = assert(loadfile(dir .. "/" .. f))
        local ok, err = pcall(chunk)
        if not ok then io.stderr:write(f .. ": " .. tostring(err) .. "\n") end
    end
end
ls:close()

local json = dofile((arg[0]:match("^(.*/)") or "./") .. "lua_json.lua")
io.write(json.encode(systems))
