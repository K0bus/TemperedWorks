local ADDON_NAME, CW = ...
local L = CW.L

-- One-button fishing (a part of the Fishing module, switch `oneKey`).
-- A hidden secure button does the next useful thing on each press: equip the best pole, open a fished clam or crate,
-- apply the best lure, else cast. Addons cannot cast by themselves: the player's press of the key bound to it in the
-- game's Key Bindings (AddOns > TemperedWorks) is what clicks the button. The button's attributes are only changed out of combat.
-- Hooking: while the line is out, the same key is bound to the game's "Interact with target" command, and the Fishing
-- module makes the bobber the interact target (SoftTargetInteract), so the second press hooks the fish.
-- Every binding made here is an override owned by our frames: they never touch your saved key bindings and are all
-- dropped as a fight starts.
local M, FD = CW.Fishing, CW.FishingData
local P = M:Part("oneKey")
CW.FishingButton = P

local BUTTON = "TemperedWorksFishButton"
P.BINDING = "CLICK " .. BUTTON .. ":LeftButton"
_G["BINDING_NAME_" .. P.BINDING] = L["Fishing: cast, then hook"]

-- Fished containers a press can open (locked chests need a rogue and are left alone).
local OPENABLE = { [6643] = true, [6645] = true, [6647] = true, [8366] = true, [13881] = true, [13891] = true,
    [5523] = true, [5524] = true, [7973] = true, [15874] = true,
    [6351] = true, [6352] = true, [6353] = true, [6356] = true, [6357] = true, [13874] = true, [21113] = true, [21150] = true, [21228] = true }
P.OPENABLE = OPENABLE

--- Pure: what the next press does. s = { lootOpen, pole (in hand), poleInBag (id), autoPole, openClams, clam (id), autoLure,
--- lure (id), lureLeft (seconds or nil) }. Returns "pole", id | "clam", id | "lure", id | "cast" | nil (wait for the loot).
function P.NextAction(s)
    if s.lootOpen then return nil end
    if not s.pole then
        if s.autoPole and s.poleInBag then return "pole", s.poleInBag end
        return "cast" -- the game itself says a pole is needed
    end
    if s.openClams and s.clam then return "clam", s.clam end
    if s.autoLure and s.lure and not (s.lureLeft and s.lureLeft > 5) then return "lure", s.lure end
    return "cast"
end

local function lootOpen() return LootFrame and LootFrame.IsShown and LootFrame:IsShown() and true or false end

function P:State()
    local _, isPole = M.Pole()
    local sk = M:Skill()
    local s = { lootOpen = lootOpen(), pole = isPole, autoPole = self.db.autoPole, openClams = self.db.openClams, autoLure = self.db.autoLure,
        lureLeft = M.LureLeft() }
    if not isPole and s.autoPole then
        local p = M.BestOf(M.BagPoles())
        s.poleInBag = p and p.id
    end
    if s.openClams then s.clam = next(M.BagCounts(OPENABLE)) end
    if s.autoLure and M:LureUseful() then s.lure = FD.BestLure(M.BagCounts(FD.LURES), sk and sk.rank or 0) end
    return s
end

----------------------------------------------------------------------
-- The secure button
----------------------------------------------------------------------
local function inCombat() return InCombatLockdown and InCombatLockdown() end

function P:Prepare(b)
    if inCombat() then return end -- attributes are frozen in combat: the last ones stay (a cast)
    if M.fishing then b:SetAttribute("type", nil); return end -- line out: a press must not recast (hook the bobber instead)
    local action, id = P.NextAction(self:State())
    self.lastAction = action
    if action == "pole" then
        self:SaveGear()
        b:SetAttribute("type", "macro"); b:SetAttribute("macrotext", "/equip item:" .. id)
    elseif action == "clam" then
        b:SetAttribute("type", "macro"); b:SetAttribute("macrotext", "/use item:" .. id)
    elseif action == "lure" then
        M.lureOnBonus = FD.LURES[id] and FD.LURES[id][1] or 0
        b:SetAttribute("type", "macro"); b:SetAttribute("macrotext", "/use item:" .. id .. "\n/use 16")
    elseif action == "cast" then
        b:SetAttribute("type", "spell"); b:SetAttribute("spell", M.SpellName())
    else
        b:SetAttribute("type", nil)
    end
end

function P:Button()
    if self.button then return self.button end
    local b = CreateFrame("Button", BUTTON, UIParent, "SecureActionButtonTemplate")
    b:SetSize(1, 1)
    b:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -10, 10)
    b:RegisterForClicks("AnyUp", "AnyDown") -- the template acts on the one matching the game's "cast on key down" setting
    b:SetAttribute("type", "spell")
    b:SetScript("PreClick", function(btn) if P.enabled then P:Prepare(btn) end end)
    self.button = b
    return b
end

----------------------------------------------------------------------
-- Override bindings: the fishing key while the line is out, the fishing-mode key
----------------------------------------------------------------------
local owner = CreateFrame("Frame") -- fishing key / hook

local function keys()
    local out = {}
    if GetBindingKey then
        for _, k in ipairs({ GetBindingKey(P.BINDING) }) do out[#out + 1] = k end
    end
    local FM = CW.FishingMode
    local mk = P.db.modeKey
    if FM and FM.active and type(mk) == "string" and mk ~= "" then out[#out + 1] = mk:upper() end
    return out
end
P.Keys = keys

--- The key bound to the fishing button in the game's Key Bindings (display text), or nil.
function P.BoundKey()
    local k = GetBindingKey and GetBindingKey(P.BINDING)
    if not k then return nil end
    return (GetBindingText and GetBindingText(k)) or k
end

--- Bindings for the current state: line out -> keys interact with the bobber; otherwise the fishing-mode key clicks the button.
function P:Rebind()
    if inCombat() or not (ClearOverrideBindings and SetOverrideBinding) then return end
    ClearOverrideBindings(owner)
    if not self.enabled then return end
    if M.fishing and M.db.softInteract then
        for _, k in ipairs(keys()) do SetOverrideBinding(owner, true, k, "INTERACTTARGET") end
    else
        local FM, mk = CW.FishingMode, self.db.modeKey
        if FM and FM.active and type(mk) == "string" and mk ~= "" and SetOverrideBindingClick then
            self:Button()
            SetOverrideBindingClick(owner, true, mk:upper(), BUTTON, "LeftButton")
        end
    end
end

-- Gear: saved and put back by the Fishing module (M:SaveGear / M:RestoreGear), also when the pole was equipped by hand.
function P:SaveGear() M:SaveGear() end
function P:RestoreGear(why) M:RestoreGear(why) end

----------------------------------------------------------------------
-- Part life
----------------------------------------------------------------------
function P:OnEnable()
    self:Button()
    self:Rebind()
end

function P:OnDisable()
    if not inCombat() and ClearOverrideBindings then ClearOverrideBindings(owner) end
end

function P:OnOption(key)
    if key == "modeKey" or key == "softInteract" then self:Rebind() end
end

P:On("UNIT_SPELLCAST_CHANNEL_START", function(self, _, unit) if unit == "player" and M.fishing then self:Rebind() end end)
P:On("UNIT_SPELLCAST_CHANNEL_STOP", function(self, _, unit) if unit == "player" then self:Rebind() end end)
P:On("PLAYER_REGEN_DISABLED", function(self)
    -- the last moment bindings can change: none of ours may outlive it
    if ClearOverrideBindings then ClearOverrideBindings(owner) end
end)
P:On("PLAYER_REGEN_ENABLED", function(self) self:Rebind() end)
