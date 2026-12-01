local ADDON_NAME, CW = ...
local L = CW.L

-- Presets: the look and behaviour of the addon (modules on/off, every module setting, widget positions, theme and display
-- settings) saved under a name, exported as one text string, imported from one, or shipped with the addon (Presets/*.lua).
-- Never included: per-character data (routes, favourites, lists) and anything a module learns (flight times, caches):
-- only the keys a module declares in `defaults` travel, minus its `presetSkip` keys.
local P = {}
CW.Presets = P

local type, pairs, ipairs, tostring, tonumber, format, table = type, pairs, ipairs, tostring, tonumber, string.format, table

-- account-level display settings a preset carries
local CORE = { "theme", "windowOpacity", "showMinimap", "minimapAngle", "replaceBlizzard", "listProfit", "ahCut", "roiGreyBelow",
    "roiGreenFrom", "useSafeEstimate", "settingsMode", "hudLockCombat" }

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = deepCopy(x) end
    return t
end

----------------------------------------------------------------------
-- Serialization: a small self-describing format (no loadstring, so a string from anyone is only ever parsed, never run)
--   T / F booleans, n<number>; numbers, s<len>:<bytes> strings, { key value ... } tables. Wrapped in base64 with a checksum.
-- shortcut: no compression; upgrade if strings grow past what an edit box handles comfortably.
----------------------------------------------------------------------
local function enc(v, out)
    local t = type(v)
    if t == "boolean" then out[#out + 1] = v and "T" or "F"
    elseif t == "number" then out[#out + 1] = format("n%.14g;", v)
    elseif t == "string" then out[#out + 1] = "s" .. #v .. ":" .. v
    elseif t == "table" then
        local keys = {}
        for k in pairs(v) do if type(k) == "string" or type(k) == "number" then keys[#keys + 1] = k end end
        table.sort(keys, function(a, b)
            if type(a) ~= type(b) then return type(a) == "number" end
            return a < b
        end)
        out[#out + 1] = "{"
        for _, k in ipairs(keys) do enc(k, out); enc(v[k], out) end
        out[#out + 1] = "}"
    else error("cannot serialize " .. t) end
end

local MAX_DEPTH, MAX_NODES = 8, 20000
local nodes
local function dec(s, i, depth)
    nodes = nodes + 1
    assert(depth <= MAX_DEPTH and nodes <= MAX_NODES, "too deep or too big")
    local c = s:sub(i, i)
    if c == "T" then return true, i + 1 end
    if c == "F" then return false, i + 1 end
    if c == "n" then
        local e = assert(s:find(";", i, true), "bad number")
        return assert(tonumber(s:sub(i + 1, e - 1)), "bad number"), e + 1
    end
    if c == "s" then
        local colon = assert(s:find(":", i, true), "bad string")
        local len = assert(tonumber(s:sub(i + 1, colon - 1)), "bad string")
        assert(len >= 0 and colon + len <= #s, "truncated string")
        return s:sub(colon + 1, colon + len), colon + len + 1
    end
    assert(c == "{", "unexpected data")
    local t = {}
    i = i + 1
    while s:sub(i, i) ~= "}" do
        local k, v
        k, i = dec(s, i, depth + 1)
        assert(type(k) == "string" or type(k) == "number", "bad key")
        v, i = dec(s, i, depth + 1)
        t[k] = v
    end
    return t, i + 1
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64encode(s)
    local out = {}
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local x, y, z, w = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
        out[#out + 1] = B64:sub(x + 1, x + 1) .. B64:sub(y + 1, y + 1) .. (b and B64:sub(z + 1, z + 1) or "=") .. (c and B64:sub(w + 1, w + 1) or "=")
    end
    return table.concat(out)
end

local B64INV = {}
for i = 1, #B64 do B64INV[B64:byte(i)] = i - 1 end
local function b64decode(s)
    s = s:gsub("%s", "")
    assert(#s % 4 == 0 and not s:find("[^%w%+/=]"), "not a preset string")
    local out = {}
    for i = 1, #s, 4 do
        local a, b, c, d = s:byte(i, i + 3)
        local n = (B64INV[a] or 0) * 262144 + (B64INV[b] or 0) * 4096 + (c ~= 61 and B64INV[c] or 0) * 64 + (d ~= 61 and B64INV[d] or 0)
        local chars = string.char(math.floor(n / 65536) % 256)
        if c ~= 61 then chars = chars .. string.char(math.floor(n / 256) % 256) end
        if d ~= 61 then chars = chars .. string.char(n % 256) end
        out[#out + 1] = chars
    end
    return table.concat(out)
end

local function checksum(s)
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return format("%08x", h)
end

--- Preset table -> string "TW1:<checksum>:<base64>".
function P.Encode(w)
    local out = {}
    enc(w, out)
    local raw = table.concat(out)
    return "TW1:" .. checksum(raw) .. ":" .. b64encode(raw)
end

--- String -> preset table, or nil + a message for the player.
function P.Decode(str)
    str = (str or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local sum, body = str:match("^TW1:(%x%x%x%x%x%x%x%x):([%w%+/=%s]+)$")
    if not sum then return nil, L["This is not a TemperedWorks preset."] end
    local ok, raw = pcall(b64decode, body)
    if not ok or checksum(raw) ~= sum then return nil, L["The preset text is damaged or incomplete: copy it again."] end
    nodes = 0
    local ok2, w = pcall(dec, raw, 1, 1)
    if not ok2 or type(w) ~= "table" then return nil, L["The preset text is damaged or incomplete: copy it again."] end
    return w
end

----------------------------------------------------------------------
-- The game's own Edit Mode layouts: a preset can carry one of the player's layouts as the game's export text.
-- It is added on apply under "TemperedWorks - <name>" (never replacing one of theirs) and picked in Edit Mode by hand.
----------------------------------------------------------------------
local LAYOUT_PREFIX, LAYOUT_MAX = "TemperedWorks - ", 31

local function editMode()
    local E = _G.C_EditMode
    if type(E) == "table" and type(E.GetLayouts) == "function" then return E end
end

--- Names of the player's own Edit Mode layouts (empty when the client has no such API).
function P.LayoutNames()
    local E, out = editMode(), {}
    if not E then return out end
    local ok, info = pcall(E.GetLayouts)
    if ok and type(info) == "table" then
        for _, l in ipairs(info.layouts or {}) do if type(l.layoutName) == "string" then out[#out + 1] = l.layoutName end end
    end
    return out
end

--- { name, code } of the layout called `name` (the game's export text), or nil.
function P.CaptureLayout(name)
    local E = editMode()
    if not (E and name and type(E.ConvertLayoutInfoToString) == "function") then return nil end
    local ok, info = pcall(E.GetLayouts)
    if not ok or type(info) ~= "table" then return nil end
    for _, l in ipairs(info.layouts or {}) do
        if l.layoutName == name then
            local ok2, code = pcall(E.ConvertLayoutInfoToString, l)
            if ok2 and type(code) == "string" and code ~= "" then return { name = name, code = code } end
        end
    end
end

local function say(msg) print("|cffd4af37TemperedWorks:|r " .. msg) end

--- Add the layout of a preset to the game's layouts. Returns true, or false + a reason; on failure the text is kept for /tw layout.
function P.ApplyLayout(em)
    local E = editMode()
    -- the text stays pending until the next login confirms the game kept the layout (the chat message is lost to the /reload that follows)
    CW.db.layoutPending = { name = em.name, code = em.code }
    local function fail(why)
        CW.db.layoutResult = { ok = false, why = why, t = time and time() or 0 }
        say(format(L["The Edit Mode layout could not be added (%s). /tw layout shows its text to import by hand."], why))
        return false, why
    end
    if not (E and type(E.ConvertStringToLayoutInfo) == "function" and type(E.SaveLayouts) == "function") then return fail("API") end
    if InCombatLockdown and InCombatLockdown() then return fail("combat") end
    local ok, info = pcall(E.ConvertStringToLayoutInfo, em.code)
    if not ok or type(info) ~= "table" then return fail("text") end
    local name = (LAYOUT_PREFIX .. em.name):sub(1, LAYOUT_MAX)
    if type(E.IsValidLayoutName) == "function" then
        local okN, valid = pcall(E.IsValidLayoutName, name)
        if okN and valid == false then name = LAYOUT_PREFIX:sub(1, -4) end -- "TemperedWorks"
    end
    local okG, cur = pcall(E.GetLayouts)
    if not okG or type(cur) ~= "table" then return fail("layouts") end
    info.layoutName = name
    info.layoutType = (Enum and Enum.EditModeLayoutType and Enum.EditModeLayoutType.Account) or 1
    local layouts, replaced = {}, false
    for _, l in ipairs(cur.layouts or {}) do
        if l.layoutName == name then layouts[#layouts + 1] = info; replaced = true else layouts[#layouts + 1] = l end
    end
    if not replaced then layouts[#layouts + 1] = info end
    cur.layouts = layouts
    local okS, err = pcall(E.SaveLayouts, cur)
    if not okS then return fail(tostring(err)) end
    CW.db.layoutResult = { ok = true, name = name, t = time and time() or 0 }
    P.layoutSaved = true
    return true
end

--- After a reload: say whether the game kept the layout a preset added, and drop the pending text when it did.
function P.CheckLayoutResult()
    local r = CW.db and CW.db.layoutResult
    if not r then return end
    CW.db.layoutResult = nil
    if not r.ok then
        say(format(L["The Edit Mode layout could not be added (%s). /tw layout shows its text to import by hand."], tostring(r.why)))
        return
    end
    for _, n in ipairs(P.LayoutNames()) do
        if n == r.name then
            CW.db.layoutPending = nil
            say(format(L["Edit Mode layout \"%s\" added: pick it in Edit Mode (Layout menu) to use it."], r.name))
            return
        end
    end
    say(format(L["The game did not keep the Edit Mode layout \"%s\". /tw layout shows its text to import by hand."], r.name))
end

--- The game forbids addons to reload the interface (ReloadUI is protected): ask the player to type /reload instead.
function P.Reload()
    P.layoutSaved = nil
    P.prompts = (P.prompts or 0) + 1
    say(L["Done. Type /reload to apply it."])
    if CW.Toast then
        pcall(CW.Toast.Show, { key = "reload", title = L["Type /reload"], text = L["Your setup was saved. /reload applies it."], duration = 40 })
    end
end

----------------------------------------------------------------------
-- Capture and checking
----------------------------------------------------------------------
--- What a preset holds right now: { core, modules, mod, hud }.
function P.Capture()
    local db = CW.db
    local d = { core = {}, modules = {}, mod = {}, hud = deepCopy(db.hud or {}) }
    for _, k in ipairs(CORE) do if db[k] ~= nil then d.core[k] = deepCopy(db[k]) end end
    d.editmode = P.CaptureLayout(db.presetLayout) -- only when the player picked a layout to carry (Settings > Presets)
    for _, m in ipairs(CW.Modules.List()) do
        d.modules[m.name] = m.enabled and true or false
        local t = {}
        for k in pairs(m.def.defaults or {}) do
            if not (m.def.presetSkip and m.def.presetSkip[k]) and m.db and m.db[k] ~= nil then t[k] = deepCopy(m.db[k]) end
        end
        d.mod[m.name] = t
    end
    return d
end

--- Wrap captured data for storage or export.
function P.Wrap(name, data)
    return { v = CW.Migrations.LATEST, name = name, data = data or P.Capture() }
end

local function sameKind(a, b) return type(a) == type(b) end

local function plain(v, depth) -- tables of plain values only, bounded
    if type(v) == "table" then
        if depth > 5 then return false end
        for k, x in pairs(v) do
            if type(k) ~= "string" and type(k) ~= "number" then return false end
            if not plain(x, depth + 1) then return false end
        end
        return true
    end
    return type(v) == "string" or type(v) == "number" or type(v) == "boolean"
end

--- Check a decoded preset against what this addon knows. Returns clean data + counts, or nil + a message.
--- Older presets are brought up to date with the same migration steps as the saved variables.
function P.Sanitize(w)
    if type(w) ~= "table" or type(w.data) ~= "table" or not tonumber(w.v) then return nil, L["This is not a TemperedWorks preset."] end
    local Mig = CW.Migrations
    if w.v > Mig.LATEST then return nil, L["This preset was made with a newer version of TemperedWorks: update the addon."] end
    local tmp = { dbVersion = w.v, modules = deepCopy(w.data.modules or {}), mod = deepCopy(w.data.mod or {}), hud = deepCopy(w.data.hud or {}) }
    if type(tmp.modules) ~= "table" or type(tmp.mod) ~= "table" or type(tmp.hud) ~= "table" then return nil, L["This is not a TemperedWorks preset."] end
    if not Mig.Run(tmp, { mod = {} }) then return nil, L["This preset could not be brought up to date."] end
    local clean, n = { core = {}, modules = {}, mod = {}, hud = {} }, { modules = 0, settings = 0, positions = 0 }
    local defaults = CW.DEFAULTS or {}
    for _, k in ipairs(CORE) do
        local v = type(w.data.core) == "table" and w.data.core[k]
        if v ~= nil and plain(v, 1) and (defaults[k] == nil or sameKind(v, defaults[k])) then clean.core[k] = v; n.settings = n.settings + 1 end
    end
    for _, m in ipairs(CW.Modules.List()) do
        local on = tmp.modules[m.name]
        if type(on) == "boolean" then clean.modules[m.name] = on; n.modules = n.modules + 1 end
        local src, t = tmp.mod[m.name], {}
        if type(src) == "table" then
            for k, v in pairs(src) do
                local d = m.def.defaults and m.def.defaults[k]
                if d ~= nil and not (m.def.presetSkip and m.def.presetSkip[k]) and sameKind(v, d) and plain(v, 1) then
                    t[k] = v
                    n.settings = n.settings + 1
                end
            end
        end
        clean.mod[m.name] = t
    end
    for name, p in pairs(tmp.hud) do
        if type(name) == "string" and type(p) == "table" and type(p.point) == "string" and type(p.x) == "number" and type(p.y) == "number" then
            local e = { point = p.point, x = p.x, y = p.y }
            if type(p.relPoint) == "string" then e.relPoint = p.relPoint end
            if type(p.scale) == "number" then e.scale = math.max(0.3, math.min(3, p.scale)) end
            clean.hud[name] = e
            n.positions = n.positions + 1
        end
    end
    local em = w.data.editmode
    if type(em) == "table" and type(em.name) == "string" and type(em.code) == "string" and #em.name <= 60 and #em.name > 0
        and #em.code <= 40000 and not em.code:find("%c") then
        clean.editmode = { name = em.name, code = em.code }
        n.layout = em.name
    end
    return clean, n
end

----------------------------------------------------------------------
-- Apply, undo, stored presets
----------------------------------------------------------------------
--- Write `data` (already sanitized) into the saved variables; the changes take effect after /reload. The previous state is kept
--- for P.Undo. opts.noReload: write only (the caller prompts).
function P.Apply(data, opts)
    local db = CW.db
    db.presetBackup = { v = CW.Migrations.LATEST, data = P.Capture(), t = time and time() or 0 }
    for k, v in pairs(data.core or {}) do db[k] = deepCopy(v) end
    db.modules = db.modules or {}
    for name, on in pairs(data.modules or {}) do
        db.modules[name] = on
        if db.autoDisabled then db.autoDisabled[name] = nil end
    end
    for _, m in ipairs(CW.Modules.List()) do
        for k, v in pairs((data.mod or {})[m.name] or {}) do m.db[k] = deepCopy(v) end
    end
    if next(data.hud or {}) then db.hud = deepCopy(data.hud) end
    if data.editmode then P.ApplyLayout(data.editmode) end
    if not (opts and opts.noReload) then P.Reload() end
end

function P.HasBackup() return CW.db and CW.db.presetBackup ~= nil end

--- Put back what was there before the last preset was applied.
function P.Undo()
    local b = CW.db.presetBackup
    if not b then return false end
    local data = P.Sanitize({ v = b.v, data = b.data })
    if not data then return false end
    P.Apply(data, { noReload = true })
    CW.db.presetBackup = nil -- the state before the undo is not kept: undo is one step
    P.Reload()
    return true
end

local function cleanName(name)
    name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    return name ~= "" and name:sub(1, 40) or nil
end

--- Save the current setup under `name` (overwrites a preset of that name).
function P.Save(name)
    name = cleanName(name)
    if not name then return false end
    CW.db.presets = CW.db.presets or {}
    CW.db.presets[name] = { v = CW.Migrations.LATEST, data = P.Capture(), t = time and time() or 0 }
    return name
end

function P.Delete(name)
    if CW.db.presets then CW.db.presets[name] = nil end
end

--- Names of the player's presets, sorted.
function P.Names()
    local out = {}
    for name in pairs(CW.db.presets or {}) do out[#out + 1] = name end
    table.sort(out)
    return out
end

--- Sanitized data of a stored preset, or nil + message.
function P.Load(name)
    local p = CW.db.presets and CW.db.presets[name]
    if not p then return nil, L["Unknown preset."] end
    return P.Sanitize({ v = p.v, data = p.data })
end

function P.Export(name)
    local p = name and CW.db.presets and CW.db.presets[name]
    return P.Encode(P.Wrap(name, p and p.data or nil))
end

--- Decode + check an exported string.
function P.Import(str)
    local w, err = P.Decode(str)
    if not w then return nil, err end
    return P.Sanitize(w)
end

----------------------------------------------------------------------
-- Presets shipped with the addon: def = { title, desc, data = <captured table> | code = <exported string> }
----------------------------------------------------------------------
P.shipped = {}
function P.RegisterShipped(id, def)
    def.id = id
    P.shipped[#P.shipped + 1] = def
end

function P.LoadShipped(def)
    if def.code then return P.Import(def.code) end
    return P.Sanitize({ v = def.v or CW.Migrations.LATEST, data = def.data })
end
