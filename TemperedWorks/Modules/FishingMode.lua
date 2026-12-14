local ADDON_NAME, CW = ...
local L = CW.L

-- Fishing mode (a part of the Fishing module, switch `fishMode`): a quiet screen while you fish.
--   * the interface fades out: the same elements the Visibility module knows (bars, unit frames, buffs, minimap, chat,
--     tracker, widgets...), minus the ones you keep; windows you open (bags, map, menus) are never touched. Only the
--     opacity changes (never Hide), so everything keeps working and the original opacity comes back exactly.
--   * the splash gets louder (effects up, music and ambience down), restored afterwards - even after a crash, by the
--     Fishing module's saved CVars;
--   * the fishing panel (UI/FishingView.lua) replaces what faded.
-- Enters on the first cast (option), /tw fish on or its key binding; leaves after `idle` seconds without a cast, when you
-- walk away, mount, or a fight starts (the Fishing module calls Leave).
local M = CW.Fishing
local FM = M:Part("fishMode")
CW.FishingMode = FM
FM.active = false

local SOUND = M.SOUND_CVARS
FM.SOUND_CVARS = SOUND
local FADE = 0.35 -- seconds for a full fade

--- Pure: is the Visibility element `id` kept visible in fishing mode by the options `db`?
function FM.Keeps(db, id)
    if id:match("^hud:fishing") then return true end
    if db.keepChat and (id == "chat" or id:match(":chat$")) then return true end
    if db.keepMinimap and id == "minimap" then return true end
    if db.keepGroup and (id == "party" or id == "raid") then return true end
    return false
end

----------------------------------------------------------------------
-- Fade
----------------------------------------------------------------------
local held = {} -- frame -> { orig, cur, want, releasing }
FM.held = held
local driver = CreateFrame("Frame")
driver:Hide()

local function readAlpha(f)
    local ok, a = pcall(f.GetAlpha, f)
    if not ok or type(a) ~= "number" or (issecretvalue and issecretvalue(a)) then return nil end
    return a
end

--- Take hold of every element that should fade (called on entry and every few seconds while active).
function FM:Collect()
    local V = CW.Visibility
    if not (V and V.Targets) then return end
    local vdb = V.mod and V.mod.db
    local ok, targets = pcall(V.Targets, vdb)
    if not ok then return end
    for _, t in ipairs(targets) do
        if not FM.Keeps(self.db, t.id) then
            local okF, frames = pcall(t.frames)
            for _, f in ipairs(okF and frames or {}) do
                if not held[f] and f ~= UIParent then
                    local a = readAlpha(f)
                    if a then held[f] = { orig = a, cur = a, want = 0 } end
                elseif held[f] then
                    held[f].want, held[f].releasing = 0, nil
                end
            end
        end
    end
end

function FM:Release(instant)
    for f, r in pairs(held) do
        r.want, r.releasing = r.orig, true
        if instant then pcall(f.SetAlpha, f, r.orig); held[f] = nil end
    end
end

local function step(cur, want, dt)
    if math.abs(want - cur) < 0.001 then return want end
    local d = dt / FADE
    if cur < want then return math.min(want, cur + d) end
    return math.max(want, cur - d)
end

function FM.Animate(dt)
    local busy = false
    for f, r in pairs(held) do
        if r.cur ~= r.want then
            r.cur = step(r.cur, r.want, dt)
            pcall(f.SetAlpha, f, r.cur)
            busy = true
        else
            local a = readAlpha(f)
            if a and math.abs(a - r.cur) > 0.01 then pcall(f.SetAlpha, f, r.cur) end -- the game showed it again
        end
        if r.releasing and r.cur == r.orig then held[f] = nil end
    end
    if not busy and not FM.active and next(held) == nil then driver:Hide() end
end

local acc = 0
driver:SetScript("OnUpdate", CW.Modules.Wrap("Fishing mode fade", function(_, dt)
    FM.Animate(dt)
    if FM.active then
        acc = acc + dt
        if acc > 2 then acc = 0; if FM.db.fadeUI then FM:Collect() end end -- widgets shown since
    end
end))

----------------------------------------------------------------------
-- Enter / leave
----------------------------------------------------------------------
function FM:Enter(why)
    if self.active or not self.enabled then return end
    if InCombatLockdown and InCombatLockdown() then return end
    self.active, self.why, self.since = true, why, GetTime()
    if M.db.autoPole and M.db.poleOnEnter ~= false then M:EquipBestPole() end -- entering by key, button or /tw fish on
    if not M.soundOn then M:ApplySound() end
    if self.db.fadeUI then self:Collect() end
    driver:Show()
    if CW.FishingView then CW.FishingView:SetMode(true) end
    if CW.FishingChat then CW.FishingChat:Sync() end
    if CW.FishingButton then CW.FishingButton:Rebind() end
end

function FM:Leave(why)
    if not self.active then return end
    self.active, self.movingFor = false, nil
    if M.db.soundWhen == "mode" or not M.wasActive then M:RestoreSound() end
    if why ~= "off" then M:RestoreGear(why) end
    self:Release(false)
    driver:Show()
    if CW.FishingView then CW.FishingView:SetMode(false) end
    if CW.FishingChat then CW.FishingChat:Sync() end
    if CW.FishingButton then CW.FishingButton:Rebind() end
end

function FM:Toggle()
    if self.active then self:Leave("manual") else self:Enter("manual") end
end

_G.TemperedWorks_ToggleFishingMode = function() if FM.enabled then FM:Toggle() end end
BINDING_NAME_TEMPEREDWORKS_FISHMODE = L["Fishing mode on / off"]

function FM:OnDisable()
    self:Leave("off")
    self:Release(true)
end

function FM:OnOption(key)
    if key:match("^chat") or key == "keepChat" then if CW.FishingChat then CW.FishingChat:Sync() end end
    if not self.active then return end
    if key == "fadeUI" or key:match("^keep") then
        self:Release(false)
        if self.db.fadeUI then self:Collect() end
        driver:Show()
    end
end

local SOUND_OPTIONS = { sound = true, soundWhen = true, unmute = true, masterOn = true, master = true, sfx = true, music = true,
    ambience = true, dialog = true, errorSpeech = true, bgSound = true }
--- A sound option changed while it applies: put the game's values back, then apply the new ones.
function FM.SoundOption(key)
    if not (SOUND_OPTIONS[key] and M.soundOn) then return end
    M:RestoreSound()
    if (FM.enabled and FM.active) or (M.wasActive and M.db.soundWhen ~= "mode") then M:ApplySound() end
end

-- the first cast starts it (the Fishing module has already counted the cast)
FM:On("UNIT_SPELLCAST_CHANNEL_START", function(self, _, unit)
    if unit == "player" and M.fishing and self.db.autoMode and not self.active then self:Enter("cast") end
end)

-- walking away: moving for more than 4 seconds (turning on the spot does not count)
FM:Every(1, function(self)
    if not self.active then return end
    if self.db.leaveMoving and (GetUnitSpeed and (GetUnitSpeed("player") or 0) > 0) and not (IsSwimming and IsSwimming()) then
        self.movingFor = (self.movingFor or 0) + 1
        if self.movingFor > 4 then self:Leave("moved") end
    else
        self.movingFor = 0
    end
    if self.why ~= "manual" and not M:IsActive() then self:Leave("idle") end
end)

-- the chat lines of fishing mode (UI/FishingChat.lua): every message kind it may show, and a tick for the fading
for event in pairs(CW.FishingChat and CW.FishingChat.EVENTS or {}) do
    FM:On(event, function(self, ev, msg, author, _, _, _, _, _, chan, _, _, _, guid)
        CW.FishingChat:Add(ev, msg, author, chan, guid)
    end)
end
FM:Every(1, function(self)
    local FC = CW.FishingChat
    if FC and FC.frame and FC.frame:IsShown() then FC:Render() end
end)
