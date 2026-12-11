local ADDON_NAME, CW = ...
local L = CW.L

-- CastBar: cast and channel bars for you, your target and your focus, drawn by us as movable HUD widgets (Edit Mode). The game's own bars
-- are only made transparent (never hidden). The game hands out a duration object that drives the bar by itself: spell names and the
-- "cannot be interrupted" flag may be secret values, so they are only read inside pcall and given to SetText / SetStatusBarColor.
local Theme = CW.Theme
local pcall, type = pcall, type

local C = CW.Modules.Register("CastBar", {
    category = "combat",
    title = L["Cast bars"],
    desc = L["Cast and channel bars for you, your target and your focus, as movable widgets."],
    icon = "star",
    default = false,
    defaults = { player = true, target = true, focus = false, hideGame = true, showIcon = true, showText = true, width = 260, height = 18 },
    options = {
        { key = "player", basic = true, group = L["Bars"], type = "check", label = L["Your cast bar"], hint = L["A bar for the spells you cast."] },
        { key = "target", basic = true, group = L["Bars"], type = "check", label = L["Target cast bar"], hint = L["A bar for what your target casts."] },
        { key = "focus", group = L["Bars"], type = "check", label = L["Focus cast bar"], hint = L["A bar for what your focus casts."] },
        { key = "hideGame", basic = true, group = L["Bars"], type = "check", label = L["Hide the game's cast bars"], hint = L["The game's own bars are made transparent (they keep working)."] },
        { key = "showIcon", group = L["Look"], type = "check", label = L["Spell icon"], hint = L["The spell's icon beside the bar."] },
        { key = "showText", group = L["Look"], type = "check", label = L["Spell name"], hint = L["The spell's name on the bar."] },
        { key = "width", group = L["Look"], type = "number", min = 120, max = 500, step = 10, label = L["Width"], hint = L["Width of the bars."] },
        { key = "height", group = L["Look"], type = "number", min = 10, max = 40, step = 1, label = L["Height"], hint = L["Height of the bars."] },
    },
})

local UNITS = { player = { { "PlayerCastingBar", "PlayerCastingBarFrame", "CastingBarFrame" }, 0, 200 }, target = { { "TargetFrameSpellBar" }, 0, 240 },
    focus = { { "FocusFrameSpellBar" }, 0, 280 } }
local bars = {}
local HOLD = 0.6 -- seconds an "Interrupted" / "Failed" bar stays

local function build(unit)
    local d = UNITS[unit]
    local f = CW.HUD.Create("cast_" .. unit, { w = 260, h = 22, point = "BOTTOM", relPoint = "BOTTOM", x = d[2], y = d[3], label = L["Cast bars"] .. " (" .. unit .. ")" })
    f.bar = CreateFrame("StatusBar", nil, f)
    f.bar:SetStatusBarTexture(Theme.WHITE)
    Theme.HideWhenEmpty(f.bar)
    f.bar:SetStatusBarColor(Theme.Color("gold"))
    f.icon = f:CreateTexture(nil, "OVERLAY")
    f.text = Theme.CreateFontString(f.bar, 11, "white", "OVERLAY")
    f.text:SetPoint("LEFT", 4, 0); f.text:SetPoint("RIGHT", -4, 0)
    f.text:SetWordWrap(false)
    f:Hide()
    bars[unit] = f
    return f
end

local function layout(self, f)
    local db = self.db
    f:SetSize(db.width, db.height + 6)
    f.icon:SetShown(db.showIcon)
    f.icon:SetSize(db.height, db.height)
    f.icon:ClearAllPoints()
    f.bar:ClearAllPoints()
    if db.showIcon then
        f.icon:SetPoint("LEFT", 3, 0)
        f.bar:SetPoint("LEFT", f.icon, "RIGHT", 3, 0)
    else
        f.bar:SetPoint("LEFT", 3, 0)
    end
    f.bar:SetPoint("RIGHT", -3, 0)
    f.bar:SetHeight(db.height)
    f.text:SetShown(db.showText)
end

--- No cast: hide the bar, except while the widgets are being placed (Edit Mode, /tw hud), when a sample keeps it there to drag.
local function idle(self, f, unit)
    if CW.HUD.editing and self.enabled and self.db[unit] then
        f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(0.5)
        f.bar:SetStatusBarColor(Theme.Color("gold"))
        f.text:SetText(L["Cast bars"] .. " (" .. unit .. ")")
        f:Show()
    else
        f:Hide()
    end
end

--- Show the cast or channel of `unit` on its bar (or hide the bar).
function C:UpdateUnit(unit)
    local f = bars[unit]
    if not f then return end
    if f.holdUntil and GetTime() < f.holdUntil then return end -- an "Interrupted" bar is still showing
    f.holdUntil = nil
    if not (self.enabled and self.db[unit]) or (unit ~= "player" and not UnitExists(unit)) then idle(self, f, unit) return end
    local dur, channel = UnitCastingDuration and UnitCastingDuration(unit), false
    if not dur then dur = UnitChannelDuration and UnitChannelDuration(unit); channel = dur and true or false end
    if not dur then idle(self, f, unit) return end
    local dir = channel and Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime
    if not pcall(f.bar.SetTimerDuration, f.bar, dur, nil, dir) then pcall(f.bar.SetTimerDuration, f.bar, dur) end
    local ok, name, _, tex, _, _, _, _, notInt = pcall(channel and UnitChannelInfo or UnitCastingInfo, unit)
    pcall(f.text.SetText, f.text, ok and name or "")
    if ok then pcall(f.icon.SetTexture, f.icon, tex) end
    f.bar:SetStatusBarColor(Theme.Color("gold"))
    -- Classic clients return the spell id here (a number, always true): only a real boolean means "cannot be interrupted"
    if ok and type(notInt) == "boolean" then pcall(function() if notInt then f.bar:SetStatusBarColor(Theme.Color("grey")) end end) end
    f:Show()
end

--- A cast that ends badly: the bar fills red with a word for a moment.
function C:Fail(unit, word)
    local f = bars[unit]
    if not (f and self.enabled and self.db[unit]) or (unit ~= "player" and not UnitExists(unit)) then return end
    f.holdUntil = GetTime() + HOLD
    f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(1)
    f.bar:SetStatusBarColor(Theme.Color("remaining"))
    f.text:SetText(word)
    f:Show()
    C_Timer.After(HOLD + 0.05, function() self:UpdateUnit(unit) end)
end

-- The game's bars made transparent. They set their own alpha when a cast starts or fades, so SetAlpha is hooked to put it back at once
-- (a flag stops our own call from looping); the ticker covers a bar that appears later.
local setting
function C:HideGame()
    for unit, d in pairs(UNITS) do
        for _, name in ipairs(d[1]) do
            local g = _G[name]
            if g and g.SetAlpha then
                local hide = self.enabled and self.db.hideGame and self.db[unit]
                g.twHide = hide
                if not g.twHooked and hooksecurefunc then
                    g.twHooked = true
                    hooksecurefunc(g, "SetAlpha", function(s, a) if s.twHide and a ~= 0 and not setting then setting = true; s:SetAlpha(0); setting = false end end)
                    -- the interrupted / failed display fades with an animation that ignores SetAlpha: the bar is also hidden whenever it is shown
                    -- (a cast bar is not a secure frame; the game shows it again for the next cast, and we hide it again)
                    if g.HookScript then g:HookScript("OnShow", function(s) if s.twHide then s:Hide() end end) end
                end
                setting = true; g:SetAlpha(hide and 0 or 1); setting = false
            end
        end
    end
end

function C:Apply()
    for unit in pairs(UNITS) do
        local f = bars[unit] or (self.enabled and build(unit))
        if f then layout(self, f); self:UpdateUnit(unit) end
    end
    self:HideGame()
end
C.OnOption = C.Apply
function C:OnEnable() self:Apply() end
function C:OnDisable() self:Apply() end
C:Every(0.5, function(self) self:HideGame(); for unit in pairs(bars) do self:UpdateUnit(unit) end end) -- also shows / hides the placement sample

local function each(self, event, unit) if bars[unit] then self:UpdateUnit(unit) end end
for _, ev in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_DELAYED", "UNIT_SPELLCAST_CHANNEL_START",
    "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP" }) do
    C:On(ev, each)
end
C:On("UNIT_SPELLCAST_INTERRUPTED", function(self, _, unit) if bars[unit] then self:Fail(unit, L["Interrupted"]) end end)
C:On("UNIT_SPELLCAST_FAILED", function(self, _, unit) -- a spell that never started (cooldown, no mana…) must not flash a bar: only fail a bar that is already showing a cast
if unit == "player" and bars[unit] and bars[unit]:IsShown() and not CW.HUD.editing then self:Fail(unit, L["Failed"]) end end)
C:On("PLAYER_TARGET_CHANGED", function(self) self:UpdateUnit("target") end)
C:On("PLAYER_FOCUS_CHANGED", function(self) self:UpdateUnit("focus") end)
