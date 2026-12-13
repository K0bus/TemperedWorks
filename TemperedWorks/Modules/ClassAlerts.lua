local ADDON_NAME, CW = ...
local L = CW.L

-- ClassAlerts: the art of your class on both sides of the screen while a big proc is up (Shadow Trance, Clearcasting,
-- Overpower...). Fed by the ClassKit module (its proc slots and reactive spells flagged `edge`) and, when wanted, by the game's
-- own proc overlay events (any spell the game lights). The art is ours (Art/Class/edge_<CLASS>, white, tinted with the class
-- colour); the game's own overlay can be faded out. A sound can play when the first alert appears.
local Theme, Anim = CW.Theme, CW.Anim
local pairs, pcall, next, type, tostring = pairs, pcall, next, type, tostring

local soundChoices = CW.Notices and CW.Notices.SoundChoices or { { "none", L["None"] } }

local CA -- declared first: the settings buttons below call it
CA = CW.Modules.Register("ClassAlerts", {
    category = "combat",
    title = L["Proc alerts"],
    desc = L["Your class art on both sides of the screen while a big proc is up, with an optional sound."],
    icon = "star",
    default = true,
    defaults = { follow = true, hideBlizzard = false, scale = 100, alpha = 80, offset = 190, sound = "none", soundCustom = "" },
    options = {
        { key = "follow", basic = true, group = L["Alerts"], type = "check", label = L["Follow the game's procs"], hint = L["Also show the art when the game lights its own proc overlay, for any spell (runes included)."] },
        { key = "hideBlizzard", group = L["Alerts"], type = "check", label = L["Hide the game's proc art"], hint = L["The game's own proc pictures around your character are made transparent (never hidden)."] },
        { key = "scale", group = L["Look"], type = "number", min = 50, max = 200, step = 10, label = L["Size"], hint = L["Size of the side art, in percent."] },
        { key = "alpha", group = L["Look"], type = "number", min = 20, max = 100, step = 5, label = L["Opacity"], hint = L["Opacity of the side art, in percent."] },
        { key = "offset", group = L["Look"], type = "number", min = 60, max = 500, step = 10, label = L["Distance from the centre"], hint = L["How far from the middle of the screen each side stands, in pixels."] },
        { key = "sound", basic = true, group = L["Sounds"], type = "sound", choices = soundChoices, customKey = "soundCustom",
            play = function(k, c) if CW.Notices and CW.Notices.Preview then CW.Notices.Preview(k, c) end end,
            label = L["Sound"], hint = L["Played when an alert appears (not again while one is already shown)."] },
        { key = "test", group = L["Alerts"], type = "action", button = L["Test"], label = L["Try it"], hint = L["Shows the alert for three seconds."], run = function() CA.Test() end },
    },
})
CW.ClassAlerts = CA

local holder, left, right
local active = {}   -- key -> true
CA.active = active

local function classToken() local _, c = UnitClass("player"); return c end

--- Pure: art file name for a class token (classes without art use the warrior's).
function CA.ArtFor(class)
    local K = CW.ClassKits
    local k = K and K[class or ""]
    return "edge_" .. (k and k.edge or "WARRIOR")
end

local function build()
    if holder then return end
    holder = CreateFrame("Frame", nil, UIParent)
    holder:SetAllPoints(UIParent)
    holder:SetFrameStrata("BACKGROUND")
    holder:SetFrameLevel(2)
    pcall(holder.EnableMouse, holder, false)
    left = holder:CreateTexture(nil, "ARTWORK")
    right = holder:CreateTexture(nil, "ARTWORK")
    for _, t in pairs({ left, right }) do t:SetBlendMode("ADD") end
    right:SetTexCoord(1, 0, 0, 1) -- mirrored
    holder:Hide()
end

function CA:Apply()
    build()
    local db = self.db
    local c = classToken()
    local r, g, b = Theme.ClassRGB(c or "")
    if not r then r, g, b = Anim.GlowColor() end
    local w, h = 128 * db.scale / 100, 256 * db.scale / 100
    for _, t in pairs({ left, right }) do
        t:SetTexture(Theme.ClassArt(CA.ArtFor(c)))
        t:SetVertexColor(r, g, b)
        t:SetSize(w, h)
        t:SetAlpha(db.alpha / 100)
    end
    left:ClearAllPoints(); left:SetPoint("RIGHT", holder, "CENTER", -db.offset, 20)
    right:ClearAllPoints(); right:SetPoint("LEFT", holder, "CENTER", db.offset, 20)
    CA:FadeBlizzard()
end

--- The game's own overlay frame: transparent while the option is on (re-asserted, the game raises it on each proc).
function CA:FadeBlizzard()
    local f = _G.SpellActivationOverlayFrame
    if not f then return end
    pcall(f.SetAlpha, f, (self.enabled and self.db.hideBlizzard) and 0 or 1)
end

local function showArt()
    build()
    if holder:IsShown() and not holder.leaving then return false end
    holder.leaving = nil
    Anim.StopAll(holder)
    holder:SetAlpha(1)
    holder:Show()
    Anim.Play(holder, "edgeIn")
    Anim.Loop(left, "breathe", Anim.level ~= "off"); Anim.Loop(right, "breathe", Anim.level ~= "off")
    return true
end

local function hideArt()
    if not holder or not holder:IsShown() then return end
    holder.leaving = true
    Anim.Loop(left, "breathe", false); Anim.Loop(right, "breathe", false)
    if not Anim.Play(holder, "edgeOut", function() if holder.leaving then holder:Hide(); holder.leaving = nil end end) then
        holder:Hide(); holder.leaving = nil
    end
end

--- An alert `key` comes (`on`) or goes. The art shows while at least one is up; the sound plays for the first.
function CA.Proc(key, on, icon)
    if not CA.enabled or not key then return end
    if on then
        local first = next(active) == nil
        active[key] = true
        if first and showArt() and CW.Notices and CW.Notices.Play then CW.Notices.Play(CA.db.sound, CA.db.soundCustom) end
    else
        active[key] = nil
        if next(active) == nil then hideArt() end
    end
end

function CA.HideAll()
    for k in pairs(active) do active[k] = nil end
    hideArt()
end

function CA.Test()
    if not CA.enabled then return end
    CA:Apply()
    CA.Proc("test", true)
    C_Timer.After(3, function() CA.Proc("test", false) end)
end

function CA:OnEnable() self:Apply() end
function CA:OnDisable() CA.HideAll(); local f = _G.SpellActivationOverlayFrame; if f then pcall(f.SetAlpha, f, 1) end end
function CA:OnOption(key) if self.enabled and key ~= "test" then self:Apply() end end

CA:On("PLAYER_ENTERING_WORLD", function(self) self:Apply() end)
CA:On("PLAYER_REGEN_ENABLED", function() -- nothing lingers after a fight (a hide the game never sent)
    C_Timer.After(2, function() if not (InCombatLockdown and InCombatLockdown()) then CA.HideAll() end end)
end)
CA:On("SPELL_ACTIVATION_OVERLAY_SHOW", function(self, _, spellID)
    self:FadeBlizzard()
    if not self.db.follow then return end
    local key = "overlay:" .. ((issecretvalue and issecretvalue(spellID)) and "secret" or tostring(spellID))
    CA.Proc(key, true)
end)
CA:On("SPELL_ACTIVATION_OVERLAY_HIDE", function(self, _, spellID)
    if spellID == nil then -- every overlay went
        for k in pairs(active) do if k:match("^overlay:") then active[k] = nil end end
        if next(active) == nil then hideArt() end
        return
    end
    local key = "overlay:" .. ((issecretvalue and issecretvalue(spellID)) and "secret" or tostring(spellID))
    CA.Proc(key, false)
end)
