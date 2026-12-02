local ADDON_NAME, CW = ...
local L = CW.L

-- Skin: dresses the game's own frames without moving them. A decoration is a TemperedWorks frame behind the action bars, the
-- chat or the unit frames, sized to the bounding box of whichever of their buttons/frames are visible: fewer slots, fewer rows
-- or bars attached into one panel simply change that box. The minimap (ring, buttons, clock) is the Minimap module, which draws the skin's ring.
--
-- New skin: CW.Skin.RegisterSkin(id, { title, margin, pad = {bar,unit,chat}, art = {bar,unit,chat,ring} }) before the module
-- registers (its choice then lists it). Anything made transparent or reparented here is put back when the module turns off.
local Theme, HUD = CW.Theme, CW.HUD
local format, floor, abs = string.format, math.floor, math.abs

local S = {}
CW.Skin = S

local skinList, skins = {}, {}
function S.RegisterSkin(id, def)
    def.id = id
    skins[id] = def
    skinList[#skinList + 1] = def
end

S.RegisterSkin("forge", { title = L["Forge"], margin = 16, pad = { bar = 6, chat = 4 },
    -- looked up on use: Theme.SetTheme runs after the files load and changes the folder
    art = setmetatable({}, { __index = function(_, k) return Theme.Art["skinForge" .. k:sub(1, 1):upper() .. k:sub(2)] end }) })

----------------------------------------------------------------------
-- Pure helpers
----------------------------------------------------------------------
--- Rectangle of a visible frame in UIParent units (nil when hidden or not laid out yet).
local function rectOf(f)
    if not (f and f:IsShown()) then return end
    local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not (l and r and t and b) then return end
    local k = (f:GetEffectiveScale() or 1) / ((UIParent and UIParent:GetEffectiveScale()) or 1)
    return l * k, b * k, r * k, t * k
end

--- Bounding box (left, bottom, right, top) of the visible frames of a list; nil when none is visible.
function S.Bounds(frames)
    local L_, B_, R_, T_
    for _, f in ipairs(frames) do
        local l, b, r, t = rectOf(f)
        if l then
            L_, B_ = L_ and math.min(L_, l) or l, B_ and math.min(B_, b) or b
            R_, T_ = R_ and math.max(R_, r) or r, T_ and math.max(T_, t) or t
        end
    end
    return L_, B_, R_, T_
end

-- The day/night icon is an anonymous child of the minimap container (Blizzard_Minimap Diel.lua), found by its atlas.
local cycleFrame, cycleTry = nil, 0
local function findCycle()
    if cycleFrame then return cycleFrame end
    local now = GetTime and GetTime() or 0
    if now < cycleTry then return nil end
    cycleTry = now + 2 -- a miss is retried every 2 s, not every tick
    local cl = _G.MinimapCluster
    local box = cl and (cl.MinimapContainer or cl)
    if not (box and box.GetChildren) then return nil end
    for _, f in ipairs({ box:GetChildren() }) do
        if f.GetRegions then
            for _, r in ipairs({ f:GetRegions() }) do
                local a = r.GetAtlas and r:GetAtlas()
                if type(a) == "string" and (a:find("Minimap%-Frame%-Cycle") or a:find("Minimap%-NightCycle")) then
                    cycleFrame = f
                    return f
                end
            end
        end
    end
end

--- Frame (or texture) from a global name, "A.B.C" walking the fields; nil when absent. "@cycle" = the day/night icon.
local function resolve(path)
    if path == "@cycle" then return findCycle() end
    if not path:find(".", 1, true) then return _G[path] end -- plain global: no gmatch iterator (called every tick)
    local o = _G
    for part in path:gmatch("[^%.]+") do
        o = type(o) == "table" and o[part] or nil
        if not o then return nil end
    end
    return o
end
S.resolve = resolve

local function named(names)
    local out = {}
    for _, n in ipairs(names) do local f = resolve(n); if f then out[#out + 1] = f end end
    return out
end

-- Every action bar the client may have; one that does not exist (or is not shown) simply has no box. `names` = whole frames.
local BARS = {
    { id = "main", prefix = "ActionButton", n = 12, title = L["Bar 1"], group = "A" },
    { id = "bl", prefix = "MultiBarBottomLeftButton", n = 12, title = L["Bar 2"], group = "B" },
    { id = "br", prefix = "MultiBarBottomRightButton", n = 12, title = L["Bar 3"], group = "C" },
    { id = "right", prefix = "MultiBarRightButton", n = 12, title = L["Bar 4"], group = "D" },
    { id = "left", prefix = "MultiBarLeftButton", n = 12, title = L["Bar 5"], group = "E" },
    { id = "bar6", prefix = "MultiBar5Button", n = 12, title = L["Bar 6"], group = "F" },
    { id = "bar7", prefix = "MultiBar6Button", n = 12, title = L["Bar 7"], group = "G" },
    { id = "bar8", prefix = "MultiBar7Button", n = 12, title = L["Bar 8"], group = "H" },
    { id = "stance", prefix = "StanceButton", n = 10, title = L["Stance bar"], group = "off" },
    { id = "pet", prefix = "PetActionButton", n = 10, title = L["Pet bar"], group = "off" },
    { id = "totem", names = { "MultiCastActionBarFrame" }, title = L["Totem bar"], group = "off" },
}
local LETTERS = { "A", "B", "C", "D", "E", "F", "G", "H" }
local CHAT = { "ChatFrame1", "ChatFrame1Tab", "ChatFrame1EditBox" }
-- Blizzard art made transparent (alpha 0, never Hide(): their own code keeps working) when the matching skin is on.
local ART_BARS = { "MainMenuBarTexture0", "MainMenuBarTexture1", "MainMenuBarTexture2", "MainMenuBarTexture3", "MainMenuBarLeftEndCap",
    "MainMenuBarRightEndCap", "MainMenuBar.BorderArt", "MainMenuBar.EndCaps", "MainActionBar.BorderArt", "MainActionBar.EndCaps", "MainActionBar.Background", "MainMenuBarArtFrameBackground" }
S.BARS, S.ART_BARS, S.LETTERS = BARS, ART_BARS, LETTERS

local function barFrames(bar)
    local fr = {}
    if bar.prefix then
        for i = 1, bar.n do local f = _G[bar.prefix .. i]; if f then fr[#fr + 1] = f end end
    end
    for _, f in ipairs(named(bar.names or {})) do fr[#fr + 1] = f end
    return fr
end

--- The decorations wanted by the settings: id -> { kind, frames }. Bars sharing a panel letter share one decoration.
function S.Targets(db)
    local out = {}
    for _, g in ipairs(LETTERS) do
        local fr = {}
        for _, bar in ipairs(BARS) do
            if db[bar.id .. "_group"] == g then
                for _, f in ipairs(barFrames(bar)) do fr[#fr + 1] = f end
            end
        end
        if #fr > 0 then out["bars" .. g] = { kind = "bar", frames = fr } end
    end
    if db.chat then out.chat = { kind = "chat", frames = named(CHAT) } end
    return out
end

--- Pure: space (left, right, top, bottom) added around a panel's box; `key` is the panel letter or "chat".
local padKeys = {} -- key -> { "<key>_pad_l", ... }: built once, so the per-tick call concatenates nothing
function S.Pad(db, key, default)
    local k = padKeys[key]
    if not k then k = { key .. "_pad_l", key .. "_pad_r", key .. "_pad_t", key .. "_pad_b" }; padKeys[key] = k end
    return tonumber(db[k[1]]) or default, tonumber(db[k[2]]) or default, tonumber(db[k[3]]) or default, tonumber(db[k[4]]) or default
end

--- Pure: the panel rectangle (left, bottom, width, height) around a box with those paddings.
function S.PanelRect(l, b, r, t, pl, pr, pt, pb)
    return l - pl, b - pb, r - l + pl + pr, t - b + pt + pb
end

--- Pure: how a pop-up hangs from its button for an opening direction -> point, relative point, dx, dy.
function S.OpenAnchor(dir)
    if dir == "up" then return "BOTTOM", "TOP", 0, 2 end
    if dir == "left" then return "RIGHT", "LEFT", -2, 0 end
    if dir == "right" then return "LEFT", "RIGHT", 2, 0 end
    return "TOP", "BOTTOM", 0, -2
end

--- Pure: seconds left on a cooldown (0 when ready or when it is only the global cooldown).
function S.Remaining(start, duration, now)
    if not start or not duration or start <= 0 or duration <= 1.5 then return 0 end
    return math.max(0, start + duration - now)
end

--- Pure: the shortest of several remaining times (nil entries are ignored); nil when none.
function S.Shortest(list)
    local best
    for _, v in ipairs(list) do if v and (not best or v < best) then best = v end end
    return best
end

--- Pure: "45s" / "12m" / "1h" for a cooldown; "" when ready.
function S.FormatCooldown(sec)
    if not sec or sec <= 0 then return "" end
    if sec < 60 then return format("%ds", math.ceil(sec)) end
    if sec < 3600 then return format("%dm", math.ceil(sec / 60)) end
    return format("%dh", math.ceil(sec / 3600))
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local defaults = { skin = "forge", opacity = 100, hideBarArt = true, chat = true }
local GROUPS = { { "off", L["No panel"] } }
for _, g in ipairs(LETTERS) do GROUPS[#GROUPS + 1] = { g, format(L["Panel %s"], g) } end
local skinChoices = {}
for _, sk in ipairs(skinList) do skinChoices[#skinChoices + 1] = { sk.id, sk.title } end
local options = {
    { key = "skin", basic = true, group = L["Skin"], type = "choice", choices = skinChoices, label = L["Skin"], hint = L["The look of the panels and the minimap ring (the ring itself is set in the Minimap module)."] },
    { key = "opacity", basic = true, group = L["Skin"], type = "number", min = 20, max = 100, step = 5, label = L["Panel opacity (%)"], hint = L["Opacity of the panels behind the bars and the chat."] },
    { key = "hideBarArt", basic = true, group = L["Action bars"], type = "check", label = L["Hide the Blizzard bar art"], hint = L["Hides the game's bar background and end caps (the buttons stay)."] },
}
for _, bar in ipairs(BARS) do
    defaults[bar.id .. "_group"] = bar.group
    options[#options + 1] = { key = bar.id .. "_group", group = L["Action bars"], type = "choice", choices = GROUPS,
        label = format(L["%s: panel"], bar.title), hint = L["Bars in the same panel share one background; give the same panel to bars that sit together. A bar this client does not have is ignored."] }
end
options[#options + 1] = { key = "chat", group = L["Chat"], type = "check", label = L["Chat panel"], hint = L["A background behind the main chat window and its tabs."] }

-- Padding of every panel, side by side: a large value stretches the panel (a bar running under the minimap, for instance).
local padGroups = {}
local SIDES = { { "l", L["Left padding"] }, { "r", L["Right padding"] }, { "t", L["Top padding"] }, { "b", L["Bottom padding"] } }
local function padOptions(key, group, default)
    padGroups[#padGroups + 1] = group
    for _, sd in ipairs(SIDES) do
        defaults[key .. "_pad_" .. sd[1]] = default
        options[#options + 1] = { key = key .. "_pad_" .. sd[1], group = group, type = "number", min = -20, max = 600, step = 1,
            label = sd[2], hint = L["Extra space between the buttons and the panel's edge, in pixels."] }
    end
end
for _, g in ipairs(LETTERS) do padOptions(g, format(L["Panel %s padding"], g), 6) end
padOptions("chat", L["Chat padding"], 4)


local M = CW.Modules.Register("Skin", {
    category = "interface",
    title = L["Interface skin"],
    desc = L["Backgrounds for the action bars (including stance, pet and totem bars) and chat that fit the buttons you show."],
    icon = "star",
    default = false,
    defaults = defaults,
    options = options,
    subpages = {
        { title = L["Padding"], icon = "list", groups = padGroups, desc = L["Space around each panel; stretch one to run it under the minimap, for example."] },
    },
})
S.mod = M

local decors = {}   -- id -> { frame, kind, frames, key }
local faded = {}    -- Blizzard object -> alpha it had

-- Mouse state of what we made invisible: a transparent element must not react to the mouse (tooltips, clicks) either.
local mouseSaved = {}
local function eachFrame(o, fn, depth)
    fn(o)
    if depth > 0 and o.GetChildren then
        for _, c in ipairs({ o:GetChildren() }) do eachFrame(c, fn, depth - 1) end
    end
end
local function muteMouse(o, on)
    eachFrame(o, function(f)
        if not f.EnableMouse then return end
        if on then
            if mouseSaved[f] == nil then mouseSaved[f] = f.IsMouseEnabled and f:IsMouseEnabled() or false end
            if f.IsMouseEnabled == nil or f:IsMouseEnabled() then f:EnableMouse(false) end
            if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(false) end
        elseif mouseSaved[f] ~= nil then
            f:EnableMouse(mouseSaved[f]); mouseSaved[f] = nil
            if f.SetMouseMotionEnabled then f:SetMouseMotionEnabled(true) end
        end
    end, 3)
end

--- Alpha 0 (and no mouse when `nomouse`) while `on`, the original state back otherwise.
local function setFaded(paths, on, nomouse)
    for _, p in ipairs(paths) do
        local o = resolve(p)
        if o and o.SetAlpha then
            if on then
                if faded[o] == nil then faded[o] = o:GetAlpha() or 1; o:SetAlpha(0)
                elseif o:GetAlpha() ~= 0 then o:SetAlpha(0) end -- the game showed it again (zone change...)
                if nomouse then muteMouse(o, true) end
            elseif faded[o] ~= nil then
                o:SetAlpha(faded[o]); faded[o] = nil
                if nomouse then muteMouse(o, false) end
            end
        end
    end
end

S.SetFaded = setFaded

--- Every decoration frame (for the Visibility module).
function S.Frames()
    local out = {}
    for _, d in pairs(decors) do out[#out + 1] = d.frame end
    return out
end

--- Panel letters that hold at least one bar (all of them while the settings are not loaded).
function S.UsedPanels()
    local db = M.db
    if not db then return LETTERS end
    local out = {}
    for _, g in ipairs(LETTERS) do
        for _, bar in ipairs(BARS) do
            if db[bar.id .. "_group"] == g then out[#out + 1] = g; break end
        end
    end
    return out
end

--- Background frame of a panel letter ("chat" for the chat panel) and the frames of its bars.
function S.PanelBackground(key)
    local d = decors[key == "chat" and "chat" or ("bars" .. key)]
    return d and { d.frame } or {}
end
function S.PanelBars(key)
    local t = M.db and S.Targets(M.db)["bars" .. key]
    return t and t.frames or {}
end

local function current() return skins[M.db.skin] or skinList[1] end
S.Current = current -- the Minimap module draws the skin's ring

local function dress(d)
    local sk = current()
    local f = d.frame
    local path = sk.art[d.kind]
    if Theme.CanSlice() then
        if not f.fill then
            f:SetBackdrop(nil)
            f.fill = Theme.Slice(f, path, sk.margin, "BACKGROUND", -6)
        else
            f.fill:SetTexture(path)
        end
    elseif not d.flat then
        d.flat = true
        Theme.ApplyBackdrop(f, "bgRow", "border")
    end
    HUD.SetOpacity(f, (M.db.opacity or 100) / 100)
end

--- Size and place a decoration on the box of its frames (nothing to do when the box or the padding did not change).
local function place(d)
    local l, b, r, t = S.Bounds(d.frames)
    local f = d.frame
    if not l then f:Hide(); d.key = nil; return end
    local pl, pr, pt, pb = S.Pad(M.db, d.padKey, current().pad[d.kind] or 4)
    -- numbers compared as they are (a format() key allocated a string per panel per tick); 0.1 px steps as before
    l, b, r, t = floor(l * 10 + 0.5), floor(b * 10 + 0.5), floor(r * 10 + 0.5), floor(t * 10 + 0.5)
    if not (d.key and d.kl == l and d.kb == b and d.kr == r and d.kt == t and d.kpl == pl and d.kpr == pr and d.kpt == pt and d.kpb == pb) then
        d.kl, d.kb, d.kr, d.kt, d.kpl, d.kpr, d.kpt, d.kpb = l, b, r, t, pl, pr, pt, pb
        d.key = true
        l, b, r, t = l / 10, b / 10, r / 10, t / 10
        local x, y, w, h = S.PanelRect(l, b, r, t, pl, pr, pt, pb)
        f:ClearAllPoints()
        f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
        f:SetSize(math.max(1, w), math.max(1, h))
    end
    f:Show()
end

local function step(label, fn, self)
    if CW.Modules.prof then return CW.Modules.Time("Skin step " .. label, fn, self) end
    return fn(self)
end
local function placeAll() for _, d in pairs(decors) do place(d) end end
function M:Tick()
    step("place", placeAll, self)
end

--- Rebuild everything from the settings (also called when an option changes or the module turns off).
function M:Refresh()
    local want = self.enabled and S.Targets(self.db) or {}
    for id, d in pairs(decors) do
        if not want[id] then d.frame:Hide(); d.key = nil; d.frames = {} end
    end
    for id, w in pairs(want) do
        local d = decors[id]
        if not d then
            local f = CreateFrame("Frame", "TemperedWorksSkin" .. id, UIParent, "BackdropTemplate")
            f:SetFrameStrata("BACKGROUND")
            d = { frame = f }
            decors[id] = d
        end
        d.kind, d.frames, d.key, d.padKey = w.kind, w.frames, nil, id == "chat" and "chat" or id:sub(5)
        dress(d)
    end
    local anyBars = false
    for id in pairs(want) do if id:match("^bars") then anyBars = true end end
    setFaded(ART_BARS, (self.enabled and self.db.hideBarArt and anyBars) and true or false)
    self:Tick()
end
M.OnOption = M.Refresh

function M:OnEnable() self:Refresh() end
function M:OnDisable() self:Refresh() end

M:On("PLAYER_ENTERING_WORLD", function(self) self:Refresh() end) -- frames may be created or re-laid out by a loading screen
M:Every(0.5, function(self) self:Tick() end)

--- /tw skin: which Blizzard frames this client has (to adjust the lists above for Forever).
CW.Modules.RegisterCommand(M, "skin", function(self, sub, _, say)
    local function report(name, found) say(name .. ": " .. (found and "found" or "absent")) end
    for _, bar in ipairs(BARS) do
        if bar.prefix then report(bar.prefix .. "1", _G[bar.prefix .. "1"] ~= nil) end
        for _, n in ipairs(bar.names or {}) do report(n, resolve(n) ~= nil) end
    end
    for _, n in ipairs(CHAT) do report(n, resolve(n) ~= nil) end
    for _, n in ipairs(ART_BARS) do report(n, resolve(n) ~= nil) end
end)
