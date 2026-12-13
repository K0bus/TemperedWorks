local ADDON_NAME, CW = ...
local L = CW.L

-- Recap page of the Advisor's Equipment tab (module Gear): left, your character in 3D with every worn piece around it
-- (a dot on a piece = something to do: green an upgrade in your bags, orange outdated, red empty); right, what to do about it:
-- the focus, upgrades in your bags, outdated or empty pieces, quest rewards, and the Tier 0.5 progress.
-- Click a piece to see what in your bags fits that slot.
local Theme = CW.Theme
local V = {}
CW.RecapView = V

local CreateFrame, ipairs, pairs, format, max, min = CreateFrame, ipairs, pairs, string.format, math.max, math.min
local PG = CW.LevelingView.Page
local SLOT, GAP, DOLL_W = 42, 6, 300
local LEFT_COL, RIGHT_COL, BOTTOM_ROW = { 1, 2, 3, 15, 5, 9 }, { 10, 6, 7, 8, 11, 12 }, { 16, 17, 18, 13, 14 }
local MAX_ROWS = 6
local f, doll, model, pg
local btn = {}
V.selected = nil

local LABEL = {}
for _, s in ipairs({ { 1, "HEADSLOT" }, { 2, "NECKSLOT" }, { 3, "SHOULDERSLOT" }, { 15, "BACKSLOT" }, { 5, "CHESTSLOT" },
    { 9, "WRISTSLOT" }, { 10, "HANDSSLOT" }, { 6, "WAISTSLOT" }, { 7, "LEGSSLOT" }, { 8, "FEETSLOT" }, { 11, "FINGER0SLOT" },
    { 12, "FINGER1SLOT" }, { 13, "TRINKET0SLOT" }, { 14, "TRINKET1SLOT" }, { 16, "MAINHANDSLOT" }, { 17, "SECONDARYHANDSLOT" },
    { 18, "RANGEDSLOT" } }) do LABEL[s[1]] = _G[s[2]] or s[2] end
V.LABEL = LABEL

local function qualityColor(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c then return c.r, c.g, c.b end
    return Theme.Color("border")
end

local function qualityHex(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    return c and c.hex or "|cffffffff"
end

local function itemID(link) return link and tonumber(link:match("item:(%d+)")) end

----------------------------------------------------------------------
-- Pure: what a slot needs. state = "upgrade" | "late" | "empty" | nil
----------------------------------------------------------------------
function V.SlotState(slot, upgrades, lateBy)
    if upgrades[slot] then return "upgrade" end
    local l = lateBy[slot]
    if l then return l.empty and "empty" or "late" end
end

local DOT = { upgrade = "done", late = "goldBright", empty = "remaining" }

----------------------------------------------------------------------
-- Build
----------------------------------------------------------------------
local function newSlot(slot)
    local b = CreateFrame("Button", nil, doll, "BackdropTemplate")
    b:SetSize(SLOT, SLOT)
    Theme.ApplyBackdrop(b, "bgRow", "border")
    b.edge = b:CreateTexture(nil, "BACKGROUND")
    b.edge:SetTexture(Theme.WHITE)
    b.edge:SetPoint("TOPLEFT", 2, -2)
    b.edge:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 4, -4)
    b.icon:SetPoint("BOTTOMRIGHT", -4, 4)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.dot = b:CreateTexture(nil, "OVERLAY")
    b.dot:SetTexture(Theme.WHITE)
    b.dot:SetSize(9, 9)
    b.dot:SetPoint("TOPRIGHT", -1, -1)
    b.slot = slot
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.link then GameTooltip:SetHyperlink(self.link) else GameTooltip:SetText(LABEL[self.slot] or "") end
        if self.note then GameTooltip:AddLine(" "); GameTooltip:AddLine(self.note, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self) V.selected = (V.selected ~= self.slot) and self.slot or nil; V:Refresh() end)
    return b
end

local function place()
    for i, slot in ipairs(LEFT_COL) do btn[slot]:ClearAllPoints(); btn[slot]:SetPoint("TOPLEFT", 10, -(44 + (i - 1) * (SLOT + GAP))) end
    for i, slot in ipairs(RIGHT_COL) do btn[slot]:ClearAllPoints(); btn[slot]:SetPoint("TOPRIGHT", -10, -(44 + (i - 1) * (SLOT + GAP))) end
    local w = #BOTTOM_ROW * SLOT + (#BOTTOM_ROW - 1) * GAP
    for i, slot in ipairs(BOTTOM_ROW) do btn[slot]:ClearAllPoints(); btn[slot]:SetPoint("BOTTOMLEFT", doll, "BOTTOM", -w / 2 + (i - 1) * (SLOT + GAP), 28) end
end


--- "Pawn" or "Focus: Melee", prefixed by the spec you play when the Specs module is on ("Enhancement: Melee").
local function recapJudge(G)
    local S = CW.Specs
    local what
    if G:UsePawn() then
        local main = G:MainScale()
        what = main and G.ScaleLabel(main) or "Pawn"
    else
        what = ({ melee = L["Melee"], caster = L["Caster"], healer = L["Healer"], tank = L["Tank"], hunter = L["Hunter"] })[G:Focus()]
    end
    if S and S.enabled then return S.Label(S.Active()) .. ": " .. tostring(what) end
    return G:UsePawn() and what or (L["Focus"] .. ": " .. tostring(what))
end

function V:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f
    doll = CreateFrame("Frame", nil, f, "BackdropTemplate")
    doll:SetPoint("TOPLEFT", 0, 0)
    doll:SetPoint("BOTTOMLEFT", 0, 0)
    doll:SetWidth(DOLL_W)
    Theme.Surface(doll, "bgRow", "border")
    doll.name = Theme.CreateTitle(doll, 16, "sand")
    doll.name:SetPoint("TOP", 0, -10)
    doll.sub = Theme.CreateFontString(doll, 11, "muted")
    doll.sub:SetPoint("TOP", doll.name, "BOTTOM", 0, -3)
    model = CreateFrame("PlayerModel", nil, doll)
    model:SetPoint("TOPLEFT", 10 + SLOT + 4, -44)
    model:SetPoint("BOTTOMRIGHT", -(10 + SLOT + 4), 28 + SLOT + 10)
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
    for _, list in ipairs({ LEFT_COL, RIGHT_COL, BOTTOM_ROW }) do for _, slot in ipairs(list) do btn[slot] = newSlot(slot) end end
    place()
    doll.legend = Theme.CreateFontString(doll, 10, "muted")
    doll.legend:SetPoint("BOTTOM", 0, 8)
    pg = PG.new(f, 0, function() V:Layout() end)
    pg.scroll:ClearAllPoints()
    pg.scroll:SetPoint("TOPLEFT", DOLL_W + 10, 0)
    pg.scroll:SetPoint("BOTTOMRIGHT", 0, 0)
    return f
end

----------------------------------------------------------------------
-- Refresh
----------------------------------------------------------------------
local function dotLegend()
    return format("%s%s|r   %s%s|r   %s%s|r", Theme.Hex("done"), L["Upgrade in your bags"], Theme.Hex("goldBright"), L["Outdated"], Theme.Hex("remaining"), L["Empty"])
end

function V:Refresh()
    if not f then return end
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled) then return end
    local worn = G:Worn()
    V.worn, V.late = worn, G:Scan()
    V.lateBy, V.up = {}, G:Upgrades(worn)
    for _, e in ipairs(V.late) do V.lateBy[e.slot] = e end
    local level = UnitLevel("player") or 1
    local class, token = "", nil
    if UnitClass then class, token = UnitClass("player") end
    local col = token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    doll.name:SetText(UnitName and UnitName("player") or "")
    if col then doll.name:SetTextColor(col.r, col.g, col.b) end
    doll.sub:SetText(format(L["Level %d %s %s"], level, (UnitRace and UnitRace("player")) or "", class or ""))
    doll.legend:SetText(dotLegend())
    if model.SetUnit then model:SetUnit("player") end
    for slot, b in pairs(btn) do
        local w = worn[slot]
        local state = V.SlotState(slot, V.up, V.lateBy)
        b.link = w and w.data.link or nil
        b.icon:SetTexture(w and w.data.icon or nil)
        b.icon:SetAlpha(w and 1 or 0)
        local qr, qg, qb = qualityColor(w and w.data.quality)
        if w then b.edge:SetVertexColor(qr, qg, qb) else b.edge:SetVertexColor(Theme.Color("bgRow")) end
        b.dot:SetShown(state ~= nil)
        if state then b.dot:SetVertexColor(Theme.Color(DOT[state])) end
        local note
        if state == "upgrade" then note = Theme.Hex("done") .. format(L["Upgrade in your bags: %s"], V.up[slot].data.name) .. "|r"
        elseif state == "late" then note = Theme.Hex("goldBright") .. format(L["Requires level %d, %d levels behind"], V.lateBy[slot].req or 0, V.lateBy[slot].gap) .. "|r"
        elseif state == "empty" then note = Theme.Hex("remaining") .. L["Empty"] .. "|r" end
        b.note = note
        Theme.SetBorderColor(b, V.selected == slot and "gold" or "border")
    end
    V:Layout()
end

function V:Layout()
    if not (f and V.worn) then return end
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled) then return end
    local worn = V.worn
    local EV = CW.EquipmentView
    local y = 0
    PG.begin(pg)
    local nLate, nUp = #V.late, 0
    for _ in pairs(V.up) do nUp = nUp + 1 end
    y = PG.cell(pg, y, { title = format(L["%s%d|r outdated   %s%d|r upgrade(s) in your bags"], Theme.Hex("goldBright"), nLate, Theme.Hex("done"), nUp),
        text = Theme.Hex("muted") .. L["Click a piece to see what in your bags fits that slot."] .. "|r",
        right = recapJudge(G),
        right2 = not G:UsePawn() and L["Click to change"] or nil,
        click = function() CW.GearView:CycleFocus(); V:Refresh() end })
    local sel = V.selected
    if sel then
        y = PG.label(pg, y + 4, LABEL[sel] or "")
        local w = worn[sel]
        y = PG.cell(pg, y, { title = w and (qualityHex(w.data.quality) .. w.data.name .. "|r") or (Theme.Hex("remaining") .. L["Empty"]), text = w and Theme.Hex("muted") .. (G:UsePawn() and "Pawn" or format(L["Score %.0f"], w.score)) or nil,
            tip = w and itemID(w.data.link) or nil })
        local cands = G:Candidates(sel, worn)
        if #cands == 0 then y = PG.para(pg, y, Theme.Hex("muted") .. L["Nothing in your bags fits this slot."], nil) end
        for i = 1, min(#cands, MAX_ROWS) do
            local c = cands[i]
            y = PG.cell(pg, y, { title = qualityHex(c.data.quality) .. c.data.name .. "|r", right = (c.delta > 0.01 and Theme.Hex("done") or Theme.Hex("muted")) .. G:Fmt(c.delta, c.scale) .. "|r", tip = itemID(c.data.link) })
        end
    end
    y = PG.label(pg, y + 4, L["Upgrades in your bags"])
    local ups = G:BagUpgrades()
    if #ups == 0 then y = PG.para(pg, y, Theme.Hex("muted") .. L["Nothing in your bags beats what you wear."]) end
    for i = 1, min(#ups, MAX_ROWS) do
        local u = ups[i]
        y = PG.cell(pg, y, { title = qualityHex(u.data.quality) .. u.data.name .. "|r", text = LABEL[u.slot], right = Theme.Hex("done") .. G:Fmt(u.delta, u.scale) .. "|r",
            tip = itemID(u.link), click = function() V.selected = u.slot; V:Refresh() end })
    end
    y = PG.label(pg, y + 4, L["Outdated or empty pieces"])
    if #V.late == 0 then y = PG.para(pg, y, Theme.Hex("muted") .. L["Every piece is up to date."]) end
    for i = 1, min(#V.late, MAX_ROWS) do
        local e = V.late[i]
        y = PG.cell(pg, y, { title = e.empty and (LABEL[e.slot] or "") or (qualityHex(worn[e.slot] and worn[e.slot].data.quality) .. e.name .. "|r"),
            text = e.empty and Theme.Hex("remaining") .. L["Empty"] or format(L["Requires level %d, %d levels behind"], e.req or 0, e.gap),
            right = not e.empty and (LABEL[e.slot] or "") or nil, tip = (not e.empty) and itemID(e.link) or nil, click = function() V.selected = e.slot; V:Refresh() end })
    end
    local quests = G:ScanQuests()
    y = PG.label(pg, y + 4, L["Elsewhere"])
    y = PG.cell(pg, y, { title = L["Quests that can upgrade you"], text = #quests > 0 and format(L["%d reward(s) beat what you wear"], #quests) or L["None of your current quests offers an upgrade."],
        right = #quests > 0 and tostring(#quests) or nil, chev = "right", click = function() EV:Select("quests") end })
    local done, total = EV.Progress(CW.Equipment.steps)
    if (UnitLevel("player") or 1) >= 50 or done > 0 then
        y = PG.cell(pg, y, { title = L["Tier 0.5 set"], text = format(L["Quest chain: step %d of %d"], done, total), bar = done / total, chev = "right", click = function() EV:Select("set05") end })
    end
    PG.finish(pg, y)
end

--- Item names arrive late: redraw once they have.
function V:Dirty()
    if not (f and f:IsShown()) or V.pending then return end
    V.pending = true
    C_Timer.After(0.3, function() V.pending = false; V:Refresh() end)
end
