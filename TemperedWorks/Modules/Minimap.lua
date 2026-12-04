local ADDON_NAME, CW = ...
local L = CW.L

-- Minimap: the minimap as a module of its own. TemperedWorks's ring (drawn from the Skin module's current skin), moving the
-- minimap, a pop-up bag for addon buttons, a tracking button, a hearthstone button, the day/night badge, switches for the game's
-- mail / add-ons / clock / zone / calendar details, and the sub-module Minimap clock (Modules/MinimapClock.lua).
-- Everything made transparent or moved here is put back when the module turns off.
local Theme, HUD = CW.Theme, CW.HUD
local S = CW.Skin
local format, floor, abs = string.format, math.floor, math.abs
local resolve, setFaded = S.resolve, S.SetFaded

local ART_MINIMAP = { "MinimapBorder", "MinimapBorderTop", "MinimapCluster.BorderTop", "MinimapCompassTexture" }
-- Minimap details switched by options (alpha 0 as well).
local MAP_MAIL = { "MiniMapMailFrame", "MinimapCluster.IndicatorFrame.MailFrame", "MiniMapMailIcon" }
local MAP_CLOCK = { "TimeManagerClockButton", "MinimapCluster.Clock" }
local MAP_ZONE = { "MinimapZoneTextButton", "MinimapZoneText", "MinimapCluster.ZoneTextButton", "MinimapCluster.BorderTop.ZoneTextButton" }
local MAP_ADDONS = { "AddonCompartmentFrame", "MinimapCluster.IndicatorFrame.AddonCompartment" }
local MAP_TRACK = { "MiniMapTracking", "MiniMapTrackingButton", "MinimapCluster.Tracking" }
local MAP_CALENDAR = { "GameTimeFrame", "MinimapCluster.GameTimeFrame" }
local MAP_CYCLE = { "@cycle" } -- the day/night icon, a different frame from the calendar button

local defaults = { minimap = true, ringScale = 130,
    mapMove = false, mapX = 0, mapY = 0, addonButtons = "show", bagColumns = 5, bagX = 55, bagY = -55, bagDir = "down",
    trackMode = "show", trackX = -55, trackY = 55, trackDir = "down", mail = "show",
    showAddons = true, showClock = true, showZone = true, showCalendar = true, calendarStyle = "game", calendarX = 40, calendarY = 66,
    hearth = false, hearthX = 66, hearthY = 40 }
local DIRS = { { "down", L["Down"] }, { "up", L["Up"] }, { "left", L["Left"] }, { "right", L["Right"] } }
local options = {}
for _, o in ipairs({
    { key = "minimap", basic = true, group = L["Minimap"], type = "check", label = L["Minimap ring"], hint = L["An ornamental ring around the minimap; the game's own border is hidden."] },
    { key = "ringScale", group = L["Minimap"], type = "number", min = 105, max = 170, step = 5, label = L["Ring size (%)"], hint = L["Size of the ring compared to the minimap."] },
    { key = "mapMove", basic = true, group = L["Minimap"], type = "check", label = L["Move the minimap"], hint = L["Offsets the minimap from where the game puts it (not while in combat)."] },
    { key = "mapX", group = L["Minimap"], type = "number", min = -1000, max = 1000, step = 5, label = L["Minimap horizontal offset"], hint = L["Positive moves it right."] },
    { key = "mapY", group = L["Minimap"], type = "number", min = -1000, max = 1000, step = 5, label = L["Minimap vertical offset"], hint = L["Positive moves it up."] },
    { key = "addonButtons", group = L["Addon buttons"], type = "choice", label = L["Addon buttons"], hint = L["Addon buttons around the minimap: leave them, gather them in a pop-up bag opened by one button, or hide them. Shift-drag the bag button to move it."],
      choices = { { "show", L["Leave them"] }, { "bag", L["In a bag"] }, { "hide", L["Hidden"] } } },
    { key = "bagX", group = L["Addon buttons"], type = "number", min = -400, max = 400, step = 1, label = L["Bag button: horizontal position"], hint = L["From the minimap's centre; positive is right."] },
    { key = "bagY", group = L["Addon buttons"], type = "number", min = -400, max = 400, step = 1, label = L["Bag button: vertical position"], hint = L["From the minimap's centre; positive is up."] },
    { key = "bagDir", group = L["Addon buttons"], type = "choice", choices = DIRS, label = L["Bag opens"], hint = L["Which way the pop-up opens from its button."] },
    { key = "bagColumns", group = L["Addon buttons"], type = "number", min = 2, max = 10, step = 1, label = L["Buttons per row in the bag"], hint = L["Width of the pop-up."] },
    { key = "trackMode", group = L["Tracking"], type = "choice", label = L["Tracking button"], hint = L["The game's tracking button on the minimap: leave it, replace it with TemperedWorks's own button (a list of your tracking types), or hide it. Shift-drag the button to move it."],
      choices = { { "show", L["The game's button"] }, { "custom", L["TemperedWorks button"] }, { "hide", L["Hidden"] } } },
    { key = "trackX", group = L["Tracking"], type = "number", min = -400, max = 400, step = 1, label = L["Tracking button: horizontal position"], hint = L["From the minimap's centre; positive is right."] },
    { key = "trackY", group = L["Tracking"], type = "number", min = -400, max = 400, step = 1, label = L["Tracking button: vertical position"], hint = L["From the minimap's centre; positive is up."] },
    { key = "trackDir", group = L["Tracking"], type = "choice", choices = DIRS, label = L["Tracking list opens"], hint = L["Which way the list opens from its button."] },
    { key = "mail", group = L["Details"], type = "choice", label = L["Mail icon"], hint = L["Info bar: hide the minimap icon and turn on the Mail block in the information bar's settings."],
      choices = { { "show", L["On the minimap"] }, { "hide", L["Hidden"] }, { "infobar", L["Info bar"] } } },
    { key = "showAddons", group = L["Details"], type = "check", label = L["Show the Add-ons button"], hint = L["The game's own Add-ons list button next to the minimap."] },
    { key = "hearth", basic = true, group = L["Hearthstone"], type = "check", label = L["Hearthstone button"], hint = L["A button next to the day/night icon that takes you home. Left-click: Astral Recall for shamans, otherwise the hearthstone. Right-click: hearthstone (shamans) or a menu of known teleports and portals (mages). Shift-drag to move it."] },
    { key = "hearthX", group = L["Hearthstone"], type = "number", min = -400, max = 400, step = 1, label = L["Hearthstone button: horizontal position"], hint = L["From the minimap's centre; positive is right."] },
    { key = "hearthY", group = L["Hearthstone"], type = "number", min = -400, max = 400, step = 1, label = L["Hearthstone button: vertical position"], hint = L["From the minimap's centre; positive is up."] },
    { key = "showClock", basic = true, group = L["Details"], type = "check", label = L["Show the clock"], hint = L["The game's clock on the minimap."] },
    { key = "showZone", group = L["Details"], type = "check", label = L["Show the zone name"], hint = L["The zone name above the minimap."] },
    { key = "showCalendar", group = L["Details"], type = "check", label = L["Show the calendar button"], hint = L["The calendar button on the minimap."] },
    { key = "calendarStyle", group = L["Day/night icon"], type = "choice", label = L["Day/night icon style"], hint = L["The game's sun and moon icon, or a badge in the minimap's style. Only the badge can be shift-dragged; the game's own icon is moved with the two positions below."],
      choices = { { "game", L["The game's"] }, { "badge", L["Badge"] }, { "gamemoved", L["The game's, moved"] }, { "hidden", L["Hidden"] } } },
    { key = "calendarX", group = L["Day/night icon"], type = "number", min = -400, max = 400, step = 1, label = L["Day/night icon: horizontal position"], hint = L["From the minimap's centre; positive is right."] },
    { key = "calendarY", group = L["Day/night icon"], type = "number", min = -400, max = 400, step = 1, label = L["Day/night icon: vertical position"], hint = L["From the minimap's centre; positive is up."] },
}) do options[#options + 1] = o end
for k, v in pairs(CW.MinimapClock.defaults) do defaults[k] = v end
for _, o in ipairs(CW.MinimapClock.options) do options[#options + 1] = o end

local M = CW.Modules.Register("Minimap", {
    category = "interface",
    title = L["Minimap"],
    desc = L["The minimap: ornamental ring, position, button bag, tracking and hearthstone buttons, details, and a themed clock."],
    icon = "pin",
    default = false,
    defaults = defaults,
    options = options,
    subpages = {
        { title = L["Details"], icon = "list", groups = { L["Details"] }, desc = L["Which of the game's own minimap elements to show: mail, add-ons, clock, zone name, calendar."] },
        { title = L["Buttons"], icon = "pin", groups = { L["Addon buttons"], L["Tracking"], L["Hearthstone"], L["Day/night icon"] }, desc = L["Addon button bag, tracking, hearthstone and day/night buttons."] },
        CW.MinimapClock.subpage,
    },
})
S.minimapMod = M


----------------------------------------------------------------------
-- Minimap: position, button bag, details
----------------------------------------------------------------------
local floor_ = floor
local mapOrig  -- first anchor of the minimap frame before we moved it

local function mapFrame() return MinimapCluster or Minimap end

function M:ApplyMapPosition()
    local f = mapFrame()
    if not (f and f.GetPoint) then return end
    if self.enabled and self.db.mapMove then
        if InCombatLockdown and InCombatLockdown() then return end
        if not mapOrig then
            local p, rel, rp, x, y = f:GetPoint(1)
            if not p then return end
            mapOrig = { p, rel or UIParent, rp or p, x or 0, y or 0 }
        end
        local wx, wy = mapOrig[4] + (self.db.mapX or 0), mapOrig[5] + (self.db.mapY or 0)
        local _, _, _, cx, cy = f:GetPoint(1)
        if cx ~= wx or cy ~= wy then
            f:ClearAllPoints()
            f:SetPoint(mapOrig[1], mapOrig[2], mapOrig[3], wx, wy)
        end
    elseif mapOrig then
        if InCombatLockdown and InCombatLockdown() then return end
        f:ClearAllPoints()
        f:SetPoint(mapOrig[1], mapOrig[2], mapOrig[3], mapOrig[4], mapOrig[5])
        mapOrig = nil
    end
end

-- Addon buttons (LibDBIcon and similar) that live on the minimap; the game's own are never touched.
--- Round badge button in the minimap's style (dark disc, gold ring, glyph): the hearthstone's format; the secondary
--- buttons (bag, tracking) are the same at a smaller size. `template` makes it secure when needed.
local function badgeButton(name, template, size, glyph, glyphSize, tint)
    local b = CreateFrame("Button", name, Minimap, template)
    b:SetSize(size, size)
    b:SetFrameLevel(Minimap:GetFrameLevel() + 6)
    b.badge = b:CreateTexture(nil, "ARTWORK", nil, 0)
    b.badge:SetTexture(Theme.Art.hearthBadge)
    Theme.Tint(b.badge, "hearthBadge")
    b.badge:SetAllPoints()
    b.icon = Theme.CreateIcon(b, glyph, glyphSize, tint, "OVERLAY") -- above the badge, whatever the creation order
    b.icon:SetPoint("CENTER")
    b.tint = tint
    b:HookScript("OnEnter", function(btn) btn.icon:SetVertexColor(Theme.Color("goldBright")) end)
    b:HookScript("OnLeave", function(btn) btn.icon:SetVertexColor(Theme.Color(btn.tint)); GameTooltip:Hide() end)
    return b
end

local function badgeTip(b, title)
    b:HookScript("OnEnter", function(btn)
        GameTooltip:SetOwner(btn, "ANCHOR_LEFT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine(L["Shift-drag to move"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
end

-- the game's own minimap pieces, never gathered
local GAME_MAP = { "^MiniMapTracking", "^MiniMapMail", "^MiniMapBattlefield", "^MiniMapLFG", "^MiniMapWorldMap", "^MinimapZoom",
    "^MiniMapInstance", "^GameTime", "^TimeManager", "^QueueStatus", "^MinimapBackdrop", "^MinimapZone", "^MinimapCompass",
    "^MiniMapPing", "^MinimapBorder", "^MiniMapVoice", "^MinimapCluster", "^TemperedWorks", "^AddonCompartment" }
local function isAddonButton(f)
    local n = f.GetName and f:GetName()
    if not n then return false end
    for _, pat in ipairs(GAME_MAP) do if n:find(pat) then return false end end
    if n:find("^LibDBIcon10_") or n:find("MinimapButton") or n:find("MiniMapButton") then return true end
    -- other addon buttons: a named button with "minimap" in its name
    return f.GetObjectType and f:GetObjectType() == "Button" and n:lower():find("minimap", 1, true) ~= nil
end

--- Frames that may hold addon buttons: the minimap itself and its backdrop (some addons parent there).
-- The minimap carries every map pin of every addon (hundreds of frames with Questie and the like): the children are
-- listed only when their number changed or every few seconds, and a frame found not to be an addon button is never tested
-- again (its name and type cannot change).
local bagged = {}   -- button -> { parent, points }
local NONE = {}
local notButton = setmetatable({}, { __mode = "k" })
local SCAN_EVERY = 5
local function childCount()
    local n = Minimap and Minimap.GetNumChildren and Minimap:GetNumChildren() or 0
    local bd = resolve("MinimapBackdrop")
    return n + (bd and bd.GetNumChildren and bd:GetNumChildren() or 0), bd
end
local function newButtons(self)
    local n, bd = childCount()
    local now = GetTime and GetTime() or 0
    if n == self.scanN and now - (self.scanT or 0) < SCAN_EVERY then return end
    self.scanN, self.scanT = n, now
    local found
    for _, p in ipairs({ Minimap, bd }) do
        if p and p.GetChildren then
            for _, ch in ipairs({ p:GetChildren() }) do
                if not bagged[ch] and not notButton[ch] then
                    if isAddonButton(ch) then found = found or {}; found[#found + 1] = ch else notButton[ch] = true end
                end
            end
        end
    end
    return found
end

--- Close a pop-up on a click outside it, or once the cursor has been away from it (and its button) for 3 seconds.
local function autoClose(pop, btn)
    local away, wasDown = 0, false
    pop:SetScript("OnUpdate", function(f, dt)
        -- polled rather than an event: works on every client
        local down = IsMouseButtonDown and (IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")) or false
        local pressed = down and not wasDown
        wasDown = down
        if f:IsMouseOver() or btn:IsMouseOver() or (f.sub and f.sub:IsShown() and f.sub:IsMouseOver()) then away = 0; return end
        if pressed then away = 0; f:Hide(); return end
        away = away + dt
        if away >= 3 then away = 0; f:Hide() end
    end)
    pop:HookScript("OnShow", function() away = 0 end)
end


local function layoutBag(self)
    local bag = self.bag
    local cols, n = math.max(1, self.db.bagColumns or 5), 0
    for _, b in ipairs(self.bagList) do
        -- a button its addon hides takes no slot (no hole in the grid); it is laid out again when it shows up
        local i = b:IsShown() and n or 0
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", bag, "TOPLEFT", 8 + (i % cols) * 34, -8 - floor(i / cols) * 34)
        if b:IsShown() then n = n + 1 end
    end
    local rows = math.max(1, math.ceil(n / cols))
    bag:SetSize(16 + math.min(cols, math.max(n, 1)) * 34, 16 + rows * 34)
    end

function M:ApplyBag()
    local mode = self.db.addonButtons
    local on = self.enabled and (mode == "bag" or mode == "hide") and Minimap
    if on and not self.bag then
        local bag = CreateFrame("Frame", "TemperedWorksMinimapBag", UIParent, "BackdropTemplate")
        bag:SetFrameStrata("DIALOG")
        Theme.Surface(bag, "bg", "border")
        bag:Hide()
        local tg = badgeButton(nil, nil, 26, "mm_bag", 15, "gold")
        badgeTip(tg, L["Addon buttons"])
        tg:SetScript("OnClick", function() bag:SetShown(not bag:IsShown()) end)
        autoClose(bag, tg)
        self:MakeDraggable(tg, "bagX", "bagY")
        bag.toggle = tg
        self:PositionButtons()
        self.bag, self.bagList = bag, {}
    end
    if on then
        local changed = false
        for _, ch in ipairs(newButtons(self) or NONE) do
            if not bagged[ch] then
                local pts = {}
                for i = 1, ch:GetNumPoints() do pts[i] = { ch:GetPoint(i) } end
                bagged[ch] = { ch:GetParent(), pts, ch:GetFrameStrata(), ch:GetFrameLevel(), ch:GetAlpha(),
                    ch.HasFixedFrameStrata and ch:HasFixedFrameStrata(), ch.HasFixedFrameLevel and ch:HasFixedFrameLevel() }
                self.bagList[#self.bagList + 1] = ch
                ch:SetParent(self.bag)
                -- above the bag's own background, whatever strata the addon gave its button
                -- LibDBIcon locks its buttons' strata and level (SetFixedFrame*): unlock them, or they stay behind the bag
                if ch.SetFixedFrameStrata then ch:SetFixedFrameStrata(false); ch:SetFixedFrameLevel(false) end
                ch:SetFrameStrata(self.bag:GetFrameStrata()); ch:SetFrameLevel(self.bag:GetFrameLevel() + 20)
                changed = true
            end
        end
        for _, b in ipairs(self.bagList) do
            if b:GetParent() ~= self.bag then
                b:SetParent(self.bag)
                if b.SetFixedFrameStrata then b:SetFixedFrameStrata(false); b:SetFixedFrameLevel(false) end
                b:SetFrameStrata(self.bag:GetFrameStrata()); b:SetFrameLevel(self.bag:GetFrameLevel() + 20); changed = true
            end
            -- an addon (LibDBIcon...) may put its button back around the minimap: lay the bag out again
            local _, rel = b:GetPoint(1)
            if rel ~= self.bag then changed = true end
            -- LibDBIcon's "show on mouse over" fades a button out when the pointer leaves the minimap: keep it visible
            if b.fadeOut and b.fadeOut.Stop then b.fadeOut:Stop() end
            if mode == "bag" and b:GetAlpha() ~= 1 then b:SetAlpha(1) end
        end
        local sig = 0 -- which buttons are shown, as a number (a table + concat per tick before)
        for _, b in ipairs(self.bagList) do sig = (sig * 2 + (b:IsShown() and 1 or 0)) % 2147483647 end
        if changed or self.bagCols ~= self.db.bagColumns or self.bagSig ~= sig then
            self.bagCols, self.bagSig = self.db.bagColumns, sig
            layoutBag(self)
        end
        self.bag.toggle:SetShown(mode == "bag" and #self.bagList > 0)
        if mode == "hide" then self.bag:Hide() end
    elseif self.bag then
        for b, saved in pairs(bagged) do
            b:SetParent(saved[1] or Minimap)
            if saved[5] then b:SetAlpha(saved[5]) end
            if saved[3] then b:SetFrameStrata(saved[3]); b:SetFrameLevel(saved[4] or 1) end
            if b.SetFixedFrameStrata then
                if saved[6] then b:SetFixedFrameStrata(true) end
                if saved[7] then b:SetFixedFrameLevel(true) end
            end
            b:ClearAllPoints()
            for _, p in ipairs(saved[2]) do b:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
        end
        bagged, self.bagList = {}, {}
        self.bag:Hide()
        self.bag.toggle:Hide()
    end
end

--- Shift-drag moves a button around the minimap; the offsets land in the settings.
function M:MakeDraggable(btn, kx, ky)
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(b)
        if not (IsShiftKeyDown and IsShiftKeyDown()) then return end
        b:SetScript("OnUpdate", function()
            local cx, cy = GetCursorPosition()
            local sc, mx, my = Minimap:GetEffectiveScale(), Minimap:GetCenter()
            if not (mx and my and sc) then return end
            self.db[kx], self.db[ky] = floor_(cx / sc - mx + 0.5), floor_(cy / sc - my + 0.5)
            self:PositionButtons()
        end)
    end)
    btn:SetScript("OnDragStop", function(b) b:SetScript("OnUpdate", nil) end)
end

--- Place the bag and tracking buttons (and the way their pop-ups open) from the settings.
function M:PositionButtons()
    local db = self.db
    local function put(btn, pop, x, y, dir)
        if not btn then return end
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", x or 0, y or 0)
        if pop then
            local p, rp, dx, dy = S.OpenAnchor(dir)
            pop:ClearAllPoints()
            pop:SetPoint(p, btn, rp, dx, dy)
        end
    end
    put(self.bag and self.bag.toggle, self.bag, db.bagX, db.bagY, db.bagDir)
    put(self.trackBtn, self.trackPop, db.trackX, db.trackY, db.trackDir)
    -- the hearthstone button is secure: it cannot be moved in combat
    if not (InCombatLockdown and InCombatLockdown()) then put(self.hearthBtn, nil, db.hearthX, db.hearthY) end
    put(self.calBtn, nil, db.calendarX, db.calendarY)
    local game = db.calendarStyle == "gamemoved" and resolve("@cycle")
    if game then put(game, nil, db.calendarX, db.calendarY) end
end

----------------------------------------------------------------------
-- Tracking: TemperedWorks's own button and list
----------------------------------------------------------------------

--- { index, name, texture, active } of the tracking types the client offers (empty when the API is missing).
local function trackingList()
    local out = {}
    local ns = C_Minimap
    local count = (ns and ns.GetNumTrackingTypes and ns.GetNumTrackingTypes()) or (GetNumTrackingTypes and GetNumTrackingTypes()) or 0
    local info = (ns and ns.GetTrackingInfo) or GetTrackingInfo
    if not info then return out end
    for i = 1, count do
        local a, b, c = info(i)
        local name, tex, active
        if type(a) == "table" then name, tex, active = a.name, a.texture, a.active else name, tex, active = a, b, c end
        if name then out[#out + 1] = { i, name, tex, active } end
    end
    return out
end

local TRACK_W = 250

function M:RefreshTracking()
    local btn, pop = self.trackBtn, self.trackPop
    if not btn then return end
    local list = trackingList()
    pop.rows = pop.rows or {}
    for i, t in ipairs(list) do
        local r = pop.rows[i]
        if not r then
            -- plain text row (no button skin): colour tells the state, a check mark flags the active ones
            r = CreateFrame("Button", nil, pop)
            r:SetSize(TRACK_W, 22)
            r.text = Theme.CreateFontString(r, 12, "white")
            r.text:SetPoint("LEFT", r, "LEFT", 26, 0); r.text:SetPoint("RIGHT", r, "RIGHT", -26, 0)
            r.text:SetJustifyH("LEFT"); r.text:SetWordWrap(false) -- clip rather than run into the check mark
            r.ico = r:CreateTexture(nil, "ARTWORK"); r.ico:SetSize(16, 16); r.ico:SetPoint("LEFT", r, "LEFT", 5, 0)
            -- game texture rather than a glyph: the UI fonts have no check mark character
            r.check = r:CreateTexture(nil, "OVERLAY"); r.check:SetSize(16, 16); r.check:SetPoint("RIGHT", r, "RIGHT", -6, 0)
            r.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
            r.paint = function(b)
                local hov = b:IsMouseOver()
                local key = b.active and (hov and "doneDark" or "done") or (hov and "paleYellow" or "white")
                b.text:SetTextColor(Theme.Color(key))
                b.check:SetVertexColor(Theme.Color(key))
            end
            r:SetScript("OnEnter", r.paint)
            r:SetScript("OnLeave", r.paint)
            r:SetScript("OnClick", function(b)
                local set = (C_Minimap and C_Minimap.SetTracking) or SetTracking
                -- read the live state: the cached one is stale when clicks come faster than the refresh
                local now = b.active
                for _, t in ipairs(trackingList()) do if t[1] == b.index then now = t[4] end end
                if set then set(b.index, not now) end
                if C_Timer and C_Timer.After then C_Timer.After(0.2, function() M:RefreshTracking() end) else M:RefreshTracking() end
            end)
            pop.rows[i] = r
        end
        -- two columns, filled top to bottom
        local perCol = math.ceil(#list / 2)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", pop, "TOPLEFT", 8 + floor((i - 1) / perCol) * (TRACK_W + 8), -8 - ((i - 1) % perCol) * 26)
        r.index, r.active = t[1], t[4]
        r.text:SetText(t[2]); r.ico:SetTexture(t[3])
        r.check:SetShown(t[4] and true or false)
        r:paint()
        r:Show()
    end
    for i = #list + 1, #pop.rows do pop.rows[i]:Hide() end
    pop:SetSize(16 + 2 * TRACK_W + 8, 16 + math.max(1, math.ceil(#list / 2)) * 26)
end

function M:ApplyTracking()
    local mode = self.db.trackMode
    setFaded(MAP_TRACK, self.enabled and mode ~= "show" and true or false, true)
    local on = self.enabled and mode == "custom" and Minimap
    if on and not self.trackBtn then
        local btn = badgeButton(nil, nil, 26, "mm_track", 15, "gold")
        badgeTip(btn, L["Tracking button"])
        local pop = CreateFrame("Frame", "TemperedWorksTrackingList", UIParent, "BackdropTemplate")
        pop:SetFrameStrata("FULLSCREEN_DIALOG"); pop:SetFrameLevel(100); pop:EnableMouse(true)
        Theme.Surface(pop, "bg", "border")
        pop:Hide()
        btn:SetScript("OnClick", function() self:RefreshTracking(); pop:SetShown(not pop:IsShown()) end)
        autoClose(pop, btn)
        self:MakeDraggable(btn, "trackX", "trackY")
        self.trackBtn, self.trackPop = btn, pop
        self:PositionButtons()
    end
    if self.trackBtn then
        self.trackBtn:SetShown(on and true or false)
        if not on then self.trackPop:Hide() else self:RefreshTracking() end
    end
end

----------------------------------------------------------------------
-- Hearthstone button
----------------------------------------------------------------------
local HEARTH_ITEM, ASTRAL_RECALL = 6948, 556

local function itemCooldown(id)
    local f = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
    if not f then return 0 end
    local ok, start, duration = pcall(f, id)
    if not ok or type(start) ~= "number" or type(duration) ~= "number" or (issecretvalue and (issecretvalue(start) or issecretvalue(duration))) then return 0 end
    return S.Remaining(start, duration, GetTime())
end

local function spellCooldown(id)
    local ok, a, b
    if C_Spell and C_Spell.GetSpellCooldown then
        local ok2, info = pcall(C_Spell.GetSpellCooldown, id)
        if ok2 and type(info) == "table" then ok, a, b = true, info.startTime, info.duration end
    elseif GetSpellCooldown then
        ok, a, b = pcall(GetSpellCooldown, id)
    end
    if not ok or type(a) ~= "number" or type(b) ~= "number" or (issecretvalue and (issecretvalue(a) or issecretvalue(b))) then return 0 end
    return S.Remaining(a, b, GetTime())
end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    return GetSpellInfo and (GetSpellInfo(id)) or nil
end
local function isShaman() local _, c = UnitClass("player"); return c == "SHAMAN" end
local function knowsAstral()
    if not isShaman() then return false end
    return (IsPlayerSpell and IsPlayerSpell(ASTRAL_RECALL)) or (IsSpellKnown and IsSpellKnown(ASTRAL_RECALL)) or false
end

local function isMage() local _, c = UnitClass("player"); return c == "MAGE" end

-- Mage teleports and portals; only the known ones are listed.
local MAGE_TELEPORTS = { 3561, 3562, 3565, 32271, 3567, 3563, 3566, 32272, 33690, 35715, 49358, 49359, 53140, 88342, 88344,
    132621, 132627, 224869, 193759, 281403, 281404, 344587 }
local MAGE_PORTALS = { 10059, 11416, 11419, 32266, 11417, 11418, 11420, 32267, 33691, 35717, 49361, 49360, 53142, 88345,
    88346, 132620, 132626, 224871, 281400, 281402, 344597 }
-- Destinations in display order: faction first (A Alliance, H Horde, C both), then popularity. { emblem, faction, spell ids }
local DEST = {
    { "stormwind", "A", 3561, 10059 }, { "ironforge", "A", 3562, 11416 }, { "darnassus", "A", 3565, 11419 },
    { "exodar", "A", 32271, 32266 }, { "theramore", "A", 49359, 49360 }, { "boralus", "A", 281403, 281400 },
    { "orgrimmar", "H", 3567, 11417 }, { "undercity", "H", 3563, 11418 }, { "thunderbluff", "H", 3566, 11420 },
    { "silvermoon", "H", 32272, 32267 }, { "stonard", "H", 49358, 49361 }, { "dazaralor", "H", 281404, 281402 },
    { "dalaran", "C", 53140, 53142, 224869, 224871 }, { "shattrath", "C", 33690, 33691, 35715, 35717 },
    { "oribos", "C", 344587, 344597 }, { "vale", "C", 132621, 132627, 132620, 132626 },
    { "tolbarad", "C", 88342, 88344, 88345, 88346 }, { "guardian", "C", 193759 },
}
-- spell -> emblem (Art/Icon/tp_<name>), faction and rank; a spell not listed keeps the group icon and goes last
local DEST_ICON, DEST_FACTION, DEST_RANK = {}, {}, {}
for rank, d in ipairs(DEST) do
    for i = 3, #d do DEST_ICON[d[i]], DEST_FACTION[d[i]], DEST_RANK[d[i]] = "tp_" .. d[1], d[2], rank end
end
local FACTION_LABEL = { A = L["Alliance"], H = L["Horde"], C = L["Both factions"] }

local DEST_NAME = {
    stormwind = L["Stormwind"],
    ironforge = L["Ironforge"],
    darnassus = L["Darnassus"],
    exodar = L["Exodar"],
    orgrimmar = L["Orgrimmar"],
    undercity = L["Undercity"],
    thunderbluff = L["Thunder Bluff"],
    silvermoon = L["Silvermoon"],
    shattrath = L["Shattrath"],
    dalaran = L["Dalaran"],
    theramore = L["Theramore"],
    stonard = L["Stonard"],
    tolbarad = L["Tol Barad"],
    boralus = L["Boralus"],
    dazaralor = L["Dazar'alor"],
    oribos = L["Oribos"],
    vale = L["Vale of Eternal Blossoms"],
    guardian = L["Hall of the Guardian"],
}

local MAGE_REAGENT = { tp = 17031, pt = 17032 } -- Rune of Teleportation / Rune of Portals
local ROOT_W, ROW_H = 210, 24
local function knownSpell(id)
    return (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id)) or false
end

--- The two menu entries with their known spells and rune count; `fake` (/tw portals) fills in sample data.
local function portalGroups(fake)
    local groups = {
        { key = "tp", label = L["Teleport"], icon = "teleport", ids = MAGE_TELEPORTS },
        { key = "pt", label = L["Portal"], icon = "portal", ids = MAGE_PORTALS },
    }
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    for _, g in ipairs(groups) do
        g.list = {}
        local seen = {}
        for i, id in ipairs(g.ids) do
            local full = spellName(id)
            -- test mode: a destination this client has no spell for still shows, under its city name
            if fake and not full and DEST_ICON[id] then full = DEST_NAME[DEST_ICON[id]:sub(4)] end
            if full and (fake or knownSpell(id)) and not (fake and seen[full]) then
                seen[full] = true -- test mode: one line per name, not one per faction
                -- "Teleport: Orgrimmar" -> "Orgrimmar" (the entry already says what it is)
                g.list[#g.list + 1] = { name = full, icon = DEST_ICON[id], faction = DEST_FACTION[id] or "C", rank = DEST_RANK[id] or 99, label = full:match("^[^:：]+[:：]%s*(.+)$") or full }
            end
        end
        table.sort(g.list, function(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.label < b.label end)
        g.runes = fake and (g.key == "tp" and 28 or 12) or (count and count(MAGE_REAGENT[g.key]) or 0)
    end
    return groups
end

local function hoverText(row)
    row:SetScript("OnEnter", function(b) b.text:SetTextColor(Theme.Color("goldBright")) end)
    row:SetScript("OnLeave", function(b) b.text:SetTextColor(Theme.Color("text")) end)
end

--- Second level: the spells of one group. Secure rows (spells cannot be cast from an insecure menu): out of combat only.
function M:ShowPortalSub(g)
    local pop = self.portalPop
    if not pop or (InCombatLockdown and InCombatLockdown()) then return end
    local sub = pop.sub
    if not sub then
        sub = CreateFrame("Frame", nil, pop, "BackdropTemplate")
        sub:SetFrameLevel(pop:GetFrameLevel() + 5); sub:EnableMouse(true)
        Theme.Surface(sub, "bg", "border")
        sub.rows = {}
        sub.title = Theme.CreateFontString(sub, 12, "gold")
        sub.title:SetPoint("TOPLEFT", 14, -10)
        pop.sub = sub
    end
    if sub.group == g.key and sub:IsShown() then sub:Hide(); return end -- second click on the same entry closes it
    sub.group = g.key
    sub.title:SetText(g.label)
    -- faction headings only when the list mixes factions (a real mage mostly knows one side's)
    local mixed = false
    for _, e in ipairs(g.list) do if e.faction ~= g.list[1].faction then mixed = true end end
    sub.heads = sub.heads or {}
    local y, last, nh = 30, nil, 0
    for i, e in ipairs(g.list) do
        if mixed and e.faction ~= last then
            nh = nh + 1
            local h = sub.heads[nh]
            if not h then
                h = Theme.CreateFontString(sub, 11, "muted")
                sub.heads[nh] = h
            end
            h:SetText(FACTION_LABEL[e.faction]); h:ClearAllPoints(); h:SetPoint("TOPLEFT", sub, "TOPLEFT", 14, -y - 4); h:Show()
            y = y + 22
        end
        last = e.faction
        local row = sub.rows[i]
        if not row then
            row = CreateFrame("Button", nil, sub, "SecureActionButtonTemplate")
            row:SetSize(TRACK_W, ROW_H)
            row:RegisterForClicks("AnyDown", "AnyUp")
            row.icon = Theme.CreateIcon(row, "teleport", 16, "gold"); row.icon:SetPoint("LEFT", 6, 0)
            row.text = Theme.CreateFontString(row, 12, "text")
            row.text:SetPoint("LEFT", 26, 0); row.text:SetPoint("RIGHT", -4, 0)
            row.text:SetJustifyH("LEFT")
            hoverText(row)
            -- hide on release only: hiding on the press would swallow the release that casts (key-up clients)
            row:HookScript("OnClick", function(_, _, down) if not down then pop:Hide() end end)
            sub.rows[i] = row
        end
        row.icon:SetTexture(Theme.IconPath(e.icon or g.icon))
        row:SetAttribute("type", not pop.fake and "spell" or nil)
        row:SetAttribute("spell", e.name)
        row.text:SetText(e.label)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", sub, "TOPLEFT", 8, -y)
        y = y + ROW_H
        row:Show()
    end
    for i = #g.list + 1, #sub.rows do sub.rows[i]:Hide() end
    for i = nh + 1, #sub.heads do sub.heads[i]:Hide() end
    sub:SetSize(16 + TRACK_W, y + 8)
    sub:ClearAllPoints()
    -- grows away from the screen edge like the root menu: upward when that one opened upward
    local v, h = pop.up and "BOTTOM" or "TOP", pop.right and "LEFT" or "RIGHT"
    sub:SetPoint(v .. h, pop, v .. (pop.right and "RIGHT" or "LEFT"), pop.right and 6 or -6, 0)
    sub:Show()
end

--- First level: Teleport / Portal with the matching rune count; an entry with no known spell is left out.
function M:RefreshPortalMenu(fake)
    local pop = self.portalPop
    if not pop or (InCombatLockdown and InCombatLockdown()) then return end
    pop.fake = fake
    if pop.sub then pop.sub:Hide() end
    pop.rows = pop.rows or {}
    local n = 0
    for _, g in ipairs(portalGroups(fake)) do
        if #g.list > 0 then
            n = n + 1
            local row = pop.rows[n]
            if not row then
                row = CreateFrame("Button", nil, pop)
                row:SetSize(ROOT_W, ROW_H)
                row.icon = Theme.CreateIcon(row, "teleport", 16, "gold"); row.icon:SetPoint("LEFT", 6, 0)
                row.text = Theme.CreateFontString(row, 12, "text"); row.text:SetPoint("LEFT", 28, 0)
                row.arrow = Theme.CreateIcon(row, "chevron_right", 12, "muted"); row.arrow:SetPoint("RIGHT", -6, 0)
                row.count = Theme.CreateFontString(row, 12, "goldBright"); row.count:SetPoint("RIGHT", row.arrow, "LEFT", -6, 0)
                hoverText(row)
                row:SetScript("OnClick", function(r) M:ShowPortalSub(r.group) end)
                pop.rows[n] = row
            end
            row.group = g
            row.icon:SetTexture(Theme.IconPath(g.icon))
            row.text:SetText(g.label)
            row.count:SetText("x" .. g.runes)
            row.count:SetTextColor(Theme.Color(g.runes > 0 and "goldBright" or "muted"))
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", pop, "TOPLEFT", 8, -8 - (n - 1) * ROW_H)
            row:Show()
        end
    end
    for i = n + 1, #pop.rows do pop.rows[i]:Hide() end
    if not pop.empty then
        pop.empty = Theme.CreateFontString(pop, 12, "muted")
        pop.empty:SetPoint("TOPLEFT", 12, -12)
        pop.empty:SetText(L["No teleport known"])
    end
    pop.empty:SetShown(n == 0)
    pop:SetSize(16 + ROOT_W, 16 + math.max(1, n) * ROW_H)
end

--- Open the menu next to `anchor`, toward the screen's centre: above a low anchor, below a high one,
--- to the right of a left one. `fake` (/tw portals) shows sample data so it can be judged without a mage.
function M:OpenPortalMenu(anchor, fake)
    local pop = self.portalPop
    if not pop then return end
    if pop:IsShown() and pop.fake == fake then pop:Hide(); return end
    self:RefreshPortalMenu(fake)
    local bx, by = anchor:GetCenter()
    local ux, uy = UIParent:GetCenter()
    local up, right = (by or 0) < (uy or 0), (bx or 0) < (ux or 0)
    pop.right, pop.up = right, up
    pop:ClearAllPoints()
    pop:SetPoint((up and "BOTTOM" or "TOP") .. (right and "LEFT" or "RIGHT"), anchor,
        (up and "TOP" or "BOTTOM") .. (right and "LEFT" or "RIGHT"), 0, up and 4 or -4)
    pop:Show()
end

--- What the button offers: { { key, name, remaining } ... } in priority order (shamans: Astral Recall first).
local hearthBuf = {} -- reused: UpdateHearth runs every tick (tooltips read it right away, none keeps it)
local hearthPool = { {}, {} }
local function hearthOption(i, kind, name, left)
    local o = hearthPool[i]
    o.kind, o.name, o.left = kind, name, left
    return o
end
local function hearthOptions()
    local list = hearthBuf
    list[1], list[2] = nil, nil
    if knowsAstral() then list[#list + 1] = hearthOption(1, "spell", spellName(ASTRAL_RECALL) or L["Astral Recall"], spellCooldown(ASTRAL_RECALL)) end
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    local info = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if (count and count(HEARTH_ITEM) or 0) > 0 then
        list[#list + 1] = hearthOption(2, "item", (info and (info(HEARTH_ITEM))) or L["Hearthstone"], itemCooldown(HEARTH_ITEM))
    end
    return list
end

function M:ApplyHearth()
    local on = self.enabled and self.db.hearth and Minimap
    if on and not self.hearthBtn then
        -- our own badge with a hearthstone spiral, not a spell icon
        local b = badgeButton("TemperedWorksHearthButton", "SecureActionButtonTemplate", 34, "hearth", 22, "goldBright")
        b:RegisterForClicks("AnyDown", "AnyUp")
        b.time = Theme.CreateFontString(b, 11, "goldBright")
        b.time:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
        b.time:SetPoint("TOP", b, "BOTTOM", 0, -1)
        b:HookScript("OnEnter", function(btn)
            GameTooltip:SetOwner(btn, "ANCHOR_LEFT")
            GameTooltip:SetText(L["Hearthstone"])
            for _, o in ipairs(hearthOptions()) do
                GameTooltip:AddDoubleLine(o.name, o.left > 0 and S.FormatCooldown(o.left) or L["Ready"], 1, 1, 1, o.left > 0 and 1 or 0.4, o.left > 0 and 0.4 or 0.9, 0.4)
            end
            local bind = GetBindLocation and GetBindLocation()
            if bind then GameTooltip:AddLine(format(L["Home: %s"], bind), 0.8, 0.8, 0.8) end
            if isShaman() then GameTooltip:AddLine(L["Right-click: Hearthstone"], 0.6, 0.6, 0.6)
            elseif isMage() then GameTooltip:AddLine(L["Right-click: teleports and portals"], 0.6, 0.6, 0.6) end
            GameTooltip:AddLine(L["Shift-drag to move"], 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        local pop = CreateFrame("Frame", "TemperedWorksPortalMenu", UIParent, "BackdropTemplate")
        pop:SetFrameStrata("FULLSCREEN_DIALOG"); pop:SetFrameLevel(100); pop:EnableMouse(true)
        Theme.Surface(pop, "bg", "border")
        pop:Hide()
        autoClose(pop, b)
        b:HookScript("OnClick", function(_, button, down)
            if button == "RightButton" and down and isMage() then self:OpenPortalMenu(b) end
        end)
        self.portalPop = pop
        self:MakeDraggable(b, "hearthX", "hearthY")
        self.hearthBtn = b
        self:PositionButtons()
    end
    local b = self.hearthBtn
    if b and not (InCombatLockdown and InCombatLockdown()) then b:SetShown(on and true or false) end
end

--- Icon, time and click action from the current cooldowns (attributes only change out of combat).
function M:UpdateHearth()
    local b = self.hearthBtn
    if not (b and self.db.hearth and b:IsShown()) then return end
    local opts = hearthOptions()
    local shortest = opts[1] and opts[1].left
    b.time:SetText(shortest and shortest > 0 and S.FormatCooldown(shortest) or "")
    b.icon:SetVertexColor(Theme.Color(shortest ~= nil and shortest > 0 and "muted" or "goldBright"))
    -- left = Astral Recall (shaman) or the hearthstone; right = the hearthstone (shaman) or the portal menu (mage)
    local pick, alt = opts[1], opts[2]
    local menu = isMage()
    b:SetAlpha((pick or menu) and 1 or 0.35)
    local sig = (pick and pick.kind or "") .. "/" .. (alt and alt.kind or "")
    if not (InCombatLockdown and InCombatLockdown()) and b.cwPick ~= sig then
        b.cwPick = sig
        local function set(sfx, o)
            if not o then b:SetAttribute("type" .. sfx, nil); return end
            if o.kind == "spell" then
                b:SetAttribute("type" .. sfx, "spell"); b:SetAttribute("spell" .. sfx, o.name)
            else
                b:SetAttribute("type" .. sfx, "macro"); b:SetAttribute("macrotext" .. sfx, "/use item:" .. HEARTH_ITEM)
            end
        end
        set("1", pick); set("2", alt)
    end
end

CW.Modules.RegisterCommand(M, "portals", function(self, _, _, say)
    if not self.portalPop then say(L["Enable the hearthstone button first (Minimap settings)."]); return end
    self:OpenPortalMenu(self.hearthBtn, true)
end)

function M:ApplyMinimapDetails()
    local e, db = self.enabled, self.db
    setFaded(MAP_MAIL, e and db.mail ~= "show" and true or false, true)
    setFaded(MAP_ADDONS, e and not db.showAddons and true or false, true)
    setFaded(MAP_CLOCK, e and (not db.showClock or CW.MinimapClock.Wanted(e, db)) and true or false, true)
    setFaded(MAP_ZONE, e and not db.showZone and true or false, true)
    setFaded(MAP_CALENDAR, e and not db.showCalendar and true or false, true)
    setFaded(MAP_CYCLE, e and (db.calendarStyle == "badge" or db.calendarStyle == "hidden") and true or false, true)
end

--- The day/night icon: the game's own (optionally moved) or a badge button in the minimap's style.
local calOrig
function M:ApplyCalendar()
    local db, game = self.db, resolve("@cycle")
    local on = self.enabled and Minimap
    local badge = on and db.calendarStyle == "badge"
    if badge and not self.calBtn then
        local b = badgeButton("TemperedWorksCalendarButton", nil, 30, "sun", 18, "goldBright")
        b:RegisterForClicks("LeftButtonUp")
        b:SetScript("OnClick", function()
            local g = resolve("GameTimeFrame")
            if g and g.Click then g:Click() elseif _G.ToggleCalendar then _G.ToggleCalendar() end
        end)
        badgeTip(b, L["Calendar"])
        self:MakeDraggable(b, "calendarX", "calendarY")
        self.calBtn = b
    end
    if self.calBtn then self.calBtn:SetShown(badge and true or false) end
    -- the game's frame follows the settings only when asked to move; otherwise it goes back where it was
    if game and game.SetPoint then
        if on and db.calendarStyle == "gamemoved" then
            if not calOrig then
                local p, rel, rp, x, y = game:GetPoint(1)
                if p then calOrig = { p, rel or Minimap, rp or p, x or 0, y or 0 } end
            end
            game:ClearAllPoints()
            game:SetPoint("CENTER", Minimap, "CENTER", db.calendarX or 0, db.calendarY or 0)
        elseif calOrig then
            game:ClearAllPoints()
            game:SetPoint(calOrig[1], calOrig[2], calOrig[3], calOrig[4], calOrig[5])
            calOrig = nil
        end
    end
    self:UpdateCalendar()
end

function M:UpdateCalendar()
    -- the game re-anchors its icon when the minimap lays out again: put it back where the settings say
    local db = self.db
    if self.enabled and db.calendarStyle == "gamemoved" then
        local g = resolve("@cycle")
        if g then
            local p, rel, _, x, y = g:GetPoint(1)
            if not (p == "CENTER" and rel == Minimap and x == (db.calendarX or 0) and y == (db.calendarY or 0)) then
                g:ClearAllPoints()
                g:SetPoint("CENTER", Minimap, "CENTER", db.calendarX or 0, db.calendarY or 0)
            end
        end
    end
    local b = self.calBtn
    if not (b and b:IsShown() and GetGameTime) then return end
    local h = GetGameTime()
    local glyph = (h >= 6 and h < 18) and "sun" or "moon"
    if b.cwGlyph ~= glyph then b.cwGlyph = glyph; b.icon:SetTexture(Theme.IconPath(glyph)) end
end

local function sizeRing(self)
    local ring = self.ring
    if ring and Minimap then
        local size = Minimap:GetWidth() * (self.db.ringScale or 130) / 100
        if ring:GetWidth() ~= size then ring:SetSize(size, size) end
    end
end

function M:ApplyMinimap()
    local on = self.enabled and self.db.minimap and Minimap
    if on and not self.ring then
        local ring = CreateFrame("Frame", "TemperedWorksSkinRing", Minimap)
        ring:SetFrameLevel(Minimap:GetFrameLevel() + 2)
        ring:SetPoint("CENTER", Minimap, "CENTER", 0, 0)
        ring.tex = ring:CreateTexture(nil, "OVERLAY")
        ring.tex:SetAllPoints()
        self.ring = ring
    end
    if self.ring then
        if on then
            self.ring.tex:SetTexture(S.Current().art.ring)
            Theme.Tint(self.ring.tex, "skinForgeRing")
        end
        self.ring:SetShown(on and true or false)
    end
    setFaded(ART_MINIMAP, on and true or false)
    self:ApplyMapPosition()
    self:ApplyBag()
    self:ApplyTracking()
    self:ApplyHearth()
    self:ApplyCalendar()
    self:PositionButtons()
    self:ApplyMinimapDetails()
    CW.MinimapClock.Apply(self.enabled, self.db)
end


local function step(label, fn, self)
    if CW.Modules.prof then return CW.Modules.Time("Minimap step " .. label, fn, self) end
    return fn(self)
end
function M:Tick()
    sizeRing(self)
    step("mapPosition", self.ApplyMapPosition, self)
    step("mapDetails", self.ApplyMinimapDetails, self)
    step("hearth", self.UpdateHearth, self)
    step("calendar", self.UpdateCalendar, self)
    if self.db.addonButtons ~= "show" then step("bag", self.ApplyBag, self) end
    CW.MinimapClock.Tick(self.db)
end

--- Rebuild everything from the settings (also called when an option changes or the module turns off).
function M:Refresh()
    self:ApplyMinimap()
    self:Tick()
end
M.OnOption = M.Refresh
function M:OnEnable() self:Refresh() end
function M:OnDisable() self:Refresh() end

M:On("MINIMAP_UPDATE_TRACKING", function(self) if self.trackPop and self.trackPop:IsShown() then self:RefreshTracking() end end)
M:On("PLAYER_ENTERING_WORLD", function(self) self:Refresh() end) -- frames may be created or re-laid out by a loading screen
M:Every(0.5, function(self) self:Tick() end)

--- /tw minimap [bag|cal]: which Blizzard minimap frames this client has, and debugging of the bag and the day/night icon.
CW.Modules.RegisterCommand(M, "minimap", function(self, sub, _, say)
    if sub == "bag" then -- what the minimap button bag holds (debugging)
        say(format("bag: %d button(s), mode %s, columns %s", #(self.bagList or {}), tostring(self.db.addonButtons), tostring(self.db.bagColumns)))
        for _, b in ipairs(self.bagList or {}) do
            local p, rel, rp, x, y = b:GetPoint(1)
            say(format("%s <%s> %s a=%.2f eff=%.2f %dx%d lvl=%d %s %s %.0f,%.0f parent=%s", b:GetName() or "?", b:GetObjectType(), b:IsShown() and "shown" or "hidden",
                b:GetAlpha(), b:GetEffectiveAlpha(), b:GetWidth() or 0, b:GetHeight() or 0, b:GetFrameLevel(), tostring(p), rel and rel.GetName and tostring(rel:GetName()) or "?",
                x or 0, y or 0, b:GetParent() and tostring(b:GetParent():GetName()) or "nil"))
        end
        return
    end
    if sub == "cal" then -- the day/night icon (debugging)
        local db, c = self.db, resolve("@cycle")
        say(format("style %s, show %s, enabled %s, badge %s, cycle %s a=%s", tostring(db.calendarStyle), tostring(db.showCalendar), tostring(self.enabled),
            self.calBtn and (self.calBtn:IsShown() and "shown" or "hidden") or "none", c and "found" or "absent", c and tostring(c:GetAlpha()) or "-"))
        if c then
            local p, rel, rp, x, y = c:GetPoint(1)
            say(format("cycle point %s %s %s %s,%s shown %s parent %s lvl %s", tostring(p), rel and rel.GetName and tostring(rel:GetName()) or "?", tostring(rp),
                tostring(x), tostring(y), tostring(c:IsShown()), c:GetParent() and tostring(c:GetParent():GetName()) or "nil", tostring(c:GetFrameLevel())))
        end
        local ok, err = pcall(self.ApplyCalendar, self)
        say("ApplyCalendar: " .. (ok and "ok" or tostring(err)))
        return
    end
    local function report(name, found) say(name .. ": " .. (found and "found" or "absent")) end
    for _, list in ipairs({ ART_MINIMAP, MAP_MAIL, MAP_ADDONS, MAP_TRACK, MAP_CLOCK, MAP_ZONE, MAP_CALENDAR }) do
        for _, n in ipairs(list) do report(n, resolve(n) ~= nil) end
    end
    report("Minimap", Minimap ~= nil)
    report("MinimapCluster", MinimapCluster ~= nil)
end)
