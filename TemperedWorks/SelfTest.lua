local ADDON_NAME, CW = ...
local L = CW.L

-- /tw selftest: checks the addon against the real client and prints a report meant to be copied and pasted as is.
-- Sections are registered with SelfTest.Register(name, function(add) ... end), add(status, text), status = OK | WARN | FAIL.
-- Report text is English on purpose (it is read by the developer, not the player).
local SelfTest = {}
CW.SelfTest = SelfTest

local pcall, type, pairs, ipairs, tostring, format, table = pcall, type, pairs, ipairs, tostring, string.format, table
local sections = {}

function SelfTest.Register(name, fn) sections[#sections + 1] = { name = name, fn = fn } end

local function addonVersion(name)
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local ok, v = pcall(get, name, "Version")
    return ok and v or nil
end

local function loaded(name)
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    local ok, v = pcall(fn, name)
    return ok and v and true or false
end

--- Does "Name" (a global) or "C_Foo.Bar" (a member of a global table) exist in this client?
local function resolve(name)
    local head, field = name:match("^([^.]+)%.(.+)$")
    if not head then return _G[name] ~= nil end
    local t = _G[head]
    return type(t) == "table" and t[field] ~= nil
end
SelfTest.Resolve = resolve

----------------------------------------------------------------------
-- Sections
----------------------------------------------------------------------
SelfTest.Register("Environment", function(add)
    local db = CW.db or {}
    add("OK", format("addon %s, database version %s (latest %s), theme %s, sliced art %s, locale %s", addonVersion(ADDON_NAME) or "?",
        tostring(db.dbVersion), tostring(CW.Migrations.LATEST), tostring(db.theme), tostring(CW.Theme.CanSlice()), tostring(CW.locale)))
    if db.dbVersion ~= CW.Migrations.LATEST then add("FAIL", "database is not at the latest version: a migration step failed") end
    local names, n = {}, (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
    local info = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
    for i = 1, n do
        local ok, name = pcall(info, i)
        if ok and name and loaded(name) then names[#names + 1] = name end
    end
    table.sort(names)
    add("OK", format("%d addons loaded: %s", #names, table.concat(names, ", ")))
end)

SelfTest.Register("API", function(add)
    local missing, present, list = {}, 0, CW.ApiList or {}
    SelfTest.apiLines = {}
    for _, name in ipairs(list) do
        local ok = resolve(name)
        if ok then present = present + 1 else missing[#missing + 1] = name end
        SelfTest.apiLines[#SelfTest.apiLines + 1] = "api:" .. (ok and "+" or "-") .. name
    end
    add(#list > 0 and "OK" or "FAIL", format("%d of %d referenced game APIs exist in this client", present, #list))
    if #missing > 0 then
        -- missing is normal for optional integrations (other addons' globals): the developer decides from the list
        add("WARN", "absent: " .. table.concat(missing, ", "))
    end
end)

SelfTest.Register("Modules", function(add)
    local disabled = (CW.db and CW.db.autoDisabled) or {}
    for _, mod in ipairs(CW.Modules.List()) do
        local errs = 0
        for _, e in ipairs(CW.Errors.List()) do if e.mod == mod.name then errs = errs + e.n end end
        local status, text = "OK", format("%s: %s", mod.name, mod.enabled and "enabled" or "off")
        if not mod.db then status, text = "FAIL", mod.name .. ": not initialised (no settings table)" end
        if disabled[mod.name] then status, text = "WARN", format("%s: switched off by safe mode (%s)", mod.name, disabled[mod.name].msg or "?") end
        if errs > 0 then status = status == "OK" and "WARN" or status; text = text .. format(", %d error(s) this session", errs) end
        add(status, text)
    end
    local views = { "MainFrame", "HubView", "ProfessionView", "RouteView", "GatherView", "GearView", "GuideView", "AdminView",
        "Settings", "Minimap", "HUD", "Toast", "ReportView" }
    local bad = {}
    for _, v in ipairs(views) do if type(CW[v]) ~= "table" then bad[#bad + 1] = v end end
    add(#bad == 0 and "OK" or "FAIL", #bad == 0 and (#views .. " views and services present") or ("missing: " .. table.concat(bad, ", ")))
end)

SelfTest.Register("Data", function(add)
    local lines, recipes, broken = 0, 0, 0
    for _, rs in pairs(CW.RecipeData or {}) do
        lines = lines + 1
        for _, r in pairs(rs) do
            recipes = recipes + 1
            if type(r.low) ~= "number" or type(r.high) ~= "number" or r.low > r.high then broken = broken + 1 end
        end
    end
    add((recipes > 0 and broken == 0) and "OK" or "FAIL", format("recipes: %d across %d professions, %d malformed (output item is optional: enchants have none)", recipes, lines, broken))
    local hops = 0
    for _, v in pairs(CW.FlightRoutes or {}) do if type(v) == "number" and v > 0 then hops = hops + 1 end end
    add(hops > 0 and "OK" or "FAIL", format("flight hops: %d", hops))
    local spells, bad = 0, 0
    for _, group in pairs(CW.ProfessionSpells or {}) do
        for _, s in ipairs(group) do
            spells = spells + 1
            if type(s.ranks) ~= "table" or #s.ranks == 0 then bad = bad + 1 end
        end
    end
    add(bad == 0 and spells > 0 and "OK" or "FAIL", format("profession spells: %d, %d without ranks", spells, bad))
    add(type(CW.Gathering) == "table" and "OK" or "FAIL", "gathering guide " .. (type(CW.Gathering) == "table" and "present" or "missing"))
    local seed = CW.RecipeSourcesSeed
    add(type(seed) == "table" and "OK" or "FAIL", "recipe sources seed " .. (type(seed) == "table" and "present" or "missing"))
end)

SelfTest.Register("Integrations", function(add)
    local function line(label, isLoaded, extra)
        add("OK", format("%s: %s%s", label, isLoaded and "found" or "not installed", isLoaded and extra and (" (" .. extra .. ")") or ""))
    end
    line("Pawn", type(_G.PawnGetItemData) == "function", addonVersion("Pawn"))
    line("Auctionator", type(_G.Auctionator) == "table" and type(Auctionator.API) == "table", addonVersion("Auctionator"))
    line("Questie", loaded("Questie") or type(_G.Questie) == "table" or type(_G.QuestieLoader) == "table", addonVersion("Questie"))
    line("Details", type(_G.Details) == "table", addonVersion("Details"))
    line("DungeonJournal", loaded("NaowhForever_DungeonJournal") or loaded("DungeonJournal") or type(_G.ForeverDungeonJournal_NS) == "table")
    if loaded("NaowhForever_Professions") then add("WARN", "NaowhForever_Professions is loaded: it covers the profession window like TemperedWorks does") end
end)

-- Other addons that do the job of one of our modules: addon folder -> the modules it overlaps. Both active = the two fight over the same frames.
local OVERLAPS = {
    Bagnon = { "Bags" }, ArkInventory = { "Bags" }, AdiBags = { "Bags" }, Baganator = { "Bags" },
    Bartender4 = { "Skin" }, Dominos = { "Skin" },
    ElvUI = { "Skin", "UnitFrames", "Nameplates", "Bags", "Chat", "Tooltip", "Minimap", "InfoBar" }, Tukui = { "Skin", "UnitFrames", "Nameplates", "Bags", "Chat", "Tooltip", "Minimap" },
    Plater = { "Nameplates" }, Kui_Nameplates = { "Nameplates" }, TidyPlates_ThreatPlates = { "Nameplates" },
    ShadowedUnitFrames = { "UnitFrames", "RaidFrames" }, ZPerl = { "UnitFrames", "RaidFrames" }, Pitbull4 = { "UnitFrames" },
    Grid2 = { "RaidFrames" }, HealBot = { "RaidFrames" }, VuhDo = { "RaidFrames" },
    Details = { "Meter" }, Skada = { "Meter" }, Recount = { "Meter" },
    Prat_3 = { "Chat" }, ["Prat-3.0"] = { "Chat" }, Chatter = { "Chat" },
    TipTac = { "Tooltip" }, XLoot = { "Loot" }, ChocolateBar = { "InfoBar" }, TitanClassic = { "InfoBar" }, Titan = { "InfoBar" },
}

--- Pure: { { addon, module } } for each overlapping addon that `isLoaded(addon)` while our module `isEnabled(module)`; stable order.
function SelfTest.Duplicates(isLoaded, isEnabled)
    local names, out = {}, {}
    for addon in pairs(OVERLAPS) do names[#names + 1] = addon end
    table.sort(names)
    for _, addon in ipairs(names) do
        if isLoaded(addon) then
            for _, mod in ipairs(OVERLAPS[addon]) do if isEnabled(mod) then out[#out + 1] = { addon = addon, module = mod } end end
        end
    end
    return out
end

local function duplicates()
    return SelfTest.Duplicates(loaded, function(m) local mod = CW.Modules.Get(m); return mod and mod.enabled end)
end

SelfTest.Register("Duplicates", function(add)
    local d = duplicates()
    if #d == 0 then add("OK", "no other addon does the job of an enabled module") return end
    for _, e in ipairs(d) do
        add("WARN", format("%s is loaded and the TemperedWorks %s module is on: keep one (switch the module off in Settings > Modules, or disable %s in the game's AddOns list)", e.addon, e.module, e.addon))
    end
end)

--- At login: one toast when addons overlap our modules; shown again only when the set changes.
function SelfTest.WarnDuplicates()
    local d = duplicates()
    local key = {}
    for _, e in ipairs(d) do key[#key + 1] = e.addon .. ">" .. e.module end
    key = table.concat(key, ",")
    if CW.db.dupesSeen == key then return end
    CW.db.dupesSeen = key
    if #d == 0 then return end
    local addons, seen = {}, {}
    for _, e in ipairs(d) do if not seen[e.addon] then seen[e.addon] = true; addons[#addons + 1] = e.addon end end
    CW.Toast.Show({ key = "dupes", title = L["Addons doing the same job"], duration = 15,
        text = format(L["%s overlap with TemperedWorks modules. Click for details."], table.concat(addons, ", ")),
        onClick = function() SelfTest.Show() end })
end

-- Probe for presets that would carry the game's own Edit Mode layouts: which C_EditMode functions this client has, and what
-- its layouts look like (read-only: nothing is saved or changed).
SelfTest.Register("Edit Mode", function(add)
    add(type(_G.EditModeManagerFrame) == "table" and "OK" or "WARN", "EditModeManagerFrame " .. (type(_G.EditModeManagerFrame) == "table" and "present" or "absent"))
    if type(_G.C_EditMode) ~= "table" then
        add("WARN", "C_EditMode is absent: the game's layouts cannot be read by an addon here")
        return
    end
    local have, miss = {}, {}
    for _, fn in ipairs({ "GetLayouts", "SaveLayouts", "ConvertLayoutInfoToString", "ConvertStringToLayoutInfo", "SetActiveLayout",
        "OnLayoutAdded", "OnLayoutDeleted", "GetAccountSettings", "IsValidLayoutName" }) do
        if type(C_EditMode[fn]) == "function" then have[#have + 1] = fn else miss[#miss + 1] = fn end
    end
    add("OK", "C_EditMode functions: " .. table.concat(have, ", "))
    if #miss > 0 then add("WARN", "C_EditMode missing: " .. table.concat(miss, ", ")) end
    local pend, res = CW.db and CW.db.layoutPending, CW.db and CW.db.layoutResult
    if pend then add("WARN", format("a preset layout is waiting: %s (/tw layout)", tostring(pend.name))) end
    if res then add(res.ok and "OK" or "WARN", "last preset layout: " .. (res.ok and ("saved as " .. tostring(res.name)) or ("failed: " .. tostring(res.why)))) end
    if type(C_EditMode.GetLayouts) ~= "function" then return end
    local ok, info = pcall(C_EditMode.GetLayouts)
    if not ok or type(info) ~= "table" then add("WARN", "GetLayouts failed: " .. tostring(info)) return end
    local layouts = info.layouts or {}
    add("OK", format("%d layout(s) beyond the presets, active layout index %s", #layouts, tostring(info.activeLayout)))
    for i, l in ipairs(layouts) do
        add("OK", format("layout %d: %s (type %s, %d system(s))", i, tostring(l.layoutName), tostring(l.layoutType), type(l.systems) == "table" and #l.systems or 0))
    end
    local first = layouts[1]
    if first and type(C_EditMode.ConvertLayoutInfoToString) == "function" then
        local ok2, str = pcall(C_EditMode.ConvertLayoutInfoToString, first)
        add(ok2 and type(str) == "string" and "OK" or "WARN", ok2 and format("export string of layout 1: %d characters", #tostring(str)) or ("export failed: " .. tostring(str)))
    end
end)

-- Probe for custom unit frames (player, target, group): which Blizzard frames exist, whether secure templates and state drivers can be
-- created, which unit APIs and frame methods this client has, and (see CombatSample) how health and aura values behave in combat.
-- Read-only apart from a few throw-away probe frames, made once per session and left hidden.
local UNIT_APIS = { "UnitHealth", "UnitHealthMax", "UnitHealthPercent", "UnitPower", "UnitPowerMax", "UnitPowerPercent", "UnitPowerType",
    "UnitGetIncomingHeals", "UnitGetTotalAbsorbs", "UnitGetTotalHealAbsorbs", "UnitIsTapDenied", "UnitThreatSituation", "UnitClassification",
    "UnitInRange", "UnitPhaseReason", "UnitGroupRolesAssigned", "GetRaidTargetIndex", "SetRaidTargetIconTexture", "SetPortraitTexture",
    "UnitGUID", "UnitIsGroupAssistant", "UnitHasIncomingResurrection", "UnitCastingInfo", "UnitChannelInfo", "UnitCastingDuration",
    "UnitChannelDuration", "UnitAura", "RegisterUnitWatch", "UnregisterUnitWatch", "RegisterStateDriver", "UnregisterStateDriver",
    "RegisterAttributeDriver", "issecretvalue", "issecrettable", "canaccessvalue", "C_UnitAuras.GetAuraDataByIndex", "C_UnitAuras.GetAuraDataBySlot",
    "C_UnitAuras.GetAuraSlots", "C_UnitAuras.GetUnitAuraBySpellID", "C_UnitAuras.GetAuraDataByAuraInstanceID", "C_UnitAuras.GetAuraDuration",
    "C_UnitAuras.GetAuraApplicationDisplayCount", "C_UnitAuras.GetAuraDispelTypeColor",
    "C_CurveUtil.CreateCurve", "C_CurveUtil.CreateColorCurve", "C_CurveUtil.EvaluateColorFromBoolean", "C_DurationUtil.CreateDuration",
    "CreateUnitHealPredictionCalculator", "C_StringUtil.TruncateWhenZero", "AbbreviateNumbers", "AbbreviateLargeNumbers", "BreakUpLargeNumbers" }

local BLIZZ_FRAMES = { "PlayerFrame", "TargetFrame", "FocusFrame", "PetFrame", "TargetFrameToT", "PartyFrame", "CompactPartyFrame",
    "CompactRaidFrameContainer", "CompactRaidFrameManager", "BossTargetFrameContainer", "PlayerCastingBarFrame", "TargetFrameSpellBar", "BuffFrame", "DebuffFrame" }

local probeFrames = {}
local function probeFrame(key, frameType, template)
    if probeFrames[key] == nil then
        local ok, fr = pcall(CreateFrame, frameType, nil, UIParent, template)
        probeFrames[key] = ok and fr or false
        if ok and fr then pcall(fr.Hide, fr) end
    end
    return probeFrames[key]
end

local function methods(add, label, fr, list)
    local have, miss = {}, {}
    for _, m in ipairs(list) do if type(fr[m]) == "function" then have[#have + 1] = m else miss[#miss + 1] = m end end
    add("OK", label .. " methods: " .. table.concat(have, ", "))
    if #miss > 0 then add("WARN", label .. " missing: " .. table.concat(miss, ", ")) end
end

--- What can be done with the player's (possibly secret) health: lines for the selftest and for the combat sample.
local function valueProbes(unit, out)
    local sec = _G.issecretvalue
    local function secret(v) return sec and tostring(sec(v)) or "n/a" end
    local function try(label, fn)
        local ok, a = pcall(fn)
        local text
        if sec and sec(a) then text = "ok, the result is a secret value"
        elseif ok then text = tostring(a)
        else text = "error " .. tostring(a) end
        if sec and sec(text) then text = "ok, the result is a secret value" end
        out[#out + 1] = format("%s: %s", label, text)
    end
    local okH, hp = pcall(UnitHealth, unit)
    out[#out + 1] = format("UnitHealth(%s) secret=%s", unit, okH and secret(hp) or "failed")
    if not okH then return end
    try("hp + 1", function() return hp + 1 end)
    try("hp > 0", function() return hp > 0 end)
    try("format %d", function() return format("%d", hp) end)
    try("StatusBar:SetMinMaxValues + SetValue", function()
        local b = CreateFrame("StatusBar"); b:SetMinMaxValues(0, UnitHealthMax(unit)); b:SetValue(hp); return "ok"
    end)
    try("FontString:SetText(hp)", function()
        local fs = UIParent:CreateFontString(); fs:SetFont(STANDARD_TEXT_FONT, 12, ""); fs:SetText(hp); return "ok, shows " .. tostring(fs:GetText())
    end)
    try("FontString:SetFormattedText('%d', hp)", function()
        local fs = UIParent:CreateFontString(); fs:SetFont(STANDARD_TEXT_FONT, 12, ""); fs:SetFormattedText("%d", hp); return "ok"
    end)
    if type(AbbreviateNumbers) == "function" then
        try("AbbreviateNumbers(hp)", function() local r = AbbreviateNumbers(hp); return type(r) .. " secret=" .. secret(r) end)
    end
    if type(BreakUpLargeNumbers) == "function" then
        try("BreakUpLargeNumbers(hp)", function() local r = BreakUpLargeNumbers(hp); return type(r) .. " secret=" .. secret(r) end)
    end
    if type(UnitHealthPercent) == "function" then
        try("UnitHealthPercent(unit, false, ScaleTo100) secret", function()
            local curve = CurveConstants and CurveConstants.ScaleTo100
            return secret(UnitHealthPercent(unit, false, curve))
        end)
    end
    try("UnitHealthMax secret", function() return secret(UnitHealthMax(unit)) end)
    try("UnitPower secret", function() return secret(UnitPower(unit)) end)
end

-- Which identity and state fields of a unit are secret values (name, class, level, reaction, cast, threat...).
local FIELD_APIS = { "UnitName", "UnitClass", "UnitLevel", "UnitPowerType", "UnitIsDead", "UnitReaction", "UnitIsPlayer", "UnitGUID",
    "UnitClassification", "UnitIsTapDenied", "UnitThreatSituation", "UnitCastingInfo", "UnitChannelInfo", "UnitGetTotalAbsorbs",
    "UnitGetIncomingHeals", "UnitIsConnected" }
local function fieldProbes(unit, out)
    local sec = _G.issecretvalue
    for _, name in ipairs(FIELD_APIS) do
        local fn = _G[name]
        if type(fn) == "function" then
            local ok, a = pcall(fn, unit, unit == "target" and "player" or "player") -- UnitReaction wants a second unit
            if not ok then ok, a = pcall(fn, unit) end
            local what = not ok and ("error " .. tostring(a)) or (a == nil and "nil (nothing)") or ("secret=" .. tostring(sec and sec(a) or false))
            out[#out + 1] = format("%s(%s): %s", name, unit, what)
        end
    end
end

SelfTest.Register("Unit frames", function(add)
    local combat = InCombatLockdown and InCombatLockdown()
    if combat then add("WARN", "in combat: the secure-template probes are skipped") end
    -- Blizzard's own frames (what custom ones would replace or hide)
    local lines = {}
    for _, n in ipairs(BLIZZ_FRAMES) do
        local fr = _G[n]
        if type(fr) == "table" then
            local okP, prot = pcall(fr.IsProtected, fr)
            local okG, par = pcall(fr.GetParent, fr)
            local okS, shown = pcall(fr.IsShown, fr)
            lines[#lines + 1] = format("%s (protected %s, parent %s, shown %s, alpha %s)", n, okP and tostring(prot) or "?",
                okG and tostring(par and par.GetName and par:GetName() or par) or "?", okS and tostring(shown) or "?", tostring(fr.GetAlpha and fr:GetAlpha()))
        else
            lines[#lines + 1] = n .. " (absent)"
        end
    end
    add("OK", "Blizzard frames: " .. table.concat(lines, ", "))
    -- secure templates
    if not combat then
        local btn = probeFrame("unit", "Button", "SecureUnitButtonTemplate")
        if not btn then
            add("FAIL", "SecureUnitButtonTemplate cannot be created")
        else
            local ok = pcall(function()
                btn:SetAttribute("unit", "player"); btn:SetAttribute("type1", "target"); btn:SetAttribute("type2", "togglemenu")
                btn:RegisterForClicks("AnyUp")
            end)
            local u, t1, t2 = btn:GetAttribute("unit"), btn:GetAttribute("type1"), btn:GetAttribute("type2")
            add(ok and u == "player" and t1 == "target" and t2 == "togglemenu" and "OK" or "WARN",
                format("secure unit button: attributes unit=%s type1=%s type2=%s", tostring(u), tostring(t1), tostring(t2)))
            local okW = type(RegisterUnitWatch) == "function" and pcall(RegisterUnitWatch, btn)
            if okW then pcall(UnregisterUnitWatch, btn) end
            add(okW and "OK" or "WARN", "RegisterUnitWatch " .. (okW and "works" or "unavailable or failed"))
        end
        for _, tpl in ipairs({ "SecureHandlerStateTemplate", "SecureHandlerAttributeTemplate", "SecureHandlerClickTemplate", "SecureActionButtonTemplate" }) do
            local kind = (tpl:find("Click") or tpl:find("Button")) and "Button" or "Frame" -- click templates are buttons
            add(probeFrame(tpl, kind, tpl) and "OK" or "WARN", tpl .. (probeFrames[tpl] and " can be created" or " cannot be created"))
        end
        local st = probeFrame("SecureHandlerStateTemplate", "Frame", "SecureHandlerStateTemplate")
        if st and type(RegisterStateDriver) == "function" then
            local okD = pcall(RegisterStateDriver, st, "visibility", "[@target,exists] show; hide")
            local val = okD and st:GetAttribute("state-visibility")
            if okD and type(UnregisterStateDriver) == "function" then pcall(UnregisterStateDriver, st, "visibility") end
            add(okD and "OK" or "WARN", format("state driver on [@target,exists]: %s (state-visibility=%s)", okD and "accepted" or "refused", tostring(val)))
        end
    end
    -- frame methods custom frames would use
    local bar = probeFrame("bar", "StatusBar")
    if bar then
        methods(add, "StatusBar", bar, { "SetValue", "SetMinMaxValues", "SetStatusBarTexture", "SetStatusBarColor", "SetOrientation", "SetReverseFill",
            "SetFillStyle", "SetTimerDuration", "SetToTargetValue", "SetSmoothedValue" })
    end
    local cd = probeFrame("cd", "Cooldown", "CooldownFrameTemplate")
    if cd then methods(add, "Cooldown", cd, { "SetCooldown", "SetCooldownDuration", "SetCooldownFromDurationObject", "SetCooldownFromExpirationTime", "SetReverse", "SetDrawEdge", "Clear" }) end
    local fr = probeFrame("plain", "Frame")
    if fr then
        local tex = fr:CreateTexture()
        methods(add, "Frame", fr, { "SetAlphaFromBoolean", "SetAttribute", "SetClampedToScreen", "SetFrameStrata", "CreateMaskTexture" })
        if tex then methods(add, "Texture", tex, { "SetVertexColorFromBoolean", "SetColorTexture", "SetTexCoord", "SetAtlas", "AddMaskTexture" }) end
    end
    if type(GameTooltip) == "table" then
        methods(add, "GameTooltip", GameTooltip, { "SetUnitAura", "SetUnitBuffByAuraInstanceID", "SetUnitDebuffByAuraInstanceID", "SetUnitBuff", "SetUnitDebuff" })
    end
    -- unit APIs
    local have, miss = {}, {}
    for _, name in ipairs(UNIT_APIS) do
        if resolve(name) then have[#have + 1] = name else miss[#miss + 1] = name end
    end
    add("OK", format("%d of %d unit-frame APIs present", #have, #UNIT_APIS))
    if #miss > 0 then add("WARN", "absent: " .. table.concat(miss, ", ")) end
    -- how secret values behave right now (outside combat)
    local outLines = {}
    valueProbes("player", outLines)
    for _, l in ipairs(outLines) do add("OK", "out of combat: " .. l) end
    local fields = {}
    fieldProbes("player", fields)
    if UnitExists and UnitExists("target") then fieldProbes("target", fields) else fields[#fields + 1] = "(no target: select one before /tw selftest to sample its fields)" end
    for _, l in ipairs(fields) do add("OK", "fields: " .. l) end
    local c = CW.db and CW.db.probeCombat
    if c then
        add("OK", "combat sample (" .. (date and date("%Y-%m-%d %H:%M", c.t) or "?") .. "):")
        for _, l in ipairs(c.lines) do add("OK", "  " .. l) end
    else
        add("WARN", "no combat sample yet: enter combat once (a training dummy will do), wait 2 seconds, then run /tw selftest again")
    end
end)

SelfTest.Register("Errors", function(add)
    local list = CW.Errors.List()
    if #list == 0 then add("OK", "no error recorded this session") return end
    for i = #list, math.max(1, #list - 9), -1 do
        local e = list[i]
        add("FAIL", format("%s x%d: %s", e.mod or "addon", e.n, e.msg))
    end
    if #list > 10 then add("WARN", format("%d older error(s): /tw errors", #list - 10)) end
end)

----------------------------------------------------------------------
-- Combat sample: once per session, shortly after the first combat starts, record how unit values behave in combat
-- (secret or plain, arithmetic allowed, aura fields). Called by Core on PLAYER_REGEN_DISABLED.
----------------------------------------------------------------------
function SelfTest.CombatSample()
    if SelfTest.sampled or not (CW.db and InCombatLockdown) then return end
    SelfTest.sampled = true
    C_Timer.After(2, function()
        if not InCombatLockdown() then SelfTest.sampled = false return end -- the fight was over: try again at the next one
        local out = {}
        local sec = _G.issecretvalue
        local function line(fmt, ...) out[#out + 1] = format(fmt, ...) end
        local function probe(label, fn)
            local ok, a, b = pcall(fn)
            local v = a == nil and b or a
            local text = (sec and sec(v)) and "ok, the result is a secret value" or (ok and tostring(v) or ("error " .. tostring(a)))
            line("%s: %s", label, text)
        end
        local function secret(v) return sec and tostring(sec(v)) or "n/a" end
        valueProbes("player", out)
        fieldProbes("player", out)
        if UnitExists and UnitExists("target") then fieldProbes("target", out) end
        if UnitExists and UnitExists("target") then
            probe("UnitName(target) secret", function() return secret(UnitName("target")) end)
            probe("UnitHealth(target) secret", function() return secret(UnitHealth("target")) end)
            probe("UnitCanAttack secret", function() return secret(UnitCanAttack("player", "target")) end)
        else
            line("no target: target values not sampled")
        end
        local okA, aura = pcall(function() return C_UnitAuras.GetAuraDataByIndex("player", 1, "HELPFUL") end)
        if okA and type(aura) == "table" then
            for _, k in ipairs({ "name", "spellId", "duration", "expirationTime", "applications", "icon" }) do
                line("aura.%s secret=%s", k, secret(aura[k]))
            end
        else
            line("no buff on the player: aura fields not sampled")
        end
        CW.db.probeCombat = { t = time and time() or 0, lines = out }
    end)
end

----------------------------------------------------------------------
-- Report
----------------------------------------------------------------------
--- Run every section (an error inside one is a FAIL line, never a stop) and return the report text.
function SelfTest.Run()
    local out, count = {}, { OK = 0, WARN = 0, FAIL = 0 }
    local build = (GetBuildInfo and { GetBuildInfo() }) or {}
    out[#out + 1] = "== TemperedWorks selftest =="
    out[#out + 1] = format("addon %s | client %s (build %s, interface %s) | locale %s | %s", addonVersion(ADDON_NAME) or "?",
        tostring(build[1]), tostring(build[2]), tostring(build[4]), tostring(CW.locale), date and date("%Y-%m-%d %H:%M") or "")
    for _, s in ipairs(sections) do
        out[#out + 1] = ""
        out[#out + 1] = "-- " .. s.name .. " --"
        local ok, err = pcall(s.fn, function(status, text)
            if _G.issecretvalue and issecretvalue(text) then text = "(secret value)" end -- a secret cannot be put in a string
            count[status] = (count[status] or 0) + 1
            out[#out + 1] = format("[%s] %s", status, text)
        end)
        if not ok then
            count.FAIL = count.FAIL + 1
            out[#out + 1] = format("[FAIL] section crashed: %s", tostring(err))
        end
    end
    out[#out + 1] = ""
    out[#out + 1] = format("== %d OK, %d WARN, %d FAIL ==", count.OK, count.WARN, count.FAIL)
    if SelfTest.apiLines and #SelfTest.apiLines > 0 then
        out[#out + 1] = ""
        out[#out + 1] = "-- API reference (machine readable, keep when pasting) --"
        for _, l in ipairs(SelfTest.apiLines) do out[#out + 1] = l end
    end
    SelfTest.counts = count
    return table.concat(out, "\n")
end

function SelfTest.Show()
    CW.ReportView.Show(L["TemperedWorks selftest"], SelfTest.Run(), {
        { label = L["Run again"], onClick = function() SelfTest.Show() end },
    })
end
