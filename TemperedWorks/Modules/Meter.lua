local ADDON_NAME, CW = ...
local L = CW.L

-- Meter: any number of damage-meter windows read from the game's own C_DamageMeter (Blizzard counts, we display).
-- This file is the data layer (metrics, scopes, segments, the instance aggregate, spells, deaths, play context) and the
-- window settings; MeterWindow.lua draws the windows, MeterConfig.lua is the settings window, MeterRecap.lua the full
-- combat recap.
--
-- Hard rule of this client: in combat every amount (and maybe names) is a *secret value*. Addon code may not compare,
-- add or sort them, only hand them to display APIs (FontString:SetText, StatusBar:SetValue/SetMinMaxValues,
-- AbbreviateNumbers, BreakUpLargeNumbers). Blizzard returns the sources already sorted, so the live view keeps their
-- order; percentages, totals, our own sorting and the instance aggregate only exist when the values are readable
-- (out of combat).
local format, floor, max, min = string.format, math.floor, math.max, math.min

local P = CW.Modules.Register("Meter", {
    category = "combat",
    title = L["Damage meter"],
    desc = L["As many damage meter windows as you want (damage, healing, interrupts, deaths...), per-mode layouts for solo, group and raid, segment or whole-instance numbers, details on hover and a full combat recap."],
    icon = "role_melee",
    defaults = { autoResetInstance = "ask", combatHideDelay = 5, updateRate = 0.3, rateSpan = "active" },
    options = {
        { key = "configure", basic = true, group = L["Windows"], type = "action", label = L["Meter windows"], button = L["Configure..."],
          hint = L["Add, remove and customise the meter windows (what they show, in which mode, their look)."],
          run = function() if CW.MeterConfig then CW.MeterConfig.Open() end end },
        { key = "recap", basic = true, group = L["Windows"], type = "action", label = L["Combat recap"], button = L["Open"],
          hint = L["Every segment and every metric in one table, with spells and deaths per player."],
          run = function() if CW.MeterRecap then CW.MeterRecap.Open() end end },
        { key = "autoResetInstance", basic = true, group = L["Tracking"], type = "choice", label = L["New instance"],
          hint = L["What to do with the numbers when you enter a different dungeon or raid."],
          choices = { { "ask", L["Ask (notification)"] }, { "always", L["Reset automatically"] }, { "never", L["Keep everything"] } } },
        { key = "combatHideDelay", group = L["Tracking"], type = "number", min = 0, max = 60, label = L["Hide delay after combat (s)"],
          hint = L["For windows shown only in combat: how long they stay after the fight."] },
        { key = "updateRate", group = L["Tracking"], type = "choice", label = L["Refresh rate"],
          hint = L["How often the windows redraw during a fight."],
          choices = { { 0.2, L["Fast (0.2 s)"] }, { 0.3, L["Normal (0.3 s)"] }, { 0.5, L["Light (0.5 s)"] }, { 1, L["Eco (1 s)"] } } },
    },
})
CW.Meter = P

----------------------------------------------------------------------
-- Secret values
----------------------------------------------------------------------
--- True when `v` cannot be compared or computed with (a secret value of this client).
local function secret(v)
    if v == nil then return false end
    if issecretvalue then
        local ok, s = pcall(issecretvalue, v)
        if ok then return s and true or false end
    end
    if type(v) ~= "number" then return false end
    return not pcall(function() return v >= 0 end)
end
P.IsSecret = secret

--- A plain number, or nil when the value is secret or missing.
local function plain(v)
    if type(v) == "number" and not secret(v) then return v end
    return nil
end
P.Plain = plain

--- A flag that may be secret: true only when it can be read and is set.
function P.Truthy(v)
    if v == nil or secret(v) then return false end
    return v and true or false
end

--- Text for a number: "short" = 12.3K (AbbreviateNumbers), "full" = 12 345 (BreakUpLargeNumbers). Works with secrets.
function P.Format(n, style, rate)
    if n == nil then return "" end
    local p = plain(n)
    if p then n = floor(p + 0.5) -- whole numbers only (rates come with decimals)
    elseif rate and C_StringUtil and C_StringUtil.RoundToNearestString then
        -- a secret rate cannot be rounded by us: the game rounds it (no abbreviation then)
        local ok, t = pcall(C_StringUtil.RoundToNearestString, n)
        if ok and t then return t end
    end
    local f = style == "full" and BreakUpLargeNumbers or AbbreviateNumbers or BreakUpLargeNumbers
    if f then
        local ok, t = pcall(f, n)
        if ok and t then return t end
    end
    if p then
        if style ~= "full" then
            if p >= 1e6 then return format("%.2fM", p / 1e6) elseif p >= 1e4 then return format("%.1fK", p / 1e3) end
        end
        return tostring(n)
    end
    local ok, t = pcall(format, "%d", n)
    return ok and t or "?"
end

--- Join texts that may be secret: a part the client refuses to concatenate is left out instead of raising an error.
function P.Cat(...)
    local out = ""
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v ~= nil then
            local ok, r = pcall(function() return out .. v end)
            if ok then out = r end
        end
    end
    return out
end

--- string.format that survives secret arguments ("?" in their place).
function P.Fmt(fmt, ...)
    local ok, r = pcall(format, fmt, ...)
    if ok then return r end
    local args = { ... }
    for i = 1, select("#", ...) do if secret(args[i]) then args[i] = "?" end end
    ok, r = pcall(format, fmt, unpack(args, 1, select("#", ...)))
    return ok and r or fmt
end

--- "1:42" for 102 seconds (plain numbers only).
function P.Clock(sec)
    sec = plain(sec)
    if not sec then return "" end
    sec = floor(sec + 0.5)
    if sec >= 3600 then return format("%d:%02d:%02d", floor(sec / 3600), floor(sec % 3600 / 60), sec % 60) end
    return format("%d:%02d", floor(sec / 60), sec % 60)
end

----------------------------------------------------------------------
-- Metrics
----------------------------------------------------------------------
-- key, Enum.DamageMeterType name, label, short label, kind ("amount" has a per-second rate, "count" does not),
-- sort by rate, colour key used when bars are coloured per metric.
local METRICS = {
    { key = "damage", enum = "DamageDone", label = L["Damage done"], short = L["Damage"], kind = "amount", color = "orange" },
    { key = "dps", enum = "Dps", label = L["DPS"], short = L["DPS"], kind = "amount", rate = true, color = "orange" },
    { key = "healing", enum = "HealingDone", label = L["Healing done"], short = L["Healing"], kind = "amount", color = "green" },
    { key = "hps", enum = "Hps", label = L["HPS"], short = L["HPS"], kind = "amount", rate = true, color = "green" },
    { key = "absorbs", enum = "Absorbs", label = L["Absorbs"], short = L["Absorbs"], kind = "amount", color = "restedText" },
    { key = "taken", enum = "DamageTaken", label = L["Damage taken"], short = L["Taken"], kind = "amount", color = "remaining" },
    { key = "avoidable", enum = "AvoidableDamageTaken", label = L["Avoidable damage taken"], short = L["Avoidable"], kind = "amount", color = "remaining" },
    { key = "interrupts", enum = "Interrupts", label = L["Interrupts"], short = L["Interrupts"], kind = "count", color = "yellow" },
    { key = "dispels", enum = "Dispels", label = L["Dispels"], short = L["Dispels"], kind = "count", color = "rested" },
    { key = "deaths", enum = "Deaths", label = L["Deaths"], short = L["Deaths"], kind = "deaths", color = "muted" },
    { key = "enemy", enum = "EnemyDamageTaken", label = L["Enemy damage taken"], short = L["Enemies"], kind = "amount", color = "orange" },
}
P.METRICS = METRICS
local byKey = {}
for _, m in ipairs(METRICS) do byKey[m.key] = m end
function P.Metric(key) return byKey[key] or METRICS[1] end

--- The metrics this client knows (Enum.DamageMeterType carries the name); all of them when the enum is missing (tests).
function P.AvailableMetrics()
    local E = Enum and Enum.DamageMeterType
    local out = {}
    for _, m in ipairs(METRICS) do
        if not E or E[m.enum] ~= nil then out[#out + 1] = m end
    end
    return out
end

local function metricType(m)
    local E = Enum and Enum.DamageMeterType
    return E and E[m.enum]
end

----------------------------------------------------------------------
-- Availability
----------------------------------------------------------------------
--- true, or false and why the game's damage meter cannot be used (shown in the windows).
function P:Available()
    local dm = C_DamageMeter
    if not (dm and dm.GetCombatSessionFromType and Enum and Enum.DamageMeterType and Enum.DamageMeterSessionType) then
        return false, L["This client has no built-in damage meter (C_DamageMeter)."]
    end
    if dm.IsDamageMeterAvailable then
        local ok, yes, why = pcall(dm.IsDamageMeterAvailable)
        if ok and yes == false then return false, (type(why) == "string" and why ~= "" and why) or L["The game says the damage meter is not available."] end
    end
    return true
end

----------------------------------------------------------------------
-- Play context (solo / group / raid)
----------------------------------------------------------------------
P.MODES = { { "solo", L["Solo"] }, { "party", L["Group"] }, { "raid", L["Raid"] } }

function P.ContextFrom(inRaid, inGroup)
    if inRaid then return "raid" elseif inGroup then return "party" end
    return "solo"
end

function P:Context()
    return P.ContextFrom(IsInRaid and IsInRaid() or false, IsInGroup and IsInGroup() or false)
end

function P:InCombat()
    if self.forceCombat ~= nil then return self.forceCombat end
    return (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player")) or false
end

----------------------------------------------------------------------
-- Scopes and segments
----------------------------------------------------------------------
-- A window's scope: "current" (the fight going on, or the last one), "overall" (everything since the last reset),
-- "instance" (every fight of the dungeon/raid you are in, summed by us out of combat), or a segment id (number) picked
-- from the history.
P.SCOPES = { { "current", L["Current fight"] }, { "overall", L["Overall"] }, { "instance", L["This instance"] } }

function P.ScopeLabel(scope)
    for _, s in ipairs(P.SCOPES) do if s[1] == scope then return s[2] end end
    if type(scope) == "number" then
        for _, s in ipairs(P:Segments()) do if s.id == scope then return s.name end end
        return format(L["Fight #%d"], scope)
    end
    return L["Current fight"]
end

--- Fights the game keeps, newest first: { id, name, duration }.
function P:Segments()
    local dm = C_DamageMeter
    local out = {}
    if not (dm and dm.GetAvailableCombatSessions) then return out end
    local ok, list = pcall(dm.GetAvailableCombatSessions)
    if not (ok and type(list) == "table") then return out end
    for _, s in ipairs(list) do
        local id = plain(s.sessionID)
        if id then
            local name = s.name
            if type(name) ~= "string" or secret(name) or name == "" then name = format(L["Fight #%d"], id) end
            out[#out + 1] = { id = id, name = name, duration = plain(s.durationSeconds) }
        end
    end
    table.sort(out, function(a, b) return a.id > b.id end)
    return out
end

local function sessionType(name)
    local E = Enum and Enum.DamageMeterSessionType
    return E and E[name]
end

--- Raw session table for a scope (not "instance") and a metric, or nil.
function P:RawSession(scope, m)
    local dm, ty = C_DamageMeter, metricType(m)
    if not (dm and ty) then return nil end
    local ok, s
    if type(scope) == "number" then
        if not dm.GetCombatSessionFromID then return nil end
        ok, s = pcall(dm.GetCombatSessionFromID, scope, ty)
    else
        local st = sessionType(scope == "overall" and "Overall" or "Current")
        if st == nil then return nil end
        ok, s = pcall(dm.GetCombatSessionFromType, st, ty)
    end
    if ok and type(s) == "table" then return s end
    return nil
end

local function sourceKey(s)
    local g = s.sourceGUID
    if g ~= nil and not secret(g) and g ~= "" then return g end
    local c = plain(s.sourceCreatureID)
    if c then return "npc:" .. c end
    local n = s.name
    if n ~= nil and not secret(n) then return "name:" .. tostring(n) end
    return nil
end

-- A name for sorting ties: names can be secret even out of combat (players who left the group), and a secret string
-- cannot be compared. Those sort as "".
local function sortName(n)
    if type(n) ~= "string" or secret(n) then return "" end
    return n
end

local function entryFrom(s)
    return {
        key = sourceKey(s), guid = s.sourceGUID, creatureID = s.sourceCreatureID,
        name = s.name, class = s.classFilename, specIcon = s.specIconID,
        total = s.totalAmount or 0, ps = s.amountPerSecond, me = s.isLocalPlayer,
        deathRecapID = s.deathRecapID, deathTime = s.deathTimeSeconds, display = s.sourceDisplayType,
    }
end

--- Sort entries best first and fill pct when every value is readable. Returns whether it could.
local function finish(snap, m)
    local list, total, top = snap.list, 0, 0
    for _, e in ipairs(list) do
        local v = plain(m.rate and e.ps or e.total)
        if not v then snap.secret = true; return false end
    end
    table.sort(list, function(a, b)
        local va, vb = plain(m.rate and a.ps or a.total) or 0, plain(m.rate and b.ps or b.total) or 0
        if va ~= vb then return va > vb end
        return sortName(a.name) < sortName(b.name)
    end)
    for _, e in ipairs(list) do
        local t = plain(e.total) or 0
        total = total + t
        if t > top then top = t end
    end
    for _, e in ipairs(list) do e.pct = total > 0 and (plain(e.total) or 0) / total or nil end
    snap.total, snap.max = total, top
    return true
end

--- What a window shows: { list = entries (best first), max, total, duration, secret, stale, scope, metric, empty, err }.
--- Entries: { key, guid, name, class, specIcon, total, ps, pct, me, deathRecapID, deathTime }.
function P:Snapshot(scope, metricKey)
    local m = P.Metric(metricKey)
    local snap = { list = {}, scope = scope, metric = m.key }
    local ok, why = self:Available()
    if not ok then snap.err = why; return snap end
    if scope == "instance" then return self:InstanceSnapshot(m) end
    local s = self:RawSession(scope, m)
    if not s then snap.empty = true; return snap end
    for _, src in ipairs(s.combatSources or {}) do snap.list[#snap.list + 1] = entryFrom(src) end
    snap.max = s.maxAmount
    snap.duration = s.durationSeconds
    if snap.duration == nil and type(scope) ~= "number" and C_DamageMeter.GetSessionDurationSeconds then
        local st = sessionType(scope == "overall" and "Overall" or "Current")
        local okd, d = pcall(C_DamageMeter.GetSessionDurationSeconds, st)
        if okd then snap.duration = d end
    end
    snap.secret = secret(s.maxAmount) or secret(s.totalAmount)
    if not snap.secret then
        finish(snap, m)
        local mx = plain(s.maxAmount)
        if mx and mx > 0 and not m.rate then snap.max = mx end
    else
        snap.total = s.totalAmount -- secret: display only
    end
    snap.empty = #snap.list == 0
    return snap
end

--- The player's own entry of a metric in a scope (personal view), or nil.
function P:Mine(scope, metricKey)
    local snap = self:Snapshot(scope, metricKey)
    for _, e in ipairs(snap.list) do
        if P.Truthy(e.me) then return e, snap end
    end
    return nil, snap
end

----------------------------------------------------------------------
-- Instance aggregate (out of combat)
----------------------------------------------------------------------
-- Every segment that ends while you are in an instance is filed under it; the "This instance" scope sums those segments
-- per player. Summing needs readable numbers: during a fight the last sum stays on screen (marked stale).
local function instanceKeyNow()
    if not (IsInInstance and IsInInstance()) then return "world", L["Open world"] end
    if not GetInstanceInfo then return "instance", L["Instance"] end
    local name, _, difficulty, diffName, _, _, _, instanceID = GetInstanceInfo()
    local key = tostring(instanceID or name) .. ":" .. tostring(difficulty or 0)
    local label = name or L["Instance"]
    if type(diffName) == "string" and diffName ~= "" then label = label .. " (" .. diffName .. ")" end
    return key, label
end
P.InstanceKeyNow = instanceKeyNow

function P:InstanceState()
    self.inst = self.inst or { key = nil, label = "", sessions = {}, cache = {}, version = 0 }
    return self.inst
end

--- Called on zone changes: a different instance starts a new record (and may reset, setting autoResetInstance).
function P:CheckInstance()
    local st = self:InstanceState()
    local key, label = instanceKeyNow()
    if st.key == key then return false end
    local wasSet = st.key ~= nil
    st.key, st.label, st.sessions, st.cache, st.version = key, label, {}, {}, st.version + 1
    st.known = st.known or {}
    -- fights already in the history belong to where they happened, not here
    for _, s in ipairs(self:Segments()) do st.known[s.id] = true end
    if wasSet and key ~= "world" then
        local mode = self.db.autoResetInstance
        if mode == "always" then
            self:Reset(true)
        elseif mode == "ask" and CW.Toast then
            CW.Toast.Show({ key = "meterReset", title = L["Damage meter"], icon = CW.Theme.IconPath("role_melee"), duration = 15,
                text = format(L["New instance: %s. Click to reset the meters."], label),
                onClick = function() P:Reset(); P:Refresh() end })
        end
    end
    return true
end

--- File the fights we have not seen yet under the current instance. Returns whether anything was added.
function P:CollectSegments()
    local st = self:InstanceState()
    if not st.key then self:CheckInstance() end
    st.known = st.known or {}
    local added = false
    for _, s in ipairs(self:Segments()) do
        if not st.known[s.id] then
            st.known[s.id] = true
            st.sessions[#st.sessions + 1] = s.id
            added = true
        end
    end
    if added then st.cache = {}; st.version = st.version + 1 end
    return added
end

--- Pure: sum sessions (each { duration, combatSources }) per source. Returns a snapshot (list, total, max, duration).
function P.Aggregate(sessions, m)
    local byKey, list, dur = {}, {}, 0
    for _, s in ipairs(sessions) do
        dur = dur + (plain(s.durationSeconds) or 0)
        for _, src in ipairs(s.combatSources or {}) do
            local k = sourceKey(src)
            local amount = plain(src.totalAmount)
            if k and amount then
                local e = byKey[k]
                if not e then
                    e = entryFrom(src)
                    e.total, e.ps = 0, nil
                    byKey[k] = e
                    list[#list + 1] = e
                end
                e.total = e.total + amount
                if P.Truthy(src.isLocalPlayer) then e.me = true end
                if plain(src.deathRecapID) and src.deathRecapID ~= 0 then e.deathRecapID, e.deathTime = src.deathRecapID, src.deathTimeSeconds end
            end
        end
    end
    for _, e in ipairs(list) do e.ps = dur > 0 and e.total / dur or 0 end
    local snap = { list = list, duration = dur }
    finish(snap, m)
    return snap
end

function P:InstanceSnapshot(m)
    local st = self:InstanceState()
    local cached = st.cache[m.key]
    if self:InCombat() then
        local snap = cached and setmetatable({ stale = true }, { __index = cached }) or { list = {}, empty = true, stale = true }
        snap.scope, snap.metric = "instance", m.key
        return snap
    end
    if cached then return cached end
    local sessions = {}
    for _, id in ipairs(st.sessions) do
        local s = self:RawSession(id, m)
        if s then sessions[#sessions + 1] = s end
    end
    local snap = P.Aggregate(sessions, m)
    snap.scope, snap.metric, snap.label = "instance", m.key, st.label
    snap.empty = #snap.list == 0
    if not snap.secret then st.cache[m.key] = snap end
    return snap
end

----------------------------------------------------------------------
-- Details: spells of one source, death recap
----------------------------------------------------------------------
local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then
        local ok, n = pcall(C_Spell.GetSpellName, id)
        if ok and n then return n end
    end
    return GetSpellInfo and (GetSpellInfo(id)) or ("#" .. tostring(id))
end
local function spellIcon(id)
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, id)
        if ok and t then return t end
    end
    return nil
end
P.SpellName, P.SpellIcon = spellName, spellIcon

local function rawSource(scope, m, e)
    local dm, ty = C_DamageMeter, metricType(m)
    if not (dm and ty and e) then return nil end
    local guid = e.guid
    local cid = e.creatureID
    local ok, s
    if type(scope) == "number" then
        if not dm.GetCombatSessionSourceFromID then return nil end
        ok, s = pcall(dm.GetCombatSessionSourceFromID, scope, ty, guid, cid)
    else
        if not dm.GetCombatSessionSourceFromType then return nil end
        ok, s = pcall(dm.GetCombatSessionSourceFromType, sessionType(scope == "overall" and "Overall" or "Current"), ty, guid, cid)
    end
    if ok and type(s) == "table" then return s end
    return nil
end

--- Spells of one source: { list = { spellID, name, icon, total, ps, pct, creature }, secret }. Sorted when readable.
function P:Spells(scope, metricKey, e)
    local m = P.Metric(metricKey)
    local out = { list = {} }
    local sources = {}
    if scope == "instance" then
        if self:InCombat() then out.secret = true; return out end
        for _, id in ipairs(self:InstanceState().sessions) do
            local s = rawSource(id, m, e)
            if s then sources[#sources + 1] = s end
        end
    else
        local s = rawSource(scope, m, e)
        if s then sources[1] = s end
    end
    local byID = {}
    for _, s in ipairs(sources) do
        for _, sp in ipairs(s.combatSpells or {}) do
            local id = plain(sp.spellID) or sp.spellID
            if #sources == 1 or secret(sp.totalAmount) then
                out.list[#out.list + 1] = { spellID = id, total = sp.totalAmount, ps = sp.amountPerSecond, creature = sp.creatureName,
                    avoidable = sp.isAvoidable, deadly = sp.isDeadly, details = sp.combatSpellDetails }
            else
                local x = byID[id]
                if not x then
                    x = { spellID = id, total = 0, creature = sp.creatureName }
                    byID[id] = x
                    out.list[#out.list + 1] = x
                end
                x.total = x.total + (plain(sp.totalAmount) or 0)
            end
        end
    end
    local total = 0
    for _, sp in ipairs(out.list) do
        if secret(sp.total) then out.secret = true; break end
        total = total + (plain(sp.total) or 0)
    end
    if not out.secret then
        table.sort(out.list, function(a, b) return (plain(a.total) or 0) > (plain(b.total) or 0) end)
        for _, sp in ipairs(out.list) do sp.pct = total > 0 and (plain(sp.total) or 0) / total or nil end
        out.total = total
    end
    for _, sp in ipairs(out.list) do
        if not secret(sp.spellID) then sp.name, sp.icon = spellName(sp.spellID), spellIcon(sp.spellID) end
    end
    return out
end

--- Last events before a death (death recap): { { name, icon, amount, source, overkill, hp, time } }, newest first.
--- Field names of DeathRecapEventInfo are not documented: read defensively (non-teste).
function P:DeathEvents(recapID, limit)
    local out = {}
    if not (recapID and C_DeathRecap and C_DeathRecap.GetRecapEvents) then return out end
    local ok, events = pcall(C_DeathRecap.GetRecapEvents, recapID)
    if not (ok and type(events) == "table") then return out end
    for i = #events, 1, -1 do
        local ev = events[i]
        if type(ev) == "table" then
            local id = ev.spellId or ev.spellID
            out[#out + 1] = {
                name = ev.spellName or (id and spellName(id)) or L["Melee"], icon = id and spellIcon(id),
                amount = ev.amount, source = ev.sourceName, overkill = ev.overkill, hp = ev.currentHP, time = ev.timestamp,
            }
            if limit and #out >= limit then break end
        end
    end
    return out
end

----------------------------------------------------------------------
-- Recap table: every metric of a scope, one row per source
----------------------------------------------------------------------
-- Columns of the recap (the per-second ones come from the damage / healing sessions, not their own queries).
P.TABLE_COLUMNS = {
    { key = "damage", from = "damage", label = L["Damage"] },
    { key = "dps", from = "damage", ps = true, label = L["DPS"] },
    { key = "healing", from = "healing", label = L["Healing"] },
    { key = "hps", from = "healing", ps = true, label = L["HPS"] },
    { key = "absorbs", from = "absorbs", label = L["Absorbs"], head = L["Absorb."] },
    { key = "interrupts", from = "interrupts", label = L["Interrupts"], head = L["Interr."] },
    { key = "dispels", from = "dispels", label = L["Dispels"], head = L["Dispel."] },
    { key = "taken", from = "taken", label = L["Taken"] },
    { key = "avoidable", from = "avoidable", label = L["Avoidable"], head = L["Avoid."] },
    { key = "deaths", from = "deaths", label = L["Deaths"] },
}

--- { rows = { key, name, class, specIcon, me, guid, creatureID, deathRecapID, v = { column = value } }, totals, duration,
--- secret }. Enemies (EnemyDamageTaken) stay out: the table is about your side.
function P:BuildTable(scope)
    local out = { rows = {}, totals = {}, scope = scope }
    local byKey = {}
    local queried = {}
    for _, col in ipairs(P.TABLE_COLUMNS) do
        local m = P.Metric(col.from)
        if metricType(m) ~= nil or not Enum or not Enum.DamageMeterType then
            local snap = queried[col.from]
            if not snap then
                snap = self:Snapshot(scope, col.from)
                queried[col.from] = snap
                if snap.secret then out.secret = true end
                if snap.stale then out.stale = true end
                if snap.err then out.err = snap.err end
                out.duration = out.duration or P.Plain(snap.duration)
            end
            for _, e in ipairs(snap.list) do
                local k = e.key or tostring(e.name)
                local r = byKey[k]
                if not r then
                    r = { key = k, name = e.name, class = e.class, specIcon = e.specIcon, me = e.me, guid = e.guid, creatureID = e.creatureID, v = {} }
                    byKey[k] = r
                    out.rows[#out.rows + 1] = r
                end
                r.v[col.key] = col.ps and e.ps or e.total
                if col.from == "deaths" then r.deathRecapID, r.deathTime = e.deathRecapID, e.deathTime end
                if not out.secret then
                    local v = plain(r.v[col.key])
                    if v and not col.ps then out.totals[col.key] = (out.totals[col.key] or 0) + v end
                end
            end
        end
    end
    local d = out.duration
    if d and d > 0 then
        out.totals.dps = out.totals.damage and out.totals.damage / d
        out.totals.hps = out.totals.healing and out.totals.healing / d
    end
    return out
end

--- Pure: sort recap rows by a column (readable values only), best first; ties by name.
function P.SortRows(rows, col, ascending)
    table.sort(rows, function(a, b)
        local va, vb = plain(a.v[col]) or -1, plain(b.v[col]) or -1
        if va ~= vb then if ascending then return va < vb end return va > vb end
        return sortName(a.name) < sortName(b.name)
    end)
    return rows
end

----------------------------------------------------------------------
-- Window settings
----------------------------------------------------------------------
-- One entry per window in db.windows. Everything a window can change lives here (see MeterConfig for the controls).
P.WINDOW_DEFAULTS = {
    name = "", metric = "damage", scope = "current", style = "bars",
    personal = { "dps", "hps", "taken", "interrupts", "deaths" },
    modes = { solo = true, party = true, raid = true }, vis = "always",
    w = 260, h = 170, locked = false,
    rowH = 18, spacing = 1, fontSize = 11, font = "default", outline = true, texture = "flat",
    colorBy = "class", barColor = { 0.78, 0.56, 0.14 }, barAlpha = 0.85, nameClassColor = false,
    bgColor = { 0.07, 0.07, 0.08 }, bgAlpha = 0.75, border = true, header = true, footer = true,
    showRank = true, showIcon = true, showTotal = true, showRate = true, showPct = true, numFmt = "short",
    pinMe = true, scale = 1,
}

local function copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = copy(x) end
    return t
end
P.Copy = copy

--- Fill the missing settings of a window with the defaults (also after an addon update adds a setting).
function P.FillWindow(w)
    for k, v in pairs(P.WINDOW_DEFAULTS) do
        if w[k] == nil then w[k] = copy(v) end
    end
    return w
end

function P:NextWindowID()
    local id = 0
    for _, w in ipairs(self.db.windows or {}) do id = max(id, w.id or 0) end
    return id + 1
end

--- Add a window (optionally a copy of `from`) and return it.
function P:AddWindow(from)
    self.db.windows = self.db.windows or {}
    local w = from and copy(from) or {}
    w.id = self:NextWindowID()
    if from then w.name = "" end
    P.FillWindow(w)
    self.db.windows[#self.db.windows + 1] = w
    return w
end

function P:RemoveWindow(id)
    for i, w in ipairs(self.db.windows or {}) do
        if w.id == id then
            table.remove(self.db.windows, i)
            if CW.MeterWindow then CW.MeterWindow.Destroy(id) end
            if CW.db and CW.db.hud then CW.db.hud["meterw" .. id] = nil end
            return true
        end
    end
    return false
end

function P:GetWindow(id)
    for _, w in ipairs(self.db.windows or {}) do if w.id == id then return w end end
end

--- First run, or settings of the old fixed meters (view/count/type1..3/rows): build the window list.
function P:InitWindows()
    local db = self.db
    if type(db.windows) == "table" then
        for _, w in ipairs(db.windows) do P.FillWindow(w) end
        return
    end
    db.windows = {}
    local old = { damage = "damage", healing = "healing", taken = "taken" }
    if db.count or db.type1 then
        for i = 1, max(1, min(3, db.count or 1)) do
            local w = self:AddWindow()
            w.metric = old[db["type" .. i]] or "damage"
            w.h = 32 + (db.rows or 5) * 19 + 16
            w.bgAlpha = (db.opacity or 85) / 100
            if db.showBackground == false then w.bgAlpha, w.border = 0, false end
            if db.view == "auto" then w.modes = { solo = false, party = true, raid = true } end
        end
        if db.view ~= "bars" then
            local s = self:AddWindow()
            s.style, s.name, s.w, s.h = "personal", L["Personal"], 200, 110
            s.modes = { solo = true, party = db.view == "solo", raid = db.view == "solo" }
        end
        db.view, db.count, db.type1, db.type2, db.type3, db.rows, db.opacity, db.showBackground, db.autoReset = nil
    else
        -- a damage window and a healing window in groups; a personal summary solo
        local a = self:AddWindow()
        a.metric, a.modes = "damage", { solo = false, party = true, raid = true }
        local b = self:AddWindow()
        b.metric, b.modes = "healing", { solo = false, party = true, raid = true }
        local s = self:AddWindow()
        s.style, s.name, s.w, s.h = "personal", L["Personal"], 200, 110
        s.modes = { solo = true, party = false, raid = false }
    end
end

--- Pure: is a window shown in this context / combat state / instance state?
--- `afterCombat` = still within the hide delay after a fight.
function P.WindowVisible(w, ctx, inCombat, afterCombat, inInstance)
    if not (w.modes and w.modes[ctx]) then return false end
    if w.vis == "combat" then return inCombat or afterCombat or false end
    if w.vis == "instance" then return inInstance and true or false end
    if w.vis == "hidden" then return false end
    return true
end

----------------------------------------------------------------------
-- Reset and refresh
----------------------------------------------------------------------
function P:Reset(silent)
    if C_DamageMeter and C_DamageMeter.ResetAllCombatSessions then pcall(C_DamageMeter.ResetAllCombatSessions) end
    local st = self:InstanceState()
    st.sessions, st.cache, st.known, st.version = {}, {}, {}, st.version + 1
    for _, w in ipairs(self.db.windows or {}) do
        if type(w.scope) == "number" then w.scope = "current" end -- that fight no longer exists
    end
    if not silent then print("|cffd4af37TemperedWorks:|r " .. L["Meters reset."]) end
end

function P:Refresh()
    if not self.enabled then return end
    if CW.MeterWindow then CW.MeterWindow.UpdateAll() end
    if CW.MeterRecap and CW.MeterRecap.IsShown() then CW.MeterRecap.Refresh() end
end
P.OnOption = function(self, key)
    if key == "updateRate" then self:RestartTicker() end
    self:Refresh()
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
function P:RestartTicker()
    if self.ticker then self.ticker:Cancel(); self.ticker = nil end
    if not (self.enabled and C_Timer and C_Timer.NewTicker) then return end
    local rate = tonumber(self.db.updateRate) or 0.3
    self.ticker = C_Timer.NewTicker(max(0.1, rate), function()
        if not P.enabled then return end
        local hideAt = P.hideAt
        if P.dirty or P:InCombat() or (hideAt and (GetTime and GetTime() or 0) >= hideAt) then
            if hideAt and (GetTime and GetTime() or 0) >= hideAt then P.hideAt = nil; P.afterCombat = false end
            P.dirty = false
            P:Refresh()
        end
    end)
end

function P:OnEnable()
    self:InitWindows()
    self:CheckInstance()
    self:RestartTicker()
    self:Refresh()
end

function P:OnDisable()
    if self.ticker then self.ticker:Cancel(); self.ticker = nil end
    if CW.MeterWindow then CW.MeterWindow.HideAll() end
    if CW.MeterRecap then CW.MeterRecap.Close() end
end

P:On("DAMAGE_METER_COMBAT_SESSION_UPDATED", function(self) self.dirty = true end)
P:On("DAMAGE_METER_CURRENT_SESSION_UPDATED", function(self) self.dirty = true end)
P:On("DAMAGE_METER_RESET", function(self)
    local st = self:InstanceState()
    st.sessions, st.cache, st.known = {}, {}, {}
    self:Refresh()
end)
P:On("PLAYER_REGEN_DISABLED", function(self)
    self.hideAt, self.afterCombat = nil, false
    self:Refresh()
end)
P:On("PLAYER_REGEN_ENABLED", function(self)
    self.afterCombat = true
    self.hideAt = (GetTime and GetTime() or 0) + (tonumber(self.db.combatHideDelay) or 5)
    self:CollectSegments()
    self:Refresh()
end)
P:On("PLAYER_ENTERING_WORLD", function(self) self:CheckInstance(); self:CollectSegments(); self:Refresh() end)
P:On("ZONE_CHANGED_NEW_AREA", function(self) self:CheckInstance(); self:Refresh() end)
P:On("GROUP_ROSTER_UPDATE", function(self) self:Refresh() end)

CW.Modules.RegisterCommand(P, "meter", function(self, arg, _, say)
    arg = (arg or ""):lower()
    if arg == "reset" then self:Reset(true); self:Refresh(); say(L["Meters reset."]) return end
    if arg == "recap" then if CW.MeterRecap then CW.MeterRecap.Open() end return end
    if arg == "config" or arg == "options" then if CW.MeterConfig then CW.MeterConfig.Open() end return end
    if arg == "new" or arg == "add" then self:AddWindow(); self:Refresh(); say(L["Meter window added."]) return end
    local parts = {}
    for _, k in ipairs({ "dps", "hps", "taken" }) do
        local e = self:Mine("current", k)
        parts[#parts + 1] = P.Metric(k).short .. " " .. (e and P.Format(k == "taken" and e.total or e.ps, nil, k ~= "taken") or "0")
    end
    say(table.concat(parts, ", ") .. "  —  " .. L["/tw meter reset | recap | config | new"])
end)
