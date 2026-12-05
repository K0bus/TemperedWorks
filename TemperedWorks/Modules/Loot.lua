local ADDON_NAME, CW = ...
local L = CW.L

-- Loot: fast auto-loot + replacement loot window (LootFrame.lua), a feed of everything gained (LootFeed.lua), a gold-per-minute
-- panel (LootProfit.lua) and a clean group-roll window with dice (LootRoll.lua). This file owns the module, the message
-- parsing (pure, locale-independent: built from the client's own GlobalStrings) and the event fan-out.
local format = string.format

local Loot = { listeners = {}, entryListeners = {} }
CW.Loot = Loot

----------------------------------------------------------------------
-- Pure helpers
----------------------------------------------------------------------
local cache = {}
--- Turn a GlobalString format ("You receive loot: %s.", "%2$s won: %1$s") into a Lua pattern; returns pattern, order.
local function compile(fmt)
    local c = cache[fmt]
    if c then return c end
    local order, n = {}, 0
    local pat = fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
    pat = pat:gsub("%%(%d*)%%?%$?([sd])", function(pos, t)
        n = n + 1; order[n] = tonumber(pos) or n
        return t == "s" and "(.-)" or "(%-?%d+)"
    end)
    c = { pat = "^" .. pat .. "$", order = order, n = n }
    cache[fmt] = c
    return c
end

--- Captures of `msg` against a GlobalString format, in the format's own argument order; nil when it does not match.
function Loot.Match(fmt, msg)
    if type(fmt) ~= "string" or type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then return nil end
    local c = compile(fmt)
    if c.n == 0 then return nil end
    local caps = { msg:match(c.pat) }
    if caps[1] == nil then return nil end
    local out = {}
    for i, p in ipairs(c.order) do out[p] = caps[i] end
    return unpack(out, 1, c.n)
end

local function firstMatch(list, msg)
    for _, e in ipairs(list) do
        local r = { Loot.Match(_G[e[1]], msg) }
        if r[1] ~= nil then return e, r end
    end
end

local ITEM_FORMATS = {
    { "LOOT_ITEM_SELF_MULTIPLE", true }, { "LOOT_ITEM_PUSHED_SELF_MULTIPLE", true }, { "LOOT_ITEM_CREATED_SELF_MULTIPLE", true },
    { "LOOT_ITEM_SELF" }, { "LOOT_ITEM_PUSHED_SELF" }, { "LOOT_ITEM_CREATED_SELF" },
}

--- Pure: link and count from one of my own loot chat lines; nil otherwise.
function Loot.ParseItem(msg)
    local e, r = firstMatch(ITEM_FORMATS, msg)
    if not e then return nil end
    return r[1], e[2] and tonumber(r[2]) or 1
end

--- Pure: copper from a money message ("1 Gold, 20 Silver, 3 Copper"), using the client's own coin words.
function Loot.ParseMoney(msg)
    if type(msg) ~= "string" then return nil end
    local total, found = 0, false
    for _, p in ipairs({ { GOLD_AMOUNT, 10000 }, { SILVER_AMOUNT, 100 }, { COPPER_AMOUNT, 1 } }) do
        local n = Loot.Match(p[1], msg)
        if not n and type(p[1]) == "string" then -- the amount sits inside a longer sentence: search instead of anchoring
            local pat = compile(p[1]).pat:gsub("^%^", ""):gsub("%$$", "")
            n = msg:match(pat)
        end
        if n then total = total + tonumber(n) * p[2]; found = true end
    end
    return found and total or nil
end

function Loot.ItemID(link) return link and tonumber(link:match("item:(%d+)")) end

----------------------------------------------------------------------
-- Prices (ShoppingList loads after the modules: look it up when needed)
----------------------------------------------------------------------
local function getItemInfo(link)
    local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not f then return end
    return f(link)
end

--- { id, link, count, quality, icon, name, value (net sale, per item), vendor (per item) }; fields missing when unknown.
function Loot.ItemInfo(link, count)
    local id = Loot.ItemID(link)
    local name, _, quality, _, _, _, _, _, _, icon = getItemInfo(link)
    local e = { id = id, link = link, count = count or 1, name = name, quality = quality or 1, icon = icon }
    if not icon and C_Item and C_Item.GetItemInfoInstant and id then e.icon = select(5, C_Item.GetItemInfoInstant(id)) end
    local SL = CW.ShoppingList
    if SL and id then
        e.value = SL.GetSaleValue(id)
        e.vendor = SL.GetVendorSellPrice(id)
    end
    return e
end

function Loot.Money(copper)
    local MP = CW.MaterialsPanel
    if MP and MP.Money then return MP.Money(copper) end
    return GetCoinTextureString and GetCoinTextureString(math.floor(copper + 0.5)) or tostring(copper)
end

----------------------------------------------------------------------
-- Entry bus: feed and profit receive {kind = item|money|rep|xp|skill, ...}
----------------------------------------------------------------------
function Loot.OnEntry(fn) Loot.entryListeners[#Loot.entryListeners + 1] = fn end
function Loot.Push(entry)
    entry.t = GetTime()
    for _, fn in ipairs(Loot.entryListeners) do
        local ok, err = pcall(fn, entry)
        if not ok then geterrorhandler()(err) end
    end
end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local M = CW.Modules.Register("Loot", {
    category = "items",
    subpages = {
        { title = L["Loot feed"], icon = "list", groups = { L["Loot feed"] }, desc = L["The list of what you pick up, and which gains it shows."] },
        { title = L["Group rolls"], icon = "list", groups = { L["Group rolls"] }, desc = L["The roll window for group loot: style, dice, comparison and announcements."] },
    },
    title = L["Loot"],
    desc = L["Fast auto-loot and a cleaner loot window, a feed of what you gain, a gold-per-minute panel and a clean group-roll window with dice."],
    icon = "coin_gold",
    default = false,
    defaults = {
        fastLoot = true, customFrame = true,
        feed = true, showItems = true, showMoney = true, showRep = true, showXP = true, showSkill = true,
        minQuality = 0, feedDuration = 8, feedLines = 8, feedUp = true,
        profit = true,
        roll = true, hideBlizzardRoll = true, animations = true, rollHold = 8, rollStyle = "modern", rollScale = 100, rollGap = 6, rollButton = false, rollAnnounce = false, rollAutoConfirm = false, rollCompare = true, rollAdvice = true,
    },
    options = {
        { key = "fastLoot", basic = true, group = L["Loot window"], type = "check", label = L["Fast loot"], hint = L["Takes everything at once without showing the loot window. Hold the auto-loot key to see the window instead."] },
        { key = "customFrame", basic = true, group = L["Loot window"], type = "check", label = L["Clean loot window"], hint = L["Replaces the game's loot window by a compact one with the value of each item."] },
        { key = "feed", basic = true, group = L["Loot feed"], type = "check", label = L["Show the loot feed"], hint = L["A list of everything you gain, in a movable widget."] },
        { key = "showItems", group = L["Loot feed"], type = "check", label = L["Items"], hint = L["Show the items you loot."] },
        { key = "showMoney", group = L["Loot feed"], type = "check", label = L["Gold"], hint = L["Show the money you loot."] },
        { key = "showRep", group = L["Loot feed"], type = "check", label = L["Reputation"], hint = L["Show reputation gains."] },
        { key = "showXP", group = L["Loot feed"], type = "check", label = L["Experience"], hint = L["Show experience gained."] },
        { key = "showSkill", group = L["Loot feed"], type = "check", label = L["Profession skill"], hint = L["Show profession skill-ups."] },
        { key = "minQuality", basic = true, group = L["Loot feed"], type = "number", min = 0, max = 5, step = 1, label = L["Minimum item quality"], hint = L["0 = poor (grey) and above, 2 = uncommon (green), 4 = epic."] },
        { key = "feedDuration", group = L["Loot feed"], type = "number", min = 3, max = 30, step = 1, label = L["Line duration (seconds)"], hint = L["How long a line stays on screen."] },
        { key = "feedLines", group = L["Loot feed"], type = "number", min = 3, max = 14, step = 1, label = L["Maximum lines"], hint = L["Older lines are removed beyond this."] },
        { key = "feedUp", group = L["Loot feed"], type = "check", label = L["New lines on top"], hint = L["Otherwise new lines are added at the bottom."] },
        { key = "profit", basic = true, group = L["Profit"], type = "check", label = L["Show the profit panel"], hint = L["Gold per minute from money looted, and the value of the items at auction and at the vendor. Reset it with /tw lootreset."] },
        { key = "roll", basic = true, group = L["Group rolls"], type = "check", label = L["Clean roll window"], hint = L["Need / Greed / Disenchant / Pass with who rolled what, a dice animation and the winner."] },
        { key = "hideBlizzardRoll", group = L["Group rolls"], type = "check", label = L["Hide the game's roll windows"], hint = L["Stops the game's own roll windows from showing at the same time."] },
        { key = "animations", group = L["Group rolls"], type = "check", label = L["Dice animation"], hint = L["Your die rolls before showing your result."] },
        { key = "rollStyle", group = L["Group rolls"], type = "choice", choices = { { "modern", L["Modern"] }, { "minimal", L["Minimal"] } }, label = L["Roll window style"], hint = L["Modern: a dark card. Minimal: a nearly transparent card that lets the game show through."] },
        { key = "rollScale", group = L["Group rolls"], type = "number", min = 60, max = 150, step = 5, label = L["Roll window scale (%)"], hint = L["Size of the roll cards."] },
        { key = "rollGap", group = L["Group rolls"], type = "number", min = 0, max = 30, step = 1, label = L["Space between cards"], hint = L["Pixels between two roll cards when several rolls are open."] },
        { key = "rollCompare", group = L["Group rolls"], type = "check", label = L["Compare with equipped gear"], hint = L["Hovering the item of a roll also shows the pieces you wear in the same slot."] },
        { key = "rollAdvice", group = L["Group rolls"], type = "check", label = L["Advise Need or Greed"], hint = L["With Pawn, shows the gain of your scales on each roll and highlights the advised choice. The preferred scale is set in the Gear module (Pawn scales)."] },
        { key = "rollAutoConfirm", group = L["Group rolls"], type = "check", label = L["Confirm bind-on-pickup rolls"], hint = L["Answers the game's \"this item will bind to you\" question for you when you pick Need or Greed."] },
        { key = "rollAnnounce", group = L["Group rolls"], type = "check", label = L["Write the winner in the chat"], hint = L["A line in your chat window (nothing is sent to the group) with the winner and the roll."] },
        { key = "rollButton", group = L["Group rolls"], type = "check", label = L["Dice button"], hint = L["A small movable die: left-click opens the roll history, right-click the settings. Drag it while the game's Edit Mode is open."] },
        { key = "rollHold", group = L["Group rolls"], type = "number", min = 3, max = 30, step = 1, label = L["Result display time (seconds)"], hint = L["How long a finished roll stays visible."] },
    },
})
Loot.mod = M

--- Sub-files subscribe through here: the module keeps one handler per event, so they share it.
local bound = {}
function Loot.Handle(event, fn)
    local l = Loot.listeners[event]
    if not l then l = {}; Loot.listeners[event] = l end
    l[#l + 1] = fn
    if bound[event] then return end
    bound[event] = true
    M:On(event, function(self, ev, ...)
        for _, f in ipairs(Loot.listeners[ev]) do
            local ok, err = pcall(f, self, ...)
            if not ok then geterrorhandler()(err) end
        end
    end)
end

-- enable / disable / option hooks of the sub-files (a module has one OnEnable, OnDisable, OnOption)
local hooks = { enable = {}, disable = {}, option = {} }
function Loot.Hook(kind, fn) local l = hooks[kind]; l[#l + 1] = fn end
local function run(kind) for _, fn in ipairs(hooks[kind]) do local ok, err = pcall(fn); if not ok then geterrorhandler()(err) end end end
function M:OnEnable() run("enable") end
function M:OnDisable() run("disable") end
function M:OnOption() run("option") end

-- gains -> entries
Loot.Handle("CHAT_MSG_LOOT", function(self, msg)
    local link, count = Loot.ParseItem(msg)
    if not link then return end
    local e = Loot.ItemInfo(link, count)
    e.kind = "item"
    Loot.Push(e)
end)

local function moneyEvent(self, msg)
    local c = Loot.ParseMoney(msg)
    if c and c > 0 then Loot.Push({ kind = "money", amount = c }) end
end
Loot.Handle("CHAT_MSG_MONEY", moneyEvent)

Loot.Handle("CHAT_MSG_COMBAT_FACTION_CHANGE", function(self, msg)
    local name, amount = Loot.Match(FACTION_STANDING_INCREASED, msg)
    local sign = 1
    if not name then name, amount = Loot.Match(FACTION_STANDING_DECREASED, msg); sign = -1 end
    if name then Loot.Push({ kind = "rep", name = name, amount = sign * (tonumber(amount) or 0) }) end
end)

Loot.Handle("CHAT_MSG_SKILL", function(self, msg)
    local name, rank = Loot.Match(SKILL_RANK_UP, msg)
    if name then Loot.Push({ kind = "skill", name = name, rank = tonumber(rank) }) end
end)

-- XP: the difference of UnitXP between two updates (a level-up wraps the bar around)
local lastXP, lastMax
Loot.Handle("PLAYER_XP_UPDATE", function(self, unit)
    if unit and unit ~= "player" then return end
    local xp, mx = UnitXP("player"), UnitXPMax("player")
    if lastXP then
        local gain = xp - lastXP
        if gain < 0 then gain = gain + (lastMax or mx) end
        if gain > 0 then Loot.Push({ kind = "xp", amount = gain }) end
    end
    lastXP, lastMax = xp, mx
end)
Loot.Handle("PLAYER_ENTERING_WORLD", function() lastXP, lastMax = UnitXP("player"), UnitXPMax("player") end)

-- /tw lootreset: the profit session restarts
CW.Modules.RegisterCommand(M, "lootreset", function(self)
    if Loot.ResetProfit then Loot.ResetProfit() end
    print(L["Loot profit reset."])
end)
