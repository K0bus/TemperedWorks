local ADDON_NAME, CW = ...
local L = CW.L

-- ProfGuide: turns a profession route (yours, or the cheapest one AutoRoute finds) into a step-by-step guide, computed here from
-- the shipped source data (never by the Data Hub), and plays it as a HUD widget: the current step, a waypoint to the nearest NPC
-- (Questie), and back / skip / stop. A step is done by itself when the game says so: recipe known, items in the bags, profession
-- skill reached. The guide and its progress are saved per character.
local Theme = CW.Theme
local PG = CW.ProfGuide
local format, ipairs = string.format, ipairs
local NEAR = 2 -- percent of the map: an NPC this close counts as "next to you" (not measured)

local M = CW.Modules.Register("ProfGuide", {
    category = "advisor", order = 4,
    title = L["Profession guide"],
    desc = L["Step-by-step profession levelling guide, built from your route: what to learn, buy, gather and craft, with a waypoint to the nearest NPC."],
    icon = "list",
    defaults = { waypoint = true, lock = false, buyMode = "stage" },
    charDefaults = { line = nil, i = 1, steps = nil, onWay = {} },
    options = {
        { key = "lock", basic = true, group = L["Profession guide"], type = "check", label = L["Lock the widget in place"], hint = L["Stops dragging the guide widget. It can still be moved in layout edit mode."] },
        { key = "buyMode", basic = true, group = L["Profession guide"], type = "choice", label = L["Buying mode"],
          hint = L["How the guide groups what you buy: by recipe step, by stage (the skills between two profession ranks) or for the whole route in one go. Changing it rebuilds the guide."],
          choices = { { "step", L["Each recipe step"] }, { "stage", L["Each stage (between two ranks)"] }, { "route", L["The whole route"] } } },
        { key = "waypoint", group = L["Profession guide"], type = "check", label = L["Set a waypoint for each step"], hint = L["Marks the nearest NPC of the step on the map (needs Questie for NPC positions)."] },
    },
})
CW.ProfGuideModule = M

local box
local WIDTH = 280

--- What the game knows, in the shape PG.StepDone wants.
local function context()
    return {
        skill = function(line)
            local p = CW.RouteManager and CW.RouteManager:GetProfession(line)
            return p and p.rank or 0
        end,
        cap = function(line)
            local p = CW.RouteManager and CW.RouteManager:GetProfession(line)
            return p and p.max or 0
        end,
        knows = function(recipe)
            local ok, known = pcall(function()
                if CW.Spells and CW.Spells.Known and CW.Spells.Known(recipe) then return true end
                local info = C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipe)
                return info and info.learned and true or false
            end)
            return ok and known or false
        end,
        bags = function(item) -- what the bags really hold: not the bank, nothing on its way
            local ok, n = pcall(function() return (CW.Recipes.Counts(item)) end)
            return ok and n or 0
        end,
        onWay = function(item) -- bought at the auction house and not out of the mailbox yet
            if not (M.cdb and type(M.cdb.onWay) == "table") then return 0 end
            return PG.OnWay(M.cdb.onWay, item, time and time() or 0, function(i)
                local ok, n = pcall(function() return CW.ShoppingList.GetTotalCount(i) end)
                return ok and n or 0
            end)
        end,
        count = function(item) -- (a missing game API must not break the guide: count 0); what is on its way by mail counts
            local function held(i)
                local ok, n = pcall(function() return CW.ShoppingList.GetTotalCount(i) end)
                return ok and n or 0
            end
            local credit = 0
            if M.cdb and type(M.cdb.onWay) == "table" then credit = PG.OnWay(M.cdb.onWay, item, time and time() or 0, held) end
            return held(item) + credit
        end,
    }
end

local names = {
    recipe = function(id) return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or nil end,
    item = function(id) return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or nil end,
    bags = function(id) local ok, n = pcall(function() return (CW.Recipes.Counts(id)) end); return ok and n or 0 end,
    bank = function(id) local ok, n = pcall(function() return select(2, CW.Recipes.Counts(id)) end); return ok and n or 0 end,
}

function M:Steps() return self.cdb.line and self.cdb.steps or nil end

--- Where a recipe is learned: trainers' NPC ids, or the recipe item and the vendors that sell it.
local function learnSource(id)
    local S = CW.Sources
    local d = CW.Recipes.Data(id)
    local ids, seen, best = {}, {}, nil
    local function add(npc) if npc and not seen[npc] and #ids < 60 then seen[npc] = true; ids[#ids + 1] = npc end end
    local item = d and d.ri and d.ri[1]
    for _, e in ipairs(S.For(id)) do
        if (item and e.kind == "vendor") or (not item and e.kind == "trainer") then
            add(e.id)
            local v = S.Verification(e)
            local c = v == "verified" and PG.CONF.verified or v == "unconfirmed" and PG.CONF.unconfirmed or PG.CONF.shipped
            if not best or c > best then best = c end
        end
    end
    if not item then
        local t = S.TrainerInfo(id)
        for _, npc in ipairs(t and t.npcs or {}) do add(npc) end
        if t and not best then best = PG.CONF.shipped end
    end
    if #ids == 0 then -- nobody to buy it from or learn it at: a quest may give the recipe (or the recipe item)
        for _, e in ipairs(S.For(id)) do
            if e.kind == "quest" then
                local v = S.Verification(e)
                return { kind = "quest", item = item, qn = e.npc, c = v == "verified" and PG.CONF.verified or PG.CONF.unconfirmed }
            end
        end
    end
    return { kind = item and "item" or "trainer", item = item, n = ids, c = best or PG.CONF.unknown }
end

--- Where a reagent comes from. No gathering: what no vendor sells is bought at the auction house, and what a vendor sells is bought
--- there too when the auction house is at least 10 % cheaper (prices from Auctionator, vendor price from Data/ReagentSources.lua).
PG.VENDOR_EDGE = 0.9
local function reagentSource(item)
    local rs = CW.ReagentSources and CW.ReagentSources[item]
    if rs and rs.v and #rs.v > 0 then
        local SL = CW.ShoppingList
        local ah = SL and SL.HasPrices() and SL.GetAHPrice(item)
        if not (ah and rs.p and ah <= rs.p * PG.VENDOR_EDGE) then return { kind = "BUY", n = rs.v, c = PG.CONF.unconfirmed } end
    end
    return { kind = "BUY", ah = true, c = PG.CONF.verified } -- nothing to confirm: the auction house is where it is bought
end

--- The profession's route as { startSkill, steps = { { id, to } } }: the player's own, else the cheapest AutoRoute finds.
function M:RouteFor(line)
    local r = CW.RouteManager and CW.RouteManager:GetRoute(line)
    if r and r.steps and #r.steps > 0 then
        local out = { startSkill = r.startSkill or 1, steps = {} }
        for _, st in ipairs(r.steps) do out.steps[#out.steps + 1] = { id = st.recipeID, to = st.targetSkill } end
        return out
    end
    local ok, an = pcall(CW.AutoRoute.Analyze, line)
    if not (ok and an) then return nil end
    local t, i = an.trainer, an.items
    local res = (t and (not i or t.total <= i.total)) and t or i
    if not res then return nil end
    local out = { startSkill = 1, steps = {} }
    for _, st in ipairs(res.steps) do out.steps[#out.steps + 1] = { id = st.id, to = st.to } end
    return out
end

--- The profession makes `item` itself and that is the better way: its maker (SelfCraft), usable at `skill`, and either cheaper
--- than buying (prices known) or, with no price data, not sold by a vendor.
local function makerFor(line)
    local recs = CW.RecipeData and CW.RecipeData[line] or {}
    local makers = CW.SelfCraft.Makers(recs, CW.AutoRoute and CW.AutoRoute.COOLDOWN)
    local SL, P = CW.ShoppingList, CW.Prices
    local priced = SL and SL.HasPrices()
    local ctx = priced and { recs = recs, makers = makers, price = SL.GetBuyPrice, ignored = P.IsIgnored } or nil
    return function(item, skill)
        local mk = makers[item]
        if not mk then return nil end
        local d, th = recs[mk.id], CW.Recipes.Thresholds(mk.id)
        if not th then return nil end
        local from = CW.AutoRoute.TrainerFrom(mk.id, d, th, 0.5, true)
        if from > skill then return nil end -- not usable yet: buy it
        if ctx then
            local sub = CW.SelfCraft.CraftCost(mk.id, ctx)
            local buy = SL.GetBuyPrice(item)
            if sub.missing > 0 or (buy and sub.cost / mk.qty >= buy) then return nil end
            return mk
        end
        local rs = CW.ReagentSources and CW.ReagentSources[item]
        if rs and rs.v then return nil end -- a vendor sells it
        return mk
    end
end

function M:Env(line)
    local rk = CW.TrainerData and CW.TrainerData.ranks and CW.TrainerData.ranks[line]
    return {
        ranks = function()
            local out = {}
            for k, r in pairs(rk or {}) do out[k] = { fee = r[1], skill = r[2], level = r[3] } end
            return next(out) and out or nil
        end,
        cap = function()
            local p = CW.RouteManager and CW.RouteManager:GetProfession(line)
            return p and p.max and p.max > 0 and p.max or 75
        end,
        maker = makerFor(line),
        thresholds = function(id) return CW.Recipes.Thresholds(id) end,
        chance = function(x, th) return CW.Calculator.GetSkillUpChance(x, th) end,
        recipe = function(id) return CW.Recipes.Data(id) end,
        known = context().knows,
        learn = learnSource, reagent = reagentSource,
    }
end

--- Re-read the game state and move to the first step that is not done yet.
function M:Update()
    local steps = self:Steps()
    if steps then
        local i = PG.Resume(steps, self.cdb.i, context(), self.cdb.line)
        if i ~= self.cdb.i then
            self.cdb.i = i
            if self.db.waypoint then self:Waypoint(true) end
        end
    end
    self:Refresh()
end

--- The places an NPC step can send you to: for a vendor purchase, every vendor Questie knows for the item (the shipped list is short), else
--- the step's NPCs (trainers, or the shipped vendors) located through Questie.
function M:Places(step)
    if step.t == "MAIL" then return CW.Sources.Mailboxes and CW.Sources.Mailboxes() or {} end
    if step.t == "BUY" and not step.ah and step.i and CW.Sources.Vendors then
        local all = CW.Sources.Vendors(step.i)
        if all and #all > 0 then return all end
    end
    local places = {}
    for _, id in ipairs(PG.Targets(step, CW.TrainerData and CW.TrainerData.groups)) do
        local p = CW.Sources.NpcPlace(id)
        if p and p.map and p.x then places[#places + 1] = p end
    end
    return places
end

--- The nearest NPC of the current step whose position is known (Questie), or nil: what the Map button marks. Nearest in yards on the
--- world map; with Shortest Path Forever the quickest to reach among the nearest few (boats, flight paths, portals).
function M:CurrentPlace()
    local steps = self:Steps()
    local step = steps and steps[self.cdb.i]
    if not step or not (CW.Sources and CW.Sources.NpcPlace) then return nil end
    -- a few seconds of memory: Refresh runs on many events and this measures up to hundreds of vendors
    local now = GetTime and GetTime() or 0
    local memo = self.placeMemo
    if memo and memo.steps == steps and memo.i == self.cdb.i and now - memo.t < 5 then return memo.v or nil end
    local places = self:Places(step)
    local v
    if #places > 0 then
        local map, x, y = CW.Sources.Position()
        local pos = map and { map = map, x = x, y = y } or nil
        local dist = CW.Sources.Distances and CW.Sources.Distances(places)
        local fast = CW.Travel and CW.Travel.Pick(places, pos, dist)
        v = fast and fast.place or PG.Closest(places, dist, pos)
    end
    self.placeMemo = { steps = steps, i = self.cdb.i, t = now, v = v or false }
    return v
end

--- Waypoint to the nearest NPC of the current step. `quiet`: no chat message when there is nothing to mark.
function M:Waypoint(quiet)
    local npc = self:CurrentPlace()
    if npc and CW.Sources.SetWaypoint(npc) then return true end
    local steps = self:Steps()
    local step = steps and steps[self.cdb.i]
    if step and step.ah then
        if not quiet then print("|cffd4af37TemperedWorks:|r " .. L["This one is bought at the auction house."]) end
        return false
    end
    if not quiet then print("|cffd4af37TemperedWorks:|r " .. L["No NPC position known for this step (Questie is needed)."]) end
    return false
end

--- Build the guide of profession `line` from its route and start it. Returns true, or false and why ("route" | "empty").
function M:Start(line)
    local route = self:RouteFor(line)
    if not route then return false, "route" end
    local mode = self.db.buyMode or "stage"
    local steps = PG.Group(PG.Build(route, self:Env(line)), mode)
    if #steps == 0 then return false, "empty" end
    self.cdb.line, self.cdb.i, self.cdb.steps, self.cdb.mode = line, 1, steps, mode
    self:Update()
    return true
end

--- Build the guide of profession `line` from its route and show it (what the route view's Guide button does): switches the module
--- on when needed, tells why when there is nothing to build. `name`: the profession's name, for the message.
function M:Open(line, name)
    if not self.enabled then CW.Modules.SetEnabled("ProfGuide", true) end
    local ok, why = self:Start(line)
    local say = function(t) print("|cffd4af37TemperedWorks:|r " .. t) end
    if not ok then
        say(why == "route" and L["No route for this profession and no prices to build one: create a route first (route tab) or install Auctionator."]
            or L["The route has nothing left to do."])
        return false
    end
    if box then box:Show() end
    if name then say(format(L["Guide started: %s."], name)) end
    return true
end

function M:Stop() self.cdb.line, self.cdb.i, self.cdb.steps = nil, 1, nil; self:Refresh() end

function M:Move(delta)
    local steps = self:Steps()
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, (self.cdb.i or 1) + delta))
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

----------------------------------------------------------------------
-- Click on the card (the card is the step's button)
----------------------------------------------------------------------
local function say(text) print("|cffd4af37TemperedWorks:|r " .. text) end

--- Which windows are open: set by the game's events below (the auction house, a vendor, a trainer).
M.open = { auction = false, merchant = false, trainer = false, mail = false, bank = false }

--- The icon of what a step targets: its item, else its recipe, else (a profession rank) the profession's own icon.
function M.StepTexture(step, line)
    local item = step.i or (step.items and step.items[1] and step.items[1].i)
    if item and C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(item) end
    if step.r and CW.Recipes and CW.Recipes.Output and C_Item and C_Item.GetItemIconByID then -- what the recipe makes (the vest), not the spell's own icon
        local ok, out = pcall(CW.Recipes.Output, step.r)
        local icon = ok and out and C_Item.GetItemIconByID(out)
        if icon then return icon end
    end
    if step.r and C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(step.r) end
    if step.t == "RANK" then
        local p = CW.RouteManager and CW.RouteManager:GetProfession(line)
        return p and p.icon
    end
end

function M:Context()
    local c = context()
    local open = CW.Recipes and CW.Recipes.OpenKey and CW.Recipes.OpenKey()
    return { auction = self.open.auction, merchant = self.open.merchant, trainer = self.open.trainer, mail = self.open.mail, bank = self.open.bank,
             profession = open ~= nil and open == self.cdb.line, has = function(item) return (c.count(item) or 0) > 0 end }
end

--- How many of the step's item are still missing from the bags.
function M:Missing(step)
    local have = context().count(step.i) or 0
    return math.max(0, (step.b or step.q or 0) - have), have
end

--- How many crafts a CRAFT step still asks (until its skill, from the current one) or a MAKE step (what is to make).
function M:CraftCount(step)
    if step.t == "MAKE" then return step.b or 1 end
    local env = self:Env(self.cdb.line)
    local th = env.thresholds(step.r)
    local from = context().skill(self.cdb.line)
    local n = 0
    for x = from, (step.u or from) - 1 do
        local p = th and env.chance(x, th)
        n = n + ((p and p > 0) and 1 / p or 1)
    end
    return math.max(1, math.ceil(n))
end

--- The action of the current step, the macro its click must run (secure: out of combat only) and the tooltip text.
--- Macros: casting the profession opens its window; targeting the NPC of a step when it is close (the star of Crafter's Journal's banner).
function M:Plan(step)
    local act = PG.Action(step, self:Context())
    local macro, text
    local k = act.kind
    if k == "craft" then
        text = format(L["Click: craft %d x %s"], step.t == "MAKE" and math.min(self:CraftCount(step), CW.Recipes.Craftable(step.r)) or self:CraftCount(step), names.recipe(step.r) or format(L["recipe %d"], step.r))
    elseif k == "open" then
        local p = CW.RouteManager and CW.RouteManager:GetProfession(self.cdb.line)
        if p then macro = "/cast " .. (p.openSpell or p.name) end
        text = L["Click: open the profession window"]
    elseif k == "auction" then text = format(L["Click: buy %d at the auction house"], (self:Missing(step)))
    elseif k == "ah-closed" then text = L["Open the auction house, then click here to buy it."]
    elseif k == "merchant" then text = L["Click: buy it from this vendor"]
    elseif k == "trainer" then text = L["Click: learn it from this trainer"]
    elseif k == "use" then
        if self.open.merchant then text = L["Close the vendor window, then click to learn the recipe."]
        elseif step.i then macro = "/use item:" .. step.i; text = L["Click: use the recipe item to learn it"] end
    elseif k == "mail" then text = L["Take the items from your mail (Open All, or click each attachment)."]
    elseif k == "bank" then text = L["Take the items out of the bank (right-click them)."]
    elseif k == "bank-closed" then text = L["Open your bank (talk to a banker), then click here to take the items out."]
    elseif k == "go" then
        local npc = self:CurrentPlace()
        local map, x, y = CW.Sources.Position()
        if npc and npc.kind == "mailbox" then
            text = L["Click: mark the nearest mailbox on the map"]
        elseif npc and npc.npc and map == npc.map and x and math.abs(npc.x - x) + math.abs(npc.y - y) <= NEAR then
            macro = "/targetexact " .. npc.npc
            text = format(L["Click: target %s, then interact with it"], npc.npc)
        else
            text = L["Click: mark the way on the map"]
        end
    end
    return act, macro, text
end

--- Put the step's macro on the card's secure button (not in combat: it is retried when combat ends).
function M:ApplyAction(step)
    if not (box and box.act) then return end
    local _, macro, text = self:Plan(step)
    self.actionText = text
    box.act:EnableMouse(not CW.HUD.editing)
    if InCombatLockdown and InCombatLockdown() then self.pendingAction = true; return end
    self.pendingAction = nil
    box.act:SetAttribute("type", macro and "macro" or nil)
    box.act:SetAttribute("macrotext", macro)
end

--- A purchase at the auction house went through (called by the Shopping list tab): it counts until it comes out of the mailbox.
function M:OnPurchased(item, n)
    if not (self.cdb and item and n and n > 0) then return end
    self.cdb.onWay = self.cdb.onWay or {}
    local ok, held = pcall(function() return CW.ShoppingList.GetTotalCount(item) end)
    table.insert(self.cdb.onWay, { item = item, n = n, base = ok and held or 0, t = time and time() or 0 })
    if self.enabled then self:Update() end
end

--- Is something bought at the auction house still in the mail? (what arrived or expired is dropped first: what is left has credit)
function M:MailWaiting()
    local list = self.cdb and self.cdb.onWay
    if type(list) ~= "table" then return false end
    PG.OnWay(list, nil, time and time() or 0, function(i)
        local ok, n = pcall(function() return CW.ShoppingList.GetTotalCount(i) end)
        return ok and n or 0
    end)
    return #list > 0
end

local function doCraft(self, step)
    local n = self:CraftCount(step)
    local can = CW.Recipes.Craftable(step.r)
    if can <= 0 then
        say(self:MailWaiting() and L["Your purchases are in the mail: collect them first."] or L["You do not have the materials: buy them first."])
        return
    end
    local ok = CW.Recipes.Craft(step.r, math.min(n, can), self.cdb.line)
    if not ok then say(L["Open the profession window first."]) end
end

local function doMerchant(self, step)
    local need, have = self:Missing(step)
    if need <= 0 then say(L["You already have enough."]); return end
    for i = 1, GetMerchantNumItems() do
        local link = GetMerchantItemLink(i)
        if link and tonumber(link:match("item:(%d+)")) == step.i then
            local stack = GetMerchantItemMaxStack and GetMerchantItemMaxStack(i) or 0
            local qty = math.min(need, stack > 0 and stack or need)
            local ok = pcall(BuyMerchantItem, i, qty)
            if ok then
                if qty < need then say(format(L["Bought %d, %d to go: click again."], qty, need - qty)) end
            else
                say(L["The purchase failed."])
            end
            return
        end
    end
    say(L["This vendor does not sell it."])
end

local function doTrainer(self, step)
    if step.t == "RANK" then say(L["Learn the next rank in the trainer window."]); return end
    local name = names.recipe(step.r)
    for i = 1, GetNumTrainerServices() do
        local n, _, category = GetTrainerServiceInfo(i)
        if n and n == name and category == "available" then
            local ok = pcall(BuyTrainerService, i)
            if not ok then say(L["The purchase failed."]) end
            return
        end
    end
    say(L["This trainer has nothing to teach for this step (or it is not available yet)."])
end

-- Using an item from Lua (C_Container.UseContainerItem) is protected in the client (ADDON_ACTION_FORBIDDEN): the click only runs the
-- secure macro Plan gives. Here: say why nothing happened when it cannot (a vendor window open would SELL the recipe item).
local function doUse(self, step)
    if self.open.merchant then say(L["Close the vendor window first: using the recipe now would sell it."]) end
end

--- Moving items out of the bank needs UseContainerItem, which is protected: the step says what to right-click.
local function doBank(self, step)
    local take = PG.BankPlan(step, names.bags, names.bank)
    if #take == 0 then say(L["Nothing to take out of the bank for this step."]); return end
    local parts = {}
    for _, t in ipairs(take) do parts[#parts + 1] = format("%d x %s", t.n, names.item(t.i) or format(L["item %d"], t.i)) end
    say(format(L["Right-click in your bank: %s."], table.concat(parts, ", ")))
end

--- The click that opens the profession (secure macro) also arms the craft: once the game shows the window, the guide crafts by
--- itself and our window stays hidden (Takeover.quiet). Gives up after PENDING_SECS (the window never came, or no materials).
local PENDING_SECS = 8
local function stopPending(self)
    self.pending = nil
    if CW.Takeover then CW.Takeover.quiet = false end
end
local function tryPending(self)
    local p = self.pending
    if not p then return end
    if GetTime() - p.at > PENDING_SECS then stopPending(self); return end
    if not (CW.Recipes.OpenKey and CW.Recipes.OpenKey() == self.cdb.line) then return end
    local can = CW.Recipes.Craftable(p.step.r)
    if can <= 0 then return end -- data may not be ready yet: the next list update tries again
    local ok = CW.Recipes.Craft(p.step.r, math.min(self:CraftCount(p.step), can), self.cdb.line)
    if ok then
        stopPending(self)
    elseif GetTime() - p.at > 2 then
        stopPending(self)
        say(L["Click the card again to craft."])
    end
end

--- Click on the card: what the current step asks, from what is open (see PG.Action).
function M:Click()
    local steps = self:Steps()
    local step = steps and steps[self.cdb.i]
    if not step then return end
    local act = PG.Action(step, self:Context())
    local k = act.kind
    if k == "craft" then doCraft(self, step)
    elseif k == "open" and (step.t == "CRAFT" or step.t == "MAKE") and CW.Takeover then
        self.pending = { step = step, at = GetTime() }
        CW.Takeover.quiet = true
        C_Timer.After(PENDING_SECS + 0.5, function() if self.pending and GetTime() - self.pending.at > PENDING_SECS then stopPending(self) end end)
    elseif k == "auction" then
        local need = self:Missing(step)
        if need <= 0 then say(L["You already have enough."])
        elseif CW.AuctionList and CW.AuctionList.Buy then pcall(CW.AuctionList.Buy, step.i, need) end
    elseif k == "ah-closed" then say(L["Open the auction house to buy this."])
    elseif k == "merchant" then doMerchant(self, step)
    elseif k == "trainer" then doTrainer(self, step)
    elseif k == "use" then doUse(self, step)
    elseif k == "mail" then say(L["Take the items from your mail (Open All, or click each attachment)."])
    elseif k == "bank" then doBank(self, step)
    elseif k == "bank-closed" then say(L["Open your bank (talk to a banker) first."])
    elseif k == "go" then self:Waypoint()
    end
    C_Timer.After(0.3, function() if self.enabled then self:Update() end end) -- the click may have finished the step
end

M:On("AUCTION_HOUSE_SHOW", function(self) self.open.auction = true; self:Refresh() end)
M:On("AUCTION_HOUSE_CLOSED", function(self) self.open.auction = false; self:Refresh() end)
M:On("MERCHANT_SHOW", function(self) self.open.merchant = true; self:Refresh() end)
M:On("MERCHANT_CLOSED", function(self) self.open.merchant = false; self:Refresh() end)
M:On("BANKFRAME_OPENED", function(self) self.open.bank = true; self:Refresh() end)
M:On("BANKFRAME_CLOSED", function(self) self.open.bank = false; self:Refresh() end)
M:On("MAIL_SHOW", function(self) self.open.mail = true; self:Refresh() end)
M:On("MAIL_CLOSED", function(self) self.open.mail = false; self:Refresh() end)
M:On("TRAINER_SHOW", function(self) self.open.trainer = true; self:Refresh() end)
M:On("TRAINER_CLOSED", function(self) self.open.trainer = false; self:Refresh() end)
M:On("PLAYER_REGEN_ENABLED", function(self) if self.pendingAction then self:Refresh() end end)
M:On("TRADE_SKILL_SHOW", function(self) self:Refresh(); tryPending(self) end)
M:On("TRADE_SKILL_LIST_UPDATE", function(self) tryPending(self) end)
M:On("TRADE_SKILL_CLOSE", function(self) self:Refresh() end)

----------------------------------------------------------------------
-- Step list: every step of the guide, with the current one lit; a click jumps to it
----------------------------------------------------------------------
local listFrame

--- Jump to step `i` (the guide is a plan: you may skip ahead or go back).
function M:Jump(i)
    local steps = self:Steps()
    if not steps then return end
    self.cdb.i = math.max(1, math.min(#steps + 1, i))
    self.placeMemo = nil
    self:Refresh()
    if self.db.waypoint then self:Waypoint(true) end
end

local function createListRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.icon = Theme.CreateIconFrame(r, 20)
    r.icon:SetPoint("LEFT", 4, 0)
    r.check = Theme.CreateIcon(r, "check", 12, "done")
    r.check:SetPoint("RIGHT", -6, 0)
    r.text = Theme.CreateFontString(r, 11, "text")
    r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.text:SetPoint("RIGHT", r.check, "LEFT", -4, 0)
    r.text:SetWordWrap(false)
    r.text:SetJustifyH("LEFT")
    r:SetScript("OnClick", function(self) if self.index then M:Jump(self.index) end end)
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "bgRow") end)
    return r
end

local function bindListRow(r, step, index)
    local cur = M.cdb.i or 1
    r.index = index
    r.icon.tex:SetTexture(M.StepTexture(step, M.cdb.line) or Theme.IconPath(PG.IconFor(step)))
    r.text:SetText(format("%d. %s", index, PG.Describe(step, names)))
    r.text:SetTextColor(Theme.Color(index == cur and "goldBright" or index < cur and "muted" or "text"))
    r.check:SetShown(index < cur)
    r:SetBackdropColor(Theme.Color(index == cur and "goldDim" or "bgRow"))
end

function M:RefreshList()
    if not (listFrame and listFrame:IsShown()) then return end
    local steps = self:Steps() or {}
    listFrame.list:SetItems(steps)
    listFrame.list:Refresh()
    listFrame.title:SetText(format(L["Guide steps (%d)"], #steps))
end

function M:ToggleList()
    if not listFrame then
        listFrame = CreateFrame("Frame", "TemperedWorksGuideSteps", UIParent, "BackdropTemplate")
        listFrame:SetSize(340, 320)
        listFrame:SetFrameStrata("DIALOG")
        Theme.Surface(listFrame, "bg", "border")
        listFrame.title = Theme.CreateFontString(listFrame, 12, "goldBright")
        listFrame.title:SetPoint("TOPLEFT", 10, -9)
        local close = Theme.CreateIconButton(listFrame, 20, "x", L["Close"], "common-icon-redx")
        close:SetPoint("TOPRIGHT", -6, -6)
        close:SetScript("OnClick", function() listFrame:Hide() end)
        listFrame.list = CW.VirtualList.Create(listFrame, 26, createListRow, bindListRow)
        listFrame.list.frame:SetPoint("TOPLEFT", 8, -32)
        listFrame.list.frame:SetPoint("BOTTOMRIGHT", -8, 8)
        tinsert(UISpecialFrames, "TemperedWorksGuideSteps")
        listFrame:Hide()
    end
    if listFrame:IsShown() then listFrame:Hide(); return end
    listFrame:ClearAllPoints()
    listFrame:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -4)
    listFrame:Show()
    self:RefreshList()
    listFrame.list:ScrollTo(math.max(1, (self.cdb.i or 1) - 2))
end

----------------------------------------------------------------------
-- Widget
----------------------------------------------------------------------
local BTN_H, ICON = 22, 32

--- Small square button carrying one of our icons. opts.double: two chevrons side by side (chapter navigation: previous / next),
--- opts.flip: pointing left.
local function iconButton(parent, icon, tip, onClick, opts)
    opts = opts or {}
    local b = Theme.CreateButton(parent, 26, BTN_H)
    b.icons = {}
    for k = 1, opts.double and 2 or 1 do
        local t = Theme.CreateIcon(b, icon, opts.double and 12 or 14, "text")
        t:SetPoint("CENTER", opts.double and (k == 1 and -3.5 or 3.5) or 0, 0)
        if opts.flip then t:SetRotation(math.pi) end
        b.icons[k] = t
    end
    b:SetScript("OnClick", onClick)
    local function tint(self, key) for _, t in ipairs(self.icons) do t:SetVertexColor(Theme.Color(key)) end end
    b:HookScript("OnEnter", function(self)
        tint(self, "goldBright")
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(tip)
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function(self) tint(self, "text"); GameTooltip:Hide() end)
    return b
end

--- Previous / next on the left; Map (only while a position is known for the step) and Stop on the right.
local function layoutButtons(showMap)
    box.back:ClearAllPoints(); box.back:SetPoint("BOTTOMLEFT", 8, 6)
    box.skip:ClearAllPoints(); box.skip:SetPoint("BOTTOMLEFT", 38, 6)
    box.list:ClearAllPoints(); box.list:SetPoint("BOTTOMLEFT", 68, 6)
    box.stop:ClearAllPoints(); box.stop:SetPoint("BOTTOMRIGHT", -8, 6)
    box.map:SetShown(showMap)
    box.map:ClearAllPoints(); box.map:SetPoint("BOTTOMRIGHT", -38, 6)
end

function M:Refresh()
    if not box then return end
    -- the card holds a secure button, which makes the whole widget protected: no show / hide / resize in combat (redone when it ends)
    if InCombatLockdown and InCombatLockdown() then self.pendingAction = true; return end
    local steps = self:Steps()
    if not steps then box:SetShown(CW.HUD.editing and true or false); return end
    local p = CW.RouteManager and CW.RouteManager:GetProfession(self.cdb.line)
    local i = self.cdb.i or 1
    box.title:SetText(format(L["%s guide: step %d of %d"], p and p.name or tostring(self.cdb.line), math.min(i, #steps), #steps))
    local step = steps[i]
    if not step then
        box.step:SetText(L["Guide finished."]); box.hint:SetText("")
        box.iconFrame.tex:SetTexture(Theme.IconPath("check")); box.iconFrame.tex:SetVertexColor(Theme.Color("done"))
        box.stepIcon:Hide()
    else
        box.step:SetText(PG.Describe(step, names))
        local c = step.c or 0
        box.hint:SetText(c == 0 and L["Source unknown"] or (c < 3 and L["Not confirmed yet"]) or "")
        box.iconFrame.tex:SetVertexColor(1, 1, 1)
        box.iconFrame.tex:SetTexture(M.StepTexture(step, self.cdb.line) or Theme.IconPath(PG.IconFor(step)))
        box.stepIcon:SetTexture(Theme.IconPath(PG.IconFor(step))); box.stepIcon:SetVertexColor(Theme.Color("gold")); box.stepIcon:Show()
    end
    self:ApplyAction(step)
    layoutButtons(self:CurrentPlace() ~= nil)
    -- as tall as its text: title, step (an icon tall at least), hint, buttons
    local sh = math.max(ICON + 4, box.step:GetStringHeight() or 14)
    box:SetHeight(6 + 14 + 6 + sh + 2 + (box.hint:GetStringHeight() or 10) + 8 + BTN_H + 6)
    box:Show()
    self:RefreshList()
end

function M:OnEnable()
    if not box then
        box = CW.HUD.Create("profguide", { w = WIDTH, h = 100, point = "TOPLEFT", x = 20, y = -240, label = L["Profession guide"] })
        box.title = Theme.CreateFontString(box, 11, "gold")
        box.title:SetPoint("TOPLEFT", 8, -6); box.title:SetPoint("TOPRIGHT", -8, -6)
        box.title:SetJustifyH("LEFT"); box.title:SetWordWrap(false)
        -- the icon of what the step targets (item or recipe), with the kind of step as a small glyph on its corner
        box.iconFrame = Theme.CreateIconFrame(box, ICON)
        box.iconFrame:SetPoint("TOPLEFT", box.title, "BOTTOMLEFT", 0, -6)
        box.stepIcon = box.iconFrame:CreateTexture(nil, "OVERLAY")
        box.stepIcon:SetSize(14, 14)
        box.stepIcon:SetPoint("BOTTOMRIGHT", 4, -4)
        box.step = Theme.CreateFontString(box, 12, "text")
        box.step:SetPoint("TOPLEFT", box.iconFrame, "TOPRIGHT", 8, -2); box.step:SetPoint("RIGHT", box, "RIGHT", -8, 0)
        box.step:SetJustifyH("LEFT"); box.step:SetWordWrap(true)
        box.hint = Theme.CreateFontString(box, 10, "muted")
        box.hint:SetPoint("TOPLEFT", box.step, "BOTTOMLEFT", 0, -2)
        box.hint:SetJustifyH("LEFT")
        box.back = iconButton(box, "chevron_right", L["Previous step"], function() M:Move(-1) end, { double = true, flip = true })
        box.skip = iconButton(box, "chevron_right", L["Skip this step"], function() M:Move(1) end, { double = true })
        box.list = iconButton(box, "list", L["Steps of the guide"], function() M:ToggleList() end)
        box.list:HookScript("OnEnter", function() -- the next steps under the tooltip: a preview without opening the list
            local steps = M:Steps()
            if not steps then return end
            local i = M.cdb.i or 1
            GameTooltip:AddLine(" ")
            for k = i, math.min(#steps, i + 3) do
                local cur = k == i
                GameTooltip:AddLine(format("%d. %s", k, PG.Describe(steps[k], names)), cur and 1 or 0.7, cur and 0.82 or 0.7, cur and 0 or 0.7, true)
            end
            GameTooltip:Show()
        end)
        box.map = iconButton(box, "pin", L["Mark on the map"], function() M:Waypoint() end)
        box.stop = iconButton(box, "cross", L["Stop the guide"], function() M:Stop() end)
        -- free dragging outside the layout edit mode (which has its own overlay), unless locked in the options
        local function dragStart()
            if M.db.lock or CW.HUD.editing or not CW.HUD.CanMove(box) then return end
            box:StartMoving()
        end
        local function dragStop() box:StopMovingOrSizing(); CW.HUD.SavePosition(box) end
        box:EnableMouse(true)
        box:RegisterForDrag("LeftButton")
        box:SetScript("OnDragStart", dragStart)
        box:SetScript("OnDragStop", dragStop)
        -- The card is the step's button: a click does what the step asks, from what is open (M:Click). A secure button, so that a
        -- click can also cast the profession spell or target the NPC (macros), which an addon cannot do by itself; those macros
        -- are set out of combat (M:ApplyAction).
        box.act = CreateFrame("Button", nil, box, "SecureActionButtonTemplate")
        box.act:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -22)
        box.act:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, BTN_H + 12)
        box.act:RegisterForClicks("AnyUp", "AnyDown") -- the secure action fires on key down when ActionButtonUseKeyDown is on (as Takeover.AttachOpener)
        box.act:RegisterForDrag("LeftButton")
        box.act:SetScript("OnDragStart", dragStart)
        box.act:SetScript("OnDragStop", dragStop)
        box.act:HookScript("OnClick", function(_, _, down) if not down then M:Click() end end) -- Lua part once, on release
        box.act:SetScript("OnEnter", function(self)
            local text = M.actionText
            if not text then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(text, 1, 0.82, 0, 1, true)
            GameTooltip:Show()
        end)
        box.act:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    self:Update()
end
function M:OnDisable() if box then box:Hide() end end
function M:OnOption()
    if not self.enabled then return end
    if self.cdb.line and self.cdb.mode and self.cdb.mode ~= (self.db.buyMode or "stage") then self:Start(self.cdb.line) return end -- a new buying mode
    self:Update()
end

local pending
local function soon()
    if pending or not M.enabled then return end
    pending = true
    C_Timer.After(0.4, function() pending = nil; if M.enabled then M:Update() end end)
end
for _, ev in ipairs({ "BAG_UPDATE_DELAYED", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "LEARNED_SPELL_IN_TAB", "TRADE_SKILL_LIST_UPDATE", "SPELLS_CHANGED" }) do
    M:On(ev, soon)
end
M:Every(15, function(self) self:Update() end)

-- /tw pguide [<profession>|stop|next|back|map]   (a profession: its name or its skill line number)
CW.Modules.RegisterCommand(M, "pguide", function(self, arg, _, say)
    arg = (arg or ""):lower()
    if arg == "stop" then self:Stop(); return say(L["Guide stopped."]) end
    if arg == "next" then return self:Move(1) end
    if arg == "back" then return self:Move(-1) end
    if arg == "map" then return self:Waypoint() end
    local profs = CW.RouteManager and CW.RouteManager:GetProfessions() or {}
    local found
    for _, p in ipairs(profs) do
        if arg == "" or tostring(p.key) == arg or (p.name or ""):lower():find(arg, 1, true) == 1 then
            found = p; break
        end
    end
    if not found then return say(L["No guide for that profession. Type /tw pguide with a profession you have (name or skill line number)."]) end
    self:Open(found.key, found.name)
end)
