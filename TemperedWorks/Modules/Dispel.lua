local ADDON_NAME, CW = ...
local L = CW.L

-- Dispel tracker, in the spirit of Decursive: a small grid with one cell per group member. A cell lights up in the colour of the
-- debuff's dispel type (magic blue, curse purple, disease brown, poison green) while the member carries one you can dispel, shows the
-- debuff's icon, and a click (left or right) casts your dispel on that member: a macro tries each of your dispels, the one that fits
-- the debuff goes off (shift or ctrl + left click targets). Built for this client, where addon code cannot read other units' auras in combat: the colour and the icon are drawn
-- by the game's aura display (CW.DispelGlow, CW.AuraGroup), the cells come from a secure group header (the game creates and fills them,
-- in combat too), and our code only describes them out of combat. Consequence: no list sorted by who is afflicted and no sound, since
-- nothing tells our code who is.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type, max, min, ceil, tonumber, concat = string.format, ipairs, pairs, pcall, type, math.max, math.min, math.ceil, tonumber, table.concat

local D
D = CW.Modules.Register("Dispel", {
    category = "combat",
    title = L["Dispel tracker"],
    desc = L["A grid of your group's members that lights up in the colour of a debuff you can dispel. Click a member to dispel it, in combat too."],
    icon = "star",
    default = false, -- off until chosen: the class decides whether it is useful
    defaults = { visibility = "group", showPlayer = true, mode = "dispel", width = 64, height = 22, perRow = 5, gap = 2, showName = true, showIcon = true,
        fillAlpha = 55, spell1 = "", spell2 = "", dimRange = true, rangeAlpha = 35 },
    options = {
        { key = "visibility", basic = true, group = L["Display"], type = "choice", choices = { { "group", L["In a group"] }, { "combat", L["In a group, in combat"] }, { "always", L["Always"] } },
          label = L["Shown"], hint = L["When the grid is on screen: while you are in a group, only during a fight in a group, or always (alone too, with your own cell). Drag it while the game's Edit Mode is open."] },
        { key = "showPlayer", group = L["Display"], type = "check", label = L["Your own cell"], hint = L["A cell for you too, to dispel yourself."] },
        { key = "mode", basic = true, group = L["Display"], type = "choice", choices = { { "dispel", L["You can dispel"] }, { "all", L["Any type"] } },
          label = L["Debuffs"], hint = L["Which debuffs light a cell: only the ones your class can remove, or any debuff that has a type (magic, curse, disease, poison)."] },
        { key = "showIcon", group = L["Display"], type = "check", label = L["Debuff icon"], hint = L["The icon of the debuff at the right of the cell, with its timer."] },
        { key = "showName", group = L["Display"], type = "check", label = L["Name"], hint = L["The member's name in the cell, in the colour of the class."] },
        { key = "fillAlpha", group = L["Display"], type = "number", min = 10, max = 100, step = 5, label = L["Colour strength (%)"], hint = L["How strongly the colour of the debuff fills the cell. The outline stays solid."] },
        { key = "width", group = L["Layout"], type = "number", min = 24, max = 140, step = 2, label = L["Width"], hint = L["Width of one cell, in pixels."] },
        { key = "height", group = L["Layout"], type = "number", min = 14, max = 50, step = 1, label = L["Height"], hint = L["Height of one cell, in pixels."] },
        { key = "perRow", group = L["Layout"], type = "number", min = 1, max = 10, step = 1, label = L["Cells per row"], hint = L["How many cells before the next row starts. 5 gives one row per group of five."] },
        { key = "gap", group = L["Layout"], type = "number", min = 0, max = 8, step = 1, label = L["Gap"], hint = L["Space between cells, in pixels."] },
        { key = "spell1", group = L["Clicks"], type = "text", label = L["First spell"], hint = L["Name or number of the first spell a click tries. Empty: all the dispels of your class you know (Cleanse, Dispel Magic, Cure Poison, Remove Curse...), each tried until one fits."] },
        { key = "spell2", group = L["Clicks"], type = "text", label = L["Second spell"], hint = L["Name or number of a second spell tried when the first does not fit the debuff. Empty: see the first spell."] },
        { key = "dimRange", group = L["Range"], type = "check", label = L["Dim members out of range"], hint = L["A member out of range of your dispel (or in another zone) fades out."] },
        { key = "rangeAlpha", group = L["Range"], type = "number", min = 10, max = 90, step = 5, label = L["Out of range opacity (%)"], hint = L["How visible the cell of a member out of range stays."] },
    },
})
CW.Dispel = D

-- The dispel spells of each class, by click (left, right), best first; the spell is cast by name, so its highest rank. Classic ids.
D.SPELLS = {
    PALADIN = { { 4987, 1152 } },               -- Cleanse, else Purify
    PRIEST = { { 527, 988 }, { 552, 528 } },    -- Dispel Magic; Abolish Disease, else Cure Disease
    SHAMAN = { { 526 }, { 2870 } },             -- Cure Poison; Cure Disease
    DRUID = { { 2782 }, { 2893, 8946 } },       -- Remove Curse; Abolish Poison, else Cure Poison
    MAGE = { { 475 } },                         -- Remove Lesser Curse
}

local MAX_UNITS = 40
local box, header
local btns = {}

local function inCombat() return InCombatLockdown and InCombatLockdown() end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    return GetSpellInfo and (GetSpellInfo(id)) or nil
end

local function known(id)
    local f = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsSpellKnown or IsPlayerSpell
    if not f then return false end
    local ok, r = pcall(f, id)
    return ok and r and true or false
end

--- Pure: the first id of `list` that `isKnown(id)` accepts, or nil.
function D.PickSpell(list, isKnown)
    for _, id in ipairs(list or {}) do if isKnown(id) then return id end end
end

--- Pure: a spell option ("" = automatic, a number = a spell id, else a name) as a spell name; `nameOf(id)` turns an id into a name.
function D.OptionSpell(text, nameOf)
    if type(text) ~= "string" or text == "" then return nil end
    local id = tonumber(text)
    if id then return nameOf(id) end
    return text
end

--- The dispel slots: { name } for each, from the options when set, else every dispel of your class you know.
function D:Slots()
    local db = self.db
    local _, class = UnitClass("player")
    local slots = {}
    local seen = {}
    local function add(n) if n and not seen[n] then seen[n] = true; slots[#slots + 1] = { name = n } end end
    local o1, o2 = D.OptionSpell(db.spell1, spellName), D.OptionSpell(db.spell2, spellName)
    if o1 or o2 then add(o1); add(o2)
    else
        for _, ids in ipairs(D.SPELLS[class or ""] or {}) do local id = D.PickSpell(ids, known); if id then add(spellName(id)) end end
    end
    return slots
end

function D:Spells()
    local out = {}
    for _, sl in ipairs(self:Slots()) do out[#out + 1] = sl.name end
    return out
end

--- Pure: the spells of a left and a right click: the first slot, the second slot (the first again when there is only one).
function D.PickClicks(slots)
    if not slots or #slots == 0 then return nil, nil end
    return slots[1].name, (slots[2] or slots[1]).name
end

--- Pure: the target clause of a click macro: the hovered member when the game says so, else the cell's own unit token.
local function targetClause(unit) return unit and ("[@mouseover,help,nodead][@" .. unit .. "]") or "[@mouseover]" end

--- Pure: the macro of a click that casts `spell`, or nil without one.
function D.CastText(spell, unit)
    if not spell then return nil end
    return "/cast " .. targetClause(unit) .. " " .. spell
end

--- Pure: the click attributes of the click layer as { name, value } pairs, under the plain and the wildcard ("*") prefixes: button 1
--- casts `left`, button 2 `right`. Shift / ctrl + left click target the member.
function D.ClickAttributes(left, right, unit)
    local tgt = "/target " .. targetClause(unit)
    local out = {}
    for _, pre in ipairs({ "", "*" }) do
        for i, sp in ipairs({ left or false, right or left or false }) do
            out[#out + 1] = { pre .. "type" .. i, "macro" }
            out[#out + 1] = { pre .. "macrotext" .. i, D.CastText(sp or nil, unit) or tgt }
        end
    end
    for _, m in ipairs({ "shift-", "ctrl-" }) do
        out[#out + 1] = { m .. "type1", "macro" }
        out[#out + 1] = { m .. "macrotext1", tgt }
    end
    return out
end

--- Pure: the restricted snippet the header runs on every cell it creates (in combat too): the size. The clicks live on the click layer.
function D.ConfigSnippet(w, h)
    return format("self:SetWidth(%d) self:SetHeight(%d)", w, h)
end

--- Pure: the state driver of the grid's visibility for the option `v`, or nil (always shown).
function D.VisibilityDriver(v)
    if v == "group" then return "[group] show; hide" end
    if v == "combat" then return "[combat,group] show; hide" end
end

--- Pure: columns and rows of the grid for `n` cells, `per` a row.
function D.GridSize(n, per)
    n, per = max(1, n or 1), max(1, per or 5)
    return min(n, per), ceil(n / per)
end

----------------------------------------------------------------------
-- One cell
----------------------------------------------------------------------
local function filterFor(mode) return (CW.DispelFilter(mode)) or "HARMFUL|RAID" end

--- Size and place the parts of a cell from the options (nothing secure: fine in combat).
local function layoutCell(b)
    local db = D.db
    if not db then return end
    local size = max(8, db.height - 6)
    if b.icon then
        CW.AuraGroupSet(b.icon, { filter = filterFor(db.mode), max = 1, size = size, gap = 0 })
        pcall(function()
            b.icon:ClearAllPoints()
            b.icon:SetSize(size, size)
            b.icon:SetPoint("RIGHT", b, "RIGHT", -3, 0)
        end)
        pcall(b.icon.SetShown, b.icon, (db.showIcon and b.unit) and true or false)
    end
    b.name:ClearAllPoints()
    b.name:SetPoint("LEFT", b, "LEFT", 4, 0)
    b.name:SetPoint("RIGHT", b, "RIGHT", -(db.showIcon and size + 6 or 3), 0)
    b.name:SetShown(db.showName and true or false)
    if b.glow then CW.DispelGlowSet(b.glow, { mode = db.mode, thickness = 2, fillAlpha = db.fillAlpha / 100 }) end
end

--- Name, class colour and state (dead, offline) of a cell.
local function updateCell(b)
    local unit = b.unit
    if not (unit and UnitExists(unit)) then return end
    if D.db.showName then
        Theme.SetName(b.name, (UnitName(unit)))
        local _, token = UnitClass(unit)
        local r, g, bl = Theme.ClassRGB(token or "")
        if r then b.name:SetTextColor(r, g, bl) else b.name:SetTextColor(Theme.Color("text")) end
    end
    local dead, off = UnitIsDeadOrGhost(unit), not UnitIsConnected(unit)
    if dead or off then b.name:SetTextColor(Theme.Color("grey")) end
    b.twAway = (dead or off) and true or false
end

local function refreshCell(b)
    if b and b.unit then CW.AuraGroupRefresh(b.glow); CW.AuraGroupRefresh(b.icon) end
end

--- The parts follow the unit the header gives the cell; the same token can name another member after a reshuffle, so rebuild.
local function cellUnit(b)
    for _, c in ipairs({ b.glow, b.icon }) do
        if c and b.unit then pcall(c.SetUnit, c, b.unit); CW.AuraGroupRefresh(c) end
    end
    if b.icon then pcall(b.icon.SetShown, b.icon, (D.db and D.db.showIcon and b.unit) and true or false) end
end

--- Write the click macros of a cell for its unit: left click = first dispel, right click = second. Out of combat only
--- (the click layer is protected): in combat a cell keeps what it had, and a new one is written at the fight's end.
local function applySpells(b, slots)
    local c = b.click
    if not c then return end
    if inCombat() then D.pending = true; return end
    local l, r = D.PickClicks(slots or D.slots)
    local sig = tostring(l) .. "|" .. tostring(r) .. "|" .. tostring(b.unit)
    if c.twSig == sig then return end
    c.twSig = sig
    for _, a in ipairs(D.ClickAttributes(l, r, b.unit)) do c:SetAttribute(a[1], a[2]) end
    c:SetAttribute("useOnKeyDown", false) -- act on the release the button is registered for, whatever the key-down casting option says
    c.twLeft, c.twRight = l, r
end

local function style(b)
    if b.twStyled then return end
    b.twStyled = true
    Theme.ApplyBackdrop(b, "bgRow", "border")
    local lvl = b:GetFrameLevel()
    local db = D.db or D.def.defaults
    b.glow = CW.DispelGlow(b, b:GetAttribute("unit") or "player", { mode = db.mode, look = "both", thickness = 2, fillAlpha = db.fillAlpha / 100, level = 2 })
    b.icon = CW.AuraGroup(b, b:GetAttribute("unit") or "player", filterFor(db.mode), { max = 1, size = max(8, db.height - 6), gap = 0, border = { 0.1, 0.1, 0.1 } })
    if b.icon then pcall(b.icon.SetFrameLevel, b.icon, lvl + 6) end -- above the colour fill
    b.texts = CreateFrame("Frame", nil, b)
    b.texts:SetFrameLevel(lvl + 8)
    b.texts:SetAllPoints(b)
    b.name = Theme.CreateNameString(b.texts, 10, "text")
    b.name:SetJustifyH("LEFT")
    b.name:SetWordWrap(false)
    local c = b.click
    if c then
        c:SetFrameLevel(lvl + 20)
        c:RegisterForClicks("AnyUp")
        c:HookScript("PostClick", function(self, button)
            if D.trace then print("TemperedWorks dispel: click " .. tostring(button) .. " on " .. tostring(self.twUnit) .. ", macro " .. tostring(self:GetAttribute("type" .. (button == "RightButton" and 2 or 1)))) end
        end)
    end
    local function onEnter(self)
        self = self.twCell or self
        if not (GameTooltip and self.unit) then return end
        if GameTooltip_SetDefaultAnchor then GameTooltip_SetDefaultAnchor(GameTooltip, self) else GameTooltip:SetOwner(self, "ANCHOR_RIGHT") end
        pcall(GameTooltip.SetUnit, GameTooltip, self.unit)
        local c = self.click
        if c and c.twLeft then GameTooltip:AddLine(format(L["Left click: %s"], c.twLeft), Theme.Color("gold")) end
        if c and c.twRight and c.twRight ~= c.twLeft then GameTooltip:AddLine(format(L["Right click: %s"], c.twRight), Theme.Color("gold")) end
        GameTooltip:AddLine(L["Shift + click: target"], Theme.Color("grey"))
        GameTooltip:Show()
    end
    local function onLeave(self) self = self.twCell or self; if GameTooltip and GameTooltip:GetOwner() == self then GameTooltip:Hide() end end
    b:SetScript("OnEnter", onEnter); b:SetScript("OnLeave", onLeave)
    if c then c.twCell = b; c:SetScript("OnEnter", onEnter); c:SetScript("OnLeave", onLeave) end
    b:HookScript("OnAttributeChanged", function(self, name, value)
        if name ~= "unit" then return end
        self.unit = type(value) == "string" and value or nil
        cellUnit(self)
        if self.unit and D.enabled then updateCell(self) end
        if self.click then applySpells(self) end
    end)
    local u = b:GetAttribute("unit")
    if type(u) == "string" then b.unit = u end
    layoutCell(b)
    applySpells(b)
    btns[#btns + 1] = b
end

_G.TemperedWorksDispel_OnLoad = function(b) style(b) end

----------------------------------------------------------------------
-- The grid
----------------------------------------------------------------------
local function groupSize(withPlayer)
    local ok, n = pcall(function() return GetNumGroupMembers and GetNumGroupMembers() or 0 end)
    n = ok and n or 0
    if n == 0 then return withPlayer and 1 or 0 end
    return (IsInRaid and IsInRaid()) and n or (withPlayer and n or n - 1)
end

--- Size the grid's block (the drag handle of Edit Mode) to the current group. Out of combat only.
local function sizeBox()
    local db = D.db
    local cols, rows = D.GridSize(groupSize(db.showPlayer), db.perRow)
    box:SetSize(cols * (db.width + db.gap) - db.gap, rows * (db.height + db.gap) - db.gap)
    if CW.HUD.Clamp then CW.HUD.Clamp(box) end
end

--- Describe the header from the options and write the click spells on every cell. Only out of combat (the header is protected).
function D:Configure()
    self.pending = nil
    local db = self.db
    local slots = self:Slots()
    self.slots, self.s1 = slots, slots[1] and slots[1].name
    for _, b in ipairs(btns) do
        b:SetSize(db.width, db.height)
        if b.click then b.click.twSig = nil end
        applySpells(b, slots)
        layoutCell(b)
    end
    header:SetAttribute("initialConfigFunction", D.ConfigSnippet(db.width, db.height))
    header:SetAttribute("point", "LEFT")
    header:SetAttribute("xOffset", db.gap)
    header:SetAttribute("yOffset", 0)
    header:SetAttribute("unitsPerColumn", db.perRow)
    header:SetAttribute("maxColumns", ceil(MAX_UNITS / db.perRow))
    header:SetAttribute("columnSpacing", db.gap)
    header:SetAttribute("columnAnchorPoint", "TOP")
    header:SetAttribute("showPlayer", db.showPlayer and true or false)
    header:SetAttribute("showSolo", db.visibility == "always" and db.showPlayer and true or false)
    header:SetAttribute("showParty", true)
    header:SetAttribute("showRaid", true)
    local drv = D.VisibilityDriver(db.visibility)
    if RegisterStateDriver and drv then RegisterStateDriver(header, "visibility", drv)
    else
        if UnregisterStateDriver then UnregisterStateDriver(header, "visibility") end
        header:Show()
    end
    sizeBox()
    self:UpdateAll()
end

function D:UpdateAll()
    for _, b in ipairs(btns) do updateCell(b) end
    self:UpdateRange()
end

--- Fade the cells of members out of range of the left click spell (U.OutOfRange: another zone, then the spell, else group range),
--- and of the dead and offline ones.
function D:UpdateRange()
    local db = self.db
    local U = CW.Modules.Get("UnitFrames")
    local playerMap = db.dimRange and U and U.PlayerMap() or nil
    for _, b in ipairs(btns) do
        local unit = b.unit
        if unit and b:IsShown() and UnitExists(unit) then
            updateCell(b)
            local okS, me = pcall(UnitIsUnit, unit, "player")
            local out = db.dimRange and U and not (okS and me == true) and U.OutOfRange(unit, self.s1, playerMap) or false
            b:SetAlpha(b.twAway and 0.4 or (out and db.rangeAlpha / 100 or 1))
            if b.twFar and not out then refreshCell(b) end -- back in range: the game may have stopped sending its aura changes
            b.twFar = out
        end
    end
end

--- Rebuild a few cells on each tick (each about every 5 s): whatever the game's containers missed does not stay on screen.
local sweep = 0
function D:Sweep(n)
    local count = #btns
    for _ = 1, min(n, count) do
        sweep = sweep % count + 1
        if btns[sweep]:IsVisible() then refreshCell(btns[sweep]) end
    end
end

function D:Setup()
    if not box then
        box = CW.HUD.Create("dispel_tracker", { w = 330, h = 22, point = "CENTER", x = -300, y = 100, panel = false, label = L["Dispel tracker"] })
        box:SetFrameStrata("LOW")
        header = CreateFrame("Frame", "TemperedWorksDispelHeader", box, "SecureGroupHeaderTemplate")
        header:SetAttribute("template", "TemperedWorksDispelUnitTemplate")
        header:SetAttribute("templateType", "Button")
        header:SetAttribute("sortMethod", "INDEX")
        header:SetAttribute("groupBy", "GROUP")
        header:SetAttribute("groupingOrder", "1,2,3,4,5,6,7,8")
        header:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0)
    end
    box:Show()
    self:Configure()
end

function D:Teardown()
    self.pending = nil
    if not header then return end
    if UnregisterStateDriver then UnregisterStateDriver(header, "visibility") end
    for _, k in ipairs({ "showRaid", "showParty", "showPlayer", "showSolo" }) do header:SetAttribute(k, false) end
    header:Hide()
    box:Hide()
end

local function retryTeardown()
    if not D.enabled then
        if inCombat() then C_Timer.After(2, retryTeardown) else D:Teardown() end
    end
end

function D:OnEnable() if inCombat() then self.pending = true else self:Setup() end end
function D:OnDisable()
    if box then box:Hide() end
    if inCombat() then C_Timer.After(2, retryTeardown) else self:Teardown() end
end
function D:OnOption()
    if inCombat() then self.pending = true
    elseif box then self:Configure() else self:Setup() end
end

local function later(self) if inCombat() then self.pending = true else self:Configure() end end
D:On("GROUP_ROSTER_UPDATE", function(self)
    for _, b in ipairs(btns) do refreshCell(b) end
    self:UpdateAll()
    if box and not inCombat() then sizeBox() end
end)
D:On("SPELLS_CHANGED", function(self) if box then later(self) end end)
D:On("UNIT_NAME_UPDATE", function(self) self:UpdateAll() end)
D:On("UNIT_CONNECTION", function(self) for _, b in ipairs(btns) do refreshCell(b) end; self:UpdateAll() end)
D:On("PLAYER_REGEN_ENABLED", function(self)
    for _, b in ipairs(btns) do applySpells(b) end
    if self.pending then if box then self:Configure() else self:Setup() end end
    for _, b in ipairs(btns) do refreshCell(b) end
end)
D:On("PLAYER_ENTERING_WORLD", function(self) if not inCombat() then if box then self:Configure() else self:Setup() end end end)
D:Every(0.5, function(self)
    if not (box and box:IsVisible()) then return end
    self:UpdateRange()
    self:Sweep(4)
end)

--- /tw dispel: what the tracker would cast and whether the game's dispel colouring is available in this client.
D:On("UI_ERROR_MESSAGE", function(self, _, _, msg) if self.trace then print("TemperedWorks dispel: game error: " .. tostring(msg)) end end)
D:On("UNIT_SPELLCAST_SENT", function(self, _, unit, target, _, spellID) if self.trace and unit == "player" then print("TemperedWorks dispel: cast sent on " .. tostring(target) .. " (" .. tostring(spellID) .. ")") end end)

CW.Modules.RegisterCommand(D, "dispel", function(self, arg, _, say)
    if arg == "trace" then self.trace = not self.trace; say("trace: " .. tostring(self.trace)); return end
    local _, class = UnitClass("player")
    local spells = self:Spells()
    say(format(L["Class %s: click casts %s."], tostring(class), #spells > 0 and concat(spells, ", ") or "-"))
    local E = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    say(format(L["Dispel colour style (PreserveAsset): %s. Cells: %d. Error: %s"], tostring(E and E.PreserveAsset), #btns, tostring(CW.DispelGlowError or "-")))
    local b = btns[1]
    if b and b.click then say("click: " .. tostring(b.unit) .. " type1=" .. tostring(b.click:GetAttribute("type1")) .. " " .. tostring(b.click:GetAttribute("macrotext1"))) end
    local abtn = b and b.glow and b.glow.btns[1]
    if abtn then say(format(L["AddDispelTypeTexture on the game's aura button: %s"], tostring(abtn.AddDispelTypeTexture ~= nil))) end
end)
