local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/Gathering.lua"))("x", CW)
local G, e = CW.Gathering, { min = 65 }
assert(G.GetDifficulty(64, e) == nil and G.GetDifficulty(65, e) == "orange" and G.GetDifficulty(114, e) == "orange")
assert(G.GetDifficulty(115, e) == "yellow" and G.GetDifficulty(140, e) == "green" and G.GetDifficulty(165, e) == "grey")
print("diff ok")
