local ADDON_NAME, CW = ...
local L = CW.L

-- Specs: the player's talent groups (Forever: classic dual spec, a primary and a secondary group) as declared specs.
-- Each group has a name, a play focus (what the built-in score weighs) and the Pawn scales it uses, one of them the main
-- scale for PvE and one for PvP. Detected from the game where it says something (the role of the group's
-- specialization), then corrected by the player. The Gear module judges items for the active spec and keeps the pieces
-- another tracked spec would use.
--   S.Active() -> group index        S.Focus(i) -> focus key       S.Scales(i) -> set of scale names or nil (= all)
--   S.MainScale(i, ctx)              S.Context() -> "pve"|"pvp"    S.Tracked() -> { group indices, active first }
--   S.Label(i)                       S.Listen(fn): fn(why) after a change of group, context or settings
local format = string.format
local GS = CW.GearScore

local S = CW.Modules.Register("Specs", {
    category = "items",
    title = L["Specializations"],
    desc = L["Your talent groups (dual spec): the focus and the Pawn scales of each, so gear is judged for the spec you play and kept for the other one."],
    charDefaults = { groups = {}, context = "auto" }, -- groups[i] = { name, focus, scales, main, track, set, preset, route, imbueMain, imbueOff, shield }
    defaults = { notify = true },
    subpages = { -- the editor of the talent groups (rebuilt when Pawn's scale list changes)
        { title = L["Talent groups"], icon = "list", extra = true,
          stale = function() local g = CW.Modules.Get("Gear"); return g and g.ScalesSig and g.ScalesSig() ~= CW.Specs.scalesBuilt end,
          desc = L["The name, focus and Pawn scales of each talent group, and the PvE / PvP context."] },
    },
    options = {
        { key = "notify", basic = true, group = L["Specializations"], type = "check", label = L["Notify on spec change"],
          hint = L["A notification names the spec and the scale now used to judge gear."] },
    },
})
CW.Specs = S

local function playerClass() local _, c = UnitClass("player"); return c end

----------------------------------------------------------------------
-- Pure rules (tested offline)
----------------------------------------------------------------------
-- Focus of each talent tree, in the game's tree order (used when the game gives a tree index but no role).
S.TREE_FOCUS = {
    WARRIOR = { "melee", "melee", "tank" }, PALADIN = { "healer", "tank", "melee" }, HUNTER = { "hunter", "hunter", "hunter" },
    ROGUE = { "melee", "melee", "melee" }, PRIEST = { "healer", "healer", "caster" }, SHAMAN = { "caster", "melee", "healer" },
    MAGE = { "caster", "caster", "caster" }, WARLOCK = { "caster", "caster", "caster" }, DRUID = { "caster", "melee", "healer" },
}

-- Focus of each classic talent tree by its skill line (TraitGroupDisplayInfo.skillLineID): language independent, and safe
-- whatever order the client lists the trees in. Feral counts as melee (a bear tank sets "tank" by hand).
S.SKILL_FOCUS = {
    [26] = "melee", [256] = "melee", [257] = "tank",            -- Warrior: Arms, Fury, Protection
    [594] = "healer", [267] = "tank", [184] = "melee",          -- Paladin: Holy, Protection, Retribution
    [50] = "hunter", [163] = "hunter", [51] = "hunter",         -- Hunter
    [253] = "melee", [38] = "melee", [39] = "melee",            -- Rogue
    [613] = "healer", [56] = "healer", [78] = "caster",         -- Priest: Discipline, Holy, Shadow
    [375] = "caster", [373] = "melee", [374] = "healer",        -- Shaman: Elemental, Enhancement, Restoration
    [237] = "caster", [8] = "caster", [6] = "caster",           -- Mage
    [355] = "caster", [354] = "caster", [593] = "caster",       -- Warlock
    [574] = "caster", [134] = "melee", [573] = "healer",        -- Druid: Balance, Feral, Restoration
}

--- The tree with the most points: { name, focus, points, index } or nil (no point spent, or a tie at the top).
--- trees = { { name, skill, order, points } } in any order; `index` = rank of the tree by `order` (the class's tree order).
function S.FocusFromTrees(class, trees)
    if not trees or #trees == 0 then return nil end
    local sorted = {}
    for _, t in ipairs(trees) do sorted[#sorted + 1] = t end
    table.sort(sorted, function(a, b) return (a.order or 0) < (b.order or 0) end)
    local best, idx, tie
    for i, t in ipairs(sorted) do
        if (t.points or 0) > 0 then
            if not best or t.points > best.points then best, idx, tie = t, i, false
            elseif t.points == best.points then tie = true end
        end
    end
    if not best or tie then return nil end
    local focus = S.SKILL_FOCUS[best.skill] or (S.TREE_FOCUS[class] or {})[idx]
    return { name = best.name, focus = focus, points = best.points, index = idx }
end

--- Focus from a specialization's role ("DAMAGER", "HEALER", "TANK") and primary stat (4 = intellect). nil when unknown.
function S.FocusFromRole(class, role, primaryStat)
    if role == "HEALER" then return "healer" elseif role == "TANK" then return "tank" end
    if role ~= "DAMAGER" then return nil end
    if class == "HUNTER" then return "hunter" end
    return primaryStat == 4 and "caster" or "melee"
end

--- "pve" or "pvp": the player's choice, else PvP in a battleground, an arena or with War Mode on.
function S.ResolveContext(setting, instanceKind, warMode)
    if setting == "pve" or setting == "pvp" then return setting end
    if instanceKind == "pvp" or instanceKind == "arena" or warMode then return "pvp" end
    return "pve"
end

--- The scale that gives the shown gain: the main one of the context, else the PvE one, when it is still linked.
function S.PickMain(profile, ctx)
    local scales, main = profile.scales or {}, profile.main or {}
    local m = main[ctx]
    if m and scales[m] then return m end
    m = main.pve
    if m and scales[m] then return m end
    return nil
end

----------------------------------------------------------------------
-- Game reads (guarded: what Forever returns in dual spec is checked with /tw spec)
----------------------------------------------------------------------
local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = { pcall(fn, ...) }
    if not r[1] then return nil end
    return unpack(r, 2)
end

function S.Active()
    if S.forced then return S.forced end -- tests
    local SI = C_SpecializationInfo
    local g = SI and call(SI.GetActiveSpecGroup, false, false)
    return (type(g) == "number" and g >= 1) and g or 1
end

--- How many talent groups the character has (2 once dual spec is learned).
function S.NumGroups()
    if S.forcedGroups then return S.forcedGroups end -- tests
    local n = call(GetNumSpecGroups, false, false)
    if type(n) == "number" and n >= 1 then return n end
    local act = S.Active()
    if act >= 2 then return act end
    local SI = C_SpecializationInfo
    local cfg = SI and call(SI.GetCombatConfigIDForSpecGroup, 2)
    return (type(cfg) == "number" and cfg > 0) and 2 or 1
end

--- Points spent in each talent tree of a group: { { groupID, name, skill, order, points } } or nil. Forever keeps the
--- three classic trees as groups of one trait tree (TraitNodeInfo.groupIDs); each talent group has its own config.
function S.TreePoints(group)
    local SI, T = C_SpecializationInfo, C_Traits
    if not (SI and T) then return nil end
    local cfg = call(SI.GetCombatConfigIDForSpecGroup, group)
    local info = type(cfg) == "number" and call(T.GetConfigInfo, cfg)
    local treeID = type(info) == "table" and info.treeIDs and info.treeIDs[1]
    local groups = treeID and call(T.GetGroupDisplayInfoByTreeID, treeID)
    if type(groups) ~= "table" or #groups == 0 then return nil end
    local trees, byID = {}, {}
    for _, g in ipairs(groups) do
        local t = { groupID = g.groupID, name = g.displayName, skill = g.skillLineID, order = g.orderIndex, points = 0 }
        trees[#trees + 1] = t
        byID[g.groupID] = t
    end
    for _, node in ipairs(call(T.GetTreeNodes, treeID) or {}) do
        local ni = call(T.GetNodeInfo, cfg, node)
        local r = type(ni) == "table" and (ni.ranksPurchased or ni.currentRank) or 0
        if r > 0 then
            for _, gid in ipairs(ni.groupIDs or {}) do
                local t = byID[gid]
                if t then t.points = t.points + r end
            end
        end
    end
    return trees
end

S.detected = {}
--- What the game says about a group: { name, focus, points? } or false. Cached until the talents change. The tree with
--- the most points first; the game's specialization only when the class has several (Forever gives each class a single
--- one, "Shaman", the same for both groups).
function S.Detect(group)
    local d = S.detected[group]
    if d ~= nil then return d end
    d = false
    local class = playerClass()
    local t = S.FocusFromTrees(class, S.TreePoints(group))
    if t and t.focus then
        d = { name = t.name, focus = t.focus, points = t.points }
    else
        local SI = C_SpecializationInfo
        local classID = select(3, UnitClass("player"))
        local nSpecs = SI and classID and call(SI.GetNumSpecializationsForClassID, classID)
        local idx = (type(nSpecs) == "number" and nSpecs > 1) and call(SI.GetSpecialization, false, false, group)
        if type(idx) == "number" and idx >= 1 and idx <= 4 then
            local _, name, _, icon, role, stat = call(SI.GetSpecializationInfo, idx, false, false, nil, nil, group)
            local focus = S.FocusFromRole(class, role, stat) or (S.TREE_FOCUS[class] or {})[idx]
            if focus then d = { name = type(name) == "string" and name ~= "" and name or nil, focus = focus } end
        end
    end
    S.detected[group] = d
    return d
end

----------------------------------------------------------------------
-- Declared specs
----------------------------------------------------------------------
--- The saved profile of a group: { name, focus, scales = set, main = { pve, pvp }, track }.
function S.Profile(i)
    local groups = S.cdb and S.cdb.groups
    if not groups then return { focus = "auto", scales = {}, main = {} } end
    local p = groups[i]
    if not p then p = { focus = "auto", scales = {}, main = {} }; groups[i] = p end
    p.scales, p.main = p.scales or {}, p.main or {}
    return p
end

function S.Focus(i)
    i = i or S.Active()
    local want = S.Profile(i).focus
    if not want or want == "auto" then
        local d = S.Detect(i)
        want = d and d.focus or "auto"
    end
    return GS.Focus(playerClass(), want)
end

--- Linked Pawn scales of a group (set), nil when none is linked (every scale counts, as without this module).
function S.Scales(i)
    local sc = S.Profile(i or S.Active()).scales
    return next(sc) and sc or nil
end

function S.MainScale(i, ctx)
    return S.PickMain(S.Profile(i or S.Active()), ctx or S.Context())
end

local function instanceKind()
    if type(IsInInstance) ~= "function" then return nil end
    local _, kind = IsInInstance() -- (`IsInInstance and IsInInstance()` would keep only the first value)
    return kind
end

function S.Context()
    local kind = instanceKind()
    local war = C_PvP and call(C_PvP.IsWarModeActive)
    return S.ResolveContext(S.cdb and S.cdb.context, kind, war)
end

--- Is the gear of this group kept (never sold, marked)? The active group always; another one when it exists or was set up.
function S.IsTracked(i)
    if i == S.Active() then return true end
    local p = S.cdb and S.cdb.groups and S.cdb.groups[i]
    if p and p.track ~= nil then return p.track and true or false end
    if i <= S.NumGroups() then return true end
    return p and (next(p.scales or {}) ~= nil or (p.focus and p.focus ~= "auto")) and true or false
end

function S.Tracked()
    local act = S.Active()
    local out = { act }
    for i = 1, math.max(S.NumGroups(), 2) do
        if i ~= act and S.IsTracked(i) then out[#out + 1] = i end
    end
    return out
end

function S.Label(i)
    local p = S.Profile(i)
    if p.name and p.name ~= "" then return p.name end
    local d = S.Detect(i)
    return d and d.name or format(L["Spec %d"], i)
end

----------------------------------------------------------------------
-- Changes
----------------------------------------------------------------------
S.listeners = {}
function S.Listen(fn) S.listeners[#S.listeners + 1] = fn end

function S.Fire(why)
    for _, fn in ipairs(S.listeners) do
        local ok, err = pcall(fn, why)
        if not ok and geterrorhandler then geterrorhandler()(err) end
    end
end

--- Settings changed (editor, command): tell the listeners now.
function S.Changed() S.Fire("settings") end

local FOCUS_LABEL
function S.FocusLabel(f)
    FOCUS_LABEL = FOCUS_LABEL or { auto = L["Automatic"], melee = L["Melee"], caster = L["Caster"], healer = L["Healer"],
        tank = L["Tank"], hunter = L["Hunter"] }
    return FOCUS_LABEL[f] or tostring(f)
end

function S:Check(quiet)
    local act, ctx = S.Active(), S.Context()
    local sig = act .. ":" .. ctx .. ":" .. S.Focus(1) .. ":" .. S.Focus(2) -- talents spent can change a group's focus
    if sig == self.sig then return end
    local groupChanged = self.sig ~= nil and self.lastGroup ~= act
    self.sig, self.lastGroup = sig, act
    S.Fire(groupChanged and "group" or "context")
    if quiet or not groupChanged then return end
    local main = S.MainScale(act, ctx)
    local gear = CW.Modules.Get("Gear")
    local scaleText = main and gear and gear.ScaleLabel and gear.ScaleLabel(main) or S.FocusLabel(S.Focus(act))
    local text = format(L["Gear is now judged with %s."], scaleText)
    local set = S.SetFor(act)
    if set and not set.equipped then -- proposed, never forced: a click on the notification equips it
        CW.Toast.Show({ key = "spec-change", title = format(L["Spec: %s"], S.Label(act)), duration = 20,
            text = text .. "\n" .. format(L["Click: equip the set %s."], set.name), onClick = function() S.EquipSet(set.id) end })
    elseif self.db.notify then
        CW.Toast.Show({ key = "spec-change", title = format(L["Spec: %s"], S.Label(act)), duration = 6, text = text })
    end
    local preset = S.Profile(act).preset
    local P = CW.Presets
    if preset and P and P.Load and P.Load(preset) then
        CW.Toast.Show({ key = "spec-preset", title = format(L["Layout preset: %s"], preset), duration = 20,
            text = L["Click to apply it (then /reload)."], onClick = function()
                local data = P.Load(preset)
                if data then P.Apply(data) end
            end })
    end
end

----------------------------------------------------------------------
-- Equipment sets (the game's manager) tied to a talent group
----------------------------------------------------------------------
--- The character's equipment sets: { { id, name, equipped } } sorted by name; empty without the manager.
function S.Sets()
    local E, out = C_EquipmentSet, {}
    if not (E and E.GetEquipmentSetIDs and E.GetEquipmentSetInfo) then return out end
    local ids = call(E.GetEquipmentSetIDs) or {}
    for _, id in ipairs(ids) do
        local ok, name, _, _, equipped = pcall(E.GetEquipmentSetInfo, id)
        if ok and name then out[#out + 1] = { id = id, name = name, equipped = equipped and true or false } end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

--- The set tied to talent group `i` ({ id, name, equipped }), or nil (none chosen, or deleted since).
function S.SetFor(i)
    local id = S.Profile(i).set
    if not id then return nil end
    for _, s in ipairs(S.Sets()) do if s.id == id then return s end end
end

--- Equip a set now, or when the fight ends (the game refuses gear swaps in combat).
function S.EquipSet(id)
    if InCombatLockdown and InCombatLockdown() then
        S.pendingSet = id
        print("|cffd4af37TemperedWorks:|r " .. L["The set will be equipped after combat."])
        return
    end
    S.pendingSet = nil
    if C_EquipmentSet and C_EquipmentSet.UseEquipmentSet then pcall(C_EquipmentSet.UseEquipmentSet, id) end
end

local function talentsChanged(self)
    S.detected = {}
    if self.checkPending or not C_Timer then return self:Check() end
    self.checkPending = true
    C_Timer.After(0.3, function() self.checkPending = false; if self.enabled then self:Check() end end)
end
S:On("ACTIVE_TALENT_GROUP_CHANGED", talentsChanged)
S:On("PLAYER_SPECIALIZATION_CHANGED", function(self, _, unit) if unit == nil or unit == "player" then talentsChanged(self) end end)
S:On("ACTIVE_PLAYER_SPECIALIZATION_CHANGED", talentsChanged)
S:On("PLAYER_TALENT_UPDATE", talentsChanged)
S:On("TRAIT_CONFIG_UPDATED", talentsChanged)
S:On("PLAYER_ENTERING_WORLD", function(self) S.detected = {}; self:Check(true) end)
S:On("ZONE_CHANGED_NEW_AREA", function(self) self:Check() end)
S:On("PLAYER_FLAGS_CHANGED", function(self, _, unit) if unit == "player" then self:Check() end end) -- War Mode
S:On("PLAYER_REGEN_ENABLED", function() if S.pendingSet then S.EquipSet(S.pendingSet) end end)

function S:OnEnable() self.sig = nil; self:Check(true); S.Fire("enabled") end
function S:OnDisable() self.sig = nil; S.Fire("disabled") end

----------------------------------------------------------------------
-- /tw spec: what the game returns (to check detection on Forever) and the context switch
----------------------------------------------------------------------
local function show(v)
    if type(v) == "string" then return '"' .. v .. '"' end
    return tostring(v)
end

CW.Modules.RegisterCommand(S, "spec", function(self, arg, _, say)
    if arg == "pve" or arg == "pvp" or arg == "auto" then
        self.cdb.context = arg
        say(format(L["Gear context: %s (now %s)."], arg, S.Context():upper()))
        self:Check(true); S.Changed()
        return
    end
    local SI, CT = C_SpecializationInfo, C_ClassTalents
    say(format("class %s | groups %s (GetNumSpecGroups %s) | active %s (GetActiveSpecGroup %s)", tostring(playerClass()),
        tostring(S.NumGroups()), type(GetNumSpecGroups) == "function" and show(call(GetNumSpecGroups, false, false)) or "absent",
        tostring(S.Active()), SI and show(call(SI.GetActiveSpecGroup, false, false)) or "absent"))
    say(format("GetPrimaryTalentTree %s | C_ClassTalents.GetActiveConfigID %s | GetNumSpecializations %s",
        type(GetPrimaryTalentTree) == "function" and show(call(GetPrimaryTalentTree)) or "absent",
        CT and show(call(CT.GetActiveConfigID)) or "absent",
        SI and show(call(SI.GetNumSpecializationsForClassID, select(3, UnitClass("player"))) ) or "absent"))
    S.detected = {}
    for g = 1, 2 do
        local idx = SI and call(SI.GetSpecialization, false, false, g)
        local id, name, _, _, role, stat = nil, nil, nil, nil, nil, nil
        if type(idx) == "number" then id, name, _, _, role, stat = call(SI.GetSpecializationInfo, idx, false, false, nil, nil, g) end
        say(format("group %d: GetSpecialization %s | info id %s name %s role %s stat %s | combat config %s", g, show(idx),
            show(id), show(name), show(role), show(stat), SI and show(call(SI.GetCombatConfigIDForSpecGroup, g)) or "absent"))
        local trees, parts = S.TreePoints(g), {}
        for _, t in ipairs(trees or {}) do
            parts[#parts + 1] = format("%s[skill %s order %s group %s]=%d", tostring(t.name), tostring(t.skill), tostring(t.order), tostring(t.groupID), t.points)
        end
        say(format("  trees: %s", trees and table.concat(parts, " ") or "none (no config, tree or groups)"))
        local p, d = S.Profile(g), S.Detect(g)
        local scales = {}
        for sc in pairs(p.scales) do scales[#scales + 1] = sc end
        table.sort(scales)
        say(format("  -> %s | tracked %s | detected %s | focus %s (set %s) | scales [%s] | main PvE %s PvP %s", S.Label(g),
            tostring(S.IsTracked(g)), d and show(d.focus) or "no", S.Focus(g), tostring(p.focus), table.concat(scales, ", "),
            tostring(p.main.pve), tostring(p.main.pvp)))
    end
    local kind = instanceKind()
    say(format("context %s (setting %s, instance %s, war mode %s)", S.Context(), tostring(self.cdb.context), show(kind),
        C_PvP and show(call(C_PvP.IsWarModeActive)) or "absent"))
end)

----------------------------------------------------------------------
-- Settings page: one block per talent group, then the context
----------------------------------------------------------------------
local function cycle(list, cur)
    for i, v in ipairs(list) do if v == cur then return list[i % #list + 1] end end
    return list[1]
end

function S.ClassFoci()
    local c = GS.CLASS[playerClass()]
    local out = { "auto" }
    for _, f in ipairs(c and c.allowed or GS.FOCI) do out[#out + 1] = f end
    return out
end

S.def.extra = function(B, m)
    local Theme = CW.Theme
    local refresh = {}
    local function redraw() for _, fn in ipairs(refresh) do fn() end end
    local gear = CW.Modules.Get("Gear")
    local pawn = gear and gear:UsePawn()
    local scales = pawn and gear.PawnScales() or {}
    S.scalesBuilt = gear and gear.ScalesSig and gear.ScalesSig() or nil
    local act, nGroups = S.Active(), S.NumGroups()
    for g = 1, 2 do
        local p = S.Profile(g)
        local title = format(L["Talent group %d"], g)
        if g == act then title = title .. " - " .. L["active"] elseif g > nGroups then title = title .. " - " .. L["not learned yet"] end
        B:section(title)
        local d = S.Detect(g)
        B:row(L["Detected"], d and format("%s (%s)", d.name or "?", S.FocusLabel(d.focus or "auto")) or L["The game says nothing about this group: set it below."], function(rw)
            return Theme.CreateFontString(rw, 11, "muted")
        end)
        B:row(L["Name"], L["Shown in notifications and on gear. Empty: the name the game gives."], function(rw)
            local box = Theme.CreateEditBox(rw, 170, 20)
            box:SetMaxLetters(24)
            box:SetPoint("RIGHT", 0, 0)
            local function commit()
                local t = (box:GetText() or ""):match("^%s*(.-)%s*$")
                p.name = t ~= "" and t or nil
                box:SetText(p.name or "")
                S.Changed()
            end
            box:SetScript("OnEditFocusLost", function(self_) Theme.SetBorderColor(self_, "border"); self_:HighlightText(0, 0); commit() end)
            box:SetScript("OnEnterPressed", function(self_) self_:ClearFocus() end)
            box:SetText(p.name or "")
            return box
        end)
        B:row(L["Play focus"], L["What the built-in score weighs for this spec (without Pawn, or with no scale linked). Automatic uses what the game says, else your class default."], function(rw)
            local btn = Theme.CreateButton(rw, 170, 22, "")
            local function lbl()
                local f = p.focus or "auto"
                btn.text:SetText(f == "auto" and format("%s (%s)", L["Automatic"], S.FocusLabel(S.Focus(g))) or S.FocusLabel(f))
            end
            btn:SetScript("OnClick", function() p.focus = cycle(S.ClassFoci(), p.focus or "auto"); lbl(); S.Changed() end)
            btn:SetPoint("RIGHT", 0, 0)
            refresh[#refresh + 1] = lbl
            lbl()
            return btn
        end)
        if g ~= act then
            B:row(L["Keep its gear"], L["Pieces this spec would use are never offered for sale."], function(rw)
                local cb = Theme.CreateCheckbox(rw, nil, function(on) p.track = on and true or false; S.Changed() end)
                cb:SetPoint("RIGHT", 0, 0)
                cb:SetChecked(S.IsTracked(g))
                return cb
            end)
        end
        -- what follows the group: a dropdown per item ("" = none / the module's own setting)
        local function dropRow(label, hint, choices, get, put)
            B:row(label, hint, function(rw)
                local dd = Theme.CreateDropdown(rw, 170, choices, function(v) put(v); S.Changed() end)
                dd:SetPoint("RIGHT", 0, 0)
                refresh[#refresh + 1] = function() dd:SetValue(get()) end
                return dd
            end)
        end
        dropRow(L["Equipment set"], L["Offered when you switch to this group: a click on the notification equips it."], function()
            local out = { { "", L["None"] } }
            for _, s in ipairs(S.Sets()) do out[#out + 1] = { s.id, s.name } end
            return out
        end, function() return p.set or "" end, function(v) p.set = v ~= "" and v or nil end)
        if CW.Presets then
            dropRow(L["Layout preset"], L["Offered when you switch to this group (applying a preset needs /reload)."], function()
                local out = { { "", L["None"] } }
                for _, n in ipairs(CW.Presets.Names()) do out[#out + 1] = { n, n } end
                return out
            end, function() return p.preset or "" end, function(v) p.preset = v ~= "" and v or nil end)
        end
        local TRm = CW.TalentRoutes
        if TRm and TRm.Profiles then
            dropRow(L["Talent route"], L["The route the talent window follows while this group is active."], function()
                local out = { { "", L["(no route)"] } }
                for _, r in ipairs(TRm.Profiles()) do out[#out + 1] = { r.id, r.p.name or r.id } end
                return out
            end, function()
                if p.route == nil then local m2 = CW.Modules.Get("TalentRoutes"); return m2 and m2.cdb and m2.cdb.active or "" end
                return p.route or ""
            end, function(v) p.route = v ~= "" and v or false end)
        end
        if playerClass() == "SHAMAN" then
            local IMBUES = { { "", L["Buff reminder setting"] }, { "windfury", L["Windfury Weapon"] }, { "flametongue", L["Flametongue Weapon"] },
                { "rockbiter", L["Rockbiter Weapon"] }, { "frostbrand", L["Frostbrand Weapon"] } }
            dropRow(L["Elemental shield"], L["The shield the buff reminder asks for with this group. Automatic: Water Shield for a healer, else Lightning Shield."],
                function() return { { "", L["Automatic"] }, { "lightning", L["Lightning Shield"] }, { "water", L["Water Shield"] } } end,
                function() return p.shield or "" end, function(v) p.shield = v ~= "" and v or nil end)
            for _, k in ipairs({ "imbueMain", "imbueOff" }) do
                dropRow(k == "imbueMain" and L["Main-hand imbue"] or L["Off-hand imbue"], L["What the buff reminder casts with this group."],
                    function() return IMBUES end, function() return p[k] or "" end, function(v) p[k] = v ~= "" and v or nil end)
            end
        end
        if pawn then
            for _, sc in ipairs(scales) do
                B:row(sc.label, nil, function(rw)
                    local cb = Theme.CreateCheckbox(rw, nil, function(on)
                        p.scales[sc.name] = on or nil
                        if not on then
                            if p.main.pve == sc.name then p.main.pve = nil end
                            if p.main.pvp == sc.name then p.main.pvp = nil end
                        end
                        redraw(); S.Changed()
                    end)
                    cb:SetPoint("RIGHT", 0, 0)
                    local btns = {}
                    local prev = cb
                    for _, ctx in ipairs({ "pvp", "pve" }) do
                        local b = Theme.CreateButton(rw, 64, 20, ctx == "pve" and L["Main PvE"] or L["Main PvP"])
                        b:SetPoint("RIGHT", prev, "LEFT", prev == cb and -12 or -4, 0)
                        b:SetScript("OnClick", function()
                            if p.main[ctx] == sc.name then p.main[ctx] = nil
                            else p.main[ctx] = sc.name; p.scales[sc.name] = true end
                            redraw(); S.Changed()
                        end)
                        b:SetScript("OnEnter", function(self_)
                            GameTooltip:SetOwner(self_, "ANCHOR_TOP")
                            GameTooltip:SetText(ctx == "pve" and L["The scale that gives the gain shown in PvE."] or L["The scale that gives the gain shown in PvP (battlegrounds, arenas, War Mode)."], 1, 1, 1, 1, true)
                            GameTooltip:Show()
                        end)
                        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                        btns[ctx], prev = b, b
                    end
                    refresh[#refresh + 1] = function()
                        cb:SetChecked(p.scales[sc.name] and true or false)
                        for ctx, b in pairs(btns) do
                            local on = p.main[ctx] == sc.name
                            Theme.SetBorderColor(b, on and "gold" or "border")
                            b.text:SetTextColor(Theme.Color(on and "goldBright" or "muted"))
                        end
                    end
                    return cb
                end, 190)
            end
        end
    end
    B:section(L["PvE / PvP"])
    B:row(L["Gear context"], L["Which main scale is used. Automatic: PvP in battlegrounds, arenas and with War Mode on, PvE elsewhere."], function(rw)
        local btn = Theme.CreateButton(rw, 170, 22, "")
        local names = { auto = L["Automatic"], pve = L["PvE"], pvp = L["PvP"] }
        local function lbl()
            local c = m.cdb.context or "auto"
            btn.text:SetText(c == "auto" and format("%s (%s)", names.auto, names[S.Context()]) or names[c])
        end
        btn:SetScript("OnClick", function() m.cdb.context = cycle({ "auto", "pve", "pvp" }, m.cdb.context or "auto"); lbl(); m:Check(true); S.Changed() end)
        btn:SetPoint("RIGHT", 0, 0)
        refresh[#refresh + 1] = lbl
        lbl()
        return btn
    end)
    if not pawn then
        B:row(L["Pawn is not installed"], L["Each spec is judged with the built-in score of its focus. With Pawn, you can link scales to each spec."], function(rw)
            return Theme.CreateFontString(rw, 11, "muted")
        end)
    end
    redraw()
end
