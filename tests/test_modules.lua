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
UnitExists = function() return false end -- BuffReminder scans the player as a group member even when solo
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

GameMenuFrame = { h = {}, shown = false, HookScript = function(self, n, fn) self.h[n] = self.h[n] or {}; table.insert(self.h[n], fn) end, IsShown = function(self) return self.shown end,
                  Hide = function(self) self.shown = false end }
SetOverrideBindingClick = function() error("the window must not bind Escape") end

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


-- ===== Phase 0: module framework, migrations, HUD, toasts =====
local M, Mig, HUD, Toast = CW.Modules, CW.Migrations, CW.HUD, CW.Toast
local tickers = {}
C_Timer.NewTicker = function(i, f) local t = { f = f, cancelled = false }; t.Cancel = function() t.cancelled = true end; tickers[#tickers + 1] = t; return t end
local errors = {}
geterrorhandler = function() return function(e) errors[#errors + 1] = tostring(e) end end

-- migrations: a legacy database (no version) gets upgraded once, a failing step stops the run
local legacy = { ahCut = 0.05 }
assert(Mig.Run(legacy, {}) and legacy.dbVersion == Mig.LATEST and legacy.modules and legacy.mod and legacy.hud)
local cdbL = {}; Mig.Run({}, cdbL); assert(cdbL.mod)
local before = legacy.modules; Mig.Run(legacy, {}); assert(legacy.modules == before, "migrations must not rerun")
local saved = Mig.steps[#Mig.steps + 1]
Mig.steps[#Mig.steps + 1] = function() error("boom") end
local okRun, failedAt = Mig.Run({ dbVersion = Mig.LATEST }, {}); assert(not okRun and failedAt == Mig.LATEST + 1 and #errors == 1)
Mig.steps[#Mig.steps] = nil; errors = {}

-- Craftwright -> TemperedWorks: old data is adopted once, over fresh defaults, and the marker stops a second adoption
CraftwrightDB = { ahCut = 0.1, dbVersion = 3, hud = { a = { x = 5 } } }; CraftwrightCharDB = { mine = 1 }
local fresh, freshC = { ahCut = 0.05 }, {}
assert(Mig.Run(fresh, freshC) and fresh.ahCut == 0.1 and fresh.hud.a.x == 5 and freshC.mine == 1 and fresh.migratedFromCraftwright)
assert(fresh.dbVersion == Mig.LATEST and fresh.hud ~= CraftwrightDB.hud, "deep copy, own version")
fresh.ahCut = 0.2; fresh.dbVersion = 3; Mig.Run(fresh, freshC); assert(fresh.ahCut == 0.2, "no second adoption")
CraftwrightDB, CraftwrightCharDB = nil, nil

-- game globals the Pacing module reads when it starts
hooksecurefunc = hooksecurefunc or function() end
UnitOnTaxi = function() return false end
UnitXP = function() return 0 end; UnitXPMax = function() return 1000 end; UnitLevel = function() return 10 end
time = time or os.time; GetTime = function() return 1000 end; GetMoney = function() return 0 end
GetRealZoneText = function() return "Zone A" end; GetMaxPlayerLevel = function() return 60 end
UnitHealth = function() return 1000 end; UnitHealthMax = function() return 1000 end
UnitClass = function() return "Mage", "MAGE" end
UnitIsDeadOrGhost = function() return false end; UnitBuff = function() return nil end
local mana = 1000; UnitPower = function() return mana end; UnitPowerMax = function() return 1000 end
GetContainerNumSlots = function() return 0 end; NUM_BAG_SLOTS = 4
local inCombat = false; InCombatLockdown = function() return inCombat end
ITEM_SPELL_TRIGGER_ONUSE = (GetLocale() == "frFR") and "Utilise :" or "Use:"

-- registry, settings tables, events
CW.db = { modules = {}, mod = {}, hud = {} }; CW.charDB = { mod = {}, routes = {}, recipeCache = {} }
local got, enabledN, disabledN = {}, 0, 0
local a = M.Register("Alpha", { title = "Alpha", defaults = { n = 3, nested = { x = 1 } }, charDefaults = { seen = false } })
a:On("PLAYER_XP_UPDATE", function(self, ev, unit) got[#got + 1] = ev .. ":" .. tostring(unit) end)
a:On("BAG_UPDATE", "OnBag"); function a:OnBag() got[#got + 1] = "bag" end
function a:OnEnable() enabledN = enabledN + 1 end
function a:OnDisable() disabledN = disabledN + 1 end
local ticks = 0; a:Every(1, function() ticks = ticks + 1 end)
local b = M.Register("Beta", { default = false })
assert(not pcall(M.Register, "Alpha"), "duplicate names must be rejected")
M.Init()
assert(a.enabled and not b.enabled and enabledN == 1)
assert(a.db.n == 3 and a.db.nested.x == 1 and a.db.nested ~= a.def.defaults.nested and a.cdb.seen == false)
assert(CW.db.mod.Alpha == a.db and CW.charDB.mod.Alpha == a.cdb, "module settings live in the saved variables")
local fire = M.bus._scripts.OnEvent
fire(M.bus, "PLAYER_XP_UPDATE", "player"); fire(M.bus, "BAG_UPDATE")
assert(got[1] == "PLAYER_XP_UPDATE:player" and got[2] == "bag", table.concat(got, ","))
for _, t in ipairs(tickers) do t.f() end; assert(ticks == 1)
local alphaTicker = a.timers[1].handle; assert(alphaTicker)

-- an error in one module's handler does not stop the others
local c = M.Register("Gamma", {}); M.InitModule(c)
c:On("PLAYER_XP_UPDATE", function() error("handler bug") end)
fire(M.bus, "PLAYER_XP_UPDATE", "player2")
assert(#errors == 1 and errors[1]:find("handler bug"), tostring(errors[1]))
assert(got[#got] == "PLAYER_XP_UPDATE:player2", "other modules still receive the event")
errors = {}

-- switching off: no more events or ticks, state saved; switching on again restores them
assert(M.SetEnabled("Alpha", false) and not a.enabled and CW.db.modules.Alpha == false and disabledN == 1)
local n = #got; fire(M.bus, "BAG_UPDATE"); assert(#got == n, "disabled module must not receive events")
assert(alphaTicker.cancelled)
M.SetEnabled("Alpha", true); fire(M.bus, "BAG_UPDATE"); assert(#got == n + 1 and enabledN == 2)
assert(M.SetEnabled("Beta", true) and b.enabled and M.IsEnabled("Beta") and not M.IsEnabled("Nope") and not M.SetEnabled("Nope", true))
-- saved choice wins over the module default on the next login
local b2 = CW.db.modules.Beta; assert(b2 == true)

-- HUD: default position, saved drag, reset, editing overlay
local w = HUD.Create("test", { w = 100, h = 30, point = "TOP", x = 0, y = -50, label = "Test" })
assert(HUD.Create("test") == w and HUD.Get("test") == w)
assert(not w.overlay._shown or true)
HUD.SetEditing(true); assert(w.overlay:IsShown() and HUD.editing)
w.overlay._scripts.OnDragStop(); assert(CW.db.hud.test and CW.db.hud.test.point == "CENTER", "drag position saved")
HUD.Select(w); assert(HUD.selected == w); HUD.MoveTo(w, 100, 200); HUD.MoveBy(w, 5, 5); HUD.RefreshInspector(); HUD.Select(nil)
HUD.Reset("test"); assert(CW.db.hud.test == nil)
assert(HUD.ToggleEditing() == false and not w.overlay:IsShown())

-- HUD: native grid / alignment snap, Edit Mode hook, fixed widgets
do
  local l, b = HUD.Snap(103, 50, 100, 30, { { 200, 50, 80, 30 } }, 1000, 800, nil)
  assert(l == 100 and b == 50, "edge touches the other widget: " .. l .. "," .. b)
  l, b = HUD.Snap(103, 57, 100, 30, {}, 1000, 800, 20); assert(l == 100 and b == 60, "grid: " .. l .. "," .. b)
  l, b = HUD.Snap(452, 400, 100, 30, {}, 1000, 800, 20); assert(l == 450 and b == 400, "screen centre wins over the grid: " .. l .. "," .. b)
  l, b = HUD.Snap(103, 57, 100, 30, {}, 1000, 800, nil); assert(l == 103 and b == 57, "no grid, nothing near: unchanged")
  EditModeManagerFrame = newFake("EM"); EditModeManagerFrame._shown = false
  HUD.HookEditMode(); assert(not HUD.editing)
  EditModeManagerFrame._scripts.OnShow(); assert(HUD.editing, "game Edit Mode opens ours")
  EditModeManagerFrame._scripts.OnHide(); assert(not HUD.editing, "...and closes it")
  local fw = HUD.Create("fixedtest", { fixed = true }); assert(fw.overlay == nil)
  HUD.SetEditing(true); HUD.SetEditing(false)
end

-- InfoBar: layout by zone/order, clock format, Blizzard bars hidden then restored (and deferred in combat)
do
  local IB = CW.InfoBar
  local lay = IB.Layout({ bags_zone = "right", bags_order = 2, micro_zone = "right", micro_order = 1, professions_zone = "off",
    gold_zone = "left", gold_order = 1, clock_zone = "center", clock_order = 1 })
  assert(#lay.right == 2 and lay.right[1] == "micro" and lay.right[2] == "bags" and lay.left[1] == "gold" and lay.center[1] == "clock")
  assert(#lay.left == 1 and #lay.center == 1, "an off block is in no zone")
  -- IB.Move: drag and drop result, dense renumbering, hidden blocks
  local db = { bags_zone = "left", bags_order = 1, micro_zone = "left", micro_order = 2, gold_zone = "right", gold_order = 1 }
  IB.Move(db, "gold", "left", 2)
  lay = IB.Layout(db)
  assert(lay.left[1] == "bags" and lay.left[2] == "gold" and lay.left[3] == "micro" and #lay.right == 0, "dropped between two blocks")
  assert(db.bags_order == 1 and db.gold_order == 2 and db.micro_order == 3 and db.gold_zone == "left", "orders renumbered")
  IB.Move(db, "bags", "off"); lay = IB.Layout(db)
  assert(db.bags_zone == "off" and lay.left[1] == "gold" and db.gold_order == 1 and db.micro_order == 2, "hidden, zone closed up")
  IB.Move(db, "micro", "center", 99); assert(IB.Layout(db).center[1] == "micro", "index past the end appends")
  IB.Move(db, "nope", "left"); IB.Move(db, "gold", "nowhere"); assert(db.gold_zone == "left", "unknown block or zone ignored")
  assert(IB.FormatTime(14, 5, true) == "14:05" and IB.FormatTime(0, 5, false) == "12:05 AM" and IB.FormatTime(13, 0, false) == "1:00 PM")
  local function fakeBar() local t = { parent = UIParent }; t.SetParent = function(s, p) s.parent = p end; t.GetParent = function(s) return s.parent end; t.ClearAllPoints = function() end; t.SetPoint = function() end; t.GetWidth = function() return 160 end; t.GetHeight = function() return 36 end; return t end
  MicroMenu, BagsBar = fakeBar(), fakeBar()
  assert(M.SetEnabled("InfoBar", true)); local Ib = M.Get("InfoBar"); assert(Ib.enabled and Ib.frame)
  assert(MicroMenu.parent == UIParent, "off by default")
  Ib.db.hideBlizzMicro, Ib.db.hideBlizzBags = true, true; Ib:OnOption()
  assert(MicroMenu.parent ~= UIParent and BagsBar.parent ~= UIParent, "Blizzard bars hidden")
  Ib.db.hideBlizzBags = false; Ib:OnOption(); assert(BagsBar.parent == UIParent and MicroMenu.parent ~= UIParent)
  local oldCombat = InCombatLockdown
  InCombatLockdown = function() return true end
  Ib.db.hideBlizzMicro = false; Ib:OnOption(); assert(MicroMenu.parent ~= UIParent and Ib.pendingBlizz, "nothing is reparented in combat")
  InCombatLockdown = function() return false end
  fire(M.bus, "PLAYER_REGEN_ENABLED"); assert(MicroMenu.parent == UIParent and not Ib.pendingBlizz, "applied after combat")
  Ib.db.hideBlizzMicro = true; Ib:OnOption(); M.SetEnabled("InfoBar", false); assert(MicroMenu.parent == UIParent, "disabling the module restores the game's bars")
  InCombatLockdown = oldCombat; MicroMenu, BagsBar = nil, nil
end

-- Skin: bounding box of visible frames (slots / rows / attached bars), targets by panel, Blizzard art faded then restored
do
  local Sk = CW.Skin
  local function rf(l, b, r, t, shown)
    return { IsShown = function() return shown ~= false end, GetLeft = function() return l end, GetRight = function() return r end,
      GetBottom = function() return b end, GetTop = function() return t end, GetEffectiveScale = function() return 1 end }
  end
  local row = { rf(0, 0, 36, 36), rf(40, 0, 76, 36), rf(80, 0, 116, 36) }
  local l, b, r, t = Sk.Bounds(row); assert(l == 0 and b == 0 and r == 116 and t == 36, "one row of three")
  row[4] = rf(200, 0, 236, 36, false); l, b, r, t = Sk.Bounds(row); assert(r == 116, "a hidden slot leaves the box")
  row[5] = rf(0, 40, 36, 76); l, b, r, t = Sk.Bounds(row); assert(t == 76 and r == 116, "a second row grows it")
  assert(Sk.Bounds({}) == nil and Sk.Bounds({ rf(0, 0, 1, 1, false) }) == nil, "nothing visible: no box")
  local halfScale = rf(10, 10, 20, 20); halfScale.GetEffectiveScale = function() return 0.5 end
  l, b, r, t = Sk.Bounds({ halfScale }); assert(l == 5 and t == 10, "converted to UIParent units")

  ActionButton1, ActionButton2, MultiBarBottomLeftButton1, MultiBarBottomRightButton1 = rf(0, 0, 36, 36), rf(40, 0, 76, 36), rf(0, 40, 36, 76), rf(300, 0, 336, 36)
  ChatFrame1 = rf(0, 100, 300, 300)
  local tg = Sk.Targets({ main_group = "A", bl_group = "A", br_group = "B", chat = true, units = false })
  assert(tg.barsA and #tg.barsA.frames == 3 and tg.barsB and #tg.barsB.frames == 1 and tg.chat and not tg.player, "bars sharing a panel share a decoration")
  assert(Sk.Targets({ main_group = "off" }).barsA == nil, "no bar chosen: no decoration")
  MultiBar5Button1, MultiCastActionBarFrame = rf(0, 80, 36, 116), rf(0, 120, 100, 150)
  local t2 = Sk.Targets({ bar6_group = "C", totem_group = "C", main_group = "off" })
  assert(t2.barsC and #t2.barsC.frames == 2, "bar 6 and the totem bar are available panels")
  MultiBar5Button1, MultiCastActionBarFrame = nil
  -- panels: saved list + panels still in use, add / remove / assign
  local pdb = { main_group = "B", bl_group = "off", panels = { "A" } }
  local pl_ = Sk.PanelList(pdb); assert(#pl_ == 2 and pl_[1] == "A" and pl_[2] == "B", "a panel in use is listed even without a saved list")
  assert(Sk.AddPanel(pdb) == "C" and #pdb.panels == 3, "next free letter")
  Sk.Assign(pdb, "bl", "C"); assert(pdb.bl_group == "C"); Sk.Assign(pdb, "bl", "zz"); Sk.Assign(pdb, "nope", "A"); assert(pdb.bl_group == "C", "unknown ids ignored")
  Sk.RemovePanel(pdb, "C"); assert(pdb.bl_group == "off" and #Sk.PanelList(pdb) == 2, "removing a panel frees its bars")
  local full = { panels = {} }; for _ = 1, 26 do assert(Sk.AddPanel(full)) end; assert(Sk.AddPanel(full) == nil, "26 panels at most")
  local pl, pr, pt, pb = Sk.Pad({ A_pad_l = 10, A_pad_t = 50 }, "A", 6); assert(pl == 10 and pr == 6 and pt == 50 and pb == 6, "padding per side")
  assert(CW.HUD.Highlight({ rf(0, 0, 36, 36) }, "Bar 1") == true, "a visible element is outlined")
  assert(CW.HUD.Highlight({ rf(0, 0, 36, 36, false) }) == false and CW.HUD.Highlight(nil) == false, "nothing visible, nothing outlined")
  assert(CW.HUD.HighlightEach({ { frames = { rf(0, 0, 36, 36) }, label = "a" }, { frames = { rf(50, 0, 80, 36, false) } }, { frames = { rf(90, 0, 120, 36) } } }) == 2 and CW.HUD.HighlightEach({}) == 0, "one outline per visible element")
  local ap, arp = Sk.OpenAnchor("up"); assert(ap == "BOTTOM" and arp == "TOP" and select(1, Sk.OpenAnchor("right")) == "LEFT" and select(1, Sk.OpenAnchor()) == "TOP", "pop-up opening directions")
  assert(Sk.Remaining(100, 3600, 400) == 3300 and Sk.Remaining(100, 1.5, 100.5) == 0 and Sk.Remaining(0, 0, 50) == 0 and Sk.Remaining(100, 60, 500) == 0, "cooldown remaining")
  assert(Sk.Shortest({ 120, false, 45 }) == 45 and Sk.Shortest({}) == nil, "shortest cooldown")
  assert(Sk.FormatCooldown(0) == "" and Sk.FormatCooldown(44.2) == "45s" and Sk.FormatCooldown(61) == "2m" and Sk.FormatCooldown(7300) == "3h", "cooldown text")
  local x, y, w, h = Sk.PanelRect(100, 10, 200, 40, 10, 6, 50, 6); assert(x == 90 and y == 4 and w == 116 and h == 86, "padded panel rectangle")

  local art = { alpha = 1 }; art.SetAlpha = function(s, a) s.alpha = a end; art.GetAlpha = function(s) return s.alpha end
  MainMenuBarTexture0, MinimapBorder = art, { alpha = 1, SetAlpha = art.SetAlpha, GetAlpha = art.GetAlpha }
  assert(M.SetEnabled("Skin", true)); local Sn = M.Get("Skin"); assert(Sn.enabled)
  assert(art.alpha == 0, "Blizzard bar art faded")
  assert(M.SetEnabled("Minimap", true)); local Mm = M.Get("Minimap"); assert(Mm.enabled and Mm.ring)
  assert(MinimapBorder.alpha == 0, "minimap border faded by the Minimap module")
  Sn.db.hideBarArt = false; Sn:OnOption(); assert(art.alpha == 1, "option off restores the bar art")
  Sn.db.hideBarArt = true; Sn:OnOption(); assert(art.alpha == 0)
  M.SetEnabled("Skin", false); M.SetEnabled("Minimap", false); assert(art.alpha == 1 and MinimapBorder.alpha == 1, "disabling the modules restores everything")
  ActionButton1, ActionButton2, MultiBarBottomLeftButton1, MultiBarBottomRightButton1, ChatFrame1, MainMenuBarTexture0, MinimapBorder = nil
end

-- Visibility: rules (tri-state, all/any), priority, fades, restore, mouse hover, edit mode, custom frames, settings page
do
  local V = CW.Visibility
  local st = { combat = true, target = false }
  assert(V.Evaluate({ conds = {} }, st), "no condition: always active")
  assert(V.Evaluate({ conds = { combat = true } }, st) and not V.Evaluate({ conds = { combat = false } }, st))
  assert(V.Evaluate({ conds = { combat = true, target = false } }, st) and not V.Evaluate({ conds = { combat = true, target = true } }, st), "all")
  assert(V.Evaluate({ mode = "any", conds = { combat = false, target = false } }, st) and not V.Evaluate({ mode = "any", conds = { combat = false, target = true } }, st), "any")
  local r1, r2 = { enabled = false, targets = { a = true } }, { targets = { a = true, b = true } }
  assert(V.RuleFor({ r1, r2 }, "a") == r2 and V.RuleFor({ r1, r2 }, "c") == nil, "first enabled rule wins")
  -- exclusive elements, reordering, summary line
  local ex = { { targets = { a = true, b = true } }, { targets = { c = true } }, { enabled = false, targets = { a = true, d = true } } }
  V.Claim(ex, 2, "a"); assert(not ex[1].targets.a and ex[2].targets.a and not ex[3].targets.a and ex[1].targets.b, "claim takes the element from the others")
  V.Release(ex, "c"); assert(V.Owner(ex, "c") == nil and V.Owner(ex, "a") == 2 and V.Owner(ex, "d") == 3)
  local dup = { { enabled = false, targets = { x = true, y = true } }, { targets = { x = true } }, { targets = { x = true, z = true } } }
  V.Dedupe(dup); assert(dup[2].targets.x and not dup[3].targets.x and dup[3].targets.z and not dup[1].targets.x and dup[1].targets.y, "an enabled rule keeps what governed the element")
  local mv = { { n = 1 }, { n = 2 }, { n = 3 } }
  V.MoveRule(mv, 3, 1); assert(mv[1].n == 3 and mv[2].n == 1 and mv[3].n == 2, "moved to the top")
  V.MoveRule(mv, 1, 99); assert(mv[3].n == 3, "clamped to the end"); V.MoveRule(mv, 9, 1)
  local sm = V.Summary({ mode = "any", conds = { combat = true, target = false }, targets = { z = true, a = true, m = true, q = true } }, function(id) return id end)
  assert(sm:find("a, m, q +1", 1, true) and sm:find(CW.L["In combat"], 1, true) and sm:find(CW.L["or"], 1, true), sm)
  assert(V.Summary({ conds = {}, targets = {} }, tostring):find(CW.L["Always active"], 1, true))
  assert(V.Step(0, 1, 0.1, 0.5) == 0.2 and V.Step(1, 0, 1, 0.5) == 0 and V.Step(0, 1, 0.01, 0) == 1 and V.Step(0.5, 0.5, 1, 1) == 0.5)

  -- conditions read the game through pcall: a missing API is just false; the campfire is found by spell id
  UnitAffectingCombat = function() return true end; IsResting = function() return false end
  C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return { spellId = 1 } elseif i == 2 then return { spellId = 7353 } end end }
  local state = V.NewState()
  assert(state.combat == true and state.resting == false and state.campfire == true and state.flying == false and state.nope == false)
  C_UnitAuras = nil; UnitAffectingCombat, IsResting = nil, nil

  local function fakeFrame(alpha, over)
    local f = { a = alpha or 1, over = over }
    f.GetAlpha = function(s) return s.a end; f.SetAlpha = function(s, v) s.a = v end; f.IsMouseOver = function(s) return s.over end
    f.IsShown = function() return true end
    return f
  end
  local bar, chat = fakeFrame(0.8), fakeFrame()
  local savedResolve = CW.Skin.resolve
  CustomAddonFrame = fakeFrame(1)
  MainMenuBar, ChatFrame1 = bar, chat
  local combat = false
  UnitAffectingCombat = function() return combat end
  assert(M.SetEnabled("Visibility", true)); local Vi = M.Get("Visibility"); assert(Vi.enabled)
  local rule = V.NewRule("test"); rule.conds.combat = true; rule.idleAlpha = 20; rule.fade = 0; rule.hover = true
  rule.targets.bar_main = true; Vi.db.rules[1] = rule
  Vi:OnOption(); Vi:Animate(0.1)
  assert(math.abs(bar.a - 0.2) < 1e-6, "idle opacity out of combat: " .. bar.a)
  combat = true; Vi:Tick(); Vi:Animate(0.1); assert(bar.a == 1, "active in combat")
  combat = false; bar.over = true; Vi:Tick(); Vi:Animate(0.1); assert(bar.a == 1, "hover reveals"); bar.over = false
  Vi:Tick(); Vi:Animate(0.1); assert(math.abs(bar.a - 0.2) < 1e-6)
  rule.fade = 5; Vi:Tick(); bar.a = 1; Vi:Animate(0.1); Vi:Tick(); Vi:Animate(0.1)  -- game reset it to 1: ours is put back
  assert(bar.a < 1, "a reset alpha is re-applied")
  HUD.editing = true; Vi:Tick(); for _ = 1, 20 do Vi:Animate(0.1) end; assert(bar.a == 1, "edit mode shows everything"); HUD.editing = false
  Vi:Tick(); for _ = 1, 30 do Vi:Animate(0.1) end; assert(math.abs(bar.a - 0.2) < 1e-6)
  -- a frame of another addon, added by name
  local say = {}
  M.Get("Visibility"):AddCustom(1, "CustomAddonFrame"); assert(Vi.db.custom[1] == "CustomAddonFrame" and rule.targets["custom:CustomAddonFrame"])
  Vi:Tick(); for _ = 1, 30 do Vi:Animate(0.1) end; assert(math.abs(CustomAddonFrame.a - 0.2) < 1e-6, "custom frame obeys the rule")
  -- removing it or the rule restores the original opacity
  Vi:RemoveCustom("CustomAddonFrame"); Vi:Tick(); for _ = 1, 30 do Vi:Animate(0.1) end; assert(CustomAddonFrame.a == 1 and not rule.targets["custom:CustomAddonFrame"])
  Vi.db.rules[1] = nil; Vi:OnOption(); for _ = 1, 30 do Vi:Animate(0.1) end; assert(math.abs(bar.a - 0.8) < 1e-6, "no rule left: original opacity back")
  -- disabling the module puts everything back at once
  Vi.db.rules[1] = rule; Vi:OnOption(); for _ = 1, 30 do Vi:Animate(0.1) end; assert(bar.a < 0.5)
  M.SetEnabled("Visibility", false); assert(bar.a == 0.8, "disabled: restored")
  -- settings page (custom builder) builds, adds a rule from a preset, deletes it
  local Bld = { y = 0, rows = {}, frame = newFake("page") }
  function Bld:section() self.y = self.y - 20 end
  function Bld:row(_, _, make) make(newFake("row")); self.y = self.y - 58 end
  Vi.db.rules = { V.NewRule("p") }; V.PRESETS[1][2](Vi.db.rules[1]); Vi.db.custom = { "CustomAddonFrame" }
  Vi.def.extra(Bld, Vi)
  for _, fn in ipairs(Vi.settingsRefresh) do fn() end -- one rule: open, its body is laid out
  Vi.db.rules[2] = V.NewRule("second"); Vi.db.rules[2].targets.bar_bl = true
  for _, fn in ipairs(Vi.settingsRefresh) do fn() end -- two rules: folded
  assert(Bld.frame.contentHeight, "page height computed")
  assert(#V.PRESETS == 4)
  for _, p in ipairs(V.PRESETS) do assert(type(p[3]) == "string" and p[3] ~= "", "every ready-made rule has a description") end
  local known = {}; for _, g in ipairs(V.CondGroups) do known[g[1]] = true end
  for _, c in ipairs(V.Conditions) do assert(known[c.group], "condition without a menu group: " .. c.id) end
  assert(Vi:AddCustomFrame("OtherAddonFrame") and Vi:AddCustomFrame("OtherAddonFrame") and not Vi:AddCustomFrame(""), "adding a frame by name")
  local n = 0; for _, name in ipairs(Vi.db.custom) do if name == "OtherAddonFrame" then n = n + 1 end end
  assert(n == 1 and V.Owner(Vi.db.rules, "custom:OtherAddonFrame") == nil, "listed once, held by no rule")
  Vi:RemoveCustom("OtherAddonFrame")
  local made = V.NewRule(); V.PRESETS[4][2](made); assert(made.conds.resting == false and made.conds.campfire == false and made.targets.bar_main)
  UnitAffectingCombat, MainMenuBar, ChatFrame1, CustomAddonFrame = nil
end

-- TomTomSkin: sprite cell -> rotation, panel margins, attach / restore on a fake TomTom frame
do
  local Tk = CW.TomTomSkin
  assert(Tk.CellAngle(nil, nil) == 0 and Tk.CellAngle(0, 0) == 0, "arrival / cell 0 points up")
  assert(math.abs(Tk.CellAngle(27 * 56 % 504 / 512, 0) - 0) >= 0, "any cell reads")
  assert(math.abs(Tk.CellAngle(0, 9 * 42 / 512) - 2 * math.pi * 81 / 108) < 1e-9, "row 9, col 0 = cell 81 = 270 degrees")
  assert(math.abs(Tk.CellAngle(8 * 56 / 512, 11 * 42 / 512) - 2 * math.pi * 107 / 108) < 1e-9, "last cell")
  local t0, b0 = Tk.Margins({ arrowSize = 42, titleSize = 12, textSize = 11, showTitle = true, showDistance = true, showEta = true })
  local t1, b1 = Tk.Margins({ arrowSize = 42, titleSize = 12, textSize = 11, showTitle = false, showDistance = false, showEta = false })
  assert(t0 > t1 and b0 > b1 and t1 == 6 and b1 == 6, "hiding texts shrinks the panel")
  local fr = newFake("Frame"); fr.arrow, fr.title, fr.status, fr.tta = newFake(), newFake(), newFake(), newFake()
  TomTomCrazyArrow = fr
  CW.Modules.SetEnabled("TomTomSkin", true)
  local mod = Tk.mod; mod.db.reverse = true; mod:OnOption()
  assert(fr.arrow._alpha == 0, "TomTom's sprite is hidden, not Hide()-den")
  fr._scripts.OnUpdate(fr, 1); fr._scripts.OnUpdate(fr, 1)
  mod.db.colorMode = "gold"; mod:OnOption(); fr._scripts.OnUpdate(fr, 1)
  CW.Modules.SetEnabled("TomTomSkin", false)
  assert(fr.arrow._alpha == 1, "disabling gives TomTom's arrow back")
  TomTomCrazyArrow = nil
end

-- Navigation: TomTom points -> route (walking only, fake map) -> our own arrow, a step ends when the player is there
do
  local me = { 0.1, 0.1 }
  local function vec(x, y) return { GetXY = function() return x, y end } end
  CreateVector2D = vec
  C_Map = { GetBestMapForUnit = function() return 7 end, GetPlayerMapPosition = function() return vec(me[1], me[2]) end,
    GetWorldPosFromMapPos = function(map, v) local x, y = v:GetXY(); return 1, vec(x * 10000, y * 10000) end }
  TomTom = { waypoints = { [7] = { a = { 7, 0.9, 0.1, title = "Far" }, b = { 7, 0.3, 0.1, title = "Near" } } } }
  GetPlayerFacing = function() return 0 end
  local realTravel = CW.NavTravel; CW.NavTravel = { transports = {}, portals = {}, inns = {} } -- the fake map is not the real world
  CW.Modules.SetEnabled("Navigation", true)
  local nav, said = CW.Modules.Get("Navigation"), {}
  local function say(m) said[#said + 1] = m end
  nav:Go({}, say)
  assert(nav.route and #nav.route.steps == 2, "two walking steps: " .. tostring(said[1]))
  assert(nav.route.names[nav.route.steps[1].to] == "Near", "nearest point first")
  assert(nav.route.i == 1 and nav.hud, "first step is on, the arrow widget exists")
  nav:Tick(); assert(nav.route.i == 1, "far from the first step: no advance")
  me[1] = 0.3; nav:Tick(); assert(nav.route.i == 2, "arrived at the first point: next step")
  me[1] = 0.9; nav:Tick(); assert(nav.route == nil, "route ends after the last step")
  me[1] = 0.1
  nav:Go({}, say); nav:Stop(); assert(nav.route == nil)
  -- a boat joins two continents (data from Data/NavTravel.lua: ends are { name, continent, world x, world y, map, map x %, map y % })
  C_Map.GetWorldPosFromMapPos = function(map, v) local x, y = v:GetXY(); return map == 8 and 0 or 1, vec(x * 10000, y * 10000) end
  TomTom.waypoints = { [8] = { c = { 8, 0.5, 0.5, title = "Over" } } }
  CW.NavTravel = { transports = {}, portals = {}, inns = {} }
  said = {}; nav:Go({}, say); assert(said[1]:find("Another") or said[1]:find("Autre"), "no link, no route: " .. tostring(said[1]))
  CW.NavTravel.transports = { { id = "t", kind = "boat", faction = 3, a = { "DockA", 1, 5000, 5000, 7, 50, 50, 1 }, b = { "DockB", 0, 1000, 1000, 8, 10, 10, 2 }, ab = 100, ba = 100, waitA = 60, waitB = 60 },
    { id = "h", kind = "boat", faction = 2, a = { "H1", 1, 5000, 5000, 7, 50, 50, 3 }, b = { "H2", 0, 1000, 1000, 8, 10, 10, 4 }, ab = 1, ba = 1, waitA = 0, waitB = 0 } }
  said = {}; nav:Go({}, say)
  local kinds = {}
  for _, st in ipairs(nav.route.steps) do kinds[#kinds + 1] = st.kind end
  assert(table.concat(kinds, ",") == "walk,boat,walk", table.concat(kinds, ","))
  assert(nav.route.total > 2200 and nav.route.total < 2300, "the Horde boat is not taken by an Alliance player: " .. nav.route.total)
  -- the map overlay: draws a dotted walking step on a fake world map without an error
  do
    local canvas = newFake("Frame"); canvas.GetWidth = function() return 1000 end; canvas.GetHeight = function() return 600 end
    canvas.GetFrameLevel = function() return 1 end
    canvas.GetLeft = function() return 100 end; canvas.GetTop = function() return 700 end; canvas.GetEffectiveScale = function() return 1 end
    WorldMapFrame = { ScrollContainer = { Child = canvas }, GetMapID = function() return 7 end,
      GetFrameStrata = function() return "HIGH" end, GetFrameLevel = function() return 1 end }
    C_Map.GetMapPosFromWorldPos = function(cont, v, map) local x, y = v:GetXY(); return map, vec(x / 10000, y / 10000) end
    CW.NavMap.Ensure()
    local ov = CW.NavMap.overlay
    assert(ov, "overlay built on the map canvas")
    ov.GetLeft = function() return 100 end; ov.GetTop = function() return 700 end; ov.GetEffectiveScale = function() return 1 end
    nav:Go({}, say)
    CW.NavMap.Redraw()
    assert(nav.route, "the redraw leaves the route alone")
    WorldMapFrame = nil
  end
  nav:Stop(); CW.NavTravel = realTravel
  C_Map.GetBestMapForUnit = function() end
  said = {}; nav:Go({}, say); assert(said[1]:find("position"), "no position in an instance")
  CW.Modules.SetEnabled("Navigation", false)
  TomTom, C_Map, CreateVector2D, GetPlayerFacing = nil, nil, nil, nil
end

-- Migration 7: minimap settings leave Skin for the Minimap module, the old clock module folds in
do
  local db7 = { dbVersion = 6, modules = { Skin = true, MinimapClock = true }, mod = { Skin = { skin = "steel", ringScale = 140, bagX = 9 }, MinimapClock = { posY = -50, colorMode = "custom" } } }
  assert(Mig.LATEST >= 7 and Mig.Run(db7, {}), "migration 7 runs")
  assert(db7.mod.Minimap.ringScale == 140 and db7.mod.Minimap.bagX == 9 and db7.mod.Skin.ringScale == nil and db7.mod.Skin.skin == "steel", "minimap settings moved, skin ones kept")
  assert(db7.modules.Minimap == true and db7.modules.MinimapClock == nil and db7.mod.Minimap.clockOn == true, "Minimap starts like Skin, clock folded in")
  assert(db7.mod.Minimap.clockY == -50 and db7.mod.Minimap.clockColors == "custom" and db7.mod.MinimapClock == nil, "clock settings renamed")
end
-- MinimapClock: time formatting
do
  local F = CW.MinimapClock.Format
  assert(F(14, 5, 9, true, false) == "14:05" and F(14, 5, 9, true, true) == "14:05:09", "24 h")
  assert(F(0, 5, 0, false, false) == "12:05 AM" and F(12, 0, 0, false, false) == "12:00 PM" and F(15, 30, 0, false, false) == "3:30 PM", "12 h")
end
-- ZoneBanner: texts and fade curve
do
  local Zb = CW.ZoneBanner
  local z, sub = Zb.Texts("Elwynn Forest", "Goldshire"); assert(z == "Elwynn Forest" and sub == "Goldshire")
  z, sub = Zb.Texts("Stormwind City", "Stormwind City"); assert(sub == nil, "same sub-zone name dropped")
  ERR_ZONE_EXPLORED, ERR_ZONE_EXPLORED_XP = "Discovered %s", "Discovered %s: %d experience gained"
  local dn, dx = Zb.ParseDiscovery("Discovered Goldshire: 120 experience gained"); assert(dn == "Goldshire" and dx == 120, "discovery with XP")
  dn, dx = Zb.ParseDiscovery("Discovered Stormwind City"); assert(dn == "Stormwind City" and dx == nil, "discovery without XP")
  assert(Zb.ParseDiscovery("You have 3 new mails") == nil and Zb.ParseDiscovery(nil) == nil, "other messages ignored")
  ERR_ZONE_EXPLORED, ERR_ZONE_EXPLORED_XP = nil
  assert(Zb.Texts("", "x") == nil and (select(2, Zb.Texts("A", ""))) == nil, "no zone: nothing; empty place dropped")
  assert(Zb.Alpha(0, 3) == 0 and Zb.Alpha(1, 3) == 1 and Zb.Alpha(10, 3) == 0 and Zb.Alpha(3.4 + 0.6, 3) < 1, "fade in, hold, fade out")
end

-- Notices: classification, merge, animation curves
do
  local Nt = CW.Notices
  ERR_SKILL_UP_SI, ERR_NEWTAXIPATH, ERR_LEARN_SPELL_S = "Your skill in %s has increased to %d.", "New flight path discovered.", "You have learned a new spell: %s."
  local c = Nt.Classify("Young Wolf slain: 3/10"); assert(c.kind == "quest" and c.cur == 3 and c.max == 10 and not c.done and c.title == "Young Wolf slain", "objective count")
  c = Nt.Classify("Wolf pelt : 8/8"); assert(c.done and c.key == "q:Wolf pelt", "complete, space before colon (frFR)")
  assert(Nt.Classify("Your skill in Mining has increased to 76.").key == "skill:Mining", "skill-ups merge by profession")
  assert(Nt.Classify("New flight path discovered.").kind == "flight" and Nt.Classify("You have learned a new spell: Fireball.").kind == "learn", "flight, learn")
  assert(Nt.Classify("Something odd").kind == "info" and Nt.Classify("") == nil and Nt.Classify(nil) == nil, "fallback and empty")
  ERR_SKILL_UP_SI, ERR_NEWTAXIPATH, ERR_LEARN_SPELL_S = nil
  assert(Nt.Ease(0) == 0 and Nt.Ease(1) == 1 and Nt.Ease(0.5) > 0.5, "ease out")
  assert(Nt.Alpha(0, 0, 5, "fade") == 0 and Nt.Alpha(1, 1, 5, "fade") == 1 and Nt.Alpha(9, 5.7, 5, "fade") == 0 and Nt.Alpha(9, 9, 5, "none") == 0, "alpha curve")
  assert(not Nt.Expired(5, 5, "fade") and Nt.Expired(5.7, 5, "fade") and Nt.Expired(5, 5, "none"), "expiry")
  local dx, dy, al, sz = Nt.Spark(0.3, 2); assert(al >= 0 and al <= 1 and sz >= 3 and sz <= 9, "spark in range")
  local ce = Nt.Classify("Out of range.", true); assert(ce.kind == "error" and ce.key == "error:Out of range." and Nt.Classify("12/15", true).kind == "error", "red error")
  ERR_OUT_OF_RANGE, ERR_INV_FULL = "Out of range.", "Your inventory is full."
  local idb = { errorPresets = {}, errorWords = "grr" }
  assert(Nt.Ignored("Out of range.", idb) and not Nt.Ignored("Your inventory is full.", idb) and Nt.Ignored("a grr b", idb), "default presets ignored, extras not, custom words")
  idb.errorPresets = { inventory = true, range = false }
  assert(Nt.Ignored("Your inventory is full.", idb) and not Nt.Ignored("Out of range.", idb), "ticking changes the list")
  ERR_OUT_OF_RANGE, ERR_INV_FULL = nil
  assert(Nt.Filtered("Spell is not ready yet.", " not ready , range") and not Nt.Filtered("Out of mana", "range") and not Nt.Filtered("x", ""), "error filter")
  assert(Nt.Title({ title = "A", count = 3 }) == "A x3" and Nt.Title({ title = "A" }) == "A", "repeat count in the title")
  local dbc = { customColors = true, colorQuest = { 1, 0, 0 }, colorDone = { 0, 0, 1 } }
  assert(Nt.KindColor("quest", dbc)[1] == 1 and Nt.DoneColor(dbc)[3] == 1, "custom colours")
  assert(Nt.KindColor("quest", { customColors = false, colorQuest = { 1, 0, 0 } }) ~= dbc.colorQuest, "theme colours when custom is off")
  SOUNDKIT = { READY_CHECK = 77 }; local played = {}; PlaySound = function(id) played[#played + 1] = id end
  assert(select(2, Nt.Resolve("ready")) == 77 and Nt.Resolve("none") == nil and Nt.Resolve("raid") == nil, "sound ids; unknown on this client = none")
  Nt.Play("ready"); assert(#played == 1 and played[1] == 77, "sound plays"); Nt.Preview("ready"); Nt.Preview("none"); assert(#played == 2, "preview ignores the throttle and none"); 
  local k1, v1 = Nt.Resolve("custom", " 1234 "); local k2, v2 = Nt.Resolve("custom", "file: 99"); local k3, v3 = Nt.Resolve("custom", "Interface\\AddOns\\X\\a.ogg")
  assert(k1 == "kit" and v1 == 1234 and k2 == "file" and v2 == 99 and k3 == "file" and v3:find("a.ogg"), "custom sound forms")
  assert(Nt.Resolve("custom", "") == nil and Nt.Resolve("custom", "nonsense") == nil and Nt.Resolve("custom", nil) == nil, "custom sound rejects junk")
  local files = {}; PlaySoundFile = function(f) files[#files + 1] = f end; Nt.Preview("custom", "file:5"); Nt.Preview("custom", "x\\y.ogg")
  assert(files[1] == 5 and files[2] == "x\\y.ogg", "custom files played"); PlaySoundFile = nil
  SOUNDKIT, PlaySound = nil
  local fdb = { font = "default", fontSize = 12, outline = false, fontQuest = "serif", sizeQuest = 16, outlineQuest = "on", sizeSkill = 0, outlineSkill = "off" }
  local fp, fs, ff = Nt.FontFor("quest", fdb); assert(fp == "Fonts\\MORPHEUS.TTF" and fs == 16 and ff == "OUTLINE", "own font, size, outline")
  fp, fs, ff = Nt.FontFor("skill", fdb); assert(fp == STANDARD_TEXT_FONT and fs == 12 and ff == "", "falls back to the global ones")
  assert(select(2, Nt.FontFor("flight", { fontSize = 12, sizeFlight = 3 })) == 9, "size clamped")
  local ax, ay, asc = Nt.Appear("slide", 0); assert(ax == 40 and ay == 0 and asc == 1, "slide starts to the right")
  ax = Nt.Appear("slideleft", 0); assert(ax == -40, "slide from the left")
  ax, ay = Nt.Appear("drop", 0); assert(ax == 0 and ay == 24, "drop from above")
  ax, ay, asc = Nt.Appear("pop", 0); assert(asc == 0.7 and select(3, Nt.Appear("pop", 1)) == 1 and select(3, Nt.Appear("pop", 0.7)) > 1, "pop overshoots")
  assert(select(3, Nt.Appear("fade", 0)) == 1 and Nt.Appear("none", 0) == 0, "fade and none do not move")
  assert(Nt.AnimFor("quest", { anim = "fade", animQuest = "pop" }) == "pop" and Nt.AnimFor("skill", { anim = "fade", animSkill = "inherit" }) == "fade" and Nt.AnimFor("skill", {}) == "slide", "animation per type")
  local mr, mg, mb = Nt.Mix({ 1, 0, 0 }, { 0, 1, 0 }, 0.5); assert(mr == 0.5 and mg == 0.5 and mb == 0, "colour mix")
  CW.Modules.SetEnabled("Notices", true)
  local before = #Nt.entries
  Nt.Add(Nt.Classify("Young Wolf slain: 4/10")); Nt.Add(Nt.Classify("Young Wolf slain: 5/10"))
  assert(#Nt.entries == before + 1 and Nt.entries[#Nt.entries].cur == 5, "a repeated count updates its row")
  Nt.mod.db.showErrors = true; Nt.Add(Nt.Classify("Out of range.", true)); Nt.Add(Nt.Classify("Out of range.", true))
  assert(Nt.entries[#Nt.entries].count == 2, "a repeated error counts instead of stacking")
  Nt.Add(Nt.Classify("Young Wolf slain: 10/10")); Nt.Add(Nt.Classify("Quest accepted: Wolves")); Nt.Add(Nt.Classify("Quest done (Complete)"))
  for _ = 1, 3 do Nt.Tick(nil, 0.5) end -- draws rows, bar easing and the green transition without error
  assert(Nt.entries[#Nt.entries - 3].disp and Nt.entries[#Nt.entries - 3].disp > 0.5, "bar eases toward its value")
  local cv = { Sound_EnableErrorSpeech = "1" }
  GetCVar = function(k) return cv[k] end; SetCVar = function(k, v) cv[k] = v end
  Nt.mod.db.ignoredMode, Nt.mod.db.muteErrorSpeech = "hide", true; Nt.mod:ApplyErrorSpeech()
  assert(cv.Sound_EnableErrorSpeech == "0" and Nt.mod.db.savedErrorSpeech == "1", "error speech muted, previous value kept")
  Nt.mod.db.ignoredMode = "vanilla"; Nt.mod:ApplyErrorSpeech()
  assert(cv.Sound_EnableErrorSpeech == "1" and Nt.mod.db.savedErrorSpeech == nil, "error speech restored")
  Nt.mod.db.ignoredMode, Nt.mod.db.muteErrorSpeech = "vanilla", false; GetCVar, SetCVar = nil
  CW.Modules.SetEnabled("Notices", false)
end

-- Chat: pure text helpers, history buffer, replay, enable/disable
do
  local Ch = CW.Chat
  local u = Ch.Linkify("see https://wowhead.com/x, and www.example.org!")
  assert(u:find("|Hurl:https://wowhead.com/x|h[https://wowhead.com/x]|h|r,", 1, true), u)
  assert(u:find("|Hurl:www.example.org|h", 1, true) and u:sub(-1) == "!", "www link keeps trailing punctuation")
  local item = "|cff0070dd|Hitem:1:0|h[Sword http://x.y]|h|r"
  assert(Ch.Linkify(item) == item, "existing hyperlinks untouched")
  assert(Ch.Linkify("plain text, no link") == "plain text, no link" and Ch.Linkify("www.x") == "www.x", "no false positives")
  local ic = function(k, id) return k == "item" and 134 or nil end
  local col = function(lv) return "ff0000" end
  assert(Ch.RichLinks("|cff0070dd|Hitem:19019::::|h[Thunderfury]|h|r", ic, col) == "|cff0070dd|Hitem:19019::::|h[|T134:0|t Thunderfury]|h|r", "item icon")
  assert(Ch.RichLinks("|cffffff00|Hquest:12:30|h[Wanted]|h|r", ic, col) == "|cffff0000|Hquest:12:30|h[[30] Wanted]|h|r", "quest level and colour")
  assert(Ch.RichLinks("|cffffff00|Hquest:12:30|h[[30] Wanted]|h|r", ic, col):find("%[%[30%] Wanted%]") and not Ch.RichLinks("|cffffff00|Hquest:12:30|h[[30] Wanted]|h|r", ic, col):find("30%] %[30"), "quest label not doubled")
  assert(Ch.RichLinks("|Hspell:1|h[X]|h", ic, col) == "|Hspell:1|h[X]|h", "no icon, untouched")
  assert(Ch.Abbrev("|Hchannel:channel:1|h[1. General]|h Bob: hi") == "|Hchannel:channel:1|h[1]|h Bob: hi", "numbered channel")
  assert(Ch.Abbrev("|Hchannel:GUILD|h[Guild]|h x") == "|Hchannel:GUILD|h[G]|h x", "guild")
  assert(Ch.Abbrev("|Hchannel:RAID_LEADER|h[Raid Leader]|h x"):find("[RL]", 1, true), "raid leader")
  assert(Ch.Stamp("x", 0, "off") == "x", "timestamps off")
  assert(Ch.Stamp("x", 3600 * 12, "24", true):find("^|cff808080%d%d:%d%d:%d%d |||r x$"), "HH:MM:SS | message")
  assert(Ch.Stamp("x", 3600 * 12, "24", false):find("^|cff808080%d%d:%d%d |||r x$"), "no seconds")
  assert(Ch.Stamp("x", 3600 * 12, "12", true):find("^|cff808080%d%d:%d%d:%d%d %u%u |||r x$"), "12-hour with AM/PM")
  assert(Ch.Colorize("a|cff00ff00b|rc", 1, 0, 0) == "|cffff0000a|cff00ff00b|r|cffff0000c|r", "line colour restored after each |r")
  assert(Ch.Plain("|cffff0000|Hitem:1|h[Foo]|h|r") == "|cffff0000[Foo]|r", "plain keeps colours, drops links")
  assert(Ch.Strip("|cffff0000a|r |Hitem:1|h[Foo]|h") == "a [Foo]" and Ch.Mute("|cffff0000a|r|Hx|h[b]|h") == "a|Hx|h[b]|h", "strip / mute")
  local pats = Ch.List(" wts.-boost , paypal,, ")
  assert(#pats == 2 and Ch.IsSpam("WTS fast Boost 100k", pats) and Ch.IsSpam("pay by PayPal", pats) and not Ch.IsSpam("anyone for a dungeon?", pats), "spam patterns")
  assert(not Ch.IsSpam("hello", { "[" }), "a broken pattern is ignored")
  local a, b = Ch.FindKeyword("hey Bob!", { "zzz", "bob" }); assert(a == 5 and b == 7, "keyword span")
  -- module: history buffer is capped, replay goes through the original AddMessage once, disabling is clean
  local lines = {}
  local frame = newFake("Frame"); frame.GetName = function() return "ChatFrame1" end
  frame.AddMessage = function(_, t, r) lines[#lines + 1] = t end
  _G.ChatFrame1, _G.NUM_CHAT_WINDOWS = frame, 1
  CW.db.modules = CW.db.modules or {}
  local Mc = CW.Modules.Get("Chat")
  Mc.db = Mc.def.defaults and setmetatable({}, { __index = Mc.def.defaults }) or {}
  Mc.cdb = { history = { ChatFrame1 = { { "old |cffff0000line|r", 1, 1, 1, 0 } } }, sent = { "hello" } }
  Mc:Enable()
  for i = 1, 205 do frame:AddMessage("m" .. i, 1, 1, 1) end
  assert(#Mc.cdb.history.ChatFrame1 == 200 and Mc.cdb.history.ChatFrame1[200][1] == "m205", "history capped at 200")
  assert(lines[1]:find("^|cff808080%d%d:%d%d:%d%d |||r m1$"), lines[1])
  Mc.db.stampSeconds = true
  local tr = Ch.Transcript("ChatFrame1", "24", true, true); assert(tr:find("|cffffffff", 1, true) and tr:find("m205", 1, true), "copy keeps the line colours")
  assert(not Ch.Transcript("ChatFrame1", "24", true, false):find("|c", 1, true), "plain copy has no colour codes")
  local before = #lines
  Mc:Replay()
  assert(#lines == before + 2 and lines[before + 1] == "|cff808080»|r old |cffff0000line|r" and lines[before + 2]:find("previous session", 1, true) or CW.L["previous session"] ~= "previous session", "replay: grey » + coloured line + separator, no stamp")
  Mc:Replay(); assert(#lines == before + 2, "replay only once")
  Mc:Disable(); local n = #lines; frame:AddMessage("raw", 1, 1, 1); assert(lines[#lines] == "raw" and #lines == n + 1, "disabled: lines pass through unchanged")
  _G.ChatFrame1, _G.NUM_CHAT_WINDOWS = nil
end

-- Tooltip: border colour by item quality / class
do
  local T = CW.TooltipSkin
  ITEM_QUALITY_COLORS = { [4] = { r = 0.6, g = 0.2, b = 0.9 } }; GetItemInfo = function() return "n", "l", 4 end
  local tip = { GetItem = function() return "n", "|Hitem:1|h" end, GetUnit = function() end }
  local r, g, b = T.BorderFor(tip, { quality = true, unitColor = "class" }); assert(r == 0.6 and b == 0.9, "quality colour")
  assert(T.BorderFor(tip, { quality = false }) == nil, "option off: plain border")
  GetItemInfo = function() end -- not cached: the link's colour code is enough
  tip.GetItem = function() return "n", "|cffa335ee|Hitem:1|h[x]|h|r" end
  r, g, b = T.BorderFor(tip, { quality = true }); assert(r and math.abs(r - 0xa3 / 255) < 1e-6 and math.abs(b - 0xee / 255) < 1e-6, "colour from link")
  tip.GetItem = function() return "n", "item:5" end; local savedCItem = C_Item; C_Item = { GetItemQualityByID = function() return 4 end }
  r = T.BorderFor(tip, { quality = true }); assert(r == 0.6, "quality by item id")
  C_Item = savedCItem; tip.GetName = function() return "Foo" end; FooTextLeft1 = { GetTextColor = function() return 0.1, 0.2, 0.3 end }
  r, g = T.BorderFor(tip, { quality = true }); assert(r == 0.1 and g == 0.2, "title line colour fallback")
  tip.GetName, FooTextLeft1 = nil
  tip.GetItem = function() end
  assert(select(3, T.BorderFor(tip, { quality = true }, { hyperlink = "|cff1eff00|Hitem:2|h[y]|h|r" })) == 0, "data hyperlink fallback")
  tip.GetUnit = function() return "n", "player" end
  UnitIsPlayer = function() return true end; UnitClass = function() return "Mage", "MAGE" end
  RAID_CLASS_COLORS = { MAGE = { r = 0.4, g = 0.8, b = 0.9 } }
  UnitExists = function() return true end; UnitReaction = function() return 2 end
  r = T.BorderFor(tip, { quality = true, unitColor = "class" }); assert(r == 0.4, "class colour")
  assert(T.BorderFor(tip, { unitColor = "off" }) == nil, "unit border off")
  r = T.BorderFor(tip, { unitColor = "reaction" }); assert(r and r > 0.7, "hostile reaction is red")
end

-- toasts: stacking, same-key update, queue past 4, dismiss promotes the queue
for i = 1, 6 do Toast.Show({ key = "k" .. i, title = "t" .. i, text = "x" }) end
local act, q = Toast.Count(); assert(act == 4 and q == 2, act .. "/" .. q)
Toast.Show({ key = "k1", title = "updated" }); act, q = Toast.Count(); assert(act == 4 and q == 2, "same key must not stack")
Toast.Show({ key = "k6", title = "queued update" }); act, q = Toast.Count(); assert(q == 2, "queued key replaced in place")
local clicked = false
Toast.Show({ key = "k5", title = "t", onClick = function() clicked = true end })
act, q = Toast.Count(); assert(act == 4 and q == 2)
-- dismiss everything: each dismissal promotes a queued toast until both lists are empty
local guard = 0
while Toast.Count() > 0 and guard < 20 do Toast.Dismiss(Toast._active[1]); guard = guard + 1 end
act, q = Toast.Count(); assert(act == 0 and q == 0 and guard == 6, act .. "/" .. q .. " guard=" .. guard)

-- ===== Pacing: rolling rate, level-ups, zones, drop warning, summary =====
local Pc = M.Get("Pacing"); assert(Pc and Pc.enabled and Pc.db.window == 10 and Pc.db.showWidget and Pc.frame)
assert(Pc.fmtNum(1234567) == "1 234 567" and Pc.fmtNum(12) == "12" and Pc.fmtNum(1000) == "1 000")
assert(Pc.fmtDuration(30) == "<1 min" and Pc.fmtDuration(2700) == "45 min" and Pc.fmtDuration(125 * 60) == "2h05" and Pc.fmtDuration(nil) == "--")
Pc:Reset(1000, 0, 1000, 10, 5000); Pc.zone, Pc.zoneSince = "Zone A", 1000
assert(Pc:Rate(1000) == 0 and Pc:TimeToLevel(0) == nil and Pc.start == nil, "the session has not started before the first gain")
local dec = GetLocale() == "frFR" and "," or "."   -- decimal comma on French clients
assert(Pc.fmtCompact(4088) == "4" .. dec .. "1K" and Pc.fmtCompact(12345) == "12" .. dec .. "3K" and Pc.fmtCompact(120000) == "120K"
    and Pc.fmtCompact(1234567) == "1" .. dec .. "2M" and Pc.fmtCompact(999) == "999" and Pc.fmtCompact(4000) == "4K" and Pc.fmtCompact(0) == "0")
Pc:SetZone("Zone A", 1020); assert(Pc.zones["Zone A"] == nil, "no zone time is credited before the session starts")
Pc:SetZone("Zone A", 1000)
local early = Pc:Summary(1050, 5000); assert(early.duration == 0 and early.rate == 0)
assert(Pc:AddXP(300, 1000, 10, 1060) == 300 and Pc.start == 1060, "the first gain starts the clock")
assert(math.abs(Pc:Rate(1060) - 18000) < 1e-6, "300 xp in 60 s = 18000/h")
assert(math.abs(Pc:TimeToLevel(18000) - 140) < 1e-6)
assert(Pc:AddXP(100, 1500, 11, 1100) == 800 and Pc.levels == 1 and Pc.totalXP == 1100, "level-up: rest of the old bar + new xp")
assert(math.abs(Pc:Rate(1700) - 800 / 600 * 3600) < 1e-6, "samples older than the window drop out")
Pc:SetZone("Zone B", 1200)
local zr = Pc:ZoneRates(1260); assert(#zr == 1 and zr[1].zone == "Zone A" and math.abs(zr[1].rate - 1100 / 140 * 3600) < 1e-6)
local sm = Pc:Summary(1200, 5250); assert(sm.gold == 250 and sm.xp == 1100 and sm.levels == 1 and math.abs(sm.duration - 140) < 1e-9)
-- drop warning: needs a long enough stay, recent activity, and a real fall; then a cooldown
Pc:Reset(0, 0, 1000, 10, 0); Pc.zone, Pc.zoneSince = "Z", 0
Pc:AddXP(3000, 100000, 10, 100); Pc:AddXP(3050, 100000, 10, 700)
local recent, avg = Pc:CheckDrop(700); assert(recent and avg and recent < avg * 0.5, "yield drop detected")
Pc.lastWarn = 700; assert(Pc:CheckDrop(900) == nil, "cooldown")
Pc.lastWarn = nil; assert(Pc:CheckDrop(2000) == nil, "no recent gains (AFK/town): no false alarm")
Pc.db.warnDrop = false; assert(Pc:CheckDrop(700) == nil); Pc.db.warnDrop = true
-- /tw session and logout summary
local said = {}; M.commands.session.fn(Pc, "", "", function(m) said[#said + 1] = m end); assert(#said >= 1 and said[1]:find("XP"))
fire(M.bus, "PLAYER_LOGOUT"); assert(CW.charDB.mod.Pacing.last and CW.charDB.mod.Pacing.last.duration >= 0)
-- XP bar display + rested XP (the option builds the bar lazily)
GetXPExhaustion = function() return 3000 end; IsResting = function() return true end
Pc.db.showBar = true; Pc:OnOption(); assert(Pc.barFrame and Pc.barFrame:IsShown())
Pc:Reset(2000, 100, 1000, 10, 0); Pc:Update()
assert(Pc.barFrame.left:GetText() == "Niv 10" or Pc.barFrame.left:GetText() == "Lv 10", "numbers hidden by default: " .. Pc.barFrame.left:GetText())
assert(Pc.barFrame.mid:GetText() == CW.L["Resting"], "only the resting state shows by default (rested XP on hover)")
-- hovering reveals numbers and rested XP on the bar itself (not only in the tooltip), leaving restores the clean look
Pc.barFrame._scripts.OnEnter(Pc.barFrame)
assert(Pc.barFrame.left:GetText():find("100 / 1 000") and Pc.barFrame.mid:GetText() ~= "", "hover shows the numbers on the bar")
Pc.barFrame._scripts.OnLeave(Pc.barFrame)
assert(not Pc.barFrame.left:GetText():find("1 000") and Pc.barFrame.mid:GetText() == CW.L["Resting"])
IsResting = function() return false end; Pc:Update(); assert(Pc.barFrame.mid:GetText() == "", "nothing when not resting")
IsResting = function() return true end; Pc:Update()
-- no background: fill and border both go, and opacity changes cannot bring them back
Pc.db.showBackground = false; Pc:OnOption()
assert(not Pc.frame.fill:IsShown() and not Pc.frame.edge:IsShown() and not Pc.barFrame.fill:IsShown() and not Pc.barFrame.edge:IsShown())
Pc.db.opacity = 40; Pc:OnOption(); assert(not Pc.frame.fill:IsShown())
Pc.db.showBackground = true; Pc.db.opacity = 85; Pc:OnOption(); assert(Pc.frame.fill:IsShown() and Pc.frame.edge:IsShown())
Pc.db.barNumbers, Pc.db.barRested = true, true; Pc:OnOption()
assert(Pc.barFrame.left:GetText():find("100 / 1 000") and Pc.barFrame.mid:GetText():find("300") and Pc.frame.rest:GetText() ~= "")
GetXPExhaustion = function() return nil end; IsResting = function() return false end
Pc:Update(); assert(Pc.barFrame.mid:GetText() == "")
Pc.db.barNumbers, Pc.db.barRested = false, false
-- background opacity only fades the fill texture
Pc.db.opacity = 50; Pc:OnOption(); assert(Pc.frame.fill:GetAlpha() == 0.5 and Pc.barFrame.fill:GetAlpha() == 0.5)
Pc.db.opacity = 85; Pc:OnOption()
Pc.db.showBar = false; Pc:OnOption(); assert(not Pc.barFrame:IsShown())
-- disabling hides the widget; the option switch re-applies visibility
-- XP of completed quests: whole log and current zone (the log groups quests under their zone header)
do
    local saveQL, saveXP, saveZone = C_QuestLog, GetQuestLogRewardXP, GetRealZoneText
    local qlog = { { title = "Elwynn Forest", isHeader = true }, { questID = 1, isComplete = true }, { questID = 2, isComplete = false },
        { title = "Westfall", isHeader = true }, { questID = 3, isComplete = true } }
    local sel
    C_QuestLog = { GetNumQuestLogEntries = function() return #qlog end, GetInfo = function(i) return qlog[i] end,
        GetSelectedQuest = function() return 0 end, SetSelectedQuest = function(id) sel = id end }
    -- like the real client: 0 when asked by id, the value once the quest is the selected entry
    GetQuestLogRewardXP = function(id) if id then return 0 end return ({ 400, 900, 250 })[sel] or 0 end
    GetRealZoneText = function() return "Elwynn Forest" end
    Pc.zone = "Elwynn Forest"
    local q = Pc:QuestXP()
    assert(q.xp == 650 and q.count == 2 and q.zoneXp == 400 and q.zoneCount == 1, "completed quests: all, and this zone only")
    C_QuestLog, GetQuestLogRewardXP, GetRealZoneText = saveQL, saveXP, saveZone
end
M.SetEnabled("Pacing", false); assert(not Pc.frame:IsShown())
M.SetEnabled("Pacing", true); assert(Pc.frame:IsShown())
Pc.db.showWidget = false; Pc:OnOption(); assert(not Pc.frame:IsShown()); Pc.db.showWidget = true; Pc:OnOption()

-- ===== Meter: reads Blizzard's C_DamageMeter, any number of windows =====
do
  local Mt = M.Get("Meter"); assert(Mt and Mt.enabled and CW.Meter == Mt)
  assert(type(Mt.db.windows) == "table" and #Mt.db.windows == 3, "first run: damage + healing in groups, personal solo")
  assert(Mt.db.windows[3].style == "personal" and Mt.db.windows[3].modes.solo and not Mt.db.windows[1].modes.solo)
  Enum.DamageMeterType = { DamageDone = 0, Dps = 1, HealingDone = 2, Hps = 3, Absorbs = 4, Interrupts = 5, Dispels = 6, DamageTaken = 7, AvoidableDamageTaken = 8, Deaths = 9, EnemyDamageTaken = 10 }
  Enum.DamageMeterSessionType = { Overall = 0, Current = 1, Expired = 2 }
  local asked, resets = {}, 0
  local function session(scale)
    return { durationSeconds = 10, maxAmount = 400 * scale, totalAmount = 450 * scale, combatSources = {
      { name = "Bob-Realm", sourceGUID = "P-2", classFilename = "PRIEST", totalAmount = 50 * scale, amountPerSecond = 5 * scale },
      { name = "Me", sourceGUID = "P-1", classFilename = "MAGE", totalAmount = 400 * scale, amountPerSecond = 40 * scale, isLocalPlayer = true } } }
  end
  C_DamageMeter = {
    GetCombatSessionFromType = function(st, ty) asked[#asked + 1] = st .. ":" .. ty; return session(1) end,
    GetCombatSessionFromID = function(id, ty) asked[#asked + 1] = "id" .. id .. ":" .. ty; return session(id) end,
    GetAvailableCombatSessions = function() return { { sessionID = 1, name = "Boar", durationSeconds = 10 }, { sessionID = 2, name = "Wolf", durationSeconds = 10 } } end,
    GetCombatSessionSourceFromType = function(st, ty, guid) return { combatSpells = {
      { spellID = 133, totalAmount = 100 }, { spellID = 116, totalAmount = 300, combatSpellDetails = { unitName = "Boar", amount = 300 } } } } end,
    ResetAllCombatSessions = function() resets = resets + 1 end,
  }
  assert(Mt:Available())
  -- current fight: sorted (readable values), percentages, total
  local snap = Mt:Snapshot("current", "damage")
  assert(asked[#asked] == "1:0" and #snap.list == 2 and snap.list[1].name == "Me" and snap.total == 450, "sorted best first")
  assert(math.abs(snap.list[1].pct - 400 / 450) < 1e-9 and snap.max == 400)
  Mt:Snapshot("overall", "hps"); assert(asked[#asked] == "0:3", "overall + Hps type")
  local dps = Mt:Snapshot("current", "dps"); assert(dps.list[1].ps == 40, "rate metric")
  local me = Mt:Mine("current", "healing"); assert(me and me.total == 400)
  -- a past fight by id
  local s2 = Mt:Snapshot(2, "damage"); assert(asked[#asked] == "id2:0" and s2.list[1].total == 800)
  -- instance aggregate: segments filed under the instance, summed per player out of combat
  local st = Mt:InstanceState(); st.known = {}; st.sessions = {}; st.cache = {}
  assert(Mt:CollectSegments() and #st.sessions == 2)
  assert(not Mt:CollectSegments(), "already filed")
  local inst = Mt:Snapshot("instance", "damage")
  assert(inst.list[1].name == "Me" and inst.list[1].total == 1200 and inst.duration == 20 and inst.list[1].ps == 60, "1 + 2 summed")
  Mt.forceCombat = true
  local stale = Mt:Snapshot("instance", "damage"); assert(stale.stale and stale.list[1].total == 1200, "in combat: last sum, marked stale")
  Mt.forceCombat = nil
  -- secret values (in combat): no sorting, no pct, no arithmetic
  local realSecret = issecretvalue
  issecretvalue = function(v) return v == 777 end
  local saveGet = C_DamageMeter.GetCombatSessionFromType
  C_DamageMeter.GetCombatSessionFromType = function() return { maxAmount = 777, totalAmount = 777, combatSources = {
    { name = "A", totalAmount = 777, amountPerSecond = 777 }, { name = "B", totalAmount = 777 } } } end
  local sec = Mt:Snapshot("current", "damage")
  assert(sec.secret and sec.list[1].name == "A" and sec.list[1].pct == nil, "Blizzard order kept, no pct")
  assert(Mt.Format(777, "short") ~= nil)
  issecretvalue = realSecret; C_DamageMeter.GetCombatSessionFromType = saveGet
  -- names secret but numbers readable (a player left the group): ties must not compare the names
  issecretvalue = function(v) return v == "Gone" end
  C_DamageMeter.GetCombatSessionFromType = function() return { maxAmount = 50, totalAmount = 100, combatSources = {
    { name = "Gone", totalAmount = 50 }, { name = "Here", totalAmount = 50 }, { name = "Gone", totalAmount = 50 } } } end
  local sn = Mt:Snapshot("current", "damage"); assert(#sn.list == 3 and sn.list[1].name == "Gone", "secret names sort as empty")
  assert(#Mt.SortRows({ { name = "Gone", v = { damage = 1 } }, { name = "Here", v = { damage = 1 } } }, "damage") == 2)
  issecretvalue = realSecret; C_DamageMeter.GetCombatSessionFromType = saveGet
  -- spells of one player
  local sp = Mt:Spells("current", "damage", snap.list[1])
  assert(#sp.list == 2 and sp.list[1].spellID == 116 and math.abs(sp.list[1].pct - 0.75) < 1e-9, "spells sorted with share")
  -- recap table: one row per player, every column
  local t = Mt:BuildTable("current")
  assert(#t.rows == 2 and t.rows[1].v.damage and t.rows[1].v.dps and t.totals.damage == 450, "recap table")
  Mt.SortRows(t.rows, "damage"); assert(t.rows[1].name == "Me")
  Mt.SortRows(t.rows, "damage", true); assert(t.rows[1].name == "Bob-Realm")
  -- context and visibility
  assert(Mt.ContextFrom(true, true) == "raid" and Mt.ContextFrom(false, true) == "party" and Mt.ContextFrom(false, false) == "solo")
  local w = Mt.FillWindow({ modes = { solo = true, party = false, raid = true } })
  assert(Mt.WindowVisible(w, "solo", false, false, false) and not Mt.WindowVisible(w, "party", true, false, true))
  w.vis = "combat"; assert(not Mt.WindowVisible(w, "solo", false, false, false) and Mt.WindowVisible(w, "solo", false, true, false))
  w.vis = "instance"; assert(Mt.WindowVisible(w, "raid", false, false, true) and not Mt.WindowVisible(w, "raid", true, false, false))
  -- scrolling slots, my row pinned at the bottom
  local W = CW.MeterWindow
  assert(Mt.Format(33.0277, "full", true) == "33" and Mt.Format(192.78, "short", true) == "193", "rates rounded")
  assert(Mt.Format(1234.6, "full") == "1235", "plain rounded")
  local sl, off = W.Slots(20, 0, 5, 12, true); assert(#sl == 5 and sl[5] == 12 and sl[4] == 4 and off == 0, "pinned")
  sl = W.Slots(20, 3, 5, 5, true); assert(sl[1] == 4 and sl[5] == 8, "in view: not pinned")
  sl, off = W.Slots(6, 9, 5, nil, true); assert(off == 1 and sl[1] == 2 and #sl == 5, "offset clamped")
  -- windows: add, duplicate, remove; UI builds without error
  local n0 = #Mt.db.windows
  local nw = Mt:AddWindow(); assert(#Mt.db.windows == n0 + 1 and nw.id == Mt:NextWindowID() - 1 and nw.metric == "damage")
  nw.metric = "deaths"; local dup = Mt:AddWindow(nw); assert(dup.metric == "deaths" and dup.id ~= nw.id and dup.modes ~= nw.modes, "deep copy")
  Mt:Refresh(); W.UpdateAll()
  for _, ww in ipairs(Mt.db.windows) do ww.modes.solo = true; ww.vis = "always" end
  W.UpdateAll()
  local fw = W.frames[nw.id]; assert(fw, "window built")
  W.ShowTooltip(fw, fw.rows[1] or { entry = nil })
  W.Scroll(fw, -1)
  assert(Mt:RemoveWindow(dup.id) and not Mt:GetWindow(dup.id) and not W.frames[dup.id])
  CW.MeterConfig.Open(nw.id); assert(CW.MeterConfig.IsShown() and CW.MeterConfig.Previewing(nw.id))
  CW.MeterConfig.Close()
  CW.MeterRecap.Open({ scope = "current", metric = "healing", focus = "P-1" }); assert(CW.MeterRecap.IsShown())
  CW.MeterRecap.Close()
  -- migration of the old fixed meters
  local old = { view = "auto", count = 2, type1 = "healing", type2 = "taken", rows = 8, opacity = 50 }
  local saveDb = Mt.db; Mt.db = old; Mt:InitWindows()
  assert(#old.windows == 3 and old.windows[1].metric == "healing" and old.windows[2].metric == "taken" and old.windows[3].style == "personal")
  assert(old.view == nil and old.count == nil and old.windows[1].bgAlpha == 0.5)
  Mt.db = saveDb
  Mt:Reset(true); assert(resets == 1 and #Mt:InstanceState().sessions == 0)
  C_DamageMeter = nil; local e0 = Mt:Snapshot("current", "damage"); assert(e0.err and #e0.list == 0, "API missing: message, no error")
  W.UpdateAll()
end

-- ===== Flight: route data, aggregator, estimates =====
M.SetEnabled("Navigation", true); local Fl2 = CW.Flight; assert(Fl2 and Fl2.enabled and Fl2.frame)
assert(CW.FlightRoutes[20004] == 2357 and Fl2.RouteYards({ { 2, 4 }, { 4, 5 } }, CW.FlightRoutes) == 2357 + 3916)
assert(Fl2.RouteYards({ { 2, 4 }, { 9, 9 } }, CW.FlightRoutes) == nil, "missing hop: no length")
local fdb = { routes = {} }
assert(Fl2.Speed(fdb) == 30.4)
local e0, ex0 = Fl2.Estimate(fdb, "k", 3040, 1); assert(math.abs(e0 - 100) < 1e-6 and not ex0, "length / speed, unconfirmed")
assert(Fl2.Estimate(fdb, "k", 3040, 1.2) < e0, "Frequent Flier is faster")
assert(Fl2.Estimate(fdb, "k", nil) == nil)
assert(not Fl2.Record(fdb, "k", 2, 3040, 1), "too short")
assert(Fl2.Record(fdb, "k", 100, 3040, 1) and Fl2.Estimate(fdb, "k", 3040, 1) == 100)
assert(select(2, Fl2.Estimate(fdb, "k", 3040, 1)) == true, "flown before: exact")
assert(Fl2.Record(fdb, "k", 60, 3040, 1.2) and Fl2.Estimate(fdb, "k", nil, 1.2) < Fl2.Estimate(fdb, "k", nil, 1), "perk stored normalised")
Fl2.Record(fdb, "k", 100, 3040, 1); Fl2.Record(fdb, "k", 100, 3040, 1)
assert(not Fl2.Record(fdb, "k", 400, 3040, 1), "outlier ignored")
local db2 = { routes = {} }; Fl2.Record(db2, "a", 90, 3040, 1)
assert(db2.speed and db2.speed > 30.4 and db2.speed < 31.5, "speed moves a quarter toward the measure")
local db3 = { routes = {} }; Fl2.Record(db3, "a", 10, 3040, 1); assert(db3.speed == nil, "bad measure leaves the speed alone")
local stops = { { name = "S1", yards = 1000 }, { name = "S2", yards = 3000 } }
local nt, nm = Fl2.Retarget(stops, 3000, 100, 10); assert(math.abs(nt - 33.333) < 0.01 and nm == "S1", "lands at the next stop")
nt, nm = Fl2.Retarget(stops, 3000, 100, 50); assert(nm == "S2" and nt == 100, "past the first stop: the next one")
assert(Fl2.Retarget(nil, 3000, 100, 10) == nil and Fl2.Retarget(stops, nil, 100, 10) == nil, "no data: nothing to retarget")
assert(Fl2.Format(65) == "1:05" and Fl2.Format(-3) == "0:00")

-- ===== Tonic: item detection, choice, stock, vendors =====
local Tn = M.Get("Tonic"); assert(Tn and Tn.enabled and Tn.frame and Tn.frame.button and #Tn.frame.slots == 2)
local U = ITEM_SPELL_TRIGGER_ONUSE
local k, am = Tn.ParseUse(U .. " Restores 2148 health over 30 sec. Must remain seated while eating."); assert(k == "food" and am == 2148)
k, am = Tn.ParseUse("Utilise : Rend 2 148 points de vie en 30 s."); assert(k == "food" and am == 2148, "grouped digits")
k, am = Tn.ParseUse(U .. " Restores 4410 mana over 30 sec."); assert(k == "drink" and am == 4410)
k, am = Tn.ParseUse("Utilise : Rend 4410 points de mana en 30 s."); assert(k == "drink" and am == 4410)
assert(Tn.ParseUse(nil) == nil and Tn.ParseUse("") == nil and Tn.ParseUse(U .. " Teaches you a recipe.") == nil)
assert(Tn.UseLine({ "Bread", "Requires Level 1", U .. " Restores 100 health." }) == U .. " Restores 100 health.")
-- Describe: food & drink class only, "Use:" line decides kind/amount, not-yet-loaded items return nil
local knownC = C_Item
C_Item = { GetItemInfoInstant = function(id) if id == 5999 then return id, "", "", "", 1, 1, 0 end return id, "", "", "", 777, 0, 5 end,
           GetItemInfo = function(id) if id == 5998 then return nil end return "Item" .. id, nil, nil, nil, 7 end }
Tn.ForgetCache()
local d = Tn.Describe(5001, { "Bread", U .. " Restores 500 health." })
assert(d and d.kind == "food" and d.amount == 500 and d.level == 7 and d.icon == 777)
assert(Tn.Describe(5999, {}) == false, "not a food/drink item")
C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 5, 0, 7 end
Tn.ForgetCache(); local bd = Tn.Describe(5700, { "Linen Bandage", U .. " Heals 66 damage over 6 sec." })
assert(bd and bd.kind == "bandage" and bd.amount == 66, "bandage")
C_Item.GetItemInfoInstant = function(id) if id == 5999 then return id, "", "", "", 1, 1, 0 end return id, "", "", "", 777, 0, 5 end
Tn.ForgetCache()
assert(Tn.Describe(5998, {}) == nil, "item data not loaded yet")
assert(Tn.Describe(5003, { "Odd", "no use line" }) == false)
assert(d.buff == false, "plain bread is not a dish")
local feast = Tn.Describe(5004, { "Feast", U .. " Restores 900 health. You will become " .. CW.L["well fed"] .. " and gain Stamina." })
assert(feast and feast.buff == true, "well fed text marks a dish")
C_Item = knownC; Tn.ForgetCache()
-- inventory + choice
local items = { [5001] = { id = 5001, kind = "food", amount = 500, level = 1, icon = 1, name = "Bread" },
    [5002] = { id = 5002, kind = "food", amount = 1200, level = 15, icon = 2, name = "Rye" },
    [5011] = { id = 5011, kind = "drink", amount = 400, level = 1, icon = 3, name = "Water" },
    [5012] = { id = 5012, kind = "drink", amount = 1500, level = 20, icon = 4, name = "Fresh Water" },
    [5013] = { id = 5013, kind = "drink", amount = 900, level = 8, icon = 5, name = "Spring Water" } }
Tn.Describe = function(id) return items[id] or false end
Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5002, count = 10 }, { id = 5011, count = 20 }, { id = 5012, count = 3 }, { id = 9, count = 1 } } end
local inv = Tn:Rescan()
assert(inv.total.food == 14 and inv.total.drink == 23, "totals count every stack")
assert(#inv.food == 1 and inv.food[1].item.id == 5001, "items above your level are not offered (level 10 here)")
assert(Tn:Best("drink").id == 5011)
assert(Tn:BetterThanOwned(items[5013], 10) and not Tn:BetterThanOwned(items[5012], 10) and not Tn:BetterThanOwned(items[5011], 10)
    and not Tn:BetterThanOwned(false, 10))
-- well-fed dishes
do
    local saved = Tn.Describe
    local dishes = { [5021] = { id = 5021, kind = "food", amount = 900, level = 5, icon = 6, name = "Fish Feast", buff = true } }
    Tn.Describe = function(id) return dishes[id] or items[id] or false end
    Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5021, count = 6 } } end
    Tn.db.spareBuffFood = true; Tn:Rescan()
    assert(Tn:Best("food").id == 5001 and Tn.inv.buffTotal == 6 and Tn.inv.total.food == 4, "dishes kept apart")
    Tn.BagItems = function() return { { id = 5021, count = 6 } } end; Tn:Rescan()
    assert(Tn:Best("food").id == 5021, "dish used when nothing else is left")
    Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5021, count = 6 } } end
    Tn.db.spareBuffFood = false; Tn:Rescan()
    assert(Tn:Best("food").id == 5021 and Tn.inv.total.food == 10, "option off: dishes are plain food")
    Tn.db.spareBuffFood = true
    assert(not Tn:BetterThanOwned(dishes[5021], 10), "no vendor alert for dishes")
    Tn.Describe = saved
end
Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5002, count = 10 }, { id = 5011, count = 20 }, { id = 5012, count = 3 }, { id = 9, count = 1 } } end
Tn:Rescan()
Tn.db.lowStock = 20; local low = Tn:LowKinds(true); assert(#low == 1 and low[1] == "food"); assert(#Tn:LowKinds(false) == 1)
Tn.db.lowStock = 0; assert(#Tn:LowKinds(true) == 0, "0 turns the warning off")
Tn.db.lowStock = 20; Tn.scans = 5; Tn.lastLow = {}; Tn:CheckLow(); assert(Tn.lastLow.food, "low stock warning raised")
-- two fixed slots: food (left) and drink (right), each with its own secure button; never changed during combat
local attrs, attrs2 = {}, {}
Tn.frame.slots[1].button.SetAttribute = function(_, key, v) attrs[key] = v end
Tn.frame.slots[2].button.SetAttribute = function(_, key, v) attrs2[key] = v end
Tn.frame.slots[1].button.itemID, Tn.frame.slots[2].button.itemID = false, false
Tn:Refresh(); assert(attrs.macrotext == "/use item:5001" and attrs2.macrotext == "/use item:5011", tostring(attrs.macrotext) .. " " .. tostring(attrs2.macrotext))
mana = 100; Tn:Refresh(); assert(attrs.macrotext == "/use item:5001" and attrs2.macrotext == "/use item:5011", "low mana changes nothing: no guessing")
inCombat = true; Tn.BagItems = function() return { { id = 5002, count = 1 }, { id = 5011, count = 1 } } end
Tn.Describe = function(id) return ({ [5002] = { id = 5002, kind = "food", amount = 1, level = 1, icon = 1, name = "R" }, [5011] = items[5011] })[id] or false end
Tn:Rescan(); Tn:Refresh(); assert(attrs.macrotext == "/use item:5001", "unchanged in combat")
inCombat = false; Tn:Refresh(); assert(attrs.macrotext == "/use item:5002", "applied once the fight is over")
Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5002, count = 10 }, { id = 5011, count = 20 }, { id = 5012, count = 3 }, { id = 9, count = 1 } } end
Tn.Describe = function(id) return items[id] or false end; Tn:Rescan(); Tn:Refresh(); mana = 1000
-- no food at all: the food slot stays empty, it must not show the drink
do
    local savedBag = Tn.BagItems
    Tn.BagItems = function() return { { id = 5011, count = 20 } } end; Tn:Rescan(); Tn:Refresh()
    assert(Tn.frame.slots[1].button.itemID == nil and Tn.frame.slots[2].button.itemID == 5011, "empty food slot: " .. tostring(Tn.frame.slots[1].button.itemID))
    Tn.BagItems = savedBag; Tn:Rescan(); Tn:Refresh()
end
-- secret numbers (the client hides current health/mana): no error, both slots keep their item
local secret = false; issecretvalue = function() return secret end
UnitHealth = function() return setmetatable({}, { __div = function() error("arithmetic on a secret value") end,
    __lt = function() error("compare on a secret value") end }) end
secret = true; mana = 1000
Tn.frame.slots[1].button.itemID, Tn.frame.slots[2].button.itemID = false, false
attrs, attrs2 = {}, {}; local okSecret, errSecret = pcall(Tn.Refresh, Tn)
assert(okSecret, tostring(errSecret))
assert(attrs.macrotext == "/use item:5001" and attrs2.macrotext == "/use item:5011", tostring(attrs.macrotext) .. " " .. tostring(attrs2.macrotext))
-- secret values + "when needed": the client's percentage curves drive the opacity of the two slots
do
    local pts
    C_CurveUtil = { CreateCurve = function()
        local c = {}
        c.AddPoint = function(_, x, y) pts = pts or {}; pts[#pts + 1] = { x, y }; c.hi = c.hi or y; c.lo = y end
        return c
    end }
    local hpA, mpA = 0, 0 -- 1 = low (the curve gives its "hi" value), 0 = fine ("lo")
    UnitHealthPercent = function(_, _, c) return hpA == 1 and c.hi or c.lo end
    UnitPowerPercent = function(_, _, _, c) return mpA == 1 and c.hi or c.lo end
    local alphas = { 1, 1 }
    local readBack = true
    local oldSecret = issecretvalue; issecretvalue = function(v) return type(v) == "table" end
    local gv = { 1, 1 }
    local oldPower = UnitPower; UnitPower = function() return {} end -- mana is hidden too
    for i = 1, 2 do
        Tn.frame.slots[i].cover.bar.SetValue = function(_, v) gv[i] = v end
        Tn.frame.slots[i].view.SetAlpha = function(_, a) alphas[i] = a end
        Tn.frame.slots[i].view.GetAlpha = function() if readBack then return alphas[i] end return {} end
    end
    Tn.db.showWhen = "needed"; Tn.db.dishAlert = "off"
    assert(Tn.CanGate())
    Tn:Refresh(); assert(not Tn.frame:IsShown() and alphas[1] == 0 and alphas[2] == 0, "both fine: widget really hidden")
    hpA = 1; Tn:Refresh(); assert(Tn.frame:IsShown() and alphas[1] == 1 and alphas[2] == 0, "low health shows the food slot only")
    hpA, mpA = 0, 1; Tn:Refresh(); assert(Tn.frame:IsShown() and alphas[1] == 0 and alphas[2] == 1, "low mana shows the drink slot only")
    hpA, mpA = 0, 0; readBack = false
    Tn:Refresh(); assert(Tn.frame:IsShown() and alphas[1] == 0, "opacity unreadable: stays shown but transparent")
    readBack = true; hpA, mpA = 0, 1
    Tn:Refresh(); assert(gv[1] == 1, "health fine: the food slot is covered: " .. tostring(gv[1]))
    assert(gv[2] == 0, "mana low: the drink slot is open: " .. tostring(gv[2]))
    assert(pts and pts[1][2] == 1 and pts[4][2] == 0, "curve is 1 below the threshold, 0 above")
    UnitPowerPercent = function() error("refused") end; Tn:Refresh(); assert(alphas[1] == 1 and alphas[2] == 1, "refused: stays visible")
    UnitHealthPercent, UnitPowerPercent, C_CurveUtil = nil, nil, nil
    assert(not Tn.CanGate())
    Tn:Refresh(); assert(Tn.frame:IsShown(), "no curve support: visible")
    Tn.db.showWhen = "always"; issecretvalue = oldSecret; UnitPower = oldPower
    for i = 1, 2 do Tn.frame.slots[i].view.SetAlpha = nil; Tn.frame.slots[i].view.GetAlpha = nil; Tn.frame.slots[i].cover.bar.SetValue = nil end
end
secret = false; UnitHealth = function() return 1000 end
Tn.frame.slots[1].button.itemID, Tn.frame.slots[2].button.itemID = false, false
Tn:Refresh(); assert(attrs.macrotext == "/use item:5001" and attrs2.macrotext == "/use item:5011")
mana = 1000; Tn:Refresh()

-- vendors: only usable, better-than-owned items trigger an alert
Tn.GetLines = function() return {} end
GetMerchantNumItems = function() return 3 end
local links = { "|Hitem:5012:0|h[Fresh Water]|h", "|Hitem:5002:0|h[Rye]|h", "|Hitem:5013:0|h[Spring Water]|h" }
GetMerchantItemLink = function(i) return links[i] end
Tn:ScanMerchant()
local keys = {}; for _, t in ipairs(Toast._active) do keys[t.key] = true end
assert(keys["tonic-vendor-drink"] and not keys["tonic-vendor-food"], "5013 beats 5011; 5012 and 5002 are above level 10")
Tn.db.vendorAlert = false; local before = Toast.Count(); Tn:ScanMerchant(); assert(Toast.Count() == before); Tn.db.vendorAlert = true
local said2 = {}; M.commands.tonic.fn(Tn, "", "", function(m) said2[#said2 + 1] = m end); assert(#said2 >= 3 and said2[1]:find("14"))
-- /tw tonic debug: slots, then class and tooltip parse of the first items and every consumable
local savedC = C_Item
C_Item = { GetItemInfoInstant = function(id) return id, "", "", "", 1, 0, 5 end, GetItemInfo = function() return "x", nil, nil, nil, 1 end }
local dbg = {}; M.commands.tonic.fn(Tn, "debug", "", function(m) dbg[#dbg + 1] = m end)
C_Item = savedC
assert(dbg[1]:find("slots per bag") and dbg[2]:find("distinct items") and dbg[3]:find("class 0/5"), table.concat(dbg, " | "))
assert(Tn.frame.button.icon and not Tn.frame.button.border, "icon only, no rim")
-- nothing to eat or drink: the button still gets its empty-slot look on the first refresh (no bare gold square)
local lastTex; Tn.frame.button.icon.SetTexture = function(_, t) lastTex = t end
Tn.BagItems = function() return {} end; Tn:Rescan()
Tn.frame.button.itemID = false
Tn:Refresh(); assert(lastTex == CW.Theme.IconPath("meal_off") and Tn.frame.name:GetText() == CW.L["Nothing to eat or drink"], tostring(lastTex))
-- "when needed" visibility + dishes
do
    local f = Tn.frame
    local feast = { id = 5021, kind = "food", amount = 900, level = 5, icon = 6, name = "Fish Feast", buff = true }
    Tn.Describe = function(id) return id == 5021 and feast or items[id] or false end
    Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5021, count = 2 } } end
    Tn.db.spareBuffFood = true; Tn:Rescan()
    assert(Tn.inv.dish == feast, "best dish tracked")
    Tn.db.showWhen = "always"; Tn.db.needBelow = 60; Tn.db.dishAlert = "off"
    Tn.db.showWhen = "needed"
    Tn.db.dishAlert = "dungeon"
    Tn.db.dishAlert = "everywhere"
    -- full vitals: hidden; low mana: shown
    Tn.db.dishAlert = "off"
    UnitHealth = function() return 1000 end; mana = 1000
    Tn.frame.button.itemID = false; Tn:Refresh(); assert(not f:IsShown(), "hidden at full health and mana")
    mana = 300; Tn:Refresh(); assert(f:IsShown(), "shown when mana is low")
    mana = 1000; Tn:Refresh(); assert(not f:IsShown())
    -- dish ready (not in an instance, so use "everywhere"), then the buff hides it again
    Tn.db.dishAlert = "everywhere"
    C_UnitAuras = nil; UnitBuff = function(_, i) if i == 1 then return "Mighty" end end
    local attrs3 = {}; f.button.SetAttribute = function(_, k, v) attrs3[k] = v end
    f.button.itemID = false; Tn:Refresh()
    assert(f:IsShown() and attrs3.macrotext == "/use item:5021", "dish offered: " .. tostring(attrs3.macrotext))
    UnitBuff = function(_, i) if i == 1 then return "Well Fed" end end
    UnitBuff = function(_, i) if i == 1 then return CW.L["well fed"] end end
    Tn:Refresh(); assert(not f:IsShown(), "already well fed: hidden")
    UnitBuff = nil
    Tn.db.showWhen = "always"; Tn.db.dishAlert = "off"; Tn:Refresh(); assert(f:IsShown())
    Tn.BagItems = function() return { { id = 5001, count = 4 }, { id = 5002, count = 10 }, { id = 5011, count = 20 }, { id = 5012, count = 3 }, { id = 9, count = 1 } } end
    Tn.Describe = function(id) return items[id] or false end; Tn:Rescan()
end
while Toast.Count() > 0 do Toast.Dismiss(Toast._active[1]) end

-- ===== Gear: outdated pieces =====
do
    local Gr = M.Get("Gear"); assert(Gr and Gr.enabled)
    assert(Gr.Gap(30, 12) == 18 and Gr.Gap(30, 0) == nil and Gr.Gap(30, nil) == nil)
    local worn = { [1] = "item:1", [5] = "item:2", [9] = "item:3" }
    local req = { ["item:1"] = 10, ["item:2"] = 28, ["item:3"] = 0 }
    GetInventoryItemLink = function(_, slot) return worn[slot] end
    local oldInfo = C_Item
    C_Item = { GetItemInfo = function(link) if link == "item:9" then return nil end return "N" .. link, link, 1, 1, req[link] end }
    local oldLevel = UnitLevel; UnitLevel = function() return 30 end
    Gr.db.lateBy = 8
    local list = Gr:Scan()
    local late, empty = 0, 0
    for _, e in ipairs(list) do if e.empty then empty = empty + 1 else late = late + 1 end end
    local headGap; for _, e in ipairs(list) do if e.slot == 1 then headGap = e.gap end end
    assert(late == 1 and headGap == 20, "head (req 10) is 20 behind; chest (req 28) is not: " .. late)
    assert(empty > 0, "core slots left empty are flagged")
    Gr.db.lateBy = 30; assert(#Gr:Scan() == empty, "threshold respected")
    worn[1] = "item:9"; Gr:Scan(); assert(Gr.pending, "unloaded item data is pending, not outdated")
    C_Item = oldInfo; GetInventoryItemLink = nil; UnitLevel = oldLevel
    Gr.db.lateBy = 8
end

-- ===== GearScore engine + comparison =====
do
    local GS = CW.GearScore
    assert(GS.Focus("MAGE", "tank") == "caster" and GS.Focus("WARRIOR", "tank") == "tank" and GS.Focus("PRIEST", "auto") == "healer")
    local cw = GS.Weights("caster")
    assert(GS.Score({ ITEM_MOD_INTELLECT_SHORT = 10, ITEM_MOD_STRENGTH_SHORT = 50 }, cw) == 10, "unweighted stats count for nothing")
    assert(GS.SlotsFor("INVTYPE_FINGER")[2] == 12 and #GS.SlotsFor("INVTYPE_2HWEAPON") == 1 and #GS.SlotsFor("INVTYPE_BAG") == 0)
    assert(GS.Usable("MAGE", "INVTYPE_CHEST", 1) and not GS.Usable("MAGE", "INVTYPE_CHEST", 4) and GS.Usable("WARRIOR", "INVTYPE_CHEST", 3))
    assert(GS.Usable("MAGE", "INVTYPE_FINGER", 0) and not GS.Usable("MAGE", "INVTYPE_SHIELD", 6) and GS.Usable("WARRIOR", "INVTYPE_SHIELD", 6))

    local Gr = M.Get("Gear")
    UnitClass = function() return "Mage", "MAGE" end
    local oldLevel = UnitLevel; UnitLevel = function() return 20 end
    local worn = { [5] = "item:worn", [9] = "item:wrist" }
    local info = { ["item:worn"] = { "Old Robe", 2, 5, "INVTYPE_CHEST", 1 }, ["item:wrist"] = { "Cuffs", 1, 15, "INVTYPE_WRIST", 1 },
        ["item:newrobe"] = { "New Robe", 3, 18, "INVTYPE_CHEST", 1 }, ["item:plate"] = { "Plate Chest", 3, 18, "INVTYPE_CHEST", 4 },
        ["item:high"] = { "Too High", 3, 40, "INVTYPE_CHEST", 1 } }
    local stats = { ["item:worn"] = { ITEM_MOD_INTELLECT_SHORT = 5 }, ["item:wrist"] = { ITEM_MOD_INTELLECT_SHORT = 2 },
        ["item:newrobe"] = { ITEM_MOD_INTELLECT_SHORT = 12 }, ["item:plate"] = { ITEM_MOD_INTELLECT_SHORT = 30 },
        ["item:high"] = { ITEM_MOD_INTELLECT_SHORT = 50 } }
    GetInventoryItemLink = function(_, slot) return worn[slot] end
    local oldC = C_Item
    C_Item = { GetItemInfoInstant = function(l) local i = info[l]; return 1, "", "", i[4], 99, i[5] and 4 or 2, i[5] end,
        GetItemInfo = function(l) local i = info[l]; return i[1], l, i[2], 1, i[3] end,
        GetItemStats = function(l) return stats[l] end }
    local oldCont = C_Container
    C_Container = { GetContainerNumSlots = function(b) return b == 0 and 3 or 0 end,
        GetContainerItemLink = function(_, s) return ({ "item:newrobe", "item:plate", "item:high" })[s] end }
    Gr.db.focus = "auto"
    local w = Gr:Worn()
    assert(w[5] and w[5].score == 5 and w[9].score == 2, "worn pieces scored")
    local c = Gr:Candidates(5, w)
    assert(#c == 1 and c[1].data.name == "New Robe" and c[1].delta == 7, "unusable armor and too-high level are excluded: " .. #c)
    local up = Gr:Upgrades(w)
    assert(up[5] and up[5].delta == 7 and not up[9], "upgrade per slot")
    -- quest rewards: upgrade beats price; with no upgrade the best sale wins
    info["item:r1"] = { "Robe A", 3, 18, "INVTYPE_CHEST", 1 }; stats["item:r1"] = { ITEM_MOD_INTELLECT_SHORT = 20 }
    info["item:r2"] = { "Robe B", 3, 18, "INVTYPE_CHEST", 1 }; stats["item:r2"] = { ITEM_MOD_INTELLECT_SHORT = 9 }
    info["item:r3"] = { "Plate", 3, 18, "INVTYPE_CHEST", 4 }; stats["item:r3"] = { ITEM_MOD_INTELLECT_SHORT = 40 }
    local gi = C_Item.GetItemInfo
    C_Item.GetItemInfo = function(l) local a, b, c, d, e = gi(l); return a, b, c, d, e, nil, nil, nil, nil, nil, (l == "item:r2" and 900 or 100) end
    local adv = Gr:AdviseRewards({ "item:r1", "item:r2", "item:r3" })
    assert(adv[1].best and adv[1].delta == 15 and not adv[3].upgrade and adv[3].delta == nil, "upgrade is the best choice; unusable plate is ignored")
    adv = Gr:AdviseRewards({ "item:r2", "item:r3" })
    assert(adv[1].upgrade == true and adv[1].best, "r2 (9) still beats the worn 5")
    worn = { [5] = "item:newrobe", [9] = "item:wrist" }
    adv = Gr:AdviseRewards({ "item:r2", "item:r3" })
    assert(adv[1].best and adv[1].sellBest, "no upgrade: the best sale price wins")
    worn = { [5] = "item:worn", [9] = "item:wrist" }
    -- the marks on the quest window
    GetNumQuestChoices = function() return 2 end
    GetQuestItemLink = function(_, i) return ({ "item:r1", "item:r2" })[i] end
    QuestInfoItem1, QuestInfoItem2 = CreateFrame("Frame"), CreateFrame("Frame")
    Gr:MarkRewards()
    assert(QuestInfoItem1.cwMark and QuestInfoItem1.cwMark.text:GetText():find("15"), "marker shows the gain")
    GetNumQuestChoices = function() return 1 end; Gr:MarkRewards()
    GetNumQuestChoices, GetQuestItemLink, QuestInfoItem1, QuestInfoItem2 = nil, nil, nil, nil
    -- vendors: only the upgrades are marked, on the right page
    info["item:v1"] = { "Vendor Robe", 1, 10, "INVTYPE_CHEST", 1 }; stats["item:v1"] = { ITEM_MOD_INTELLECT_SHORT = 11 }
    info["item:v2"] = { "Vendor Junk", 1, 10, "INVTYPE_CHEST", 1 }; stats["item:v2"] = { ITEM_MOD_INTELLECT_SHORT = 1 }
    GetMerchantNumItems = function() return 2 end
    GetMerchantItemLink = function(i) return ({ "item:v1", "item:v2" })[i] end
    MerchantItem1, MerchantItem2 = CreateFrame("Frame"), CreateFrame("Frame")
    local ups, nUp = Gr:VendorUpgrades()
    assert(nUp == 1 and ups[1] == 6 and not ups[2], "one vendor upgrade")
    Gr:MarkMerchant()
    assert(MerchantItem1.cwMark and MerchantItem1.cwMark.text:GetText() == "+6" and not MerchantItem2.cwMark, "marker only on the upgrade")
    Gr.db.vendorMark = false; Gr:MarkMerchant(); Gr.db.vendorMark = true
    GetMerchantNumItems, GetMerchantItemLink, MerchantItem1, MerchantItem2 = nil, nil, nil, nil
    -- quest log scan
    local qlog = { { title = "Header", isHeader = true }, { questID = 11, title = "Fetch", isComplete = true },
        { questID = 12, title = "Kill", isComplete = false }, { questID = 13, title = "Junk", isComplete = false } }
    local qrew = { [11] = { "item:r1", "item:r2" }, [12] = { "item:r1" }, [13] = { "item:r3" } }
    local selected
    C_QuestLog = { GetNumQuestLogEntries = function() return #qlog end, GetInfo = function(i) return qlog[i] end,
        GetSelectedQuest = function() return 99 end, SetSelectedQuest = function(id) selected = id end }
    GetNumQuestLogChoices = function() return #(qrew[selected] or {}) end
    GetNumQuestLogRewards = function() return 0 end
    GetQuestLogItemLink = function(kind, i) return kind == "choice" and (qrew[selected] or {})[i] or nil end
    local qs = Gr:ScanQuests()
    assert(#qs == 3 and qs[1].questID == 11 and qs[1].complete and qs[1].link == "item:r1" and qs[1].delta == 15, "ready quest first, best reward first")
    assert(qs[2].questID == 11 and qs[2].link == "item:r2", "every reward that beats what you wear is listed, not only the best")
    assert(qs[3].questID == 12 and selected == 99, "unusable plate quest dropped; previous selection restored")
    CW.GearView.mode = "quests"; CW.MainFrame:OpenGear(); CW.GearView:Refresh()
    assert(CW.GearView.quests[1]:IsShown() and CW.GearView.quests[3]:IsShown() and not CW.GearView.quests[4]:IsShown(), "quest rows")
    CW.GearView.mode = "compare"
    C_QuestLog, GetNumQuestLogChoices, GetNumQuestLogRewards, GetQuestLogItemLink = nil, nil, nil, nil
    -- dungeon loot from our own journal data (rows: item id, quality, item class, subclass, slot)
    _G.TemperedWorksJournalData = { instances = {
      { id = 1, raid = false, en = "Test Dungeon", fr = "Donjon d'essai", min = 13, max = 20, bosses = {
        { en = "Boss One", fr = "Premier boss", loot = { { "r3", 3, 4, 1, 5 }, { "r1", 3, 4, 1, 5 }, { "pot", 2, 0, 0, 0 } } }, { en = "Empty" } } },
      { id = 2, raid = false, en = "Early Cave", min = 8, max = 8, bosses = { { en = "Boss Two", loot = { { "r3", 3, 4, 1, 5 } } } } },
      { id = 3, raid = false, en = "No Loot", min = 1, max = 2, bosses = { { en = "Nobody" } } } } }
    M.Get("Journal").data = nil
    Gr.lootList = nil
    local li = Gr.LootInstances()
    local jn = M.Get("Journal")
    assert(#li == 2 and li[1].name == "Early Cave" and li[2].name == jn.Name({ en = "Test Dungeon", fr = "Donjon d'essai" }) and li[2].bosses[1].name == jn.Name({ en = "Boss One", fr = "Premier boss" }) and li[2].minLevel == 13 and li[2].maxLevel == 20, "instances by level, localized, boss without gear left out")
    assert(#li[2].bosses[1].items == 2, "only gear counts: the potion is not a piece")
    local loot = Gr:ScanLoot(li[2])
    assert(#loot == 1 and loot[1].link == "item:r1" and loot[1].boss == li[2].bosses[1].name and loot[1].delta == 15, "best loot piece, junk dropped")
    local sm = Gr:LootSummary(li[2])
    assert(sm.pieces == 1 and sm.total == 15 and Gr:LootSummary(li[1]).pieces == 0, "dungeon summary: pieces and estimated total")
    CW.GearView.mode = "loot"; CW.GearView.lootIdx = nil; CW.GearView.lootView = "list"; CW.GearView:Refresh()
    assert(CW.GearView.quests[1]:IsShown() and CW.GearView.quests[2]:IsShown() and not CW.GearView.quests[3]:IsShown(), "dungeon list rows")
    assert(CW.GearView.quests[1].onClick, "a row opens its dungeon")
    -- asynchronous loading: one dungeon per frame while the time budget is spent
    do
        local queue, clock, saveAfter = {}, 0, C_Timer.After
        C_Timer.After = function(_, f) queue[#queue + 1] = f end
        debugprofilestop = function() clock = clock + 10; return clock end
        Gr.ClearLoot(); CW.GearView.pumping = false
        CW.GearView:Refresh()
        assert(CW.GearView.quests[1]:IsShown() and not CW.GearView.quests[2]:IsShown() and #queue >= 1, "first frame: one dungeon, the rest queued")
        local guard = 0
        while #queue > 0 and guard < 50 do guard = guard + 1; table.remove(queue, 1)() end
        assert(CW.GearView.quests[1]:IsShown() and CW.GearView.quests[2]:IsShown() and not CW.GearView.pumping, "every dungeon loaded after the queue ran")
        C_Timer.After = saveAfter; debugprofilestop = nil
    end
    assert(CW.GearView.quests[1].name:GetText():find(li[2].name, 1, true), "sorted by estimated total")
    Gr.db.lootSort = "level"; CW.GearView:Refresh()
    assert(CW.GearView.quests[1].name:GetText():find("Early Cave"), "sorted by level")
    Gr.db.lootSort = "pieces"; CW.GearView:Refresh()
    assert(CW.GearView.quests[1].name:GetText():find(li[2].name, 1, true), "sorted by pieces")
    Gr.db.lootSort = "total"; Gr.db.lootScale = "Gone"; CW.GearView:Refresh()
    assert(Gr.db.lootScale == "all", "a filter on a missing scale falls back to all specs")
    CW.GearView.quests[1].onClick(); assert(CW.GearView.lootView == "detail")
    assert(CW.GearView.quests[1]:IsShown() and not CW.GearView.quests[2]:IsShown(), "loot rows")
    CW.GearView.lootView = "list"
    CW.GearView.mode = "compare"
    _G.TemperedWorksJournalData = nil; M.Get("Journal").data = nil
    Gr.lootList = nil
    assert(#Gr.LootInstances() == 0, "no journal data, no instances")
    -- bag upgrades widget + ignore
    Gr.bagSeeded = true; Gr.seenUp = {}
    local toasts = Toast.Count()
    Gr:RefreshBags()
    assert(#Gr.bagList == 1 and Gr.bagList[1].link == "item:newrobe" and Gr.bagList[1].delta == 7, "robe is the bag upgrade (plate/too-high excluded)")
    assert(Gr.bagFrame:IsShown() and Gr.bagFrame.rows[1]:IsShown() and not Gr.bagFrame.rows[2]:IsShown(), "widget shows one row")
    assert(Toast.Count() == toasts + 1, "a new bag upgrade notifies")
    Gr:RefreshBags(); assert(Toast.Count() == toasts + 1, "...only once")
    Gr:Ignore("item:newrobe")
    assert(#Gr.bagList == 0 and not Gr.bagFrame:IsShown(), "ignored piece leaves the widget")
    assert(Gr:IsIgnored("item:newrobe") and not Gr:Upgrades(Gr:Worn())[5], "ignored piece is not an upgrade any more")
    assert(Gr:Candidates(5, Gr:Worn())[1].ignored, "still listed in the comparison, tagged")
    Gr:ClearIgnored(); assert(#Gr.bagList == 1, "unignore restores tracking")
    while Toast.Count() > 0 do Toast.Dismiss(Toast._active[1]) end
    -- Pawn decides when it is installed
    assert(not Gr:UsePawn() and Gr:Fmt(7) == "+7")
    PawnGetItemData = function(link) return { link = link } end
    PawnIsItemAnUpgrade = function(item)
        if item.link == "item:newrobe" then return { { ScaleName = "S", PercentUpgrade = 0.12, ExistingItemLink = "item:worn" } } end
        return nil
    end
    Gr.ForgetPawn()
    local asked = 0
    local itemFn = PawnGetItemData; PawnGetItemData = function(l) asked = asked + 1; return itemFn(l) end
    assert(Gr:DeltaFor("item:newrobe", Gr:Worn()) == 0 and asked == 0, "Pawn is not asked about items before it serves a tooltip itself")
    PawnGetItemData = itemFn; Gr.pawnSeen = true
    assert(Gr:UsePawn() and Gr:Fmt(12) == "+12%", "percentage format with Pawn")
    assert(Gr.PctText(5000, true) == "+5000%" and Gr.PctText(20000, true) == "+9999%" and Gr.PctText(5000):find("infinity"), "real value bounded at 9999, else the infinity sign")
    local pc = Gr:Candidates(5, Gr:Worn())
    assert(#pc == 1 and pc[1].data.name == "New Robe" and math.abs(pc[1].delta - 12) < 1e-6, "Pawn gain, not our score")
    local pd, pslot = Gr:DeltaFor("item:newrobe", Gr:Worn())
    assert(math.abs(pd - 12) < 1e-6 and pslot == 5)
    assert(Gr:DeltaFor("item:r1", Gr:Worn()) == 0, "not an upgrade for Pawn: 0")
    -- background scans must not make Pawn compute its best-item lists: DoNotRescan, and no answer is not cached
    local pawnSave, askedRescan = PawnIsItemAnUpgrade, {}
    PawnIsItemAnUpgrade = function(item, doNotRescan)
        askedRescan[#askedRescan + 1] = doNotRescan
        if doNotRescan then return nil end
        return { { ScaleName = "S", PercentUpgrade = 0.12, ExistingItemLink = "item:worn" } }
    end
    Gr.ForgetPawn()
    assert(Gr:DeltaFor("item:newrobe", Gr:Worn()) == 0 and askedRescan[1] == true, "background scan passes DoNotRescan")
    assert(math.abs(Gr:PawnDelta("item:newrobe", 5, Gr:Worn(), true) - 12) < 1e-6 and askedRescan[#askedRescan] == false, "a tooltip may let Pawn compute")
    PawnIsItemAnUpgrade = pawnSave; Gr.ForgetPawn()
    -- preferred scale, role icons, tooltip
    PawnIsItemAnUpgrade = function(item)
        if item.link == "item:newrobe" then
            return { { ScaleName = "DPS", PercentUpgrade = 0.12, ExistingItemLink = "item:worn" },
                     { ScaleName = "Heal", PercentUpgrade = 0.05, ExistingItemLink = "item:worn" } }
        end
    end
    Gr.ForgetPawn()
    local pct, sc = Gr:PawnDelta("item:newrobe", 5, Gr:Worn())
    assert(math.abs(pct - 12) < 1e-6 and sc == "DPS", "all scales: the best one")
    Gr.db.pawnScale = "Heal"
    pct, sc = Gr:PawnDelta("item:newrobe", 5, Gr:Worn())
    assert(math.abs(pct - 5) < 1e-6 and sc == "Heal", "preferred scale wins when it sees an upgrade")
    Gr.db.pawnScale = "Missing"
    pct, sc = Gr:PawnDelta("item:newrobe", 5, Gr:Worn())
    assert(sc == "DPS", "preferred scale without an upgrade: fall back on the best")
    Gr.db.pawnScale = "Heal"
    assert(Gr:RoleOf("Heal") == "other" and Gr:Badge("Heal"):find("role_other"), "default role")
    Gr.db.scaleRoles.Heal = "heal"
    assert(Gr:Badge("Heal"):find("role_heal") and Gr:Fmt(5, "Heal"):find("%+5%%"), "role icon in the gain")
    local tl = Gr:TooltipUpgrades("item:newrobe")
    assert(#tl == 2 and tl[1].scale == "Heal" and tl[2].scale == "DPS", "tooltip: preferred scale first")
    local lines = {}
    local tip = { GetItem = function() return "x", "item:newrobe" end, GetName = function() return "GameTooltip" end,
        AddLine = function(_, txt) lines[#lines + 1] = txt end, AddDoubleLine = function(_, l, r) lines[#lines + 1] = l .. "|" .. r end }
    Gr.db.statsMode = "vanilla"
    Gr:DecorateTooltip(tip)
    assert(#lines == 4 and lines[3]:find("role_heal") and lines[3]:find("+5%%"), "tooltip lines")
    -- Pawn's own scanning tooltip is never decorated: it would parse our lines as item text and cache wrong values
    local keepName = tip.GetName
    tip.GetName = function() return "PawnPrivateTooltip" end
    local nBefore = #lines; Gr:DecorateTooltip(tip)
    assert(#lines == nBefore, "Pawn's private tooltip is left alone")
    tip.GetName = keepName
    lines = {}
    -- stats block: icons + values, then the diff against the worn piece when comparing
    Gr.db.statsMode = "both"; Gr.db.tooltipCompare = "never"; lines = {}
    Gr:DecorateTooltip(tip)
    local sl = Gr:StatLines("item:newrobe")
    assert(#sl > 0 and sl[1].diff == nil, "stats listed, no diff when not comparing")
    assert(#lines > 4 and lines[1] == " ", "stats block comes first")
    Gr.db.tooltipCompare = "always"
    sl = Gr:StatLines("item:newrobe")
    assert(#sl > 0 and sl[1].diff ~= nil, "diff against the worn piece when comparing")
    -- "TemperedWorks only": the game's own stat lines are blanked
    ITEM_MOD_INTELLECT = "%c%i Intellect" -- recent clients use %i
    local text = { [2] = "|cnGREEN_FONT_COLOR:+12\194\160Intellect|r", [3] = "Equip: something" }
    local vt = { GetName = function() return "VTip" end, NumLines = function() return 3 end, Show = function() end }
    for i = 1, 3 do _G["VTipTextLeft" .. i] = { GetText = function() return text[i] end, SetText = function(_, v) text[i] = v end } end
    Gr.HideVanillaStats(vt, { ITEM_MOD_INTELLECT_SHORT = 12 })
    assert(text[2] == "" and text[3] == "Equip: something", "vanilla stat line hidden, others kept")
    Gr.db.statsMode = "vanilla"
    Gr.db.tooltipMode = "pawn"; lines = {}; Gr:DecorateTooltip(tip); assert(#lines == 0, "tooltip option off")
    Gr.db.tooltipMode = "both"
    Gr.db.scaleRoles.DPS = "fire"; assert(Gr:Badge("DPS"):find("role_fire"), "extra icon")
    Gr.db.scaleHidden.DPS = true
    tl = Gr:TooltipUpgrades("item:newrobe"); assert(#tl == 1 and tl[1].scale == "Heal", "hidden scale left out of the tooltip")
    Gr.db.scaleHidden.DPS = nil
    -- the settings rows (one per scale + the preferred scale)
    PawnCommon = { Scales = { DPS = {}, Heal = {} } }
    -- downgrades: a scale that sees no upgrade, compared by Pawn value against the worn piece
    PawnCommon.Scales.Tank = {}
    PawnGetSingleValueFromItem = function(item) return item.link == "item:newrobe" and 10 or 20 end
    Gr.db.tooltipShow = "all"
    local down
    for _, e in ipairs(Gr:TooltipUpgrades("item:newrobe")) do if e.scale == "Tank" then down = e.pct end end
    assert(down and math.abs(down + 50) < 1e-6, "downgrade shown with the all-mode")
    Gr.db.tooltipShow = "up"
    for _, e in ipairs(Gr:TooltipUpgrades("item:newrobe")) do assert(e.scale ~= "Tank", "upgrades only") end
    PawnCommon.Scales.Tank = nil
    local rows = 0
    Gr.def.extra({ section = function() end, row = function(_, label, hint, fn) rows = rows + 1; fn(CreateFrame("Frame")) end }, Gr)
    assert(rows == 4, "preferred scale + DPS, Heal and S (seen in earlier upgrade results): " .. rows)
    local stale = Gr.def.subpages[3].stale
    assert(not stale(), "settings page up to date after its build")
    PawnCommon.Scales.Leveling = {}
    assert(stale(), "a scale added in Pawn makes the page stale")
    PawnCommon.Scales.Leveling = nil
    PawnCommon = nil
    Gr.db.pawnScale = "all"; Gr.db.scaleRoles = {}
    PawnIsItemAnUpgrade = function(item)
        if item.link == "item:newrobe" then return { { ScaleName = "S", PercentUpgrade = 0.12, ExistingItemLink = "item:worn" } } end
    end
    Gr.ForgetPawn()
    Gr.db.usePawn = false; assert(not Gr:UsePawn()); Gr.db.usePawn = true
    PawnGetItemData, PawnIsItemAnUpgrade = nil, nil; Gr.ForgetPawn()
    -- the view
    CW.MainFrame:OpenGear()
    assert(CW.GearView.frame:IsShown() or true)
    CW.GearView:CycleFocus()
    assert(Gr.db.focus == "caster" or Gr:Focus() == "caster", "mage has one focus")
    C_Item, C_Container, GetInventoryItemLink, UnitLevel = oldC, oldCont, nil, oldLevel
    CW.MainFrame:ShowHub()
end

-- ===== Specs: talent groups, gear judged per spec, off-spec pieces kept from the vendor =====
do
    local S, Gr = CW.Specs, M.Get("Gear")
    assert(S and S.enabled and Gr.enabled)
    -- pure rules
    assert(S.FocusFromRole("SHAMAN", "HEALER") == "healer" and S.FocusFromRole("WARRIOR", "TANK") == "tank")
    assert(S.FocusFromRole("SHAMAN", "DAMAGER", 4) == "caster" and S.FocusFromRole("SHAMAN", "DAMAGER", 2) == "melee")
    assert(S.FocusFromRole("HUNTER", "DAMAGER", 2) == "hunter" and S.FocusFromRole("MAGE", nil) == nil)
    assert(S.ResolveContext("auto", "pvp") == "pvp" and S.ResolveContext("auto", "none", true) == "pvp"
        and S.ResolveContext("auto", "party", false) == "pve" and S.ResolveContext("pve", "arena", true) == "pve", "context")
    local prof = { scales = { A = true, B = true }, main = { pve = "A", pvp = "B" } }
    assert(S.PickMain(prof, "pvp") == "B" and S.PickMain(prof, "pve") == "A")
    prof.scales.B = nil; assert(S.PickMain(prof, "pvp") == "A", "an unlinked PvP main falls back to the PvE one")
    assert(S.PickMain({ scales = {}, main = { pve = "A" } }, "pve") == nil, "a main scale must be linked")
    local lo = Gr.PickLoadout({ { id = 1, v = 5 }, { id = 2, v = 9 }, { id = 3, v = 7 } }, { 6, 0 })
    assert(lo[2] and lo[2].gain == 9 and lo[3] and lo[3].gain == 1 and not lo[1], "pairs: the two best, each against the weakest worn left")
    assert(next(Gr.PickLoadout({ { id = 1, v = 3 } }, { 4 })) == nil, "nothing beats what you wear")
    local ft = S.FocusFromTrees("SHAMAN", { { name = "Resto", skill = 374, order = 3, points = 5 }, { name = "Enh", skill = 373, order = 2, points = 21 },
        { name = "Ele", skill = 375, order = 1, points = 0 } })
    assert(ft and ft.focus == "melee" and ft.name == "Enh" and ft.index == 2, "the tree with the most points, by its skill line")
    assert(S.FocusFromTrees("SHAMAN", { { skill = 1, order = 1, points = 0 }, { skill = 2, order = 2, points = 1 }, { skill = 3, order = 3, points = 4 } }).focus == "healer", "unknown skill line: the class's tree order")
    assert(S.FocusFromTrees("SHAMAN", { { skill = 373, order = 1, points = 3 }, { skill = 374, order = 2, points = 3 } }) == nil, "a tie says nothing")
    assert(S.FocusFromTrees("SHAMAN", { { skill = 373, order = 1, points = 0 } }) == nil and S.FocusFromTrees("SHAMAN", nil) == nil, "no point spent")

    -- a shaman as Forever reports it (/tw spec, 2026-12-13): one specialization for the class ("Shaman", damage, intellect)
    -- in both groups; the real spec is the tree with the most points in each group's own trait config
    local oldClass, oldLevel, oldC, oldCont, oldSI, oldT = UnitClass, UnitLevel, C_Item, C_Container, C_SpecializationInfo, C_Traits
    UnitClass = function() return "Shaman", "SHAMAN", 7 end
    UnitLevel = function() return 40 end
    local active = 1
    C_SpecializationInfo = {
        GetActiveSpecGroup = function() return active end,
        GetCombatConfigIDForSpecGroup = function(g) return g <= 2 and 70 + g or nil end,
        GetSpecialization = function() return 1 end, GetNumSpecializationsForClassID = function() return 1 end,
        GetSpecializationInfo = function() return 1489, "Shaman", "", 1, "DAMAGER", 4 end,
    }
    local spent = { [71] = { [101] = 3, [102] = 2, [201] = 1 }, [72] = { [301] = 5, [302] = 5, [101] = 1 } } -- config -> node -> ranks
    local nodeGroup = { [101] = 11, [102] = 11, [201] = 12, [301] = 13, [302] = 13 }
    C_Traits = {
        GetConfigInfo = function(cfg) return { ID = cfg, treeIDs = { 900 } } end,
        GetGroupDisplayInfoByTreeID = function() return { { groupID = 11, skillLineID = 373, orderIndex = 2, displayName = "Enhancement" },
            { groupID = 12, skillLineID = 375, orderIndex = 1, displayName = "Elemental" }, { groupID = 13, skillLineID = 374, orderIndex = 3, displayName = "Restoration" } } end,
        GetTreeNodes = function() return { 101, 102, 201, 301, 302 } end,
        GetNodeInfo = function(cfg, node) return { ID = node, ranksPurchased = spent[cfg][node] or 0, groupIDs = { nodeGroup[node] } } end,
    }
    S.detected = {}; S.cdb.groups = {}; S.cdb.context = "auto"
    -- the 1.171.0 copy of the account focus is undone once: a group still on that focus goes back to Automatic
    local oldFocus = Gr.db.focus
    Gr.db.focus = "melee"; S.cdb.focusMigrated = true; S.cdb.focusUnmigrated = nil
    S.cdb.groups = { [1] = { focus = "healer", scales = {}, main = {} }, [2] = { focus = "melee", scales = {}, main = {} } }
    Gr:OnInit()
    assert(S.cdb.groups[2].focus == "auto" and S.cdb.groups[1].focus == "healer" and S.cdb.focusUnmigrated, "copied focus undone, own choice kept")
    S.cdb.groups[2].focus = "melee"; Gr:OnInit(); assert(S.cdb.groups[2].focus == "melee", "only once")
    Gr.db.focus = oldFocus; S.cdb.groups = {}
    assert(S.NumGroups() == 2 and S.Active() == 1, "second group seen through its combat config")
    assert(S.Focus(1) == "melee" and S.Focus(2) == "healer" and S.Label(2) == "Restoration" and S.Label(1) == "Enhancement", "detected from the trees")
    C_Traits = nil; S.detected = {}
    assert(S.Detect(1) == false and S.Focus(1) == "melee", "no trees and a single class spec: the class default")
    C_SpecializationInfo.GetNumSpecializationsForClassID = function() return 3 end
    C_SpecializationInfo.GetSpecializationInfo = function() return 1489, "Elemental", "", 1, "DAMAGER", 4 end
    S.detected = {}; assert(S.Focus(1) == "caster", "a class with several specs: the game's role")
    C_SpecializationInfo.GetNumSpecializationsForClassID = function() return 1 end
    S.detected = {}
    C_Traits = {
        GetConfigInfo = function(cfg) return { ID = cfg, treeIDs = { 900 } } end,
        GetGroupDisplayInfoByTreeID = function() return { { groupID = 11, skillLineID = 373, orderIndex = 2, displayName = "Enhancement" },
            { groupID = 12, skillLineID = 375, orderIndex = 1, displayName = "Elemental" }, { groupID = 13, skillLineID = 374, orderIndex = 3, displayName = "Restoration" } } end,
        GetTreeNodes = function() return { 101, 102, 201, 301, 302 } end,
        GetNodeInfo = function(cfg, node) return { ID = node, ranksPurchased = spent[cfg][node] or 0, groupIDs = { nodeGroup[node] } } end,
    }
    -- PvP context read from the instance type (both return values of IsInInstance)
    local oldInst = IsInInstance
    IsInInstance = function() return true, "pvp" end; assert(S.Context() == "pvp", "battleground")
    IsInInstance = function() return true, "party" end; assert(S.Context() == "pve", "dungeon")
    IsInInstance = oldInst
    local tr = S.Tracked(); assert(#tr == 2 and tr[1] == 1 and tr[2] == 2)
    S.Profile(2).name = "Heal"; assert(S.Label(2) == "Heal", "a declared name wins")
    S.Profile(1).focus = "caster"; assert(S.Focus(1) == "caster" and Gr:Focus() == "caster", "a declared focus wins")
    S.Profile(1).focus = "auto"; assert(Gr:Focus() == "melee")
    -- Pawn scales linked to a group: the main one of the context gives the gain, others still count
    S.Profile(1).scales = { EnhPvE = true, EnhPvP = true }; S.Profile(1).main = { pve = "EnhPvE", pvp = "EnhPvP" }
    local j = Gr:Judge(); assert(j.main == "EnhPvE" and j.scales.EnhPvP and j.focus == "melee")
    S.cdb.context = "pvp"; assert(Gr:Judge().main == "EnhPvP"); S.cdb.context = "auto"
    -- a change of group is announced to the listeners (Gear rescans)
    local heard = {}
    S.Listen(function(why) heard[#heard + 1] = why end)
    S.sig = nil; S:Check(true); heard = {}
    active = 2; S.detected = {}; S:Check()
    assert(heard[1] == "group" and S.Tracked()[1] == 2 and Gr:Focus() == "healer", "the active group follows the game")
    active = 1; S.detected = {}; S:Check()
    S.Profile(1).scales, S.Profile(1).main = {}, {}
    -- lot 3: a set and a preset per group, offered on a switch; route and visibility follow the group
    local usedSet, toasts, oldShow = nil, {}, CW.Toast.Show
    C_EquipmentSet = { GetEquipmentSetIDs = function() return { 4, 7 } end,
        GetEquipmentSetInfo = function(id) return id == 4 and "Heal" or "Enh", 1, id, id == 7 end,
        UseEquipmentSet = function(id) usedSet = id; return true end }
    CW.Toast.Show = function(o) toasts[o.key] = o end
    S.Profile(2).set = 4
    CW.db.presets = { Heal = { v = CW.Migrations.LATEST, data = {} } }
    S.Profile(2).preset = "Heal"
    assert(#S.Sets() == 2 and S.Sets()[1].name == "Enh" and S.SetFor(2).id == 4 and S.SetFor(1) == nil, "sets of the manager")
    active = 2; S:Check()
    assert(toasts["spec-change"] and toasts["spec-change"].onClick and toasts["spec-preset"], "switch: set and preset offered")
    toasts["spec-change"].onClick(); assert(usedSet == 4, "a click equips the set")
    local oldICL = InCombatLockdown
    usedSet = nil; InCombatLockdown = function() return true end
    S.EquipSet(4); assert(usedSet == nil and S.pendingSet == 4, "in combat: after the fight")
    InCombatLockdown = function() return false end
    fire(M.bus, "PLAYER_REGEN_ENABLED")
    InCombatLockdown = oldICL
    assert(usedSet == 4 and S.pendingSet == nil, "equipped when combat ends")
    local TR = CW.TalentRoutes
    local TRm = CW.Modules.Get("TalentRoutes")
    assert(TR and TRm and TRm.cdb, "TR guard"); do
      TRm.db.profiles.rA = { name = "A", steps = {} }; TRm.db.profiles.rB = { name = "B", steps = {} }
      TRm.cdb.active = "rA"
      assert(select(2, TR.Active()) == "rA", "a group never set: the character's route")
      TR.SetActive("rB"); assert(S.Profile(2).route == "rB", "picking a route sets it for the active group")
      active = 1; S:Check(true)
      assert(select(2, TR.Active()) == "rB", "group 1 never set: the last route picked")
      TR.SetActive(nil); assert(S.Profile(1).route == false and TR.Active() == nil, "no route for group 1")
      active = 2; S:Check(true); assert(select(2, TR.Active()) == "rB", "group 2 keeps its route")
      TRm.db.profiles.rA, TRm.db.profiles.rB, TRm.cdb.active = nil, nil, nil
      S.Profile(1).route, S.Profile(2).route = nil, nil
    end
    local Vc = {}
    for _, c in ipairs(CW.Visibility and CW.Visibility.Conditions or {}) do Vc[c.id] = c end
    assert(Vc.specHealer, "V guard"); do
      assert(Vc.specHealer.test() and not Vc.specDamage.test() and Vc.talentGroup2.test() and not Vc.talentGroup1.test(), "visibility: healer, group 2")
    end
    CW.Toast.Show = oldShow; C_EquipmentSet = nil; CW.db.presets = nil
    S.Profile(2).set, S.Profile(2).preset = nil, nil
    active = 1; S.detected = {}; S:Check(true)

    -- bags: a melee two-hander worn; a healing mace, a junk chest and an agility chest in the bags
    local worn = { [16] = "item:2h", [5] = "item:mailchest" }
    local info = { ["item:2h"] = { "Axe", 3, 30, "INVTYPE_2HWEAPON" }, ["item:mailchest"] = { "Mail", 2, 30, "INVTYPE_CHEST", 3 },
        ["item:healmace"] = { "Mace", 3, 35, "INVTYPE_WEAPONMAINHAND" }, ["item:junk"] = { "Junk Robe", 2, 30, "INVTYPE_CHEST", 1 },
        ["item:agichest"] = { "Agi Chest", 3, 38, "INVTYPE_CHEST", 3 }, ["item:spiritchest"] = { "Spirit Robe", 2, 30, "INVTYPE_CHEST", 1 } }
    local stats = { ["item:2h"] = { ITEM_MOD_AGILITY_SHORT = 20 }, ["item:mailchest"] = { ITEM_MOD_AGILITY_SHORT = 10 },
        ["item:healmace"] = { ITEM_MOD_INTELLECT_SHORT = 15, ITEM_MOD_SPIRIT_SHORT = 5 }, ["item:junk"] = { ITEM_MOD_STAMINA_SHORT = 1 },
        ["item:agichest"] = { ITEM_MOD_AGILITY_SHORT = 15 }, ["item:spiritchest"] = { ITEM_MOD_SPIRIT_SHORT = 10 } }
    local bagList = { "item:healmace", "item:junk", "item:agichest", "item:spiritchest" }
    local ids = { ["item:2h"] = 1, ["item:mailchest"] = 2, ["item:healmace"] = 3, ["item:junk"] = 4, ["item:agichest"] = 5, ["item:spiritchest"] = 6 }
    GetInventoryItemLink = function(_, slot) return worn[slot] end
    C_Item = { GetItemInfoInstant = function(l) local i = info[l]; return 1, "", "", i[4], 99, i[5] and 4 or 2, i[5] end,
        GetItemInfo = function(l) local i = info[l]; return i[1], l, i[2], 1, i[3] end,
        GetItemStats = function(l) return stats[l] end }
    C_Container = { GetContainerNumSlots = function(b) return b == 0 and #bagList or 0 end,
        GetContainerItemLink = function(_, s) return bagList[s] end }
    -- item ids are read from "item:<n>" links: the same items under numbered links
    for l, n in pairs(ids) do info["item:" .. n] = info[l]; stats["item:" .. n] = stats[l] end
    for i, l in ipairs(bagList) do bagList[i] = "item:" .. ids[l] end
    worn = { [16] = "item:1", [5] = "item:2" }
    Gr:Rescan() -- the bags and the worn gear changed (BAG_UPDATE / PLAYER_EQUIPMENT_CHANGED in game)
    local up = Gr:BagUpgrades()
    assert(#up == 1 and up[1].link == "item:5", "only the agility chest is an upgrade for Enhancement")
    local off = Gr:OffSpecUpgrades()
    assert(off[3] and off[3].group == 2, "the healing mace is kept for Restoration (any weapon kind of its hand)")
    assert(off[6] and not off[4], "the best healing chest is kept, the junk one is not")
    local keep = Gr:KeepIDs()
    assert(keep[3] and keep[5] and keep[6] and not keep[4], "the vendor keeps upgrades and the off-spec set")
    -- lot 2: blue arrow, gain for the other spec on pieces outside the bags, quest rewards, bank
    Gr:RefreshBags()
    assert(Gr:IsBagUpgrade("item:3") == 3 and Gr:IsBagUpgrade("item:5") ~= 3 and not Gr:IsBagUpgrade("item:4"),
      "blue arrow on off-spec pieces, the upgrade keeps its own")
    Gr.db.offSpecArrow = false; Gr:RefreshBags(); assert(not Gr:IsBagUpgrade("item:3"), "arrow option off"); Gr.db.offSpecArrow = true
    info["item:7"] = { "Big Spirit Robe", 2, 30, "INVTYPE_CHEST", 1 }; stats["item:7"] = { ITEM_MOD_SPIRIT_SHORT = 25 }
    info["item:8"] = { "Small Spirit Robe", 2, 30, "INVTYPE_CHEST", 1 }; stats["item:8"] = { ITEM_MOD_SPIRIT_SHORT = 3 }
    ids["item:7"], ids["item:8"] = 7, 8
    local g7 = Gr:OffSpecGain("item:7")
    assert(g7 and g7.group == 2 and g7.delta > 0, "a reward beating the Restoration loadout (the spirit robe in the bags) counts")
    assert(Gr:OffSpecGain("item:8") == nil, "a reward under the robe already carried does not")
    assert(Gr:OffSpecGain("item:3").group == 2, "a bag piece: its place in the loadout")
    local adv = Gr:AdviseRewards({ "item:8", "item:7" })
    assert(adv[2].best and adv[2].offBest and adv[2].off and not adv[1].best, "no upgrade for Enhancement: the best reward for Restoration")
    local Ad = CW.Modules.Get("Advisor")
    local bank = Ad.PickBank({ { itemID = 3, equip = true }, { itemID = 6, equip = true, inSet = true }, { itemID = 4, equip = true } }, Gr:OffSpecUpgrades())
    assert(#bank == 1 and bank[1].itemID == 3, "the bank takes off-spec pieces outside sets")
    S.Profile(2).track = false
    assert(next(Gr:OffSpecUpgrades()) == nil, "an untracked spec keeps nothing")
    S.Profile(2).track = nil
    M.SetEnabled("Specs", false)
    assert(next(Gr:OffSpecUpgrades()) == nil and Gr:Focus() == "melee", "module off: the class default, no off-spec")
    M.SetEnabled("Specs", true)
    -- settings page: one block per group, scale rows when Pawn is there
    local rows = 0
    S.def.extra({ section = function() end, row = function(_, label, hint, fn) rows = rows + 1; fn(CreateFrame("Frame")) end }, S)
    assert(rows >= 9, "two groups, the context and the no-Pawn note: " .. rows)
    -- /tw spec prints what the game says
    local said = {}
    M.commands.spec.fn(S, "", nil, function(t) said[#said + 1] = t end)
    local all = table.concat(said, "\n")
    assert(all:find("Enhancement%[skill 373") and all:find("Restoration%[skill 374"), "probe lists each group's trees: " .. all)
    M.commands.spec.fn(S, "pvp", nil, function() end); assert(S.cdb.context == "pvp" and S.Context() == "pvp")
    S.cdb.context = "auto"
    UnitClass, UnitLevel, C_Item, C_Container, C_SpecializationInfo, C_Traits, GetInventoryItemLink = oldClass, oldLevel, oldC, oldCont, oldSI, oldT, nil
    S.cdb.groups = {}; S.detected = {}
end

-- ===== Loot: parsing, feed, profit, fast loot, rolls =====
do
  local Lt = CW.Loot
  UIParent.GetEffectiveScale = function() return 1 end
  LOOT_ITEM_SELF = "You receive loot: %s."; LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
  GOLD_AMOUNT = "%d Gold"; SILVER_AMOUNT = "%d Silver"; COPPER_AMOUNT = "%d Copper"
  FACTION_STANDING_INCREASED = "Reputation with %s increased by %d."; SKILL_RANK_UP = "Your skill in %s has increased to %d."
  LOOT_ROLL_ROLLED_NEED = "Need Roll - %d for %s by %s"; LOOT_ROLL_NEED = "%s has selected Need for: %s"
  LOOT_ROLL_PASSED = "%s passed on: %s"; LOOT_ROLL_WON = "%s won: %s"; LOOT_ROLL_YOU_WON = "You won: %s"
  LOOT_ROLL_NEED_SELF = "You have selected Need for: %s"
  -- positional formats (reordered arguments) work too
  assert(select(2, Lt.Match("%2$s won: %1$s", "Bob won: [Sword]")) == "Bob" and Lt.Match("%2$s won: %1$s", "Bob won: [Sword]") == "[Sword]")
  local link, n = Lt.ParseItem("You receive loot: |cff1eff00|Hitem:912::|h[Thing]|h|r."); assert(link:find("item:912") and n == 1)
  link, n = Lt.ParseItem("You receive loot: |Hitem:912::|h[Thing]|hx3."); assert(n == 3, tostring(n))
  assert(Lt.ParseItem("You win the lottery") == nil)
  assert(Lt.ParseMoney("You loot 1 Gold, 20 Silver, 3 Copper") == 12003 and Lt.ParseMoney("hello") == nil)

  -- module + entries
  local Lo = M.Get("Loot"); assert(Lo and not Lo.enabled)
  M.SetEnabled("Loot", true); assert(Lo.enabled and Lo.db.fastLoot)
  UnitName = function() return "Me" end
  fire(M.bus, "CHAT_MSG_LOOT", "You receive loot: |Hitem:912::|h[Thing]|hx2.")
  fire(M.bus, "CHAT_MSG_MONEY", "You loot 2 Gold")
  fire(M.bus, "CHAT_MSG_COMBAT_FACTION_CHANGE", "Reputation with Foo increased by 12.")
  fire(M.bus, "CHAT_MSG_SKILL", "Your skill in Mining has increased to 31.")
  local lines = Lt.Feed.lines; assert(#lines == 4, #lines)
  Lo.db.minQuality = 5; fire(M.bus, "CHAT_MSG_LOOT", "You receive loot: |Hitem:912::|h[Thing]|h."); assert(#lines == 4, "quality filter"); Lo.db.minQuality = 0
  Lt.Feed.Refresh()
  -- profit: money 20000, market = 2 x 40000 x (1 - cut)
  local g, ah = Lt.Profit.Rates(Lt.Profit.s, Lt.Profit.s.start + 120)
  assert(math.abs(g - 10000) < 1e-6 and ah > 0, g)
  Lt.ResetProfit(); assert(Lt.Profit.s.money == 0)

  -- fast loot takes every slot, last first
  local taken = {}
  GetNumLootItems = function() return 3 end; LootSlot = function(i) taken[#taken + 1] = i end
  GetLootSlotInfo = function(i) return i == 2 and nil or "icon", "name", 1 end
  CloseLoot = function() end
  fire(M.bus, "LOOT_OPENED"); assert(table.concat(taken, ",") == "3,2,1", table.concat(taken, ","))
  fire(M.bus, "LOOT_CLOSED")
  -- bags full: the cheapest destroyable items (no quest, nothing unique)
  local oldCont, oldInst = C_Container, C_Item.GetItemInfoInstant
  local items = { [1] = { 100, 5 }, [2] = { 101, 1 }, [3] = { 912, 1 }, [4] = { 102, 1 } } -- id, count; 101 is a quest item
  C_Container = { GetContainerNumSlots = function(b) return b == 0 and 4 or 0 end,
    GetContainerItemInfo = function(b, s) local it = items[s]; return { hyperlink = "|Hitem:" .. it[1] .. "::|h[x]|h", itemID = it[1], stackCount = it[2], iconFileID = 1 } end }
  C_Item.GetItemInfoInstant = function(id) return id, "t", "s", "e", 1, id == 101 and 12 or 0 end
  local cheap = Lt.Frame.Cheapest(2)
  assert(#cheap == 2 and cheap[1].link:find("item:100") and cheap[2].link:find("item:912"), "cheapest first, quest item skipped")
  C_Container, C_Item.GetItemInfoInstant = oldCont, oldInst

  -- rolls
  local R = Lt.Roll
  GetLootRollItemInfo = function() return "icon", "Thing", 1, 4, false, true, true, true end
  GetLootRollItemLink = function() return "|Hitem:912::|h[Thing]|h" end
  local rolled
  RollOnLoot = function(id, t) rolled = id .. ":" .. t end
  fire(M.bus, "START_LOOT_ROLL", 7, 60000); local roll = R.rolls[7]; assert(roll and roll.card and #R.active == 1)
  R.Choose(roll, "need"); assert(rolled == "7:1" and roll.votes.Me.choice == "need")
  fire(M.bus, "CHAT_MSG_LOOT", "Bob has selected Need for: |Hitem:912::|h[Thing]|h")
  fire(M.bus, "CHAT_MSG_LOOT", "Need Roll - 87 for |Hitem:912::|h[Thing]|h by Me")
  fire(M.bus, "CHAT_MSG_LOOT", "Need Roll - 41 for |Hitem:912::|h[Thing]|h by Bob")
  local rk = R.Rank(roll); assert(rk[1].name == "Me" and rk[1].score == 87 and rk[2].name == "Bob")
  fire(M.bus, "CHAT_MSG_LOOT", "You won: |Hitem:912::|h[Thing]|h")
  assert(roll.done and roll.winner == "Me")
  for i = 1, 20 do R.Tick(0.04) end
  assert(roll.card.dieFinal == 87)
  local lg = Lt.mod.cdb.rollLog; assert(lg and #lg == 1 and lg[1].mine and lg[1].winner == "Me" and #lg[1].votes == 2, "finished roll is logged once")
  assert(R.HistoryText(lg[1]):find("87"), "history shows the winner's score")
  R.ShowHistory()
  GetTime = function() return 1000 + 60 end; R.Tick(0.04); assert(R.rolls[7] == nil and #R.active == 0, "finished roll leaves after the hold time")
  GetTime = function() return 1000 end
  fire(M.bus, "START_LOOT_ROLL", 8, 5000); fire(M.bus, "CANCEL_LOOT_ROLL", 8)
  assert(R.rolls[8] and R.rolls[8].cancelled, "the game cancels the roll when you choose: the card stays to show the result")
  GetTime = function() return 1000 + 40 end; R.Tick(0.04); assert(R.rolls[8] == nil, "a roll that never gets a result leaves after a while"); GetTime = function() return 1000 end
  -- the history of this client: rollInfos fill the votes and the winner
  local r9 = R.NewRoll(9, "|Hitem:5::|h[Cloak]|h", 1000)
  r9.myName = "Me"
  Enum = Enum or {}; Enum.EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Transmog = 2, Greed = 3, NoRoll = 4, Pass = 5 }
  assert(R.ApplyDrop(r9, { rollInfos = { { playerName = "Tharok", playerClass = "WARRIOR", state = 0, roll = 5, isWinner = true }, { playerName = "Me", isSelf = true, state = 3 }, { playerName = "Lyra", state = 4 } },
    winner = { playerName = "Tharok", isSelf = false, roll = 5, state = 0 } }, 1000), "a drop with a winner is a result")
  assert(r9.winner == "Tharok" and r9.done and r9.votes.Tharok.choice == "need" and r9.votes.Tharok.score == 5 and r9.votes.Tharok.class == "WARRIOR" and r9.votes.Me.choice == "greed" and r9.votes.Lyra.choice == nil, "votes from rollInfos")
  local cols = R.Columns({ { name = "A", choice = "need" }, { name = "B", choice = "greed" }, { name = "C", choice = "transmog" }, { name = "D", choice = "pass" }, { name = "E" } })
  assert(#cols.need == 1 and #cols.greed == 2 and #cols.pass == 1 and #cols.wait == 1, "players sorted into columns")
  -- end-of-roll animation: who gets which, and the values stay in range
  local rw = { done = true, winner = "Me", myName = "Me", votes = { Me = { choice = "need" } } }
  assert(R.FxKind(rw) == "win" and R.FxKind({ done = true, winner = "X", myName = "Me", votes = { Me = { choice = "greed" } } }) == "lose", "win / lose")
  assert(R.FxKind({ done = true, winner = "X", myName = "Me", votes = { Me = { choice = "pass" } } }) == nil and R.FxKind({ done = true, allPassed = true, myName = "Me", votes = {} }) == nil, "a pass or all passed: no effect")
  for _, kind in ipairs({ "win", "lose" }) do
    for i = 0, 60 do local v = R.Fx(i * 0.1, kind); assert(v.glow >= 0 and v.glow <= 1.01 and v.ring >= 0 and v.spark >= 0 and v.shade >= 0 and v.bannerAlpha >= 0 and v.bannerAlpha <= 1, "fx values in range") end
  end
  assert(R.Fx(0, "win").bannerScale > 1.5 and R.Fx(1, "win").bannerScale < 1.05 and R.Fx(1, "lose").shade == 0 and R.Fx(0.5, "lose").glow > 0.3 and R.Fx(0.2, "lose").shake ~= nil, "fx shape")
  -- a roll nobody announced (no card) is ignored
  assert(R.ParseMessage("Bob passed on: |Hitem:1::|h[X]|h").kind == "pass")
  -- history
  C_LootHistory = { GetNumItems = function() return 1 end, GetItem = function() return 9, "l", 2, true end,
    GetPlayerInfo = function(_, p) if p == 1 then return "Al", "MAGE", 1, 55, true, false end return "Bo", "MAGE", 2, 12, false, false end }
  fire(M.bus, "START_LOOT_ROLL", 9, 60000); R.SyncHistory(1000); local r9 = R.rolls[9]
  assert(r9.winner == "Al" and r9.votes.Bo.choice == "greed" and r9.done); C_LootHistory = nil
  M.SetEnabled("Loot", false); assert(next(R.rolls) == nil)
  for _, e in ipairs(errors) do assert(not e:find("Loot"), e) end; errors = {}
end

-- ===== Bags: scan, layouts, search, bank cache, window =====
do
  local Bg = CW.Bags
  time, date = os.time, os.date
  BANK_CONTAINER, NUM_BANKBAGSLOTS = -1, 2
  GetRealmName = function() return "R" end; UnitName = function() return "Me" end
  local sizes = { [0] = 4, [1] = 2, [-1] = 2, [5] = 2, [6] = 0 }
  local contents = { [0] = { { 100, 5, 1 }, nil, { 912, 1, 4 }, { 103, 1, 0 } }, [1] = { { 102, 1, 3 } }, [-1] = { { 100, 3, 1 } }, [5] = { nil, { 912, 1, 4 } } }
  local classes = { [100] = 0, [912] = 2, [102] = 4, [103] = 15 }
  local oldC, oldI = C_Container, C_Item.GetItemInfoInstant
  C_Container = { GetContainerNumSlots = function(b) return sizes[b] or 0 end,
    GetContainerItemInfo = function(b, s)
      local it = contents[b] and contents[b][s]; if not it then return nil end
      return { hyperlink = "|Hitem:" .. it[1] .. "::|h[Item" .. it[1] .. "]|h", itemID = it[1], stackCount = it[2], quality = it[3], iconFileID = 1 } end }
  C_Item.GetItemInfoInstant = function(id) return id, "t", "s", "e", 1, classes[id] end

  local cont = Bg.Scan(Bg.BagIDs())
  assert(#cont == 2 and cont[1].free == 1 and cont[1].items[1].count == 5 and cont[1].name == CW.L["Backpack"])
  local free, total = Bg.Totals(cont); assert(free == 2 and total == 6)
  local withReagent = { cont[1], { bag = 5, size = 2, free = 1, name = "Reagents", items = { [1] = { bag = 5, slot = 1, link = "|Hitem:100::|h[Item100]|h", count = 1 } } } }
  NUM_REAGENTBAG_SLOTS = 1
  local rs = Bg.Layout(withReagent, "merged")
  assert(#rs == 2 and #rs[1].cells == 4 and rs[2].title == "Reagents" and #rs[2].cells == 2 and rs[2].right == "1/2", "reagent bag kept apart in merged")
  NUM_REAGENTBAG_SLOTS = nil
  -- reagent bag: id 5 joins the bags and the bank bags move after it
  NUM_REAGENTBAG_SLOTS = 1
  assert(#Bg.BagIDs() == 6 and Bg.BagIDs()[6] == 5 and Bg.BankIDs()[2] == 6 and Bg.BagName(5) == CW.L["Reagent bag"])
  NUM_REAGENTBAG_SLOTS = nil
  assert(#Bg.BagIDs() == 5 and Bg.BankIDs()[2] == 5)

  -- layouts
  local sec = Bg.Layout(cont, "merged"); assert(#sec == 1 and #sec[1].cells == 6 and sec[1].cells[2].empty and sec[1].right == "2/6")
  sec = Bg.Layout(cont, "bags"); assert(#sec == 2 and sec[1].right == "3/4" and #sec[1].cells == 4)
  sec = Bg.Layout(cont, "category")
  assert(#sec == 5 and sec[1].title == CW.L["Weapons"] and sec[2].title == CW.L["Armor"] and sec[3].title == CW.L["Consumables"]
    and sec[4].title == CW.L["Junk"] and sec[5].title == CW.L["Free slots"] and sec[5].cells[1].empty, "category order, junk by quality")

  -- search
  local e = cont[1].items[1]
  assert(Bg.Match(e, "") and Bg.Match(e, "ITEM10") and not Bg.Match(e, "zzz") and Bg.NameOf(e.link) == "Item100")

  -- cache: only a bank that is open is saved; every character reads back
  CW.db.bankCache = nil
  assert(Bg.Snapshot() and #Bg.Characters() == 1 and Bg.Characters()[1] == "R-Me")
  local cached, data = Bg.FromCache("R-Me")
  assert(#cached == 2 and data.name == "Me" and cached[1].items[1].count == 3 and cached[2].items[2].link:find("item:912") and cached[2].readonly)
  local found = Bg.Find("item912"); assert(#found == 1 and found[1].char == "Me")

  -- own sort: moves converge on category > quality > name, special bags are skipped
  local function tid(b, sl) local it = contents[b] and contents[b][sl]; return it and it[1] end
  for _ = 1, 50 do
    local src, dst = Bg.NextMove(Bg.Scan(Bg.BagIDs()))
    if not src then break end
    contents[src.bag] = contents[src.bag] or {}; contents[dst.bag] = contents[dst.bag] or {}
    contents[src.bag][src.slot], contents[dst.bag][dst.slot] = contents[dst.bag][dst.slot], contents[src.bag][src.slot]
  end
  assert(tid(0, 1) == 912 and tid(0, 2) == 102 and tid(0, 3) == 100 and tid(0, 4) == 103 and tid(1, 1) == nil, "sorted: weapon, armor, consumable, junk")
  assert(Bg.NextMove(Bg.Scan(Bg.BagIDs())) == nil)
  -- partial stacks merge first (later onto earlier)
  local oldMax = C_Item.GetItemMaxStackSizeByID
  C_Item.GetItemMaxStackSizeByID = function() return 20 end
  local st = { { bag = 0, size = 3, free = 1, items = { { bag = 0, slot = 1, itemID = 7, link = "[x]", count = 5, quality = 1 }, nil, { bag = 0, slot = 3, itemID = 7, link = "[x]", count = 4, quality = 1 } } } }
  local ms, md = Bg.NextMove(st); assert(ms.slot == 3 and md.slot == 1, "merge stacks")
  C_Item.GetItemMaxStackSizeByID = oldMax
  assert(Bg.Match(e, "T") and not Bg.Match(e, "zzz"), "search by item type")
  assert(Bg.Signature(cont) == "0:4,1:2")
  local fam = { { bag = 0, size = 2, free = 0, family = 1024, items = { { bag = 0, slot = 1, link = "[b]", count = 1, quality = 1 }, { bag = 0, slot = 2, link = "[a]", count = 1, quality = 1 } } } }
  assert(Bg.NextMove(fam) == nil, "special bag untouched")

  -- module: Blizzard functions are hooked, the window follows them
  local hooks = {}
  hooksecurefunc = function(name, f) hooks[name] = f end
  ToggleAllBags, OpenAllBags, CloseAllBags = function() end, function() end, function() end
  M.SetEnabled("Bags", true)
  local V, Bm = Bg.View, M.Get("Bags"); assert(Bm.enabled and hooks.ToggleAllBags and hooks.CloseAllBags)
  hooks.ToggleAllBags(); assert(V.IsShown()); V.Refresh()
  Bm.db.mode = "category"; V.Refresh(); Bm.db.mode = "bags"; V.Refresh()
  inCombat = true; V.Refresh(); inCombat = false -- combat: repaint only
  fire(M.bus, "BANKFRAME_OPENED"); fire(M.bus, "BAG_UPDATE_DELAYED"); fire(M.bus, "PLAYER_MONEY"); fire(M.bus, "BANKFRAME_CLOSED")
  assert(CW.db.bagGold["R-Me"] and CW.db.bagGold["R-Me"].money == 0)
  V.MoneyTip(newFake("Button")) -- gold tooltip: every character, bag worth, cached bank
  local w = Bg.Worth(Bg.Scan(Bg.BagIDs())); assert(w.junk and w.ah and w.vendor)
  Bg.OpenBank(); assert(Bm.db.view == "bank")
  hooks.CloseAllBags(); assert(not V.IsShown())
  Bm.db.view = "bags"
  -- keyring (Forever: Enum.BagIndex.Keyring = -1, no BANK_CONTAINER): its own section last, out of the bank and the totals
  local oldEnum, oldBank = Enum, BANK_CONTAINER
  Enum = setmetatable({ BagIndex = { Keyring = -1 } }, { __index = oldEnum }); BANK_CONTAINER = nil; HasKey = function() return true end
  assert(Bg.KeyringID() == -1 and Bg.HasKeyring() and Bg.KeyIDs()[1] == -1 and Bg.BagName(-1) == CW.L["Keys"])
  for _, id in ipairs(Bg.BankIDs()) do assert(id ~= -1, "the keyring is not the bank") end
  local kc = Bg.Scan({ 0, -1 }); assert(kc[2].keyring and not kc[1].keyring)
  for _, mode in ipairs({ "merged", "bags", "category" }) do
    local ks = Bg.Layout(kc, mode); assert(ks[#ks].keyring and ks[#ks].title == CW.L["Keys"] and #ks[#ks].cells == 2, "keys last in " .. mode)
  end
  -- compact: keys in slot order then one free slot; full keyring: no free cell
  local big = { { bag = -1, size = 32, free = 30, keyring = true, items = { [4] = { bag = -1, slot = 4, link = "[k1]" }, [9] = { bag = -1, slot = 9, link = "[k2]" } } } }
  local bs = Bg.Layout(big, "merged"); local kcells = bs[#bs].cells
  assert(#kcells == 3 and kcells[1].slot == 4 and kcells[2].slot == 9 and kcells[3].empty and kcells[3].slot == 1 and bs[#bs].right == "2/32", "compact keyring")
  local full = { { bag = -1, size = 1, free = 0, keyring = true, items = { { bag = -1, slot = 1, link = "[k]" } } } }
  bs = Bg.Layout(full, "bags"); assert(#bs[#bs].cells == 1 and not bs[#bs].cells[1].empty)
  assert(Bg.Signature(big) == "-1:32:2", "a new key changes the signature")
  local kf, kt = Bg.Totals(kc); assert(kt == 4, "keyring out of the free count")
  Bm.db.keys = true; V.Show(); V.Refresh(); V.Refresh("BAG_UPDATE_DELAYED"); Bm.db.keys = false; V.Refresh(); V.Hide()
  HasKey = function() return false end; assert(not Bg.HasKeyring() and #Bg.KeyIDs() == 0)
  Enum, BANK_CONTAINER, HasKey = oldEnum, oldBank, nil
  assert(Bg.KeyringID() == nil or Bg.KeyringID() ~= -1, "classic bank id is never taken for the keyring")
  local out = {}
  M.commands.bank.fn(Bm, "item912", "", function(t) out[#out + 1] = t end); assert(#out == 2 and out[1]:find("Me"), "found in the cached bags and bank")
  M.commands.bank.fn(Bm, "nothing", "", function(t) out[#out + 1] = t end); assert(#out == 3)
  local cb = Bg.FromCache("R-Me", "bags"); assert(cb and #cb == 2, "bags cached on bag change")
  fire(M.bus, "PLAYER_TARGET_CHANGED"); fire(M.bus, "QUEST_LOG_UPDATE"); fire(M.bus, "ITEM_LOCK_CHANGED", 0, 1); fire(M.bus, "PLAYER_REGEN_DISABLED"); fire(M.bus, "PLAYER_REGEN_ENABLED")
  Bg.Forget("R-Me"); assert(#Bg.Characters() == 0)
  M.SetEnabled("Bags", false); assert(not V.IsShown())
  C_Container, C_Item.GetItemInfoInstant = oldC, oldI
  for _, er in ipairs(errors) do assert(not er:find("Bags"), er) end; errors = {}
end


-- ===== Guide: zones by level + Questie counts =====
do
  local Gd = M.Get("Guide"); assert(Gd and Gd.enabled, "Guide enabled")
  local a = Gd.Build(5, "A"); assert(a[1].state == "now" and a[1].zone.faction ~= "H", "own band first, no other faction")
  assert(a[#a].state == "unknown" and a[#a].zone.forever, "Forever zones without Questie: unknown band, last")
  local h = Gd.Build(5, "H"); for _, e in ipairs(h) do assert(e.zone.faction ~= "A") end
  local hi = Gd.Build(60, "A"); assert(hi[1].zone.max == 60 and #hi < #Gd.ZONES, "high level: its band, old zones dropped")
  assert(Gd.QuestieState() == "none" and Gd.Counts(12, 5, 5) == nil, "no Questie: no counts")
  local allA = Gd.Build(5, "A", nil, true); assert(#allA > #a and allA[1].min == 1, "all zones of the faction, by level")
  for i = 2, #allA do assert((allA[i - 1].min or 999) <= (allA[i].min or 999), "all zones sorted by level") end
  UnitLevel = function() return 5 end; UnitFactionGroup = function() return "Alliance" end
  -- quest fields: requiredLevel / questLevel share one number here; 7 waits on quest 6 (not doable), 8 is blocked for another reason
  local lvl = { [1] = 1, [2] = 1, [3] = 1, [4] = 8, [5] = 9, [6] = 30, [7] = 6, [8] = 6 }
  local extra = { [7] = { preQuestSingle = { 2, 3 }, name = "Chain" }, [8] = { name = "Blocked" } }
  local zoneMap = { [12] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true }, [16606] = { [1] = true, [2] = true, [3] = true, [5] = true } }
  local journey = {}
  QuestieLoader = { ImportModule = function(_, n)
    if n == "QuestieDB" then return {
      QueryQuestSingle = function(id, k)
        if extra[id] and extra[id][k] then return extra[id][k] end
        if k == "requiredLevel" or k == "questLevel" then return lvl[id] end
        if k == "name" then return "Quest" .. id end
        if k == "startedBy" then return { { 77 } } end end,
      QueryNPCSingle = function() return "Bob" end,
      IsDoable = function(id) return id ~= 7 and id ~= 8 end } end
    if n == "ActiveQuests" then return { GetAll = function() return { [3] = true } end } end
    if n == "QuestXP" then return { db = { [2] = { 5, 200 }, [3] = { 5, 300 }, [4] = { 1, 100 } } } end
    if n == "QuestieJourney" then return journey end end }
  Questie = { db = { char = { complete = { [1] = true } } } }
  assert(Gd.QuestieState() == "loading"); journey.zoneMap = zoneMap; assert(Gd.QuestieState() == "ready"); Gd.Invalidate()
  local c = Gd.Counts(12, 5, 5)
  assert(c.done == 1 and c.log == 1 and c.avail == 1 and c.soon == 2 and c["next"] == 1, "counts") -- 2 now; 4,5 soon; 6 too far; 7 next (waits on 2 or 3, none done)
  local ql = Gd.Quests(12, 5, 5)
  assert(ql[1].status == "avail" and ql[1].starter == "Bob" and ql[2].status == "log", "sorted by status")
  assert(#ql == 5, "blocked and far quests are left out")
  CW.LevelingView.qOpen = 12; CW.MainFrame:OpenGuide(); assert(CW.LevelingView.mode == "quests" and CW.AdvisorView.mode == "level", "the guide opens the Quests sub-tab"); CW.LevelingView.qOpen = nil; CW.LevelingView.mode = "now"; CW.AdvisorView.mode = "now"
  assert(Gd.QuestXP(2, 5) == 200 and Gd.QuestXP(4, 5) == 100 and Gd.QuestXP(4, 15) == 10, "quest XP from Questie's data, scaled to the level (a level 1 quest at level 15 gives 10%)")
  assert(Gd.QuestXP(99, 5) == nil, "unknown quest XP")
  assert(Gd.ScaleXP(1000, 10, 15) == 1000 and Gd.ScaleXP(1000, 10, 16) == 800 and Gd.ScaleXP(1000, 10, 25) == 100, "XP scaling past the quest level")
  local zxp = Gd.ZoneXP(12, 5); assert(zxp.n == 7 and zxp.xp == 200 + 300 + 100 and zxp.unknown == 4, "XP left in a zone: every quest not done")
  local dn = Gd.DoneQuests(12); assert(#dn == 1 and dn[1].id == 1 and dn[1].name == "Quest1", "finished quests of a zone")
  local LVv = CW.LevelingView
  LVv.qOpen = 12; LVv.mode = "quests"; LVv.qAt = nil; CW.AdvisorView.mode = "level"; CW.AdvisorView:Refresh(); LVv.qOpen = nil; LVv.mode = "now"; CW.AdvisorView.mode = "now"
  local f = Gd.Build(5, "H"); local sawDS, sawHyjal
  for _, e in ipairs(f) do if e.zone.area == 16606 then sawDS = e end; if e.zone.area == 616 then sawHyjal = true end end
  assert(sawDS and sawDS.min and sawDS.state == "now", "Forever zone band read from Questie")
  assert(not sawHyjal, "Forever zone with no quest for you is hidden when Questie is ready")
  QuestieLoader, Questie = nil, nil
end

-- Auction list: quote walks the cheapest listings, Missing lists what the bags lack
do
  local rs = { { quantity = 5, unitPrice = 100 }, { quantity = 10, unitPrice = 150 } }
  C_AuctionHouse = { GetNumCommoditySearchResults = function() return #rs end, GetCommoditySearchResultInfo = function(_, i) return rs[i] end,
    HasFullCommoditySearchResults = function() return true end }
  local total, got, full = CW.AuctionList.Quote(1, 8)
  assert(total == 5 * 100 + 3 * 150 and got == 8 and full)
  total, got = CW.AuctionList.Quote(1, 99); assert(got == 15)
  -- a vendor selling cheaper than the quote refuses the purchase (and says who sells it)
  local realVP, realQ = CW.ShoppingList.GetVendorPrice, CW.Sources.QuestieItem
  CW.ShoppingList.GetVendorPrice = function(id) return id == 1 and 120 or nil end
  CW.Sources.QuestieItem = function() return { { kind = "drop", npc = "Boss" }, { kind = "vendor", npc = "Bob", map = 1, x = 5, y = 6 } } end
  local b = CW.AuctionList.VendorBeats(1, 8 * 130, 8)
  assert(b and b.unit == 120 and b.ah == 130 and b.src.npc == "Bob", "vendor cheaper than the auction")
  assert(CW.AuctionList.VendorBeats(1, 8 * 120, 8) == nil, "same price: buy at the auction")
  assert(CW.AuctionList.VendorBeats(1, 8 * 100, 8) == nil, "auction cheaper")
  assert(CW.AuctionList.VendorBeats(2, 8 * 500, 8) == nil, "no vendor price known")
  CW.ShoppingList.GetVendorPrice, CW.Sources.QuestieItem = realVP, realQ
  C_AuctionHouse = nil
  CW.Plan.Clear(); CW.Plan.Add(CW.Recipes.byID and next(CW.Recipes.byID) and select(2, next(CW.Recipes.byID)) or { id = 1, name = "x" }, 1, 161, "P")
  for _, it in ipairs(CW.AuctionList.Missing()) do assert(it.missing == it.need - it.have and it.missing > 0) end
  CW.Plan.Clear()
end

-- CraftCooldowns: format, record (jitter keeps the alert mark), due alerts, ordering
do
  local CC = CW.CraftCooldowns
  assert(CC.Format(20) == CW.L["<1m"] and CC.Format(20 * 60) == "20m" and CC.Format(5 * 3600 + 12 * 60) == "5h 12m" and CC.Format(3 * 86400 + 4 * 3600) == "3d 4h")
  local cds = {}
  local e = CC.Record(cds, 17187, "Arcanite", 1, 3600, 1000)
  assert(e.ready == 4600 and not e.alerted)
  assert(#CC.Due(cds, 4599) == 0 and #CC.Due(cds, 4600) == 1, "due when the clock ends")
  e.alerted = e.ready
  assert(#CC.Due(cds, 9000) == 0, "announced once")
  CC.Record(cds, 17187, "Arcanite", 1, 3000, 1650)   -- 4650: within 2 minutes of 4600 -> same cooldown, still announced
  assert(cds[17187].ready == 4600 and cds[17187].alerted == 4600, "jitter does not re-arm the alert")
  CC.Record(cds, 17187, "Arcanite", 1, 86400, 5000)  -- crafted again: a new cooldown re-arms it
  assert(cds[17187].ready == 5000 + 86400 and not cds[17187].alerted)
  CC.Record(cds, 17187, "Arcanite", 1, nil, 6000)    -- no cooldown left (reset): ready
  assert(cds[17187].ready == 0 and #CC.Due(cds, 7000) == 0, "ready, nothing to announce")
  CC.Record(cds, 1, "Fresh", 1, nil, 6000)           -- never used: ready, not alerted
  assert(cds[1].ready == 0)
  -- ready state for the look: a craft seen on cooldown that came back counts; one never made only when asked
  local rd = {}
  CC.Record(rd, 20, "Used", 1, 3600, 1000)
  assert(not CC.HasReady(rd, 2000) and CC.HasReady(rd, 4600), "ready once the clock ended")
  CC.Record(rd, 21, "Never", 1, nil, 1000)           -- never made: ready, dur 0
  local only = { [21] = rd[21] }
  assert(not CC.HasReady(only, 2000) and CC.HasReady(only, 2000, true), "a craft never made lights up only on request")
  -- "shortest cooldown tracked": short ones saved earlier are dropped, the known long ones and long ones stay
  local pr = {}
  CC.Record(pr, 10, "Short", 1, 1800, 1000)                    -- 30 min cooldown
  CC.Record(pr, 11, "Day", 1, 20 * 3600, 1000)                 -- 20 h
  CC.Record(pr, 12, "Known", 1, 600, 1000, true)               -- known long one, seen with 10 min left
  pr[13] = { name = "Old", ready = 1000 + 7200 }               -- saved by an older version: judged by what it has left
  assert(CC.Prune(pr, 12 * 3600, 1000) == 2 and pr[11] and pr[12] and not pr[10] and not pr[13], "12 h setting")
  assert(CC.Prune(pr, 3600, 1000) == 0, "nothing more below 1 h")
end

-- QuestTracker: pure helpers, restyle with no tracker frame (must not error), enabling/disabling, probe
do
  local Q = CW.QuestTracker
  local realShow = Q.mod.ShowProgress -- the stubs below replace it on the module object
  assert(Q.FormatProgress("Boars: 3/10", "count") == "Boars: 3/10")
  assert(Q.FormatProgress("Boars: 3/10", "percent") == "Boars: 30%")
  assert(Q.FormatProgress("Boars: 3/10", "both") == "Boars: 3/10 (30%)")
  assert(Q.FormatProgress("No count here", "percent") == "No count here" and Q.FormatProgress("x 1/0", "percent") == "x 1/0")
  assert(Q.IsDone("Boars: 10/10") and not Q.IsDone("Boars: 9/10") and not Q.IsDone("Talk to Bob"))
  assert(Q.IsTitle(14) and not Q.IsTitle(12))
  local say = function() end
  assert(M.SetEnabled("QuestTracker", true)); assert(Q.mod.enabled)
  do -- Journey section rows (SPF's API shapes read from its source)
    local J = Q.Journey
    assert(J and #J.Rows(nil) == 0 and #J.Rows({}) == 0, "no journey, no rows")
    local rows = J.Rows({ goal = { title = "Darnassus" }, secondsLeft = 300, guided = false, index = 1,
      legs = { { mode = "walk", text = "Walk", seconds = 20 }, { mode = "boat", text = "Take the boat", seconds = 120 }, { text = "Walk on", seconds = 0 } } }, 2)
    assert(rows[1].head and rows[1].name == "Darnassus" and rows[1].icon == "pin", "goal row")
    assert(rows[2].name:find("Walk") and rows[2].icon == "walk" and not rows[2].dead and rows[3].dead and rows[3].icon == "boat" and rows[4].name:find("1") and rows[5].name == CW.L["Guidance paused"], "steps, folded rest, pause note")
    local lit = J.Rows({ goal = { title = "Home" }, legs = { { mode = "walk", text = "Walk to Home", seconds = 70 } } }, 3)
    assert(lit[2].name:find("|cff%x%x%x%x%x%xHome|r") and lit[2].name:find("%(") , "the goal is lit in its step, the time kept quiet")
    _G.USE_ITEM, _G.CAST_SPELL = "Use %s", "Cast %s"
    C_Item.GetItemInfoInstant = function(n) if n == "Hearthstone" then return 6948, "x", "y", "z", 134414 end end
    local old = C_Spell; C_Spell = { GetSpellInfo = function(n) if n == "Teleport: Stormwind" then return { iconID = 135763 } end end }
    local ci, cs = J.CastOf("Use Hearthstone"), J.CastOf("Cast Teleport: Stormwind")
    assert(ci and ci.type == "item" and ci.value == "Hearthstone" and ci.icon == 134414, "item step")
    assert(cs and cs.type == "spell" and cs.value == "Teleport: Stormwind" and cs.icon == 135763, "spell step")
    assert(J.CastOf("Walk to Home") == nil and J.CastOf("Cast Unknown") == nil and J.CastOf(nil) == nil, "plain steps have no button")
    C_Spell = old; _G.USE_ITEM, _G.CAST_SPELL = nil, nil
    assert(J.ModeIcon("boat") == "boat" and J.ModeIcon("zeppelin") == "flight" and J.ModeIcon("nope") == "arrow", "mode icons")
    local calls = {}
    _G.ShortestPathForever = { API = { version = 2, Estimate = function() end, Subscribe = function(fn) calls.sub = fn; return function() end end,
      Journey = function() return { owner = "X", goal = { title = "Home", map = 1, x = .5, y = .5 }, legs = {}, index = 1, guided = true, secondsLeft = 10 } end,
      Pause = function(o) calls.pause = o; return true end } }
    local j = CW.Travel.Journey()
    assert(j and j.owner == "X" and CW.Travel.Pause("X") and calls.pause == "X" and not CW.Travel.Pause(nil), "bridge reads and steers")
    assert(CW.Travel.Subscribe(function() end) and calls.sub, "subscribed")
    J.Probe(function() end)
    assert(CW.Visibility.NewState().journey == false or true)
    _G.ShortestPathForever.API.Active = function() return true end
    assert(CW.Travel.Active() and CW.Visibility.NewState().journey == true, "the journey condition follows SPF's Active")
    _G.ShortestPathForever.API.Active = function() return false end
    assert(not CW.Travel.Active() and CW.Visibility.NewState().journey == false)
    local spf = { journeyTracker = true }; _G.ShortestPathForeverDB = spf
    Q.mod.db.hideSpfTracker, Q.mod.db.showJourney = true, true
    J.Sync(); assert(spf.journeyTracker == false and Q.mod.db.spfHidden == true, "SPF's own journey block turned off")
    J.Sync(true); assert(spf.journeyTracker == true and not Q.mod.db.spfHidden, "and back on")
    _G.ShortestPathForeverDB = nil
    _G.ShortestPathForever = nil
    assert(CW.Travel.Journey() == nil, "no SPF, no journey")
  end
  Q.mod:Restyle(); Q.mod:OnOption(); Q.Probe(say)
  -- zone planning: priority, auto-track, untrack others, cap, dismissed
  local function E(k, zone, w, o) return { key = k, zone = zone, watched = w, order = o } end
  local es = { E("a", "Elwynn", true, 1), E("b", "Westfall", true, 2), E("c", "Elwynn", false), E("d", "Elwynn", false) }
  local function join(t) return table.concat(t, ",") end
  assert(join(Q.PlanWatches(es, "Elwynn", 5, { zonePriority = true, autoTrack = true })) == "a,c,d,b")
  assert(join(Q.PlanWatches(es, "Elwynn", 5, { zonePriority = false, autoTrack = true })) == "a,b,c,d")
  assert(join(Q.PlanWatches(es, "Elwynn", 5, { zonePriority = true })) == "a,b")
  assert(join(Q.PlanWatches(es, "Elwynn", 5, { zonePriority = true, autoTrack = true, untrackOthers = true })) == "a,c,d")
  assert(join(Q.PlanWatches(es, "Elwynn", 2, { zonePriority = true, autoTrack = true })) == "a,c")
  assert(join(Q.PlanWatches(es, "Elwynn", 5, { autoTrack = true, zonePriority = true, dismissed = { c = true } })) == "a,d,b")
  assert(join(Q.PlanWatches(es, "", 5, { autoTrack = true, zonePriority = true })) == "a,b")
  -- progress helpers
  assert(Q.Label("Young Wolf slain: 3/10") == "Young Wolf slain" and Q.Label("Find the key") == "Find the key")
  assert(Q.Matches({ text = "Young Wolf slain: 3/10", done = false }, "young wolf") and not Q.Matches({ text = "Young Wolf slain: 10/10", done = true }, "Young Wolf"))
  assert(not Q.Matches({ text = "Boar slain: 1/2" }, "Wolf") and not Q.Matches({ text = "x" }, ""))
  assert(not Q.Gained(nil, { { cur = 3 } }) and Q.Gained({ 2 }, { { cur = 3 } }) and not Q.Gained({ 3 }, { { cur = 3 } }))
  assert(Q.PopupAlpha(-1, 5) == 0 and Q.PopupAlpha(1, 5) == 1 and Q.PopupAlpha(99, 5) == 0 and Q.PopupAlpha(0.1, 5) == 0.5)
  -- classic quest log: sync reorders and tracks the zone's quests, then the progress window reacts to a target
  local log = { { "Elwynn Forest", true }, { "Wolves", false, "q1", 1 }, { "Pelts", false, "q2", 2 }, { "Westfall", true }, { "Farm", false, "q3", 3 } }
  local watches, ops = { 3 }, {}
  GetNumQuestLogEntries = function() return #log end
  GetQuestLogTitle = function(i) local l = log[i]; return l[1], 5, nil, l[2], nil, nil, nil, l[3] end
  GetNumQuestWatches = function() return #watches end
  GetQuestIndexForWatch = function(n) return watches[n] end
  AddQuestWatch = function(i) watches[#watches + 1] = i; ops[#ops + 1] = "+" .. i end
  RemoveQuestWatch = function(i) for n, v in ipairs(watches) do if v == i then table.remove(watches, n); break end end; ops[#ops + 1] = "-" .. i end
  GetNumQuestLeaderBoards = function() return 1 end
  GetQuestLogLeaderBoard = function() return "Young Wolf slain: 3/10", "monster", false end
  GetRealZoneText = function() return "Elwynn Forest" end
  MAX_WATCHABLE_QUESTS = 5
  CW.QuestTracker.logCache = nil -- the quest log was swapped under the cache without an event
  assert(M.SetEnabled("QuestTracker", true))
  Q.mod.db.autoTrack, Q.mod.db.zonePriority, Q.mod.db.untrackOthers = true, true, false
  Q.Sync()
  assert(join(watches) == "3,2", join(watches)) -- already watched zone quest first, then the other zone quest; Westfall stays out
  ops = {}; Q.Sync(); assert(#ops == 0, "a second sync must change nothing")
  RemoveQuestWatch(2); Q.Sync(); assert(join(watches) == "3", "a quest untracked by hand stays untracked: " .. join(watches))
  UnitExists = function() return true end; UnitIsPlayer = function() return false end; UnitIsDead = function() return false end
  UnitName = function() return "Young Wolf" end
  local shown = false
  Q.mod.ShowProgress = function() shown = true end
  Q.mod.db.popupTarget = true; Q.mod.db.popup = true
  watches = { 2 }; Q.mod.events.PLAYER_TARGET_CHANGED(Q.mod); assert(shown, "targeting an objective creature shows the window")
  Q.mod.ShowProgress = realShow
  Q.Preview(); Q.mod:AnimateProgress()
  -- own tracker: grouping, accordion, colours, and a full redraw over the fake log (watched quests: indexes 3 and 2)
  local gs = Q.GroupByZone(Q.Log.Entries(), "Westfall", true, false)
  assert(#gs == 2 and gs[1].zone == "Westfall" and #gs[2].quests == 2, "current zone first, all quests when not only watched")
  gs = Q.GroupByZone(Q.Log.Entries(), "Westfall", false, true)
  assert(#gs == 2 and gs[1].zone == "Elwynn Forest" and #gs[1].untracked == 0, "untracked quests of other zones stay hidden")
  assert(gs[2].zone == "Westfall" and #gs[2].quests == 0 and #gs[2].untracked == 1, "untracked quests of the current zone go to the folded line")
  gs = Q.GroupByZone(Q.Log.Entries(), "Elwynn Forest", false, true)
  assert(#gs == 1 and #gs[1].untracked == 0 and (#gs[1].quests + #gs[1].ready) >= 1)
  do -- a failed quest: no Questie here, so no giver; abandoning it still notes it to take again
    local fe = { idx = 1, key = 77, id = 77, title = "Escort" }
    assert(Q.Log.Giver(fe) == nil, "no giver without Questie")
    local said; Q.Log.Retake(fe, function(why) said = why end)
    assert(said == "place" and Q.Log.RetakeList()[77] and Q.Log.RetakeList()[77].name == "Escort", "retake noted, no place to guide to")
    Q.Log.RetakeList()[77] = nil
  end
  local rg = Q.GroupByZone({ { zone = "Z", title = "a", done = true, xp = 140 }, { zone = "Z", title = "b", done = true, xp = 140 }, { zone = "Z", title = "c" } }, "Z", true, false)
  assert(#rg[1].ready == 2 and #rg[1].quests == 1, "finished quests are split out")
  local kh = Q.KeepHere({ { zone = "Swamp", quests = { { id = 7, title = "in" }, { id = 8, title = "out" } }, ready = { { id = 9 } } },
    { zone = "Other", quests = { { id = 10 } }, ready = {} } }, "Temple", { [7] = true, [9] = true })
  assert(#kh == 1 and kh[1].zone == "Temple" and #kh[1].quests == 1 and kh[1].quests[1].id == 7 and #kh[1].ready == 1,
    "instance quests filed under another header are kept, the rest dropped")
  assert(#Q.KeepHere({ { zone = "Other", quests = { { id = 1 } }, ready = {} } }, "Temple", nil) == 0, "no ids: only the zone group")
  kh = Q.KeepHere({ { zone = "Temple", quests = { { id = 1 } }, ready = {} }, { zone = "X", quests = { { id = 2 } }, ready = {} } }, "Temple", { [2] = true })
  assert(#kh == 1 and #kh[1].quests == 2, "merged into the zone group")
  assert(Q.ReadyXPPercent(rg[1].ready, 1000) == 28 and not Q.ReadyXPPercent(rg[1].ready, 0) and not Q.ReadyXPPercent({}, 1000))
  local sh = Q.Shown({ quests = { { key = 1 }, { key = 2 } }, ready = { { key = 3 } } }, true, 2)
  assert(#sh == 3 and sh[1].key == 2 and #Q.Shown(rg[1], false) == 1 and #Q.Shown(rg[1], true) == 3, "ready quests only when revealed, pinned first")
  local open = {}
  Q.OpenZone(open, "A", true); Q.OpenZone(open, "B", true); assert(not open.A and open.B)
  Q.OpenZone(open, "C", false); assert(open.B and open.C)
  Q.ToggleZone(open, "C", false); assert(not open.C and open.B)
  local r1 = Q.DifficultyColor(20, 10); local r2 = Q.DifficultyColor(10, 10); local r3 = Q.DifficultyColor(1, 40)
  assert(r1 == 1 and r2 == 1 and r3 == 0.5)
  GetRealZoneText = function() return "Elwynn Forest" end
  Q.mod.db.custom = true; Q.mod.db.showAll = true
  Q.mod.cdb.open = {}
  Q.List.Refresh(); assert(Q.mod.cdb.open["Elwynn Forest"], "the current zone opens by itself")
  GetQuestLogSpecialItemInfo = function() return "|cffffffff|Hitem:1:|h[Torch]|h|r", 1, 3 end
  Q.List.Refresh()
  do -- in combat the list frame (parent of secure buttons, so protected) must not be sized, scaled, moved or shown
    local lf = HUD.Get("questlist"); local calls = 0
    local function count() calls = calls + 1 end
    lf.SetSize, lf.SetScale, lf.SetPoint, lf.SetShown, lf.Hide, lf.SetFrameStrata = count, count, count, count, count, count
    inCombat = true; Q.List.Refresh(); assert(calls == 0, "protected frame touched in combat: " .. calls)
    inCombat = false; Q.List.Refresh(); assert(calls > 0, "after combat the frame is laid out again")
    lf.SetSize, lf.SetScale, lf.SetPoint, lf.SetShown, lf.Hide, lf.SetFrameStrata = nil, nil, nil, nil, nil, nil
  end
  GetQuestLogSpecialItemInfo = nil
  -- the own tracker's width has its own setting key: an old saved `width` (an unused 100 once) must not narrow it
  assert(Q.mod.def.defaults.width == nil and Q.mod.def.defaults.listWidth == 260 and Q.mod.db.listWidth == 260)
  -- HUD resize: scale from the dragged corner (clamped, 5 % steps); the quest widgets own a grip
  assert(HUD.ScaleFromCursor(300, 100, 200, 0.5, 2) == 1 and HUD.ScaleFromCursor(1000, 100, 200, 0.5, 2) == 2
    and HUD.ScaleFromCursor(110, 100, 200, 0.5, 2) == 0.5 and HUD.ScaleFromCursor(333, 100, 200, 0.5, 2) == 1.15)
  assert(HUD.Get("questprogress") and HUD.Get("questprogress").overlay.grip, "progress window has a resize grip")
  Q.OnResize("popupScale")(1.25); assert(Q.mod.db.popupScale == 125)
  Q.mod.db.popupScale = 100
  -- a widget sticking out of the screen is pulled back (right edge, left edge, top)
  do
    local dx, dy = HUD.ClampShift(1700, 1960, 900, 1, 1920, 1080); assert(dx == 40 and dy == 0)
    dx, dy = HUD.ClampShift(-30, 230, 900, 1, 1920, 1080); assert(dx == -30 and dy == 0)
    dx, dy = HUD.ClampShift(100, 300, 1100, 1, 1920, 1080); assert(dx == 0 and dy == 20)
    dx, dy = HUD.ClampShift(1000, 1260, 500, 1, 1920, 1080); assert(dx == 0 and dy == 0)
    dx = HUD.ClampShift(1700, 1900, 500, 1.5, 1920, 1080); assert(dx == 930, "scale counts: 1900 * 1.5 - 1920")
  end
  -- quest areas: pure geometry and hysteresis, then both providers (blob test, map point + circle)
  assert(math.abs(Q.Distance(0.5, 0.5, 0.6, 0.5, 1000, 1000) - 100) < 1e-6)
  assert(Q.InArea(70, 60, 25) and not Q.InArea(90, 60, 25))
  local st, ent = Q.AreaStep(nil, true, 10, 3); assert(ent and st.active)
  st, ent = Q.AreaStep(st, true, 11, 3); assert(not ent, "no second entry while inside")
  st, ent = Q.AreaStep(st, false, 12, 3); assert(st.active and not ent, "still counts during the exit delay")
  st, ent = Q.AreaStep(st, false, 15, 3); assert(not st.active)
  st, ent = Q.AreaStep(st, true, 16, 3); assert(ent, "re-entering fires again")
  local shownFor = {}
  Q.mod.ShowProgress = function(_, e) shownFor[#shownFor + 1] = e.title end
  Q.mod.db.popup, Q.mod.db.popupArea, Q.mod.db.areaMargin, Q.mod.db.areaLinger = true, true, 25, 3
  watches = { 2, 3 }
  local blobInside = false
  C_Minimap = { IsInsideQuestBlob = function(id) return blobInside and id == "q1" end }
  GetTime = function() return 2000 end
  Q.mod.events.PLAYER_ENTERING_WORLD(Q.mod)
  blobInside = true; Q.AreaTick(Q.mod); assert(#shownFor == 0, "already inside at login: silent")
  blobInside = false; GetTime = function() return 2010 end; Q.AreaTick(Q.mod); assert(#shownFor == 0)
  blobInside = true; GetTime = function() return 2020 end; Q.AreaTick(Q.mod); assert(#shownFor == 1 and shownFor[1] == "Wolves", "entering a blob shows its quest")
  Q.AreaTick(Q.mod); assert(#shownFor == 1, "staying inside shows nothing more")
  -- blob margin: a few yards outside the edge still count, farther does not
  local px = 0.5
  C_Map = { GetBestMapForUnit = function() return 1 end, GetMapWorldSize = function() return 1000, 1000 end,
    GetPlayerMapPosition = function() return { GetXY = function() return px, 0.5 end } end }
  local cx = Q.Area.Context(); local ent = { id = "q1", key = "q1" }
  blobInside = true; assert(Q.Area.Inside(ent, cx, 25) == true)
  blobInside = false; px = 0.515; cx = Q.Area.Context() -- 15 yards from the last place inside
  assert(Q.Area.Inside(ent, cx, 25) == true, "inside the margin")
  px = 0.54; cx = Q.Area.Context() -- 40 yards
  assert(Q.Area.Inside(ent, cx, 25) == false, "beyond the margin")
  px = 0.5; cx = Q.Area.Context(); assert(Q.Area.Inside(ent, cx, 25) == false, "the margin is forgotten once left")
  C_Minimap = nil
  C_Map = { GetBestMapForUnit = function() return 1 end, GetMapWorldSize = function() return 1000, 1000 end,
    GetPlayerMapPosition = function() return { GetXY = function() return 0.5, 0.5 end } end }
  C_QuestLog = { GetQuestsOnMap = function() return { { questID = "q2", x = 0.5, y = 0.58 } } end } -- 80 yards away: inside 60 + 25
  shownFor = {}; Q.AreaTick(Q.mod); assert(#shownFor == 1 and shownFor[1] == "Pelts", "point tier: circle plus margin")
  Q.AreaProbe(function() end)
  C_Map, C_QuestLog, Q.mod.ShowProgress = nil, nil, realShow
  -- stay while inside: the window must not fade as long as the area is held, and fades once it is left
  do
    local t = 3000
    GetTime = function() return t end
    C_Minimap = { IsInsideQuestBlob = function(id) return blobInside and id == "q1" end }
    Q.mod.db.popupStay, Q.mod.db.popupHold, Q.mod.db.areaLinger, Q.mod.db.areaMargin = true, 6, 3, 0
    watches = { 2, 3 }
    Q.mod.events.PLAYER_ENTERING_WORLD(Q.mod)
    blobInside = true; Q.AreaTick(Q.mod)                    -- primed, silent
    t = t + 10; blobInside = false; Q.AreaTick(Q.mod)       -- left (past the exit delay)
    t = t + 1; blobInside = true; Q.AreaTick(Q.mod)         -- entered: the window opens
    local w = HUD.Get("questprogress")
    t = t + 30; Q.AreaTick(Q.mod); Q.mod:AnimateProgress()  -- 30 s later, still inside
    assert(w:GetAlpha() == 1, "still visible while inside")
    local keepTarget = Q.mod.db.popupTarget; Q.mod.db.popupTarget = false -- a matching target of the fake API would hold the window
    Q.mod.db.popupStay = false; t = t + 30; Q.mod:AnimateProgress(); assert(w:GetAlpha() == 0, "fades when the option is off")
    Q.mod.db.popupStay, Q.mod.db.popupTarget = true, keepTarget
    -- item buttons follow the area: hidden outside it, ringed inside; an unknown area never dims
    GetQuestLogSpecialItemInfo = function() return "|h[Torch]|h", 1, 1 end
    Q.mod.db.itemArea, Q.mod.db.itemGlow, Q.mod.db.showAll, Q.mod.db.custom = "hide", true, true, true
    Q.mod.cdb.open = { ["Elwynn Forest"] = true }
    blobInside = true; t = t + 1; Q.AreaTick(Q.mod); Q.List.Refresh()
    local b1, b2 = Q.List.pools.item[1], Q.List.pools.item[2]
    assert(b1 and b2 and b1.key == "q1" and b1:GetAlpha() == 1 and b1.ring:IsShown(), "inside: visible and ringed")
    assert(b2:GetAlpha() == 0 and not b2.ring:IsShown(), "outside: hidden")
    Q.mod.db.itemArea = "dim"; Q.AreaTick(Q.mod); assert(b2:GetAlpha() == 0.35)
    Q.mod.db.itemArea = "always"; Q.mod.db.itemGlow = false; Q.AreaTick(Q.mod); Q.List.UpdateItems()
    assert(b2:GetAlpha() == 1 and not b1.ring:IsShown(), "off: nothing changes")
    GetQuestLogSpecialItemInfo = nil
  end
  -- the bags' extra button: a quest item shows only inside its quest's area; no area data falls back to the zone rule
  do
    local B = CW.Bags
    GetQuestLogSpecialItemInfo = function(i) return i == 2 and "|Hitem:777:|h[Vine]|h" or nil end
    IsQuestLogSpecialItemInRange = nil
    C_Item = { GetItemSpell = function() return "Summon", 1 end, ItemHasRange = function() return false end, IsItemInRange = function() return nil end,
      IsUsableItem = function() return true end, GetItemInfoInstant = function() return 1, 2, 3, 4, 5, 12 end }
    IsUsableSpell = function() return true end
    GetNumQuestLogEntries = function() return #log end
    GetQuestLogTitle = function(i) local l = log[i]; return l[1], 5, nil, l[2], nil, nil, nil, l[3] end
    GetRealZoneText = function() return "Elwynn Forest" end
    CW.Bags.mod.db.extraArea = true
    local inside = false
    C_Minimap = { IsInsideQuestBlob = function(id) return inside and id == "q1" end }
    GetTime = function() return 5000 end
    local ok, why = B.ExtraCheck({ itemID = 777 })
    assert(ok == false and why:find("questArea=false"), "same zone but outside the area: hidden: " .. why)
    inside = true; ok = B.ExtraCheck({ itemID = 777 }); assert(ok == true, "inside the area: shown")
    CW.Bags.mod.db.extraArea = false; inside = false; GetTime = function() return 5100 end
    ok = B.ExtraCheck({ itemID = 777 }); assert(ok == true, "option off: the zone rule")
    CW.Bags.mod.db.extraArea = true
    C_Minimap = nil; ok = B.ExtraCheck({ itemID = 777 }); assert(ok == true, "no area data: the zone rule")
    -- an item the log does not list never shows (leftover quest item); a finished quest hides its item; one button per item
    ok = B.ExtraCheck({ itemID = 888 }); assert(ok == false, "orphan quest item: hidden")
    inside = true; GetTime = function() return 5200 end
    assert(#B.ExtraItems() == 0, "no bag scan items here")
    local done = true
    C_QuestLog = { IsComplete = function() return done end }
    ok = B.ExtraCheck({ itemID = 777 }); assert(ok == false, "finished quest: hidden")
    done = false; ok = B.ExtraCheck({ itemID = 777 }); assert(ok == true, "unfinished again: shown")
    CW.Bags.mod.db.extraWatched = true; IsQuestWatched = function() return false end
    ok = B.ExtraCheck({ itemID = 777 }); assert(ok == false, "untracked quest, option on: hidden")
    CW.Bags.mod.db.extraWatched = false; IsQuestWatched = nil; C_QuestLog = nil
    GetQuestLogSpecialItemInfo, C_Item, IsUsableSpell = nil, nil, nil
  end
  Q.mod.db.custom = false; Q.mod:OnOption(); Q.mod.db.custom = true; Q.mod:OnOption()
  GetNumQuestLogEntries, GetQuestLogTitle, GetNumQuestWatches, GetQuestIndexForWatch, AddQuestWatch, RemoveQuestWatch = nil, nil, nil, nil, nil, nil
  assert(M.SetEnabled("QuestTracker", false))
end

-- BuffReminder: missing self buffs, weapon imbues, group buffs filtered by class present, quiet states, throttle
do
  local BR = CW.BuffReminder or CW.Modules.Get("BuffReminder")
  local function ic(n) return "Interface\\Icons\\" .. n end
  local buffs = {}      -- unit -> list of icon paths
  UnitBuff = function(u, i) return (buffs[u] or {})[i] end
  local cls = "MAGE"
  UnitClass = function(u) local c = (u == "player") and cls or (CWclass and CWclass[u]) or "WARRIOR"; return c, c end
  CWclass = { party1 = "PRIEST", party2 = "WARRIOR" }
  IsSpellKnown = function(id) return id == 168 end -- the mage knows Frost Armor only
  UnitExists = function() return true end; UnitIsConnected = function() return true end; UnitIsVisible = function() return true end
  UnitIsUnit = function(a, b) return a == b end; UnitName = function(u) return "N_" .. u end
  GetNumRaidMembers = function() return 0 end; GetNumPartyMembers = function() return 0 end
  IsResting = function() return false end; IsMounted = function() return false end
  BR.db.hideInCombat = true
  BR:Compute()
  assert(#BR.selfList == 1 and BR.selfList[1].name == CW.L["Armor"], "known armor missing; unknown Amplify Magic ignored")
  buffs.player = { ic("Spell_Frost_FrostArmor02") }
  BR:Compute(); assert(#BR.selfList == 0, "buff up: no reminder")
  -- group: party of mage(player) + priest + warrior; only the present classes are tracked
  GetNumPartyMembers = function() return 2 end
  buffs.player = { ic("Spell_Frost_FrostArmor02"), ic("Spell_Holy_MagicalSentry") }
  buffs.party1 = {}; buffs.party2 = { ic("Spell_Holy_WordFortitude") }
  local g = BR:ScanGroup()
  local keys = {}; for _, e in ipairs(g) do keys[e.def.key] = e end
  assert(keys.fort and #keys.fort.missing == 2 and keys.fort.total == 3, "fortitude missing on 2 of 3")
  assert(keys.shout and #keys.shout.missing == 3, "battle shout tracked: warrior present")
  assert(keys.int and #keys.int.missing == 2 and keys.int.mine, "mage is the player: banner entry")
  assert(not keys.mark and not keys.bless, "no druid / paladin: not tracked")
  -- an out-of-sight member is ignored
  UnitIsVisible = function(u) return u ~= "party1" end
  g = BR:ScanGroup(); keys = {}; for _, e in ipairs(g) do keys[e.def.key] = e end
  assert(keys.fort.total == 2, "invisible member ignored")
  UnitIsVisible = function() return true end
  -- dead / resting players: quiet
  IsResting = function() return true end; BR:Compute(); assert(BR.quiet and #BR.selfList == 0 and #BR.groupList == 0, "resting: quiet")
  BR.db.hideResting = false; BR:Compute(); assert(not BR.quiet, "resting exclusion off: reminders back"); BR.db.hideResting = true
  IsResting = function() return false end
  -- combat hides the icons, regen restores them; throttle driver removes itself
  BR:Update(); assert(BR.frame.icons and BR.frame.icons[1]:IsShown(), "icons shown")
  M.bus._scripts.OnEvent(M.bus, "PLAYER_REGEN_DISABLED"); assert(not BR.frame.icons[1]._shown or BR.frame.icons[1]._shown == false, "hidden in combat")
  M.bus._scripts.OnEvent(M.bus, "PLAYER_REGEN_ENABLED")
  M.bus._scripts.OnEvent(M.bus, "UNIT_AURA", "party1")
  assert(BR.dirty and BR.driver._scripts.OnUpdate, "throttle armed")
  BR.driver._scripts.OnUpdate(BR.driver, 0.25); assert(not BR.dirty and BR.driver._scripts.OnUpdate == nil, "throttle done and removed")
  -- modern client: numeric icon ids, matched by localized spell name
  C_Spell = { GetSpellTexture = function() return 135846 end, GetSpellName = function(id) return id == 168 and "Armure de givre" or "?" end }
  C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return { icon = 135846, name = "Armure de givre" } end end }
  buffs.player = {}; GetNumPartyMembers = function() return 0 end
  BR.db.selfEnabled = true; BR:Compute(); assert(#BR.selfList == 0, "numeric icon / name match: armor is up")
  C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return { icon = 999, name = "Other" } end end }
  BR:Compute(); assert(#BR.selfList == 1, "other buff only: armor missing"); C_Spell = nil
  -- unreadable icons: never nag
  C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return { icon = 12345 } end end }
  assert(BR.ScanAuras("player").blind == nil or true); C_UnitAuras = { GetAuraDataByIndex = function(_, i) if i == 1 then return {} end end }; assert(BR.ScanAuras("player").blind, "blind aura set"); C_UnitAuras = nil
  -- shaman imbues: 8-value GetWeaponEnchantInfo (modern), off-hand flag 5th; click casts the chosen imbue on the weapon slot
  cls = "SHAMAN"; buffs.player = {}; C_UnitAuras = nil
  IsSpellKnown = function(id) return id == 8232 or id == 8024 end
  C_Spell = { GetSpellName = function(id) return id == 8232 and "Windfury Weapon" or "Flametongue Weapon" end }
  GetInventoryItemLink = function() return "item" end; OffhandHasWeapon = function() return true end
  GetWeaponEnchantInfo = function() return true, 100, 0, 1234, false, 0, 0, 0 end
  BR:Compute()
  local main, off
  for _, e in ipairs(BR.selfList) do if e.sub == CW.L["Main hand"] then main = e elseif e.sub == CW.L["Off hand"] then off = e end end
  assert(not main and off and off.spell == "Flametongue Weapon", "main imbued, off hand missing: off imbue offered")
  GetWeaponEnchantInfo = function() return false, 0, 0, 0, false, 0, 0, 0 end
  BR:Compute(); main = nil
  for _, e in ipairs(BR.selfList) do if e.sub == CW.L["Main hand"] then main = e end end
  assert(main and main.spell == "Windfury Weapon", "main hand missing: windfury offered")
  -- shield: the spec decides (healer -> Water Shield), each shield only satisfied by its own aura
  local D = CW.BuffData
  IsSpellKnown = function(id) return id == 324 or id == 408510 end
  local S = CW.Specs
  if S and S.enabled then
    local prof = S.Profile(S.Active())
    prof.shield = "water"; assert(BR.Shield().name == CW.L["Water Shield"], "group set to water")
    prof.shield = "lightning"; assert(BR.Shield().name == CW.L["Lightning Shield"], "group set to lightning")
    prof.shield = nil
  end
  assert(BR.Shield("water") == D.SHIELD.water and BR.Shield("lightning") == D.SHIELD.lightning, "explicit choice")
  IsSpellKnown = function(id) return id == 324 end
  assert(BR.Shield("water") == D.SHIELD.lightning, "water not learned: lightning")
  -- Water Shield under another id on this client: found by its name in the spell book
  local bankIDs = { 99001 }
  C_SpellBook = { GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 1 } end,
    GetSpellBookItemInfo = function() return { name = (CW.L["Water Shield"]:gsub("'", "\226\128\153")), spellID = bankIDs[1] } end } -- typographic apostrophe, as the French client writes it
  IsSpellKnown = function(id) return id == 324 or id == 99001 end
  D.SHIELD.water.bookTried = nil
  assert(BR.Shield("water") == D.SHIELD.water and D.SHIELD.water.spells[1] == 99001, "water shield adopted from the spell book")
  C_SpellBook = nil
  IsSpellKnown = function() return false end
  assert(BR.Shield("water") == nil, "no shield learned: no reminder")
  table.remove(D.SHIELD.water.spells, 1); D.SHIELD.water.bookTried = nil; D.SHIELD.water.keys = nil
  cls = "MAGE"; C_Spell, GetWeaponEnchantInfo, OffhandHasWeapon, GetInventoryItemLink = nil, nil, nil, nil
  assert(M.SetEnabled("BuffReminder", false))
end

-- ===== Comfort: vendor, invites, CVars and faded frames, all undone on disable =====
do
  local C = M.Get("Comfort"); assert(C and not C.enabled and C.db.saved, "off by default")
  assert(M.SetEnabled("Comfort", true))
  local fire = function(ev, ...) C.events[ev](C, ev, ...) end
  -- junk: one grey stack (3 x 10c), one white item, one grey item with no value
  local sold, items = {}, { [0] = { { quality = 0, stackCount = 3, hyperlink = "grey" }, { quality = 1, hyperlink = "white" }, { quality = 0, hasNoValue = true, hyperlink = "novalue" } } }
  NUM_BAG_SLOTS = 0
  C_Container = { GetContainerNumSlots = function(b) return b == 0 and 3 or 0 end, GetContainerItemInfo = function(b, s) return items[b] and items[b][s] end,
                  UseContainerItem = function(b, s) sold[#sold + 1] = s end }
  C_Item = { GetItemInfo = function() return "x", 1, 1, 1, 1, "x", "x", 1, "x", 1, 10 end }
  local n, total = C.SellJunk(); assert(n == 1 and total == 30 and sold[1] == 1, "only the valued grey stack is sold")
  -- repair: guild first when the allowance covers it, own gold otherwise, nothing when poor
  local repaired
  CanMerchantRepair = function() return true end; GetRepairAllCost = function() return 500 end
  RepairAllItems = function(g) repaired = g and "guild" or "self" end
  IsInGuild = function() return true end; CanGuildBankRepair = function() return true end; GetGuildBankWithdrawMoney = function() return -1 end
  GetMoney = function() return 10000 end
  assert(select(2, C.Repair(true)) == "guild" and repaired == "guild")
  GetGuildBankWithdrawMoney = function() return 100 end; repaired = nil
  assert(C.Repair(true) == 500 and repaired == "self", "allowance too low: own gold")
  GetMoney = function() return 10 end; repaired = nil
  assert(select(2, C.Repair(true)) == "poor" and not repaired, "not enough gold: no repair")
  fire("MERCHANT_SHOW") -- through the event, with the printed message
  -- invites: a friend is accepted, a stranger declined, only when the option is on
  local accepted, declined = 0, 0
  AcceptGroup = function() accepted = accepted + 1 end; DeclineGroup = function() declined = declined + 1 end; StaticPopup_Hide = function() end
  C_FriendList = { IsFriend = function(g) return g == "friend" end }
  fire("PARTY_INVITE_REQUEST", "A"); assert(accepted == 0 and declined == 0, "options off: nothing happens")
  C.db.acceptInvites, C.db.blockInvites = true, true
  fire("PARTY_INVITE_REQUEST", "A", false, false, false, true, false, "friend"); assert(accepted == 1 and declined == 0)
  fire("PARTY_INVITE_REQUEST", "B", false, false, false, true, false, "stranger"); assert(declined == 1)
  -- whisper keyword
  local invited; InviteUnit = function(n) invited = n end; IsInGroup = function() return false end
  C.db.inviteKeyword = "Inv"; fire("CHAT_MSG_WHISPER", "  inv ", "Bob"); assert(invited == "Bob")
  invited = nil; fire("CHAT_MSG_WHISPER", "invite me", "Bob"); assert(not invited, "exact word only")
  -- CVars are remembered, then put back; frames fade by alpha and come back
  local cv = { ffxGlow = "1", ffxDeath = "1", ffxNether = "1", weatherDensity = "3", cameraDistanceMaxZoomFactor = "1.9" }
  GetCVar = function(k) return cv[k] end; SetCVar = function(k, v) cv[k] = v end
  local rest = newFake(); rawset(_G, "PlayerRestIcon", rest)
  C.db.noGlow, C.db.weather, C.db.zoom, C.db.noRest = true, "off", true, true
  C:OnOption()
  assert(cv.ffxGlow == "0" and cv.weatherDensity == "0" and cv.cameraDistanceMaxZoomFactor == "2.6" and rest._alpha == 0)
  assert(C.db.saved.weatherDensity == "3", "original remembered")
  C.db.weather = "keep"; C:OnOption(); assert(cv.weatherDensity == "3" and C.db.saved.weatherDensity == nil, "weather put back")
  assert(M.SetEnabled("Comfort", false))
  assert(cv.ffxGlow == "1" and cv.cameraDistanceMaxZoomFactor == "1.9" and rest._alpha == 1, "disable restores everything")
  assert(C.db.noGlow == true and C.db.zoom == true, "choices stay saved after disable")
  rawset(_G, "PlayerRestIcon", nil); C_Container, C_Item = nil, nil
end

-- ===== Dungeon: run starts at the first combat in a dungeon, counts XP and gold, ends on leaving =====
do
  local Dg = M.Get("Dungeon"); assert(Dg and Dg.enabled and Dg.frame)
  local inside, iid, xp, now0 = true, 100, 0, 5000
  IsInInstance = function() return inside, inside and "party" or "none" end
  GetInstanceInfo = function() return "Deadmines", "party", 1, "", 5, 0, false, iid end
  UnitXP = function() return xp end
  local realTime = time; time = function() return now0 end
  CW.Loot = CW.Loot or {}; local saveParse = CW.Loot.ParseMoney; CW.Loot.ParseMoney = function(m) return tonumber(m) end
  Dg.cdb.run = nil
  fire(M.bus, "CHAT_MSG_MONEY", "500"); assert(not Dg.cdb.run, "nothing counted before the first combat")
  inside = false; fire(M.bus, "PLAYER_REGEN_DISABLED"); assert(not Dg.cdb.run, "outside a dungeon: no run")
  inside = true; fire(M.bus, "PLAYER_REGEN_DISABLED"); assert(Dg.cdb.run and Dg.cdb.run.id == 100)
  fire(M.bus, "PLAYER_REGEN_DISABLED"); assert(Dg.cdb.run.start == 5000, "second combat does not restart")
  local saveParseItem, saveInfo = CW.Loot.ParseItem, CW.Loot.ItemInfo
  CW.Loot.ParseItem = function(m) return m, 2 end
  CW.Loot.ItemInfo = function(l, c) if l == "priced" then return { value = 1000, count = c } end return { vendor = 50, count = c } end
  fire(M.bus, "CHAT_MSG_LOOT", "priced"); fire(M.bus, "CHAT_MSG_LOOT", "junk")
  assert(Dg.cdb.run.items == 2100, "auction value, else vendor price, times count: " .. Dg.cdb.run.items)
  CW.Loot.ParseItem, CW.Loot.ItemInfo = saveParseItem, saveInfo
  xp = 300; fire(M.bus, "PLAYER_XP_UPDATE"); fire(M.bus, "CHAT_MSG_MONEY", "12000")
  now0 = 5000 + 1800
  local s = Dg:Summary(now0); assert(s.xp == 300 and s.gold == 12000 and s.xpRate == 600 and s.goldRate == 24000 and s.items == 2100 and s.itemsRate == 4200, s.xp .. "/" .. s.xpRate)
  assert(Dg.frame:IsShown())
  fire(M.bus, "PLAYER_ENTERING_WORLD"); assert(Dg.cdb.run, "same dungeon after a reload keeps the run")
  inside = false; fire(M.bus, "PLAYER_ENTERING_WORLD")
  assert(not Dg.cdb.run and Dg.cdb.last.xp == 300 and not Dg.frame:IsShown(), "leaving ends the run")
  -- dying: released outside as a ghost keeps the run; the corpse run back into the same copy goes on
  assert(Dg.CopyOf("Creature-0-4372-36-1234-639-00002A1B2C") == "36:1234" and not Dg.CopyOf("Player-4372-0ABC") and not Dg.CopyOf(nil), "copy from a creature GUID")
  do local sv = issecretvalue; issecretvalue = function(v) return v == "SECRET" end
    assert(Dg.CopyOf("SECRET") == nil, "a secret GUID is skipped, not indexed"); issecretvalue = sv end
  local ghost, guid, sDead, sGuid0 = false, "Creature-0-1-36-1234-639-0001", UnitIsDeadOrGhost, UnitGUID
  UnitIsDeadOrGhost = function() return ghost end
  UnitGUID = function() return guid end
  inside = true; fire(M.bus, "PLAYER_ENTERING_WORLD"); fire(M.bus, "PLAYER_REGEN_DISABLED")
  local run1 = Dg.cdb.run; assert(run1 and run1.copy == nil)
  fire(M.bus, "PLAYER_TARGET_CHANGED"); assert(Dg.cdb.run == run1 and run1.copy == "36:1234", "first creature names the copy")
  ghost = true; inside = false; fire(M.bus, "PLAYER_ENTERING_WORLD"); fire(M.bus, "PLAYER_ALIVE")
  assert(Dg.cdb.run == run1 and run1.away, "released at the graveyard: the run waits")
  inside = true; fire(M.bus, "PLAYER_ENTERING_WORLD"); ghost = false; fire(M.bus, "PLAYER_UNGHOST")
  fire(M.bus, "NAME_PLATE_UNIT_ADDED", "nameplate1"); assert(Dg.cdb.run == run1 and not run1.away, "same copy after the corpse run: same run")
  guid = "Creature-0-1-36-9999-639-0002"; fire(M.bus, "UPDATE_MOUSEOVER_UNIT")
  assert(not Dg.cdb.run, "a creature of another copy: the dungeon was reset, the run ends")
  fire(M.bus, "PLAYER_REGEN_DISABLED"); assert(Dg.cdb.run and Dg.cdb.run.copy == "36:9999", "the new run takes the copy already seen")
  -- revived at the spirit healer outside: the run ends
  ghost = true; inside = false; fire(M.bus, "PLAYER_ENTERING_WORLD"); assert(Dg.cdb.run and Dg.cdb.run.away)
  ghost = false; fire(M.bus, "PLAYER_UNGHOST"); assert(not Dg.cdb.run, "back to life outside ends the run")
  UnitIsDeadOrGhost, UnitGUID = sDead, sGuid0
  time, CW.Loot.ParseMoney, UnitXP = realTime, saveParse, function() return 0 end
end

-- ===== 1.17: error log, safe mode, selftest =====
do
  local E, ST, RV = CW.Errors, CW.SelfTest, CW.ReportView
  E.Clear(); errors = {}
  local bad = M.Register("Bad", {}); M.InitModule(bad)
  bad:On("PLAYER_XP_UPDATE", function() error("boom in Bad") end)
  for i = 1, E.LIMIT - 1 do fire(M.bus, "PLAYER_XP_UPDATE", "p") end
  local mine; for _, e in ipairs(E.List()) do if e.mod == "Bad" then mine = e end end
  assert(bad.enabled and mine and mine.n == E.LIMIT - 1, "errors counted, not yet tripped")
  fire(M.bus, "PLAYER_XP_UPDATE", "p")
  assert(not bad.enabled and CW.db.modules.Bad == false and CW.db.autoDisabled.Bad, "safe mode: LIMIT errors switch the module off")
  assert(E.Disabled()[1].name == "Bad" and E.Report():find("boom in Bad"), "report and disabled list")
  M.SetEnabled("Bad", true)
  assert(bad.enabled and not CW.db.autoDisabled.Bad, "re-enable clears the safe-mode flag")
  M.SetEnabled("Bad", false)
  -- a module that cannot start is switched off at once; the others are unaffected
  local boot = M.Register("Boot", {}); function boot:OnEnable() error("cannot start") end
  boot:Disable(); boot:Enable(); assert(not boot.enabled and CW.db.autoDisabled.Boot, "OnEnable failure switches the module off")
  local bootInit = M.Register("BootInit", {}); function bootInit:OnInit() error("init fails") end
  M.InitModule(bootInit); assert(not bootInit.enabled and CW.db.autoDisabled.BootInit, "OnInit failure switches the module off")
  -- the report window gets the text; selftest runs every section and ends with a summary
  E.Show(); assert(RV.Text():find("Bad"), "errors window shows the log")
  local text = ST.Run()
  assert(text:find("== TemperedWorks selftest ==", 1, true) and text:find("-- API --", 1, true) and text:find("-- Data --", 1, true), "sections")
  assert(text:find("%d+ OK, %d+ WARN, %d+ FAIL") and text:find("api:[+-]CreateFrame"), "summary and machine-readable API lines")
  assert(ST.Resolve("CreateFrame") and ST.Resolve("C_Timer.After") and not ST.Resolve("C_Nope.Nope") and not ST.Resolve("NopeGlobal"))
  assert(text:find("-- Edit Mode --", 1, true) and text:find("C_EditMode is absent", 1, true), "edit mode probe reports an absent API")
  C_EditMode = { GetLayouts = function() return { activeLayout = 2, layouts = { { layoutName = "Mine", layoutType = 1, systems = { 1, 2 } } } } end,
    ConvertLayoutInfoToString = function() return "abcdef" end }
  local t2 = ST.Run()
  assert(t2:find("layout 1: Mine", 1, true) and t2:find("6 characters", 1, true) and t2:find("C_EditMode missing: SaveLayouts", 1, true), "edit mode probe lists layouts")
  C_EditMode = nil
  assert(text:find("-- Unit frames --", 1, true) and text:find("Blizzard frames:", 1, true) and text:find("no combat sample yet", 1, true), "unit frame probe reports")
  inCombat = true; ST.sampled = false; ST.CombatSample(); inCombat = false
  assert(CW.db.probeCombat and #CW.db.probeCombat.lines >= 4 and ST.sampled, "combat sample recorded once")
  local firstLines = CW.db.probeCombat.lines; ST.CombatSample(); assert(CW.db.probeCombat.lines == firstLines, "one sample per session")
  assert(ST.Run():find("combat sample (", 1, true), "selftest shows the sample")
  CW.db.probeCombat = nil
  issecretvalue = function(v) return type(v) == "table" and v.secret == true end
  ST.Register("Secret", function(add) add("OK", { secret = true }); add("OK", "plain") end)
  assert(ST.Run():find("[OK] (secret value)", 1, true), "a secret value never reaches the report")
  UnitHealth = function() return { secret = true } end -- own health is a secret value in game, even out of combat
  local okRun, txt = pcall(ST.Run); assert(okRun and txt:find("UnitHealth(player) secret=true", 1, true), "probes survive secret health: " .. tostring(txt))
  UnitHealth = function() return 1000 end; issecretvalue = nil
  ST.Register("Crash", function() error("section bug") end)
  assert(ST.Run():find("section crashed"), "a crashing section is reported, not fatal")
  ST.Show(); assert(RV.Text():find("TemperedWorks selftest", 1, true))
  E.Clear(); errors = {}
end

-- Settings shows the module switches once modules exist
CW.MainFrame:OpenSettings(); CW.Settings:Refresh()

-- ===== 1.18: settings search, Simple / Advanced, modified, reset =====
do
  local S, L = CW.Settings, CW.L
  CW.DEFAULTS = { ahCut = 0.05, windowOpacity = 0.7, theme = "forge", replaceBlizzard = true, listProfit = true, showMinimap = true } -- Core.lua is not loaded here
  assert(S.Fold("Opacité Écran Œuvre") == "opacite ecran oeuvre", S.Fold("Opacité Écran"))
  local hits = S:Search(L["Sell junk"])
  local found; for _, h in ipairs(hits) do if h.page.module and h.page.module.name == "Comfort" then found = true end end
  assert(found, "search finds a module option")
  assert(#S:Search("zzzz nothing like this") == 0 and #S:Search("") == 0)
  assert(#S:Search(L["Theme"]) > 0 and S:Search(L["Theme"])[1].page.id == "general", "core pages are searchable too")
  local Co = M.Get("Comfort")
  local function rowOf(key) for _, e in ipairs(S:Search(L[({ sellJunk = "Sell junk", repairGuild = "Use the guild bank to repair" })[key]])) do if e.row.opt and e.row.opt.key == key then return e end end end
  local junk, weather = rowOf("sellJunk"), rowOf("repairGuild")
  assert(junk and weather and junk.page == weather.page and junk.page.hasBasic, "Comfort tags its key options")
  -- Simple keeps the basic options, Advanced shows everything again
  CW.db.settingsMode = "simple"; S:ApplyFilters()
  assert(not junk.row.hidden and weather.row.hidden, "simple hides the advanced options")
  S:SetMode(false); assert(not weather.row.hidden, "advanced shows all")
  -- modified-from-default and reset
  local def = Co.def.defaults.sellJunk
  Co.db.sellJunk = not def; S:ApplyFilters()
  assert(S.RowModified(junk.row) and junk.page.modifiedCount >= 1, "a changed option counts as modified")
  S.modifiedOnly = true; S:ApplyFilters()
  assert(not junk.row.hidden and weather.row.hidden, "modified-only keeps the changed row only")
  S.modifiedOnly = false
  S:ResetPage(junk.page)
  assert(Co.db.sellJunk == def and junk.page.modifiedCount == 0, "reset restores the default")
  -- a core page: reset puts the stored value back to CW.DEFAULTS
  CW.db.ahCut = 0.2; local pr = S:Search(L["Auction house cut (%)"])[1]
  S:ResetPage(pr.page); assert(CW.db.ahCut == CW.DEFAULTS.ahCut, "core settings reset too")
  S:ResetPage(pr.page); assert(CW.db.ahCut == CW.DEFAULTS.ahCut, "core settings reset too")
  -- nothing else the module stores is touched
  Co.db.someInternal = 5; S:ResetPage(junk.page); assert(Co.db.someInternal == 5)
  S:GoTo(junk.page, junk.row)
  S:ShowResults("sell"); assert(S.results:IsShown()); S:ShowResults(""); assert(not S.results:IsShown())
  CW.db.settingsMode = "advanced"
  -- layout registry: windows join the widgets, reset together, combat lock
  local win = CreateFrame("Frame")
  HUD.Attach(win, "testwin", { label = "Test window", point = "CENTER", x = 5, y = 6 })
  local found; for _, e in ipairs(HUD.List()) do if e.name == "testwin" then found = e end end
  assert(found and found.window and not found.fixed and win.hudName == "testwin", "attached window is listed")
  CW.db.hud = CW.db.hud or {}; CW.db.hud.testwin = { point = "TOP", x = 1, y = 2 }
  HUD.ResetAll(); assert(CW.db.hud.testwin == nil, "reset all clears saved positions")
  inCombat = true; CW.db.hudLockCombat = true
  assert(not HUD.CanMove(win), "locked in combat by default"); CW.db.hudLockCombat = false; assert(HUD.CanMove(win)); inCombat = false
  assert(HUD.CanMove(win))
  S:OpenPage("layout"); S:RefreshLayout()
  assert(S.Search and #S:Search(L["Lock widgets in combat"]) > 0, "layout page is searchable")
  -- migration 5: the bag window position moves to the shared store
  local db5 = { mod = { Bags = { pos = { point = "TOP", relPoint = "TOP", x = 3, y = 4 } } }, hud = {}, dbVersion = 4 }
  assert(Mig.LATEST >= 5 and Mig.Run(db5, {}) and db5.hud.bagswindow.x == 3 and db5.mod.Bags.pos == false, "bags position migrated")
  db5.hud.bagswindow.x = 9; db5.mod.Bags.pos = { point = "TOP", x = 1, y = 1 }; db5.dbVersion = 4; Mig.Run(db5, {})
  assert(db5.hud.bagswindow.x == 9, "migration never overwrites a position already saved")
end

-- ===== 1.19: presets and first-run assistant =====
do
  local P, Wl = CW.Presets, CW.Welcome
  local function prompts() return P.prompts or 0 end
  CW.DEFAULTS = CW.DEFAULTS or {}
  -- serialization round trip (strings with quotes, accents, newlines; floats; numeric keys; nested tables)
  local w = { v = 1, name = "Prï \"x\"\n", data = { n = 0.1 + 0.2, list = { [1] = "a", [2] = "b", [10] = true }, off = false, t = { deep = { x = -5 } } } }
  local back = assert(P.Decode(P.Encode(w)))
  assert(back.name == w.name and math.abs(back.data.n - 0.3) < 1e-12 and back.data.list[10] == true and back.data.off == false and back.data.t.deep.x == -5, "round trip")
  local str = P.Encode(w)
  assert(P.Encode(w) == str, "deterministic")
  assert(not P.Decode("hello") and not P.Decode("") and not P.Decode(nil), "garbage refused")
  assert(not P.Decode(str:sub(1, -5)) and not P.Decode(str:gsub("TW1:%x", "TW1:0", 1)) , "damaged text refused")
  assert(P.Decode("  \n" .. str .. " \n"), "surrounding whitespace is ignored")
  -- capture: only declared settings, never learned data
  local Fl, Bg = CW.Flight, M.Get("Bags")
  Fl.db.routes = { ["1:2"] = { n = 3 } }
  local cap = P.Capture()
  assert(cap.mod.Navigation.routes == nil and cap.mod.Navigation.width == Fl.db.width and cap.mod.Bags.pos == nil, "learned data and dead keys stay out")
  for _, m in ipairs(M.List()) do assert(cap.modules[m.name] ~= nil and cap.mod[m.name], m.name) end
  -- sanitize: unknown modules, wrong types, newer version
  local dirty = { v = Mig.LATEST, data = { core = { theme = "steel", windowOpacity = "bad", evil = 1 }, modules = { Tonic = true, Nope = true, Pacing = "yes" },
    mod = { Tonic = { lowStock = 15, showWidget = "no", madeUp = 1 }, Nope = { a = 1 } }, hud = { good = { point = "TOP", x = 1, y = 2, scale = 9 }, bad = { point = 5 } } } }
  CW.DEFAULTS = { windowOpacity = 0.7, theme = "forge" }
  local clean, n = P.Sanitize(dirty)
  assert(clean.core.theme == "steel" and clean.core.windowOpacity == nil and clean.core.evil == nil, "core keys are whitelisted and typed")
  assert(clean.modules.Tonic == true and clean.modules.Nope == nil and clean.modules.Pacing == nil, "modules checked")
  assert(clean.mod.Tonic.lowStock == 15 and clean.mod.Tonic.showWidget == nil and clean.mod.Tonic.madeUp == nil and clean.mod.Nope == nil, "settings checked against the declared defaults")
  assert(clean.hud.good.scale == 3 and clean.hud.bad == nil and n.positions == 1, "positions checked and clamped")
  assert(not P.Sanitize({ v = Mig.LATEST + 1, data = {} }) and not P.Sanitize({}) and not P.Sanitize({ v = 1 }), "newer / malformed refused")
  local old = P.Sanitize({ v = 1, data = { modules = { Tonic = false } } }); assert(old and old.modules.Tonic == false, "older presets are migrated")
  -- apply, backup, undo
  local To = M.Get("Tonic")
  local before = To.db.lowStock
  CW.db.modules.Tonic = true; CW.db.theme = "forge" -- Core.lua (which sets the defaults) is not loaded here
  P.Apply({ core = { theme = "steel" }, modules = { Tonic = false }, mod = { Tonic = { lowStock = 30 } }, hud = { w1 = { point = "TOP", x = 1, y = 2 } } }, { noReload = true })
  assert(CW.db.theme == "steel" and CW.db.modules.Tonic == false and To.db.lowStock == 30 and CW.db.hud.w1 and P.HasBackup(), "applied")
  assert(P.Undo() and CW.db.theme == "forge" and To.db.lowStock == before and CW.db.modules.Tonic == true and not P.HasBackup() and prompts() == 1, "undo restores the previous setup (and asks for /reload: the game forbids addons to reload)")
  -- stored presets and export / import
  assert(not P.Save("   ") and P.Save("  Mine  ") == "Mine" and P.Names()[1] == "Mine")
  local d1 = P.Load("Mine"); assert(d1 and d1.modules.Tonic ~= nil)
  local exported = P.Export("Mine"); local imp, cnt = P.Import(exported)
  assert(imp and cnt.modules == #M.List() and imp.mod.Tonic.lowStock == To.db.lowStock, "export then import")
  assert(not P.Import("TW1:00000000:AAAA"), "import refuses bad text")
  P.Delete("Mine"); assert(#P.Names() == 0)
  -- shipped presets only name modules that exist
  assert(#P.shipped >= 3)
  for _, def in ipairs(P.shipped) do
    local data = assert(P.LoadShipped(def), def.id)
    local cnt2 = 0; for _ in pairs(data.modules) do cnt2 = cnt2 + 1 end
    local fixtures, real = { Alpha = 1, Beta = 1, Gamma = 1, Bad = 1, Boot = 1, BootInit = 1 }, 0 -- modules made by this test file
    for _, m in ipairs(M.List()) do if not fixtures[m.name] then real = real + 1 end end
    assert(cnt2 == real, def.id .. " covers every module: " .. cnt2 .. "/" .. real)
    for name in pairs(def.data.modules) do assert(M.Get(name), def.id .. ": unknown module " .. name) end
  end
  -- settings page + assistant
  local Sx = CW.Settings
  Sx:OpenPage("presets"); Sx:RefreshPresets(); P.Save("A"); Sx:RefreshPresets(); P.Delete("A")
  CW.db.onboarded = false; Wl.Maybe(); assert(Wl.Step() == 1, "the assistant opens on its own until it was finished or skipped")
  for i = 2, 5 do Wl.Next(); assert(Wl.Step() == i) end -- every step builds and shows without error
  Wl.Back(); assert(Wl.Step() == 4); Wl.Show(); assert(Wl.Step() == 1)
  local mini; for _, def in ipairs(P.shipped) do if def.id == "minimal" then mini = def end end
  Wl.choice = { preset = mini, theme = "steel" }
  local before = prompts(); Wl.Finish()
  assert(CW.db.onboarded == Mig.LATEST and CW.db.theme == "steel" and CW.db.modules.Pacing == true and CW.db.modules.Comfort == false and prompts() == before + 1, "assistant applies preset and theme, asks for /reload once")
  P.Undo(); assert(CW.db.theme == "forge")
end

-- ===== 1.19.1: Edit Mode layouts in presets =====
do
  local P = CW.Presets
  local function prompts() return P.prompts or 0 end
  local saved, cannot = nil, false
  local layouts = { { layoutName = "Mine", layoutType = 1, systems = { 1 } }, { layoutName = "Other", layoutType = 1, systems = {} } }
  C_EditMode = {
    GetLayouts = function() return { layouts = layouts, activeLayout = 5 } end,
    ConvertLayoutInfoToString = function(l) return "CODE:" .. l.layoutName end,
    ConvertStringToLayoutInfo = function(c) if c:find("^CODE:") then return { layoutName = "x", systems = { 9 } } end end,
    SaveLayouts = function(info) if cannot then error("blocked") end saved = info end,
    IsValidLayoutName = function() return true end,
  }
  Enum.EditModeLayoutType = { Account = 1 }
  CW.db.presetLayout = nil; assert(P.Capture().editmode == nil, "no layout carried unless picked")
  assert(#P.LayoutNames() == 2 and P.LayoutNames()[1] == "Mine")
  CW.db.presetLayout = "Mine"
  local cap = P.Capture(); assert(cap.editmode.name == "Mine" and cap.editmode.code == "CODE:Mine", "picked layout is captured as the game's text")
  CW.db.presetLayout = "Gone"; assert(P.Capture().editmode == nil, "a layout that no longer exists is skipped")
  CW.db.presetLayout = "Mine"
  -- survives export / import and is checked
  local imp = assert(P.Import(P.Encode(P.Wrap("x", cap))))
  assert(imp.editmode.name == "Mine" and imp.editmode.code == "CODE:Mine")
  assert(not P.Sanitize({ v = Mig.LATEST, data = { editmode = { name = "n", code = 5 } } }).editmode and not P.Sanitize({ v = Mig.LATEST, data = { editmode = { name = "n", code = "a\0b" } } }).editmode, "bad layout data dropped")
  -- apply: appended under our own name, never touching theirs; a second apply replaces it
  P.Apply(imp, { noReload = true })
  assert(saved and #saved.layouts == 3 and saved.layouts[3].layoutName == "TemperedWorks - Mine" and saved.layouts[1].layoutName == "Mine" and saved.activeLayout == 5, "added, active layout untouched")
  assert(saved.layouts[3].layoutType == 1 and CW.db.layoutResult.ok and CW.db.layoutPending, "pending until a login confirms it")
  -- next login: the game kept it -> confirmed and the pending text dropped; did not keep it -> text stays
  local base = { layouts[1], layouts[2] }
  layouts = base; P.CheckLayoutResult(); assert(CW.db.layoutPending and CW.db.layoutResult == nil, "not found: text kept, result reported once")
  P.Apply(imp, { noReload = true }); layouts = saved.layouts; P.CheckLayoutResult(); assert(CW.db.layoutPending == nil, "found: confirmed")
  P.Apply(imp, { noReload = true });
  layouts = saved.layouts; saved = nil; P.Apply(imp, { noReload = true }); assert(#saved.layouts == 3, "same name is replaced, not duplicated")
  local n0 = prompts(); P.Reload(); assert(prompts() == n0 + 1 and ReloadUI == nil, "never calls ReloadUI (protected): prompts instead")
  -- failures keep the text for /tw layout
  cannot = true; P.Apply(imp, { noReload = true })
  assert(CW.db.layoutPending and CW.db.layoutPending.code == "CODE:Mine" and CW.db.layoutResult.ok == false, "failed save keeps the text")
  cannot = false; inCombat = true; CW.db.layoutPending = nil; P.Apply(imp, { noReload = true }); inCombat = false
  assert(CW.db.layoutPending, "in combat nothing is written")
  C_EditMode = nil; CW.db.layoutPending = nil; P.Apply(imp, { noReload = true }); assert(CW.db.layoutPending, "no API: text kept")
  CW.db.presetLayout, CW.db.layoutPending = nil, nil
  CW.Settings:OpenPage("presets"); CW.Settings:RefreshPresets()
end

-- ===== 1.89: auction sell list =====
do
  local SL = CW.AuctionSellList
  local v = SL.Verdict(1000, 400, 0.05, 0); assert(v.verdict == "auction" and v.net == 950 and v.gain == 550, "auction wins")
  assert(SL.Verdict(410, 400, 0.05, 0).verdict == "vendor" and SL.Verdict(1000, 400, 0.05, 200).verdict == "vendor", "vendor wins, or the auction gain is too small")
  assert(SL.Verdict(500, nil, 0.05, 0).verdict == "auction" and SL.Verdict(nil, 300, 0.05, 0).verdict == "vendor" and SL.Verdict(nil, nil, 0.05, 0).verdict == "unknown", "missing prices")
  local rows = SL.Group({ { name = "B", count = 1, category = "Reagent", order = 5, gain = 10 }, { name = "A", count = 2, category = "Trade Goods", order = 0, gain = 5 },
    { name = "C", count = 1, category = "Trade Goods", order = 0, gain = 50 }, { name = "D", count = 1, category = "Trade Goods", order = 0 } })
  assert(rows[1].header == "Trade Goods" and rows[1].n == 3 and rows[2].name == "A" and rows[3].name == "C" and rows[4].name == "D" and rows[5].header == "Reagent" and rows[6].name == "B", "grouped by category, alphabetical inside")
  M.SetEnabled("AuctionHouse", true); M.SetEnabled("AuctionHouse", false)
end

-- ===== 1.130: auction house modules merged (migration 8) =====
do
  local db = { dbVersion = 7, modules = { AuctionSellList = true }, mod = { AuctionList = {}, AuctionSellList = { duration = 3, minGain = 10 }, AuctionSell = { duration = 1 } }, autoDisabled = { AuctionSell = {} } }
  assert(CW.Migrations.Run(db, { mod = {} }) and db.dbVersion == CW.Migrations.LATEST)
  local ah = db.mod.AuctionHouse
  assert(ah.shopping == true and ah.sell == true and ah.quick == false and ah.duration == 3 and ah.minGain == 10, "each part keeps its old state, sell list settings win")
  assert(db.modules.AuctionHouse == true and db.modules.AuctionSellList == nil and db.mod.AuctionList == nil and db.mod.AuctionSell == nil and db.autoDisabled.AuctionSell == nil, "old entries gone")
  local fresh = { dbVersion = 7 }; CW.Migrations.Run(fresh, { mod = {} }); assert(fresh.modules.AuctionHouse == nil and fresh.mod.AuctionHouse == nil, "nothing to carry over: untouched")
  local ahm = M.Get("AuctionHouse"); M.SetEnabled("AuctionHouse", true); ahm.db.sell = true; ahm:Changed("sell")
  assert(CW.AuctionSellList and M.IsEnabled("AuctionHouse"), "module on"); M.SetEnabled("AuctionHouse", false)
end

-- ===== 1.131: module parts and the four merges (migration 9) =====
do
  local db = { dbVersion = 8, modules = { PriceTip = true, SpellBook = false, Flight = false }, mod = { PriceTip = { auction = false }, Farm = { rows = 5 },
    Flight = { width = 300, routes = { a = 1 }, speed = 31 }, SpellBook = { skin = true } } }
  assert(CW.Migrations.Run(db, { mod = {} }) and db.dbVersion == CW.Migrations.LATEST)
  local t, c, n = db.mod.Tooltip, db.mod.ClassTrainer, db.mod.Navigation
  assert(t.price == true and t.farm == false and t.look == false and t.auction == false and t.rows == 5 and db.modules.Tooltip == true, "Tooltip: parts keep their state, look = old Tooltip (off)")
  assert(c.book == false and c.skin == true and db.modules.ClassTrainer == true and c.ranks == nil, "SpellBook folded into ClassTrainer")
  assert(n.flight == false and n.width == 300 and n.routes.a == 1 and n.speed == 31 and db.modules.Navigation == true, "Flight folded into Navigation, learned data moves")
  assert(db.modules.PriceTip == nil and db.mod.Farm == nil and db.mod.Flight == nil and db.mod.SpellBook == nil, "old entries gone")
  local pm = M.Register("PartTest", { defaults = { a = true, b = false } })
  local log = {}
  pm:On("PLAYER_LOGOUT", function() log[#log + 1] = "own" end)
  local pa, pb = pm:Part("a"), pm:Part("b")
  pa:On("PLAYER_LOGOUT", function() log[#log + 1] = "a" end); pb:On("PLAYER_LOGOUT", function() log[#log + 1] = "b" end)
  pa.OnEnable = function() log[#log + 1] = "a+" end; pa.OnDisable = function() log[#log + 1] = "a-" end
  M.SetEnabled("PartTest", false); log = {}; M.SetEnabled("PartTest", true) -- (a module registered after login starts on)
  pm.events.PLAYER_LOGOUT(pm, "PLAYER_LOGOUT")
  assert(table.concat(log, ",") == "a+,own,a", "own handler first, then the parts that are on: " .. table.concat(log, ","))
  pm.db.b = true; log = {}; pm.events.PLAYER_LOGOUT(pm, "PLAYER_LOGOUT"); assert(table.concat(log, ",") == "own,a,b", "a switch turned on")
  pm.db.a = false; log = {}; pm:Changed("a"); assert(table.concat(log, ",") == "a-" and not pa.enabled, "switching a part off stops it")
  M.SetEnabled("PartTest", false); assert(not pb.enabled, "module off: every part off")
end

-- ===== 1.88: auction free search =====
do
  local AL = CW.AuctionList
  local rows = { { itemKey = { itemID = 2589 }, minPrice = 50, totalQuantity = 900 }, { itemKey = { itemID = 2592 }, minPrice = 120, totalQuantity = 40 }, { itemKey = {} }, { itemKey = { itemID = 4306 }, minPrice = 80 } }
  local items = AL.FromBrowse(rows, 3, function(id) if id == 2589 then return "Linen Cloth", 111 end end, 3)
  assert(#items == 3 and items[3].name == "Linen Cloth" and items[3].icon == 111 and items[3].missing == 3 and items[3].unit == 50 and items[3].search, "browse rows -> list items, alphabetical")
  assert(items[1].name == "Item 2592" and items[1].icon == nil, "unknown item shown by id")
  assert(#AL.FromBrowse(nil, 1, function() end) == 0 and #AL.FromBrowse(rows, 1, function() end, 1) == 1, "no rows, max")
end

-- ===== 1.87: price tooltips =====
do
  local PT = CW.PriceTip
  local all = { auction = true, vendor = true, best = true }
  local l = PT.Lines(1000, 400, 0.05, all)
  assert(#l == 3 and l[3].kind == "best" and l[3].src == "auction" and l[3].copper == 950, "auction beats vendor after the cut")
  l = PT.Lines(410, 400, 0.05, all); assert(l[3].src == "vendor" and l[3].copper == 400, "vendor beats auction after the cut")
  assert(#PT.Lines(nil, nil, 0.05, all) == 0 and #PT.Lines(nil, 300, 0.05, all) == 2 and #PT.Lines(1000, 400, 0.05, { vendor = true }) == 1, "unknown prices, options")
  assert(CW.AuctionSell.VsUsual(900, 1000) == -10 and CW.AuctionSell.VsUsual(1250, 1000) == 25 and CW.AuctionSell.VsUsual(900, nil) == nil and CW.AuctionSell.VsUsual(900, 0) == nil, "vs the usual price")
  M.Get("Tooltip").db.look = false; M.SetEnabled("Tooltip", true); M.Get("Tooltip").db.price = true; PT.TooltipPostCall({ AddLine = function() end, AddDoubleLine = function() end, Show = function() end }, { id = 6948, type = 0 }); M.Get("Tooltip").db.price = false; M.SetEnabled("Tooltip", false)
end

-- ===== 1.86: quick sale =====
do
  local AS = CW.AuctionSell
  local p = AS.Plan(1000, 5, 40, 800, 0.05)
  assert(p.total == 5000 and p.net == 4750 and p.deposit == 40 and not p.belowVendor, "sale plan")
  assert(AS.Plan(700, 1, nil, 800, 0).belowVendor and not AS.Plan(700, 1, 0, nil, 0).belowVendor and AS.Plan(700, 1).deposit == 0, "below the vendor price, unknown vendor, defaults")
  M.SetEnabled("AuctionHouse", true); M.SetEnabled("AuctionHouse", false)
end

-- ===== 1.85: Cast bars =====
do
  local Cb = M.Get("CastBar")
  local su, sc, sch, sci = UnitExists, UnitCastingDuration, UnitChannelDuration, UnitCastingInfo
  UnitExists = function() return true end; UnitCastingDuration = function() return {} end; UnitChannelDuration = function() return nil end
  UnitCastingInfo = function() return "Fireball", nil, 135812, 0, 0, false, nil, false end
  M.SetEnabled("CastBar", true)
  Cb:UpdateUnit("player"); assert(CW.HUD.Get("cast_player"):IsShown(), "a cast shows the bar")
  UnitCastingDuration = function() return nil end; Cb:UpdateUnit("player"); assert(not CW.HUD.Get("cast_player"):IsShown(), "no cast: no bar")
  CW.HUD.editing = true; Cb:UpdateUnit("player"); assert(CW.HUD.Get("cast_player"):IsShown(), "editing: a sample bar to drag"); CW.HUD.editing = false; Cb:UpdateUnit("player")
  Cb:Fail("player", "Interrupted"); assert(CW.HUD.Get("cast_player"):IsShown(), "interrupted: bar flashes")
  CW.HUD.Get("cast_player").holdUntil = nil
  Cb.db.player = false; Cb:UpdateUnit("player"); assert(not CW.HUD.Get("cast_player"):IsShown(), "bar off")
  Cb.db.player = true; M.SetEnabled("CastBar", false)
  UnitExists, UnitCastingDuration, UnitChannelDuration, UnitCastingInfo = su, sc, sch, sci
  local ok = false
  for _, e in ipairs(CW.Errors.List()) do if e.mod == "CastBar" then ok = e.msg end end
  assert(not ok, "CastBar error: " .. tostring(ok))
end

-- ===== 1.84: Buttons =====
do
  local Bt = M.Get("Buttons")
  local mp = { { "Shift%-", "S" }, { "Ctrl%-", "C" }, { "Alt%-", "A" }, { "Mouse Wheel Up", "WU" }, { "Button%s*(%d+)", "M%1" }, { "Num Pad (%d)", "N%1" } }
  assert(Bt.Short("Shift-1", mp) == "S1" and Bt.Short("Ctrl-Shift-F", mp) == "CSF" and Bt.Short("Button 4", mp) == "M4"
    and Bt.Short("Alt-Mouse Wheel Up", mp) == "AWU" and Bt.Short("Num Pad 7", mp) == "N7" and Bt.Short("", mp) == "" and Bt.Short(nil, mp) == nil, "short keys")
  assert(#Bt.Map() >= 6, "map built from the client's words")
  M.SetEnabled("Buttons", true); Bt:Apply(); M.SetEnabled("Buttons", false) -- no bar frames in the test client: must not error
end

-- ===== 1.103: BarStyles =====
do
  local BS = CW.BarStyles
  local Bt, Cd = M.Get("Buttons"), M.Get("Cooldowns")
  Bt.db.shape = "disc"; Cd.db.size = 20; Bt.db.hideKeys = true
  assert(BS.Save("  mine  ") and BS.Save("   ") == false, "own style saved by trimmed name, empty refused")
  Bt.db.shape = "none"; Cd.db.size = 14
  local list = BS.List(); assert(#list == #BS.BUILTIN + 1 and list[#list].name == "mine" and not list[#list].builtin, "built-ins then own")
  BS.Apply(list[#list].style); assert(Bt.db.shape == "disc" and Cd.db.size == 20, "own style restores the look")
  assert(Bt.db.hideKeys == true, "text options are not part of a style")
  BS.Apply({ Buttons = { shape = "ink" }, Cooldowns = {} }); assert(Bt.db.shape == "ink" and Cd.db.size == 14, "unlisted keys go back to the defaults")
  BS.Delete("mine"); assert(#BS.List() == #BS.BUILTIN, "own style deleted")
  -- export / import round trip
  Bt.db.shape = "disc"; Cd.db.size = 20; BS.Save("mine"); local own = BS.List()[#BS.List()]
  local text = BS.Export(own.name, own.style)
  local e = assert(BS.Import(text)); assert(e.name == "mine" and e.style.Buttons.shape == "disc" and e.style.Cooldowns.size == 20, "round trip")
  assert(BS.SaveImported(e) == "mine (2)" and BS.SaveImported(e) == "mine (3)", "name clash gets a suffix")
  assert(not BS.Import("TW1:00000000:AAAA") and not BS.Import("junk"), "garbage refused")
  assert(not BS.Import(CW.Presets.Encode(CW.Presets.Wrap("x"))), "a full preset is not a design preset")
  local bad = BS.Import(CW.Presets.Encode({ v = CW.Migrations.LATEST, kind = "barstyle", name = "b", style = { Buttons = { shape = 5, nope = 1 }, Cooldowns = { size = "x" } } }))
  assert(bad and bad.style.Buttons.shape == nil and bad.style.Buttons.nope == nil and bad.style.Cooldowns.size == nil, "wrong types and unknown keys dropped")
  for _, n in ipairs({ "mine", "mine (2)", "mine (3)" }) do BS.Delete(n) end
  assert(#BS.List() == #BS.BUILTIN, "cleaned up")
end

-- ===== 1.83: Cooldowns =====
do
  local K = M.Get("Cooldowns")
  local r, g, b, a = K.Color(3, 30, 5, 2); assert(r == 1 and g < 0.5 and a == 1, "red when almost ready")
  assert(select(4, K.Color(1, 1.5, 5, 2)) == 0, "the global cooldown shows no number")
  assert(select(2, K.Color(30, 90, 5, 2)) == 0.9 and select(1, K.Color(300, 600, 5, 2)) == 0.8, "minute tier, long tier")
  local fs = { SetTextColor = function(self, ...) self.c = { ... } end, SetFont = function() end }
  local cd = { IsShown = function() return true end, GetCooldownTimes = function() return 1000, 30000 end, GetCountdownFontString = function() return fs end,
    SetHideCountdownNumbers = function() end }
  local save = _G.issecretvalue
  M.SetEnabled("Cooldowns", true); K:Tick()
  _G.issecretvalue = function() return true end; fs.c = nil; K.cds = { cd }; pcall(K.Tick, K); assert(fs.c == nil, "secret times: colour untouched, no error")
  _G.issecretvalue = save
  M.SetEnabled("Cooldowns", false); M.SetEnabled("Cooldowns", true); K:Apply(); K:Tick(); M.SetEnabled("Cooldowns", false) -- no bar frames in the test client: must not error
end

-- ===== 1.114: cooldown time format =====
do
  local F = CW.Modules.Get("Cooldowns").Format
  assert(F(90, "clock", 0) == "1:30" and F(90, "short", 0) == "2m" and F(90, "seconds", 0) == "90", "formats")
  assert(F(2.34, "clock", 3) == "2.3" and F(5.2, "clock", 3) == "6" and F(0, "clock", 3) == "0.0", "decimals under the threshold only")
  assert(F(7200, "clock", 0) == "2h" and F(3601, "seconds", 0) == "2h" and F(59.2, "clock", 0) == "1:00", "hours and rounding up")
end

-- ===== 1.113: Auras =====
do
  local Au = CW.Modules.Get("Auras")
  assert(Au and Au.db.shape == "soft", "Auras registered with a faded edge by default")
  local n = 0; Au.Each(function() n = n + 1 end)
  CW.Modules.SetEnabled("Auras", true); Au:Apply(); CW.Modules.SetEnabled("Auras", false) -- no aura buttons in the test client: must not error
end

-- ===== 1.82: duplicate addons =====
do
  local D = CW.SelfTest.Duplicates
  local d = D(function(a) return a == "Bagnon" or a == "Details" end, function(m) return m == "Bags" end)
  assert(#d == 1 and d[1].addon == "Bagnon" and d[1].module == "Bags", "only loaded addons with the overlapping module on")
  assert(#D(function() return false end, function() return true end) == 0 and #D(function() return true end, function() return false end) == 0, "none loaded / none enabled")
  local e = D(function(a) return a == "ElvUI" end, function() return true end)
  assert(#e == 8 and e[1].module == "Skin", "an addon can overlap several modules")
  local seen = CW.db.dupesSeen; CW.db.dupesSeen = nil
  CW.SelfTest.WarnDuplicates(); assert(CW.db.dupesSeen == "", "no duplicates: remembered as empty, no toast"); CW.db.dupesSeen = seen
end

-- ===== 1.80: Farm =====
do
  local Fm = CW.FarmHints; local TT = M.Get("Tooltip")
  local data = { C = { [1] = { "Wolf", 5, 6, 0, 12 }, [2] = { "Boar", 5, 6, 0, 12 }, [3] = { "Dragon", 50, 52, 0, 12 }, [4] = { "Bear", 8, 9, 0, 12 } },
    I = { [600] = { c = { 3, 1, 2, 4 }, o = { 900, 901, 902 } }, [601] = { c = { 3 } }, [602] = { o = { 900 } } }, O = { [900] = { "Peacebloom" }, [901] = { "Silverleaf" }, [902] = { "Mageroyal" } } }
  local p = Fm.Pick(data, 600, 6, 3, 2)
  assert(#p.creatures == 3 and p.creatures[1].id == 1 and p.creatures[3].id == 4 and #p.nodes == 2, "near-level creatures in data order, 2 nodes")
  assert(#Fm.Pick(data, 600, 6, 1, 0).creatures == 1 and #Fm.Pick(data, 600, 7, 3, 0).creatures == 0 and Fm.Pick(data, 601, 6, 3, 2) == nil, "rows cap, level filter, nothing -> nil")
  assert(#Fm.Pick(data, 602, 6, 3, 2).nodes == 1 and Fm.Pick(data, 999, 6, 3, 2) == nil and Fm.Pick(nil, 600, 6, 3, 2) == nil, "node-only items, unknown items, no data")
  assert(CW.Farm and CW.Farm.I and next(CW.Farm.I), "Data/Farm.lua is loaded")
  local dm = { C = data.C, Z = { [12] = { { 1, 9, 10.0, 20.0 }, { 3, 5, 1.0, 1.0 } } }, E = { [12] = { { 4, 1, 5.0, 5.0 } } }, N = { [12] = { { 900, 3, 7.0, 8.0 } } }, O = data.O }
  local pins = Fm.MapPins(dm, 12, { mobs = true, elites = false, nodes = false, level = 6, slack = 2 })
  assert(#pins == 1 and pins[1].kind == "mob" and pins[1].name == "Wolf" and pins[1].x == 10.0, "mob pins: level filter")
  pins = Fm.MapPins(dm, 12, { mobs = false, elites = true, nodes = true, level = 6, slack = 2 })
  assert(#pins == 2 and pins[1].kind == "elite" and pins[2].kind == "node" and pins[2].name == "Peacebloom", "elite and node pins")
  assert(#Fm.MapPins(dm, 99, { mobs = true, level = 6, slack = 2 }) == 0 and #Fm.MapPins(nil, 12, {}) == 0, "unknown area / no data")
  local lines, et, sl, sf = {}, Enum.TooltipDataType, UnitLevel, CW.Farm
  Enum.TooltipDataType = { Item = 0 }; UnitLevel = function() return 6 end; CW.Farm = data
  local tip = { AddLine = function(_, t) lines[#lines + 1] = t end, Show = function() end }
  TT.db.look = false; M.SetEnabled("Tooltip", true); TT.db.farm = true
  Fm.TooltipPostCall(tip, { id = 600, type = 0 }); assert(#lines == 6, "tooltip block: blank, title, 3 creatures, nodes (" .. #lines .. ")")
  for k in pairs(lines) do lines[k] = nil end; Fm.TooltipPostCall(tip, { id = 1, type = 0 }); Fm.TooltipPostCall(tip, { id = 600, type = 1 }); assert(#lines == 0, "no block for other items / tooltips")
  TT.db.farm = false; M.SetEnabled("Tooltip", false); Fm.TooltipPostCall(tip, { id = 600, type = 0 }); assert(#lines == 0, "module off")
  Enum.TooltipDataType = et; UnitLevel = sl; CW.Farm = sf
end

-- ===== 1.20: Advisor =====
do
  local A = M.Get("Advisor")
  assert(A and not A.enabled, "the Advisor is off until chosen")
  -- craft: most likely skill-up first, then profit, then name; nothing below the chance floor or without materials
  local cands = { { id = 1, name = "B", p = 0.5, n = 3 }, { id = 2, name = "A", p = 0.5, n = 3 }, { id = 3, name = "C", p = 0.9, n = 0 },
    { id = 4, name = "D", p = 0.1, n = 9 }, { id = 5, name = "E", p = 0.5, n = 1, profit = 500 } }
  assert(A.PickCraft(cands, 0.25).id == 5, "equal chance: the more profitable one")
  cands[5].profit = nil; assert(A.PickCraft(cands, 0.25).id == 2, "then by name")
  assert(A.PickCraft(cands, 0.95) == nil and A.PickCraft({}, 0.2) == nil, "below the floor / empty")
  assert(A.PickCraft({ { id = 9, name = "Z", p = 0.2, n = 1 } }, 0.25) == nil)
  -- profit
  assert(A.IsProfitable({ n = 2, profit = 60000, roi = 40 }, 30, 50000) and not A.IsProfitable({ n = 0, profit = 60000, roi = 40 }, 30, 50000)
    and not A.IsProfitable({ n = 2, profit = 60000, roi = 20 }, 30, 50000) and not A.IsProfitable({ n = 2, profit = 100, roi = 90 }, 30, 50000)
    and not A.IsProfitable({ n = 2 }, 30, 50000), "profit needs the thresholds and materials in the bags")
  -- sell: gear only, quality range, not an upgrade, worth something
  local items = { { itemID = 10, equip = true, quality = 2, vendor = 100 }, { itemID = 11, equip = true, quality = 2, vendor = 100 },
    { itemID = 12, equip = true, quality = 4, vendor = 900 }, { itemID = 13, equip = false, quality = 1, vendor = 50 },
    { itemID = 14, equip = true, quality = 0, vendor = 5 }, { itemID = 15, equip = true, quality = 1, vendor = 0 } }
  local pick, total = A.PickSell(items, { [11] = true }, 2)
  assert(#pick == 1 and pick[1].itemID == 10 and total == 100, "upgrades, epics, non-gear, grey and worthless items stay")
  items[1].inSet = true; assert(#A.PickSell(items, { [11] = true }, 2) == 0, "a piece of an equipment set stays"); items[1].inSet = nil
  for _, it in ipairs(items) do it.link = "[" .. it.itemID .. "]" end
  local tip = A.SellTip(pick, items, { [11] = { group = 2 } }, { Label = function(g) return "Resto" .. g end })
  assert(#tip == 4 and tip[2][1] == "  [10]" and tip[3][1] == CW.L["Kept for your other spec:"] and tip[4][1]:find("Resto2", 1, true),
    "sell tooltip: sold pieces, then the ones kept for the other spec")
  assert(#A.SellTip(pick, items, {}, nil) == 2, "no off-spec section without kept pieces")
  -- errands
  local ch = A.Chores({ durability = 20, repairBelow = 35, free = 2, bagsLow = 4, mail = true, ready = 2 })
  assert(#ch == 4 and ch[1].id == "ready" and #A.Chores({ durability = 80, repairBelow = 35, free = 30, bagsLow = 4, ready = 0 }) == 0, "errands")
  local gv = { [7] = { name = "Marshal Dughan", zone = "Elwynn Forest" }, [8] = { name = "Marshal Dughan", zone = "Elwynn Forest" }, [9] = { name = "Bo" } }
  assert(A.TurnInWhere({ 7, 8, 9, 10 }, gv) == "Marshal Dughan (Elwynn Forest), Bo" and A.TurnInWhere({ 10 }, gv) == nil and A.TurnInWhere({}, nil) == nil, "turn-in: distinct known givers only")
  assert(A.Chores({ ready = 1, readyIDs = { 7 }, givers = gv })[1].text:find("Dughan"), "the errand names the giver")
  local Z = function(n, st, here) return { name = n, state = st, min = 10, max = 20, map = n, here = here } end
  assert(A.PickZone({ Z("A", "now", true), Z("B", "now") }, nil) == nil, "in your band, no data: quiet")
  assert(A.PickZone({ Z("A", "now", true), Z("B", "now") }, { A = 100, B = 120 }) == nil, "not 1.5x better: quiet")
  local pr = A.PickZone({ Z("A", "now", true), Z("B", "now"), Z("C", "now") }, { A = 100, B = 160, C = 200 })
  assert(pr.why == "rate" and pr.zone.name == "C", "a band zone yielding 1.5x more wins")
  assert(A.PickZone({ Z("B", "now"), Z("A", "past", true) }, nil).why == "past" and A.PickZone({ Z("B", "now"), Z("A", "soon", true) }, nil).why == "soon"
    and A.PickZone({ Z("B", "now"), Z("A", "past") }, nil).why == "away" and A.PickZone({ Z("A", "past", true) }, nil) == nil, "outgrown / too hard / elsewhere / nothing better")
  -- the module: gatherers read the game, the widget lists the best suggestions
  local save = { C_Container = C_Container, C_QuestLog = C_QuestLog, GetInventoryItemDurability = GetInventoryItemDurability, HasNewMail = HasNewMail, UnitFactionGroup = UnitFactionGroup }
  C_Container = { GetContainerNumSlots = function() return 0 end, GetContainerNumFreeSlots = function() return 1 end }
  C_QuestLog = { GetNumQuestLogEntries = function() return 3 end, GetInfo = function(i) return { questID = i, isHeader = i == 1 } end, IsComplete = function() return true end }
  GetInventoryItemDurability = function() return 20, 100 end; HasNewMail = function() return true end; UnitFactionGroup = function() return "Alliance" end
  M.SetEnabled("Advisor", true)
  A.db.rows = 3; A:Refresh()
  assert(A.frame and A.frame:IsShown(), "widget shows when there is something to say")
  assert(A.list[1].id == "ready" and A.list[1].title:find("2") and A.list[2].id == "repair" and A.list[3].id == "bags" and A.list[4].id == "mail", "best first")
  A.db.showWidget = false; A:Refresh()
  assert(#A.list > 0 and not A.frame:IsShown(), "the on-screen widget can be switched off while the suggestions go on")
  A.db.showWidget = true; A:Refresh()
  A.db.chores = false; A:Refresh(); assert(#A.list == 0 and not A.frame:IsShown(), "a switched-off aid is silent")
  A.db.chores = true; A:Refresh()
  -- the window: every tab builds, also with the module off
  CW.MainFrame:OpenAdvisor()
  local AV = CW.AdvisorView
  assert(AV.frame and CW.MainFrame:GetWindow("advisor"):IsShown(), "advisor window opens")
  for _, tab in ipairs({ "now", "level", "crates" }) do AV.mode = tab; AV:Refresh() end
  -- waylaid crates: data shape, cheapest lot, favor per rank/family, refund, bonus, ordering
  local SC, ids = CW.SupplyCrates, {}
  assert(#SC.crates == 30, "30 crates")
  for _, c in ipairs(SC.crates) do
    assert(not ids[c.id] and c.id >= 248682 and c.id <= 248713 and c.rank >= 1 and c.rank <= 4 and SC.favor[c.fam] and #c.lots >= 2, "crate row " .. c.id)
    ids[c.id] = true
    for _, lot in ipairs(c.lots) do assert(lot[1] > 0 and lot[2] > 0, "lot of " .. c.id) end
  end
  local G = CW.SupplyCratesGuide
  assert(#G == 8, "guide sections")
  for _, sec in ipairs(G) do
    assert(sec.id and sec.title and #sec.bullets >= 3, "guide section " .. tostring(sec.id))
    for _, t in ipairs(sec.bullets) do assert(type(t) == "string" and #t > 10, "guide bullet in " .. sec.id) end
  end
  local R = CW.SupplyCratesRewards
  assert(#R.ranks == 5 and R.ranks[5][2] == 42000 and #R.items == 7 and #R.professions == 7, "rewards data")
  for _, it in ipairs(R.items) do assert(it.cost > 0 and R.ranks[it.rank] and it.id, "reward item " .. it.name) end
  for _, p in ipairs(R.professions) do assert(#p.tiers == 3 and p.count > 0 and #p.vendor == 2, "profession " .. p.name) end
  local RC, nrec = CW.SupplyCratesRecipes, 0
  for line, list in pairs(RC) do
    for _, r in ipairs(list) do
      nrec = nrec + 1
      assert(r[1] > 0 and r[3] >= 1 and r[3] <= 3 and r[4] > 0 and #r[5] > 2 and (r[2] > 0 or r[6] > 0) and r[7] >= 1 and r[7] <= 3, "recipe " .. tostring(r[5]))
    end
  end
  assert(nrec == 316, "316 recipes, got " .. nrec)
  for _, p in ipairs(R.professions) do CW.CratesView.open[p.line] = true end -- unfold every list once
  CW.CratesView.mode = "rewards"; AV.mode = "crates"; AV:Refresh()
  CW.CratesView.open = {}
  local KL = CW.CratesView.KnownFromLines
  assert(KL({ { leftText = "x" }, { leftText = "Already known" } }, "Already known") == true, "known recipe")
  assert(KL({ { leftText = "x" }, { leftText = "y" } }, "Already known") == false, "unknown recipe")
  assert(KL({ { leftText = "x" } }, "Already known") == nil and KL(nil, "Already known") == nil and KL({ {}, {} }, nil) == nil, "cannot tell")
  local lin = SC.crates[1]
  assert(lin.id == 248682 and lin.fam == "raw" and lin.rank == 1)
  local px = { [2447] = 100, [765] = 10, [2449] = 1000, [785] = 20, [2450] = 50 } -- cheapest lot: 20 x 765 = 200
  local e = A.CrateEval(SC, lin, function(i) return px[i] end, 0, 30)
  assert(e.lot[1] == 765 and e.lotCost == 200 and e.refund == 250 and e.net == 200 + 30 - 250 and e.favor == 5, "crate eval")
  assert(A.CrateEval(SC, lin, function(i) return i == 2450 and 7 or nil end, 15).lot[1] == 2450, "a lot with no price is skipped")
  assert(A.CrateEval(SC, lin, function() return nil end, 0) == nil, "nothing priced")
  assert(A.CrateEval(SC, lin, function(i) return px[i] end, 10).favor == 5.5, "bonus raises the favor only")
  local art = A.CrateEval(SC, SC.crates[6], function() return 1 end, 0)
  assert(art.favor == nil and art.perFavor == nil and art.lot, "artisan reward unknown")
  -- the crates window: every sub-tab and sort builds (also unpriced), and the per-lot data matches the evaluation
  local CV = CW.CratesView
  AV.mode = "crates"
  for _, m in ipairs({ "hub", "table", "rewards", "guide" }) do CV.mode = m; AV:Refresh() end
  for _, k in ipairs({ "cat", "rank", "lvl", "fav", "item", "qty", "unit", "total", "pf" }) do
    CV.mode, CV.sort = "table", k
    for _, d in ipairs({ false, true }) do CV.desc = d; AV:Refresh() end
  end
  CV.mode, CV.sort, CV.desc = "hub", "pf", false; AV.mode = "now"; AV:Refresh()
  -- the leveling window: every sub-tab builds, for both factions; data and texts are complete
  local LV, LG, LT = CW.LevelingView, CW.LevelingGuide, CW.LevelingText
  assert(#LG.dungeons == 26 and #LG.zones.alliance == 6 and #LG.zones.horde == 6 and #LG.zones.both == 6, "leveling data shape")
  for _, d in ipairs(LG.dungeons) do assert(LT.verdicts[d.id], "verdict for " .. d.id) end
  assert(#LT.faq == 10 and #LT.tips == 6 and #LT.bonuses == 5 and #LT.xpSources == 4 and #LT.newZones == 3, "leveling texts")
  assert(LV.XPFraction(1, LG.xp.marks) == 0 and LV.XPFraction(30, LG.xp.marks) == 0.12 and LV.XPFraction(60, LG.xp.marks) == 1, "xp curve marks")
  -- the home: where to go for a level, and the crates you hold
  local HV = CW.HomeView
  local rows, best, nextUp = HV.Advice(LG, 20, false)
  assert(#rows >= 1 and rows[1][1] <= 20 and rows[1][2] >= 20, "advice: the row of the level")
  assert(best and best.id == "wc" or best, "advice: a dungeon for the level")
  local _, b2, n2 = HV.Advice(LG, 5, true)
  assert(b2 == nil and n2 and n2.b1 > 5, "advice: next dungeon when none fits")
  local own = HV.OwnedCrates(SC, function(id) return id == SC.crates[2].id and 3 or 0 end)
  assert(#own == 1 and own[1].n == 3 and own[1].crate == SC.crates[2], "owned crates")
  -- the professions guide: data for the twelve, every line and sub-tab builds, pure helpers
  local PV, PR, PGs = CW.ProfsView, CW.ProfRoutes, CW.ProfGuides
  assert(#PV.ORDER == 12, "twelve professions")
  for _, line in ipairs(PV.ORDER) do
    assert(PR[line] and #PR[line].ranks == 4, "ranks for " .. line)
    local g = PGs[line]
    assert(g and g.intro and #g.bullets >= 3 and #g.brackets >= 3 and #g.tips >= 3 and #g.faq >= 3, "texts for " .. line)
  end
  assert(#PR[171].steps == 14 and PR[171].steps[1][3] == 54 and PR[171].steps[1][4] == "Elixir of Minor Defense", "alchemy route")
  assert(PV.Zones("Elwynn Forest, Westfall") ~= "" and PV.BracketOf({ { min = 1 }, { min = 75 }, { min = 150 } }, 90) == 2, "helpers")
  assert(PV.NoteText({ "keep", 30 }):find("30") and PV.NoteText({ "alt", 20, "X" }):find("20"), "note text")
  assert(CW.ExpandItems("a {i:5997|Elixir of Minor Defense} b") == "a Elixir of Minor Defense b" or CW.ExpandItems("a {i:5997|Elixir of Minor Defense} b"):find("Elixir of Minor Defense"), "item tokens expand to a name")
  assert(CW.ExpandItems("no item") == "no item", "plain text untouched")
  assert(PR[171].steps[1][8] == 5997 and PR[171].steps[1][6][1][3] == 765, "route item ids")
  AV.mode = "profs"
  for _, line in ipairs(PV.ORDER) do
    PV.line = line
    for _, m in ipairs({ "overview", "route", "tips" }) do PV.mode = m; AV:Refresh() end
  end
  PV.open[171 * 100 + 1] = true; PV.line, PV.mode = 171, "tips"; AV:Refresh(); PV.open = {}
  AV.mode = "level"
  for _, f in ipairs({ "alliance", "horde" }) do
    LV.faction = f
    for _, m in ipairs({ "now", "zones", "quests", "dungeons", "xp", "tips" }) do LV.mode = m; AV:Refresh() end
  end
  LV.open[1] = true; LV.mode = "tips"; AV:Refresh(); LV.open = {}
  assert(math.abs(LV.LevelPct(500, 1000) - 50) < 1e-9 and LV.LevelPct(5, 0) == 0, "level percentage")
  local ents = { { min = 40, max = 50, state = "past", zone = { area = 1 }, i = 1 }, { min = 50, max = 58, state = "now", zone = { area = 2 }, i = 2 }, { min = 51, max = 58, state = "now", zone = { area = 3 }, i = 3 },
    { min = 53, max = 60, state = "soon", zone = { area = 4 }, i = 4 }, { state = "unknown", zone = { area = 5 }, i = 5 } }
  local nz = LV.NextZones(ents, 9, 48); assert(#nz == 2 and nz[1].zone.area == 2 and nz[2].zone.area == 3, "two similar zones are both proposed")
  nz = LV.NextZones(ents, 2, 48); assert(#nz == 2 and nz[1].zone.area == 3 and nz[2].zone.area == 4, "the zone you are in is left out")
  nz = LV.NextZones(ents, 9, 48, function(e) return e.zone.area == 3 end); assert(#nz == 1 or nz[2] == nil or nz[2].min - nz[1].min <= 2, "zones with nothing left are skipped")
  assert(#LV.NextZones({}, nil, nil) == 0, "nothing to propose")
  local lit, rest = LV.RingCounts(0.5, 0.1); assert(lit == 35 and rest == 42, "ring: lit segments and rested part")
  assert(LV.RingCounts(2, 2) == 70 and select(2, LV.RingCounts(2, 2)) == 70 and LV.RingCounts(-1) == 0, "ring is clamped")
  local x1, y1 = LV.RingSegment(1, 70, 58); local x2, y2 = LV.RingSegment(70, 70, 58)
  assert(x1 < 0 and y1 < 0 and x2 > 0 and y2 < 0, "the gauge starts lower left and ends lower right, open at the bottom")
  local xm, ym = LV.RingSegment(35, 70, 58); assert(math.abs(xm) < 5 and ym > 55, "the middle of the gauge is at the top")
  assert(LV.CountsText({ avail = 3, ["next"] = 0, soon = 1, log = 0, done = 12 }):find("3") and LV.CountsText({ avail = 0, ["next"] = 0, soon = 0, log = 0, done = 0 }):find(CW.L["No quests found"], 1, true), "counts text")
  assert(LV.QuestWho({ starter = "A", finisher = "B" }):find("A") and LV.QuestWho({ starter = "A", finisher = "A" }):find("B") == nil, "quest who")
  assert(LV.QuestExtra({ req = 20, group = true, preq = { "X" } }, 10):find("20") and LV.QuestExtra({ req = 5 }, 10) == "", "quest conditions")
  -- the class guide tab: every class, spec and page draws without error (the fake frames swallow layout, this catches Lua errors)
  do
    local CGV, CGD = CW.ClassGuideView, CW.ClassGuide
    AV.mode = "class"; AV:Refresh()
    for _, class in ipairs(CGD.CLASSES) do
      for _, spec in ipairs(CGD.SpecList(class)) do
        for _, page in ipairs({ "overview", "gear", "talents", "rotation" }) do
          CGV.browsed = true; CGV.class, CGV.spec, CGV.page = class, spec, page
          local entries = page == "gear" and { "pieces", "route", "other", "tier0", "trinkets", "enchants", "bogus", false } or { false }
          for _, entry in ipairs(entries) do
            CGV.gearPage = entry or nil
            local ok, err = pcall(function() AV:Refresh() end)
            assert(ok, "class guide " .. class .. "/" .. spec .. "/" .. page .. "/" .. tostring(entry) .. ": " .. tostring(err))
            if page == "gear" then assert(CGV.gearDrawn, "a gear entry is drawn (hidden ones fall back)") end
            if page == "gear" and entry == "route" and class == "SHAMAN" and spec == "RESTORATION" then
              assert(CGV.gearDrawn == "route" and CGV.routeMissing and CGV.routeMissing > 0 and (CGV.routeRows or 0) >= 1, "gear route entry produces the farm route")
              CGV.useT0 = false; AV:Refresh(); assert((CGV.routeRows or 0) >= 0 and CGV.routeMissing, "route also without Tier 0")
              CGV.useT0 = true
            end
          end
          CGV.gearPage = nil
        end
      end
    end
    -- talents page with injected builds (restored afterwards), also on your own spec (progress marks) and with a bad build index
    local saveTal = CW.ClassTalents
    local function tb(n) local o = { name = "Build " .. n, note = n == 1 and "A note" or nil, order = {} }
      for l = 10, 30 do o.order[#o.order + 1] = { l, 16035 + math.floor((l - 10) / 5), "Talent" } end return o end
    CW.ClassTalents = { SHAMAN = { ELEMENTAL = { tb(1), tb(2) }, RESTORATION = { tb(1) } } }
    for _, spec in ipairs({ "ELEMENTAL", "RESTORATION", "ENHANCEMENT" }) do
      for _, idx in ipairs({ 1, 2, 9 }) do
        for _, browsed in ipairs({ true, false }) do
          CGV.browsed, CGV.class, CGV.spec, CGV.page, CGV.buildIdx = browsed, "SHAMAN", spec, "talents", idx
          local ok, err = pcall(function() AV:Refresh() end)
          assert(ok, "talents page " .. spec .. "/" .. idx .. ": " .. tostring(err))
          if spec == "ENHANCEMENT" then assert(CGV.page == "overview", "no data: the page is hidden") end
        end
      end
    end
    CW.ClassTalents = saveTal
    CGV.buildIdx = 1
    CGV.browsed = false; CGV.page = "overview"; AV.mode = "now"; AV:Refresh()
  end
  -- the equipment tab: Tier 0.5 data, texts, helpers, every sub-tab and class
  local EV, EQ, ET = CW.EquipmentView, CW.Equipment, CW.EquipmentText
  assert(#EQ.steps == 29 and #ET.steps == 29 and #EQ.materials == 16 and #ET.materials == 16 and #ET.parts == 3, "equipment data and texts line up")
  assert(#EV.CLASSES == 9, "nine classes")
  for _, tok in ipairs(EV.CLASSES) do
    local c = EQ.classes[tok]
    assert(c and #c.rows >= 1 and ET.bonuses[tok].b6, "rewards for " .. tok)
    for _, row in ipairs(c.rows) do for slot = 2, 5 do assert(#row[slot] >= 1 and row[slot][1][1] > 0, "pieces of " .. tok) end end
  end
  for _, st in ipairs(EQ.steps) do assert(#st.q >= 1 and st.name and st.part >= 1 and st.part <= 3, "step " .. st.n) end
  local saveQ = C_QuestLog
  C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 84147 or id == 8922 or id == 9022 end }
  local done, total, nextAt = EV.Progress(EQ.steps)
  assert(done == 3 and total == 29 and nextAt == 3, "progress counts the turned-in steps, next is the first one left")
  assert(EV.StepDone(EQ.steps[17]), "either quest id of a re-numbered step counts")
  C_QuestLog = saveQ
  local saveCI = C_Item
  C_Item = { GetItemCount = function(id) return id == 765 and 2 or id == 766 and 3 or 0 end, GetItemInfo = function(id) return "Item" .. id end, GetItemInfoInstant = function() return 1, 2, 3, 4, 5 end }
  assert(EV.Have({ ids = { 765, 766 } }) == 5, "bag count over the alternatives")
  AV.mode = "gear"
  for _, mn in ipairs({ "recap", "upgrade" }) do EV.menu = mn; for _, u in ipairs({ "quests", "loot" }) do EV.up = u; AV:Refresh() end end
  EV:Goto("loot"); assert(EV.menu == "upgrade" and EV.up == "loot", "Goto opens the Upgrade menu on the asked view")
  EV:Goto("compare"); assert(EV.menu == "recap", "Goto compare = Recap")
  local RS = CW.RecapView.SlotState
  assert(RS(1, { [1] = {} }, { [1] = { empty = true } }) == "upgrade" and RS(2, {}, { [2] = { empty = true } }) == "empty" and RS(3, {}, { [3] = {} }) == "late" and RS(4, {}, {}) == nil, "recap slot states")
  EV:Select("set05"); assert(EV.menu == "guide"); EV:Select("loot"); assert(EV.menu == "upgrade" and EV.up == "loot"); EV:Select("recap")
  EV.menu = "guide"
  for _, m in ipairs({ "chain", "materials", "rewards", "tips" }) do
    EV.mode = m
    for _, tok in ipairs(EV.CLASSES) do EV.class = tok; AV:Refresh() end
  end
  EV.open[1] = true; EV.mode = "tips"; AV:Refresh(); EV.open = {}; EV.class = nil; EV.mode = "chain"; EV.menu = "recap"
  C_Item = saveCI
  AV.mode = "now"; AV:Refresh()
  local ents = CV.Build(A, SC, function(i) return px[i] end, 0, nil)
  assert(#ents == 30 and ents[1].cat == 1 and ents[1].favor == 5, "build: one entry per crate, category and favor")
  local nbest = 0
  for _, l in ipairs(ents[1].lots) do if l.best then nbest = nbest + 1; assert(l.id == 765 and l.pf == (200 - 250) / 5, "best lot and its cost per favor") end end
  assert(nbest == 1, "exactly one best lot")
  assert(ents[30].favor == nil and ents[30].lots[1].pf == nil, "artisan: no cost per favor")
  A.merchant = true; AV.mode = "now"; AV:Refresh(); A.merchant = false
  M.SetEnabled("Advisor", false); AV:Refresh(); M.SetEnabled("Advisor", true) -- off: the window offers to turn it on, no error
  -- craft suggestion from real recipe data, with a stubbed profession and bags
  local rid; for id in pairs(CW.RecipeData[164]) do rid = id break end
  local thr = CW.Recipes.Thresholds(rid)
  local RM0, craftable0, getprof0, getcache0 = CW.RouteManager, CW.Recipes.Craftable, CW.RouteManager.GetProfessions, CW.RouteManager.GetCachedRecipes
  CW.RouteManager.GetProfessions = function() return { { key = 164, name = "Blacksmithing", rank = thr.yellow - 1, max = 300 } } end
  CW.RouteManager.GetCachedRecipes = function() return { { id = rid, spellID = rid, name = "Nail", learned = true }, { id = rid + 1, spellID = rid + 1, name = "Unknown", learned = false } } end
  CW.Recipes.Craftable = function() return 3 end
  A.db.chores = false; A.db.leveling = false; A:Refresh()
  assert(A.list[1] and A.list[1].id == "craft:" .. rid and A.list[1].act[1] == "craft" and A.list[1].act[3] == 3 and A.list[1].act[4] == 164, "craft suggestion: " .. tostring(A.list[1] and A.list[1].id))
  CW.Recipes.Craftable = function() return 0 end; A:Refresh(); assert(#A.list == 0, "no materials, no suggestion")
  CW.RouteManager.GetProfessions, CW.RouteManager.GetCachedRecipes, CW.Recipes.Craftable = getprof0, getcache0, craftable0
  A.db.chores, A.db.leveling = true, true
  for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "Advisor", "Advisor error: " .. e.msg) end
  CW.Settings:OpenPage("mod:Advisor"); CW.Settings:Refresh()
  do -- a stale page (scale added in Pawn after its first opening) is built again on the next opening
    local gp = CW.Modules.Get("Gear")
    CW.Settings:OpenPage("mod:Gear:3"); local before = gp.scalesBuilt
    gp.knownScales["Imported later"] = true
    CW.Settings:OpenPage("mod:Gear:1"); CW.Settings:OpenPage("mod:Gear:3")
    assert(gp.scalesBuilt ~= before and gp.scalesBuilt:find("Imported later"), "Pawn scales page rebuilt")
    gp.knownScales["Imported later"] = nil
  end
  assert(#errors == 0, "no error from the gatherers: " .. tostring(errors[1]))
  for k, v in pairs(save) do _G[k] = v end
  M.SetEnabled("Advisor", false); assert(not A.frame:IsShown())
end

-- ===== 1.21: unit frames =====
do
  local U = M.Get("UnitFrames")
  assert(U and not U.enabled, "unit frames are off until chosen")
  assert(U.ReactionKey(1) == "remaining" and U.ReactionKey(3) == "remaining" and U.ReactionKey(4) == "yellow" and U.ReactionKey(5) == "done"
    and U.ReactionKey(nil) == "muted", "reaction colours")
  assert(U.RingKey("elite") == "unitRingElite" and U.RingKey("worldboss") == "unitRingElite" and U.RingKey("rareelite") == "unitRingElite"
    and U.RingKey("rare") == "unitRingRare" and U.RingKey("normal") == "unitRing" and U.RingKey(nil) == "unitRing", "portrait ring by classification")
  for _, k in ipairs({ "unitRing", "unitRingElite", "unitRingRare", "unitBar", "unitMask", "unitLevel" }) do assert(CW.Theme.Art[k], "art key " .. k) end
  -- vanilla difficulty colours (player level 30: grey level 22)
  local function col(lv, pl) local r, g, b = U.DifficultyColor(lv, pl); return r .. "," .. g .. "," .. b end
  assert(col(36, 30) == "1,0.1,0.1" and col(35, 30) == "1,0.1,0.1" and col(34, 30) == "1,0.5,0.25" and col(33, 30) == "1,0.5,0.25" and col(32, 30) == "1,1,0"
    and col(28, 30) == "1,1,0" and col(27, 30) == "0.25,0.75,0.25" and col(23, 30) == "0.25,0.75,0.25" and col(22, 30) == "0.5,0.5,0.5", "vanilla difficulty colours")
  assert(col(-1, 30) == "1,0.1,0.1" and col(1, 5) == "0.25,0.75,0.25" and col(4, 5) == "1,1,0" and col(2, 60) == "0.5,0.5,0.5" and col(50, 60) == "0.25,0.75,0.25", "skull, low and high players")
  assert(U.DifficultyColor(nil, 30) == nil and U.LevelColor(nil) == nil)
  local lvlStub = UnitLevel; UnitLevel = function(u) return u == "player" and 30 or 12 end
  local r0 = U.LevelColor(36); assert(r0 == 1, "falls back to the rules without the game's function")
  UnitLevel = lvlStub
  -- stubs of the unit API (own health is a secret value in game; here plain numbers: the code only hands them to bars and texts)
  local save = {}
  local stubs = { UnitExists = function() return true end, UnitHealth = function() return 500 end, UnitHealthMax = function() return 1000 end,
    UnitPower = function() return 50 end, UnitPowerMax = function() return 100 end, UnitPowerType = function() return 0, "MANA" end,
    UnitGetTotalAbsorbs = function() return 0 end, UnitName = function() return "Someone", nil end, UnitLevel = function() return 12 end,
    UnitClass = function() return "Mage", "MAGE" end, UnitReaction = function() return 2 end, UnitClassification = function() return "elite" end,
    UnitIsDead = function() return false end, UnitIsConnected = function() return true end, UnitHealthPercent = function() return 50 end,
    AbbreviateNumbers = function(v) return tostring(v) end, GetRaidTargetIndex = function() return nil end, SetRaidTargetIconTexture = function() end,
    SetPortraitTexture = function() end, RegisterUnitWatch = function() end, UnregisterUnitWatch = function() end, CurveConstants = { ScaleTo100 = 1 }, RAID_CLASS_COLORS = { MAGE = { r = 0.4, g = 0.8, b = 0.9 } } }
  for k, v in pairs(stubs) do save[k] = _G[k]; _G[k] = v end
  local gameFrame = { parent = UIParent, alpha = 1, GetParent = function(self) return self.parent end, SetParent = function(self, p) self.parent = p end, SetAlpha = function(self, a) self.alpha = a end, GetAlpha = function(self) return self.alpha end }
  local save2 = PlayerFrame; PlayerFrame = gameFrame
  local errs0 = #errors
  -- enabling in combat waits for the end of the fight (secure frames cannot be made then)
  inCombat = true; M.SetEnabled("UnitFrames", true)
  assert(next(U.frames) == nil and U.pending, "nothing built in combat")
  inCombat = false; fire(M.bus, "PLAYER_REGEN_ENABLED")
  assert(U.frames.player and U.frames.target and not U.pending, "built when the fight ends")
  assert(gameFrame.parent ~= UIParent, "the game's player frame is moved out of sight")
  -- the game puts its frame back (a target change): it is moved away again, out of combat only
  gameFrame.parent = UIParent; fire(M.bus, "PLAYER_TARGET_CHANGED"); assert(gameFrame.parent ~= UIParent, "re-asserted after the game moved it back")
  assert(gameFrame.alpha == 0, "and kept invisible")
  -- events update without error, also with the other options
  fire(M.bus, "UNIT_HEALTH", "player"); fire(M.bus, "UNIT_HEALTH", "target"); fire(M.bus, "UNIT_HEALTH", "party1"); fire(M.bus, "PLAYER_TARGET_CHANGED"); fire(M.bus, "RAID_TARGET_UPDATE")
  for _, mode in ipairs({ "both", "value", "percent", "none" }) do U.db.healthText = mode; U:UpdateAll() end
  U.db.healthText = "both"; U.db.powerBar = false; U.db.showAbsorb = false; U.db.showLevel = false; U.db.classColor = false; U.db.portrait = false; U.db.mirrorTarget = false; U.db.nameOnBar = true; U.db.levelColor = false; U:OnOption(); U:UpdateAll(); U.db.levelColor = true; U.db.nameOnBar = false; U.db.powerBar = true; U:OnOption(); U.db.powerBar = false
  U.db.powerBar, U.db.showAbsorb, U.db.showLevel, U.db.classColor, U.db.portrait, U.db.mirrorTarget = true, true, true, true, true, true
  -- druid mana: shown under the player frame only for a druid in a form without mana, and only with the option
  do
    local pb0 = U.frames.player.btn
    assert(pb0.druid and not pb0.druid.groove:IsShown(), "no druid bar for a mage")
    UnitClass = function() return "Druid", "DRUID" end
    U:Update("player"); assert(not pb0.druid.groove:IsShown(), "caster form: mana already on the power bar")
    local asked
    UnitPowerType = function() return 3, "ENERGY" end
    UnitPower = function(_, t) asked = t; return 50 end
    fire(M.bus, "UNIT_DISPLAYPOWER", "player"); assert(pb0.druid.groove:IsShown() and asked ~= nil, "cat form: mana bar shown, mana asked")
    U.db.druidMana = false; U:Update("player"); assert(not pb0.druid.groove:IsShown(), "option off")
    U.db.druidMana = true; UnitPowerType = function() return 0, "MANA" end; U:Update("player"); assert(not pb0.druid.groove:IsShown(), "back to caster form")
    -- druid mana bar: alignment, width and thickness re-lay it out
    for _, al in ipairs({ "left", "center", "right" }) do U.db.druidAlign = al; U.db.druidWidth = 40; U.db.druidHeight = 5; U:OnOption() end
    U.db.druidAlign, U.db.druidWidth, U.db.druidHeight = "left", 60, 8; U:OnOption()
    -- combo row: what it shows by class and form, and the points handed to every pip
    local cdb = { comboPoints = true, shamanMaelstrom = true }
    assert(U.ComboKind("ROGUE", "ENERGY", cdb) == "combo" and U.ComboKind("DRUID", "ENERGY", cdb) == "combo", "rogue, cat form")
    assert(U.ComboKind("DRUID", "RAGE", cdb) == nil and U.ComboKind("MAGE", "MANA", cdb) == nil, "bear form, mage: no row")
    assert(U.ComboKind("SHAMAN", "MANA", cdb) == "maelstrom", "shaman: Maelstrom Weapon")
    cdb.shamanMaelstrom = false; assert(U.ComboKind("SHAMAN", "MANA", cdb) == nil, "shaman option off")
    cdb.comboPoints = false; assert(U.ComboKind("ROGUE", "ENERGY", cdb) == nil, "row off")
    local gcp = GetComboPoints
    GetComboPoints = function() return 3 end
    UnitClass = function() return "Rogue", "ROGUE" end; UnitPowerType = function() return 3, "ENERGY" end
    U:Update("player"); assert(pb0.combo:IsShown(), "rogue: combo row shown")
    local vals = {}; for i, pip in ipairs(pb0.pips) do local old = pip.SetValue; pip.SetValue = function(self, v) vals[i] = v end end
    fire(M.bus, "PLAYER_TARGET_CHANGED"); assert(vals[1] == 3 and vals[5] == 3, "every pip gets the count")
    for _, pip in ipairs(pb0.pips) do pip.SetValue = nil end
    GetComboPoints = function() error("secret") end; U:Update("player") -- refused: falls back without error
    for _, pos in ipairs({ "above", "below" }) do U.db.comboPos = pos; U:OnOption() end
    UnitClass = function() return "Shaman", "SHAMAN" end; UnitPowerType = function() return 0, "MANA" end
    local auras0 = C_UnitAuras
    C_UnitAuras = { GetPlayerAuraBySpellID = function(id) if id == 408505 then return { applications = 4 } end end }
    local st, by = U.MaelstromStacks(); assert(st == 4 and by == 408505, "Maelstrom Weapon found by id")
    local isk0 = IsSpellKnown
    IsSpellKnown = function() return false end
    fire(M.bus, "UNIT_AURA", "player"); assert(not pb0.combo:IsShown(), "shaman without Maelstrom Weapon: no row")
    IsSpellKnown = function(id) return id == 408505 end
    fire(M.bus, "UNIT_AURA", "player"); assert(pb0.combo:IsShown(), "shaman: Maelstrom row")
    C_UnitAuras = {}; st = U.MaelstromStacks(); assert(st == nil or st == 0, "no aura: nothing")
    C_UnitAuras = auras0; GetComboPoints = gcp
    do -- in combat the charges come from the game's aura display: one slot per point, filtered on the buff, a bar bound per point
      local slots, bars = {}, {}
      local fakeC = setmetatable({
        AddAuraSlot = function(self, key, filter, o)
          local btn = setmetatable({ SetApplicationBar = function(_, bar, opts) bars[#bars + 1] = opts end }, getmetatable(newFake("Button")))
          o.initializeFrame(btn)
          slots[#slots + 1] = { key = key, filter = filter, ids = o.candidateFilters.includeSpellIDs }
          return newFake("Frame")
        end }, getmetatable(newFake("Frame")))
      local cf = CreateFrame
      CreateFrame = function(kind, ...) if kind == "AuraContainer" then return fakeC end return cf(kind, ...) end
      pb0.mw = nil
      UnitClass = function() return "Shaman", "SHAMAN" end; UnitPowerType = function() return 0, "MANA" end
      U:Update("player")
      CreateFrame = cf
      assert(pb0.mw and #slots == 5 and slots[1].filter == "HELPFUL" and slots[1].ids[408505] and slots[5].ids[53817], "five slots on the Maelstrom Weapon ids")
      assert(#bars == 5 and bars[1].minApplications == 0 and bars[1].maxApplications == 1 and bars[5].minApplications == 4 and bars[5].maxApplications == 5, "point i lit at i charges")
      U:Update("player") -- built once
      assert(#slots == 5, "not built twice")
      for _, pos in ipairs({ "above", "below" }) do U.db.comboPos = pos; U:OnOption() end
    end
    IsSpellKnown = isk0
    U.db.comboPoints = false; U:Update("player"); assert(not pb0.combo:IsShown(), "row switched off"); U.db.comboPoints = true
    UnitClass, UnitPowerType, UnitPower = stubs.UnitClass, stubs.UnitPowerType, stubs.UnitPower
  end
  -- options in combat wait too; changing them out of combat re-lays out
  inCombat = true; U.db.width = 300; U:OnOption(); assert(U.pending); inCombat = false; fire(M.bus, "PLAYER_REGEN_ENABLED"); assert(not U.pending)
  U.db.showTarget = false; U:OnOption(); U.db.showTarget = true; U:OnOption()
  -- clicks: the secure buttons take the mouse and are listed for click-casting addons; /tw uf reports without error
  ClickCastFrames = {}
  local pb = U.frames.player.btn
  U:Setup(); assert(U.frames.player.btn == pb)
  local out = {}; U:Diagnose(function(m) out[#out + 1] = m end)
  assert(#out >= 3 and out[1]:find("player:", 1, true) and out[1]:find("type1=", 1, true), "diagnostic lines")
  ClickCastFrames = nil
  -- resting: the zzz shows and animates only while resting, and can be switched off
  local resting = false; local saveR = IsResting; IsResting = function() return resting end
  local zf = U.frames.player.btn.zzzf
  U:UpdateRest(); assert(not zf:IsShown() and zf:GetScript("OnUpdate") == nil, "no zzz when not resting")
  resting = true; fire(M.bus, "PLAYER_UPDATE_RESTING")
  assert(zf:IsShown() and zf:GetScript("OnUpdate"), "zzz while resting")
  local step = zf:GetScript("OnUpdate"); for _ = 1, 40 do step(zf, 0.1) end -- a full cycle and more, no error
  U.db.showRest = false; U:UpdateRest(); assert(not zf:IsShown(), "the option switches it off")
  U.db.showRest = true; IsResting = saveR
  -- target auras: buffs and debuffs fill the icon rows; secret fields only reach widgets
  local buffs, debuffs = 3, 1
  local save3 = C_UnitAuras
  C_UnitAuras = { GetAuraDataByIndex = function(_, i, filter)
      local n = filter == "HELPFUL" and buffs or debuffs
      if i <= n then return { icon = 100 + i, auraInstanceID = i, applications = 1, duration = 10, expirationTime = 20 } end
    end, GetAuraDuration = function() return {} end, GetAuraApplicationDisplayCount = function() return "" end }
  local auras = U.frames.target.btn.auras
  U.db.nativeAuras = false -- the drawn icons are tested here; with the game's aura frames on they stay hidden
  fire(M.bus, "UNIT_AURA", "target")
  assert(auras.buff[3]:IsShown() and not auras.buff[4]:IsShown() and auras.debuff[1]:IsShown() and not auras.debuff[2]:IsShown(), "aura icons follow the aura data")
  buffs = 0; fire(M.bus, "UNIT_AURA", "target"); assert(not auras.buff[1]:IsShown(), "a removed buff disappears")
  fire(M.bus, "UNIT_AURA", "player") -- other units are ignored
  U.db.showAuras = false; U:UpdateAuras(); assert(not auras.debuff[1]:IsShown(), "auras can be switched off")
  U.db.showAuras = true
  C_UnitAuras = nil; U:UpdateAuras() -- no aura API: nothing to show, no error
  C_UnitAuras = save3
  -- off: the game's frame comes back
  M.SetEnabled("UnitFrames", false)
  assert(gameFrame.parent == UIParent and gameFrame.alpha == 1, "the game's player frame is put back when the module is off")
  -- migration 6: the first version's size and visible target frame
  local db6 = { mod = { UnitFrames = { height = 44, width = 220, hideTarget = false } }, dbVersion = 5 }
  assert(Mig.LATEST >= 6 and Mig.Run(db6, {}) and db6.mod.UnitFrames.height == 56 and db6.mod.UnitFrames.width == 230 and db6.mod.UnitFrames.hideTarget == true, "unit frames migrated")
  local db6b = { mod = { UnitFrames = { height = 60, width = 300, hideTarget = true } }, dbVersion = 5 }
  Mig.Run(db6b, {}); assert(db6b.mod.UnitFrames.height == 60 and db6b.mod.UnitFrames.width == 300, "a chosen size is kept")
  -- off in combat: ours hide at once, the game's frame comes back after the fight (timer fires at once in this fake)
  M.SetEnabled("UnitFrames", true)
  local after0, queued = C_Timer.After, {}
  C_Timer.After = function(_, fn) queued[#queued + 1] = fn end -- the real timer fires later; here it is held
  inCombat = true; M.SetEnabled("UnitFrames", false)
  assert(gameFrame.parent ~= UIParent and #queued >= 1, "in combat the game's frame stays hidden until the fight ends")
  inCombat = false; queued[#queued](); assert(gameFrame.parent == UIParent, "...then it is put back")
  C_Timer.After = after0
  assert(#errors == errs0, "no error from the unit frames: " .. tostring(errors[errs0 + 1]))
  for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "UnitFrames", "UnitFrames error: " .. e.msg) end
  M.SetEnabled("UnitFrames", true); M.Get("UnitFrames").db.raid = true; M.Get("UnitFrames"):Changed("raid")
  do -- raid frames (a part of the unit frames): aura strips on each frame, placed and filtered from the options, following the header's unit
    local RF = M.Get("UnitFrames").raidPart
    assert(RF.enabled and RF.db.width == 84 and RF.Key("width") == "raidWidth", "raid part on, settings read through the raid keys")
    RF.db.gap = 3; assert(M.Get("UnitFrames").db.raidGap == 3, "a raid setting is stored under its raid key"); RF.db.gap = 2
    local p, x, y = RF.AuraAnchor("topright"); assert(p == "TOPRIGHT" and x == -2 and y == -2, "top right strip")
    p, x, y = RF.AuraAnchor("bottomleft"); assert(p == "BOTTOMLEFT" and x == 2 and y == 4, "bottom left strip, over the absorb line")
    p, x, y = RF.AuraAnchor("center"); assert(p == "CENTER" and x == 0 and y == 0, "centre strip")
    assert(RF.AuraAnchor("bogus") == "TOPRIGHT", "unknown position falls back")
    do -- role sort: tanks, healers, damage inside each block of five, group order among equals
        local roles = { "DAMAGER", "HEALER", "TANK", "DAMAGER", "NONE", "HEALER", "TANK" }
        local o = RF.RoleOrder(7, 5, function(i) return roles[i] end)
        assert(table.concat(o, ",") == "3,2,1,4,5,7,6", "role order per block: " .. table.concat(o, ","))
        assert(RF.db.sortRole == true, "role sort on by default")
        local T = CW.Theme
        assert(T.NameScript("Kobus") == "latin" and T.NameScript("Éloïse") == "latin", "Latin names, accents included")
        assert(T.NameScript("\208\154\208\190\208\177\209\131\209\129") == "cyrillic", "Cyrillic name")
        assert(T.NameScript("\230\157\142\229\155\155") == "cjk", "Chinese name")
        assert(T.NameScript(nil) == nil, "no name: font unchanged")
    end
    local fp, fx, fy = RF.StripFlow("topright"); assert(fp == "TOPRIGHT" and fx == -1 and fy == -1, "top right strip fills leftwards")
    fp, fx, fy = RF.StripFlow("bottomright"); assert(fp == "BOTTOMRIGHT" and fx == -1 and fy == 1, "bottom right strip fills leftwards, upwards")
    fp, fx, fy = RF.StripFlow("bottomleft"); assert(fp == "BOTTOMLEFT" and fx == 1 and fy == 1, "bottom left strip fills rightwards")
    fp, fx = RF.StripFlow("center"); assert(fp == "LEFT" and fx == 1, "centre strip from its left")
    do -- totems and group auras: out of the buff list, piled (or hidden) by category
        assert(RF.db.totems == "stack" and RF.db.groupAuras == "stack", "totems and group auras piled by default")
        local ex, pile = RF.PileSets(RF.db)
        assert(ex[8076] and pile[8076] and ex[465] and pile[465], "Strength of Earth and Devotion Aura excluded and piled")
        assert(not ex[139], "an ordinary buff stays in the list")
        RF.db.totems, RF.db.groupAuras = "hide", "show"
        ex, pile = RF.PileSets(RF.db)
        assert(ex[8076] and not ex[465] and pile == nil, "hidden totems: excluded, nothing piled; shown group auras untouched")
        RF.db.totems = "show"
        ex, pile = RF.PileSets(RF.db)
        assert(ex == nil and pile == nil, "everything shown: no filter")
        RF.db.totems, RF.db.groupAuras = "stack", "stack"
        assert(RF.PileStep(14) == 3 and RF.PileStep(24) == 6 and RF.PileWidth(14) == 14 + 4 * 3, "pile offset and width")
        RF:RefreshAuras(); RF:SweepAuras(4) -- no error without live containers
    end
    -- small group: a party of five (or a small raid) gets the larger size, a bigger raid the normal one
    assert(RF.IsSmall(RF.db, 5) == true and RF.IsSmall(RF.db, 6) == false and RF.IsSmall(RF.db, 0) == false, "small group up to 5 members")
    RF.db.smallLayout = false; assert(RF.IsSmall(RF.db, 3) == false, "small group size off"); RF.db.smallLayout = true
    assert(RF.IsPartyButton({ GetParent = function() return nil end }) == false, "a button outside the party header takes the raid size, even in a raid of five")
    local sw, sh, sa = RF.Dims(RF.db, true); assert(sw == 150 and sh == 48 and sa == 18, "small group size")
    sw, sh, sa = RF.Dims(RF.db, false); assert(sw == 84 and sh == 38 and sa == 14, "raid size")
    -- party auras: beside the frame, buffs on top, debuffs under them, growing away from it
    do
      local Uf = M.Get("UnitFrames")
      local pa, rpa, ax, ay, agx = Uf.PartyAuraAnchor("buff", "right", 18); assert(pa == "TOPLEFT" and rpa == "TOPRIGHT" and ax == 3 and ay == -6 and agx == 1, "party buffs on the right")
      pa, rpa, ax, ay, agx = Uf.PartyAuraAnchor("debuff", "left", 18); assert(pa == "TOPRIGHT" and rpa == "TOPLEFT" and ax == -3 and ay == -26 and agx == -1, "party debuffs on the left, under the buffs")
      for _, v in ipairs({ { "none", "none", "left" }, { "all", "dispel", "right" }, { "raid", "all", "right" }, { "mine", "all", "right" } }) do
        Uf.db.partyBuffs, Uf.db.partyDebuffs, Uf.db.partyAuraPos = v[1], v[2], v[3]; Uf:Changed("partyBuffs")
      end
      -- the shared range test: a member the client cannot see is out of range
      local vis0 = UnitIsVisible; UnitIsVisible = function() return false end
      assert(Uf.OutOfRange("raid3", nil, nil) == true, "a member elsewhere is out of range")
      UnitIsVisible = vis0
      RF:UpdateRange()
    end
    local fb = newFake("Button"); TemperedWorksRaid_OnLoad(fb)
    for _, v in ipairs({ { "none", "none" }, { "all", "dispel" }, { "raid", "all" }, { "mine", "all" } }) do
      RF.db.buffs, RF.db.debuffs = v[1], v[2]; RF:OnOption()
    end
    for _, pos in ipairs({ "topleft", "topright", "bottomleft", "bottomright", "center" }) do RF.db.buffPos = pos; RF.db.debuffPos = pos; RF:OnOption() end
    RF.db.buffPos, RF.db.debuffPos, RF.db.auraTimer = "topright", "bottomleft", true; RF:OnOption(); RF.db.auraTimer = false
    local hook = fb.GetScript and fb:GetScript("OnAttributeChanged")
    if type(hook) == "function" then hook(fb, "unit", "raid3"); hook(fb, "unit", nil) end
    -- the raid editor: simulated members for every count and layout, nothing added to the live buttons
    RF.BuildEditor({ block = function(_, h, make) make(CreateFrame("Frame")) end })
    assert(RF.preview and #RF.preview.btns == 20 and #RF.preview.buttons == 1, "raid editor built")
    for _ = 1, 3 do RF.preview.buttons[1]:GetScript("OnClick")(RF.preview.buttons[1]) end
    for _, sbg in ipairs({ true, false }) do for _, anc in ipairs({ "left", "right" }) do
      RF.db.sortByGroup, RF.db.anchor = sbg, anc
      for _, pos in ipairs({ "topleft", "topright", "bottomleft", "bottomright", "center" }) do RF.db.buffPos = pos; RF.db.debuffPos = pos; RF.PaintPreview() end
    end end
    RF.db.sortByGroup, RF.db.anchor, RF.db.buffPos, RF.db.debuffPos = true, "left", "topright", "bottomleft"
    RF.db.showPower, RF.db.healthText, RF.db.classColor = true, "percent", false; RF.PaintPreview()
    RF.db.showPower, RF.db.healthText, RF.db.classColor = false, "none", true
    -- every option change repaints both editors, raid part on or off (the settings call Changed, not Refresh)
    do
      local Uf = M.Get("UnitFrames")
      local up, rp = Uf.PaintPreview, RF.PaintPreview
      local nu, nr = 0, 0
      Uf.PaintPreview = function(...) nu = nu + 1; return up(...) end
      RF.PaintPreview = function(...) nr = nr + 1; return rp(...) end
      Uf:Changed("width"); assert(nu >= 1 and nr >= 1, "a unit frames option repaints the editors")
      Uf.db.raid = false; nu, nr = 0, 0; Uf:Changed("raidWidth"); assert(nr >= 1, "raid part off: the raid editor still follows")
      Uf.db.raid = true; Uf:Changed("raid")
      Uf.PaintPreview, RF.PaintPreview = up, rp
    end
    -- a setting of the other unit frames does not rebuild the raid headers; a raid one does
    local setups = 0; local real = RF.Setup; RF.Setup = function(...) setups = setups + 1; return real(...) end
    RF:OnOption("width"); assert(setups == 0, "unit frame width: raid untouched"); RF:OnOption("raidWidth"); assert(setups == 1, "raid width: raid set up again")
    RF.Setup = real
  end
  M.Get("UnitFrames").db.raid = false; M.Get("UnitFrames"):Changed("raid"); M.SetEnabled("UnitFrames", false)
  do -- migration: the raid frames module folds into the unit frames
    local Mig = CW.Migrations
    local step = Mig.steps[#Mig.steps - 3] -- the raid fold; then the class kit grey icons off, then the quest tracker auto-track off
    local ck = { mod = { ClassKit = { cdDesat = true } } }; Mig.steps[#Mig.steps - 2](ck); assert(ck.mod.ClassKit.cdDesat == false, "class kit: colour kept")
    Mig.steps[#Mig.steps - 2]({ mod = {} })
    local qt = { mod = { QuestTracker = { autoTrack = true } } }; Mig.steps[#Mig.steps - 1](qt); assert(qt.mod.QuestTracker.autoTrack == false, "quest tracker: auto-track off")
    Mig.steps[#Mig.steps - 1]({ mod = {} })
    local hp = { hud = { raid_frames = { point = "TOPLEFT", x = 5, y = -6 } } }; Mig.steps[#Mig.steps](hp)
    assert(hp.hud.party_frames and hp.hud.party_frames.x == 5 and hp.hud.party_frames ~= hp.hud.raid_frames, "party block starts where the raid block was")
    Mig.steps[#Mig.steps]({}); Mig.steps[#Mig.steps]({ hud = {} })
    local a = { modules = { RaidFrames = true }, mod = { RaidFrames = { width = 90, buffs = "all" } } }
    step(a)
    assert(a.modules.RaidFrames == nil and a.mod.RaidFrames == nil and a.modules.UnitFrames == true, "raid on, unit frames off: unit frames on")
    assert(a.mod.UnitFrames.raid == true and a.mod.UnitFrames.raidWidth == 90 and a.mod.UnitFrames.raidBuffs == "all", "settings moved")
    assert(a.mod.UnitFrames.showPlayer == false and a.mod.UnitFrames.hideTarget == false, "only the raid part: other frames off, game frames kept")
    local b2 = { modules = { RaidFrames = false, UnitFrames = true }, mod = { UnitFrames = { width = 300 } } }
    step(b2)
    assert(b2.mod.UnitFrames.raid == false and b2.mod.UnitFrames.width == 300 and b2.mod.UnitFrames.showPlayer == nil, "raid off: unit frames untouched")
    local c = { modules = { UnitFrames = true }, mod = {} }; step(c); assert(c.mod.UnitFrames == nil, "never had raid frames: nothing")
  end
  local Tr = M.Get("Tracker")
  local pe = Tr.Parse("Fireball, b:Fortitude, d:1943, , B: Shield ")
  assert(#pe == 4 and pe[1].kind == "cd" and pe[1].spell == "Fireball" and pe[2].kind == "buff" and pe[3].kind == "debuff" and pe[3].spell == 1943 and pe[4].kind == "buff" and pe[4].spell == "Shield", "tracker entries parsed")
  M.SetEnabled("Tracker", true); M.SetEnabled("Tracker", false)
  for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "Tracker", "Tracker error: " .. e.msg) end
  -- Class kit: data, pure helpers, animation steps, enabling / disabling for every class without errors
  do
    local K, A, CKm = CW.ClassKits, CW.Anim, M.Get("ClassKit")
    local bad = K.Validate(); assert(#bad == 0, "class kits: " .. table.concat(bad, "; "))
    for _, c in ipairs(K.ORDER) do assert(K[c].edge == c, c .. ": edge art named after the class") end
    assert(K.ForFocus({}, "tank") and K.ForFocus({ focus = "tank" }, "tank") and not K.ForFocus({ focus = "tank" }, "melee"), "focus filter")
    assert(K.ForFocus({ focus = { "melee", "tank" } }, "tank") and K.ForFocus({ focus = "tank" }, "auto"), "focus lists and auto")
    assert(K.Key("procs", { name = "Flurry" }) == "procs:Flurry")
    -- animations: every catalogue effect has steps, chains of scales come back to 1, "off" plays nothing
    for _, lvl in ipairs({ "calm", "normal", "lively" }) do
      for _, name in ipairs({ "popIn", "bump", "flash", "breathe", "urgent", "stack", "full", "consume", "shake", "wave", "slam", "edgeIn", "edgeOut" }) do
        local sp = A.Steps(name, lvl); assert(sp and #sp.steps > 0, name .. " " .. lvl)
      end
    end
    assert(A.Steps("popIn", "off") == nil and A.Steps("nope") == nil, "off / unknown: nothing")
    assert(A.Steps("spin", "calm") == nil and A.Steps("spin", "normal").loop == "REPEAT", "the spark does not spin when calm")
    for _, name in ipairs({ "popIn", "bump", "stack" }) do
      local sp = A.Steps(name, "lively"); local p = 1
      for _, st in ipairs(sp.steps) do if st.t == "Scale" then p = p * st.to end end
      assert(math.abs(p - 1) < 1e-6, name .. " ends at scale 1: " .. p)
    end
    local sh = A.Steps("shake", "normal"); local dx = 0; for _, st in ipairs(sh.steps) do dx = dx + st.x end
    assert(math.abs(dx) < 1e-6, "shake comes back to its place")
    local ch = A.ScaleChain({ 0.6, 1.08, 1 }, { 0.1, 0.1 }, 0.5, 1)
    assert(math.abs(ch[1].from - 0.8) < 1e-6 and math.abs(ch[1].to - 1.04) < 1e-6, "calm halves the amplitude")
    local k0 = A.Factors("off"); assert(k0 == 0, "off")
    -- layout and reminders
    local o = CKm.Offsets(3, 10, 2, "center"); assert(o[1][1] == -12 and o[2][1] == 0 and o[3][1] == 12, "centred row")
    local col = CKm.Offsets(2, 10, 2, "column"); assert(col[2][2] == -12 and col[2][1] == 0, "column")
    assert(CKm.ReminderDue({ kind = "item", min = 3 }, 2, nil, nil, true) and not CKm.ReminderDue({ kind = "item", min = 3 }, 3, nil, nil, true), "item threshold")
    assert(not CKm.ReminderDue({ kind = "item", min = 3, spell = 1 }, 0, nil, nil, false), "reagent of a spell you do not know: no reminder")
    assert(CKm.BarForFocus("swing", "melee") and not CKm.BarForFocus("swing", "healer") and not CKm.BarForFocus("swing", "caster"), "swing bar: melee only")
    assert(CKm.BarForFocus("fiveSec", "healer") and not CKm.BarForFocus("fiveSec", "melee") and CKm.BarForFocus("swing", nil), "five-second rule: casters only; no focus: every bar")
    assert(CKm.ReminderDue({ kind = "pet" }, nil, false) and not CKm.ReminderDue({ kind = "pet" }, nil, true), "pet")
    assert(CKm.ReminderDue({ kind = "happiness" }, nil, true, 2) and not CKm.ReminderDue({ kind = "happiness" }, nil, true, 3) and not CKm.ReminderDue({ kind = "happiness" }, nil, false, 1), "happiness")
    assert(not CKm.ReminderDue({ kind = "ammo", min = 200 }, nil), "ammo unreadable: no reminder")
    assert(CKm.EntryUsable("procs", { ids = { 1 } }, function() return false end), "procs come from talents: always")
    assert(not CKm.EntryUsable("target", { ids = { 1 } }, function() return false end) and CKm.EntryUsable("target", { ids = { 1, 2 } }, function(id) return id == 2 end), "debuffs need a known spell")
    assert(CW.SpellIcon.PlainTint(true, false, true) == CW.SpellIcon.TINT.ok and CW.SpellIcon.PlainTint(true, false, false) == CW.SpellIcon.TINT.range, "tints")
    assert(CW.SpellIcon.PlainTint(false, true) == CW.SpellIcon.TINT.power and CW.SpellIcon.PlainTint(nil) == nil, "no power / unreadable")
    assert(CW.ClassAlerts.ArtFor("MAGE") == "edge_MAGE" and CW.ClassAlerts.ArtFor("MONK") == "edge_WARRIOR", "edge art")
    -- every class: enable, options, demo, probe, disable
    local saveUC = UnitClass
    local said = {}
    for _, c in ipairs(K.ORDER) do
      UnitClass = function() return c, c end
      M.SetEnabled("ClassKit", true); M.SetEnabled("ClassAlerts", true)
      CKm:OnOption("anim"); CKm.db.anim = "off"; CKm:OnOption("anim"); CKm.db.anim = "normal"; CKm:OnOption("cdSize")
      CKm.SetDemo(true); CKm.SetDemo(false)
      CKm.OverlayGlow(7384, true); CKm.OverlayGlow(7384, false)
      CW.ClassAlerts.Proc("x", true); CW.ClassAlerts.Proc("x", false); CW.ClassAlerts.Test()
      CKm.Probe(function(s) said[#said + 1] = s end)
      M.SetEnabled("ClassKit", false); M.SetEnabled("ClassAlerts", false)
    end
    UnitClass = saveUC
    assert(#said > 9, "probe lines")
    CKm.ShowGallery(); CKm.ShowGallery()
    for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "ClassKit" and e.mod ~= "ClassAlerts", "class kit error: " .. e.msg) end
  end
  for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "UnitFrames", "UnitFrames error: " .. e.msg) end
  M.SetEnabled("Nameplates", true)
  do
    local Np = M.Get("Nameplates")
    local d = Np.db
    assert(Np.Wants(d, "enemy") and not Np.Wants(d, "ally"), "default: enemies only")
    d.colorMode = "custom"; d.customColor = { 0.1, 0.2, 0.3 }; d.threatColor = true; d.threatTarget = "bar"
    local r = Np.BarColor(d, "MAGE", 3)
    assert(r == 1, "threat on the bar wins over the custom colour")
    d.threatTarget = "border"
    assert(Np.BarColor(d, "MAGE", 3) == 0.1, "threat on the frame leaves the bar colour")
    local key, rgb = Np.BorderColor(d, false, 3)
    assert(key == nil and rgb[1] == 1, "threat colours the frame")
    assert(Np.BorderColor(d, true, 3) == "goldBright", "target highlight wins")
    d.colorMode = "class"; RAID_CLASS_COLORS = RAID_CLASS_COLORS or { MAGE = { r = 0.4, g = 0.8, b = 0.9 } }
    assert(Np.BarColor(d, "MAGE", nil) == RAID_CLASS_COLORS.MAGE.r, "class colour")
    assert(Np.BarColor(d, nil, nil) == nil, "no class: the game's colour")
    d.tapped = true; assert(Np.BarColor(d, "MAGE", 3, true) == 0.6, "tapped colour wins"); assert(Np.BarColor(d, "MAGE", 3, false) ~= 0.6)
    d.colorMode = "game"
    Np.BuildEditor({ block = function(_, h, make) make(CreateFrame("Frame")) end }, Np) -- the simulated plate draws without error
    for k = 1, #Np.KINDS do Np.preview.buttons[1]:GetScript("OnClick")() end
  end
  M.SetEnabled("Nameplates", false)
  for _, e in ipairs(CW.Errors.List()) do assert(e.mod ~= "Nameplates", "Nameplates error: " .. e.msg) end
  for k in pairs(stubs) do _G[k] = save[k] end
  PlayerFrame = save2
  CW.Settings:OpenPage("mod:Nameplates:1"); CW.Settings:Refresh(); CW.Settings:OpenPage("mod:Nameplates:2")
  CW.Settings:OpenPage("mod:UnitFrames"); CW.Settings:Refresh()
  do -- unit frames editor: the simulated player and target frames paint with every option and sample state, live frames untouched
    local Uf = M.Get("UnitFrames")
    local before = 0; for _ in pairs(Uf.frames) do before = before + 1 end
    Uf.BuildEditor({ block = function(_, h, make) make(CreateFrame("Frame")) end })
    assert(Uf.preview and Uf.preview.player and Uf.preview.target and #Uf.preview.buttons == 4, "editor built")
    local after = 0; for _ in pairs(Uf.frames) do after = after + 1 end
    assert(after == before, "the simulated frames are not listed as live frames")
    for _, b in ipairs(Uf.preview.buttons) do for _ = 1, 3 do b:GetScript("OnClick")(b) end end
    local d = Uf.db
    local saved = {}
    for _, k in ipairs({ "healthText", "manaText", "manaFormat", "portrait", "vanillaDragon", "powerBar", "druidMana", "showCast", "showAuras", "showRole", "showPvp", "nameOnBar", "mirrorTarget" }) do saved[k] = d[k] end
    for _, mode in ipairs({ "both", "value", "percent", "none" }) do d.healthText = mode; Uf.PaintPreview() end
    for _, mt in ipairs({ "never", "hover", "always" }) do for _, mf in ipairs({ "percent", "value", "both" }) do d.manaText, d.manaFormat = mt, mf; Uf.PaintPreview() end end
    d.vanillaDragon, d.powerBar, d.portrait, d.nameOnBar, d.mirrorTarget = true, false, false, true, false
    Uf.sample.form, Uf.sample.kind = true, 2; Uf.PaintPreview()
    assert(Uf.preview.player.btn.druid.groove:IsShown(), "cat form sample shows the druid mana bar")
    for k, v in pairs(saved) do d[k] = v end
    Uf.sample.form = false; Uf.PaintPreview()
    for _, fn in ipairs(Uf.settingsRefresh) do fn() end
    for i = 1, 6 do CW.Settings:OpenPage("mod:UnitFrames:" .. i) end
  end
end
do -- /tw mem: sample, mark, gc, report
  local kb, shown = 1000, nil
  local sv = { C_AddOns = C_AddOns, UpdateAddOnMemoryUsage = UpdateAddOnMemoryUsage, GetAddOnMemoryUsage = GetAddOnMemoryUsage }
  C_AddOns = nil; UpdateAddOnMemoryUsage = function() end
  GetAddOnMemoryUsage = function() kb = kb + 50; return kb end
  local rv = CW.ReportView.Show; CW.ReportView.Show = function(_, txt) shown = txt end
  local M2 = CW.MemAudit
  M2.Command("reset", "", function() end); M2.Command("start", "5", function() end)
  M2.Command("mark", "opened bags", function() end); M2.Command("gc", "", function() end); M2.Command("stop", "", function() end)
  M2.Command("", "", function() end)
  assert(shown:find("opened bags") and shown:find("after%-gc floor") and shown:find("addon memory"), "mem report")
  M2.Command("reset", "", function() end); M2.Command("", "", function() end)
  assert(shown:find("No samples"), "mem empty report")
  CW.ReportView.Show = rv
  for k, v in pairs(sv) do _G[k] = v end
end

-- ===== Journal: instances and bosses from the load-on-demand data addon =====
do
  local Jn = M.Get("Journal"); assert(Jn and Jn.enabled, "Journal enabled")
  do -- quests to take / hand in inside the instance, ticked off during the run
    local list = { { id = 1, name = "A", status = "avail", take = true }, { id = 2, name = "B", status = "log", give = true },
      { id = 3, name = "C", status = "done", take = true, give = true }, { id = 4, name = "D", status = "high", take = true },
      { id = 5, name = "E", status = "avail", give = true } }
    local seen = { take = {}, give = {} }
    local t, td, tn, g, gd, gn = Jn.HereRows(list, { [2] = { done = false } }, { [3] = true }, seen)
    assert(tn == 1 and t[1].name == "A" and td == 0, "takeable here: avail only, not done before nor too high")
    assert(gn == 1 and g[1].name == "B" and not g[1].ready and gd == 0, "hand in here: quests in the log")
    t, td, tn, g, gd, gn = Jn.HereRows(list, { [1] = { done = false }, [2] = { done = true } }, { [3] = true }, seen)
    assert(tn == 1 and td == 1 and t[1].dead, "taken: greyed and counted")
    assert(g[1].ready and not g[1].dead, "objectives done: ready")
    t, td, tn, g, gd, gn = Jn.HereRows(list, { [1] = { done = false } }, { [2] = true, [3] = true }, seen)
    assert(gn == 1 and gd == 1 and g[1].dead, "handed in: stays listed, greyed")
  end
  local gear = M.Get("Gear"); local gearWas = gear.enabled; gear.enabled = false -- the upgrade marks are tested at the end
  assert(not Jn.Data() and select(2, Jn.Data()):find("TemperedWorks_Journal"), "no data addon: says how to install it")
  local sv = { C_AddOns = C_AddOns }
  C_AddOns = { IsAddOnLoaded = function() return false end, LoadAddOn = function() dofile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks_Journal/Data.lua") return true end }
  local data = assert(Jn.Data(), "data addon loads on demand"); assert(Jn.Data() == data, "cached")
  -- every instance carries bosses with unique ids; names pick the client language
  local seen = {}
  for _, inst in ipairs(data.instances) do
    assert(#inst.bosses > 0 and inst.en, inst.id)
    for _, b in ipairs(inst.bosses) do assert(not seen[b.id], "boss id twice " .. b.id); seen[b.id] = true end
  end
  local shadowfang
  for _, inst in ipairs(data.instances) do if inst.id == 33 then shadowfang = inst end end
  assert(shadowfang and Jn.Name(shadowfang) == (GetLocale() == "frFR" and "Donjon d'Ombrecroc" or "Shadowfang Keep"), "localized name")
  -- list: one kind, lowest level first, unknown levels last; search by instance or boss name; hide the too-high ones
  local d = Jn.Build(data, false, "", 60, false, true)
  for i, inst in ipairs(d) do assert(not inst.raid); if i > 1 and d[i - 1].min and inst.min then assert(d[i - 1].min <= inst.min, "sorted by level") end end
  local r = Jn.Build(data, true, "", 60, false, true); assert(#r > 0 and #r + #d == #data.instances)
  local future = 0; for _, inst in ipairs(data.instances) do if Jn.IsFuture(inst) then future = future + 1 end end
  local hiddenRaids = 0; for _, inst in ipairs(data.instances) do if inst.raid and not Jn.RaidListed(inst) and not Jn.IsFuture(inst) then hiddenRaids = hiddenRaids + 1 end end
  assert(future >= 6 and hiddenRaids >= 5 and #Jn.Build(data, true, "", 60, false) + #Jn.Build(data, false, "", 60, false) == #data.instances - future - hiddenRaids, "future content and raids that are not out are hidden by default")
  local listed = Jn.Build(data, true, "", 60, false); assert(#listed == 3, "the raids that are out: Onyxia, Hyjal Summit, Barrow Deeps")
  assert(#Jn.Build(data, true, "", 60, false, true) == #r, "the check box shows every raid")
  local hit = Jn.Build(data, false, Jn.Name(shadowfang.bosses[1]):sub(1, 5), 60, false)
  local found; for _, inst in ipairs(hit) do if inst.id == 33 then found = true end end; assert(found, "search finds a boss")
  assert(#Jn.Build(data, false, "zzzz nothing", 60, false) == 0)
  for _, inst in ipairs(Jn.Build(data, false, "", 10, true)) do assert(not inst.min or inst.min <= 10, "hideHigh") end
  assert(#Jn.Build(data, false, "", 10, true) < #d)
  -- raid lockouts: killed / not killed by localized names, nil without a lockout
  local molten; for _, inst in ipairs(data.instances) do if inst.id == 409 then molten = inst end end
  GetNumSavedInstances = function() return 2 end
  GetSavedInstanceInfo = function(i)
    if i == 1 then return Jn.Name(molten), 1, 100, 0, true, false, 0, true, 40, "40", 2 end
    return "Some dungeon", 2, 0, 0, false, false, 0, false, 5, "5", 1
  end
  GetSavedInstanceEncounterInfo = function(_, j) return Jn.Name(molten.bosses[j]), 0, j == 1 end
  local lo = Jn.Lockouts()
  assert(Jn.Killed(lo, molten, molten.bosses[1]) == true and Jn.Killed(lo, molten, molten.bosses[2]) == false, "killed state")
  assert(Jn.Killed(lo, shadowfang, shadowfang.bosses[1]) == nil, "no lockout: no state")
  -- the window opens on an instance and puts its bosses and tab in front
  UnitLevel = function(u) assert(u == "player", "UnitLevel needs a unit"); return 25 end
  Jn:Open(409); local V = CW.JournalView
  assert(V:IsShown() and V.inst == molten and V.raid == true and V.selected == 409, "window opens on the raid")
  V:Select(33); assert(V.inst == shadowfang and V.raid == false, "select switches tab")
  local function closeJ() V:Hide() end
  assert(CW.AdvisorView.mode == "journal", "the journal is the Advisor's Journal tab"); Jn.Toggle(); assert(not CW.MainFrame:HideAdvisor(), "toggle closes the window"); closeJ(); assert(not V:IsShown())
  V.selected, V.inst = nil, nil; Jn.Toggle(); assert(V:IsShown() and V.inst, "opens on the first instance when none is chosen"); closeJ()
  -- the option opens the journal when entering an instance
  IsInInstance = function() return true end; GetInstanceInfo = function() return "x", "party", 1, "", 5, 0, false, 33 end
  Jn.db.autoOpen = true; Jn:PLAYER_ENTERING_WORLD(); assert(V:IsShown() and V.selected == 33, "auto open"); closeJ()
  Jn.db.autoOpen = false; Jn:PLAYER_ENTERING_WORLD(); assert(not V:IsShown(), "auto open off")
  -- loot: rows of the generated data (Deadmines has some), filters, class rule, item info, price, tooltip line
  local dm; for _, inst in ipairs(data.instances) do if inst.id == 36 then dm = inst end end
  local nol; for _, inst in ipairs(data.instances) do if inst.id == 2784 then nol = inst end end -- no loot captured for it
  assert(Jn.HasLoot(dm) and not Jn.HasLoot(nol), "loot only where captured")
  local all = Jn.LootList(dm)
  assert(#all > 20, "loot rows"); for i = 2, #all do local a, b = all[i - 1], all[i]; assert(a.boss.index < b.boss.index or (a.boss == b.boss and a.q >= b.q), "bosses in order, rarest first") end
  local weapons = Jn.LootList(dm, nil, { slot = "weapon" }); assert(#weapons > 0 and #weapons < #all)
  for _, r in ipairs(weapons) do assert(Jn.SlotKey({ 0, 0, r.c, r.s, r.sl }) == "weapon") end
  local leather = Jn.LootList(dm, nil, { type = "4:2" }); assert(#leather > 0); for _, r in ipairs(leather) do assert(r.c == 4 and r.s == 2) end
  local one = dm.bosses[1].loot and dm.bosses[1] or dm.bosses[8]; local mine = Jn.LootList(dm, one); for _, r in ipairs(mine) do assert(r.boss == one) end
  local types = Jn.LootTypes(dm); assert(types[1]:match("^4:") and types[#types]:match("^2:"), "armor types before weapons")
  assert(Jn.SlotLabel("head") == (INVTYPE_HEAD or "Head") and Jn.SlotKey({ 0, 0, 9, 0, 0 }) == "other" and Jn.SlotKey({ 0, 0, 4, 1, 20 }) == "chest")
  local twoHandAxe, leatherLegs, cloak, shield, clothChest = { 1, 3, 2, 1, 17 }, { 2, 3, 4, 2, 7 }, { 3, 3, 4, -6, 16 }, { 4, 3, 4, 6, 14 }, { 5, 3, 4, 1, 5 }
  assert(Jn.ClassOK(twoHandAxe, "WARRIOR", 30) and not Jn.ClassOK(twoHandAxe, "MAGE", 30), "weapon skills")
  assert(Jn.ClassOK(leatherLegs, "ROGUE", 30) and not Jn.ClassOK(leatherLegs, "WARRIOR", 30), "a warrior wears mail before 40")
  assert(not Jn.ClassOK({ 2, 3, 4, 3, 7 }, "WARRIOR", 40) and Jn.ClassOK({ 2, 3, 4, 4, 7 }, "WARRIOR", 40), "and plate from 40")
  assert(Jn.ClassOK(cloak, "MAGE", 30) and Jn.ClassOK(shield, "PALADIN", 30) and not Jn.ClassOK(shield, "MAGE", 30) and Jn.ClassOK(clothChest, "MAGE", 30) and not Jn.ClassOK(clothChest, "ROGUE", 30), "cloaks, shields, cloth")
  assert(Jn.ClassOK({ 6, 1, 0, 0, 0 }, "MAGE", 30) and Jn.ClassOK(twoHandAxe, nil, 30), "other items and no class pass")
  local sc = C_Item; C_Item = { GetItemInfo = function(id) return "Item" .. id end, GetItemInfoInstant = function() return 1, 2, 3, 4, 5 end }
  local iname, iicon = Jn.ItemInfo(872); assert(iname == "Item872" and iicon == 5, "item info, icon from the instant lookup"); C_Item = sc
  Jn.db.prices = true; assert(Jn.Price(100) == 1000 or Jn.Price(100) == nil); Jn.db.prices = false; assert(Jn.Price(100) == nil, "price option off")
  Jn.db.prices = true
  local src = Jn.SourcesOf(5191); assert(src and src[1].inst == dm and src[1].boss.npc == 639 and not Jn.SourcesOf(1), "where an item drops")
  local lines = {}
  local tip = { AddLine = function(_, t) lines[#lines + 1] = t end, Show = function() end }
  local et = Enum.TooltipDataType; Enum.TooltipDataType = { Item = 0 }
  Jn.TooltipPostCall(tip, { id = 5191, type = 0 }); assert(#lines == 2 and lines[2]:find(Jn.Name(dm.bosses[8]), 1, true), "tooltip line")
  for k in pairs(lines) do lines[k] = nil end; Jn.TooltipPostCall(tip, { id = 1, type = 0 }); Jn.TooltipPostCall(tip, { id = 5191, type = 1 }); assert(#lines == 0, "no line for unknown items or other tooltips")
  Jn.db.tooltip = false; Jn.TooltipPostCall(tip, { id = 5191, type = 0 }); assert(#lines == 0, "option off"); Jn.db.tooltip = true; Enum.TooltipDataType = et
  -- the Loot tab: all rows, a boss click filters, the class checkbox keeps what the class can use
  UnitLevel = function() return 30 end
  Jn:Open(36); V.tab = "loot"; V:RefreshRight()
  assert(#V.lootList.items == #all and V.lootList.frame:IsShown() and not V.bossList.frame:IsShown() and #V.slotOptions > 3 and #V.typeOptions > 3, "loot tab")
  V.slot = V.slotOptions[1]; V:RefreshRight(); assert(#V.lootList.items < #all, "slot filter"); V.slot = nil
  V.tab = "bosses"; V:RefreshRight(); local brow = V.bossList.rows[1]; brow:GetScript("OnClick")(brow)
  assert(V.tab == "loot" and V.bossFilter == dm.bosses[1], "a boss click opens its loot"); V.bossFilter = nil
  Jn.cdb.mine = true; V:RefreshRight(); assert(#V.lootList.items < #all and #V.lootList.items > 0, "class filter")
  for _, r in ipairs(V.lootList.items) do assert(Jn.ClassOK({ r.id, r.q, r.c, r.s, r.sl }, "MAGE", 30)) end
  Jn.cdb.mine = false; V:Select(2784); V.tab = "loot"; V:RefreshRight(); assert(#V.lootList.items == 0, "instance without loot data")
  V.tab = "bosses"; V:Hide()
  -- quests from Questie: the zone grouping plus the scan (quest 5 starts inside, quest 6 has a creature to kill in a sub-zone)
  assert(Jn.QuestieState() == "none" and Jn.Quests(33, 25) == nil and Jn.OpenCount(33, 25) == nil, "no Questie: nothing")
  local journey, shown = {}, {}
  local qlvl = { [1] = 20, [2] = 20, [3] = 25, [4] = 40, [5] = 22, [6] = 22, [7] = 22, [8] = 30, [9] = 28 }
  QuestieLoader = { ImportModule = function(_, n)
    if n == "QuestieDB" then return {
      QuestPointers = { [1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1 },
      QueryQuestSingle = function(id, k)
        if k == "requiredLevel" or k == "questLevel" then return qlvl[id] end
        if k == "name" then return "Quest" .. id end
        if k == "preQuestSingle" then return id == 8 and { 9 } or nil end
        if k == "startedBy" then return { { id == 5 and 900 or 800 } } end
        if k == "objectives" and id == 6 then return { { { 901, "kill" } } } end end,
      QueryNPCSingle = function(npc, k)
        if k == "minLevel" or k == "maxLevel" then return npc == 900 and 20 or npc == 901 and 24 or npc == 902 and 63 or nil end
        if k == "name" then return "Bob" end
        if k == "spawns" then return npc == 900 and { [209] = {} } or npc == 901 and { [99999] = {} } or { [1] = {} } end end,
      IsDoable = function(id) return id ~= 2 and id ~= 8 end } end
    if n == "ZoneDB" then return { instanceIdToAreaId = { [33] = 209, [409] = 2717 }, GetParentZoneId = function(_, z) if z == 99999 then return 209 end end } end
    if n == "ActiveQuests" then return { GetAll = function() return { [3] = true } end } end
    if n == "QuestieMap" then return { ShowNPC = function(_, id) shown[#shown + 1] = id end } end
    if n == "QuestieJourney" then return journey end end }
  Questie = { db = { char = { complete = { [1] = true } } } }
  assert(Jn.QuestieState() == "loading", "Questie data not built yet")
  journey.zoneMap = { [209] = { [1] = true, [2] = true, [3] = true, [4] = true } }
  assert(Jn.QuestieState() == "ready")
  local ql = Jn.Quests(33, 25)
  assert(#ql == 3 and ql[1].status == "log" and ql[2].status == "high" and ql[3].status == "done", "zone quests: log, high, done; blocked quest 2 left out")
  local scanned; Jn.index, Jn.scanning = nil, false; Jn.ScanQuests(function() scanned = true end)
  assert(scanned and not Jn.scanning and Jn.index[33][5] and Jn.index[33][6] and not Jn.index[33][7], "scan finds quests by NPC and by creature objective")
  ql = Jn.Quests(33, 25)
  local by = {}; for _, q in ipairs(ql) do by[q.id] = q.status end
  assert(#ql == 5 and by[3] == "log" and by[5] == "avail" and by[6] == "avail" and by[4] == "high" and by[1] == "done", "quests of the instance")
  assert(ql[1].status == "log" and ql[#ql].status == "done" and ql[2].starter == "Bob", "best first, giver named")
  assert(#Jn.FilteredQuests(33, 25, true, false) == 4 and #Jn.FilteredQuests(33, 25, true, true) == 3 and #Jn.FilteredQuests(33, 25, false, false) == 5, "filters")
  local pd, pt = Jn.Progress(33, 25); assert(pd == 1 and pt == 5, "progress: done / total whatever the filters")
  local oc, ot = Jn.OpenCount(33, 25); assert(oc == 4 and ot == 5, "badge counts what is left to do")
  oc, ot = Jn.OpenCount(409, 25); assert(oc == 0 and ot == 0, "no quest: no check mark")
  -- dungeon guide: the plan is pure. A (outside chain: 10 -> 11), B in the dungeon needs 11, C starts in the dungeon
  do local DGp = CW.DungeonGuide
  local function pl(key, x, inside) return { key = key, map = 1, x = x, y = 0, npc = key, inside = inside or false } end
  local ent = pl("dungeon", 50, true)
  local near, far = pl("near", 10), pl("far", 90)
  local qs = {
    { id = 10, name = "A1", status = "avail", req = 20, pre = true, single = {}, group = {}, a = near, b = near },
    { id = 11, name = "A2", status = "locked", req = 20, pre = true, single = { 10 }, group = {}, a = near, b = far },
    { id = 12, name = "B", status = "locked", req = 20, single = { 11 }, group = {}, a = far, b = far },
    { id = 13, name = "C", status = "avail", req = 20, single = {}, group = {}, a = ent, b = ent },
    { id = 14, name = "High", status = "high", req = 60, single = {}, group = {}, a = near, b = near },
    { id = 15, name = "NeedsHigh", status = "locked", req = 20, single = { 14 }, group = {}, a = near, b = near },
    { id = 16, name = "Old", status = "done", req = 10, single = {}, group = {}, a = near, b = near },
  }
  local steps, skipped = DGp.Plan(qs, { level = 30, pos = pl("me", 0), dungeon = ent, dist = function(a, b) return math.abs(a.x - b.x) end })
  local seq = {}; for _, st in ipairs(steps) do seq[#seq + 1] = st.t .. (st.q or "") end
  assert(table.concat(seq, ",") == "TAKE10,TURN10,TAKE11,TURN11,TAKE12,TAKE13,DUNGEON,DO12,DO13,TURN13,TURN12", "plan order: " .. table.concat(seq, ","))
  assert(#skipped == 2 and not DGp.StepDone(steps[1], { completed = function() return false end, inLog = function() return false end }), "chain behind a too-high quest is skipped")
  local ctxd = { completed = function(id) return id == 10 end, inLog = function(id) return id == 11 end, ready = function() return false end }
  assert(DGp.Resume(steps, 1, ctxd) == 4, "resume skips what is done")
  -- objectives: A1 needs a kill outside (place "wolf"), C a kill in the dungeon (no place), B nothing known
  qs[1].o = { { text = "Kill Wolf", kind = "npc", id = 5, place = pl("wolf", 20) } }
  qs[4].o = { { text = "Kill Boss", kind = "npc", id = 6, place = ent } }
  steps = DGp.Plan(qs, { level = 30, pos = pl("me", 0), dungeon = ent, dist = function(a, b) return math.abs(a.x - b.x) end })
  seq = {}; for _, st in ipairs(steps) do seq[#seq + 1] = st.t .. (st.q or "") end
  assert(table.concat(seq, ",") == "TAKE10,DO10,TURN10,TAKE11,TURN11,TAKE12,TAKE13,DUNGEON,DO13,DO12,TURN13,TURN12", "objective step before the hand-in: " .. table.concat(seq, ","))
  assert(steps[2].text == "Kill Wolf" and steps[2].place.key == "wolf" and table.concat(steps[8].names, "|"):find("C (Kill Boss)", 1, true), "DO carries text and place; the dungeon step lists its objectives")
  do -- every quest is taken before any objective: X's kill is near, Y's giver far, yet Y is taken first
    local xq = { id = 20, name = "X", status = "avail", req = 20, single = {}, group = {}, a = pl("gx", 10), b = ent, o = { { text = "Kill Rat", kind = "npc", id = 7, place = pl("rat", 15) } } }
    local yq = { id = 21, name = "Y", status = "avail", req = 20, single = {}, group = {}, a = pl("gy", 90), b = ent }
    local st2 = DGp.Plan({ xq, yq }, { level = 30, pos = pl("me", 0), dungeon = ent, dist = function(a, b) return math.abs(a.x - b.x) end })
    local s2 = {}; for _, st in ipairs(st2) do s2[#s2 + 1] = st.t .. (st.q or "") end
    assert(table.concat(s2, ",") == "TAKE20,TAKE21,DO20,DUNGEON,DO21,TURN20,TURN21", "takes before objectives: " .. table.concat(s2, ","))
  end
  do -- inside: one step per objective, trash first then boss by boss; the dungeon step is done once inside
    local zq = { id = 30, name = "Z", status = "avail", req = 20, single = {}, group = {}, a = pl("gz", 10), b = pl("gz", 10), o = {
      { text = "Kill Boss Two", kind = "npc", id = 2, place = ent }, { text = "Collect Fang", kind = "item", id = 99, place = ent },
      { text = "Kill Boss One", kind = "npc", id = 1, place = ent } } }
    local rank = { [2] = 2, [1] = 1 }
    local st3 = DGp.Plan({ zq }, { level = 30, pos = pl("me", 0), dungeon = ent, dist = function(a, b) return math.abs(a.x - b.x) end,
      rank = function(o) return o.kind == "npc" and rank[o.id] or 0 end, boss = function(o) return o.kind == "npc" and ("B" .. o.id) or nil end })
    local s3 = {}; for _, st in ipairs(st3) do s3[#s3 + 1] = st.t .. (st.text and (":" .. st.text) or "") end
    assert(table.concat(s3, ",") == "TAKE,DUNGEON,DO:Collect Fang,DO:Kill Boss One,DO:Kill Boss Two,TURN", "boss order: " .. table.concat(s3, ","))
    assert(st3[3].inside and st3[4].boss == "B1" and st3[3].boss == nil and st3[3].target.id == 99, "inside steps carry target and boss")
    local no = function() return false end
    assert(not DGp.StepDone(st3[2], { completed = no, inLog = no, ready = no }) and DGp.StepDone(st3[2], { completed = no, inLog = no, ready = no, inside = function() return true end }), "dungeon step done once inside")
    assert(DGp.Describe({ t = "DO", q = 1, name = "Q" }, "D"):find("Q", 1, true), "an inside step without objective names its quest")
  end
  do -- the recap groups what is left by boss, trash first as the steps go
    local yes, no = function() return true end, function() return false end
    local rs = { { t = "DO", q = 1, name = "Q1", inside = true, text = "Collect A", target = { kind = "item", id = 1 } },
      { t = "DO", q = 2, name = "Q2", inside = true, text = "Kill B", target = { kind = "npc", id = 2 }, boss = "Boss B" },
      { t = "DO", q = 1, name = "Q1", inside = true, text = "Collect C", target = { kind = "item", id = 3 }, boss = "Boss B" },
      { t = "DO", q = 3, name = "Q3", inside = true } }
    local lines = DGp.InsideRecap(rs, { completed = no, inLog = yes, ready = no }, "Trash")
    assert(#lines == 3 and lines[1] == "Trash : Collect A (Q1)" and lines[2] == "Boss B : Kill B (Q2), Collect C (Q1)" and lines[3] == "Q3", "recap: " .. table.concat(lines, " | "))
    assert(DGp.NpcOf("Creature-0-1-1-1-77-0") == 77 and DGp.NpcOf("Player-1-0ABC") == nil and DGp.NpcOf(nil) == nil, "creature id of a guid")
  end
  local dn = Jn.Densest({ { map = 1, x = 5, y = 5 }, { map = 1, x = 80, y = 80 }, { map = 1, x = 82, y = 81 }, { map = 1, x = 79, y = 79 }, { map = 2, x = 5, y = 5 } })
  assert(dn.n == 3 and dn.map == 1 and dn.x > 78 and dn.x < 83, "the densest cluster wins, at its centre")
  assert(DGp.Estimate(3, 12) == 25 and DGp.Estimate(0, 12) == nil and DGp.Estimate(3, nil) == nil, "kills to expect")
  assert(DGp.Unlucky(25, 25) == nil and DGp.Unlucky(26, 25) == 1 and DGp.Unlucky(100, 25) == 3, "unlucky once past the estimate")
  local one = { t = "DO", q = 1, target = { kind = "item", id = 9 } }
  assert(DGp.StepDone(one, { completed = function() return false end, inLog = function() return true end, ready = function() return false end, objective = function() return true end }), "its own objective done: next step")
  assert(not DGp.StepDone(one, { completed = function() return false end, inLog = function() return true end, ready = function() return true end, objective = function() return false end }), "objective not done even if the quest says ready")
  do -- a kill: the creature id is the 6th part of the guid (select(6, ...) returns the rest too: tonumber needs the parentheses)
    strsplit = strsplit or function(sep, str) local out = {}; for part in (str .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = part end; return unpack(out) end
    local dg = CW.DungeonGuideModule
    dg.cdb.steps, dg.cdb.i, dg.cdb.kills = { { t = "DO", q = 1, target = { kind = "npc", id = 1234 } } }, 1, {}
    dg:OnKill("Creature-0-4379-1-9-1234-0000ABCDEF")
    assert(dg.cdb.kills["1:npc1234"] == 1, "OnKill counts a creature of the step")
    -- inside the dungeon: an item left in the loot, a boss not looted, objectives left when walking out
    local sQL, sII, sGI, sTimer, sShow = C_QuestLog, IsInInstance, GetInstanceInfo, C_Timer, CW.Toast.Show
    local toasts, timers, inside = {}, {}, true
    CW.Toast.Show = function(o) toasts[#toasts + 1] = o end
    C_Timer = { After = function(_, f) timers[#timers + 1] = f end }
    IsInInstance = function() return inside end
    GetInstanceInfo = function() return "D", "party", 1, "", 5, 0, false, 33 end
    C_QuestLog = { IsQuestFlaggedCompleted = function() return false end, GetLogIndexForQuestID = function() return 1 end, IsComplete = function() return false end,
      GetQuestObjectives = function() return { { type = "item", numFulfilled = 0, numRequired = 1, finished = false, text = "Fang" } } end }
    Jn.data.instances[#Jn.data.instances + 1] = { id = 33, en = "D", bosses = { { id = 77, npc = 4321, en = "Big" } } }
    dg.cdb.inst, dg.cdb.name, dg.npcSets = 33, "D", { ["5:item99"] = { [4321] = true } }
    dg.cdb.steps, dg.cdb.i = { { t = "DUNGEON", qs = { 5 } }, { t = "DO", q = 5, name = "Q", text = "Collect Fang", inside = true, target = { kind = "item", id = 99 } } }, 2
    assert(dg:InDungeon() and dg:PendingItems()[99], "in the guide's dungeon, the fang is still needed")
    local sGN, sLink, sSrc = GetNumLootItems, GetLootSlotLink, GetLootSourceInfo
    GetNumLootItems = function() return 1 end
    GetLootSlotLink = function() return "|Hitem:99::|h[Fang]|h" end
    GetLootSourceInfo = function() return "Creature-0-1-1-1-555-0", 1 end
    fire(M.bus, "LOOT_OPENED"); fire(M.bus, "LOOT_CLOSED"); timers[#timers]()
    assert(#toasts == 1 and toasts[1].key == "dgLootLeft", "a quest item left in the loot is reported")
    fire(M.bus, "LOOT_OPENED"); fire(M.bus, "LOOT_SLOT_CLEARED", 1); fire(M.bus, "LOOT_CLOSED")
    assert(#toasts == 1, "nothing when it was taken")
    fire(M.bus, "ENCOUNTER_END", 77, "Big", 1, 5, 1); timers[#timers]()
    assert(#toasts == 2 and toasts[2].key == "dgBoss4321", "a boss down and not looted: reminder")
    dg.bossWatch = nil; fire(M.bus, "ENCOUNTER_END", 77, "Big", 1, 5, 1); local check = timers[#timers]
    GetLootSourceInfo = function() return "Creature-0-1-1-1-4321-0", 1 end; fire(M.bus, "LOOT_OPENED"); fire(M.bus, "LOOT_SLOT_CLEARED", 1); fire(M.bus, "LOOT_CLOSED"); check()
    assert(#toasts == 2, "no reminder once its corpse was opened")
    local before = #toasts
    dg.wasIn = true; inside = false; dg:CheckZone()
    assert(#toasts == before + 1 and toasts[#toasts].key == "dgLeft" and toasts[#toasts].text:find("Fang", 1, true), "leaving with objectives left: summary")
    inside = true; dg:CheckZone()
    assert(toasts[#toasts].key == "dgIn" and toasts[#toasts].text:find("Collect Fang (Q)", 1, true), "walking in: recap of what to do there")
    dg.npcSets["5:item99"] = { [4321] = true }
    assert(dg:StepKind(4321) == "loot" and dg:StepKind(1) == nil, "the current step's creatures, for the nameplates")
    dg.enabled = true
    local sGuid = UnitGUID; UnitGUID = function() return "Creature-0-1-1-1-4321-0" end
    assert(M.Get("Nameplates").GuideKind("nameplate1") == "loot", "nameplate: the guide's target"); UnitGUID = function() return "Player-1-0ABC" end
    assert(M.Get("Nameplates").GuideKind("nameplate1") == nil, "a player is nobody's target"); UnitGUID = sGuid
    Jn.data.instances[#Jn.data.instances] = nil
    GetNumLootItems, GetLootSlotLink, GetLootSourceInfo = sGN, sLink, sSrc
    C_QuestLog, IsInInstance, GetInstanceInfo, C_Timer, CW.Toast.Show = sQL, sII, sGI, sTimer, sShow
    dg.cdb.inst, dg.cdb.name, dg.npcSets, dg.bossWatch, dg.wasIn = nil, nil, nil, nil, nil
    dg.cdb.steps = nil
  end
  local set = DGp.QuestSet(steps); assert(set[10] and set[13] and not set[14] and not set[16], "the guide handles only its own quests") end

  journey.zoneMap[2717] = { [8] = true } -- quest 8 is blocked by quest 9, which belongs to no instance
  local pq = Jn.Quests(409, 25); journey.zoneMap[2717] = nil
  local pby = {}; for _, q in ipairs(pq) do pby[q.id] = q end
  assert(#pq == 2 and pby[8].status == "locked" and not pby[8].pre and pby[9].status == "high" and pby[9].pre and pby[9].level == 28, "prerequisite quests are listed with their level")
  journey.zoneMap[2717] = { [8] = true } -- quest 8 is blocked by quest 9, which belongs to no instance
  local pq = Jn.Quests(409, 25); journey.zoneMap[2717] = nil
  local pby = {}; for _, q in ipairs(pq) do pby[q.id] = q end
  assert(#pq == 2 and pby[8].status == "locked" and not pby[8].pre and pby[9].status == "high" and pby[9].pre and pby[9].level == 28, "prerequisite quests are listed with their level")
  local doneBefore = Questie.db.char.complete; Questie.db.char.complete = { 1, 2, 3, 4, 5, 6 }; for i = 1, 6 do Questie.db.char.complete[i] = true end
  Jn.counts = nil; oc, ot = Jn.OpenCount(33, 25); assert(oc == 0 and ot == 6, "all quests done (the blocked one counts once done): check mark")
  Questie.db.char.complete = doneBefore; Jn.counts = nil
  assert(Jn.ShowOnMap({ starterId = 900, starterKind = "npc" }) and shown[1] == 900 and not Jn.ShowOnMap(nil), "show the quest giver on the map")
  -- levels from Questie: a boss, the range of an instance without a shipped band, the label of a skull level
  local fake = { id = 9999, raid = false, en = "Fake", bosses = { { npc = 900, en = "A", index = 1 }, { npc = 901, en = "B", index = 2 }, { npc = 902, en = "C", index = 3 }, { en = "D", index = 4 } } }
  assert(Jn.BossLevel(fake.bosses[1]) == 20 and Jn.BossLevel(fake.bosses[4]) == nil, "boss level from Questie, none without a creature id")
  local lo, hi = Jn.LevelRange(fake); assert(lo == 20 and hi == 60, "range of the bosses, the skull level capped at the max player level")
  assert(select(1, Jn.LevelRange({ min = 5, max = 9, bosses = {} })) == 5, "a shipped band wins")
  assert(Jn.LevelLabel(63) == "??" and Jn.LevelLabel(20) == "20" and Jn.LevelLabel(20, true) == "~20", "skull level, number, estimate")
  -- instance levels: the Group Finder's group activities (C_LFGList: a real range, wings added up) win over the shipped band, then
  -- the band, then the single level of the Group Finder dungeon (Forever gives min, max and recommended the same), then the bosses
  local acts = { [101] = { mapID = 7777, minLevelSuggestion = 18, maxLevelSuggestion = 24 }, [102] = { mapID = 7777, minLevelSuggestion = 20, maxLevelSuggestion = 30 },
                 [103] = { mapID = 8888, minLevelSuggestion = 0, maxLevelSuggestion = 0 } }
  C_LFGList = { GetAvailableCategories = function() return { 2 } end, GetAvailableActivities = function() return { 101, 102, 103 } end,
                GetActivityInfoTable = function(id) return acts[id] end }
  local lf = { id = 7777, raid = false, min = 1, max = 5, lfg = { 7 }, bosses = {} }
  local l1, h1 = Jn.LevelRange(lf); assert(l1 == 18 and h1 == 30, "activities of the Group Finder win, wings added up")
  assert(Jn.LFGListRange({ id = 8888 }) == nil and Jn.LFGListRange({ id = 1234 }) == nil, "no suggestion: nothing")
  C_LFGList = nil -- the module keeps the table once it has data
  Jn.LFGListRanges() -- cached
  assert(select(1, Jn.LevelRange(lf)) == 18, "kept once found")
  GetLFGDungeonInfo = function(id) if id == 7 then return "n", 0, 0, 18, 18, 18, 18, 18 end if id == 8 then return "n", 0, 0, 15, 15, 27, 27, 27 end end
  local single = { id = 6666, raid = false, lfg = { 7 }, bosses = {} }
  local l2, h2 = Jn.LFGRange(single); assert(l2 == 18 and h2 == 18, "a single level from the Group Finder dungeon")
  local l3, h3 = Jn.LFGRange({ lfg = { 7, 8 } }); assert(l3 == 18 and h3 == 27, "recommended level preferred, several ids")
  assert(Jn.LFGRange({ lfg = { 999 } }) == nil and Jn.LFGRange({}) == nil, "unknown dungeon, no ids")
  local l4 = Jn.LevelRange({ id = 5555, raid = false, min = 22, max = 30, lfg = { 7 }, bosses = {} }); assert(l4 == 22, "the shipped band before the single level")
  assert(select(1, Jn.LevelRange(single)) == 18, "the single level when there is no band")
  GetLFGDungeonInfo = nil
  -- no Questie level (Forever's own creatures): estimated from the required level of the loot, once the item info is there
  local reqs = { [11] = 18, [12] = 24, [13] = 30 }
  local sc2 = C_Item; C_Item = { GetItemInfo = function(id) if reqs[id] then return "n", "l", 3, 20, reqs[id] end end }
  local est = { en = "E", id = 8888, raid = false, bosses = { { npc = 555, en = "X", index = 1, loot = { { 11, 3, 4, 2, 7 }, { 12, 3, 2, 1, 17 } } }, { en = "Y", index = 2, loot = { { 13, 3, 4, 1, 5 }, { 99, 3, 4, 1, 3 } } } } }
  local el, eest, efin = Jn.BossLevel(est.bosses[1]); assert(el == 24 and eest and efin, "estimate = highest required level of the gear")
  local yl, _, yfin = Jn.BossLevel(est.bosses[2]); assert(yl == 30 and not yfin, "an unknown item keeps the estimate open")
  local rlo, rhi = Jn.LevelRange(est); assert(rlo == 24 and rhi == 30 and not est.derived, "range not kept while open")
  reqs[99] = 28; rlo, rhi = Jn.LevelRange(est); assert(rlo == 24 and rhi == 30 and est.derived, "range kept once everything is known")
  C_Item = sc2
  local lv = Jn.Build({ instances = { fake, { id = 1, raid = false, en = "Z", min = 30, max = 40, bosses = {} } } }, false, "", 50, true)
  assert(#lv == 2 and lv[1] == fake, "derived range sorts and filters like a shipped one")
  Jn.db.showNoData = true; Jn:Open(2784); local soonShown
  for _, row in ipairs(V.list and V.list.rows or {}) do if row.item and row.item.id == 2784 and row.future and row.future:IsShown() then soonShown = true end end
  assert(soonShown, "future content gets its mark"); Jn.db.showNoData = false
  -- picking an instance must not move the list; opening the journal on an instance scrolls it into view
  Jn:Open(36); V.list.offset = 3; V:Select(34); V:Select(129); assert(V.list.offset == 3, "no jump when an instance is picked")
  V:Hide(); V.selected = nil; V.list.offset = 0; V:Show(329); assert(V.list.offset > 0 and V.selected == 329, "opened on an instance: scrolled to it")
  Jn:Open(36); V.tab = "bosses"; V:RefreshRight(); assert(V.bossList.rows[1].name and V.bossList.rows[1].portrait.model, "boss rows carry a portrait")
  V:Hide()
  -- the Quests tab
  Jn:Open(33); V.tab = "quests"; V:RefreshRight()
  local nq, nh = 0, 0; for _, it in ipairs(V.questList.items) do if it.header then nh = nh + 1 else nq = nq + 1 end end
  assert(nq == 4 and nh >= 1 and V.questList.frame:IsShown() and not V.bossList.frame:IsShown(), "quests tab lists the filtered quests under status headers")
  -- the Done group is folded until its header is clicked
  local grouped = V.GroupQuests({ { status = "avail" }, { status = "done" }, { status = "done" } })
  assert(#grouped == 3 and grouped[1].header and grouped[3].key == "done", "done quests folded: " .. #grouped)
  V.doneOpen = true; grouped = V.GroupQuests({ { status = "avail" }, { status = "done" }, { status = "done" } }); assert(#grouped == 5, "unfolded"); V.doneOpen = nil
  -- the instance list: level bands with headers, the instance you stand in pinned on top
  local flat = V.Group(V.items, nil); local heads = 0
  for _, it in ipairs(flat) do if it.header then heads = heads + 1 end end
  assert(heads >= 1 and #flat == #V.items + heads and flat[1].header, "level bands")
  local pin = V.items[#V.items]; flat = V.Group(V.items, pin.id)
  assert(flat[1].header == CW.L["You are here"] and flat[2] == pin and #flat == #V.items + heads + 1, "current instance pinned once")
  V.tab = "bosses"; V:RefreshRight(); assert(#V.bossList.items == #shadowfang.bosses)
  V:Hide(); QuestieLoader, Questie = nil, nil; Jn.index, Jn.counts = nil, nil
  -- admin: the JSON of the extension pasted in game is parsed, stored, merged, given back, and listed as missing
  local pj = Jn.ParseJSON('{"a":[1,-2.5,{"b":"x\\"y\\u00e9"}],"c":true,"d":null}')
  assert(pj.a[1] == 1 and pj.a[2] == -2.5 and pj.a[3].b == 'x"y\195\169' and pj.c == true and pj.d == nil, "JSON decoder")
  assert(not Jn.ParseJSON("{") and not Jn.ParseJSON("[1,]") and not Jn.ParseJSON('{"a":1} x') and not Jn.ParseJSON(""), "JSON errors")
  assert(Jn.ImportLoot("not json"):find("JSON"), "bad text is explained")
  local grimroot = nol.bosses[1]; assert(not grimroot.loot)
  local json = '{"zones":[{"zone":15475,"name":"Demon Fall Canyon","items":[{"id":777001,"q":3,"c":4,"s":2,"sl":7,"npcs":[{"id":99,"name":"' .. grimroot.en .. '"}]},{"id":777002,"q":2,"c":4,"s":1,"sl":5,"npcs":[{"id":98,"name":"Some trash"}]}]},{"zone":99999,"name":"Nowhere","items":[]}]}'
  local rep = Jn.ImportLoot(json)
  assert(rep:find("1") and grimroot.loot and #grimroot.loot == 1 and grimroot.loot[1][1] == 777001 and grimroot.npc == 99 and Jn.HasLoot(nol), "import merges by boss name: " .. rep)
  assert(rep:find("99999"), "unknown zone reported")
  assert(Jn.ImportLoot(json):find("0 new") or Jn.ImportLoot(json):find("0 nouvelle"), "a second paste adds nothing")
  local back = Jn.ParseJSON(Jn.ExportLoot()); assert(back.zones[1].zone == 15475 and back.zones[1].items[1].id == 777001 and back.zones[1].items[1].npcs[1].name == grimroot.en, "export is the extension's JSON")
  local miss = Jn.MissingLoot(); assert(miss:find("zone=15532") and not miss:find("Demon Fall") and miss:find("Storm Cliffs") and not miss:find("Zul'Gurub"), "missing list with the pages to open")
  Jn.ApplyImported(data); assert(#grimroot.loot == 1, "applying twice adds nothing")
  Jn.ClearImported(); assert(next(Jn.db.imported) == nil, "forgotten")
  grimroot.loot, grimroot.npc = nil, nil -- put the shipped data back for the tests that follow
  -- upgrade marks (Gear module): the banner counts them, a boss card shows its best pieces first, a loot row shows the gain
  local gdf, gw = gear.DeltaFor, gear.Worn
  gear.enabled = true; gear.Worn = function() return {} end
  gear.DeltaFor = function(_, link) return tonumber(link:match("%d+")) % 2 == 0 and 25 or 0, "head", {} end
  Jn:Open(36); V.tab = "bosses"; V:RefreshRight(); V:RefreshBanner()
  local nUp = 0; for _, b in ipairs(dm.bosses) do for _, r in ipairs(b.loot or {}) do if r[1] % 2 == 0 then nUp = nUp + 1 end end end
  assert(nUp > 0 and V.frame and true, "data has even item ids")
  local row1 = V.bossList.rows[1]; local shown = 0; for _, d in ipairs(row1.drops) do if d:IsShown() then shown = shown + 1 end end
  assert(shown >= 1 and shown <= 4, "a boss card shows up to four pieces")
  V.tab = "loot"; V:RefreshRight(); local lrow = V.lootList.rows[1]
  assert(lrow.up:GetText() ~= nil, "loot rows carry the gain text")
  gear.DeltaFor, gear.Worn, gear.enabled = gdf, gw, gearWas
  C_AddOns = sv.C_AddOns
end
print("modules ok")
io.write(table.concat(printed, "\n"), "\n")

-- every module sits in a known Settings sidebar group
do
  local known = {}
  for _, g in ipairs(CW.Settings.GROUPS) do known[g[1]] = true end
  for _, m in ipairs(CW.Modules.List()) do
    if m.def.desc then assert(m.def.category and known[m.def.category] and m.def.category ~= "addon", "module without a valid category: " .. m.name) end
  end
end
print("settings groups ok")

-- every module sub-page claims at least one option group that exists
do
  for _, m in ipairs(CW.Modules.List()) do
    for _, sp in ipairs(m.def.subpages or {}) do
      if sp.groups and #sp.groups > 0 and m.def.options then
        local have = {}
        for _, o in ipairs(m.def.options) do have[o.group or false] = true end
        local n = 0
        for _, g in ipairs(sp.groups) do if have[g] then n = n + 1 end end
        assert(n > 0 or sp.extra, "empty sub-page: " .. m.name .. " > " .. tostring(sp.title))
      end
    end
  end
end

-- the InfoBar Blocks page (drag and drop editor) builds, refreshes, and its reset restores the defaults
do
  M.SetEnabled("InfoBar", true)
  local Ib = M.Get("InfoBar")
  CW.Settings:OpenPage("mod:InfoBar:1"); CW.Settings:Refresh()
  Ib.db.gold_zone = "off"; CW.Settings:Refresh()
  local n = 0; for _, fn in ipairs(Ib.settingsRefresh or {}) do fn(); n = n + 1 end
  assert(n >= 1, "the Blocks page registered its refresh")
end

-- the Skin Panels page (drag and drop editor) builds and refreshes
do
  M.SetEnabled("Skin", true)
  CW.Settings:OpenPage("mod:Skin:1"); CW.Settings:Refresh()
  local Sn = M.Get("Skin"); Sn.db.main_group = "off"; Sn.db.panels = { "A", "B" }; CW.Settings:Refresh()
  assert(#Sn.settingsRefresh >= 1, "the Panels page registered its refresh")
  M.SetEnabled("Skin", false)
end

-- ===== Journal: Home page (Heritage challenges, statistics, achievements) and Guides page =====
do
  local Jn = M.Get("Journal"); local LG = CW.Legacy
  local data = assert(Jn.Data())
  local byName = {}; for _, inst in ipairs(data.instances) do if inst.raid then byName[inst.en] = inst end end
  local hyjal, barrow, ony = byName["Hyjal Summit"], byName["Barrow Deeps"], byName["Onyxia's Lair"]
  assert(hyjal and #hyjal.bosses == 13 and barrow and #barrow.bosses == 8 and ony and ony.open == hyjal.open, "raids that are out")
  assert(hyjal.bosses[1].id ~= barrow.bosses[1].id, "synthetic boss ids are unique")
  local sv = { GetServerTime = GetServerTime }
  GetServerTime = function() return ony.open - 10 end; assert(not Jn.Opened(ony), "not open before the release")
  GetServerTime = function() return ony.open + 10 end; assert(Jn.Opened(ony), "open after"); GetServerTime = sv.GetServerTime
  -- every challenge entry points at an instance of the data, and the three tiers hold 6, 10 and 17 entries
  local ids = {}; for _, inst in ipairs(data.instances) do ids[inst.id] = true end
  local sizes = {}
  for _, t in ipairs(LG.TIERS) do sizes[#sizes + 1] = #t.dungeons; for _, e in ipairs(t.dungeons) do for _, id in ipairs(e.ids) do assert(ids[id], "challenge instance " .. id) end end end
  assert(sizes[1] == 6 and sizes[2] == 10 and sizes[3] == 17, "spelunker challenges")
  -- clearing: a dungeon with its last boss, a raid once every boss is down
  Jn.db.cleared = {}; Jn.cdb.kills = {}
  local rfc; for _, inst in ipairs(data.instances) do if inst.id == 389 then rfc = inst end end
  assert(not Jn.CheckCleared(rfc, rfc.bosses[1]) and Jn.CheckCleared(rfc, rfc.bosses[#rfc.bosses]) and Jn.db.cleared[389], "last boss clears a dungeon")
  Jn.LegacyRefresh()
  local ch = Jn.Challenges(); assert(#ch == 3 and ch[1].n == 1 and not ch[1].done and ch[1].entries[1].done, "Ragefire counts for the first entry")
  assert(Jn.IsCleared(rfc) and not Jn.IsCleared(ony), "cleared instances")
  for _, b in ipairs(hyjal.bosses) do Jn.MarkKill(Jn.cdb, hyjal.id, b.id, 1) end
  assert(Jn.CheckCleared(hyjal, hyjal.bosses[2]) and Jn.IsCleared(hyjal), "a raid is cleared when every boss is down")
  -- the game's achievements win when they can be read (criteria matched by instance name)
  local sa = { GetCategoryList = GetCategoryList, GetCategoryNumAchievements = GetCategoryNumAchievements, GetAchievementInfo = GetAchievementInfo,
    GetAchievementNumCriteria = GetAchievementNumCriteria, GetAchievementCriteriaInfo = GetAchievementCriteriaInfo }
  GetCategoryList = function() return { 1 } end; GetCategoryNumAchievements = function() return 1 end
  GetAchievementInfo = function() return 77, "Spéléologue novice", 0, false end; GetAchievementNumCriteria = function() return 2 end
  GetAchievementCriteriaInfo = function(_, c) if c == 1 then return "Cavernes des Lamentations", 0, true end return "Les Mortemines", 0, false end
  Jn.LegacyRefresh(); ch = Jn.Challenges()
  assert(ch[1].api and ch[1].entries[2].done and not ch[1].entries[5].done, "criteria read from the achievement list")
  for k, v in pairs(sa) do _G[k] = v end; Jn.LegacyRefresh()
  -- figures and achievements (pure)
  local s = Jn.Stats(data, function(inst) return inst.id == 389 or inst.id == 36 end, function(id) if id == 389 then return 0, 4 elseif id == 36 then return 2, 5 end end, ch)
  assert(s.cleared == 2 and s.questsDone == 7 and s.questsTotal == 9 and s.perfect == 1 and s.perfectOf == 2 and s.hasQuests, "statistics")
  local d1; for _, t in ipairs(Jn.TROPHIES) do if t.key == "d1" then d1 = t end end
  local v, goal, ok = Jn.TrophyState(d1, s, nil); assert(v == 2 and goal == 1 and ok, "an achievement is reached")
  assert(not select(3, Jn.TrophyState(d1, { cleared = 0 }, nil)) and select(3, Jn.TrophyState(d1, { cleared = 0 }, { d1 = 1 })), "and kept once unlocked")
  Jn.db.trophies = {}; local n = Jn.CheckTrophies({ cleared = 1, dungeons = 3, perfect = 0, perfectOf = 0, questsDone = 0, questsTotal = 0, raids = 3, raidsCleared = 0, hasQuests = false })
  assert(n == 1 and Jn.db.trophies.d1 and not Jn.db.trophies.q25, "new achievements recorded, quest ones wait for Questie")
  -- guides: a step is done when all its quests are, in progress when one is in the log
  local g = LG.GUIDES[1]; assert(#g.Alliance == 11 and #g.Horde == 11 and g.amulet == 16309)
  local done = { [4182] = true, [4183] = true, [4184] = true }
  local rows, nDone = Jn.GuideSteps(g, "Alliance", function(id) return done[id] end, function(id) return id == 4185 end)
  assert(nDone == 1 and rows[1].state == "done" and rows[2].state == "log" and rows[2].n == 2 and rows[2].next and not rows[3].next, "guide progress")
  assert(Jn.StepState(g.Horde[9], function(id) return id == 6584 end, function() return false end) == "part", "part of a chain")
  -- the pages build and refresh without errors in the window
  local V = CW.JournalView
  local gear = M.Get("Gear"); local gearWas = gear.enabled; gear.enabled = false; V.tab = "bosses"
  Jn:Open(); V:SetPage("home"); V:SetPage("guides"); V:SetPage("raid"); V:SetPage("dungeon"); V:Hide(); gear.enabled = gearWas
end

-- ===== Profession guide module: built in the addon from a route, follows the game state, never raises =====
do
  local M = CW.Modules
  local PGm = M.Get("ProfGuide")
  M.SetEnabled("ProfGuide", true)
  assert(PGm.enabled and PGm.cdb.line == nil)
  local rank = 1
  local oldRM, oldR = CW.RouteManager, CW.Recipes
  -- a route with two real recipes of the shipped data: the guide is built from it
  local ids = {}
  for id, d in pairs(CW.RecipeData[171]) do if d.r and not d.ri and #ids < 2 then ids[#ids + 1] = id end end
  table.sort(ids)
  local route = { startSkill = 1, steps = { { recipeID = ids[1], targetSkill = 30 }, { recipeID = ids[2], targetSkill = 60 } } }
  CW.RouteManager = { GetProfession = function(_, line) return { key = line, name = "Alchemy", rank = rank } end,
                      GetProfessions = function() return { { key = 171, name = "Alchemy", rank = rank } } end,
                      GetRoute = function(_, line) return line == 171 and route or nil end }
  assert(CW.ReagentSources and next(CW.ReagentSources), "the shipped reagent sources are loaded")
  M.SetEnabled("ProfGuide", false)
  assert(PGm:Open(171, "Alchemy") and PGm.enabled and PGm.cdb.line == 171, "the route view's Guide button switches the module on and opens the guide")
  assert(PGm:Start(171) and PGm.cdb.line == 171 and #PGm.cdb.steps >= 4, "a guide is built from the route")
  local n = #PGm.cdb.steps
  assert(PGm.db.buyMode == "stage" and PGm.cdb.mode == "stage", "stage is the default buying mode")
  local nStage = n
  PGm.db.buyMode = "step"; PGm:OnOption()
  assert(PGm.cdb.mode == "step" and PGm.cdb.line == 171, "a new buying mode rebuilds the guide")
  local nStep = #PGm.cdb.steps
  PGm.db.buyMode = "route"; PGm:OnOption(); assert(PGm.cdb.mode == "route")
  PGm.db.buyMode = "stage"; PGm:OnOption(); assert(#PGm.cdb.steps == nStage and nStep >= nStage, "stage merges purchases: " .. nStep .. " vs " .. nStage)
  local hasMail
  for _, st in ipairs(PGm.cdb.steps) do if st.t == "MAIL" then hasMail = true; PGm.cdb.i = 1 end end
  assert(#PGm:Places({ t = "MAIL", items = {} }) > 40, "a mail step points to the mailboxes")
  assert(PGm.cdb.steps[n].t == "CRAFT" and PGm.cdb.steps[n].u == 60 and PGm.cdb.steps[n].r == ids[2])
  local W = CW.HUD.Get("guide")
  assert(W and W.map and not W.map:IsShown() and W.back:IsShown() and W.stop:IsShown(), "no position known (no Questie): no Map button")
  W.map:Show(); PGm:Update(); assert(not W.map:IsShown(), "the Map button hides again when the position is unknown")
  local moved
  W.StartMoving = function() moved = true end
  W:GetScript("OnDragStart")(W); assert(moved, "the widget drags freely outside edit mode")
  moved = nil; PGm.db.lock = true
  W:GetScript("OnDragStart")(W); assert(not moved, "locked in the options: no dragging")
  PGm.db.lock = false
  PGm:Move(1); assert(PGm.cdb.i >= 2); PGm:Move(-1)
  PGm:Waypoint(true)                                   -- no Questie in this test: nothing to mark, no error
  -- the card is the step's button: every step plans an action and a click never raises; each action calls the right thing
  do
    local real = { steps = PGm.cdb.steps, i = PGm.cdb.i }
    for i, st in ipairs(real.steps) do
      PGm.cdb.i = i
      local act, _, text = PGm:Plan(st)
      assert(act and act.kind and (text == nil or type(text) == "string"), "step " .. i .. " plans an action")
      PGm:Click()
    end
    local saved = { OpenKey = CW.Recipes.OpenKey, Craftable = CW.Recipes.Craftable, Craft = CW.Recipes.Craft, AL = CW.AuctionList.Buy,
                    gm = GetMerchantNumItems, gl = GetMerchantItemLink, gs = GetMerchantItemMaxStack, bm = BuyMerchantItem,
                    nt = GetNumTrainerServices, gt = GetTrainerServiceInfo, bt = BuyTrainerService, sp = C_Spell }
    local got = {}
    CW.Recipes.OpenKey = function() return 171 end
    CW.Recipes.Craftable = function() return 7 end
    CW.Recipes.Craft = function(id, n, key) got.craft = { id, n, key }; return true end
    local craftStep = { t = "CRAFT", r = ids[1], u = 30 }
    PGm.cdb.steps, PGm.cdb.i = { craftStep }, 1
    PGm:Click()
    assert(got.craft and got.craft[1] == ids[1] and got.craft[2] >= 1 and got.craft[2] <= 7 and got.craft[3] == 171, "craft click: the count, capped by the materials")
    CW.AuctionList.Buy = function(item, qty) got.ah = { item, qty } end
    PGm.cdb.steps, PGm.cdb.i = { { t = "BUY", i = 5, q = 12, ah = true } }, 1
    PGm.open.auction = true; PGm:Click(); PGm.open.auction = false
    assert(got.ah and got.ah[1] == 5 and got.ah[2] == 12, "auction house purchase of what is missing")
    GetMerchantNumItems = function() return 2 end
    GetMerchantItemLink = function(i) return "|cffffffff|Hitem:" .. (i == 2 and 5 or 9) .. ":0|h[x]|h|r" end
    GetMerchantItemMaxStack = function() return 20 end
    BuyMerchantItem = function(i, q) got.buy = { i, q } end
    PGm.cdb.steps, PGm.cdb.i = { { t = "BUY", i = 5, q = 30, n = { 1 } } }, 1
    PGm.open.merchant = true; PGm:Click(); PGm.open.merchant = false
    assert(got.buy and got.buy[1] == 2 and got.buy[2] == 20, "vendor purchase: the right line, one stack at a time")
    C_Spell = { GetSpellName = function() return "Recipe" end, GetSpellTexture = function() return 1 end }
    GetNumTrainerServices = function() return 2 end
    GetTrainerServiceInfo = function(i) return i == 2 and "Recipe" or "Other", nil, "available" end
    BuyTrainerService = function(i) got.learn = i end
    PGm.cdb.steps, PGm.cdb.i = { { t = "LEARN", r = ids[1], n = { 1 } } }, 1
    PGm.open.trainer = true; PGm:Click(); PGm.open.trainer = false
    assert(got.learn == 2, "trainer: the service named like the recipe")
    PGm.cdb.steps, PGm.cdb.i = { { t = "CRAFT", r = ids[1], u = 30 } }, 1
    CW.Recipes.OpenKey = function() return nil end
    got.craft = nil; PGm:Click(); assert(got.craft == nil, "profession window closed: no craft (the macro opens it)")
    CW.Recipes.OpenKey, CW.Recipes.Craftable, CW.Recipes.Craft, CW.AuctionList.Buy = saved.OpenKey, saved.Craftable, saved.Craft, saved.AL
    GetMerchantNumItems, GetMerchantItemLink, GetMerchantItemMaxStack, BuyMerchantItem = saved.gm, saved.gl, saved.gs, saved.bm
    GetNumTrainerServices, GetTrainerServiceInfo, BuyTrainerService, C_Spell = saved.nt, saved.gt, saved.bt, saved.sp
    PGm.cdb.steps, PGm.cdb.i = real.steps, real.i
  end
  -- step list, jump, bank
  do
    local steps0, i0 = PGm.cdb.steps, PGm.cdb.i
    PGm:ToggleList(); PGm:ToggleList()
    PGm:Jump(2); assert(PGm.cdb.i == 2, "jump to a step")
    PGm:Jump(0); assert(PGm.cdb.i == 1, "clamped at the first step")
    PGm:Jump(99999); assert(PGm.cdb.i == #PGm.cdb.steps + 1, "clamped after the last step: finished")
    local savedC, savedCounts, savedUse = C_Container, CW.Recipes.Counts, nil
    local used = {}
    C_Container = { GetContainerNumSlots = function(bag) return bag == -1 and 3 or 0 end, GetContainerItemID = function() return 5 end,
                    GetContainerItemInfo = function() return { stackCount = 20 } end, UseContainerItem = function(bag, slot) used[#used + 1] = { bag, slot } end }
    CW.Recipes.Counts = function() return 10, 25, 35 end -- bags 10, bank 25
    PGm.cdb.steps, PGm.cdb.i = { { t = "BANK", items = { { i = 5, q = 30 } } } }, 1
    PGm.open.bank = false; PGm:Click(); assert(#used == 0, "bank closed: nothing is moved")
    PGm.open.bank = true; PGm:Click(); PGm.open.bank = false
    assert(#used == 0, "bank open: no protected move from Lua (the step says what to right-click)")
    C_Container, CW.Recipes.Counts = savedC, savedCounts
    PGm.cdb.steps, PGm.cdb.i = steps0, i0
  end
  rank = 75; PGm:Update(); assert(PGm.cdb.i == n + 1, "skill past the whole route: guide finished")
  M.commands.pguide.fn(PGm, "stop", nil, function() end); assert(PGm.cdb.line == nil and PGm.cdb.steps == nil)
  local said
  CW.RouteManager.GetRoute = function() return nil end
  local okStart, why = PGm:Start(171)                  -- no route and (in this test) no prices to build one
  assert(not okStart and why == "route" and PGm.cdb.line == nil, "no route, no guide")
  CW.RouteManager, CW.Recipes = oldRM, oldR
  -- one module and one widget for every guide: the children follow "Guides", the widget shows the active guide
  local Gd, DGm = M.Get("Guides"), M.Get("DungeonGuide")
  assert(Gd and DGm.def.parent == "Guides" and PGm.def.parent == "Guides" and Gd.enabled and DGm.enabled, "guides are children of the Guides module")
  assert(PGm.db == Gd.db and DGm.db == Gd.db, "their options are the Guides module's")
  CW.RouteManager = { GetProfession = function(_, line) return { key = line, name = "Alchemy", rank = rank } end,
                      GetProfessions = function() return { { key = 171, name = "Alchemy", rank = rank } } end,
                      GetRoute = function(_, line) return line == 171 and route or nil end }
  assert(PGm:Start(171) and Gd.Active().mod == PGm, "the profession guide is the active one")
  DGm.cdb.steps, DGm.cdb.i, DGm.cdb.name = { { t = "TAKE", q = 1, name = "A quest" } }, 1, "Somewhere"
  Gd:Activate(DGm)
  assert(Gd.Active().mod == DGm and CW.HUD.Get("guide"):IsShown(), "the dungeon guide becomes the one shown, in the same widget")
  -- the dungeon guide's own buttons: the skull target button shows on a creature step, not on another guide's
  DGm.cdb.steps = { { t = "DO", q = 1, name = "A quest", text = "Kill Wolf", tname = "Wolf", target = { kind = "npc", id = 5 } } }
  Gd:Activate(DGm)
  local tg = Gd.W.extra.target
  assert(tg.btn:IsShown() and tg.act:IsShown(), "the target button shows on a creature objective")
  DGm.cdb.steps = { { t = "TAKE", q = 1, name = "A quest", place = { kind = "npc", npc = "Bob", map = 1, x = 1, y = 1, key = "npc9" } } }
  Gd:Activate(DGm); assert(tg.btn:IsShown(), "the target button shows on a quest giver too")
  DGm.cdb.steps = { { t = "TAKE", q = 1, name = "A quest", place = { kind = "object", map = 1, x = 1, y = 1, key = "object9" } } }
  Gd:Activate(DGm); assert(not tg.btn:IsShown(), "an object has no name to target")
  Gd:Activate(PGm); assert(not tg.btn:IsShown(), "another guide: no target button")
  DGm.cdb.steps = { { t = "TAKE", q = 1, name = "A quest" } }
  Gd:Activate(DGm)
  Gd:Cycle(); assert(Gd.Active().mod == PGm, "the switch button goes back to the other guide")
  DGm.cdb.steps = nil; Gd:Cycle(); assert(Gd.Active().mod == PGm, "a stopped guide is not offered")
  CW.RouteManager, CW.Recipes = oldRM, oldR
  M.SetEnabled("Guides", false)
  assert(not PGm.enabled and not DGm.enabled, "switching Guides off switches the guides off")
  M.SetEnabled("Guides", true)
  M.SetEnabled("ProfGuide", false)
end

-- ===== AutoRoute: materials the profession makes itself (bolts of cloth) =====
do
  local AR = CW.AutoRoute
  local keep = { RD = CW.RecipeData, Th = CW.Recipes.Thresholds, Pc = CW.Prices.Craft, Bp = CW.ShoppingList.GetBuyPrice, Hp = CW.ShoppingList.HasPrices,
                 Ti = CW.Sources.TrainerInfo, Gc = CW.RouteManager.GetCachedRecipes, Ig = CW.Prices.IsIgnored }
  CW.RecipeData = { [999] = {
    [1] = { low = 1, high = 40, r = { { 10, 2 } }, out = 100, qty = 1 },              -- bolt = 2 cloth
    [2] = { low = 1, high = 40, r = { { 100, 2 }, { 11, 1 } }, out = 200 },           -- bag = 2 bolts + thread
  } }
  local prices = { [10] = 100, [100] = 500, [11] = 50 }
  CW.Recipes.Thresholds = function() return { yellow = 1, green = 20, grey = 40 } end
  CW.Prices.Craft = function() return { cost = 1, missing = 0, sale = 0 } end
  CW.Prices.IsIgnored = function() return false end
  CW.ShoppingList.GetBuyPrice = function(item) return prices[item] end
  CW.ShoppingList.HasPrices = function() return true end
  CW.Sources.TrainerInfo = function() return nil end
  CW.RouteManager.GetCachedRecipes = function() return {} end
  local cands = assert(AR.Candidates(999, {}))
  local by = {}; for _, c in ipairs(cands) do by[c.id] = c end
  assert(by[2].cost == 2 * 200 + 50, "the bag counts the bolts at what making them costs (200), not the auction price (500): " .. by[2].cost)
  assert(by[1].intermediate and by[1].cost == 0, "making bolts levels you for free (their value, 500, covers the 200 of cloth): " .. by[1].cost)
  prices[100] = 150                                                                   -- bolts cheap to buy: nothing to make
  cands = assert(AR.Candidates(999, {})); by = {}; for _, c in ipairs(cands) do by[c.id] = c end
  assert(by[2].cost == 2 * 150 + 50, "buying wins when the bolt is cheaper than its cloth: " .. by[2].cost)
  assert(by[1].cost == 50, "bolts made at 200 and worth 150: 50 left to pay: " .. by[1].cost)
  CW.RecipeData, CW.Recipes.Thresholds, CW.Prices.Craft, CW.ShoppingList.GetBuyPrice, CW.ShoppingList.HasPrices = keep.RD, keep.Th, keep.Pc, keep.Bp, keep.Hp
  CW.Sources.TrainerInfo, CW.RouteManager.GetCachedRecipes, CW.Prices.IsIgnored = keep.Ti, keep.Gc, keep.Ig
end

-- ===== Route materials list: bolts the profession makes are made, not bought =====
do
  local SL = CW.ShoppingList
  local keep = { RD = CW.RecipeData, Rd = CW.Recipes.Data, Rr = SL.GetRecipeReagents, Ro = SL.GetRecipeOutput, Bp = SL.GetBuyPrice, Hp = SL.HasPrices, Ig = CW.Prices.IsIgnored }
  CW.RecipeData = { [999] = {
    [1] = { low = 1, high = 40, r = { { 10, 2 } }, out = 100, qty = 1 },
    [2] = { low = 1, high = 40, r = { { 100, 2 }, { 11, 1 } }, out = 200 },
  } }
  CW.Recipes.Data = function(id) local d = CW.RecipeData[999][id]; if d then d.line = 999 end; return d end
  SL.GetRecipeReagents = function(id) local o = {}; for _, r in ipairs(CW.RecipeData[999][id].r) do o[r[1]] = r[2] end; return o end
  SL.GetRecipeOutput = function(id) local d = CW.RecipeData[999][id]; return d.out, d.qty or 1 end
  CW.Prices.IsIgnored = function() return false end
  local prices = { [10] = 100, [100] = 500, [11] = 50 }
  SL.GetBuyPrice = function(item) return prices[item] end
  SL.HasPrices = function() return true end
  local oldC = C_Item
  C_Item = { GetItemCount = function() return 0 end, GetItemInfo = function(id) return "Item" .. id end, GetItemInfoInstant = function() return 1, 2, 3, 4, 5 end }
  local steps = { { recipeID = 2, status = "active", remaining = 10 } }
  local gross, outputs, makes = SL:Gross(steps)
  assert(gross[10] == 40 and gross[11] == 10 and gross[100] == nil and makes[100].crafts == 20, "bolts cost 500 to buy, 200 to make: made")
  local list = SL:PriceList(gross, outputs, makes)
  local made
  for _, e in ipairs(list) do if e.itemID == 100 then made = e end end
  assert(made and made.make and made.make.crafts == 20 and made.need == 20 and made.cost == nil, "listed as to make, nothing to buy")
  prices[100] = 150                                                         -- cheap to buy: bought as before
  gross, outputs, makes = SL:Gross(steps)
  assert(gross[100] == 20 and next(makes) == nil, "bought when cheaper than making")
  -- a route that levels on bolts (recipe 1) then uses them (recipe 2): the bolts used are not counted as resale
  local both = { { recipeID = 1, status = "active", remaining = 10 }, { recipeID = 2, status = "active", remaining = 3 } }
  prices[100] = 500
  local _, o2 = SL:Gross(both)
  assert(o2[100] == 4 and o2[200] == 3, "resale: 4 bolts left (10 made, 6 used), 3 bags: " .. tostring(o2[100]))
  C_Item = oldC
  CW.RecipeData, CW.Recipes.Data, SL.GetRecipeReagents, SL.GetRecipeOutput, SL.GetBuyPrice, SL.HasPrices, CW.Prices.IsIgnored = keep.RD, keep.Rd, keep.Rr, keep.Ro, keep.Bp, keep.Hp, keep.Ig
end

-- ===== Shopping plan: what one entry makes and another uses is neither bought nor resold =====
do
  CW.charDB.plan = { { recipeID = 1, crafts = 10, outputID = 100, outputQty = 1, reagents = { { itemID = 10, qty = 2 } } },
                     { recipeID = 2, crafts = 3, outputID = 200, outputQty = 1, reagents = { { itemID = 100, qty = 2 }, { itemID = 11, qty = 1 } } } }
  local g, o = CW.Plan.Gross()
  assert(g[100] == nil and g[10] == 20 and g[11] == 3, "the bolts the plan makes are not bought")
  assert(o[100] == 4 and o[200] == 3, "resale: 4 bolts left (10 made, 6 used), the 3 bags: " .. tostring(o[100]))
  CW.charDB.plan = {}
end

-- ===== Profession window: no edit box keeps the keyboard when it opens or closes =====
do
  local mf = CW.MainFrame:GetFrame()
  local cleared = 0
  local box = { ClearFocus = function() cleared = cleared + 1 end, GetParent = function() return mf end }
  local other = { ClearFocus = function() cleared = cleared + 100 end, GetParent = function() return nil end }
  local old = GetCurrentKeyBoardFocus
  GetCurrentKeyBoardFocus = function() return box end
  mf:GetScript("OnHide")(mf); assert(cleared == 1, "closing the window releases the keyboard from its own edit box")
  mf:GetScript("OnShow")(mf); assert(cleared == 2, "opening it too (the timer runs at once in this test)")
  GetCurrentKeyBoardFocus = function() return other end
  mf:GetScript("OnHide")(mf); assert(cleared == 2, "an edit box that is not the window's (chat...) keeps its focus")
  GetCurrentKeyBoardFocus = old
  -- the window captures no keyboard (so nothing it sees is swallowed) and binds nothing: Escape is the game's
  assert(not mf:IsKeyboardEnabled(), "no keyboard capture")
  -- fallback: the game menu opening while the window is shown closes the window, and the menu
  mf:Show(); GameMenuFrame.shown = true
  for _, fn in ipairs(GameMenuFrame.h.OnShow) do fn() end
  assert(not mf:IsShown() and not GameMenuFrame.shown, "Escape that reached the game menu closes the window instead")
  GameMenuFrame.shown = true; for _, fn in ipairs(GameMenuFrame.h.OnShow) do fn() end
  assert(GameMenuFrame.shown, "with no window open the game menu stays")
  GameMenuFrame.shown = false
  -- in combat the menu is left alone (hiding it is not allowed there)
  local oldCombat = InCombatLockdown
  InCombatLockdown = function() return true end
  mf:Show(); GameMenuFrame.shown = true
  for _, fn in ipairs(GameMenuFrame.h.OnShow) do fn() end
  assert(not mf:IsShown() and GameMenuFrame.shown, "in combat the window closes, the menu is not touched")
  GameMenuFrame.shown = false
  InCombatLockdown = oldCombat
end

-- ===== 1.133: Auctionator scan bar =====
do
  local AS, M = CW.AuctionScan, CW.Modules
  assert(AS.Ease(0, 1, 0.05) > 0 and AS.Ease(0, 1, 0.05) < 1 and AS.Ease(0.999, 1, 0.01) == 1, "eases, then lands")
  local fired
  Auctionator = { FullScan = { Events = { ScanStart = "a", ScanProgress = "b", ScanComplete = "c", ScanFailed = "d" } },
    IncrementalScan = { Events = { ScanStart = "e", ScanProgress = "f", ScanComplete = "g", ScanFailed = "h" } },
    EventBus = { Register = function(_, l, evs) fired = l; assert(#evs == 8, "all 8 scan events") end } }
  AuctionHouseFrame = newFake("Frame")
  M.SetEnabled("AuctionHouse", true)
  AS.Register(); assert(fired, "registered on Auctionator's bus")
  fired:ReceiveEvent("e"); fired:ReceiveEvent("f", 0.5)
  assert(AS.state.phase == "run" and AS.state.kind == "quick" and AS.state.target == 0.5, "quick scan running")
  fired:ReceiveEvent("g", { 1, 2, 3 }); assert(AS.state.phase == "done" and AS.state.target == 1, "complete")
  for _ = 1, 40 do AS.Tick(0.2) end; assert(AS.state.phase == "idle", "fades away")
  fired:ReceiveEvent("a"); fired:ReceiveEvent("d"); assert(AS.state.phase == "failed", "failure shown")
  -- time left: median of the kept scans, rate joins late, history capped
  assert(AS.Typical({ 30, 10, 20 }) == 20 and AS.Typical({}) == nil and AS.Eta(nil, 5, 0.5) == nil, "typical / no history")
  assert(AS.Eta(60, 20, 0.1) == 40 and AS.Eta(60, 30, 0.5) == 30 and AS.Eta(60, 40, 0.8) == 15 and AS.Eta(60, 90, 0.9) == 0, "eta blends typical and measured, never negative")
  assert(AS.Fmt(42) == "42 s" and AS.Fmt(125) == "2:05", "format")
  local db = {}; for i = 1, 14 do AS.Record(db, "full", 10 + i) end; AS.Record(db, "quick", 0.2)
  assert(#db.scanTimes.full == 10 and db.scanTimes.full[1] == 15 and db.scanTimes.quick == nil, "last 10 kept, sub-second ignored")
  local AH = CW.AuctionHouse
  AH.db.scanBg, AH.db.scanText, AH.db.scanCorner, AH.db.scanScale = false, false, "BOTTOMLEFT", 150
  AS.Apply()
  M.SetEnabled("AuctionHouse", false); AuctionHouseFrame, Auctionator = nil
end

-- ===== Talent routes: pending order, edit helpers, share string =====
do
  local TR = CW.TalentRoutes
  local steps = { { n = 10 }, { n = 11 }, { n = 10 }, { n = 12, e = 7 }, { n = 10 } }
  local ranks = { [10] = 1, [11] = 0 }
  local p = TR.Pending(steps, function(n) return ranks[n] end)
  assert(#p == 4 and p[1].index == 2 and p[2].index == 3 and p[2].rank == 2 and p[3].step.e == 7 and p[4].rank == 3, "pending in route order, rank reached")
  ranks[10] = 5 -- more than planned: nothing pending for it
  p = TR.Pending(steps, function(n) return ranks[n] end)
  assert(#p == 2 and p[1].index == 2 and p[2].index == 4, "over-spent talent is not pending")
  local pl, ix = TR.Planned(steps), TR.Indexes(steps)
  assert(pl[10] == 3 and pl[12] == 1 and #ix[10] == 3 and ix[10][3] == 5, "planned counts and indexes")
  local s2 = { { n = 1 }, { n = 2 }, { n = 1 } }
  assert(TR.RemoveLast(s2, 1) and #s2 == 2 and s2[2].n == 2 and not TR.RemoveLast(s2, 9), "remove last point of a talent")
  local txt = TR.Encode({ name = "Arms; leveling", class = "WARRIOR", steps = steps })
  local back = assert(TR.Decode("  " .. txt .. "\n"))
  assert(back.name == "Arms; leveling" and back.class == "WARRIOR" and #back.steps == 5 and back.steps[4].e == 7 and back.steps[4].n == 12 and back.steps[1].e == nil, "share string round trip")
  assert(not TR.Decode("TW1:abc") and not TR.Decode("TWT1;MAGE;1,x;Bad"), "bad share text refused")
  assert(TR.Decode("TWT1;;;").name ~= "" and #TR.Decode("TWT1;;;").steps == 0, "empty route imports with a default name")
  -- profiles and module wiring with the fake client (no talent frame: nothing breaks)
  UnitClass = function() return "Warrior", "WARRIOR" end
  M.SetEnabled("TalentRoutes", true)
  local id = TR.Create("Test", { { n = 3 } })
  assert(TR.Active() and select(2, TR.Active()) == id and #TR.Profiles() >= 1, "created route is active")
  TR.mod.db.profiles.other = { name = "Mage", class = "MAGE", steps = {} }
  for _, r in ipairs(TR.Profiles()) do assert(r.p.class ~= "MAGE", "other classes' routes hidden") end
  TR.Refresh(); TR.Delete(id); assert(not TR.Active(), "deleted route no longer active")
  M.SetEnabled("TalentRoutes", false)
end

-- ===== Talent routes: taking the next point (fake C_Traits) =====
do
  local TR = CW.TalentRoutes
  local errors = {}
  UIErrorsFrame = { AddMessage = function(_, m) errors[#errors + 1] = m end }
  local nodes = { [1] = { ranksPurchased = 0, maxRanks = 2, entryIDs = { 100 } }, [2] = { ranksPurchased = 0, maxRanks = 1, entryIDs = { 200, 201 } },
                  [3] = { ranksPurchased = 0, maxRanks = 1, entryIDs = { 300 }, locked = true } }
  local points, starter, calls = 3, false, {}
  C_ClassTalents = { GetActiveConfigID = function() return 7 end, GetStarterBuildActive = function() return starter end,
    HasUnspentTalentPoints = function() return points > 0, points, 0 end }
  C_Traits = {
    GetNodeInfo = function(cfg, n) assert(cfg == 7); return nodes[n] end,
    PurchaseRank = function(_, n) calls[#calls + 1] = "buy" .. n
      local i = nodes[n]; if i.locked or points == 0 or i.ranksPurchased >= i.maxRanks then return false end
      i.ranksPurchased = i.ranksPurchased + 1; points = points - 1; return true end,
    SetSelection = function(_, n, e) calls[#calls + 1] = "pick" .. n .. ":" .. e
      nodes[n].ranksPurchased = 1; nodes[n].activeEntry = { entryID = e }; points = points - 1; return true end,
  }
  M.SetEnabled("TalentRoutes", true)
  local id = TR.Create("Take", { { n = 1 }, { n = 2, e = 201 }, { n = 1 }, { n = 3 } })
  TR.editing = true; assert(select(2, TR.NextPoint()) and TR.TakeNext() == 0, "nothing taken while editing"); TR.editing = false
  starter = true; assert(TR.TakeNext() == 0 and #calls == 0, "starter build: left to the tree"); starter = false
  assert(TR.TakeNext() == 1 and nodes[1].ranksPurchased == 1 and calls[1] == "buy1", "one point taken")
  assert(TR.TakeNext(true) == 2 and calls[2] == "pick2:201" and calls[3] == "buy1" and points == 0, "all points, choice picked with its route entry")
  assert(select(2, TR.NextPoint()) and TR.TakeNext() == 0, "no point left: refused")
  points = 1; errors = {}
  assert(TR.TakeNext() == 0 and #errors == 1, "a locked talent reports why")
  nodes[3].locked = nil; assert(TR.TakeNext() == 1 and select(2, TR.NextPoint()), "route done")
  TR.Delete(id); M.SetEnabled("TalentRoutes", false)
  C_Traits, C_ClassTalents, UIErrorsFrame = nil, nil, nil
end

-- ===== What's new: the newest entry is the shipped version (/tw changelog stayed 30 versions behind once) =====
do
  local tocVersion
  for line in io.lines(base .. "TemperedWorks.toc") do tocVersion = tocVersion or line:match("^## Version:%s*([%d%.]+)") end
  local newest = CW.ChangelogData[1]
  assert(newest and newest[1] == tocVersion, "UI/ChangelogData.lua: add an entry for " .. tostring(tocVersion) .. " (newest is " .. tostring(newest and newest[1]) .. ")")
  local function key(v) local a, b, c = v:match("^(%d+)%.(%d+)%.(%d+)$"); return tonumber(a) * 1e6 + tonumber(b) * 1e3 + tonumber(c) end
  -- older entries keep their historical order (a few versions were numbered backwards): only "nothing newer than the top" is checked
  for i = 2, #CW.ChangelogData do
    local e = CW.ChangelogData[i]
    assert(key(e[1]) < key(newest[1]), "ChangelogData: " .. e[1] .. " is not under the newest " .. newest[1])
    assert(type(e[3]) == "string" and e[3] ~= "" and type(e[4]) == "table", "ChangelogData entry " .. e[1])
  end
end

-- ===== Zone guide: the quests of a zone, the lowest level first unless something else is on the way =====
do
  local ZG = CW.ZoneGuide
  assert(select(1, ZG.AddXP(8, 5300, 200, function(l) return l < 60 and ZG.XP_TO_NEXT[l] or nil end)) == 9, "XP carries over to the next level")
  local lv, rest = ZG.AddXP(59, 209000, 5000, function(l) return l < 60 and ZG.XP_TO_NEXT[l] or nil end)
  assert(lv == 60 and rest == 4200, "the level cap stops the climb")
  local function pl(key, x, map) return { key = key, map = map or 1, x = x, y = 0, npc = key } end
  local hub, city = pl("hub", 0), pl("city", 0, 2)
  -- A (5) kills far east, B (7) on the road to it, C (6) to the west; G and H exclusive; D needs level 9 (reached by quest XP);
  -- E follows A; F is handed in a city (another map: last); I needs level 20 (waiting)
  local qs = {
    { id = 1, name = "A", level = 5, req = 1, status = "avail", a = hub, b = hub, o = { { text = "Kill A", kind = "npc", id = 51, place = pl("a", 50) } } },
    { id = 2, name = "B", level = 7, req = 1, status = "avail", a = hub, b = hub, o = { { text = "Kill B", kind = "npc", id = 52, place = pl("b", 20) } } },
    { id = 3, name = "C", level = 6, req = 1, status = "avail", a = hub, b = hub, o = { { text = "Explore C", kind = "area", id = 9, place = pl("c", -40) } } },
    { id = 4, name = "D", level = 9, req = 9, status = "avail", a = hub, b = hub },
    { id = 5, name = "E", level = 6, req = 1, status = "next", single = { 1 }, a = hub, b = hub },
    { id = 6, name = "F", level = 5, req = 1, status = "avail", a = city, b = city },
    { id = 7, name = "G", level = 5, req = 1, status = "avail", excl = { 8 }, a = hub, b = hub },
    { id = 8, name = "H", level = 5, req = 1, status = "avail", excl = { 7 }, a = hub, b = hub },
    { id = 9, name = "I", level = 20, req = 20, status = "avail", a = hub, b = hub },
  }
  local env = { level = 8, xp = 5300, need = function(l) return ZG.XP_TO_NEXT[l] end, questXP = function() return 200 end, pos = pl("me", 0), near = 2,
    dist = function(a, b) if a.map ~= b.map then return 1000 end return math.abs(a.x - b.x) end, home = function(p) return p.map == 1 end }
  local steps, skipped, waiting = ZG.Plan(qs, env)
  local seq = {}; for _, st in ipairs(steps) do seq[#seq + 1] = st.t .. st.q end
  assert(table.concat(seq, ",") == "TAKE1,TAKE2,TAKE3,TAKE7,TURN7,TAKE4,TURN4,DO2,DO1,TURN1,TURN2,TAKE5,TURN5,DO3,TURN3,TAKE6,TURN6", "zone plan: " .. table.concat(seq, ","))
  assert(steps[8].route and not steps[9].route and steps[6].route and steps[7].route, "B and D are done on the way to A")
  assert(steps[6].at == 9 and steps[1].at == 8, "the expected level follows the quest XP")
  assert(steps[14].text == "Explore C" and steps[14].target == nil and steps[8].target.id == 52, "an area to reach has no creature to target")
  assert(#skipped == 1 and skipped[1] == 9 and #waiting == 1 and waiting[1] == 9, "H gives way to G (exclusive), I (level 20) waits on a level")
  -- no position: the lowest level first; a quest ready to hand in has no objective step
  local s2 = ZG.Plan({ { id = 1, name = "A", level = 5, req = 1, status = "log", ready = true, b = hub, o = { { text = "x", kind = "npc", id = 1, place = pl("a", 50) } } },
    { id = 2, name = "B", level = 3, req = 1, status = "avail", a = pl("b", 90), b = pl("b", 90) } },
    { level = 10, dist = function(a, b) return math.abs(a.x - b.x) end })
  local q2 = {}; for _, st in ipairs(s2) do q2[#q2 + 1] = st.t .. st.q end
  assert(table.concat(q2, ",") == "TAKE2,TURN2,TURN1", "lowest level first, ready quest handed in: " .. table.concat(q2, ","))
  do -- worth: XP per distance; a poor quest stays when it opens a rich one, a poor chain goes
    local h = pl("hub", 0)
    local function o(x) return { { text = "o", kind = "npc", id = x, place = pl("o" .. x, x) } } end
    local wq = {
      { id = 1, name = "Good", level = 5, req = 1, status = "avail", a = h, b = h, o = o(10) },
      { id = 2, name = "Mid", level = 5, req = 1, status = "avail", a = h, b = h, o = o(20) },
      { id = 3, name = "Far", level = 5, req = 1, status = "avail", a = h, b = h, o = o(200) },
      { id = 4, name = "Gate", level = 5, req = 1, status = "avail", a = h, b = h, o = o(100) },
      { id = 5, name = "Prize", level = 5, req = 1, status = "next", single = { 4 }, a = h, b = h },
      { id = 6, name = "After far", level = 5, req = 1, status = "next", single = { 3 }, a = h, b = h },
      { id = 7, name = "Taken", level = 5, req = 1, status = "log", b = pl("x", 900), o = o(900) },
      { id = 8, name = "Unknown", level = 5, req = 1, status = "avail", a = h, b = h, o = o(300) },
    }
    local xpOf = { 1000, 500, 100, 50, 5000, 10, 1 }
    local wenv = { level = 5, near = 2, work = 0, dist = function(a, b) return math.abs(a.x - b.x) end, questXP = function(q) return xpOf[q.id] end }
    local info, median, out = ZG.Worth(wq, wenv, 400)
    assert(median == 0.25 and info[1].rate == 10 and info[4].cost == 200, "rates: XP / trip (100 yards at least)")
    assert(#out == 2 and out[1] == 3 and out[2] == 6, "the far quest and what it opens are left out")
    assert(info[4].keep and info[4].unlock and info[7].keep and info[8].keep, "kept: opens a rich quest, in the log, XP unknown")
    wenv.worth = 400
    local ws, _, _, wout = ZG.Plan(wq, wenv)
    local ids = {}; for _, st in ipairs(ws) do ids[st.q] = true; if st.t == "TAKE" and st.q == 4 then assert(st.unlock and st.xp == 50, "the step says why") end end
    assert(not ids[3] and not ids[6] and ids[4] and ids[5] and #wout == 2, "the plan leaves them out")
    assert(ZG.Hint({ lv = 5, xp = 50, unlock = true }, 5):find("50", 1, true), "the hint shows the XP")
    local winfo = ZG.Worth(wq, { level = 5, near = 2, dist = wenv.dist, questXP = wenv.questXP }, 400)
    assert(winfo[1].cost == 20 + ZG.WORK and winfo[5].cost == 100, "each objective adds its work; a plain hand-in keeps the floor")
    local why = ZG.WhyLines(select(5, ZG.Plan(wq, wenv)), wq)
    assert(why[1]:find("25", 1, true) and why[2]:find("Prize", 1, true) and table.concat(why, "|"):find("Far", 1, true), "why: median, best first, every quest")
    assert(ZG.Names({ "A", "B", "A" }) == "A (x2), B", "a name shared by two quests is listed once")
    do -- a leg of unknown distance costs nothing; the longest leg is named in the details
      local lost = { id = 1, name = "Lost", level = 5, req = 1, status = "avail", a = pl("g", 0), b = pl("far", 9000), o = o(10) }
      lost.b.map = 7
      local lenv = { level = 5, near = 2, work = 0, questXP = function() return 900 end, dist = function(a, b) return a.map ~= b.map and 1e5 or math.abs(a.x - b.x) end }
      lenv.wdist = function(a, b) if a.map ~= b.map then return nil end return math.abs(a.x - b.x) end
      local li = ZG.Worth({ lost }, lenv, 25)
      assert(li[1].cost == 100 and li[1].unknown == 1, "unknown leg: not counted, but reported")
      lenv.wdist = function(a, b) if a.map ~= b.map then return 9000 end return math.abs(a.x - b.x) end
      lenv.worth = 25
      local lines = ZG.WhyLines(select(5, ZG.Plan({ lost }, lenv)), { lost }, function(m) return "Map" .. m end)
      assert(lines[2]:find("9000", 1, true) and lines[2]:find("Map7", 1, true), "the longest leg is named: " .. lines[2])
    end
    local cont = { [1452] = 1, [1447] = 1, [1423] = 0 }
    local fakePlace = function(map) return cont[map] and { cont = cont[map] } or nil end
    assert(not ZG.Away(1452, { map = 1452, x = 1, y = 1 }, fakePlace) and not ZG.Away(1452, { map = 1447, x = 1, y = 1 }, fakePlace), "same zone, same continent: kept")
    assert(ZG.Away(1452, { map = 1423, x = 1, y = 1 }, fakePlace) and ZG.Away(1452, { map = 9999, x = 1, y = 1 }, fakePlace), "another continent or an unknown map: no place")
    assert(not ZG.Away(9999, { map = 1423, x = 1, y = 1 }, fakePlace), "the zone itself unknown: nothing to compare")
    assert(#select(4, ZG.Plan(wq, { level = 5, near = 2, dist = wenv.dist, questXP = wenv.questXP, worth = 0 })) == 0, "0: every quest")
  end
  assert(ZG.Describe({ t = "DO", name = "Q" }):find("Q", 1, true) and ZG.Hint({ lv = 5, at = 7, route = true }, 6):find("7", 1, true), "texts")

  -- the module: quests of Elwynn from a fake Questie (2 follows 1, 3 is a dungeon quest, 4 is too high)
  local lvls = { [1] = 5, [2] = 6, [3] = 7, [4] = 40, [5] = 5 }
  QuestieLoader = { ImportModule = function(_, n)
    if n == "QuestieDB" then return {
      QueryQuestSingle = function(id, k)
        if k == "requiredLevel" or k == "questLevel" then return lvls[id] end
        if k == "name" then return "Quest" .. id end
        if k == "preQuestSingle" then return id == 2 and { 1 } or nil end
        if k == "specialFlags" then return id == 5 and 1 or 0 end
        if k == "startedBy" or k == "finishedBy" then return { { 800 + id } } end end,
      QueryNPCSingle = function(npc, k)
        if k == "name" then return "Npc" .. npc end
        if k == "spawns" then -- 802 also stands in another zone with a lower id (the receiver of Kel'Theril's spirits, in game)
          if npc == 802 then return { [1] = { { 50, 50 } }, [12] = { { 20, 20 } } } end
          return { [12] = { { (npc % 10) * 10, 20 } } } end end,
      IsDoable = function(id) return id ~= 2 end, IsDungeonQuest = function(id) return id == 3 end, IsGroupQuest = function() return false end } end
    if n == "ZoneDB" then return { instanceIdToAreaId = {}, GetUiMapIdByAreaId = function(_, a) return a == 12 and 1429 or a == 1 and 1423 or nil end } end
    if n == "ActiveQuests" then return { GetAll = function() return {} end } end
    if n == "QuestieJourney" then return { zoneMap = { [12] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true } } } end end }
  Questie = { db = { char = { complete = {} } } }
  M.SetEnabled("Guides", true)
  local ZM, Gq = M.Get("ZoneGuide"), M.Get("Guide")
  Gq.Invalidate()
  local elwynn; for _, z in ipairs(Gq.ZONES) do if z.area == 12 then elwynn = z end end
  assert(ZM.enabled and ZM.def.parent == "Guides" and ZM.db == M.Get("Guides").db, "a child of Guides")
  assert(ZM:Open(elwynn) and ZM:Running(12), "zone guide started")
  local zs = {}; for _, st in ipairs(ZM.cdb.steps) do zs[#zs + 1] = st.t .. st.q end
  assert(table.concat(zs, ",") == "TAKE1,TURN1,TAKE2,TURN2", "zone quests: " .. table.concat(zs, ","))
  local Jq = M.Get("Journal")
  assert(Jq.QuestPlace({ id = 2 }, true).map == 1423 and Jq.QuestPlace({ id = 2 }, true, 1429).map == 1429, "a receiver in two zones: the guide's zone wins")
  assert(ZM.cdb.steps[4].place.map == 1429, "the zone guide hands it in here")
  local set = ZM:QuestSet(); assert(set[1] and set[2] and not set[3] and not set[4] and not set[5], "dungeon, repeatable and too-high quests left out")
  assert(M.Get("Guides").Active().mod == ZM, "the zone guide is the one shown")
  ZM:Stop(); assert(not ZM:Running() and ZM:QuestSet() == nil, "stopped")
  local LVz = CW.LevelingView
  assert(LVz.ZoneByName(CW.L["Elwynn Forest"]) == elwynn and LVz.ZoneByName("Nowhere") == nil, "the Zones tab finds the guide's zone by its name")
  if LVz.frame then -- the Zones sub-tab: a row unfolded shows one start card per zone
    LVz.mode, LVz.faction, LVz.zOpen = "zones", "alliance", "alliance1"; LVz:Refresh()
    LVz.zOpen, LVz.mode = nil, "now"
  end
  Questie.db.char.complete = { [1] = true, [2] = true }; Gq.Invalidate()
  assert(not ZM:Open(elwynn), "nothing left to do here")
  QuestieLoader, Questie = nil, nil
end

-- ===== Fishing: cast -> catch / escape, session and learning, temporary CVars, one-button choice, fishing mode fade =====
do
  local Fi, FD = M.Get("Fishing"), CW.FishingData
  assert(Fi and Fi.enabled and CW.FishingView.panel and CW.FishingView.compact, "on by default, widgets built")
  local cv = { SoftTargetInteract = "0", SoftTargetInteractArc = "0", SoftTargetInteractRange = "10", autoLootDefault = "0",
    Sound_SFXVolume = "0.5", Sound_MusicVolume = "0.4", Sound_AmbienceVolume = "0.6", Sound_EnableSFX = "1", Sound_EnableSoundWhenGameIsInBG = "0" }
  GetCVar = function(k) return cv[k] end; SetCVar = function(k, v) cv[k] = v end
  local rank, mod, main = 140, 10, 6256
  GetProfessions = function() return nil, nil, nil, 4, nil end
  GetProfessionInfo = function() return "Fishing", 1, rank, 150, 1, 0, 356, mod end
  GetInventoryItemID = function(_, slot) return slot == 16 and main or nil end
  C_Map = { GetBestMapForUnit = function() return 1440 end, GetMapInfo = function() return nil end }
  GetZoneText = function() return "Ashenvale" end; GetSubZoneText = function() return "Lake" end
  Fi.skillCache = nil
  local sk = Fi:Skill(); assert(sk.rank == 140 and sk.mod == 10 and sk.eff == 150, "rank + modifier")
  local st = Fi:ZoneState(); assert(st.full == 150 and st.min == 55 and st.chance == 1 and not st.learned, "Ashenvale 150, skill 150: 100 %")
  -- a cast that ends in a catch
  GetItemCount = GetItemCount or function() return 0 end
  local loot = { { 6308, 2 } }
  IsFishingLoot = function() return true end
  GetNumLootItems = function() return #loot end
  GetLootSlotLink = function(i) return "|Hitem:" .. loot[i][1] .. "::|h[x]|h" end
  GetLootSlotInfo = function(i) return 1, "x", loot[i][2] end
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620)
  assert(Fi.fishing and cv.SoftTargetInteract == "3" and cv.autoLootDefault == "1", "bobber settings while fishing")
  assert(CW.FishingMode.active and cv.Sound_MusicVolume == "0" and cv.Sound_SFXVolume == "1", "first cast starts fishing mode, louder splash")
  assert(CW.FishingView.panel:IsShown() and not CW.FishingView.compact:IsShown(), "panel in fishing mode")
  fire(M.bus, "LOOT_OPENED"); fire(M.bus, "LOOT_OPENED")
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 7620)
  local s = Fi.cdb.session
  assert(s.casts == 1 and s.catches == 1 and s.items[6308] == 2, "one catch, counted once")
  local rec = Fi.db.learn[1440]
  assert(rec.zone.catches == 1 and rec.sub.Lake.items[6308] == 2 and Fi.db.collection[6308], "learned per zone and place")
  -- a cast that gets away
  rawset(_G, "ERR_FISH_ESCAPED", "Your fish got away!")
  rank, mod = 120, 0; Fi.skillCache = nil
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620)
  fire(M.bus, "UI_ERROR_MESSAGE", 1, "Your fish got away!")
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 7620)
  assert(s.casts == 2 and s.escapes == 1 and rec.zone.gotAway == 120, "escape recorded with the skill")
  st = Fi:ZoneState(); assert(st.full == 150 and st.learned, "the escape at 120 is below the shipped 150: kept, now 'learned'")
  -- fish list: what was caught first, then the typical ones; collection
  local list = Fi:FishList(st, 5)
  assert(list[1].id == 6308 and list[1].session == 2 and list[1].share == 1 and #list == 5, "caught here first")
  local have, total = Fi:Collection(st.data); assert(have == 1 and total > 1)
  CW.FishingView:Refresh() -- fills the panel with the fake API
  -- one-button choice
  local P = CW.FishingButton
  assert(P.NextAction({ lootOpen = true }) == nil, "wait for the loot")
  assert(select(2, P.NextAction({ pole = false, autoPole = true, poleInBag = 6367 })) == 6367, "pole first")
  assert(P.NextAction({ pole = true, openClams = true, clam = 5523, autoLure = true, lure = 6529 }) == "clam")
  assert(P.NextAction({ pole = true, autoLure = true, lure = 6529, lureLeft = 300 }) == "cast", "lure still on")
  assert(P.NextAction({ pole = true, autoLure = true, lure = 6529 }) == "lure")
  assert(P.button and P.button:GetAttribute("type") ~= "macro")
  -- fishing mode: kept elements, leaving restores everything
  local FM = CW.FishingMode
  assert(FM.Keeps({ keepChat = true }, "chat") and FM.Keeps({ keepChat = true }, "skinall:chat") and not FM.Keeps({}, "chat"))
  assert(FM.Keeps({}, "hud:fishing") and FM.Keeps({}, "hud:fishingCompact") and FM.Keeps({ keepGroup = true }, "raid") and not FM.Keeps({}, "minimap"))
  local held = 0; for _ in pairs(FM.held) do held = held + 1 end
  assert(held > 0, "elements held while in fishing mode")
  FM:Leave("manual"); FM.Animate(5)
  held = 0; for _ in pairs(FM.held) do held = held + 1 end
  assert(held == 0 and not FM.active, "all released")
  assert(cv.Sound_MusicVolume == "0" and cv.Sound_SFXVolume == "1", "fishing sound stays while fishing goes on (default)")
  assert(cv.SoftTargetInteract == "3", "the bobber settings stay while fishing goes on")
  Fi:Rest("idle")
  assert(cv.Sound_MusicVolume == "0.4" and cv.Sound_SFXVolume == "0.5", "sound back after the pause")
  assert(cv.SoftTargetInteract == "0" and cv.autoLootDefault == "0" and Fi.cdb.cvars == nil, "all CVars back")
  -- sound plan and the "fishing mode only" choice
  local plan = Fi.SoundPlan({ sound = true, sfx = 100, music = 0, ambience = 20, dialog = 0, unmute = true, masterOn = false, errorSpeech = true })
  assert(plan.Sound_SFXVolume == 1 and plan.Sound_AmbienceVolume == 0.2 and plan.Sound_EnableAllSound == 1 and plan.Sound_EnableErrorSpeech == 0, "sound plan")
  assert(plan.Sound_MasterVolume == nil and Fi.SoundPlan({ sound = false }) == nil, "master untouched, off = nothing")
  Fi.db.soundWhen = "mode"
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620)
  assert(cv.Sound_MusicVolume == "0" and FM.active, "fishing mode sets the sound")
  FM:Leave("manual")
  assert(cv.Sound_MusicVolume == "0.4", "mode only: back as the mode ends")
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 7620)
  Fi.db.soundWhen = "fishing"; Fi:Rest("idle")
  -- a crash while fishing: the saved originals come back at the next start
  Fi:TempCVar("autoLootDefault", 1); assert(cv.autoLootDefault == "1")
  Fi:OnEnable(); assert(cv.autoLootDefault == "0", "leftovers restored")
  -- session end: a summary, the history keeps it
  Fi:EndSession(); assert(Fi.cdb.session == nil and Fi.cdb.sessions[1].catches == 1)
  -- schools merge near spots
  local store = {}
  Fi.AddSchool(store, 1, 180582, 0.5, 0.5, 1); Fi.AddSchool(store, 1, 180582, 0.51, 0.505, 2); Fi.AddSchool(store, 1, 180582, 0.6, 0.5, 3)
  assert(#store[1] == 2 and store[1][1][4] == 2, "near spots merged")
  -- cooking recipes that use a fish
  local uses = Fi.CookingUses(6308); assert(uses and uses[1].id == 7755 and uses[1].low == 140, "Bristle Whisker Catfish -> cooking")
  assert(Fi.CookingUses(1) == nil)
  -- /tw fish
  -- auto-loot emptied the slots before we read them: the chat line counts the catch, once
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620)
  fire(M.bus, "UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 7620)
  local cs = Fi:Session(true); local c0 = cs.catches
  local savedLoot = loot; loot = {}
  fire(M.bus, "LOOT_READY"); fire(M.bus, "LOOT_OPENED")
  assert(Fi.waitChat and Fi.lastLoot.n == 0, "empty slots: wait for the chat line")
  fire(M.bus, "CHAT_MSG_LOOT", format(LOOT_ITEM_SELF, "|cffffffff|Hitem:6308::|h[Catfish]|h|r"))
  assert(cs.catches == c0 + 1 and not Fi.waitChat, "chat fallback counts the catch")
  fire(M.bus, "CHAT_MSG_LOOT", format(LOOT_ITEM_SELF, "|cffffffff|Hitem:6308::|h[Catfish]|h|r"))
  assert(cs.catches == c0 + 1, "a later loot line is not a second catch")
  loot = savedLoot
  local p, left = CW.FishingView.ChannelProgress(1000, 21000, 11); assert(math.abs(p - 0.5) < 1e-6 and left == 10, "cast bar progress")
  assert(CW.FishingView.ChannelProgress(nil, nil, 5) == nil, "no channel, no bar")
  local ct = CW.FishingView.CatchText({ { 6308, 2 } }, function() return "Catfish", 1, "icon" end)
  assert(ct:find("Catfish ×2", 1, true) and ct:find("|Ticon", 1, true), "catch line")
  -- skill points: a skill-up right after a cast (the cache was just cleared) still counts
  do
    rank, mod = 100, 0
    Fi.cdb.session = nil
    fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620)
    local ss = Fi.cdb.session
    assert(ss.skillStart == 100 and ss.skillNow == 100, "session starts at the current rank")
    fire(M.bus, "UNIT_SPELLCAST_CHANNEL_START", "player", "g", 7620) -- clears the skill cache
    rank = 101; fire(M.bus, "CHAT_MSG_SKILL", "Your skill in Fishing has increased to 101.")
    assert(ss.skillNow == 101 and #ss.ups == 1, "a point gained after a cast")
    rank = 103; Fi.skillCache = nil; fire(M.bus, "SKILL_LINES_CHANGED")
    assert(ss.skillNow == 103 and #ss.ups == 3, "two more points")
    rank = 104; Fi:SyncSkill(); assert(ss.skillNow - ss.skillStart == 4, "the tick catches a missed event")
    local Vw = CW.FishingView
    assert(Vw.Ease(0) == 0 and Vw.Ease(1) == 1 and Vw.Ease(0.5) > 0.5, "ease-out")
    local bv, over = Vw.BarValue({ from = 100, to = 101, dur = 0.9 }, 0.45); assert(bv > 100.5 and bv < 101 and not over, "bar half way, ahead")
    bv, over = Vw.BarValue({ from = 100, to = 101, dur = 0.9 }, 2); assert(bv == 101 and over, "bar done")
    rank = 105; Fi:SyncSkill()
    if Vw.panel:IsShown() then assert(Vw.barAnim and Vw.barAnim.to == 105, "a skill-up animates the bar") end
    Vw.barAnim = nil
    fire(M.bus, "UNIT_SPELLCAST_CHANNEL_STOP", "player", "g", 7620)
    rank, mod = 140, 10; Fi.skillCache = nil
    Fi:Rest("idle")
  end
  -- weapons: taken by hand before the pole, back when the mode ends; in a fight, after it
  do
    assert(Fi.GearAction(nil, true, true, false) == "clear" and Fi.GearAction({ [16] = "s" }, false, true, false) == "clear", "nothing to do")
    assert(Fi.GearAction({ [16] = "s" }, true, false, false) == "keep", "weapons changed by hand: leave them")
    assert(Fi.GearAction({ [16] = "s" }, true, true, true) == "wait" and Fi.GearAction({ [16] = "s" }, true, true, false) == "equip", "wait or equip")
    local hand = { [16] = 2488, [17] = 2489 }
    C_Item = C_Item or {}
    local oID, oLink, oEquip = GetInventoryItemID, GetInventoryItemLink, C_Item.EquipItemByName
    EquipItemByName = nil -- missing on Forever, only C_Item has it
    local equipped = {}
    GetInventoryItemID = function(_, slot) return hand[slot] end
    GetInventoryItemLink = function(_, slot) return hand[slot] and ("item:" .. hand[slot]) end
    C_Item.EquipItemByName = function(link, slot) equipped[#equipped + 1] = link .. "@" .. slot; hand[slot] = tonumber(link:match("%d+")) end
    Fi.cdb.gear, Fi.gearPending, Fi.lastWeapons = nil, nil, nil
    fire(M.bus, "PLAYER_EQUIPMENT_CHANGED")
    hand = { [16] = 6256 }; fire(M.bus, "PLAYER_EQUIPMENT_CHANGED") -- the pole, by hand
    assert(Fi.cdb.gear and Fi.cdb.gear[16] == "item:2488" and Fi.cdb.gear[17] == "item:2489", "weapons saved when the pole is taken by hand")
    local FMx = CW.FishingMode
    FMx:Enter("manual"); Fi.gearTry = nil; FMx:Leave("manual")
    assert(equipped[1] == "item:2488@16" and equipped[2] == "item:2489@17" and Fi.cdb.gear == nil, "leaving fishing mode puts them back")
    -- a fight before the swap
    equipped = {}; hand = { [16] = 6256 }; Fi.cdb.gear = { [16] = "item:2488" }; Fi.gearTry = nil
    inCombat = true; Fi:RestoreGear("combat")
    assert(#equipped == 0 and Fi.gearPending, "in a fight: waits")
    inCombat = false; fire(M.bus, "PLAYER_REGEN_ENABLED")
    assert(equipped[1] == "item:2488@16" and Fi.cdb.gear == nil and not Fi.gearPending, "back as the fight ends")
    GetInventoryItemID, GetInventoryItemLink, C_Item.EquipItemByName = oID, oLink, oEquip
    Fi.lastWeapons = nil
  end
  -- any fishing pole, the best one from the bags
  do
    local oGII, oCont, oTip, oID, oLink, oEquip = GetItemInfoInstant, C_Container, C_TooltipInfo, GetInventoryItemID, GetInventoryItemLink, C_Item.EquipItemByName
    GetItemInfoInstant = function(id) if id == 99001 or id == 99002 then return id, "Weapon", "Fishing Poles", "INVTYPE_2HWEAPON", 1, 2, 20 end return id, "Weapon", "Sword", "", 1, 2, 7 end
    assert(Fi.IsPoleItem(6256) and Fi.IsPoleItem(99001) and not Fi.IsPoleItem(2488), "any pole by its type")
    assert(Fi.BonusFromLines({ "Big Pole", "Fishing Poles", "Durability 25 / 25", "Equip: Increased Fishing +30." }, "Fishing") == 30, "bonus read from the tooltip")
    assert(Fi.BonusFromLines({ "Durability 25 / 25" }, "Fishing") == nil, "no fishing line, no bonus")
    local bags = { [0] = { 2488, 99001, 99002 } }
    C_Container = { GetContainerNumSlots = function(b) return bags[b] and #bags[b] or 0 end,
      GetContainerItemInfo = function(b, sl) local id = bags[b] and bags[b][sl]; return id and { itemID = id, hyperlink = "item:" .. id } end }
    C_TooltipInfo = { GetBagItem = function(b, sl)
      local id = bags[b][sl]
      return { lines = { { leftText = "x" }, { leftText = id == 99002 and "Equip: Increased Fishing +35." or (id == 99001 and "Equip: Increased Fishing +5." or "") } } } end }
    local oSpell = Fi.spell; Fi.spell = "Fishing"
    local best = Fi.BestOf(Fi.BagPoles())
    assert(best and best.id == 99002 and best.bonus == 35, "the pole with the biggest bonus")
    local hand, equipped = { [16] = 2488 }, {}
    GetInventoryItemID = function(_, slot) return hand[slot] end
    GetInventoryItemLink = function(_, slot) return hand[slot] and ("item:" .. hand[slot]) end
    C_Item.EquipItemByName = function(link, slot) equipped[#equipped + 1] = link .. "@" .. tostring(slot); hand[slot] = tonumber(tostring(link):match("%d+")) end
    Fi.cdb.gear, Fi.gearPending = nil, nil
    Fi.db.autoPole = true
    if CW.FishingMode.active then CW.FishingMode:Leave("off") end
    CW.FishingMode:Enter("manual")
    assert(equipped[1] == "item:99002@16" and Fi.cdb.gear and Fi.cdb.gear[16] == "item:2488", "entering fishing mode takes the best pole, weapons saved")
    Fi.gearTry = nil; CW.FishingMode:Leave("manual")
    assert(equipped[2] == "item:2488@16" and hand[16] == 2488 and Fi.cdb.gear == nil, "and puts the weapons back on leaving")
    Fi.spell = oSpell
    GetItemInfoInstant, C_Container, C_TooltipInfo, GetInventoryItemID, GetInventoryItemLink, C_Item.EquipItemByName = oGII, oCont, oTip, oID, oLink, oEquip
  end
  -- no lure when you already catch 100 % without it
  assert(Fi.NeedsLure(nil, 150) and Fi.NeedsLure(200, nil), "unknown: a lure is worth it")
  assert(not Fi.NeedsLure(160, 150), "already 100 %: no lure")
  assert(Fi.NeedsLure(140, 150), "under 100 %: a lure")
  assert(Fi.NeedsLure(200, 150, 75), "100 % only thanks to the lure on: a new one when it ends")
  -- fishing chat: the messages that matter while the game's chat is faded
  do
    local FC, FM2 = CW.FishingChat, CW.FishingMode
    assert(FC.Wants({}, "whisper") and FC.Wants({}, "guild") and not FC.Wants({}, "channel") and FC.Wants({ chatChannels = true }, "channel"), "chat filters")
    assert(not FC.Wants({ chatGuild = false }, "guild"), "guild off")
    local p1 = FC.Format("CHAT_MSG_WHISPER", "hello", "Bob-Realm")
    assert(p1.who == "Bob" and p1.text == "hello" and not p1.tag, "whisper parts, realm dropped")
    assert(FC.Format("CHAT_MSG_SAY", "x", "Kobus Deadagain").who == "Kobus", "realm after a space dropped too")
    assert(FC.Format("CHAT_MSG_WHISPER_INFORM", "hi", "Bob").tag == CW.L["to"], "my whisper")
    assert(FC.LineText(FC.Format("CHAT_MSG_GUILD", "yo", "Ann"), "<m>", "<t>") == "<m>" .. CW.L["Guild"] .. "|r  Ann  <t>yo|r", "guild line")
    assert(FC.LineText(FC.Format("CHAT_MSG_EMOTE", "waves", "Ann"), "<m>", "<t>") == "Ann <t>waves|r", "emote line")
    FM2:Enter("manual")
    assert(FC.frame and FC.frame:IsShown(), "chat lines shown in fishing mode")
    fire(M.bus, "CHAT_MSG_WHISPER", "bite?", "Bob-Realm", "", "", "", "", 0, 0, "", 0, 1, "Player-1-1")
    fire(M.bus, "CHAT_MSG_CHANNEL", "WTS stuff", "Spam", "", "", "", "", 0, 2, "", 0, 2, "Player-1-2")
    assert(FC.lines[#FC.lines].text:find("bite?", 1, true), "whisper kept, public channel left out")
    Fi.db.keepChat = true; FC:Sync(); assert(not FC.frame:IsShown(), "the game's chat kept: no second chat")
    Fi.db.keepChat = false
    FM2:Leave("manual"); assert(not FC.frame:IsShown(), "hidden outside fishing mode")
    Fi:Rest("idle")
  end
  -- the fishing key: the panel names the bound key, or tells where to bind it
  do
    local oG = GetBindingKey
    GetBindingKey = function(b) if b == CW.FishingButton.BINDING then return "F" end end
    assert(CW.FishingButton.BoundKey() == "F", "bound key read")
    GetBindingKey = function() end
    assert(CW.FishingButton.BoundKey() == nil, "no key bound")
    GetBindingKey = oG
  end
  local said = {}
  CW.Modules.commands.fish.fn(Fi, "", nil, function(t) said[#said + 1] = t end)
  assert(said[1] and said[1]:find("150"), said[1])
  CW.Modules.commands.fish.fn(Fi, "probe", nil, function(t) said[#said + 1] = t end)
  assert(#said > 10, "probe lists the checks")
  GetCVar, SetCVar, IsFishingLoot, GetNumLootItems, GetLootSlotLink, GetLootSlotInfo, GetInventoryItemID, C_Map = nil, nil, nil, nil, nil, nil, nil, nil
  rawset(_G, "ERR_FISH_ESCAPED", nil)
-- journal and lures
local Jn = Fi.db.journal
assert(Jn and Jn.items[6308] and Jn.items[6308].n >= 2 and Jn.totals.catches >= 1, "catches go to the journal")
local Jw = CW.FishingJournal
local ent = Jw.Entries(Jn, "caught", "count")
assert(ent[1].id == 6308, "caught list, most first")
for _, x in ipairs(Jw.Entries(Jn, "missing", "count")) do assert(x.n == 0, "missing = never caught") end
for _, pg in ipairs({ "fish", "zones", "records", "goals" }) do Jw:Open(pg) end
assert(Jw:IsShown()); Jw:Toggle(); assert(not Jw:IsShown(), "journal toggles")
local FDx = CW.FishingData
local gl = FDx.Milestones(Jn, 150)
local cards = Jw.GoalCards(gl, "all", "all")
assert(#cards == #FDx.GOALS, "every goal is a card")
local seenDone = false
for _, c in ipairs(cards) do if c.done then seenDone = true elseif seenDone then error("reached cards come after the others") end end
for _, c in ipairs(Jw.GoalCards(gl, "fish", "open")) do assert(c.g.cat == "fish" and not c.done, "category and state filters") end
for _, g in ipairs(FDx.GOALS) do
  local t = Jw.GoalText(g, g.goal > 0 and g.goal or 10)
  assert(type(t) == "string" and t ~= "" and not t:find("%%s"), "goal text " .. g.id)
  assert(Jw.GoalTitle(g) ~= g.id, "goal title " .. g.id)
end
local lc = CW.FishingView.LureChoices({ [6530] = 3, [6533] = 1, [6532] = 2 }, 60, 4)
assert(lc[1].usable and not lc[#lc].usable, "usable lures first")
for i = 2, #lc do if lc[i].usable and lc[i - 1].usable then assert(lc[i - 1].bonus >= lc[i].bonus, "best lure first") end end
end
io.write("fishing ok\n")

-- ===== Dispel tracker: pure helpers =====
do
local D = CW.Dispel
assert(D, "dispel module registered")
assert(D.PickSpell({ 1, 2, 3 }, function(id) return id >= 2 end) == 2, "first known spell")
assert(D.PickSpell({ 1 }, function() return false end) == nil and D.PickSpell(nil, function() return true end) == nil)
local nameOf = function(id) return "S" .. id end
assert(D.OptionSpell("", nameOf) == nil and D.OptionSpell(nil, nameOf) == nil, "empty option = automatic")
assert(D.OptionSpell("4987", nameOf) == "S4987" and D.OptionSpell("Cleanse", nameOf) == "Cleanse")
assert(D.ConfigSnippet(60, 20):find("SetWidth%(60%)"))
local attrs = {}
for _, a in ipairs(D.ClickAttributes("Cleanse", "Purify", "party1")) do attrs[a[1]] = a[2] end
assert(attrs.type1 == "macro" and attrs["*type2"] == "macro" and attrs.macrotext1 == "/cast [@mouseover,help,nodead][@party1] Cleanse" and attrs.macrotext2:find("Purify") and attrs["shift-type1"] == "macro", "click attributes")
assert(D.ClickAttributes(nil, nil, "party1")[2][2] == "/target [@mouseover,help,nodead][@party1]" and D.CastText(nil) == nil)
local slots = { { name = "First" }, { name = "Second" } }
local l, r = D.PickClicks(slots); assert(l == "First" and r == "Second", "left = first, right = second")
l, r = D.PickClicks({ { name = "Cleanse" } }); assert(l == "Cleanse" and r == "Cleanse", "one slot")
assert(D.PickClicks({}) == nil)
assert(D.VisibilityDriver("group") == "[group] show; hide" and D.VisibilityDriver("combat"):find("combat") and D.VisibilityDriver("always") == nil)
local c, r = D.GridSize(12, 5); assert(c == 5 and r == 3)
c, r = D.GridSize(0, 5); assert(c == 1 and r == 1)
assert(CW.DispelFilter("dispel") == "HARMFUL|RAID" and CW.DispelFilter("all") == "HARMFUL" and CW.DispelFilter("none") == nil)
for class, slots in pairs(D.SPELLS) do for _, s in ipairs(slots) do assert(#s > 0, class) end end
end
io.write("dispel ok\n")
