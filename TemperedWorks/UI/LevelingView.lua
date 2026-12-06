local ADDON_NAME, CW = ...
local L = CW.L

-- Leveling 1-60, inside the Advisor window's "Leveling" tab. Five sub-tabs, each a scrolling page of cards:
--   Now         where to level right now (the Advisor's live zones and dungeons, with a map button)
--   Zones       the route by level for your faction, then the zones both factions share; the row for your level is lit
--   Dungeons    every dungeon from 13 to 60: when to run it, the quest XP for your faction, a one-line verdict
--   Experience  the 1-60 curve with your level on it, where the XP comes from, the bonuses that stack
--   Tips        tips, how long it takes, and a FAQ that unfolds
-- Facts: Data/Leveling.lua. Texts: Data/LevelingGuide.lua (generated). Names of zones and dungeons are localized there.
local Theme = CW.Theme
local V = {}
CW.LevelingView = V

local CreateFrame, ipairs, format, floor, max, min = CreateFrame, ipairs, string.format, math.floor, math.max, math.min
local GAP, BADGE_W, SIDE_W, XP_MAX = 6, 86, 170, 170000
local sub, status, pages = nil, nil, {}
V.mode, V.open = "zones", {}

local function horde() return UnitFactionGroup and UnitFactionGroup("player") == "Horde" end
V.faction = horde() and "horde" or "alliance"

local function thousands(n)
    local s = tostring(n)
    while true do
        local r, k = s:gsub("^(-?%d+)(%d%d%d)", "%1 %2")
        s = r
        if k == 0 then return s end
    end
end

-- the game's item quality colours (grey, white, green, blue, purple, orange): fixed by the game, not by our theme
local QUALITY_HEX = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000" }

--- The game's own name of an item (localized, in its quality colour) from its id; `fallback` until the client has loaded the item
--- (GET_ITEM_INFO_RECEIVED then redraws the views).
function CW.GameItem(id, fallback)
    local name, _, q = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)
    if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    local hex = QUALITY_HEX[tonumber(q) or -1]
    name = name or fallback or ("#" .. id)
    return hex and ("|cff" .. hex .. name .. "|r") or name
end

--- Texts mark items as {i:ID|English name}: show the game's name instead.
function CW.ExpandItems(s)
    if not (s and s:find("{i:", 1, true)) then return s end
    return (s:gsub("{i:(%d+)|([^}]*)}", function(id, fb) return CW.GameItem(tonumber(id), fb) end))
end
local expand = CW.ExpandItems

local function playerLevel() return UnitLevel and UnitLevel("player") or 1 end

--- Pure: XP progress (0..1 of the 1-60 total) at a level, interpolated between the known marks (level 1 = 0, then 30, 40, 48, 60 = 100%).
function V.XPFraction(level, marks)
    local lv, pc = 1, 0
    for _, m in ipairs(marks) do
        if level <= m[1] then return (pc + (m[2] - pc) * (level - lv) / (m[1] - lv)) / 100 end
        lv, pc = m[1], m[2]
    end
    return (pc + (100 - pc) * min(1, (level - lv) / (60 - lv))) / 100
end

----------------------------------------------------------------------
-- Page and card pools
----------------------------------------------------------------------
local function newPage(parent, top, relayout)
    local s = CreateFrame("ScrollFrame", nil, parent)
    s:SetPoint("TOPLEFT", 0, -top)
    s:SetPoint("BOTTOMRIGHT", 0, 0)
    local c = CreateFrame("Frame", nil, s)
    c:SetSize(1, 1)
    s:SetScrollChild(c)
    s:EnableMouseWheel(true)
    Theme.SmoothScroll(s, c, 70)
    local pg = { scroll = s, content = c, cells = {}, paras = {}, labels = {} }
    s:SetScript("OnSizeChanged", function(_, w) c:SetWidth(w); if relayout then relayout() else V:Layout() end end)
    return pg
end

local function newCell(pg)
    local c = CreateFrame("Button", nil, pg.content, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.hl = c:CreateTexture(nil, "BACKGROUND", nil, 1)
    c.hl:SetTexture(Theme.WHITE)
    c.hl:SetAllPoints()
    c.hl:SetVertexColor(Theme.Color("goldDim"))
    c.badge = Theme.CreateFontString(c, 13, "gold")
    c.badge:SetPoint("LEFT", 14, 0)
    c.badge:SetWidth(BADGE_W - 18)
    c.badge:SetJustifyH("LEFT")
    c.title = Theme.CreateFontString(c, 13, "sand")
    c.title:SetJustifyH("LEFT")
    c.title:SetJustifyV("TOP")
    c.title:SetWordWrap(true)
    c.text = Theme.CreateFontString(c, 12, "text")
    c.text:SetJustifyH("LEFT")
    c.text:SetJustifyV("TOP")
    c.text:SetWordWrap(true)
    c.right = Theme.CreateFontString(c, 12, "goldBright")
    c.right:SetJustifyH("RIGHT")
    c.right2 = Theme.CreateFontString(c, 11, "muted")
    c.right2:SetJustifyH("RIGHT")
    c.track = c:CreateTexture(nil, "ARTWORK")
    c.track:SetTexture(Theme.WHITE)
    c.track:SetSize(SIDE_W - 30, 4)
    c.track:SetVertexColor(Theme.Color("border"))
    c.fill = c:CreateTexture(nil, "OVERLAY")
    c.fill:SetTexture(Theme.WHITE)
    c.fill:SetHeight(4)
    c.fill:SetVertexColor(Theme.Color("gold"))
    c.chev = Theme.CreateIcon(c, "chevron_right", 12, "gold")
    c.chev:SetPoint("RIGHT", -14, 0)
    c:SetScript("OnEnter", function(self)
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink("item:" .. self.tip)
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return c
end

--- One card at `y`; returns the y below it. spec = { badge, title, text, right, right2, bar (0..1), chev ("right"/"down"), hl, dim, click }.
local function cell(pg, y, s)
    pg.nc = pg.nc + 1
    local c = pg.cells[pg.nc] or newCell(pg)
    pg.cells[pg.nc] = c
    local left = s.badge and BADGE_W or 16
    local side = (s.right or s.right2 or s.bar) and SIDE_W or (s.chev and 32 or 0)
    local tw = max(120, pg.W - left - side - 16)
    c.badge:SetText(s.badge or "")
    c.title:SetWidth(tw)
    c.title:SetText(expand(s.title) or "")
    c.text:SetWidth(tw)
    c.text:SetText(expand(s.text) or "")
    local th = s.title and max(15, c.title:GetStringHeight() or 15) or 0
    local xh = (s.text and s.text ~= "") and max(14, c.text:GetStringHeight() or 14) or 0
    local h = max(40, 10 + th + ((th > 0 and xh > 0) and 3 or 0) + xh + 10)
    c.title:ClearAllPoints(); c.title:SetPoint("TOPLEFT", left, -10)
    c.text:ClearAllPoints(); c.text:SetPoint("TOPLEFT", left, -(10 + th + (th > 0 and 3 or 0)))
    c.right:ClearAllPoints(); c.right:SetPoint("TOPRIGHT", -14, -10); c.right:SetWidth(SIDE_W - 20)
    c.right2:ClearAllPoints(); c.right2:SetPoint("TOPRIGHT", -14, -27); c.right2:SetWidth(SIDE_W - 20)
    c.right:SetText(s.right or "")
    c.right2:SetText(s.right2 or "")
    c.track:SetShown(s.bar ~= nil)
    c.fill:SetShown(s.bar ~= nil and s.bar > 0)
    if s.bar then
        c.track:ClearAllPoints(); c.track:SetPoint("BOTTOMRIGHT", -14, 9)
        c.fill:ClearAllPoints(); c.fill:SetPoint("BOTTOMLEFT", c.track, "BOTTOMLEFT", 0, 0)
        c.fill:SetWidth(max(1, (SIDE_W - 30) * min(1, s.bar)))
    end
    c.chev:SetShown(s.chev ~= nil)
    if s.chev then c.chev:SetTexture(Theme.IconPath(s.chev == "down" and "chevron_down" or "chevron_right")) end
    c.hl:SetShown(s.hl == true)
    c:SetAlpha(s.dim and 0.55 or 1)
    c.tip = s.tip
    c:EnableMouse(s.click ~= nil or s.tip ~= nil)
    c:SetScript("OnClick", s.click)
    c:SetHeight(h)
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", 0, -y)
    c:SetPoint("TOPRIGHT", 0, -y)
    c:Show()
    return y + h + GAP
end

local function para(pg, y, text, hex)
    pg.np = pg.np + 1
    local fs = pg.paras[pg.np]
    if not fs then
        fs = Theme.CreateFontString(pg.content, 12, "text")
        fs:SetJustifyH("LEFT")
        fs:SetJustifyV("TOP")
        fs:SetWordWrap(true)
        pg.paras[pg.np] = fs
    end
    fs:SetWidth(pg.W - 4)
    fs:SetText(expand(text))
    if hex then fs:SetTextColor(Theme.Color(hex)) else fs:SetTextColor(Theme.Color("text")) end
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", 2, -y)
    fs:Show()
    return y + max(14, fs:GetStringHeight() or 14) + 10
end

local function label(pg, y, text)
    pg.nl = pg.nl + 1
    local l = pg.labels[pg.nl]
    if not l then
        local fs, line = Theme.CreateSectionLabel(pg.content, text)
        l = { fs = fs, line = line }
        pg.labels[pg.nl] = l
    end
    l.fs:SetText(CW.Upper(text))
    l.fs:ClearAllPoints()
    l.fs:SetPoint("TOPLEFT", 2, -y)
    l.fs:Show(); l.line:Show()
    return y + 22
end

local function reset(pg)
    pg.nc, pg.np, pg.nl = 0, 0, 0
    pg.W = max(300, pg.content:GetWidth() or 0)
    return pg
end
local function begin(id) return reset(pages[id]) end

local function finish(pg, y)
    for i = pg.nc + 1, #pg.cells do pg.cells[i]:Hide() end
    for i = pg.np + 1, #pg.paras do pg.paras[i]:Hide() end
    for i = pg.nl + 1, #pg.labels do pg.labels[i].fs:Hide(); pg.labels[i].line:Hide() end
    pg.content:SetHeight(max(1, y))
end

-- the card-page kit, shared with the professions guide (UI/ProfsView.lua)
V.Page = { new = newPage, cell = cell, para = para, label = label, begin = reset, finish = finish }

----------------------------------------------------------------------
-- Sub-tabs
----------------------------------------------------------------------
local TEXT = function() return CW.LevelingText or {} end
local DATA = function() return CW.LevelingGuide end

local function range(a, b) return format("%d-%d", a, b) end

local LAYOUT = {}

function LAYOUT.now(pg, A)
    local y = 0
    if not (A and A.enabled) then
        return finish(pg, para(pg, y, L["The Advisor module is turned off."], "muted"))
    end
    if not A.db.leveling then return finish(pg, para(pg, y, L["Turn on \"Where to level\" in the settings."], "muted")) end
    local STATE = { now = L["Your level"], soon = L["Soon"], past = L["Behind you"] }
    if A.zones and #A.zones > 0 then
        y = label(pg, y, L["Zones"])
        for _, z in ipairs(A.zones) do
            y = cell(pg, y, { title = z.name, text = z.min and format(L["Levels %d-%d"], z.min, z.max) or "",
                right = z.here and L["You are here"] or STATE[z.state], right2 = L["Map"], hl = z.here, dim = z.state == "past",
                click = function() A:Act({ "map", z.map }) end })
        end
    end
    if A.dungeons and #A.dungeons > 0 then
        y = label(pg, y, L["Dungeons"])
        table.sort(A.dungeons, function(a, b) return a.total > b.total end)
        for _, d in ipairs(A.dungeons) do
            y = cell(pg, y, { title = d.name, text = format(L["Levels %d-%d"], d.min, d.max),
                right = format(L["%d upgrades (~%d%%)"], d.pieces, floor(d.total + 0.5)), right2 = L["Gear"],
                click = function() A:Act({ "gear" }) end })
        end
    end
    if y == 0 then y = para(pg, y, L["Nothing to show yet: the Guide and Gear modules feed this tab."], "muted") end
    finish(pg, y)
end

local function zoneSection(pg, y, rows, lvl)
    for _, r in ipairs(rows) do
        local names = table.concat(r[3], ", ")
        local here = lvl >= r[1] and lvl <= r[2]
        y = cell(pg, y, { badge = range(r[1], r[2]), title = names,
            text = #r[4] > 0 and format(L["Dungeons: %s"], table.concat(r[4], ", ")) or L["No dungeon on the way."],
            right = here and L["Your level"] or nil, hl = here, dim = lvl > r[2] })
    end
    return y
end

function LAYOUT.zones(pg)
    local G, T, lvl = DATA(), TEXT(), playerLevel()
    local y = para(pg, 0, T.zonesIntro or "", "muted")
    y = label(pg, y, L["Levels 1-30"])
    y = para(pg, y, (V.faction == "horde" and T.zonesHorde or T.zonesAlliance) or "")
    y = zoneSection(pg, y, G.zones[V.faction], lvl)
    y = label(pg, y + 4, L["Levels 30-60, both factions"])
    y = para(pg, y, T.zonesBoth or "")
    y = zoneSection(pg, y, G.zones.both, lvl)
    y = label(pg, y + 4, L["New zones"])
    for _, z in ipairs(T.newZones or {}) do y = cell(pg, y, { title = z.name, text = z.text }) end
    finish(pg, y)
end

----------------------------------------------------------------------
-- Quests by zone (the Guide module's data: Questie when installed)
----------------------------------------------------------------------
local QSTATUS = { "avail", "log", "next", "soon" } -- order of the groups of an unfolded zone
V.qOpen = nil -- area id of the unfolded zone (one at a time)

--- Pure: "3 available   2 next   1 upcoming   4 in log   12 done" for the counts of a zone (Guide.Counts).
function V.CountsText(c)
    local parts = {}
    local function add(n, key, text) if n > 0 then parts[#parts + 1] = Theme.Hex(key) .. format(text, n) .. "|r" end end
    add(c.avail, "done", L["%d available"])
    add(c["next"], "goldBright", L["%d next"])
    add(c.soon, "remaining", L["%d upcoming"])
    add(c.log, "text", L["%d in log"])
    add(c.done, "muted", L["%d done"])
    return #parts > 0 and table.concat(parts, "   ") or Theme.Hex("muted") .. L["No quests found"]
end

--- Pure: "Start Name > End Name" and the conditions line (prerequisites, level, group, dungeon) of a quest (Guide.Quests entry).
function V.QuestWho(q)
    local parts = {}
    if q.starter then parts[#parts + 1] = Theme.Hex("muted") .. L["Start"] .. "|r " .. q.starter end
    if q.finisher and q.finisher ~= q.starter then parts[#parts + 1] = Theme.Hex("muted") .. L["End"] .. "|r " .. q.finisher end
    return table.concat(parts, Theme.Hex("muted") .. " > |r")
end

function V.QuestExtra(q, level)
    local parts = {}
    if q.preq then
        local n = #q.preq
        parts[#parts + 1] = Theme.Hex("goldBright") .. L["After"] .. "|r " .. table.concat(q.preq, ", ", 1, math.min(n, 3)) .. (n > 3 and "..." or "")
    end
    if q.req > level then parts[#parts + 1] = Theme.Hex("remaining") .. format(L["Requires level %d"], q.req) .. "|r" end
    if q.group then parts[#parts + 1] = Theme.Hex("goldBright") .. L["Group"] .. "|r" end
    if q.dungeon then parts[#parts + 1] = Theme.Hex("goldBright") .. L["Dungeon"] .. "|r" end
    return table.concat(parts, "     ")
end

--- The "zones outside my level" tick of the Quests sub-tab (kept in the Guide module's settings).
function V.ShowAll()
    local G = CW.Modules.Get("Guide")
    if G and G.db then return G.db.showAll == true end
    return V.showAll == true
end

function LAYOUT.quests(pg)
    local G = CW.Modules.Get("Guide")
    if not (G and G.Build) then return finish(pg, para(pg, 0, L["Nothing to show yet: the Guide and Gear modules feed this tab."], "muted")) end
    local lvl = playerLevel()
    local now = GetTime and GetTime() or 0
    if now - (V.qAt or -99) > 5 then G.Invalidate(); V.qAt = now end -- the quest log changed since the lists were read
    local faction = UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "H" or "A"
    local state = G.QuestieState()
    local ready = state == "ready"
    local ahead = G.db and G.db.ahead or 5
    local STATUS = { avail = { L["Available"], "done" }, log = { L["In log"], "text" }, ["next"] = { L["Next"], "goldBright" }, soon = { L["Upcoming"], "remaining" } }
    local y = para(pg, 0, ready and L["Quests of the zones for your level: what you can do now, what comes next, what is done. Click a zone to unfold it."]
        or (state == "loading" and L["Questie is still building its zone data: reopen the guide in a moment."] or L["Install Questie to see the available and upcoming quests of each zone."]), "muted")
    local here = G.CurrentMap()
    for _, e in ipairs(G.Build(lvl, faction, nil, V.ShowAll())) do
        local zone = e.zone
        local open = V.qOpen == zone.area
        local c = ready and G.Counts(zone.area, lvl, ahead)
        y = cell(pg, y, { badge = e.min and range(e.min, e.max) or "?", title = (open and "- " or "+ ") .. G.Name(zone), text = c and V.CountsText(c) or nil,
            right = zone.map == here and L["You are here"] or nil, hl = open or zone.map == here, dim = e.state == "past" and not open,
            click = ready and function() V.qOpen = (not open) and zone.area or nil; V:Layout() end or nil })
        if open and ready then
            local list = G.Quests(zone.area, lvl, ahead) or {}
            y = cell(pg, y, { title = L["Open map"], chev = "right", click = function() if OpenWorldMap then pcall(OpenWorldMap, zone.map) end end })
            if #list == 0 then y = para(pg, y, L["No quest to do here for now."], "muted") end
            for _, st in ipairs(QSTATUS) do
                local n = 0
                for _, q in ipairs(list) do if q.status == st then n = n + 1 end end
                if n > 0 then
                    y = label(pg, y + 2, format("%s  %d", STATUS[st][1], n))
                    for _, q in ipairs(list) do
                        if q.status == st then
                            local extra = V.QuestExtra(q, lvl)
                            y = cell(pg, y, { badge = format(L["Lv %d"], q.level), title = q.name, text = V.QuestWho(q) .. (extra ~= "" and ("\n" .. extra) or ""),
                                right = Theme.Hex(STATUS[st][2]) .. STATUS[st][1] .. "|r", dim = st == "soon" })
                        end
                    end
                end
            end
            local done = G.DoneQuests(zone.area) or {}
            if #done > 0 then
                y = label(pg, y + 2, format("%s  %d", L["Done"], #done))
                for i = 1, math.min(#done, 25) do y = cell(pg, y, { badge = format(L["Lv %d"], done[i].level), title = done[i].name, dim = true }) end
                if #done > 25 then y = para(pg, y, format(L["... and %d more"], #done - 25), "muted") end
            end
        end
    end
    finish(pg, y)
end

--- Pure: the quest line of a dungeon for a side ("a" / "h" entry of Data/Leveling.lua): text and bar fraction.
function V.QuestLine(q)
    if not q then return L["No quest"], nil end
    local xp = q[2] and (thousands(q[2]) .. (q[3] and "+" or "") .. " XP") or L["XP not recorded"]
    return format(L["%d quests"], q[1]), xp, q[2] and q[2] / XP_MAX or 0
end

function LAYOUT.dungeons(pg)
    local G, T, lvl = DATA(), TEXT(), playerLevel()
    local side = V.faction == "horde" and "h" or "a"
    local y = para(pg, 0, T.dungeonsIntro or "", "muted")
    y = label(pg, y, L["Dungeons by level"])
    for _, d in ipairs(G.dungeons) do
        local quests, xp, frac = V.QuestLine(d[side])
        local here = lvl >= d.b1 and lvl <= d.b2
        y = cell(pg, y, { badge = d.b1 == d.b2 and tostring(d.b1) or range(d.b1, d.b2),
            title = d.new and (d.name .. "  " .. Theme.Hex("goldBright") .. L["NEW"] .. "|r") or d.name,
            text = (T.verdicts or {})[d.id] or "", right = quests, right2 = xp, bar = frac, hl = here, dim = lvl > d.max })
    end
    y = label(pg, y + 4, L["Before every run"])
    for _, h in ipairs(T.dungeonsHabits or {}) do y = cell(pg, y, { text = h }) end
    finish(pg, y)
end

function LAYOUT.xp(pg)
    local G, T, lvl = DATA(), TEXT(), playerLevel()
    local marks = G.xp.marks
    local y = para(pg, 0, T.xpIntro or "", "muted")
    y = label(pg, y, L["The road to 60"])
    if not pg.bar then
        pg.bar = Theme.CreateProgressBar(pg.content, 14, "gold")
        pg.ticks, pg.mk = {}, {}
        for i = 1, #marks + 2 do
            pg.mk[i] = { name = Theme.CreateFontString(pg.content, 12, "muted"), pc = Theme.CreateFontString(pg.content, 10, "muted") }
            pg.ticks[i] = pg.bar:CreateTexture(nil, "OVERLAY", nil, 3)
            pg.ticks[i]:SetTexture(Theme.WHITE)
            pg.ticks[i]:SetSize(2, 20)
        end
        pg.you = Theme.CreateFontString(pg.content, 11, "goldBright")
    end
    local W = pg.W
    local pts = { { 1, 0 } }
    for _, m in ipairs(marks) do pts[#pts + 1] = m end
    pts[#pts + 1] = { 60, 100 }
    local frac = V.XPFraction(lvl, marks)
    pg.you:ClearAllPoints()
    pg.you:SetPoint("BOTTOM", pg.content, "TOPLEFT", max(40, min(W - 40, frac * W)), -(y + 14))
    pg.you:SetText(format(L["Level %d"], lvl))
    y = y + 18
    pg.bar:ClearAllPoints()
    pg.bar:SetPoint("TOPLEFT", 0, -y)
    pg.bar:SetPoint("TOPRIGHT", 0, -y)
    pg.bar:SetProgress(frac, 1)
    for i, p in ipairs(pts) do
        local x = floor(p[2] / 100 * W)
        local a1 = i == 1 and "TOPLEFT" or (i == #pts and "TOPRIGHT" or "TOP")
        local m = pg.mk[i]
        m.name:ClearAllPoints(); m.pc:ClearAllPoints()
        m.name:SetPoint(a1, pg.content, "TOPLEFT", x, -(y + 20))
        m.pc:SetPoint(a1, pg.content, "TOPLEFT", x, -(y + 36))
        local reached = lvl >= p[1]
        m.name:SetText(format(L["Level %d"], p[1]))
        m.name:SetTextColor(Theme.Color(reached and "sand" or "muted"))
        m.pc:SetText(format("%d%%", p[2]))
        m.pc:SetTextColor(Theme.Color(reached and "goldBright" or "muted"))
        m.name:Show(); m.pc:Show()
        pg.ticks[i]:ClearAllPoints()
        pg.ticks[i]:SetPoint("CENTER", pg.bar, "LEFT", x, 0)
        pg.ticks[i]:SetVertexColor(Theme.Color(reached and "sand" or "border"))
        pg.ticks[i]:SetShown(i > 1 and i < #pts)
    end
    y = y + 20 + 38 + 6
    y = para(pg, y, format(L["%s XP in total."], thousands(G.xp.total)), "muted")
    y = label(pg, y, L["Where the XP comes from"])
    for _, s in ipairs(T.xpSources or {}) do y = cell(pg, y, { title = s.title, text = s.text }) end
    y = label(pg, y + 4, L["Bonuses that stack"])
    y = para(pg, y, T.bonusesNote or "")
    for _, b in ipairs(T.bonuses or {}) do
        y = cell(pg, y, { title = b.name, text = b.effect .. "  " .. Theme.Hex("muted") .. b.how .. "|r" })
    end
    y = label(pg, y + 4, L["Legacy perks and partners"])
    y = cell(pg, y, { text = T.legacy or "" })
    y = cell(pg, y, { text = T.duo or "" })
    finish(pg, y)
end

function LAYOUT.tips(pg)
    local T = TEXT()
    local y = label(pg, 0, L["Tips"])
    for _, t in ipairs(T.tips or {}) do y = cell(pg, y, { title = t.title, text = t.text }) end
    y = label(pg, y + 4, L["How long it takes"])
    y = para(pg, y, T.time or "")
    y = label(pg, y + 4, L["Questions"])
    for i, q in ipairs(T.faq or {}) do
        local open = V.open[i]
        y = cell(pg, y, { title = q.q, text = open and q.a or nil, chev = open and "down" or "right", hl = open,
            click = function() V.open[i] = not V.open[i] or nil; V:Layout() end })
    end
    finish(pg, y)
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
local function setFaction(f)
    V.faction = f
    V:Layout()
end

function V:Create(parent, pad, anchorTop)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f
    sub = Theme.CreateSubTabs(f, { { id = "now", label = L["Now"] }, { id = "zones", label = L["Zones"] }, { id = "quests", label = L["Quests"] }, { id = "dungeons", label = L["Dungeons"] },
        { id = "xp", label = L["Experience"] }, { id = "tips", label = L["Tips"] } },
        function(id) V.mode = id; V:Refresh() end)
    status = Theme.CreateFontString(f, 11, "muted")
    status:SetPoint("TOPLEFT", 4, -(sub.height + 8))
    self.sides = {}
    for i, def in ipairs({ { "horde", L["Horde"] }, { "alliance", L["Alliance"] } }) do
        local b = CreateFrame("Button", nil, f)
        b:SetSize(80, 18)
        b:SetPoint("TOPRIGHT", -(i - 1) * 84 - 2, -(sub.height + 6))
        b.text = Theme.CreateFontString(b, 11, "muted")
        b.text:SetAllPoints()
        b.text:SetText(CW.Upper(def[2]))
        b.line = b:CreateTexture(nil, "OVERLAY")
        b.line:SetTexture(Theme.WHITE)
        b.line:SetHeight(1)
        b.line:SetPoint("BOTTOMLEFT", 8, 0)
        b.line:SetPoint("BOTTOMRIGHT", -8, 0)
        b.line:SetVertexColor(Theme.Color("gold"))
        b:SetScript("OnClick", function() setFaction(def[1]) end)
        self.sides[def[1]] = b
    end
    self.allBox = Theme.CreateCheckbox(f, L["Show zones outside my level"], function(on)
        local G = CW.Modules.Get("Guide")
        if G and G.db then G.db.showAll = on else V.showAll = on end
        V:Layout()
    end)
    self.allBox:SetPoint("TOPRIGHT", -4, -(sub.height + 7))
    local top = sub.height + 30
    for id in pairs(LAYOUT) do pages[id] = newPage(f, top) end
    sub:SetActive(V.mode)
    return f
end

--- Item names arrive late: redraw once they have.
function V:Dirty()
    if not (self.frame and self.frame:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Layout() end)
end

--- Redraw the visible sub-tab; `A` = the Advisor module (the live zones and dungeons of "Now").
function V:Refresh(A)
    if not self.frame then return end
    V.A = A or V.A
    sub:SetActive(V.mode)
    for id, pg in pairs(pages) do pg.scroll:SetShown(id == V.mode) end
    local sides = V.mode == "zones" or V.mode == "dungeons"
    for id, b in pairs(self.sides) do
        b:SetShown(sides)
        b.text:SetTextColor(Theme.Color(id == V.faction and "gold" or "muted"))
        b.line:SetShown(id == V.faction)
    end
    self.allBox:SetShown(V.mode == "quests")
    self.allBox:SetChecked(V.ShowAll())
    status:SetText(format(L["Level %d"], playerLevel()))
    V:Layout()
end

function V:Layout()
    if not self.frame then return end
    local pg = pages[V.mode]
    if pg then LAYOUT[V.mode](begin(V.mode), V.A) end
    for id, b in pairs(self.sides) do
        b.text:SetTextColor(Theme.Color(id == V.faction and "gold" or "muted"))
        b.line:SetShown(id == V.faction)
    end
end
