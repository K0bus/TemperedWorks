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

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then report(err) end
    return ok
end

-- /tw prof: time spent per ticker and per event handler (ms), off by default (a flag test per call).
M.prof, M.stats = false, {}
local function timed(label, fn, ...)
    local t0 = debugprofilestop()
    local ok = safe(fn, ...)
    local dt = debugprofilestop() - t0
    local s = M.stats[label]
    if not s then s = { n = 0, ms = 0, max = 0 }; M.stats[label] = s end
    s.n, s.ms = s.n + 1, s.ms + dt
    if dt > s.max then s.max = dt end
    return ok
end

M.Time = timed

local function ensureBus()
    if bus then return bus end
    bus = CreateFrame("Frame")
    bus:SetScript("OnEvent", function(_, event, ...)
        local hs = handlers[event]
        if not hs then return end
        if M.prof then
            for mod, fn in pairs(hs) do timed(mod.name .. " event " .. event, fn, mod, event, ...) end
        else
            for mod, fn in pairs(hs) do safe(fn, mod, event, ...) end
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
        if M.prof then timed(label, t.fn, self) else safe(t.fn, self) end
    end)
end

function Module:Enable()
    if self.enabled then return end
    self.enabled = true
    for event, fn in pairs(self.events) do bind(self, event, fn) end
    for _, t in ipairs(self.timers) do self:StartTimer(t) end
    if self.OnEnable then safe(self.OnEnable, self) end
end

function Module:Disable()
    if not self.enabled then return end
    self.enabled = false
    for event in pairs(self.events) do unbind(self, event) end
    for _, t in ipairs(self.timers) do
        if t.handle then t.handle:Cancel(); t.handle = nil end
    end
    if self.OnDisable then safe(self.OnDisable, self) end
end

----------------------------------------------------------------------
-- Registry
----------------------------------------------------------------------
function M.Register(name, def)
    assert(not byName[name], "module registered twice: " .. tostring(name))
    def = def or {}
    local mod = setmetatable({ name = name, title = def.title or name, desc = def.desc, def = def,
        events = {}, timers = {}, enabled = false }, Module)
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
    if mod.OnInit then safe(mod.OnInit, mod) end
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
    if on then mod:Enable() else mod:Disable() end
    return true
end
