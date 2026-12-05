local ADDON_NAME, CW = ...
local L = CW.L

-- Cooldowns: a countdown number on the game's action buttons (what OmniCC did), coloured by time left. The game's own buttons and
-- their Cooldown frames are only configured, never moved or replaced. The game keeps its sweep; numbers shorter than the minimum
-- (the global cooldown) are hidden. Switching the module off recolours to white; the numbers themselves go at the next /reload.
local floor, type, pcall = math.floor, type, pcall

local C = CW.Modules.Register("Cooldowns", {
    category = "interface",
    title = L["Cooldowns"],
    desc = L["Countdown numbers on the game's action buttons, red when almost ready."],
    icon = "star",
    default = false,
    defaults = { size = 14, soon = 5, minDuration = 2, outline = true },
    options = {
        { key = "size", basic = true, group = L["Numbers"], type = "number", min = 8, max = 28, step = 1, label = L["Text size"], hint = L["Size of the countdown number."] },
        { key = "soon", basic = true, group = L["Numbers"], type = "number", min = 1, max = 30, step = 1, label = L["Red under (seconds)"], hint = L["The number turns red when this little time is left."] },
        { key = "minDuration", group = L["Numbers"], type = "number", min = 0, max = 10, step = 1, label = L["Hide cooldowns under (seconds)"], hint = L["Cooldowns this short (the global cooldown) show no number."] },
        { key = "outline", group = L["Numbers"], type = "check", label = L["Text outline"], hint = L["Draw an outline around the number."] },
    },
})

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
function C.Color(left, total, soon, minDuration)
    if total < minDuration then return 1, 1, 1, 0 end
    if left <= soon then return 1, 0.25, 0.2, 1 end
    if left <= 60 then return 1, 0.9, 0.5, 1 end
    return 0.8, 0.8, 0.8, 1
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
            if fs then fs:SetFont(STANDARD_TEXT_FONT, self.db.size, flags) end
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
                local r, g, b, a = C.Color((start + dur) / 1000 - now, total, self.db.soon, self.db.minDuration)
                local fs = cd:GetCountdownFontString()
                if fs then fs:SetTextColor(r, g, b, a) end
            end
        end
    end
end

function C:OnEnable() self:Apply() end
function C:OnDisable()
    for _, cd in ipairs(C.cds or {}) do local fs = cd.GetCountdownFontString and cd:GetCountdownFontString(); if fs then fs:SetTextColor(1, 1, 1, 1) end end
end
C:Every(0.25, function(self) self:Tick() end)
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_LEVEL_UP" }) do
    C:On(ev, function(self) self:Apply() end)
end
