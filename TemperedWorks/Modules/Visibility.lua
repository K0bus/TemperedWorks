local ADDON_NAME, CW = ...
local L = CW.L

-- Visibility: fades interface elements (the game's, TemperedWorks's, other addons') in and out depending on the situation.
-- A rule = conditions (each: must be true / must be false / ignored; all of them or any of them) + the elements it governs +
-- the opacity when active / idle. An element obeys the first enabled rule of the list that holds it.
--
-- Only the opacity is touched (never Hide/Show): that is allowed on secure frames in combat and leaves their scripts and
-- key bindings alone. A faded element stays clickable. Alphas are restored when the module is off or a rule lets go.
--
-- New condition: CW.Visibility.RegisterCondition(id, { title, test }) before the module's page is built.
local Theme, HUD = CW.Theme, CW.HUD
local format, abs, floor = string.format, math.abs, math.floor
local pcall, pairs, ipairs, type = pcall, pairs, ipairs, type

local V = {}
CW.Visibility = V
V.MAX_RULES = 8

----------------------------------------------------------------------
-- Conditions
----------------------------------------------------------------------
local conds, condList = {}, {}
function V.RegisterCondition(id, def)
    def.id = id
    conds[id] = def
    condList[#condList + 1] = def
end
V.Conditions = condList

local CAMPFIRE = 7353 -- "Cozy Fire": looked up by spell id, so it works in every language

local function hasAura(spellId)
    for i = 1, 40 do
        local id
        if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
            local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
            if not a then return false end
            id = a.spellId
        else
            local name, _, _, _, _, _, _, _, _, sid = UnitAura("player", i, "HELPFUL")
            if not name then return false end
            id = sid
        end
        if id == spellId then return true end
    end
    return false
end

local function ratio(cur, max) return max and max > 0 and cur / max or 1 end
-- The client hides health and power from addons in combat ("secret" numbers: no arithmetic, no comparison). Such a
-- value is treated as unknown: the condition reads false instead of raising or touching it.
local function readable(v) return type(v) == "number" and not (issecretvalue and issecretvalue(v)) end
local function below(cur, max, limit)
    if not (readable(cur) and readable(max)) then return false end
    return ratio(cur, max) < limit
end

local C = V.RegisterCondition
C("combat", { title = L["In combat"], test = function() return UnitAffectingCombat("player") end })
C("target", { title = L["Has a target"], test = function() return UnitExists("target") end })
C("targetEnemy", { title = L["Enemy target"], test = function() return UnitExists("target") and UnitCanAttack("player", "target") end })
C("targetFriend", { title = L["Friendly target"], test = function() return UnitExists("target") and not UnitCanAttack("player", "target") end })
C("targetDead", { title = L["Dead target"], test = function() return UnitExists("target") and UnitIsDeadOrGhost("target") end })
C("focus", { title = L["Has a focus"], test = function() return UnitExists("focus") end })
C("resting", { title = L["Resting"], test = function() return IsResting() end })
C("campfire", { title = L["Near a campfire"], test = function() return hasAura(CAMPFIRE) end })
C("mounted", { title = L["Mounted"], test = function() return IsMounted() end })
C("flying", { title = L["Flying"], test = function() return IsFlying() end })
C("swimming", { title = L["Swimming"], test = function() return IsSwimming() end })
C("moving", { title = L["Moving"], test = function() return (GetUnitSpeed("player") or 0) > 0 end })
C("group", { title = L["In a group"], test = function() return IsInGroup() end })
C("raid", { title = L["In a raid"], test = function() return IsInRaid() end })
C("instance", { title = L["In an instance"], test = function() return (IsInInstance()) end })
C("pvp", { title = L["PvP enabled"], test = function() return UnitIsPVP("player") end })
C("dead", { title = L["Dead"], test = function() return UnitIsDeadOrGhost("player") end })
C("lowHealth", { title = L["Low health"], test = function() return below(UnitHealth("player"), UnitHealthMax("player"), 0.35) end })
C("lowMana", { title = L["Low mana"], test = function() return below(UnitPower("player", 0), UnitPowerMax("player", 0), 0.25) end })
C("pet", { title = L["Has a pet"], test = function() return UnitExists("pet") end })
C("casting", { title = L["Casting"], test = function() return UnitCastingInfo("player") ~= nil or (UnitChannelInfo and UnitChannelInfo("player") ~= nil) end })
C("journey", { title = L["Shortest Path journey under way"], test = function() return CW.Travel and CW.Travel.Active() end })
C("afk", { title = L["AFK"], test = function() return UnitIsAFK("player") end })
-- the spec you play: the Specializations module's focus of the active talent group (else the Gear module's focus)
local function myFocus()
    local S = CW.Specs
    if S and S.enabled then return S.Focus(S.Active()) end
    local G = CW.Modules.Get("Gear")
    return G and G.enabled and G:Focus() or nil
end
local function activeGroup()
    local S = CW.Specs
    return S and S.Active and S.Active() or 1
end
C("specHealer", { title = L["Healer spec"], test = function() return myFocus() == "healer" end })
C("specTank", { title = L["Tank spec"], test = function() return myFocus() == "tank" end })
C("specDamage", { title = L["Damage spec"], test = function() local f = myFocus(); return f == "melee" or f == "caster" or f == "hunter" end })
C("talentGroup1", { title = L["Talent group 1 active"], test = function() return activeGroup() == 1 end })
C("talentGroup2", { title = L["Talent group 2 active"], test = function() return activeGroup() == 2 end })

-- Themes of the "add a condition" menu (a condition from another addon without `group` lands in Other)
local COND_GROUP = { combat = "combat", target = "combat", targetEnemy = "combat", targetFriend = "combat", targetDead = "combat",
    focus = "combat", casting = "combat", mounted = "move", flying = "move", swimming = "move", journey = "move", moving = "move", resting = "move",
    campfire = "move", group = "place", raid = "place", instance = "place", pvp = "place", dead = "char", lowHealth = "char",
    lowMana = "char", pet = "char", afk = "char", specHealer = "char", specTank = "char", specDamage = "char", talentGroup1 = "char",
    talentGroup2 = "char" }
for id, g in pairs(COND_GROUP) do conds[id].group = g end
V.CondGroups = { { "combat", L["Combat and target"] }, { "move", L["Movement and rest"] }, { "place", L["Group and place"] },
    { "char", L["Character"] }, { "other", L["Other"] } }

--- Lazily evaluated conditions (each test runs at most once per tick; a missing API simply counts as false).
local stateMT = { __index = function(t, k)
    local c = conds[k]
    local ok, v = false, false
    if c then ok, v = pcall(c.test) end
    v = (ok and v) and true or false
    rawset(t, k, v)
    return v
end }
local function newState() return setmetatable({}, stateMT) end -- shared metatable: nothing but the table per tick
V.NewState = newState

----------------------------------------------------------------------
-- Pure logic
----------------------------------------------------------------------
--- Is the rule active? conds = { id = true (must hold) | false (must not hold) }; none set = always active.
function V.Evaluate(rule, state)
    local n, any, all = 0, false, true
    for id, want in pairs(rule.conds or {}) do
        n = n + 1
        if (state[id] and true or false) == want then any = true else all = false end
    end
    if n == 0 then return true end
    if rule.mode == "any" then return any end
    return all
end

--- The rule governing an element: the first enabled rule of the list that holds it.
function V.RuleFor(rules, targetId)
    for _, r in ipairs(rules) do
        if r.enabled ~= false and r.targets and r.targets[targetId] then return r end
    end
end

--- An element belongs to one rule: give `id` to rules[i] and take it from every other rule.
function V.Claim(rules, i, id)
    for _, r in ipairs(rules) do if r.targets then r.targets[id] = nil end end
    if rules[i] then rules[i].targets = rules[i].targets or {}; rules[i].targets[id] = true end
end

--- Leave `id` to no rule.
function V.Release(rules, id)
    for _, r in ipairs(rules) do if r.targets then r.targets[id] = nil end end
end

--- Index of the rule holding `id` (enabled or not), nil when none.
function V.Owner(rules, id)
    for i, r in ipairs(rules) do if r.targets and r.targets[id] then return i end end
end

--- Old settings could list an element in several rules: keep it in the one that governed it (enabled rules first, list order).
function V.Dedupe(rules)
    local seen = {}
    for pass = 1, 2 do
        for _, r in ipairs(rules) do
            if (r.enabled ~= false) == (pass == 1) and r.targets then
                for id in pairs(r.targets) do
                    if seen[id] then r.targets[id] = nil else seen[id] = true end
                end
            end
        end
    end
end

--- Move rules[from] so it ends at position `to` of the list (1 = highest priority).
function V.MoveRule(rules, from, to)
    if not rules[from] then return end
    to = math.max(1, math.min(to, #rules))
    table.insert(rules, to, table.remove(rules, from))
end

--- One line describing a rule: its elements, then when it is active. titleOf(id) gives an element's name.
function V.Summary(rule, titleOf)
    local names = {}
    for id in pairs(rule.targets or {}) do names[#names + 1] = titleOf(id) end
    table.sort(names)
    local els = L["No element yet"]
    if #names > 0 then
        els = table.concat(names, ", ", 1, math.min(3, #names))
        if #names > 3 then els = els .. format(" +%d", #names - 3) end
    end
    local parts = {}
    for _, c in ipairs(condList) do
        local v = (rule.conds or {})[c.id]
        if v ~= nil then parts[#parts + 1] = v and c.title or format(L["not %s"], c.title) end
    end
    local when = #parts == 0 and L["Always active"]
        or format(L["Active when: %s"], table.concat(parts, rule.mode == "any" and (" " .. L["or"] .. " ") or (" " .. L["and"] .. " ")))
    return els .. " - " .. when
end

--- One step of a fade over `fade` seconds for a full 0 -> 1 travel (0 = instant).
function V.Step(cur, target, dt, fade)
    if not fade or fade <= 0 or abs(target - cur) < 0.001 then return target end
    local d = dt / fade
    if cur < target then return math.min(target, cur + d) end
    return math.max(target, cur - d)
end

function V.NewRule(name)
    return { name = name or L["New rule"], enabled = true, mode = "all", conds = {}, targets = {}, alpha = 100, idleAlpha = 0, fade = 3, hover = true }
end

----------------------------------------------------------------------
-- Elements
----------------------------------------------------------------------
local function named(names)
    local out = {}
    for _, n in ipairs(names) do local f = CW.Skin.resolve(n); if f then out[#out + 1] = f end end
    return out
end

-- id, title, frame names (the game's own; names are assumptions checked by /tw vis report)
local BAR_BUTTONS = { bar_main = { "ActionButton", 12 }, bar_bl = { "MultiBarBottomLeftButton", 12 }, bar_br = { "MultiBarBottomRightButton", 12 },
    bar_right = { "MultiBarRightButton", 12 }, bar_left = { "MultiBarLeftButton", 12 }, bar_6 = { "MultiBar5Button", 12 },
    bar_7 = { "MultiBar6Button", 12 }, bar_8 = { "MultiBar7Button", 12 }, bar_stance = { "StanceButton", 10 }, bar_pet = { "PetActionButton", 10 } }
-- A button already below one of the frames is faded through it: fading both would multiply the two alphas.
local function hasAncestor(f, list)
    local p = f.GetParent and f:GetParent()
    local guard = 0
    while p and guard < 20 do
        for _, c in ipairs(list) do if c == p then return true end end
        p = p.GetParent and p:GetParent(); guard = guard + 1
    end
    return false
end
local BUILTIN = {
    { "bar_main", L["Bar 1"], { "MainMenuBar", "MainActionBar", "ActionBarUpButton", "ActionBarDownButton", "MainMenuBarPageNumber" } },
    { "bar_bl", L["Bar 2"], { "MultiBarBottomLeft" } },
    { "bar_br", L["Bar 3"], { "MultiBarBottomRight" } },
    { "bar_right", L["Bar 4"], { "MultiBarRight" } },
    { "bar_left", L["Bar 5"], { "MultiBarLeft" } },
    { "bar_6", L["Bar 6"], { "MultiBar5" } },
    { "bar_7", L["Bar 7"], { "MultiBar6" } },
    { "bar_8", L["Bar 8"], { "MultiBar7" } },
    { "bar_stance", L["Stance bar"], { "StanceBar", "StanceBarFrame" } },
    { "bar_pet", L["Pet bar"], { "PetActionBar", "PetActionBarFrame" } },
    { "bar_totem", L["Totem bar"], { "MultiCastActionBarFrame" } },
    { "totems", L["Active totems"], { "TotemFrame" } }, -- the list of totems you dropped, under the player frame
    { "player", L["Player frame"], { "PlayerFrame" } },
    { "targetf", L["Target frame"], { "TargetFrame" } },
    { "focusf", L["Focus frame"], { "FocusFrame" } },
    { "petf", L["Pet frame"], { "PetFrame" } },
    { "party", L["Party frames"], { "PartyFrame", "PartyMemberFrame1", "PartyMemberFrame2", "PartyMemberFrame3", "PartyMemberFrame4" } },
    { "raid", L["Raid frames"], { "CompactRaidFrameContainer", "CompactPartyFrame" } },
    { "buffs", L["Buffs"], { "BuffFrame" } },
    { "minimap", L["Minimap"], { "MinimapCluster" } },
    { "quests", L["Quest tracker"], { "QuestWatchFrame", "ObjectiveTrackerFrame" } },
    { "chat", L["Chat"], { "GeneralDockManager", "ChatFrame1", "ChatFrame1Tab", "ChatFrameMenuButton", "ChatFrameChannelButton" } },
    { "bags", L["Bags"], { "MicroButtonAndBagsBar", "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot" } },
    { "micro", L["Micro menu"], { "MicroMenu", "MicroMenuContainer" } },
    { "xp", L["Experience and reputation bars"], { "MainMenuExpBar", "StatusTrackingBarManager", "ReputationWatchBar" } },
    { "castbar", L["Cast bar"], { "CastingBarFrame", "PlayerCastingBarFrame" } },
    { "durability", L["Durability"], { "DurabilityFrame" } },
}
V.BUILTIN = BUILTIN

--- Every element a rule can hold: { id, title, frames = function() -> list }. HUD widgets and custom frames come last.
function V.Targets(db)
    local out = {}
    for _, b in ipairs(BUILTIN) do
        local names, btn = b[3], BAR_BUTTONS[b[1]]
        out[#out + 1] = { id = b[1], title = b[2], frames = function()
            local list = named(names)
            if btn then -- the buttons too, or empty slots stay visible when the game does not parent them to the bar
                local box = {}
                for i = 1, btn[2] do
                    local f = _G[btn[1] .. i]
                    if f and not hasAncestor(f, list) then box[#box + 1] = f end
                end
                for _, f in ipairs(box) do list[#list + 1] = f end
            end
            return list
        end }
    end
    out[#out + 1] = { id = "skin", title = L["Skin panels"], frames = function() return CW.Skin.Frames() end }
    -- per bar panel of the Skin module: its background alone, or the bars it groups
    for _, g in ipairs(CW.Skin.UsedPanels()) do
        out[#out + 1] = { id = "skinbg:" .. g, title = format(L["Panel %s: background"], g), frames = function() return CW.Skin.PanelBackground(g) end }
        out[#out + 1] = { id = "skinall:" .. g, title = format(L["Panel %s: background and bars"], g), frames = function()
            local f = CW.Skin.PanelBackground(g)
            for _, x in ipairs(CW.Skin.PanelBars(g)) do f[#f + 1] = x end
            return f
        end }
        out[#out + 1] = { id = "skinbars:" .. g, title = format(L["Panel %s: bars"], g), frames = function() return CW.Skin.PanelBars(g) end }
    end
    out[#out + 1] = { id = "skinall:chat", title = L["Chat: panel and window"], frames = function()
        local f = CW.Skin.PanelBackground("chat")
        for _, x in ipairs(named({ "ChatFrame1", "ChatFrame1Tab", "GeneralDockManager" })) do f[#f + 1] = x end
        return f
    end }
    out[#out + 1] = { id = "skinbg:chat", title = L["Chat panel background"], frames = function() return CW.Skin.PanelBackground("chat") end }
    local huds = {}
    for name in pairs(HUD.frames) do huds[#huds + 1] = name end
    table.sort(huds)
    for _, name in ipairs(huds) do
        local f = HUD.frames[name]
        out[#out + 1] = { id = "hud:" .. name, title = format(L["Widget: %s"], f.hudLabel or name), frames = function() return { HUD.frames[name] } end }
    end
    for _, name in ipairs(db and db.custom or {}) do
        out[#out + 1] = { id = "custom:" .. name, title = name, frames = function() local f = CW.Skin.resolve(name); return f and { f } or {} end }
    end
    return out
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("Visibility", {
    category = "interface",
    title = L["Visibility"],
    desc = L["Show, hide or fade interface elements depending on the situation: combat, target, focus, rest, campfire and more."],
    icon = "search",
    default = false,
    defaults = { rules = {}, custom = {} },
    subpages = {
        { title = L["Rules"], icon = "list", extra = true, groups = {},
          desc = L["Each rule picks conditions and the elements they govern. The first rule that holds an element wins."] },
    },
    options = {},
})
V.mod = M

local applied = {} -- frame -> { orig, cur, want, fade, seen, releasing }

-- in combat the game can return a secret boolean: testing it errors, so treat it as "not hovered"
local function truthy(v)
    if issecretvalue and issecretvalue(v) then return false end
    return v and true or false
end
local function over1(f)
    if f.IsMouseOver then
        local ok, v = pcall(f.IsMouseOver, f)
        if ok then return truthy(v) end
    end
    return MouseIsOver ~= nil and truthy(MouseIsOver(f))
end
-- the frame or any shown descendant (flyouts / dropdown buttons stick out of the bar's own bounds)
-- shortcut: depth-limited to 3 levels, raise if a flyout is nested deeper
local kids = setmetatable({}, { __mode = "k" }) -- frame -> { n = child count, child... }
local function over(f, depth)
    if over1(f) then return true end
    depth = depth or 0
    if depth >= 3 or not f.GetChildren then return false end
    local n = f.GetNumChildren and f:GetNumChildren() or 0
    local k = kids[f]
    if not k or k.n ~= n then k = { n = n, f:GetChildren() }; kids[f] = k end -- list rebuilt only when a child is added
    for i = 1, n do
        local c = k[i]
        -- the game's aura slots (AuraContainer) answer IsShown with a secret boolean in combat: unknown = skip
        local shown = false
        if c.IsShown then local ok, v = pcall(c.IsShown, c); shown = ok and truthy(v) end
        if shown and over(c, depth + 1) then return true end
    end
    return false
end
local function anyOver(frames)
    for _, f in ipairs(frames) do if over(f) then return true end end
    return false
end

function M:Resolve()
    local used = {}
    for _, r in ipairs(self.db.rules) do
        if r.enabled ~= false then for id in pairs(r.targets or {}) do used[id] = true end end
    end
    local out = {}
    -- the target list (about 40 closures and format() calls) only changes with the settings: built once, dropped by OnOption
    local targets = self.targets
    if not targets then targets = V.Targets(self.db); self.targets = targets end
    for _, t in ipairs(targets) do
        if used[t.id] then out[#out + 1] = { id = t.id, frames = t.frames() } end
    end
    self.resolved = out
end

--- Decide the wanted opacity of every held frame (conditions are read once per call).
function M:Tick()
    self.n = (self.n or 0) + 1
    if not self.resolved or self.n % 50 == 1 then self:Resolve() end
    local rules, state, editing = self.db.rules, newState(), HUD.editing
    for _, rec in pairs(applied) do rec.seen = false end
    for _, t in ipairs(self.resolved) do
        local rule = V.RuleFor(rules, t.id)
        if rule then
            local active = V.Evaluate(rule, state) or (rule.hover and anyOver(t.frames))
            local a = editing and 1 or ((active and rule.alpha or rule.idleAlpha) / 100)
            for _, f in ipairs(t.frames) do
                local rec = applied[f]
                if not rec then
                    local cur = f:GetAlpha() or 1
                    rec = { orig = cur, cur = cur }
                    applied[f] = rec
                end
                rec.want, rec.fade, rec.seen, rec.releasing = a, (rule.fade or 3) / 10, true, false
            end
        end
    end
    for _, rec in pairs(applied) do
        if not rec.seen then rec.want, rec.fade, rec.releasing = rec.orig, 0.2, true end -- no rule holds it any more
    end
    self.busy = true
end

--- Move the opacities towards their wanted values (called every frame while the module is on).
function M:Animate(dt)
    if CW.FishingMode and CW.FishingMode.active then return end -- fishing mode holds the opacities meanwhile
    -- idle: only the "the game reset our alpha" check remains, 10x a second is enough (Tick re-arms `busy`)
    if not self.busy then
        self.idleT = (self.idleT or 0) + dt
        if self.idleT < 0.1 then return end
        self.idleT = 0
    end
    self.busy = false
    for f, rec in pairs(applied) do
        if rec.cur ~= rec.want or rec.releasing then self.busy = true end
        if rec.cur ~= rec.want then
            rec.cur = V.Step(rec.cur, rec.want, dt, rec.fade)
            f:SetAlpha(rec.cur)
        elseif abs((f:GetAlpha() or 1) - rec.cur) > 0.01 then
            f:SetAlpha(rec.cur) -- the game reset it: put ours back
        end
        if rec.releasing and rec.cur == rec.orig then applied[f] = nil end
    end
end

function M:ReleaseAll()
    for f, rec in pairs(applied) do f:SetAlpha(rec.orig); applied[f] = nil end
end

function M:OnEnable()
    self.n, self.resolved, self.targets = 0, nil, nil
    self.driver = self.driver or CreateFrame("Frame")
    self.driver:SetScript("OnUpdate", CW.Modules.Wrap("Visibility animate", function(_, dt) self:Animate(dt) end))
    self:Tick()
end

function M:OnDisable()
    if self.driver then self.driver:SetScript("OnUpdate", nil) end
    self:ReleaseAll()
end

function M:OnInit() V.Dedupe(self.db.rules) end

--- Rules or elements changed in the settings or by a command.
function M:OnOption()
    if not self.enabled then return end
    self.targets = nil
    self:Resolve()
    self:Tick()
end

M:On("PLAYER_ENTERING_WORLD", function(self) self.targets = nil; self:Resolve() end)
M:Every(0.2, function(self) self:Tick() end)

----------------------------------------------------------------------
-- Other addons' frames: /tw vis add <rule> [FrameName]
----------------------------------------------------------------------
local function frameUnderMouse()
    local f
    if GetMouseFoci then local t = GetMouseFoci(); f = t and t[1] elseif GetMouseFocus then f = GetMouseFocus() end
    while f do
        local n = f.GetName and f:GetName()
        if n and n ~= "UIParent" and n ~= "WorldFrame" then return n end
        f = f.GetParent and f:GetParent()
    end
end
V.frameUnderMouse = frameUnderMouse

--- Another addon's frame becomes an element (left without a rule until it is given one).
function M:AddCustomFrame(name)
    if not (name and name ~= "") then return false end
    for _, n in ipairs(self.db.custom) do if n == name then return true end end
    self.db.custom[#self.db.custom + 1] = name
    self:OnOption()
    return true
end

function M:AddCustom(ruleIndex, name)
    local rule = self.db.rules[ruleIndex]
    if not (rule and self:AddCustomFrame(name)) then return false end
    V.Claim(self.db.rules, ruleIndex, "custom:" .. name)
    self:OnOption()
    return true
end

function M:RemoveCustom(name)
    for i = #self.db.custom, 1, -1 do if self.db.custom[i] == name then table.remove(self.db.custom, i) end end
    for _, r in ipairs(self.db.rules) do r.targets["custom:" .. name] = nil end
    self:OnOption()
end

CW.Modules.RegisterCommand(M, "vis", function(self, sub, a, say, b)
    if sub == "add" then
        local idx = tonumber(a)
        if not (idx and self.db.rules[idx]) then say(L["Usage: /tw vis add <rule number> [frame name]"]); return end
        local function pick(name)
            if name and name ~= "" and self:AddCustom(idx, name) then
                say(format(L["%s added to rule %d."], name, idx))
            else
                say(L["No named frame found."])
            end
        end
        if b and b ~= "" then pick(b); return end
        say(L["Point the mouse at the frame: it is picked in 3 seconds."])
        C_Timer.After(3, function() pick(frameUnderMouse()) end)
    elseif sub == "remove" then
        self:RemoveCustom(a); say(format(L["%s removed."], a))
    elseif sub == "report" then
        for _, b_ in ipairs(BUILTIN) do
            local found = {}
            for _, n in ipairs(b_[3]) do if CW.Skin.resolve(n) then found[#found + 1] = n end end
            say(format("%s: %d %s %s", b_[1], #found, L["frame(s) found"], table.concat(found, ", ")))
        end
    elseif sub == "tree" then
        -- debugging: what a frame holds (children and textures with their parentKey), to find what a fade misses
        local root = CW.Skin.resolve(a ~= "" and a or "MainActionBar") or CW.Skin.resolve("MainMenuBar")
        if not root then say("tree: frame not found"); return end
        local lines = 0
        local function key(parent, child)
            for k, v in pairs(parent) do if v == child and type(k) == "string" then return k end end
        end
        local function walk(f, depth, indent)
            local function out(o, kind)
                if lines >= 80 then return end
                lines = lines + 1
                local nm = o.GetName and o:GetName() or key(f, o) or "?"
                say(format("%s%s %s <%s> a=%.2f eff=%.2f %s", indent, kind, nm, o.GetObjectType and o:GetObjectType() or "?",
                    o.GetAlpha and o:GetAlpha() or 1, o.GetEffectiveAlpha and o:GetEffectiveAlpha() or 1, (function() if not o.IsShown then return "?" end local ok, v = pcall(o.IsShown, o); if not ok or (issecretvalue and issecretvalue(v)) then return "?" end return v and "shown" or "hidden" end)()))
            end
            for _, r in ipairs({ f:GetRegions() }) do out(r, "tex") end
            for _, c in ipairs({ f:GetChildren() }) do
                local n = c.GetName and c:GetName()
                local num = n and tonumber(n:match("(%d+)$"))
                if not (num and num > 1) then -- numbered siblings look alike: only the first is listed
                    out(c, "frame")
                    if depth > 1 then walk(c, depth - 1, indent .. "  ") end
                end
            end
        end
        say("tree " .. (root.GetName and root:GetName() or "?"))
        walk(root, 3, "  ")
    else
        for i, r in ipairs(self.db.rules) do
            local n = 0
            for _ in pairs(r.targets) do n = n + 1 end
            say(format("%d. %s (%s) - %d %s", i, r.name, r.enabled ~= false and L["on"] or L["off"], n, L["element(s)"]))
        end
        if #self.db.rules == 0 then say(L["No rule yet: create one in Settings > Visibility > Rules."]) end
    end
end)

----------------------------------------------------------------------
-- Settings page ("Rules")
----------------------------------------------------------------------
local PRESETS = {
    { L["Fade the bars out of combat"], function(r)
        r.conds.combat = true; r.idleAlpha = 20
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br", "minimap", "quests" }) do r.targets[id] = true end end,
      L["Bars 1 to 3, the minimap and the quest tracker fall to 20 % outside combat."] },
    { L["Bars only with a target or in combat"], function(r)
        r.mode = "any"; r.conds.combat = true; r.conds.target = true
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br" }) do r.targets[id] = true end end,
      L["Bars 1 to 3 show only with a target or in combat."] },
    { L["Hide the chat in combat"], function(r)
        r.conds.combat = false; r.targets.chat = true end,
      L["The chat disappears while you fight."] },
    { L["Hide the bars when resting or at a fire"], function(r)
        r.conds.resting = false; r.conds.campfire = false
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br" }) do r.targets[id] = true end end,
      L["Bars 1 to 3 hide while you rest or sit near a campfire."] },
}
V.PRESETS = PRESETS

local COLW, ROWH, PADX = 176, 24, 12
local BODY_Y = 62
local CHIP_W, CHIP_H, CHIP_GAP = 168, 24, 6

M.def.extra = function(B, m)
    local db = m.db
    local preset = 1
    local cards, open, update = {}, {}, nil
    local pool, tList, tById
    local drag, filter = nil, ""
    local ghost, marker

    local function changed() m:OnOption(); update() end
    local function titleOf(id) local t = tById and tById[id]; return t and t.title or id end

    -- a centred list of choices (presets, conditions); the click catcher behind closes it
    local menu, catcher
    local function closeMenu() if menu then menu:Hide(); catcher:Hide() end end
    -- entries: { header = text } | { label, desc, on }
    local function openMenu(entries, cols, cellW, cellH)
        if not menu then
            catcher = CreateFrame("Frame", nil, UIParent)
            catcher:SetAllPoints(UIParent)
            catcher:SetFrameStrata("DIALOG")
            catcher:EnableMouse(true)
            catcher:SetScript("OnMouseDown", closeMenu)
            menu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
            menu:SetFrameStrata("FULLSCREEN_DIALOG")
            Theme.Surface(menu, "bg", "gold")
            menu.items, menu.heads = {}, {}
            B.frame:HookScript("OnHide", closeMenu)
        end
        local y, col, nb, nh = -10, 0, 0, 0
        for _, e in ipairs(entries) do
            if e.header then
                if col > 0 then y, col = y - cellH - 4, 0 end
                nh = nh + 1
                local fs = menu.heads[nh]
                if not fs then fs = Theme.CreateFontString(menu, 10, "muted"); menu.heads[nh] = fs end
                fs:SetText(CW.Upper(e.header)); fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 12, y - 4); fs:Show()
                y = y - 24
            else
                nb = nb + 1
                local b = menu.items[nb]
                if not b then
                    b = Theme.CreateButton(menu, cellW, cellH, "")
                    b.desc = Theme.CreateFontString(b, 10, "muted")
                    menu.items[nb] = b
                end
                b:SetSize(cellW, cellH)
                b.text:ClearAllPoints()
                if e.desc then
                    b.text:SetPoint("TOPLEFT", 10, -5); b.text:SetJustifyH("LEFT")
                    b.desc:ClearAllPoints(); b.desc:SetPoint("TOPLEFT", 10, -21); b.desc:SetWidth(cellW - 20); b.desc:SetWordWrap(false)
                    b.desc:SetText(e.desc); b.desc:Show()
                else
                    b.text:SetPoint("CENTER"); b.text:SetJustifyH("CENTER")
                    b.desc:Hide()
                end
                b.text:SetText(e.label)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", 10 + col * (cellW + 6), y)
                b:SetScript("OnClick", function() closeMenu(); e.on() end)
                b:Show()
                col = col + 1
                if col >= cols then y, col = y - cellH - 4, 0 end
            end
        end
        if col > 0 then y = y - cellH - 4 end
        for i = nb + 1, #menu.items do menu.items[i]:Hide() end
        for i = nh + 1, #menu.heads do menu.heads[i]:Hide() end
        menu:SetSize(20 + cols * cellW + (cols - 1) * 6, -y + 6)
        menu:ClearAllPoints()
        menu:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        catcher:Show(); menu:Show()
    end

    local function addRule(idx)
        if #db.rules >= V.MAX_RULES then return end
        local r = V.NewRule(idx > 0 and PRESETS[idx][1] or nil)
        if idx > 0 then PRESETS[idx][2](r) end
        local held = r.targets
        r.targets = {}
        db.rules[#db.rules + 1] = r
        for id in pairs(held) do V.Claim(db.rules, #db.rules, id) end -- an element lives in one rule: the new one takes it
        open[r] = true
        changed()
    end

    B:section(L["New rule"])
    B:row(L["Add a rule"], L["Pick a ready-made rule or start from an empty one; then adjust it below."], function(rw)
        local add = Theme.CreateButton(rw, 200, 22, L["Add a rule"] .. "...")
        add:SetPoint("RIGHT", 0, 0)
        add:SetScript("OnClick", function()
            local entries = {}
            for i, p in ipairs(PRESETS) do entries[#entries + 1] = { label = p[1], desc = p[3], on = function() addRule(i) end } end
            entries[#entries + 1] = { label = L["Empty rule"], desc = L["Start from nothing and set everything yourself."], on = function() addRule(0) end }
            openMenu(entries, 1, 460, 40)
        end)
        return add
    end, 230)
    B:section(L["Rules"])
    local startY = B.y

    ghost = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    ghost:SetSize(CHIP_W, CHIP_H)
    ghost:SetFrameStrata("TOOLTIP")
    Theme.Surface(ghost, "bgRow", "gold")
    ghost.text = Theme.CreateFontString(ghost, 12, "goldBright")
    ghost.text:SetPoint("CENTER")
    ghost:Hide()
    marker = B.frame:CreateTexture(nil, "OVERLAY")
    marker:SetColorTexture(Theme.Color("goldBright"))
    marker:SetHeight(3)
    marker:Hide()
    B.frame:HookScript("OnHide", function() HUD.Highlight(nil) end)

    local function mark(b, on) b.on = on; Theme.SetBorderColor(b, on and "gold" or "border") end

    local function outline(ids, label)
        local frames = {}
        for _, id in ipairs(ids) do
            local t = tById and tById[id]
            if t then for _, f in ipairs(t.frames()) do frames[#frames + 1] = f end end
        end
        HUD.Highlight(frames, label)
    end
    -- hovering a rule: every element it holds gets its own outline (not one box around all of them)
    local function outlineEach(ids)
        local items = {}
        for _, id in ipairs(ids) do
            local t = tById and tById[id]
            if t then items[#items + 1] = { frames = t.frames(), label = t.title } end
        end
        HUD.HighlightEach(items)
    end
    local function ownedIds(rule)
        local ids = {}
        for _, t in ipairs(tList or {}) do if rule.targets[t.id] then ids[#ids + 1] = t.id end end
        return ids
    end

    local function perRow(card)
        local w = card:GetWidth() or 0
        if w < 100 then w = 560 end
        return math.max(1, math.floor((w - PADX * 2 + CHIP_GAP) / (CHIP_W + CHIP_GAP)))
    end

    local function cardUnder(x, y)
        local list = {}
        for _, c in ipairs(cards) do if c:IsShown() then list[#list + 1] = c end end
        if pool and pool:IsShown() then list[#list + 1] = pool end
        for _, c in ipairs(list) do
            local l, b, w, h = c:GetRect()
            local sc = c:GetEffectiveScale()
            if l and x / sc >= l and x / sc <= l + w and y / sc >= b and y / sc <= b + h then return c end
        end
    end

    -- position the dragged rule would take among the others
    local function ruleSlot(y)
        local idx, others = 1, {}
        for _, c in ipairs(cards) do
            if c:IsShown() and c.rule ~= drag.rule then
                others[#others + 1] = c
                local l, b, w, h = c:GetRect()
                if l and y / c:GetEffectiveScale() < b + h / 2 then idx = idx + 1 end
            end
        end
        return idx, others
    end

    local function onDragUpdate()
        if not drag then return end
        local x, y = GetCursorPosition()
        local sc = UIParent:GetEffectiveScale()
        ghost:ClearAllPoints()
        ghost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / sc, y / sc)
        if drag.kind == "rule" then
            local idx, others = ruleSlot(y)
            marker:ClearAllPoints()
            local ref = others[idx]
            if ref then marker:SetPoint("BOTTOMLEFT", ref, "TOPLEFT", 0, 3); marker:SetPoint("BOTTOMRIGHT", ref, "TOPRIGHT", 0, 3)
            elseif others[#others] then marker:SetPoint("TOPLEFT", others[#others], "BOTTOMLEFT", 0, -3); marker:SetPoint("TOPRIGHT", others[#others], "BOTTOMRIGHT", 0, -3) end
            marker:SetShown(#others > 0)
        else
            local over = cardUnder(x, y)
            for _, c in ipairs(cards) do Theme.SetBorderColor(c, c == over and "gold" or "border") end
            if pool then Theme.SetBorderColor(pool, pool == over and "gold" or "border") end
        end
    end

    local function startDrag(info, label)
        drag = info
        ghost.text:SetText(label)
        ghost:Show()
        ghost:SetScript("OnUpdate", onDragUpdate)
    end
    local function endDrag()
        drag = nil
        ghost:Hide(); ghost:SetScript("OnUpdate", nil); marker:Hide()
        HUD.Highlight(nil)
        for _, c in ipairs(cards) do Theme.SetBorderColor(c, "border") end
        if pool then Theme.SetBorderColor(pool, "border") end
    end

    local function buildChip(parent)
        local chip = Theme.CreateButton(parent, CHIP_W, CHIP_H, "")
        chip.text:SetWordWrap(false)
        chip.text:SetWidth(CHIP_W - 8)
        chip:RegisterForDrag("LeftButton")
        chip:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        chip:SetScript("OnClick", function(self, btn) -- a frame the player added can be taken off the list
            if btn == "RightButton" and self.t.id:find("^custom:") then HUD.Highlight(nil); m:RemoveCustom(self.t.id:sub(8)); update() end
        end)
        chip:HookScript("OnEnter", function(self) if not drag then outline({ self.t.id }, self.t.title) end end)
        chip:HookScript("OnLeave", function() if not drag then HUD.Highlight(nil) end end)
        chip:SetScript("OnDragStart", function(self) startDrag({ kind = "chip", t = self.t }, self.t.title); self:SetAlpha(0.35) end)
        chip:SetScript("OnDragStop", function(self)
            local t = self.t
            local x, y = GetCursorPosition()
            local over = cardUnder(x, y)
            self:SetAlpha(1)
            endDrag()
            if not over then return end
            if over == pool then V.Release(db.rules, t.id)
            elseif over.rule then V.Claim(db.rules, over.index, t.id) end
            changed()
        end)
        return chip
    end

    local function layoutChips(card, parent, list, x0, y0)
        local per = perRow(card)
        card.chips = card.chips or {}
        for i, t in ipairs(list) do
            local chip = card.chips[i]
            if not chip then chip = buildChip(parent); card.chips[i] = chip end
            chip.t = t
            chip.text:SetText(t.title)
            chip:ClearAllPoints()
            chip:SetPoint("TOPLEFT", parent, "TOPLEFT", x0 + ((i - 1) % per) * (CHIP_W + CHIP_GAP), y0 - floor((i - 1) / per) * (CHIP_H + CHIP_GAP))
            chip:Show()
        end
        for i = #list + 1, #card.chips do card.chips[i]:Hide() end
        return math.max(1, math.ceil(#list / per)) * (CHIP_H + CHIP_GAP)
    end

    local function buildCard(i)
        local c = CreateFrame("Frame", nil, B.frame, "BackdropTemplate")
        Theme.Surface(c, "bgRow", "border")
        c:EnableMouse(true)
        c.index = i
        c:SetScript("OnEnter", function(self) if not drag and self.rule then outlineEach(ownedIds(self.rule)) end end)
        c:SetScript("OnLeave", function() if not drag then HUD.Highlight(nil) end end)

        c.badge = Theme.CreateButton(c, 28, 22, tostring(i))
        c.badge:SetPoint("TOPLEFT", PADX, -8)
        c.badge:RegisterForDrag("LeftButton")
        c.badge:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["Priority: the first rule that holds an element wins. Drag to reorder."], 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        c.badge:HookScript("OnLeave", function() GameTooltip:Hide() end)
        c.badge:SetScript("OnDragStart", function(self) startDrag({ kind = "rule", rule = c.rule }, c.rule.name); c:SetAlpha(0.4) end)
        c.badge:SetScript("OnDragStop", function()
            local _, y = GetCursorPosition()
            local from, rule = c.index, c.rule
            local idx = ruleSlot(y)
            c:SetAlpha(1)
            endDrag()
            for k, r in ipairs(db.rules) do if r == rule then from = k end end
            V.MoveRule(db.rules, from, idx)
            changed()
        end)

        c.name = Theme.CreateEditBox(c, 190, 22)
        c.name:SetPoint("LEFT", c.badge, "RIGHT", 8, 0)
        c.name:SetMaxLetters(40)
        c.name:HookScript("OnEditFocusLost", function(e) if c.rule then c.rule.name = e:GetText(); update() end end)
        c.on = Theme.CreateCheckbox(c, L["On"], function(v) c.rule.enabled = v; m:OnOption() end)
        c.on:SetPoint("LEFT", c.name, "RIGHT", 10, 0)
        c.on.label:ClearAllPoints() -- the label goes right of the box, not over the name field
        c.on.label:SetPoint("LEFT", c.on, "RIGHT", 6, 0)
        c.del = Theme.CreateButton(c, 70, 22, L["Delete"])
        c.del:SetPoint("TOPRIGHT", -PADX, -8)
        c.del:SetScript("OnClick", function() table.remove(db.rules, c.index); changed() end)
        c.fold = Theme.CreateButton(c, 70, 22, "")
        c.fold:SetPoint("RIGHT", c.del, "LEFT", -6, 0)
        c.fold:SetScript("OnClick", function() open[c.rule] = not c.isOpen; update() end)
        c.dot = c:CreateTexture(nil, "ARTWORK")
        c.dot:SetSize(8, 8)
        c.dot:SetPoint("RIGHT", c.fold, "LEFT", -10, 0)
        c.sum = Theme.CreateFontString(c, 11, "muted")
        c.sum:SetPoint("TOPLEFT", PADX + 36, -38)
        c.sum:SetPoint("RIGHT", c, "RIGHT", -PADX, 0)
        c.sum:SetJustifyH("LEFT")
        c.sum:SetWordWrap(false)

        local body = CreateFrame("Frame", nil, c)
        body:SetPoint("TOPLEFT", PADX, -BODY_Y)
        body:SetPoint("TOPRIGHT", -PADX, -BODY_Y)
        c.body = body
        local function stepper(label, x, minV, maxV, step, set)
            local fs = Theme.CreateFontString(body, 11, "muted")
            fs:SetPoint("TOPLEFT", x, 0)
            fs:SetText(label)
            local st = Theme.CreateStepper(body, minV, maxV, function(n) set(c.rule, n); m:OnOption() end, step)
            st:SetPoint("TOPLEFT", x, -14)
            return st
        end
        c.sActive = stepper(L["Active opacity (%)"], 0, 0, 100, 5, function(r, n) r.alpha = n end)
        c.sIdle = stepper(L["Idle opacity (%)"], 150, 0, 100, 5, function(r, n) r.idleAlpha = n end)
        c.sFade = stepper(L["Fade (tenths of s)"], 300, 0, 30, 1, function(r, n) r.fade = n end)
        c.hover = Theme.CreateCheckbox(body, L["Reveal on hover"], function(v) c.rule.hover = v; m:OnOption() end)
        c.hover:SetPoint("TOPLEFT", 480, -18)
        c.condLabel = Theme.CreateSectionLabel(body, L["Conditions"])
        c.condLabel:SetPoint("TOPLEFT", 0, -48)
        c.mode = Theme.CreateButton(body, 150, 22, "")
        c.mode:SetPoint("TOPRIGHT", 0, -44)
        c.mode:SetScript("OnClick", function() c.rule.mode = c.rule.mode == "any" and "all" or "any"; changed() end)
        c.condHint = Theme.CreateFontString(body, 10, "muted")
        c.condHint:SetPoint("TOPLEFT", 0, -66)
        c.condHint:SetText(L["Click a condition to flip it between must and must not; right-click removes it."])
        c.tokens = {}
        c.addCond = Theme.CreateButton(body, COLW - 6, 22, L["Add a condition"] .. "...")
        c.addCond:SetScript("OnClick", function()
            local entries = {}
            for _, g in ipairs(V.CondGroups) do
                local list = {}
                for _, cond in ipairs(condList) do
                    if (cond.group or "other") == g[1] and c.rule.conds[cond.id] == nil then
                        list[#list + 1] = { label = cond.title, on = function() c.rule.conds[cond.id] = true; changed() end }
                    end
                end
                if #list > 0 then
                    entries[#entries + 1] = { header = g[2] }
                    for _, e in ipairs(list) do entries[#entries + 1] = e end
                end
            end
            if #entries > 0 then openMenu(entries, 3, 170, 24) end
        end)
        c.noCond = Theme.CreateFontString(body, 11, "muted")
        c.noCond:SetText(L["No condition: always active."])
        c.eLabel = Theme.CreateSectionLabel(body, L["Elements"])
        c.empty = Theme.CreateFontString(body, 11, "muted")
        c.empty:SetText(L["Drag elements here from the list below."])
        cards[i] = c
        return c
    end

    local function buildPool()
        local p = CreateFrame("Frame", nil, B.frame, "BackdropTemplate")
        Theme.Surface(p, "bg", "border")
        p.title = Theme.CreateFontString(p, 13, "text")
        p.title:SetPoint("TOPLEFT", PADX + 2, -13)
        p.title:SetText(L["Elements without a rule"])
        p.search = Theme.CreateEditBox(p, 200, 22)
        p.search:SetPoint("TOPRIGHT", -PADX, -8)
        p.search:HookScript("OnTextChanged", function(e, user) if user then filter = e:GetText() or ""; update() end end)
        p.frameLabel = Theme.CreateFontString(p, 11, "muted")
        p.frameLabel:SetPoint("TOPLEFT", PADX + 2, -42)
        p.frameLabel:SetText(L["Other addons' frames:"])
        p.nameBox = Theme.CreateEditBox(p, 170, 22)
        p.nameBox:SetPoint("TOPLEFT", PADX + 150, -37)
        p.status = Theme.CreateFontString(p, 11, "remaining")
        p.status:SetPoint("TOPLEFT", PADX + 2, -64)
        p.status:SetPoint("RIGHT", p, "RIGHT", -PADX, 0)
        p.status:SetJustifyH("LEFT")
        p.status:SetWordWrap(false)
        local function report(text) p.status:SetText(text or "") end
        local function addFrame(name)
            if not name or name == "" or name:find("^TemperedWorks") or not CW.Skin.resolve(name) then
                report(name and name ~= "" and format(L["No frame named %s."], name) or L["No named frame found."])
                return
            end
            m:AddCustomFrame(name)
            report(format(L["%s added to the list."], name))
            update()
        end
        p.addBtn = Theme.CreateButton(p, 70, 22, L["Add"])
        p.addBtn:SetPoint("LEFT", p.nameBox, "RIGHT", 6, 0)
        p.addBtn:SetScript("OnClick", function() addFrame((p.nameBox:GetText() or ""):gsub("%s", "")); p.nameBox:SetText("") end)
        p.pickBtn = Theme.CreateButton(p, 190, 22, L["Pick with the mouse"])
        p.pickBtn:SetPoint("LEFT", p.addBtn, "RIGHT", 6, 0)
        local picking
        local function pick(n)
            if n > 0 then
                p.pickBtn.text:SetText(format(L["Pointing in %d..."], n))
                C_Timer.After(1, function() pick(n - 1) end)
                return
            end
            picking = false
            p.pickBtn.text:SetText(L["Pick with the mouse"])
            addFrame(V.frameUnderMouse())
        end
        p.pickBtn:SetScript("OnClick", function() if not picking then picking = true; report(L["Point the mouse at the frame: it is picked in 3 seconds."]); pick(3) end end)
        p.hint = Theme.CreateFontString(p, 11, "muted")
        p.hint:SetPoint("TOPLEFT", PADX + 2, -84)
        p.hint:SetText(L["Drag an element onto a rule. Hover one to see it on screen. Right-click a frame you added to remove it."])
        p:EnableMouse(true)
        p.chips = {}
        pool = p
        return p
    end

    function update()
        tList = V.Targets(db)
        tById = {}
        for _, t in ipairs(tList) do tById[t.id] = t end
        local fold = (CW.Settings and CW.Settings.Fold) or string.lower
        local y = startY
        for i = 1, V.MAX_RULES do
            local r, c = db.rules[i], cards[i]
            if not r then
                if c then c:Hide() end
            else
                c = c or buildCard(i)
                c.rule, c.index = r, i
                c.badge.text:SetText(tostring(i))
                if not c.name:HasFocus() then c.name:SetText(r.name or "") end
                c.on:SetChecked(r.enabled ~= false)
                c.sum:SetText(V.Summary(r, titleOf))
                local isOpen = open[r]
                if isOpen == nil then isOpen = #db.rules == 1 end -- a lone rule starts open
                c.isOpen = isOpen
                c.fold.text:SetText(isOpen and L["Close"] or L["Edit"])
                c.body:SetShown(isOpen and true or false)
                local h = BODY_Y - 2
                if isOpen then
                    c.sActive:SetValue(r.alpha); c.sIdle:SetValue(r.idleAlpha); c.sFade:SetValue(r.fade)
                    c.hover:SetChecked(r.hover)
                    c.mode.text:SetText(r.mode == "any" and L["Any condition"] or L["All conditions"])
                    local usedConds = {}
                    for _, cond in ipairs(condList) do if r.conds[cond.id] ~= nil then usedConds[#usedConds + 1] = cond end end
                    local function cell(k) return ((k - 1) % 3) * COLW, -88 - floor((k - 1) / 3) * ROWH end
                    for k, cond in ipairs(usedConds) do
                        local b = c.tokens[k]
                        if not b then
                            b = Theme.CreateButton(c.body, COLW - 6, 22, "")
                            b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
                            b.dot = b:CreateTexture(nil, "OVERLAY")
                            b.dot:SetSize(6, 6)
                            b.dot:SetPoint("LEFT", 7, 0)
                            b.text:ClearAllPoints(); b.text:SetPoint("LEFT", 18, 0); b.text:SetPoint("RIGHT", -4, 0)
                            b.text:SetJustifyH("LEFT"); b.text:SetWordWrap(false)
                            b:HookScript("OnLeave", function(self) Theme.SetBorderColor(self, self.borderKey or "border") end)
                            b:SetScript("OnClick", function(self, btn)
                                if btn == "RightButton" then c.rule.conds[self.cond.id] = nil
                                else c.rule.conds[self.cond.id] = not c.rule.conds[self.cond.id] end
                                changed()
                            end)
                            c.tokens[k] = b
                        end
                        local must = r.conds[cond.id]
                        b.cond = cond
                        b.text:SetText(must and cond.title or format(L["not %s"], cond.title))
                        b.borderKey = must and "done" or "remaining"
                        Theme.SetBorderColor(b, b.borderKey)
                        b:ClearAllPoints(); b:SetPoint("TOPLEFT", c.body, "TOPLEFT", cell(k))
                        b:Show()
                    end
                    for k = #usedConds + 1, #c.tokens do c.tokens[k]:Hide() end
                    c.addCond:ClearAllPoints(); c.addCond:SetPoint("TOPLEFT", c.body, "TOPLEFT", cell(#usedConds + 1))
                    c.noCond:ClearAllPoints(); c.noCond:SetPoint("LEFT", c.addCond, "RIGHT", 10, 0)
                    c.noCond:SetShown(#usedConds == 0)
                    local condRows = math.ceil((#usedConds + 1) / 3)
                    local eTop = -88 - condRows * ROWH - 10
                    c.eLabel:ClearAllPoints()
                    c.eLabel:SetPoint("TOPLEFT", 0, eTop)
                    local mine = {}
                    for _, t in ipairs(tList) do if r.targets[t.id] then mine[#mine + 1] = t end end
                    c.empty:ClearAllPoints()
                    c.empty:SetPoint("TOPLEFT", 4, eTop - 28)
                    c.empty:SetShown(#mine == 0)
                    local used = layoutChips(c, c.body, mine, 0, eTop - 22)
                    h = BODY_Y + (-eTop) + 22 + used + 8
                    c.body:SetHeight(h - BODY_Y)
                else
                    layoutChips(c, c.body, {}, 0, 0)
                end
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", 24, y)
                c:SetPoint("TOPRIGHT", -24, y)
                c:SetHeight(h)
                c:Show()
                y = y - h - 10
            end
        end
        local p = pool or buildPool()
        local free, want = {}, fold(filter)
        for _, t in ipairs(tList) do
            if not V.Owner(db.rules, t.id) and (want == "" or fold(t.title):find(want, 1, true)) then free[#free + 1] = t end
        end
        local used = layoutChips(p, p, free, PADX, -108)
        p:ClearAllPoints()
        p:SetPoint("TOPLEFT", 24, y - 6)
        p:SetPoint("TOPRIGHT", -24, y - 6)
        local ph = 108 + used + 8
        p:SetHeight(ph)
        p:Show()
        y = y - 6 - ph - 10
        B.y = y
        B.frame.contentHeight = -y + 24
        B.frame:SetHeight(B.frame.contentHeight)
        local st = CW.Settings
        if st and st.updateThumb then st.updateThumb() end
    end

    -- live state: a green dot while the rule is active right now (the page only ticks while it is shown)
    local acc = 0
    B.frame:HookScript("OnUpdate", function(_, dt)
        acc = acc + dt
        if acc < 0.4 then return end
        acc = 0
        local state = V.NewState()
        for _, c in ipairs(cards) do
            local r = c.rule
            if c:IsShown() and r then
                local on = r.enabled ~= false and V.Evaluate(r, state)
                c.dot:SetColorTexture(Theme.Color(on and "done" or "grey"))
                if c.isOpen then
                    for _, b in ipairs(c.tokens) do
                        if b:IsShown() and b.cond then b.dot:SetColorTexture(Theme.Color(state[b.cond.id] and "done" or "grey")) end
                    end
                end
            end
        end
    end)

    m.settingsRefresh = m.settingsRefresh or {}
    m.settingsRefresh[#m.settingsRefresh + 1] = update
    update()
end
