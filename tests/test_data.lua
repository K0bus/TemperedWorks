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
-- tools: every recipe that needs one exists, every category has an item
do
  local C = { L = CW.L }
  assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/Recipes.lua"))("x", C)
  assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/RecipeTools.lua"))("x", C)
  local known = {}
  for _, recs in pairs(C.RecipeData) do for id in pairs(recs) do known[id] = true end end
  local n = 0
  for id, cats in pairs(C.RecipeTools.spell) do
    assert(known[id], "tool recipe " .. id .. " is not in Recipes.lua")
    for _, c in ipairs(cats) do assert(C.RecipeTools.cat[c] and #C.RecipeTools.cat[c] > 0, "category " .. c .. " has no item") end
    n = n + 1
  end
  assert(n > 600, "tool recipes: " .. n)
end
-- quests and cooldowns: only known recipes, sane masks, a shared clock has at least two recipes
do
  local C = { L = CW.L }
  for _, f in ipairs({ "Recipes", "RecipeQuests", "RecipeCooldowns" }) do assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/" .. f .. ".lua"))("x", C) end
  local known = {}
  for _, recs in pairs(C.RecipeData) do for id in pairs(recs) do known[id] = true end end
  for id, qs in pairs(C.RecipeQuests) do
    assert(known[id], "quest recipe " .. id)
    for _, q in ipairs(qs) do assert(q.q > 0 and q.name ~= "" and (q.races == 0 or q.races == 255 or q.races == 77 or q.races == 178), id) end
  end
  local groups = {}
  for id, c in pairs(C.RecipeCooldowns) do
    assert(known[id] and c.secs >= 3600, "cooldown recipe " .. id)
    if c.group then groups[c.group] = (groups[c.group] or 0) + 1 end
  end
  for g, n in pairs(groups) do assert(n >= 2, "group " .. g .. " has one recipe") end
end
-- mailboxes: a uiMapID and a position in percent each
do
  local C = { L = CW.L }
  assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/Data/Mailboxes.lua"))("x", C)
  assert(#C.Mailboxes > 40, "mailboxes: " .. #C.Mailboxes)
  local cities = {}
  for _, m in ipairs(C.Mailboxes) do
    assert(m[1] > 0 and m[2] >= 0 and m[2] <= 100 and m[3] >= 0 and m[3] <= 100, "mailbox " .. tostring(m[1]))
    cities[m[1]] = true
  end
  assert(cities[1453] and cities[1454] and cities[1455] and cities[1457], "Stormwind, Orgrimmar, Ironforge and Darnassus have one")
end
print("data ok")
