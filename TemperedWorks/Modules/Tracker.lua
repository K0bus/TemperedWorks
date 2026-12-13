local ADDON_NAME, CW = ...
local L = CW.L

-- Tracker: a movable row of icons for the spells and auras you list. Cooldowns show the icon with its spiral and countdown (faint while
-- recharging), "b:" entries show a buff on you only while it is up, "d:" entries a debuff of yours on the target only while it is up.
-- Cooldowns and auras are read through the game's duration objects and handed to the icon's cooldown frame: nothing is compared or
-- calculated, so values the game keeps secret in combat cannot break it. Every read sits in a pcall.
local Theme = CW.Theme
local format, ipairs, pcall, type, tonumber, max = string.format, ipairs, pcall, type, tonumber, math.max

local T = CW.Modules.Register("Tracker", {
    category = "combat",
    title = L["Tracker"],
    desc = L["A row of icons for the cooldowns, buffs and debuffs you list: spiral and countdown, nothing to calculate."],
    icon = "star",
    default = false,
    defaults = { entries = "", size = 40, gap = 4, vertical = false, anchor = "left", showCount = true, dimCooldown = true, readyFlash = true },
    options = {
        { key = "entries", basic = true, group = L["Tracked"], type = "text", label = L["Spells and auras"], hint = L["Comma-separated names or numbers. A plain entry is a spell cooldown; b:name is a buff on you, shown while it is up; d:name is a debuff of yours on the target. Example: Fireball, b:Power Word: Fortitude, d:Rend"] },
        { key = "size", basic = true, group = L["Icons"], type = "number", min = 20, max = 80, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
        { key = "gap", group = L["Icons"], type = "number", min = 0, max = 16, step = 1, label = L["Gap"], hint = L["Space between icons, in pixels."] },
        { key = "vertical", group = L["Icons"], type = "check", label = L["Vertical"], hint = L["Icons stack downwards instead of side by side."] },
        { key = "anchor", group = L["Icons"], type = "choice", choices = { { "left", L["Left"] }, { "right", L["Right"] } }, label = L["Anchor side"], hint = L["The row lines up against the left or the right edge of its block; icons that appear or vanish grow away from that edge."] },
        { key = "showCount", group = L["Icons"], type = "check", label = L["Stack count"], hint = L["The number of stacks on a buff or debuff."] },
        { key = "dimCooldown", group = L["Icons"], type = "check", label = L["Dim while recharging"], hint = L["A spell on cooldown is drawn fainter until it is ready."] },
        { key = "readyFlash", group = L["Icons"], type = "check", label = L["Animations"], hint = L["A flash when a cooldown ends, a pop when a buff or debuff appears (Class kit animation setting)."] },
    },
})

local MAX_ICONS = 12
local box
local icons = {}
local list = {}   -- parsed entries: { kind = "cd" | "buff" | "debuff", spell = id or name }

--- "Fireball, b:Fortitude, d:1943" -> { { kind = "cd", spell = "Fireball" }, { kind = "buff", spell = "Fortitude" }, { kind = "debuff", spell = 1943 } }.
function T.Parse(text)
    local out = {}
    for item in (text or ""):gmatch("[^,]+") do
        item = item:match("^%s*(.-)%s*$")
        local kind = "cd"
        local pre, rest = item:match("^(%a):%s*(.+)$")
        if pre == "b" or pre == "B" then kind, item = "buff", rest
        elseif pre == "d" or pre == "D" then kind, item = "debuff", rest end
        if item ~= "" and #out < MAX_ICONS then out[#out + 1] = { kind = kind, spell = tonumber(item) or item } end
    end
    return out
end

local function inCombat() return InCombatLockdown and InCombatLockdown() end

--- One icon: the shared SpellIcon (frame, spiral, count, effect layers). A cooldown ending flashes; an aura appearing pops.
local function newIcon(parent)
    local f = CW.SpellIcon.New(parent, T.db and T.db.size or 40)
    f.onReady = function(icon) if T.db and T.db.readyFlash and icon:IsVisible() then icon:Ready() end end
    return f
end

local function spellTexture(spell)
    local id = spell
    local ok, tex
    if C_Spell and C_Spell.GetSpellTexture then ok, tex = pcall(C_Spell.GetSpellTexture, id)
    elseif GetSpellTexture then ok, tex = pcall(GetSpellTexture, id) end
    return ok and tex or nil
end

local function auraData(kind, spell)
    local C = C_UnitAuras
    if not C then return nil end
    local unit, filter = kind == "buff" and "player" or "target", kind == "buff" and "HELPFUL" or "HARMFUL|PLAYER"
    local ok, d
    if type(spell) == "number" and C.GetUnitAuraBySpellID then ok, d = pcall(C.GetUnitAuraBySpellID, unit, spell)
    elseif type(spell) == "string" and C.GetAuraDataBySpellName then ok, d = pcall(C.GetAuraDataBySpellName, unit, spell, filter) end
    return unit, ok and d or nil
end

--- Fill icon `f` for entry `e`; returns whether it should be shown.
local function fill(f, e, db)
    f.count:SetText("")
    if e.kind == "cd" then
        local tex = spellTexture(e.spell)
        if not tex then return false end
        f.tex:SetTexture(tex)
        local dur
        if C_Spell and C_Spell.GetSpellCooldownDuration then
            local ok, d = pcall(C_Spell.GetSpellCooldownDuration, e.spell)
            dur = ok and d or nil
        end
        if dur and f.cd.SetCooldownFromDurationObject then
            if not pcall(f.cd.SetCooldownFromDurationObject, f.cd, dur) then pcall(f.cd.Clear, f.cd) end
        elseif C_Spell and C_Spell.GetSpellCooldown then
            local ok, c = pcall(C_Spell.GetSpellCooldown, e.spell)
            if ok and c then pcall(f.cd.SetCooldown, f.cd, c.startTime, c.duration) else pcall(f.cd.Clear, f.cd) end
        end
        local recharging = false
        if db.dimCooldown and C_Spell and C_Spell.GetSpellCooldown then
            pcall(function() local c = C_Spell.GetSpellCooldown(e.spell); recharging = c and c.duration > 1.5 end) -- 1.5 s: the global cooldown does not count
        end
        f:SetAlpha(recharging and 0.5 or 1)
        return true
    end
    local unit, data = auraData(e.kind, e.spell)
    if not data then return false end
    f:SetAlpha(1)
    pcall(f.tex.SetTexture, f.tex, data.icon)
    local ok = pcall(function()
        local dur = C_UnitAuras.GetAuraDuration and C_UnitAuras.GetAuraDuration(unit, data.auraInstanceID)
        if dur and f.cd.SetCooldownFromDurationObject then f.cd:SetCooldownFromDurationObject(dur) else f.cd:Clear() end
    end)
    if not ok then pcall(f.cd.Clear, f.cd) end
    if db.showCount then
        pcall(function()
            if C_UnitAuras.GetAuraApplicationDisplayCount then f.count:SetText(C_UnitAuras.GetAuraApplicationDisplayCount(unit, data.auraInstanceID, 2)) end
        end)
    end
    return true
end

function T:Refresh()
    if not box then return end
    local db = self.db
    local n = 0
    for _, e in ipairs(list) do
        local f = icons[n + 1] or newIcon(box)
        icons[n + 1] = f
        if fill(f, e, db) then
            n = n + 1
            f:SetIconSize(db.size)
            if not f:IsShown() and e.kind ~= "cd" and db.readyFlash then f:Pop() end
            f:ClearAllPoints()
            local step = (db.size + db.gap) * (n - 1)
            local right = db.anchor == "right"
            if db.vertical then f:SetPoint(right and "TOPRIGHT" or "TOPLEFT", box, right and "TOPRIGHT" or "TOPLEFT", 0, -step)
            else f:SetPoint(right and "TOPRIGHT" or "TOPLEFT", box, right and "TOPRIGHT" or "TOPLEFT", right and -step or step, 0) end
            f:Show()
        else
            f:Hide()
        end
    end
    for i = n + 1, #icons do icons[i]:Hide() end
end

function T:Setup()
    local db = self.db
    if not box then
        box = CW.HUD.Create("tracker", { w = 200, h = 40, point = "CENTER", x = 0, y = -250, panel = false, label = L["Tracker"] })
    end
    list = T.Parse(db.entries)
    local len = max(#list, 1) * (db.size + db.gap) - db.gap
    box:SetSize(db.vertical and db.size or len, db.vertical and len or db.size)
    box:Show()
    self:Refresh()
end

function T:OnEnable() self:Setup() end
function T:OnDisable() if box then box:Hide() end end
function T:OnOption() if self.enabled then self:Setup() end end

for _, ev in ipairs({ "SPELL_UPDATE_COOLDOWN", "PLAYER_TARGET_CHANGED", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD" }) do
    T:On(ev, function(self) if box then self:Refresh() end end)
end
T:On("UNIT_AURA", function(self, _, unit) if box and (unit == "player" or unit == "target") then self:Refresh() end end)
