local ADDON_NAME, CW = ...
local L = CW.L

-- Equipment tab of the Advisor window. For now one section, the Tier 0.5 questline (Dungeon Set 2); sub-tabs:
--   Quest chain  the 29 steps in three parts, lit by your own quest log (done / next)
--   Materials    what the chain asks for, with what is in your bags
--   Rewards      the pieces of your class (pick another one), the set bonuses
--   Tips         tips, what is still unknown, a FAQ that unfolds
-- Facts: Data/Equipment.lua. Texts: Data/EquipmentText.lua (generated, hand-editable).
local Theme = CW.Theme
local V = {}
CW.EquipmentView = V

local CreateFrame, ipairs, pairs, format, floor, max, min = CreateFrame, ipairs, pairs, string.format, math.floor, math.max, math.min
local PG = CW.LevelingView.Page
local sub, pages = nil, {}
local chips = {}
V.mode, V.open = "chain", {}

local CLASSES = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }
local SLOTS = { L["Bracers"], L["Belt and gloves"], L["Boots, legs and shoulders"], L["Helm and chest"] }
V.CLASSES = CLASSES

----------------------------------------------------------------------
-- Pure helpers (also used by the tests)
----------------------------------------------------------------------
local function flagged(id)
    local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, id)
    return ok and done == true
end

--- True when the step's quest (any of its ids: Forever re-numbered a few) is turned in.
function V.StepDone(step)
    for _, id in ipairs(step.q) do if flagged(id) then return true end end
    return false
end

--- Done count, total, and the index of the step to do next (nil when all done). Steps are in order: the next one is the first not done.
function V.Progress(steps)
    local done, nextAt = 0, nil
    for i, s in ipairs(steps) do
        if V.StepDone(s) then done = done + 1 elseif not nextAt then nextAt = i end
    end
    return done, #steps, nextAt
end

--- How many of a material (any of its item ids) are in your bags and bank.
function V.Have(mat)
    local n = 0
    for _, id in ipairs(mat.ids) do n = n + (C_Item.GetItemCount(id, true) or 0) end
    return n
end

--- Class token of the player.
function V.PlayerClass()
    local _, token = UnitClass("player")
    return token
end

local function className(token)
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token]) or token:sub(1, 1) .. token:sub(2):lower()
end

local function names(items)
    local out = {}
    for _, it in ipairs(items) do out[#out + 1] = CW.GameItem(it[1], it[2]) end
    return table.concat(out, ", ")
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local LAYOUT = {}
local E, T = CW.Equipment, CW.EquipmentText

function LAYOUT.chain(pg)
    local steps = E.steps
    local done, total, nextAt = V.Progress(steps)
    local level = UnitLevel("player") or 0
    local y = PG.para(pg, 0, T.intro)
    y = PG.cell(pg, y, { badge = format("%d/%d", done, total), title = L["Your progress"],
        text = level < E.level and format(L["The quests need level %d (you are level %d)."], E.level, level) or (nextAt and format(L["Next: step %d"], nextAt) or L["Questline complete."]),
        bar = total > 0 and done / total or 0 })
    y = PG.para(pg, y, T.how)
    y = PG.para(pg, y, T.keep, "orange")
    for p, part in ipairs(T.parts) do
        y = PG.label(pg, y + 4, format(L["Part %d: %s"], p, part.title))
        y = PG.para(pg, y, part.intro)
        for i, s in ipairs(steps) do
            if s.part == p then
                local isDone = V.StepDone(s)
                local st = T.steps[i]
                y = PG.cell(pg, y, { badge = tostring(s.n), title = s.name, text = st.where .. "\n" .. Theme.Hex("muted") .. st.todo .. "|r",
                    right = isDone and L["Done"] or (nextAt == i and L["Next"] or nil), hl = nextAt == i, dim = isDone })
            end
        end
        if p == 1 then
            y = PG.label(pg, y + 4, L["Who is where"])
            for _, g in ipairs(T.givers) do y = PG.cell(pg, y, { title = g.name, text = g.where .. "\n" .. Theme.Hex("muted") .. g.text .. "|r" }) end
            y = PG.cell(pg, y, { title = L["How to collect ectoplasm quickly"], text = T.ectoplasm })
        elseif p == 2 then
            y = PG.cell(pg, y, { title = L["Ysida and the Baron run"], text = T.baron })
            y = PG.cell(pg, y, { title = L["The challenge in the Ring of Law"], text = T.ring })
        else
            y = PG.cell(pg, y, { title = L["Three Kings of Flame and the new Executor Asharell"], text = T.kings })
            y = PG.label(pg, y + 4, L["Components of Importance"])
            y = PG.para(pg, y, T.componentsIntro)
            for _, c in ipairs(T.components) do y = PG.cell(pg, y, { title = CW.GameItem(c.item, c.name), text = c.where, tip = c.item }) end
            y = PG.label(pg, y + 4, L["Summoning the amulet bosses"])
            y = PG.para(pg, y, T.summonsIntro)
            for _, s in ipairs(T.summons) do y = PG.cell(pg, y, { title = s.boss, text = s.dungeon .. "\n" .. Theme.Hex("muted") .. s.room .. "|r" }) end
            y = PG.cell(pg, y, { title = L["How to beat Lord Valthalak"], text = T.valthalak })
        end
    end
    PG.finish(pg, y)
end

function LAYOUT.materials(pg)
    local y = PG.para(pg, 0, T.needsNote)
    y = PG.label(pg, y, L["Before you start"])
    for _, n in ipairs(T.needs) do y = PG.cell(pg, y, { text = n }) end
    y = PG.label(pg, y + 4, L["Materials of the whole chain"])
    for i, m in ipairs(E.materials) do
        local have, tx = V.Have(m), T.materials[i]
        local enough = m.n > 0 and have >= m.n
        local names = {}
        for _, it in ipairs(m.ids) do names[#names + 1] = CW.GameItem(it, E.names[it]) end
        y = PG.cell(pg, y, { title = table.concat(names, " / "), text = format("%s\n%s%s|r", tx.how, Theme.Hex("muted"), tx.quest), tip = m.ids[1],
            right = m.n > 0 and format("%d / %d", have, m.n) or L["Several"], bar = m.n > 0 and min(1, have / m.n) or nil, dim = enough })
    end
    PG.finish(pg, y)
end

function LAYOUT.rewards(pg)
    local token = V.class or V.PlayerClass() or CLASSES[1]
    local set = E.classes[token]
    local y = PG.para(pg, 0, T.rewardsIntro)
    y = PG.label(pg, y, set.set)
    for _, row in ipairs(set.rows) do
        local lines = {}
        for s = 1, 4 do lines[#lines + 1] = format("%s%s:|r %s", Theme.Hex("muted"), SLOTS[s], names(row[s + 1])) end
        y = PG.cell(pg, y, { title = row[1], text = table.concat(lines, "\n") })
    end
    y = PG.cell(pg, y, { title = L["Another version of a piece"], text = T.otherSpecs })
    local b = T.bonuses[token]
    if b then
        y = PG.label(pg, y + 4, L["Set bonuses"])
        y = PG.para(pg, y, T.bonusIntro)
        y = PG.cell(pg, y, { badge = L["3 pieces"], text = b.b3 })
        y = PG.cell(pg, y, { badge = L["4 pieces"], text = b.b4 })
        y = PG.cell(pg, y, { badge = L["6 pieces"], text = b.b6 })
        y = PG.para(pg, y, T.bonusNote)
    end
    y = PG.cell(pg, y, { title = L["Brazier of Invocation"], text = T.brazier })
    y = PG.cell(pg, y, { title = L["Legacy Point"], text = T.legacy })
    PG.finish(pg, y)
end

function LAYOUT.tips(pg)
    local y = PG.label(pg, 0, L["Tips"])
    for _, t in ipairs(T.tips) do y = PG.cell(pg, y, { text = t }) end
    y = PG.label(pg, y + 4, L["Still unknown"])
    for _, t in ipairs(T.unknown) do y = PG.cell(pg, y, { text = t }) end
    y = PG.label(pg, y + 4, L["Questions"])
    for i, q in ipairs(T.faq) do
        local open = V.open[i]
        y = PG.cell(pg, y, { title = q.q, text = open and q.a or nil, chev = open and "down" or "right", hl = open,
            click = function() V.open[i] = not V.open[i] or nil; V:Layout() end })
    end
    PG.finish(pg, y)
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
local CHIP_H, CHIP_ROW = 24, 24 + 8

local function paintChips()
    local cur = V.class or V.PlayerClass() or CLASSES[1]
    for token, c in pairs(chips) do
        local on = token == cur
        c.label:SetTextColor(Theme.Color(on and "gold" or "muted"))
        Theme.SetBorderColor(c, on and "gold" or "border")
    end
end

local function placeChips(w)
    local gap = 4
    local cw = floor((w - (#CLASSES - 1) * gap) / #CLASSES)
    for i, token in ipairs(CLASSES) do
        local c = chips[token]
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", (i - 1) * (cw + gap), 0)
        c:SetSize(cw, CHIP_H)
    end
end

function V:Create(parent, pad, anchorTop)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f
    sub = Theme.CreateSubTabs(f, { { id = "chain", label = L["Quest chain"] }, { id = "materials", label = L["Materials"] },
        { id = "rewards", label = L["Rewards"] }, { id = "tips", label = L["Tips"] } },
        function(id) V.mode = id; V:Refresh() end)
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 0, -(sub.height + 6))
    bar:SetPoint("TOPRIGHT", 0, -(sub.height + 6))
    bar:SetHeight(CHIP_H)
    self.chipBar = bar
    for _, token in ipairs(CLASSES) do
        local c = CreateFrame("Button", nil, bar, "BackdropTemplate")
        Theme.ApplyBackdrop(c, "bgRow", "border")
        c.label = Theme.CreateFontString(c, 11, "muted")
        c.label:SetPoint("LEFT", 4, 0)
        c.label:SetPoint("RIGHT", -4, 0)
        c.label:SetWordWrap(false)
        c.label:SetText(className(token))
        c:SetScript("OnClick", function() V.class = token; V:Refresh() end)
        chips[token] = c
    end
    bar:SetScript("OnSizeChanged", function(_, w) placeChips(w) end)
    placeChips(900)
    for id in pairs(LAYOUT) do pages[id] = PG.new(f, sub.height + 8 + (id == "rewards" and CHIP_ROW or 0), function() V:Layout() end) end
    sub:SetActive(V.mode)
    return f
end

function V:Refresh()
    if not self.frame then return end
    sub:SetActive(V.mode)
    for id, pg in pairs(pages) do pg.scroll:SetShown(id == V.mode) end
    self.chipBar:SetShown(V.mode == "rewards")
    paintChips()
    V:Layout()
end

function V:Layout()
    if not self.frame then return end
    local pg = pages[V.mode]
    if pg then LAYOUT[V.mode](PG.begin(pg)) end
end

--- Item names and bag counts arrive late: redraw once they have.
function V:Dirty()
    if not (self.frame and self.frame:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Layout() end)
end
