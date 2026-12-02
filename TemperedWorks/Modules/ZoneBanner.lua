local ADDON_NAME, CW = ...
local L = CW.L

-- ZoneBanner: names the zone you enter or leave, on screen, in a movable widget. The region is big and white, then a
-- separator texture, then the place (sub-zone) smaller in amber, stacked and centred; the font is chosen in the settings.
-- The widget is positioned like the other HUD widgets (drag it while the game's Edit Mode is open).
local Theme, HUD = CW.Theme, CW.HUD
local format = string.format

local Z = {}
CW.ZoneBanner = Z

-- Game fonts only (never a bundled one); an unknown path falls back to the client's font.
local FONTS = {
    default = { L["Game default"], nil },
    serif = { L["Serif (Morpheus)"], "Fonts\\MORPHEUS.TTF" },
    skurri = { L["Skurri"], "Fonts\\SKURRI.TTF" },
    friz = { L["Friz Quadrata"], "Fonts\\FRIZQT__.TTF" },
    arial = { L["Arial Narrow"], "Fonts\\ARIALN.TTF" },
}
local FONT_ORDER = { "default", "serif", "skurri", "friz", "arial" }
local fontChoices = {}
for _, k in ipairs(FONT_ORDER) do fontChoices[#fontChoices + 1] = { k, FONTS[k][1] } end

--- Pure: the lines to show for a zone / sub-zone pair; nil when there is no zone. A sub-zone equal to the zone is dropped.
function Z.Texts(zone, sub)
    if not zone or zone == "" then return nil end
    if sub == "" or sub == zone then sub = nil end
    return zone, sub
end

--- Pure: opacity along the display: fade in, hold, fade out. `t` seconds since the start, `hold` seconds of full opacity.
function Z.Alpha(t, hold)
    local IN, OUT = 0.4, 1.2
    if t < 0 then return 0 end
    if t < IN then return t / IN end
    if t < IN + hold then return 1 end
    local o = (t - IN - hold) / OUT
    return o >= 1 and 0 or 1 - o
end
Z.FADE_END = 1.6 -- seconds of fade in + out on top of the hold

--- Pure: area name and XP from the game's "Discovered %s: %d experience gained" message (xp nil without XP); nil otherwise.
function Z.ParseDiscovery(msg)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then return nil end
    for _, fmt in ipairs({ ERR_ZONE_EXPLORED_XP, ERR_ZONE_EXPLORED }) do
        if type(fmt) == "string" then
            local pat = "^" .. fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1"):gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)") .. "$"
            local a, b = msg:match(pat)
            if a then return a, tonumber(b) end
        end
    end
end

local M = CW.Modules.Register("ZoneBanner", {
    category = "world",
    title = L["Zone name"],
    desc = L["Shows the name of the zone you enter or leave: the region big and white, then the place smaller in amber."],
    icon = "pin",
    default = false,
    defaults = { font = "default", size = 36, hold = 3, subzones = true, hideBlizzard = true, discovery = true },
    options = {
        { key = "font", group = L["Appearance"], type = "choice", choices = fontChoices, label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
        { key = "size", basic = true, group = L["Appearance"], type = "number", min = 20, max = 72, step = 2, label = L["Region text size"], hint = L["Size of the region name; the place is drawn smaller."] },
        { key = "hold", basic = true, group = L["Behaviour"], type = "number", min = 1, max = 10, step = 1, label = L["Display time (seconds)"], hint = L["How long the name stays fully visible."] },
        { key = "subzones", basic = true, group = L["Behaviour"], type = "check", label = L["Announce places too"], hint = L["Also show the name when you move to another place of the same region (otherwise only on a new region)."] },
        { key = "discovery", group = L["Behaviour"], type = "check", label = L["Announce discovered zones"], hint = L["A newly discovered area is shown here with the experience it gave, and the game's own yellow message is removed."] },
        { key = "hideBlizzard", basic = true, group = L["Behaviour"], type = "check", label = L["Hide the game's zone text"], hint = L["Stops the game's own zone name from appearing at the same time."] },
    },
})
Z.mod = M

local frame, startT
local lastZone, lastSub

local function setFont(fs, key, size)
    local path = FONTS[key] and FONTS[key][2] or STANDARD_TEXT_FONT
    if not fs:SetFont(path, size, "OUTLINE") then fs:SetFont(STANDARD_TEXT_FONT, size, "OUTLINE") end
end

local function build()
    if frame then return frame end
    local f = HUD.Create("zonebanner", { w = 640, h = 115, point = "TOP", x = 0, y = -140, label = L["Zone name"], panel = false })
    f.region = f:CreateFontString(nil, "OVERLAY")
    f.region:SetTextColor(1, 1, 1, 1)
    f.place = f:CreateFontString(nil, "OVERLAY")
    f.place:SetTextColor(Theme.Color("goldBright"))
    f.sep = f:CreateTexture(nil, "OVERLAY")
    f.sep:SetTexture(Theme.Art.zoneSep) -- generated art (Tools/build_art.py), amber hairline with a diamond
    f.sep:SetHeight(20)
    f:SetAlpha(0)
    frame = f
    return f
end

--- Lay the texts out one above the other, centred on the widget.
local function apply(zone, sub)
    local f, db = build(), M.db
    local size = db.size or 36
    setFont(f.region, db.font, size)
    setFont(f.place, db.font, math.floor(size * 0.6))
    f.region:SetText(zone)
    f.place:SetText(sub or "")
    f.sep:SetShown(sub and true or false)
    f.place:SetShown(sub and true or false)
    -- stacked and centred: region, separator, place
    local rw, rh = f.region:GetStringWidth() or 200, f.region:GetStringHeight() or size
    local pw, ph = sub and (f.place:GetStringWidth() or 100) or 0, sub and (f.place:GetStringHeight() or size * 0.6) or 0
    local w = math.max(rw, pw)
    local h = rh + (sub and (2 + 20 + 2 + ph) or 0)
    -- the box keeps one size whatever it shows (its saved position is a corner: resizing it would push the text aside);
    -- the stack is centred inside it
    f:SetSize(640, size * 3.2)
    f.region:ClearAllPoints(); f.region:SetPoint("TOP", f, "CENTER", 0, h / 2)
    if sub then
        f.sep:SetWidth(math.max(160, w + 80))
        f.sep:ClearAllPoints(); f.sep:SetPoint("TOP", f.region, "BOTTOM", 0, -2)
        f.place:ClearAllPoints(); f.place:SetPoint("TOP", f.sep, "BOTTOM", 0, -2)
    end
end

function M:Show(zone, sub)
    zone, sub = Z.Texts(zone, sub)
    if not zone then return end
    apply(zone, sub)
    startT = GetTime()
    frame:SetAlpha(0)
    frame:Show()
end

--- Animation and edit mode, from a light ticker (no OnUpdate to keep alive).
function M:Animate()
    if not frame then return end
    if HUD.editing then
        if not frame.sample then
            frame.sample = true
            apply(L["Elwynn Forest"], L["Goldshire"])
        end
        frame:SetAlpha(1); frame:Show()
        return
    elseif frame.sample then
        frame.sample = nil; frame:SetAlpha(0); startT = nil
    end
    if not startT then return end
    local a = Z.Alpha(GetTime() - startT, self.db.hold or 3)
    frame:SetAlpha(a)
    if a == 0 and GetTime() - startT > (self.db.hold or 3) then startT = nil end
end

--- A newly discovered area: the banner shows it with the experience gained (the game's message is taken off the screen).
function M:Discovered(msg)
    if not self.db.discovery then return end
    local name, xp = Z.ParseDiscovery(msg)
    if not name then return end
    local now = GetTime()
    if self.lastDisc == name and now - (self.lastDiscT or 0) < 3 then return end -- UI message and chat line both arrive
    self.lastDisc, self.lastDiscT = name, now
    local line = L["Zone discovered"] .. (xp and ("  |  " .. format(L["+%d XP"], xp)) or "")
    self:Show(name, line)
    self.discUntil = now + (self.db.hold or 3) + Z.FADE_END
end

function M:Check(force)
    local zone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or ""
    local sub = (GetSubZoneText and GetSubZoneText()) or ""
    if zone == "" then return end
    local changed = zone ~= lastZone or (self.db.subzones and sub ~= lastSub)
    lastZone, lastSub = zone, sub
    if (changed or force) and not (self.discUntil and GetTime() < self.discUntil) then self:Show(zone, sub) end
end

-- Takes the game's yellow "Discovered ..." line off the error frame right after it is added (a post-hook: nothing of
-- the frame is replaced, so nothing is tainted).
local errHooked
function M:HideDiscoveryText()
    if errHooked or not (UIErrorsFrame and hooksecurefunc) then return end
    errHooked = true
    hooksecurefunc(UIErrorsFrame, "AddMessage", function(f, msg)
        if M.enabled and M.db.discovery and Z.ParseDiscovery(msg) and f.Clear then f:Clear() end
    end)
end

local hooked = {}
function M:HideBlizzard()
    for _, name in ipairs({ "ZoneTextFrame", "SubZoneTextFrame" }) do
        local f = _G[name]
        if f and not hooked[name] then
            hooked[name] = true
            f:HookScript("OnShow", function(s) if M.enabled and M.db.hideBlizzard then s:Hide() end end)
        end
        if f and f.Hide and self.enabled and self.db.hideBlizzard then f:Hide() end
    end
end

function M:OnEnable() build(); self:HideBlizzard(); self:HideDiscoveryText() end
function M:OnDisable() if frame then frame:Hide() end startT = nil end
function M:OnOption()
    self:HideBlizzard()
    if frame and lastZone then apply(lastZone, self.db.subzones and lastSub or nil) end
end

for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }) do
    M:On(ev, function(self) self:Check(ev == "PLAYER_ENTERING_WORLD") end)
end
M:On("UI_INFO_MESSAGE", function(self, _, _, msg) self:Discovered(msg) end)
M:On("CHAT_MSG_SYSTEM", function(self, _, msg) self:Discovered(msg) end)
M:Every(0.05, function(self) self:Animate() end)

CW.Modules.RegisterCommand(M, "zone", function(self)
    local zone = (GetRealZoneText and GetRealZoneText()) or ""
    self:Show(zone ~= "" and zone or L["Elwynn Forest"], (GetSubZoneText and GetSubZoneText()) or L["Goldshire"])
end)
