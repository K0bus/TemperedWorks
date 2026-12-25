-- Data/Dungeons.lua: multi-part instances vs the generated journal data and the place strings the guides really use.
local loc = os.getenv("LOC") or "enUS"
GetLocale = function() return loc end
local root = os.getenv("CW_ROOT") or ".."
local base = root .. "/TemperedWorks/"
local CW = {}
for _, f in ipairs({ "Locales/Locales.lua", "Locales/enUS.lua", "Locales/frFR.lua", "Locales/frFR_Dungeons.lua", "Data/Dungeons.lua" }) do
  assert(loadfile(base .. f))("TemperedWorks", CW)
end
local D = CW.Dungeons
assert(D, "CW.Dungeons missing")

-- journal data
assert(loadfile(root .. "/TemperedWorks_Journal/Data.lua"))("TemperedWorks_Journal")
local J = assert(TemperedWorksJournalData, "journal data").instances
local byId = {}
for _, inst in ipairs(J) do byId[inst.id] = inst end
D.RegisterInstanceNames(J)

local errs = {}
local function bad(msg) errs[#errs + 1] = msg end
local function eq(got, want, what) if got ~= want then bad(what .. ": got " .. tostring(got) .. ", want " .. tostring(want)) end end

-- 1. every boss of a multi-part instance maps to exactly one part; every part has a journal boss; ids/npcs agree with Data.lua
local EXPECT = { [329] = 2, [229] = 2, [429] = 3, [189] = 4, [349] = 3 }
for _, id in ipairs(D.INSTANCES) do assert(EXPECT[id], "unexpected instance " .. id) end
for id, n in pairs(EXPECT) do
  local inst = byId[id]
  assert(inst, "journal instance " .. id .. " missing")
  local parts = D.Parts(id)
  eq(parts and #parts, n, "parts of " .. id)
  assert(D.IsMultiPart(id))
  local owner = {}
  for _, part in ipairs(parts) do
    local real = 0
    local seenNames = {}
    for _, b in ipairs(part.bosses) do
      assert(b.en and b.en ~= "", "boss without name in " .. part.key)
      if b.id then
        real = real + 1
        if owner[b.id] then bad(id .. ": encounter " .. b.id .. " in two parts") end
        owner[b.id] = part.key
      else
        assert(b.extra, id .. "/" .. part.key .. ": " .. b.en .. " has no encounter id and is not marked extra")
      end
      if seenNames[b.en] then bad(id .. ": " .. b.en .. " twice in " .. part.key) end
      seenNames[b.en] = true
    end
    if real < 1 then bad(id .. "/" .. part.key .. ": no journal boss") end
    local e = D.Entrance(id, part.key)
    assert(e and e.map and e.verified == false, id .. "/" .. part.key .. ": entrance")
    assert(D.Label(id, part.key) and D.ShortLabel(id, part.key))
  end
  for _, b in ipairs(inst.bosses) do
    local k = D.PartOfBoss(id, b.en)
    local kid = D.PartOfBoss(id, b.id)
    if not k then bad(id .. ": boss '" .. b.en .. "' (" .. b.id .. ") is in no part") end
    eq(kid, k, id .. ": '" .. b.en .. "' by name vs id")
    eq(owner[b.id], k, id .. ": '" .. b.en .. "' owner")
    if b.npc then
      local i2, k2 = D.PartOfNpc(b.npc)
      if i2 ~= id or k2 ~= k then bad(id .. ": npc " .. b.npc .. " (" .. b.en .. ") -> " .. tostring(i2) .. "/" .. tostring(k2) .. ", want " .. k) end
    end
  end
  for eid in pairs(owner) do
    local found = false
    for _, b in ipairs(inst.bosses) do if b.id == eid then found = true end end
    if not found then bad(id .. ": encounter " .. eid .. " is not in Data.lua") end
  end
end
-- not multi-part
assert(D.Parts(230) == nil and not D.IsMultiPart(230) and D.PartOfBoss(230, "Magmus") == nil)

-- 2. specific facts
eq(D.PartOfBoss(329, "Timmy the Cruel"), "LIVE", "Timmy")
eq(D.PartOfBoss(329, "Baron Rivendare"), "UNDEAD", "Rivendare")
eq(D.PartOfBoss(329, "Balnazzar"), "LIVE", "Balnazzar")
eq(D.PartOfBoss(229, "Overlord Wyrmthalak"), "LBRS", "Wyrmthalak")
eq(D.PartOfBoss(229, "General Drakkisath"), "UBRS", "Drakkisath")
eq(D.PartOfBoss(229, "The Beast"), "UBRS", "Beast")
eq(D.PartOfBoss(429, "King Gordok"), "NORTH", "Gordok")
eq(D.PartOfBoss(429, "Immol'thar"), "WEST", "Immol'thar")
eq(D.PartOfBoss(429, "Pusillin"), "EAST", "Pusillin")
eq(D.PartOfBoss(429, "Guard Mol'dar or Guard Slip'kik"), "NORTH", "Mol'dar or Slip'kik")
eq(D.PartOfBoss(189, "High Inquisitor Whitemane"), "CATHEDRAL", "Whitemane")
eq(D.PartOfBoss(349, "Princess Theradras"), "INNER", "Theradras")
eq(D.PartOfBoss(329, "Nobody"), nil, "unknown boss")
eq(select(2, D.PartOfNpc(10440)), "UNDEAD", "npc Rivendare")
eq(D.PartOfNpc(10813), 329, "alt npc Balnazzar")
eq(D.PartOfNpc(1), nil, "unknown npc")
eq(D.PartByKey(229, "LBRS").key, "LBRS", "PartByKey")
eq(D.PartByKey(229, "NOPE"), nil, "PartByKey unknown")
-- the two Naxxramas
eq(byId[533] and byId[2921] and true, true, "both Naxxramas in the journal")
eq(D.SameName[CW.Dungeons.Normalize("Naxxramas")] and #D.SameName[CW.Dungeons.Normalize("Naxxramas")], 2, "Naxxramas shares a name")
eq(D.ResolveName("Naxxramas").instId, 533, "Naxxramas resolves to the raid")

-- 3. ResolveName
local function res(name, wantInst, wantPart, boss)
  local r = D.ResolveName(name, boss)
  if wantInst == nil then
    if r ~= nil then bad("'" .. name .. "' should be unresolvable, got " .. tostring(r.instId) .. "/" .. tostring(r.partKey)) end
  elseif not r then bad("'" .. name .. "' unresolved")
  else
    eq(r.instId, wantInst, "'" .. name .. "' inst")
    eq(r.partKey, wantPart, "'" .. name .. "' part")
  end
  return r
end
res("Lower Blackrock Spire", 229, "LBRS")
res("Upper Blackrock Spire", 229, "UBRS")
res("UBRS", 229, "UBRS"); res("LBRS", 229, "LBRS")
res("Blackrock Spire", 229, nil)
res("Blackrock Spire (BoE)", 229, nil)
res("Blackrock Spire (quest reward)", 229, nil)
res("Blackrock Spire Questline", 229, nil)
res("Blackrock Spire questline (General Drakkisath's Demise / For The Horde!)", 229, nil)
res("Upper Blackrock Spire - General Drakkisath", 229, "UBRS")
res("Upper Blackrock Spire - Black Dragonspawn", 229, "UBRS")
res("Dire Maul West", 429, "WEST"); res("Dire Maul East", 429, "EAST"); res("Dire Maul North", 429, "NORTH")
res("Dire Maul", 429, nil); res("DM", 429, nil)
res("Dire Maul (quest reward)", 429, nil); res("Dire Maul (zone drop)", 429, nil)
res("Lethtendris's Web (Dire Maul East)", 429, "EAST")
res("Holy Bologna: What the Light Won't Tell You (Dire Maul)", 429, nil)
res("Dire Maul library", 429, "NORTH")
res("Stratholme", 329, nil)
res("Stratholme (Undead)", 329, "UNDEAD"); res("Stratholme, Undead side", 329, "UNDEAD"); res("Stratholme, Scarlet side", 329, "LIVE")
res("Stratholme Main Gate", 329, "LIVE"); res("Stratholme Service Gate", 329, "UNDEAD")
res("Stratholme / Scholomance", nil)
res("Stratholme / Scholomance / Blackrock Spire (zone drop, BoE)", nil)
res("Scarlet Monastery - Cathedral", 189, "CATHEDRAL"); res("Scarlet Monastery", 189, nil)
res("Scarlet Monastery (Armory)", 189, "ARMORY")
res("Maraudon", 349, nil); res("Maraudon - Purple", 349, "PURPLE"); res("Maraudon (Orange)", 349, "ORANGE")
res("Blackrock Depths", 230, nil); res("BRD", 230, nil); res("Blackrock Depths - Marshal Windsor", 230, nil)
res("The Princess's Surprise (Blackrock Depths quest)", 230, nil)
res("Scholomance", 289, nil); res("Scholomance (BoE drop)", 289, nil)
res("Quest from Kirtonos the Herald (Scholomance)", 289, nil)
res("Scholomance questline starting with Doctor Theolen Krastinov, the Butcher", 289, nil)
res("Sunken Temple priest quest", 109, nil); res("Temple of Atal'Hakkar", 109, nil); res("The Temple of Atal'Hakkar", 109, nil)
res("Blackmaw Hold", 2974, nil); res("The Barrow Deeps", 900002, nil); res("Barrow Deeps", 900002, nil)
res("Wailing Caverns", 43, nil); res("Uldaman", 70, nil); res("Gnomeregan", 90, nil)
res("Zul'Gurub", 309, nil); res("The Shaper's Terrace", 3001, nil); res("Ruins of Lordaeron", 2999, nil) -- through RegisterInstanceNames
res("Alchemy", nil); res("Leatherworking", nil); res("World Drop", nil); res("75x Tarnished Undermine Real", nil)
res("Stratholme Militia Shoulderguard", nil)
res("", nil)
-- with a boss
res("Stratholme", 329, "LIVE", "Timmy the Cruel")
res("Stratholme", 329, "UNDEAD", "Baron Rivendare")
res("Blackrock Spire", 229, "LBRS", "Quartermaster Zigris")
res("Dire Maul", 429, "NORTH", "Guard Mol'dar or Guard Slip'kik")
res("DM", 429, "EAST", "Pusillin")
res("Maraudon", 349, "INNER", "Princess Theradras")
local c = D.ResolveName("Upper Blackrock Spire", "Quartermaster Zigris")
assert(c and c.partKey == "UBRS" and c.conflict and c.bossPartKey == "LBRS", "conflict flag")
local c2 = D.ResolveName("Blackrock Depths", "Magmus")
assert(c2 and c2.partKey == nil and not c2.conflict)

-- 4. every instance/boss string of the shipped guides resolves (or is a known non-place) and agrees with its boss
local function scan(file)
  local f = io.open(file, "rb"); if not f then return end
  local src = f:read("*a"); f:close()
  local consts = {}
  for a, b in src:gmatch('local ([%w_, ]+) = ("[^\n]-")\n') do
    local names, vals = {}, {}
    for n in a:gmatch("[%w_]+") do names[#names + 1] = n end
    for v in b:gmatch('"([^"]*)"') do vals[#vals + 1] = v end
    for i, n in ipairs(names) do consts[n] = vals[i] end
  end
  local n, conflicts = 0, {}
  for entry in src:gmatch("{[^{}]-where = [^{}]-}") do
    local w = entry:match('where = "([^"]*)"') or consts[entry:match("where = ([%w_]+)") or ""]
    local boss = entry:match('boss = "([^"]*)"')
    local kind = entry:match('kind = "(%w+)"')
    if w and kind == "dungeon" then
      n = n + 1
      local r = D.ResolveName(w, boss)
      if not r and w:find(" / ", 1, true) then -- several instances at once: unresolvable on purpose
      elseif not r then bad(file:match("[^/]+$") .. ": dungeon place '" .. w .. "' does not resolve")
      elseif r.conflict then conflicts[#conflicts + 1] = w .. " + " .. boss .. " (boss is " .. r.bossPartKey .. ")"
      elseif D.IsMultiPart(r.instId) and boss and not r.partKey then
        -- a boss the part lists do not know (loot chests, quest bosses): reported, not fatal
        io.write("  note: ", w, " + ", boss, " has no part\n")
      end
    end
  end
  return n, conflicts
end
local total = 0
local dir = base .. "Data/ClassGuides/"
local p = io.popen("ls " .. dir .. "*.lua 2>/dev/null")
for f in p:lines() do
  local n, conflicts = scan(f)
  total = total + (n or 0)
  for _, cmsg in ipairs(conflicts or {}) do io.write("  guide inconsistency (", f:match("[^/]+$"), "): ", cmsg, "\n") end
end
p:close()
assert(total > 100, "guides scanned: " .. total)
-- the I(...) helper form of some guides: I(slot, id, name, "dungeon", where, boss)
do
  local pp = io.popen("ls " .. dir .. "*.lua 2>/dev/null")
  for f in pp:lines() do
    local fh = io.open(f, "rb"); local src = fh:read("*a"); fh:close()
    for w, boss in src:gmatch('I%("[%w]+", %d+, "[^"]*", "dungeon", "([^"]*)", "([^"]*)"%)') do
      if not D.ResolveName(w, boss) then bad(f:match("[^/]+$") .. ": I() place '" .. w .. "' does not resolve") end
    end
  end
  pp:close()
end

-- 5. labels are localized
if loc == "frFR" then
  eq(D.Label(329, "UNDEAD"), "Stratholme (côté mort-vivant)", "fr label")
  eq(D.ShortLabel(329, "LIVE"), "Côté vivant", "fr short")
else
  eq(D.Label(329, "UNDEAD"), "Stratholme (Undead side)", "en label")
  eq(D.Label(189, "CATHEDRAL"), "Scarlet Monastery: Cathedral", "en label 2")
end
eq(D.Label(329, "NOPE"), nil, "unknown label")

if #errs > 0 then error(#errs .. " problem(s):\n  " .. table.concat(errs, "\n  "), 0) end
print("dungeons ok " .. loc)
