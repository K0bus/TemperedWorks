local ADDON_NAME, CW = ...
local L = CW.L

-- Cooldowns: a countdown number on the game's action buttons (what OmniCC did), coloured by time left. The game's own buttons and
-- their Cooldown frames are only configured, never moved or replaced. The game keeps its sweep; numbers shorter than the minimum
-- (the global cooldown) are hidden. Colour tiers, font, position and the sweep are all settings. Switching the module off recolours to white; the numbers themselves go at the next /reload.
local floor, type, pcall = math.floor, type, pcall

local C = CW.Modules.Register("Cooldowns", {
    category = "interface",
    title = L["Cooldowns"],
    desc = L["Countdown numbers on the game's action buttons, red when almost ready."],
    icon = "star",
    default = false,
    defaults = { size = 14, soon = 5, minDuration = 2, outline = true, font = "standard", minute = 60, soonColor = { 1, 0.25, 0.2 },
        minuteColor = { 1, 0.9, 0.5 }, longColor = { 0.8, 0.8, 0.8 }, anchor = "CENTER", offsetX = 0, offsetY = 0, swipe = true, swipeAlpha = 80, edge = false, timeFormat = "game", decimals = 0 },
    options = {
        { key = "size", basic = true, group = L["Numbers"], type = "number", min = 8, max = 28, step = 1, label = L["Text size"], hint = L["Size of the countdown number."] },
        { key = "font", basic = true, group = L["Numbers"], type = "choice", label = L["Font"], hint = L["The game's fonts."],
          choices = { { "standard", L["Game default"] }, { "narrow", L["Narrow"] }, { "friz", L["Friz Quadrata"] }, { "morpheus", L["Morpheus"] } } },
        { key = "outline", group = L["Numbers"], type = "check", label = L["Text outline"], hint = L["Draw an outline around the number."] },
        { key = "timeFormat", basic = true, group = L["Numbers"], type = "choice", label = L["Time left format"],
          hint = L["How the time left is written. Anything but the game's own text is drawn by us; in combat, where the game hides the times, the game's text comes back."],
          choices = { { "game", L["The game's text"] }, { "short", L["Short (1m)"] }, { "clock", L["Clock (1:30)"] }, { "seconds", L["Seconds (90)"] } } },
        { key = "decimals", group = L["Numbers"], type = "number", min = 0, max = 10, step = 1, label = L["Decimals under (seconds)"],
          hint = L["Shows tenths of a second under this time (0 = never). Needs a format other than the game's."] },
        { key = "minDuration", group = L["Numbers"], type = "number", min = 0, max = 10, step = 1, label = L["Hide cooldowns under (seconds)"], hint = L["Cooldowns this short (the global cooldown) show no number."] },
        { key = "soon", basic = true, group = L["Colours"], type = "number", min = 1, max = 30, step = 1, label = L["Urgent under (seconds)"], hint = L["The urgent colour is used when this little time is left."] },
        { key = "soonColor", basic = true, group = L["Colours"], type = "color", label = L["Urgent colour"], hint = L["Colour of the number when almost ready."] },
        { key = "minute", group = L["Colours"], type = "number", min = 6, max = 600, step = 6, label = L["Medium under (seconds)"], hint = L["The medium colour is used under this time."] },
        { key = "minuteColor", group = L["Colours"], type = "color", label = L["Medium colour"], hint = L["Colour of the number for medium cooldowns."] },
        { key = "longColor", group = L["Colours"], type = "color", label = L["Long colour"], hint = L["Colour of the number for long cooldowns."] },
        { key = "anchor", group = L["Position"], type = "choice", label = L["Number position"], hint = L["Where the number sits on the button."],
          choices = { { "CENTER", L["Center"] }, { "TOP", L["Top"] }, { "BOTTOM", L["Bottom"] }, { "TOPLEFT", L["Top left"] }, { "TOPRIGHT", L["Top right"] },
              { "BOTTOMLEFT", L["Bottom left"] }, { "BOTTOMRIGHT", L["Bottom right"] } } },
        { key = "offsetX", group = L["Position"], type = "number", min = -30, max = 30, step = 1, label = L["Horizontal offset"], hint = L["Moves the number sideways, in pixels."] },
        { key = "offsetY", group = L["Position"], type = "number", min = -30, max = 30, step = 1, label = L["Vertical offset"], hint = L["Moves the number up or down, in pixels."] },
        { key = "swipe", group = L["Sweep"], type = "check", label = L["Darkening sweep"], hint = L["The dark clock-wipe over the icon while the spell recharges."] },
        { key = "swipeAlpha", group = L["Sweep"], type = "number", min = 10, max = 100, step = 10, label = L["Sweep darkness (%)"], hint = L["How dark the sweep is."] },
        { key = "edge", group = L["Sweep"], type = "check", label = L["Bright edge"], hint = L["A bright line at the leading edge of the sweep."] },
    },
})

local FONTS = { narrow = "Fonts\\ARIALN.TTF", friz = "Fonts\\FRIZQT__.TTF", morpheus = "Fonts\\MORPHEUS.TTF" }
C.FONTS = FONTS -- for the design presets' preview

local BARS = { { "ActionButton", 12 }, { "MultiBarBottomLeftButton", 12 }, { "MultiBarBottomRightButton", 12 }, { "MultiBarRightButton", 12 },
    { "MultiBarLeftButton", 12 }, { "MultiBar5Button", 12 }, { "MultiBar6Button", 12 }, { "MultiBar7Button", 12 }, { "StanceButton", 10 }, { "PetActionButton", 10 } }

--- Calls fn(button, name) for every action, stance and pet button the client has (shared with the Buttons module).
function CW.EachActionButton(fn)
    for _, bar in ipairs(BARS) do
        for i = 1, bar[2] do
            local btn = _G[bar[1] .. i]
            if btn then fn(btn, bar[1] .. i) end
        end
    end
end

--- Pure: colour of the number. `left` = seconds remaining, `total` = the cooldown's length. Returns r, g, b, a (a = 0 hides a cooldown shorter than `minDuration`).
-- `cols` (optional) = { soon = {r,g,b}, minute = {...}, long = {...} }; `minute` = the seconds under which the medium colour applies (default 60).
function C.Color(left, total, soon, minDuration, cols, minute)
    if total < minDuration then return 1, 1, 1, 0 end
    cols = cols or {}
    local c
    if left <= soon then c = cols.soon or { 1, 0.25, 0.2 }
    elseif left <= (minute or 60) then c = cols.minute or { 1, 0.9, 0.5 }
    else c = cols.long or { 0.8, 0.8, 0.8 } end
    return c[1], c[2], c[3], 1
end

--- Pure: the time left as text. fmt = "short" (1m), "clock" (1:30) or "seconds" (90); `decimals` > 0 shows tenths under that many seconds.
function C.Format(left, fmt, decimals)
    if left < 0 then left = 0 end
    if (decimals or 0) > 0 and left < decimals then return string.format("%.1f", left) end
    local t = math.ceil(left)
    if t >= 3600 then return string.format("%dh", math.ceil(left / 3600)) end
    if t >= 60 then
        if fmt == "clock" then return string.format("%d:%02d", floor(t / 60), t % 60) end
        if fmt == "short" then return string.format("%dm", math.ceil(left / 60)) end
    end
    return tostring(t)
end

local function collect()
    C.cds = {}
    CW.EachActionButton(function(btn, name)
        local cd = btn.cooldown or _G[name .. "Cooldown"]
        if cd and cd.GetCountdownFontString and cd.SetHideCountdownNumbers then C.cds[#C.cds + 1] = cd end
    end)
end

function C:Apply()
    if not self.enabled then return end
    collect()
    local flags = self.db.outline and "OUTLINE" or ""
    for _, cd in ipairs(C.cds or {}) do
        pcall(function()
            cd:SetHideCountdownNumbers(false)
            local fs = cd:GetCountdownFontString()
            if fs then
                fs:SetFont(FONTS[self.db.font] or STANDARD_TEXT_FONT, self.db.size, flags)
                fs:ClearAllPoints()
                fs:SetPoint(self.db.anchor, cd, self.db.anchor, self.db.offsetX, self.db.offsetY)
            end
            -- our own number, same font and place, for the formats the game cannot write
            if self.db.timeFormat ~= "game" then
                if not cd.twText then cd.twText = cd:CreateFontString(nil, "OVERLAY") end
                cd.twText:SetFont(FONTS[self.db.font] or STANDARD_TEXT_FONT, self.db.size, flags)
                cd.twText:ClearAllPoints()
                cd.twText:SetPoint(self.db.anchor, cd, self.db.anchor, self.db.offsetX, self.db.offsetY)
            elseif cd.twText then
                cd.twText:Hide()
            end
            if cd.SetDrawSwipe then cd:SetDrawSwipe(self.db.swipe) end
            if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, self.db.swipeAlpha / 100) end
            if cd.SetDrawEdge then cd:SetDrawEdge(self.db.edge) end
        end)
    end
end
C.OnOption = C.Apply

-- Colour by time left: a short ticker over the cooldowns being shown (times can be secret values in combat: skipped then).
function C:Tick()
    local now, custom = GetTime(), self.db.timeFormat ~= "game"
    for _, cd in ipairs(C.cds or {}) do
        local mine = custom and cd.twText
        if cd:IsShown() then
            local ok, start, dur = pcall(cd.GetCooldownTimes, cd)
            -- secret values (combat restrictions) cannot be compared: leave the colour as it was, and give the game's own number back
            local secret = _G.issecretvalue and (_G.issecretvalue(start) or _G.issecretvalue(dur))
            if ok and not secret and type(start) == "number" and type(dur) == "number" and dur > 0 then
                local total, left = dur / 1000, (start + dur) / 1000 - now
                local r, g, b, a = C.Color(left, total, self.db.soon, self.db.minDuration,
                    { soon = self.db.soonColor, minute = self.db.minuteColor, long = self.db.longColor }, self.db.minute)
                if mine then
                    pcall(cd.SetHideCountdownNumbers, cd, true)
                    mine:SetText(a > 0 and C.Format(left, self.db.timeFormat, self.db.decimals) or "")
                    mine:SetTextColor(r, g, b, a); mine:Show()
                else
                    local fs = cd:GetCountdownFontString()
                    if fs then fs:SetTextColor(r, g, b, a) end
                end
            elseif mine then
                mine:Hide(); pcall(cd.SetHideCountdownNumbers, cd, false)
            end
        elseif mine then
            mine:Hide()
        end
    end
end

function C:OnEnable() self:Apply() end
function C:OnDisable()
    for _, cd in ipairs(C.cds or {}) do
        pcall(function()
            local fs = cd.GetCountdownFontString and cd:GetCountdownFontString()
            if fs then fs:SetTextColor(1, 1, 1, 1); fs:ClearAllPoints(); fs:SetPoint("CENTER", cd, "CENTER", 0, 0) end
            if cd.twText then cd.twText:Hide() end
            cd:SetHideCountdownNumbers(false)
            if cd.SetDrawSwipe then cd:SetDrawSwipe(true) end
            if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, 0.8) end
            if cd.SetDrawEdge then cd:SetDrawEdge(false) end
        end)
    end
end
C:Every(0.1, function(self) self:Tick() end)
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_LEVEL_UP" }) do
    C:On(ev, function(self) self:Apply() end)
end
