local root = os.getenv("CW_ROOT") or ".."
local CW = { L = setmetatable({}, { __index = function(_, k) return k end }) }
for _, f in ipairs({ "Calculator", "RouteManager", "Craft/AutoRoute" }) do
  assert(loadfile(root .. "/TemperedWorks/" .. f .. ".lua"))("x", CW)
end
local AR = CW.AutoRoute

-- Solve: cheap recipe A (1-60), dear B (1-120), C only from 55 (to 200)
local function th(y, g) return { yellow = y, green = math.floor((y + g) / 2), grey = g } end
local cands = {
  { id = 1, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0 },
  { id = 2, from = 1, thresholds = th(60, 120), cost = 1000, acquire = 0 },
  { id = 3, from = 55, thresholds = th(100, 200), cost = 50, acquire = 5000 },
}
local res = AR.Solve(cands, 120)
assert(res and res.steps[1].id == 1 and res.steps[#res.steps].to == 120, "chain reaches the target")
for i = 2, #res.steps do assert(res.steps[i].from == res.steps[i - 1].to, "steps are contiguous") end
assert(res.total == res.craftCost + res.acquireCost)
-- the acquisition cost (5000) is paid only if the recipe is used
local cheap = AR.Solve({ cands[1], cands[2], { id = 3, from = 55, thresholds = th(100, 200), cost = 1, acquire = 1e9 } }, 120)
for _, s in ipairs(cheap.steps) do assert(s.id ~= 3, "never worth its acquisition cost") end
-- gap: nothing covers skill 60 onwards
local r2, err, best = AR.Solve({ cands[1] }, 120)
assert(r2 == nil and err == "gap" and best == 60, tostring(best))

-- negative net cost (profitable craft) is allowed and preferred
local prof = AR.Solve({ { id = 1, from = 1, thresholds = th(30, 60), cost = -50, acquire = 0 },
                        { id = 2, from = 1, thresholds = th(30, 60), cost = 10, acquire = 0 } }, 60)
assert(prof.steps[1].id == 1 and prof.craftCost < 0)
assert(AR.COOLDOWN[17187] and AR.COOLDOWN[18560])

-- Route library
CW.charDB = { routes = {}, recipeCache = {} }
local RM = CW.RouteManager
CW.charDB.routes[171] = { startSkill = 1, steps = { { recipeID = 1, targetSkill = 10 } } } -- legacy: no library yet
local names, cur = RM:GetRouteNames(171)
assert(#names == 1 and cur == "Main route" and CW.charDB.routes[171].steps[1])
assert(RM:AddRoute(171, "  Fast  ") == "Fast" and RM:GetRoute(171).steps[1] == nil)
assert(RM:AddRoute(171, "Fast") == "Fast 2")
RM:SwitchRoute(171, "Main route")
assert(RM:GetRoute(171).steps[1].recipeID == 1 and select(2, RM:GetRouteNames(171)) == "Main route")
RM:SetAutoRoute(171, "Auto: trainer", { { id = 7, to = 50 }, { id = 8, to = 75 } })
assert(#RM:GetRoute(171).steps == 2 and select(2, RM:GetRouteNames(171)) == "Auto: trainer")
RM:SetAutoRoute(171, "Auto: trainer", { { id = 9, to = 40 } }) -- same name: replaced, not duplicated
assert(#RM:GetRoute(171).steps == 1 and #RM:GetRouteNames(171) == 4)
RM:DeleteRoute(171)
names, cur = RM:GetRouteNames(171)
assert(#names == 3 and cur == "Main route" and RM:GetRoute(171).steps[1].recipeID == 1)
-- no table is shared between routes and the library (saved variables would duplicate it)
for _, r in pairs(CW.charDB.routeLib[171].store) do assert(r ~= CW.charDB.routes[171]) end
-- deleting the only route leaves a clean slate; a new route replaces the ghost name
local solo = { routes = {}, recipeCache = {} }; CW.charDB = solo
RM:CreateRoute(129); RM:DeleteRoute(129); assert(RM:GetRoute(129) == nil)
assert(RM:AddRoute(129, "A") == "A" and #RM:GetRouteNames(129) == 1)
-- the guide route: built from Data/ProfRoutes.lua, first in the list, read-only, never deleted
CW.ProfRoutes = { [164] = { steps = {
  { 1, 55, 54, "X", {}, {}, 1, 5997, 3101 }, { 55, 65, 10, "Y", {}, {}, 1, 2455, 3171 },
  { 60, 65, 1, "Inside the previous range", {}, {}, 1, 1, 9 }, { 65, 90, 27, "No recipe id", {}, {}, 1, 3 }, { 90, 120, 30, "W", {}, {}, 2, 2458, 3172 } } } }
CW.charDB = { routes = {}, recipeCache = {} }
local fnames, fcur = RM:GetRouteNames(164)
assert(#fnames == 2 and fnames[1] == "Guide route" and fcur == "Main route", "guide route listed first")
assert(RM:HasFixed(164) and not RM:HasFixed(129) and not RM:IsFixed(164))
RM:UseFixed(164)
local fr = RM:GetRoute(164)
assert(RM:IsFixed(164) and #fr.steps == 3 and fr.steps[2].targetSkill == 65 and fr.steps[3].recipeID == 3172, "folded steps, recipe ids")
RM:DeleteRoute(164); RM:AddStep(164, { id = 1 }); RM:SetStepTarget(164, 1, 99); RM:RemoveStep(164, 1); RM:SplitStep(164, 1); RM:SwapRecipes(164, 1, 2); RM:SetStartSkill(164, 50)
fr = RM:GetRoute(164)
assert(#fr.steps == 3 and fr.steps[1].targetSkill == 55 and fr.startSkill == 1 and #RM:GetRouteNames(164) == 2, "the guide route cannot be changed or deleted")
RM:SetAutoRoute(164, "Guide route", { { id = 5, to = 10 } })
assert(#RM:GetRoute(164).steps == 3, "an auto route never overwrites it")
assert(RM:AddRoute(164, "Guide route") == "Guide route 2" and not RM:IsFixed(164), "no second route can take its name")
print("autoroute ok")

-- Questie provider (fake LibQuestieDB): vendors, drops, quest rewards; other faction's NPCs left out
CW.RecipeItems = { [900] = { buy = 250 } }
CW.Recipes = { Data = function(id) return id == 55 and { ri = { 900 } } or nil end }
CW.db = { sources = { item = {}, spell = {} } }
UnitFactionGroup = function() return "Alliance" end
C_Map = { GetAreaInfo = function(a) return a == 12 and "Elwynn Forest" or nil end,
          GetMapInfo = function(id) if id == 37 then return { name = "Elwynn Forest" } end end }
assert(loadfile(root .. "/TemperedWorks/Craft/Sources.lua"))("x", CW)
local S = CW.Sources
assert(not S.HasQuestie() and #S.QuestieItem(900) == 0, "no Questie: nothing, not cached")
local npcs = { [1] = { "Vendor Bob", { [12] = { { 40, 50 }, { 41, 51 }, { 90, 90 } } }, 12, "AH" },
               [2] = { "Horde Hank", { [12] = { { 1, 1 } } }, 12, "H" }, [3] = { "Boss", { [12] = { { 5, 5 } } }, 12, "A" } }
LibQuestieDB = {
  RequireContract = function() return true end,
  Npc = { GetAll = function(id) return npcs[id] end },
  Item = { GetAll = function() return { { 1, 2 }, { 3 }, { 77 } } end },
  Quest = { GetAll = function() return { "Help Bob", { { 1 } } } end },
}
local src = S.QuestieItem(900)
assert(#src == 3, #src)                                   -- Bob (vendor), Boss (drop), the quest; Hank is Horde
assert(src[1].kind == "vendor" and src[1].npc == "Vendor Bob" and src[1].cost == 250 and src[1].map == 37)
assert(src[1].x == 41 and src[1].y == 51, "spawn nearest the centre of the spawns")
assert(src[2].kind == "vendor" or src[2].kind == "drop")
local kinds = {}; for _, e in ipairs(src) do kinds[e.kind] = (kinds[e.kind] or 0) + 1 end
assert(kinds.vendor == 1 and kinds.drop == 1 and kinds.quest == 1, "one each")
print("questie ok")

-- Trainers: shipped base, then a visit overrides it; groups resolve to NPC ids
CW.TrainerData = { spells = { [100] = { 40, 100, 1 } }, groups = { [1] = { 11, 12 } }, npcs = { [11] = { "Tom", "Alchemy Trainer" }, [12] = { "Ann", "" } }, ranks = {} }
local ti = S.TrainerInfo(100)
assert(ti.req == 40 and ti.fee == 100 and #ti.npcs == 2 and not ti.live)
assert(S.TrainerInfo(101) == nil)
CW.db.sources.trainerLive = { [100] = { req = 25, fee = 80 } }
ti = S.TrainerInfo(100)
assert(ti.req == 25 and ti.fee == 80 and ti.live and #ti.npcs == 2, "a visit wins over the Classic values")
CW.Recipes.Data = function(id) return id == 100 and {} or nil end
LibQuestieDB = nil
local ents = S.For(100)
assert(#ents == 2 and ents[1].kind == "trainer" and ents[1].cost == 80 or ents[1].cost == 100, "no Questie: shipped names, no position")
print("trainers ok")

-- Trainers placed by Questie keep their position (map, x, y)
LibQuestieDB = {
  RequireContract = function() return true end,
  Npc = { GetAll = function(id) return npcs[id] end },
  Item = { GetAll = function() return {} end }, Quest = { GetAll = function() return nil end },
  Support = { Get = function() return { private = { areaIdToUiMapId = "return { [12] = 37 }", subZoneToParentZone = "return {}" } } end },
}
CW.TrainerData.groups[1] = { 1 }
S.ResolveZone = function() return nil end -- the map must come from Questie's table, not from a name
local placed = S.For(100)
assert(#placed == 1 and placed[1].kind == "trainer" and placed[1].map == 37 and placed[1].x == 41 and placed[1].y == 51
  and placed[1].cost == 80, "trainer keeps map and position")
print("placed ok")

-- An entry known by name only (imported: zone text, no position) is placed by Questie through the NPC name
LibQuestieDB.Npc.IdsByName = function(name) return name == "Vendor Bob" and { 1 } or nil end
CW.db.sources.spell[100] = { { kind = "trainer", npc = "Vendor Bob", zone = "Elwynn Forest", manual = true },
                             { kind = "trainer", npc = "Nobody", zone = "Nowhere", manual = true } }
local named = S.For(100)
local bob, nobody
for _, e in ipairs(named) do if e.npc == "Vendor Bob" then bob = e elseif e.npc == "Nobody" then nobody = e end end
assert(bob and bob.x == 41 and bob.map == 37, "placed by name")
assert(nobody and not nobody.x, "unknown NPC stays as it is")
assert(CW.db.sources.spell[100][1].x == nil, "the saved entry is not edited")
print("by-name ok")

-- A shipped entry carries the NPC id: placed by id, shown in the client's language, and not listed twice next to Questie's own
S.Setup = S.Setup
CW.db.sources.spell[100] = nil
CW.RecipeSourcesSeed = { spell = { [100] = { { kind = "trainer", npc = "Vendor Bob (English)", id = 1, origin = "wowhead_ext" } } } }
local byid = S.For(100)
local nbob = 0
for _, e in ipairs(byid) do if e.id == 1 or e.npc == "Vendor Bob" then nbob = nbob + 1; assert(e.x == 41 and e.map == 37, "placed by id"); assert(e.npc == "Vendor Bob", "client-language name") end end
assert(nbob >= 1 and #byid == 1, "no duplicate for the same NPC: " .. #byid)
CW.RecipeSourcesSeed = nil
print("by-id ok")

-- verified / unconfirmed: what the player saw is verified, shipped and Questie entries are not confirmed, older entries say nothing
assert(S.Verification({ confirmed = true, origin = "wowhead_ext" }) == "verified" and S.Verification({ origin = "questie" }) == "unconfirmed"
  and S.Verification({ kind = "trainer" }) == nil)
CW.db.sources = { item = {}, spell = {} }
assert(S.Record("spell", 777, { kind = "trainer", npc = "Seen Sam" }))
local rec = CW.db.sources.spell[777][1]
assert(rec.origin == "ingame" and rec.confirmed == true and S.Verification(rec) == "verified")
local exported = S.Export()
assert(exported:find('npc = "Seen Sam"', 1, true) and exported:find("confirmed = true", 1, true) and exported:find('origin = "ingame"', 1, true), "flags survive an export")
print("verified ok")

-- scanner: the NPC / object id comes from the GUID, plus the build and the time (what the Data Hub needs)
strsplit = strsplit or function(sep, str) local out = {}; for part in (str .. sep):gmatch("(.-)" .. sep) do out[#out + 1] = part end; return unpack(out) end
time = time or os.time
GetBuildInfo = function() return "1.60.1", "71091" end
CW.db.sources = { item = {}, spell = {} }
CW.RecipeItems = { [900] = {}, [901] = {} }
UnitExists = function(u) return u == "target" end; UnitName = function() return "Boar" end
UnitGUID = function() return "Creature-0-1-1-1-2640-0000ABCD" end
GetNumLootItems = function() return 2 end
GetLootSlotLink = function(i) return "|cff|Hitem:" .. (899 + i) .. ":0|h[x]|h|r" end
GetLootSourceInfo = function(i) return i == 1 and "Creature-0-1-1-1-2640-0000ABCD" or "GameObject-0-1-1-1-55-0000ABCD", 1 end
assert(S.ScanLoot() == 2)
local d1, d2 = CW.db.sources.item[900][1], CW.db.sources.item[901][1]
assert(d1.id == 2640 and d1.obj == nil and d2.obj == 55 and d2.id == nil, "creature id / object id from the loot source")
assert(d1.build == "1.60.1.71091" and d1.origin == "ingame" and d1.confirmed == true and d1.at ~= nil)
-- an entry saved before 1.68 (no id, no origin) is upgraded when the player sees it again
CW.db.sources.item[902] = { { kind = "vendor", npc = "Old Vendor" } }
assert(S.Record("item", 902, { kind = "vendor", npc = "Old Vendor", id = 77 }) == false)
local up = CW.db.sources.item[902][1]
assert(up.id == 77 and up.origin == "ingame" and up.confirmed == true and up.build == "1.60.1.71091", "old entry upgraded")
-- the modern client has no GetMerchantItemInfo: the price comes from C_MerchantFrame.GetItemInfo (this used to raise an error)
GetMerchantItemInfo = nil
C_MerchantFrame = { GetItemInfo = function() return { price = 4200 } end }
CW.RecipeItems[903] = {}
GetMerchantNumItems = function() return 1 end
GetMerchantItemLink = function() return "|cff|Hitem:903:0|h[x]|h|r" end
assert(S.ScanMerchant() == 1)
local mv = CW.db.sources.item[903][1]
assert(mv.kind == "vendor" and mv.cost == 4200 and mv.id == 2640 and mv.npc == "Boar", "vendor recorded without GetMerchantItemInfo")
-- the same vendor from the shipped seed and from the player's own scan is listed once, with the position and the verified flag
CW.Recipes.Data = function(id) if id == 910 then return { line = 171, low = 1, ri = { 911 } } end end
CW.RecipeSourcesSeed = { item = { [911] = { { kind = "vendor", npc = "Gorhak", id = 253139, origin = "wowhead_ext" } } } }
CW.db.sources.item[911] = { { kind = "vendor", npc = "Gorhak", id = 253139, map = 1443, x = 66.2, y = 79.4, origin = "ingame", confirmed = true } }
local gor = S.For(910)
assert(#gor == 1 and gor[1].x == 66.2 and gor[1].confirmed == true, "one entry, placed and verified: " .. #gor)
CW.db.sources.item[911][2] = { kind = "vendor", npc = "Gorhak", map = 1444, x = 1, y = 2, origin = "ingame", confirmed = true } -- same name, another map: kept apart
assert(#S.For(910) == 2, "same name on another map stays separate")
CW.RecipeSourcesSeed = nil
print("scan ids ok")

-- Forever's own trainers: found by id range + trainer flag + English title, matched by profession and rank
CW.Recipes.Data = function(id) if id == 100 or id == 101 then return { line = 171, low = 150, ri = nil } end end
CW.TrainerData = { spells = { [100] = { 200, 9000, 1 } }, groups = { [1] = { 11 } }, npcs = { [11] = { "Old Master", "Master Alchemist" } }, ranks = {} }
CW.db.sources.spell = {}
npcs[250000] = { "Shurome", { [12] = { { 60, 60 } } }, 12, "AH" }
npcs[250001] = { "Journeyman Joe", { [12] = { { 10, 10 } } }, 12, "AH" }
local flags = { [250000] = 16, [250001] = 16, [5] = 16 }
local raws = { [250000] = "Master Alchemist", [250001] = "Journeyman Alchemist" }
LibQuestieDB.Npc.GetAllIds = function() return { 5, 250000, 250001 } end
LibQuestieDB.Npc.npcFlags = function(id) return flags[id] end
LibQuestieDB.Npc.GetRaw = function(id) return raws[id] end
LibQuestieDB.Npc.subName = function(id) return raws[id] end
LibQuestieDB.Enum = { npcFlags = { TRAINER = 16 } }
bit = bit or { band = function(a, b) local r, m = 0, 1 while a > 0 and b > 0 do if a % 2 == 1 and b % 2 == 1 then r = r + m end a, b, m = (a - a % 2) / 2, (b - b % 2) / 2, m * 2 end return r end }
C_Timer = { After = function(_, f) f() end }
local first = S.For(100)
local second = S.For(100)
local names2 = {}; for _, e in ipairs(second) do names2[e.npc] = e end
assert(names2["Shurome"] and names2["Shurome"].x == 60, "Forever Master Alchemist teaches what the Classic one does")
assert(not names2["Journeyman Joe"], "a Journeyman does not inherit Master recipes")
assert(second[1].npc == "Shurome", "Forever's own come first")
-- a recipe new in Forever (no shipped data): rank guessed from the yellow start (150 -> Expert and above)
local fresh = S.For(101)
local fn = {}; for _, e in ipairs(fresh) do fn[e.npc] = true end
assert(fn["Shurome"] and not fn["Journeyman Joe"], "rank from yellow start")
print("forever trainers ok")
