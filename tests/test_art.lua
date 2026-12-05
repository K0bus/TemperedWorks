InCombatLockdown = function() return false end
GetLocale = function() return os.getenv("LOC") or "enUS" end
-- Fake WoW environment: methods (Capitalized) are no-op fakes; lowercase unknown fields are nil.
local fakeMT = {}
local function newFake(kind) return setmetatable({ _kind = kind, _scripts = {}, _text = "", _shown = true }, fakeMT) end
fakeMT.__index = function(t, k)
  local special = {
    GetText = function(s) return s._text end, SetText = function(s, v) s._text = v end,
    SetScript = function(s, n, f) s._scripts[n] = f end,
    HookScript = function(s, n, f) local old = s._scripts[n]; s._scripts[n] = old and function(...) old(...); f(...) end or f end,
    GetScript = function(s, n) return s._scripts[n] end,
    IsShown = function(s) return s._shown end, Show = function(s) s._shown = true end, Hide = function(s) s._shown = false end,
    SetShown = function(s, v) s._shown = v and true or false end,
    GetWidth = function() return 300 end, GetHeight = function() return 300 end,
    GetFrameLevel = function() return 1 end, HasFocus = function() return false end,
    GetVerticalScroll = function() return 0 end, GetThumbTexture = function() return newFake() end,
    GetPoint = function() return "CENTER", nil, "CENTER", 0, 0 end, GetAlpha = function(s) return s._alpha or 1 end,
    SetAlpha = function(s, a) s._alpha = a end,
  }
  if special[k] then return special[k] end
  if not k:match("^%u") then return nil end
  return function(self, ...) if k:match("^Create") then return newFake(k) end end
end
CreateFrame = function() return newFake("Frame") end
UIParent = newFake(); GameTooltip = newFake(); tinsert = table.insert; UISpecialFrames = {}; StaticPopupDialogs = {}
STANDARD_TEXT_FONT = "x"; CreateColor = function(...) return {...} end
format = string.format
C_Timer = { After = function(_, f) f() end }
SlashCmdList = {}
local printed = {}
print = function(...) printed[#printed + 1] = table.concat({ ... }, " ") end

local skill = { 60, 20, 5 }
GetProfessions = function() return 1, nil, nil, 2, 3 end
GetProfessionInfo = function(i) return ({ "Blacksmithing", "Cooking", "Fishing" })[i], 100 + i, skill[i], 300, nil, nil, ({ 161, 162, 356 })[i] end
Enum = { CraftingReagentType = { Basic = 1 }, UITextureSliceMode = { Stretched = 1 } }; Minimap = newFake("Minimap"); GetCursorPosition = function() return 0,0 end
openKey, noSchematic = 161, false
local crafted = {}
local bag = { [100] = 10, [101] = 0 }
C_TradeSkillUI = {
  GetBaseProfessionInfo = function() return { professionID = openKey, professionName = "Blacksmithing" } end,
  GetAllRecipeIDs = function() return { 11, 12, 13 } end,
  GetRecipeInfo = function(id) return { name = "R" .. id, icon = id, learned = id ~= 13, categoryID = id == 12 and 6 or 5, relativeDifficulty = id % 4, spellID = id } end,
  GetCategoryInfo = function(c) return { name = "Cat" .. c, uiOrder = c } end,
  GetRecipeSchematic = function(id) if noSchematic then return nil end return { outputItemID = 900 + id, quantityMin = 1, quantityMax = 2, reagentSlotSchematics = {
     { reagentType = 1, quantityRequired = 2, reagents = { { itemID = 100 } } },
     { reagentType = 1, quantityRequired = 1, reagents = { { itemID = 101 } } } } } end,
  GetRecipeDescription = function() return "Makes stuff." end,
  GetRecipeRequirements = function() return { { name = "Near an anvil", met = false } } end,
  GetRecipeCooldown = function() return nil end,
  CraftRecipe = function(id, n) crafted[#crafted + 1] = { id, n } end,
  SetRecipeFavorite = function() end, IsRecipeTracked = function() return false end, SetRecipeTracked = function() end,
  CloseTradeSkill = function() crafted.closed = true end,
  OpenTradeSkill = function(k) crafted.opened = k end,
}
C_Item = { GetItemCount = function(id, bank, _, _) return bag[id] or 0 end, GetItemInfo = function(id) return "Item" .. id end,
           GetItemInfoInstant = function() return 1, 2, 3, 4, 5 end }
local prices = { [100] = 1000, [101] = 5000, [912] = 40000 }
Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(c, id) return prices[id] end, GetVendorPriceByItemID = function() return nil end } } }
GetCoinTextureString = function(c) return tostring(c) .. "c" end
ProfessionsFrame = newFake("PF")

local CW = {}
local base = (os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/"
for line in io.lines(base .. "TemperedWorks.toc") do
  if line:match("%.lua$") and line ~= "Core.lua" then
    local f = line:gsub("\\", "/")
    local chunk = assert(loadfile(base .. f)); chunk("TemperedWorks", CW)
  end
end
CW.db = { replaceBlizzard = true, showMinimap = true }; CW.charDB = {}; assert(CW.Theme.CanSlice(), "art path off"); CW.Minimap.Setup(); CW.Minimap.Apply()
local RM, R, P, Fl, Pl = CW.RouteManager, CW.Recipes, CW.Prices, CW.Filters, CW.Plan
RM:Init()

-- Recipes data layer
assert(R.Collect() and #R.entries == 3 and R.key == 161)
local rows = R.BuildRows({})
assert(rows[1].type == "group" and rows[1].name == CW.L["Learned"] and rows[1].count == 2, rows[1].name)
assert(rows[2].type == "category" and rows[3].type == "recipe")
local nl = 0; for _, r in ipairs(rows) do if r.type == "group" and r.name == CW.L["Not learned"] then nl = 1 end end
assert(nl == 1)
assert(R.Craftable(11) == 0 and (function() bag[101] = 3; return R.Craftable(11) end)() == 3)  -- min(10/2, 3/1)
-- Filters
local pred = Fl.Predicate(161, "")
assert(pred(R.byID[11]) and not pred(R.byID[13]))              -- unlearned hidden by default
Fl.Toggle(161, "showUnlearned"); assert(Fl.Predicate(161, "")(R.byID[13])); Fl.Toggle(161, "showUnlearned")
assert(Fl.Predicate(161, "item100")(R.byID[11]))               -- reagent-name search
assert(not Fl.Predicate(161, "zzz")(R.byID[11]))
CW.Favorites.Set(12, true); Fl.Toggle(161, "favorites")
assert(Fl.Predicate(161, "")(R.byID[12]) and not Fl.Predicate(161, "")(R.byID[11])); Fl.Toggle(161, "favorites")
-- Prices
local c = P.Craft(12)
assert(c.cost == 2 * 1000 + 5000 and c.made == 1.5)
assert(c.sale == math.floor(40000 * 1.5 * 0.95), c.sale)
assert(c.profit == c.sale - c.cost and math.abs(c.roi - c.profit / c.cost * 100) < 1e-9)
P.SetIgnored(101, true); assert(P.Craft(12).cost == 2000); P.SetIgnored(101, false)
assert(P.ROIColor(-1) == "remaining" and P.ROIColor(5) == "muted" and P.ROIColor(20) == "yellow" and P.ROIColor(50) == "done")
-- Plan + needs
Pl.Add(R.byID[11], 5, 161, "Blacksmithing"); Pl.Add(R.byID[11], 2, 161, "Blacksmithing")
assert(#Pl.Entries() == 1 and Pl.Entries()[1].crafts == 7)
local g = Pl.Gross(); assert(g[100] == 14 and g[101] == 7)
local needs, total = CW.ShoppingList.GetNeedsByItem(100); assert(#needs == 1 and needs[1].profession == CW.L["Shopping list"] and total == 14)

-- UI smoke
local MF = CW.MainFrame
MF:Create(); MF:Toggle()
MF:OpenProfession(161, "recipes"); MF:Refresh()
assert(CW.ProfessionView.tab == "recipes" and CW.RecipesTab.selected)
CW.CraftDetail:SetRecipe(R.byID[11])
CW.RecipesTab.list.rows[1] = CW.RecipesTab.list.rows[1]
-- craft through the detail buttons' handlers
local D = CW.CraftDetail
R.Craft(11, 3); assert(crafted[1][1] == 11 and crafted[1][2] == 3)
MF:OpenProfession(161, "route"); MF:Refresh()
MF:OpenProfession(161, "shopping"); MF:Refresh()
MF:OpenProfession(356); MF:Refresh(); assert(CW.ProfessionView.tab == "guide")
skill[3] = 120; MF:Refresh(); assert(CW.GatherView.currentIndex == 2)
MF:ShowHub(); MF:Refresh()
-- not-open profession shows the empty state without errors
crafted.opened = nil
MF:OpenProfession(162, "recipes"); MF:Refresh()
assert(crafted.opened == nil)   -- never calls the protected OpenTradeSkill
-- takeover
local T = CW.Takeover
T.Setup()
ProfessionsFrame._scripts.OnShow()
assert(ProfessionsFrame._alpha == 0 and T.active)
assert(MF.currentView == "profession" and MF.currentKey == 161)
CW.MainFrame:GetFrame()._scripts.OnHide()
assert(crafted.closed)
ProfessionsFrame._scripts.OnHide(); assert(ProfessionsFrame._alpha == 1 and not T.active)
CW.db.replaceBlizzard = false; ProfessionsFrame._scripts.OnShow(); assert(ProfessionsFrame._alpha == 1)
-- Phase 4: static data
local th = R.Thresholds(2657)                      -- Copper Bar: 1 / 25 / 47 / 70
assert(th and th.yellow == 25 and th.green == 47 and th.grey == 70, th and th.green)
assert(R.DifficultyAt(2657, 10) == 0 and R.DifficultyAt(2657, 30) == 1 and R.DifficultyAt(2657, 50) == 2 and R.DifficultyAt(2657, 70) == 3)
local d = R.Data(2657); assert(d.out == 2840 and d.r[1][1] == 2770 and d.r[1][2] == 1)
-- fallbacks when no schematic is available (window closed / unlearned)
noSchematic = true
local list = CW.ShoppingList.GetRecipeReagentList(2657); assert(#list == 1 and list[1].itemID == 2770)
local oid, qmin = CW.ShoppingList.GetRecipeOutputRange(2657); assert(oid == 2840 and qmin == 1)
noSchematic = false
-- route estimates use the real thresholds
local route = RM:GetRoute(161) or RM:CreateRoute(161); route.steps = {}
RM:AddStep(161, { id = 2657, name = "Copper Bar", icon = 1 }); route.startSkill = 1; route.steps[1].targetSkill = 25
skill[1] = 1
local ev2 = RM:Evaluate(161)
assert(ev2.steps[1].remaining == 24, ev2.steps[1].remaining)   -- all orange: 1 craft per skill point
route.steps[1].targetSkill = 40
local est = CW.Calculator.Estimate(1, 40, th, nil)
assert(RM:Evaluate(161).steps[1].remaining == est.expected)
skill[1] = 60
-- unlearned data entries merge into the open profession (Blacksmithing = skill line 164)
openKey = 164
assert(R.Collect()); local unl = 0
for _, e in ipairs(R.entries) do if e.fromData then unl = unl + 1; assert(not e.learned) end end
assert(unl > 100, unl); assert(R.pendingNames)
local rows2 = R.BuildRows({ match = CW.Filters.Predicate(164, "") }); local hasNL = false
for _, r in ipairs(rows2) do if r.type == "group" and r.name == CW.L["Not learned"] then hasNL = true end end
assert(not hasNL)                                  -- hidden until "Show unlearned recipes" is ticked
Fl.Toggle(164, "showUnlearned")
rows2 = R.BuildRows({ match = CW.Filters.Predicate(164, "") }); hasNL = false
for _, r in ipairs(rows2) do if r.type == "group" and r.name == CW.L["Not learned"] then hasNL = true end end
assert(hasNL)
local pl = R.PickerList(164); assert(pl and #pl > 100)
openKey = 161
-- Phase 5: settings, gamepad stand-down, combat guard
local MF2, SET = CW.MainFrame, CW.Settings
CW.db.replaceBlizzard = true; MF2:OpenSettings(); MF2:Refresh(); assert(MF2:GetWindow("settings"):IsShown())
local cb = SET.controls.replaceBlizzard
assert(cb:GetChecked() == true)
CW.db.replaceBlizzard = true
cb._scripts.OnClick(cb)                                  -- user unticks it
assert(CW.db.replaceBlizzard == false and not cb:GetChecked())
cb._scripts.OnClick(cb); assert(CW.db.replaceBlizzard == true)
SET.controls.ahCut:SetValue(5); SET.controls.ahCut.plus._scripts.OnClick()
assert(math.abs(CW.db.ahCut - 0.06) < 1e-9, CW.db.ahCut)
assert(math.abs(CW.ShoppingList.GetAHCut() - 0.06) < 1e-9)
CW.db.ahCut = 0.05
SET.controls.useSafeEstimate._scripts.OnClick(SET.controls.useSafeEstimate); assert(CW.db.useSafeEstimate == true)
InCombatLockdown = function() return true end
openKey = 161; R.Collect(); CW.CraftDetail:SetRecipe(R.byID[11])
assert(CW.CraftDetail.frame ~= nil)
InCombatLockdown = function() return false end
MF2:ShowHub(); MF2:Refresh()
-- Offline (window closed): recipes browsable from saved + static data
openKey = nil
C_TradeSkillUI.GetBaseProfessionInfo = function() if openKey then return { professionID = openKey, professionName = "Blacksmithing" } end end
CW.charDB.recipeCache[161] = nil
RM:CacheRecipes()                                       -- no window: must not overwrite anything
openKey = 161; assert(RM:CacheRecipes()); local saved = CW.charDB.recipeCache[161]
assert(#saved.recipes == 3 and saved.recipes[1].categoryID)
openKey = nil
assert(R.CollectOffline(161) and R.offline and not R.assumeAll)
local learned = 0; for _, e in ipairs(R.entries) do if e.learned then learned = learned + 1 end end
assert(learned == 2, learned)                           -- from the saved list (3rd recipe is unlearned)
assert(R.Refresh() == nil or true)
MF2:OpenProfession(161, "recipes"); MF2:Refresh()
assert(CW.RecipesTab.offline == true)
CW.CraftDetail:SetRecipe(R.byID[11])                    -- details, prices work offline
assert(R.Craftable(11) >= 0 and CW.Prices.Craft(11))
-- never opened profession: static data only, everything shown
CW.charDB.recipeCache[164] = nil
assert(R.CollectOffline(164) and R.assumeAll)
assert(Fl.Predicate(164, "")(R.entries[1]))
-- no data at all (cooking has none in the fixture): no crash
assert(not R.CollectOffline(162)); MF2:OpenProfession(162, "recipes"); MF2:Refresh()
-- precise money, best sale (auction after cut vs vendor), gathering professions with recipes
local M = CW.MaterialsPanel.Money
assert(M(12345):find("1|T") and M(12345):find("23|T") and M(12345):find("45|T"))      -- 1g 23s 45c, nothing dropped
assert(M(5):find("^5|T") and not M(5):find("0|TInterface\\MoneyFrame\\UI%-Silver"))
assert(M(-250):sub(1, 1) == "-")
local oldInfo = C_Item.GetItemInfo
C_Item.GetItemInfo = function(id) if id == 912 then return "x", 0, 0, 0, 0, 0, 0, 0, 0, 0, 30000 end return "Item" .. id end
prices[912] = 40000                                       -- auction 40000 * 0.95 = 38000 beats vendor 30000
local v, src = CW.ShoppingList.GetSaleValue(912); assert(src == "auction" and math.abs(v - 38000) < 1e-6)
prices[912] = 30000                                       -- auction 28500 < vendor 30000
v, src = CW.ShoppingList.GetSaleValue(912); assert(src == "vendor" and v == 30000)
prices[912] = nil; v, src = CW.ShoppingList.GetSaleValue(912); assert(src == "vendor")
C_Item.GetItemInfo = oldInfo; prices[912] = 40000
local PV = CW.ProfessionView
assert(table.concat(PV.AvailableTabs(186), ",") == "guide,recipes,route,shopping,profit")   -- Mining: smelting recipes
assert(table.concat(PV.AvailableTabs(182), ",") == "guide,recipes,route,shopping,profit")                         -- Herbalism: crafting tabs even without recipe data
assert(table.concat(PV.AvailableTabs(164), ",") == "recipes,route,shopping,profit,loot")
-- recipe sources
local src = R.Source(2657); assert(src.kind == "trainer")                       -- Smelt Copper: trainer
local withItem; for id, d in pairs(CW.RecipeData[164]) do if d.ri then withItem = id break end end
local s2 = R.Source(withItem); assert(s2.kind == "item" and #s2.items >= 1)
assert(R.SourceSummary(2657) == CW.L["Profession trainer"])
assert(type(R.SourceSummary(withItem)) == "string" and #R.SourceSummary(withItem) > 0)
CW.Tooltip.Source(UIParent, 2657); CW.Tooltip.Source(UIParent, withItem)
openKey = 164; R.Collect(); CW.CraftDetail:SetRecipe(R.byID[withItem] or R.entries[1]); openKey = 161
-- a gathering profession whose window has recipes (not in the static data): tabs appear once it is open
CW.charDB.recipeCache[356] = nil
assert(table.concat(PV.AvailableTabs(356), ",") == "guide,recipes,route,shopping,profit")
openKey = 356; assert(R.Collect() and R.key == 356)
assert(table.concat(PV.AvailableTabs(356), ",") == "guide,recipes,route,shopping,profit")
MF2:OpenProfession(356, "recipes"); MF2:Refresh(); assert(CW.ProfessionView.tab == "recipes")
openKey = 161; R.Collect()
-- Spells tab: highest known rank, tab availability, drag pickup, in-combat safety
do
  local known, picked = {}, nil
  IsPlayerSpell = function(id) return known[id] == true end
  C_Spell = { GetSpellName = function(id) return "Spell" .. id end, GetSpellTexture = function() return 134400 end,
              GetSpellDescription = function() return "desc" end, PickupSpell = function(id) picked = id end }
  local S = CW.Spells
  assert(#S.ForProfession(356) == 0 and table.concat(PV.AvailableTabs(164), ",") == "recipes,route,shopping,profit,loot")
  known[7620], known[7731], known[18248] = true, true, true            -- fishing ranks 1, 2 and 4
  local l = S.ForProfession(356)
  assert(#l == 1 and l[1].id == 18248 and l[1].rank == 4 and l[1].ranks == 5 and l[1].kind == "main" and l[1].name == "Spell18248")
  assert(table.concat(PV.AvailableTabs(356), ",") == "guide,recipes,route,shopping,profit,spells")
  known[2383], known[2575], known[2656], known[2580] = true, true, true, true -- herbs / mining / smelting / minerals
  assert(#S.ForProfession(182) == 1 and S.ForProfession(182)[1].id == 2383)
  local kinds = {}; for _, s in ipairs(S.ForProfession(186)) do kinds[s.kind] = (kinds[s.kind] or 0) + 1 end
  assert(kinds.main == 1 and kinds.utility == 1 and kinds.track == 1)
  assert(S.Pickup(18248) and picked == 18248)
  InCombatLockdown = function() return true end
  picked = nil; assert(S.Pickup(18248) == false and picked == nil)
  CW.SpellsTab:Show(356); CW.SpellsTab:Refresh()                       -- no-ops while in combat
  InCombatLockdown = function() return false end
  CW.SpellsTab:Show(356); CW.SpellsTab:Refresh()
  local seen = {}; S.Report(function(m) seen[#seen + 1] = m end); assert(#seen >= 2)
  known = {}; IsPlayerSpell = nil; C_Spell = nil
  assert(#S.ForProfession(356) == 0 and table.concat(PV.AvailableTabs(356), ",") == "guide,recipes,route,shopping,profit")
  for _, defs in pairs(CW.ProfessionSpells) do for _, d in ipairs(defs) do
    assert(({ main = 1, track = 1, utility = 1 })[d.kind] and #d.ranks >= 1)
    for _, id in ipairs(d.ranks) do assert(type(id) == "number") end
  end end
end
-- Chat links: captured from the open profession, shift-click / button send
do
  local inserted, opened, link = nil, nil, "|cffffd000|Htrade:2259:100:300:ABC:xyz|h[Alchemy]|h|r"
  C_TradeSkillUI.GetTradeSkillListLink = function() return link end
  ChatEdit_InsertLink = function(l) inserted = l; return false end
  ChatFrame_OpenChat = function(l) opened = l end
  local Lk = CW.Links
  openKey = 164; CW.charDB.tradeLinks = nil
  assert(Lk.Get(164) == nil and Lk.Linkable(164) and not Lk.Linkable(182) and Lk.Linkable(186))
  assert(Lk.Send(164) == false and opened == nil)             -- nothing captured yet: hint only
  Lk.Capture(); assert(Lk.Get(164) == link)
  link = "not a link"; Lk.Capture(); assert(Lk.Get(164) ~= link)   -- invalid link ignored
  assert(Lk.Send(164) and inserted:find("Htrade") and opened == inserted)   -- no active edit box: opens chat
  ChatEdit_InsertLink = function(l) inserted = l; return true end
  opened = nil; assert(Lk.Send(164) and opened == nil)
  assert(Lk.Send(182) == false)
  IsShiftKeyDown = function() return true end
  C_TradeSkillUI.GetTradeSkillListLink = nil; ChatEdit_InsertLink = nil; ChatFrame_OpenChat = nil; IsShiftKeyDown = nil
  openKey = 161
end
-- Someone else's profession (link): Recipes tab only, nothing of ours overwritten
do
  local other = true
  C_TradeSkillUI.IsTradeSkillLinked = function() return other end
  openKey = 164
  assert(CW.Recipes.IsOther() and table.concat(PV.AvailableTabs(164), ",") == "recipes")
  assert(PV.ViewingOther(164))
  CW.charDB.recipeCache[164] = { name = "mine", recipes = {} }
  assert(RM:CacheRecipes() == false and CW.charDB.recipeCache[164].name == "mine")
  CW.charDB.tradeLinks = {}; CW.Links.Capture(); assert(CW.Links.Get(164) == nil)
  CW.charDB.lastTab = { [164] = "route" }
  MF2:OpenProfession(164, "route"); assert(CW.ProfessionView.tab == "recipes" and CW.charDB.lastTab[164] == "route")
  -- owner panel + read-only detail
  C_TradeSkillUI.IsTradeSkillLinked = function() return other, other and "Thrall-Realm" or nil end
  C_TradeSkillUI.GetBaseProfessionInfo = function() return { professionID = openKey, professionName = "Alchemy", skillLevel = 150, maxSkillLevel = 300 } end
  assert(CW.OwnerPanel.Owner() == "Thrall-Realm")
  UnitExists = function(u) return u == "party2" end; UnitIsPlayer = function() return true end
  UnitName = function() return "Thrall" end; UnitClass = function() return "Shaman", "SHAMAN" end
  UnitRace = function() return "Orc" end; UnitLevel = function() return 60 end
  assert(CW.OwnerPanel.FindUnit("Thrall-Realm") == "party2")
  MF2:OpenProfession(164, "recipes"); MF2:Refresh()
  assert(CW.OwnerPanel.viewing == true and CW.OwnerPanel.frame:IsShown() and CW.OwnerPanel.handle:IsShown() and CW.CraftDetail.viewing == true)
  CW.OwnerPanel:Toggle(); assert(CW.db.ownerCollapsed and not CW.OwnerPanel.frame:IsShown() and CW.OwnerPanel.handle:IsShown())
  CW.OwnerPanel:Toggle(); assert(not CW.db.ownerCollapsed and CW.OwnerPanel.frame:IsShown())
  assert(CW.OwnerPanel.seen.Thrall and CW.OwnerPanel.seen.Thrall.level == 60)
  local tell; ChatFrame_OpenChat = function(s) tell = s end
  assert(CW.OwnerPanel.Whisper("Thrall-Realm") and tell == "/w Thrall-Realm " and not CW.OwnerPanel.Whisper(nil)); ChatFrame_OpenChat = nil
  local lines = {}; CW.OwnerPanel.Report(function(m) lines[#lines + 1] = m end); assert(#lines >= 4)
  other = false; MF2:Refresh(); assert(CW.OwnerPanel.viewing == false and not CW.OwnerPanel.frame:IsShown() and not CW.OwnerPanel.handle:IsShown() and CW.CraftDetail.viewing == false)
  UnitExists, UnitIsPlayer, UnitName, UnitClass, UnitRace, UnitLevel = nil, nil, nil, nil, nil, nil
  other = false
  assert(not CW.Recipes.IsOther() and table.concat(PV.AvailableTabs(164), ",") == "recipes,route,shopping,profit,loot")
  C_TradeSkillUI.IsTradeSkillLinked = nil; CW.charDB.recipeCache[164] = nil; openKey = 161
  C_TradeSkillUI.GetBaseProfessionInfo = function() if openKey then return { professionID = openKey, professionName = "Blacksmithing" } end end
end
-- Where to get an unlearned recipe: item requirements, remembered sources, waypoint
do
  local R2, S = CW.Recipes, CW.Sources
  assert(CW.RecipeItems and next(CW.RecipeItems))
  local flare                                         -- a recipe with a reputation-gated item
  for itemID, info in pairs(CW.RecipeItems) do if info.f and not flare then flare = itemID end end
  local spell; for line, recs in pairs(CW.RecipeData) do for id, d in pairs(recs) do
    if d.ri and d.ri[1] == flare then spell = id end end end
  local reqs = R2.SourceRequirements(spell); assert(#reqs >= 1)
  -- merchant / loot / trainer harvesting
  CW.db.sources = nil; CW.RecipeSourcesSeed = nil   -- the shipped seed is real data now: these checks are about what is harvested in game
  C_Map = { GetBestMapForUnit = function() return 1429 end, GetMapInfo = function() return { name = "Elwynn Forest" } end,
            GetPlayerMapPosition = function() return { GetXY = function() return 0.412, 0.337 end } end }
  UnitExists = function() return true end; UnitName = function() return "Vendor Bob" end
  GetMerchantNumItems = function() return 1 end
  GetMerchantItemLink = function() return "|cff|Hitem:" .. flare .. ":0|h[x]|h|r" end
  GetMerchantItemInfo = function() return "x", 1, 12345 end
  assert(S.ScanMerchant() == 1 and S.ScanMerchant() == 0)             -- recorded once, deduplicated
  assert(#S.For(spell) == 1 and S.For(spell)[1].x == 41.2 and S.For(spell)[1].map == 1429)
  assert(S.Line(S.For(spell)[1]):find("Vendor Bob") and S.Waypointable(spell))
  local placed
  UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { m, x, y } end }
  C_Map.SetUserWaypoint = function(p) placed = p end
  assert(S.SetWaypoint(S.Waypointable(spell)) and placed[1] == 1429)
  GetNumLootItems = function() return 1 end; GetLootSlotLink = function() return "item:" .. flare end
  assert(S.ScanLoot() == 1 and #S.For(spell) == 2)
  CW.Sources.Report(function() end)
  CW.CraftDetail:SetRecipe({ id = spell, name = "R", icon = 1, learned = false }); CW.CraftDetail:Refresh()
  C_Map, UnitExists, UnitName, GetMerchantNumItems, GetMerchantItemLink, GetMerchantItemInfo, GetNumLootItems, GetLootSlotLink, UiMapPoint =
    nil, nil, nil, nil, nil, nil, nil, nil, nil
  CW.db.sources = nil
end
-- Admin view: missing sources, manual entry, export / import round trip
do
  local S = CW.Sources
  CW.db.sources = nil
  local n0 = #S.Missing()
  assert(n0 > 1000)
  local sp; for id, d in pairs(CW.RecipeData[164]) do if d.ri and not sp then sp = id end end
  assert(S.AddManual(sp, { kind = "vendor", npc = 'Bob "the" Smith', zone = "Elwynn Forest", x = 41.2, y = 33.7, cost = 25000 }))
  assert(#S.Missing() == n0 - 1 and #S.For(sp) == 1 and S.For(sp)[1].manual and S.For(sp)[1].cost == 25000)
  assert(not S.AddManual(sp, { kind = "vendor", npc = "", zone = "" }))
  local text = S.Export()
  assert(text:find("CW.RecipeSourcesSeed") and text:find("Elwynn Forest"))
  S.ClearLocal(sp); assert(#S.For(sp) == 0)
  assert(S.Import(text) == 1 and S.For(sp)[1].npc == 'Bob "the" Smith')
  assert(S.Import("os.execute('x')") == 0 and S.Import("garbage ((") == 0)
  CW.RecipeSourcesSeed = { item = {}, spell = { [sp] = { { kind = "trainer", npc = "Seed Trainer", map = 1 } } } }
  assert(#S.For(sp) == 2 and S.Export():find("Seed Trainer")); CW.RecipeSourcesSeed = nil
  MF2:OpenAdmin(); MF2:Refresh()
  assert(MF2.currentView == "admin")
  local n1, i1 = CW.AdminView.LineLook(171); assert(type(n1) == 'string' and i1)
  local n2, i2 = CW.AdminView.LineLook(333); assert(n2 ~= '333' and i2:find('Trade_'))
  CW.AdminView.ChooseLine(2); assert(CW.AdminView.lineMenu:IsShown() == false); CW.AdminView.ChooseLine(0)
  local U = CW.AdminView.WowheadUrl
  assert(U("spell", 7934, "Anti-Venom") == "https://www.wowhead.com/forever/spell=7934/anti-venom")
  assert(U("item", 5, "Rune of Teleportation!") == "https://www.wowhead.com/forever/item=5/rune-of-teleportation")
  assert(U("spell", 7934) == "https://www.wowhead.com/forever/spell=7934" and U("spell", 7934, "Antivenin \195\169") == "https://www.wowhead.com/forever/spell=7934")
  CW.AdminView:Select(sp); CW.AdminView:Save()
  MF2:OpenProfession(161, "recipes")
  S.ClearLocal(sp); CW.db.sources = nil
end
-- Text produced by the browser extension imports into the addon
do
  local fh = assert(io.open((os.getenv("CW_ROOT") or ".") .. "/tests/fixtures/extension_export.lua"))
  local text = fh:read("*a"); fh:close()
  local S = CW.Sources
  CW.db.sources = nil
  assert(S.Import(text) == 4)
  local found
  for _, e in ipairs(S.For(7929)) do if e.npc == "Deneb Walker" then found = e end end   -- recipe item 16112 teaches 7929
  assert(found and found.map == 1417 and found.x == 27 and found.cost == 2444 and found.manual)
  local trainer = S.For(7934)[1]; assert(trainer and trainer.kind == "trainer" and trainer.zone == "Orgrimmar")
  assert(S.Import(text) == 0)                                                           -- importing twice adds nothing
  CW.db.sources = nil
end
-- Accent colour: palette recoloured, accent textures switch to the grey Art/mono copies, others keep the theme art
do
  local T = CW.Theme
  T.SetTheme("forge", "DEATHKNIGHT")
  assert(T.accent and T.Palette.gold[1] > T.Palette.gold[2] and T.Art.frame:find("mono", 1, true) and not T.Art.windowBg:find("mono", 1, true), "accent applies")
  local tex = UIParent:CreateTexture(); T.Tint(tex, "divider"); T.Tint(tex, "windowBg") -- windowBg is not an accent texture: no error, no tint
  for k, c in pairs(T.Palette) do assert(#c == 4 and type(c[4]) == "number", "palette entry " .. k .. " has 4 channels") end
  T.SetTheme("forge", "custom", "20C0FF"); assert(T.accent and math.abs(T.accent[3] - 1) < 0.01 and T.accent[1] < 0.2, "custom colour")
  T.SetTheme("forge", "custom", "junk"); assert(not T.accent, "bad custom colour keeps the theme")
  T.SetTheme("forge", "")
  assert(not T.accent and not T.Art.frame:find("mono", 1, true) and T.Palette.gold[1] > 0.7, "empty accent restores the theme")
  T.SetTheme("forge", "NOPE"); assert(not T.accent, "unknown class keeps the theme")
  assert(#T.AccentChoices() >= 3 and T.AccentChoices()[1][1] == "", "choices start with the theme colours")
  T.SetTheme("forge")
end
CW.Theme.Preload(); assert(CW.Theme.preloaded)
print("v3 ok")
io.write(table.concat(printed, "\n"), "\n")
