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

----------------------------------------------------------------------
-- Recap: who you are (portrait in a round XP gauge), where you are, the quests here, then where to go next
----------------------------------------------------------------------
local RING_N, RING_SWEEP, RING_START = 70, 252, 216 -- segments, degrees of the gauge (70% of the circle), angle of the first one (lower left, going clockwise over the top)

--- Pure: how many gauge segments are lit for an XP fraction, and where the rested part ends (both 0..RING_N).
function V.RingCounts(frac, rested, n)
    n = n or RING_N
    local lit = math.floor(math.max(0, math.min(1, frac or 0)) * n + 0.5)
    local rest = math.min(n, lit + math.floor(math.max(0, math.min(1, rested or 0)) * n + 0.5))
    return lit, rest
end

--- Pure: position (x, y from the centre, y up) and rotation (radians) of gauge segment i (1..n) at radius r.
function V.RingSegment(i, n, r)
    local a = math.rad(RING_START - RING_SWEEP * (i - 0.5) / n)
    return r * math.cos(a), r * math.sin(a), a
end

--- The character card: the left sidebar of the Recap page (portrait in the gauge, name, level, XP, and the zone you are in).
local SIDE_PANEL = 232
local function buildHero()
    local h = CreateFrame("Frame", nil, V.side, "BackdropTemplate")
    Theme.Surface(h, "bgRow", "border")
    h:SetAllPoints(V.side)
    local ring = CreateFrame("Frame", nil, h)
    ring:SetSize(132, 132)
    ring:SetPoint("TOP", 0, -14)
    ring.segs = {}
    for i = 1, RING_N do
        local t = ring:CreateTexture(nil, "ARTWORK")
        t:SetTexture(Theme.WHITE)
        t:SetSize(8, 3)
        local x, y, a = V.RingSegment(i, RING_N, 58)
        t:SetPoint("CENTER", ring, "CENTER", x, y)
        if t.SetRotation then t:SetRotation(a) end
        ring.segs[i] = t
    end
    ring.portrait = ring:CreateTexture(nil, "BACKGROUND")
    ring.portrait:SetSize(78, 78)
    ring.portrait:SetPoint("CENTER")
    if ring.CreateMaskTexture then
        local ok, mask = pcall(ring.CreateMaskTexture, ring)
        if ok and mask then
            mask:SetTexture(Theme.Art.unitMask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(ring.portrait)
            pcall(ring.portrait.AddMaskTexture, ring.portrait, mask)
        end
    end
    ring.rim = ring:CreateTexture(nil, "OVERLAY")
    ring.rim:SetTexture(Theme.Art.recapRing)
    Theme.Tint(ring.rim, "recapRing")
    ring.rim:SetSize(96, 96)
    ring.rim:SetPoint("CENTER")
    ring.badge = ring:CreateTexture(nil, "OVERLAY", nil, 2)
    ring.badge:SetTexture(Theme.Art.unitLevel)
    Theme.Tint(ring.badge, "unitLevel")
    ring.badge:SetSize(26, 26)
    ring.badge:SetPoint("CENTER", ring, "CENTER", 0, -58)
    ring.level = Theme.CreateFontString(ring, 11, "sand", "OVERLAY")
    ring.level:SetPoint("CENTER", ring.badge, "CENTER", 0, 0)
    h.ring = ring
    local W = SIDE_PANEL - 24
    local function line(fs, anchor, gap)
        fs:SetPoint("TOP", anchor, "BOTTOM", 0, -gap)
        fs:SetWidth(W)
        fs:SetJustifyH("CENTER")
        fs:SetWordWrap(true)
        return fs
    end
    h.name = line(Theme.CreateTitle(h, 20, "sand"), ring, 12)
    h.sub = line(Theme.CreateFontString(h, 12, "muted"), h.name, 3)
    h.xp = line(Theme.CreateFontString(h, 12, "text"), h.sub, 10)
    h.rest = line(Theme.CreateFontString(h, 11, "restedText"), h.xp, 2)
    h.sep = h:CreateTexture(nil, "ARTWORK")
    h.sep:SetTexture(Theme.WHITE)
    h.sep:SetHeight(1)
    h.sep:SetVertexColor(Theme.Color("border"))
    h.sep:SetPoint("TOP", h.rest, "BOTTOM", 0, -14)
    h.sep:SetWidth(W)
    h.where = line(Theme.CreateFontString(h, 10, "goldBright"), h.sep, 12)
    h.zone = line(Theme.CreateFontString(h, 16, "sand"), h.where, 4)
    h.counts = line(Theme.CreateFontString(h, 11, "text"), h.zone, 6)
    V.hero = h
    return h
end

local function paintHero(h, G, zone, c)
    local lvl = playerLevel()
    local xp, xpMax = UnitXP and UnitXP("player") or 0, UnitXPMax and UnitXPMax("player") or 0
    local rested = GetXPExhaustion and GetXPExhaustion() or 0
    local frac = lvl >= 60 and 1 or (xpMax > 0 and xp / xpMax or 0)
    local lit, restTo = V.RingCounts(frac, lvl >= 60 and 0 or (xpMax > 0 and rested / xpMax or 0))
    for i, t in ipairs(h.ring.segs) do
        if i <= lit then t:SetVertexColor(Theme.Color("gold")); t:SetAlpha(1)
        elseif i <= restTo then t:SetVertexColor(Theme.Color("rested")); t:SetAlpha(0.9)
        else t:SetVertexColor(Theme.Color("border")); t:SetAlpha(0.55) end
    end
    if SetPortraitTexture then pcall(SetPortraitTexture, h.ring.portrait, "player") end
    h.ring.level:SetText(tostring(lvl))
    local class, token = "", nil
    if UnitClass then class, token = UnitClass("player") end
    local col = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    h.name:SetText(UnitName and UnitName("player") or "")
    if col then h.name:SetTextColor(col.r, col.g, col.b) end
    h.sub:SetText(format(L["Level %d %s %s"], lvl, (UnitRace and UnitRace("player")) or "", class or ""))
    h.xp:SetText(lvl >= 60 and L["Maximum level"] or format(L["%s / %s XP (%d%%)"], xp, xpMax, floor(frac * 100 + 0.5)))
    h.rest:SetText(rested > 0 and lvl < 60 and format(L["%s XP of rest"], rested) or "")
    h.where:SetText(CW.Upper(L["You are here"]))
    h.zone:SetText(zone and CW.Modules.Get("Guide").Name(zone) or (GetRealZoneText and GetRealZoneText()) or "")
    h.counts:SetText(c and V.CountsText(c) or "")
end

--- The player's zone when the Guide knows it (its list and Questie's quests), else nil.
local function hereZone(G)
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    for _, z in ipairs(G.ZONES) do if z.map == map then return z end end
end

--- Pure: the part of the level an XP amount is, as a percentage of the XP the level needs.
function V.LevelPct(xp, xpMax) return xpMax and xpMax > 0 and xp / xpMax * 100 or 0 end

--- Pure: the zones to suggest next among Guide.Build entries: not behind you, not the one you are in, by level band; the second one
--- only when its band starts within 2 levels of the first (two similar zones). `skip(entry)` drops zones with nothing left to do.
function V.NextZones(entries, hereArea, hereMin, skip)
    local c = {}
    for _, e in ipairs(entries) do
        if e.min and e.state ~= "past" and e.zone.area ~= hereArea and (not hereMin or e.min >= hereMin) and not (skip and skip(e)) then c[#c + 1] = e end
    end
    table.sort(c, function(a, b) if a.min ~= b.min then return a.min < b.min end if a.max ~= b.max then return a.max < b.max end return a.i < b.i end)
    local out = { c[1] }
    if c[2] and c[1] and c[2].min - c[1].min <= 2 then out[2] = c[2] end
    return out
end

function LAYOUT.now(pg, A)
    local G = CW.Modules.Get("Guide")
    local hasGuide = G and G.Build
    local zone = hasGuide and hereZone(G) or nil
    local lvl = playerLevel()
    local ahead = hasGuide and G.db and G.db.ahead or 5
    local ready = hasGuide and G.QuestieState() == "ready"
    if ready then
        local now = GetTime and GetTime() or 0
        if now - (V.nowAt or -99) > 5 then G.Invalidate(); V.nowAt = now end -- the quest log changed since the lists were read
    end
    local counts = zone and ready and G.Counts(zone.area, lvl, ahead) or nil
    local h = V.hero or buildHero()
    paintHero(h, G, zone, counts)
    local xpMax = UnitXPMax and UnitXPMax("player") or 0
    local y = 0
    local function msg(text) y = para(pg, y, text, "muted") end

    -- the quests in progress here, with what they give
    y = label(pg, y, L["Quests in progress here"])
    if not hasGuide then
        msg(L["Nothing to show yet: the Guide and Gear modules feed this tab."])
    elseif not zone then
        msg(L["No quest list for this area: the guide lists the open-world zones."])
    elseif not ready then
        msg(G.QuestieState() == "loading" and L["Questie is still building its zone data: reopen the guide in a moment."] or L["Install Questie to see the available and upcoming quests of each zone."])
    else
        local log = {}
        for _, q in ipairs(G.Quests(zone.area, lvl, ahead) or {}) do if q.status == "log" then log[#log + 1] = q end end
        if #log == 0 then msg(L["No quest in progress here."]) end
        local total = 0
        for _, q in ipairs(log) do
            local xp = G.QuestXP(q.id, lvl)
            total = total + (xp or 0)
            local extra = V.QuestExtra(q, lvl)
            y = cell(pg, y, { badge = format(L["Lv %d"], q.level), title = q.name, text = V.QuestWho(q) .. (extra ~= "" and ("\n" .. extra) or ""),
                right = xp and format(L["+%s XP"], xp) or nil, right2 = xp and format("%.1f%%", V.LevelPct(xp, xpMax)) or nil })
        end
        if #log > 1 and total > 0 then
            y = cell(pg, y, { title = L["Total of your quests here"], right = format(L["+%s XP"], total), right2 = format("%.1f%%", V.LevelPct(total, xpMax)), hl = true })
        end
        -- what is left in the zone, taken or not
        local zx = G.ZoneXP(zone.area, lvl)
        if zx then
            y = label(pg, y + 4, L["Left to earn in this zone"])
            y = cell(pg, y, { title = format(L["%d quests not done yet"], zx.n), text = zx.unknown > 0 and format(L["XP unknown for %d of them"], zx.unknown) or nil,
                right = format(L["%s XP"], zx.xp), right2 = format(L["%.0f%% of your level"], V.LevelPct(zx.xp, xpMax)) })
        end
    end

    -- the next zone to quest in (two when their levels are close)
    if hasGuide then
        local faction = UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "H" or "A"
        local hmin = zone and select(1, G.Band(zone)) or nil
        local list = V.NextZones(G.Build(lvl, faction), zone and zone.area, hmin, function(e)
            local c = ready and G.Counts(e.zone.area, lvl, ahead)
            return c and c.avail + c["next"] + c.soon + c.log == 0
        end)
        if #list > 0 then
            y = label(pg, y + 4, #list > 1 and L["Next zones to quest in"] or L["Next zone to quest in"])
            for _, e in ipairs(list) do
                local c = ready and G.Counts(e.zone.area, lvl, ahead)
                local zx = ready and G.ZoneXP(e.zone.area, lvl)
                y = cell(pg, y, { badge = range(e.min, e.max), title = G.Name(e.zone), text = c and V.CountsText(c) or nil,
                    right = zx and zx.xp > 0 and format(L["%s XP"], zx.xp) or nil, right2 = L["Map"],
                    click = function() if OpenWorldMap then pcall(OpenWorldMap, e.zone.map) end end })
            end
        end
    end
    finish(pg, y)
end

--- The Guide zone (Guide.ZONES entry) shown under the localized name `name` of Data/Leveling.lua, or nil.
function V.ZoneByName(name)
    local G = CW.Modules.Get("Guide")
    for _, z in ipairs(G and G.ZONES or {}) do
        if L[z.en] == name or z.en == name or G.Name(z) == name then return z end
    end
end

--- One card per zone of an unfolded row: its quest counts (Questie) and the zone guide's start / stop.
local function zoneGuideCells(pg, y, names, lvl)
    local ZM, G = CW.Modules.Get("ZoneGuide"), CW.Modules.Get("Guide")
    if not (ZM and ZM.Start and G) then return para(pg, y, L["Nothing to show yet: the Guide and Gear modules feed this tab."], "muted") end
    local ready = G.QuestieState() == "ready"
    if not ready then
        return para(pg, y, G.QuestieState() == "loading" and L["Questie is still building its zone data: reopen the guide in a moment."]
            or L["Install Questie to see the available and upcoming quests of each zone."], "muted")
    end
    local here = G.CurrentMap()
    for _, name in ipairs(names) do
        local z = V.ZoneByName(name)
        if z then
            local on = ZM:Running(z.area)
            local c = G.Counts(z.area, lvl, G.db and G.db.ahead or 5)
            local steps = ZM.cdb.steps
            y = cell(pg, y, { badge = "", title = (on and L["Stop the zone guide"] or L["Start the zone guide"]) .. " : " .. G.Name(z),
                text = on and format(L["Step %d of %d"], math.min(ZM.cdb.i or 1, #steps), #steps) or (c and V.CountsText(c) or nil),
                right = z.map == here and L["You are here"] or nil, chev = "right", hl = on,
                click = function() if on then ZM:Stop() else ZM:Open(z) end; V:Layout() end })
        end
    end
    return y
end

V.zOpen = nil -- key of the unfolded row of the Zones sub-tab (one at a time)

local function zoneSection(pg, y, rows, lvl, side)
    for i, r in ipairs(rows) do
        local names = table.concat(r[3], ", ")
        local here = lvl >= r[1] and lvl <= r[2]
        local key = side .. i
        local open = V.zOpen == key
        y = cell(pg, y, { badge = range(r[1], r[2]), title = (open and "- " or "+ ") .. names,
            text = #r[4] > 0 and format(L["Dungeons: %s"], table.concat(r[4], ", ")) or L["No dungeon on the way."],
            right = here and L["Your level"] or nil, hl = here or open, dim = lvl > r[2] and not open,
            click = function() V.zOpen = (not open) and key or nil; V:Layout() end })
        if open then y = zoneGuideCells(pg, y, r[3], lvl) end
    end
    return y
end

function LAYOUT.zones(pg)
    local G, T, lvl = DATA(), TEXT(), playerLevel()
    local y = para(pg, 0, T.zonesIntro or "", "muted")
    y = para(pg, y, L["Click a line to unfold its zones and start a zone guide: every quest of the zone in one route."], "goldBright")
    y = label(pg, y, L["Levels 1-30"])
    y = para(pg, y, (V.faction == "horde" and T.zonesHorde or T.zonesAlliance) or "")
    y = zoneSection(pg, y, G.zones[V.faction], lvl, V.faction)
    y = label(pg, y + 4, L["Levels 30-60, both factions"])
    y = para(pg, y, T.zonesBoth or "")
    y = zoneSection(pg, y, G.zones.both, lvl, "both")
    y = label(pg, y + 4, L["New zones"])
    for i, z in ipairs(T.newZones or {}) do
        local key, open = "new" .. i, V.zOpen == "new" .. i
        local known = V.ZoneByName(z.name) ~= nil
        y = cell(pg, y, { title = (known and (open and "- " or "+ ") or "") .. z.name, text = z.text, hl = open,
            click = known and function() V.zOpen = (not open) and key or nil; V:Layout() end or nil })
        if open then y = zoneGuideCells(pg, y, { z.name }, lvl) end
    end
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

--- One quest card (a Guide.Quests entry): level, name, who starts and ends it, conditions, its status on the right.
function V.QuestCell(pg, y, q, lvl)
    local st = ({ avail = { L["Available"], "done" }, log = { L["In log"], "text" }, ["next"] = { L["Next"], "goldBright" }, soon = { L["Upcoming"], "remaining" } })[q.status]
    local extra = V.QuestExtra(q, lvl)
    return cell(pg, y, { badge = format(L["Lv %d"], q.level), title = q.name, text = V.QuestWho(q) .. (extra ~= "" and ("\n" .. extra) or ""),
        right = Theme.Hex(st[2]) .. st[1] .. "|r", dim = q.status == "soon" })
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
            local ZM = CW.Modules.Get("ZoneGuide")
            if ZM and ZM.Start then -- the zone guide: every quest here in one route
                local on = ZM:Running(zone.area)
                y = cell(pg, y, { title = on and L["Stop the zone guide"] or L["Start the zone guide"], chev = "right", hl = on,
                    text = on and format(L["Step %d of %d"], math.min(ZM.cdb.i or 1, #ZM.cdb.steps), #ZM.cdb.steps)
                        or L["Every quest of the zone in one route: the lowest levels first, the others when they are on the way."],
                    click = function() if on then ZM:Stop() else ZM:Open(zone) end; V:Layout() end })
            end
            if #list == 0 then y = para(pg, y, L["No quest to do here for now."], "muted") end
            for _, st in ipairs(QSTATUS) do
                local n = 0
                for _, q in ipairs(list) do if q.status == st then n = n + 1 end end
                if n > 0 then
                    y = label(pg, y + 2, format("%s  %d", STATUS[st][1], n))
                    for _, q in ipairs(list) do if q.status == st then y = V.QuestCell(pg, y, q, lvl) end end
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
    sub = Theme.CreateSubTabs(f, { { id = "now", label = L["Recap"] }, { id = "zones", label = L["Zones"] }, { id = "quests", label = L["Quests"] }, { id = "dungeons", label = L["Dungeons"] },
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
    -- Recap is one page: the character on a sidebar at the left, the details at the right
    self.side = CreateFrame("Frame", nil, f)
    V.side = self.side
    self.side:SetPoint("TOPLEFT", 0, -top)
    self.side:SetPoint("BOTTOMLEFT", 0, 0)
    self.side:SetWidth(SIDE_PANEL)
    pages.now.scroll:ClearAllPoints()
    pages.now.scroll:SetPoint("TOPLEFT", SIDE_PANEL + 10, -top)
    pages.now.scroll:SetPoint("BOTTOMRIGHT", 0, 0)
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
    self.side:SetShown(V.mode == "now")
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
