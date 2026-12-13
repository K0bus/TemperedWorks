local ADDON_NAME, CW = ...
local L = CW.L

-- Guides: the one module and the one widget every step-by-step guide shares. A guide (the profession guide, the dungeon guide, the
-- ones to come) is a child module (`def.parent = "Guides"`) that registers its callbacks here (Guides.Register, see
-- UI/GuideWidget.lua for what they are) and keeps its own engine and saved progress; its options live on this page, in this module's
-- settings. Several guides can be running: the widget shows the active one (the last started), a button switches to the other.
local Theme = CW.Theme

local G = CW.Modules.Register("Guides", {
    category = "advisor", order = 4,
    title = L["Guides"],
    desc = L["Step-by-step guides in one widget: profession levelling, dungeon quests and the quests of a zone, each with a waypoint to every step."],
    icon = "list",
    defaults = { waypoint = true, lock = false, background = true, buyMode = "stage", auto = false, zone = true, target = true, groupQuests = false, zoneWorth = 25 },
    charDefaults = { active = nil },
    options = {
        { key = "lock", basic = true, group = L["Guides"], type = "check", label = L["Lock the widget in place"], hint = L["Stops dragging the guide widget. It can still be moved in layout edit mode."] },
        { key = "background", basic = true, group = L["Guides"], type = "check", label = L["Show the background"], hint = L["Off: the widget is transparent (text and buttons only)."] },
        { key = "waypoint", group = L["Guides"], type = "check", label = L["Set a waypoint for each step"], hint = L["Marks the next step on the map (needs Questie for NPC positions)."] },
        { key = "buyMode", basic = true, group = L["Profession guide"], type = "choice", label = L["Buying mode"],
          hint = L["How the guide groups what you buy: by recipe step, by stage (the skills between two profession ranks) or for the whole route in one go. Changing it rebuilds the guide."],
          choices = { { "step", L["Each recipe step"] }, { "stage", L["Each stage (between two ranks)"] }, { "route", L["The whole route"] } } },
        { key = "auto", basic = true, group = L["Guides"], type = "check", label = L["Take and hand in the guide's quests automatically"],
          hint = L["Accepts and hands in only the quests of the running guide when you talk to their NPC (hold Shift to do it by hand). Does nothing while the Comfort option for every quest is on."] },
        { key = "target", basic = true, group = L["Dungeon guide"], type = "check", label = L["Show the target button"],
          hint = L["A button that targets the creature of the step (to kill, or the quest giver) and marks it: a skull to kill, a star for a quest giver."] },
        { key = "groupQuests", basic = true, group = L["Zone guide"], type = "check", label = L["Include group quests"],
          hint = L["Off: the zone guide leaves out the quests marked for a group (elite creatures). Dungeon quests are always left out. Applies to the next guide started."] },
        { key = "zoneWorth", group = L["Zone guide"], type = "number", min = 0, max = 100, step = 5, label = L["Minimum worth of a quest (% of the zone's median)"],
          hint = L["XP for the distance walked: a quest whose XP per yard is under this share of the zone's typical quest is left out, unless it opens a chain worth it. 0: every quest. Applies to the next guide started."] },
        { key = "zone", basic = true, group = L["Dungeon guide"], type = "check", label = L["Show the objective area on the map"],
          hint = L["Draws, on the world map, the area where the current step's creatures or objects are found, in the accent colour (needs Questie)."] },
    },
})
CW.Guides = G

local providers = {} -- { mod, o } in registration order
G.providers = providers
local W -- the widget, made when the first guide shows

--- A guide module hands over its callbacks (the GuideWidget options, plus `hideExtra()` and `onWidget(w)`, see below).
function G.Register(mod, o)
    for _, p in ipairs(providers) do if p.mod == mod then p.o = o; return end end
    providers[#providers + 1] = { mod = mod, o = o }
end

local function running(p) return p.mod.enabled and p.o.steps() ~= nil end

--- The guide shown: the one last started when it still runs, else the first that does.
function G.Active()
    local name = G.cdb and G.cdb.active
    for _, p in ipairs(providers) do if p.mod.name == name and running(p) then return p end end
    for _, p in ipairs(providers) do if running(p) then return p end end
end

local function count() local n = 0; for _, p in ipairs(providers) do if running(p) then n = n + 1 end end; return n end

--- Make guide module `mod` the one shown (called when it starts) and redraw.
function G:Activate(mod)
    self.cdb.active = mod.name
    self:Refresh()
end

--- The next running guide (the switch button).
function G:Cycle()
    local act = G.Active()
    local list = {}
    for _, p in ipairs(providers) do if running(p) then list[#list + 1] = p end end
    for i, p in ipairs(list) do if p == act then self.cdb.active = list[i % #list + 1].mod.name; break end end
    self:Refresh()
end

local function activeOpts() local p = G.Active(); return p and p.o end

local function create()
    local extra = {}
    for _, p in ipairs(providers) do for _, e in ipairs(p.o.extra or {}) do extra[#extra + 1] = e end end
    extra[#extra + 1] = { key = "swap", icon = "arrow", tip = L["Switch to the other guide"], onClick = function() G:Cycle() end }
    W = CW.GuideWidget.Create(G, {
        id = "guide", label = L["Guides"], x = 20, y = -240, width = 280, iconSize = 32,
        steps = function() local o = activeOpts(); return o and o.steps() end,
        index = function() local o = activeOpts(); return o and o.index() end,
        title = function(i, n) local o = activeOpts(); return o and o.title(i, n) or "" end,
        describe = function(step) local o = activeOpts(); return o and o.describe(step) or "" end,
        hint = function(step) local o = activeOpts(); if o and o.hint then return o.hint(step) end end,
        icon = function(step) local o = activeOpts(); return o and o.icon(step) end,
        listIcon = function(step) local o = activeOpts(); return o and o.listIcon and o.listIcon(step) end,
        canMap = function(step) local o = activeOpts(); if not o then return false end if o.canMap then return o.canMap(step) end return true end,
        onMove = function(d) local o = activeOpts(); if o then o.onMove(d) end end,
        onJump = function(i) local o = activeOpts(); if o then o.onJump(i) end end,
        onMap = function() local o = activeOpts(); if o and o.onMap then o.onMap() end end,
        onStop = function() local o = activeOpts(); if o then o.onStop() end end,
        -- the card is the step's button: the profession guide's does what the step asks (a secure macro), the others mark the step on the map
        card = {
            click = function() local o = activeOpts(); if not o then return end if o.card then o.card.click() elseif o.onMap then o.onMap() end end,
            tip = function() local o = activeOpts(); if not o then return nil end if o.card then return o.card.tip() end return L["Click to mark this step on the map."] end,
        },
        extra = extra,
        after = function(step)
            local act = G.Active()
            for _, p in ipairs(providers) do if p ~= act and p.o.hideExtra then p.o.hideExtra() end end -- only the shown guide's buttons
            if act and act.o.after then act.o.after(step) end
            W.extra.swap.setShown(count() > 1)
        end,
    })
    G.W = W
    for _, p in ipairs(providers) do if p.o.onWidget then p.o.onWidget(W) end end
    W:ApplyLook()
end

--- Redraw the widget (made on first use); it hides itself when no guide runs.
function G:Refresh()
    if not self.enabled then return end
    if not W then
        if not G.Active() then return end
        create()
    end
    W:Refresh()
end

function G:ToggleList() if W then W:ToggleList() end end
function G:RefreshList() if W then W:RefreshList() end end

function G:OnEnable() self:Refresh() end
function G:OnDisable() if W then W.box:Hide() end end

--- A setting changed: the look, then the guides that care (the buying mode rebuilds the profession guide...).
function G:OnOption(key)
    if W then W:ApplyLook() end
    for _, p in ipairs(providers) do
        if p.mod.OnOption and p.mod.enabled then p.mod:OnOption(key) end
    end
end
