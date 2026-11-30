local ADDON_NAME, CW = ...
local L = CW.L

-- Group loot: a clean (borderless) window replacing the game's roll windows. One card per item: Need / Greed / Disenchant /
-- Pass, who rolled what and their score, a rolling die for your own roll, and an animated winner. Votes come from
-- C_LootHistory when the client has it (R.SyncHistory) and, always, from the roll chat lines (R.Message).
local Theme, HUD, Loot = CW.Theme, CW.HUD, CW.Loot
local format, floor, random, sin, min, max = string.format, math.floor, math.random, math.sin, math.min, math.max
local M = Loot.mod

local R = { rolls = {}, active = {}, pool = {} }
Loot.Roll = R

local WIDTH, HEAD, BTN_ROW, ROW_H, MAX_ROWS, GAP = 320, 48, 34, 16, 8, 6
local BTN = 28 -- choice icon buttons
local LOG_MAX = 50
-- the game's own group-loot icons (referenced by path, not copied): dice, coin, disenchant, pass
local CHOICE_ICON = { need = "Interface\\Buttons\\UI-GroupLoot-Dice-Up", greed = "Interface\\Buttons\\UI-GroupLoot-Coin-Up",
    de = "Interface\\Buttons\\UI-GroupLoot-DE-Up", pass = "Interface\\Buttons\\UI-GroupLoot-Pass-Up" }
local PRIO = { need = 3, greed = 2, de = 1 }
local TYPES = { need = 1, greed = 2, de = 3, pass = 0 } -- RollOnLoot / C_LootHistory roll types
local BY_TYPE = { [1] = "need", [2] = "greed", [3] = "de", [0] = "pass" }
local CHOICE_COLOR = { need = "green", greed = "yellow", de = "orange", pass = "grey" }

local function choiceLabel(c)
    return c == "need" and L["Need"] or c == "greed" and L["Greed"] or c == "de" and L["Disenchant"] or c == "pass" and L["Pass"] or ""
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
        out[#out + 1] = { name = name, choice = v.choice, score = v.score, winner = roll.winner == name }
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
    if not (H and H.GetNumItems and H.GetItem and H.GetPlayerInfo) then return end
    for i = 1, H.GetNumItems() do
        local rollID, _, numPlayers, isDone = H.GetItem(i)
        local roll = rollID and R.rolls[rollID]
        if roll then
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
    c.hit:SetScript("OnEnter", function() if c.roll and itemTooltip(c.hit, c.roll.link) then GameTooltip:Show() end end)
    c.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- the die: a square that spins and flips numbers while it rolls
    c.die = CreateFrame("Frame", nil, c)
    c.die:SetSize(34, 34); c.die:SetPoint("TOPRIGHT", -10, -8)
    c.die.tex = c.die:CreateTexture(nil, "BACKGROUND"); c.die.tex:SetAllPoints(); c.die.tex:SetColorTexture(Theme.Color("goldDim"))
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
    c.chosen = Theme.CreateFontString(c, 11, "muted"); c.chosen:SetPoint("TOPLEFT", 10, -HEAD - 6)
    c.rows = {}
    for i = 1, MAX_ROWS do
        local r = { name = Theme.CreateFontString(c, 11, "text"), choice = Theme.CreateFontString(c, 11, "muted"), score = Theme.CreateFontString(c, 11, "text") }
        local y = -(HEAD + BTN_ROW + (i - 1) * ROW_H)
        r.name:SetPoint("TOPLEFT", 10, y); r.name:SetWidth(150); r.name:SetWordWrap(false)
        r.choice:SetPoint("TOPLEFT", 165, y)
        r.score:SetPoint("TOPRIGHT", -10, y); r.score:SetJustifyH("RIGHT")
        r.star = Theme.CreateIcon(c, "star", 11, "goldBright"); r.star:SetPoint("TOPRIGHT", -44, y - 2); r.star:Hide()
        r.disp, r.alpha = 0, 0
        c.rows[i] = r
    end
    return c
end

local function layout()
    local y = 0
    for _, c in ipairs(R.active) do
        c:ClearAllPoints(); c:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -y)
        y = y + c.height + GAP
    end
    if frame then frame:SetHeight(max(y, 40)) end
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
    if RollOnLoot then RollOnLoot(roll.id, TYPES[kind]) end
    if roll.card and kind ~= "pass" and M.db.animations then startSpin(roll.card, GetTime()) end
end

--- A roll starts (START_LOOT_ROLL): create its card.
function R.Start(rollID, rollTime, now)
    if R.rolls[rollID] then return R.rolls[rollID] end
    local icon, name, count, quality, _, canNeed, canGreed, canDE = GetLootRollItemInfo(rollID)
    local link = GetLootRollItemLink and GetLootRollItemLink(rollID) or name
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
    c.die:Hide()
    for _, r in ipairs(c.rows) do r.disp, r.alpha = 0, 0 end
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
            die.num:SetText(tostring(c.dieFinal or "")); if die.tex.SetRotation then die.tex:SetRotation(0) end; die:SetSize(34, 34)
        else
            if now - (c.lastFlip or 0) > 0.06 then c.lastFlip = now; die.num:SetText(tostring(random(1, 100))) end
            if die.tex.SetRotation then die.tex:SetRotation(((now - c.spinFrom) * 9) % (2 * math.pi)) end
            local s = 34 + 5 * sin((now - c.spinFrom) * 14); die:SetSize(s, s)
        end
    elseif c.dieFinal then
        die.num:SetText(tostring(c.dieFinal)); die:Show()
    end
    -- the winner pulses on the accent bar
    if roll.done and roll.winner == roll.myName then c.accent:SetAlpha(0.55 + 0.45 * sin(now * 5)) else c.accent:SetAlpha(1) end
    -- voters
    local n = min(#ranked, MAX_ROWS)
    for i, r in ipairs(c.rows) do
        local v = ranked[i]
        if i > n then
            for _, fs in ipairs({ r.name, r.choice, r.score }) do fs:Hide() end
            r.star:Hide(); r.alpha = 0
        else
            r.alpha = min(1, r.alpha + dt * 5)
            local target = v.score or 0
            r.disp = r.disp + (target - r.disp) * min(1, dt * 9)
            local mineRow = v.name == roll.myName
            r.name:SetText(v.name); r.choice:SetText(choiceLabel(v.choice))
            r.score:SetText(v.score and tostring(floor(r.disp + 0.5)) or "")
            r.name:SetTextColor(Theme.Color(v.winner and "goldBright" or mineRow and "sand" or "text"))
            r.choice:SetTextColor(Theme.Color(CHOICE_COLOR[v.choice] or "muted"))
            r.score:SetTextColor(Theme.Color(v.winner and "goldBright" or "text"))
            r.star:SetShown(v.winner and true or false)
            local fade = (roll.done and not v.winner) and 0.4 or 1 -- losers recede
            for _, fs in ipairs({ r.name, r.choice, r.score }) do fs:SetAlpha(r.alpha * fade); fs:Show() end
            r.star:SetAlpha(r.alpha)
            local y = -(HEAD + BTN_ROW + (i - 1) * ROW_H)
            r.name:SetPoint("TOPLEFT", 10, y); r.choice:SetPoint("TOPLEFT", 165, y); r.score:SetPoint("TOPRIGHT", -10, y)
        end
    end
    local h = HEAD + BTN_ROW + n * ROW_H + 6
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
    for _, r in ipairs(c.rows) do r.disp, r.alpha = 0, 0 end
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
CW.Modules.RegisterCommand(M, "rolls", function() R.ShowHistory() end)

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------
Loot.Handle("START_LOOT_ROLL", function(self, rollID, rollTime)
    if self.db.roll then R.Start(rollID, rollTime, GetTime()) end
end)
Loot.Handle("CANCEL_LOOT_ROLL", function(self, rollID)
    local roll = R.rolls[rollID]
    if roll and not roll.done then release(roll) end
end)
Loot.Handle("CHAT_MSG_LOOT", function(self, msg)
    local p = R.ParseMessage(msg)
    if p then R.Apply(p, GetTime()) end
end)
for _, ev in ipairs({ "LOOT_HISTORY_FULL_UPDATE", "LOOT_HISTORY_ROLL_CHANGED", "LOOT_HISTORY_ROLL_COMPLETE", "LOOT_HISTORY_ENTRY_UPDATE" }) do
    Loot.Handle(ev, function() R.SyncHistory(GetTime()) end)
end

-- the game's own roll windows: stop its frame from listening (the usual way for roll replacements)
local function applyBlizzard()
    if not UIParent then return end
    if M.enabled and M.db.roll and M.db.hideBlizzardRoll then
        UIParent:UnregisterEvent("START_LOOT_ROLL"); UIParent:UnregisterEvent("CANCEL_LOOT_ROLL")
    else
        UIParent:RegisterEvent("START_LOOT_ROLL"); UIParent:RegisterEvent("CANCEL_LOOT_ROLL")
    end
end

M:Every(0.04, function() R.Tick(0.04) end)
Loot.Hook("enable", function() R.idleOK = false; build(); applyBlizzard() end)
Loot.Hook("option", function() R.idleOK = false; applyBlizzard() end)
Loot.Hook("disable", function()
    applyBlizzard()
    for _, roll in pairs(R.rolls) do release(roll) end
    if frame then frame:Hide() end
end)
