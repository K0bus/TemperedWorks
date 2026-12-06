local ADDON_NAME, CW = ...
local L = CW.L

-- Professions guide, inside the Advisor window's "Professions" tab: pick one of the twelve professions, then three sub-tabs:
--   Overview  where you stand (skill, rank), the ranks, the route in short, what is good to know
--   Route     bracket by bracket: the crafts to make with their materials (crafting professions), or the zones and
--             what to gather (gathering ones); the step of your skill is lit; the shopping list closes the page
--   Tips      tips, and a FAQ that unfolds
-- Facts: Data/ProfRoutes.lua (the craft routes, meant to join the profession window later). Texts: Data/ProfGuides.lua (generated).
local Theme = CW.Theme
local V = {}
CW.ProfsView = V

local CreateFrame, ipairs, format, floor, max, min = CreateFrame, ipairs, string.format, math.floor, math.max, math.min
local PG = CW.LevelingView.Page
local sub, body, pages = nil, nil, {}
local chips = {}
V.mode, V.open = "overview", {}

-- skill line, in the order of the guide: crafting first, then gathering, then the secondary ones
local ORDER = { 171, 164, 333, 202, 165, 197, 185, 129, 182, 186, 393, 356 }
local NAME = { [171] = L["Alchemy"], [164] = L["Blacksmithing"], [333] = L["Enchanting"], [202] = L["Engineering"], [165] = L["Leatherworking"],
    [197] = L["Tailoring"], [185] = L["Cooking"], [129] = L["First Aid"], [182] = L["Herbalism"], [186] = L["Mining"], [393] = L["Skinning"], [356] = L["Fishing"] }
local RANK = { L["Apprentice"], L["Journeyman"], L["Expert"], L["Artisan"] }
V.ORDER, V.NAME = ORDER, NAME

--- Your skill in a profession (nil when you do not have it).
local function skill(line)
    local p = CW.RouteManager and CW.RouteManager.GetProfession and CW.RouteManager:GetProfession(line)
    return p and p.rank
end

--- Pure: the note codes of a route step as text.
function V.NoteText(n)
    local k = n[1]
    if k == "all" then return format(L["Make all %d: later steps use them"], n[2]) end
    if k == "keep" then return format(L["Keep %d for later steps"], n[2]) end
    if k == "alt" then return format(L["Or %d x %s instead, if cheaper"], n[2], n[3]) end
    if k == "ah" then return L["Recipe from the Auction House"] end
    if k == "vendor" then return L["Recipe from a vendor"] end
    if k == "first" then return L["Make it first: every enchant below needs it in your bags"] end
    if k == "tool" then return L["Tool: keep it in your bags, you need it later"] end
end

--- Pure: "Zone A, Zone B" with each zone name localized (names we do not know stay as they are).
function V.Zones(s)
    local out = {}
    for z in (s or ""):gmatch("[^,]+") do z = z:match("^%s*(.-)%s*$"); out[#out + 1] = L[z] end
    return table.concat(out, ", ")
end

--- Pure: the bracket (index) a skill point belongs to: the last one that starts at or below it, else the first.
function V.BracketOf(brackets, from)
    local at = 1
    for i, b in ipairs(brackets) do if from >= b.min then at = i end end
    return at
end

local SOURCE = { Vendor = L["Vendor"], ["Auction House"] = L["Auction House"] }

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local LAYOUT = {}

local function header(pg, line, y)
    local h = pg.head
    if not h then
        h = CreateFrame("Frame", nil, pg.content, "BackdropTemplate")
        if not Theme.ApplyBanner(h) then
            Theme.ApplyBackdrop(h, "bgRow", "border")
            Theme.AddGradient(h, "bgTop", "bgRow")
        end
        local padL = h.banner and 56 or 16
        h.title = Theme.CreateTitle(h, 20, "sand")
        h.title:SetPoint("TOPLEFT", padL, -12)
        h.sub = Theme.CreateFontString(h, 12, "muted")
        h.sub:SetPoint("TOPLEFT", padL, -40)
        h.bar = Theme.CreateProgressBar(h, 10, "gold")
        h.bar:SetPoint("BOTTOMLEFT", padL, 10)
        h.bar:SetPoint("BOTTOMRIGHT", -16, 10)
        pg.head = h
    end
    if h.banner then Theme.SetBanner(h, line) end
    h:ClearAllPoints(); h:SetPoint("TOPLEFT", 0, -y); h:SetPoint("TOPRIGHT", 0, -y); h:SetHeight(76)
    h.title:SetText(NAME[line] or "")
    local s = skill(line)
    local rank = 0
    for i, r in ipairs((CW.ProfRoutes[line] or {}).ranks or {}) do if s and s >= r[2] then rank = i end end
    h.sub:SetText(s and format(L["Skill %d / 300 - %s"], s, RANK[max(1, rank)] or "") or L["You do not have this profession."])
    h.bar:SetProgress(s or 0, 300)
    h:Show()
    return y + 76 + 10
end

function LAYOUT.overview(pg, line, G, R)
    local y = header(pg, line, 0)
    y = PG.para(pg, y, G.intro or "")
    local s = skill(line)
    if R.ranks and #R.ranks > 0 then
        y = PG.label(pg, y, L["Ranks"])
        for _, r in ipairs(R.ranks) do
            local here = s and s >= r[2] and (s < r[3] or r[1] == 4)
            y = PG.cell(pg, y, { badge = format("%d-%d", r[2], r[3]), title = RANK[r[1]], right = here and L["You are here"] or nil, hl = here, dim = s and s >= r[3] and r[1] < 4 })
        end
    end
    if G.bullets and #G.bullets > 0 then
        y = PG.label(pg, y + 4, L["The route in short"])
        for _, b in ipairs(G.bullets) do y = PG.cell(pg, y, { text = b }) end
    end
    if G.extras and #G.extras > 0 then
        y = PG.label(pg, y + 4, L["Good to know"])
        for _, e in ipairs(G.extras) do y = PG.cell(pg, y, { title = e.title, text = e.text }) end
    end
    PG.finish(pg, y)
end

function LAYOUT.route(pg, line, G, R)
    local s = skill(line)
    local y = 0
    local brackets = G.brackets or {}
    local steps, zones = R.steps or {}, R.zones or {}
    if #brackets == 0 then brackets = { { min = 1, max = 300, text = "" } } end
    local byStep, byZone = {}, {}
    for i, st in ipairs(steps) do local b = V.BracketOf(brackets, st[1]); byStep[b] = byStep[b] or {}; table.insert(byStep[b], st) end
    for i, z in ipairs(zones) do local b = V.BracketOf(brackets, z[1]); byZone[b] = byZone[b] or {}; table.insert(byZone[b], z) end
    for bi, b in ipairs(brackets) do
        y = PG.label(pg, y, format("%s %d-%d", NAME[line] or "", b.min, b.max))
        if b.text and b.text ~= "" then y = PG.para(pg, y, b.text) end
        for _, st in ipairs(byStep[bi] or {}) do
            local here = s and s >= st[1] and s < st[2]
            local craft = st[8] and CW.GameItem(st[8], st[4]) or st[4]
            local mats = {}
            for _, m in ipairs(st[6]) do mats[#mats + 1] = format("%d %s", m[2], m[3] and CW.GameItem(m[3], m[1]) or m[1]) end
            local notes = {}
            for _, n in ipairs(st[5]) do local t = V.NoteText(n); if t then notes[#notes + 1] = t end end
            local text = table.concat(mats, ", ")
            if #notes > 0 then text = text .. "\n" .. Theme.Hex("muted") .. table.concat(notes, " - ") .. "|r" end
            y = PG.cell(pg, y, { badge = format("%d-%d", st[1], st[2]), title = st[3] and format("%d x %s", st[3], craft) or craft, text = text, tip = st[8],
                right = here and L["You are here"] or nil, hl = here, dim = s and s >= st[2] })
        end
        for _, z in ipairs(byZone[bi] or {}) do
            local here = s and s >= z[1] and s < z[2]
            y = PG.cell(pg, y, { badge = format("%d-%d", z[1], z[2]), title = V.Zones(z[3]), right = here and L["You are here"] or nil, hl = here, dim = s and s >= z[2] })
        end
    end
    if R.gather and #R.gather > 0 then
        y = PG.label(pg, y + 4, L["By skill"])
        for _, g in ipairs(R.gather) do
            local here = s and s >= g[2]
            y = PG.cell(pg, y, { badge = tostring(g[2]), title = g[4] and CW.GameItem(g[4], g[1]) or g[1], text = V.Zones(g[3]), tip = g[4] })
        end
    end
    if R.shopping and #R.shopping > 0 then
        y = PG.label(pg, y + 4, L["Shopping list"])
        for _, m in ipairs(R.shopping) do
            y = PG.cell(pg, y, { title = m[4] and CW.GameItem(m[4], m[1]) or m[1], right = format("x %d", m[2]), right2 = SOURCE[m[3]], tip = m[4] })
        end
    end
    PG.finish(pg, y)
end

function LAYOUT.tips(pg, line, G, R)
    local y = PG.label(pg, 0, L["Tips"])
    for _, t in ipairs(G.tips or {}) do y = PG.cell(pg, y, { text = t }) end
    if G.faq and #G.faq > 0 then
        y = PG.label(pg, y + 4, L["Questions"])
        for i, q in ipairs(G.faq) do
            local key = line * 100 + i
            local open = V.open[key]
            y = PG.cell(pg, y, { title = q.q, text = open and q.a or nil, chev = open and "down" or "right", hl = open,
                click = function() V.open[key] = not V.open[key] or nil; V:Layout() end })
        end
    end
    PG.finish(pg, y)
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
local function paintChips()
    for line, c in pairs(chips) do
        local on = line == V.line
        c.label:SetTextColor(Theme.Color(on and "gold" or "muted"))
        Theme.SetBorderColor(c, on and "gold" or "border")
        c.icon:SetAlpha(on and 1 or 0.6)
    end
end

local CHIP_H, PER_ROW = 28, 6
local function placeChips(w)
    local gap = 6
    local cw = floor((w - (PER_ROW - 1) * gap) / PER_ROW)
    for i, line in ipairs(ORDER) do
        local c = chips[line]
        local col, row = (i - 1) % PER_ROW, floor((i - 1) / PER_ROW)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", col * (cw + gap), -row * (CHIP_H + gap))
        c:SetSize(cw, CHIP_H)
    end
end

function V:Create(parent, pad, anchorTop)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f
    local first
    for _, line in ipairs(ORDER) do if skill(line) then first = first or line end end
    V.line = V.line or first or ORDER[1]
    for _, line in ipairs(ORDER) do
        local c = CreateFrame("Button", nil, f, "BackdropTemplate")
        Theme.ApplyBackdrop(c, "bgRow", "border")
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.icon:SetSize(20, 20)
        c.icon:SetPoint("LEFT", 6, 0)
        local path = Theme.TabGlyphPath(line)
        if path then c.icon:SetTexture(path) end
        c.label = Theme.CreateFontString(c, 11, "muted")
        c.label:SetPoint("LEFT", c.icon, "RIGHT", 6, 0)
        c.label:SetPoint("RIGHT", -4, 0)
        c.label:SetJustifyH("LEFT")
        c.label:SetWordWrap(false)
        c.label:SetText(NAME[line] or "")
        c:SetScript("OnClick", function() V.line = line; V:Refresh() end)
        chips[line] = c
    end
    local chipsH = 2 * CHIP_H + 6 + 10
    f:SetScript("OnSizeChanged", function(_, w) placeChips(w) end)
    placeChips(900)
    body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", 0, -chipsH)
    body:SetPoint("BOTTOMRIGHT", 0, 0)
    sub = Theme.CreateSubTabs(body, { { id = "overview", label = L["Overview"] }, { id = "route", label = L["Route"] }, { id = "tips", label = L["Tips"] } },
        function(id) V.mode = id; V:Refresh() end)
    for id in pairs(LAYOUT) do pages[id] = PG.new(body, sub.height + 8, function() V:Layout() end) end
    sub:SetActive(V.mode)
    return f
end

function V:Refresh()
    if not self.frame then return end
    sub:SetActive(V.mode)
    for id, pg in pairs(pages) do pg.scroll:SetShown(id == V.mode) end
    paintChips()
    V:Layout()
end

function V:Layout()
    if not self.frame then return end
    local pg = pages[V.mode]
    if not pg then return end
    local line = V.line
    LAYOUT[V.mode](PG.begin(pg), line, (CW.ProfGuides or {})[line] or {}, (CW.ProfRoutes or {})[line] or {})
    if pg.head then pg.head:SetShown(V.mode == "overview") end
end

--- Item names arrive late: redraw once they have.
function V:Dirty()
    if not (self.frame and self.frame:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Layout() end)
end
