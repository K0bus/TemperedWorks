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
        minuteColor = { 1, 0.9, 0.5 }, longColor = { 0.8, 0.8, 0.8 }, anchor = "CENTER", offsetX = 0, offsetY = 0, swipe = true, swipeAlpha = 80, edge = false },
    options = {
        { key = "size", basic = true, group = L["Numbers"], type = "number", min = 8, max = 28, step = 1, label = L["Text size"], hint = L["Size of the countdown number."] },
        { key = "font", basic = true, group = L["Numbers"], type = "choice", label = L["Font"], hint = L["The game's fonts."],
          choices = { { "standard", L["Game default"] }, { "narrow", L["Narrow"] }, { "friz", L["Friz Quadrata"] }, { "morpheus", L["Morpheus"] } } },
        { key = "outline", group = L["Numbers"], type = "check", label = L["Text outline"], hint = L["Draw an outline around the number."] },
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
            if cd.SetDrawSwipe then cd:SetDrawSwipe(self.db.swipe) end
            if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, self.db.swipeAlpha / 100) end
            if cd.SetDrawEdge then cd:SetDrawEdge(self.db.edge) end
        end)
    end
end
C.OnOption = C.Apply

-- Colour by time left: a short ticker over the cooldowns being shown (times can be secret values in combat: skipped then).
function C:Tick()
    local now = GetTime()
    for _, cd in ipairs(C.cds or {}) do
        if cd:IsShown() then
            local ok, start, dur = pcall(cd.GetCooldownTimes, cd)
            -- secret values (combat restrictions) cannot be compared: leave the colour as it was
            local secret = _G.issecretvalue and (_G.issecretvalue(start) or _G.issecretvalue(dur))
            if ok and not secret and type(start) == "number" and type(dur) == "number" and dur > 0 then
                local total = dur / 1000
                local r, g, b, a = C.Color((start + dur) / 1000 - now, total, self.db.soon, self.db.minDuration,
                    { soon = self.db.soonColor, minute = self.db.minuteColor, long = self.db.longColor }, self.db.minute)
                local fs = cd:GetCountdownFontString()
                if fs then fs:SetTextColor(r, g, b, a) end
            end
        end
    end
end

function C:OnEnable() self:Apply() end
function C:OnDisable()
    for _, cd in ipairs(C.cds or {}) do
        pcall(function()
            local fs = cd.GetCountdownFontString and cd:GetCountdownFontString()
            if fs then fs:SetTextColor(1, 1, 1, 1); fs:ClearAllPoints(); fs:SetPoint("CENTER", cd, "CENTER", 0, 0) end
            if cd.SetDrawSwipe then cd:SetDrawSwipe(true) end
            if cd.SetSwipeColor then cd:SetSwipeColor(0, 0, 0, 0.8) end
            if cd.SetDrawEdge then cd:SetDrawEdge(false) end
        end)
    end
end
C:Every(0.25, function(self) self:Tick() end)
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_LEVEL_UP" }) do
    C:On(ev, function(self) self:Apply() end)
end
