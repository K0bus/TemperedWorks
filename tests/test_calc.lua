local CW = {}
assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Calculator.lua"))("x", CW)
local C = CW.Calculator
local t = {yellow=50, green=75, grey=100}
local r = C.Estimate(1, 50, t); assert(r.expected == 49 and r.safeEstimate == math.ceil(49*1.18))
assert(C.GetSkillUpChance(100, t) == 0)
assert(C.GetSkillUpChance(50, t) == 1)
local pg = C.GetSkillUpChance(75, t); assert(math.abs(pg - 0.25) < 1e-9, pg)
assert(math.abs(C.GetSkillUpChance(62.5, t) - (1+pg)/2) < 1e-9)
local r2 = C.Estimate(50, 100, t); assert(r2.expected > 50 and r2.safeEstimate >= r2.expected)
local nilr, err = C.Estimate(90, 120, t); assert(nilr == nil and err == "RECIPE_GREY_BEFORE_TARGET")
local g2 = C.Estimate(1, 50, t, 2); assert(g2.expected == 25, g2.expected)
assert(select(2, C.Estimate(1, 5, {})) == "INVALID_ARGS")
assert(C.Estimate(10, 10, t).expected == 0)
print("calc ok", r2.expected, r2.safeEstimate)
