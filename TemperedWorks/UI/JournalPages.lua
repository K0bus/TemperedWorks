local ADDON_NAME, CW = ...
local L = CW.L

-- The two full-width pages of the Journal tab (UI/JournalView.lua owns the tab bar): Home (Heritage dungeon challenges, statistics and
-- the journal's own achievements) and Guides (quest chains such as the Onyxia's Lair attunement, with their progress). Theme widgets only.
local Theme = CW.Theme
local P = {}
CW.JournalPages = P

local CreateFrame, format, ipairs, floor, ceil, max = CreateFrame, string.format, ipairs, math.floor, math.ceil, math.max
local GAP = 10

local function J() return CW.Modules.Get("Journal") end

local function newCard(parent, borderKey)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", borderKey or "border")
    return c
end

local function place(frame, parent, x, y, w, h)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    frame:SetSize(w, h)
end

local function text(parent, size, color, wrap)
    local fs = Theme.CreateFontString(parent, size, color)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(wrap or false)
    return fs
end

----------------------------------------------------------------------
-- Home
----------------------------------------------------------------------
local HERO_H, TILE_H, TIER_H, BADGE_H, BADGE_COLS = 138, 62, 158, 72, 8
local MAX_SEG, MAX_NODE, TODO_ROWS = 17, 8, 4

-- Segmented bar: one block per item, gold when done, green once every block is.
local function newSegBar(parent, h)
    local b = CreateFrame("Frame", nil, parent)
    b:SetHeight(h or 10)
    b.segs = {}
    for i = 1, MAX_SEG do
        local t = b:CreateTexture(nil, "ARTWORK")
        t:SetTexture(Theme.WHITE)
        b.segs[i] = t
    end
    function b:Set(n, total)
        self.n, self.total = n, total
        local w = self:GetWidth()
        if not w or w <= 0 then return end -- drawn when the size is known
        total = max(total, 1)
        local gap = 3
        local sw = (w - gap * (total - 1)) / total
        for i, t in ipairs(self.segs) do
            if i <= total then
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", self, "TOPLEFT", (i - 1) * (sw + gap), 0)
                t:SetSize(sw, self:GetHeight())
                t:SetVertexColor(Theme.Color(i <= n and (n >= total and "done" or "goldBright") or "border"))
                t:Show()
            else
                t:Hide()
            end
        end
    end
    b:SetScript("OnSizeChanged", function(self) if self.total then self:Set(self.n, self.total) end end)
    return b
end

--- Where a Heritage challenge entry opens in the journal: its first instance and, for a wing entry (Library, Lower, East...), the
--- part key of that wing (CW.Legacy.WING_PART), nil otherwise.
function P.EntryTarget(entry)
    local LG = CW.Legacy
    return entry.ids[1], entry.wing and LG and LG.WING_PART and LG.WING_PART[entry.wing] or nil
end

function P.CreateHome(parent, onOpen)
    local H = { tiles = {}, tiers = {}, badges = {}, nodes = {}, links = {} }
    local frame = CreateFrame("Frame", nil, parent)
    H.frame = frame
    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetAllPoints(frame)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    Theme.SmoothScroll(scroll, content, 70)
    H.content = content
    H.hint = Theme.CreateScrollHint(frame)
    local function hintUpdate()
        local range, pos = content:GetHeight() - scroll:GetHeight(), scroll:GetVerticalScroll()
        H.hint:Set(pos < range - 2, pos > 2)
    end
    scroll:SetScript("OnVerticalScroll", hintUpdate)

    -- hero: the percentage and the road of milestones (the three challenges, then every raid that is out)
    local hero = newCard(content)
    H.hero = hero
    hero.title = Theme.CreateTitle(hero, 20, "sand")
    hero.title:SetPoint("TOPLEFT", 18, -14)
    hero.title:SetText(L["Dungeon and raid challenges"])
    hero.sub = text(hero, 12, "muted")
    hero.sub:SetPoint("TOPLEFT", hero.title, "BOTTOMLEFT", 0, -4)
    hero.pct = Theme.CreateTitle(hero, 40, "goldBright")
    hero.pct:SetPoint("TOPRIGHT", -20, -8)
    hero.pct:SetJustifyH("RIGHT")
    hero.cap = text(hero, 11, "muted")
    hero.cap:SetPoint("TOPRIGHT", hero.pct, "BOTTOMRIGHT", 0, -1)
    hero.cap:SetJustifyH("RIGHT")
    for i = 1, MAX_NODE do
        local n = newCard(hero)
        n:SetSize(38, 38)
        n.icon = Theme.CreateIcon(n, "star_empty", 22, "muted")
        n.icon:SetPoint("CENTER", 0, 0)
        n.label = text(hero, 11, "muted")
        n.label:SetPoint("TOP", n, "BOTTOM", 0, -4)
        n.label:SetWidth(120)
        n.label:SetJustifyH("CENTER")
        n.label:SetWordWrap(true)
        n:EnableMouse(true)
        n:SetScript("OnEnter", function(self)
            if not self.tipTitle then return end
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(self.tipTitle, Theme.Color(self.done and "goldBright" or "text"))
            GameTooltip:AddLine(self.tipText, 0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        n:SetScript("OnLeave", function() GameTooltip:Hide() end)
        H.nodes[i] = n
        if i > 1 then
            local l = hero:CreateTexture(nil, "BORDER")
            l:SetTexture(Theme.WHITE)
            l:SetHeight(3)
            l:SetPoint("LEFT", H.nodes[i - 1], "RIGHT", 0, 0)
            l:SetPoint("RIGHT", n, "LEFT", 0, 0)
            H.links[i] = l
        end
    end

    -- four figures
    local TILES = { { "cleared", L["Dungeons cleared"] }, { "quests", L["Dungeon quests"] }, { "perfect", L["Dungeons at 100%"] }, { "raids", L["Raids cleared"] } }
    for i, def in ipairs(TILES) do
        local t = newCard(content)
        t.big = Theme.CreateTitle(t, 22, "goldBright")
        t.big:SetPoint("TOPLEFT", 14, -7)
        t.cap = text(t, 11, "muted")
        t.cap:SetPoint("TOPLEFT", t.big, "BOTTOMLEFT", 0, -1)
        t.cap:SetPoint("RIGHT", t, "RIGHT", -10, 0)
        t.cap:SetText(def[2])
        t.bar = Theme.CreateProgressBar(t, 8, "gold")
        t.bar:SetPoint("BOTTOMLEFT", 14, 7)
        t.bar:SetPoint("BOTTOMRIGHT", -14, 7)
        H.tiles[def[1]] = t
        H.tiles[i] = t
    end

    -- the three Spelunker challenges: a segment per dungeon, and what is still to do
    for i = 1, 3 do
        local c = newCard(content)
        c.title = Theme.CreateTitle(c, 15, "sand")
        c.title:SetPoint("TOPLEFT", 14, -12)
        c.count = Theme.CreateFontString(c, 14, "goldBright")
        c.count:SetPoint("TOPRIGHT", -14, -13)
        c.count:SetJustifyH("RIGHT")
        c.seg = newSegBar(c, 10)
        c.seg:SetPoint("TOPLEFT", 14, -40)
        c.seg:SetPoint("TOPRIGHT", -14, -40)
        c.head = text(c, 10, "muted")
        c.head:SetPoint("TOPLEFT", 14, -62)
        c.win = Theme.CreateTitle(c, 18, "done") -- shown instead of the list once complete
        c.win:SetPoint("CENTER", 0, -22)
        c:EnableMouse(true)
        local function showTodo(self)
            local card = self.todoCard or self
            if not card.todo or #card.todo == 0 then return end
            GameTooltip:SetOwner(card, "ANCHOR_RIGHT")
            GameTooltip:SetText(format(L["%s: still to do"], card.title:GetText() or ""), Theme.Color("goldBright"))
            for _, e in ipairs(card.todo) do GameTooltip:AddLine(e.name, 0.9, 0.9, 0.9) end
            GameTooltip:Show()
        end
        c:SetScript("OnEnter", showTodo)
        c:SetScript("OnLeave", function() GameTooltip:Hide() end)
        c.rows = {}
        for r = 1, TODO_ROWS do
            local b = CreateFrame("Button", nil, c)
            b:SetHeight(16)
            b:SetPoint("TOPLEFT", 12, -(78 + (r - 1) * 17))
            b:SetPoint("TOPRIGHT", -12, -(78 + (r - 1) * 17))
            b.icon = Theme.CreateIcon(b, "chevron_right", 12, "gold")
            b.icon:SetPoint("LEFT", 0, 0)
            b.name = text(b, 12, "text")
            b.name:SetPoint("LEFT", 18, 0)
            b.name:SetPoint("RIGHT", 0, 0)
            b.todoCard = c
            b:SetScript("OnEnter", function(self) self.name:SetTextColor(Theme.Color("goldBright")); showTodo(self) end)
            b:SetScript("OnLeave", function(self) self.name:SetTextColor(Theme.Color("text")); GameTooltip:Hide() end)
            b:SetScript("OnClick", function(self) if self.id and onOpen then onOpen(self.id, self.part) end end)
            c.rows[r] = b
        end
        c.more = text(c, 11, "muted")
        c.more:SetPoint("TOPLEFT", 30, -(78 + TODO_ROWS * 17 + 1))
        H.tiers[i] = c
    end

    -- achievements as badges
    H.trHead = text(content, 11, "gold")
    H.trCount = Theme.CreateFontString(content, 11, "muted")
    H.trCount:SetJustifyH("RIGHT")
    H.trLine = Theme.CreateDivider(content, "border")
    H.note = text(content, 12, "muted", true)
    H.note:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -8)
    H.note:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
    for i, def in ipairs(J().TROPHIES) do
        local t = CreateFrame("Frame", nil, content, "BackdropTemplate")
        Theme.Surface(t, "bgRow", "border")
        t:EnableMouse(true)
        t.def = def
        t.icon = Theme.CreateIcon(t, "star", 24, "goldBright")
        t.icon:SetPoint("TOP", 0, -8)
        t.name = Theme.CreateFontString(t, 11, "sand")
        t.name:SetPoint("TOPLEFT", 4, -36)
        t.name:SetPoint("RIGHT", t, "RIGHT", -4, 0)
        t.name:SetJustifyH("CENTER")
        t.name:SetWordWrap(false)
        t.bar = Theme.CreateProgressBar(t, 8, "gold")
        t.bar:SetPoint("BOTTOMLEFT", 8, 7)
        t.bar:SetPoint("BOTTOMRIGHT", -8, 7)
        t:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.def.name, Theme.Color(self.got and "goldBright" or "text"))
            GameTooltip:AddLine(self.def.desc, 0.8, 0.8, 0.8, true)
            if self.progText then GameTooltip:AddLine(self.progText, 0.7, 0.7, 0.7) end
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", function() GameTooltip:Hide() end)
        H.badges[i] = t
    end

    local nodeCount = 0
    local function placeNodes(w)
        if nodeCount < 1 then return end
        local span = (w - 80) / nodeCount
        for i = 1, nodeCount do
            local n = H.nodes[i]
            n:ClearAllPoints()
            n:SetPoint("CENTER", hero, "BOTTOMLEFT", 40 + (i - 0.5) * span, 50)
            n.label:SetWidth(max(span - 10, 60))
        end
    end

    local function layout(w)
        local y = 0
        place(hero, content, 0, y, w, HERO_H); y = y + HERO_H + GAP
        placeNodes(w)
        local tw = (w - 3 * GAP) / 4
        for i, t in ipairs(H.tiles) do place(t, content, (i - 1) * (tw + GAP), y, tw, TILE_H) end
        y = y + TILE_H + GAP
        local cw = (w - 2 * GAP) / 3
        for i, c in ipairs(H.tiers) do place(c, content, (i - 1) * (cw + GAP), y, cw, TIER_H) end
        y = y + TIER_H + GAP + 6
        H.trHead:ClearAllPoints(); H.trHead:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -y)
        H.trCount:ClearAllPoints(); H.trCount:SetPoint("TOPRIGHT", content, "TOPRIGHT", -4, -y)
        H.trLine:ClearAllPoints()
        H.trLine:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(y + 16)); H.trLine:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -(y + 16))
        y = y + 26
        local bw = (w - (BADGE_COLS - 1) * 8) / BADGE_COLS
        for i, t in ipairs(H.badges) do
            local col, row = (i - 1) % BADGE_COLS, floor((i - 1) / BADGE_COLS)
            place(t, content, col * (bw + 8), y + row * (BADGE_H + 8), bw, BADGE_H)
        end
        y = y + ceil(#H.badges / BADGE_COLS) * (BADGE_H + 8)
        content:SetHeight(y + 4)
        hintUpdate()
    end
    scroll:SetScript("OnSizeChanged", function(_, w) if w and w > 10 then content:SetWidth(w); layout(w) end end)
    H.layout = layout

    local function setTile(t, big, cap, v, goal)
        t.big:SetText(big)
        if cap then t.cap:SetText(cap) end
        t.bar:SetProgress(v or 0, max(goal or 1, 1))
    end


    function H:Refresh()
        local j = J()
        local data, why = j.Data()
        if not data then
            H.note:SetText(j.enabled and (why or "") or L["The journal module is off: turn it on in the settings."])
            content:Hide()
            return
        end
        H.note:SetText("")
        content:Show()
        j.LegacyRefresh()
        if j.QuestieState() == "ready" and not j.index and not j.scanning then j.ScanQuests(function() H:Refresh() end) end
        local s = j.HomeStats()
        j.CheckTrophies(s)
        local challenges = j.Challenges()
        local fromGame = false
        for _, row in ipairs(challenges) do if row.api then fromGame = true end end
        hero.sub:SetText(fromGame and L["Read from the game's Heritage challenges."] or L["Counted from your own clears: the game's challenges could not be read."])
        hero.pct:SetText(format("%d%%", s.maxPoints > 0 and floor(s.points * 100 / s.maxPoints) or 0))
        hero.cap:SetText(format(L["%d of %d Heritage points"], s.points, s.maxPoints))

        -- the road: three challenges, then the raids that are out
        local road = {}
        for _, row in ipairs(challenges) do
            road[#road + 1] = { label = row.name, done = row.done, tip = format(L["Heritage challenge: clear its %d dungeons (%d done). 1 Heritage point."], row.total, row.n) }
        end
        for _, inst in ipairs(data.instances) do
            if inst.raid and j.RaidListed(inst) then
                road[#road + 1] = { label = j.Name(inst), done = j.IsCleared(inst), tip = format(L["Heritage challenge: defeat the %d bosses of the raid. 1 Heritage point."], #inst.bosses) }
            end
        end
        nodeCount = math.min(#road, MAX_NODE)
        for i = 1, MAX_NODE do
            local n, r = H.nodes[i], road[i]
            n:SetShown(r ~= nil and i <= nodeCount); n.label:SetShown(r ~= nil and i <= nodeCount)
            if H.links[i] then H.links[i]:SetShown(r ~= nil and i <= nodeCount) end
            if r and i <= nodeCount then
                n.icon:SetTexture(Theme.IconPath(r.done and "star" or "star_empty"))
                n.icon:SetVertexColor(Theme.Color(r.done and "goldBright" or "muted"))
                n.label:SetText(r.label)
                n.tipTitle, n.tipText, n.done = r.label, r.tip, r.done
                n.label:SetTextColor(Theme.Color(r.done and "sand" or "muted"))
                Theme.SetBorderColor(n, r.done and "gold" or "border")
                if H.links[i] then H.links[i]:SetVertexColor(Theme.Color(r.done and road[i - 1].done and "goldBright" or "border")) end
            end
        end
        if scroll:GetWidth() and scroll:GetWidth() > 10 then placeNodes(scroll:GetWidth()) end

        setTile(H.tiles.cleared, format("%d/%d", s.cleared, s.dungeons), nil, s.cleared, s.dungeons)
        if s.hasQuests then
            setTile(H.tiles.quests, format("%d/%d", s.questsDone, s.questsTotal), L["Dungeon quests"], s.questsDone, s.questsTotal)
        else
            setTile(H.tiles.quests, "-", j.scanning and L["Searching for more quests..."] or L["Dungeon quests (needs Questie)"], 0, 1)
        end
        setTile(H.tiles.perfect, s.hasQuests and format("%d/%d", s.perfect, s.perfectOf) or "-", nil, s.perfect, s.perfectOf)
        setTile(H.tiles.raids, format("%d/%d", s.raidsCleared, s.raids), nil, s.raidsCleared, s.raids)

        for i, c in ipairs(H.tiers) do
            local row = challenges[i]
            c:SetShown(row ~= nil)
            if row then
                c.title:SetText(row.name)
                c.count:SetText(format("%d/%d", row.n, row.total))
                c.seg:Set(row.n, row.total)
                Theme.SetBorderColor(c, row.done and "gold" or "border")
                c.win:SetShown(row.done)
                c.win:SetText(L["Complete!"])
                local todo = {}
                for r, e in ipairs(row.entries) do
                    if not e.done then
                        local id, part = P.EntryTarget(row.tier.dungeons[r])
                        todo[#todo + 1] = { name = e.name, id = id, part = part }
                    end
                end
                c.todo = todo
                c.head:SetText(row.done and "" or CW.Upper(L["Still to do"]))
                for r, b in ipairs(c.rows) do
                    local e = todo[r]
                    b:SetShown(e ~= nil and not row.done)
                    if e then b.id, b.part = e.id, e.part; b.name:SetText(e.name) end
                end
                c.more:SetText(#todo > TODO_ROWS and format(L["and %d more (hover for the list)"], #todo - TODO_ROWS) or "")
            end
        end

        local got, n = j.db.trophies or {}, 0
        for _, t in ipairs(H.badges) do
            local v, goal, ok = j.TrophyState(t.def, s, got)
            local needsQ = t.def.quests and not s.hasQuests
            if needsQ and not got[t.def.key] then ok = false end
            if ok then n = n + 1 end
            t.got = ok
            t.name:SetText(t.def.name)
            t.name:SetTextColor(Theme.Color(ok and "sand" or "muted"))
            t.icon:SetTexture(Theme.IconPath(ok and "star" or "star_empty"))
            t.icon:SetVertexColor(Theme.Color(ok and "goldBright" or "muted"))
            t.bar:SetShown(not ok)
            if not ok then t.bar:SetProgress(needsQ and 0 or math.min(v, goal), goal) end
            t.progText = ok and nil or (needsQ and L["Needs Questie"] or format("%d/%d", math.min(v, goal), goal))
            Theme.SetBorderColor(t, ok and "gold" or "border")
            t:SetAlpha(ok and 1 or 0.8)
        end
        H.trHead:SetText(CW.Upper(L["Achievements"]))
        H.trCount:SetText(format("%d/%d", n, #H.badges))
        if scroll:GetWidth() and scroll:GetWidth() > 10 then content:SetWidth(scroll:GetWidth()); layout(scroll:GetWidth()) end
    end
    return H
end

----------------------------------------------------------------------
-- Guides
----------------------------------------------------------------------
local LEFT_W, STEP_H, GUIDE_H = 260, 96, 64
local STATE_ICON = { done = { "check", "done" }, log = { "pin", "goldBright" }, part = { "pin", "gold" }, todo = { "star_empty", "muted" } }
local NODE = 22 -- the round marker on the line

-- A step of the vertical timeline: a line down the left, a marker on it, the text beside it. Clicking shows where to go (Questie).
local function newStepRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetTexture(Theme.WHITE)
    r.hl:SetPoint("TOPLEFT", 36, -2)
    r.hl:SetPoint("BOTTOMRIGHT", 0, 6)
    r.hl:SetVertexColor(Theme.Color("goldDim"))
    r.hl:Hide()
    r.line = r:CreateTexture(nil, "BORDER")
    r.line:SetTexture(Theme.WHITE)
    r.line:SetWidth(2)
    r.nodeBg = r:CreateTexture(nil, "ARTWORK")
    r.nodeBg:SetTexture(Theme.WHITE)
    r.nodeBg:SetSize(NODE, NODE)
    r.nodeBg:SetPoint("TOPLEFT", 9, -4)
    r.nodeBg:SetVertexColor(Theme.Color("bg"))
    r.icon = Theme.CreateIcon(r, "check", 16, "done", "OVERLAY")
    r.icon:SetPoint("CENTER", r.nodeBg, "CENTER", 0, 0)
    r.title = Theme.CreateFontString(r, 13, "sand")
    r.title:SetPoint("TOPLEFT", 44, -5)
    r.title:SetPoint("RIGHT", r, "RIGHT", -70, 0)
    r.title:SetWordWrap(false)
    r.tag = Theme.CreateFontString(r, 11, "goldBright")
    r.tag:SetPoint("TOPRIGHT", -10, -7)
    r.tag:SetJustifyH("RIGHT")
    r.where = text(r, 11, "gold")
    r.where:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -3)
    r.where:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.note = text(r, 11, "text", true)
    r.note:SetPoint("TOPLEFT", r.where, "BOTTOMLEFT", 0, -3)
    r.note:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r.note:SetHeight(28)
    r.note:SetMaxLines(2)
    r.obj = text(r, 11, "goldBright")
    r.obj:SetPoint("TOPLEFT", r.note, "BOTTOMLEFT", 0, -2)
    r.obj:SetPoint("RIGHT", r, "RIGHT", -10, 0)
    r:SetScript("OnEnter", function(self)
        self.hl:Show()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Click to show where to go."])
        GameTooltip:AddLine(L["Shift-click: set a waypoint. Needs Questie."], 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function(self) self.hl:Hide(); GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self)
        if self.item then J().StepGo(self.item.step, IsShiftKeyDown()) end
    end)
    return r
end

local function bindStep(r, row)
    local step = row.step
    local j = J()
    local ic = STATE_ICON[row.state]
    local done = row.state == "done"
    r.icon:SetTexture(Theme.IconPath(ic[1]))
    r.icon:SetVertexColor(Theme.Color(ic[2]))
    r.line:ClearAllPoints()
    r.line:SetPoint("TOPLEFT", r, "TOPLEFT", 19, row.index == 1 and -(4 + NODE / 2) or 0)
    if row.last then r.line:SetPoint("BOTTOMLEFT", r, "TOPLEFT", 19, -(4 + NODE / 2)) else r.line:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 19, 0) end
    r.line:SetVertexColor(Theme.Color(done and "done" or "border"))
    r.title:SetText(format("%d. %s", row.index, j.QuestTitle(step.q[1], step.title)))
    r.title:SetTextColor(Theme.Color(done and "muted" or row.next and "goldBright" or "sand"))
    r.where:SetText(step.where)
    r.note:SetText(step.note)
    r.note:SetTextColor(Theme.Color(done and "muted" or "text"))
    local objs, parts = j.StepObjectives(step), {}
    for _, o in ipairs(objs) do parts[#parts + 1] = (o.finished and Theme.Hex("done") or "") .. o.text .. (o.finished and "|r" or "") end
    r.obj:SetText(table.concat(parts, "   "))
    local tag = ""
    if #step.q > 1 and not done then tag = format("%d/%d", row.n, #step.q) end
    if row.next then tag = (tag ~= "" and (tag .. "  ") or "") .. CW.Upper(L["Next"]) end
    r.tag:SetText(tag)
end

local function newGuideRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r.card = newCard(r)
    r.card:SetPoint("TOPLEFT", 0, 0)
    r.card:SetPoint("BOTTOMRIGHT", 0, 4)
    r.name = Theme.CreateFontString(r.card, 13, "sand")
    r.name:SetPoint("TOPLEFT", 12, -10)
    r.name:SetPoint("RIGHT", r.card, "RIGHT", -12, 0)
    r.name:SetWordWrap(false)
    r.bar = Theme.CreateProgressBar(r.card, 8, "gold")
    r.bar:SetPoint("BOTTOMLEFT", 12, 12)
    r.bar:SetPoint("BOTTOMRIGHT", -12, 12)
    r:SetScript("OnClick", function(self) if self.guide then P.guide = self.guide; P.guides:Refresh() end end)
    return r
end

function P.CreateGuides(parent)
    local G = { side = nil }
    P.guides = G
    local frame = CreateFrame("Frame", nil, parent)
    G.frame = frame
    local LG = CW.Legacy

    local left = CreateFrame("Frame", nil, frame)
    left:SetPoint("TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", 0, 0)
    left:SetWidth(LEFT_W)
    G.guideList = CW.VirtualList.Create(left, GUIDE_H, newGuideRow, function(r, g)
        r.guide = g
        r.name:SetText(g.name)
        local _, done = J().GuideSteps(g, G.side or J().Side())
        local total = #g[G.side or J().Side()]
        r.bar:SetProgress(done, total)
        Theme.SetBorderColor(r.card, g == P.guide and "gold" or "border")
    end)
    G.guideList.frame:SetAllPoints(left)

    local right = CreateFrame("Frame", nil, frame)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 14, 0)
    right:SetPoint("BOTTOMRIGHT", 0, 0)
    local head = newCard(right)
    head:SetPoint("TOPLEFT", 0, 0)
    head:SetPoint("TOPRIGHT", 0, 0)
    head:SetHeight(150)
    head.title = Theme.CreateTitle(head, 18, "goldBright")
    head.title:SetPoint("TOPLEFT", 14, -12)
    head.count = Theme.CreateFontString(head, 13, "text")
    head.count:SetPoint("TOPLEFT", head.title, "BOTTOMLEFT", 0, -6)
    head.bar = Theme.CreateProgressBar(head, 10, "gold")
    head.bar:SetPoint("TOPLEFT", head.count, "BOTTOMLEFT", 0, -6)
    head.bar:SetPoint("RIGHT", head, "RIGHT", -14, 0)
    head.amulet = Theme.CreateFontString(head, 12, "text")
    head.amulet:SetPoint("TOPLEFT", head.bar, "BOTTOMLEFT", 0, -8)
    head.intro = text(head, 11, "muted", true)
    head.intro:SetPoint("TOPLEFT", head.amulet, "BOTTOMLEFT", 0, -6)
    head.intro:SetPoint("RIGHT", head, "RIGHT", -14, 0)
    head.intro:SetPoint("BOTTOM", head, "BOTTOM", 0, 8)
    G.sideBtns = {}
    for i, side in ipairs({ "Alliance", "Horde" }) do
        local b = Theme.CreateButton(head, 86, 22, side == "Alliance" and L["Alliance"] or L["Horde"])
        b:SetPoint("TOPRIGHT", head, "TOPRIGHT", -14 - (2 - i) * 92, -12)
        b:SetScript("OnClick", function() G.side = side; G:Refresh(true) end)
        G.sideBtns[side] = b
    end
    G.steps = CW.VirtualList.Create(right, STEP_H, newStepRow, bindStep)
    G.steps.frame:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -10)
    G.steps.frame:SetPoint("BOTTOMRIGHT", 0, 0)

    function G:Refresh(scrollNext)
        local j = J()
        P.guide = P.guide or LG.GUIDES[1]
        local g = P.guide
        local side = G.side or j.Side()
        G.side = side
        G.guideList:SetItems(LG.GUIDES, true)
        local rows, done = j.GuideSteps(g, side)
        if rows[#rows] then rows[#rows].last = true end
        head.title:SetText(g.name)
        head.count:SetText(format(L["%d of %d steps done"], done, #rows))
        head.bar:SetProgress(done, max(#rows, 1))
        local have = (GetItemCount and GetItemCount(g.amulet) or 0) > 0
        local seal = (GetItemCount and GetItemCount(g.seal) or 0) > 0
        head.amulet:SetText(format("%s%s|r   %s%s|r", Theme.Hex(have and "done" or "muted"),
            have and L["Drakefire Amulet: in your bags"] or L["Drakefire Amulet: not yet"], Theme.Hex(seal and "done" or "muted"),
            seal and L["Seal of Ascension: in your bags"] or L["Seal of Ascension: not in your bags"]))
        head.intro:SetText(table.concat(g.intro, "\n"))
        for s, b in pairs(G.sideBtns) do b.text:SetTextColor(Theme.Color(s == side and "goldBright" or "text")) end
        G.steps:SetItems(rows, true)
        if scrollNext then for i, row in ipairs(rows) do if row.next then G.steps:ScrollTo(i) break end end end
    end
    return G
end

-- Quests turned in and bags change while a page is open: redraw it (once, shortly after the last event).
local pending
function P.Changed()
    if pending then return end
    pending = true
    C_Timer.After(0.5, function()
        pending = false
        local V = CW.JournalView
        if V and V.IsShown and V:IsShown() then V:RefreshPage() end
    end)
end
