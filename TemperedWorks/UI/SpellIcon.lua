local ADDON_NAME, CW = ...

-- SpellIcon: the icon shared by the class kit and the tracker. A themed 1 px frame, the spell texture, the game's cooldown
-- spiral fed with a duration object (nothing compared, so secret cooldowns in combat cannot break it), a stack / charge count,
-- the effect layers of CW.Anim, and a tint for "not enough resource" / "out of range" built through the game's colour curves,
-- which accept the secret booleans the game hands out in combat.
--
--   local f = CW.SpellIcon.New(parent, size)
--   f:SetSpell(id)  f:UpdateCooldown()  f:UpdateUsable(range)  f:UpdateCharges()  f:SetGlow(on)  f:Ready()  f:Pop()
--   f.onReady = function(f) end   -- called when the cooldown sweep ends (the game's OnCooldownDone, never a comparison)
local Theme, Anim = CW.Theme, CW.Anim
local SI = {}
CW.SpellIcon = SI
local pcall, type = pcall, type

local function secret(v) return issecretvalue and issecretvalue(v) end

--- Texture of a spell (pcall: unknown ids answer nil, never an error).
function SI.Texture(id)
    if not id then return nil end
    local ok, t
    if C_Spell and C_Spell.GetSpellTexture then ok, t = pcall(C_Spell.GetSpellTexture, id) end
    if (not ok or not t) and GetSpellTexture then ok, t = pcall(GetSpellTexture, id) end
    return ok and t or nil
end

--- Localized name of a spell, from the client (so frFR needs no table), or nil.
function SI.Name(id)
    if not id then return nil end
    if secret(id) then return nil end -- a secret id (combat events) is never looked up: its name would be secret too
    if C_Spell and C_Spell.GetSpellName then local ok, n = pcall(C_Spell.GetSpellName, id); if ok and type(n) == "string" and not secret(n) then return n end end
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, i = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(i) == "table" and type(i.name) == "string" and not secret(i.name) then return i.name end
    end
    return nil
end

--- Tint colours: usable, not enough resource (blue), out of range (red).
SI.TINT = { ok = { 1, 1, 1, 1 }, power = { 0.35, 0.5, 1, 1 }, range = { 1, 0.3, 0.25, 1 } }

local curveColors
local function colors()
    if curveColors ~= nil then return curveColors end
    curveColors = false
    if CreateColor then
        local ok, c = pcall(function()
            return { ok = CreateColor(1, 1, 1, 1), power = CreateColor(0.35, 0.5, 1, 1), range = CreateColor(1, 0.3, 0.25, 1) }
        end)
        if ok then curveColors = c end
    end
    return curveColors
end

--- Pure-ish: the tint for (usable, outOfRange) when both are plain booleans; nil when a value is secret or missing.
function SI.PlainTint(usable, noPower, inRange)
    if type(usable) ~= "boolean" then return nil end
    if inRange == false then return SI.TINT.range end
    if not usable and noPower then return SI.TINT.power end
    if not usable then return SI.TINT.power end
    return SI.TINT.ok
end

local function setTint(f, c) pcall(f.tex.SetVertexColor, f.tex, c[1], c[2], c[3], c[4] or 1) end

local Icon = {}

--- A new icon of `size` pixels in `parent`.
function SI.New(parent, size)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    for k, fn in pairs(Icon) do f[k] = fn end
    Theme.ApplyBackdrop(f, "bg", "border")
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetPoint("TOPLEFT", 1, -1); f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    f.cd:SetAllPoints(f.tex)
    pcall(f.cd.SetHideCountdownNumbers, f.cd, false)
    pcall(f.cd.SetDrawEdge, f.cd, true)
    -- the swipe is the "recharging" dim, drawn by the game (nothing to compare): a plain light veil over the same icon
    pcall(f.cd.SetSwipeTexture, f.cd, Theme.WHITE, 0, 0, 0, 0.55)
    pcall(f.cd.SetSwipeColor, f.cd, 0, 0, 0, 0.55)
    pcall(f.cd.SetDrawBling, f.cd, false) -- our own "ready" animation replaces the game's star
    pcall(f.cd.SetEdgeTexture, f.cd, Theme.ClassArt("edge_spark"))
    f.cd:SetScript("OnCooldownDone", function()
        f.cooling = nil
        if f.desat then pcall(f.tex.SetDesaturated, f.tex, false) end
        if f.onReady then f.onReady(f) end
    end)
    f.count = Theme.CreateFontString(f, 12, "white", "OVERLAY")
    f.count:SetPoint("BOTTOMRIGHT", -2, 2)
    f.label = Theme.CreateFontString(f, 10, "sand", "OVERLAY")
    f.label:SetPoint("TOP", f, "BOTTOM", 0, -2)
    f.label:Hide()
    Anim.Decorate(f, size)
    f:SetIconSize(size or 36)
    f:Hide()
    return f
end

function Icon:SetIconSize(size)
    self.size = size
    self:SetSize(size, size)
    -- the countdown is the game's own number (it keeps working in combat): sized to the icon, outlined, centred
    pcall(function()
        local fs = self.cd:GetCountdownFontString()
        if fs then
            fs:SetFont(STANDARD_TEXT_FONT, math.max(10, math.floor(size * 0.42)), "OUTLINE")
            fs:ClearAllPoints(); fs:SetPoint("CENTER", self.cd, "CENTER", 0, 0)
        end
    end)
    Anim.Resize(self, size)
end

--- Show spell `id` (texture from the client). Returns false when the client knows no texture for it.
function Icon:SetSpell(id, texture)
    self.spell = id
    local t = texture or SI.Texture(id)
    if not t then return false end
    pcall(self.tex.SetTexture, self.tex, t)
    return true
end

--- Cooldown of the spell, global cooldown ignored: duration object first (secret-safe), then the old table.
function Icon:UpdateCooldown()
    local id, cd = self.spell, self.cd
    if not id then return end
    local dur
    if C_Spell and C_Spell.GetSpellCooldownDuration then
        local ok, d = pcall(C_Spell.GetSpellCooldownDuration, id, true)
        if ok then dur = d end
    end
    if dur and cd.SetCooldownFromDurationObject then
        if not pcall(cd.SetCooldownFromDurationObject, cd, dur, true) then pcall(cd.SetCooldownFromDurationObject, cd, dur) end
    elseif C_Spell and C_Spell.GetSpellCooldown then
        local ok, c = pcall(C_Spell.GetSpellCooldown, id)
        if ok and type(c) == "table" then pcall(cd.SetCooldown, cd, c.startTime, c.duration) else pcall(cd.Clear, cd) end
    end
    -- desaturate while recharging, only when the game lets us read it (out of combat); the swipe already darkens it in combat
    if self.desat and C_Spell and C_Spell.GetSpellCooldown then
        local ok, c = pcall(C_Spell.GetSpellCooldown, id)
        if ok and type(c) == "table" and not secret(c.duration) and type(c.duration) == "number" then
            local cooling = c.duration > 1.5 and not (c.isOnGCD == true)
            self.cooling = cooling or nil
            pcall(self.tex.SetDesaturated, self.tex, cooling)
        end
    end
end

--- Charges of the spell as the count text (handed over as is: may be secret).
function Icon:UpdateCharges()
    if not (self.spell and C_Spell and C_Spell.GetSpellCharges) then return end
    local ok, ch = pcall(C_Spell.GetSpellCharges, self.spell)
    if ok and type(ch) == "table" and ch.maxCharges then
        local ok2 = pcall(function()
            if not secret(ch.maxCharges) and ch.maxCharges <= 1 then self.count:SetText("") else self.count:SetText(ch.currentCharges) end
        end)
        if not ok2 then pcall(self.count.SetText, self.count, ch.currentCharges) end
    end
end

--- Tint for "not enough resource" (blue) and, with `range`, "out of range" (red). Plain booleans are read; secret ones go
--- through C_CurveUtil.EvaluateColorFromBoolean, which takes them as they are.
function Icon:UpdateUsable(range)
    local id = self.spell
    if not id or not (C_Spell and C_Spell.IsSpellUsable) then return end
    local ok, usable, noPower = pcall(C_Spell.IsSpellUsable, id)
    if not ok then return end
    local inRange
    if range and C_Spell.IsSpellInRange and UnitExists and UnitExists("target") then
        local ok2, r = pcall(C_Spell.IsSpellInRange, id, "target")
        if ok2 then inRange = r end
    end
    local plain = (not secret(usable)) and (inRange == nil or not secret(inRange)) and SI.PlainTint(usable, noPower, inRange)
    if plain then setTint(self, plain); return end
    local cc, CU = colors(), C_CurveUtil
    if not (cc and CU and CU.EvaluateColorFromBoolean) then return end
    pcall(function()
        local c = CU.EvaluateColorFromBoolean(usable, cc.ok, cc.power)
        if inRange ~= nil then c = CU.EvaluateColorFromBoolean(inRange, c, cc.range) end
        self.tex:SetVertexColor(c:GetRGBA())
    end)
end

--- Alpha bound to "usable" (reactive spells such as Overpower): 1 when usable, `off` otherwise; secret-safe. Returns the
--- plain answer when it could be read (true / false), else nil.
function Icon:BindUsableAlpha(off)
    local id = self.spell
    if not id or not (C_Spell and C_Spell.IsSpellUsable) then return nil end
    local ok, usable = pcall(C_Spell.IsSpellUsable, id)
    if not ok then return nil end
    if type(usable) == "boolean" and not secret(usable) then self:SetAlpha(usable and 1 or off); return usable end
    local CU = C_CurveUtil
    if CU and CU.EvaluateColorValueFromBoolean then pcall(function() self:SetAlpha(CU.EvaluateColorValueFromBoolean(usable, 1, off)) end) end
    return nil
end

function Icon:SetGlow(on, r, g, b) Anim.SetGlow(self, on, r, g, b) end
function Icon:SetUrgent(on) Anim.SetUrgent(self, on) end
function Icon:Ready() Anim.Ready(self) end
function Icon:Pop() Anim.Pop(self) end
function Icon:Shake() Anim.Shake(self) end

--- Placeholder look (an aura that is not up): faint and grey, or normal.
function Icon:SetMissing(on)
    pcall(self.tex.SetDesaturated, self.tex, on and true or false)
    self:SetAlpha(on and 0.35 or 1)
end
