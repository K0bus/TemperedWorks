local ADDON_NAME, CW = ...
local L = CW.L

-- Home of the Advisor window: your character in 3D with its XP bar, the progress along 1-60, the zone and dungeon the leveling guide
-- sends you to, the waylaid crates in your bags (and the cheapest lot to fill each), and the top suggestions.
local Theme = CW.Theme
local V = {}
CW.HomeView = V

local CreateFrame, ipairs, format, floor, max, min = CreateFrame, ipairs, string.format, math.floor, math.max, math.min
local GAP, LEFT_W, MODEL_H, ROW = 10, 290, 470, 34
local page, content, model, card = nil, nil, nil, {}
local crateRows, sugRows = {}, {}

local function money(c) return CW.Loot and CW.Loot.Money and CW.Loot.Money(c) or tostring(floor(c or 0)) end
local function level() return (UnitLevel and UnitLevel("player")) or 1 end
local function horde() return UnitFactionGroup and UnitFactionGroup("player") == "Horde" end

--- Pure: the leveling rows for a level: the rows of the guide (faction rows below 30, shared rows from 30) whose range holds it,
--- and the dungeon to run: the one whose best levels hold it with the most quest XP for the side, else the next one coming.
function V.Advice(G, lvl, isHorde)
    local rows = {}
    for _, r in ipairs(lvl < 30 and G.zones[isHorde and "horde" or "alliance"] or G.zones.both) do
        if lvl >= r[1] and lvl <= r[2] then rows[#rows + 1] = r end
    end
    local side, best, nextUp = isHorde and "h" or "a", nil, nil
    for _, d in ipairs(G.dungeons) do
        local q = d[side]
        if q and d.b1 ~= 60 then
            local xp = q[2] or 0
            if lvl >= d.b1 and lvl <= d.b2 then
                if not best or xp > (best[side][2] or 0) then best = d end
            elseif d.b1 > lvl and (not nextUp or d.b1 < nextUp.b1) then nextUp = d end
        end
    end
    return rows, best, best == nil and nextUp or nil
end

--- Pure: crates (data rows) you hold, from a count function: { { crate, n } } by id.
function V.OwnedCrates(data, count)
    local out = {}
    for _, crate in ipairs(data.crates) do
        local n = count(crate.id)
        if n and n > 0 then out[#out + 1] = { crate = crate, n = n } end
    end
    return out
end

local function itemName(id)
    local n = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(id)
    if not n and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
    return n or ("#" .. id)
end

local function newCard(title)
    local c = CreateFrame("Frame", nil, content, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.title = Theme.CreateFontString(c, 10, "muted")
    c.title:SetPoint("TOPLEFT", 14, -12)
    c.title:SetText(CW.Upper(title))
    c.div = Theme.CreateDivider(c, "border")
    c.div:SetPoint("TOPLEFT", c.title, "TOPRIGHT", 8, -5)
    c.div:SetPoint("RIGHT", c, "RIGHT", -14, 0)
    return c
end

local function text(parent, size, color, wrap)
    local fs = Theme.CreateFontString(parent, size, color)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(wrap or false)
    return fs
end

----------------------------------------------------------------------
-- Build (once)
----------------------------------------------------------------------
local function build()
    -- left: the character
    local c = card.me or newCard(L["Your character"])
    card.me = c
    model = CreateFrame("PlayerModel", nil, c)
    model:SetPoint("TOPLEFT", 8, -30)
    model:SetPoint("BOTTOMRIGHT", -8, 110)
    model:EnableMouse(true)
    model:SetScript("OnMouseDown", function(self) self.drag = GetCursorPosition and GetCursorPosition() end)
    model:SetScript("OnMouseUp", function(self) self.drag = nil end)
    model:SetScript("OnUpdate", function(self)
        if self.drag and GetCursorPosition then
            local x = GetCursorPosition()
            self.rot = (self.rot or 0) + (x - self.drag) * 0.01
            self.drag = x
            self:SetRotation(self.rot)
        end
    end)
    c.name = Theme.CreateTitle(c, 18, "sand")
    c.name:SetPoint("BOTTOM", c, "BOTTOM", 0, 84)
    c.sub = Theme.CreateFontString(c, 12, "muted")
    c.sub:SetPoint("TOP", c.name, "BOTTOM", 0, -4)
    c.bar = Theme.CreateProgressBar(c, 14, "gold")
    c.bar:SetPoint("BOTTOMLEFT", 16, 30)
    c.bar:SetPoint("BOTTOMRIGHT", -16, 30)
    c.xp = Theme.CreateFontString(c, 11, "muted")
    c.xp:SetPoint("TOP", c.bar, "BOTTOM", 0, -6)

    -- right
    local w = newCard(L["Where to go"]); card.where = w
    w.zones = text(w, 16, "sand", true)
    w.range = text(w, 12, "goldBright")
    w.dungeon = text(w, 12, "text", true)
    w.btn = Theme.CreateButton(w, 130, 24, L["Open the guide"])

    local p = newCard(L["Your progress"]); card.progress = p
    p.bar = Theme.CreateProgressBar(p, 12, "gold")
    p.line = text(p, 12, "text", true)

    local k = newCard(L["Crates in your bags"]); card.crates = k
    k.empty = text(k, 12, "muted", true)
    k.btn = Theme.CreateButton(k, 110, 22, L["Open"])

    local s = newCard(L["Suggestions"]); card.sug = s
    s.empty = text(s, 12, "muted")
end

local function crateRow(i)
    local r = crateRows[i]
    if not r then
        r = CreateFrame("Frame", nil, card.crates)
        r:SetHeight(ROW)
        r.name = text(r, 13, "sand")
        r.name:SetPoint("TOPLEFT", 0, -2)
        r.lot = text(r, 11, "muted")
        r.lot:SetPoint("TOPLEFT", 0, -18)
        r.right = Theme.CreateFontString(r, 12, "goldBright")
        r.right:SetPoint("TOPRIGHT", 0, -2)
        r.right:SetJustifyH("RIGHT")
        crateRows[i] = r
    end
    return r
end

local function sugRow(i)
    local r = sugRows[i]
    if not r then
        r = CreateFrame("Frame", nil, card.sug)
        r:SetHeight(ROW)
        r.title = text(r, 13, "text")
        r.title:SetPoint("TOPLEFT", 0, -2)
        r.sub = text(r, 11, "muted")
        r.sub:SetPoint("TOPLEFT", 0, -18)
        r.btn = Theme.CreateButton(r, 84, 22, "")
        r.btn:SetPoint("RIGHT", 0, 0)
        r.title:SetPoint("RIGHT", r.btn, "LEFT", -10, 0)
        r.sub:SetPoint("RIGHT", r.btn, "LEFT", -10, 0)
        r.btn:SetScript("OnClick", function()
            local A = CW.Modules.Get("Advisor")
            if A and r.act then A:Act(r.act) end
        end)
        sugRows[i] = r
    end
    return r
end

----------------------------------------------------------------------
-- Layout
----------------------------------------------------------------------
function V:Layout()
    local A = self.A
    if not (content and A) then return end
    local W = max(560, content:GetWidth() or 0)
    local lw = W < 760 and 240 or LEFT_W
    local rx, rw = lw + GAP, W - lw - GAP
    local lvl, side = level(), horde()

    -- character
    local me = card.me
    me:ClearAllPoints(); me:SetPoint("TOPLEFT", 0, 0); me:SetSize(lw, MODEL_H)
    if model.SetUnit then model:SetUnit("player") end
    local name = UnitName and UnitName("player") or ""
    local class, classFile = "", nil
    if UnitClass then class, classFile = UnitClass("player") end
    local col = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    me.name:SetText(name)
    if col then me.name:SetTextColor(col.r, col.g, col.b) end
    me.sub:SetText(format(L["Level %d %s %s"], lvl, (UnitRace and UnitRace("player")) or "", class or ""))
    local xp, xpMax = UnitXP and UnitXP("player") or 0, UnitXPMax and UnitXPMax("player") or 0
    local rested = GetXPExhaustion and GetXPExhaustion() or 0
    me.bar:SetProgress(xp, max(1, xpMax), rested)
    me.xp:SetText(lvl >= 60 and L["Maximum level"] or format("%s / %s XP", xp, xpMax))

    local y = 0
    local function place(c, h)
        c:ClearAllPoints(); c:SetPoint("TOPLEFT", rx, -y); c:SetSize(rw, h)
        y = y + h + GAP
    end

    -- where to go
    local G, T = CW.LevelingGuide, CW.LevelingText
    local rows, best, nextUp = V.Advice(G, lvl, side)
    local wc = card.where
    if lvl >= 60 then
        wc.zones:SetText(L["You are at the top: dungeons and raids await."]); wc.range:SetText(""); wc.dungeon:SetText("")
    else
        local names = {}
        for _, n in ipairs(rows[1] and rows[1][3] or {}) do names[#names + 1] = n end -- the first row only: the others overlap it
        wc.zones:SetText(#names > 0 and table.concat(names, ", ") or L["Keep questing where you are."])
        wc.range:SetText(rows[1] and format(L["Levels %d-%d"], rows[1][1], rows[1][2]) or "")
        local d, side2 = best or nextUp, side and "h" or "a"
        if d then
            local q = d[side2]
            wc.dungeon:SetText(format(best and L["Dungeon to run now: %s (levels %d-%d, %s XP of quests)"] or L["Next dungeon: %s (levels %d-%d, %s XP of quests)"],
                d.name, d.b1, d.b2, q[2] and (tostring(q[2]):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) or "?"))
        else wc.dungeon:SetText("") end
    end
    wc.zones:SetWidth(rw - 28 - 140); wc.dungeon:SetWidth(rw - 28)
    wc.zones:ClearAllPoints(); wc.zones:SetPoint("TOPLEFT", 14, -34)
    wc.range:ClearAllPoints(); wc.range:SetPoint("TOPRIGHT", -14, -36)
    local zh = max(18, wc.zones:GetStringHeight() or 18)
    wc.dungeon:ClearAllPoints(); wc.dungeon:SetPoint("TOPLEFT", 14, -(34 + zh + 8))
    local dh = wc.dungeon:GetText() ~= "" and max(14, wc.dungeon:GetStringHeight() or 14) or 0
    wc.btn:ClearAllPoints(); wc.btn:SetPoint("BOTTOMRIGHT", -14, 12)
    wc.btn:SetScript("OnClick", function() if V.go then V.go("level", "zones") end end)
    place(wc, 34 + zh + 8 + dh + 12 + 30)

    -- progress along 1-60
    local pc = card.progress
    local marks = G.xp.marks
    local XPF = CW.LevelingView.XPFraction
    local frac = XPF(lvl, marks)
    if lvl < 60 and xpMax > 0 then frac = frac + (XPF(lvl + 1, marks) - frac) * (xp / xpMax) end
    pc.bar:ClearAllPoints(); pc.bar:SetPoint("TOPLEFT", 14, -34); pc.bar:SetPoint("TOPRIGHT", -14, -34)
    pc.bar:SetProgress(frac, 1)
    pc.line:ClearAllPoints(); pc.line:SetPoint("TOPLEFT", 14, -56); pc.line:SetWidth(rw - 28)
    pc.line:SetText(lvl >= 60 and L["Level 60 reached."] or format(L["%d%% of the road to 60 done, %d levels to go."], floor(frac * 100), 60 - lvl))
    place(pc, 56 + 18 + 14)

    -- crates in bags
    local kc = card.crates
    local count = (C_Item and C_Item.GetItemCount) or GetItemCount
    local owned = count and V.OwnedCrates(CW.SupplyCrates, function(id) return count(id) end) or {}
    local SL = CW.ShoppingList
    local ky = 34
    for i, r in ipairs(crateRows) do r:Hide() end
    if #owned == 0 then
        kc.empty:SetText(L["No waylaid crate in your bags. Open the Crates tab to find the cheapest ones to fill."])
        kc.empty:SetWidth(rw - 28 - 120)
        kc.empty:ClearAllPoints(); kc.empty:SetPoint("TOPLEFT", 14, -ky)
        kc.empty:Show()
        ky = ky + max(16, kc.empty:GetStringHeight() or 16) + 4
    else
        kc.empty:Hide()
        for i, o in ipairs(owned) do
            if i > 4 then break end
            local r = crateRow(i)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 14, -ky); r:SetPoint("TOPRIGHT", -14, -ky)
            r.name:SetText(format("%d x %s", o.n, itemName(o.crate.id)))
            local e = SL.HasPrices() and A.CrateEval(CW.SupplyCrates, o.crate, SL.GetBuyPrice, A.db.crateBonus, A.db.crateCount and SL.GetAHPrice or nil)
            if e then
                r.lot:SetText(format(L["Cheapest lot: %d x %s for %s"], e.lot[2], itemName(e.lot[1]), money(e.lotCost)))
                r.right:SetText(e.perFavor and format(L["%s / favor"], money(max(0, e.perFavor))) or "")
            else
                r.lot:SetText(SL.HasPrices() and L["No price"] or L["Auctionator is needed for the prices."])
                r.right:SetText("")
            end
            r:Show()
            ky = ky + ROW
        end
    end
    kc.btn:ClearAllPoints(); kc.btn:SetPoint("TOPRIGHT", -14, -7)
    kc.btn:SetScript("OnClick", function() if V.go then V.go("crates") end end)
    place(kc, ky + 12)

    -- suggestions
    local sc = card.sug
    local sy = 34
    for _, r in ipairs(sugRows) do r:Hide() end
    local list = A.list or {}
    sc.empty:SetText(L["Nothing to suggest right now."])
    sc.empty:ClearAllPoints(); sc.empty:SetPoint("TOPLEFT", 14, -sy)
    sc.empty:SetShown(#list == 0)
    if #list == 0 then sy = sy + 20 end
    for i, s in ipairs(list) do
        if i > 4 then break end
        local r = sugRow(i)
        r:ClearAllPoints(); r:SetPoint("TOPLEFT", 14, -sy); r:SetPoint("TOPRIGHT", -14, -sy)
        r.title:SetText(s.title or "")
        r.sub:SetText(s.text or "")
        r.act = s.act
        r.btn:SetShown(s.act ~= nil)
        r.btn.text:SetText(s.label or "")
        r:Show()
        sy = sy + ROW
    end
    place(sc, sy + 12)
    content:SetHeight(max(MODEL_H, y - GAP))
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
--- `go(tab, subTab)` switches the Advisor window's tab.
function V:Create(parent, pad, anchorTop, go)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame, V.go = f, go
    page = CreateFrame("ScrollFrame", nil, f)
    page:SetAllPoints()
    content = CreateFrame("Frame", nil, page)
    content:SetSize(1, 1)
    page:SetScrollChild(content)
    page:EnableMouseWheel(true)
    Theme.SmoothScroll(page, content, 70)
    page:SetScript("OnSizeChanged", function(_, w) content:SetWidth(w); V:Layout() end)
    build()
    return f
end

function V:Refresh(A)
    if not self.frame then return end
    self.A = A or self.A
    self:Layout()
end

--- Item names arrive late: redraw once they have.
function V:Dirty()
    if not (self.frame and self.frame:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Layout() end)
end
