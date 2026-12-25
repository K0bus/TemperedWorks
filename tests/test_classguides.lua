-- Validates Data/ClassGuides/*.lua against docs/advisor/guides-de-classe.md. STRICT=1: every one of the 28 specs must exist.
local base = (os.getenv("CW_ROOT") or "..") .. "/TemperedWorks/"
local CW = {}
local CLASSES = {
  DRUID = { "BALANCE", "FERAL", "FERALTANK", "RESTORATION" }, HUNTER = { "BEASTMASTERY", "MARKSMANSHIP", "SURVIVAL" },
  MAGE = { "ARCANE", "FIRE", "FROST" }, PALADIN = { "HOLY", "PROTECTION", "RETRIBUTION" }, PRIEST = { "DISCIPLINE", "HOLY", "SHADOW" },
  ROGUE = { "ASSASSINATION", "COMBAT", "SUBTLETY" }, SHAMAN = { "ELEMENTAL", "ENHANCEMENT", "RESTORATION" },
  WARLOCK = { "AFFLICTION", "DEMONOLOGY", "DESTRUCTION" }, WARRIOR = { "ARMS", "FURY", "PROTECTION" },
}
local SLOT, KIND, ROLE = {}, {}, { DPS = 1, TANK = 1, HEAL = 1 }
for s in ("Head Neck Shoulders Back Chest Wrist Gloves Belt Legs Boots Ring1 Ring2 Trinket1 Trinket2 Weapon MainHand OffHand Ranged Relic"):gmatch("%S+") do SLOT[s] = true end
for s in ("dungeon raid quest craft vendor currency rep world pvp other"):gmatch("%S+") do KIND[s] = true end
local errs, nspec = {}, 0
local function bad(where, msg) errs[#errs + 1] = where .. ": " .. msg end
local function str(v) return type(v) == "string" and v ~= "" end
for class in pairs(CLASSES) do
  local f = assert(loadfile(base .. "Data/ClassGuides/" .. class .. ".lua"), class)
  f("TemperedWorks", CW)
end
for class, specs in pairs(CLASSES) do
  local C = CW.ClassGuides and CW.ClassGuides[class]
  if not C then bad(class, "missing table") else
    for key in pairs(C) do local ok = false; for _, k in ipairs(specs) do if k == key then ok = true end end; if not ok then bad(class, "unknown spec key " .. tostring(key)) end end
    for _, key in ipairs(specs) do
      local g, w = C[key], class .. "." .. key
      if not g then
        if os.getenv("STRICT") then bad(w, "missing") end
      else
        nspec = nspec + 1
        if not ROLE[g.role] then bad(w, "role") end
        if not str(g.name) then bad(w, "name") end
        if not (str(g.url) and g.url:find("^https://www%.method%.gg/wow%-forever/class%-guides/")) then bad(w, "url") end
        if not str(g.intro) then bad(w, "intro") end
        if type(g.stats) ~= "table" or #g.stats < 3 then bad(w, "stats (>= 3)") else
          for i, s in ipairs(g.stats) do if type(s) ~= "table" or not str(s[1]) then bad(w, "stats[" .. i .. "]") end end
        end
        local gs = g.gear and g.gear.sets
        if type(gs) ~= "table" or #gs < 1 then bad(w, "gear.sets (>= 1)") else
          for i, set in ipairs(gs) do
            if not (str(set.id) and str(set.name) and type(set.items) == "table" and #set.items >= 1) then bad(w, "gear.sets[" .. i .. "] id/name/items") else
              local seen = {}
              for j, it in ipairs(set.items) do
                local p = w .. " set " .. set.id .. " item " .. j
                if not SLOT[it.slot] then bad(p, "slot " .. tostring(it.slot)) end
                if not (type(it.id) == "number" and it.id > 0) then bad(p, "id") end
                if not str(it.name) then bad(p, "name") end
                if not KIND[it.kind] then bad(p, "kind " .. tostring(it.kind)) end
                if (it.kind == "dungeon" or it.kind == "raid") and not str(it.where) then bad(p, "where required for dungeon/raid") end
                if it.where ~= nil and not str(it.where) then bad(p, "where") end
                if it.boss ~= nil and not str(it.boss) then bad(p, "boss") end
                if seen[it.slot] then bad(p, "duplicate slot " .. it.slot) end; seen[it.slot] = true
              end
            end
          end
        end
        local r = g.rotation
        if type(r) ~= "table" or type(r.sections) ~= "table" or #r.sections < 1 then bad(w, "rotation.sections (>= 1)") else
          for i, s in ipairs(r.sections) do
            if not (str(s.name) and type(s.steps) == "table" and #s.steps >= 1) then bad(w, "rotation.sections[" .. i .. "]") else
              for j, st in ipairs(s.steps) do if not (type(st) == "table" and str(st[1]) and (st[2] == nil or type(st[2]) == "number")) then bad(w, "rotation step " .. i .. "." .. j) end end
            end
          end
        end
        if type(g.tips) ~= "table" or #g.tips < 1 then bad(w, "tips (>= 1)") end
      end
    end
  end
end
if #errs > 0 then for _, e in ipairs(errs) do print("FAIL " .. e) end; os.exit(1) end
print(string.format("class guides ok (%d specs)", nspec))
