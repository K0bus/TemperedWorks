local ADDON_NAME, CW = ...

-- Module framework: optional features register here and can be switched on/off without touching each other.
--
--   local mod = CW.Modules.Register("Pacing", {
--       title = <localized>, desc = <localized>,     -- shown in Settings > Modules
--       default = true,                              -- enabled on first run (default true)
--       defaults = { ... },                          -- account settings  -> mod.db   (TemperedWorksDB.mod.Pacing)
--       charDefaults = { ... },                      -- per-character     -> mod.cdb  (TemperedWorksCharDB.mod.Pacing)
--   })
--   mod:On("PLAYER_XP_UPDATE", function(self, event, ...) end)   -- or a method name: mod:On("PLAYER_XP_UPDATE", "OnXP")
--   mod:Every(1, function(self) end)                              -- ticker, cancelled when the module is disabled
--   function mod:OnEnable() end   function mod:OnDisable() end    -- optional
--
-- One shared event frame dispatches to enabled modules only; an error in one handler never stops the others.
local M = {}
CW.Modules = M

local pcall, pairs, ipairs, type, next, tostring = pcall, pairs, ipairs, type, next, tostring

local list, byName = {}, {}
local handlers = {}   -- event -> { [mod] = fn }
local registered = {} -- events currently registered on the bus
local bus

local function report(err)
    local h = geterrorhandler and geterrorhandler()
    if h then h(err) elseif print then print(tostring(err)) end
end

local function traceback(err)
    local st = debugstack and debugstack(3, 8, 0) or ""
    return tostring(err) .. "\n" .. st
end

-- Run fn(...) isolated. The error goes to the game's handler and to CW.Errors, attributed to `mod` (safe mode).
-- `fatal`: the module could not start, so it is switched off at once.
local function safe(mod, fn, ...)
    local ok, err = xpcall(fn, traceback, ...)
    if not ok then
        CW.Errors.muted = true
        pcall(report, err)
        CW.Errors.muted = false
        CW.Errors.Note(mod, err)
    end
    return ok
end

-- /tw prof: time spent per ticker and per event handler (ms), off by default (a flag test per call).
M.prof, M.stats, M.startup = false, {}, {}
local clock = debugprofilestop or function() return 0 end
local function timed(mod, label, fn, ...)
    local t0, k0 = debugprofilestop(), collectgarbage("count")
    local ok = safe(mod, fn, ...)
    local dt, dk = debugprofilestop() - t0, collectgarbage("count") - k0
    local s = M.stats[label]
    if not s then s = { n = 0, ms = 0, max = 0, kb = 0 }; M.stats[label] = s end
    s.n, s.ms = s.n + 1, s.ms + dt
    if dk > 0 then s.kb = s.kb + dk end -- allocated KB; a call that ran a GC step reads negative and is skipped
    if dt > s.max then s.max = dt end
    return ok
end

M.Time = function(label, fn, ...) return timed(nil, label, fn, ...) end
--- Wrap an OnUpdate/callback so /tw prof sees it (one flag test when profiling is off).
M.Wrap = function(label, fn) return function(...) if M.prof then return timed(nil, label, fn, ...) end return fn(...) end end

local function ensureBus()
    if bus then return bus end
    bus = CreateFrame("Frame")
    bus:SetScript("OnEvent", function(_, event, ...)
        local hs = handlers[event]
        if not hs then return end
        if M.prof then
            for mod, fn in pairs(hs) do timed(mod, mod.name .. " event " .. event, fn, mod, event, ...) end
        else
            for mod, fn in pairs(hs) do safe(mod, fn, mod, event, ...) end
        end
    end)
    M.bus = bus
    return bus
end

local function bind(mod, event, fn)
    ensureBus()
    handlers[event] = handlers[event] or {}
    handlers[event][mod] = fn
    -- pcall: an event the client does not know (optional APIs) must not break enabling the module
    if not registered[event] then registered[event] = true; pcall(bus.RegisterEvent, bus, event) end
end

local function unbind(mod, event)
    local hs = handlers[event]
    if not hs then return end
    hs[mod] = nil
    if next(hs) == nil and registered[event] then registered[event] = nil; pcall(bus.UnregisterEvent, bus, event) end
end

local function mergeDefaults(t, defaults)
    for k, v in pairs(defaults or {}) do
        if t[k] == nil then
            if type(v) == "table" then
                local c = {}
                for kk, vv in pairs(v) do c[kk] = vv end
                t[k] = c
            else
                t[k] = v
            end
        end
    end
    return t
end

----------------------------------------------------------------------
-- Module objects
----------------------------------------------------------------------
local Module = {}
Module.__index = Module

--- Listen to a game event while the module is enabled. `fn` is a function(self, event, ...) or a method name.
function Module:On(event, fn)
    fn = fn or event
    if type(fn) == "string" then
        local name = fn
        fn = function(self, ...) local m = self[name]; if m then return m(self, ...) end end
    end
    self.events[event] = fn
    if self.enabled then bind(self, event, fn) end
end

--- Call fn(self) every `interval` seconds while the module is enabled.
function Module:Every(interval, fn)
    local t = { interval = interval, fn = fn }
    self.timers[#self.timers + 1] = t
    if self.enabled then self:StartTimer(t) end
end

function Module:StartTimer(t)
    if t.handle or not (C_Timer and C_Timer.NewTicker) then return end
    local label = self.name .. " ticker " .. t.interval .. "s"
    t.handle = C_Timer.NewTicker(t.interval, function()
        if not self.enabled then return end
        if M.prof then timed(self, label, t.fn, self) else safe(self, t.fn, self) end
    end)
end

function Module:Enable()
    if self.enabled then return end
    self.enabled = true
    for event, fn in pairs(self.events) do bind(self, event, fn) end
    for _, t in ipairs(self.timers) do self:StartTimer(t) end
    local t0, k0 = clock(), collectgarbage("count")
    if self.OnEnable and not safe(self, self.OnEnable, self) then M.AutoDisable(self, "start") end
    for _, p in ipairs(self.parts) do if p.enabled and p.OnEnable then safe(self, p.OnEnable, p) end end
    M.startup[self.name] = { ms = clock() - t0, kb = collectgarbage("count") - k0 } -- always on: once per enable, /tw prof shows it
end

function Module:Disable()
    if not self.enabled then return end
    self.enabled = false
    for event in pairs(self.events) do unbind(self, event) end
    for _, t in ipairs(self.timers) do
        if t.handle then t.handle:Cancel(); t.handle = nil end
    end
    if self.OnDisable then safe(self, self.OnDisable, self) end
    for _, p in ipairs(self.parts) do if self.db and self.db[p.key] and p.OnDisable then safe(self, p.OnDisable, p) end end
end

--- A setting of this module changed (Settings calls this, not OnOption): a part's own switch starts or stops that part, any other
--- key goes to the parts that are on, then to the module's OnOption.
function Module:Changed(key)
    for _, p in ipairs(self.parts) do
        if p.key == key then
            local fn = p.enabled and p.OnEnable or p.OnDisable
            if fn then safe(self, fn, p) end
        elseif p.enabled and p.OnOption then
            safe(self, p.OnOption, p, key)
        end
    end
    if self.OnOption then self:OnOption(key) end
end

--- A feature of this module with its own on/off switch, the boolean `db[key]` (put it in the module's `defaults` and `options`).
--- It stands where a module would: `part:On(event, fn)`, `part:Every(sec, fn)`, optional `part:OnEnable()` / `OnDisable()` /
--- `OnOption(key)`, and `part.db`, `part.cdb`, `part.enabled` (module on AND switch on) read the module's own. Several parts and the
--- module itself can listen to one event: one bus handler fans it out (the module's own handler first), so register the module's
--- own handlers BEFORE its parts load. An error in one part does not starve the others; the first is re-raised for safe mode.
function Module:Part(key)
    local mod = self
    local p = { key = key, name = mod.name, events = {} }
    setmetatable(p, { __index = function(_, k)
        if k == "db" then return mod.db elseif k == "cdb" then return mod.cdb
        elseif k == "enabled" then return (mod.enabled and mod.db and mod.db[key]) and true or false end
    end })
    function p:On(event, fn)
        fn = fn or event
        if type(fn) == "string" then
            local name = fn
            fn = function(s, ...) local m = s[name]; if m then return m(s, ...) end end
        end
        self.events[event] = fn
        if mod.fanned[event] then return end
        mod.fanned[event] = true
        local direct = mod.events[event]
        mod:On(event, function(m, ev, ...)
            local failed
            if direct then
                local ok, err = pcall(direct, m, ev, ...)
                if not ok then failed = err end
            end
            for _, q in ipairs(mod.parts) do
                local f = q.enabled and q.events[ev]
                if f then
                    local ok, err = pcall(f, q, ev, ...)
                    if not ok and not failed then failed = err end
                end
            end
            if failed then error(failed, 0) end
        end)
    end
    function p:Every(sec, fn) mod:Every(sec, function() if p.enabled then fn(p) end end) end
    mod.parts[#mod.parts + 1] = p
    return p
end

----------------------------------------------------------------------
-- Registry
----------------------------------------------------------------------
function M.Register(name, def)
    assert(not byName[name], "module registered twice: " .. tostring(name))
    def = def or {}
    local mod = setmetatable({ name = name, title = def.title or name, desc = def.desc, def = def,
        events = {}, timers = {}, parts = {}, fanned = {}, enabled = false }, Module)
    list[#list + 1] = mod
    byName[name] = mod
    if M.ready then M.InitModule(mod) end -- registered after login (should not happen, but stay safe)
    return mod
end

-- Slash subcommands owned by modules: /tw <cmd> runs fn(mod, arg, arg2, say) while the module is enabled.
M.commands = {}
function M.RegisterCommand(mod, cmd, fn) M.commands[cmd] = { mod = mod, fn = fn } end

function M.Get(name) return byName[name] end
function M.List() return list end

function M.IsEnabled(name)
    local mod = byName[name]
    return mod and mod.enabled or false
end

--- Wanted state from the saved settings (default from the module definition).
local function wanted(mod)
    if mod.def.parent then -- a child module (`def.parent` = a module name) is on exactly when its parent is
        local par = byName[mod.def.parent]
        return par and wanted(par) or false
    end
    local v = CW.db and CW.db.modules and CW.db.modules[mod.name]
    if v == nil then v = mod.def.default ~= false end
    return v and true or false
end

function M.InitModule(mod)
    CW.db.mod = CW.db.mod or {}
    CW.charDB.mod = CW.charDB.mod or {}
    CW.db.mod[mod.name] = CW.db.mod[mod.name] or {}
    CW.charDB.mod[mod.name] = CW.charDB.mod[mod.name] or {}
    mod.db = mergeDefaults(CW.db.mod[mod.name], mod.def.defaults)
    mod.cdb = mergeDefaults(CW.charDB.mod[mod.name], mod.def.charDefaults)
    if mod.OnInit and not safe(mod, mod.OnInit, mod) then return M.AutoDisable(mod, "start") end
    if wanted(mod) then mod:Enable() end
end

--- Call once the saved variables exist (PLAYER_LOGIN).
function M.Init()
    M.ready = true
    CW.db.modules = CW.db.modules or {}
    for _, mod in ipairs(list) do M.InitModule(mod) end
end

--- Turn a module on or off and remember the choice.
function M.SetEnabled(name, on)
    local mod = byName[name]
    if not mod then return false end
    CW.db.modules = CW.db.modules or {}
    CW.db.modules[name] = on and true or false
    if on then
        if CW.db.autoDisabled then CW.db.autoDisabled[name] = nil end
        mod.errTimes, mod.tripping = nil, nil
        mod:Enable()
    else
        mod:Disable()
    end
    for _, child in ipairs(list) do -- the children follow their parent
        if child.def.parent == name then
            if on then child.errTimes, child.tripping = nil, nil; child:Enable() else child:Disable() end
        end
    end
    return true
end

--- Safe mode: a module that failed to start or keeps failing is switched off and stays off until re-enabled.
function M.AutoDisable(mod, why)
    if mod.tripping then return end
    mod.tripping = true
    local e = CW.Errors.List()
    local msg
    for i = #e, 1, -1 do if e[i].mod == mod.name then msg = e[i].msg break end end
    if CW.db then
        CW.db.autoDisabled = CW.db.autoDisabled or {}
        CW.db.autoDisabled[mod.name] = { why = why, msg = msg or "", t = time and time() or 0 }
        CW.db.modules = CW.db.modules or {}
        CW.db.modules[mod.name] = false
    end
    mod:Disable()
    if CW.Toast then
        pcall(CW.Toast.Show, { key = "autodisable:" .. mod.name, title = CW.L["Module disabled after errors"],
            text = string.format(CW.L["%s was switched off. Click for details (/tw errors)."], mod.title or mod.name),
            duration = 12, onClick = function() CW.Errors.Show() end })
    end
end
