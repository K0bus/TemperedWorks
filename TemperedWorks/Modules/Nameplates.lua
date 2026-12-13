local ADDON_NAME, CW = ...
local L = CW.L

-- Nameplates: our own health bar (class / custom / game colour, threat colour, smooth fill, frame), power bar, name, level, health text,
-- cast bar, target highlight, your damage-over-time and crowd-control auras over the game's nameplates, for the kinds of unit you pick
-- (enemies, allies, pets, NPCs). The game's own plate stays (it carries the click and the position); only its art is made invisible.
-- Health, name, class and threat can be secret values in this client: they only go to bars and texts, and every read of them sits
-- inside a pcall. The same Style/colour code draws the live plates and the simulated plate of the settings editor (N.Preview).
local Theme = CW.Theme
local format, ipairs, pairs, pcall, type = string.format, ipairs, pairs, pcall, type

local N = CW.Modules.Register("Nameplates", {
    category = "combat",
    title = L["Nameplates"],
    desc = L["Your own health bar, name, cast bar, threat colour and debuffs on the enemy nameplates."],
    icon = "star",
    default = false,
    defaults = { width = 120, height = 12, showName = true, healthText = "none", showCast = true, showAuras = true, auraSize = 16, threatColor = true,
        showEnemies = true, showAllies = false, showPets = false, showNpcs = false, hideBlizzard = true, barTexture = "flat", nativeAuras = true,
        showDispel = true, debuffFilter = "mine", showLevel = true, showClass = true, showAbsorb = true, castIcon = true,
        colorMode = "game", customColor = { 0.8, 0.2, 0.2 }, threatTarget = "bar", borderStyle = "thin", smoothFill = true,
        showQuest = true, tapped = true, tappedColor = { 0.6, 0.6, 0.6 }, showPower = false, powerVisible = "always", powerHeight = 4, powerWidth = 100, powerColor = "type", powerCustomColor = { 0.3, 0.5, 0.9 }, powerText = "none", font = "default", fontSize = 11, fontOutline = "none", showCC = false,
        auraCount = 5, auraGap = 2, auraX = 0, auraY = 0, auraBorder = "kind", auraBorderColor = { 1, 1, 1 }, auraFont = "plate", auraOutline = "outline",
        auraStackSize = 11, auraTimerSize = 10, auraTimer = true, auraSwipe = true },
    options = {
        { key = "width", basic = true, group = L["Bar"], type = "number", min = 60, max = 240, step = 10, label = L["Width"], hint = L["Width of the health bar, in pixels."] },
        { key = "height", basic = true, group = L["Bar"], type = "number", min = 6, max = 30, step = 1, label = L["Height"], hint = L["Height of the health bar, in pixels."] },
        { key = "barTexture", basic = true, group = L["Bar"], type = "texture", default = "flat", label = L["Bar texture"], hint = L["The look of the health bar: flat, glossy, smooth, glass, striped or brushed."] },
        { key = "smoothFill", group = L["Bar"], type = "check", label = L["Smooth fill"], hint = L["The bar slides to its new value instead of jumping."] },
        { key = "borderStyle", group = L["Bar"], type = "choice", choices = { { "thin", L["Thin"] }, { "thick", L["Thick"] }, { "none", L["None"] } }, label = L["Frame"], hint = L["The frame around the bar."] },
        { key = "healthText", basic = true, group = L["Bar"], type = "choice", choices = { { "none", L["Never"] }, { "percent", L["Percent"] }, { "value", L["Value"] }, { "both", L["Value and percent"] } }, label = L["Health text"], hint = L["What is written on the bar: the percentage, the value, or both."] },
        { key = "showAbsorb", group = L["Bar"], type = "check", label = L["Absorb bar"], hint = L["A thin white bar along the bottom of the health bar for the shields on the unit."] },
        { key = "showPower", group = L["Bar"], type = "check", label = L["Power bar"], hint = L["A thin bar under the health bar for the unit's mana, energy or rage."] },
        { key = "powerVisible", group = L["Bar"], type = "choice", choices = { { "always", L["Always"] }, { "present", L["Only with a resource"] } }, label = L["Power bar visible"], hint = L["Always, or only when the unit has a resource (mana, energy, rage...): units without one get no empty bar."] },
        { key = "powerHeight", group = L["Bar"], type = "number", min = 2, max = 16, step = 1, label = L["Power bar height"], hint = L["Height of the power bar, in pixels."] },
        { key = "powerWidth", group = L["Bar"], type = "number", min = 30, max = 100, step = 10, label = L["Power bar width"], hint = L["Width of the power bar, as a percentage of the health bar (centred under it)."] },
        { key = "powerColor", group = L["Colours"], type = "choice", choices = { { "type", L["Resource colour"] }, { "custom", L["Custom colour"] } }, label = L["Power bar colour"], hint = L["The game's colour of the resource (blue mana, yellow energy, red rage...), or one colour of your choice."] },
        { key = "powerCustomColor", group = L["Colours"], type = "color", label = L["Power bar custom colour"], hint = L["The colour used when the power bar colour is set to custom."] },
        { key = "powerText", group = L["Bar"], type = "choice", choices = { { "none", L["Never"] }, { "percent", L["Percent"] }, { "value", L["Value"] }, { "both", L["Value and percent"] } }, label = L["Power text"], hint = L["What is written on the power bar: the percentage, the value, or both."] },
        { key = "colorMode", basic = true, group = L["Colours"], type = "choice", choices = { { "game", L["Game's colour"] }, { "class", L["Class colour"] }, { "custom", L["Custom colour"] } }, label = L["Bar colour"], hint = L["The game's own colour (by reaction), the class colour of players (the game's colour for the others), or one colour of your choice."] },
        { key = "customColor", group = L["Colours"], type = "color", label = L["Custom colour"], hint = L["The colour used when the bar colour is set to custom."] },
        { key = "threatColor", basic = true, group = L["Colours"], type = "check", label = L["Threat colour"], hint = L["The plate turns yellow, orange or red as the unit gets you for target."] },
        { key = "threatTarget", group = L["Colours"], type = "choice", choices = { { "bar", L["The bar"] }, { "border", L["The frame"] } }, label = L["Threat colour on"], hint = L["Colour the whole bar, or only its frame (the bar keeps its own colour)."] },
        { key = "tapped", group = L["Colours"], type = "check", label = L["Tapped by another player"], hint = L["A monster already tagged by a player outside your group gets its own colour (you would get no credit or loot for it)."] },
        { key = "tappedColor", group = L["Colours"], type = "color", label = L["Tapped colour"], hint = L["The colour of a monster tagged by another player."] },
        { key = "font", group = L["Text"], type = "choice", choices = Theme.FontChoices(), label = L["Font"], hint = L["The font of every text of the plate (the game's own fonts)."] },
        { key = "fontSize", group = L["Text"], type = "number", min = 8, max = 18, step = 1, label = L["Font size"], hint = L["Size of the name and level; the other texts follow."] },
        { key = "fontOutline", group = L["Text"], type = "choice", choices = { { "none", L["None"] }, { "outline", L["Outline"] }, { "thick", L["Thick outline"] } }, label = L["Text outline"], hint = L["An outline helps reading over bright scenery."] },
        { key = "showName", basic = true, group = L["Text"], type = "check", label = L["Name"], hint = L["The unit's name above the bar."] },
        { key = "showLevel", basic = true, group = L["Text"], type = "check", label = L["Level"], hint = L["The unit's level above the right end of the bar, coloured by difficulty like the game's own (red for much higher than you, grey for no experience; ?? for a skull)."] },
        { key = "showClass", group = L["Text"], type = "check", label = L["Elite and rare marker"], hint = L["A gold dragon for elites and bosses, a silver one for rares, at the left end of the bar."] },
        { key = "showQuest", basic = true, group = L["Text"], type = "check", label = L["Quest marker"], hint = L["A skull for a unit you must kill, a bag for one that holds a quest item, left of the name, when the unit is part of one of your quests."] },
        { key = "showEnemies", basic = true, group = L["Units"], type = "check", label = L["Enemies"], hint = L["Hostile units: players and creatures you can attack."] },
        { key = "showAllies", basic = true, group = L["Units"], type = "check", label = L["Allied players"], hint = L["Friendly players."] },
        { key = "showPets", group = L["Units"], type = "check", label = L["Pets and guardians"], hint = L["Friendly pets, guardians and totems."] },
        { key = "showNpcs", group = L["Units"], type = "check", label = L["Friendly NPCs"], hint = L["Friendly non-player characters: vendors, quest givers, guards."] },
        { key = "hideBlizzard", group = L["Units"], type = "check", label = L["Hide the game's plate art"], hint = L["Makes the game's own health bar and name invisible; our plate replaces them."] },
        { key = "showAuras", basic = true, group = L["Auras"], type = "check", label = L["Your debuffs"], hint = L["Small icons for the debuffs you put on the unit (damage over time), with their timers."] },
        { key = "debuffFilter", group = L["Auras"], type = "choice", choices = { { "mine", L["Mine only"] }, { "all", L["All debuffs"] } }, label = L["Debuffs shown"], hint = L["Only the debuffs you put on the unit, or every debuff on it."] },
        { key = "showCC", basic = true, group = L["Auras"], type = "check", label = L["Crowd control"], hint = L["Icons for the crowd control on the unit (stun, polymorph, fear...), with their timers, on a row above the debuffs."] },
        { key = "showDispel", group = L["Auras"], type = "check", label = L["Dispellable buffs"], hint = L["The buffs on the unit that you can steal or purge, in gold frames at the right of the bar."] },
        { key = "nativeAuras", group = L["Auras"], type = "check", label = L["Use the game's aura frames"], hint = L["The game's own aura display fills the icons, so they keep updating in combat and in instances, where addons cannot read auras. Turn off to draw them ourselves (they then freeze in an instance fight)."] },
        { key = "auraSize", group = L["Auras"], type = "number", min = 10, max = 40, step = 2, label = L["Icon size"], hint = L["Size of the aura icons, in pixels."] },
        { key = "auraCount", group = L["Auras"], type = "number", min = 1, max = 5, step = 1, label = L["Debuffs per row"], hint = L["The most debuffs shown at once."] },
        { key = "auraGap", group = L["Auras"], type = "number", min = 0, max = 10, step = 1, label = L["Gap between icons"], hint = L["Space between two aura icons, in pixels."] },
        { key = "auraX", group = L["Auras"], type = "number", min = -60, max = 60, step = 2, label = L["Horizontal offset"], hint = L["Moves the aura rows sideways (negative = left), in pixels."] },
        { key = "auraY", group = L["Auras"], type = "number", min = -20, max = 40, step = 2, label = L["Vertical offset"], hint = L["Moves the aura rows up (negative = down), in pixels."] },
        { key = "auraBorder", group = L["Aura style"], type = "choice", choices = { { "kind", L["By kind"] }, { "theme", L["Theme frame"] }, { "custom", L["Custom colour"] }, { "none", L["None"] } }, label = L["Icon frame"], hint = L["Red for debuffs, gold for dispellable buffs and blue for crowd control; the theme's frame; one colour of your choice; or no frame."] },
        { key = "auraBorderColor", group = L["Aura style"], type = "color", label = L["Icon frame colour"], hint = L["The colour used when the icon frame is set to custom."] },
        { key = "auraFont", group = L["Aura style"], type = "choice", choices = (function() local c = { { "plate", L["Same as the plate"] } } for _, f in ipairs(Theme.FontChoices()) do c[#c + 1] = f end return c end)(), label = L["Aura font"], hint = L["The font of the stack counts and timers on the aura icons."] },
        { key = "auraOutline", group = L["Aura style"], type = "choice", choices = { { "none", L["None"] }, { "outline", L["Outline"] }, { "thick", L["Thick outline"] } }, label = L["Aura text outline"], hint = L["An outline helps reading small numbers over the icon."] },
        { key = "auraStackSize", group = L["Aura style"], type = "number", min = 6, max = 20, step = 1, label = L["Stack count size"], hint = L["Size of the number of stacks, at the bottom right of an icon."] },
        { key = "auraTimerSize", group = L["Aura style"], type = "number", min = 6, max = 20, step = 1, label = L["Timer size"], hint = L["Size of the countdown in the middle of an icon."] },
        { key = "auraTimer", group = L["Aura style"], type = "check", label = L["Show the timers"], hint = L["The remaining time written on each icon."] },
        { key = "auraSwipe", group = L["Aura style"], type = "check", label = L["Show the sweep"], hint = L["The darkening that sweeps across an icon as its time runs out."] },
        { key = "showCast", basic = true, group = L["Cast bar"], type = "check", label = L["Cast bar"], hint = L["A bar under the health bar while the unit casts or channels."] },
        { key = "castIcon", group = L["Cast bar"], type = "check", label = L["Cast icon"], hint = L["The spell's icon at the left of the cast bar."] },
    },
    subpages = {
        { title = L["Editor"], icon = "gear", extra = true, extraFirst = true, pinned = true, groups = { L["Bar"], L["Colours"], L["Text"] },
            desc = L["Change the look of the plate and see it at once on a simulated plate: pick the kind of unit, its class, its threat and its health."] },
        { title = L["Units and auras"], icon = "list", groups = { L["Units"], L["Auras"], L["Aura style"], L["Cast bar"] },
            desc = L["Which units get a plate, and the auras and cast bar on it."] },
    },
})

local MAX_AURAS, MAX_BUFFS, MAX_CC, CAST_H = 5, 3, 3, 10
local frames = {}   -- nameplate frame -> our frame
local byUnit = {}   -- unit token -> our frame
local hideArt = setmetatable({}, { __mode = "k" }) -- game's UnitFrame -> true while it must stay invisible

local THREAT = { [1] = { 1, 0.9, 0.2 }, [2] = { 1, 0.5, 0.1 }, [3] = { 1, 0.15, 0.15 } }
local REACTION_KEY = { enemy = "remaining", ally = "done", pet = "done", npc = "yellow" } -- the game's colours by reaction, for the simulated plate
local FLAGS = { none = "", outline = "OUTLINE", thick = "THICKOUTLINE" }
local INSET = { none = 0, thin = 1, thick = 2 }
local SHOW_KEY = { enemy = "showEnemies", ally = "showAllies", pet = "showPets", npc = "showNpcs" }
N.KINDS = { "enemy", "ally", "pet", "npc" }
N.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER" }

local function nameplate(unit) return C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit) end

--- A yes/no from the game that may be secret: false when it cannot be read.
local function truthy(fn, ...)
    local args = { ... }
    local ok, v = pcall(function() return fn(unpack(args)) and true or false end)
    return ok and v
end

--- "enemy", "pet" (a friendly pet, guardian or totem), "ally" (a friendly player) or "npc" (any other friendly unit).
function N.Classify(unit)
    if truthy(UnitCanAttack, "player", unit) then return "enemy" end
    if UnitIsPlayer and truthy(UnitIsPlayer, unit) then return "ally" end
    if UnitPlayerControlled and truthy(UnitPlayerControlled, unit) then return "pet" end
    return "npc"
end

function N.Wants(db, kind) return db[SHOW_KEY[kind]] and true or false end

--- Pure: the colour of the bar, or nil to use the game's own (read from the unit by the caller). `token` = class token (players only),
--- `threat` = 1..3 when the unit threatens you.
function N.BarColor(db, token, threat, tapped)
    if tapped and db.tapped then local c = db.tappedColor or { 0.6, 0.6, 0.6 }; return c[1], c[2], c[3] end
    local t = db.threatColor and db.threatTarget ~= "border" and threat and THREAT[threat]
    if t then return t[1], t[2], t[3] end
    if db.colorMode == "custom" then local c = db.customColor or { 1, 1, 1 }; return c[1], c[2], c[3] end
    local c = db.colorMode == "class" and token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    if c then return c.r, c.g, c.b end
end

--- Pure: the colour of the frame (target highlight first, then threat when it is set on the frame).
function N.BorderColor(db, targeted, threat)
    if targeted then return "goldBright" end
    local t = db.threatColor and db.threatTarget == "border" and threat and THREAT[threat]
    if t then return nil, t end
    return "border"
end

local function setBorder(f, db, targeted, threat)
    local key, rgb = N.BorderColor(db, targeted, threat)
    if db.borderStyle == "none" then f:SetBackdropBorderColor(0, 0, 0, 0)
    elseif rgb then f:SetBackdropBorderColor(rgb[1], rgb[2], rgb[3])
    else Theme.SetBorderColor(f, key) end
end

local function newAura(parent, border)
    local a = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(a, "bg", border or "remaining")
    a.tex = a:CreateTexture(nil, "ARTWORK")
    a.tex:SetPoint("TOPLEFT", 1, -1); a.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    a.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    a.cd = CreateFrame("Cooldown", nil, a, "CooldownFrameTemplate")
    a.cd:SetAllPoints(a.tex)
    a.cd:SetHideCountdownNumbers(false)
    a.cd:SetScript("OnCooldownDone", function() a:Hide() end) -- an aura that ran out goes away even when the game hides the aura list (combat in an instance)
    a:Hide()
    return a
end

--- One plate. `preview`: the simulated plate of the editor (no game aura containers, it follows no unit).
local function build(np, preview)
    local f = CreateFrame("Frame", nil, np, "BackdropTemplate")
    if not preview then f:SetPoint("CENTER", np, "CENTER", 0, 0) end
    Theme.ApplyBackdrop(f, "bg", "border")
    f.health = CreateFrame("StatusBar", nil, f)
    f.health:SetStatusBarTexture(Theme.WHITE)
    f.health:SetMinMaxValues(0, 1); f.health:SetValue(1)
    f.texts = CreateFrame("Frame", nil, f)
    f.texts:SetAllPoints(f)
    f.texts:SetFrameLevel(f:GetFrameLevel() + 5)
    f.name = Theme.CreateNameString(f.texts, 11, "text")
    f.name:SetWordWrap(false)
    f.pct = Theme.CreateFontString(f.texts, 10, "white")
    f.pct:SetPoint("CENTER", f, "CENTER", 0, 0)
    f.level = Theme.CreateFontString(f.texts, 11, "sand")
    f.level:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 2)
    f.level:SetJustifyH("RIGHT")
    f.name:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 2)
    f.name:SetPoint("BOTTOMRIGHT", f.level, "BOTTOMLEFT", -4, 0)
    f.name:SetJustifyH("LEFT")
    f.absorb = CreateFrame("StatusBar", nil, f.health)
    f.absorb:SetPoint("BOTTOMLEFT", 0, 0); f.absorb:SetPoint("BOTTOMRIGHT", 0, 0)
    f.absorb:SetHeight(2)
    f.absorb:SetStatusBarTexture(Theme.WHITE)
    f.absorb:SetStatusBarColor(1, 1, 1, 0.9)
    f.absorb:SetMinMaxValues(0, 1); f.absorb:SetValue(0)
    Theme.HideWhenEmpty(f.absorb)
    f.elite = f.texts:CreateTexture(nil, "OVERLAY")
    f.elite:SetSize(18, 18)
    f.elite:SetPoint("RIGHT", f, "LEFT", -2, 0)
    f.elite:Hide()
    f.quest = f.texts:CreateTexture(nil, "OVERLAY")
    f.quest:SetSize(16, 16)
    f.quest:SetPoint("BOTTOMRIGHT", f, "TOPLEFT", -2, 0)
    f.quest:Hide()
    f.raid = f.texts:CreateTexture(nil, "OVERLAY")
    f.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    f.raid:SetSize(16, 16)
    f.raid:SetPoint("BOTTOM", f, "TOP", 0, 14)
    f.raid:Hide()
    f.power = CreateFrame("StatusBar", nil, f, "BackdropTemplate")
    Theme.ApplyBackdrop(f.power, "bg", "border")
    f.power:SetStatusBarTexture(Theme.WHITE)
    f.power:SetMinMaxValues(0, 1); f.power:SetValue(1)
    f.power:Hide()
    f.powerText = Theme.CreateFontString(f.power, 9, "white")
    f.powerText:SetPoint("CENTER")
    f.cast = CreateFrame("StatusBar", nil, f, "BackdropTemplate")
    f.cast:SetHeight(CAST_H)
    Theme.ApplyBackdrop(f.cast, "bg", "border")
    f.cast:SetStatusBarTexture(Theme.WHITE)
    f.cast:SetStatusBarColor(Theme.Color("gold"))
    f.cast:Hide()
    f.castIcon = f.cast:CreateTexture(nil, "OVERLAY")
    f.castIcon:SetSize(CAST_H + 4, CAST_H + 4)
    f.castIcon:SetPoint("RIGHT", f.cast, "LEFT", -2, 0)
    f.castText = Theme.CreateFontString(f.cast, 9, "white")
    f.castText:SetPoint("LEFT", 3, 0); f.castText:SetPoint("RIGHT", -3, 0)
    f.castText:SetJustifyH("LEFT"); f.castText:SetWordWrap(false)
    f.auras, f.buffs, f.cc = {}, {}, {}
    for i = 1, MAX_AURAS do f.auras[i] = newAura(f) end
    for i = 1, MAX_BUFFS do f.buffs[i] = newAura(f, "gold") end
    for i = 1, MAX_CC do f.cc[i] = newAura(f, "rested") end
    if not preview then
        local db = N.db
        f.debuffC = CW.AuraGroup(f, "target", "HARMFUL|PLAYER", { max = MAX_AURAS, size = db.auraSize, gap = 2, border = { 0.8, 0.2, 0.2 } })
        f.buffC = CW.AuraGroup(f, "target", "HELPFUL|DISPELLABLE", { max = MAX_BUFFS, size = db.auraSize, gap = 2, border = { 1, 0.82, 0.3 } })
        f.ccC = CW.AuraGroup(f, "target", "HARMFUL|CROWD_CONTROL", { max = MAX_CC, size = db.auraSize, gap = 2, border = { 0.35, 0.6, 1 } })
    end
    return f
end

--- Vertical offsets (above the bar) of the debuff row and the crowd-control row.
local function rowOffsets(db)
    local y1 = (db.showName and 16 or 2) + (db.auraY or 0)
    local y2 = y1 + (db.showAuras and db.auraSize + 2 or 0)
    return y1, y2
end

--- Show or hide the power bar and tuck the cast bar under whichever of the two is the lowest.
function N.ShowPower(f, db, on)
    on = on and db.showPower
    f.power:SetShown(on and true or false)
    local under = on and f.power or f
    f.cast:ClearAllPoints()
    f.cast:SetPoint("TOPLEFT", under, "BOTTOMLEFT", on and (f:GetWidth() - f.power:GetWidth()) / -2 or 0, -2)
    f.cast:SetPoint("TOPRIGHT", under, "BOTTOMRIGHT", on and (f:GetWidth() - f.power:GetWidth()) / 2 or 0, -2)
end

local KIND_RGB = { debuff = { 0.8, 0.2, 0.2 }, buff = { 1, 0.82, 0.3 }, cc = { 0.35, 0.6, 1 } }

--- Look of the aura icons of one kind ("debuff", "buff", "cc") from the options, for CW.StyleAuraParts.
function N.AuraStyle(db, kind)
    local border = false
    if db.auraBorder == "kind" then border = KIND_RGB[kind]
    elseif db.auraBorder == "theme" then local r, g, b = Theme.Color("border"); border = { r, g, b }
    elseif db.auraBorder == "custom" then border = db.auraBorderColor or { 1, 1, 1 } end
    local path = Theme.FontPath(db.auraFont == "plate" and db.font or db.auraFont) or STANDARD_TEXT_FONT
    return { border = border, font = path, flags = FLAGS[db.auraOutline] or "", stackSize = db.auraStackSize, timerSize = db.auraTimerSize,
        timer = db.auraTimer, swipe = db.auraSwipe }
end

--- Apply the aura look to a plate: its drawn icons and the game's aura containers.
function N.StyleAuras(f, db)
    for _, g in ipairs({ { "debuff", f.auras, f.debuffC }, { "buff", f.buffs, f.buffC }, { "cc", f.cc, f.ccC } }) do
        local st = N.AuraStyle(db, g[1])
        for _, a in ipairs(g[2]) do CW.StyleAuraParts(a, a.cd, nil, st) end
        if g[3] then g[3].style = st end -- applied to each button as the game creates it, and to the existing ones by AuraGroupSet
    end
end

--- Everything about a plate that is not data: size, frame, texture, fonts, power and cast bar layout. Live and simulated plates both.
function N.Style(f, db)
    local inset = INSET[db.borderStyle] or 1
    f:SetSize(db.width, db.height)
    f.health:ClearAllPoints()
    f.health:SetPoint("TOPLEFT", inset, -inset); f.health:SetPoint("BOTTOMRIGHT", -inset, inset)
    f.health:SetStatusBarTexture(Theme.BarTexture(db.barTexture))
    local path, flags = Theme.FontPath(db.font) or STANDARD_TEXT_FONT, FLAGS[db.fontOutline] or ""
    local size = db.fontSize
    for fs, s in pairs({ [f.level] = size, [f.pct] = size - 1, [f.castText] = math.max(7, size - 2) }) do fs:SetFont(path, s, flags) end
    Theme.SetNameFont(f.name, path, size, flags) -- Cyrillic / Asian names fall back to the game's locale fonts
    f.power:ClearAllPoints()
    f.power:SetPoint("TOP", f, "BOTTOM", 0, -1)
    f.power:SetSize(math.max(10, db.width * (db.powerWidth or 100) / 100), db.powerHeight)
    f.powerText:SetFont(path, math.max(6, math.min(size - 2, db.powerHeight - 1)), flags)
    f.power:SetStatusBarTexture(Theme.BarTexture(db.barTexture))
    N.ShowPower(f, db, db.showPower and true or false)
    f.name:SetShown(db.showName and true or false)
    f.level:SetShown(db.showLevel and true or false)
    f.absorb:SetShown(db.showAbsorb and true or false)
    N.StyleAuras(f, db)
end

-- Quest marker: the game says whether a unit is part of one of your quests; what the quest asks (kill, or collect an item) is read from
-- the objective lines of the unit's tooltip, matched to the objectives of your quest log. Nothing readable: attackable = kill, else loot.
local objectives -- objective text -> "kill" | "loot", rebuilt after every quest log change

local function buildObjectives()
    objectives = {}
    pcall(function()
        for i = 1, C_QuestLog.GetNumQuestLogEntries() do
            local info = C_QuestLog.GetInfo(i)
            if info and not info.isHeader then
                for _, o in ipairs(C_QuestLog.GetQuestObjectives(info.questID) or {}) do
                    if o.text and not o.finished then objectives[o.text] = o.type == "item" and "loot" or "kill" end
                end
            end
        end
    end)
end

function N.QuestKind(unit)
    if not (C_QuestLog and C_QuestLog.UnitIsRelatedToActiveQuest) then return nil end
    local ok, related = pcall(function() return C_QuestLog.UnitIsRelatedToActiveQuest(unit) and true or false end)
    if not (ok and related) then return nil end
    local kind
    pcall(function()
        if not objectives then buildObjectives() end
        local data = C_TooltipInfo and C_TooltipInfo.GetUnit and C_TooltipInfo.GetUnit(unit)
        for _, line in ipairs(data and data.lines or {}) do
            local text = line.leftText and line.leftText:gsub("^[%s%-]+", "")
            if text and objectives[text] then kind = objectives[text] break end
        end
    end)
    return kind or (truthy(UnitCanAttack, "player", unit) and "kill" or "loot")
end

--- What the dungeon guide's current step asks of this unit ("kill" | "loot"), nil when it is not its target. The guid can be a secret
--- value (in combat, in an instance): then nothing is read and the ordinary marker stays.
function N.GuideKind(unit)
    local G = CW.DungeonGuideModule
    if not (G and G.enabled and G.StepKind and UnitGUID) then return nil end
    local ok, kind = pcall(function() return G:StepKind(CW.DungeonGuide.NpcOf(UnitGUID(unit))) end)
    return ok and kind or nil
end

local QUEST_ICON = { kill = "role_skull", loot = "bag" }
local function showQuest(f, db, kind, guide)
    local icon = db.showQuest and kind and QUEST_ICON[kind]
    f.quest:SetShown(icon and true or false)
    if icon then
        f.quest:SetTexture(Theme.IconPath(icon))
        -- the guide's current target: bigger and green, so it stands out among the other quest units
        f.quest:SetSize(guide and 22 or 16, guide and 22 or 16)
        f.quest:SetVertexColor(Theme.Color(guide and "done" or kind == "kill" and "goldBright" or "yellow"))
    end
end

--- Redraw the quest markers (the dungeon guide moved to another step).
function N.RefreshQuestMarks()
    if not N.enabled then return end
    for unit in pairs(byUnit) do N:Update(unit) end
end

--- Health text (a unit's values can be secret: only handed to SetFormattedText, in pcall).
local function healthText(f, db, unit, pct, value)
    local mode = db.healthText
    if mode == "none" then f.pct:SetText("") return end
    local function p() return unit and UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100) or pct end
    local function v() return unit and AbbreviateNumbers(UnitHealth(unit)) or value end
    if mode == "percent" then pcall(f.pct.SetFormattedText, f.pct, "%.0f%%", p())
    elseif mode == "both" then
        if not pcall(f.pct.SetFormattedText, f.pct, "%s  %.0f%%", v(), p()) then pcall(f.pct.SetText, f.pct, v()) end
    else pcall(f.pct.SetText, f.pct, v()) end
end

local function setArt(np, hide)
    local uf = np.UnitFrame
    if not uf then return end
    if hide then
        hideArt[uf] = true
        uf:SetAlpha(0)
    else
        hideArt[uf] = nil
        uf:SetAlpha(1)
    end
end

local hookedFrames = setmetatable({}, { __mode = "k" })
local function hookArt(uf)
    if hookedFrames[uf] then return end
    hookedFrames[uf] = true
    hooksecurefunc(uf, "SetAlpha", function(self, a)
        if hideArt[self] and N.enabled and a ~= 0 then self:SetAlpha(0) end
    end)
end

--- Threat level 1..3 (nil when none or unreadable); may be secret, so it only travels through pcall.
local function threatOf(unit)
    local t
    pcall(function()
        local st = UnitThreatSituation("player", unit)
        if st == 3 then t = 3 elseif st == 2 then t = 2 elseif st == 1 then t = 1 end
    end)
    return t
end

local function colorBar(f, unit, db, kind)
    local threat = db.threatColor and threatOf(unit) or nil
    local token
    if db.colorMode == "class" and kind ~= "npc" then pcall(function() local _, t = UnitClass(unit); token = t end) end
    local tapped = db.tapped and UnitIsTapDenied and truthy(UnitIsTapDenied, unit)
    local r, g, b = N.BarColor(db, token, threat, tapped)
    if not r then
        local ok = UnitSelectionColor and pcall(function() f.health:SetStatusBarColor(UnitSelectionColor(unit)) end)
        if not ok then f.health:SetStatusBarColor(Theme.Color(REACTION_KEY[kind] or "remaining")) end
    else
        f.health:SetStatusBarColor(r, g, b)
    end
    f.threat = threat
end

local function setHealth(f, unit, db)
    local interp = db.smoothFill and Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut or nil
    local ok = pcall(f.health.SetMinMaxValues, f.health, 0, UnitHealthMax(unit)) and pcall(f.health.SetValue, f.health, UnitHealth(unit), interp)
    if not ok and UnitHealthPercent then
        pcall(f.health.SetMinMaxValues, f.health, 0, 100)
        pcall(f.health.SetValue, f.health, UnitHealthPercent(unit, false, CurveConstants and CurveConstants.ScaleTo100), interp)
    end
    healthText(f, db, unit)
end

--- Power text (values can be secret: only handed to SetFormattedText/SetText, in pcall). Percent needs UnitPowerPercent.
local function powerText(f, db, unit, pct, value)
    local mode = db.powerText
    if mode == "none" then f.powerText:SetText("") return end
    local function p() return unit and UnitPowerPercent(unit, nil, false, CurveConstants and CurveConstants.ScaleTo100) or pct end
    local function v() return unit and AbbreviateNumbers(UnitPower(unit)) or value end
    if mode == "percent" then pcall(f.powerText.SetFormattedText, f.powerText, "%.0f%%", p())
    elseif mode == "both" then
        if not pcall(f.powerText.SetFormattedText, f.powerText, "%s  %.0f%%", v(), p()) then pcall(f.powerText.SetText, f.powerText, v()) end
    else pcall(f.powerText.SetText, f.powerText, v()) end
end

function N:UpdatePower(unit)
    local f = byUnit[unit]
    if not (f and self.db.showPower and UnitPower) then return end
    -- "only with a resource": a maximum of 0 cannot be told from the value (secret in this client, a comparison errors), so when it cannot
    -- be read the bar loses its background and frame: with a maximum of 0 its fill is empty and nothing shows
    local present, bare = true, false
    if self.db.powerVisible == "present" then
        local ok, has = pcall(function() return UnitPowerMax(unit) > 0 end)
        if ok then present = has else bare = true end
    end
    N.ShowPower(f, self.db, present)
    if bare then f.power:SetBackdropColor(0, 0, 0, 0); f.power:SetBackdropBorderColor(0, 0, 0, 0)
    else Theme.ApplyBackdrop(f.power, "bg", "border") end
    pcall(f.power.SetMinMaxValues, f.power, 0, UnitPowerMax(unit))
    pcall(f.power.SetValue, f.power, UnitPower(unit))
    pcall(function()
        local _, token = UnitPowerType(unit)
        local c = token and PowerBarColor and PowerBarColor[token]
        local cc = self.db.powerCustomColor
        if self.db.powerColor == "custom" and cc then f.power:SetStatusBarColor(cc[1], cc[2], cc[3])
        elseif c then f.power:SetStatusBarColor(c.r, c.g, c.b) else f.power:SetStatusBarColor(0.3, 0.5, 0.9) end
    end)
    powerText(f, self.db, unit)
end

function N:UpdateTarget(f, unit)
    pcall(function() setBorder(f, self.db, UnitIsUnit(unit, "target"), f.threat) end)
end

function N:UpdateCast(unit)
    local f = byUnit[unit]
    if not f then return end
    local dur, channel
    if self.db.showCast then
        dur = UnitCastingDuration and UnitCastingDuration(unit)
        if not dur then dur = UnitChannelDuration and UnitChannelDuration(unit); channel = dur and true end
    end
    if not dur then f.cast:Hide() return end
    local dir = channel and Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime
    if not pcall(f.cast.SetTimerDuration, f.cast, dur, nil, dir) then pcall(f.cast.SetTimerDuration, f.cast, dur) end
    local ok, name, _, tex, _, _, _, _, notInt = pcall(channel and UnitChannelInfo or UnitCastingInfo, unit)
    pcall(f.castText.SetText, f.castText, ok and name or "")
    f.castIcon:SetShown(self.db.castIcon and ok and true or false)
    if ok then pcall(f.castIcon.SetTexture, f.castIcon, tex) end
    f.cast:SetStatusBarColor(Theme.Color("gold"))
    -- a spell that cannot be interrupted turns the bar grey; the flag may be secret, so it is only read inside pcall
    if ok and type(notInt) == "boolean" then pcall(function() if notInt then f.cast:SetStatusBarColor(0.6, 0.6, 0.6) end end) end
    f.cast:Show()
end

local function showAura(a, unit, data)
    pcall(a.tex.SetTexture, a.tex, data.icon)
    pcall(function()
        local dur = C_UnitAuras.GetAuraDuration and C_UnitAuras.GetAuraDuration(unit, data.auraInstanceID)
        if dur and a.cd.SetCooldownFromDurationObject then a.cd:SetCooldownFromDurationObject(dur) else a.cd:Clear() end
    end)
    a:Show()
end

--- Point the game's aura containers of a plate at its unit, with the current options.
local function nativeAuras(f, unit, db)
    local on = db.nativeAuras and f.debuffC and f.buffC
    for _, c in ipairs({ f.debuffC, f.buffC, f.ccC }) do
        pcall(function() c:SetUnit(unit); c:SetEnabled(on and true or false); c:SetShown(on and true or false) end)
    end
    if not on then return false end
    local size = db.auraSize
    local y1, y2 = rowOffsets(db)
    pcall(function()
        f.debuffC:ClearAllPoints()
        f.debuffC:SetPoint("TOPLEFT", f, "TOPLEFT", db.auraX or 0, y1 + size) -- the flow starts at the top-left of its container
        f.buffC:ClearAllPoints()
        f.buffC:SetPoint("TOPLEFT", f, "TOPRIGHT", 3, size / 2)
        f.debuffC:SetShown(db.showAuras and true or false)
        f.buffC:SetShown(db.showDispel and true or false)
        if f.ccC then
            f.ccC:ClearAllPoints()
            f.ccC:SetPoint("TOPLEFT", f, "TOPLEFT", db.auraX or 0, y2 + size)
            f.ccC:SetShown(db.showCC and true or false)
        end
    end)
    local gap = db.auraGap or 2
    CW.AuraGroupSet(f.debuffC, { filter = db.debuffFilter == "all" and "HARMFUL" or "HARMFUL|PLAYER", max = db.auraCount or MAX_AURAS, size = size, gap = gap })
    CW.AuraGroupSet(f.buffC, { max = MAX_BUFFS, size = size, gap = gap })
    CW.AuraGroupSet(f.ccC, { max = MAX_CC, size = size, gap = gap })
    return true
end

local function hideIcons(f)
    for _, list in ipairs({ f.auras, f.buffs, f.cc }) do for _, a in ipairs(list) do a:Hide() end end
end

--- Our own drawn icons (the fallback when the game's frames are off): `items` into `icons`, left to right from (point, x0, y).
local function drawIcons(f, icons, items, unit, size, y, show)
    for i, a in ipairs(icons) do
        local data = items[i]
        if data and show then
            a:SetSize(size, size)
            a:ClearAllPoints()
            a:SetPoint("BOTTOMLEFT", f, "TOPLEFT", (N.db.auraX or 0) + (i - 1) * (size + (N.db.auraGap or 2)), y)
            showAura(a, unit, data)
        else
            a:Hide()
        end
    end
end

--- Debuffs (yours, or all), crowd control above the bar; the buffs you can steal or purge to its right. The flags of an aura can be
--- secret: they are only read inside pcall, and an aura whose flag cannot be read is not shown as dispellable.
function N:UpdateAuras(unit, fresh)
    local f = byUnit[unit]
    if not f then return end
    local db = self.db
    if f.taken then -- the game's own aura frame is on this plate: nothing of ours
        for _, c in ipairs({ f.debuffC, f.buffC, f.ccC }) do if c then pcall(c.SetEnabled, c, false); pcall(c.SetShown, c, false) end end
        hideIcons(f)
        return
    end
    if nativeAuras(f, unit, db) then hideIcons(f) return end -- the game draws them: ours stay hidden
    local size = db.auraSize
    local y1, y2 = rowOffsets(db)
    local filter = db.debuffFilter == "all" and "HARMFUL" or "HARMFUL|PLAYER"
    local debuffs, readable = {}, true
    if db.showAuras then debuffs, readable = CW.UnitAuras(unit, filter, db.auraCount or MAX_AURAS) end
    if not readable and not fresh then return end -- unreadable in combat: keep the icons as they were
    drawIcons(f, f.auras, debuffs, unit, size, y1, db.showAuras)
    local cc = {}
    if db.showCC then cc = CW.UnitAuras(unit, "HARMFUL|CROWD_CONTROL", MAX_CC) end
    drawIcons(f, f.cc, cc, unit, size, y2, db.showCC)
    local n = 0
    if db.showDispel then
        local helpful, ok = CW.UnitAuras(unit, "HELPFUL", 20)
        if not ok and not fresh then return end
        for _, data in ipairs(helpful) do
            local steal = false
            pcall(function() steal = data.isStealable and true or false end)
            if steal and n < MAX_BUFFS then
                n = n + 1
                local a = f.buffs[n]
                a:SetSize(size, size)
                a:ClearAllPoints()
                a:SetPoint("LEFT", f, "RIGHT", 3 + (n - 1) * (size + (self.db.auraGap or 2)), 0)
                showAura(a, unit, data)
            end
        end
    end
    for i = n + 1, MAX_BUFFS do f.buffs[i]:Hide() end
end

function N:Update(unit)
    local f = byUnit[unit]
    if not (f and UnitExists(unit)) then return end
    local db = self.db
    setHealth(f, unit, db)
    colorBar(f, unit, db, f.kind)
    local lvl = UnitLevel(unit)
    if db.showLevel then
        f.level:SetText(lvl and lvl > 0 and tostring(lvl) or "??")
        local U = CW.Modules.Get("UnitFrames")
        local ok, r, g, b = pcall(function() return U.LevelColor(lvl) end)
        if ok and r then f.level:SetTextColor(r, g, b) else f.level:SetTextColor(Theme.Color("sand")) end
    end
    local cls = UnitClassification and UnitClassification(unit)
    local elite = cls == "elite" or cls == "worldboss" or cls == "rareelite"
    local rare = cls == "rare" or cls == "rareelite"
    f.elite:SetShown(db.showClass and (elite or rare) and true or false)
    if db.showClass and (elite or rare) then
        local atlas = (elite and not rare) and "nameplates-icon-elite-gold" or "nameplates-icon-elite-silver"
        if not pcall(f.elite.SetAtlas, f.elite, atlas) then f.elite:SetColorTexture(Theme.Color(elite and "goldBright" or "grey")) end
    end
    if db.showAbsorb and UnitGetTotalAbsorbs then
        pcall(f.absorb.SetMinMaxValues, f.absorb, 0, UnitHealthMax(unit))
        pcall(f.absorb.SetValue, f.absorb, UnitGetTotalAbsorbs(unit))
    end
    if db.showName then Theme.SetName(f.name, (UnitName(unit))) end
    pcall(function()
        local i = GetRaidTargetIndex(unit)
        if i then SetRaidTargetIconTexture(f.raid, i); f.raid:Show() else f.raid:Hide() end
    end)
    local guide = db.showQuest and N.GuideKind(unit)
    showQuest(f, db, guide or (db.showQuest and N.QuestKind(unit)) or nil, guide and true or false)
    self:UpdatePower(unit)
    self:UpdateTarget(f, unit)
end

-- The game's own aura frame of a plate (UnitFrame.AurasFrame: buffs, debuffs, crowd control): the game fills it, in combat and in
-- instances too, where addon code cannot read auras. We only move it onto our plate (what other nameplate addons do) and put it back.
local aurasOwner = setmetatable({}, { __mode = "k" })   -- game's AurasFrame -> our plate while we hold it

local function placeAuras(f, db)
    local af = f.taken
    if not af then return end
    pcall(function()
        af:ClearAllPoints()
        af:SetPoint("BOTTOM", f, "TOP", 0, db.showName and 16 or 2)
    end)
end

local function takeAuras(np, f, db)
    local uf = np.UnitFrame
    local af = uf and uf.AurasFrame
    if not af then return false end
    local ok = pcall(function()
        af:SetParent(f)
        aurasOwner[af] = f
        f.taken = af
        f.takenFrom = uf
    end)
    if not ok then f.taken = nil; return false end
    placeAuras(f, db)
    return true
end

local function releaseAuras(f)
    local af, uf = f.taken, f.takenFrom
    if not af then return end
    f.taken, f.takenFrom = nil, nil
    aurasOwner[af] = nil
    pcall(function()
        af:SetParent(uf) -- no call into the game's own update code from here: it would run under our taint (the game re-anchors the piece itself when the plate is reused)
        af:ClearAllPoints()
        af:SetPoint("TOP", uf, "BOTTOM", 0, 0)
    end)
end

local function attach(unit)
    local np = nameplate(unit)
    if not np then return end
    local uf = np.UnitFrame
    local db = N.db
    local kind = N.Classify(unit)
    if not N.Wants(db, kind) then
        if uf then setArt(np, false) end
        local f = frames[np]
        if f then releaseAuras(f); f:Hide() end
        return
    end
    local f = frames[np]
    if not f then -- frames are pooled by the game: building is a one-off per plate, timed apart so /tw prof tells it from a plain attach
        if CW.Modules.prof then CW.Modules.Time("Nameplates build", function() f = build(np) end) else f = build(np) end
    end
    frames[np] = f
    f.np = np
    byUnit[unit] = f
    f.unit, f.kind = unit, kind
    N.Style(f, db)
    f.cast:Hide()
    f:Show()
    if uf then
        if db.hideBlizzard then hookArt(uf) end
        setArt(np, db.hideBlizzard)
    end
    releaseAuras(f)
    if db.nativeAuras and not f.debuffC then takeAuras(np, f, db) end -- our own styled AuraContainers first; the game's raw aura frame only as a fallback
    N:Update(unit)
    N:UpdateAuras(unit, true)
    N:UpdateCast(unit)
end

local function detach(unit)
    local f = byUnit[unit]
    byUnit[unit] = nil
    if f then releaseAuras(f); f:Hide() end
end

function N:Refresh()
    for _, f in pairs(frames) do releaseAuras(f); f:Hide() end
    for unit in pairs(byUnit) do byUnit[unit] = nil end
    if not C_NamePlate or not C_NamePlate.GetNamePlates then return end
    for _, np in ipairs(C_NamePlate.GetNamePlates() or {}) do
        local unit = np.namePlateUnitToken or (np.UnitFrame and np.UnitFrame.unit)
        if unit then attach(unit) end
    end
end

function N:OnInit()
    local db = self.db
    if db.showFriendly ~= nil then -- before the unit kinds: "friendly plates" meant allied players and NPCs
        db.showAllies, db.showNpcs, db.showFriendly = db.showFriendly and true or false, db.showFriendly and true or false, nil
    end
    if db.showText ~= nil then db.healthText = db.showText and "percent" or "none"; db.showText = nil end
end

function N:OnEnable() self:Refresh() end

function N:OnDisable()
    for np, f in pairs(frames) do
        releaseAuras(f)
        f:Hide()
        if np.UnitFrame then setArt(np, false) end
    end
    for unit in pairs(byUnit) do byUnit[unit] = nil end
end

function N:OnOption()
    if self.enabled then self:Refresh() end
    if N.preview then N.PaintPreview() end
end

-- the game re-anchors its aura frame on its own updates: put it back every half second (a timer, not a hook on the game's code)
N:Every(0.5, function(self)
    for _, f in pairs(frames) do if f.taken and f:IsShown() then placeAuras(f, self.db) end end
end)

-- UnitHealthPercent can answer a beat after UNIT_HEALTH (the bar, fed by UnitHealth, is already right): re-read the text on a short tick
N:Every(0.1, function(self)
    if self.db.healthText == "none" then return end
    for unit, f in pairs(byUnit) do
        if f:IsShown() and UnitExists(unit) then healthText(f, self.db, unit) end
    end
end)

N:On("NAME_PLATE_UNIT_ADDED", function(_, _, unit) attach(unit) end)
N:On("NAME_PLATE_UNIT_REMOVED", function(_, _, unit) detach(unit) end)
for _, ev in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_NAME_UPDATE", "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE", "UNIT_FACTION" }) do
    N:On(ev, function(self, _, unit) if byUnit[unit] then self:Update(unit) end end)
end
for _, ev in ipairs({ "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER" }) do
    N:On(ev, function(self, _, unit) if byUnit[unit] then self:UpdatePower(unit) end end)
end
N:On("PLAYER_TARGET_CHANGED", function(self) for unit, f in pairs(byUnit) do self:UpdateTarget(f, unit) end end)
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED" }) do
    N:On(ev, function(self) objectives = nil; for unit in pairs(byUnit) do self:Update(unit) end end)
end
N:On("RAID_TARGET_UPDATE", function(self) for unit in pairs(byUnit) do self:Update(unit) end end)
N:On("UNIT_AURA", function(self, _, unit) if byUnit[unit] then self:UpdateAuras(unit) end end)
for _, ev in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE" }) do
    N:On(ev, function(self, _, unit) if byUnit[unit] then self:UpdateCast(unit) end end)
end

----------------------------------------------------------------------
-- Settings > Editor: a simulated plate that follows every option, with the kind of unit, class, threat and health to try
----------------------------------------------------------------------
local sample = { tapped = false, resource = true, quest = 1, kind = 1, class = 8, threat = 0, health = 65, target = false, cast = true }
local HEALTHS = { 100, 65, 25 }
local KIND_LABEL = { enemy = L["Enemy"], ally = L["Ally"], pet = L["Pet"], npc = L["NPC"] }
local THREAT_LABEL = { [0] = L["No threat"], L["Threat rising"], L["Losing control"], L["Threat on you"] }

--- Draw the simulated plate `f` for the sample `s` (plain numbers: nothing secret here) with options `db`.
function N.PaintSample(f, db, s)
    local kind = N.KINDS[s.kind]
    local token = N.CLASSES[s.class]
    N.Style(f, db)
    f.health:SetMinMaxValues(0, 100); f.health:SetValue(s.health)
    local threat = s.threat > 0 and db.threatColor and s.threat or nil
    local r, g, b = N.BarColor(db, kind == "ally" and token or nil, threat, s.tapped and kind == "enemy")
    if not r then r, g, b = Theme.Color(REACTION_KEY[kind]) end
    f.health:SetStatusBarColor(r, g, b)
    healthText(f, db, nil, s.health, tostring(math.floor(s.health * 1500)))
    Theme.SetName(f.name, kind == "ally" and (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token) or KIND_LABEL[kind])
    f.level:SetText("60")
    f.level:SetTextColor(Theme.Color("sand"))
    f.absorb:SetMinMaxValues(0, 100); f.absorb:SetValue(12)
    f.elite:SetShown(db.showClass and kind == "enemy" and true or false)
    if db.showClass and kind == "enemy" then
        if not pcall(f.elite.SetAtlas, f.elite, "nameplates-icon-elite-gold") then f.elite:SetColorTexture(Theme.Color("goldBright")) end
    end
    showQuest(f, db, kind == "enemy" and ({ "kill", "loot" })[s.quest] or nil)
    N.ShowPower(f, db, db.powerVisible == "always" or s.resource)
    f.power:SetMinMaxValues(0, 100); f.power:SetValue(70)
    local cc = db.powerCustomColor
    if db.powerColor == "custom" and cc then f.power:SetStatusBarColor(cc[1], cc[2], cc[3]) else f.power:SetStatusBarColor(0.3, 0.5, 0.9) end
    powerText(f, db, nil, 70, "1050")
    setBorder(f, db, s.target, threat)
    f.cast:SetShown(db.showCast and s.cast and true or false)
    f.cast:SetMinMaxValues(0, 100); f.cast:SetValue(55)
    f.castText:SetText(L["Sample spell"])
    f.castIcon:SetShown(db.castIcon and true or false)
    f.castIcon:SetTexture(136197)
    local y1, y2 = rowOffsets(db)
    local size = db.auraSize
    local function row(icons, n, show, y, tex)
        for i, a in ipairs(icons) do
            if show and i <= n then
                a:SetSize(size, size); a:ClearAllPoints()
                a:SetPoint("BOTTOMLEFT", f, "TOPLEFT", (db.auraX or 0) + (i - 1) * (size + (db.auraGap or 2)), y)
                a.tex:SetTexture(tex)
                a.cd:SetCooldown((GetTime and GetTime() or 0) - 2, 12 + i * 4)
                a:Show()
            else
                a:Hide()
            end
        end
    end
    row(f.auras, math.min(3, db.auraCount or 3), db.showAuras and kind == "enemy", y1, 136207)
    row(f.cc, 1, db.showCC and kind == "enemy", y2, 136071)
    for i, a in ipairs(f.buffs) do
        if i == 1 and db.showDispel and kind == "enemy" then
            a:SetSize(size, size); a:ClearAllPoints(); a:SetPoint("LEFT", f, "RIGHT", 3, 0)
            a.tex:SetTexture(135932); a:Show()
        else
            a:Hide()
        end
    end
end

function N.PaintPreview()
    local p = N.preview
    if p and p.plate then N.PaintSample(p.plate, N.db, sample) end
end

--- The editor block of the settings page (called by Settings, above the options).
function N.BuildEditor(B, m)
    B:block(196, function(rw)
        local panel = CreateFrame("Frame", nil, rw, "BackdropTemplate")
        panel:SetPoint("TOPLEFT", 0, 0); panel:SetPoint("TOPRIGHT", 0, 0)
        panel:SetHeight(190)
        Theme.ApplyBackdrop(panel, "bgRow", "border")
        local holder = CreateFrame("Frame", nil, panel)
        holder:SetSize(160, 80)
        holder:SetPoint("CENTER", 0, -14)
        holder:SetScale(1.5)
        local plate = build(holder, true)
        plate:SetPoint("CENTER")
        N.preview = { panel = panel, plate = plate }
        -- the sample settings (unit, class, threat...) live in a modal opened by the cog in the corner of the preview
        local host = (CW.Settings.pin and CW.Settings.pin:GetParent()) or UIParent
        local dim = CreateFrame("Button", nil, host)
        dim:SetAllPoints(host)
        dim:SetFrameStrata("FULLSCREEN_DIALOG") -- above the window (DIALOG) and every frame of the pinned preview
        dim:EnableMouse(true)
        dim.bg = dim:CreateTexture(nil, "BACKGROUND")
        dim.bg:SetAllPoints()
        dim.bg:SetTexture(Theme.WHITE)
        dim.bg:SetVertexColor(0, 0, 0, 0.55)
        dim:SetScript("OnClick", function() dim:Hide() end)
        dim:Hide()
        local mp = CreateFrame("Frame", nil, dim, "BackdropTemplate")
        mp:SetSize(500, 150)
        mp:SetPoint("CENTER")
        mp:SetFrameStrata("FULLSCREEN_DIALOG")
        mp:SetFrameLevel(dim:GetFrameLevel() + 2)
        mp:EnableMouse(true)
        Theme.Surface(mp, "bg", "gold")
        local title = Theme.CreateFontString(mp, 14, "goldBright")
        title:SetPoint("TOPLEFT", 16, -14)
        title:SetText(L["Preview options"])
        local close = Theme.CreateButton(mp, 24, 24, "")
        close:SetPoint("TOPRIGHT", -10, -10)
        Theme.CreateIcon(close, "cross", 12, "text"):SetPoint("CENTER")
        close:SetScript("OnClick", function() dim:Hide() end)
        local cog = Theme.CreateButton(panel, 24, 24, "")
        cog:HookScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(L["Preview options"]); GameTooltip:Show() end)
        cog:HookScript("OnLeave", function() GameTooltip:Hide() end)
        cog:SetPoint("TOPRIGHT", -6, -6)
        Theme.CreateIcon(cog, "gear", 14, "text"):SetPoint("CENTER")
        cog:SetScript("OnClick", function() dim:SetShown(not dim:IsShown()) end)
        panel:HookScript("OnHide", function() dim:Hide() end)
        local function cycle(label, x, y, w, get, step)
            local b = Theme.CreateButton(mp, w, 24, "")
            b:SetPoint("TOPLEFT", x, y)
            b.refresh = function() b.text:SetText(label .. ": " .. get()) end
            b:SetScript("OnClick", function() step(); b.refresh(); N.PaintPreview() end)
            b.refresh()
            return b
        end
        local btns = {}
        local w = 138
        btns[1] = cycle(L["Unit"], 16, -48, w, function() return KIND_LABEL[N.KINDS[sample.kind]] end, function() sample.kind = sample.kind % #N.KINDS + 1 end)
        btns[2] = cycle(L["Class"], 16 + w + 6, -48, w + 20, function()
            local t = N.CLASSES[sample.class]
            return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[t] or t
        end, function() sample.class = sample.class % #N.CLASSES + 1 end)
        btns[3] = cycle(L["Threat"], 16 + 2 * w + 32, -48, w + 20, function() return THREAT_LABEL[sample.threat] end, function() sample.threat = (sample.threat + 1) % 4 end)
        btns[4] = cycle(L["Health"], 16, -78, w, function() return sample.health .. "%" end, function()
            for i, h in ipairs(HEALTHS) do if h == sample.health then sample.health = HEALTHS[i % #HEALTHS + 1] break end end
        end)
        btns[5] = cycle(L["Target"], 16 + w + 6, -78, w + 20, function() return sample.target and L["Yes"] or L["No"] end, function() sample.target = not sample.target end)
        btns[6] = cycle(L["Cast"], 16 + 2 * w + 32, -78, w + 20, function() return sample.cast and L["Yes"] or L["No"] end, function() sample.cast = not sample.cast end)
        local qlabel = { [0] = L["None"], L["Kill"], L["Loot"] }
        btns[7] = cycle(L["Quest"], 16, -108, w, function() return qlabel[sample.quest] end, function() sample.quest = (sample.quest + 1) % 3 end)
        btns[8] = cycle(L["Resource"], 16 + w + 6, -108, w + 20, function() return sample.resource and L["Yes"] or L["No"] end, function() sample.resource = not sample.resource end)
        btns[9] = cycle(L["Tapped"], 16 + 2 * w + 32, -108, w + 20, function() return sample.tapped and L["Yes"] or L["No"] end, function() sample.tapped = not sample.tapped end)
        N.preview.buttons = btns
        N.PaintPreview()
    end)
end
N.def.extra = N.BuildEditor
N.settingsRefresh = { function() N.PaintPreview() end }

----------------------------------------------------------------------
-- /tw plates: what the game's own nameplate is made of (to reuse its pieces the way other nameplate addons do)
----------------------------------------------------------------------
local function describe(o)
    if type(o) ~= "table" then return type(o) end
    local ok, t = pcall(function() return o.GetObjectType and o:GetObjectType() or "table" end)
    return ok and t or "table (restricted)"
end

--- Field names of a frame table, sorted, with the type of each: shows where the aura frame, cast bar and health bar live.
local function keys(t, limit)
    local names = {}
    pcall(function() for k, v in pairs(t) do if type(k) == "string" then names[#names + 1] = k .. "=" .. describe(v) end end end)
    table.sort(names)
    local out = {}
    for i = 1, math.min(#names, limit) do out[i] = names[i] end
    return table.concat(out, ", ") .. (#names > limit and (" ... +" .. (#names - limit)) or "")
end

function N:Probe(say)
    say("C_NamePlate: " .. type(C_NamePlate) .. ", GetNamePlateForUnit: " .. type(C_NamePlate and C_NamePlate.GetNamePlateForUnit)
        .. ", C_NamePlateManager: " .. type(C_NamePlateManager) .. ", SetNamePlateSimplified: " .. type(C_NamePlateManager and C_NamePlateManager.SetNamePlateSimplified))
    local np, unit
    for _, u in ipairs({ "target", "nameplate1", "nameplate2" }) do
        local ok, p = pcall(C_NamePlate.GetNamePlateForUnit, u)
        if ok and p then np, unit = p, u break end
    end
    if not np then say(L["No nameplate found: target an enemy whose nameplate is on screen, then repeat the command."]) return end
    say(format("plate of %s: %s, UnitFrame: %s", unit, describe(np), describe(np.UnitFrame)))
    local uf = np.UnitFrame
    if type(uf) ~= "table" then return end
    say("UnitFrame fields: " .. keys(uf, 45))
    for _, name in ipairs({ "AurasFrame", "castBar", "healthBar", "HitTestFrame", "WidgetContainer", "name" }) do
        local o = uf[name]
        local extra = ""
        if name == "castBar" and type(o) == "table" then
            local ok, bt = pcall(function() return tostring(o.barType) end)
            extra = ", barType=" .. (ok and bt or "?")
        end
        if name == "AurasFrame" and type(o) == "table" then
            local ok, n = pcall(function() return o:GetNumChildren() end)
            local ok2, par = pcall(function() return o:GetParent() == uf and "UnitFrame" or "other" end)
            extra = format(", children=%s, parent=%s, fields: %s", ok and tostring(n) or "?", ok2 and par or "?", keys(o, 14))
        end
        say(format("  %s: %s%s", name, describe(o), extra))
    end
    -- power: why "only with a resource" may not hide the bar (is the maximum readable, is it secret, what is it)
    local ok, mx = pcall(UnitPowerMax, unit)
    local ok2, cmp = pcall(function() return UnitPowerMax(unit) > 0 end)
    local ok3, ptype, ptoken = pcall(UnitPowerType, unit)
    say(format("  power: UnitPowerMax ok=%s secret=%s compare ok=%s result=%s, type=%s/%s, bar shown=%s", tostring(ok),
        tostring(issecretvalue and issecretvalue(mx)), tostring(ok2), tostring(cmp), tostring(ok3 and ptype), tostring(ok3 and ptoken),
        tostring(frames[np] and frames[np].power:IsShown())))
    say(format("  in combat: %s", tostring(InCombatLockdown and InCombatLockdown())))
    local f = frames[np] -- byUnit is keyed by nameplateN, not "target"
    for _, k in ipairs({ "debuffC", "buffC", "ccC" }) do
        local c = f and f[k]
        if not c then say(format("  our %s: none (%s)", k, tostring(CW.AuraGroupError))) else
            local ok, info = pcall(function()
                local w, h = c:GetSize()
                local n = c:GetAuraGroupFrameCount("g")
                return format("shown=%s visible=%s size=%sx%s frames=%s alpha=%s", tostring(c:IsShown()), tostring(c:IsVisible()), w, h, tostring(n), tostring(c:GetEffectiveAlpha()))
            end)
            say(format("  our %s: %s", k, ok and info or ("error " .. tostring(info):sub(1, 100))))
        end
    end
    say(format("  plate taken=%s, nativeAuras=%s", tostring(f and f.taken ~= nil), tostring(self.db.nativeAuras)))
end

CW.Modules.RegisterCommand(N, "plates", function(self, _, _, say) self:Probe(say) end)
