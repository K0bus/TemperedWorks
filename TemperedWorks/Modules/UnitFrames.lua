local ADDON_NAME, CW = ...
local L = CW.L

-- Unit frames: your own player and target frames, secure buttons (click = target, right-click = menu) with health and power bars,
-- name, level, health text, absorb, elite border and raid marker. Built for this client, where health, power, the target's name and
-- class are secret values: they are only ever handed to bars and texts (SetValue, SetText, SetFormattedText), never compared or
-- calculated. What the game lets code read (level, reaction, classification, dead, connected, maximum health) drives the logic.
-- Secure frames cannot be created, moved, resized or re-anchored in combat: that work waits for the end of the fight.
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type, max = string.format, ipairs, pairs, pcall, type, math.max

--- Look of one aura icon, shared by the game's aura buttons and our drawn icons: bd = backdrop frame, cd = cooldown, fs = stack count.
--- st = { border = {r,g,b} | false (no frame) | nil (keep), font, flags, stackSize, timerSize, timer, swipe }. Every call in a pcall.
function CW.StyleAuraParts(bd, cd, fs, st)
    if not st then return end
    if bd and st.border ~= nil then
        local c = st.border
        pcall(bd.SetBackdropBorderColor, bd, c and c[1] or 0, c and c[2] or 0, c and c[3] or 0, c and 1 or 0)
    end
    if fs and st.font then pcall(fs.SetFont, fs, st.font, st.stackSize or 12, st.flags or "") end
    if cd then
        pcall(function()
            if st.font and cd.GetCountdownFontString then cd:GetCountdownFontString():SetFont(st.font, st.timerSize or 10, st.flags or "") end
            if st.timer ~= nil then cd:SetHideCountdownNumbers(not st.timer) end
            if st.swipe ~= nil then cd:SetDrawSwipe(st.swipe); cd:SetDrawEdge(st.swipe) end
        end)
    end
end

--- The initializer of one aura button of a container group: icon, cooldown, count, 1 px frame in colour `border`.
local function auraButtonInit(c, border)
    return function(btn)
        c.btns[#c.btns + 1] = btn
        local ok3, e3 = pcall(function()
            btn:SetSize(c.size, c.size) -- the container does not size its buttons: a button without a size draws nothing
            -- same look as the Tracker icons: 1 px frame, inset icon, themed stack count
            local bd = CreateFrame("Frame", nil, btn, "BackdropTemplate")
            bd:SetAllPoints(btn)
            bd:SetFrameLevel(max(0, btn:GetFrameLevel() - 1)) -- behind the icon texture, which is drawn by the button itself
            Theme.ApplyBackdrop(bd, "bg", "border")
            bd:SetBackdropBorderColor(border[1], border[2], border[3])
            local tex = btn:CreateTexture(nil, "ARTWORK")
            tex:SetPoint("TOPLEFT", 1, -1); tex:SetPoint("BOTTOMRIGHT", -1, 1)
            tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            btn:SetIcon(tex)
            local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
            cd:SetAllPoints(tex)
            cd:SetHideCountdownNumbers(false)
            btn:SetDurationCooldown(cd)
            local fs = Theme.CreateFontString(btn, 12, "white", "OVERLAY")
            fs:SetPoint("BOTTOMRIGHT", -2, 2)
            btn:SetApplicationCount(fs, {})
            btn.twBd, btn.twCd, btn.twFs = bd, cd, fs
            CW.StyleAuraParts(bd, cd, fs, c.style)
        end)
        if not ok3 then CW.AuraGroupError = tostring(e3) end -- shown by /tw uf container
    end
end

--- The game's own aura display (AuraContainer, patch 12.1): it shows the auras of a unit for a filter string in combat and in instances,
--- where addon code is not allowed to read them. Our code only describes it (unit, filter, size, spacing) and gives each button its
--- icon, cooldown and count regions; the game fills them. Returns the container, or nil and why (no such frame in this client...).
--- o = { max, size, gap, border = {r, g, b} }. The group key is "g".
function CW.AuraGroup(parent, unit, filter, o)
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    if not ok or type(c) ~= "table" then return nil, tostring(c) end
    c.size, c.btns, c.style = o.size, {}, o.style
    local ok2, err = pcall(function()
        c:SetEnabled(false)
        -- same order as Platynator: empty group + initializer, then the options one call at a time
        c:AddAuraGroup("g", "", { initializeFrame = auraButtonInit(c, o.border) })
        c:SetUnit(unit)
    end)
    if not ok2 then return nil, tostring(err) end
    CW.AuraGroupSet(c, { filter = filter, max = o.max, size = o.size, gap = o.gap, style = o.style })
    return c
end

--- A second group `key` in container `c` (made by CW.AuraGroup), with the same icon look and border `o.border`; laid out after the
--- first one (layoutIndex 2). Returns true when the game took it. Set it up with CW.AuraGroupSetExtra.
function CW.AuraGroupAdd(c, key, o)
    if not c then return false end
    if c.extra and c.extra[key] then return true end
    local ok = pcall(c.AddAuraGroup, c, key, "", { initializeFrame = auraButtonInit(c, o.border), layout = { layoutIndex = 2 } })
    if ok then c.extra = c.extra or {}; c.extra[key] = true end
    return ok
end

--- Describe the extra group `key`: o = { enabled, filter, max, candidates (candidateFilters table), spacing, groupSpacing }.
function CW.AuraGroupSetExtra(c, key, o)
    if not (c and c.extra and c.extra[key]) then return end
    if not o.enabled then pcall(c.SetAuraGroupEnabled, c, key, false) return end
    pcall(c.SetAuraGroupLayout, c, key, { elementSpacing = o.spacing or 1, lineSpacing = 1, groupSpacing = o.groupSpacing or 2, layoutIndex = 2 })
    if o.filter then pcall(c.SetAuraGroupFilterString, c, key, o.filter) end
    if o.candidates then pcall(c.SetAuraGroupCandidateFilters, c, key, o.candidates) end
    pcall(c.SetAuraGroupMaxFrameCount, c, key, o.max or 1)
    pcall(c.SetAuraGroupEnabled, c, key, true)
end

--- Rebuild every icon of container `c` from the unit's current auras. The container only follows UNIT_AURA for its unit token: when
--- the token now names someone else (raid reshuffle) or updates were missed (member far away, reconnect), its list goes stale.
function CW.AuraGroupRefresh(c)
    if c then pcall(c.UpdateAllAuras, c) end
end

--- Resize / refilter an AuraGroup container (every call in its own pcall). It also (re)enables the group and the container: a
--- container is disabled until SetEnabled(true), which is what Platynator does after SetUnit.
--- o.candidates: candidate filters of the main group (a table; {} clears them); nil leaves them as they are.
function CW.AuraGroupSet(c, o)
    if not c then return end
    c.size = o.size
    if o.style then c.style = o.style end
    for _, btn in ipairs(c.btns or {}) do
        pcall(btn.SetSize, btn, o.size, o.size)
        CW.StyleAuraParts(btn.twBd, btn.twCd, btn.twFs, c.style)
    end
    pcall(c.SetAuraGroupLayout, c, "g", { elementSpacing = o.gap, lineSpacing = o.gap })
    if o.filter then pcall(c.SetAuraGroupFilterString, c, "g", o.filter) end
    if o.candidates then pcall(c.SetAuraGroupCandidateFilters, c, "g", o.candidates) end
    pcall(c.SetAuraGroupMaxFrameCount, c, "g", o.max)
    pcall(c.SetAuraGroupEnabled, c, "g", true)
    pcall(c.SetEnabled, c, true)
end

----------------------------------------------------------------------
-- Dispel highlight: an outline (and/or a fill) in the colour of a debuff's dispel type (magic blue, curse purple, disease brown,
-- poison green) around any frame. Addon code cannot read other units' auras in combat, so the game paints it: an AuraContainer with
-- one invisible 1 px button per debuff, whose textures (anchored on the target frame) are registered with AddDispelTypeTexture in
-- PreserveAsset style. The game shows a button only while it holds an aura, and colours / hides its textures from the aura's dispel
-- type (untyped: hidden). Our code never sees the aura. Source: oUF elements/auras.lua, ConsolePort 3.3.11 (SetAuraBorder is gone).
----------------------------------------------------------------------
--- Pure: the filter string and how many buttons for a dispel highlight mode ("dispel" = what you can dispel, "all" = any typed debuff).
function CW.DispelFilter(mode)
    if mode == "all" then return "HARMFUL", 4 end -- several buttons: the first debuff may have no type, the next one may
    if mode == "dispel" then return "HARMFUL|RAID", 1 end
    return nil, 0
end

local function dispelTextureOptions()
    local E = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    return { style = E and E.PreserveAsset or 3, showWhenHarmful = true, showWhenHelpful = false }
end

--- Place the textures of one highlight button on the target frame: four edges `c.thick` px thick inside its border, and/or a fill.
local function placeDispel(c, btn)
    local f, th = c.twTarget, c.thick or 2
    local e = btn.twEdges
    if e then
        for _, t in ipairs(e) do t:ClearAllPoints() end
        e[1]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0); e[1]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0); e[1]:SetHeight(th)
        e[2]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0); e[2]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0); e[2]:SetHeight(th)
        e[3]:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -th); e[3]:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, th); e[3]:SetWidth(th)
        e[4]:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -th); e[4]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, th); e[4]:SetWidth(th)
        for _, t in ipairs(e) do t:SetAlpha(c.edgeAlpha or 1) end
    end
    if btn.twFill then
        btn.twFill:ClearAllPoints()
        btn.twFill:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1); btn.twFill:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
        btn.twFill:SetAlpha(c.fillAlpha or 0.5)
    end
end

local function dispelTexture(btn, layer, sub)
    local t = btn:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(Theme.WHITE)
    local add = btn.AddDispelTypeTexture or btn.SetAuraBorder -- the second: older clients
    local ok, err = pcall(add, btn, t, dispelTextureOptions())
    if not ok then CW.DispelGlowError = tostring(err); t:Hide() end
    return t
end

local function dispelButtonInit(c)
    return function(btn)
        c.btns[#c.btns + 1] = btn
        local ok, err = pcall(function()
            btn:SetSize(1, 1) -- a button without a size draws nothing; its textures sit on the target frame
            pcall(btn.EnableMouse, btn, false) -- no aura tooltip, no click stolen from the frame under it
            if c.look ~= "fill" then
                btn.twEdges = {}
                for i = 1, 4 do btn.twEdges[i] = dispelTexture(btn, "OVERLAY", 6) end
            end
            if c.look ~= "border" then btn.twFill = dispelTexture(btn, "ARTWORK", 7) end
            placeDispel(c, btn)
        end)
        if not ok then CW.DispelGlowError = tostring(err) end
    end
end

--- A dispel highlight on `frame` for `unit`. o = { mode = "dispel" | "all" | "none", look = "border" | "fill" | "both" (fixed at
--- creation), thickness, fillAlpha, edgeAlpha, level (frame levels above `frame`, default 5) }. Returns the container, or nil and why.
--- Nothing secure: made, set and moved in combat too. Follow a new unit with SetUnit + CW.AuraGroupRefresh (like the aura strips).
function CW.DispelGlow(frame, unit, o)
    local holder = CreateFrame("Frame", nil, frame)
    holder:SetAllPoints(frame)
    holder:SetFrameLevel(frame:GetFrameLevel() + (o.level or 5))
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, holder, "CustomAuraContainerTemplate")
    if not ok or type(c) ~= "table" then return nil, tostring(c) end
    c.twTarget, c.twHolder, c.btns, c.look = frame, holder, {}, o.look or "border"
    local ok2, err = pcall(function()
        c:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        c:SetSize(4, 4)
        c:SetEnabled(false)
        c:AddAuraGroup("g", "", { initializeFrame = dispelButtonInit(c) })
        c:SetUnit(unit)
    end)
    if not ok2 then return nil, tostring(err) end
    CW.DispelGlowSet(c, o)
    return c
end

--- Change the mode, thickness or opacity of a dispel highlight (every call in a pcall).
function CW.DispelGlowSet(c, o)
    if not c then return end
    if o.thickness then c.thick = o.thickness end
    if o.fillAlpha then c.fillAlpha = o.fillAlpha end
    if o.edgeAlpha then c.edgeAlpha = o.edgeAlpha end
    for _, btn in ipairs(c.btns) do pcall(placeDispel, c, btn) end
    local filter, n = CW.DispelFilter(o.mode)
    pcall(c.SetAuraGroupLayout, c, "g", { elementSpacing = 0, lineSpacing = 0 })
    if filter then
        pcall(c.SetAuraGroupFilterString, c, "g", filter)
        pcall(c.SetAuraGroupMaxFrameCount, c, "g", n)
    end
    local on = filter and true or false
    pcall(c.SetAuraGroupEnabled, c, "g", on)
    pcall(c.SetEnabled, c, on)
    pcall(c.SetShown, c, on)
    if on then CW.AuraGroupRefresh(c) end
end

--- The auras of `unit` for `filter`, up to `count`, as a list of the game's aura data. The list call first (it is the one the game
--- keeps working in combat), then the index loop; every call in a pcall. The fields of an entry may be secret: only hand them to widgets.
function CW.UnitAuras(unit, filter, count)
    local C = C_UnitAuras
    local out = {}
    if not (C and count and count > 0) then return out, true end
    local readable = false -- did any call go through (even with an empty answer)? In combat on an enemy none does
    -- in combat the game refuses the calls that hand over aura records to addon code ("cannot be accessed when secret while tainted"):
    -- the instance numbers first, one record at a time, then the lists
    if C.GetUnitAuraInstanceIDs and C.GetAuraDataByAuraInstanceID then
        local ok, ids = pcall(C.GetUnitAuraInstanceIDs, unit, filter)
        if ok and type(ids) == "table" then
            readable = true
            for i = 1, math.min(#ids, count) do
                local ok2, d = pcall(C.GetAuraDataByAuraInstanceID, unit, ids[i])
                if ok2 and d then out[#out + 1] = d end
            end
            if #out > 0 then return out, true end
        end
    end
    if C.GetUnitAuras then
        local ok, list = pcall(C.GetUnitAuras, unit, filter, count)
        if ok and type(list) == "table" then
            readable = true
            for i = 1, math.min(#list, count) do out[i] = list[i] end
            if #out > 0 then return out, true end
        end
    end
    if C.GetAuraDataByIndex then
        for i = 1, count do
            local ok, d = pcall(C.GetAuraDataByIndex, unit, i, filter)
            if not ok then break end
            readable = true
            if not d then break end
            out[#out + 1] = d
        end
    end
    return out, readable
end

local U = CW.Modules.Register("UnitFrames", {
    category = "combat",
    subpages = {
        { title = L["Editor"], icon = "gear", extra = true, extraFirst = true, pinned = true, groups = { L["Size"], L["Portrait"], L["Bars"], L["Combo points"], L["Text"] },
          desc = L["Change the look of the frames and see it at once on a simulated player and target frame."] },
        { title = L["Indicators"], icon = "list", groups = { L["Indicators"], L["Dispel outline"] }, desc = L["The small badges on the portrait (group role, PvP state, resting) and the outline in the colour of a debuff you can dispel."] },
        { title = L["Auras"], icon = "list", groups = { L["Auras"], L["Party auras"] }, desc = L["The buff and debuff icons of the target and of the party members."] },
        { title = L["Party range"], icon = "list", groups = { L["Party range"] }, desc = L["Fading out-of-range party members."] },
        { title = L["Game frames"], icon = "list", groups = { L["Game frames"] }, desc = L["Which of the game's own unit frames to hide."] },
    },
    title = L["Unit frames"],
    desc = L["Your player and target frames: health and power bars, name, level, health text, absorb and elite border."],
    icon = "star",
    default = false, -- off until chosen: with the game's frames hidden, a bug would leave you without them (the Complete preset turns it on)
    defaults = { showPlayer = true, showTarget = true, width = 230, height = 56, portrait = true, mirrorTarget = true, powerBar = true, showAbsorb = true, showLevel = true,
        healthText = "both", classColor = true, hidePlayer = true, hideTarget = true, showAuras = true, auraSize = 20, auraCount = 8, nameOnBar = false, levelColor = true, showRest = true,
        showFocus = true, showPet = true, showToT = true, hideFocus = true, hidePet = true, showCast = true, showParty = true, hideParty = true, showRole = true, showPvp = true, barTexture = "gloss", nativeAuras = true, manaColor = { 0.25, 0.6, 1 }, manaText = "never", manaFormat = "percent", druidMana = true, druidAlign = "left", druidWidth = 60, druidHeight = 8, comboPoints = true, comboPos = "below", shamanMaelstrom = true, vanillaDragon = false, dimRange = true, rangeAlpha = 45, healSpell = "",
        partyBuffs = "mine", partyDebuffs = "all", partyAuraPos = "right", partyAuraSize = 18, partyAuraCount = 4,
        dispelOutline = "dispel", dispelThickness = 2 },
    options = {
        { key = "showPlayer", basic = true, group = L["Frames"], type = "check", label = L["Player frame"], hint = L["Your own frame. Drag it while the game's Edit Mode is open."] },
        { key = "showTarget", basic = true, group = L["Frames"], type = "check", label = L["Target frame"], hint = L["Shown while you have a target. Drag it while the game's Edit Mode is open."] },
        { key = "showFocus", basic = true, group = L["Frames"], type = "check", label = L["Focus frame"], hint = L["Shown while you have a focus. Drag it while the game's Edit Mode is open."] },
        { key = "showPet", group = L["Frames"], type = "check", label = L["Pet frame"], hint = L["Shown while you have a pet. Drag it while the game's Edit Mode is open."] },
        { key = "showToT", group = L["Frames"], type = "check", label = L["Target of target frame"], hint = L["A smaller frame for what your target is targeting."] },
        { key = "showParty", basic = true, group = L["Frames"], type = "check", label = L["Party frames"], hint = L["Four smaller frames for your party members, shown while you are in a group. Drag them while the game's Edit Mode is open."] },
        { key = "width", group = L["Size"], type = "number", min = 120, max = 420, step = 10, label = L["Width"], hint = L["Width of both frames, in pixels."] },
        { key = "height", group = L["Size"], type = "number", min = 48, max = 90, step = 2, label = L["Height"], hint = L["Height of both frames, in pixels. The portrait ring is drawn at this size: 56 is sharpest."] },
        { key = "portrait", basic = true, group = L["Portrait"], type = "check", label = L["Portrait"], hint = L["A round portrait with a ring: gold and studded for elites, silver for rares."] },
        { key = "mirrorTarget", group = L["Portrait"], type = "check", label = L["Portrait on the right of the target"], hint = L["The target frame is mirrored, like the game's own."] },
        { key = "vanillaDragon", group = L["Portrait"], type = "check", label = L["Dragon for rare and elite"], hint = L["Draws a gold (elite) or silver (rare) dragon around the portrait of rare and elite targets, instead of the crown."] },
        { key = "barTexture", group = L["Bars"], type = "texture", default = "gloss", label = L["Bar texture"], hint = L["The look of the health, power and cast bars: flat, glossy, smooth, glass, striped or brushed."] },
        { key = "classColor", group = L["Bars"], type = "check", label = L["Class colour on your frame"], hint = L["Colours your own health bar by class. The target's bar follows its reaction (hostile, neutral, friendly)."] },
        { key = "powerBar", group = L["Bars"], type = "check", label = L["Power bar"], hint = L["A thin bar under the health: mana, rage, energy."] },
        { key = "manaColor", group = L["Bars"], type = "color", label = L["Mana colour"], hint = L["Colour of the mana bar. The default is a lighter blue than the game's, easier to read on the dark groove."] },
        { key = "druidMana", group = L["Bars"], type = "check", label = L["Druid mana in forms"], hint = L["Druids: in bear or cat form, a thin mana bar stays under your frame, so you still see your mana."] },
        { key = "druidAlign", group = L["Bars"], type = "choice", choices = { { "left", L["Left"] }, { "center", L["Center"] }, { "right", L["Right"] } },
          label = L["Druid mana: alignment"], hint = L["Where the druid mana bar sits under the power bar."] },
        { key = "druidWidth", group = L["Bars"], type = "number", min = 20, max = 100, step = 5, label = L["Druid mana: width (%)"], hint = L["Width of the druid mana bar, in percent of the power bar."] },
        { key = "druidHeight", group = L["Bars"], type = "number", min = 3, max = 14, step = 1, label = L["Druid mana: thickness"], hint = L["Thickness of the druid mana bar, in pixels."] },
        { key = "comboPoints", group = L["Combo points"], type = "check", label = L["Combo points"], hint = L["A row of points on your frame: combo points for rogues and druids in cat form."] },
        { key = "comboPos", group = L["Combo points"], type = "choice", choices = { { "above", L["Above"] }, { "below", L["Below"] } }, label = L["Position"], hint = L["Above or below your frame."] },
        { key = "shamanMaelstrom", group = L["Combo points"], type = "check", label = L["Maelstrom Weapon for shamans"], hint = L["Shamans: the row shows the Maelstrom Weapon charges instead."] },
        { key = "showAbsorb", group = L["Bars"], type = "check", label = L["Absorb bar"], hint = L["A thin bar for the shields on the unit."] },
        { key = "showCast", group = L["Bars"], type = "check", label = L["Cast bar"], hint = L["A bar under the player, target and focus frames while they cast or channel."] },
        { key = "healthText", basic = true, group = L["Text"], type = "choice",
          choices = { { "both", L["Value and percent"] }, { "value", L["Value"] }, { "percent", L["Percent"] }, { "none", L["None"] } },
          label = L["Health text"], hint = L["What is written on the health bar."] },
        { key = "nameOnBar", group = L["Text"], type = "check", label = L["Name on the health bar"], hint = L["The health bar fills the name line too and the name is written on it, instead of above it."] },
        { key = "manaText", group = L["Text"], type = "choice",
          choices = { { "never", L["Never"] }, { "hover", L["On hover"] }, { "always", L["Always"] } },
          label = L["Mana text"], hint = L["When the mana is written on the power bar."] },
        { key = "manaFormat", group = L["Text"], type = "choice",
          choices = { { "percent", L["Percent"] }, { "value", L["Value"] }, { "both", L["Value and percent"] } },
          label = L["Mana text format"], hint = L["What is written for the mana: a percentage, the value, or both."] },
        { key = "showLevel", group = L["Text"], type = "check", label = L["Level"], hint = L["The unit's level on the health bar."] },
        { key = "levelColor", group = L["Text"], type = "check", label = L["Level colour by difficulty"], hint = L["The target's level is coloured like the game's own: red for much higher than you, orange, yellow for your level, green, grey for no experience. A skull-level unit is red."] },
        { key = "showRole", group = L["Indicators"], type = "check", label = L["Group role"], hint = L["The role of each group member (tank, healer, damage) on the top left of the portrait, on the party frames and on yours while you are grouped."] },
        { key = "showPvp", group = L["Indicators"], type = "check", label = L["PvP state"], hint = L["The game's PvP badge (Horde, Alliance or free-for-all) at the bottom of the portrait of every unit that is flagged for PvP."] },
        { key = "showRest", group = L["Indicators"], type = "check", label = L["Resting animation"], hint = L["A small animated zzz at the top left of your frame while you are resting (inn or city)."] },
        { key = "dispelOutline", basic = true, group = L["Dispel outline"], type = "choice", choices = { { "none", L["None"] }, { "dispel", L["You can dispel"] }, { "all", L["Any type"] } },
          label = L["Outline on a debuff"], hint = L["An outline in the colour of the debuff (magic blue, curse purple, disease brown, poison green) around the unit frames, the party frames and the raid frames: only for the debuffs you can dispel, for any debuff that has a type, or never. Drawn by the game, so it works in combat too."] },
        { key = "dispelThickness", group = L["Dispel outline"], type = "number", min = 1, max = 5, step = 1, label = L["Outline thickness"], hint = L["Thickness of the outline, in pixels."] },
        { key = "showAuras", basic = true, group = L["Auras"], type = "check", label = L["Target buffs and debuffs"], hint = L["Two rows of icons under the target frame: buffs, then debuffs, with their timers. Hover one for its tooltip."] },
        { key = "nativeAuras", group = L["Auras"], type = "check", label = L["Use the game's aura frames"], hint = L["The game's own aura display fills the icons, so they keep updating in combat and in instances, where addons cannot read auras. Turn off to draw them ourselves (they then freeze in an instance fight)."] },
        { key = "auraSize", group = L["Auras"], type = "number", min = 14, max = 32, step = 2, label = L["Icon size"], hint = L["Size of the aura icons, in pixels."] },
        { key = "auraCount", group = L["Auras"], type = "number", min = 4, max = 16, step = 1, label = L["Icons per row"], hint = L["How many buffs and how many debuffs are shown at most."] },
        { key = "partyBuffs", basic = true, group = L["Party auras"], type = "choice", choices = { { "none", L["None"] }, { "mine", L["Cast by you"] }, { "raid", L["For the raid"] }, { "all", L["All"] } },
          label = L["Buffs"], hint = L["Which buffs each party frame shows: none, the ones you cast (heals over time, shields), the ones the game picks for raid frames, or all of them."] },
        { key = "partyDebuffs", basic = true, group = L["Party auras"], type = "choice", choices = { { "none", L["None"] }, { "dispel", L["You can dispel"] }, { "all", L["All"] } },
          label = L["Debuffs"], hint = L["Which debuffs each party frame shows: none, only the ones you can dispel, or all of them."] },
        { key = "partyAuraPos", group = L["Party auras"], type = "choice", choices = { { "right", L["Right"] }, { "left", L["Left"] } },
          label = L["Side"], hint = L["The icons line up beside the party frame, buffs on top, debuffs under them, growing away from the frame."] },
        { key = "partyAuraSize", group = L["Party auras"], type = "number", min = 10, max = 28, step = 1, label = L["Icon size"], hint = L["Size of the buff and debuff icons, in pixels."] },
        { key = "partyAuraCount", group = L["Party auras"], type = "number", min = 1, max = 8, step = 1, label = L["Icons per row"], hint = L["How many buffs and how many debuffs are shown at most."] },
        { key = "dimRange", group = L["Party range"], type = "check", label = L["Dim members out of range"], hint = L["A party member too far for your main healing spell gets a fainter frame. Without a healing spell, the game's own group range (about 40 yards) is used."] },
        { key = "rangeAlpha", group = L["Party range"], type = "number", min = 10, max = 90, step = 5, label = L["Out of range opacity (%)"], hint = L["How visible the frame of a member out of range stays."] },
        { key = "healSpell", group = L["Party range"], type = "text", label = L["Healing spell"], hint = L["Name or number of the spell whose range counts. Empty: your class's main heal (Flash Heal, Healing Touch, Healing Wave, Holy Light)."] },
        { key = "hidePlayer", basic = true, group = L["Game frames"], type = "check", label = L["Hide the game's player frame"], hint = L["The game's own frame is moved out of sight (and put back when this is off)."] },
        { key = "hideFocus", group = L["Game frames"], type = "check", label = L["Hide the game's focus frame"], hint = L["Hides the game's focus frame: this module shows it instead."] },
        { key = "hidePet", group = L["Game frames"], type = "check", label = L["Hide the game's pet frame"], hint = L["Hides the game's pet frame: this module shows it instead."] },
        { key = "hideParty", group = L["Game frames"], type = "check", label = L["Hide the game's party frames"], hint = L["Hides the game's party frames: this module shows them instead."] },
        { key = "hideTarget", basic = true, group = L["Game frames"], type = "check", label = L["Hide the game's target frame"], hint = L["Hides the game's target frame with its portrait and auras: this module shows them instead."] },
    },
})

-- Aura filters of the party and raid frames' icon strips (option value -> the game's filter string; absent = no strip).
U.BUFF_FILTER = { mine = "HELPFUL|PLAYER", raid = "HELPFUL|RAID", all = "HELPFUL" }
U.DEBUFF_FILTER = { dispel = "HARMFUL|RAID", all = "HARMFUL" }

----------------------------------------------------------------------
-- Pure helpers
----------------------------------------------------------------------
--- Palette key of a unit's reaction (1-3 hostile, 4 neutral, 5+ friendly).
function U.ReactionKey(reaction)
    if type(reaction) ~= "number" then return "muted" end
    if reaction <= 3 then return "remaining" end
    if reaction == 4 then return "yellow" end
    return "done"
end

--- Vanilla's relative difficulty colour of a creature of `level` for a player of `playerLevel` (r, g, b): red from 5 levels above,
--- orange from 3, yellow within 2 below, green above the grey level, grey below it. Level -1 (skull) is red.
function U.DifficultyColor(level, playerLevel)
    if type(level) ~= "number" then return nil end
    if level < 1 then return 1, 0.1, 0.1 end
    local diff = level - playerLevel
    if diff >= 5 then return 1, 0.1, 0.1 end
    if diff >= 3 then return 1, 0.5, 0.25 end
    if diff >= -2 then return 1, 1, 0 end
    local gray
    if playerLevel <= 5 then gray = 0
    elseif playerLevel <= 39 then gray = playerLevel - math.floor(playerLevel / 10) - 5
    else gray = playerLevel - math.floor(playerLevel / 5) - 1 end
    if level > gray then return 0.25, 0.75, 0.25 end
    return 0.5, 0.5, 0.5
end

--- The game's own colour when it has one (so it stays exactly vanilla), else the same rules.
function U.LevelColor(level)
    if type(level) ~= "number" then return nil end
    if level >= 1 and GetQuestDifficultyColor then
        local ok, c = pcall(GetQuestDifficultyColor, level)
        if ok and type(c) == "table" and c.r then return c.r, c.g, c.b end
    end
    return U.DifficultyColor(level, UnitLevel("player"))
end

--- Theme.Art key of the portrait ring for a classification: gold studded for elites and bosses, silver for rares.
function U.RingKey(classification)
    if classification == "worldboss" or classification == "elite" or classification == "rareelite" then return "unitRingElite" end
    if classification == "rare" then return "unitRingRare" end
    return "unitRing"
end

----------------------------------------------------------------------
-- Frames: a round portrait ring (RPG), a dark plate with the name above a groove-set health bar and a thin power bar. The target is
-- mirrored (portrait on the right) like the game's own. Plate, grooves and rings come from Art/ (Tools/build_art.py).
----------------------------------------------------------------------
local UNITS = {
    player = { name = "TemperedWorksUnitPlayer", label = L["Player frame"], x = -250, y = -150 },
    target = { name = "TemperedWorksUnitTarget", label = L["Target frame"], x = 250, y = -150 },
    focus = { name = "TemperedWorksUnitFocus", label = L["Focus frame"], x = -250, y = -230 },
    targettarget = { name = "TemperedWorksUnitToT", label = L["Target of target frame"], x = 250, y = -230, scale = 0.75 },
    pet = { name = "TemperedWorksUnitPet", label = L["Pet frame"], x = -250, y = -300, scale = 0.75 },
}
local PARTY = { party1 = true, party2 = true, party3 = true, party4 = true }
for i = 1, 4 do
    UNITS["party" .. i] = { name = "TemperedWorksUnitParty" .. i, label = format(L["Party frame %d"], i), x = -450, y = 220 - (i - 1) * 66, scale = 0.75 }
end
local ORDER = { "player", "target", "focus", "targettarget", "pet", "party1", "party2", "party3", "party4" }
local CASTERS = { player = true, target = true, focus = true }
local DISPEL_UNITS = { player = true, target = true, focus = true, pet = true, party1 = true, party2 = true, party3 = true, party4 = true }
local CAST_H = 12
local frames = {}
U.frames = frames

local PAD, TOP, NAME_H, POWER_H = 6, 22, 13, 8
local MAX_PIPS = 10

--- A health / power / absorb bar: a groove (sliced art, flat without it) holding a StatusBar with the glossy bar tile.
local function newBar(parent, level)
    local g = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    g:SetFrameLevel(level)
    if Theme.CanSlice() then
        g:SetBackdrop(nil)
        Theme.Slice(g, Theme.Art.barBg, 4, "BACKGROUND", 1)
    else
        Theme.ApplyBackdrop(g, "bg", "border")
    end
    local s = CreateFrame("StatusBar", nil, g)
    s:SetFrameLevel(level + 1)
    s:SetPoint("TOPLEFT", 2, -2)
    s:SetPoint("BOTTOMRIGHT", -2, 2)
    s:SetStatusBarTexture(Theme.BarTexture("gloss"))
    s:SetMinMaxValues(0, 1)
    s:SetValue(0)
    Theme.HideWhenEmpty(s)
    s.groove = g
    return s
end

local MAX_AURAS = 16
local ZZZ = 22
-- The dragon ring (Tools/build_art.py make_unit_dragon): grayscale art tinted per classification, on a DRAGON px canvas centred on the ring.
local DRAGON_COLOR = { unitRingElite = "dragonElite", unitRingRare = "dragonRare" }
local DRAGON = 128 -- art size (Tools/build_art.py): shown 1:1 at the default height, its inner edge sits on the 56 px ring
local RING, CROWN = 56, 80 -- art sizes (Tools/build_art.py): the ring, and the elite / rare canvas around it

--- One aura icon: the spell icon in a thin frame, a cooldown spiral, a stack count and a tooltip. Created out of combat, only shown,
--- hidden and filled in combat.
local function newAura(parent, debuff, index)
    local a = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    a:SetFrameLevel(parent:GetFrameLevel() + 12)
    a:EnableMouse(true)
    Theme.ApplyBackdrop(a, "bg", debuff and "remaining" or "border")
    a.tex = a:CreateTexture(nil, "ARTWORK")
    a.tex:SetPoint("TOPLEFT", 1, -1)
    a.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    a.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    a.cd = CreateFrame("Cooldown", nil, a, "CooldownFrameTemplate")
    a.cd:SetAllPoints(a.tex)
    a.cd:SetHideCountdownNumbers(true)
    -- when the game will not let us read auras (combat in an instance) a timed aura that ran out must still go away on its own
    a.cd:SetScript("OnCooldownDone", function() a:Hide() end)
    a.count = Theme.CreateFontString(a, 10, "white", "OVERLAY")
    a.count:SetPoint("BOTTOMRIGHT", -1, 1)
    a.count:SetJustifyH("RIGHT")
    a.filter, a.index, a.debuff = debuff and "HARMFUL" or "HELPFUL", index, debuff
    a:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        local fn = self.debuff and GameTooltip.SetUnitDebuffByAuraInstanceID or GameTooltip.SetUnitBuffByAuraInstanceID
        local ok = self.auraID and fn and pcall(fn, GameTooltip, "target", self.auraID, self.filter)
        if not ok then pcall(GameTooltip.SetUnitAura, GameTooltip, "target", self.index, self.filter) end
        GameTooltip:Show()
    end)
    a:SetScript("OnLeave", function() GameTooltip:Hide() end)
    a:Hide()
    return a
end

--- One frame. `preview` (a parent frame): the simulated frame of the settings editor, a plain frame that follows no unit, takes no
--- click and is not listed in U.frames (painted by U.PaintSample).
local function build(unit, preview)
    local def = UNITS[unit]
    local box, b
    if preview then
        box = CreateFrame("Frame", nil, preview)
        b = CreateFrame("Frame", nil, box, "BackdropTemplate")
        b:SetAllPoints(box)
    else
        box = CW.HUD.Create("unit_" .. unit, { w = 230, h = 56, point = "CENTER", x = def.x, y = def.y, panel = false, label = def.label })
        box:SetFrameStrata("BACKGROUND") -- the lowest strata: every other interface (windows, bags, menus) draws over the unit frames
        b = CreateFrame("Button", def.name, box, "SecureUnitButtonTemplate,BackdropTemplate")
        b:SetAllPoints(box)
    end
    if not preview then
    b:SetAttribute("unit", unit)
    -- plain clicks, and a wildcard for every modifier: the game's click bindings (spellbook > mouse shortcuts) put your spells on some clicks
    -- (left, ALT-left...) and leave "target" and "open the menu" to the CTRL clicks by default; a modified click only finds an action
    -- under its own prefix or under "*", so without the wildcard those two would do nothing.
    b:SetAttribute("type1", "target")
    b:SetAttribute("type2", "togglemenu")
    b:SetAttribute("*type1", "target")
    b:SetAttribute("*type2", "togglemenu")
    b:RegisterForClicks("AnyUp")
    b:EnableMouse(true) -- explicit: a secure button must be the thing under the mouse
    -- the game's unit tooltip at its default anchor, like the game's own unit frames
    b:HookScript("OnEnter", function(self)
        if not (GameTooltip and UnitExists(unit)) then return end
        if GameTooltip_SetDefaultAnchor then GameTooltip_SetDefaultAnchor(GameTooltip, self) else GameTooltip:SetOwner(self, "ANCHOR_RIGHT") end
        pcall(GameTooltip.SetUnit, GameTooltip, unit)
        GameTooltip:Show()
    end)
    b:HookScript("OnEnter", function(self) self.hover = true; U:Update(unit) end) -- mana text "on hover"
    b:HookScript("OnLeave", function(self) self.hover = nil; U:Update(unit); if GameTooltip then GameTooltip:Hide() end end)
    if _G.ClickCastFrames then _G.ClickCastFrames[b] = true end -- click-casting addons (Clique...) pick frames up from this table
    end
    local lvl = b:GetFrameLevel()
    b.plate = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.plate:SetFrameLevel(lvl + 1)
    if Theme.CanSlice() then
        b.plate:SetBackdrop(nil)
        b.plateTex = Theme.Slice(b.plate, Theme.Art.skinForgeUnit, 16, "BACKGROUND", 0)
    else
        Theme.ApplyBackdrop(b.plate, "bgRow", "border")
    end
    b.health = newBar(b, lvl + 2)
    b.power = newBar(b, lvl + 2)
    b.absorb = CreateFrame("StatusBar", nil, b.health.groove)
    b.absorb:SetFrameLevel(lvl + 5)
    b.absorb:SetStatusBarTexture(Theme.WHITE)
    b.absorb:SetMinMaxValues(0, 1)
    b.absorb:SetValue(0)
    Theme.HideWhenEmpty(b.absorb)
    -- texts above the bars
    b.texts = CreateFrame("Frame", nil, b)
    b.texts:SetFrameLevel(lvl + 8)
    b.texts:SetAllPoints(b)
    b.name = Theme.CreateNameString(b.texts, 12, "text")
    b.name:SetWordWrap(false)
    b.hp = Theme.CreateFontString(b.texts, 11, "white")
    b.hp:SetJustifyH("RIGHT")
    b.mp = Theme.CreateFontString(b.texts, 9, "white") -- mana text, centred on the power bar
    b.status = Theme.CreateFontString(b.texts, 12, "grey")
    -- portrait ring: round portrait, ring art over it, level badge on the ring
    b.rf = CreateFrame("Frame", nil, b)
    b.rf:SetFrameLevel(lvl + 10)
    if b.plateTex then -- the plate's round hole behind the portrait (applied in the layout only when there is a portrait)
        local ok, mask = pcall(b.plate.CreateMaskTexture, b.plate)
        if ok and mask then
            mask:SetTexture(Theme.Art.unitMaskInv, "CLAMP", "CLAMP")
            mask:SetAllPoints(b.rf)
            b.plateMask = mask
        end
    end
    b.portrait = b.rf:CreateTexture(nil, "ARTWORK")
    if b.rf.CreateMaskTexture then
        local ok, mask = pcall(b.rf.CreateMaskTexture, b.rf)
        if ok and mask then
            mask:SetTexture(Theme.Art.unitMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(b.portrait)
            pcall(b.portrait.AddMaskTexture, b.portrait, mask)
        end
    end
    b.dragonf = CreateFrame("Frame", nil, b) -- under the texts (lvl + 8) so the dragon never hides the name or the health
    b.dragonf:SetFrameLevel(lvl + 6)
    b.dragonf:SetAllPoints(b.rf)
    b.dragon = b.dragonf:CreateTexture(nil, "ARTWORK")
    b.dragon:Hide()
    b.ring = b.rf:CreateTexture(nil, "OVERLAY", nil, 1)
    b.ring:SetTexture(Theme.Art.unitRing)
    Theme.Tint(b.ring, "unitRing")
    b.ring:SetAllPoints(b.rf)
    b.badge = b.rf:CreateTexture(nil, "OVERLAY", nil, 3)
    b.badge:SetTexture(Theme.Art.unitLevel)
    Theme.Tint(b.badge, "unitLevel")
    b.badge:SetSize(22, 22)
    b.level = Theme.CreateFontString(b.rf, 10, "sand", "OVERLAY")
    b.level:SetPoint("CENTER", b.badge, "CENTER", 0, 0)
    b.level:SetJustifyH("CENTER")
    if unit == "player" or PARTY[unit] then
        -- a round capsule like the level badge, with the role icon inside
        b.roleBadge = b.rf:CreateTexture(nil, "OVERLAY", nil, 3)
        b.roleBadge:SetTexture(Theme.Art.unitLevel)
        Theme.Tint(b.roleBadge, "unitLevel")
        b.roleBadge:SetSize(22, 22)
        b.roleBadge:SetPoint("TOPLEFT", b.rf, "TOPLEFT", -2, 2)
        b.roleBadge:Hide()
        b.role = b.rf:CreateTexture(nil, "OVERLAY", nil, 5)
        b.role:SetSize(14, 14)
        b.role:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
        b.role:Hide()
        b.roleText = Theme.CreateFontString(b.rf, 10, "white", "OVERLAY")
        b.roleText:SetPoint("CENTER", b.roleBadge, "CENTER", 0, 0)
        -- crossed swords of the game's state icons: this member is in combat
        b.combat = b.rf:CreateTexture(nil, "OVERLAY", nil, 6)
        b.combat:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
        b.combat:SetTexCoord(0.5, 1, 0, 0.49)
        b.combat:SetSize(18, 18)
        b.combat:SetPoint("TOPRIGHT", b.rf, "TOPRIGHT", 2, 2)
        b.combat:Hide()
    end
    b.pvp = b.rf:CreateTexture(nil, "OVERLAY", nil, 5)
    b.pvp:SetSize(24, 24)
    b.pvp:Hide()
    b.raid = b.rf:CreateTexture(nil, "OVERLAY", nil, 4)
    b.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    b.raid:SetSize(16, 16)
    b.raid:SetPoint("TOP", b.rf, "TOP", 0, 6)
    b.raid:Hide()
    if unit == "player" then
        -- druids: the mana bar kept under the frame while a form shows rage or energy
        b.druid = newBar(b, lvl + 2)
        b.druid.groove:Hide()
        -- combo points (or a shaman's Maelstrom Weapon charges): one small bar per point, range [i-1, i], all handed the same value,
        -- so a secret count still lights the right ones without being compared
        b.combo = CreateFrame("Frame", nil, b)
        b.combo:SetFrameLevel(lvl + 2)
        b.combo:Hide()
        b.pips = {}
        for i = 1, MAX_PIPS do
            local pip = newBar(b.combo, lvl + 3)
            pip:SetMinMaxValues(i - 1, i)
            b.pips[i] = pip
        end
    end
    if CASTERS[unit] then
        b.cast = newBar(b, lvl + 2)
        b.cast:SetStatusBarColor(Theme.Color("gold"))
        b.cast.groove:Hide()
        b.castf = CreateFrame("Frame", nil, b)
        b.castf:SetFrameLevel(lvl + 8)
        b.castf:SetAllPoints(b.cast.groove)
        b.castText = Theme.CreateFontString(b.castf, 10, "white")
        b.castText:SetPoint("LEFT", 5, 0)
        b.castText:SetPoint("RIGHT", -5, 0)
        b.castText:SetJustifyH("LEFT")
        b.castText:SetWordWrap(false)
    end
    if unit == "target" then
        b.auras = { buff = {}, debuff = {} }
        for _, row in ipairs({ "buff", "debuff" }) do
            for i = 1, MAX_AURAS do b.auras[row][i] = newAura(b, row == "debuff", i) end
        end
        local db = U.db
        local o = function(border) return { max = db.auraCount, size = db.auraSize, gap = 2, border = border } end
        if not preview then -- the simulated frame draws sample icons itself
            b.buffC = CW.AuraGroup(b, "target", "HELPFUL", o({ 0.35, 0.35, 0.35 }))
            b.debuffC = CW.AuraGroup(b, "target", "HARMFUL", o({ 0.8, 0.2, 0.2 }))
        end
    end
    if PARTY[unit] and not preview then -- buffs and debuffs beside each party frame, drawn by the game's aura display (in combat too)
        local db = U.db
        b.partyAuras = {}
        for _, k in ipairs({ "buff", "debuff" }) do
            b.partyAuras[k] = CW.AuraGroup(b, unit, k == "buff" and "HELPFUL" or "HARMFUL", { max = db.partyAuraCount, size = db.partyAuraSize, gap = 2,
                border = k == "debuff" and { 0.8, 0.2, 0.2 } or { 0.35, 0.35, 0.35 } })
        end
    end
    if DISPEL_UNITS[unit] and not preview then -- outline in the colour of a dispellable debuff, on the plate (the visible rectangle)
        local db = U.db
        b.dispel = CW.DispelGlow(b.plate, unit, { mode = db.dispelOutline, look = "border", thickness = db.dispelThickness, level = 6 })
    end
    if unit == "targettarget" and not preview then -- its health does not raise events of its own: a light timer follows it
        b:SetScript("OnUpdate", CW.Modules.Wrap("UnitFrames targettarget", function(self, dt)
            self.t = (self.t or 0) + dt
            if self.t > 0.25 then self.t = 0; if UnitExists("targettarget") then U:Update("targettarget") end end
        end))
    end
    if unit == "player" then
        -- resting: the zzz icon is written one Z at a time, bobs a little and fades out, then starts again
        b.zzzf = CreateFrame("Frame", nil, b)
        b.zzzf:SetFrameLevel(lvl + 12)
        b.zzzf:SetSize(ZZZ, ZZZ)
        b.zzzf:SetPoint("BOTTOMLEFT", b, "TOPLEFT", 2, -6)
        b.zzz = Theme.CreateIcon(b.zzzf, "zzz", ZZZ, "restedText")
        b.zzz:SetPoint("BOTTOMLEFT", b.zzzf, "BOTTOMLEFT", 0, 0)
        b.zzzf:Hide()
    end
    local f = { unit = unit, box = box, btn = b, preview = preview and true or nil }
    if not preview then frames[unit] = f end
    return f
end

--- Pure: where the party aura row `k` ("buff" or "debuff") sits beside a party frame on `side` ("right" or "left"), with icons of `size`:
--- the row's own point, the frame's point, x and y, and which way it grows (1 right, -1 left). Buffs on top, debuffs under them.
function U.PartyAuraAnchor(k, side, size)
    local left = side == "left"
    local y = -(PAD + (k == "debuff" and size + 2 or 0))
    if left then return "TOPRIGHT", "TOPLEFT", -3, y, -1 end
    return "TOPLEFT", "TOPRIGHT", 3, y, 1
end

--- Filter, size and place the two aura rows of a party frame. Nothing secure: fine in combat too.
local function placePartyAuras(b, db)
    local size, n = db.partyAuraSize, db.partyAuraCount
    local width = n * (size + 2) - 2
    for k, c in pairs(b.partyAuras) do
        local filter = (k == "buff" and U.BUFF_FILTER or U.DEBUFF_FILTER)[db[k == "buff" and "partyBuffs" or "partyDebuffs"]]
        if filter then CW.AuraGroupSet(c, { filter = filter, max = n, size = size, gap = 2 }) end
        local p, rp, x, y, gx = U.PartyAuraAnchor(k, db.partyAuraPos, size)
        pcall(function()
            c:ClearAllPoints()
            c:SetSize(width, size)
            c:SetPoint(p, b, rp, x, y)
        end)
        pcall(c.SetFlowLayoutAnchorPoint, c, p)
        pcall(c.SetFlowLayoutGrowthDirection, c, gx, -1)
        pcall(c.SetFlowLayoutMaximumLineSize, c, width)
        pcall(c.SetShown, c, filter and true or false)
    end
end

local DRUID_GAP = 1 -- the druid mana bar: right under the power bar (its alignment, width and thickness are options)
local COMBO_H, COMBO_GAP = 8, 3

--- Height the druid mana bar adds under the frame while it shows (0 otherwise).
local function druidExtra(b)
    return b.druid and b.druid.groove:IsShown() and (b.druidH or POWER_H) + (b.druidGap or DRUID_GAP) or 0
end

--- Height the combo row takes under the frame while it shows there (0 otherwise).
local function comboExtra(b)
    return b.combo and b.combo:IsShown() and b.comboPos ~= "above" and COMBO_H + 2 or 0
end

--- The combo row: above the frame, or under it (under the plate when the druid mana bar pushes it down), as wide as the bars.
local function placeCombo(b)
    if not b.combo then return end
    local lead = b.lead or 0
    b.combo:ClearAllPoints()
    if b.comboPos == "above" then
        b.combo:SetPoint("BOTTOMLEFT", b, "TOPLEFT", lead + 4, 0)
        b.combo:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", -PAD, 0)
    else
        local y = -2 - druidExtra(b)
        b.combo:SetPoint("TOPLEFT", b, "BOTTOMLEFT", lead + 4, y)
        b.combo:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -PAD, y)
    end
    b.combo:SetHeight(COMBO_H)
    local n = b.pipCount or 5
    local w = ((b.barW or 100) - (n - 1) * COMBO_GAP) / n
    for i, pip in ipairs(b.pips) do
        pip.groove:ClearAllPoints()
        if i <= n then
            pip.groove:SetPoint("TOPLEFT", b.combo, "TOPLEFT", (i - 1) * (w + COMBO_GAP), 0)
            pip.groove:SetSize(math.max(w, 2), COMBO_H)
            pip.groove:Show()
        else
            pip.groove:Hide()
        end
    end
    if b.mw and U.PlaceMaelstrom then U.PlaceMaelstrom(b) end
end

--- The plate behind the bars; while the druid mana bar shows it reaches further down to hold it. The plate is not a secure frame:
--- re-anchoring it is fine in combat (the secure button keeps its size).
local function placePlate(b)
    local H, mirror, bottom = b.H or 0, b.mirror, PAD - druidExtra(b)
    b.plate:ClearAllPoints()
    if b.portraitOn then
        b.plate:SetPoint("TOPLEFT", mirror and 0 or H / 2, -PAD)
        b.plate:SetPoint("BOTTOMRIGHT", mirror and -H / 2 or 0, bottom)
    else
        b.plate:SetPoint("TOPLEFT", 0, -PAD)
        b.plate:SetPoint("BOTTOMRIGHT", 0, bottom)
    end
end

--- The cast bar under the frame, pushed below the druid mana bar while that one shows. Neither is a secure frame: also fine in combat.
local function placeCast(b)
    placeCombo(b)
    if not b.cast then return end
    local y = -2 - druidExtra(b) - comboExtra(b)
    local lead, mirror = b.lead or 0, b.mirror
    b.cast.groove:ClearAllPoints()
    b.cast.groove:SetPoint("TOPLEFT", b, "BOTTOMLEFT", mirror and PAD or lead + 4, y)
    b.cast.groove:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", mirror and -(lead + 4) or -PAD, y)
    b.cast.groove:SetHeight(CAST_H)
end

--- Size and arrange one frame (live or simulated) from the options.
local function layoutFrame(f, db)
    local unit = f.unit
    do
        local b = f.btn
        local H = db.height
        local tex = Theme.BarTexture(db.barTexture)
        for _, bar in ipairs({ b.health, b.power, b.cast, b.druid }) do bar:SetStatusBarTexture(tex) end
        local mirror = unit == "target" and db.mirrorTarget
        local portrait = db.portrait
        local lead = portrait and H or 0
        f.box:SetSize(db.width * (UNITS[unit].scale or 1), H)
        -- ring, portrait and level badge
        b.rf:SetShown(portrait)
        b.rf:SetSize(H, H)
        b.rf:ClearAllPoints()
        b.rf:SetPoint(mirror and "TOPRIGHT" or "TOPLEFT", b, mirror and "TOPRIGHT" or "TOPLEFT", 0, 0)
        local inset = math.floor(H * 0.09 + 0.5)
        b.portrait:ClearAllPoints()
        b.portrait:SetPoint("TOPLEFT", inset, -inset)
        b.portrait:SetPoint("BOTTOMRIGHT", -inset, inset)
        b.badge:ClearAllPoints()
        b.badge:SetPoint(mirror and "BOTTOMLEFT" or "BOTTOMRIGHT", b.rf, mirror and "BOTTOMLEFT" or "BOTTOMRIGHT", mirror and -2 or 2, -2)
        b.pvp:ClearAllPoints()
        b.pvp:SetPoint(mirror and "BOTTOMRIGHT" or "BOTTOMLEFT", b.rf, mirror and "BOTTOMRIGHT" or "BOTTOMLEFT", mirror and 4 or -4, -4)
        b.badge:SetShown(db.showLevel)
        b.level:SetShown(db.showLevel)
        -- plate: starts under the middle of the portrait; its round hole (mask) keeps it from showing through the picture when the frame fades
        b.H, b.portraitOn, b.mirror = H, portrait, mirror
        placePlate(b)
        if portrait then
            if b.plateMask then pcall(b.plateTex.AddMaskTexture, b.plateTex, b.plateMask) end
        else
            if b.plateMask then pcall(b.plateTex.RemoveMaskTexture, b.plateTex, b.plateMask) end
        end
        -- content between the portrait and the far edge
        local left, right = mirror and PAD or (lead + 4), mirror and (lead + 4) or PAD
        local pw = db.powerBar and POWER_H or 0
        local onBar = db.nameOnBar
        local top = onBar and 9 or TOP -- the bar starts where the name line starts
        local hh = max(H - PAD - 3 - top - (pw > 0 and pw + 2 or 0), 8)
        b.health.groove:ClearAllPoints()
        b.health.groove:SetPoint("TOPLEFT", b, "TOPLEFT", left, -top)
        b.health.groove:SetPoint("TOPRIGHT", b, "TOPRIGHT", -right, -top)
        b.health.groove:SetHeight(hh)
        b.name:ClearAllPoints()
        if onBar then -- the name sits on the bar, the health text at its bottom right
            b.name:SetPoint("TOPLEFT", b.health.groove, "TOPLEFT", 5, -3)
            b.name:SetPoint("TOPRIGHT", b.health.groove, "TOPRIGHT", -5, -3)
        else
            b.name:SetPoint("TOPLEFT", b, "TOPLEFT", left, -9)
            b.name:SetPoint("TOPRIGHT", b, "TOPRIGHT", -right, -9)
        end
        b.name:SetHeight(NAME_H)
        b.name:SetJustifyH("LEFT")
        b.hp:ClearAllPoints()
        if onBar then b.hp:SetPoint("BOTTOMRIGHT", b.health.groove, "BOTTOMRIGHT", -5, 3) else b.hp:SetPoint("RIGHT", b.health.groove, "RIGHT", -5, 0) end
        b.mp:ClearAllPoints()
        b.mp:SetPoint("CENTER", b.power.groove, "CENTER", 0, 0)
        b.status:ClearAllPoints()
        b.status:SetPoint("CENTER", b.health.groove, "CENTER", 0, 0)
        b.absorb:ClearAllPoints()
        b.absorb:SetPoint("BOTTOMLEFT", 2, 2)
        b.absorb:SetPoint("BOTTOMRIGHT", -2, 2)
        b.absorb:SetHeight(3)
        b.absorb:SetShown(db.showAbsorb)
        b.power.groove:ClearAllPoints()
        b.power.groove:SetPoint("TOPLEFT", b.health.groove, "BOTTOMLEFT", 0, -2)
        b.power.groove:SetPoint("TOPRIGHT", b.health.groove, "BOTTOMRIGHT", 0, -2)
        b.power.groove:SetHeight(max(pw, 1))
        b.power.groove:SetShown(pw > 0)
        b.lead = lead
        b.barW = db.width * (UNITS[unit].scale or 1) - left - right
        b.comboPos = db.comboPos
        if b.combo then for _, pip in ipairs(b.pips) do pip:SetStatusBarTexture(tex) end end
        if b.druid then -- under the power bar (under the health bar when there is no power bar), as thick, a little shorter
            local above = pw > 0 and b.power.groove or b.health.groove
            local gap = pw > 0 and DRUID_GAP or 2
            b.druidGap, b.druidH = gap, db.druidHeight
            local barW = db.width * (UNITS[unit].scale or 1) - left - right
            local w = math.max(barW * db.druidWidth / 100, 10)
            local a = db.druidAlign == "right" and "RIGHT" or (db.druidAlign == "center" and "" or "LEFT")
            b.druid.groove:ClearAllPoints()
            b.druid.groove:SetPoint("TOP" .. a, above, "BOTTOM" .. a, 0, -gap)
            b.druid.groove:SetSize(w, db.druidHeight)
        end
        placeCast(b)
        -- aura rows under the frame (target only): buffs, then debuffs
        if b.auras then
            local size, gap = db.auraSize, 2
            local native = db.nativeAuras and b.buffC and b.debuffC
            for r, c in ipairs({ b.buffC, b.debuffC }) do
                pcall(function()
                    c:ClearAllPoints()
                    c:SetPoint("TOPLEFT", b, "BOTTOMLEFT", (mirror and PAD or lead + 4), -(2 + (db.showCast and CAST_H + 2 or 0) + (r - 1) * (size + gap)))
                    c:SetShown(native and db.showAuras and true or false)
                end)
                CW.AuraGroupSet(c, { max = db.auraCount, size = size, gap = gap })
            end
            for r, row in ipairs({ "buff", "debuff" }) do
                for i, a in ipairs(b.auras[row]) do
                    a:SetSize(size, size)
                    a:ClearAllPoints()
                    a:SetPoint("TOPLEFT", b, "BOTTOMLEFT", (mirror and PAD or lead + 4) + (i - 1) * (size + gap), -(2 + (db.showCast and CAST_H + 2 or 0) + (r - 1) * (size + gap)))
                end
            end
        end
        if b.partyAuras then placePartyAuras(b, db) end
        if b.dispel then CW.DispelGlowSet(b.dispel, { mode = db.dispelOutline, thickness = db.dispelThickness }) end
        if not f.preview then CW.HUD.Clamp(f.box) end
    end
end

--- Size and arrange everything from the options (not in combat: secure frames cannot be resized then).
function U:Layout()
    for _, f in pairs(frames) do layoutFrame(f, self.db) end
end

----------------------------------------------------------------------
-- Update (values may be secret: handed to bars and texts, never compared)
----------------------------------------------------------------------
local function setBar(statusBar, value, maxValue, percent)
    if pcall(statusBar.SetMinMaxValues, statusBar, 0, maxValue) and pcall(statusBar.SetValue, statusBar, value) then return end
    -- a maximum the game keeps secret: fall back to a percentage
    if percent then
        pcall(statusBar.SetMinMaxValues, statusBar, 0, 100)
        pcall(statusBar.SetValue, statusBar, percent())
    end
end

local function setRaidIcon(tex, unit)
    local i = GetRaidTargetIndex(unit)
    if i then SetRaidTargetIconTexture(tex, i); tex:Show() else tex:Hide() end
end

local function healthPercent(unit) return UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100) end

local function classColor(unit)
    local _, token = UnitClass(unit)
    local c = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    if c then return c.r, c.g, c.b end
end

--- The portrait ring of a frame for a classification ("elite", "rare"...): plain, gold studded, silver, or the painted dragon.
local function paintRing(b, unit, db, classification)
    local ringKey = unit ~= "player" and unit ~= "pet" and not PARTY[unit] and U.RingKey(classification) or "unitRing"
    local dragon = db.vanillaDragon and db.portrait and DRAGON_COLOR[ringKey]
    if dragon then
        local flip = not (unit == "target" and db.mirrorTarget) -- the art's head faces left: flip it for a left portrait
        b.dragon:SetTexture(Theme.Art.unitDragon)
        b.dragon:SetVertexColor(Theme.Color(dragon))
        b.dragon:SetTexCoord(flip and 1 or 0, flip and 0 or 1, 0, 1)
        b.dragon:SetSize(db.height * DRAGON / RING, db.height * DRAGON / RING)
        b.dragon:ClearAllPoints()
        b.dragon:SetPoint("CENTER", b.rf, "CENTER", 0, 0)
        ringKey = "unitRing" -- the dragon art carries its own ring
    end
    b.dragon:SetShown(dragon and true or false)
    b.ring:SetTexture(Theme.Art[ringKey])
    b.ring:SetVertexColor(1, 1, 1) -- the silver rare crown is never tinted; undo a tint left by the previous target
    Theme.Tint(b.ring, ringKey)
    b.ring:ClearAllPoints()
    if ringKey == "unitRing" then
        b.ring:SetAllPoints(b.rf)
    else -- elite / rare art: a larger canvas (spikes, glow) centred on the ring
        local size = db.height * CROWN / RING
        b.ring:SetPoint("CENTER", b.rf, "CENTER", 0, 0)
        b.ring:SetSize(size, size)
    end
end

function U:Update(unit)
    local f = frames[unit]
    if not f or not UnitExists(unit) then return end
    local b, db = f.btn, self.db
    setBar(b.health, UnitHealth(unit), UnitHealthMax(unit), function() return healthPercent(unit) end)
    if (unit == "player" or PARTY[unit]) and db.classColor and classColor(unit) then
        b.health:SetStatusBarColor(classColor(unit))
    else
        b.health:SetStatusBarColor(Theme.Color((unit == "player" or PARTY[unit]) and "done" or U.ReactionKey(UnitReaction(unit, "player"))))
    end
    if db.powerBar then
        setBar(b.power, UnitPower(unit), UnitPowerMax(unit))
        local _, token = UnitPowerType(unit)
        local pc = token and PowerBarColor and PowerBarColor[token]
        local mc = token == "MANA" and db.manaColor
        if mc then b.power:SetStatusBarColor(mc[1], mc[2], mc[3])
        elseif pc then b.power:SetStatusBarColor(pc.r, pc.g, pc.b) else b.power:SetStatusBarColor(Theme.Color("rested")) end
    end
    if b.druid then self:UpdateDruidMana(b) end
    if b.combo then self:UpdateCombo(b) end
    local mt = db.manaText
    local showMp = db.powerBar and (mt == "always" or (mt == "hover" and b.hover))
    if showMp then
        local _, token = UnitPowerType(unit)
        showMp = token == "MANA"
    end
    if showMp then
        local fmt, v = db.manaFormat, AbbreviateNumbers(UnitPower(unit))
        local pct = function() return UnitPowerPercent(unit, nil, false, CurveConstants and CurveConstants.ScaleTo100) end
        local ok
        if fmt == "percent" then ok = pcall(b.mp.SetFormattedText, b.mp, "%.0f%%", pct())
        elseif fmt == "both" then ok = pcall(b.mp.SetFormattedText, b.mp, "%s  %.0f%%", v, pct()) end
        if not ok then b.mp:SetText(v) end -- "value", or a percentage the game refuses
    else
        b.mp:SetText("")
    end
    if db.showAbsorb then
        setBar(b.absorb, UnitGetTotalAbsorbs(unit), UnitHealthMax(unit))
        b.absorb:SetStatusBarColor(Theme.Color("white"))
    end
    Theme.SetName(b.name, (UnitName(unit)))
    local lvl = UnitLevel(unit)
    b.level:SetText(lvl and lvl > 0 and tostring(lvl) or "??")
    local lr, lg, lb
    if unit ~= "player" and unit ~= "pet" and not PARTY[unit] and db.levelColor then lr, lg, lb = U.LevelColor(lvl) end
    if lr then b.level:SetTextColor(lr, lg, lb) else b.level:SetTextColor(Theme.Color("sand")) end
    local mode = db.healthText
    if mode == "none" then
        b.hp:SetText("")
    elseif mode == "percent" then
        pcall(b.hp.SetFormattedText, b.hp, "%.0f%%", healthPercent(unit))
    elseif mode == "both" then
        if not pcall(b.hp.SetFormattedText, b.hp, "%s  %.0f%%", AbbreviateNumbers(UnitHealth(unit)), healthPercent(unit)) then
            b.hp:SetText(AbbreviateNumbers(UnitHealth(unit)))
        end
    else
        b.hp:SetText(AbbreviateNumbers(UnitHealth(unit)))
    end
    paintRing(b, unit, db, UnitClassification(unit))
    if db.portrait then pcall(SetPortraitTexture, b.portrait, unit) end
    local away = UnitIsDead(unit) or not UnitIsConnected(unit)
    b.status:SetText(UnitIsDead(unit) and L["Dead"] or (not UnitIsConnected(unit) and L["Offline"] or ""))
    if not PARTY[unit] then b:SetAlpha(away and 0.55 or 1) end -- the party frames' alpha follows the range too (UpdateRange)
    pcall(setRaidIcon, b.raid, unit)
    self:UpdateRole(unit)
    self:UpdateCombat(unit)
    self:UpdatePvp(unit)
    if PARTY[unit] then self:UpdateRange() end
end

-- Maelstrom Weapon buff: the ids of the versions that have it (Wrath, Season of Discovery, current); the localized name as last resort
local MAELSTROM_IDS = { 53817, 408505, 344179, 187881 }

--- Pure: what the combo row shows for a class and power type: "combo" (rogue, cat form), "maelstrom" (shaman with the option) or nil.
function U.ComboKind(class, token, db)
    if not db.comboPoints then return nil end
    if class == "ROGUE" or (class == "DRUID" and token == "ENERGY") then return "combo" end
    if class == "SHAMAN" and db.shamanMaelstrom then return "maelstrom" end
    return nil
end

--- The Maelstrom Weapon stacks of the player (may be a secret value: only handed to the bars), or 0, and which id matched.
function U.MaelstromStacks()
    local C = C_UnitAuras
    if C and C.GetPlayerAuraBySpellID then
        for _, id in ipairs(MAELSTROM_IDS) do
            local ok, a = pcall(C.GetPlayerAuraBySpellID, id)
            if ok and type(a) == "table" then return a.applications, id end
        end
    end
    local name = L["Maelstrom Weapon"]
    for _, d in ipairs(CW.UnitAuras("player", "HELPFUL", 40)) do
        local ok, same = pcall(function() return d.name == name end)
        if ok and same then return d.applications, "name" end
    end
    return 0
end

--- Maelstrom Weapon in combat: the client refuses to hand the player's auras to addon code then, so the charges are drawn by the
--- game's own aura display. One AuraContainer on the player, one aura slot per point (filtered on the buff's ids), each slot frame
--- laid over its point and holding one bar bound with SetApplicationBar(min = i - 1, max = i): the game lights point i at i charges,
--- the addon never reads the count. Returns true when the container took (built once).
local function buildMaelstrom(b)
    if b.mw ~= nil then return b.mw and true or false end
    b.mw = false
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, b.combo, "CustomAuraContainerTemplate")
    if not ok or type(c) ~= "table" then return false end
    local ids = {}
    for _, id in ipairs(MAELSTROM_IDS) do ids[id] = true end
    local slots = {}
    local ok2 = pcall(function()
        c:SetEnabled(false)
        c:SetFrameLevel(b.combo:GetFrameLevel() + 4)
        c:SetPoint("TOPLEFT", b.combo, "TOPLEFT", 0, 0) -- a container of slots only lays out empty: one point, no size
        c:SetUnit("player")
        for i = 1, 5 do
            local frame = c:AddAuraSlot("mw" .. i, "HELPFUL", {
                candidateFilters = { includeSpellIDs = ids },
                initializeFrame = function(btn)
                    local bar = CreateFrame("StatusBar", nil, btn)
                    bar:SetAllPoints(btn)
                    bar:SetStatusBarTexture(Theme.BarTexture(U.db and U.db.barTexture))
                    bar:SetStatusBarColor(Theme.Color("rested"))
                    btn.twBar = bar
                    -- point i: shown from i - 1 charges, full at i (older clients without minApplications: full range 0..i)
                    if not pcall(btn.SetApplicationBar, btn, bar, { minApplications = i - 1, maxApplications = i }) then
                        pcall(btn.SetApplicationBar, btn, bar, { maxApplications = i })
                    end
                    pcall(btn.SetMouseMotionEnabled, btn, false) -- no tooltip over the row
                end,
            })
            slots[i] = frame
        end
        c:SetEnabled(true)
    end)
    if not ok2 then CW.MaelstromError = "container setup failed"; return false end
    b.mw = { container = c, slots = slots }
    return true
end

--- Lay the Maelstrom slot frames over the points (inside each point's groove, like the points' own bars).
local function placeMaelstrom(b)
    if not b.mw then return end
    for i, frame in ipairs(b.mw.slots) do
        local pip = b.pips[i]
        pcall(function()
            frame:ClearAllPoints()
            frame:SetPoint("TOPLEFT", pip.groove, "TOPLEFT", 2, -2)
            frame:SetPoint("BOTTOMRIGHT", pip.groove, "BOTTOMRIGHT", -2, 2)
        end)
    end
end
U.BuildMaelstrom = buildMaelstrom
U.PlaceMaelstrom = placeMaelstrom

--- The combo row of the player frame: combo points or Maelstrom Weapon charges, 5 points.
function U:UpdateCombo(b)
    local _, class = UnitClass("player")
    local _, token = UnitPowerType("player")
    local kind = U.ComboKind(class, token, self.db)
    -- Maelstrom Weapon is a rune/talent: a shaman who has not learned it (e.g. healing spec) gets no row
    if kind == "maelstrom" and CW.ClassKit and CW.ClassKit.ResolveSpell then
        local has = false
        for _, id in ipairs(MAELSTROM_IDS) do
            if CW.ClassKit.ResolveSpell(id) then has = true; break end
        end
        if not has then kind = nil end
    end
    local was = b.combo:IsShown()
    b.combo:SetShown(kind and true or false)
    if kind then
        b.pipCount = 5
        local v = 0
        if kind == "combo" then
            local ok, c = pcall(GetComboPoints, "player", "target")
            if ok then v = c else
                local ok2, c2 = pcall(UnitPower, "player", Enum and Enum.PowerType and Enum.PowerType.ComboPoints or 4)
                if ok2 then v = c2 end
            end
        elseif buildMaelstrom(b) then
            v = 0 -- the game's own bars over the points show the charges, in combat too
        else
            v = U.MaelstromStacks() -- no container in this client: read it ourselves (out of combat only)
        end
        if type(v) ~= "number" then v = 0 end -- type() only: a secret count is never compared, only handed to the bars
        local col = kind == "combo" and "remaining" or "rested"
        for _, pip in ipairs(b.pips) do
            pcall(pip.SetValue, pip, v)
            pip:SetStatusBarColor(Theme.Color(col))
        end
    end
    if b.mw then pcall(b.mw.container.SetShown, b.mw.container, kind == "maelstrom") end
    if was ~= (kind and true or false) then placeCast(b) else placeCombo(b) end
end

--- Druids only: while a form shows rage or energy, the thin bar under the player frame keeps showing the mana (power type 0).
function U:UpdateDruidMana(b)
    local db = self.db
    local _, class = UnitClass("player")
    local _, token = UnitPowerType("player")
    local show = db.druidMana and class == "DRUID" and token ~= nil and token ~= "MANA" or false
    if show then
        local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
        setBar(b.druid, UnitPower("player", MANA), UnitPowerMax("player", MANA),
            function() return UnitPowerPercent("player", MANA, false, CurveConstants and CurveConstants.ScaleTo100) end)
        local mc = db.manaColor
        b.druid:SetStatusBarColor(mc[1], mc[2], mc[3])
    end
    if b.druid.groove:IsShown() ~= show then
        b.druid.groove:SetShown(show)
        placePlate(b)
        placeCast(b)
    end
end

--- Show the cast or channel bar of a unit. The game hands out a duration object (not a secret) that drives the bar by itself; the
--- spell name is a possibly secret text, only given to SetText.
function U:UpdateCast(unit)
    local f = frames[unit]
    local cb = f and f.btn.cast
    if not cb then return end
    local dur, channel
    if self.db.showCast and UnitExists(unit) then
        dur = UnitCastingDuration and UnitCastingDuration(unit)
        if not dur then dur = UnitChannelDuration and UnitChannelDuration(unit); channel = dur and true end
    end
    if not dur then
        cb.groove:Hide()
        f.btn.castf:Hide() -- the text lives in its own frame above the bar: it has to go with it
        f.btn.castText:SetText("")
        return
    end
    local dir = channel and Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime
    if not pcall(cb.SetTimerDuration, cb, dur, nil, dir) then pcall(cb.SetTimerDuration, cb, dur) end
    local ok, name = pcall(channel and UnitChannelInfo or UnitCastingInfo, unit)
    pcall(f.btn.castText.SetText, f.btn.castText, ok and name or "")
    cb.groove:Show()
    f.btn.castf:Show()
end

local PVP_TEX = { Horde = "Interface\\TargetingFrame\\UI-PVP-Horde", Alliance = "Interface\\TargetingFrame\\UI-PVP-Alliance",
    FFA = "Interface\\TargetingFrame\\UI-PVP-FFA" }

--- The game's PvP badge for a unit flagged for PvP (its faction's, or the free-for-all one); nothing otherwise.
function U:UpdatePvp(unit)
    local f = frames[unit]
    local b = f and f.btn
    if not b then return end
    local kind
    if self.db.showPvp and self.db.portrait then
        -- the flags can be secret booleans: tested only inside pcall, a failed read leaves the badge off
        pcall(function()
            if UnitIsPVPFreeForAll and UnitIsPVPFreeForAll(unit) then kind = "FFA"
            elseif UnitIsPVP and UnitIsPVP(unit) then
                local faction = UnitFactionGroup and UnitFactionGroup(unit)
                kind = PVP_TEX[faction] and faction or nil
            end
        end)
    end
    if not kind then b.pvp:Hide() return end
    b.pvp:SetTexture(PVP_TEX[kind])
    b.pvp:SetTexCoord(0, 0.609375, 0, 0.640625) -- the badge sits in the top left of a 64-wide sheet
    b.pvp:Show()
end

-- main heal of each healing class (any rank: the spell's name is what the range check takes)
local MAIN_HEAL = { PRIEST = 2061, DRUID = 5185, SHAMAN = 331, PALADIN = 635 }

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    return GetSpellInfo and (GetSpellInfo(id)) or nil
end

--- The spell whose range decides the dimming: the option (name or number), else the class's main heal; nil when there is none.
function U:HealSpell()
    local t = self.db.healSpell
    if t and t ~= "" then return tonumber(t) and spellName(tonumber(t)) or t end
    local _, class = UnitClass("player")
    return MAIN_HEAL[class] and spellName(MAIN_HEAL[class]) or nil
end

--- A member somewhere else: not visible to the client (another zone, or far beyond any spell), or on another map than the player.
--- Read inside pcall by the caller.
local function elsewhere(unit, playerMap)
    if UnitIsVisible and not UnitIsVisible(unit) then return true end
    local map = playerMap and C_Map.GetBestMapForUnit(unit)
    return map ~= nil and map ~= playerMap
end

--- The player's map, for the "elsewhere" test of the range checks (nil when the game does not say).
function U.PlayerMap()
    if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
    return ok and m or nil
end

--- Is `unit` out of range? A member in another zone (or on another map) is, without asking anything else; otherwise in range means in
--- range of `spell` (the heal spell), or UnitInRange without one. Shared by the party and the raid frames. The answers are only read
--- inside pcall, so a value the game hides counts as in range (the frame is left bright).
function U.OutOfRange(unit, spell, playerMap)
    local out = false
    pcall(function()
        local okE, far = pcall(elsewhere, unit, playerMap) -- a hidden answer falls back to the range checks
        if okE and far then out = true return end
        local r
        if spell and C_Spell and C_Spell.IsSpellInRange then r = C_Spell.IsSpellInRange(spell, unit)
        elseif spell and IsSpellInRange then r = IsSpellInRange(spell, unit) end
        if r == nil then r = UnitInRange(unit) end
        out = (r == false or r == 0)
    end)
    return out
end

--- Dim the party frames of members out of range (U.OutOfRange).
function U:UpdateRange()
    local db = self.db
    local spell = db.dimRange and self:HealSpell()
    local playerMap = db.dimRange and U.PlayerMap() or nil
    for unit in pairs(PARTY) do
        local f = frames[unit]
        if f and UnitExists(unit) then
            local out = db.dimRange and U.OutOfRange(unit, spell, playerMap) or false
            local away = UnitIsDead(unit) or not UnitIsConnected(unit)
            f.btn:SetAlpha(away and 0.55 or (out and db.rangeAlpha / 100 or 1))
        end
    end
end

local ROLE_ATLAS = { TANK = "roleicon-tiny-tank", HEALER = "roleicon-tiny-healer", DAMAGER = "roleicon-tiny-dps" }
local ROLE_SHEET_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES" -- the game's role icons: 64x64 sheet, 19 px cells
local ROLE_SHEET = { TANK = { 0, 19 / 64, 22 / 64, 41 / 64 }, HEALER = { 20 / 64, 39 / 64, 1 / 64, 20 / 64 }, DAMAGER = { 20 / 64, 39 / 64, 22 / 64, 41 / 64 } }
local ROLE_LETTER = { TANK = "T", HEALER = "H", DAMAGER = "D" }
local ROLE_COLOR = { TANK = "rested", HEALER = "done", DAMAGER = "remaining" }

--- The group role icon of a frame (the game's small role atlas, a coloured letter when the atlas is missing). Roles are assigned by the
--- group: nothing is shown alone or without a role.
function U:UpdateRole(unit)
    local f = frames[unit]
    local b = f and f.btn
    if not (b and b.role) then return end
    local role
    if self.db.showRole and self.db.portrait and UnitGroupRolesAssigned and IsInGroup and IsInGroup() then
        local ok, r = pcall(function() local v = UnitGroupRolesAssigned(unit); return ROLE_ATLAS[v] and v or nil end)
        role = ok and r or nil
    end
    if not (role and ROLE_ATLAS[role]) then b.role:Hide(); b.roleBadge:Hide(); b.roleText:SetText(""); return end
    b.roleBadge:Show()
    -- SetAtlas does not fail on an unknown atlas, it draws nothing: ask first, then the old role sheet, then a letter
    local known = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(ROLE_ATLAS[role])
    b.roleText:SetText("")
    b.role:SetTexCoord(0, 1, 0, 1)
    if known and pcall(b.role.SetAtlas, b.role, ROLE_ATLAS[role]) then
        b.role:Show()
    elseif ROLE_SHEET[role] then
        b.role:SetTexture(ROLE_SHEET_FILE)
        b.role:SetTexCoord(unpack(ROLE_SHEET[role]))
        b.role:Show()
    else
        b.role:Hide()
        b.roleText:SetText(ROLE_LETTER[role])
        b.roleText:SetTextColor(Theme.Color(ROLE_COLOR[role]))
    end
end

--- The in-combat icon of the player and the party members.
function U:UpdateCombat(unit)
    local f = frames[unit]
    local b = f and f.btn
    if not (b and b.combat) then return end
    local on = false
    if UnitAffectingCombat and UnitExists(unit) then on = UnitAffectingCombat(unit) and true or false end
    b.combat:SetShown(on)
end

--- Fill one row of aura icons from the game's aura data. Fields can be secret values: they only go to widgets, inside pcall.
local function setAuraCooldown(cd, unit, data)
    local C = C_UnitAuras
    local dur = C.GetAuraDuration and data.auraInstanceID and C.GetAuraDuration(unit, data.auraInstanceID)
    if dur and cd.SetCooldownFromDurationObject then cd:SetCooldownFromDurationObject(dur) return end
    if cd.SetCooldownFromExpirationTime then cd:SetCooldownFromExpirationTime(data.expirationTime, data.duration) return end
    cd:Clear()
end

--- `keep`: when the game will not let us read (combat, enemy), leave the icons as they are instead of emptying them.
local function fillAuras(unit, icons, filter, count, keep)
    local list, readable = CW.UnitAuras(unit, filter, count)
    if keep and not readable then return end
    for i, a in ipairs(icons) do
        local data = i <= count and list[i] or nil
        if data then
            pcall(a.tex.SetTexture, a.tex, data.icon)
            if not pcall(setAuraCooldown, a.cd, unit, data) then pcall(a.cd.Clear, a.cd) end
            a.auraID = data.auraInstanceID
            local C = C_UnitAuras
            local ok2 = C.GetAuraApplicationDisplayCount and pcall(function() a.count:SetText(C.GetAuraApplicationDisplayCount(unit, data.auraInstanceID, 2)) end)
            if not ok2 then a.count:SetText("") end
            a:Show()
        else
            a:Hide()
        end
    end
end

-- The game's own aura frame of its target frame (the game fills it, in combat and in instances too, where addon code cannot read auras):
-- moved onto our target frame, put back when we stop. Looked for by name among the target frame's fields.
local AURA_KEYS = { "AurasFrame", "AuraFrame", "auraFrame", "Auras", "BuffFrame", "AuraContainer" }
local takenAuras, takenFrom

local function findGameAuras()
    local tf = _G.TargetFrame
    if type(tf) ~= "table" then return nil end
    if type(tf.GetAuraContainer) == "function" then -- this client's target frame hands its aura container out through a getter
        local ok, o = pcall(tf.GetAuraContainer, tf)
        if ok and type(o) == "table" and o.SetParent then return o, tf end
    end
    for _, k in ipairs(AURA_KEYS) do
        local ok, o = pcall(function() return tf[k] end)
        if ok and type(o) == "table" and o.SetParent then return o, tf end
    end
    -- any field of the target frame called ...aura... that is a frame
    local found
    pcall(function()
        for k, v in pairs(tf) do
            if not found and type(k) == "string" and k:lower():find("aura", 1, true) and type(v) == "table" and v.SetParent and v.GetObjectType then found = v end
        end
    end)
    return found, tf
end

local function placeGameAuras()
    local f = frames.target
    if not (takenAuras and f) then return end
    local db = U.db
    local lead = db.portrait and db.height or 0
    local mirror = db.mirrorTarget
    pcall(function()
        takenAuras:ClearAllPoints()
        takenAuras:SetPoint("TOPLEFT", f.btn, "BOTTOMLEFT", (mirror and PAD or lead + 4), -(2 + (db.showCast and CAST_H + 2 or 0)))
    end)
end

local function takeGameAuras()
    local f = frames.target
    if takenAuras or not f then return takenAuras ~= nil end
    local af, tf = findGameAuras()
    if not af then return false end
    if not pcall(af.SetParent, af, f.box) then return false end
    takenAuras, takenFrom = af, tf
    placeGameAuras()
    return true
end

local function releaseGameAuras()
    if not takenAuras then return end
    local af, tf = takenAuras, takenFrom
    takenAuras, takenFrom = nil, nil
    pcall(function() af:SetParent(tf); af:ClearAllPoints(); af:SetPoint("TOPLEFT", tf, "BOTTOMLEFT", 0, 0) end) -- no call into the game's own code (it would run under our taint)
end

function U:UpdateAuras(targetChanged)
    local f = frames.target
    if not (f and f.btn.auras and C_UnitAuras) then return end
    local db, auras = self.db, f.btn.auras
    if db.nativeAuras and db.showAuras and takeGameAuras() then -- the game's own aura frame is on our target frame: nothing of ours
        for _, c in ipairs({ f.btn.buffC, f.btn.debuffC }) do if c then pcall(c.SetShown, c, false) end end
        for _, row in ipairs({ auras.buff, auras.debuff }) do for _, a in ipairs(row) do a:Hide() end end
        placeGameAuras()
        return
    end
    releaseGameAuras()
    if db.nativeAuras and f.btn.buffC and f.btn.debuffC then -- the game fills its own icons: ours stay hidden
        for _, row in ipairs({ auras.buff, auras.debuff }) do for _, a in ipairs(row) do a:Hide() end end
        return
    end
    local on = db.showAuras and UnitExists("target")
    -- a new target must not show the last one's icons; a plain aura event that cannot be read keeps what was last seen
    fillAuras("target", auras.buff, "HELPFUL", on and db.auraCount or 0, not targetChanged and on)
    fillAuras("target", auras.debuff, "HARMFUL", on and db.auraCount or 0, not targetChanged and on)
end

-- The zzz icon holds three Z's left to right (about 8 %, 26 %, 61 % to 28 %, 55 %, 90 % of its width): stage 1 shows the first, 2 the
-- first two, 3 all of them, then it fades out. 2.4 s a cycle.
local ZZZ_REVEAL = { 0.3, 0.58, 0.92 }

local function animateRest(self, dt)
    self.t = (self.t or 0) + dt
    local phase = (self.t % 2.4) / 2.4
    local stage = math.min(3, math.floor(phase * 4) + 1)
    local frac = ZZZ_REVEAL[stage]
    local z = self.icon
    z:SetTexCoord(0, frac, 0, 1)
    z:SetWidth(ZZZ * frac)
    z:SetAlpha(phase > 0.75 and (1 - (phase - 0.75) / 0.25) or 1)
    z:ClearAllPoints()
    z:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, math.sin(self.t * 2.6) * 1.5)
end

--- Show the zzz while resting (and the option is on), animated only then.
function U:UpdateRest()
    local f = frames.player
    if not (f and f.btn.zzzf) then return end
    local zf = f.btn.zzzf
    local on = self.db.showRest and IsResting and IsResting()
    zf:SetShown(on and true or false)
    if on then
        zf.icon = f.btn.zzz
        zf:SetScript("OnUpdate", CW.Modules.Wrap("UnitFrames rest zzz", animateRest))
    else
        zf:SetScript("OnUpdate", nil)
    end
end

--- /tw uf: what the secure buttons look like to the game (shown, mouse, size, click attributes), then, 4 seconds later, which frames are under the
--- mouse: hover your frame and see whether it is the secure button or something laid over it.
function U:Diagnose(say)
    for _, unit in ipairs(ORDER) do
        local f = frames[unit]
        if f then
            local b = f.btn
            say(format("%s: shown=%s mouse=%s size=%dx%d level=%d unit=%s type1=%s type2=%s *type1=%s *type2=%s clickcast=%s hudOverlay=%s", unit, tostring((b:IsShown())),
                tostring((b:IsMouseEnabled())), b:GetWidth() or 0, b:GetHeight() or 0, b:GetFrameLevel() or 0, tostring((b:GetAttribute("unit"))),
                tostring((b:GetAttribute("type1"))), tostring((b:GetAttribute("type2"))), tostring((b:GetAttribute("*type1"))), tostring((b:GetAttribute("*type2"))), tostring(_G.ClickCastFrames and _G.ClickCastFrames[b] or false),
                tostring(f.box.overlay and f.box.overlay:IsShown() or false)))
        end
    end
    if not next(frames) then say(L["The unit frames are not built (module off, or waiting for the end of the fight)."]) return end
    say(L["Hover one of your unit frames: what is under the mouse is read in 4 seconds."])
    C_Timer.After(4, function()
        local names = {}
        local foci = GetMouseFoci and GetMouseFoci() or {}
        for _, fr in ipairs(foci) do
            local n = fr.GetName and fr:GetName()
            local par = fr.GetParent and fr:GetParent()
            local strata = fr.GetFrameStrata and fr:GetFrameStrata() or "?"
            names[#names + 1] = format("%s (%s, level %s)", n or ("anonymous frame in " .. tostring(par and par.GetName and par:GetName() or "?")), tostring(strata),
                tostring(fr.GetFrameLevel and fr:GetFrameLevel() or "?"))
        end
        say(L["Under the mouse: "] .. (#names > 0 and table.concat(names, ", ") or "nothing"))
    end)
end

--- /tw uf auras: what each aura call gives for your target (counts and types only: works in combat, shows nothing secret).
function U:DiagnoseAuras(say)
    local C = C_UnitAuras
    if not C then say("C_UnitAuras: n/a") return end
    for _, filter in ipairs({ "HELPFUL", "HARMFUL", "HARMFUL|PLAYER" }) do
        local a, b = "n/a", "n/a"
        if C.GetUnitAuras then
            local ok, list = pcall(C.GetUnitAuras, "target", filter, 16)
            a = ok and (type(list) == "table" and #list or type(list)) or ("error: " .. tostring(list):sub(1, 90))
        end
        if C.GetAuraDataByIndex then
            local ok, d = pcall(C.GetAuraDataByIndex, "target", 1, filter)
            b = ok and type(d) or ("error: " .. tostring(d):sub(1, 90))
        end
        local c, e = "n/a", "n/a"
        if C.GetUnitAuraInstanceIDs then
            local ok, ids = pcall(C.GetUnitAuraInstanceIDs, "target", filter)
            c = ok and (type(ids) == "table" and #ids or type(ids)) or ("error: " .. tostring(ids):sub(1, 90))
            if ok and type(ids) == "table" and ids[1] and C.GetAuraDataByAuraInstanceID then
                local ok2, d = pcall(C.GetAuraDataByAuraInstanceID, "target", ids[1])
                e = ok2 and type(d) or ("error: " .. tostring(d):sub(1, 90))
            end
        end
        say(format("%s: InstanceIDs=%s, DataByInstanceID=%s", filter, tostring(c), tostring(e)))
        say(format("%s: GetUnitAuras=%s, GetAuraDataByIndex(1)=%s, via CW.UnitAuras=%d", filter, tostring(a), tostring(b), #CW.UnitAuras("target", filter, 16)))
    end
    if not UnitExists("target") then say(L["No target: select an enemy first, then repeat the command."]) end
    say(format("in combat: %s, target exists: %s", tostring(InCombatLockdown and InCombatLockdown()), tostring(UnitExists("target"))))
end

--- /tw uf container: does this client have the game's AuraContainer / AuraButton frames (they show filtered auras without addon code
--- reading them), and do they take a unit and a filter? Each step says what the game answered; a working container is left on screen
--- (centre, 4 s) with a debuff group on the target, to see whether it fills in combat.
function U:DiagnoseContainer(say)
    local function step(name, fn)
        local ok, a, b = pcall(fn)
        say(format("%s: %s", name, ok and ("ok " .. tostring(a) .. (b ~= nil and (" " .. tostring(b)) or "")) or ("error: " .. tostring(a):sub(1, 110))))
        return ok, a
    end
    step("Enum.UnitAuraSortRule", function() return type(Enum and Enum.UnitAuraSortRule), Enum and Enum.UnitAuraSortRule and Enum.UnitAuraSortRule.Expiration end)
    local ok, c = step("CreateFrame(AuraContainer)", function() return type(CreateFrame("AuraContainer", nil, UIParent)) end)
    if not ok then return end
    local ok2, cc = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    say("CustomAuraContainerTemplate: " .. (ok2 and type(cc) or ("error: " .. tostring(cc):sub(1, 110))))
    if not (ok2 and type(cc) == "table") then return end
    for _, m in ipairs({ "SetUnit", "AddAuraGroup", "SetAuraGroupSortMethod", "SetAuraGroupMaxFrameCount", "SetAuraGroupLayout", "AddAuraSlot", "SetFlowLayoutAxis", "UpdateAllAuras", "SetAuraProcessingPolicy" }) do
        say(format("  method %s: %s", m, type(cc[m])))
    end
    cc:SetSize(220, 40)
    cc:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
    step("SetUnit(target)", function() cc:SetUnit("target") return "done" end)
    step("AddAuraGroup(debuffs)", function() cc:AddAuraGroup("tw", "HARMFUL|PLAYER", {}) return "done" end)
    step("SetAuraGroupMaxFrameCount", function() cc:SetAuraGroupMaxFrameCount("tw", 6) return "done" end)
    step("frames in group", function() return cc:GetAuraGroupFrameCount("tw") end)
    step("first frame", function() local f = cc:GetAuraGroupFrame("tw", 1); return type(f), f and f.GetObjectType and f:GetObjectType() end)
    step("UpdateAllAuras", function() cc:UpdateAllAuras() return "done" end)
    if CW.AuraGroupError then say("initializeFrame error: " .. CW.AuraGroupError:sub(1, 160)) end
    say(L["A test container was placed above the screen centre for 4 seconds: tell me whether icons appeared on it."])
    C_Timer.After(4, function() cc:Hide() end)
end

CW.Modules.RegisterCommand(U, "uf", function(self, arg, _, say)
    if arg == "auras" then self:DiagnoseAuras(say)
    elseif arg == "container" then self:DiagnoseContainer(say)
    elseif arg == "raidauras" and self.raidPart then self.raidPart:DiagnoseAuras(say)
    elseif arg == "combo" then
        local _, class = UnitClass("player")
        local _, token = UnitPowerType("player")
        local okc, c = pcall(GetComboPoints, "player", "target")
        local okp, p = pcall(UnitPower, "player", 4)
        local stacks, id = U.MaelstromStacks()
        say(format("class %s, power %s, row: %s", tostring(class), tostring(token), tostring(U.ComboKind(class, token, self.db))))
        say(format("GetComboPoints: %s; UnitPower(player, 4): %s", okc and tostring(c) or "error", okp and tostring(p) or "error"))
        say(format("Maelstrom Weapon: %s stacks, found by %s", tostring(stacks), tostring(id or "nothing")))
        local f = frames.player
        local mw = f and f.btn.mw
        say(format("game aura display for the row: %s%s", mw and "on" or (mw == false and "refused" or "not built"), CW.MaelstromError and (" (" .. CW.MaelstromError .. ")") or ""))
    elseif arg == "blizz" then self:DiagnoseBlizzard(say)
    else self:Diagnose(say) end
end)

--- /tw uf blizz: where the game's target frame keeps its auras (field names with "aura" in them, and the ones we know).
function U:DiagnoseBlizzard(say)
    local tf = _G.TargetFrame
    if type(tf) ~= "table" then say("TargetFrame: " .. type(tf)) return end
    local names = {}
    pcall(function()
        for k, v in pairs(tf) do
            if type(k) == "string" and (k:lower():find("aura", 1, true) or k:lower():find("buff", 1, true)) then
                names[#names + 1] = k .. "=" .. (type(v) == "table" and v.GetObjectType and v:GetObjectType() or type(v))
            end
        end
    end)
    table.sort(names)
    say("TargetFrame aura/buff fields: " .. (#names > 0 and table.concat(names, ", ") or "none"))
    for _, k in ipairs(AURA_KEYS) do say(format("  TargetFrame.%s: %s", k, type(tf[k]))) end
    if type(tf.GetAuraContainer) == "function" then
        local ok, o = pcall(tf.GetAuraContainer, tf)
        say("  TargetFrame:GetAuraContainer(): " .. (ok and (type(o) == "table" and o.GetObjectType and o:GetObjectType() or type(o)) or ("error: " .. tostring(o):sub(1, 90))))
    end
    local af = findGameAuras()
    say("chosen for our frame: " .. (af and (af.GetName and af:GetName() or "anonymous frame") or "none") .. ", taken now: " .. tostring(takenAuras ~= nil))
end

function U:UpdateAll()
    for _, unit in ipairs(ORDER) do self:Update(unit) end
    self:UpdateAuras()
    self:UpdateRest()
    for unit in pairs(CASTERS) do self:UpdateCast(unit) end
end

----------------------------------------------------------------------
-- The game's own frames: moved under a hidden parent (put back when off). Only out of combat.
----------------------------------------------------------------------
local function inCombat() return InCombatLockdown and InCombatLockdown() end

local hiddenParent
local origParent = {} -- frame -> its parent before we moved it (kept here, never written on the game's frame)
local hooked = {}
local BLIZZ = { player = "PlayerFrame", target = "TargetFrame", focus = "FocusFrame", pet = "PetFrame", party1 = "PartyFrame", party2 = "PartyFrame", party3 = "PartyFrame", party4 = "PartyFrame" }
local wantHidden = {} -- unit -> true while its game frame must stay out of sight

local function blizzard(unit, hide)
    local fr = _G[BLIZZ[unit]]
    if not fr then return end
    wantHidden[unit] = hide and true or nil
    if hide then
        if not hiddenParent then hiddenParent = CreateFrame("Frame"); hiddenParent:Hide() end
        if not origParent[fr] then origParent[fr] = fr:GetParent() end
        fr:SetParent(hiddenParent)
        fr:SetAlpha(0) -- belt and braces: if the game moves it back, it is at least invisible
        if not hooked[fr] then
            hooked[fr] = true
            hooksecurefunc(fr, "SetAlpha", function(self, a)
                if wantHidden[unit] and a ~= 0 and not inCombat() then self:SetAlpha(0) end
            end)
        end
    elseif origParent[fr] then
        fr:SetParent(origParent[fr])
        fr:SetAlpha(1)
        origParent[fr] = nil
    end
end

-- The game's own totem bar (its round icons, timers, tooltips and right-click to dismiss) lives on its player frame, which we move out of
-- sight: it is reparented under our player frame, the way other UI addons do it, and re-anchored whenever the game updates it.
local totemHeld, totemOrig, totemHooked
local TOTEM_SCALE = 0.85 -- the game's buttons are 37 px

local totemBox -- the movable anchor (/tw hud), by default under the player frame

local function placeTotems()
    local tf = _G.TotemFrame
    if not (totemHeld and tf and totemBox) then return end
    pcall(function()
        tf:SetParent(totemBox)
        tf:SetFrameStrata("MEDIUM")
        tf:SetScale(TOTEM_SCALE)
        tf:ClearAllPoints()
        tf:SetPoint("TOPLEFT", totemBox, "TOPLEFT", 0, 0)
    end)
end

--- `want`: the player frame is ours and the game's is hidden. Safe to call again and again.
local function syncTotems(want)
    local tf = _G.TotemFrame
    if type(tf) ~= "table" or not tf.SetParent then return end
    if want and frames.player then
        if not totemBox then
            totemBox = CW.HUD.Create("unit_totems", { w = 150, h = 32, point = "CENTER", x = -230, y = -212, panel = false, label = L["Totems"] })
            totemBox:SetFrameStrata("BACKGROUND")
        end
        totemBox:Show()
        if not totemHeld then
            totemOrig = { parent = tf:GetParent(), strata = tf:GetFrameStrata(), scale = tf:GetScale() }
            totemHeld = true
            if not totemHooked then -- hooks cannot be removed: once, and they do nothing while the bar is not ours
                totemHooked = true
                if tf.Update then hooksecurefunc(tf, "Update", placeTotems) end -- the game re-anchors its buttons and bar on its own updates
                tf:HookScript("OnShow", placeTotems)
            end
        end
        placeTotems()
    elseif totemHeld then
        totemHeld = false
        if totemBox then totemBox:Hide() end
        pcall(function()
            tf:SetParent(totemOrig.parent); tf:SetFrameStrata(totemOrig.strata); tf:SetScale(totemOrig.scale)
            tf:ClearAllPoints(); tf:SetPoint("TOP", totemOrig.parent, "BOTTOM", 99, 38)
        end)
    end
end

--- The game sometimes puts its frames back (a target change, Edit Mode): move them away again, out of combat.
function U:Reassert()
    if inCombat() then return end
    for unit in pairs(wantHidden) do
        local fr = _G[BLIZZ[unit]]
        if fr and hiddenParent and fr:GetParent() ~= hiddenParent then fr:SetParent(hiddenParent); fr:SetAlpha(0) end
    end
end

----------------------------------------------------------------------
-- Setup / teardown (never in combat)
----------------------------------------------------------------------
--- Build what is missing, apply the options, hide or give back the game's frames, watch the target.
function U:Setup()
    self.pending = nil
    local db = self.db
    local want = { player = db.showPlayer, target = db.showTarget, focus = db.showFocus, targettarget = db.showToT, pet = db.showPet }
    local RF = self.raidPart -- compact frames in a party take the place of the large party frames
    local compactParty = RF and RF.enabled and RF.db.inParty
    for u in pairs(PARTY) do want[u] = db.showParty and not compactParty end
    local hide = { player = db.hidePlayer, target = db.hideTarget, focus = db.hideFocus, pet = db.hidePet }
    for u in pairs(PARTY) do hide[u] = db.hideParty end
    for _, unit in ipairs(ORDER) do
        local f = frames[unit]
        if want[unit] then
            f = f or build(unit)
            f.box:Show()
            if unit ~= "player" then RegisterUnitWatch(f.btn) end
        elseif f then
            if unit ~= "player" then UnregisterUnitWatch(f.btn) end
            f.box:Hide()
        end
        if BLIZZ[unit] then blizzard(unit, want[unit] and hide[unit]) end
    end
    self:Layout()
    syncTotems(want.player and hide.player)
    self:UpdateAll()
end

--- Put the game's frames back and hide ours.
function U:Teardown()
    self.pending = nil
    releaseGameAuras()
    syncTotems(false)
    for _, unit in ipairs(ORDER) do
        local f = frames[unit]
        if f then
            if unit ~= "player" then UnregisterUnitWatch(f.btn) end
            f.box:Hide()
        end
        if BLIZZ[unit] then blizzard(unit, false) end
    end
end

local function retryTeardown()
    if not U.enabled then
        if inCombat() then C_Timer.After(2, retryTeardown) else U:Teardown() end
    end
end

function U:OnEnable()
    if inCombat() then self.pending = "setup" else self:Setup() end
end

function U:OnDisable()
    -- hiding the container hides the secure frames at once, even in combat; giving the game's frames back waits for the fight to end
    for _, f in pairs(frames) do f.box:Hide() end
    if inCombat() then C_Timer.After(2, retryTeardown) else self:Teardown() end
end

function U:OnOption()
    -- the settings editors follow every change at once (also with the module or the raid part off, and in combat: nothing secure there)
    if U.PaintPreview then U.PaintPreview() end
    local R = self.raidPart
    if R and R.PaintPreview then R.PaintPreview() end
    if inCombat() then self.pending = "setup" else self:Setup() end
end

----------------------------------------------------------------------
-- Settings editor: a simulated player and target frame, drawn by the same build / layout / ring code as the live frames, filled
-- with sample values (nothing secret, no unit followed), repainted on every option change.
----------------------------------------------------------------------
local sample = { health = 75, kind = 2, form = false, cast = true }
local SAMPLE_HEALTHS = { 100, 75, 30 }
local SAMPLE_KINDS = { "normal", "elite", "rare" }
local SAMPLE_BUFFS = { "Interface\\Icons\\Spell_Holy_WordFortitude", "Interface\\Icons\\Spell_Nature_Regeneration", "Interface\\Icons\\Spell_Holy_PowerWordShield" }
local SAMPLE_DEBUFFS = { "Interface\\Icons\\Spell_Shadow_ShadowWordPain", "Interface\\Icons\\Spell_Nature_Slow" }
U.sample = sample

local floor = math.floor
local function abbrev(v) return AbbreviateNumbers and AbbreviateNumbers(v) or tostring(v) end

--- Paint one simulated frame (`f` from build(unit, parent)) with the options `db` and the sample state `sm`.
function U.PaintSample(f, db, sm)
    local b, unit = f.btn, f.unit
    local player = unit == "player"
    local druid = player and sm.form and db.druidMana
    if b.druid then b.druid.groove:SetShown(druid and true or false) end
    layoutFrame(f, db)
    -- health
    local maxH = player and 4300 or 3100
    b.health:SetMinMaxValues(0, 100); b.health:SetValue(sm.health)
    local r, g, bl
    if player and db.classColor then r, g, bl = classColor("player") end
    if r then b.health:SetStatusBarColor(r, g, bl) else b.health:SetStatusBarColor(Theme.Color(player and "done" or U.ReactionKey(2))) end
    local hv = floor(maxH * sm.health / 100)
    local mode = db.healthText
    if mode == "none" then b.hp:SetText("")
    elseif mode == "percent" then b.hp:SetFormattedText("%d%%", sm.health)
    elseif mode == "both" then b.hp:SetFormattedText("%s  %d%%", abbrev(hv), sm.health)
    else b.hp:SetText(abbrev(hv)) end
    -- power: mana, or energy for a druid in cat form
    local token = (player and sm.form) and "ENERGY" or "MANA"
    local pv = token == "MANA" and 60 or 80
    b.power:SetMinMaxValues(0, 100); b.power:SetValue(pv)
    local pc = PowerBarColor and PowerBarColor[token]
    local mc = token == "MANA" and db.manaColor
    if mc then b.power:SetStatusBarColor(mc[1], mc[2], mc[3])
    elseif pc then b.power:SetStatusBarColor(pc.r, pc.g, pc.b) else b.power:SetStatusBarColor(Theme.Color("yellow")) end
    local mt, fmt = db.manaText, db.manaFormat
    if db.powerBar and token == "MANA" and mt ~= "never" then
        local mv = abbrev(floor(3900 * pv / 100))
        if fmt == "percent" then b.mp:SetFormattedText("%d%%", pv) elseif fmt == "both" then b.mp:SetFormattedText("%s  %d%%", mv, pv) else b.mp:SetText(mv) end
    else
        b.mp:SetText("")
    end
    if b.druid and druid then
        b.druid:SetMinMaxValues(0, 100); b.druid:SetValue(70)
        b.druid:SetStatusBarColor(db.manaColor[1], db.manaColor[2], db.manaColor[3])
    end
    if b.combo then -- sample: 3 combo points, or 4 Maelstrom Weapon charges for a shaman
        local _, class = UnitClass("player")
        local kind = db.comboPoints and (class == "SHAMAN" and db.shamanMaelstrom and "maelstrom" or "combo") or nil
        b.combo:SetShown(kind and true or false)
        b.pipCount = 5
        for _, pip in ipairs(b.pips) do pip:SetValue(kind == "maelstrom" and 4 or 3); pip:SetStatusBarColor(Theme.Color(kind == "maelstrom" and "rested" or "remaining")) end
    end
    placePlate(b); placeCast(b)
    b.absorb:SetMinMaxValues(0, 100); b.absorb:SetValue(db.showAbsorb and 25 or 0)
    b.absorb:SetStatusBarColor(Theme.Color("white"))
    -- name, level, ring, portrait
    local pname = player and UnitName and UnitName("player")
    Theme.SetName(b.name, type(pname) == "string" and pname or (player and L["Player frame"] or L["Sample target"]))
    local plvl = UnitLevel and UnitLevel("player")
    local mine = type(plvl) == "number" and plvl > 0 and plvl or 60
    local lvl = player and mine or mine + 2
    b.level:SetText(tostring(lvl))
    local lr, lg, lb
    if not player and db.levelColor then lr, lg, lb = U.DifficultyColor(lvl, mine) end
    if lr then b.level:SetTextColor(lr, lg, lb) else b.level:SetTextColor(Theme.Color("sand")) end
    paintRing(b, unit, db, not player and SAMPLE_KINDS[sm.kind] or nil)
    if db.portrait then
        if player then pcall(SetPortraitTexture, b.portrait, "player") else b.portrait:SetTexture("Interface\\Icons\\Ability_Hunter_Pet_Bear") end
    end
    b.status:SetText("")
    b.raid:Hide()
    -- indicators: a healer role and your faction's PvP badge on your frame, the zzz while resting
    if b.roleBadge then
        local on = db.showRole and db.portrait
        b.roleBadge:SetShown(on and true or false)
        b.roleText:SetText("")
        local known = on and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(ROLE_ATLAS.HEALER)
        if known and pcall(b.role.SetAtlas, b.role, ROLE_ATLAS.HEALER) then b.role:Show()
        elseif on then b.role:SetTexture(ROLE_SHEET_FILE); b.role:SetTexCoord(unpack(ROLE_SHEET.HEALER)); b.role:Show()
        else b.role:Hide() end
    end
    if b.combat then b.combat:Hide() end
    local faction = player and UnitFactionGroup and UnitFactionGroup("player")
    if player and db.showPvp and db.portrait and PVP_TEX[faction] then
        b.pvp:SetTexture(PVP_TEX[faction]); b.pvp:SetTexCoord(0, 0.609375, 0, 0.640625); b.pvp:Show()
    else
        b.pvp:Hide()
    end
    if b.zzzf then b.zzzf:SetShown(db.showRest and true or false) end
    -- cast bar
    if b.cast then
        local on = db.showCast and sm.cast
        b.cast.groove:SetShown(on and true or false); b.castf:SetShown(on and true or false)
        b.cast:SetMinMaxValues(0, 1); b.cast:SetValue(0.6)
        b.castText:SetText(on and L["Sample spell"] or "")
    end
    -- target auras: sample icons in the drawn rows
    if b.auras then
        for row, list in pairs({ buff = SAMPLE_BUFFS, debuff = SAMPLE_DEBUFFS }) do
            for i, a in ipairs(b.auras[row]) do
                local tex = db.showAuras and i <= db.auraCount and list[i]
                if tex then a.tex:SetTexture(tex); a.cd:Clear(); a.count:SetText(""); a:Show() else a:Hide() end
            end
        end
    end
end

function U.PaintPreview()
    local p = U.preview
    if not p then return end
    local db = U.db
    U.PaintSample(p.player, db, sample)
    U.PaintSample(p.target, db, sample)
    -- both frames side by side, scaled down to fit the panel
    local w, gap = db.width, 30
    local total = 2 * w + gap
    p.holder:SetSize(total, db.height)
    p.player.box:ClearAllPoints(); p.player.box:SetPoint("TOPLEFT", p.holder, "TOPLEFT", 0, 0)
    p.target.box:ClearAllPoints(); p.target.box:SetPoint("TOPRIGHT", p.holder, "TOPRIGHT", 0, 0)
    local avail = (p.panel:GetWidth() or 0) - 24
    local scale = (avail > 0 and total > avail) and avail / total or 1
    p.holder:SetScale(scale)
    for _, b in ipairs(p.buttons) do b.refresh() end
end

--- The editor block of the settings page (called by Settings, pinned above the options of the Editor sub-page).
function U.BuildEditor(B)
    B:block(236, function(rw)
        local panel = CreateFrame("Frame", nil, rw, "BackdropTemplate")
        panel:SetPoint("TOPLEFT", 0, 0); panel:SetPoint("TOPRIGHT", 0, 0)
        panel:SetHeight(230)
        Theme.ApplyBackdrop(panel, "bgRow", "border")
        local holder = CreateFrame("Frame", nil, panel)
        holder:SetPoint("TOP", panel, "TOP", 0, -26) -- room above for the zzz and the elite crown
        local player = build("player", holder)
        local target = build("target", holder)
        U.preview = { panel = panel, holder = holder, player = player, target = target, buttons = {} }
        local function cycle(label, x, w, get, step)
            local b = Theme.CreateButton(panel, w, 22, "")
            b:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", x, 8)
            b.refresh = function() b.text:SetText(label .. ": " .. get()) end
            b:SetScript("OnClick", function() step(); U.PaintPreview() end)
            U.preview.buttons[#U.preview.buttons + 1] = b
            return b
        end
        local kindLabel = { L["Normal"], L["Elite"], L["Rare"] }
        cycle(L["Health"], 10, 120, function() return sample.health .. "%" end, function()
            for i, h in ipairs(SAMPLE_HEALTHS) do if h == sample.health then sample.health = SAMPLE_HEALTHS[i % #SAMPLE_HEALTHS + 1] break end end
        end)
        cycle(L["Target"], 136, 130, function() return kindLabel[sample.kind] end, function() sample.kind = sample.kind % #SAMPLE_KINDS + 1 end)
        cycle(L["Cat form"], 272, 130, function() return sample.form and L["Yes"] or L["No"] end, function() sample.form = not sample.form end)
        cycle(L["Cast"], 408, 110, function() return sample.cast and L["Yes"] or L["No"] end, function() sample.cast = not sample.cast end)
        panel:SetScript("OnSizeChanged", function() U.PaintPreview() end)
        U.PaintPreview()
    end)
end
U.def.extra = U.BuildEditor
U.settingsRefresh = { function() U.PaintPreview() end }

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
local function onUnit(self, _, unit)
    if frames[unit] then self:Update(unit) end
end

for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_ABSORB_AMOUNT_CHANGED",
    "UNIT_NAME_UPDATE", "UNIT_LEVEL", "UNIT_CLASSIFICATION_CHANGED", "UNIT_FACTION", "UNIT_CONNECTION", "UNIT_FLAGS" }) do
    U:On(ev, onUnit)
end
--- The dispel outline of `unit` rebuilt from its current auras: the game's container only follows UNIT_AURA of its token, so a new
--- target, focus, pet or party member would keep the last one's outline (see CW.AuraGroupRefresh).
local function refreshDispel(unit)
    local f = frames[unit]
    if f and f.btn.dispel then CW.AuraGroupRefresh(f.btn.dispel) end
end

U:On("PLAYER_TARGET_CHANGED", function(self) refreshDispel("target"); if frames.player then self:UpdateCombo(frames.player.btn) end; self:Update("target"); self:Update("targettarget"); self:UpdateCast("target"); self:UpdateAuras(true); self:Reassert() end)
U:On("PLAYER_FOCUS_CHANGED", function(self) refreshDispel("focus"); self:Update("focus"); self:UpdateCast("focus"); self:Reassert() end)
U:On("UNIT_TARGET", function(self, _, unit) if unit == "target" then self:Update("targettarget") end end)
U:On("UNIT_PET", function(self, _, unit) if unit == "player" then refreshDispel("pet"); self:Update("pet") end end)
for _, ev in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP" }) do
    U:On(ev, function(self, _, unit) if CASTERS[unit] then self:UpdateCast(unit) end end)
end
U:On("GROUP_ROSTER_UPDATE", function(self) for u in pairs(PARTY) do refreshDispel(u); self:Update(u) end; self:UpdateRole("player") end)
U:On("PLAYER_ROLES_ASSIGNED", function(self) for u in pairs(PARTY) do self:UpdateRole(u) end; self:UpdateRole("player") end)
U:Every(0.5, function(self) self:UpdateRange() end)
U:Every(0.5, function() if takenAuras then placeGameAuras() end end) -- the game re-anchors its pieces on its own updates
U:On("PLAYER_FLAGS_CHANGED", function(self) self:UpdatePvp("player") end)
U:On("PLAYER_UPDATE_RESTING", function(self) self:UpdateRest() end)
U:On("UNIT_AURA", function(self, _, unit)
    if unit == "target" then self:UpdateAuras() end
    local f = unit == "player" and frames.player
    if f and f.btn.combo then self:UpdateCombo(f.btn) end -- Maelstrom Weapon charges
end)
local function recombo(self)
    if CW.ClassKit and CW.ClassKit.ForgetBook then CW.ClassKit.ForgetBook() end -- ClassKit's own handler runs after ours
    if frames.player and frames.player.btn.combo then self:UpdateCombo(frames.player.btn) end end
U:On("SPELLS_CHANGED", recombo)
U:On("PLAYER_TALENT_UPDATE", recombo)
U:On("ACTIVE_TALENT_GROUP_CHANGED", recombo)
U:On("UNIT_PORTRAIT_UPDATE", onUnit)
U:On("UNIT_MODEL_CHANGED", onUnit)
U:On("RAID_TARGET_UPDATE", function(self) self:UpdateAll() end)
U:On("PLAYER_ENTERING_WORLD", function(self) if not inCombat() then self:Setup() end end)
U:On("PLAYER_REGEN_DISABLED", function(self) self:UpdateCombat("player") end)
U:On("PLAYER_REGEN_ENABLED", function(self) self:UpdateCombat("player"); if self.pending then self:Setup() else self:Reassert() end end) -- what waited for the end of the fight
