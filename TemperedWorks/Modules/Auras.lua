local ADDON_NAME, CW = ...
local L = CW.L

-- Auras: the look of the game's own buff and debuff buttons on you. Only restyled (never moved, hidden or replaced): the icon fades out
-- towards its edge with the same masks as the action buttons, a coloured glow in that shape shows the debuff type, the timer text is
-- restyled. Reuses the edge choices of the Buttons module.
local Theme = CW.Theme
local pcall, type = pcall, type

local Btn = CW.Modules.Get("Buttons")
local SHAPE_ART, SHAPES = Btn.SHAPE_ART, Btn.SHAPES

local TYPES = { Magic = "magicColor", Curse = "curseColor", Poison = "poisonColor", Disease = "diseaseColor" }

local A = CW.Modules.Register("Auras", {
    category = "interface",
    title = L["Auras"],
    desc = L["Restyles the game's buff and debuff icons: faded edges, a glow by debuff type, timer text."],
    icon = "star",
    default = false,
    defaults = { shape = "soft", buffGlow = false, debuffGlow = true, glow = 4, glowAlpha = 80, timerSize = 11, timerOutline = true,
        buffColor = { 0.3, 0.7, 1 }, harmfulColor = { 0.8, 0.1, 0.1 }, magicColor = { 0.2, 0.6, 1 }, curseColor = { 0.6, 0.2, 1 },
        poisonColor = { 0.2, 0.8, 0.2 }, diseaseColor = { 0.6, 0.4, 0.1 } },
    options = {
        { key = "shape", basic = true, group = L["Appearance"], type = "shape", label = L["Icon edge"], art = SHAPE_ART, choices = SHAPES,
          hint = L["Replaces the frame: the aura texture itself fades out towards its edge."] },
        { key = "debuffGlow", basic = true, group = L["Glow"], type = "check", label = L["Debuff glow"], hint = L["A glow in the icon's shape, coloured by debuff type."] },
        { key = "buffGlow", group = L["Glow"], type = "check", label = L["Buff glow"], hint = L["The same glow on your buffs, in one colour."] },
        { key = "glow", group = L["Glow"], type = "number", min = 2, max = 10, step = 1, label = L["Glow size"], hint = L["How far the glow reaches past the icon, in pixels."] },
        { key = "glowAlpha", group = L["Glow"], type = "number", min = 20, max = 100, step = 10, label = L["Glow strength (%)"], hint = L["How opaque the glow is."] },
        { key = "buffColor", group = L["Colours"], type = "color", label = L["Buff colour"], hint = L["Glow of your buffs."] },
        { key = "harmfulColor", group = L["Colours"], type = "color", label = L["Other debuffs"], hint = L["Glow of a debuff with no type."] },
        { key = "magicColor", group = L["Colours"], type = "color", label = L["Magic"], hint = L["Glow of a magic debuff."] },
        { key = "curseColor", group = L["Colours"], type = "color", label = L["Curse"], hint = L["Glow of a curse."] },
        { key = "poisonColor", group = L["Colours"], type = "color", label = L["Poison"], hint = L["Glow of a poison."] },
        { key = "diseaseColor", group = L["Colours"], type = "color", label = L["Disease"], hint = L["Glow of a disease."] },
        { key = "timerSize", group = L["Timer"], type = "number", min = 8, max = 18, step = 1, label = L["Timer size"], hint = L["Size of the time left under each icon."] },
        { key = "timerOutline", group = L["Timer"], type = "check", label = L["Timer outline"], hint = L["Draw an outline around the timer."] },
    },
})

--- Calls fn(button, isDebuff) for every player aura button found (old-style names and the newer container's frames), once each.
local function each(fn)
    local seen = {}
    local function visit(b, debuff)
        if type(b) == "table" and not seen[b] and b.GetObjectType then seen[b] = true; fn(b, debuff) end
    end
    for i = 1, 40 do visit(_G["BuffButton" .. i], false) end
    for i = 1, 16 do visit(_G["DebuffButton" .. i], true) end
    for i = 1, 3 do visit(_G["TempEnchant" .. i], false) end
    for _, fname in ipairs({ "BuffFrame", "DebuffFrame" }) do
        pcall(function()
            local c = _G[fname] and _G[fname].AuraContainer
            if not c then return end
            for _, b in ipairs(c.auraFrames or {}) do visit(b, fname == "DebuffFrame") end
            -- this client's aura buttons are anonymous children of the container (an Icon texture and a Duration text)
            for _, b in ipairs({ c:GetChildren() }) do if b.Icon then visit(b, fname == "DebuffFrame") end end
        end)
    end
end
A.Each = each

local function parts(b)
    local n = b.GetName and b:GetName()
    return b.Icon or (n and _G[n .. "Icon"]), b.DebuffBorder or b.Border or (n and _G[n .. "Border"]), b.Duration or (n and _G[n .. "Duration"])
end

--- Dispel type of a debuff button ("Magic", "Curse"…), or nil (also when the value is secret in combat).
local function debuffType(b)
    -- never b:GetID(): on this client it reads buttonInfo.index, and an unused button has no buttonInfo
    local info = type(b.buttonInfo) == "table" and b.buttonInfo or nil
    if not info then return nil end
    local idx = info.index or b.auraIndex
    local iid = info.auraInstanceID or b.auraInstanceID
    if (not idx or idx == 0) and not iid then return nil end
    local t
    pcall(function()
        local d
        if iid and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then d = C_UnitAuras.GetAuraDataByAuraInstanceID("player", iid) end
        d = d or (idx and idx ~= 0 and C_UnitAuras and C_UnitAuras.GetAuraDataByIndex and C_UnitAuras.GetAuraDataByIndex("player", idx, "HARMFUL"))
        t = d and d.dispelName
        if t == nil and idx and idx ~= 0 and UnitDebuff then t = select(5, UnitDebuff("player", idx)) end
        if _G.issecretvalue and _G.issecretvalue(t) then t = nil end
        if type(t) ~= "string" then t = nil end
    end)
    return t
end

local function skin(self, b, debuff)
    local db = self.db
    local icon, border, dur = parts(b)
    local art = self.enabled and SHAPE_ART[db.shape] or nil
    if icon and icon.AddMaskTexture and b.CreateMaskTexture then
        if art and not b.twMask then b.twMask = b:CreateMaskTexture(); b.twMask:SetAllPoints(icon) end
        if b.twMask then
            if art then
                b.twMask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                if not b.twMasked then b.twMasked = true; pcall(icon.AddMaskTexture, icon, b.twMask) end
            elseif b.twMasked then
                b.twMasked = nil; pcall(icon.RemoveMaskTexture, icon, b.twMask)
            end
        end
    end
    for _, t in ipairs({ border or false, b.TempEnchantBorder or false }) do if t and t.SetAlpha then t:SetAlpha(art and 0 or 1) end end
    -- glow: a coloured blob behind the icon, in its shape
    if art and not b.twGlow and b.CreateMaskTexture then
        b.twGlow = b:CreateTexture(nil, "BACKGROUND", nil, -2); b.twGlow:SetTexture(Theme.WHITE)
        b.twGlowMask = b:CreateMaskTexture(); pcall(b.twGlow.AddMaskTexture, b.twGlow, b.twGlowMask)
    end
    if b.twGlow then
        local want = art and (debuff and db.debuffGlow or (not debuff and db.buffGlow))
        if want and icon then
            local c = debuff and db[TYPES[debuffType(b) or ""] or "harmfulColor"] or db.buffColor
            b.twGlow:SetVertexColor(c[1], c[2], c[3], db.glowAlpha / 100)
            for _, r in ipairs({ b.twGlow, b.twGlowMask }) do
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", icon, "TOPLEFT", -db.glow, db.glow); r:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", db.glow, -db.glow)
            end
            b.twGlowMask:SetTexture(Theme.Art[art], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            b.twGlow:Show()
        else
            b.twGlow:Hide()
        end
    end
    if dur and dur.GetFont and self.enabled then
        local font = dur:GetFont()
        if font then dur:SetFont(font, db.timerSize, db.timerOutline and "OUTLINE" or "") end
    end
end

local gen = 0 -- bumped whenever the look changes (settings, enable, disable): every button is restyled once
--- `onlyChanged` (the ticker): skip a button already styled for this generation and debuff type.
function A:Apply(onlyChanged)
    each(function(b, debuff)
        local dt = onlyChanged == true and debuff and debuffType(b) or nil
        if onlyChanged == true and b.twGen == gen and b.twType == dt then return end
        b.twGen, b.twType = gen, dt
        local ok, err = pcall(skin, self, b, debuff)
        if not ok then CW.Errors.Note(self, err) end
    end)
end
local function reskin(self) gen = gen + 1; self:Apply() end
A.OnOption, A.OnEnable, A.OnDisable = reskin, reskin, reskin -- an off module takes its masks, glows and alpha back off (the timer size returns at the next /reload)

-- new aura buttons appear and debuff types change: a short pass keeps them all styled
A:Every(0.5, function(self) self:Apply(true) end)
A:On("UNIT_AURA", function(self, _, unit) if unit == "player" then self:Apply() end end)

-- /tw auras: what the module sees and does to the aura buttons (for finding why a client does not skin)
CW.Modules.RegisterCommand(A, "auras", function(self, _, _, say)
    say("shape=" .. tostring(self.db.shape) .. " art=" .. tostring(SHAPE_ART[self.db.shape]) .. " enabled=" .. tostring(self.enabled))
    local n = 0
    each(function(b, debuff)
        n = n + 1
        local ok, err = pcall(skin, self, b, debuff)
        local icon = parts(b)
        say(n .. (debuff and " debuff " or " buff ") .. tostring(b.auraType) .. " icon=" .. tostring(icon) .. " masked=" .. tostring(b.twMasked) ..
            " masks=" .. tostring(icon and icon.GetNumMaskTextures and icon:GetNumMaskTextures()) .. (ok and "" or (" ERROR " .. tostring(err))))
    end)
    say(n .. " aura buttons found")
end)
