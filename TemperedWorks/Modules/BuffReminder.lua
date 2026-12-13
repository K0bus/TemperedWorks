local ADDON_NAME, CW = ...
local L = CW.L

-- BuffReminder: icons for the buffs you are missing (class auras, weapon imbues) and for the big group buffs
-- missing on group members (only when a player of the buffing class is in the group).
-- Hybrid API: C_UnitAuras / IsInRaid when present, otherwise UnitBuff / GetNumRaidMembers / GetNumPartyMembers.
local Theme, D = CW.Theme, CW.BuffData
local format, pcall, ipairs, type = string.format, pcall, ipairs, type

local Btn = CW.Modules.Get("Buttons")
local SHAPE_ART, SHAPES = Btn.SHAPE_ART, Btn.SHAPES

local B = CW.Modules.Register("BuffReminder", {
    category = "combat",
    title = L["Buff reminder"],
    desc = L["Icons for your missing buffs and for the group buffs missing on your party or raid."],
    icon = "check",
    defaults = { imbueMain = "windfury", imbueOff = "flametongue", selfEnabled = true, groupEnabled = true, weapons = true, soundOnCombat = false, effects = true, hideInCombat = true, hideDead = true, hideResting = true, hideMounted = true, hideTaxi = true, hideEating = true, iconSize = 32, shape = "none" },
    options = {
        { key = "selfEnabled", basic = true, group = L["Reminders"], type = "check", label = L["Your own buffs"], hint = L["Class auras, shields and armors you have learned but do not have up."] },
        { key = "weapons", basic = true, group = L["Reminders"], type = "check", label = L["Weapon enchants"], hint = L["Shaman imbues, rogue poisons and warrior sharpening stones."] },
        { key = "imbueMain", group = L["Reminders"], type = "choice", label = L["Shaman main-hand imbue"], hint = L["The imbue a click casts on your main hand; another learned one is used if you lack it."],
          choices = { { "windfury", L["Windfury Weapon"] }, { "flametongue", L["Flametongue Weapon"] }, { "rockbiter", L["Rockbiter Weapon"] }, { "frostbrand", L["Frostbrand Weapon"] } } },
        { key = "imbueOff", group = L["Reminders"], type = "choice", label = L["Shaman off-hand imbue"], hint = L["The imbue a click casts on your off hand; another learned one is used if you lack it."],
          choices = { { "windfury", L["Windfury Weapon"] }, { "flametongue", L["Flametongue Weapon"] }, { "rockbiter", L["Rockbiter Weapon"] }, { "frostbrand", L["Frostbrand Weapon"] } } },
        { key = "groupEnabled", basic = true, group = L["Reminders"], type = "check", label = L["Group buffs"], hint = L["Intellect, Mark of the Wild, Fortitude, Battle Shout and blessings missing on nearby members."] },
        { key = "hideInCombat", basic = true, group = L["Display"], type = "check", label = L["Hide in combat"], hint = L["Keeps the screen clean while you fight."] },
        { key = "hideDead", group = L["Hide when"], type = "check", label = L["Dead or ghost"], hint = L["No reminders while you are dead or a ghost."] },
        { key = "hideResting", group = L["Hide when"], type = "check", label = L["Resting (inn or city)"], hint = L["No reminders in a rested area."] },
        { key = "hideMounted", group = L["Hide when"], type = "check", label = L["Mounted"], hint = L["No reminders while you ride a mount."] },
        { key = "hideTaxi", group = L["Hide when"], type = "check", label = L["On a flight path"], hint = L["No reminders while you travel by taxi."] },
        { key = "hideEating", group = L["Hide when"], type = "check", label = L["Eating or drinking"], hint = L["No reminders while you eat or drink."] },
        { key = "soundOnCombat", basic = true, group = L["Display"], type = "check", label = L["Sound when combat starts"], hint = L["A discreet alert if a buff is missing as you enter combat."] },
        { key = "effects", group = L["Display"], type = "check", label = L["Glow on castable buffs"], hint = L["A pulsing glow, in the colour of each buff, on the icons you can click to cast."] },
        { key = "shape", basic = true, group = L["Display"], type = "shape", label = L["Icon edge"], art = SHAPE_ART, choices = SHAPES,
          hint = L["Replaces the frame: the buff icon itself fades out towards its edge, with a glow in the buff's colour on castable ones."] },
        { key = "iconSize", basic = true, group = L["Display"], type = "number", min = 20, max = 64, step = 4, label = L["Icon size"], hint = L["Size of the buff icons in pixels."] },
    },
})

----------------------------------------------------------------------
-- Aura helpers
----------------------------------------------------------------------
--- Set of aura keys on the unit: icon (path or numeric id) and "n:<lower name>". `blind` = auras exist but nothing is
--- readable (secret values): callers then assume nothing is missing rather than nag.
function B.ScanAuras(unit)
    local set, seen = {}, 0
    for i = 1, 40 do
        local tex, name
        if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
            local a = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
            if not a then break end
            tex, name = a.icon, a.name
        else
            local a, _, c = UnitBuff(unit, i)
            if not a then break end
            if type(a) == "string" and a:find("[\\/]") then tex = a else name, tex = a, c end -- 1.12: texture first
        end
        seen = seen + 1
        local k1 = D.IconKey(tex)
        local k2 = not (issecretvalue and issecretvalue(name)) and D.NameKey(name)
        if k1 then set[k1] = true end
        if k2 then set[k2] = true end
    end
    if seen > 0 and next(set) == nil then set.blind = true end
    return set
end

local function scan(unit)
    local ok, set = pcall(B.ScanAuras, unit)
    return ok and set or { blind = true }
end

local function hasAny(set, e)
    if set.blind then return true end
    for _, k in ipairs(D.Keys(e)) do if set[k] then return true end end
    return false
end

----------------------------------------------------------------------
-- Compute
----------------------------------------------------------------------
local function playerClass() return select(2, UnitClass("player")) end

local function packed(...) return select("#", ...), { ... } end

function B:SelfMissing(set)
    local out, class = {}, playerClass()
    for _, e in ipairs(self.db.selfEnabled and D.SELF[class] or {}) do
        if e.shield then e = B.Shield() end
        if e and D.Known(e) and not hasAny(set, e) then out[#out + 1] = { name = e.name, icon = D.Icon(e), spell = D.CastName(e), unit = "player", color = e.color } end
    end
    local w = D.WEAPON[class]
    if w and self.db.weapons and GetWeaponEnchantInfo and not set.blind then
        local n, r = packed(GetWeaponEnchantInfo()) -- 1.12: 6 values (off-hand flag 4th); later clients: 8 (off-hand flag 5th)
        local hasMain, hasOff = r[1], r[4]
        if n >= 8 then hasOff = r[5] end
        local mainItem = GetInventoryItemLink and GetInventoryItemLink("player", 16)
        local offWeapon = OffhandHasWeapon and OffhandHasWeapon()
        local function add(hand)
            local e = { name = w.name, icon = w.icon, color = w.color, sub = hand == "main" and L["Main hand"] or L["Off hand"] }
            if class == "SHAMAN" then
                local key = hand == "main" and "imbueMain" or "imbueOff"
                local S = CW.Specs
                local sp = S and S.enabled and S.Profile(S.Active())
                local pick = sp and sp[key] or self.db[key] -- the talent group's own imbue, else the module's
                local order = { pick }
                for _, k in ipairs(D.IMBUE_ORDER) do order[#order + 1] = k end
                for _, k in ipairs(order) do
                    local imb = D.IMBUE[k]
                    if imb and D.Known(imb) then
                        e.name, e.icon, e.color, e.spell = imb.name, D.Icon(imb), imb.color, D.CastName(imb)
                        break
                    end
                end
            end
            out[#out + 1] = e
        end
        if mainItem and not hasMain then add("main") end
        if offWeapon and not hasOff then add("off") end
    end
    return out
end

--- "player", then raidN or partyN, whichever API the client has.
local function members()
    local nr = 0
    if IsInRaid and IsInRaid() then nr = GetNumGroupMembers() elseif GetNumRaidMembers then nr = GetNumRaidMembers() end
    local t = {}
    if nr > 0 then
        for i = 1, nr do t[i] = "raid" .. i end
        return t
    end
    local np = GetNumPartyMembers and GetNumPartyMembers() or (IsInGroup and IsInGroup() and GetNumGroupMembers() - 1) or 0
    t[1] = "player" -- solo too: group buffs can be cast on yourself
    if np <= 0 then return t end
    for i = 1, np do t[#t + 1] = "party" .. i end
    return t
end

-- Range checks are blocked or secret in combat: assume near there (shortcut: reminders ignore range in combat)
local function nearby(unit)
    if InCombatLockdown and InCombatLockdown() then return true end
    return not CheckInteractDistance or CheckInteractDistance(unit, 4)
end

function B:ScanGroup()
    local units = members()
    if #units == 0 then return {} end
    local present, targets = {}, {}
    for _, u in ipairs(units) do
        if UnitExists(u) and UnitIsConnected(u) and not UnitIsDeadOrGhost(u) then
            local class = select(2, UnitClass(u))
            if class then present[class] = true end -- class can be nil while a member's data loads
            if u == "player" or UnitIsUnit(u, "player") or UnitIsVisible(u) then targets[#targets + 1] = { unit = u, name = UnitName(u), set = scan(u) } end
        end
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    local out = {}
    for _, def in ipairs(D.GROUP) do
        if present[def.class] and (not def.faction or def.faction == faction) then
            local missing, units, total = {}, {}, 0
            for _, t in ipairs(targets) do
                if not (def.near and t.unit ~= "player" and not nearby(t.unit)) then
                    total = total + 1
                    if not hasAny(t.set, def) then missing[#missing + 1] = t.name or t.unit; units[#units + 1] = t.unit end
                end
            end
            if #missing > 0 then out[#out + 1] = { def = def, missing = missing, units = units, total = total, mine = playerClass() == def.class } end
        end
    end
    return out
end

function B:Compute()
    self.selfList, self.groupList = {}, {}
    local set = scan("player")
    local call = function(f, ...) return f and f(...) end
    local db = self.db
    self.quiet = (db.hideDead and UnitIsDeadOrGhost("player")) or (db.hideResting and call(IsResting)) or (db.hideMounted and call(IsMounted))
        or (db.hideTaxi and call(UnitOnTaxi, "player")) or (db.hideEating and not set.blind and hasAny(set, D.REFRESH)) or false
    if self.quiet then return end
    self.selfList = self:SelfMissing(set)
    if self.db.groupEnabled then
        self.groupList = self:ScanGroup()
        local shown = {}
        for _, g in ipairs(self.groupList) do shown[g.def.name] = true end
        local keep = {}
        for _, e in ipairs(self.selfList) do if not shown[e.name] then keep[#keep + 1] = e end end
        self.selfList = keep
    end
end

----------------------------------------------------------------------
-- Display
----------------------------------------------------------------------
local function makeIcon(f)
    -- secure button: a click casts entry.spell (attributes change out of combat only, see Render)
    local b = CreateFrame("Button", nil, f, "SecureActionButtonTemplate,BackdropTemplate")
    b:SetSize(32, 32)
    Theme.ApplyBackdrop(b, "bg", "border")
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", 2, -2)
    b.tex:SetPoint("BOTTOMRIGHT", -2, 2)
    b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.tex:SetVertexColor(1, 0.4, 0.4)
    -- magic effect on castable icons (see Render): tinted halo + pulsing ring + slowly turning star, all additive
    b.fx = {}
    local function layer(path, sub, anim)
        local t = b:CreateTexture(nil, "OVERLAY", nil, sub)
        t:SetTexture(path)
        t:SetBlendMode("ADD")
        t:SetPoint("CENTER")
        t:Hide()
        local g = t:CreateAnimationGroup()
        anim(g)
        b.fx[#b.fx + 1] = { tex = t, group = g, sub = sub }
        return t
    end
    local function pulse(from, to, dur) return function(g)
        g:SetLooping("BOUNCE")
        local a = g:CreateAnimation("Alpha")
        a:SetFromAlpha(from); a:SetToAlpha(to); a:SetDuration(dur); a:SetSmoothing("IN_OUT")
    end end
    if Theme.Art and Theme.Art.glow then layer(Theme.Art.glow, 1, pulse(1, 0.45, 1.1)).scale = 2.4 end
    local ring = layer("Interface\\Buttons\\UI-ActionButton-Border", 2, pulse(1, 0.4, 0.8)); ring.scale = 1.9; ring.square = true
    layer("Interface\\Cooldown\\star4", 3, function(g)
        g:SetLooping("REPEAT")
        local r = g:CreateAnimation("Rotation")
        r:SetDegrees(-360); r:SetDuration(6); r:SetOrigin("CENTER", 0, 0)
    end).scale = 1.7
    b.count = Theme.CreateFontString(b, 11, "text")
    b.count:SetPoint("BOTTOMRIGHT", -2, 2)
    b:SetScript("OnEnter", function(self_)
        local e = self_.entry
        if not e then return end
        GameTooltip:SetOwner(self_, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(e.name)
        if e.sub then GameTooltip:AddLine(e.sub, 0.8, 0.8, 0.8) end
        if e.missing then
            GameTooltip:AddLine(L["Missing on:"], 1, 0.82, 0)
            for _, n in ipairs(e.missing) do GameTooltip:AddLine(n, 1, 1, 1) end
        else
            GameTooltip:AddLine(L["Missing"], 1, 0.4, 0.4)
        end
        if e.spell then GameTooltip:AddLine(L["Click to cast"], 0.6, 0.9, 0.6) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- remember who the click targeted: the next Render moves on to the following missing member (round robin)
    b:SetScript("PostClick", function(self_, _, down)
        local e = self_.entry
        if e and e.group and not down then B.last[e.name] = e.unit; B:Dirty() end
    end)
    return b
end

B.last = {} -- buff name -> unit last clicked

--- Frame (shape "none") or a faded icon edge: the same masks as the action buttons; a shaped castable icon gets a glow in its shape.
local function shapeIcon(b, shape, size, castable, color)
    local art = SHAPE_ART[shape]
    if art and not b.twMask and b.CreateMaskTexture then
        b.twMask = b:CreateMaskTexture(); b.twMask:SetAllPoints(b.tex)
        b.twGlow = b:CreateTexture(nil, "BACKGROUND", nil, -2); b.twGlow:SetTexture(Theme.WHITE)
        b.twGlowMask = b:CreateMaskTexture(); pcall(b.twGlow.AddMaskTexture, b.twGlow, b.twGlowMask)
    end
    if b.twMask then
        if art then
            b.twMask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            if not b.twMasked then b.twMasked = true; pcall(b.tex.AddMaskTexture, b.tex, b.twMask) end
        elseif b.twMasked then
            b.twMasked = nil; pcall(b.tex.RemoveMaskTexture, b.tex, b.twMask)
        end
    end
    b.tex:ClearAllPoints()
    if art then b.tex:SetAllPoints(b) else b.tex:SetPoint("TOPLEFT", 2, -2); b.tex:SetPoint("BOTTOMRIGHT", -2, 2) end
    if art then b:SetBackdropColor(0, 0, 0, 0); b:SetBackdropBorderColor(0, 0, 0, 0) else Theme.ApplyBackdrop(b, "bg", "border") end
    if b.twGlow then
        if art and castable and color then
            local pad = math.max(3, math.floor(size * 0.12))
            for _, r in ipairs({ b.twGlow, b.twGlowMask }) do
                r:ClearAllPoints(); r:SetPoint("TOPLEFT", b.tex, "TOPLEFT", -pad, pad); r:SetPoint("BOTTOMRIGHT", b.tex, "BOTTOMRIGHT", pad, -pad)
            end
            b.twGlowMask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            b.twGlow:SetVertexColor(color[1], color[2], color[3], 0.8); b.twGlow:Show()
        else
            b.twGlow:Hide()
        end
    end
end

--- First missing unit after the one last clicked (it is still missing if the cast failed or is pending), else the first.
local function nextUnit(g)
    local last = B.last[g.def.name]
    for i, u in ipairs(g.units) do
        if u == last then return g.units[i % #g.units + 1] end
    end
    return g.units[1]
end

function B:Render()
    local f = self.frame
    if not f then return end
    local list, banner = {}, {}
    local locked = InCombatLockdown and InCombatLockdown()
    local hide = self.quiet or (self.db.hideInCombat and (self.inCombat or (InCombatLockdown and InCombatLockdown())))
    if not hide then
        for _, e in ipairs(self.selfList) do list[#list + 1] = e end
        for _, g in ipairs(self.groupList) do
            list[#list + 1] = { name = g.def.name, icon = D.Icon(g.def), missing = g.missing, spell = g.mine and D.CastName(g.def) or nil, color = g.def.color, unit = nextUnit(g), group = true, text = format("%d/%d", g.total - #g.missing, g.total) }
            if g.mine then banner[#banner + 1] = format(L["BUFFS TO CAST: %d players without %s"], #g.missing, g.def.name) end
        end
    end
    f.banner:SetText(table.concat(banner, "  |  "))
    if locked then -- the container is protected too (it holds secure buttons): in combat only its opacity may change
        f:SetAlpha(hide and 0 or 1)
        self.pending = true
        return
    end
    self.pending = false
    f:SetAlpha(1)
    f:Show()
    local size = self.db.iconSize
    f.icons = f.icons or {}
    for i, e in ipairs(list) do
        local b = f.icons[i] or makeIcon(f)
        f.icons[i] = b
        b.entry = e
        b:SetSize(size, size)
        b:ClearAllPoints()
        b:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", (i - 1) * (size + 4), 0)
        b.tex:SetTexture(e.icon)
        b.count:SetText(e.text or "")
        b:SetAttribute("type", e.spell and "spell" or nil)
        b:SetAttribute("spell", e.spell)
        b:SetAttribute("unit", e.unit)
        local on = self.db.effects and e.spell and e.color
        shapeIcon(b, self.db.shape, size, on, e.color)
        local shaped = SHAPE_ART[self.db.shape] ~= nil
        for _, fx in ipairs(b.fx) do
            fx.tex:SetDrawLayer(shaped and "BACKGROUND" or "OVERLAY", fx.sub) -- behind a faded icon, over a framed one
            if on and not (shaped and fx.tex.square) then -- the square ring does not suit a faded edge; the halo and the star stay
                fx.tex:SetSize(size * fx.tex.scale, size * fx.tex.scale)
                fx.tex:SetVertexColor(e.color[1], e.color[2], e.color[3])
                fx.tex:Show(); fx.group:Play()
            else
                fx.group:Stop(); fx.tex:Hide()
            end
        end
        b:Show()
    end
    for i = #list + 1, #f.icons do local b = f.icons[i]; b.entry = nil; b:Hide(); for _, fx in ipairs(b.fx) do fx.group:Stop(); fx.tex:Hide() end end
    f:SetSize(math.max(#list, 3) * (size + 4), size + 16)
end

--- Throttled refresh: an OnUpdate that runs once (0.2 s later) and removes itself.
function B:Dirty()
    if self.dirty or not self.driver then return end
    self.dirty, self.acc = true, 0
    self.driver:SetScript("OnUpdate", function(d, el)
        self.acc = self.acc + el
        if self.acc < 0.2 then return end
        d:SetScript("OnUpdate", nil)
        self.dirty = false
        self:Update()
    end)
end

function B:Update()
    self:Compute()
    self:Render()
end

--- The shaman shield to keep up: the talent group's choice, else Water Shield for a healer spec and Lightning Shield otherwise;
--- the other one when the wanted one is not learned. nil when neither is.
function B.Shield(want)
    if not want then
        local S = CW.Specs
        local sp = S and S.enabled and S.Profile(S.Active())
        want = sp and sp.shield
        if not want then
            local focus = S and S.enabled and S.Focus(S.Active())
            if not focus then local G = CW.Modules.Get("Gear"); focus = G and G.enabled and G:Focus() end
            want = focus == "healer" and "water" or "lightning"
        end
    end
    local e = D.SHIELD[want] or D.SHIELD.lightning
    if D.Known(e) then return e end
    for _, k in ipairs(D.SHIELD_ORDER) do if D.Known(D.SHIELD[k]) then return D.SHIELD[k] end end
end

function B:OnEnable()
    if CW.Specs and not self.specHooked then -- each talent group can have its own imbues
        self.specHooked = true
        CW.Specs.Listen(function() if self.enabled then self:Dirty() end end)
    end
    if not self.frame then
        local f = CW.HUD.Create("buffreminder", { w = 120, h = 48, point = "CENTER", relPoint = "CENTER", x = 0, y = 180, label = L["Buff reminder"], panel = false })
        f.banner = Theme.CreateFontString(f, 12, "goldBright")
        f.banner:SetPoint("TOPLEFT", 0, 0)
        self.frame = f
        self.driver = CreateFrame("Frame")
    end
    if InCombatLockdown and InCombatLockdown() then self.frame:SetAlpha(1) else self.frame:Show() end
    self.inCombat = false
    self:Update()
end

function B:OnDisable()
    if self.driver then self.driver:SetScript("OnUpdate", nil) end
    self.dirty = false
    if self.frame then
        if InCombatLockdown and InCombatLockdown() then self.frame:SetAlpha(0) -- protected in combat
        else
            self.frame:Hide()
            for _, b in ipairs(self.frame.icons or {}) do b:Hide() end
        end
    end
end

function B:OnOption() self:Update() end

B:On("UNIT_AURA", function(self, _, unit)
    if unit == "player" or (type(unit) == "string" and (unit:find("^raid%d") or unit:find("^party%d"))) then self:Dirty() end
end)
local EVENTS = { "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_DEAD", "PLAYER_ALIVE",
    "PLAYER_UNGHOST", "PLAYER_UPDATE_RESTING", "PLAYER_MOUNT_DISPLAY_CHANGED" }
-- Vanilla 1.12 roster events: registering them on a modern client is forbidden (ADDON_ACTION_FORBIDDEN), so only without IsInGroup
if not IsInGroup then EVENTS[#EVENTS + 1] = "RAID_ROSTER_UPDATE"; EVENTS[#EVENTS + 1] = "PARTY_MEMBERS_CHANGED" end
for _, ev in ipairs(EVENTS) do
    B:On(ev, function(self, e)
        if e == "PLAYER_REGEN_ENABLED" then self.inCombat = false end
        self:Dirty()
    end)
end
B:On("UNIT_INVENTORY_CHANGED", function(self, _, unit) if unit == "player" then self:Dirty() end end)
B:On("PLAYER_REGEN_DISABLED", function(self)
    self.inCombat = true
    self:Compute()
    if self.db.soundOnCombat and (#self.selfList > 0 or (function() for _, g in ipairs(self.groupList) do if g.mine then return true end end end)()) then
        pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or "RaidWarning")
    end
    self:Render()
end)

-- /tw buffs: what the module sees (class, hiding reasons, aura icons, spellbook match) to fix icon tables
CW.Modules.RegisterCommand(B, "buffs", function(self, _, _, say)
    local class = playerClass()
    local set = scan("player")
    local n = 0
    say(format("class=%s resting=%s mounted=%s taxi=%s dead=%s combat=%s frame=%s", tostring(class), tostring(IsResting and IsResting()),
        tostring(IsMounted and IsMounted()), tostring(UnitOnTaxi and UnitOnTaxi("player")), tostring(UnitIsDeadOrGhost("player")),
        tostring(self.inCombat), tostring(self.frame and self.frame:IsShown())))
    for ic in pairs(set) do n = n + 1; say("  aura: " .. tostring(ic)) end
    say(format("auras=%d blind=%s quiet=%s self=%d group=%d", n, tostring(set.blind), tostring(self.quiet), #self.selfList, #self.groupList))
    for _, k in ipairs(class == "SHAMAN" and D.SHIELD_ORDER or {}) do
        local e = D.SHIELD[k]
        say(format("  %s: known=%s up=%s", e.name, tostring(D.Known(e)), tostring(hasAny(set, e))))
    end
    local wanted = class == "SHAMAN" and B.Shield()
    if wanted then say("  shield wanted: " .. wanted.name) end
    for _, e in ipairs(D.SELF[class] or {}) do if e.shield then e = B.Shield() or e end; say(format("  %s: known=%s up=%s icon=%s", e.name, tostring(D.Known(e)), tostring(hasAny(set, e)), tostring(D.Icon(e)))) end
    local book, shown = D.Book(), 0
    for _, b in ipairs(book) do
        local n = type(b.name) == "string" and b.name:lower() or ""
        if n:find("bouclier") or n:find("shield") or n:find("arme") or n:find("weapon") then
            say(format("  book: %s id=%s", tostring(b.name), tostring(b.id))); shown = shown + 1
        end
    end
    say(format("spell book: %d spells, %d shields/imbues listed", #book, shown))
    self:Update()
end)
