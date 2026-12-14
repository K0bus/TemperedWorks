local ADDON_NAME, CW = ...
local L = CW.L

-- Angler's journal: every fish ever caught (account-wide), with mastery, first / last catch, best zone and records;
-- the zones you fished; totals, records and recent sessions; milestones. Opened by the panel's Journal button,
-- /tw fish journal or the key binding.

local Theme, FD = CW.Theme, CW.FishingData
local floor, max = math.floor, math.max
local format = string.format

local J = { page = "fish", filter = "all", sort = "count" }
CW.FishingJournal = J

local W, H, LIST_W, ROW = 700, 520, 300, 26
local f, sub, list, wide, detail

local function M() return CW.Fishing end
local function journal() local m = M(); return m and m.db and m.db.journal or FD.NewJournal() end
local function day(t) return t and date and date("%Y-%m-%d", t) or "?" end
local function mapName(map) return map and (M().MapName(map) or ("#" .. map)) or "?" end
local function hours(sec)
    sec = floor(sec or 0)
    if sec >= 3600 then return format(L["%dh %02dm"], floor(sec / 3600), floor(sec % 3600 / 60)) end
    return format(L["%d min"], floor(sec / 60))
end
local KIND = { fish = L["Fish"], rare = L["Trophy"], quest = L["Quest item"], chest = L["Chest"], clam = L["Clam"] }

----------------------------------------------------------------------
-- Pure: the fish page's entries. Collectible fish (caught or not) and everything else you fished.
-- filter: all | caught | missing ; sort: count | name (names from `nameOf`, may be nil while uncached).
----------------------------------------------------------------------
function J.Entries(j, filter, sort, nameOf)
    local seen, out = {}, {}
    local function add(id)
        if seen[id] then return end
        seen[id] = true
        local e = j.items[id]
        local n = e and e.n or 0
        if filter == "caught" and n == 0 then return end
        if filter == "missing" and n > 0 then return end
        out[#out + 1] = { id = id, n = n, e = e, name = nameOf and nameOf(id) or nil }
    end
    for _, id in ipairs(FD.Collectible()) do add(id) end
    for id in pairs(j.items) do add(id) end
    table.sort(out, function(a, b)
        if sort == "name" and (a.name or "") ~= (b.name or "") then return (a.name or "~") < (b.name or "~") end
        if a.n ~= b.n then return a.n > b.n end
        return a.id < b.id
    end)
    return out
end

----------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------
local function fishRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetTexture(Theme.WHITE)
    r.hl:SetVertexColor(Theme.Color("gold"))
    r.hl:SetAlpha(0)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(20, 20)
    r.icon:SetPoint("LEFT", 4, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetWordWrap(false)
    r.count = Theme.CreateFontString(r, 12, "sand")
    r.count:SetPoint("RIGHT", -10, 0)
    r.count:SetJustifyH("RIGHT")
    r.pips = {}
    for i = 1, 5 do
        local p = r:CreateTexture(nil, "ARTWORK")
        p:SetTexture(Theme.WHITE)
        p:SetSize(4, 4)
        p:SetPoint("RIGHT", r.count, "LEFT", -8 - (5 - i) * 6, 0)
        r.pips[i] = p
    end
    r.name:SetPoint("RIGHT", r.pips[1], "LEFT", -6, 0)
    r:SetScript("OnEnter", function(self) if J.sel ~= self.id then self.hl:SetAlpha(0.06) end end)
    r:SetScript("OnLeave", function(self) if J.sel ~= self.id then self.hl:SetAlpha(0) end end)
    r:SetScript("OnClick", function(self) J.sel = self.id; J.Refresh() end)
    return r
end

local function bindFish(r, it)
    local name, q, icon = CW.FishingView.ItemInfo(it.id)
    r.id = it.id
    r.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    r.icon:SetDesaturated(it.n == 0)
    r.icon:SetAlpha(it.n == 0 and 0.5 or 1)
    r.name:SetText(name or ("#" .. it.id))
    if it.n > 0 then r.name:SetTextColor(CW.FishingView.QualityRGB(q)) else r.name:SetTextColor(Theme.Color("muted")) end
    r.count:SetText(it.n > 0 and it.n or "")
    local tier = FD.Mastery(it.n)
    for i, p in ipairs(r.pips) do
        p:SetVertexColor(Theme.Color(i <= tier and "gold" or "border"))
        p:SetShown(it.n > 0)
    end
    r.hl:SetAlpha(J.sel == it.id and 0.12 or 0)
end

-- generic row: left text (+ optional icon), right text, optional progress bar under it
local function lineRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r.left = Theme.CreateFontString(r, 12, "text")
    r.left:SetPoint("TOPLEFT", 8, -4)
    r.left:SetWordWrap(false)
    r.right = Theme.CreateFontString(r, 12, "sand")
    r.right:SetPoint("TOPRIGHT", -14, -4)
    r.right:SetJustifyH("RIGHT")
    r.left:SetPoint("RIGHT", r.right, "LEFT", -10, 0)
    r.note = Theme.CreateFontString(r, 10, "muted")
    r.note:SetPoint("TOPLEFT", r.left, "BOTTOMLEFT", 0, -2)
    r.note:SetPoint("RIGHT", r, "RIGHT", -14, 0)
    r.note:SetWordWrap(false)
    r.bar = Theme.CreateProgressBar(r, 6, "gold")
    r.bar:SetPoint("BOTTOMLEFT", 8, 4)
    r.bar:SetPoint("BOTTOMRIGHT", -14, 4)
    return r
end

local function bindLine(r, it)
    r.left:SetText(it.left or "")
    r.left:SetTextColor(Theme.Color(it.head and "goldBright" or (it.done == false and "muted" or "text")))
    r.right:SetText(it.right or "")
    r.note:SetText(it.note or "")
    r.bar:SetShown(it.goal ~= nil)
    if it.goal then r.bar:SetProgress(it.have or 0, it.goal) end
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local function nameOf(id) return (CW.FishingView.ItemInfo(id)) end

function J.FillDetail()
    local j, id = journal(), J.sel
    local d = detail
    if not id then d:Hide(); return end
    d:Show()
    local e = j.items[id]
    local n = e and e.n or 0
    local name, q, icon = CW.FishingView.ItemInfo(id)
    d.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    d.icon:SetDesaturated(n == 0)
    d.name:SetText(name or ("#" .. id))
    d.name:SetTextColor(CW.FishingView.QualityRGB(n > 0 and q or nil))
    local kind = KIND[FD.ITEMS[id] or ""]
    d.kind:SetText(kind or L["Other catch"])
    local tier, goal = FD.Mastery(n)
    d.mastery:SetText(goal and format(L["Mastery %d/5 · next at %d"], tier, goal) or L["Mastery 5/5 · master angler"])
    d.bar:SetProgress(n, goal or n)

    local lines = {}
    local function add(label, value) if value then lines[#lines + 1] = Theme.Hex("muted") .. label .. "|r  " .. value end end
    if n > 0 then
        add(L["Caught"], format(L["%d times"], n))
        add(L["First"], day(e.first) .. (e.firstMap and (" · " .. mapName(e.firstMap)) or ""))
        add(L["Last"], e.last and day(e.last))
        local bz, bn = FD.BestZone(e)
        if bz then add(L["Best zone"], format("%s (%d)", mapName(bz), bn)) end
        if e.best then add(L["Most in one session"], tostring(e.best)) end
        local price = CW.ShoppingList and CW.ShoppingList.GetAHPrice and CW.ShoppingList.GetAHPrice(id)
        if price and price > 0 then add(L["Auction"], M().Money(price) .. "  ·  " .. format(L["all caught: %s"], M().Money(price * n))) end
    else
        lines[#lines + 1] = Theme.Hex("orange") .. L["Never caught yet."] .. "|r"
    end
    local zones = FD.ZonesOf(id)
    if #zones > 0 then
        local names = {}
        for i = 1, math.min(#zones, 6) do names[i] = mapName(zones[i]) end
        if #zones > 6 then names[#names + 1] = format(L["+%d more"], #zones - 6) end
        add(L["Where"], table.concat(names, ", "))
    end
    local t = FD.TIMED[id]
    if t and t.hours then add(L["When"], id == 13759 and L["at night (server time)"] or L["by day (server time)"]) end
    if t and t.months then add(L["When"], id == 13756 and L["spring and summer"] or L["autumn and winter"]) end
    local uses = M().CookingUses(id)
    if uses and #uses > 0 then
        local names = {}
        for i = 1, math.min(#uses, 4) do names[i] = (M().RecipeName(uses[i].id) or "?") .. " (" .. uses[i].low .. ")" end
        add(L["Cooking"], table.concat(names, ", "))
    end
    d.text:SetText(table.concat(lines, "\n"))
end

local function fishPage()
    local j = journal()
    local items = J.Entries(j, J.filter, J.sort, nameOf)
    list:SetItems(items)
    if not J.sel and items[1] and items[1].n > 0 then J.sel = items[1].id end
    J.FillDetail()
    local have, total = 0, 0
    for _, id in ipairs(FD.Collectible()) do total = total + 1; if j.items[id] and j.items[id].n > 0 then have = have + 1 end end
    f.status:SetText(format(L["Collection %d/%d"], have, total) .. "  ·  " .. format(L["%d catches"], j.totals.catches))
end

local function zonesPage()
    local m, rows = M(), {}
    local maps = {}
    for map, e in pairs(m.db.learn or {}) do if e.zone and e.zone.casts > 0 then maps[#maps + 1] = map end end
    table.sort(maps, function(a, b) return m.db.learn[a].zone.casts > m.db.learn[b].zone.casts end)
    for _, map in ipairs(maps) do
        local rec, zd = m.db.learn[map].zone, FD.Zone(map)
        local full = zd and zd.full
        local th, learned = FD.Threshold(full, rec)
        local have, total = m:Collection(zd)
        local parts = { format(L["%d casts"], rec.casts), format(L["%d escaped"], rec.escapes or 0) }
        if th then parts[#parts + 1] = learned and format(L["full catch at %d (learned)"], th) or format(L["full catch at %d"], th) end
        local obs = FD.Observed(rec)
        rows[#rows + 1] = { left = mapName(map), right = total > 0 and format("%d/%d", have, total) or "",
            note = table.concat(parts, "  ·  ") .. (obs and ("  ·  " .. format(L["%d%% caught"], floor(obs * 100 + 0.5))) or ""),
            goal = total > 0 and total or nil, have = have }
    end
    if #rows == 0 then rows[1] = { left = L["No zone fished yet."], done = false } end
    wide:SetItems(rows)
    f.status:SetText(format(L["%d zones fished"], #maps))
end

local RECORDS = {
    { key = "longest", label = L["Longest session"], fmt = hours },
    { key = "catches", label = L["Most catches in a session"], fmt = tostring },
    { key = "perHour", label = L["Best catches per hour"], fmt = function(v) return format("%.0f", v) end },
    { key = "goldHour", label = L["Best gold per hour"], fmt = function(v) return M().Money(v) end },
    { key = "points", label = L["Most points in a session"], fmt = tostring },
}

local function recordsPage()
    local j, m = journal(), M()
    local T, rows = j.totals, {}
    local distinct = 0
    for _, e in pairs(j.items) do if e.n > 0 then distinct = distinct + 1 end end
    local function head(text) rows[#rows + 1] = { left = text, head = true } end
    head(L["All time"])
    rows[#rows + 1] = { left = L["Time fishing"], right = hours(T.active) }
    rows[#rows + 1] = { left = L["Casts"], right = tostring(T.casts) }
    rows[#rows + 1] = { left = L["Catches"], right = tostring(T.catches),
        note = T.casts > 0 and format(L["%d%% of casts, %d escaped"], floor(T.catches / T.casts * 100 + 0.5), T.escapes) or nil }
    rows[#rows + 1] = { left = L["Different catches"], right = tostring(distinct) }
    rows[#rows + 1] = { left = L["Value"], right = m.Money(T.value) }
    rows[#rows + 1] = { left = L["Sessions"], right = tostring(T.sessions or 0) }
    head(L["Records"])
    for _, r in ipairs(RECORDS) do
        local rec = j.records[r.key]
        rows[#rows + 1] = { left = r.label, right = rec and r.fmt(rec.v) or "—",
            note = rec and (day(rec.t) .. (rec.map and (" · " .. mapName(rec.map)) or "")) or nil, done = rec ~= nil }
    end
    head(L["Recent sessions (this character)"])
    for i, s in ipairs(m.cdb.sessions or {}) do
        if i > 10 then break end
        rows[#rows + 1] = { left = (s.zone or "?") .. "  ·  " .. day(s.start), right = format(L["%d catches"], s.catches or 0),
            note = hours(s.active) .. "  ·  " .. m.Money(s.value or 0) .. ((s.points or 0) > 0 and ("  ·  +" .. s.points) or "") }
    end
    wide:SetItems(rows)
    f.status:SetText("")
end

----------------------------------------------------------------------
-- Milestones: cards (3 per row) with icon, title, what to do, progress bar, and the date once reached.
----------------------------------------------------------------------
local TITLES = {
    c1 = L["First bite"], c10 = L["Getting the hang of it"], c50 = L["Weekend angler"], c100 = L["Regular at the shore"],
    c250 = L["Patient line"], c500 = L["Seasoned angler"], c1000 = L["Master of the waters"], c2500 = L["Lake legend"],
    c5000 = L["Lord of the tides"], c10000 = L["Ten thousand splashes"], escape50 = L["The one that got away"],
    d5 = L["Curious"], d10 = L["Collector"], d20 = L["Ichthyologist"], d30 = L["Living encyclopedia"], dall = L["The whole journal"],
    m3 = L["Specialist"], m5 = L["Master of one fish"], m5x5 = L["Grand master"],
    night1 = L["Night owl"], night20 = L["Child of the moon"], sun1 = L["Early riser"], sun20 = L["Child of the sun"],
    bass = L["Summer catch"], squid = L["Winter catch"], deviate = L["Twisted waters"], grouper = L["Darkshore errand"],
    oily = L["Oily hands"], firefin = L["Fire in the water"], eel = L["Stonescale hunter"], lightning = L["Shocking"],
    sage = L["Sage advice"], lobster = L["Claws out"], whitescale = L["Salmon run"], mightfish = L["The big one"],
    tasty = L["Tastyfish hoarder"], pagle = L["Nat Pagle's friend"],
    t1 = L["Weighing it"], t10 = L["Trophy wall"], t50 = L["Tall tales"], tk3 = L["Mud and whiskers"], tkall = L["Every trophy"],
    chest1 = L["Message in a crate"], chest10 = L["Salvager"], chest50 = L["Sunken fortune"],
    clam10 = L["Clam digger"], clam50 = L["Pearl seeker"], clam200 = L["Shell game"],
    gold1 = L["Pocket money"], gold10 = L["Fish market"], gold100 = L["Fish tycoon"],
    z3 = L["Day trip"], z5 = L["Wanderer"], z10 = L["Explorer of shores"], z20 = L["Every river"], z30 = L["World angler"],
    h1 = L["First hour"], h5 = L["Afternoon off"], h10 = L["Dedicated"], h24 = L["A full day"], h50 = L["Zen"], h100 = L["Way of life"],
    s75 = L["Apprentice angler"], s150 = L["Journeyman angler"], s225 = L["Expert angler"], s300 = L["Artisan angler"],
    ses10 = L["Back again"], ses50 = L["Faithful"], rc50 = L["Busy morning"], rc100 = L["Full basket"], rc200 = L["Marathon"],
    ph100 = L["Quick hands"], ph150 = L["Lightning reflexes"], gh1 = L["Paying hobby"], gh5 = L["Gold rush"], pts10 = L["Fast learner"],
}
local CAT_LABEL = { catches = L["Catches"], collection = L["Collection"], fish = L["Remarkable fish"], rare = L["Trophies"],
    treasure = L["Treasure"], zones = L["Zones"], time = L["Time"], skill = L["Skill"], sessions = L["Sessions"] }

function J.GoalTitle(g) return TITLES[g.id] or g.id end
function J.GoalIcon(g)
    if type(g.icon) == "number" then return select(3, CW.FishingView.ItemInfo(g.icon)) or "Interface\\Icons\\INV_Misc_QuestionMark" end
    return Theme.IconPath(g.icon or "fish")
end

local function money(c) return M().Money(c) end
--- What to do, in words.
function J.GoalText(g, n)
    local v = g.v
    if g.item then return format(L["Catch %s × %s."], n, nameOf(g.item) or ("#" .. g.item)) end
    if g.id == "dall" then return format(L["Catch every fish of the journal (%d)."], n) end
    if g.id == "m3" then return L["Catch one fish 100 times."] end
    if v == "mastery5" then return n == 1 and L["Catch one fish 500 times."] or format(L["Catch %d fish 500 times each."], n) end
    local T = {
        catches = L["Catch %s fish."], escapes = L["Let %s fish get away."], distinct = L["Catch %s different fish."],
        natPagle = L["Catch Nat Pagle's %s fish (Feralas Ahi, Sar'theris Striker, Savage Coast Blue Sailfin, Misty Reed Mahi Mahi)."],
        trophies = L["Catch %s trophy fish (the heavy Mud Snappers and Catfish)."], trophyKinds = L["Catch %s kinds of trophy fish."],
        chests = L["Fish up %s chests or floating crates."], clams = L["Fish up %s clams."], zones = L["Fish in %s zones."],
        hours = L["Fish for %s hours in all."], skill = L["Reach fishing %s."], sessions = L["Fish %s sessions."],
        recordCatches = L["Catch %s fish in one session."], recordPerHour = L["Reach %s catches per hour in a session of 10 minutes or more."],
        recordPoints = L["Gain %s fishing points in one session."],
    }
    if v == "value" then return format(L["Fish %s worth of catches in all."], money(n)) end
    if v == "recordGold" then return format(L["Reach %s per hour in a session of 10 minutes or more."], money(n)) end
    return format(T[v] or "%s", n)
end

local function countText(g, have, n)
    if g.v == "value" or g.v == "recordGold" then return money(have) .. " / " .. money(n) end
    return format("%d / %d", have, n)
end

--- Pure: the cards to show for a category (`all` or a key) and a state (`all`, `open`, `done`), in catalogue order,
--- with the reached ones after the others when the state is `all`.
function J.GoalCards(list, cat, state)
    local open, done = {}, {}
    for _, m in ipairs(list) do
        if cat == "all" or m.g.cat == cat then
            if m.done then done[#done + 1] = m else open[#open + 1] = m end
        end
    end
    if state == "open" then return open end
    if state == "done" then return done end
    -- in progress first, the closest to done at the top
    table.sort(open, function(a, b)
        local pa, pb = a.have / math.max(1, a.goal), b.have / math.max(1, b.goal)
        if pa ~= pb then return pa > pb end
        return false
    end)
    for _, m in ipairs(done) do open[#open + 1] = m end
    return open
end

local CARD_H, CARD_GAP = 100, 8

local function card(parent)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(34, 34)
    c.icon:SetPoint("TOPLEFT", 10, -10)
    c.ring = c:CreateTexture(nil, "BORDER")
    c.ring:SetTexture(Theme.WHITE)
    c.ring:SetPoint("TOPLEFT", c.icon, "TOPLEFT", -1, 1)
    c.ring:SetPoint("BOTTOMRIGHT", c.icon, "BOTTOMRIGHT", 1, -1)
    c.check = Theme.CreateIcon(c, "check", 14, "green")
    c.check:SetPoint("TOPRIGHT", -8, -8)
    c.title = Theme.CreateFontString(c, 12, "text")
    c.title:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 10, 0)
    c.title:SetPoint("RIGHT", c.check, "LEFT", -4, 0)
    c.title:SetWordWrap(false)
    c.desc = Theme.CreateFontString(c, 10, "muted")
    c.desc:SetPoint("TOPLEFT", c.title, "BOTTOMLEFT", 0, -4)
    c.desc:SetPoint("RIGHT", c, "RIGHT", -10, 0)
    c.desc:SetJustifyV("TOP")
    c.desc:SetWordWrap(true)
    c.desc:SetHeight(26)
    c.bar = Theme.CreateProgressBar(c, 6, "gold")
    c.bar:SetPoint("BOTTOMLEFT", 10, 10)
    c.bar:SetPoint("BOTTOMRIGHT", -10, 10)
    c.count = Theme.CreateFontString(c, 10, "sand")
    c.count:SetPoint("BOTTOMRIGHT", c.bar, "TOPRIGHT", 0, 4)
    c.count:SetJustifyH("RIGHT")
    c.cat = Theme.CreateFontString(c, 9, "muted")
    c.cat:SetPoint("BOTTOMLEFT", c.bar, "TOPLEFT", 0, 4)
    c:EnableMouse(true)
    c:SetScript("OnEnter", function(self)
        if not self.m then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(J.GoalTitle(self.m.g), Theme.Color("goldBright"))
        GameTooltip:AddLine(J.GoalText(self.m.g, self.m.goal), Theme.Color("text"))
        GameTooltip:AddLine(countText(self.m.g, self.m.have, self.m.goal), Theme.Color("muted"))
        if self.m.done and self.m.at and self.m.at > 0 then GameTooltip:AddLine(format(L["Reached on %s"], day(self.m.at)), Theme.Color("green")) end
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return c
end

local function bindCard(c, m)
    c.m = m
    if not m then c:Hide(); return end
    c:Show()
    local g = m.g
    c.icon:SetTexture(J.GoalIcon(g))
    if type(g.icon) == "number" then
        c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); c.icon:SetVertexColor(1, 1, 1)
    else
        c.icon:SetTexCoord(0, 1, 0, 1); c.icon:SetVertexColor(Theme.Color(m.done and "goldBright" or "sand"))
    end
    c.icon:SetDesaturated(not m.done and m.have == 0)
    c.ring:SetVertexColor(Theme.Color(m.done and "gold" or "border"))
    c.title:SetText(J.GoalTitle(g))
    c.title:SetTextColor(Theme.Color(m.done and "goldBright" or "text"))
    c.desc:SetText(J.GoalText(g, m.goal))
    c.cat:SetText(CW.Upper(CAT_LABEL[g.cat] or ""))
    c.check:SetShown(m.done)
    Theme.SetBorderColor(c, m.done and "gold" or "border")
    c.bar:SetProgress(m.have, math.max(1, m.goal))
    if m.done then
        c.count:SetText(Theme.Hex("green") .. ((m.at and m.at > 0) and format(L["Reached on %s"], day(m.at)) or L["Done"]) .. "|r")
    else
        c.count:SetText(countText(g, m.have, m.goal))
    end
    c:SetAlpha((m.done or m.have > 0) and 1 or 0.72)
end

local function cardRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r.cards = {}
    for i = 1, 3 do r.cards[i] = card(r) end
    r:SetScript("OnSizeChanged", function(self, w)
        local cw = (w - 2 * CARD_GAP) / 3
        for i, c in ipairs(self.cards) do
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", (i - 1) * (cw + CARD_GAP), 0)
            c:SetSize(cw, CARD_H)
        end
    end)
    return r
end

local function bindRow(r, row)
    for i = 1, 3 do bindCard(r.cards[i], row[i]) end
end

local CATS = { "all" }
for _, k in ipairs(FD.GOAL_CATS) do CATS[#CATS + 1] = k end
local STATES = { all = "open", open = "done", done = "all" }
local STATE_LABEL = { all = L["All"], open = L["In progress"], done = L["Reached"] }

local function milestonesPage()
    local m = M()
    local sk = m:Skill()
    local list_ = FD.Milestones(journal(), sk and sk.rank)
    local done = 0
    for _, x in ipairs(list_) do if x.done then done = done + 1 end end
    local cards = J.GoalCards(list_, J.goalCat or "all", J.goalState or "all")
    local rows = {}
    for i = 1, #cards, 3 do rows[#rows + 1] = { cards[i], cards[i + 1], cards[i + 2] } end
    f.goalList:SetItems(rows)
    f.goalCat.text:SetText(J.goalCat and J.goalCat ~= "all" and CAT_LABEL[J.goalCat] or L["Every category"])
    f.goalState.text:SetText(STATE_LABEL[J.goalState or "all"])
    f.goalBar:SetProgress(done, math.max(1, #list_))
    f.goalSum:SetText(format(L["%d/%d milestones"], done, #list_) .. "  ·  " .. format("%d%%", floor(done / math.max(1, #list_) * 100 + 0.5)))
    f.status:SetText(format(L["%d/%d milestones"], done, #list_))
end

local function buildGoals(body, top)
    local p = CreateFrame("Frame", nil, body)
    p:SetPoint("TOPLEFT", 0, top)
    p:SetPoint("BOTTOMRIGHT", 0, 0)
    f.goalPage = p
    f.goalCat = Theme.CreateButton(p, 150, 20, "")
    f.goalCat:SetPoint("TOPLEFT", 0, 0)
    f.goalCat:SetScript("OnClick", function(_, button)
        local cur = J.goalCat or "all"
        local idx = 1
        for i, k in ipairs(CATS) do if k == cur then idx = i end end
        idx = (button == "RightButton") and ((idx - 2) % #CATS + 1) or (idx % #CATS + 1)
        J.goalCat = CATS[idx]
        J.Refresh()
    end)
    if f.goalCat.RegisterForClicks then f.goalCat:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    f.goalState = Theme.CreateButton(p, 100, 20, "")
    f.goalState:SetPoint("LEFT", f.goalCat, "RIGHT", 6, 0)
    f.goalState:SetScript("OnClick", function() J.goalState = STATES[J.goalState or "all"]; J.Refresh() end)
    f.goalSum = Theme.CreateFontString(p, 11, "sand")
    f.goalSum:SetPoint("TOPRIGHT", 0, -4)
    f.goalSum:SetJustifyH("RIGHT")
    f.goalBar = Theme.CreateProgressBar(p, 6, "gold")
    f.goalBar:SetPoint("TOPLEFT", 0, -28)
    f.goalBar:SetPoint("TOPRIGHT", 0, -28)
    f.goalList = CW.VirtualList.Create(p, CARD_H + CARD_GAP, cardRow, bindRow)
    f.goalList.frame:SetPoint("TOPLEFT", 0, -44)
    f.goalList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local FILTERS = { all = "caught", caught = "missing", missing = "all" }
local FILTER_LABEL = { all = L["All"], caught = L["Caught"], missing = L["Missing"] }

local function build()
    f = CreateFrame("Frame", "TemperedWorksFishingJournal", UIParent, "BackdropTemplate")
    f:SetSize(W, H)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "border") end
    Theme.CloseOnEscape(f)

    f.title = Theme.CreateTitle(f, 18, "goldBright")
    f.title:SetPoint("TOPLEFT", 18, -16)
    f.title:SetText(L["Angler's journal"])
    f.close = Theme.CreateIconButton(f, 22, "x", L["Close"])
    f.close:SetPoint("TOPRIGHT", -12, -12)
    f.close:SetScript("OnClick", function() f:Hide() end)
    f.status = Theme.CreateFontString(f, 11, "muted")
    f.status:SetPoint("RIGHT", f.close, "LEFT", -12, 0)
    f.status:SetJustifyH("RIGHT")

    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", 12, -48)
    body:SetPoint("BOTTOMRIGHT", -12, 12)
    sub = Theme.CreateSubTabs(body, { { id = "fish", label = L["Catches"] }, { id = "zones", label = L["Zones"] },
        { id = "records", label = L["Records"] }, { id = "goals", label = L["Milestones"] } },
        function(id) J.page = id; J.Refresh() end)
    for _, b in pairs(sub.tabs) do b:SetWidth(max(96, floor((b.text:GetStringWidth() or 0) + 24))) end
    local x = 8
    for _, id in ipairs({ "fish", "zones", "records", "goals" }) do
        local b = sub.tabs[id]; b:ClearAllPoints(); b:SetPoint("LEFT", sub, "LEFT", x, 0); x = x + b:GetWidth() + 2
    end
    local top = -(sub.height + 10)

    -- fish page: filter / sort, list, detail
    f.fishPage = CreateFrame("Frame", nil, body)
    f.fishPage:SetPoint("TOPLEFT", 0, top)
    f.fishPage:SetPoint("BOTTOMRIGHT", 0, 0)
    f.filter = Theme.CreateButton(f.fishPage, 96, 20, "")
    f.filter:SetPoint("TOPLEFT", 0, 0)
    f.filter:SetScript("OnClick", function() J.filter = FILTERS[J.filter]; J.Refresh() end)
    f.sort = Theme.CreateButton(f.fishPage, 96, 20, "")
    f.sort:SetPoint("LEFT", f.filter, "RIGHT", 6, 0)
    f.sort:SetScript("OnClick", function() J.sort = J.sort == "count" and "name" or "count"; J.Refresh() end)
    local box = CreateFrame("Frame", nil, f.fishPage, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 0, -28)
    box:SetPoint("BOTTOMLEFT", 0, 0)
    box:SetWidth(LIST_W)
    Theme.Surface(box, "bgRow", "border")
    list = CW.VirtualList.Create(box, ROW, fishRow, bindFish)
    list.frame:SetPoint("TOPLEFT", 4, -4)
    list.frame:SetPoint("BOTTOMRIGHT", -4, 4)

    detail = CreateFrame("Frame", nil, f.fishPage)
    detail:SetPoint("TOPLEFT", box, "TOPRIGHT", 18, 0)
    detail:SetPoint("BOTTOMRIGHT", 0, 0)
    detail.icon = detail:CreateTexture(nil, "ARTWORK")
    detail.icon:SetSize(40, 40)
    detail.icon:SetPoint("TOPLEFT", 0, -2)
    detail.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    detail.name = Theme.CreateTitle(detail, 16, "text")
    detail.name:SetPoint("TOPLEFT", detail.icon, "TOPRIGHT", 12, -2)
    detail.name:SetPoint("RIGHT", detail, "RIGHT", 0, 0)
    detail.name:SetWordWrap(false)
    detail.kind = Theme.CreateFontString(detail, 11, "muted")
    detail.kind:SetPoint("TOPLEFT", detail.name, "BOTTOMLEFT", 0, -4)
    detail.mastery = Theme.CreateFontString(detail, 11, "sand")
    detail.mastery:SetPoint("TOPLEFT", detail.icon, "BOTTOMLEFT", 0, -16)
    detail.bar = Theme.CreateProgressBar(detail, 6, "gold")
    detail.bar:SetPoint("TOPLEFT", detail.mastery, "BOTTOMLEFT", 0, -6)
    detail.bar:SetPoint("RIGHT", detail, "RIGHT", 0, 0)
    detail.text = Theme.CreateFontString(detail, 12, "text")
    detail.text:SetPoint("TOPLEFT", detail.bar, "BOTTOMLEFT", 0, -14)
    detail.text:SetPoint("RIGHT", detail, "RIGHT", 0, 0)
    detail.text:SetJustifyH("LEFT")
    detail.text:SetJustifyV("TOP")
    detail.text:SetSpacing(5)
    detail.text:SetWordWrap(true)

    -- other pages: one full-width list
    local wbox = CreateFrame("Frame", nil, body, "BackdropTemplate")
    wbox:SetPoint("TOPLEFT", 0, top)
    wbox:SetPoint("BOTTOMRIGHT", 0, 0)
    Theme.Surface(wbox, "bgRow", "border")
    f.widePage = wbox
    wide = CW.VirtualList.Create(wbox, 40, lineRow, bindLine)
    wide.frame:SetPoint("TOPLEFT", 4, -4)
    wide.frame:SetPoint("BOTTOMRIGHT", -4, 4)
    buildGoals(body, top)
    f:SetScript("OnShow", function() J.Refresh() end)
end

function J.Refresh()
    if not (f and f:IsShown() and M()) then return end
    sub:SetActive(J.page)
    f.fishPage:SetShown(J.page == "fish")
    f.goalPage:SetShown(J.page == "goals")
    f.widePage:SetShown(J.page ~= "fish" and J.page ~= "goals")
    if J.page == "fish" then
        f.filter.text:SetText(FILTER_LABEL[J.filter])
        f.sort.text:SetText(J.sort == "count" and L["By count"] or L["By name"])
        fishPage()
    elseif J.page == "zones" then zonesPage()
    elseif J.page == "records" then recordsPage()
    else milestonesPage() end
end

function J:Open(page)
    if not f then build() end
    if page then J.page = page end
    f:Show()
    J.Refresh()
end
function J:Close() if f then f:Hide() end end
function J:IsShown() return f and f:IsShown() or false end
function J:Toggle() if J:IsShown() then J:Close() else J:Open() end end

_G.BINDING_NAME_TEMPEREDWORKS_FISHJOURNAL = L["Angler's journal"]
function TemperedWorks_ToggleFishingJournal() J:Toggle() end
