local ADDON_NAME, CW = ...
local L = CW.L

-- ClassKit: a set of movable widgets made for your class (data: Data/ClassKits.lua). Cooldown bar, big proc icons, your
-- debuffs on the target, timers of your important buffs, a resource row (combo points, Maelstrom charges, soul shards) with
-- swing / auto shot / energy tick / five-second-rule bars, the forms and one-of auras (seal, aspect, armor), the totems, and
-- reminders (reagents, ammunition, pet). Animations from CW.Anim.
--
-- In combat the game refuses addon code the player's auras and keeps cooldowns secret, so:
--   * auras (procs, timers, target debuffs, states, aura charges) are drawn by the game's own AuraContainer: one aura slot
--     per entry, filtered on the spell ids; our code only styles the slot frames and lays them out (Forever 1.166.1, verified);
--   * cooldowns go through duration objects to the cooldown frame; "ready" is the frame's own OnCooldownDone;
--   * usable / in range tints and the reactive spells' visibility go through the game's colour curves (secret booleans).
-- Anything read directly (counts, timers) is read in pcall and only out of combat when the game allows it.
local Theme, Anim, SI, K, HUD = CW.Theme, CW.Anim, CW.SpellIcon, CW.ClassKits, CW.HUD
local format, ipairs, pairs, pcall, type, tonumber, tostring, min, max, floor = string.format, ipairs, pairs, pcall, type, tonumber, tostring, math.min, math.max, math.floor

local ANIM_CHOICES = { { "off", L["Off"] }, { "calm", L["Calm"] }, { "normal", L["Normal"] }, { "lively", L["Lively"] } }

local CK -- declared first: the settings buttons below call it
CK = CW.Modules.Register("ClassKit", {
    category = "combat",
    title = L["Class kit"],
    desc = L["Widgets made for your class: cooldowns, procs, your debuffs on the target, timers, resource, forms, totems and reminders, with clean animations."],
    icon = "star",
    default = true,
    defaults = {
        cdBar = true, procs = true, target = true, timers = true, resource = true, forms = true, totems = true, reminders = true,
        cdSize = 36, cdGap = 4, cdPerRow = 10, cdReady = true, cdTint = true, cdDesat = false,
        procSize = 50, procUrgent = true, procGhost = true,
        targetSize = 30, targetMissing = true,
        timerWidth = 180, timerHeight = 18,
        pipWidth = 200, pipHeight = 10, swingBar = true, energyBar = true, fiveSecBar = true, autoShotBar = true,
        formSize = 30, totemSize = 34, reminderSize = 30,
        anim = "normal", oocAlpha = 100,
        off = {}, custom = "",
    },
    options = {
        -- main page: which widgets
        { key = "cdBar", basic = true, group = L["Widgets"], type = "check", label = L["Cooldown bar"], hint = L["The spells of your class with a cooldown, in a row: spiral, countdown, a flash when ready."] },
        { key = "procs", basic = true, group = L["Widgets"], type = "check", label = L["Procs"], hint = L["Big icons in the middle while a proc is up (Clearcasting, Shadow Trance...), and the spells usable only after a dodge, a parry or at low health (Overpower, Riposte, Execute...)."] },
        { key = "target", basic = true, group = L["Widgets"], type = "check", label = L["Debuffs on the target"], hint = L["Your debuffs on the target, with a faint icon for the ones missing."] },
        { key = "timers", group = L["Widgets"], type = "check", label = L["Timers"], hint = L["Duration bars of your important buffs (Slice and Dice, Death Wish, Ice Barrier...)."] },
        { key = "resource", basic = true, group = L["Widgets"], type = "check", label = L["Resource"], hint = L["Combo points, charges or soul shards, and the swing, auto shot, energy tick and five-second-rule bars."] },
        { key = "forms", group = L["Widgets"], type = "check", label = L["Forms and states"], hint = L["Your forms, stances or auras, and the one-of buffs (seal, aspect, armor, shield): the active one lit, a faint icon when none."] },
        { key = "totems", group = L["Widgets"], type = "check", label = L["Totems"], hint = L["Shaman: the four totem slots with their time left."] },
        { key = "reminders", group = L["Widgets"], type = "check", label = L["Reminders"], hint = L["Reagents, ammunition, pet and its happiness: shown when low or missing, shaken when a fight starts."] },
        { key = "oocAlpha", group = L["Visibility"], type = "number", min = 0, max = 100, step = 5, label = L["Opacity out of combat"], hint = L["Opacity of the widgets out of combat when you have no enemy target (100 = always fully shown)."] },
        -- editor page
        { key = "anim", basic = true, group = L["Animations"], type = "choice", choices = ANIM_CHOICES, label = L["Animations"], hint = L["How lively the animations are. Off keeps the glows still."] },
        { key = "gallery", group = L["Animations"], type = "action", button = L["Open the gallery"], label = L["Animation gallery"], hint = L["Every animation on sample icons (also /tw anim)."], run = function() CK.ShowGallery() end },
        { key = "demo", group = L["Animations"], type = "action", button = L["Show / hide samples"], label = L["Samples in place"], hint = L["Fill every widget with sample icons to place them (also /tw class demo). Gone when a fight starts."], run = function() CK.SetDemo(not CK.demo) end },
        { key = "custom", group = L["Tracked"], type = "text", label = L["Extra spells"], hint = L["Comma-separated names or numbers added to the cooldown bar. b:name adds a buff of yours to the procs, d:name a debuff of yours to the target row. Example: Fireball, b:12536, d:Rend"] },
        -- widgets page
        { key = "cdSize", group = L["Cooldown bar"], type = "number", min = 20, max = 64, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
        { key = "cdGap", group = L["Cooldown bar"], type = "number", min = 0, max = 16, step = 1, label = L["Gap"], hint = L["Space between icons, in pixels."] },
        { key = "cdPerRow", group = L["Cooldown bar"], type = "number", min = 3, max = 24, step = 1, label = L["Icons per row"], hint = L["The bar wraps to a new row after this many icons."] },
        { key = "cdReady", group = L["Cooldown bar"], type = "check", label = L["Flash when ready"], hint = L["A flash, a swell and a ring when a cooldown ends."] },
        { key = "cdTint", group = L["Cooldown bar"], type = "check", label = L["Resource and range tint"], hint = L["Blue when you lack the resource, red when the target is out of range."] },
        { key = "cdDesat", group = L["Cooldown bar"], type = "check", label = L["Grey while recharging"], hint = L["Out of combat the icon turns grey while it recharges (in combat the game's dark sweep shows it)."] },
        { key = "procSize", group = L["Procs"], type = "number", min = 28, max = 96, step = 2, label = L["Icon size"], hint = L["Size of a proc icon, in pixels."] },
        { key = "procUrgent", group = L["Procs"], type = "check", label = L["Urgency"], hint = L["The halo turns red and quickens in the last 3 seconds of a proc with a known duration."] },
        { key = "procGhost", group = L["Procs"], type = "check", label = L["Consumed animation"], hint = L["When a proc goes, a copy of its icon shrinks and fades upwards."] },
        { key = "targetSize", group = L["Target"], type = "number", min = 18, max = 64, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
        { key = "targetMissing", group = L["Target"], type = "check", label = L["Show missing debuffs"], hint = L["A faint grey icon stays where a debuff of yours is not on the target."] },
        { key = "timerWidth", group = L["Timers"], type = "number", min = 80, max = 400, step = 10, label = L["Width"], hint = L["Width of a timer bar, in pixels."] },
        { key = "timerHeight", group = L["Timers"], type = "number", min = 10, max = 32, step = 1, label = L["Height"], hint = L["Height of a timer bar, in pixels."] },
        { key = "pipWidth", group = L["Resource"], type = "number", min = 80, max = 400, step = 10, label = L["Width"], hint = L["Width of the resource row and its bars, in pixels."] },
        { key = "pipHeight", group = L["Resource"], type = "number", min = 4, max = 24, step = 1, label = L["Height"], hint = L["Height of the points and bars, in pixels."] },
        { key = "swingBar", group = L["Resource"], type = "check", label = L["Swing timer"], hint = L["Estimated time to your next melee swing: starts with auto-attack and follows your weapon speed (the combat log is closed to addons)."] },
        { key = "autoShotBar", group = L["Resource"], type = "check", label = L["Auto Shot timer"], hint = L["Hunter: time to the next Auto Shot; the red end is the moment a cast would delay it."] },
        { key = "energyBar", group = L["Resource"], type = "check", label = L["Energy tick"], hint = L["Rogue and cat: the two-second energy tick."] },
        { key = "fiveSecBar", group = L["Resource"], type = "check", label = L["Five-second rule"], hint = L["Mana users: five seconds after a spell that cost mana, before spirit regeneration resumes."] },
        { key = "formSize", group = L["Forms and states"], type = "number", min = 18, max = 56, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
        { key = "totemSize", group = L["Totems"], type = "number", min = 20, max = 64, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
        { key = "reminderSize", group = L["Reminders"], type = "number", min = 18, max = 56, step = 2, label = L["Icon size"], hint = L["Size of one icon, in pixels."] },
    },
    subpages = {
        { title = L["Editor"], icon = "gear", extra = true, extraFirst = false, groups = { L["Animations"], L["Tracked"] } },
        { title = L["Widgets"], icon = "list", groups = { L["Cooldown bar"], L["Procs"], L["Target"], L["Timers"], L["Resource"], L["Forms and states"], L["Totems"], L["Reminders"] } },
    },
})
CW.ClassKit = CK

local box = {}      -- HUD widgets by name
local views = {}    -- aura views by widget name
local playerClass, kit
CK.probe = { overlay = {}, hooks = 0, slots = 0, slotErrors = {}, notes = {} }

local function inCombat() return InCombatLockdown and InCombatLockdown() end
local function secret(v) return issecretvalue and issecretvalue(v) end
local function readable(v) return v ~= nil and not secret(v) end
--- First answer of fn(...) or nil (never the error text a failed pcall returns).
local function pc(fn, ...) if not fn then return nil end local ok, v = pcall(fn, ...); if ok then return v end return nil end

----------------------------------------------------------------------
-- Spells: client names, spell-book ranks, the entries of this character
----------------------------------------------------------------------
local book -- normalized name -> { ids }, rebuilt after SPELLS_CHANGED
local function norm(s) return (s:gsub("\226\128\153", "'"):lower()) end

local function bookIndex()
    if book then return book end
    book = {}
    local list = CW.BuffData and CW.BuffData.Book and CW.BuffData.Book() or {}
    for _, b in ipairs(list) do
        if type(b.name) == "string" and type(b.id) == "number" then
            local n = norm(b.name)
            book[n] = book[n] or {}
            table.insert(book[n], b.id)
        end
    end
    return book
end
function CK.ForgetBook() book = nil end

local function known(id)
    local f = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsSpellKnown or IsPlayerSpell
    if not f then return true end
    local ok, k = pcall(f, id)
    if ok and k then return true end
    if IsPlayerSpell and f ~= IsPlayerSpell then local ok2, k2 = pcall(IsPlayerSpell, id); if ok2 and k2 then return true end end
    return false
end

--- The id to query for spell `id`: the character's rank of it (spell book, by the client's name), `id` itself when known,
--- else nil. Second value: the client's name of the spell.
function CK.ResolveSpell(id)
    local name = SI.Name(id)
    local ids = name and bookIndex()[norm(name)]
    if ids and #ids > 0 then return ids[#ids], name end
    if known(id) then return id, name end
    return nil, name
end

--- Set of aura ids for an entry: the listed ids plus every rank the spell book has under the same names.
function CK.AuraSet(ids)
    local set = {}
    for _, id in ipairs(ids or {}) do
        set[id] = true
        local n = SI.Name(id)
        local b = n and bookIndex()[norm(n)]
        if b then for _, x in ipairs(b) do set[x] = true end end
    end
    return set
end

--- Pure: does an aura entry belong to a spell this character can cast? Procs come from talents (never in the book): true.
--- `knownFn(id)` answers for one id.
function CK.EntryUsable(section, e, knownFn)
    if section == "procs" then return true end
    for _, id in ipairs(e.ids or {}) do if knownFn(id) then return true end end
    return false
end

local function focus()
    local S = CW.Specs
    if S and S.Focus then local ok, f = pcall(S.Focus); if ok then return f end end
    return nil
end

local function isOff(section, e)
    local off = CK.db and CK.db.off and playerClass and CK.db.off[playerClass]
    return off and off[K.Key(section, e)] and true or false
end

--- Entries of `section` for this character (focus, settings, known spells), each copied with: cast (id to query), label.
function CK.Entries(section)
    local out = {}
    if not kit then return out end
    local f = focus()
    for _, e in ipairs(kit[section] or {}) do
        if K.ForFocus(e, f) and not isOff(section, e) then
            if section == "cooldowns" or section == "reactive" then
                local cast, name = CK.ResolveSpell(e.id)
                if cast then out[#out + 1] = { entry = e, cast = cast, label = name or e.name, key = K.Key(section, e) } end
            else
                local usable = CK.EntryUsable(section, e, function(id)
                    return CK.ResolveSpell(id) ~= nil
                end)
                if usable then out[#out + 1] = { entry = e, ids = CK.AuraSet(e.ids), label = SI.Name(e.ids[1]) or e.name, key = K.Key(section, e),
                    icon = SI.Texture(e.ids[#e.ids]) or SI.Texture(e.ids[1]) } end
            end
        end
    end
    -- extra spells typed in the settings (Tracker syntax)
    if section == "cooldowns" or section == "procs" or section == "target" then
        local want = section == "cooldowns" and "cd" or (section == "procs" and "buff" or "debuff")
        local parse = CW.Modules.Get("Tracker") and CW.Modules.Get("Tracker").Parse
        for _, p in ipairs(parse and parse(CK.db and CK.db.custom or "") or {}) do
            if p.kind == want then
                local id = type(p.spell) == "number" and p.spell or nil
                if not id then -- a name: the spell book's id of that name
                    local ids = bookIndex()[norm(p.spell)]
                    id = ids and ids[#ids]
                end
                if id then
                    local key = "custom:" .. tostring(p.spell)
                    if want == "cd" then out[#out + 1] = { entry = { id = id, name = tostring(p.spell) }, cast = id, label = SI.Name(id) or tostring(p.spell), key = key }
                    else out[#out + 1] = { entry = { ids = { id }, name = tostring(p.spell) }, ids = CK.AuraSet({ id }), label = SI.Name(id) or tostring(p.spell), key = key, icon = SI.Texture(id) } end
                end
            end
        end
    end
    return out
end

----------------------------------------------------------------------
-- Aura views: one AuraContainer per widget, one slot per entry (drawn by the game), laid out by us
----------------------------------------------------------------------
--- Style a slot frame the game hands us: frame, icon, cooldown, count, optional duration bar, our effect layers.
local function styleSlot(btn, v, item)
    btn.twItem = item
    local size = v.size
    pcall(btn.SetSize, btn, v.bar and v.barW or size, size)
    local bd = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    bd:SetPoint("TOPLEFT", 0, 0); bd:SetSize(size, size)
    bd:SetFrameLevel(max(0, btn:GetFrameLevel() - 1))
    Theme.ApplyBackdrop(bd, "bg", "border")
    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", bd, "TOPLEFT", 1, -1); tex:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    pcall(btn.SetIcon, btn, tex)
    local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
    cd:SetAllPoints(tex)
    pcall(cd.SetHideCountdownNumbers, cd, v.bar and true or false)
    pcall(cd.SetDrawEdge, cd, true)
    pcall(btn.SetDurationCooldown, btn, cd)
    local fs = Theme.CreateFontString(btn, v.bar and 11 or 13, "white", "OVERLAY")
    fs:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", -2, 2)
    pcall(btn.SetApplicationCount, btn, fs, {})
    btn.twBd, btn.twTex, btn.twCd, btn.twCount = bd, tex, cd, fs
    if v.bar then -- timer: a bar right of the icon, filled by the game when it can (SetDurationBar), the name on it
        local sb = CreateFrame("StatusBar", nil, btn)
        sb:SetPoint("TOPLEFT", bd, "TOPRIGHT", 2, -1); sb:SetPoint("BOTTOMLEFT", bd, "BOTTOMRIGHT", 2, 1)
        sb:SetWidth(max(10, v.barW - size - 2))
        sb:SetStatusBarTexture(Theme.BarTexture(CK.db and CK.db.barTexture))
        sb:SetStatusBarColor(Anim.GlowColor())
        sb:SetMinMaxValues(0, 1); sb:SetValue(1)
        local bg = sb:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetTexture(Theme.WHITE); bg:SetVertexColor(0, 0, 0, 0.5)
        local name = Theme.CreateFontString(sb, 11, "white", "OVERLAY")
        name:SetPoint("LEFT", 4, 0); name:SetText(item.label or "")
        local ok = pcall(btn.SetDurationBar, btn, sb)
        CK.probe.durationBar = CK.probe.durationBar or ok
        if not ok then pcall(cd.SetHideCountdownNumbers, cd, false) end
        btn.twBar = sb
    end
    Anim.Decorate(btn, size)
    pcall(btn.SetMouseMotionEnabled, btn, v.tooltips and true or false)
    pcall(btn.HookScript, btn, "OnShow", function(self) CK.SlotShown(self, true) end)
    pcall(btn.HookScript, btn, "OnHide", function(self) CK.SlotShown(self, false) end)
end

--- A placeholder icon under a slot: the spell's icon, faint and grey, seen only while the game's slot is empty.
local function placeholder(parent, item, size)
    local p = SI.New(parent, size)
    p:SetSpell(nil, item.icon)
    p:SetMissing(true)
    pcall(p.EnableMouse, p, false)
    return p
end

--- Build (or reuse) the aura view of widget `name`: `entries` from CK.Entries, opts = { unit, filter, size, bar, barW,
--- placeholders, layout = "row" | "center" | "column", gap }.
local function buildView(name, parent, entries, o)
    local sig = { o.unit, o.filter, o.size, tostring(o.bar), o.barW or 0, tostring(o.placeholders) }
    for _, it in ipairs(entries) do sig[#sig + 1] = it.key end
    sig = table.concat(sig, "|")
    local v = views[name]
    if v and v.sig == sig then v.o = o; return v end
    if v then -- another set of entries: the old container cannot be freed, it is switched off and hidden
        if v.container then pcall(v.container.SetEnabled, v.container, false); pcall(v.container.Hide, v.container) end
        for _, it in ipairs(v.items) do if it.ph then it.ph:Hide() end; if it.ghost then it.ghost:Hide() end end
    end
    v = { name = name, sig = sig, items = {}, o = o, size = o.size, bar = o.bar, barW = o.barW, parent = parent }
    views[name] = v
    for i, it in ipairs(entries) do
        local item = { view = v, index = i, label = it.label, icon = it.icon, entry = it.entry, ids = it.ids, key = it.key }
        if o.placeholders then item.ph = placeholder(parent, item, o.size) end
        v.items[i] = item
    end
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    if ok and type(c) == "table" then
        local ok2, err = pcall(function()
            c:SetEnabled(false)
            c:SetFrameLevel(parent:GetFrameLevel() + 4)
            c:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
            c:SetUnit(o.unit)
            for _, item in ipairs(v.items) do
                local frame = c:AddAuraSlot(name .. item.index, o.filter, {
                    candidateFilters = { includeSpellIDs = item.ids },
                    initializeFrame = function(btn)
                        local ok3, e3 = pcall(styleSlot, btn, v, item)
                        if not ok3 then CK.probe.slotErrors[#CK.probe.slotErrors + 1] = tostring(e3) end
                        item.frame = btn
                    end,
                })
                if type(frame) == "table" and not item.frame then item.frame = frame end
                CK.probe.slots = CK.probe.slots + 1
            end
            c:SetEnabled(true)
        end)
        if ok2 then v.container = c else CK.probe.notes[#CK.probe.notes + 1] = name .. ": " .. tostring(err) end
    else
        CK.probe.notes[#CK.probe.notes + 1] = name .. ": no AuraContainer (" .. tostring(c) .. ")"
    end
    if not v.container then -- no container in this client: our own icons, filled out of combat by reading the auras
        v.fallback = true
        for _, item in ipairs(v.items) do
            local f = SI.New(parent, o.size)
            f:SetSpell(nil, item.icon)
            item.frame, item.own = f, true
        end
    end
    return v
end

--- Pure: offsets of `n` cells of `size` + `gap` for a layout: "row" (left to right), "center" (centred on 0), "column" (down).
function CK.Offsets(n, size, gap, layout)
    local out = {}
    for i = 1, n do
        if layout == "column" then out[i] = { 0, -(i - 1) * (size + gap) }
        elseif layout == "center" then out[i] = { (i - (n + 1) / 2) * (size + gap), 0 }
        else out[i] = { (i - 1) * (size + gap), 0 } end
    end
    return out
end

--- Place the items of a view: fixed places (every item keeps its cell), or packed (only items known to be up, when the
--- game's show / hide reached us; before that, fixed).
function CK.LayoutView(v)
    if not v then return end
    local o, list = v.o, {}
    local packed = o.pack and v.hooked
    for _, item in ipairs(v.items) do if not packed or item.up then list[#list + 1] = item end end
    local cell = o.bar and o.size or o.size
    local offs = CK.Offsets(#list, cell, o.gap or 4, o.layout)
    local anchor = o.layout == "center" and "CENTER" or "TOPLEFT"
    for i, item in ipairs(list) do
        local x, y = offs[i][1], offs[i][2]
        local f = item.frame
        if f then
            local ox, oy = item.x, item.y
            pcall(function() f:ClearAllPoints(); f:SetPoint(anchor, v.parent, anchor, x, y) end)
            if packed and ox and (ox ~= x or oy ~= y) and item.up then Anim.Slide(f, x - ox, y - oy) end
        end
        if item.ph then item.ph:ClearAllPoints(); item.ph:SetPoint(anchor, v.parent, anchor, x, y); item.ph:Show() end
        item.x, item.y = x, y
    end
    if packed then for _, item in ipairs(v.items) do if not item.up and item.ph then item.ph:Hide() end end end
end

--- The game showed or hid one of our slots (OnShow / OnHide hooks on its frame): animations and packing.
function CK.SlotShown(btn, up)
    local item = btn.twItem
    if not item then return end
    CK.probe.hooks = CK.probe.hooks + 1
    local v = item.view
    v.hooked = true
    if (item.up and true or false) == up then return end
    item.up = up or nil
    local db = CK.db
    if up then
        if not CK.demo then Anim.Pop(btn) end
        if v.o.glow then Anim.SetGlow(btn, true) end
        if v.o.urgent and db.procUrgent and item.entry and item.entry.dur and C_Timer and C_Timer.NewTimer then
            if item.timer then item.timer:Cancel() end
            -- our own clock from the moment the game showed it: the remaining time itself may be secret
            item.timer = C_Timer.NewTimer(max(0.1, item.entry.dur - 3), function() item.timer = nil; if item.up then Anim.SetUrgent(btn, true) end end)
        end
        if v.o.alerts and item.entry and item.entry.edge and CW.ClassAlerts then CW.ClassAlerts.Proc(item.key, true, item.icon) end
    else
        if item.timer then item.timer:Cancel(); item.timer = nil end
        Anim.SetUrgent(btn, false)
        if v.o.glow then Anim.SetGlow(btn, false) end
        if v.o.ghost and db.procGhost and item.icon and Anim.level ~= "off" then
            item.ghost = item.ghost or SI.New(v.parent, v.size)
            local g = item.ghost
            g:SetIconSize(v.size)
            g:SetSpell(nil, item.icon)
            g:ClearAllPoints()
            g:SetPoint(v.o.layout == "center" and "CENTER" or "TOPLEFT", v.parent, v.o.layout == "center" and "CENTER" or "TOPLEFT", item.x or 0, item.y or 0)
            Anim.Consume(g)
        end
        if v.o.alerts and item.entry and item.entry.edge and CW.ClassAlerts then CW.ClassAlerts.Proc(item.key, false) end
    end
    if v.o.pack then CK.LayoutView(v) end
end

--- Fallback views (no AuraContainer): read the auras ourselves; refused in combat, so the last answer stays.
local function readAura(unit, filter, ids)
    local C = C_UnitAuras
    if not C then return nil end
    for id in pairs(ids or {}) do
        local ok, a
        if unit == "player" and C.GetPlayerAuraBySpellID then ok, a = pcall(C.GetPlayerAuraBySpellID, id)
        elseif C.GetUnitAuraBySpellID then ok, a = pcall(C.GetUnitAuraBySpellID, unit, id) end
        if ok and type(a) == "table" then
            local mine = true
            if filter:find("PLAYER") then pcall(function() mine = a.sourceUnit == "player" or a.isFromPlayerOrPlayerPet end) end
            if mine then return a end
        end
    end
    return nil
end

local function refreshFallback(v)
    if not (v and v.fallback) then return end
    for _, item in ipairs(v.items) do
        local a = readAura(v.o.unit, v.o.filter, item.ids)
        local f = item.frame
        if a then
            pcall(f.tex.SetTexture, f.tex, a.icon)
            pcall(function()
                local dur = C_UnitAuras.GetAuraDuration and C_UnitAuras.GetAuraDuration(v.o.unit, a.auraInstanceID)
                if dur and f.cd.SetCooldownFromDurationObject then f.cd:SetCooldownFromDurationObject(dur) end
            end)
            pcall(function() f.count:SetText((a.applications or 0) > 1 and a.applications or "") end)
            if not item.up then f:Show(); CK.SlotShown(f, true) end
        elseif item.up ~= nil then
            CK.SlotShown(f, false); f:Hide()
        else
            f:Hide()
        end
        f.twItem = item
    end
end
CK.RefreshFallback = refreshFallback

----------------------------------------------------------------------
-- Widgets
----------------------------------------------------------------------
local function widget(name, label, point, x, y, w, h)
    if not box[name] then box[name] = HUD.Create(name, { w = w, h = h, point = point, x = x, y = y, panel = false, label = label }) end
    return box[name]
end

-- Cooldown bar ---------------------------------------------------------------
local cdIcons = {}
function CK:BuildCooldowns()
    local db = self.db
    local b = widget("classCD", L["Class cooldowns"], "CENTER", 0, -230, 200, 36)
    local list = db.cdBar and CK.Entries("cooldowns") or {}
    local n = 0
    for _, e in ipairs(list) do
        local f = cdIcons[n + 1] or SI.New(b, db.cdSize)
        cdIcons[n + 1] = f
        if f:SetSpell(e.cast) then
            n = n + 1
            f.key = e.key
            f:SetIconSize(db.cdSize)
            f.desat = db.cdDesat
            f.onReady = function(icon) if CK.db.cdReady and icon:IsVisible() then icon:Ready() end end
            local per = max(1, db.cdPerRow)
            local col, row = (n - 1) % per, floor((n - 1) / per)
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", b, "TOPLEFT", col * (db.cdSize + db.cdGap), -row * (db.cdSize + db.cdGap))
            f:Show()
            f:UpdateCooldown(); f:UpdateCharges()
        end
    end
    for i = n + 1, #cdIcons do cdIcons[i]:Hide(); cdIcons[i]:SetGlow(false) end
    local per = max(1, db.cdPerRow)
    local cols, rows = min(max(n, 1), per), max(1, floor((n - 1) / per) + 1)
    b:SetSize(cols * (db.cdSize + db.cdGap) - db.cdGap, rows * (db.cdSize + db.cdGap) - db.cdGap)
    b:SetShown(db.cdBar and n > 0)
    b.count = n
end

local function eachCD(fn) for _, f in ipairs(cdIcons) do if f:IsShown() then fn(f) end end end

-- Procs (aura slots) + reactive spells ------------------------------------------------
local reactIcons = {}
function CK:BuildProcs()
    local db = self.db
    local b = widget("classProcs", L["Class procs"], "CENTER", 0, -120, db.procSize * 3, db.procSize)
    local small = floor(db.procSize * 0.8)
    b:SetSize(db.procSize * 4 + 18, db.procSize + small + 8)
    -- the procs on the lower part, the reactive spells above them
    local area = b.area or CreateFrame("Frame", nil, b)
    b.area = area
    area:ClearAllPoints(); area:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0); area:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    area:SetHeight(db.procSize)
    local entries = db.procs and CK.Entries("procs") or {}
    local v = buildView("classProcs", area, entries, { unit = "player", filter = "HELPFUL", size = db.procSize, layout = "center", gap = 6,
        pack = true, glow = true, urgent = true, ghost = true, alerts = true })
    -- the slots sit on the lower half, the reactive spells above
    for _, item in ipairs(v.items) do if item.frame and item.own then item.frame:SetIconSize(db.procSize) end end
    v.parent = area
    CK.LayoutView(v)
    if v.fallback then refreshFallback(v) end
    local reacts = db.procs and CK.Entries("reactive") or {}
    local offs = CK.Offsets(#reacts, small, 6, "center")
    for i, e in ipairs(reacts) do
        local f = reactIcons[i] or SI.New(b, small)
        reactIcons[i] = f
        f:SetIconSize(small)
        if f:SetSpell(e.cast) then
            f.key, f.edge = e.key, e.entry.edge
            f:ClearAllPoints()
            f:SetPoint("TOP", b, "TOP", offs[i][1], 0)
            f:Show()
            f:SetGlow(true)
            f.usable = nil
            CK.UpdateReactive(f)
        end
    end
    for i = #reacts + 1, #reactIcons do reactIcons[i]:Hide(); reactIcons[i]:SetGlow(false) end
    b:SetShown(db.procs and (#entries + #reacts) > 0)
end

--- A reactive spell: visible while usable (secret-safe alpha); when the game lets us read it, the change animates.
function CK.UpdateReactive(f)
    if CK.demo then f:SetAlpha(1); return end
    local was = f.usable
    local now = f:BindUsableAlpha(0)
    if now ~= nil then
        f.usable = now
        if now and was == false then
            f:Pop()
            if f.edge and CW.ClassAlerts then CW.ClassAlerts.Proc(f.key, true, SI.Texture(f.spell)) end
        elseif not now and was and f.edge and CW.ClassAlerts then
            CW.ClassAlerts.Proc(f.key, false)
        end
    end
    f:UpdateCooldown()
end

-- Target debuffs ---------------------------------------------------------------------
function CK:BuildTarget()
    local db = self.db
    local b = widget("classTarget", L["Your debuffs on the target"], "CENTER", 220, -160, 200, db.targetSize)
    local entries = db.target and CK.Entries("target") or {}
    local v = buildView("classTarget", b, entries, { unit = "target", filter = "HARMFUL|PLAYER", size = db.targetSize, layout = "row", gap = 3,
        placeholders = db.targetMissing })
    v.parent = b
    CK.LayoutView(v)
    for _, item in ipairs(v.items) do if item.ph then item.ph:SetShown(db.targetMissing) end end
    b:SetSize(max(1, #entries) * (db.targetSize + 3) - 3, db.targetSize)
    if v.fallback then refreshFallback(v) end
    CK.UpdateTargetShown()
end

function CK.UpdateTargetShown()
    local b = box.classTarget
    if not b then return end
    local db = CK.db
    local has = views.classTarget and #views.classTarget.items > 0
    local show = db.target and has and (CK.demo or HUD.editing)
    if db.target and not show and UnitExists and UnitExists("target") then
        local ok, att = pcall(UnitCanAttack, "player", "target")
        show = not ok or not readable(att) or att
    end
    b:SetShown(has and show and true or false)
end

-- Timers -------------------------------------------------------------------------
function CK:BuildTimers()
    local db = self.db
    local b = widget("classTimers", L["Class timers"], "CENTER", -260, -160, db.timerWidth, db.timerHeight)
    local entries = db.timers and CK.Entries("timers") or {}
    local v = buildView("classTimers", b, entries, { unit = "player", filter = "HELPFUL", size = db.timerHeight, bar = true, barW = db.timerWidth,
        layout = "column", gap = 3, pack = true })
    v.parent = b
    CK.LayoutView(v)
    b:SetSize(db.timerWidth, max(1, #entries) * (db.timerHeight + 3))
    if v.fallback then refreshFallback(v) end
    b:SetShown(db.timers and #entries > 0)
end

-- Forms and states ---------------------------------------------------------------------
local formIcons = {}
function CK:BuildForms()
    local db = self.db
    local b = widget("classForms", L["Forms and states"], "CENTER", 0, -275, 200, db.formSize)
    local n = 0
    if db.forms and kit and kit.forms and GetNumShapeshiftForms then
        local ok, count = pcall(GetNumShapeshiftForms)
        for i = 1, (ok and type(count) == "number" and count or 0) do
            local ok2, icon, active, castable, spellID = pcall(GetShapeshiftFormInfo, i)
            if ok2 and icon then
                n = n + 1
                local f = formIcons[n] or SI.New(b, db.formSize)
                formIcons[n] = f
                f:SetIconSize(db.formSize)
                f:SetSpell(spellID, icon)
                f.formIndex = i
                f:ClearAllPoints(); f:SetPoint("TOPLEFT", b, "TOPLEFT", (n - 1) * (db.formSize + 3), 0)
                f:Show()
            end
        end
    end
    for i = n + 1, #formIcons do formIcons[i]:Hide(); formIcons[i]:SetGlow(false) end
    CK.UpdateForms()
    -- one-of auras after the forms
    local holder = b.states or CreateFrame("Frame", nil, b)
    b.states = holder
    holder:ClearAllPoints(); holder:SetPoint("TOPLEFT", b, "TOPLEFT", n * (db.formSize + 3) + (n > 0 and 6 or 0), 0)
    holder:SetSize(db.formSize, db.formSize)
    local entries = db.forms and CK.Entries("states") or {}
    local v = buildView("classStates", holder, entries, { unit = "player", filter = "HELPFUL", size = db.formSize, layout = "row", gap = 3, placeholders = true })
    v.parent = holder
    CK.LayoutView(v)
    if v.fallback then refreshFallback(v) end
    b:SetSize(max(db.formSize, (n + #entries) * (db.formSize + 3) + (n > 0 and #entries > 0 and 6 or 0)), db.formSize)
    b:SetShown(db.forms and (n + #entries) > 0)
end

function CK.UpdateForms()
    for _, f in ipairs(formIcons) do
        if f:IsShown() and f.formIndex then
            local ok, _, active = pcall(GetShapeshiftFormInfo, f.formIndex)
            local on = ok and readable(active) and active and true or false
            if on and not f.active then f:Pop(); f:SetGlow(true) elseif not on and f.active then f:SetGlow(false) end
            f.active = on
            f:SetAlpha(on and 1 or 0.45)
            f:UpdateCooldown()
        end
    end
end

-- Totems ------------------------------------------------------------------------------
local TOTEM_COLORS = { { 1, 0.35, 0.15 }, { 0.6, 0.45, 0.2 }, { 0.25, 0.55, 1 }, { 0.75, 0.9, 1 } }
local TOTEM_ICONS = { 3599, 8071, 5394, 8512 } -- Searing, Stoneskin, Healing Stream, Windfury: the empty slot's picture
local totemIcons = {}
function CK:BuildTotems()
    local db = self.db
    local b = widget("classTotems", L["Totems"], "CENTER", 0, -320, 4 * (db.totemSize + 4), db.totemSize)
    local want = db.totems and kit and kit.totems
    for i = 1, 4 do
        local f = totemIcons[i] or SI.New(b, db.totemSize)
        totemIcons[i] = f
        f:SetIconSize(db.totemSize)
        f:ClearAllPoints(); f:SetPoint("TOPLEFT", b, "TOPLEFT", (i - 1) * (db.totemSize + 4), 0)
        pcall(f.SetBackdropBorderColor, f, TOTEM_COLORS[i][1], TOTEM_COLORS[i][2], TOTEM_COLORS[i][3])
        f:SetShown(want and true or false)
    end
    b:SetSize(4 * (db.totemSize + 4) - 4, db.totemSize)
    b:SetShown(want and true or false)
    if want then for i = 1, 4 do CK.UpdateTotem(i) end end
end

function CK.UpdateTotem(slot, animate)
    local f = totemIcons[slot]
    if not (f and f:IsShown() and GetTotemInfo) then return end
    local ok, have, _, start, dur, icon = pcall(GetTotemInfo, slot)
    if not ok then return end
    if have and icon then
        f:SetSpell(nil, icon)
        f:SetMissing(false)
        local done = false
        if GetTotemDuration and f.cd.SetCooldownFromDurationObject then
            local ok2, d = pcall(GetTotemDuration, slot)
            if ok2 and d then done = pcall(f.cd.SetCooldownFromDurationObject, f.cd, d, true) end
        end
        if not done then pcall(f.cd.SetCooldown, f.cd, start, dur) end
        if animate and readable(have) then Anim.Slam(f) end
        if secret(have) then -- cannot tell placed from empty: show it either way, the game's sweep says the rest
            local CU = C_CurveUtil
            if CU and CU.EvaluateColorValueFromBoolean then pcall(function() f:SetAlpha(CU.EvaluateColorValueFromBoolean(have, 1, 0.35)) end) end
        end
    else
        f:SetSpell(nil, SI.Texture(TOTEM_ICONS[slot]))
        f:SetMissing(true)
        pcall(f.cd.Clear, f.cd)
    end
end

-- Resource: points + timer bars ---------------------------------------------------------------
local res = {}
local function newBar(parent, h)
    local sb = CreateFrame("StatusBar", nil, parent, "BackdropTemplate")
    Theme.ApplyBackdrop(sb, "bgRow", "border")
    sb:SetStatusBarTexture(Theme.BarTexture(CK.db and CK.db.barTexture))
    sb:SetHeight(h)
    sb:SetMinMaxValues(0, 1); sb:SetValue(0)
    return sb
end

local function classRGB() local r, g, b = Anim.GlowColor(); return r, g, b end

function CK:BuildResource()
    local db = self.db
    local b = widget("classResource", L["Class resource"], "CENTER", 0, -190, db.pipWidth, db.pipHeight)
    local pips = db.resource and kit and kit.pips
    -- aura points need the spell (Maelstrom Weapon is a rune, Holy Shield a talent): not learned = no row
    if pips and pips.kind == "aura" and not CK.EntryUsable("pips", pips, function(id) return CK.ResolveSpell(id) ~= nil end) then pips = nil end
    res.kind = pips and pips.kind
    local h, w = db.pipHeight, db.pipWidth
    -- points
    res.row = res.row or CreateFrame("Frame", nil, b)
    res.row:ClearAllPoints(); res.row:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0); res.row:SetSize(w, h)
    res.pips = res.pips or {}
    local n = pips and (pips.max or 5) or 0
    local gap = 3
    local pw = n > 0 and (w - gap * (n - 1)) / n or 0
    local r, g, bl = classRGB()
    for i = 1, max(n, #res.pips) do
        local p = res.pips[i]
        if i <= n then
            if not p then p = newBar(res.row, h); res.pips[i] = p end
            p:SetSize(pw, h)
            p:ClearAllPoints(); p:SetPoint("TOPLEFT", res.row, "TOPLEFT", (i - 1) * (pw + gap), 0)
            p:SetMinMaxValues(i - 1, i)
            p:SetStatusBarColor(r, g, bl)
            -- aura points: the grooves are drawn by the game's slot (only while the buff is up), ours stay as anchors
            p:SetAlpha(pips.kind == "aura" and 0 or 1)
            p:Show()
        elseif p then p:Hide() end
    end
    -- the "full" glow: a bar over the whole row that only fills at the last point (range max-1..max), breathing all the time
    res.full = res.full or newBar(res.row, h)
    res.full:SetBackdrop(nil)
    res.full:ClearAllPoints(); res.full:SetPoint("TOPLEFT", res.row, "TOPLEFT", -2, 2); res.full:SetPoint("BOTTOMRIGHT", res.row, "BOTTOMRIGHT", 2, -2)
    res.full:SetFrameLevel(res.row:GetFrameLevel() + 5)
    res.full:SetStatusBarTexture(Theme.ClassArt("full"))
    pcall(function() res.full:GetStatusBarTexture():SetBlendMode("ADD") end)
    res.full:SetStatusBarColor(r, g, bl, 0.9)
    res.full:SetMinMaxValues(max(0, n - 1), max(1, n))
    res.full:SetShown(n > 0 and pips.kind ~= "aura") -- aura points have their own full slot
    Anim.Loop(res.full, "full", n > 0 and pips.kind ~= "aura" and Anim.level ~= "off")
    res.count = res.count or Theme.CreateFontString(res.row, 11, "white", "OVERLAY")
    res.count:ClearAllPoints(); res.count:SetPoint("LEFT", res.row, "RIGHT", 4, 0); res.count:SetText("")
    res.row:SetShown(n > 0)
    -- aura points (Maelstrom Weapon, Holy Shield): the game fills one bar per point from the buff's stacks
    if pips and pips.kind == "aura" then CK.BuildAuraPips(pips, n) elseif res.mw then pcall(res.mw.container.Hide, res.mw.container) end
    -- timer bars
    local y = n > 0 and -(h + 4) or 0
    res.bars = res.bars or {}
    local wanted = {}
    local f = focus()
    for _, k in ipairs(db.resource and kit and kit.bars or {}) do
        if not CK.BarForFocus(k, f) then -- swing for melee specs only, five-second rule for casters only
        elseif (k == "swing" and db.swingBar) or (k == "energy" and db.energyBar) or (k == "fiveSec" and db.fiveSecBar) or (k == "autoShot" and db.autoShotBar) then
            wanted[#wanted + 1] = k
        end
    end
    local labels = { swing = L["Swing"], energy = L["Energy tick"], fiveSec = L["Five-second rule"], autoShot = L["Auto Shot"] }
    for _, bar in pairs(res.bars) do bar:Hide(); bar.wanted = nil end
    for _, k in ipairs(wanted) do
        local bar = res.bars[k] or newBar(b, max(6, h))
        res.bars[k] = bar
        bar.kind = k
        bar.wanted = true
        bar:SetWidth(w); bar:SetHeight(max(6, h))
        bar:ClearAllPoints(); bar:SetPoint("TOPLEFT", b, "TOPLEFT", 0, y)
        bar:SetStatusBarColor(r, g, bl, 0.85)
        bar.text = bar.text or Theme.CreateFontString(bar, 10, "white", "OVERLAY")
        bar.text:SetPoint("LEFT", 3, 0); bar.text:SetText(labels[k])
        bar.spark = bar.spark or bar:CreateTexture(nil, "OVERLAY")
        bar.spark:SetTexture(Theme.ClassArt("edge_spark")); bar.spark:SetBlendMode("ADD")
        bar.spark:SetSize(max(6, h) * 1.5, max(6, h) * 2.4)
        bar.mark = bar.mark or bar:CreateTexture(nil, "OVERLAY", nil, 1)
        bar.mark:SetTexture(Theme.WHITE); bar.mark:SetVertexColor(1, 0.25, 0.2, 0.55)
        bar.mark:Hide()
        if not bar.stop then bar:Hide() end -- shown by StartBar only: no empty bar waiting on screen
        y = y - max(6, h) - 3
    end
    local total = -y
    b:SetSize(w, max(h, total))
    b:SetShown(db.resource and (n > 0 or #wanted > 0) or false)
    CK.UpdatePoints()
end

--- Aura points: one AuraContainer, one slot per point, each slot a bar bound with SetApplicationBar(min = i - 1, max = i),
--- plus one slot over the whole row for the "full" glow (min = max - 1). Same recipe as the player frame's Maelstrom row.
function CK.BuildAuraPips(pips, n)
    local sig = tostring(n) .. ":" .. table.concat(pips.ids, ",")
    if res.mw and res.mw.sig == sig then pcall(res.mw.container.Show, res.mw.container); CK.PlaceAuraPips(); return end
    if res.mw then pcall(res.mw.container.SetEnabled, res.mw.container, false); pcall(res.mw.container.Hide, res.mw.container) end
    res.mw = nil
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, res.row, "CustomAuraContainerTemplate")
    if not ok or type(c) ~= "table" then CK.probe.notes[#CK.probe.notes + 1] = "aura points: no AuraContainer"; return end
    local ids = CK.AuraSet(pips.ids)
    local slots = {}
    local r, g, b = classRGB()
    local ok2 = pcall(function()
        c:SetEnabled(false)
        c:SetFrameLevel(res.row:GetFrameLevel() + 4)
        c:SetPoint("TOPLEFT", res.row, "TOPLEFT", 0, 0)
        c:SetUnit("player")
        for i = 1, n + 1 do
            local full = i > n
            slots[i] = c:AddAuraSlot("pip" .. i, "HELPFUL", {
                candidateFilters = { includeSpellIDs = ids },
                initializeFrame = function(btn)
                    local bar = CreateFrame("StatusBar", nil, btn)
                    bar:SetAllPoints(btn)
                    bar:SetStatusBarTexture(full and Theme.ClassArt("full") or Theme.BarTexture(CK.db and CK.db.barTexture))
                    bar:SetStatusBarColor(r, g, b, full and 0.9 or 1)
                    if full then pcall(function() bar:GetStatusBarTexture():SetBlendMode("ADD") end); Anim.Loop(bar, "full", Anim.level ~= "off") end
                    local lo, hi = full and n - 1 or i - 1, full and n or i
                    if not pcall(btn.SetApplicationBar, btn, bar, { minApplications = lo, maxApplications = hi }) then
                        pcall(btn.SetApplicationBar, btn, bar, { maxApplications = hi })
                    end
                    pcall(btn.SetMouseMotionEnabled, btn, false)
                    btn.twBar = bar
                    slots[i] = btn
                    -- the first point's slot also carries the grooves of the whole row: no buff, no row
                    if i == 1 then
                        btn.twGrooves = {}
                        for j = 1, n do
                            local t = btn:CreateTexture(nil, "BACKGROUND")
                            t:SetColorTexture(Theme.Color("bgRow"))
                            btn.twGrooves[j] = t
                        end
                    end
                end,
            }) or slots[i]
        end
        c:SetEnabled(true)
    end)
    if not ok2 then CK.probe.notes[#CK.probe.notes + 1] = "aura points: setup failed"; return end
    res.mw = { container = c, slots = slots, sig = sig, n = n }
    CK.PlaceAuraPips()
end

function CK.PlaceAuraPips()
    if not res.mw then return end
    for i, frame in ipairs(res.mw.slots) do
        pcall(function()
            frame:ClearAllPoints()
            if i > res.mw.n then
                frame:SetPoint("TOPLEFT", res.row, "TOPLEFT", -2, 2); frame:SetPoint("BOTTOMRIGHT", res.row, "BOTTOMRIGHT", 2, -2)
                frame:SetFrameLevel(res.row:GetFrameLevel() + 8)
            else
                local p = res.pips[i]
                frame:SetPoint("TOPLEFT", p, "TOPLEFT", 1, -1); frame:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -1, 1)
            end
            for j, t in ipairs(frame.twGrooves or {}) do
                local q = res.pips[j]
                if q then t:ClearAllPoints(); t:SetAllPoints(q) end
            end
        end)
    end
end

--- Points from combo points or an item count (aura points are the game's): handed to the bars as they are.
function CK.UpdatePoints()
    local kind = res.kind
    if not kind or kind == "aura" or not res.pips then return end
    local v
    if kind == "combo" then
        local pips = kit and kit.pips
        if pips and pips.power and UnitPowerType then
            local ok, _, token = pcall(UnitPowerType, "player")
            if ok and readable(token) and token ~= pips.power then res.row:SetAlpha(0.25) else res.row:SetAlpha(1) end
        end
        local ok, c = pcall(GetComboPoints, "player", "target")
        if ok and c ~= nil then v = c else
            local ok2, c2 = pcall(UnitPower, "player", Enum and Enum.PowerType and Enum.PowerType.ComboPoints or 4)
            if ok2 then v = c2 end
        end
    elseif kind == "item" then
        local pips = kit.pips
        if C_Item and C_Item.GetItemCount then local ok, c = pcall(C_Item.GetItemCount, pips.item); if ok then v = c end end
        res.count:SetText(readable(v) and type(v) == "number" and v > (pips.max or 5) and v or "")
    end
    if v == nil then v = 0 end
    for _, p in ipairs(res.pips) do if p:IsShown() then pcall(p.SetValue, p, v) end end
    pcall(res.full.SetValue, res.full, v)
    -- a point gained: the new point swells (only when the count can be read)
    if readable(v) and type(v) == "number" then
        local last = res.last
        if last and v > last then for i = last + 1, min(v, #res.pips) do Anim.Play(res.pips[i], "stack") end end
        res.last = v
    end
end

-- timer bars (our own clock, OnUpdate only while one runs)
local runner
local function runBars()
    if not runner then
        runner = CreateFrame("Frame")
        runner:SetScript("OnUpdate", CW.Modules.Wrap("ClassKit bars", function(self)
            local now, busy = GetTime(), false
            for _, bar in pairs(res.bars or {}) do
                if bar.wanted and bar.stop then
                    local total, left = bar.stop - bar.start, bar.stop - now
                    if left <= 0 then
                        if bar.kind == "energy" and bar.loop and (inCombat() or CK.demo) then bar.start, bar.stop = bar.stop, bar.stop + 2; busy = true
                        elseif bar.kind == "swing" and bar.loop and CK.autoAttacking then
                            bar.start, bar.stop = bar.stop, bar.stop + (CK.MainSpeed() or total); busy = true
                        else bar.stop = nil; if not CK.demo then Anim.Play(bar, "edgeOut", function() bar:Hide(); bar:SetAlpha(1) end) end end
                    else
                        busy = true
                        local p = 1 - left / total
                        bar:SetValue(p)
                        bar.spark:ClearAllPoints(); bar.spark:SetPoint("CENTER", bar, "LEFT", bar:GetWidth() * p, 0)
                    end
                end
            end
            if not busy then self:Hide() end
        end))
    end
    runner:Show()
end

--- Start the bar `kind` for `secs` seconds. `mark`: fraction where the red end begins (Auto Shot), `loop`: energy tick.
function CK.StartBar(kind, secs, mark, loop)
    local bar = res.bars and res.bars[kind]
    if not (bar and bar.wanted and type(secs) == "number" and secs > 0) then return end
    if not (inCombat() or CK.demo or HUD.editing) then return end -- out of a fight no bar is worth showing
    local now = GetTime()
    Anim.StopAll(bar) -- a fade-out still running would hide it again
    bar.start, bar.stop, bar.loop = now, now + secs, loop
    bar:SetMinMaxValues(0, 1); bar:SetValue(0)
    if mark and mark > 0 and mark < 1 then
        bar.mark:ClearAllPoints(); bar.mark:SetPoint("TOPLEFT", bar, "TOPLEFT", bar:GetWidth() * mark, -1); bar.mark:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 1)
        bar.mark:Show()
    else bar.mark:Hide() end
    bar:SetAlpha(1); bar:Show()
    runBars()
end

-- swing: estimated from auto-attack start (PLAYER_ENTER_COMBAT) and the weapon speed, resynced by the "next melee"
-- spells. The combat log is protected on this client: registering COMBAT_LOG_EVENT_UNFILTERED raises
-- ADDON_ACTION_FORBIDDEN (pcall does not stop it), so it is never used.
local playerGUID
local NEXT_MELEE = { 78, 845, 2973, 6807 } -- Heroic Strike, Cleave, Raptor Strike, Maul (by name: every rank)
local nextMelee
local function isNextMelee(spellID)
    if not nextMelee then
        nextMelee = {}
        for _, id in ipairs(NEXT_MELEE) do local n = SI.Name(id); if n then nextMelee[norm(n)] = true end end
    end
    local n = SI.Name(spellID)
    return n and nextMelee[norm(n)] or false
end

local function mainSpeed()
    if not UnitAttackSpeed then return nil end
    local ok, mh = pcall(UnitAttackSpeed, "player")
    return ok and readable(mh) and type(mh) == "number" and mh > 0 and mh or nil
end
local function rangedSpeed()
    if not UnitRangedDamage then return nil end
    local ok, s = pcall(UnitRangedDamage, "player")
    return ok and readable(s) and type(s) == "number" and s > 0 and s or nil
end

CK.MainSpeed = mainSpeed

local function costsMana(spellID)
    if not (C_Spell and C_Spell.GetSpellPowerCost) then return nil end
    local ok, costs = pcall(C_Spell.GetSpellPowerCost, spellID)
    if not ok or type(costs) ~= "table" then return nil end
    local ans = false
    local ok2 = pcall(function()
        for _, c in ipairs(costs) do if c.type == 0 and (c.cost or 0) > 0 then ans = true end end
    end)
    return ok2 and ans or nil
end

-- Reminders ----------------------------------------------------------------------------
local remIcons = {}
local AMMO_TEXTURE = 132382 -- Ability_Marksmanship: shown when the ammo slot is empty
function CK:BuildReminders()
    local db = self.db
    local b = widget("classReminders", L["Class reminders"], "CENTER", 260, -230, db.reminderSize, db.reminderSize)
    b.list = db.reminders and kit and kit.reminders or {}
    for i = 1, max(#b.list, #remIcons) do
        local f = remIcons[i]
        if i <= #b.list then
            if not f then f = SI.New(b, db.reminderSize); remIcons[i] = f end
            f:SetIconSize(db.reminderSize)
        elseif f then f:Hide() end
    end
    CK.UpdateReminders()
end

--- Pure: is reminder `r` due? `count` = how many you carry (items, ammo), `hasPet`, `happiness` (1-3), `spellKnown`.
function CK.ReminderDue(r, count, hasPet, happiness, spellKnown)
    if r.spell and not spellKnown then return false end
    if r.kind == "item" or r.kind == "ammo" then return type(count) == "number" and count < (r.min or 1) end
    if r.kind == "pet" then return hasPet == false end
    if r.kind == "happiness" then return hasPet == true and type(happiness) == "number" and happiness < 3 end
    return false
end

local function itemCount(r)
    if not (C_Item and C_Item.GetItemCount) then return nil end
    local total = 0
    for _, id in ipairs(r.any or { r.item }) do
        local ok, c = pcall(C_Item.GetItemCount, id)
        if not ok or not readable(c) then return nil end
        total = total + (c or 0)
    end
    return total
end

local function ammoSlot()
    local s = pc(GetInventorySlotInfo, "AmmoSlot")
    return type(s) == "number" and s or 0
end

local function ammoCount()
    if not GetInventoryItemCount then return nil end
    local ok, c = pcall(GetInventoryItemCount, "player", ammoSlot())
    return ok and readable(c) and c or nil
end

function CK.UpdateReminders()
    local b = box.classReminders
    if not b then return end
    local db = CK.db
    if inCombat() and not CK.demo then return end -- counts and the pet are judged out of combat; what shows stays
    local n = 0
    local hasPet = UnitExists and UnitExists("pet") or false
    local dead = UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
    local happy
    if GetPetHappiness then local ok, h = pcall(GetPetHappiness); if ok and readable(h) then happy = h end end
    for i, r in ipairs(b.list or {}) do
        local f = remIcons[i]
        local count, tex
        if r.kind == "item" then count = itemCount(r); tex = C_Item and pc(C_Item.GetItemIconByID, r.item)
        elseif r.kind == "ammo" then count = ammoCount(); tex = pc(GetInventoryItemTexture, "player", ammoSlot()) or AMMO_TEXTURE
        elseif r.kind == "pet" or r.kind == "happiness" then tex = SI.Texture(playerClass == "HUNTER" and 883 or 688) end
        local spellKnown = not r.spell or CK.ResolveSpell(r.spell) ~= nil
        local due = CK.demo or (not dead and CK.ReminderDue(r, count, hasPet, happy, spellKnown))
        if r.kind == "pet" and playerClass == "HUNTER" and not (CK.ResolveSpell(883)) then due = CK.demo end
        if due and f then
            n = n + 1
            f:SetSpell(nil, tex or 134400)
            f.count:SetText(type(count) == "number" and count or "")
            if r.kind == "happiness" and happy then
                f.count:SetText(happy == 1 and "|cffff4040:(|r" or "|cffffd040:||r")
            end
            f:ClearAllPoints(); f:SetPoint("TOPLEFT", b, "TOPLEFT", (n - 1) * (db.reminderSize + 3), 0)
            if not f:IsShown() then f:Show(); f:Pop() end
            f:SetGlow(true, 1, 0.55, 0.15)
        elseif f then
            f:Hide(); f:SetGlow(false)
        end
    end
    b:SetSize(max(1, n) * (db.reminderSize + 3), db.reminderSize)
    b:SetShown(db.reminders and #(b.list or {}) > 0 and (n > 0 or CK.demo or HUD.editing))
end

----------------------------------------------------------------------
-- Build, refresh, visibility
----------------------------------------------------------------------
function CK:Rebuild()
    if not self.enabled then return end
    if inCombat() then self.pending = true; return end -- containers and layout are set up out of combat
    self.pending = nil
    local _, c = UnitClass("player")
    playerClass, kit = c, K[c]
    Anim.level = self.db.anim or "normal"
    self:BuildCooldowns()
    self:BuildProcs()
    self:BuildTarget()
    self:BuildTimers()
    self:BuildResource()
    self:BuildForms()
    self:BuildTotems()
    self:BuildReminders()
    if CK.demo then CK.FillDemo() end
    self:UpdateAlpha()
end

--- Pure: is timer bar `k` useful for spec focus `f`? Swing: not for healers and casters; five-second rule: not for melee
--- and tanks. No focus known: every bar.
function CK.BarForFocus(k, f)
    if not f or f == "auto" then return true end
    if k == "swing" then return f ~= "healer" and f ~= "caster" end
    if k == "fiveSec" then return f ~= "melee" and f ~= "tank" end
    return true
end

function CK.HasBar(k) for _, x in ipairs(kit and kit.bars or {}) do if x == k then return true end end return false end

function CK:UpdateAlpha()
    local a = (self.db.oocAlpha or 100) / 100
    local fight = inCombat() or CK.demo or HUD.editing
    if not fight and UnitExists and UnitExists("target") then
        local ok, att = pcall(UnitCanAttack, "player", "target")
        fight = not ok or not readable(att) or att
    end
    for _, b in pairs(box) do b:SetAlpha(fight and 1 or a) end
end

function CK:RefreshCooldowns() eachCD(function(f) f:UpdateCooldown(); f:UpdateCharges() end); for _, f in ipairs(reactIcons) do if f:IsShown() then f:UpdateCooldown() end end end

-- the ticker: usable / range tints and reactive spells (4 times a second, only what is shown)
function CK:Tick()
    if CK.demo then return end
    local tint = self.db.cdTint
    eachCD(function(f) if tint then f:UpdateUsable(true) end end)
    for _, f in ipairs(reactIcons) do if f:IsShown() then CK.UpdateReactive(f) end end
end

function CK:OnEnable()
    playerGUID = UnitGUID and UnitGUID("player")
    Anim.level = self.db.anim or "normal"
    self:Rebuild()
    self:StartTicker()
end

function CK:StartTicker()
    if self.ticking then return end
    self.ticking = true
    self:Every(0.25, function(s) s:Tick() end)
end

function CK:OnDisable()
    self.ticking = nil
    CK.demo = nil
    CK.autoAttacking = nil
    for _, b in pairs(box) do b:Hide() end
    for _, v in pairs(views) do if v.container then pcall(v.container.SetEnabled, v.container, false) end end
    if res.mw then pcall(res.mw.container.SetEnabled, res.mw.container, false) end
    if CW.ClassAlerts then CW.ClassAlerts.HideAll() end
end

function CK:OnOption(key)
    if not self.enabled then return end
    if key == "anim" then
        Anim.level = self.db.anim or "normal"
        local function reset(f) Anim.Reset(f); if f.fx then for _, t in pairs(f.fx) do if type(t) == "table" and t ~= f.fx.holder then Anim.Reset(t) end end end end
        for _, f in ipairs(cdIcons) do reset(f); if f.twGlow then f:SetGlow(true) end end
        for _, f in ipairs(reactIcons) do reset(f); if f.twGlow then f:SetGlow(true) end end
    end
    if key == "gallery" or key == "demo" then return end
    -- containers keyed by their entries survive a rebuild that keeps them; size changes rebuild them
    self:Rebuild()
end

local rebuildSoon
local function later(self)
    if rebuildSoon then return end
    rebuildSoon = true
    C_Timer.After(0.5, function() rebuildSoon = nil; CK.ForgetBook(); self:Rebuild() end)
end

CK:On("PLAYER_ENTERING_WORLD", function(self) playerGUID = UnitGUID and UnitGUID("player"); later(self) end)
CK:On("SPELLS_CHANGED", function(self) later(self) end)
CK:On("ACTIVE_TALENT_GROUP_CHANGED", function(self) later(self) end)
CK:On("PLAYER_TALENT_UPDATE", function(self) later(self) end)
CK:On("UPDATE_SHAPESHIFT_FORMS", function(self) later(self) end)
CK:On("UPDATE_SHAPESHIFT_FORM", function() CK.UpdateForms() end)
CK:On("SPELL_UPDATE_COOLDOWN", function(self) self:RefreshCooldowns(); CK.UpdateForms() end)
CK:On("SPELL_UPDATE_CHARGES", function(self) self:RefreshCooldowns() end)
CK:On("PLAYER_TOTEM_UPDATE", function(_, _, slot)
    if type(slot) == "number" then CK.UpdateTotem(slot, true) else for i = 1, 4 do CK.UpdateTotem(i) end end
end)
CK:On("PLAYER_TARGET_CHANGED", function(self)
    CK.UpdateTargetShown(); CK.UpdatePoints(); self:UpdateAlpha()
    if views.classTarget and views.classTarget.fallback then refreshFallback(views.classTarget) end
end)
CK:On("UNIT_POWER_FREQUENT", function(self, _, unit, ptype)
    if unit ~= "player" then return end
    if ptype == "COMBO_POINTS" or res.kind == "combo" then CK.UpdatePoints() end
    if ptype == "ENERGY" and res.bars and res.bars.energy and res.bars.energy.wanted then
        local ok, e = pcall(UnitPower, "player", 3)
        if ok and readable(e) and type(e) == "number" then
            if res.energy and e > res.energy + 15 then CK.StartBar("energy", 2, nil, true) end -- a natural tick is +20
            res.energy = e
        end
    end
end)
CK:On("UNIT_AURA", function(_, _, unit)
    if unit == "player" then
        for _, n in ipairs({ "classProcs", "classTimers", "classStates" }) do if views[n] and views[n].fallback then refreshFallback(views[n]) end end
    elseif unit == "target" and views.classTarget and views.classTarget.fallback then refreshFallback(views.classTarget) end
end)
CK:On("UNIT_SPELLCAST_SUCCEEDED", function(self, _, unit, _, spellID)
    if unit ~= "player" or not res.bars then return end
    local auto = false
    pcall(function() auto = spellID == 75 end)
    if auto then CK.StartBar("autoShot", rangedSpeed(), 1 - 0.5 / (rangedSpeed() or 2)); return end
    if res.bars.swing and res.bars.swing.wanted and isNextMelee(spellID) then CK.StartBar("swing", mainSpeed(), nil, true) end
    if res.bars.fiveSec and res.bars.fiveSec.wanted then
        local mana = costsMana(spellID)
        if mana == nil then -- cost unreadable: any cast of a mana user in mana form
            local ok, pt = pcall(UnitPowerType, "player")
            mana = ok and readable(pt) and pt == 0
        end
        if mana then CK.StartBar("fiveSec", 5) end
    end
end)
CK:On("BAG_UPDATE_DELAYED", function() CK.UpdatePoints(); CK.UpdateReminders() end)
CK:On("UNIT_INVENTORY_CHANGED", function(_, _, unit) if unit == "player" then CK.UpdateReminders() end end)
CK:On("UNIT_PET", function(_, _, unit) if unit == "player" then CK.UpdateReminders() end end)
CK:On("UNIT_HAPPINESS", function() CK.UpdateReminders() end)
CK:On("PET_UI_UPDATE", function() CK.UpdateReminders() end)
CK:On("PLAYER_REGEN_DISABLED", function(self)
    if CK.demo then CK.SetDemo(false) end
    self:UpdateAlpha()
    for _, f in ipairs(remIcons) do if f:IsShown() then f:Shake() end end
end)
CK:On("PLAYER_REGEN_ENABLED", function(self)
    if self.pending then self:Rebuild() end
    self:UpdateAlpha(); CK.UpdateReminders()
end)
CK:On("PLAYER_ENTER_COMBAT", function()
    CK.autoAttacking = true
    if res.bars and res.bars.swing and res.bars.swing.wanted then CK.StartBar("swing", mainSpeed(), nil, true) end
end)
CK:On("PLAYER_LEAVE_COMBAT", function() CK.autoAttacking = nil end)
CK:On("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", function(_, _, spellID) CK.OverlayGlow(spellID, true) end)
CK:On("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", function(_, _, spellID) CK.OverlayGlow(spellID, false) end)

--- The game lights a spell (its own proc glow): our icons of that spell glow too.
function CK.OverlayGlow(spellID, on)
    local name = SI.Name(spellID)
    local seen = CK.probe.overlay
    if #seen < 40 then seen[#seen + 1] = format("%s %s (%s)", on and "show" or "hide", tostring(name), readable(spellID) and tostring(spellID) or "secret") end
    local function match(f)
        if not f.spell then return false end
        local same = false
        pcall(function() same = f.spell == spellID end)
        return same or (name ~= nil and SI.Name(f.spell) == name)
    end
    eachCD(function(f) if match(f) then f:SetGlow(on); if on then f:Pop() end end end)
    for _, f in ipairs(reactIcons) do
        if f:IsShown() and match(f) and on then f:Pop(); if f.edge and CW.ClassAlerts then CW.ClassAlerts.Proc(f.key, true, SI.Texture(f.spell)) end end
        if f:IsShown() and match(f) and not on and f.edge and CW.ClassAlerts then CW.ClassAlerts.Proc(f.key, false) end
    end
end

-- HUD editing (or the game's Edit Mode) shows the widgets that only appear in a fight, to place them
if hooksecurefunc then hooksecurefunc(HUD, "SetEditing", function() if CK.enabled and not inCombat() then CK:Rebuild() end end) end
if CW.Specs and CW.Specs.Listen then CW.Specs.Listen(function() if CK.enabled then later(CK) end end) end

----------------------------------------------------------------------
-- Demo: sample content in every widget (placing them), gone in combat
----------------------------------------------------------------------
local demoIcons = {}
local function demoIcon(parent, i, size, tex)
    local f = demoIcons[parent] and demoIcons[parent][i]
    if not f then
        demoIcons[parent] = demoIcons[parent] or {}
        f = SI.New(parent, size)
        demoIcons[parent][i] = f
    end
    f:SetIconSize(size)
    f:SetSpell(nil, tex)
    f:SetAlpha(1)
    f:Show()
    return f
end

local function sampleTextures(section, n)
    local out = {}
    for _, e in ipairs(kit and kit[section] or {}) do
        local t = SI.Texture(e.id or (e.ids and e.ids[1]))
        if t then out[#out + 1] = t end
        if #out >= n then break end
    end
    while #out < n do out[#out + 1] = 134400 end -- question mark
    return out
end

function CK.FillDemo()
    local db = CK.db
    local now = GetTime and GetTime() or 0
    local p = box.classProcs and box.classProcs.area
    if p then
        local t = sampleTextures("procs", 2)
        local offs = CK.Offsets(2, db.procSize, 6, "center")
        for i = 1, 2 do
            local f = demoIcon(p, i, db.procSize, t[i])
            f:ClearAllPoints(); f:SetPoint("CENTER", p, "CENTER", offs[i][1], offs[i][2])
            f:SetGlow(true); f:Pop()
            if i == 2 then pcall(f.cd.SetCooldown, f.cd, now, 12) end
        end
    end
    local tb = box.classTarget
    if tb then
        local t = sampleTextures("target", 3)
        for i = 1, 3 do
            local f = demoIcon(tb, i, db.targetSize, t[i])
            f:ClearAllPoints(); f:SetPoint("TOPLEFT", tb, "TOPLEFT", (i - 1) * (db.targetSize + 3), 0)
            pcall(f.cd.SetCooldown, f.cd, now, 10 + i * 5)
            f:SetMissing(i == 3)
        end
        tb:SetSize(3 * (db.targetSize + 3), db.targetSize)
        tb:Show()
    end
    local tm = box.classTimers
    if tm then
        local t = sampleTextures("timers", 2)
        for i = 1, 2 do
            local f = demoIcon(tm, i, db.timerHeight, t[i])
            f:ClearAllPoints(); f:SetPoint("TOPLEFT", tm, "TOPLEFT", 0, -(i - 1) * (db.timerHeight + 3))
            pcall(f.cd.SetCooldown, f.cd, now, 20)
        end
        tm:Show()
    end
    for i, f in ipairs(cdIcons) do if f:IsShown() and i % 3 == 0 then pcall(f.cd.SetCooldown, f.cd, now, 6 + i) end end
    for _, f in ipairs(reactIcons) do if f:IsShown() then f:SetAlpha(1) end end
    if res.pips then for i, pip in ipairs(res.pips) do if pip:IsShown() then pip:SetValue(3) end end; pcall(res.full.SetValue, res.full, 3) end
    if res.bars then for k, bar in pairs(res.bars) do if bar.wanted then CK.StartBar(k, k == "fiveSec" and 5 or 2.5, k == "autoShot" and 0.8 or nil, k == "energy") end end end
    for _, b in pairs(box) do b:SetAlpha(1) end
    CK.UpdateTargetShown()
    CK.UpdateReminders()
end

function CK.SetDemo(on)
    CK.demo = on and true or nil
    if not on then for _, list in pairs(demoIcons) do for _, f in ipairs(list) do f:Hide(); f:SetGlow(false) end end end
    if CK.enabled then CK:Rebuild() end
end

----------------------------------------------------------------------
-- Settings editor: what is tracked for your class (one switch per entry)
----------------------------------------------------------------------
local SECTION_TITLES
local function sectionTitles()
    SECTION_TITLES = SECTION_TITLES or {
        { "cooldowns", L["Cooldown bar"] }, { "reactive", L["Reactive spells"] }, { "procs", L["Procs"] }, { "timers", L["Timers"] },
        { "target", L["Debuffs on the target"] }, { "states", L["Forms and states"] },
    }
    return SECTION_TITLES
end

function CK.BuildEditor(B, m)
    local _, c = UnitClass("player")
    local k = K[c]
    if not k then return end
    local names = LOCALIZED_CLASS_NAMES_MALE
    for _, st in ipairs(sectionTitles()) do
        local section, title = st[1], st[2]
        if k[section] and #k[section] > 0 then
            B:section(format("%s (%s)", title, names and names[c] or c))
            for _, e in ipairs(k[section]) do
                local id = e.id or (e.ids and e.ids[1])
                local label = SI.Name(id) or e.name
                local key = K.Key(section, e)
                local hint = (section == "cooldowns" or section == "reactive") and (CK.ResolveSpell(id) and L["Shown when you know the spell."] or L["Not in your spell book: hidden."]) or nil
                B:row(label, hint, function(rw)
                    local cb = Theme.CreateCheckbox(rw, nil, function(on)
                        m.db.off[c] = m.db.off[c] or {}
                        m.db.off[c][key] = (not on) or nil
                        m:Changed("off")
                    end)
                    cb:SetPoint("RIGHT", 0, 0)
                    cb:SetChecked(not (m.db.off[c] and m.db.off[c][key]))
                    return cb
                end)
            end
        end
    end
end
CK.def.extra = CK.BuildEditor

----------------------------------------------------------------------
-- Gallery: every animation on sample icons (/tw anim)
----------------------------------------------------------------------
local gallery
function CK.ShowGallery()
    if gallery then gallery:SetShown(not gallery:IsShown()); return end
    local cat = Anim.Catalogue()
    local cols, cw, ch = 4, 190, 150
    local f = CreateFrame("Frame", "TemperedWorksAnimGallery", UIParent, "BackdropTemplate")
    gallery = f
    f:SetSize(cols * cw + 24, math.ceil(#cat / cols) * ch + 70)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "gold") end
    if Theme.CloseOnEscape then Theme.CloseOnEscape(f) end
    local title = Theme.CreateTitle(f, 18, "goldBright")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText(L["Animation gallery"])
    local close = Theme.CreateButton(f, 24, 24, "")
    close:SetPoint("TOPRIGHT", -10, -10)
    Theme.CreateIcon(close, "cross", 12, "text"):SetPoint("CENTER")
    close:SetScript("OnClick", function() f:Hide() end)
    local _, c = UnitClass("player")
    local sample = {}
    for _, e in ipairs(K[c] and K[c].cooldowns or {}) do local t = SI.Texture(e.id); if t then sample[#sample + 1] = t end end
    f.cells = {}
    for i, it in ipairs(cat) do
        local key, name, desc = it[1], it[2], it[3]
        local cell = CreateFrame("Frame", nil, f, "BackdropTemplate")
        cell:SetSize(cw - 8, ch - 8)
        cell:SetPoint("TOPLEFT", 12 + ((i - 1) % cols) * cw, -46 - floor((i - 1) / cols) * ch)
        Theme.ApplyBackdrop(cell, "bgRow", "border")
        local t = Theme.CreateFontString(cell, 12, "goldBright"); t:SetPoint("TOPLEFT", 8, -6); t:SetText(name)
        local d = Theme.CreateFontString(cell, 10, "muted"); d:SetPoint("BOTTOMLEFT", 8, 30); d:SetPoint("BOTTOMRIGHT", -8, 30)
        d:SetJustifyH("LEFT"); d:SetText(desc)
        local icon = SI.New(cell, 40)
        icon:SetSpell(nil, sample[(i - 1) % max(1, #sample) + 1] or 134400)
        icon:SetPoint("CENTER", 0, 12)
        icon:Show()
        local pips
        if key == "stack" or key == "full" then
            icon:Hide()
            pips = CreateFrame("Frame", nil, cell)
            pips:SetSize(120, 10); pips:SetPoint("CENTER", 0, 12)
            pips.p = {}
            for j = 1, 5 do
                local p = newBar(pips, 10); p:SetSize(21, 10); p:SetPoint("LEFT", (j - 1) * 24.5, 0)
                p:SetMinMaxValues(j - 1, j); p:SetValue(j <= 3 and 3 or 0); p:SetStatusBarColor(Anim.GlowColor())
                pips.p[j] = p
            end
            pips.full = newBar(pips, 14); pips.full:SetBackdrop(nil)
            pips.full:SetPoint("TOPLEFT", -2, 2); pips.full:SetPoint("BOTTOMRIGHT", 2, -2)
            pips.full:SetStatusBarTexture(Theme.ClassArt("full")); pips.full:SetStatusBarColor(Anim.GlowColor())
            pcall(function() pips.full:GetStatusBarTexture():SetBlendMode("ADD") end)
            pips.full:SetMinMaxValues(4, 5); pips.full:SetValue(0)
        end
        local ghost = SI.New(cell, 40); ghost:SetPoint("CENTER", 0, 12); ghost:SetSpell(nil, icon.tex:GetTexture())
        local function play()
            if key == "popIn" then icon:Pop()
            elseif key == "ready" then icon:Ready()
            elseif key == "glow" then icon:SetGlow(not icon.twGlow)
            elseif key == "urgent" then icon:SetGlow(true); icon:SetUrgent(not icon.twUrgent)
            elseif key == "stack" then
                local v = (pips.v or 3) % 5 + 1; pips.v = v
                for j = 1, 5 do pips.p[j]:SetValue(v) end
                Anim.Play(pips.p[v], "stack")
            elseif key == "full" then
                pips.on = not pips.on
                for j = 1, 5 do pips.p[j]:SetValue(pips.on and 5 or 3) end
                pips.full:SetValue(pips.on and 5 or 0)
                Anim.Loop(pips.full, "full", pips.on)
            elseif key == "consume" then
                icon:Hide(); Anim.Consume(ghost)
                C_Timer.After(0.8, function() icon:Show(); icon:Pop() end)
            elseif key == "shake" then icon:Shake()
            elseif key == "slam" then Anim.Slam(icon)
            elseif key == "wave" then Anim.Wave(icon)
            elseif key == "edge" then if CW.ClassAlerts then CW.ClassAlerts.Test() end end
        end
        local btn = Theme.CreateButton(cell, 80, 22, L["Play"])
        btn:SetPoint("BOTTOM", 0, 6)
        btn:SetScript("OnClick", play)
        f.cells[i] = { key = key, play = play }
    end
    f:Show()
end

----------------------------------------------------------------------
-- Probe: what this client does (/tw classprobe), kept in TemperedWorksDB.classProbe to send back
----------------------------------------------------------------------
local function has(path)
    local t = _G
    for part in path:gmatch("[^%.]+") do if type(t) ~= "table" then return false end t = t[part] end
    return t ~= nil
end

function CK.Probe(say)
    local out = {}
    local function line(...) out[#out + 1] = format(...) end
    local _, c = UnitClass("player")
    line("class %s, focus %s, kit %s, anim %s", tostring(c), tostring(focus()), K[c] and "yes" or "no", tostring(Anim.level))
    for _, fn in ipairs({ "C_Spell.GetSpellCooldownDuration", "C_Spell.IsSpellUsable", "C_Spell.IsSpellInRange", "C_Spell.GetSpellCharges",
        "C_Spell.GetSpellPowerCost", "C_Spell.GetSpellName", "C_CurveUtil.EvaluateColorFromBoolean", "C_CurveUtil.EvaluateColorValueFromBoolean",
        "C_UnitAuras.GetPlayerAuraBySpellID", "C_UnitAuras.GetUnitAuraBySpellID", "GetShapeshiftFormInfo", "GetNumShapeshiftForms", "GetTotemInfo",
        "GetTotemDuration", "GetPetHappiness", "GetComboPoints", "UnitAttackSpeed", "UnitRangedDamage", "CombatLogGetCurrentEventInfo",
        "GetInventoryItemCount", "GetInventorySlotInfo", "C_Item.GetItemIconByID", "C_CooldownViewer.IsCooldownViewerAvailable",
        "C_SpellActivationOverlay.IsSpellOverlayed", "SpellActivationOverlayFrame", "C_Engraving", "issecretvalue" }) do
        line("%s %s", has(fn) and "present" or "ABSENT", fn)
    end
    if has("C_CooldownViewer.IsCooldownViewerAvailable") then
        local ok, a, why = pcall(C_CooldownViewer.IsCooldownViewerAvailable)
        line("cooldown viewer: %s %s %s", tostring(ok), tostring(a), tostring(why))
    end
    -- the spells of the kit
    for _, section in ipairs({ "cooldowns", "reactive" }) do
        for _, e in ipairs(K[c] and K[c][section] or {}) do
            local cast, name = CK.ResolveSpell(e.id)
            line("%s %s (%d): %s, client name %s", section, e.name, e.id, cast and ("known as " .. cast) or "not known", tostring(name))
        end
    end
    for _, section in ipairs({ "procs", "timers", "target", "states" }) do
        for _, e in ipairs(K[c] and K[c][section] or {}) do
            local n, set = 0, CK.AuraSet(e.ids)
            for _ in pairs(set) do n = n + 1 end
            line("%s %s: %d ids, client name %s", section, e.name, n, tostring(SI.Name(e.ids[1])))
        end
    end
    -- secrecy of the answers right now
    local e1 = K[c] and K[c].cooldowns and K[c].cooldowns[1]
    if e1 and C_Spell and C_Spell.IsSpellUsable then
        local ok, u = pcall(C_Spell.IsSpellUsable, CK.ResolveSpell(e1.id) or e1.id)
        line("IsSpellUsable(%s): ok %s, %s, secret %s, in combat %s", e1.name, tostring(ok), type(u), tostring(secret(u)), tostring(inCombat() and true or false))
    end
    if e1 and C_Spell and C_Spell.GetSpellCooldown then
        local ok, cd = pcall(C_Spell.GetSpellCooldown, CK.ResolveSpell(e1.id) or e1.id)
        local fields = {}
        if ok and type(cd) == "table" then for kk, vv in pairs(cd) do fields[#fields + 1] = kk .. "=" .. (secret(vv) and "secret" or tostring(vv)) end end
        line("GetSpellCooldown(%s): %s", e1.name, ok and table.concat(fields, ", ") or "error")
    end
    if GetNumShapeshiftForms then
        local ok, n = pcall(GetNumShapeshiftForms)
        line("forms: %s", tostring(ok and n))
        for i = 1, (ok and type(n) == "number" and n or 0) do
            local ok2, icon, active, castable, sid = pcall(GetShapeshiftFormInfo, i)
            line("  form %d: ok %s, icon %s, active %s, spell %s", i, tostring(ok2), tostring(icon), tostring(active), tostring(sid))
        end
    end
    if GetTotemInfo then for i = 1, 4 do local ok, have, name = pcall(GetTotemInfo, i); line("totem %d: ok %s, have %s, %s", i, tostring(ok), tostring(have), tostring(name)) end end
    line("attack speed %s, ranged %s", tostring(mainSpeed()), tostring(rangedSpeed()))
    if GetPetHappiness then local ok, h = pcall(GetPetHappiness); line("pet happiness: %s %s", tostring(ok), tostring(h)) end
    line("ammo count: %s", tostring(ammoCount()))
    line("auto-attack: %s (swing bar estimated, combat log protected)", tostring(CK.autoAttacking))
    line("aura slots made %d, show/hide hooks seen %d, duration bar %s", CK.probe.slots, CK.probe.hooks, tostring(CK.probe.durationBar))
    for _, s in ipairs(CK.probe.slotErrors) do line("slot error: %s", s) end
    for _, s in ipairs(CK.probe.notes) do line("note: %s", s) end
    for _, s in ipairs(CK.probe.overlay) do line("overlay %s", s) end
    local ag = UIParent and UIParent.CreateAnimationGroup and select(2, pcall(UIParent.CreateAnimationGroup, UIParent))
    if type(ag) == "table" then
        local ok, sc = pcall(ag.CreateAnimation, ag, "Scale")
        line("Scale animation: %s, SetScaleFrom %s, SetFromScale %s", tostring(ok), tostring(ok and sc.SetScaleFrom ~= nil), tostring(ok and sc.SetFromScale ~= nil))
        local ok2 = pcall(ag.CreateAnimation, ag, "Rotation")
        local ok3 = pcall(ag.CreateAnimation, ag, "FlipBook")
        line("Rotation animation %s, FlipBook %s", tostring(ok2), tostring(ok3))
    end
    if CW.db then CW.db.classProbe = out end
    for _, s in ipairs(out) do say(s) end
    say(L["Kept in the saved variables (TemperedWorksDB.classProbe) after /reload."])
    return out
end

CW.Modules.RegisterCommand(CK, "classprobe", function(_, _, _, say) CK.Probe(say) end)
CW.Modules.RegisterCommand(CK, "anim", function() CK.ShowGallery() end)
CW.Modules.RegisterCommand(CK, "class", function(_, arg, _, say)
    if arg == "demo" then CK.SetDemo(not CK.demo); say(CK.demo and L["Class kit samples shown."] or L["Class kit samples hidden."])
    elseif arg == "probe" then CK.Probe(say)
    else say(L["/tw class demo: samples in every widget; /tw classprobe: what this client allows; /tw anim: the animation gallery."]) end
end)
