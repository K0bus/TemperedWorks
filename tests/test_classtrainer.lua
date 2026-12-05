-- Class trainer: shipped data shape, grouping / state / totals, and the trainer-window scan (fake API).
local root = os.getenv("CW_ROOT") or ".."
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }), db = {} }
CW.Modules = { Register = function() return { On = function() end } end }
CW.Sources = { Position = function() return 1, 50, 50 end, NpcPlace = function() return nil end }
local known = {}
CW.Spells = { Known = function(id) return known[id] end }
_G.UnitClass = function() return "Mage", "MAGE" end
_G.UnitLevel = function() return 20 end
_G.UnitFactionGroup = function() return "Alliance" end
local function load(p) assert(loadfile(root .. "/TemperedWorks/" .. p))("x", CW) end
load("Data/ClassTrainers.lua"); load("Modules/ClassTrainer.lua")
local CT = CW.ClassTrainer

local mage = CW.ClassTrainerData.MAGE
assert(#mage.spells > 100 and next(mage.groups) and next(CW.ClassTrainerData.npcs))
for _, s in ipairs(mage.spells) do assert(#s == 6 and mage.groups[s[6]], s[2]) end

-- Frostbolt ranks: a known rank hides the ones below it; level 20 makes the next ones available or locked
local fb
for _, s in ipairs(mage.spells) do if s[2] == "Frostbolt" and s[3] == 3 then known[s[1]] = true end end
for _, g in ipairs(CT.Groups("MAGE")) do if g.key == "Frostbolt" then fb = g end end
assert(fb and #fb.ranks >= 4)
assert(fb.ranks[1].state == "known" and fb.ranks[3].state == "known")
assert(fb.next == fb.ranks[4] and fb.todo == #fb.ranks - 3)
local n, cost = CT.Totals({ fb })
assert(n == fb.todo and cost > 0)
-- another class is never "known"
for _, g in ipairs(CT.Groups("WARRIOR")) do for _, r in ipairs(g.ranks) do assert(r.state ~= "known") end end

-- trainers: your faction only, nearest first, never an unknown id
local tr = CT.Trainers("MAGE")
assert(#tr > 0)
for _, e in ipairs(tr) do local i = CW.ClassTrainerData.npcs[e.id]; assert(not i or i[3] ~= "H", e.npc) end

-- scan: a trainer window teaching Frostbolt rank 2 at a price of 99 and a Forever-only spell
local fire
for _, s in ipairs(mage.spells) do if s[2] == "Frostbolt" and s[3] == 2 then fire = s end end
_G.C_Spell = { GetSpellName = function(id) return id == fire[1] and "Frostbolt" or nil end }
_G.GetNumTrainerServices = function() return 2 end
_G.GetTrainerServiceInfo = function(i) if i == 1 then return "Frostbolt", "Rank 2", "available" end return "Zorb", "", "available" end
_G.GetTrainerServiceCost = function(i) return i == 1 and 99 or 5 end
_G.GetTrainerServiceItemLink = function(i) return i == 2 and "|Hspell:777777|h[Zorb]|h" or nil end
_G.UnitExists = function() return true end
_G.UnitGUID = function() return "Creature-0-1-1-1-198-0000" end -- a real mage trainer of the shipped data
_G.UnitName = function() return "Trainer" end
_G.strsplit = function(sep, str) local t = {} for p in (str .. sep):gmatch("(.-)" .. sep) do t[#t + 1] = p end return unpack(t) end
_G.GetFactionInfoByID = function() return "x", "", 5 end
assert(CT.Scan() == 1)
assert(CW.db.classTrainer.spells[fire[1]].cost == 104) -- 99 shown at -5%: stored undiscounted
assert(CW.db.classTrainer.spells[777777].name == "Zorb")
local live
for _, g in ipairs(CT.Groups("MAGE")) do if g.key == "Frostbolt" then live = g end end
assert(live.ranks[2].cost == 99 and live.ranks[2].live)
-- a profession trainer (nothing matches) records nothing
_G.GetTrainerServiceInfo = function() return "Something else", "", "available" end
assert(CT.Scan() == 0)
-- action bars: a Frostbolt rank 1 button is outdated once rank 3 is known; macros and other spells are left alone
local r1; for _, sp in ipairs(mage.spells) do if sp[2] == "Frostbolt" and sp[3] == 1 then r1 = sp[1] end end
local r3; for _, sp in ipairs(mage.spells) do if sp[2] == "Frostbolt" and sp[3] == 3 then r3 = sp[1] end end
_G.GetActionInfo = function(slot) if slot == 5 then return "spell", r1 elseif slot == 6 then return "macro", 1 end end
local old = CT.Outdated()
assert(#old == 1 and old[1].slot == 5 and old[1].to == r3)
-- discount: Friendly (5) at an Alliance trainer's faction lowers the best price by 5%
_G.GetFactionInfoByID = function() return "x", "", 5 end
assert(CT.Discount(72) == 0.05 and CT.BestDiscount("MAGE") == 0.05)
print("classtrainer ok")
