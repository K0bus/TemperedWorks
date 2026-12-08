-- Print TemperedWorksDB.apiscan from a SavedVariables file as JSON. The file is run with an empty environment (no os, io or
-- require): it is data written by the game, never trusted code. Usage: luajit apiscan_extract.lua <TemperedWorks.lua>
local json = dofile((arg[0]:match("^(.*/)") or "./") .. "lua_json.lua")
local chunk = assert(loadfile(arg[1]))
local env = {}
setfenv(chunk, env)
assert(pcall(chunk))
local scan = env.TemperedWorksDB and env.TemperedWorksDB.apiscan
if not scan then io.stderr:write("no apiscan data in this file: run /tw apiscan in game, then /reload\n") os.exit(1) end
io.write(json.encode(scan))
