local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/Gathering.lua"))("x", CW)
for line, g in pairs(CW.Gathering.byLine) do
  local prev = 1
  for i, r in ipairs(g.ranges) do
    assert(r.from == prev, line .. " gap at range " .. i); assert(r.to > r.from); prev = r.to
    for _, e in ipairs(r.entries) do assert(e.min < r.to and #e.zones > 0 and (e.item or e.icon), e.name) end
  end
  assert(prev == 300, line .. " ends at " .. prev)
end
print("data ok")
