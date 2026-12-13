local ADDON_NAME, CW = ...
local L = CW.L

-- Group loot: a clean (borderless) window replacing the game's roll windows. One card per item: Need / Greed / Disenchant /
-- Pass, who rolled what and their score, a rolling die for your own roll, and an animated winner. Votes come from
-- C_LootHistory when the client has it (R.SyncHistory) and, always, from the roll chat lines (R.Message).
local Theme, HUD, Loot = CW.Theme, CW.HUD, CW.Loot
local format, floor, random, sin, cos, min, max = string.format, math.floor, math.random, math.sin, math.cos, math.min, math.max
local M = Loot.mod

local R = { rolls = {}, active = {}, pool = {}, dbg = {} }
Loot.Roll = R

--- /tw rolls debug: the last things the game told us about rolls (what arrived, whether it was readable, what we made of it).
local function note(text)
    local d = R.dbg
    d[#d + 1] = format("%.1f %s", GetTime and GetTime() or 0, text)
    if #d > 30 then table.remove(d, 1) end
end
R.Note = note

local WIDTH, HEAD, BTN_ROW, ROW_H, MAX_ROWS, GAP = 360, 48, 34, 15, 6, 6
local COLHEAD, DIE = 16, 40 -- height of the column titles; size of the d20
local COLUMNS = { "need", "greed", "pass", "wait" } -- who chose what, left to right; "wait" = nothing chosen yet
local BTN = 28 -- choice icon buttons
local LOG_MAX = 50
-- the game's own group-loot icons (referenced by path, not copied): dice, coin, disenchant, pass
local CHOICE_ICON = { need = "Interface\\Buttons\\UI-GroupLoot-Dice-Up", greed = "Interface\\Buttons\\UI-GroupLoot-Coin-Up",
    de = "Interface\\Buttons\\UI-GroupLoot-DE-Up", pass = "Interface\\Buttons\\UI-GroupLoot-Pass-Up" }
local PRIO = { need = 3, greed = 2, transmog = 2, de = 1 }
local TYPES = { need = 1, greed = 2, de = 3, pass = 0 } -- RollOnLoot / C_LootHistory roll types
local BY_TYPE = { [1] = "need", [2] = "greed", [3] = "de", [0] = "pass" }
local CHOICE_COLOR = { need = "green", greed = "yellow", de = "orange", pass = "grey", transmog = "rested" }

local function choiceLabel(c)
    return c == "need" and L["Need"] or c == "greed" and L["Greed"] or c == "de" and L["Disenchant"] or c == "pass" and L["Pass"] or c == "transmog" and L["Transmog"] or ""
end
R.ChoiceLabel = choiceLabel

----------------------------------------------------------------------
-- Pure: roll state
----------------------------------------------------------------------
local function myName() return UnitName and UnitName("player") or "?" end

function R.NewRoll(id, link, now)
    return { id = id, link = link, votes = {}, start = now, myName = myName() }
end

local function vote(roll, name, choice, score)
    local v = roll.votes[name]
    if not v then v = {}; roll.votes[name] = v end
    if choice then v.choice = choice end
    if score then v.score = score end
    return v
end
R.Vote = vote

--- Voters best first: the winner, then Need > Greed > Disenchant > Pass, then the higher score.
function R.Rank(roll)
    local out = {}
    for name, v in pairs(roll.votes) do
        out[#out + 1] = { name = name, choice = v.choice, score = v.score, winner = roll.winner == name, class = v.class }
    end
    table.sort(out, function(a, b)
        if a.winner ~= b.winner then return a.winner end
        local pa, pb = PRIO[a.choice] or 0, PRIO[b.choice] or 0
        if pa ~= pb then return pa > pb end
        if (a.score or -1) ~= (b.score or -1) then return (a.score or -1) > (b.score or -1) end
        return a.name < b.name
    end)
    return out
end

--- Pure: the ranked voters sorted into the four columns (Transmog and Disenchant go with Greed; no choice yet = "wait").
function R.Columns(ranked)
    local cols = { need = {}, greed = {}, pass = {}, wait = {} }
    for _, v in ipairs(ranked) do
        local c = v.choice
        local key = c == "need" and "need" or (c == "greed" or c == "transmog" or c == "de") and "greed" or c == "pass" and "pass" or "wait"
        cols[key][#cols[key] + 1] = v
    end
    return cols
end

-- chat lines: { GlobalString, kind, argument names in the format's order }
local SPECS = {
    { "LOOT_ROLL_YOU_WON", "won", "item" }, -- before "%s won: %s", which would also match "You won: ..."
    { "LOOT_ROLL_ROLLED_NEED", "need", "score", "item", "name" }, { "LOOT_ROLL_ROLLED_GREED", "greed", "score", "item", "name" },
    { "LOOT_ROLL_ROLLED_DE", "de", "score", "item", "name" },
    { "LOOT_ROLL_NEED", "need", "name", "item" }, { "LOOT_ROLL_GREED", "greed", "name", "item" },
    { "LOOT_ROLL_DISENCHANT", "de", "name", "item" }, { "LOOT_ROLL_PASSED", "pass", "name", "item" },
    { "LOOT_ROLL_NEED_SELF", "need", "item" }, { "LOOT_ROLL_GREED_SELF", "greed", "item" },
    { "LOOT_ROLL_DISENCHANT_SELF", "de", "item" }, { "LOOT_ROLL_PASSED_SELF", "pass", "item" },
    { "LOOT_ROLL_WON", "won", "name", "item" },
    { "LOOT_ROLL_ALL_PASSED", "allpassed", "item" },
}

--- Pure: { kind, name, item, score } from a roll chat line; nil for anything else.
function R.ParseMessage(msg)
    for _, s in ipairs(SPECS) do
        local r = { Loot.Match(_G[s[1]], msg) }
        if r[1] ~= nil then
            local out = { kind = s[2] }
            for i = 3, #s do
                local v = r[i - 2]
                out[s[i]] = s[i] == "score" and tonumber(v) or v
            end
            if not out.name and s[2] ~= "allpassed" then out.name = myName() end
            return out
        end
    end
end

function R.FindByLink(link)
    if not link then return nil end
    local id = Loot.ItemID(link)
    for _, roll in pairs(R.rolls) do
        if roll.link == link or (id and Loot.ItemID(roll.link) == id and not roll.done) then return roll end
    end
end

--- Apply a parsed chat line to its roll; returns the roll.
function R.Apply(p, now)
    local roll = R.FindByLink(p.item)
    if not roll then return nil end
    if p.kind == "won" then
        roll.winner, roll.done, roll.doneAt = p.name, true, roll.doneAt or now
    elseif p.kind == "allpassed" then
        roll.done, roll.doneAt, roll.allPassed = true, roll.doneAt or now, true
    else
        vote(roll, p.name, p.kind, p.score)
    end
    return roll
end

--- C_LootHistory (when the client has it): copy every player's choice and score into the rolls we show.
function R.SyncHistory(now)
    local H = C_LootHistory
    if not (H and H.GetNumItems and H.GetItem and H.GetPlayerInfo) then note("C_LootHistory: not available") return end
    local okN, n = pcall(H.GetNumItems)
    if not okN then note("C_LootHistory.GetNumItems: " .. tostring(n):sub(1, 90)) return end
    note(format("C_LootHistory: %s item(s)", tostring(n)))
    for i = 1, n do
        local rollID, _, numPlayers, isDone = H.GetItem(i)
        local roll = rollID and R.rolls[rollID]
        if roll then
            note(format("  roll %s: %s player(s)", tostring(rollID), tostring(numPlayers)))
            for p = 1, numPlayers or 0 do
                local name, _, rollType, score, isWinner = H.GetPlayerInfo(i, p)
                if name then
                    vote(roll, name, rollType ~= nil and BY_TYPE[rollType] or nil, score)
                    if isWinner then roll.winner = name end
                end
            end
            if isDone and not roll.done then roll.done, roll.doneAt = true, now end
        end
    end
end

-- This client keeps its loot history per encounter (C_LootHistory.GetAllEncounterInfos / GetSortedDropsForEncounter): each drop has its
-- rollInfos (name, class, state, roll when rolled), winner, allPassed. Enum.EncounterLootDropRollState: NeedMainSpec 0, NeedOffSpec 1,
-- Transmog 2, Greed 3, NoRoll 4, Pass 5 (read by name below, so a renumbering does no harm).
local function stateChoice(state)
    local e = Enum and Enum.EncounterLootDropRollState
    if type(e) ~= "table" then return nil end
    if state == e.NeedMainSpec or state == e.NeedOffSpec then return "need" end
    if state == e.Greed then return "greed" end
    if state == e.Transmog then return "transmog" end
    if state == e.Pass then return "pass" end
    return nil -- NoRoll: nothing chosen yet
end
R.StateChoice = stateChoice

--- Copy one drop's rollInfos into a roll; returns true when the drop has a result.
function R.ApplyDrop(roll, drop, now)
    local me = roll.myName
    for _, ri in ipairs(drop.rollInfos or {}) do
        local name = ri.isSelf and me or ri.playerName
        if name then
            local v = vote(roll, name, stateChoice(ri.state), ri.roll)
            v.class = ri.playerClass
        end
    end
    local w = drop.winner
    if type(w) == "table" and w.playerName then
        roll.winner = w.isSelf and me or w.playerName
        if not roll.done then roll.done, roll.doneAt = true, now end
        return true
    elseif drop.allPassed then
        if not roll.done then roll.done, roll.doneAt, roll.allPassed = true, now, true end
        return true
    end
    return false
end

--- Find each live roll's drop in the history (same item, newest first, one drop per roll) and copy its rolls in.
function R.SyncDrops(now)
    local H = C_LootHistory
    if not (H and H.GetAllEncounterInfos and H.GetSortedDropsForEncounter) then return end
    local live = {}
    for id, roll in pairs(R.rolls) do if id > 0 and not roll.sample then live[#live + 1] = roll end end
    if #live == 0 then return end
    local ok, encs = pcall(H.GetAllEncounterInfos)
    if not (ok and type(encs) == "table") then return end
    local taken = {}
    for _, roll in ipairs(live) do if roll.dropKey then taken[roll.dropKey] = true end end
    for i = #encs, 1, -1 do -- newest encounter last in the list: start from the end
        local eid = encs[i].encounterID
        local ok2, drops = pcall(H.GetSortedDropsForEncounter, eid)
        if ok2 and type(drops) == "table" then
            for _, drop in ipairs(drops) do
                local key = eid .. ":" .. tostring(drop.lootListKey)
                for _, roll in ipairs(live) do
                    local same = roll.dropKey == key
                    if not same and not roll.dropKey and not taken[key] and Loot.ItemID(roll.link) and Loot.ItemID(roll.link) == Loot.ItemID(drop.itemHyperlink) then
                        roll.dropKey, taken[key], same = key, true, true
                    end
                    if same then R.ApplyDrop(roll, drop, now) end
                end
            end
        end
    end
end

----------------------------------------------------------------------
-- Cards
----------------------------------------------------------------------
local frame

local function build()
    if frame then return frame end
    frame = HUD.Create("lootroll", { w = WIDTH, h = 80, point = "LEFT", relPoint = "LEFT", x = 40, y = 120, label = L["Group rolls"], panel = false })
    return frame
end

--- Item tooltip on `owner`: the Gear module decorates it with the % gain per spec (Upgrade block). False when `link` is not a link.
local function itemTooltip(owner, link, anchor)
    if not (link and link:find("|H")) then return false end
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(link:match("|H(item:[^|]+)|h") or link)
    return true
end

----------------------------------------------------------------------
-- End-of-roll animation: victory (gold glow, expanding ring, sparks, a banner that lands) or defeat (a dark red shade, the die shakes,
-- cracks and greys; the banner falls in). `t` is the time since the result, in seconds.
----------------------------------------------------------------------
local N_SPARKS = 10
local FX_TIME = 2.2

--- "win" when I won, "lose" when I took part (not a pass) and someone else won, nil otherwise (all passed, I passed, no result).
function R.FxKind(roll)
    if not (roll and roll.done) or roll.allPassed or not roll.winner then return nil end
    if roll.winner == roll.myName then return "win" end
    local mine = roll.votes[roll.myName]
    if mine and mine.choice and mine.choice ~= "pass" then return "lose" end
    return nil
end

local function clamp01(x) return x < 0 and 0 or x > 1 and 1 or x end

--- Pure: the values of the animation at time `t` for `kind` (all numbers; angles for sparks are fixed, distance grows).
function R.Fx(t, kind)
    local v = { glow = 0, glowScale = 1, ring = 0, ringScale = 0, spark = 0, sparkDist = 0, shade = 0, shake = 0, crack = 0, bannerAlpha = 0, bannerScale = 1, bannerY = 0, dieScale = 1 }
    if kind == "win" then
        v.glow = clamp01(t / 0.25) * (t < 0.8 and 1 or 0.55 + 0.25 * sin(t * 5)) * clamp01((FX_TIME + 2 - t) / 1.5)
        v.glowScale = 1 + 0.12 * sin(t * 5)
        v.ring = 1 - clamp01(t / 0.9); v.ringScale = clamp01(t / 0.9)
        v.spark = 1 - clamp01((t - 0.2) / 1.1); v.sparkDist = clamp01(t / 1.2)
        v.bannerAlpha = clamp01(t / 0.2); v.bannerScale = 1 + 1.2 * (1 - clamp01(t / 0.35)) ^ 2
        v.dieScale = 1 + 0.35 * sin(clamp01(t / 0.5) * math.pi)
    elseif kind == "lose" then
        -- no shade over the card: the die and the text carry the defeat, in red like the gold of a victory
        v.glow = 0.7 * clamp01(t / 0.3) * (t < 0.8 and 1 or 0.6 + 0.2 * sin(t * 4)) * clamp01((FX_TIME + 2 - t) / 1.5)
        v.glowScale = 1 + 0.08 * sin(t * 4)
        v.ring = 0.8 * (1 - clamp01(t / 0.9)); v.ringScale = clamp01(t / 0.9)
        v.shake = t < 0.6 and sin(t * 70) * 4 * (1 - t / 0.6) or 0
        v.crack = clamp01((t - 0.3) / 0.25)
        v.bannerAlpha = clamp01(t / 0.4); v.bannerY = 16 * (1 - clamp01(t / 0.4))
        v.dieScale = 1 - 0.12 * clamp01(t / 0.5)
    end
    return v
end

local function buildFx(c)
    local fx = CreateFrame("Frame", nil, c)
    fx:SetAllPoints(c)
    fx:SetFrameLevel(c:GetFrameLevel() + 20)
    fx:EnableMouse(false)
    c.fx = fx
    fx.shade = fx:CreateTexture(nil, "BACKGROUND"); fx.shade:SetAllPoints(); fx.shade:SetColorTexture(Theme.Color("remaining")); fx.shade:SetAlpha(0)
    fx.glow = fx:CreateTexture(nil, "ARTWORK"); fx.glow:SetTexture(Theme.Art.glow); fx.glow:SetBlendMode("ADD")
    fx.glow:SetVertexColor(Theme.Color("goldBright")); fx.glow:SetPoint("CENTER", c.die, "CENTER")
    fx.ring = fx:CreateTexture(nil, "ARTWORK"); fx.ring:SetTexture(Theme.Art.bagRing); fx.ring:SetBlendMode("ADD")
    fx.ring:SetVertexColor(Theme.Color("goldBright")); fx.ring:SetPoint("CENTER", c.die, "CENTER")
    fx.sparks = {}
    for i = 1, N_SPARKS do
        local s = Theme.CreateIcon(fx, "star", 10, "goldBright")
        s:SetPoint("CENTER", c.die, "CENTER")
        s.angle = (i - 1) / N_SPARKS * 2 * math.pi + (i % 2) * 0.3
        s.reach = 46 + (i % 3) * 14
        fx.sparks[i] = s
    end
    fx.cracks = {}
    for i = 1, 3 do
        local k = fx:CreateTexture(nil, "OVERLAY"); k:SetColorTexture(0.05, 0.05, 0.07, 1)
        k:SetSize(2, 26 - i * 4); k:SetPoint("CENTER", c.die, "CENTER", (i - 2) * 5, (i - 2) * 3)
        if k.SetRotation then k:SetRotation((i - 2) * 0.7 + 0.4) end
        fx.cracks[i] = k
    end
    fx.banner = Theme.CreateTitle(fx, 22, "goldBright")
    fx.banner:SetPoint("TOPRIGHT", c.die, "TOPLEFT", -10, -4)
    fx:Hide()
    return fx
end

local function applyFx(c, roll, now)
    local kind = R.FxKind(roll)
    local t = roll.doneAt and now - roll.doneAt or -1
    if not (kind and M.db.animations and t >= 0 and t < FX_TIME + 3) then
        if c.fx and c.fx:IsShown() then
            c.fx:Hide(); c.die:SetScale(1); c.die:ClearAllPoints(); c.die:SetPoint("TOPRIGHT", -10, -8)
            c.die.tex:SetVertexColor(Theme.Color("goldDim"))
        end
        return
    end
    local fx = c.fx or buildFx(c)
    local v = R.Fx(t, kind)
    fx:Show()
    local hot = kind == "win" and "goldBright" or "remaining"
    fx.glow:SetVertexColor(Theme.Color(hot)); fx.ring:SetVertexColor(Theme.Color(hot))
    fx.glow:SetAlpha(v.glow); fx.glow:SetSize(120 * v.glowScale, 120 * v.glowScale)
    fx.ring:SetAlpha(v.ring); fx.ring:SetSize(34 + 110 * v.ringScale, 34 + 110 * v.ringScale)
    for _, s in ipairs(fx.sparks) do
        s:SetAlpha(v.spark)
        s:ClearAllPoints()
        s:SetPoint("CENTER", c.die, "CENTER", cos(s.angle) * s.reach * v.sparkDist, sin(s.angle) * s.reach * v.sparkDist)
    end
    fx.shade:SetAlpha(v.shade)
    for _, k in ipairs(fx.cracks) do k:SetAlpha(v.crack) end
    c.die:SetScale(v.dieScale)
    c.die:ClearAllPoints(); c.die:SetPoint("TOPRIGHT", -10 + v.shake, -8)
    c.die.tex:SetVertexColor(Theme.Color(kind == "win" and "gold" or "remaining"))
    fx.banner:SetText(kind == "win" and L["VICTORY"] or L["DEFEAT"])
    fx.banner:SetTextColor(Theme.Color(kind == "win" and "goldBright" or "remaining"))
    fx.banner:SetAlpha(v.bannerAlpha)
    fx.banner:SetScale(v.bannerScale)
    fx.banner:ClearAllPoints(); fx.banner:SetPoint("TOPRIGHT", c.die, "TOPLEFT", -10, -4 + v.bannerY)
end
R.ApplyFx = applyFx

local function newCard()
    local c = table.remove(R.pool)
    if c then return c end
    local f = build()
    c = CreateFrame("Frame", nil, f)
    c:SetSize(WIDTH, 80); c.height = 80
    c.bg = c:CreateTexture(nil, "BACKGROUND"); c.bg:SetAllPoints(); c.bg:SetColorTexture(Theme.Color("bg"))
    c.bg:SetAlpha(0.8)
    c.accent = c:CreateTexture(nil, "ARTWORK"); c.accent:SetWidth(3); c.accent:SetPoint("TOPLEFT"); c.accent:SetPoint("BOTTOMLEFT")
    c.timer = c:CreateTexture(nil, "ARTWORK"); c.timer:SetHeight(2); c.timer:SetPoint("BOTTOMLEFT", 3, 0)
    c.timer:SetColorTexture(Theme.Color("gold"))
    c.icon = c:CreateTexture(nil, "ARTWORK"); c.icon:SetSize(34, 34); c.icon:SetPoint("TOPLEFT", 10, -8)
    c.name = Theme.CreateFontString(c, 12, "text"); c.name:SetPoint("TOPLEFT", 52, -9); c.name:SetWidth(WIDTH - 52 - 56); c.name:SetWordWrap(false)
    c.status = Theme.CreateFontString(c, 11, "muted"); c.status:SetPoint("TOPLEFT", 52, -28); c.status:SetWidth(WIDTH - 52 - 56)
    c.hit = CreateFrame("Button", nil, c) -- hover the icon or name for the item tooltip
    c.hit:SetPoint("TOPLEFT"); c.hit:SetSize(WIDTH - 56, HEAD)
    c.hit:SetScript("OnEnter", function()
        if c.roll and itemTooltip(c.hit, c.roll.link) then
            GameTooltip:Show()
            if M.db.rollCompare and GameTooltip_ShowCompareItem then pcall(GameTooltip_ShowCompareItem, GameTooltip) end -- the worn pieces next to it
        end
    end)
    c.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- the die: a square that spins and flips numbers while it rolls
    c.die = CreateFrame("Frame", nil, c)
    c.die:SetSize(DIE, DIE); c.die:SetPoint("TOPRIGHT", -10, -8)
    c.die.tex = c.die:CreateTexture(nil, "BACKGROUND"); c.die.tex:SetAllPoints(); c.die.tex:SetTexture(Theme.Art.die20); c.die.tex:SetVertexColor(Theme.Color("goldDim"))
    c.die.num = Theme.CreateFontString(c.die, 15, "goldBright"); c.die.num:SetPoint("CENTER"); c.die.num:SetJustifyH("CENTER")
    c.die:Hide()
    c.buttons = {}
    local x = 10
    for _, k in ipairs({ "need", "greed", "de", "pass" }) do
        local b = Theme.CreateButton(c, BTN, BTN)
        b.icon = b:CreateTexture(nil, "OVERLAY"); b.icon:SetSize(BTN - 6, BTN - 6); b.icon:SetPoint("CENTER"); b.icon:SetTexture(CHOICE_ICON[k])
        b:SetPoint("TOPLEFT", x, -HEAD)
        b:SetScript("OnClick", function() R.Choose(c.roll, k) end)
        b:HookScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(choiceLabel(k)); GameTooltip:Show() end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        x = x + BTN + 6
        c.buttons[k] = b
    end
    c.rec = c:CreateTexture(nil, "BORDER"); c.rec:SetColorTexture(Theme.Color("goldBright")); c.rec:Hide() -- rim of the advised button
    c.advice = Theme.CreateFontString(c, 10, "muted"); c.advice:SetPoint("TOPLEFT", 10 + 4 * (BTN + 6) + 4, -HEAD - 2)
    c.advice:SetWidth(WIDTH - 20 - 4 * (BTN + 6) - 4); c.advice:SetJustifyH("LEFT"); c.advice:SetJustifyV("TOP")
    c.chosen = Theme.CreateFontString(c, 11, "muted"); c.chosen:SetPoint("TOPLEFT", 10, -HEAD - 6)
    -- the players, in one column per choice: a title with the count, then one line per player (name, roll)
    local colW = (WIDTH - 20) / #COLUMNS
    c.cols = {}
    for ci, key in ipairs(COLUMNS) do
        local col = { key = key, cells = {} }
        col.head = Theme.CreateFontString(c, 10, CHOICE_COLOR[key] or "muted")
        col.head:SetPoint("TOPLEFT", 10 + (ci - 1) * colW, -(HEAD + BTN_ROW))
        col.head:SetWidth(colW - 4); col.head:SetJustifyH("LEFT")
        for i = 1, MAX_ROWS do
            local cell = { name = Theme.CreateFontString(c, 11, "text"), score = Theme.CreateFontString(c, 11, "text") }
            local y = -(HEAD + BTN_ROW + COLHEAD + (i - 1) * ROW_H)
            cell.name:SetPoint("TOPLEFT", 10 + (ci - 1) * colW, y); cell.name:SetWidth(colW - 28); cell.name:SetWordWrap(false); cell.name:SetJustifyH("LEFT")
            cell.score:SetPoint("TOPRIGHT", c, "TOPLEFT", 10 + ci * colW - 6, y); cell.score:SetJustifyH("RIGHT")
            cell.star = Theme.CreateIcon(c, "star", 9, "goldBright"); cell.star:SetPoint("RIGHT", cell.score, "LEFT", -1, 0); cell.star:Hide()
            cell.disp, cell.alpha = 0, 0
            col.cells[i] = cell
        end
        c.cols[ci] = col
    end
    return c
end

local function layout()
    local y = 0
    for _, c in ipairs(R.active) do
        c:ClearAllPoints(); c:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -y)
        y = y + c.height + (M.db.rollGap or GAP)
    end
    if frame then frame:SetHeight(max(y, 40)); frame:SetScale((M.db.rollScale or 100) / 100) end
end

local function release(roll)
    local c = roll.card
    if c then
        c:Hide(); c.roll = nil; roll.card = nil
        for i, a in ipairs(R.active) do if a == c then table.remove(R.active, i) break end end
        R.pool[#R.pool + 1] = c
    end
    R.rolls[roll.id] = nil
    layout()
end

--- Keep a finished roll (who rolled what, who won, did I get it) in the character's history, once.
function R.Log(roll, now)
    if roll.logged or roll.sample or not roll.done then return end
    roll.logged = true
    if M.db.rollAnnounce and roll.winner and not roll.sample then
        local w = roll.votes[roll.winner]
        local score = w and w.score
        local who = roll.winner == roll.myName and L["You"] or roll.winner
        print("|cffffd100TemperedWorks|r " .. (score and format(L["%s won %s with %d"], who, roll.link or "?", score) or format(L["%s won %s"], who, roll.link or "?")))
    end
    local log = M.cdb.rollLog or {}
    M.cdb.rollLog = log
    local votes = {}
    for _, v in ipairs(R.Rank(roll)) do votes[#votes + 1] = { name = v.name, choice = v.choice, score = v.score } end
    table.insert(log, 1, { t = time(), link = roll.link, winner = roll.winner, mine = roll.winner == roll.myName, allPassed = roll.allPassed, votes = votes })
    while #log > LOG_MAX do table.remove(log) end
end

local function qualityColor(q)
    if GetItemQualityColor then local r, g, b = GetItemQualityColor(q or 1); if r then return r, g, b end end
    return Theme.Color("text")
end

local function startSpin(c, now)
    c.die:Show(); c.spinning, c.spinFrom, c.spinUntil = true, now, nil
end

--- My own result arrived: keep spinning a moment, then settle on the real score.
local function settle(c, score, now)
    c.dieFinal = score
    if not c.spinning then startSpin(c, now) end
    c.spinUntil = now + (M.db.animations and 0.5 or 0)
end

function R.Choose(roll, kind)
    if not roll or roll.choice then return end
    roll.choice = kind
    vote(roll, roll.myName, kind)
    if RollOnLoot and roll.id > 0 then RollOnLoot(roll.id, TYPES[kind]) end -- a demo roll (negative id) is never sent
    if roll.card and kind ~= "pass" and M.db.animations then startSpin(roll.card, GetTime()) end
end

--- A roll starts (START_LOOT_ROLL): create its card.
function R.Start(rollID, rollTime, now, demo)
    if R.rolls[rollID] then return R.rolls[rollID] end
    local icon, name, count, quality, canNeed, canGreed, canDE, link
    if demo then
        icon, name, count, quality, canNeed, canGreed, canDE, link = demo.icon, demo.name, 1, demo.quality, true, true, true, demo.link
    else
        icon, name, count, quality, _, canNeed, canGreed, canDE = GetLootRollItemInfo(rollID)
        link = GetLootRollItemLink and GetLootRollItemLink(rollID) or name
        note(format("START_LOOT_ROLL id=%s time=%s item=%s", tostring(rollID), tostring(rollTime), tostring(name)))
    end
    local roll = R.NewRoll(rollID, link, now)
    roll.icon, roll.quality, roll.count = icon, quality, count
    roll.can = { need = canNeed, greed = canGreed, de = canDE, pass = true }
    roll.endsAt = rollTime and now + rollTime / 1000 or nil
    roll.total = rollTime and rollTime / 1000 or nil
    R.rolls[rollID] = roll
    local c = newCard()
    roll.card, c.roll = c, roll
    c.created = now
    c.spinning, c.dieFinal, c.spinUntil = false, nil, nil
    c.die:Show(); c.die:SetSize(DIE, DIE); c.die.num:SetText("?") -- the d20 is there from the start, waiting for your choice
    if c.die.tex.SetRotation then c.die.tex:SetRotation(0) end
    for _, col in ipairs(c.cols) do for _, cell in ipairs(col.cells) do cell.disp, cell.alpha = 0, 0 end end
    c.icon:SetTexture(icon)
    c.accent:SetColorTexture(qualityColor(quality))
    c.name:SetText((link or "?") .. ((count or 1) > 1 and (" x" .. count) or ""))
    c:SetAlpha(0)
    c:Show()
    R.active[#R.active + 1] = c
    return roll
end

----------------------------------------------------------------------
-- Per-frame update (called from a light ticker)
----------------------------------------------------------------------
--- Pawn advice of a roll (nil until Pawn can answer; retried every second while the roll is open).
local function advise(roll, now)
    if roll.advice ~= nil or (roll.nextAdvice or 0) > now then return end
    roll.nextAdvice = now + 1
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled and type(roll.link) == "string" and roll.link:find("|H")) then roll.advice = false; return end
    local ok, list, rec, off = pcall(G.RollAdvice, G, roll.link)
    if not ok or list == false then roll.advice = false
    elseif list then
        if not (roll.can and roll.can[rec]) then rec = roll.can and roll.can.greed and "greed" or nil end
        roll.advice = { list = list, rec = rec, off = off }
    end
end

local function refreshCard(roll, c, now, dt)
    local db = M.db
    R.Log(roll, now)
    local ranked = R.Rank(roll)
    local mine = roll.votes[roll.myName]
    -- fade in, and fade out some time after the result
    local a = min(1, (now - c.created) / 0.25)
    if roll.doneAt then a = min(a, max(0, 1 - (now - roll.doneAt - (db.rollHold or 8)) / 0.6)) end
    c:SetAlpha(a)
    -- buttons, or my choice
    local pending = not roll.choice and not roll.done and not (roll.endsAt and now > roll.endsAt)
    for k, b in pairs(c.buttons) do b:SetShown(pending and roll.can[k] and true or false) end
    local adv
    if pending and db.rollAdvice then advise(roll, now); adv = roll.advice or nil end
    c.rec:Hide(); c.advice:SetText("")
    if adv then
        local G, parts = CW.Modules.Get("Gear"), {}
        for i = 1, min(3, #adv.list) do parts[i] = G:Badge(adv.list[i].scale, 12) .. " " .. G.PctText(adv.list[i].pct) end
        local text = table.concat(parts, "  ")
        if adv.off then -- your other spec would wear it: said, the advice stays the spec you play
            text = text .. (text ~= "" and "\n" or "") .. Theme.Hex("offSpec") .. format(L["%s: %s"], CW.Specs.Label(adv.off.group), G:OffText(adv.off)) .. "|r"
        end
        if adv.rec then
            text = text .. (text ~= "" and "\n" or "") .. format(L["Advised: %s"], choiceLabel(adv.rec))
            local b = c.buttons[adv.rec]
            c.rec:ClearAllPoints(); c.rec:SetPoint("TOPLEFT", b, -2, 2); c.rec:SetPoint("BOTTOMRIGHT", b, 2, -2); c.rec:Show()
        end
        c.advice:SetText(text)
    end
    if pending then c.chosen:SetText("")
    elseif mine and mine.choice then
        c.chosen:SetText(format(L["You chose: %s"], choiceLabel(mine.choice)))
        c.chosen:SetTextColor(Theme.Color(CHOICE_COLOR[mine.choice] or "muted"))
    else c.chosen:SetText("") end
    -- status line
    if roll.done then
        if roll.allPassed or not roll.winner then c.status:SetText(L["Everyone passed"]); c.status:SetTextColor(Theme.Color("muted"))
        elseif roll.winner == roll.myName then c.status:SetText(L["You won!"]); c.status:SetTextColor(Theme.Color("goldBright"))
        else c.status:SetText(format(L["%s won"], roll.winner)); c.status:SetTextColor(Theme.Color("muted")) end
    else
        c.status:SetText(L["Rolling..."]); c.status:SetTextColor(Theme.Color("muted"))
    end
    -- timer bar
    if roll.endsAt and not roll.done then
        c.timer:SetWidth(max(1, (WIDTH - 3) * max(0, min(1, (roll.endsAt - now) / roll.total))))
        c.timer:Show()
    else c.timer:Hide() end
    -- my die: spins while rolling, settles on the real score
    if mine and mine.score and not c.dieFinal then settle(c, mine.score, now) end
    local die = c.die
    if c.spinning then
        if c.spinUntil and now >= c.spinUntil then
            c.spinning = false
            die.num:SetText(tostring(c.dieFinal or "")); if die.tex.SetRotation then die.tex:SetRotation(0) end; die:SetSize(DIE, DIE)
        else
            if now - (c.lastFlip or 0) > 0.06 then c.lastFlip = now; die.num:SetText(tostring(random(1, 100))) end
            if die.tex.SetRotation then die.tex:SetRotation(((now - c.spinFrom) * 9) % (2 * math.pi)) end
            local s = DIE + 5 * sin((now - c.spinFrom) * 14); die:SetSize(s, s)
        end
    elseif c.dieFinal then
        die.num:SetText(tostring(c.dieFinal)); die:Show()
    end
    -- the winner pulses on the accent bar
    if roll.done and roll.winner == roll.myName then c.accent:SetAlpha(0.55 + 0.45 * sin(now * 5)) else c.accent:SetAlpha(1) end
    applyFx(c, roll, now)
    -- the players, one column per choice
    local columns = R.Columns(ranked)
    local style = db.rollStyle or "modern"
    c.bg:SetAlpha(style == "minimal" and 0.35 or 0.8)
    local maxN, colW = 0, (WIDTH - 20) / #COLUMNS
    for ci, col in ipairs(c.cols) do
        local list = columns[col.key]
        local n = min(#list, MAX_ROWS)
        maxN = max(maxN, n)
        col.head:SetShown(#list > 0)
        if #list > 0 then
            local title = col.key == "wait" and "..." or choiceLabel(col.key)
            col.head:SetText(format("%s (%d)", CW.Upper and CW.Upper(title) or title, #list))
            col.head:SetTextColor(Theme.Color(CHOICE_COLOR[col.key] or "muted"))
        end
        for i, cell in ipairs(col.cells) do
            local v = list[i]
            if not v then
                cell.name:Hide(); cell.score:Hide(); cell.star:Hide(); cell.alpha = 0
            else
                cell.alpha = min(1, cell.alpha + dt * 5)
                cell.disp = cell.disp + ((v.score or 0) - cell.disp) * min(1, dt * 9)
                local cc = v.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[v.class]
                cell.name:SetText(v.name)
                if v.winner then cell.name:SetTextColor(Theme.Color("goldBright"))
                elseif cc then cell.name:SetTextColor(cc.r, cc.g, cc.b)
                else cell.name:SetTextColor(Theme.Color(v.name == roll.myName and "sand" or "text")) end
                if v.score then
                    cell.score:SetText(tostring(floor(cell.disp + 0.5)))
                elseif v.choice and v.choice ~= "pass" and not roll.done then -- chosen but no roll yet: the numbers flicker like a die in the air
                    if now - (cell.flip or 0) > 0.07 then cell.flip = now; cell.score:SetText(tostring(random(1, 100))) end
                else
                    cell.score:SetText("")
                end
                cell.score:SetTextColor(Theme.Color(v.winner and "goldBright" or "text"))
                cell.star:SetShown(v.winner and true or false)
                local fade = (roll.done and not v.winner) and 0.4 or 1 -- losers recede
                cell.name:SetAlpha(cell.alpha * fade); cell.score:SetAlpha(cell.alpha * fade); cell.star:SetAlpha(cell.alpha)
                cell.name:Show(); cell.score:Show()
            end
        end
    end
    local h = HEAD + BTN_ROW + (maxN > 0 and (COLHEAD + maxN * ROW_H) or 0) + 8
    if h ~= c.height then c.height = h; c:SetHeight(h); R.relayout = true end
end

function R.Tick(dt)
    -- nothing to animate (no roll, no edit sample) and the last pass left it that way: skip (25 calls a second otherwise)
    if R.idleOK and not HUD.editing and not R.sampleRoll and next(R.rolls) == nil then return end
    local now = GetTime()
    if not M.db.roll then if frame then frame:Hide() end return end
    build():Show()
    if HUD.editing and next(R.rolls) == nil then R.Sample(now) end
    if not HUD.editing and R.sampleRoll then release(R.sampleRoll); R.sampleRoll = nil end
    R.relayout = false
    if now - (R.lastSync or 0) > 0.5 then R.lastSync = now; pcall(R.SyncDrops, now) end
    for id, roll in pairs(R.rolls) do
        local c = roll.card
        if c then
            refreshCard(roll, c, now, dt)
            local expired = roll.doneAt and now - roll.doneAt > (M.db.rollHold or 8) + 0.6
            local lost = roll.endsAt and not roll.done and now > roll.endsAt + 30 -- never got a result line
            if (expired or lost) and not roll.sample then release(roll) end
        end
    end
    if R.relayout then layout() end
    R.idleOK = next(R.rolls) == nil
end

--- Edit-mode sample, so the window can be placed.
function R.Sample(now)
    local roll = R.NewRoll(-1, L["Sample item"], now)
    roll.sample, roll.can = true, { need = true, greed = true, de = true, pass = true }
    roll.votes = { [roll.myName] = { choice = "need", score = 87 }, [L["Friend"]] = { choice = "greed", score = 42 } }
    roll.winner, roll.done, roll.doneAt, roll.choice = roll.myName, true, now + 3600, "need"
    R.rolls[-1] = roll; R.sampleRoll = roll
    local c = newCard()
    roll.card, c.roll, c.created, c.height = c, roll, now, c.height or 80
    c.dieFinal = 87; c.spinning = false; c.die:Show(); c.icon:SetTexture(nil)
    c.name:SetText(roll.link); c.accent:SetColorTexture(qualityColor(4))
    c:Show(); R.active[#R.active + 1] = c
    for _, col in ipairs(c.cols) do for _, cell in ipairs(col.cells) do cell.disp, cell.alpha = 0, 0 end end
end

----------------------------------------------------------------------
-- History window (/tw rolls): the last rolls, winner, whether I got the item; hover for every roll
----------------------------------------------------------------------
local LOG_ROWS = 14
local hist
local function buildHistory()
    if hist then return hist end
    hist = CreateFrame("Frame", "TemperedWorksRollLog", UIParent, "BackdropTemplate")
    hist:SetSize(420, 36 + LOG_ROWS * 18 + 12); hist:SetFrameStrata("DIALOG")
    HUD.Attach(hist, "rollhistory", { label = L["Roll history"] })
    Theme.Surface(hist, "bg", "border")
    hist:SetMovable(true); hist:EnableMouse(true); hist:RegisterForDrag("LeftButton")
    hist:SetScript("OnDragStart", function(s) if HUD.CanMove(s) then s:StartMoving() end end)
    hist:SetScript("OnDragStop", function(s) s:StopMovingOrSizing(); HUD.SavePosition(s) end)
    hist.title = Theme.CreateFontString(hist, 13, "goldBright"); hist.title:SetPoint("TOPLEFT", 12, -10); hist.title:SetText(L["Roll history"])
    hist.rows = {}
    for i = 1, LOG_ROWS do
        local r = CreateFrame("Button", nil, hist)
        r:SetSize(396, 18); r:SetPoint("TOPLEFT", 12, -34 - (i - 1) * 18)
        r.item = Theme.CreateFontString(r, 11, "text"); r.item:SetPoint("LEFT"); r.item:SetWidth(190); r.item:SetJustifyH("LEFT"); r.item:SetWordWrap(false)
        r.res = Theme.CreateFontString(r, 11, "muted"); r.res:SetPoint("LEFT", 196, 0); r.res:SetWidth(200); r.res:SetJustifyH("LEFT"); r.res:SetWordWrap(false)
        r:SetScript("OnEnter", function(self)
            local e = self.entry; if not e then return end
            if not itemTooltip(self, e.link) then GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(e.link or "?") end
            GameTooltip:AddLine(" ")
            for _, v in ipairs(e.votes) do
                GameTooltip:AddDoubleLine(v.name, (choiceLabel(v.choice)) .. (v.score and ("  " .. v.score) or ""), 1, 1, 1, 0.8, 0.8, 0.8)
            end
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        hist.rows[i] = r
    end
    hist.empty = Theme.CreateFontString(hist, 11, "muted"); hist.empty:SetPoint("TOPLEFT", 12, -38); hist.empty:SetText(L["No roll recorded yet."])
    Theme.CloseOnEscape(hist) -- not UISpecialFrames: taints the game menu Escape path
    hist:Hide()
    return hist
end

--- Result text of a log entry: "Winner (score)" and a mark when it is me.
function R.HistoryText(e)
    if e.allPassed or not e.winner then return L["Everyone passed"] end
    local score
    for _, v in ipairs(e.votes) do if v.name == e.winner then score = v.score end end
    return (e.mine and L["You won!"] or format(L["%s won"], e.winner)) .. (score and (" (" .. score .. ")") or "")
end

function R.ShowHistory()
    local f = buildHistory()
    local log = M.cdb.rollLog or {}
    f.empty:SetShown(#log == 0)
    for i, r in ipairs(f.rows) do
        local e = log[i]; r.entry = e
        r:SetShown(e and true or false)
        if e then
            r.item:SetText(e.link or "?"); r.res:SetText(R.HistoryText(e))
            r.res:SetTextColor(Theme.Color(e.mine and "goldBright" or "muted"))
        end
    end
    f:SetShown(not f:IsShown())
end
--- /tw rolls demo: a fake group roll (a made-up boss drop, other players choosing and rolling over a few seconds), to see the window.
local DEMO_ITEMS = { 19019, 17182, 22691, 19351 }
function R.Demo(item)
    local now = GetTime()
    R.demoN = (R.demoN or 0) + 1
    local id = -100 - R.demoN
    item = item or 19019
    local name, link, quality, icon
    if GetItemInfo then name, link, quality, _, _, _, _, _, _, icon = GetItemInfo(item) end
    link = link or format("|cffa335ee|Hitem:%d::::::::60:::::|h[%s]|h|r", item, name or "Thunderfury")
    local roll = R.Start(id, 15000, now, { icon = icon or 134010, name = name or "Thunderfury", quality = quality or 4, link = link })
    local me = roll.myName
    local cast = { { "Tharok", "need", 87 }, { "Lyra", "greed", 42 }, { "Elwen", "need", 55 }, { "Morg", "pass" }, { "Ark", "de", 12 } }
    for i, c in ipairs(cast) do
        C_Timer.After(1 + i * 0.8, function() if R.rolls[id] then vote(roll, c[1], c[2]) end end)
        C_Timer.After(6 + i * 0.4, function() if R.rolls[id] and c[3] then vote(roll, c[1], c[2], c[3]) end end)
    end
    -- my own roll arrives shortly after my choice; the winner is then the best need roll
    local function finish()
        if not R.rolls[id] or roll.done then return end
        local mine = roll.votes[me]
        local best, bestName = 0, nil
        for n, v in pairs(roll.votes) do if v.choice == "need" and (v.score or 0) > best then best, bestName = v.score, n end end
        roll.winner, roll.done, roll.doneAt = bestName, true, GetTime()
        if not bestName then roll.allPassed = true end
    end
    C_Timer.After(12, function()
        local mine = roll.votes[me]
        if R.rolls[id] and mine and mine.choice and mine.choice ~= "pass" and not mine.score then vote(roll, me, nil, random(1, 100)) end
        C_Timer.After(1.2, finish)
    end)
    return roll
end

--- The small die: left-click the roll history, right-click the settings; movable like every widget.
local diceBtn
local function applyDice()
    if not (M.enabled and M.db.rollButton) then if diceBtn then diceBtn:Hide() end return end
    if not diceBtn then
        diceBtn = HUD.Create("rolldice", { w = 30, h = 30, point = "LEFT", relPoint = "LEFT", x = 40, y = 70, label = L["Roll dice button"], panel = false })
        local b = CreateFrame("Button", nil, diceBtn)
        b:SetAllPoints(diceBtn)
        b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetAllPoints(); b.tex:SetTexture(Theme.Art.die20); b.tex:SetVertexColor(Theme.Color("gold"))
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b:SetScript("OnClick", function(_, button)
            if button == "RightButton" then CW.MainFrame:OpenSettings(); if CW.Settings and CW.Settings.OpenPage then CW.Settings:OpenPage("mod:Loot") end
            else R.ShowHistory() end
        end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(L["Roll history"])
            GameTooltip:AddLine(L["Left-click: history. Right-click: settings."], 0.8, 0.8, 0.8); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    diceBtn:Show()
end
R.ApplyDice = applyDice

CW.Modules.RegisterCommand(M, "rolls", function(_, arg, _, say)
    if arg == "unlock" then HUD.SetEditing(true) return end -- the roll window is dragged while the game's Edit Mode (our widgets) is open
    if arg == "lock" then HUD.SetEditing(false) return end
    if arg == "demo" then R.Demo() return end
    if arg == "boss" then -- a boss kill: several drops at once, a moment apart
        for i, item in ipairs(DEMO_ITEMS) do C_Timer.After((i - 1) * 1.2, function() R.Demo(item) end) end
        return
    end
    if arg == "history" then
        local H = C_LootHistory
        if type(H) ~= "table" then say("C_LootHistory: " .. type(H)) return end
        local names = {}
        for k, v in pairs(H) do if type(v) == "function" then names[#names + 1] = k end end
        table.sort(names)
        say("C_LootHistory functions: " .. table.concat(names, ", "))
        local function shape(t)
            if type(t) ~= "table" then return type(t) end
            local ks = {}
            for k, v in pairs(t) do ks[#ks + 1] = tostring(k) .. "=" .. ((issecretvalue and issecretvalue(v)) and "secret" or type(v)) end
            table.sort(ks)
            return "{" .. table.concat(ks, ", ") .. "}"
        end
        local en = Enum and Enum.EncounterLootDropRollState
        if type(en) == "table" then
            local pairsList = {}
            for k, v in pairs(en) do pairsList[#pairsList + 1] = tostring(k) .. "=" .. tostring(v) end
            table.sort(pairsList)
            say("Enum.EncounterLootDropRollState: " .. table.concat(pairsList, ", "))
        else
            say("Enum.EncounterLootDropRollState: " .. type(en))
        end
        local ok, encs = pcall(H.GetAllEncounterInfos or function() end)
        say("GetAllEncounterInfos: " .. (ok and (type(encs) == "table" and (#encs .. " encounter(s); first " .. shape(encs[1])) or type(encs)) or ("error: " .. tostring(encs):sub(1, 90))))
        local e1 = ok and type(encs) == "table" and encs[1]
        local eid = type(e1) == "table" and e1.encounterID
        if eid and H.GetSortedDropsForEncounter then
            local ok2, drops = pcall(H.GetSortedDropsForEncounter, eid)
            say("GetSortedDropsForEncounter: " .. (ok2 and (type(drops) == "table" and (#drops .. " drop(s); first " .. shape(drops[1])) or type(drops)) or ("error: " .. tostring(drops):sub(1, 90))))
            local d1 = ok2 and type(drops) == "table" and drops[1]
            if type(d1) == "table" then
                say("  winner: " .. shape(d1.winner))
                local ri = d1.rollInfos
                if type(ri) == "table" then
                    say("  rollInfos: " .. #ri .. "; first " .. shape(ri[1]))
                    for i = 2, math.min(#ri, 4) do say("  rollInfos[" .. i .. "]: " .. shape(ri[i])) end
                    local st = {}
                    for i, r in ipairs(ri) do st[#st + 1] = format("%d:state=%s roll=%s self=%s win=%s", i, tostring(r.state), tostring(r.roll), tostring(r.isSelf), tostring(r.isWinner)) end
                    say("  " .. table.concat(st, " | "))
                end
                local key = d1.lootListKey
                if key and H.GetSortedInfoForDrop then
                    local ok3, info = pcall(H.GetSortedInfoForDrop, eid, key)
                    say("GetSortedInfoForDrop: " .. (ok3 and shape(info) or ("error: " .. tostring(info):sub(1, 90))))
                end
            end
        end
        return
    end
    if arg == "debug" then
        say("history entries: " .. #(M.cdb.rollLog or {}) .. ", live rolls: " .. (function() local n = 0 for _ in pairs(R.rolls) do n = n + 1 end return n end)()
            .. ", C_LootHistory: " .. type(C_LootHistory) .. ", RollOnLoot: " .. type(RollOnLoot))
        for _, l in ipairs(R.dbg) do say(l) end
        if #R.dbg == 0 then say(L["Nothing received yet: do a group roll first, then repeat the command."]) end
        return
    end
    R.ShowHistory()
end)

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
Loot.Handle("START_LOOT_ROLL", function(self, rollID, rollTime)
    if self.db.roll then R.Start(rollID, rollTime, GetTime()) end
end)
Loot.Handle("CANCEL_LOOT_ROLL", function(self, rollID)
    -- this client fires it as soon as you choose (and when the time is up): the card stays, to show the others' choices and the result
    local roll = R.rolls[rollID]
    if roll then roll.cancelled = true; note("CANCEL_LOOT_ROLL id=" .. tostring(rollID) .. " (card kept)") end
end)
Loot.Handle("CHAT_MSG_LOOT", function(self, msg)
    if type(msg) ~= "string" or (issecretvalue and issecretvalue(msg)) then note("CHAT_MSG_LOOT: unreadable (" .. type(msg) .. ")") return end
    local p = R.ParseMessage(msg)
    if p then
        local roll = R.Apply(p, GetTime())
        note(format("chat %s %s %s -> roll %s", p.kind, tostring(p.name), tostring(p.score), roll and tostring(roll.id) or "none"))
        note("  raw: " .. msg:gsub("|", "||"):sub(1, 150)) -- the line as the game wrote it, | doubled
    end
end)
for _, ev in ipairs({ "LOOT_HISTORY_FULL_UPDATE", "LOOT_HISTORY_ROLL_CHANGED", "LOOT_HISTORY_ROLL_COMPLETE", "LOOT_HISTORY_ENTRY_UPDATE" }) do
    Loot.Handle(ev, function() R.SyncHistory(GetTime()) end)
end

-- what this client's loot history tells us (the newer encounter-based events as well as the old ones): only noted, for /tw rolls debug
for _, ev in ipairs({ "LOOT_HISTORY_UPDATE_ENCOUNTER", "LOOT_HISTORY_UPDATE_DROP", "LOOT_HISTORY_CLEAR_HISTORY", "LOOT_HISTORY_AUTO_SHOW" }) do
    Loot.Handle(ev, function(_, ...)
        note(format("event %s (%d arg)", ev, select("#", ...)))
        R.SyncDrops(GetTime())
    end)
end

-- the game's own roll windows: stop its frame from listening (the usual way for roll replacements)
local hideVanilla = false
local function applyBlizzard()
    if not UIParent then return end
    hideVanilla = M.enabled and M.db.roll and true or false
    -- the client registers the roll events on UIParent or on the container itself depending on its version: handle both
    for _, f in ipairs({ UIParent, GroupLootContainer }) do
        if f and f.RegisterEvent then
            for _, e in ipairs({ "START_LOOT_ROLL", "CANCEL_LOOT_ROLL" }) do
                if hideVanilla then f:UnregisterEvent(e) elseif f == UIParent or f.twWasRegistered then f:RegisterEvent(e) end
            end
        end
    end
    local c = GroupLootContainer
    if c then
        c.twWasRegistered = true
        if not c.twHooked and c.HookScript then -- a roll that slipped through (frame already shown) is hidden at once
            c.twHooked = true
            c:HookScript("OnShow", function(self) if hideVanilla then self:Hide() end end)
        end
        if hideVanilla then c:Hide() end
    end
    for i = 1, 4 do
        local f = _G["GroupLootFrame" .. i]
        if f and hideVanilla then f:Hide() end
    end
end

M:Every(0.04, function() R.Tick(0.04) end)
-- the game asks "this item will bind to you" after a Need / Greed on a bind-on-pickup item
Loot.Handle("CONFIRM_LOOT_ROLL", function(self, rollID, rollType)
    if not (self.db.rollAutoConfirm and ConfirmLootRoll) then return end
    pcall(ConfirmLootRoll, rollID, rollType)
    C_Timer.After(0, function() if StaticPopup_Hide then StaticPopup_Hide("CONFIRM_LOOT_ROLL") end end)
end)

Loot.Hook("enable", function() R.idleOK = false; build(); applyBlizzard(); applyDice() end)
Loot.Hook("option", function() R.idleOK = false; applyBlizzard(); applyDice() end)
Loot.Hook("disable", function()
    applyBlizzard(); applyDice()
    for _, roll in pairs(R.rolls) do release(roll) end
    if frame then frame:Hide() end
end)
