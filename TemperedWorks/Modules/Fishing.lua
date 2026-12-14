local ADDON_NAME, CW = ...
local L = CW.L

-- Fishing: everything about the fishing skill.
--   * this file: skill (rank + pole + lure), zone threshold and catch chance, what was caught (session, per zone, learned
--     threshold), schools, the clock and the Stranglethorn contest; /tw fish.
--   * Modules/FishingButton.lua (part "oneKey"): one key (game Key Bindings) casts, hooks, equips the pole, applies lures.
--   * Modules/FishingMode.lua (part "fishMode"): fades the interface, louder splash, bobber on the interact key.
--   * UI/FishingView.lua: the fishing panel and the small zone widget.
-- Rules and data: Data/Fishing.lua (CW.FishingData). Nothing here is protected: the secure part lives in FishingButton.
local FD = CW.FishingData
local floor, max, min = math.floor, math.max, math.min
local format = string.format

local M = CW.Modules.Register("Fishing", {
    category = "world",
    title = L["Fishing"],
    desc = L["Fishing panel with the zone's catches and your real catch chance, one-button fishing, and a fishing mode that clears the screen."],
    icon = "fish",
    default = true,
    subpages = {
        { title = L["Fishing mode"], icon = "list", groups = { L["Fishing mode"], L["Fishing chat"], L["Bobber"] }, desc = L["What happens to the screen while you fish, and the bobber."] },
        { title = L["Sound"], icon = "list", groups = { L["Sound"] }, desc = L["Hear the bobber splash: the game's volumes while you fish, put back afterwards."] },
        { title = L["One button"], icon = "list", groups = { L["One button"] }, desc = L["Cast, hook, pole and lure on one key of the game's Key Bindings."] },
    },
    defaults = {
        panel = true, compact = "pole", serverTime = true, rows = 8, opacity = 85, rareAlert = true, sessionToast = true, contest = true,
        fishMode = true, autoMode = true, fadeUI = true, keepChat = false, chatFeed = true, chatWhisper = true, chatGroup = true, chatGuild = true, chatSay = true, chatChannels = false, chatLines = 6, chatFade = 60, keepMinimap = false, keepGroup = true, idle = 45, leaveMoving = true,
        sound = true, soundWhen = "fishing", unmute = true, masterOn = false, master = 80, sfx = 100, music = 0, ambience = 20, dialog = 0, errorSpeech = true, bgSound = true, softInteract = true, autoLoot = true,
        schoolPins = true, goalToast = true, skillFx = true, catchNote = true, castBar = true, lureBar = true, lureAlert = true,
        oneKey = true, modeKey = "", autoPole = true, poleOnEnter = true, autoLure = true, openClams = true, restoreGear = true,
        learn = {}, schools = {}, collection = {},
    },
    charDefaults = { sessions = {} },
    options = {
        { key = "panel", basic = true, group = L["Panel"], type = "check", label = L["Fishing panel in fishing mode"], hint = L["Zone, clock, skill, catch chance, the fish of the place and the session, in one clean panel."] },
        { key = "compact", basic = true, group = L["Panel"], type = "choice", label = L["Small zone widget"], hint = L["Zone threshold and catch chance outside fishing mode."],
          choices = { { "pole", L["With a fishing pole in hand"] }, { "always", L["Always"] }, { "never", L["Never"] } } },
        { key = "rows", group = L["Panel"], type = "number", min = 4, max = 14, step = 1, label = L["Catches listed"], hint = L["How many fish the panel lists, most caught first."] },
        { key = "serverTime", group = L["Panel"], type = "check", label = L["Server time on the clock"], hint = L["Night and day fish follow the server time; off = your computer's time."] },
        { key = "opacity", group = L["Panel"], type = "number", min = 0, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Of the panel's background only."] },
        { key = "rareAlert", group = L["Panel"], type = "check", label = L["Alert on rare catches"], hint = L["A sound and a flash for trophy fish, chests and quest fish."] },
        { key = "sessionToast", group = L["Panel"], type = "check", label = L["Session summary"], hint = L["A notification with the catches, points and value when a session ends."] },
        { key = "schoolPins", group = L["Panel"], type = "check", label = L["Schools on the world map"], hint = L["Marks the schools of fish you fished from on the world map."] },
        { key = "goalToast", group = L["Panel"], type = "check", label = L["Milestone notifications"], hint = L["A notification and a sound when you reach a milestone of the angler's journal."] },
        { key = "skillFx", group = L["Panel"], type = "check", label = L["Skill-up animation"], hint = L["The skill bar fills to the new rank with a glow and a \"+1\"."] },
        { key = "catchNote", basic = true, group = L["Panel"], type = "check", label = L["Show each catch"], hint = L["What you just caught, with its icon and count, above the panel (or as a notification outside fishing mode)."] },
        { key = "castBar", basic = true, group = L["Panel"], type = "check", label = L["Cast bar"], hint = L["A thin bar under the panel: the time left before the bobber goes away."] },
        { key = "lureBar", basic = true, group = L["Panel"], type = "check", label = L["Lures in the panel"], hint = L["The lure on your pole with its time left, and the lures you carry: click one to put it on."] },
        { key = "lureAlert", group = L["Panel"], type = "check", label = L["Lure running out"], hint = L["A sound and a flash 30 seconds before the lure ends, and when it is gone."] },
        { key = "contest", group = L["Panel"], type = "check", label = L["Stranglethorn contest"], hint = L["Countdown to the Sunday fishing contest and its time left."] },
        { key = "fishMode", basic = true, group = L["Fishing mode"], type = "check", label = L["Fishing mode"], hint = L["A quiet screen while you fish: the interface fades out, the splash gets louder."] },
        { key = "autoMode", basic = true, group = L["Fishing mode"], type = "check", label = L["Start it on the first cast"], hint = L["Otherwise use /tw fish on or the key binding."] },
        { key = "fadeUI", group = L["Fishing mode"], type = "check", label = L["Fade the interface"], hint = L["Bars, unit frames, buffs and widgets fade out; windows you open stay visible."] },
        { key = "keepChat", group = L["Fishing mode"], type = "check", label = L["Keep the chat"], hint = L["The chat stays visible in fishing mode."] },
        { key = "chatFeed", basic = true, group = L["Fishing chat"], type = "check", label = L["Simple chat in fishing mode"], hint = L["The messages that matter in a few clean lines while the game's chat is hidden; Enter still opens the input line to answer."] },
        { key = "chatWhisper", group = L["Fishing chat"], type = "check", label = L["Whispers"] },
        { key = "chatGroup", group = L["Fishing chat"], type = "check", label = L["Group and raid"] },
        { key = "chatGuild", group = L["Fishing chat"], type = "check", label = L["Guild"] },
        { key = "chatSay", group = L["Fishing chat"], type = "check", label = L["Say, yell and emotes"] },
        { key = "chatChannels", group = L["Fishing chat"], type = "check", label = L["Public channels"], hint = L["General, Trade, LookingForGroup..."] },
        { key = "chatLines", group = L["Fishing chat"], type = "number", min = 3, max = 12, step = 1, label = L["Lines"] },
        { key = "chatFade", group = L["Fishing chat"], type = "number", min = 0, max = 300, step = 15, label = L["Fade after (seconds)"], hint = L["0 = the lines stay."] },
        { key = "keepMinimap", group = L["Fishing mode"], type = "check", label = L["Keep the minimap"], hint = L["The minimap stays visible in fishing mode."] },
        { key = "keepGroup", group = L["Fishing mode"], type = "check", label = L["Keep group frames"], hint = L["Party and raid frames stay visible in fishing mode."] },
        { key = "idle", group = L["Fishing mode"], type = "number", min = 15, max = 300, step = 15, label = L["Leave after (seconds without a cast)"], hint = L["Fishing mode ends by itself after this long without casting."] },
        { key = "leaveMoving", group = L["Fishing mode"], type = "check", label = L["Leave when you walk away"], hint = L["Moving for a few seconds ends fishing mode (mounting and combat always do)."] },
        { key = "sound", basic = true, group = L["Sound"], type = "check", label = L["Fishing sound"], hint = L["Sets the volumes below while you fish so the splash stands out; your settings come back afterwards (even after a crash)."] },
        { key = "soundWhen", basic = true, group = L["Sound"], type = "choice", label = L["When"], choices = {
            { "fishing", L["From the first cast to the pause"] }, { "mode", L["In fishing mode only"] } },
            hint = L["From the first cast: also without fishing mode, until you stop fishing."] },
        { key = "unmute", group = L["Sound"], type = "check", label = L["Turn the sound on"], hint = L["If the game's sound or its effects are off, they are turned on while you fish."] },
        { key = "masterOn", group = L["Sound"], type = "check", label = L["Change the master volume"], hint = L["Otherwise the master volume stays as it is."] },
        { key = "master", group = L["Sound"], type = "number", min = 10, max = 100, step = 5, label = L["Master volume (%)"], hint = L["While fishing."] },
        { key = "sfx", basic = true, group = L["Sound"], type = "number", min = 0, max = 100, step = 5, label = L["Effects volume (%)"], hint = L["The splash is an effect: keep it high."] },
        { key = "music", basic = true, group = L["Sound"], type = "number", min = 0, max = 100, step = 5, label = L["Music volume (%)"], hint = L["While fishing."] },
        { key = "ambience", group = L["Sound"], type = "number", min = 0, max = 100, step = 5, label = L["Ambience volume (%)"], hint = L["Wind, water and birds: they cover the splash."] },
        { key = "dialog", group = L["Sound"], type = "number", min = 0, max = 100, step = 5, label = L["Voices volume (%)"], hint = L["Characters talking nearby."] },
        { key = "errorSpeech", group = L["Sound"], type = "check", label = L["Silence error voices"], hint = L["Your character's \"I can't do that yet\" lines while you fish."] },
        { key = "bgSound", group = L["Sound"], type = "check", label = L["Sound in the background"], hint = L["Keep hearing the splash when the game is not the active window."] },
        { key = "softInteract", basic = true, group = L["Bobber"], type = "check", label = L["Bobber on the interact key"], hint = L["The bobber becomes the interact target, so the fishing key can hook it."] },
        { key = "autoLoot", group = L["Bobber"], type = "check", label = L["Auto loot while fishing"], hint = L["Loots the catch without the loot window, only while fishing."] },
        { key = "oneKey", basic = true, group = L["One button"], type = "check", label = L["One-button fishing"], hint = L["Bind it in Key Bindings > AddOns > TemperedWorks: the key casts, then hooks the bobber."] },
        { key = "modeKey", group = L["One button"], type = "text", label = L["Fishing key in fishing mode"], hint = L["A key that fishes only while fishing mode is on (for example BUTTON4 or SPACE). Empty = none."] },
        { key = "autoPole", group = L["One button"], type = "check", label = L["Equip the pole"], hint = L["The first press equips the pole with the biggest fishing bonus from your bags (any fishing pole, read from its tooltip)."] },
        { key = "autoLure", group = L["One button"], type = "check", label = L["Apply a lure"], hint = L["When no lure is on, a press applies the best lure you carry."] },
        { key = "openClams", group = L["One button"], type = "check", label = L["Open clams and crates"], hint = L["A press opens a fished clam or crate before the next cast."] },
        { key = "poleOnEnter", group = L["One button"], type = "check", label = L["Pole in hand in fishing mode"], hint = L["Entering fishing mode (key, button, /tw fish on) takes the pole with the biggest fishing bonus from your bags."] },
        { key = "restoreGear", group = L["One button"], type = "check", label = L["Put the weapons back"], hint = L["Your weapons come back when you leave fishing mode or stop fishing, even if you took the pole by hand; in a fight, as soon as it ends."] },
    },
})
CW.Fishing = M
M.FD = FD

----------------------------------------------------------------------
-- Reading the game
----------------------------------------------------------------------
local SPELL_SET = {}
for _, id in ipairs(FD.SPELLS) do SPELL_SET[id] = true end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(id)
        return info and info.name
    end
    return GetSpellInfo and (GetSpellInfo(id))
end

--- Localized name of the fishing spell (the cast), or nil.
function M.SpellName()
    if M.spell then return M.spell end
    for _, id in ipairs(FD.SPELLS) do
        local n = spellName(id)
        if n then M.spell = n; return n end
    end
end

function M.IsFishingSpell(id)
    if SPELL_SET[id] then return true end
    local n = id and spellName(id)
    return n ~= nil and n == M.SpellName()
end

--- { rank, max, mod, eff } of the fishing skill, or nil when the character has not learned it.
function M:Skill()
    if self.skillCache then return self.skillCache end
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local idx = { GetProfessions() }
    for i = 1, 6 do
        if idx[i] then
            local _, _, rank, maxRank, _, _, line, mod = GetProfessionInfo(idx[i])
            if line == FD.SKILL_LINE then
                rank, mod = tonumber(rank) or 0, tonumber(mod) or 0
                self.skillCache = { rank = rank, max = tonumber(maxRank) or 0, mod = mod, eff = rank + mod }
                return self.skillCache
            end
        end
    end
end

--- Main-hand item id and whether it is a fishing pole.
--- Is `id` a fishing pole? The known list, else its weapon type (class 2 "weapon", subclass 20 "fishing pole"), read by
--- GetItemInfoInstant (seen in game), C_Item.GetItemInfoInstant as a fallback. Any pole counts, not only the known ones.
function M.IsPoleItem(id)
    if not id then return false end
    if FD.POLES[id] then return true end
    for _, fn in ipairs({ GetItemInfoInstant or false, C_Item and C_Item.GetItemInfoInstant or false }) do
        if fn then
            local ok, _, _, _, _, _, classID, subID = pcall(fn, id)
            if ok and classID then return classID == 2 and subID == 20 end
        end
    end
    return false
end

--- Equip an item by link / id / name into `slot`. On Forever only C_Item.EquipItemByName exists (the global is missing,
--- seen in game with /tw fish probe, 1.181.2). True when the call went through.
function M.Equip(item, slot)
    local fn = (C_Item and C_Item.EquipItemByName) or EquipItemByName
    if not (fn and item) then return false end
    return (pcall(fn, item, slot))
end

function M.Pole()
    local id = GetInventoryItemID and GetInventoryItemID("player", 16)
    if not id then return nil, false end
    return id, M.IsPoleItem(id)
end

--- Pure: the fishing bonus written in tooltip lines (the line that names fishing and holds a number: "Equip: Increased
--- Fishing +25." / "Équipé : Pêche augmentée de 25."), the biggest one, or nil.
function M.BonusFromLines(lines, fishing)
    if not fishing or fishing == "" then return nil end
    local key, best = fishing:lower(), nil
    for _, text in ipairs(lines) do
        if type(text) == "string" and text:lower():find(key, 1, true) then
            for n in text:gmatch("(%d+)") do
                n = tonumber(n)
                if n and n > 0 and n < 200 and (not best or n > best) then best = n end
            end
        end
    end
    return best
end

local function tooltipLines(bag, slot)
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return {} end
    local ok, data = pcall(C_TooltipInfo.GetBagItem, bag, slot)
    local out = {}
    if ok and type(data) == "table" then
        for _, l in ipairs(data.lines or {}) do
            local t = l.leftText
            if type(t) == "string" and not (issecretvalue and issecretvalue(t)) then out[#out + 1] = t end
        end
    end
    return out
end

--- Fishing poles in the bags: { id, link, bag, slot, bonus } (bonus from the tooltip, else the known list, else 0).
function M.BagPoles()
    local out = {}
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then return out end
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local id = info and info.itemID
            if id and M.IsPoleItem(id) then
                local bonus = M.BonusFromLines(tooltipLines(bag, slot), M.SpellName()) or FD.POLES[id] or 0
                out[#out + 1] = { id = id, link = info.hyperlink, bag = bag, slot = slot, bonus = bonus }
            end
        end
    end
    return out
end

--- Pure: the pole with the biggest bonus in `list` (ties: the lowest item id), or nil.
function M.BestOf(list)
    local best
    for _, p in ipairs(list) do
        if not best or p.bonus > best.bonus or (p.bonus == best.bonus and p.id < best.id) then best = p end
    end
    return best
end

--- Put the best pole of the bags in hand (out of combat), saving the weapons first. True when one was equipped.
function M:EquipBestPole()
    if InCombatLockdown and InCombatLockdown() then return false end
    local _, isPole = M.Pole()
    if isPole then return false end
    local p = M.BestOf(M.BagPoles())
    if not p then return false end
    self:SaveGear()
    M.Equip(p.link or p.id, 16)
    return true
end

--- Seconds left on the main-hand temporary enchant (a lure on a pole), or nil.
function M.LureLeft()
    if not GetWeaponEnchantInfo then return nil end
    local has, ms = GetWeaponEnchantInfo()
    if has and ms then return ms / 1000 end
end

--- Pure: is a lure worth it? `eff` = effective skill now, `full` = the zone's 100 % skill, `lureBonus` = the bonus of the
--- lure on the pole now (0 if none). Without the zone's level we cannot tell: a lure is worth it.
function M.NeedsLure(eff, full, lureBonus)
    if not (eff and full) then return true end
    return (FD.CatchChance(eff - (lureBonus or 0), full) or 0) < 1
end

--- In the zone you stand in: false when you already catch 100 % without a lure (then no lure is ever put on).
function M:LureUseful()
    local st = self:ZoneState()
    local on = M.LureLeft() and (self.lureOnBonus or 0) or 0
    return M.NeedsLure(st.skill and st.skill.eff, st.full, on), st
end

--- Item counts in the bags for the ids of `set` (id -> anything).
function M.BagCounts(set)
    local out = {}
    for id in pairs(set) do
        local n = CW.ShoppingList and CW.ShoppingList.GetTotalCount and CW.ShoppingList.GetTotalCount(id)
        if (n or 0) > 0 then out[id] = n end
    end
    return out
end

--- The fishing zone you stand in: mapID of a known zone (walking up from a sub-map), else the best map.
function M.MapID()
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local probe, guard = map, 0
    while probe and guard < 4 do
        if FD.ZONES[probe] then return probe end
        local info = C_Map.GetMapInfo and C_Map.GetMapInfo(probe)
        probe = info and info.parentMapID
        guard = guard + 1
    end
    return map
end

local function zoneText() return (GetZoneText and GetZoneText()) or "" end
local function subText() return (GetSubZoneText and GetSubZoneText()) or "" end

--- Server or local hour, minute (the option chooses), and the month/weekday for seasonal fish and the contest.
function M:Clock()
    local h, m
    if self.db.serverTime and GetGameTime then h, m = GetGameTime() end
    local t = date and date("*t")
    if not h and t then h, m = t.hour, t.min end
    return h or 0, m or 0, t and t.month or 1, t and t.wday or 2
end

----------------------------------------------------------------------
-- Learning store: db.learn[mapID] = { zone = record, sub = { [place] = record } }
----------------------------------------------------------------------
function M:Records(map, sub)
    if not map then return nil end
    local e = self.db.learn[map]
    if not e then e = { zone = FD.NewRecord(), sub = {} }; self.db.learn[map] = e end
    local s
    if sub and sub ~= "" then
        s = e.sub[sub]
        if not s then s = FD.NewRecord(); e.sub[sub] = s end
    end
    return e.zone, s
end

--- Zone threshold, whether it was learned, the minimum, the catch chance at your skill, the observed share.
function M:ZoneState()
    local map, sub = M.MapID(), subText()
    local data = FD.Zone(map)
    local e = map and self.db.learn[map]
    local zrec, srec = e and e.zone, e and sub ~= "" and e.sub[sub]
    local full, learned = FD.Threshold(data and data.full, srec and srec.casts >= 10 and srec or zrec)
    local sk = self:Skill()
    local chance = sk and full and FD.CatchChance(sk.eff, full)
    local obs, n = FD.Observed(srec and srec.casts >= 10 and srec or zrec)
    return { map = map, zone = zoneText(), sub = sub, data = data, full = full, learned = learned, min = full and FD.Min(full),
        chance = chance, observed = obs, casts = n, skill = sk }
end

----------------------------------------------------------------------
-- Session
----------------------------------------------------------------------
local SESSION_GAP = 600 -- a pause longer than this starts a new session

function M:Session(create)
    local s, now = self.cdb.session, time and time() or 0
    if s and s.last and now - s.last > SESSION_GAP then self:EndSession(); s = nil end
    if not s and create then
        s = FD.NewSession(now)
        local sk = self:Skill()
        s.skillStart, s.skillNow, s.sinceUp = sk and sk.rank, sk and sk.rank, 0
        self.cdb.session = s
    end
    return s
end

function M:EndSession()
    local s = self.cdb.session
    self.cdb.session = nil
    if not (s and s.casts > 0) then return end
    local list = self.cdb.sessions
    table.insert(list, 1, { start = s.start, active = s.active, casts = s.casts, catches = s.catches, escapes = s.escapes,
        value = s.value, points = (s.skillNow or 0) - (s.skillStart or 0), zone = s.zone, map = s.map })
    while #list > 20 do table.remove(list) end
    FD.JournalSession(self.db.journal, { active = s.active, catches = s.catches, casts = s.casts, value = s.value,
        points = (s.skillNow or 0) - (s.skillStart or 0), map = s.map, t = s.start })
    self:CheckGoals()
    if self.db.sessionToast and s.catches > 0 and CW.Toast then
        local pts = (s.skillNow or 0) - (s.skillStart or 0)
        CW.Toast.Show({ key = "fishing:session", title = L["Fishing session"], duration = 10,
            text = format(L["%d catches in %s, %d skill point(s), worth about %s."], s.catches, FD.Clock(s.active), pts, M.Money(s.value)) })
    end
end

--- Money with the game's coin icons, short: gold and silver, or silver and copper under a gold.
local function coin(n, tex) return format("%d|TInterface\\MoneyFrame\\%s:12:12:2:0|t", n, tex) end
function M.Money(c)
    c = floor((c or 0) + 0.5)
    local g, sv, cp = floor(c / 10000), floor(c % 10000 / 100), c % 100
    if g > 0 then return coin(g, "UI-GoldIcon") .. " " .. coin(sv, "UI-SilverIcon") end
    if sv > 0 then return coin(sv, "UI-SilverIcon") .. " " .. coin(cp, "UI-CopperIcon") end
    return coin(cp, "UI-CopperIcon")
end

local function itemValue(id)
    local SL = CW.ShoppingList
    local v = SL and SL.GetSaleValue and SL.GetSaleValue(id)
    return v or 0
end

----------------------------------------------------------------------
-- Temporary CVars: the value before the first change is kept in the character's saved variables, so a crash or a
-- disconnect while fishing is undone at the next login.
----------------------------------------------------------------------
function M:TempCVar(name, value)
    if not (GetCVar and SetCVar) then return end
    local ok, cur = pcall(GetCVar, name)
    if not ok or cur == nil then return end -- unknown on this client
    self.cdb.cvars = self.cdb.cvars or {}
    if self.cdb.cvars[name] == nil then self.cdb.cvars[name] = cur end
    if tostring(cur) ~= tostring(value) then pcall(SetCVar, name, tostring(value)) end
end

--- Put back the CVars of `names` (a set; nil = all of them).
function M:RestoreCVars(names)
    local saved = self.cdb.cvars
    if not saved then return end
    for name, v in pairs(saved) do
        if not names or names[name] then
            pcall(SetCVar, name, v)
            saved[name] = nil
        end
    end
    if next(saved) == nil then self.cdb.cvars = nil end
end

--- Sound while fishing: every CVar is saved before it changes and put back by RestoreSound (and at the next login).
M.SOUND_CVARS = { Sound_EnableAllSound = true, Sound_EnableSFX = true, Sound_MasterVolume = true, Sound_SFXVolume = true,
    Sound_MusicVolume = true, Sound_AmbienceVolume = true, Sound_DialogVolume = true, Sound_EnableErrorSpeech = true,
    Sound_EnableSoundWhenGameIsInBG = true }

--- Pure: the CVar values for the options `db` ({ [cvar] = value }); nil when the option is off.
function M.SoundPlan(db)
    if not db.sound then return nil end
    local t = {
        Sound_SFXVolume = (db.sfx or 100) / 100,
        Sound_MusicVolume = (db.music or 0) / 100,
        Sound_AmbienceVolume = (db.ambience or 0) / 100,
        Sound_DialogVolume = (db.dialog or 0) / 100,
    }
    if db.unmute then t.Sound_EnableAllSound, t.Sound_EnableSFX = 1, 1 end
    if db.masterOn then t.Sound_MasterVolume = (db.master or 80) / 100 end
    if db.errorSpeech then t.Sound_EnableErrorSpeech = 0 end
    if db.bgSound then t.Sound_EnableSoundWhenGameIsInBG = 1 end
    return t
end

function M:ApplySound()
    local plan = M.SoundPlan(self.db)
    if not plan then return end
    for name, v in pairs(plan) do self:TempCVar(name, v) end
    self.soundOn = true
end

function M:RestoreSound()
    self:RestoreCVars(M.SOUND_CVARS)
    self.soundOn = nil
end

M.INTERACT_CVARS = { SoftTargetInteract = true, SoftTargetInteractArc = true, SoftTargetInteractRange = true, autoLootDefault = true }

--- Fishing is "going on" from a cast until `idle` seconds without one.
function M:IsActive()
    return self.fishing or (self.castAt ~= nil and GetTime() - self.castAt < (self.db.idle or 45))
end

--- Fishing stopped (idle, combat, mount): the bobber settings come back, fishing mode ends, the weapons come back.
function M:Rest(why)
    self.wasActive = false
    self:RestoreCVars(M.INTERACT_CVARS)
    self:RestoreSound()
    if CW.FishingMode and CW.FishingMode.active then CW.FishingMode:Leave(why) end
    self:RestoreGear(why)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
local RARE = { rare = true, chest = true, quest = true }

function M:OnInit()
    self.db.learn = self.db.learn or {}
    self.db.schools = self.db.schools or {}
    self.db.collection = self.db.collection or {}
    self.cdb.sessions = self.cdb.sessions or {}
    if not self.db.journal then self.db.journal = FD.JournalBackfill(FD.NewJournal(), self.db.learn) end
end

function M:Journal() return self.db.journal end

--- Milestones reached since last time: kept with their date, and each one announced (a toast and a sound).
--- The first check after the journal exists marks the old ones silently.
function M:CheckGoals()
    local j = self.db.journal
    if not j then return end
    local sk = self:Skill()
    local quiet = not j.goalsReady -- the first check (at login, skill known) marks what was already done, without toasts
    local new = FD.UpdateGoals(j, sk and sk.rank, time and time() or 0)
    if sk then j.goalsReady = true end
    if quiet or not self.db.goalToast then return end
    local JN = CW.FishingJournal
    for _, m in ipairs(new) do
        if CW.Toast and JN then
            CW.Toast.Show({ key = "fishing:goal:" .. m.id, title = L["Milestone reached"], text = JN.GoalTitle(m.g), icon = JN.GoalIcon(m.g), duration = 8 })
        end
    end
    if #new > 0 and PlaySound then PlaySound((SOUNDKIT and SOUNDKIT.UI_EPICLOOT_TOAST) or 31578) end
    if #new > 0 and JN then JN.Refresh() end
end

function M:OnEnable()
    self.skillCache = nil
    self:RestoreCVars() -- left over by a crash or a disconnect while fishing
    if CW.FishingView then CW.FishingView:Build(self) end
end

function M:OnDisable()
    self:Rest("off")
    self:RestoreCVars()
    if CW.FishingView then CW.FishingView:HideAll() end
end

function M:OnOption(key)
    if CW.FishingMode then CW.FishingMode.SoundOption(key) end
    if CW.FishingView then CW.FishingView:Apply() end
end

--- Skill points of the session: the rank read now against the session's last known rank (never against the cache,
--- which other events clear right before a skill-up). Called on skill events and every second.
function M:SyncSkill()
    local s = self.cdb.session
    if not s then return end
    self.skillCache = nil
    local sk = self:Skill()
    if not sk then return end
    if not s.skillStart then s.skillStart, s.skillNow = sk.rank, sk.rank; return end
    local now = s.skillNow or s.skillStart
    if sk.rank > now then
        for _ = 1, sk.rank - now do FD.RecordSkillUp(s, s.sinceUp or 0); s.sinceUp = 0 end
        s.skillNow = sk.rank
        if self.db.skillFx ~= false and CW.FishingView then CW.FishingView:SkillUp(now, sk.rank, sk.max) end
        self:CheckGoals()
    elseif sk.rank < s.skillStart then
        s.skillStart, s.skillNow = sk.rank, sk.rank -- another character's data or an unlearned skill: start again from here
    end
end

M:On("SKILL_LINES_CHANGED", function(self) self:SyncSkill() end)
M:On("CHAT_MSG_SKILL", function(self)
    self:SyncSkill()
    if C_Timer then C_Timer.After(0.3, function() M:SyncSkill() end) end -- the rank may be read before the game updates it
end)
M:On("UNIT_INVENTORY_CHANGED", function(self, _, unit) if unit == "player" then self.skillCache = nil end end)
----------------------------------------------------------------------
-- Weapons: the ones held before the pole (equipped by the fishing key or by hand) come back when you leave fishing
-- mode or stop fishing. In a fight they cannot always be swapped: then they come back as the fight ends.
----------------------------------------------------------------------
local function weaponLinks()
    local g = {}
    for _, slot in ipairs({ 16, 17 }) do
        local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
        if link then g[slot] = link end
    end
    return g
end

--- Remember the weapons in hand while they are not a pole; a pole taken up by hand then saves them.
function M:TrackWeapons()
    local _, isPole = M.Pole()
    if not isPole then
        local w = weaponLinks()
        if w[16] then self.lastWeapons = w end
    elseif not self.cdb.gear and self.lastWeapons and self.lastWeapons[16] then
        self.cdb.gear = self.lastWeapons
    end
end

--- Called just before the fishing key equips the pole.
function M:SaveGear()
    if self.cdb.gear then return end
    local _, isPole = M.Pole()
    if not isPole then self.cdb.gear = weaponLinks() end
end

--- Pure: what to do with the saved weapons `g`: "clear" (nothing or not wanted), "keep" (the pole is no longer in hand:
--- you changed weapons yourself), "wait" (a fight: after it), "equip".
function M.GearAction(g, wanted, isPole, combat)
    if not g or not g[16] or not wanted then return "clear" end
    if not isPole then return "keep" end
    if combat then return "wait" end
    return "equip"
end

function M:RestoreGear(why)
    local g = self.cdb.gear
    local _, isPole = M.Pole()
    local act = M.GearAction(g, self.db.restoreGear, isPole, InCombatLockdown and InCombatLockdown())
    if act == "clear" or act == "keep" then self.cdb.gear, self.gearPending = nil, nil; return end
    if act == "wait" then self.gearPending = true; return end
    local now = GetTime()
    if self.gearTry and now - self.gearTry < 1 then return end -- leaving the mode and resting call this together
    self.gearTry = now
    self.gearPending = true -- until the weapons are really in hand (checked below and at the end of a fight)
    for _, slot in ipairs({ 16, 17 }) do
        if g[slot] then M.Equip(g[slot], slot) end
    end
    if C_Timer then
        C_Timer.After(1, function()
            local _, still = M.Pole()
            if not still then M.gearPending, M.cdb.gear = nil, nil end -- done; otherwise the end of the fight retries
        end)
    end
end

M:On("PLAYER_EQUIPMENT_CHANGED", function(self)
    self.skillCache = nil
    self:TrackWeapons()
end)
M:On("PLAYER_REGEN_ENABLED", function(self)
    if self.gearPending and not self.fishing then self:RestoreGear("combat ended") end
end)

M:On("UNIT_SPELLCAST_CHANNEL_START", function(self, _, unit, _, spellID)
    if unit ~= "player" or not M.IsFishingSpell(spellID) then return end
    self.skillCache = nil
    self.fishing, self.castAt, self.outcome, self.wasActive = true, GetTime(), nil, true
    self.waitChat = nil
    if CW.FishingView and CW.FishingView.panel then CW.FishingView:SyncCastBar(self) end
    if self.db.softInteract then
        self:TempCVar("SoftTargetInteract", 3)
        self:TempCVar("SoftTargetInteractArc", 2)
        self:TempCVar("SoftTargetInteractRange", 30)
    end
    if self.db.autoLoot then self:TempCVar("autoLootDefault", 1) end
    if self.db.soundWhen ~= "mode" and not self.soundOn then self:ApplySound() end
    local s = self:Session(true)
    s.casts = s.casts + 1
    s.sinceUp = (s.sinceUp or 0) + 1
    s.last = time and time() or 0
    s.zone, s.map = zoneText(), M.MapID()
    FD.JournalCast(self.db.journal)
end)

M:On("ADDON_LOADED", function() if CW.FishingView then CW.FishingView:HookMap() end end)
M:On("PLAYER_ENTERING_WORLD", function(self)
    if CW.FishingView then CW.FishingView:HookMap() end
    self:TrackWeapons()
    self:CheckGoals()
end)
M:On("PLAYER_REGEN_DISABLED", function(self) if self.wasActive then self:Rest("combat") end end)
M:On("PLAYER_MOUNT_DISPLAY_CHANGED", function(self) if self.wasActive and IsMounted and IsMounted() then self:Rest("mount") end end)

M:On("UNIT_SPELLCAST_CHANNEL_STOP", function(self, _, unit, _, spellID)
    if unit ~= "player" or not self.fishing then return end
    self.fishing, self.stopAt = false, GetTime()
    if CW.FishingView and CW.FishingView.panel then CW.FishingView:SyncCastBar(self) end
end)

--- The cast's outcome, once: "catch" or "escape". Effective skill and place are read now.
function M:Outcome(kind, items)
    if self.outcome then return end
    self.outcome = kind
    local map, sub = M.MapID(), subText()
    local zrec, srec = self:Records(map, sub)
    local sk = self:Skill()
    local eff = sk and sk.eff
    local s = self:Session(true)
    s.last = time and time() or 0
    if kind == "escape" then
        if zrec then FD.RecordEscape(zrec, eff) end
        if srec then FD.RecordEscape(srec, eff) end
        s.escapes = s.escapes + 1
        FD.JournalEscape(self.db.journal)
        return
    end
    if zrec then FD.RecordCatch(zrec, items, eff) end
    if srec then FD.RecordCatch(srec, items, eff) end
    s.catches = s.catches + 1
    for _, it in ipairs(items) do
        local id, n = it[1], it[2] or 1
        s.items[id] = (s.items[id] or 0) + n
        s.value = s.value + itemValue(id) * n
        local first = not self.db.collection[id]
        self.db.collection[id] = true
        local kind2 = FD.ITEMS[id]
        if self.db.rareAlert and (RARE[kind2] or first) and CW.FishingView then CW.FishingView:Alert(id, first) end
        self.db.journal.totals.value = self.db.journal.totals.value + itemValue(id) * n
    end
    FD.JournalCatch(self.db.journal, items, s.last, map, s.items)
    if self.db.catchNote and CW.FishingView then CW.FishingView:CatchNote(items) end
    self:CheckGoals()
    if CW.FishingJournal then CW.FishingJournal.Refresh() end
end

local function itemIDOf(link)
    return link and tonumber(link:match("item:(%d+)"))
end

local function objectIDOf(guid)
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind == "GameObject" then return tonumber(id) end
end

--- Fishing loot is read from three places, the first that sees items wins (one catch per cast):
--- LOOT_READY (before auto-loot and fast-loot empty the slots), LOOT_OPENED, and as a last resort the "You receive
--- loot" chat lines that follow the bobber (when both found the slots already empty). `M.lastLoot` keeps what was
--- seen, for /tw fish probe.
local CATCH_WINDOW = 6 -- seconds after the line ends where loot still counts as the catch

function M:InCatchWindow()
    if self.outcome then return false end
    if self.fishing then return true end
    local t = self.stopAt and GetTime() - self.stopAt
    return self.castAt ~= nil and t ~= nil and t < CATCH_WINDOW
end

function M:ReadLootSlots()
    local items, school = {}, nil
    for slot = 1, (GetNumLootItems and GetNumLootItems() or 0) do
        local id = itemIDOf(GetLootSlotLink and GetLootSlotLink(slot))
        if id then
            local _, _, qty = GetLootSlotInfo(slot)
            items[#items + 1] = { id, tonumber(qty) or 1 }
        end
        if GetLootSourceInfo and not school then
            local ok, guid = pcall(GetLootSourceInfo, slot)
            local obj = ok and objectIDOf(guid)
            if obj and FD.SCHOOLS[obj] then school = obj end
        end
    end
    return items, school
end

local function onLoot(self, event)
    local fishingLoot = IsFishingLoot and IsFishingLoot()
    local window = self:InCatchWindow()
    if self.outcome or not (fishingLoot or window) then
        self.lastLoot = { event = event, fishing = fishingLoot, window = window, skipped = true, t = GetTime() }
        return
    end
    local items, school = self:ReadLootSlots()
    self.lastLoot = { event = event, fishing = fishingLoot, window = window, n = #items, t = GetTime() }
    if #items == 0 then self.waitChat = true; return end -- slots already taken: the chat lines will tell
    self.waitChat = nil
    self:Outcome("catch", items)
    if school then self:RememberSchool(school) end
end
M:On("LOOT_READY", function(self) onLoot(self, "LOOT_READY") end)
M:On("LOOT_OPENED", function(self) onLoot(self, "LOOT_OPENED") end)

-- chat fallback: the lines of one catch arrive together; they are gathered for a moment, then counted once
local chatBuf
M:On("CHAT_MSG_LOOT", function(self, _, msg)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then return end
    if not (self.waitChat or (self:InCatchWindow() and not self.fishing)) then return end
    local link, count = CW.Loot and CW.Loot.ParseItem(msg)
    local id = itemIDOf(link)
    if not id then return end
    if chatBuf then chatBuf[#chatBuf + 1] = { id, count or 1 }; return end
    chatBuf = { { id, count or 1 } }
    C_Timer.After(0.5, function()
        local items = chatBuf
        chatBuf = nil
        M.waitChat = nil
        if items and #items > 0 and not M.outcome then
            M.lastLoot = { event = "CHAT_MSG_LOOT", n = #items, t = GetTime() }
            M:Outcome("catch", items)
        end
    end)
end)

-- "Your fish got away!" / "No fish are hooked." (globals of the client's language; missing ones are skipped)
local function isEscape(msg)
    return msg ~= nil and (msg == _G.ERR_FISH_ESCAPED or msg == _G.FISH_ESCAPED)
end
local function isNotHooked(msg) return msg ~= nil and (msg == _G.ERR_FISH_NOT_HOOKED or msg == _G.FISH_NOT_HOOKED) end
M:On("UI_ERROR_MESSAGE", function(self, _, _, msg)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then return end
    if isEscape(msg) then self:Outcome("escape")
    elseif isNotHooked(msg) then
        local s = self:Session(false)
        if s then s.missed = (s.missed or 0) + 1 end
        self.outcome = "missed"
    end
end)

----------------------------------------------------------------------
-- Schools: where loot came from a school, the spot is kept (per zone, at most 40, near spots merged)
----------------------------------------------------------------------
function M:RememberSchool(obj)
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local pos = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    if not pos then return end
    local x, y
    if pos.GetXY then x, y = pos:GetXY() else x, y = pos.x, pos.y end
    if not (x and y) then return end
    M.AddSchool(self.db.schools, map, obj, x, y, time and time() or 0)
    if CW.FishingView then CW.FishingView:RefreshMap() end
end

--- Pure: add a school spot (x, y in 0-1) to `store[map]`, merging spots closer than 2 % of the map. Returns the list.
function M.AddSchool(store, map, obj, x, y, t)
    local list = store[map]
    if not list then list = {}; store[map] = list end
    for _, p in ipairs(list) do
        if math.abs(p[1] - x) < 0.02 and math.abs(p[2] - y) < 0.02 then p[4] = (p[4] or 1) + 1; p[5] = t; return list end
    end
    list[#list + 1] = { floor(x * 1000) / 1000, floor(y * 1000) / 1000, obj, 1, t }
    while #list > 40 do table.remove(list, 1) end
    return list
end

----------------------------------------------------------------------
-- Snapshot for the views (built on demand, about twice a second while shown)
----------------------------------------------------------------------
--- The fish to list: catches seen here first (most caught first), then the zone's typical ones. Each entry:
--- { id, kind, share (observed 0-1 or nil), session (count), window ("peak"/"low"/"none"/nil), wait (minutes), new }.
function M:FishList(st, limit)
    local map, sub = st.map, st.sub
    local e = map and self.db.learn[map]
    local rec = e and (sub ~= "" and e.sub[sub] and e.sub[sub].catches >= 5 and e.sub[sub] or e.zone)
    local h, m, month = self:Clock()
    local ses = self.cdb.session
    local seen, out = {}, {}
    local function add(id)
        if seen[id] then return end
        seen[id] = true
        local w = FD.Window(id, h, month)
        out[#out + 1] = { id = id, kind = FD.ITEMS[id] or "other", share = FD.ItemShare(rec, id), session = ses and ses.items[id] or 0,
            window = w, wait = w == "none" and FD.MinutesUntil(id, h, m) or nil, new = not self.db.collection[id] }
    end
    if rec then
        local ids = {}
        for id in pairs(rec.items) do ids[#ids + 1] = id end
        table.sort(ids, function(a, b) return (rec.items[a] or 0) > (rec.items[b] or 0) or ((rec.items[a] or 0) == (rec.items[b] or 0) and a < b) end)
        for _, id in ipairs(ids) do add(id) end
    end
    for _, id in ipairs(st.data and st.data.fish or {}) do add(id) end
    -- out of season / hour last, chests after fish, then cut
    local rank = { fish = 1, quest = 2, rare = 3, clam = 4, chest = 5, other = 6 }
    for i, f in ipairs(out) do f.order = i end
    table.sort(out, function(a, b)
        local na, nb = a.window == "none", b.window == "none"
        if na ~= nb then return nb end
        if (a.share ~= nil) ~= (b.share ~= nil) then return a.share ~= nil end
        if a.share and b.share and a.share ~= b.share then return a.share > b.share end
        local ra, rb = rank[a.kind] or 6, rank[b.kind] or 6
        if ra ~= rb then return ra < rb end
        return a.order < b.order
    end)
    while #out > (limit or 8) do table.remove(out) end
    return out
end

--- Cooking recipes that use `item` ({ id = recipe spell id, low = skill }), easiest first, or nil.
local cookIndex
function M.CookingUses(item)
    if not cookIndex then
        cookIndex = {}
        for rid, r in pairs(CW.RecipeData and CW.RecipeData[185] or {}) do
            for _, re in ipairs(r.r or {}) do
                local t = cookIndex[re[1]]
                if not t then t = {}; cookIndex[re[1]] = t end
                t[#t + 1] = { id = rid, low = r.low or 0 }
            end
        end
        for _, t in pairs(cookIndex) do table.sort(t, function(a, b) return a.low < b.low or (a.low == b.low and a.id < b.id) end) end
    end
    return cookIndex[item]
end
M.RecipeName = spellName

--- Localized name of a zone map, or nil.
function M.MapName(map)
    local info = map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
    return info and info.name
end

--- Collection progress of a zone: caught / listed typical fish.
function M:Collection(data)
    local have, total = 0, 0
    for _, id in ipairs(data and data.fish or {}) do
        local k = FD.ITEMS[id]
        if k == "fish" or k == "rare" or k == "quest" then
            total = total + 1
            if self.db.collection[id] then have = have + 1 end
        end
    end
    return have, total
end

--- Lure watch in fishing mode: a warning 30 s before the end and when it is gone (once each).
function M:WatchLure()
    local FM = CW.FishingMode
    local left = M.LureLeft()
    if FM and FM.active and self.db.lureAlert and CW.FishingView and self:LureUseful() then
        if left and left <= 30 and not self.lureWarned and (self.lurePrev or 0) > 30 then
            self.lureWarned = true
            CW.FishingView:LureAlert(false)
        elseif not left and (self.lurePrev or 0) > 0 then
            CW.FishingView:LureAlert(true)
        end
    end
    if left and left > 60 then self.lureWarned = nil end
    self.lurePrev = left or 0
end

--- Seconds of active fishing are counted once a second (a pause over a minute does not count).
M:Every(1, function(self)
    if self.wasActive and not self:IsActive() then self:Rest("idle") end
    self:WatchLure()
    if self.wasActive then self:SyncSkill() end
    local s = self.cdb.session
    if not s then return end
    local now = time and time() or 0
    if self.fishing or (s.last and now - s.last < 60) then
        s.active = s.active + 1
        self.db.journal.totals.active = self.db.journal.totals.active + 1
    end
    if s.last and now - s.last > SESSION_GAP then self:EndSession() end
end)

----------------------------------------------------------------------
-- Visibility condition and command
----------------------------------------------------------------------
if CW.Visibility and CW.Visibility.RegisterCondition then
    CW.Visibility.RegisterCondition("fishing", { title = L["Fishing"], group = "move", test = function()
        return M.enabled and (M.fishing or (CW.FishingMode and CW.FishingMode.active)) and true or false
    end })
end

--- /tw fish [on|off|reset|journal|probe]
CW.Modules.RegisterCommand(M, "fish", function(self, arg, _, say)
    local FM = CW.FishingMode
    if arg == "on" or arg == "off" then
        if FM and FM.enabled then
            if arg == "on" then FM:Enter("manual") else FM:Leave("manual") end
        else
            say(L["Fishing mode is off in the settings."])
        end
    elseif arg == "reset" then
        self:EndSession()
        say(L["Fishing session reset."])
    elseif arg == "probe" then
        self:Probe(say)
    elseif arg == "journal" then
        if CW.FishingJournal then CW.FishingJournal:Toggle() end
    else
        local st = self:ZoneState()
        local sk = st.skill
        say(format(L["Fishing %s (+%d) - zone %s: %s"], sk and sk.rank or "-", sk and sk.mod or 0, st.full or "?",
            st.chance and format("%d%%", floor(st.chance * 100 + 0.5)) or "?"))
        local s = self.cdb.session
        if s then say(format(L["Session: %d casts, %d catches, %d got away, %s."], s.casts, s.catches, s.escapes, FD.Clock(s.active))) end
    end
end)

--- In-game check of everything this module relies on (APIs, CVars, messages, item ids): one line each.
function M:Probe(say)
    local function has(path)
        local v = _G
        for part in path:gmatch("[^%.]+") do v = type(v) == "table" and v[part] or nil end
        return v ~= nil
    end
    for _, api in ipairs({ "GetProfessionInfo", "GetInventoryItemID", "GetWeaponEnchantInfo", "IsFishingLoot", "GetLootSourceInfo",
        "SetOverrideBinding", "SetOverrideBindingClick", "ClearOverrideBindings", "GetBindingKey", "C_Item.EquipItemByName",
        "C_Item.GetItemInfoInstant", "C_TooltipInfo.GetBagItem", "C_Map.GetPlayerMapPosition", "GetGameTime", "ERR_FISH_ESCAPED", "ERR_FISH_NOT_HOOKED" }) do
        say(format("%s: %s", api, has(api) and "ok" or "MISSING"))
    end
    for _, cv in ipairs({ "SoftTargetInteract", "SoftTargetInteractArc", "SoftTargetInteractRange", "autoLootDefault",
        "Sound_EnableAllSound", "Sound_EnableSFX", "Sound_MasterVolume", "Sound_SFXVolume", "Sound_MusicVolume", "Sound_AmbienceVolume", "Sound_DialogVolume", "Sound_EnableErrorSpeech", "Sound_EnableSoundWhenGameIsInBG" }) do
        local ok, v = pcall(GetCVar, cv)
        say(format("CVar %s = %s", cv, ok and tostring(v) or "?"))
    end
    say(format("spell: %s, skill: %s", tostring(M.SpellName() or "?"), self:Skill() and format("%d+%d/%d", self.skillCache.rank, self.skillCache.mod, self.skillCache.max) or "none"))
    local st = self:ZoneState()
    say(format("map %s (%s / %s), zone data: %s", tostring(st.map), st.zone, st.sub, st.full and tostring(st.full) or "none"))
    local mh, isPole = M.Pole()
    local bp = M.BestOf(M.BagPoles())
    say(format("main hand: %s (pole %s), best pole in bags: %s (+%s), weapons saved: %s, waiting for the fight to end: %s",
        tostring(mh), tostring(isPole), bp and tostring(bp.id) or "none", bp and tostring(bp.bonus) or "-",
        self.cdb.gear and tostring(self.cdb.gear[16]) or "no", tostring(self.gearPending or false)))
    local ll = self.lastLoot
    say(ll and format("last loot: %s, fishing loot %s, catch window %s, items %s%s, %.0f s ago", ll.event, tostring(ll.fishing),
        tostring(ll.window), tostring(ll.n or 0), ll.skipped and " (skipped)" or "", GetTime() - ll.t) or "last loot: none seen")
    local P = CW.FishingButton
    if P then say(format("fishing key: %s (part %s)", P.BoundKey() or "none", tostring(P.enabled))) end
    local missing = {}
    for id in pairs(FD.ITEMS) do
        local name = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)
        if not name then missing[#missing + 1] = id end
    end
    table.sort(missing)
    say(format("items not cached yet (run again in a few seconds): %s", #missing > 0 and table.concat(missing, " ") or "none"))
end
