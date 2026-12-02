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
C("afk", { title = L["AFK"], test = function() return UnitIsAFK("player") end })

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

local function over1(f)
    if f.IsMouseOver then
        local ok, v = pcall(f.IsMouseOver, f)
        if ok then return v and true or false end
    end
    return (MouseIsOver and MouseIsOver(f)) and true or false
end
-- the frame or any shown descendant (flyouts / dropdown buttons stick out of the bar's own bounds)
-- shortcut: depth-limited to 3 levels, raise if a flyout is nested deeper
local function over(f, depth)
    if over1(f) then return true end
    depth = depth or 0
    if depth >= 3 or not f.GetChildren then return false end
    for _, c in ipairs({ f:GetChildren() }) do
        if c.IsShown and c:IsShown() and over(c, depth + 1) then return true end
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
end

--- Move the opacities towards their wanted values (called every frame while the module is on).
function M:Animate(dt)
    for f, rec in pairs(applied) do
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

function M:AddCustom(ruleIndex, name)
    local rule = self.db.rules[ruleIndex]
    if not (rule and name and name ~= "") then return false end
    local known = false
    for _, n in ipairs(self.db.custom) do if n == name then known = true end end
    if not known then self.db.custom[#self.db.custom + 1] = name end
    rule.targets["custom:" .. name] = true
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
                    o.GetAlpha and o:GetAlpha() or 1, o.GetEffectiveAlpha and o:GetEffectiveAlpha() or 1, (o.IsShown and o:IsShown()) and "shown" or "hidden"))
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
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br", "minimap", "quests" }) do r.targets[id] = true end end },
    { L["Bars only with a target or in combat"], function(r)
        r.mode = "any"; r.conds.combat = true; r.conds.target = true
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br" }) do r.targets[id] = true end end },
    { L["Hide the chat in combat"], function(r)
        r.conds.combat = false; r.targets.chat = true end },
    { L["Hide the bars when resting or at a fire"], function(r)
        r.conds.resting = false; r.conds.campfire = false
        for _, id in ipairs({ "bar_main", "bar_bl", "bar_br" }) do r.targets[id] = true end end },
}
V.PRESETS = PRESETS

local COLW, ROWH, PADX, PADS = 176, 24, 12, 24

M.def.extra = function(B, m)
    local db = m.db
    local preset = 1
    local cards, update = {}, nil

    local function changed() m:OnOption(); update() end

    B:section(L["New rule"])
    B:row(L["Add a rule"], L["Pick a ready-made rule or start from an empty one; then adjust it below."], function(rw)
        local add = Theme.CreateButton(rw, 60, 22, L["Add"])
        add:SetPoint("RIGHT", 0, 0)
        local pick = Theme.CreateButton(rw, 250, 22, "")
        pick:SetPoint("RIGHT", add, "LEFT", -6, 0)
        local function label() pick.text:SetText(preset == 0 and L["Empty rule"] or PRESETS[preset][1]) end
        label()
        pick:SetScript("OnClick", function() preset = (preset + 1) % (#PRESETS + 1); label() end)
        add:SetScript("OnClick", function()
            if #db.rules >= V.MAX_RULES then return end
            local r = V.NewRule(preset > 0 and PRESETS[preset][1] or nil)
            if preset > 0 then PRESETS[preset][2](r) end
            db.rules[#db.rules + 1] = r
            changed()
        end)
        return add
    end, 330)
    B:section(L["Rules"])
    local startY = B.y

    local function mark(b, on)
        b.on = on
        Theme.SetBorderColor(b, on and "gold" or "border")
    end
    local function keepMark(b) b:HookScript("OnLeave", function(s) Theme.SetBorderColor(s, s.on and "gold" or "border") end) end

    local function buildCard(i)
        local c = CreateFrame("Frame", nil, B.frame, "BackdropTemplate")
        Theme.Surface(c, "bgRow", "border")
        c:Hide()
        c.name = Theme.CreateEditBox(c, 210, 22)
        c.name:SetPoint("TOPLEFT", PADX, -10)
        c.name:SetMaxLetters(40)
        c.name:HookScript("OnEditFocusLost", function(e) local r = db.rules[i]; if r then r.name = e:GetText() end end)
        c.on = Theme.CreateCheckbox(c, L["On"], function(v) db.rules[i].enabled = v; m:OnOption() end)
        c.on:SetPoint("LEFT", c.name, "RIGHT", 40, 0)
        c.mode = Theme.CreateButton(c, 150, 22, "")
        c.mode:SetPoint("LEFT", c.on, "RIGHT", 16, 0)
        c.mode:SetScript("OnClick", function() local r = db.rules[i]; r.mode = r.mode == "any" and "all" or "any"; changed() end)
        c.del = Theme.CreateButton(c, 70, 22, L["Delete"])
        c.del:SetPoint("TOPRIGHT", -PADX, -10)
        c.del:SetScript("OnClick", function() table.remove(db.rules, i); changed() end)
        local function stepper(label, x, minV, maxV, step, set)
            local fs = Theme.CreateFontString(c, 11, "muted")
            fs:SetPoint("TOPLEFT", PADX + x, -42)
            fs:SetText(label)
            local s = Theme.CreateStepper(c, minV, maxV, function(n) set(db.rules[i], n); m:OnOption() end, step)
            s:SetPoint("TOPLEFT", PADX + x, -56)
                return s
        end
        c.sActive = stepper(L["Active opacity (%)"], 0, 0, 100, 5, function(r, n) r.alpha = n end)
        c.sIdle = stepper(L["Idle opacity (%)"], 150, 0, 100, 5, function(r, n) r.idleAlpha = n end)
        c.sFade = stepper(L["Fade (tenths of s)"], 300, 0, 30, 1, function(r, n) r.fade = n end)
        c.hover = Theme.CreateCheckbox(c, L["Reveal on hover"], function(v) db.rules[i].hover = v; m:OnOption() end)
        c.hover:SetPoint("TOPLEFT", PADX + 480, -60)
        c.condLabel = Theme.CreateSectionLabel(c, L["Conditions"])
        c.condLabel:SetPoint("TOPLEFT", PADX, -92)
        c.cbtn = {}
        for k, cond in ipairs(condList) do
            local b = Theme.CreateButton(c, COLW - 6, 22, "")
            b:SetPoint("TOPLEFT", PADX + ((k - 1) % 3) * COLW, -114 - floor((k - 1) / 3) * ROWH)
            keepMark(b)
            b:SetScript("OnClick", function()
                local r = db.rules[i]
                local v = r.conds[cond.id]
                if v == nil then r.conds[cond.id] = true elseif v == true then r.conds[cond.id] = false else r.conds[cond.id] = nil end
                changed()
            end)
            b.cond = cond
            c.cbtn[k] = b
        end
        c.condRows = math.ceil(#condList / 3)
        c.tbtn = {}
        c.tLabel = Theme.CreateSectionLabel(c, L["Elements"])
        cards[i] = c
        return c
    end

    local function stateText(v) return v == true and L["Yes"] or v == false and L["No"] or "-" end

    function update()
        local y = startY
        local list = V.Targets(db)
        for i = 1, V.MAX_RULES do
            local r = db.rules[i]
            local c = cards[i]
            if not r then
                if c then c:Hide() end
            else
                c = c or buildCard(i)
                c.name:SetText(r.name or "")
                c.on:SetChecked(r.enabled ~= false)
                c.mode.text:SetText(r.mode == "any" and L["Any condition"] or L["All conditions"])
                c.sActive:SetValue(r.alpha); c.sIdle:SetValue(r.idleAlpha); c.sFade:SetValue(r.fade)
                c.hover:SetChecked(r.hover)
                for _, b in ipairs(c.cbtn) do
                    local v = r.conds[b.cond.id]
                    b.text:SetText(format("%s: %s", b.cond.title, stateText(v)))
                    mark(b, v ~= nil)
                end
                local tTop = -114 - c.condRows * ROWH - 10
                c.tLabel:ClearAllPoints()
                c.tLabel:SetPoint("TOPLEFT", PADX, tTop)
                for k, t in ipairs(list) do
                    local b = c.tbtn[k]
                    if not b then
                        b = Theme.CreateButton(c, COLW - 6, 22, "")
                        keepMark(b)
                        c.tbtn[k] = b
                    end
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", PADX + ((k - 1) % 3) * COLW, tTop - 22 - floor((k - 1) / 3) * ROWH)
                    b.text:SetText(t.title)
                    local held = r.targets[t.id]
                    mark(b, held)
                    local owner = held and V.RuleFor(db.rules, t.id)
                    b:SetAlpha((held and owner ~= r) and 0.45 or 1) -- held by a rule above this one: that one wins
                    b:SetScript("OnClick", function() r.targets[t.id] = (not r.targets[t.id]) or nil; changed() end)
                    b:Show()
                end
                for k = #list + 1, #c.tbtn do c.tbtn[k]:Hide() end
                local h = -tTop + 22 + math.ceil(#list / 3) * ROWH + 12
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", PADS, y)
                c:SetPoint("TOPRIGHT", -PADS, y)
                c:SetHeight(h)
                c:Show()
                y = y - h - 10
            end
        end
        B.y = y
        B.frame.contentHeight = -y + 24
        B.frame:SetHeight(B.frame.contentHeight)
        local st = CW.Settings
        if st and st.updateThumb then st.updateThumb() end
    end

    m.settingsRefresh = m.settingsRefresh or {}
    m.settingsRefresh[#m.settingsRefresh + 1] = update
    update()
end
