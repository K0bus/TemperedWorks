local ADDON_NAME, CW = ...
local L = CW.L

-- Comfort: small quality-of-life switches (automation, social, text, frames, system). Everything is off by default and
-- every option is guarded: a frame / API the client does not have is skipped silently.
-- State-based options (alpha, CVars, fonts) are re-applied by M:Apply() and undone by M:OnDisable(); event-based options
-- just test their flag when the event fires.
local pairs, ipairs, type, select, pcall = pairs, ipairs, type, select, pcall
local format = string.format

local M = CW.Modules.Register("Comfort", {
    category = "interface",
    subpages = {
        { title = L["Interface"], icon = "list", groups = { L["Text"], L["Frames"] }, desc = L["Hide clutter: error text, keybind labels, game frames and alerts."] },
        { title = L["System"], icon = "list", groups = { L["System"] }, desc = L["Game behaviour tweaks."] },
    },
    title = L["Comfort"],
    desc = L["Small quality-of-life options: sell junk and repair, auto quests, summons and invites, fewer error messages, hidden clutter and a few client settings."],
    icon = "star",
    default = false,
    defaults = {
        sellJunk = true, repair = true, repairGuild = true, quests = false, gossip = false, summon = false, resurrect = false, pvpRelease = false,
        blockDuels = false, acceptInvites = false, blockInvites = false, inviteKeyword = "",
        noErrors = false, noKeybinds = false, noMacroNames = false, bigText = false, noCombatText = false,
        noGryphons = false, noStance = false, noAlerts = false, noBoss = false, noTalking = false, noRest = false, classFrames = false,
        noGlow = false, weather = "keep", zoom = false, easyDestroy = false, noWarnings = false, combatPlates = false,
        saved = {}, -- CVar -> value before we changed it
    },
    options = {
        { key = "sellJunk", basic = true, group = L["Automation"], type = "check", label = L["Sell junk"], hint = L["Sells grey items when you open a vendor."] },
        { key = "repair", basic = true, group = L["Automation"], type = "check", label = L["Repair"], hint = L["Repairs everything when you open a vendor that can repair."] },
        { key = "repairGuild", group = L["Automation"], type = "check", label = L["Use the guild bank to repair"], hint = L["Repairs with guild funds when your allowance covers it, otherwise with your own gold."] },
        { key = "quests", basic = true, group = L["Automation"], type = "check", label = L["Accept and turn in quests"], hint = L["Accepts and completes quests by itself; a reward choice is left to you. Hold Shift to do it by hand."] },
        { key = "gossip", group = L["Automation"], type = "check", label = L["Pick the only dialog option with Alt"], hint = L["Holding Alt when a dialog opens picks its option when there is only one."] },
        { key = "summon", basic = true, group = L["Automation"], type = "check", label = L["Accept summons"], hint = L["Accepts a warlock or meeting-stone summon when you are not in combat."] },
        { key = "resurrect", basic = true, group = L["Automation"], type = "check", label = L["Accept resurrections"], hint = L["Accepts a resurrection when you are not in combat."] },
        { key = "pvpRelease", group = L["Automation"], type = "check", label = L["Release in battlegrounds"], hint = L["Releases your spirit by itself when you die in a battleground (not if you can self-resurrect)."] },
        { key = "blockDuels", group = L["Social"], type = "check", label = L["Block duel requests"], hint = L["Declines every duel request without showing it."] },
        { key = "acceptInvites", group = L["Social"], type = "check", label = L["Accept invites from friends and guild"], hint = L["Joins the group when a friend or a guild member invites you."] },
        { key = "blockInvites", group = L["Social"], type = "check", label = L["Block other group invites"], hint = L["Declines group invites from anyone who is not a friend or a guild member."] },
        { key = "inviteKeyword", group = L["Social"], type = "text", label = L["Invite keyword"], hint = L["A player who whispers exactly this word is invited to your group. Empty = off."] },
        { key = "noErrors", basic = true, group = L["Text"], type = "check", label = L["Hide error messages"], hint = L["Hides the red messages in the middle of the screen (Not enough mana, Out of range...)."] },
        { key = "noKeybinds", group = L["Text"], type = "check", label = L["Hide key bindings on buttons"], hint = L["Hides the key text on the action buttons."] },
        { key = "noMacroNames", group = L["Text"], type = "check", label = L["Hide macro names on buttons"], hint = L["Hides the macro name text on the action buttons."] },
        { key = "bigText", group = L["Text"], type = "check", label = L["Larger quest, mail and book text"], hint = L["Makes the reading text bigger. Turning it off needs /reload."] },
        { key = "noCombatText", group = L["Text"], type = "check", label = L["Hide numbers on portraits"], hint = L["Hides the damage and healing numbers drawn on the player and pet portraits."] },
        { key = "noGryphons", group = L["Frames"], type = "check", label = L["Hide the bar gryphons"], hint = L["Hides the ornaments on both sides of the main action bar."] },
        { key = "noStance", group = L["Frames"], type = "check", label = L["Hide the stance bar"], hint = L["Fades the stance bar out (its buttons still work; use the key bindings)."] },
        { key = "noAlerts", basic = true, group = L["Frames"], type = "check", label = L["Hide alerts and toasts"], hint = L["Hides achievement, loot and event pop-ups."] },
        { key = "noBoss", group = L["Frames"], type = "check", label = L["Hide the boss banner"], hint = L["Hides the banner shown after a boss kill."] },
        { key = "noTalking", basic = true, group = L["Frames"], type = "check", label = L["Hide the talking head"], hint = L["Hides the character window that talks at the bottom of the screen (the voice may still play)."] },
        { key = "noRest", group = L["Frames"], type = "check", label = L["Hide the rested animation"], hint = L["Hides the sleeping icon and glow on your portrait."] },
        { key = "classFrames", group = L["Frames"], type = "check", label = L["Class colours on unit frames"], hint = L["Colours the health bar of the player, target and focus frames by class. Turning it off needs /reload."] },
        { key = "noGlow", group = L["System"], type = "check", label = L["Turn off screen glow and effects"], hint = L["Disables the full-screen glow and the death and nether effects."] },
        { key = "weather", group = L["System"], type = "choice", label = L["Weather density"], hint = L["Rain, snow and dust. Keep = the game's setting."],
          choices = { { "keep", L["Keep"] }, { "off", L["Off"] }, { "low", L["Low"] }, { "medium", L["Medium"] } } },
        { key = "zoom", group = L["System"], type = "check", label = L["Zoom the camera out further"], hint = L["Raises the maximum camera distance."] },
        { key = "easyDestroy", group = L["System"], type = "check", label = L["Easy item destroy"], hint = L["Fills in the word DELETE for you when destroying an item."] },
        { key = "noWarnings", group = L["System"], type = "check", label = L["Skip loot warnings"], hint = L["Confirms bind-on-pickup loot and roll warnings by itself."] },
        { key = "combatPlates", group = L["System"], type = "check", label = L["Enemy nameplates in combat only"], hint = L["Shows enemy nameplates while you fight and hides them afterwards."] },
    },
})
CW.Comfort = M

----------------------------------------------------------------------
-- helpers
----------------------------------------------------------------------
local function say(text) print("|cffd4af37TemperedWorks:|r " .. text) end
local function money(c)
    local MP = CW.MaterialsPanel -- coin icons; loaded after this file, so resolved at call time
    return "|cffffffff" .. (MP and MP.Money and MP.Money(c) or GetCoinTextureString and GetCoinTextureString(c) or tostring(c)) .. "|r"
end
local function inCombat() return UnitAffectingCombat and UnitAffectingCombat("player") end

--- "A.B.C" -> _G.A.B.C or nil
local function find(path)
    local o = _G
    for part in path:gmatch("[^.]+") do
        if type(o) ~= "table" then return nil end
        o = o[part]
    end
    return o
end

----------------------------------------------------------------------
-- Automation: vendor
----------------------------------------------------------------------
local function numSlots(bag) return (C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots)(bag) or 0 end
local function slotInfo(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local i = C_Container.GetContainerItemInfo(bag, slot)
        if i then return i.quality, i.hasNoValue, i.stackCount or 1, i.hyperlink end
        return
    end
    local _, count, _, quality, _, _, link, _, noValue = GetContainerItemInfo(bag, slot)
    return quality, noValue, count or 1, link
end

--- Sells every grey item of the bags; returns the number of items sold and the vendor value.
function M.SellJunk()
    local use = (C_Container and C_Container.UseContainerItem) or UseContainerItem
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local n, total = 0, 0
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, numSlots(bag) do
            local quality, noValue, count, link = slotInfo(bag, slot)
            if quality == 0 and not noValue and link then
                total = total + (select(11, getInfo(link)) or 0) * count
                use(bag, slot)
                n = n + 1
            end
        end
    end
    return n, total
end

--- Repairs everything (guild bank first when allowed); returns the cost paid, and "guild" when the guild paid.
function M.Repair(guild)
    if not (CanMerchantRepair and CanMerchantRepair()) then return end
    local cost = GetRepairAllCost()
    if not cost or cost <= 0 then return end
    if guild and IsInGuild() and CanGuildBankRepair and CanGuildBankRepair() then
        local allow = GetGuildBankWithdrawMoney and GetGuildBankWithdrawMoney() or 0
        if allow < 0 or allow >= cost then RepairAllItems(true); return cost, "guild" end
    end
    if GetMoney() < cost then return cost, "poor" end
    RepairAllItems()
    return cost
end

function M:OnMerchant()
    if self.db.sellJunk then
        local n, total = M.SellJunk()
        if n > 0 then say(format(L["Sold %d junk items for %s."], n, money(total))) end
    end
    if self.db.repair then
        local cost, how = M.Repair(self.db.repairGuild)
        if how == "poor" then say(format(L["Not enough gold to repair (%s)."], money(cost)))
        elseif cost then say(format(how == "guild" and L["Repaired for %s (guild bank)."] or L["Repaired for %s."], money(cost))) end
    end
end
M:On("MERCHANT_SHOW", "OnMerchant")

----------------------------------------------------------------------
-- Automation: quests, dialogs, summons, resurrections, release
----------------------------------------------------------------------
local function autoQuests(self) return self.db.quests and not (IsShiftKeyDown and IsShiftKeyDown()) end

M:On("QUEST_DETAIL", function(self) if autoQuests(self) then AcceptQuest() end end)
M:On("QUEST_ACCEPT_CONFIRM", function(self) if autoQuests(self) and ConfirmAcceptQuest then ConfirmAcceptQuest() end end)
M:On("QUEST_PROGRESS", function(self) if autoQuests(self) and IsQuestCompletable() then CompleteQuest() end end)
M:On("QUEST_COMPLETE", function(self)
    if not autoQuests(self) then return end
    local n = GetNumQuestChoices()
    if n <= 1 then GetQuestReward(n > 0 and 1 or 0) end -- several rewards: your choice
end)

--- Picks the first completable quest, else the first available one, from a list of { questID, isComplete }.
local function pickQuest(active, available)
    for _, q in ipairs(active or {}) do if q.isComplete then C_GossipInfo.SelectActiveQuest(q.questID); return true end end
    for _, q in ipairs(available or {}) do C_GossipInfo.SelectAvailableQuest(q.questID); return true end
end

M:On("GOSSIP_SHOW", function(self)
    if not C_GossipInfo then return end
    if autoQuests(self) and C_GossipInfo.GetActiveQuests and pickQuest(C_GossipInfo.GetActiveQuests(), C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests()) then return end
    if self.db.gossip and IsAltKeyDown and IsAltKeyDown() and C_GossipInfo.GetOptions then
        local opts = C_GossipInfo.GetOptions()
        if opts and #opts == 1 then C_GossipInfo.SelectOption(opts[1].gossipOptionID) end
    end
end)

M:On("QUEST_GREETING", function(self)
    if not autoQuests(self) then return end
    for i = 1, GetNumActiveQuests and GetNumActiveQuests() or 0 do
        if select(2, GetActiveTitle(i)) then SelectActiveQuest(i); return end
    end
    for i = 1, GetNumAvailableQuests and GetNumAvailableQuests() or 0 do SelectAvailableQuest(i); return end
end)

M:On("CONFIRM_SUMMON", function(self)
    if not self.db.summon or inCombat() then return end
    if C_SummonInfo and C_SummonInfo.ConfirmSummon then C_SummonInfo.ConfirmSummon() elseif ConfirmSummon then ConfirmSummon() end
    StaticPopup_Hide("CONFIRM_SUMMON")
end)

M:On("RESURRECT_REQUEST", function(self)
    if not self.db.resurrect or inCombat() then return end
    AcceptResurrect(); StaticPopup_Hide("RESURRECT_NO_TIMER"); StaticPopup_Hide("RESURRECT")
end)

local function inBattleground()
    return (C_PvP and C_PvP.IsBattleground and C_PvP.IsBattleground()) or (UnitInBattleground and UnitInBattleground("player")) and true or false
end
M:On("PLAYER_DEAD", function(self)
    if self.db.pvpRelease and inBattleground() and not (HasSoulstone and HasSoulstone()) then RepopMe() end
end)

----------------------------------------------------------------------
-- Social
----------------------------------------------------------------------
M:On("DUEL_REQUESTED", function(self)
    if not self.db.blockDuels then return end
    CancelDuel(); StaticPopup_Hide("DUEL_REQUESTED")
end)

--- A friend, a Battle.net friend or a guild member (by GUID when the client gives one, else by name).
function M.IsFriendly(name, guid)
    if guid then
        if C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(guid) then return true end
        if IsGuildMember and IsGuildMember(guid) then return true end
        if C_BattleNet and C_BattleNet.GetAccountInfoByGUID and C_BattleNet.GetAccountInfoByGUID(guid) then return true end
    end
    return name and C_FriendList and C_FriendList.GetFriendInfo and C_FriendList.GetFriendInfo(name) and true or false
end

M:On("PARTY_INVITE_REQUEST", function(self, _, name, _, _, _, _, _, guid)
    if M.IsFriendly(name, guid) then
        if self.db.acceptInvites then AcceptGroup(); StaticPopup_Hide("PARTY_INVITE") end
    elseif self.db.blockInvites then
        DeclineGroup(); StaticPopup_Hide("PARTY_INVITE")
    end
end)

M:On("CHAT_MSG_WHISPER", function(self, _, msg, sender)
    local key = self.db.inviteKeyword
    if not key or key == "" or not msg or not sender then return end
    if msg:lower():gsub("^%s+", ""):gsub("%s+$", "") ~= key:lower() then return end
    if IsInGroup() and not UnitIsGroupLeader("player") then return end
    local invite = (C_PartyInfo and C_PartyInfo.InviteUnit) or InviteUnit
    invite(sender)
end)

----------------------------------------------------------------------
-- System: confirmations and nameplates
----------------------------------------------------------------------
M:On("DELETE_ITEM_CONFIRM", function(self)
    if not self.db.easyDestroy then return end
    for i = 1, 4 do
        local f = _G["StaticPopup" .. i]
        local box = f and f:IsShown() and (_G["StaticPopup" .. i .. "EditBox"] or f.editBox)
        if box and DELETE_ITEM_CONFIRM_STRING and f.which == "DELETE_GOOD_ITEM" then box:SetText(DELETE_ITEM_CONFIRM_STRING) end
    end
end)

M:On("LOOT_BIND_CONFIRM", function(self, _, slot)
    if self.db.noWarnings then ConfirmLootSlot(slot); StaticPopup_Hide("LOOT_BIND") end
end)
M:On("CONFIRM_LOOT_ROLL", function(self, _, id, rollType)
    if self.db.noWarnings then ConfirmLootRoll(id, rollType); StaticPopup_Hide("CONFIRM_LOOT_ROLL") end
end)

----------------------------------------------------------------------
-- State: CVars (original values remembered in db.saved so they can be put back)
----------------------------------------------------------------------
local function setCVar(name, value)
    local saved = M.db.saved
    local cur = GetCVar and GetCVar(name)
    if cur == nil then return end -- unknown on this client
    if saved[name] == nil then saved[name] = cur end
    if cur ~= value then pcall(SetCVar, name, value) end
end
local function restoreCVar(name)
    local v = M.db.saved[name]
    if v ~= nil then pcall(SetCVar, name, v); M.db.saved[name] = nil end
end

local WEATHER = { off = "0", low = "1", medium = "2" }
local OWNED = { "ffxGlow", "ffxDeath", "ffxNether", "weatherDensity", "cameraDistanceMaxZoomFactor" }

local function applyCVars(d)
    local want = {}
    if d.noGlow then want.ffxGlow, want.ffxDeath, want.ffxNether = "0", "0", "0" end
    if WEATHER[d.weather] then want.weatherDensity = WEATHER[d.weather] end
    if d.zoom then want.cameraDistanceMaxZoomFactor = "2.6" end
    for _, name in ipairs(OWNED) do
        if want[name] then setCVar(name, want[name]) else restoreCVar(name) end
    end
end

M:On("PLAYER_REGEN_DISABLED", function(self) if self.db.combatPlates then setCVar("nameplateShowEnemies", "1") end end)
M:On("PLAYER_REGEN_ENABLED", function(self) if self.db.combatPlates then restoreCVar("nameplateShowEnemies") end end)

----------------------------------------------------------------------
-- State: frames faded with alpha only (never Hide: safe on secure frames and in combat)
----------------------------------------------------------------------
local HIDE = {
    noGryphons = { "MainMenuBarLeftEndCap", "MainMenuBarRightEndCap", "MainMenuBar.EndCaps" },
    noStance = { "StanceBar", "StanceBarFrame" },
    noAlerts = { "AlertFrame", "EventToastManagerFrame" },
    noBoss = { "BossBanner" },
    noTalking = { "TalkingHeadFrame" },
    noRest = { "PlayerRestIcon", "PlayerRestGlow" },
}
local BARS = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton",
    "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }
local hidden = {} -- frame -> true while we hold it at alpha 0

local function fade(f, on)
    if not (f and f.SetAlpha) then return end
    if on then hidden[f] = true; f:SetAlpha(0) elseif hidden[f] then hidden[f] = nil; f:SetAlpha(1) end
end

local function fadeButtonText(suffix, on)
    for _, bar in ipairs(BARS) do
        for i = 1, 12 do fade(_G[bar .. i .. suffix], on) end
    end
end

local TEXT_FONTS = { "QuestFont", "QuestFontNormalSmall", "MailTextFontNormal", "ItemTextFontNormal" }
local origFonts = {}
local function applyFonts(on)
    for _, name in ipairs(TEXT_FONTS) do
        local obj = _G[name]
        if obj and obj.GetFont then
            if not origFonts[name] then local f, s, fl = obj:GetFont(); origFonts[name] = { f, s, fl } end
            local o = origFonts[name]
            if o[1] and o[2] then obj:SetFont(o[1], on and o[2] + 3 or o[2], o[3]) end
        end
    end
end

local function applyCombatText(on)
    for _, name in ipairs({ "PlayerFrame", "PetFrame" }) do
        local f = _G[name]
        if f and f.RegisterEvent then pcall(on and f.UnregisterEvent or f.RegisterEvent, f, "UNIT_COMBAT") end
    end
end

-- class colours: a post-hook, installed once and gated by the option
local hookedBars
local function colourBar(bar, unit)
    unit = unit or bar.unit
    if not (M.enabled and M.db.classFrames and (unit == "player" or unit == "target" or unit == "focus")) then return end
    if not (UnitIsPlayer and UnitIsPlayer(unit)) then return end
    local _, class = UnitClass(unit)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then bar:SetStatusBarColor(c.r, c.g, c.b) end
end
-- The hooks only queue the bar: recolouring from inside the game's unit-frame update chain tainted it (secret health values).
local queued = {}
local function flushBars()
    for bar in pairs(queued) do queued[bar] = nil; colourBar(bar) end
end
local function queueBar(bar)
    if type(bar) ~= "table" or queued[bar] then return end
    queued[bar] = true
    if C_Timer and C_Timer.After and next(queued) then C_Timer.After(0, flushBars) else flushBars() end
end
local function hookBars()
    if hookedBars or not hooksecurefunc then return end
    hookedBars = true
    if UnitFrameHealthBar_Update then hooksecurefunc("UnitFrameHealthBar_Update", queueBar) end
    if HealthBar_OnValueChanged then hooksecurefunc("HealthBar_OnValueChanged", queueBar) end
end

local errorsOff
local function applyErrors(on)
    if not UIErrorsFrame then return end
    if on and not errorsOff then errorsOff = true; UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE")
    elseif not on and errorsOff then errorsOff = nil; UIErrorsFrame:RegisterEvent("UI_ERROR_MESSAGE") end
end

function M:Apply()
    local d = self.db
    applyCVars(d)
    applyErrors(d.noErrors)
    for key, names in pairs(HIDE) do
        for _, n in ipairs(names) do fade(find(n), d[key]) end
    end
    fadeButtonText("HotKey", d.noKeybinds)
    fadeButtonText("Name", d.noMacroNames)
    if d.bigText or next(origFonts) then applyFonts(d.bigText) end
    applyCombatText(d.noCombatText)
    if d.classFrames then hookBars() end
end
M.OnOption = M.Apply
M.OnEnable = M.Apply

function M:OnDisable()
    local d = self.db
    local off = {} -- everything back to the game's state
    for k in pairs(d) do if k ~= "saved" and k ~= "weather" and k ~= "inviteKeyword" then off[k] = false end end
    off.weather = "keep"
    local keep = {}
    for k, v in pairs(d) do keep[k] = v end
    for k, v in pairs(off) do d[k] = v end
    self:Apply()
    for k, v in pairs(keep) do d[k] = v end -- the user's choices stay saved
    restoreCVar("nameplateShowEnemies")
end
