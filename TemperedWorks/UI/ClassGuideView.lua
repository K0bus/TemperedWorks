local ADDON_NAME, CW = ...
local L = CW.L

-- Class guide tab of the Advisor window (module ClassGuide, data Data/ClassGuides). Top: a class drop-down (yours first, marked) and
-- the specs of that class (the one you play is marked and selected by default); then three pages: Overview (stat priority,
-- strengths, races), Gear (sets with what you own, the Tier 0 alternative of long quest pieces, farm route, tier / trinkets /
-- enchants / consumables) Talents (point order per build) and Rotation (steps with spell icons, cooldowns, tips). Browsing another class or spec never changes
-- what is saved: the choice lives for the session only. Only Theme widgets.
local Theme = CW.Theme
local V = {}
CW.ClassGuideView = V

local CreateFrame, ipairs, pairs, format, max, min = CreateFrame, ipairs, pairs, string.format, math.max, math.min
local PG = CW.LevelingView.Page
local CG = CW.ClassGuide
local ROW_GAP, ICON, RIGHT_W = 4, 32, 120
local f, pg, classDD, setDD, t0Box, myBtn, counter, subTabs, gearTabs, buildDD
local chips = {}
V.page = "overview"
V.buildIdx = 1 -- selected talent build (session only)
V.gearPage = nil -- last entry of the Gear sub-menu (session only)
V.browsed = false

local SLOT_LABEL = { Head = "HEADSLOT", Neck = "NECKSLOT", Shoulders = "SHOULDERSLOT", Back = "BACKSLOT", Chest = "CHESTSLOT", Wrist = "WRISTSLOT",
    Gloves = "HANDSSLOT", Belt = "WAISTSLOT", Legs = "LEGSSLOT", Boots = "FEETSLOT", Ring1 = "FINGER0SLOT", Ring2 = "FINGER1SLOT",
    Trinket1 = "TRINKET0SLOT", Trinket2 = "TRINKET1SLOT", Weapon = "MAINHANDSLOT", MainHand = "MAINHANDSLOT", OffHand = "SECONDARYHANDSLOT",
    Ranged = "RANGEDSLOT", Relic = "RELICSLOT" }
-- Every string of the guide data is English; the French lines are keyed by that exact text (Locales/Guides_<CLASS>.lua), so
-- anything read from the data goes through T() at display time (L falls back on the English text).
-- Literal keys of the spec names (the data holds them in English; T() looks them up, this list lets tests/check_loc.py see them).
local SPEC_NAMES = { L["Balance"], L["Feral DPS"], L["Feral Tank"], L["Restoration"], L["Beast Mastery"], L["Marksmanship"], L["Survival"],
    L["Arcane"], L["Fire"], L["Frost"], L["Holy"], L["Protection"], L["Retribution"], L["Discipline"], L["Shadow"], L["Assassination"],
    L["Combat"], L["Subtlety"], L["Elemental"], L["Enhancement"], L["Affliction"], L["Demonology"], L["Destruction"], L["Arms"], L["Fury"] }
local function T(s)
    if type(s) == "string" and s ~= "" then
        -- bare spell ids ("spell 1248636" / "sort 1248636") are for the data reader, not for the player
        return (L[s]:gsub("%s*%(%s*[Ss]p?[eo]r?[lt]l?%s+%d+%s*%)", ""):gsub("%s*[,;]%s*[Ss]p?[eo]r?[lt]l?%s+%d+", ""))
    end
    return s
end
--- Tier 0 in place of Tier 0.5: the saved setting when the module has its db, else the view's own value.
local function useT0()
    if CG.db then return CG.db.useT0 ~= false end
    return V.useT0 ~= false
end
local function setUseT0(on)
    V.useT0 = on and true or false
    if CG.db then CG.db.useT0 = V.useT0 end
end
local function slotLabel(slot) return _G[SLOT_LABEL[slot] or ""] or slot end

local KIND = {}
local function kindLabel(kind)
    if not next(KIND) then
        KIND = { dungeon = L["Dungeon"], raid = L["Raid"], quest = L["Quest"], craft = L["Crafted"], vendor = L["Vendor"], currency = L["Currency"],
            rep = L["Reputation"], world = L["World drop"], pvp = L["PvP"], other = L["Other"] }
    end
    return KIND[kind] or KIND.other
end

local function className(token)
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token]) or token:sub(1, 1) .. token:sub(2):lower()
end
local function classHex(token)
    local r, g, b = Theme.ClassRGB(token)
    if not r then return "" end
    return format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
end

local function mine() return V.class == CG.PlayerClass() and V.spec == CG.Current(V.class) end
local function guide() return CG.Guide(V.class, V.spec) end

----------------------------------------------------------------------
-- Item and spell helpers
----------------------------------------------------------------------
local function itemIcon(id)
    local ok, icon = pcall(function() return select(5, C_Item.GetItemInfoInstant(id)) end)
    return ok and icon or nil
end
local function itemQuality(id)
    local ok, q = pcall(function() return select(3, C_Item.GetItemInfo(id)) end)
    return ok and q or nil
end

----------------------------------------------------------------------
-- Row pool (an icon, a name, a source line, a slot and a state mark), laid out by hand inside the page's scroll child
----------------------------------------------------------------------
local function newRow(pg)
    local b = CreateFrame("Button", nil, pg.content, "BackdropTemplate")
    Theme.Surface(b, "bgRow", "border")
    b.edge = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    b.edge:SetTexture(Theme.WHITE)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(ICON, ICON)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.edge:SetPoint("TOPLEFT", b.icon, "TOPLEFT", -1, 1)
    b.edge:SetPoint("BOTTOMRIGHT", b.icon, "BOTTOMRIGHT", 1, -1)
    b.title = Theme.CreateFontString(b, 13, "text")
    b.title:SetJustifyH("LEFT"); b.title:SetJustifyV("TOP"); b.title:SetWordWrap(true)
    b.sub = Theme.CreateFontString(b, 11, "muted")
    b.sub:SetJustifyH("LEFT"); b.sub:SetJustifyV("TOP"); b.sub:SetWordWrap(true)
    b.right = Theme.CreateFontString(b, 11, "muted")
    b.right:SetJustifyH("RIGHT"); b.right:SetJustifyV("TOP"); b.right:SetWordWrap(true)
    b.mark = Theme.CreateIcon(b, "check", 14, "done")
    b:SetScript("OnEnter", function(self)
        if not (self.item or self.spell) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.item then GameTooltip:SetHyperlink("item:" .. self.item)
        elseif GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(self.spell) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self)
        if self.item and IsShiftKeyDown and IsShiftKeyDown() and ChatEdit_InsertLink then
            local link = C_Item and C_Item.GetItemInfo and select(2, C_Item.GetItemInfo(self.item))
            if link then ChatEdit_InsertLink(link) return end
        end
        if self.onClick then self.onClick() end
    end)
    return b
end

--- One row at y; returns the y below. s = { item, spell, icon, name, sub, right, mark = "worn" | "bag" | "none", indent, compact, click, quality }.
local function row(pg, y, s)
    pg.nr = pg.nr + 1
    local b = pg.rows[pg.nr] or newRow(pg)
    pg.rows[pg.nr] = b
    local indent = s.indent or 0
    local hasIcon = not s.compact
    local left = indent + (hasIcon and (ICON + 14) or 10)
    local rightW = s.right and RIGHT_W or 0
    local sideW = rightW + (s.mark and 26 or 0) + 10
    local tw = max(120, pg.W - indent - left - sideW - 14)
    b.item, b.spell, b.onClick = s.item, s.spell, s.click
    b.icon:SetShown(hasIcon); b.edge:SetShown(hasIcon)
    if hasIcon then
        b.icon:ClearAllPoints(); b.icon:SetPoint("TOPLEFT", indent + 6, -5)
        b.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local q = s.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[s.quality]
        if q then b.edge:SetVertexColor(q.r, q.g, q.b) else b.edge:SetVertexColor(Theme.Color("border")) end
    end
    b.title:SetWidth(tw); b.title:SetText(s.name or "")
    b.sub:SetWidth(tw); b.sub:SetText(s.sub or "")
    local th = max(15, b.title:GetStringHeight() or 15)
    local sh = (s.sub and s.sub ~= "") and max(13, b.sub:GetStringHeight() or 13) or 0
    local h = max(hasIcon and (ICON + 10) or 24, 8 + th + (sh > 0 and (sh + 2) or 0) + 8)
    b.title:ClearAllPoints(); b.title:SetPoint("TOPLEFT", left, -7)
    b.sub:ClearAllPoints(); b.sub:SetPoint("TOPLEFT", left, -(7 + th + 2))
    b.right:SetShown(s.right ~= nil)
    if s.right then
        b.right:SetWidth(rightW); b.right:SetText(s.right)
        b.right:ClearAllPoints(); b.right:SetPoint("TOPRIGHT", -(14 + (s.mark and 26 or 0)), -9)
    end
    b.mark:SetShown(s.mark ~= nil)
    if s.mark then
        b.mark:SetTexture(Theme.IconPath(s.mark == "worn" and "check" or (s.mark == "bag" and "bag" or "cross")))
        b.mark:SetVertexColor(Theme.Color(s.mark == "worn" and "done" or (s.mark == "bag" and "rested" or "muted")))
        b.mark:ClearAllPoints(); b.mark:SetPoint("TOPRIGHT", -12, -9)
    end
    b:EnableMouse((s.item or s.spell or s.click) and true or false)
    b:SetHeight(h)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", indent, -y); b:SetPoint("TOPRIGHT", 0, -y)
    b:Show()
    return y + h + ROW_GAP
end

local function begin()
    PG.begin(pg)
    pg.nr = 0
end
local function finish(y)
    for i = pg.nr + 1, #pg.rows do pg.rows[i]:Hide() end
    PG.finish(pg, y)
end

local function bullet(t) return "- " .. t end
local function paras(y, list, hex)
    for _, t in ipairs(list or {}) do y = PG.para(pg, y, t, hex) end
    return y
end

--- Row of a guide item: icon, coloured name, source line; marks when `track` (state from CG.Owned).
local function itemRow(y, it, track, extra)
    extra = extra or {}
    local src = {}
    src[#src + 1] = kindLabel(it.kind)
    local entry = (it.kind == "dungeon" or it.kind == "raid") and CG.Instance(it.where, it.boss) or nil
    if it.where and it.where ~= "" then
        local w = entry and entry.name or T(it.where)
        if w ~= src[1] then src[#src + 1] = w end -- "World drop - World drop" says it once
    end
    if it.boss and it.boss ~= "" then src[#src + 1] = entry and CG.BossName(entry, it.boss) or T(it.boss) end
    local name = CW.GameItem(it.id, it.name)
    if extra.prefix then name = extra.prefix .. name end
    if extra.dim then name = Theme.Hex("muted") .. (extra.dimPrefix or "") .. name end
    return row(pg, y, { item = it.id, icon = itemIcon(it.id), quality = itemQuality(it.id), name = name,
        sub = table.concat(src, " - "), right = it.slot and slotLabel(it.slot) or nil, mark = track and (extra.state or "none") or nil,
        indent = extra.indent, compact = extra.compact })
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------
local PAGES = {}

function PAGES.overview(g, y)
    local meta = {}
    if g.updated then meta[#meta + 1] = g.updated end
    if g.patch then meta[#meta + 1] = L["Patch"] .. " " .. g.patch end
    y = PG.para(pg, y, T(g.intro) or "")
    y = PG.para(pg, y, Theme.Hex("muted") .. L["Source: Method"] .. (#meta > 0 and (" (" .. table.concat(meta, ", ") .. ")") or ""))
    y = PG.label(pg, y + 2, L["Stat priority"])
    local chain = {}
    for _, s in ipairs(g.stats or {}) do chain[#chain + 1] = T(s[1]) end
    y = PG.para(pg, y, Theme.Hex("goldBright") .. table.concat(chain, "  >  "))
    for i, s in ipairs(g.stats or {}) do
        y = PG.cell(pg, y, { badge = tostring(i), title = T(s[1]), text = s[2] and (Theme.Hex("muted") .. T(s[2])) or nil })
    end
    if g.statsNote then y = PG.para(pg, y + 2, Theme.Hex("muted") .. T(g.statsNote)) end
    if g.strengths and #g.strengths > 0 then
        y = PG.label(pg, y + 4, L["Strengths"])
        for _, t in ipairs(g.strengths) do y = PG.para(pg, y, Theme.Hex("done") .. "+ " .. "|r" .. T(t)) end
    end
    if g.weaknesses and #g.weaknesses > 0 then
        y = PG.label(pg, y + 4, L["Weaknesses"])
        for _, t in ipairs(g.weaknesses) do y = PG.para(pg, y, Theme.Hex("remaining") .. "- " .. "|r" .. T(t)) end
    end
    if g.races and #g.races > 0 then
        y = PG.label(pg, y + 4, L["Races"])
        local races = {}
        for _, r in ipairs(g.races) do races[#races + 1] = T(r) end
        y = PG.para(pg, y, table.concat(races, ", "))
    end
    return y
end

local function currentSet(g)
    local sets = g.gear and g.gear.sets or {}
    for _, s in ipairs(sets) do if s.id == V.setId then return s end end
    V.setId = sets[1] and sets[1].id or nil
    return sets[1]
end

local function hasHard(set)
    for _, it in ipairs(set.items) do if CG.IsHard(it) then return true end end
    return false
end

local T0TAG = function() return Theme.Hex("muted") .. "(T0) |r" end

local ENTRY_LABEL = {}
local function entryLabel(id)
    if not next(ENTRY_LABEL) then
        ENTRY_LABEL = { pieces = L["Pieces"], route = L["Farm route"], other = L["Other sources"], tier0 = L["Tier 0 set"],
            trinkets = L["Trinkets"], enchants = L["Enchants & consumables"] }
    end
    return ENTRY_LABEL[id] or id
end

--- What the Gear page offers for the shown spec: { set, route, entries, entry }. The route is computed once per redraw.
local function gearState(g)
    local gear = g.gear or {}
    local set = currentSet(g)
    local st = { set = set }
    if set then st.route = CG.FarmRoute(set, CG.GameEnv(), { useT0 = useT0(), class = V.class }) end
    local T0 = CW.ClassTier0 and CW.ClassTier0[V.class]
    st.tier0 = T0 and T0.items and true or false
    st.entries = CG.GearEntries({ hasSet = set ~= nil, route = st.route, tier0 = st.tier0, tiers = gear.tiers and #gear.tiers or 0,
        trinkets = gear.trinkets and #gear.trinkets or 0, enchants = g.enchants and #g.enchants or 0, consumables = g.consumables and #g.consumables or 0 })
    st.entry = CG.DefaultGearEntry(st.entries, V.gearPage, mine(), st.route)
    return st
end

local function drawPieces(g, y, st)
    local gear = g.gear or {}
    local set = st.set
    local track, env, t0 = mine(), CG.GameEnv(), useT0()
    if gear.status == "partial" then y = PG.para(pg, y, Theme.Hex("muted") .. L["Work in progress on Method: this gear section is not complete."]) end
    if not set then return PG.para(pg, y, Theme.Hex("muted") .. L["No gear list for this spec yet."]) end
    local have, total, states = 0, #set.items, nil
    if track then have, total, states = CG.Progress(set, env, { useT0 = t0, class = V.class }) end
    y = PG.label(pg, y + 2, T(set.name) .. (track and format("   %d/%d", have, total) or ""))
    for i, it in ipairs(set.items) do
        local alt = CG.Alternative(it, V.class)
        if alt and t0 then
            -- Tier 0 replaces the Tier 0.5 piece: the Tier 0 piece is the row, the Tier 0.5 piece stays as a small grey line
            local s2 = track and (CG.Owned(alt, env) or CG.Owned(it, env) or "none") or nil
            y = itemRow(y, alt, track, { state = s2, prefix = Theme.Hex("goldBright") .. L["Tier 0 alternative"] .. ": |r" })
            y = itemRow(y, it, false, { indent = 22, compact = true, dim = true, dimPrefix = L["Tier 0.5"] .. ": " })
        else
            y = itemRow(y, it, track, { state = states and states[i] or nil })
            if alt then
                local s2 = track and (CG.Owned(alt, env) or "none") or nil
                y = itemRow(y, alt, track, { state = s2, indent = 22, prefix = Theme.Hex("muted") .. L["Alternative"] .. ": |r" })
            end
        end
    end
    return y
end

--- The dungeon route. V.routeRows = places listed, V.routeMissing = pieces to find (checked by the draw smoke test).
local function drawRoute(g, y, st)
    local r = st.route
    if not r then return PG.para(pg, y, Theme.Hex("muted") .. L["No gear list for this spec yet."]) end
    V.routeRows, V.routeMissing = #r.instances, r.missing
    if r.missing == 0 then
        return PG.para(pg, y, Theme.Hex("done") .. L["All pieces owned: nothing to farm."])
    end
    y = PG.para(pg, y, format(L["%d piece(s) to find, in %d place(s)."], r.missing, #r.instances + (#r.other > 0 and 1 or 0)), "muted")
    if #r.instances == 0 then
        y = PG.para(pg, y, Theme.Hex("muted") .. L["Nothing to farm in dungeons: the missing pieces come from other sources."])
    end
    local level = UnitLevel and UnitLevel("player") or nil
    for _, p in ipairs(r.instances) do
        local entry = CG.Instance(p.name, p.hintBoss)
        local later = CG.IsLater(entry, level)
        local lv = entry and entry.lo and (entry.lo == entry.hi and tostring(entry.lo) or (entry.lo .. "-" .. tostring(entry.hi))) or nil
        local text = kindLabel(p.kind)
        if lv then text = text .. " - " .. L["Level"] .. " " .. lv end
        if later then text = text .. " - " .. Theme.Hex("goldBright") .. L["later"] .. "|r" .. Theme.Hex("muted") end
        y = PG.cell(pg, y, { title = entry and entry.name or T(p.name), text = Theme.Hex("muted") .. text,
            right = format(L["%d piece(s)"], p.count), dim = later or nil, chev = entry and "right" or nil,
            click = entry and function() if CW.JournalView and CW.JournalView.Show then CW.JournalView:Show(entry.inst.id) end end or nil })
        for _, b in ipairs(p.bosses) do
            y = row(pg, y, { compact = true, indent = 14, name = Theme.Hex("goldBright") .. (entry and CG.BossName(entry, b.name) or T(b.name)) })
            for _, it in ipairs(b.items) do
                y = itemRow(y, it, false, { indent = 14, prefix = it.alt and T0TAG() or nil })
            end
        end
        for _, it in ipairs(p.loose) do y = itemRow(y, it, false, { indent = 14, prefix = it.alt and T0TAG() or nil }) end
    end
    return y
end

--- The missing pieces that do not drop in a dungeon, grouped by kind.
local function drawOther(g, y, st)
    local groups = CG.OtherSources(st.route)
    V.otherGroups = #groups
    for _, gr in ipairs(groups) do
        y = PG.label(pg, y + 2, kindLabel(gr.kind) .. format("   %d", #gr.items))
        for _, it in ipairs(gr.items) do y = itemRow(y, it, false, { prefix = it.alt and T0TAG() or nil }) end
    end
    return y
end

local function drawTier0(g, y, st)
    local gear = g.gear or {}
    local track, env = mine(), CG.GameEnv()
    local T0 = CW.ClassTier0 and CW.ClassTier0[V.class]
    if T0 and T0.items then
        y = PG.label(pg, y + 2, L["Tier 0 set"] .. ": " .. T(T0.set or ""))
        for _, b in ipairs(T0.bonuses or {}) do y = PG.para(pg, y, Theme.Hex("muted") .. T(b)) end
        for _, it in ipairs(T0.items) do
            y = itemRow(y, it, track, { state = track and (CG.Owned(it, env) or "none") or nil })
        end
    end
    if gear.tiers and #gear.tiers > 0 then
        y = PG.label(pg, y + 4, L["Tier sets"])
        for _, t in ipairs(gear.tiers) do y = PG.cell(pg, y, { title = T(t.name), text = t.note and (Theme.Hex("muted") .. T(t.note)) or nil }) end
    end
    return y
end

local function drawTrinkets(g, y, st)
    local track, env = mine(), CG.GameEnv()
    y = PG.label(pg, y + 2, L["Trinkets"])
    for _, t in ipairs(g.gear and g.gear.trinkets or {}) do
        y = row(pg, y, { item = t.id, icon = itemIcon(t.id), quality = itemQuality(t.id), name = CW.GameItem(t.id, t.name), sub = T(t.note),
            mark = track and (CG.Owned({ slot = "Trinket1", id = t.id }, env) or "none") or nil })
    end
    return y
end

local function drawEnchants(g, y, st)
    if g.enchants and #g.enchants > 0 then
        y = PG.label(pg, y + 2, L["Enchants"])
        for _, e in ipairs(g.enchants) do y = PG.cell(pg, y, { title = T(e[2] or ""), right = T(e[1]) }) end
    end
    if g.consumables and #g.consumables > 0 then
        y = PG.label(pg, y + 4, L["Consumables"])
        for _, c in ipairs(g.consumables) do
            y = row(pg, y, { item = c.id, icon = itemIcon(c.id), quality = itemQuality(c.id), name = CW.GameItem(c.id, c.name), sub = T(c.note) })
        end
    end
    return y
end

local ENTRY_DRAW = { pieces = drawPieces, route = drawRoute, other = drawOther, tier0 = drawTier0, trinkets = drawTrinkets, enchants = drawEnchants }

function PAGES.gear(g, y)
    V.routeRows, V.routeMissing, V.otherGroups = nil, nil, nil
    local st = gearState(g)
    V.gearDrawn = st.entry
    return (ENTRY_DRAW[st.entry] or drawPieces)(g, y, st)
end

local function talentBuild(g)
    local builds = CG.TalentBuilds(V.class, V.spec)
    return builds[V.buildIdx] or builds[1], builds
end

function PAGES.talents(g, y)
    local build = talentBuild(g)
    if not build then return PG.para(pg, y, Theme.Hex("muted") .. L["No talent build for this spec yet."]) end
    if build.note and build.note ~= "" then y = PG.para(pg, y, Theme.Hex("muted") .. T(build.note)) end
    local rows = CG.TalentSteps(build)
    local level = mine() and UnitLevel and UnitLevel("player") or nil
    local nextLevel = level and CG.TalentProgress(rows, level) or nil
    if level then
        y = PG.para(pg, y, nextLevel and (Theme.Hex("goldBright") .. format(L["Next point: level %d"], nextLevel)) or (Theme.Hex("done") .. L["Build complete."]))
    end
    for _, r in ipairs(rows) do
        local nm = (CW.SpellIcon and CW.SpellIcon.Name(r.id)) or r.name or ("#" .. tostring(r.id))
        local lv = r.from == r.to and format(L["Level %d"], r.from) or format(L["Levels %d-%d"], r.from, r.to)
        local rk = r.rank1 == r.rank2 and format(L["Rank %d"], r.rank2) or format(L["Rank %d-%d"], r.rank1, r.rank2)
        local state = level and r.state or nil
        local hex = state == "later" and Theme.Hex("muted") or (state == "next" and Theme.Hex("goldBright") or "")
        y = row(pg, y, { spell = r.id, icon = CW.SpellIcon and CW.SpellIcon.Texture(r.id) or nil, name = hex .. nm,
            sub = Theme.Hex("muted") .. rk, right = lv, mark = state == "done" and "worn" or nil })
    end
    return y
end

function PAGES.rotation(g, y)
    local R = g.rotation or {}
    if R.intro then y = PG.para(pg, y, T(R.intro)) end
    for _, sec in ipairs(R.sections or {}) do
        y = PG.label(pg, y + 2, T(sec.name or ""))
        for i, st in ipairs(sec.steps or {}) do
            local id = st[2]
            y = row(pg, y, { spell = id, icon = id and CW.SpellIcon and CW.SpellIcon.Texture(id) or nil, compact = id == nil,
                name = Theme.Hex("gold") .. i .. ".|r " .. T(st[1] or ""),
                sub = (id and CW.SpellIcon and CW.SpellIcon.Name(id)) and (Theme.Hex("muted") .. CW.SpellIcon.Name(id)) or nil })
        end
    end
    if R.playstyle and #R.playstyle > 0 then
        y = PG.label(pg, y + 4, L["Playstyle"])
        y = paras(y, (function() local o = {}; for i, t in ipairs(R.playstyle) do o[i] = T(t) end return o end)())
    end
    if R.cooldowns and #R.cooldowns > 0 then
        y = PG.label(pg, y + 4, L["Cooldowns"])
        for _, c in ipairs(R.cooldowns) do y = PG.cell(pg, y, { title = T(c[1] or ""), text = c[2] and (Theme.Hex("muted") .. T(c[2])) or nil }) end
    end
    if g.tips and #g.tips > 0 then
        y = PG.label(pg, y + 4, L["Tips"])
        for _, t in ipairs(g.tips) do y = PG.para(pg, y, bullet(T(t))) end
    end
    return y
end

----------------------------------------------------------------------
-- Header
----------------------------------------------------------------------
local TOP1, TOP2, TOP3 = 0, 32, 64

local function select_(class, spec)
    V.class, V.spec = class, spec
    V.setId = nil; V.buildIdx = 1
    V.browsed = not mine() -- back on your own spec = follow it again
    V:Refresh()
end

local function classChoices()
    local mineC, out = CG.PlayerClass(), {}
    local function add(c)
        out[#out + 1] = { c, classHex(c) .. className(c) .. "|r" .. (c == mineC and ("  (" .. L["You"] .. ")") or "") }
    end
    if mineC and CG.SPECS[mineC] then add(mineC) end
    for _, c in ipairs(CG.CLASSES) do if c ~= mineC then add(c) end end
    return out
end

local function paintChips()
    local list = CG.SpecList(V.class)
    local cur = V.class == CG.PlayerClass() and CG.Current(V.class) or nil
    for i, b in ipairs(chips) do
        local key = list[i]
        b:SetShown(key ~= nil)
        if key then
            b.key = key
            local g = CG.Guide(V.class, key)
            b.text:SetText(T(g.name) .. (key == cur and ("  |cffffd100(" .. L["You"] .. ")|r") or ""))
            b.on = key == V.spec
            Theme.SetBorderColor(b, b.on and "gold" or "border")
            b.text:SetTextColor(Theme.Color(b.on and "goldBright" or "text"))
        end
    end
end

local function build(parent)
    classDD = Theme.CreateDropdown(parent, 170, classChoices, function(c)
        local spec = (c == CG.PlayerClass() and CG.Current(c)) or (CG.SpecList(c)[1])
        select_(c, spec)
    end)
    classDD:SetPoint("TOPLEFT", 0, -TOP1)
    for i = 1, 4 do
        local b = Theme.CreateButton(parent, 150, 24, "")
        b:SetPoint("TOPLEFT", 178 + (i - 1) * 154, -TOP1)
        b:SetScript("OnClick", function(self) select_(V.class, self.key) end)
        b:SetScript("OnLeave", function(self)
            Theme.SetBorderColor(self, self.on and "gold" or "border")
            self.text:SetTextColor(Theme.Color(self.on and "goldBright" or "text"))
        end)
        chips[i] = b
    end
    subTabs = Theme.CreateSubTabs(parent, { { id = "overview", label = L["Overview"] }, { id = "gear", label = L["Gear"] }, { id = "talents", label = L["Talents"] }, { id = "rotation", label = L["Rotation"] } },
        function(id) V.page = id; V:Refresh() end)
    subTabs:ClearAllPoints()
    subTabs:SetPoint("TOPLEFT", 0, -TOP2); subTabs:SetPoint("TOPRIGHT", 0, -TOP2)
    myBtn = Theme.CreateButton(parent, 150, 22, L["My spec"])
    myBtn:SetPoint("TOPRIGHT", -8, -(TOP2 + 3))
    myBtn:SetScript("OnClick", function() V.browsed = false; V:Refresh() end)
    setDD = Theme.CreateDropdown(parent, 190, function()
        local g, out = guide(), {}
        for _, s in ipairs(g and g.gear and g.gear.sets or {}) do out[#out + 1] = { s.id, T(s.name) } end
        return out
    end, function(id) V.setId = id; V:Refresh() end)
    setDD:SetPoint("TOPLEFT", 0, -TOP3)
    buildDD = Theme.CreateDropdown(parent, 300, function()
        local out = {}
        for i, b in ipairs(CG.TalentBuilds(V.class, V.spec)) do out[#out + 1] = { i, T(b.name or (L["Build"] .. " " .. i)) } end
        return out
    end, function(i) V.buildIdx = i; pg.scroll:SetVerticalScroll(0); V:Refresh() end)
    buildDD:SetPoint("TOPLEFT", 0, -TOP3)
    counter = Theme.CreateFontString(parent, 12, "goldBright")
    counter:SetPoint("LEFT", setDD, "RIGHT", 12, 0)
    t0Box = Theme.CreateCheckbox(parent, L["Use Tier 0 instead of Tier 0.5"], function(on) setUseT0(on); V:Refresh() end)
    t0Box:SetPoint("TOPRIGHT", -8, -(TOP3 + 4))
    gearTabs = Theme.CreateSubTabs(parent, { { id = "pieces", label = L["Pieces"] } }, function(id)
        if V.gearPage ~= id then pg.scroll:SetVerticalScroll(0) end
        V.gearPage = id; V:Refresh()
    end)
    gearTabs:ClearAllPoints()
    gearTabs:SetPoint("TOPLEFT", 0, -(TOP3 + 32)); gearTabs:SetPoint("TOPRIGHT", 0, -(TOP3 + 32))
end

function V:Create(parent, pad, top)
    f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, top)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f
    build(f)
    pg = PG.new(f, TOP2 + 34, function() V:Layout() end)
    pg.rows, pg.nr = {}, 0
    f:Hide()
    return f
end

----------------------------------------------------------------------
-- Refresh
----------------------------------------------------------------------
--- Select your own class and spec (unless you browse another one); the first class with data when yours has none.
local function followMine()
    local oc, os_ = V.class, V.spec
    local c = CG.PlayerClass()
    V.class = c
    V.spec = c and CG.Current(c) or nil
    if not V.spec then
        for _, k in ipairs(CG.CLASSES) do if CG.SpecList(k)[1] then V.class, V.spec = k, CG.SpecList(k)[1] break end end
    end
    if oc ~= V.class or os_ ~= V.spec then V.setId = nil; V.buildIdx = 1 end
end

function V:Show() self:Refresh() end

function V:Refresh()
    if not f then return end
    if not V.browsed or not V.class then
        followMine()
    end
    if not guide() then V.spec = CG.SpecList(V.class)[1] end
    classDD:SetValue(V.class)
    paintChips()
    local g = guide()
    local builds = CG.TalentBuilds(V.class, V.spec)
    local tabs = { { id = "overview", label = L["Overview"] }, { id = "gear", label = L["Gear"] } }
    if #builds > 0 then tabs[#tabs + 1] = { id = "talents", label = L["Talents"] } end
    tabs[#tabs + 1] = { id = "rotation", label = L["Rotation"] }
    if V.page == "talents" and #builds == 0 then V.page = "overview" end
    subTabs:SetActive(V.page)
    subTabs:SetEntries(tabs)
    if V.buildIdx > #builds then V.buildIdx = 1 end
    local isMine = mine()
    myBtn:SetShown(V.class ~= CG.PlayerClass() or not isMine)
    local gearPage = V.page == "gear" and g ~= nil
    local set = g and gearPage and currentSet(g) or nil
    setDD:SetShown(gearPage and set ~= nil)
    if set then setDD:SetValue(set.id) end
    t0Box:SetShown(gearPage and set ~= nil and hasHard(set))
    t0Box:SetChecked(useT0())
    counter:SetShown(gearPage and isMine and set ~= nil)
    if gearPage and isMine and set then
        local have, total = CG.Progress(set, CG.GameEnv(), { useT0 = useT0(), class = V.class })
        counter:SetText(format("%d/%d", have, total))
    end
    local talentPage = V.page == "talents" and g ~= nil and #builds > 0
    local pick = talentPage and #builds > 1
    buildDD:SetShown(pick)
    if pick then buildDD:SetValue(V.buildIdx) end
    gearTabs:SetShown(gearPage)
    local menuTop = TOP3 + 32
    if gearPage then
        local st = gearState(g)
        local list = {}
        for _, e in ipairs(st.entries) do
            list[#list + 1] = { id = e.id, label = entryLabel(e.id) .. (e.count and format(" (%d)", e.count) or "") }
        end
        gearTabs:SetActive(st.entry)
        gearTabs:SetEntries(list)
    end
    pg.scroll:ClearAllPoints()
    pg.scroll:SetPoint("TOPLEFT", 0, -(gearPage and (menuTop + 32) or (pick and (TOP3 + 34) or (TOP2 + 34))))
    pg.scroll:SetPoint("BOTTOMRIGHT", 0, 0)
    self:Layout()
end

function V:Layout()
    if not (f and pg and V.class) then return end
    begin()
    local g = guide()
    local y = 0
    if not g then
        y = PG.para(pg, y, Theme.Hex("muted") .. L["No guide for this class yet."])
    else
        if V.page == "overview" or not PAGES[V.page] then y = PAGES.overview(g, y) else y = PAGES[V.page](g, y) end
    end
    finish(y)
end

--- Item names and bags change: redraw once, a little later.
function V:Dirty()
    if not (f and f:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Refresh() end)
end
