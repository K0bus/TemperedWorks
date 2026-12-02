local ADDON_NAME, CW = ...
local L = CW.L

-- Gear view: every equipment slot with its piece, how far behind it is, and what you carry that would beat it.
-- Left: slot cards (click to inspect). Right: the selected piece and the candidates from your bags with their score delta.
local Theme = CW.Theme
local GV = {}
CW.GearView = GV

local CreateFrame, ipairs, format, floor = CreateFrame, ipairs, string.format, math.floor
local PAD, CARD_W, CARD_H, GAP = 14, 210, 38, 4
local MAX_CAND, MAX_Q = 7, 8

-- two columns of slot ids
local COLUMNS = {
    { 1, 2, 3, 15, 5, 9, 16, 17, 18 },
    { 10, 6, 7, 8, 11, 12, 13, 14 },
}
local LABELS = {}
for _, s in ipairs({ { 1, "HEADSLOT" }, { 2, "NECKSLOT" }, { 3, "SHOULDERSLOT" }, { 15, "BACKSLOT" }, { 5, "CHESTSLOT" },
    { 9, "WRISTSLOT" }, { 10, "HANDSSLOT" }, { 6, "WAISTSLOT" }, { 7, "LEGSSLOT" }, { 8, "FEETSLOT" }, { 11, "FINGER0SLOT" },
    { 12, "FINGER1SLOT" }, { 13, "TRINKET0SLOT" }, { 14, "TRINKET1SLOT" }, { 16, "MAINHANDSLOT" }, { 17, "SECONDARYHANDSLOT" },
    { 18, "RANGEDSLOT" } }) do LABELS[s[1]] = _G[s[2]] or s[2] end

local FOCUS_LABEL = function(f)
    return ({ melee = L["Melee"], caster = L["Caster"], healer = L["Healer"], tank = L["Tank"], hunter = L["Hunter"] })[f] or f
end

local f
GV.cards, GV.cands, GV.quests = {}, {}, {}
GV.selected = nil
GV.mode = "compare" -- "compare" | "quests" | "loot"
GV.lootView = "list" -- Dungeons tab: "list" (every dungeon) | "detail" (one dungeon)
GV.offset = 0 -- first visible row of the Quests / Dungeons lists (mouse wheel)
GV.lootIdx = nil -- first run: the dungeon closest to your level

local function qualityHex(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    return c and c.hex or "|cffffffff"
end

local function gapText(gap, empty)
    if empty then return Theme.Hex("remaining") .. L["Empty"] .. "|r" end
    if not gap then return "" end
    if gap >= 8 then return Theme.Hex("remaining") .. format(L["%d levels behind"], gap) .. "|r" end
    if gap >= 4 then return Theme.Hex("goldBright") .. format(L["%d levels behind"], gap) .. "|r" end
    return Theme.Hex("done") .. L["Up to date"] .. "|r"
end

local function deltaText(d, scale)
    local G = CW.Modules.Get("Gear")
    if d > 0.01 then return Theme.Hex("done") .. G:Fmt(d, scale) .. "|r" end
    if d < -0.01 then return Theme.Hex("remaining") .. G:Fmt(d) .. "|r" end
    return Theme.Hex("muted") .. "0|r"
end

local function newCard(parent, slot)
    local c = CreateFrame("Button", nil, parent, "BackdropTemplate")
    c:SetSize(CARD_W, CARD_H)
    Theme.Surface(c, "bgRow", "border")
    c.slot = slot
    c.icon = Theme.CreateIconFrame(c, CARD_H - 8)
    c.icon:SetPoint("LEFT", 4, 0)
    c.label = Theme.CreateFontString(c, 10, "muted")
    c.label:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 8, -1)
    c.name = Theme.CreateFontString(c, 11, "text")
    c.name:SetPoint("LEFT", c.icon, "RIGHT", 8, -2)
    c.name:SetPoint("RIGHT", c, "RIGHT", -6, 0)
    c.name:SetWordWrap(false)
    c.gap = Theme.CreateFontString(c, 10, "muted")
    c.gap:SetPoint("BOTTOMRIGHT", -6, 2)
    c.gap:SetJustifyH("RIGHT")
    c.up = Theme.CreateFontString(c, 11, "goldBright")
    c.up:SetPoint("TOPRIGHT", -6, -3)
    c.up:SetJustifyH("RIGHT")
    c:SetScript("OnClick", function(self_) GV.selected = self_.slot; GV:Refresh() end)
    c:SetScript("OnEnter", function(self_)
        if self_.link then
            GameTooltip:SetOwner(self_, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self_.link)
            GameTooltip:Show()
        end
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return c
end

local function newCandidate(parent, i)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    r:SetHeight(30)
    Theme.Surface(r, "bgRow", "border")
    r.icon = Theme.CreateIconFrame(r, 24)
    r.icon:SetPoint("LEFT", 3, 0)
    r.name = Theme.CreateFontString(r, 11, "text")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", -70, 0)
    r.name:SetWordWrap(false)
    r.delta = Theme.CreateFontString(r, 12, "text")
    r.delta:SetPoint("RIGHT", -8, 0)
    r.delta:SetJustifyH("RIGHT")
    r:SetScript("OnEnter", function(self_)
        if self_.link then
            GameTooltip:SetOwner(self_, "ANCHOR_LEFT")
            GameTooltip:SetHyperlink(self_.link)
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

function GV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    f.tabBar = Theme.CreateTabBar(f, { { id = "compare", label = L["Gear"] }, { id = "quests", label = L["Quests"] },
        { id = "loot", label = L["Dungeons"] } }, function(id) GV.mode = id; GV.tries = 0; GV.recompute = true; GV.offset = 0; GV:Refresh() end)
    local TOP = f.tabBar.height + PAD

    f.summary = Theme.CreateFontString(f, 13, "sand")
    f.summary:SetPoint("TOPLEFT", PAD, -TOP)
    f.focus = Theme.CreateButton(f, 150, 22, "")
    f.focus:SetPoint("TOPRIGHT", -PAD, -TOP + 4)
    f.focus:SetScript("OnClick", function() GV:CycleFocus() end)
    f.focus:SetScript("OnEnter", function(self_)
        GameTooltip:SetOwner(self_, "ANCHOR_BOTTOM")
        GameTooltip:SetText(L["Play focus"])
        GameTooltip:AddLine(L["What counts as better when comparing pieces. Automatic uses your class default; a focus your class cannot play falls back to it."], 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    f.focus:HookScript("OnLeave", function() GameTooltip:Hide() end)

    local top = -TOP - 34
    GV.detailTop = top
    for ci, col in ipairs(COLUMNS) do
        for ri, slot in ipairs(col) do
            local c = newCard(f, slot)
            c:SetPoint("TOPLEFT", PAD + (ci - 1) * (CARD_W + GAP), top - (ri - 1) * (CARD_H + GAP))
            self.cards[slot] = c
        end
    end

    -- detail panel on the right
    local d = CreateFrame("Frame", nil, f, "BackdropTemplate")
    d:SetPoint("TOPLEFT", PAD + 2 * (CARD_W + GAP) + 6, top)
    d:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    Theme.Surface(d, "bg", "border")
    f.detail = d
    d.title = Theme.CreateFontString(d, 13, "sand")
    d:EnableMouseWheel(true)
    d:SetScript("OnMouseWheel", function(_, dir) GV.offset = math.max(0, GV.offset - dir); GV:Refresh() end)
    -- previous / next dungeon (loot tab)
    d.step = {}
    for i, g in ipairs({ { -1, "<" }, { 1, ">" } }) do
        local b = Theme.CreateButton(d, 24, 22, g[2])
        b:SetPoint("TOPRIGHT", d, "TOPRIGHT", -12 - (2 - i) * 28, -10)
        b:SetScript("OnClick", function()
            local n = #CW.Modules.Get("Gear").LootInstances()
            if n > 0 then GV.lootIdx = ((GV.lootIdx or 1) - 1 + g[1]) % n + 1; GV.tries = 0; GV.offset = 0; GV:Refresh() end
        end)
        b:Hide()
        d.step[i] = b
    end
    d.listBtn = Theme.CreateButton(d, 70, 22, L["List"])
    d.listBtn:SetPoint("TOPRIGHT", d, "TOPRIGHT", -12 - 2 * 28 - 4, -10)
    d.listBtn:SetScript("OnClick", function() GV.lootView = "list"; GV.offset = 0; GV:Refresh() end)
    d.listBtn:Hide()
    -- list view: sort order and the spec (Pawn scale) to judge by
    d.sortBtn = Theme.CreateButton(d, 150, 22, "")
    d.sortBtn:SetPoint("TOPRIGHT", d, "TOPRIGHT", -12, -10)
    d.sortBtn:SetScript("OnClick", function()
        local G = CW.Modules.Get("Gear")
        local keys = { "total", "level", "pieces", "name" }
        for i, k in ipairs(keys) do if k == G.db.lootSort then G.db.lootSort = keys[i % #keys + 1]; break end end
        GV.offset = 0; GV:Refresh()
    end)
    d.filterBtn = Theme.CreateButton(d, 170, 22, "")
    d.filterBtn:SetPoint("TOPRIGHT", d.sortBtn, "TOPLEFT", -6, 0)
    d.filterBtn:SetScript("OnClick", function()
        local G = CW.Modules.Get("Gear")
        local names = { "all" }
        for _, sc in ipairs(G.PawnScales()) do if not G.db.scaleHidden[sc.name] then names[#names + 1] = sc.name end end
        local cur = 1
        for i, n in ipairs(names) do if n == G.db.lootScale then cur = i end end
        G.db.lootScale = names[cur % #names + 1]
        GV.offset = 0; GV:Refresh()
    end)
    d.sortBtn:Hide(); d.filterBtn:Hide()
    d.title:SetPoint("TOPLEFT", 12, -14)
    d.title:SetPoint("RIGHT", d, "RIGHT", -350, 0)
    d.title:SetWordWrap(false)
    d.worn = Theme.CreateFontString(d, 11, "text")
    d.worn:SetPoint("TOPLEFT", d.title, "BOTTOMLEFT", 0, -6)
    d.worn:SetPoint("RIGHT", d, "RIGHT", -12, 0)
    d.worn:SetJustifyH("LEFT")
    d.worn:SetWordWrap(false)
    d.head = Theme.CreateFontString(d, 10, "muted")
    d.head:SetPoint("TOPLEFT", d.worn, "BOTTOMLEFT", 0, -14)
    d.none = Theme.CreateFontString(d, 11, "muted")
    d.none:SetPoint("TOPLEFT", d.head, "BOTTOMLEFT", 0, -8)
    d.none:SetPoint("RIGHT", d, "RIGHT", -12, 0)
    d.none:SetJustifyH("LEFT")
    for i = 1, MAX_Q do
        local r = newCandidate(d, i)
        r:SetHeight(34)
        r.sub = Theme.CreateFontString(r, 9, "muted")
        r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, -2)
        r.name:ClearAllPoints()
        r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 1)
        r.name:SetPoint("RIGHT", r, "RIGHT", -300, 0)
        r.sub:SetPoint("RIGHT", r, "RIGHT", -300, 0)
        r:SetScript("OnClick", function(self_) if self_.onClick then self_.onClick() end end)
        r:SetPoint("TOPLEFT", d.head, "BOTTOMLEFT", 0, -8 - (i - 1) * 38)
        r:SetPoint("RIGHT", d, "RIGHT", -12, 0)
        r:Hide()
        self.quests[i] = r
    end
    for i = 1, MAX_CAND do
        local r = newCandidate(d, i)
        r:SetPoint("TOPLEFT", d.head, "BOTTOMLEFT", 0, -8 - (i - 1) * 34)
        r:SetPoint("RIGHT", d, "RIGHT", -12, 0)
        self.cands[i] = r
    end
    return f
end

function GV:CycleFocus()
    local G = CW.Modules.Get("Gear")
    if not G or G:UsePawn() then return end -- Pawn decides, nothing to cycle
    local GS = CW.GearScore
    local c = GS.CLASS[select(2, UnitClass("player"))]
    local list = c and c.allowed or GS.FOCI
    local cur = G:Focus()
    local nxt = list[1]
    for i, x in ipairs(list) do if x == cur then nxt = list[i % #list + 1] end end
    G.db.focus = nxt
    self:Refresh()
end

--- Item data arrived (GET_ITEM_INFO_RECEIVED): redraw the Quests / Dungeons pages once things settle, re-reading what was waiting.
function GV:OnItemInfo()
    if self.infoPending or self.mode == "compare" or not (f and f:IsShown()) or not C_Timer then return end
    self.infoPending = true
    C_Timer.After(1, function()
        self.infoPending = false
        if self.mode ~= "compare" and f:IsShown() then self.recompute = true; self.tries = 0; self:Refresh() end
    end)
end

function GV:Show()
    self.recompute, self.tries = true, 0 -- opening the window re-reads whatever was still loading
    local G = CW.Modules.Get("Gear")
    -- the player opening the window is long after login: Pawn is up (see the gate in Gear.lua), no need to wait for a tooltip
    if G and G.enabled and G:UsePawn() and not G.pawnSeen then G.pawnSeen = true; G.ClearLoot(); G:Rescan() end
    CW.MainFrame:SetTitle(L["Gear"])
    self:Refresh()
end

function GV:Refresh()
    if not f then return end
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled) then f.summary:SetText(Theme.Hex("muted") .. L["The gear module is turned off."]); return end
    local worn = G:Worn()
    local late = G:Scan()
    local lateBy = {}
    for _, e in ipairs(late) do lateBy[e.slot] = e end
    local upgrades = G:Upgrades(worn)
    local nLate, nUp = #late, 0
    for _ in pairs(upgrades) do nUp = nUp + 1 end
    f.summary:SetText(format(L["%s%d|r outdated   %s%d|r upgrade(s) in your bags"], Theme.Hex("goldBright"), nLate, Theme.Hex("done"), nUp))
    f.focus.text:SetText(G:UsePawn() and "Pawn" or (L["Focus"] .. ": " .. FOCUS_LABEL(G:Focus())))

    local level = UnitLevel("player") or 1
    for slot, c in pairs(self.cards) do
        local w = worn[slot]
        c.label:SetText(LABELS[slot] or "")
        c.link = w and w.data.link or nil
        if w then
            c.icon.tex:SetTexture(w.data.icon)
            c.name:ClearAllPoints()
            c.name:SetPoint("LEFT", c.icon, "RIGHT", 8, -2)
            c.name:SetPoint("RIGHT", c, "RIGHT", -6, 0)
            c.name:SetText(qualityHex(w.data.quality) .. w.data.name .. "|r")
            c.gap:SetText(gapText(CW.GearScore.IsWeaponSlot(slot) and nil or (w.data.req > 0 and level - w.data.req or nil)))
        else
            c.icon.tex:SetTexture(nil)
            c.name:SetText(Theme.Hex("muted") .. "-")
            c.gap:SetText(lateBy[slot] and lateBy[slot].empty and gapText(nil, true) or "")
        end
        c.up:SetText(upgrades[slot] and (Theme.Hex("done") .. G:Fmt(upgrades[slot].delta, upgrades[slot].scale) .. "|r") or "")
        Theme.SetBorderColor(c, GV.selected == slot and "gold" or "border")
    end

    local d = f.detail
    f.tabBar:SetActive(GV.mode)
    -- Gear tab: slots on the left, comparison on the right. Quests and Dungeons: their list fills the window.
    local wide = GV.mode ~= "compare"
    for _, c in pairs(self.cards) do c:SetShown(not wide) end
    f.summary:SetShown(not wide)
    f.focus:SetShown(not wide)
    d:ClearAllPoints()
    d:SetPoint("TOPLEFT", wide and PAD or (PAD + 2 * (CARD_W + GAP) + 6), wide and -(f.tabBar.height + PAD) or GV.detailTop)
    d:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    local detail = GV.mode == "loot" and GV.lootView == "detail"
    for _, b in ipairs(d.step) do b:SetShown(detail) end
    d.listBtn:SetShown(detail)
    local listing = GV.mode == "loot" and GV.lootView ~= "detail"
    d.sortBtn:SetShown(listing)
    d.filterBtn:SetShown(listing or detail)
    d.filterBtn:ClearAllPoints()
    if detail then d.filterBtn:SetPoint("TOPRIGHT", d.listBtn, "TOPLEFT", -6, 0)
    else d.filterBtn:SetPoint("TOPRIGHT", d.sortBtn, "TOPLEFT", -6, 0) end
    for _, r in ipairs(self.quests) do r.onClick = nil end
    if GV.mode == "quests" then self:RefreshQuests(G, d); return end
    if GV.mode == "loot" then self:RefreshLoot(G, d); return end
    for _, r in ipairs(self.quests) do r:Hide() end
    local slot = GV.selected
    if not slot then
        d.title:SetText(L["Select a slot"])
        d.worn:SetText("")
        d.head:SetText("")
        d.none:SetText(Theme.Hex("muted") .. L["Click a slot to compare it with what you carry."])
        for _, r in ipairs(self.cands) do r:Hide() end
        return
    end
    local w = worn[slot]
    d.title:SetText(LABELS[slot] or "")
    d.worn:SetText(w and (qualityHex(w.data.quality) .. w.data.name .. "|r   " .. Theme.Hex("muted") .. (G:UsePawn() and "Pawn" or format(L["Score %.0f"], w.score))) or (Theme.Hex("remaining") .. L["Empty"]))
    d.head:SetText(CW.Upper(L["In your bags"]))
    local cands = G:Candidates(slot, worn)
    d.none:SetText(#cands == 0 and (Theme.Hex("muted") .. L["Nothing in your bags fits this slot."]) or "")
    for i, r in ipairs(self.cands) do
        local c = cands[i]
        if c then
            r.link = c.data.link
            r.icon.tex:SetTexture(c.data.icon)
            r.name:SetText(qualityHex(c.data.quality) .. c.data.name .. "|r")
            r.delta:SetText(deltaText(c.delta, c.scale))
            r:Show()
        else
            r:Hide()
        end
    end
end

--- Quests in your log that could bring a better piece.
function GV:RefreshQuests(G, d)
    for _, r in ipairs(self.cands) do r:Hide() end
    d.title:SetText(L["Quests that can upgrade you"])
    d.worn:SetText("")
    d.head:SetText(CW.Upper(L["Current quests"]))
    local list, loading = G:ScanQuests()
    if #list == 0 then
        d.none:SetText(Theme.Hex("muted") .. (loading and L["Reading quest rewards..."] or L["None of your current quests offers an upgrade."]))
    else
        d.none:SetText("")
    end
    GV.offset = math.min(GV.offset, math.max(0, #list - MAX_Q))
    for i, r in ipairs(self.quests) do
        local e = list[GV.offset + i]
        if e then
            r.link = e.link
            r.icon.tex:SetTexture(e.data and e.data.icon)
            r.name:SetText(Theme.Hex("text") .. e.title)
            r.sub:SetText(qualityHex(e.data and e.data.quality) .. (e.data and e.data.name or "") .. "|r"
                .. (e.complete and ("   " .. Theme.Hex("done") .. L["Ready to turn in"] .. "|r") or ""))
            r.delta:SetText(Theme.Hex("done") .. G:UpgradeText(e.link, e.delta, e.scale) .. "|r")
            r:Show()
        else
            r:Hide()
        end
    end
    self:RetryWhileLoading(loading)
end

--- Redraw in a moment while item data is still arriving.
function GV:RetryWhileLoading(loading)
    self.tries = loading and (self.tries or 0) + 1 or 0 -- items that never load must not redraw forever
    if loading and self.tries <= 8 and C_Timer and not self.retry then
        self.retry = true
        C_Timer.After(0.8, function() self.retry = false; self.recompute = true; if self.mode ~= "compare" and f:IsShown() then self:Refresh() end end)
    end
end

--- The spec (Pawn scale) the Dungeons tab judges by: nil for all. Labels the filter button; forgets a scale that is gone.
function GV:SpecFilter(G, d)
    local scale = G.db.lootScale ~= "all" and G.db.lootScale or nil
    local label = L["All specs"]
    if scale then
        label = nil
        for _, sc in ipairs(G.PawnScales()) do if sc.name == scale then label = sc.label end end
        if not label then scale, label, G.db.lootScale = nil, L["All specs"], "all" end
    end
    d.filterBtn.text:SetText(format(L["Spec: %s"], label))
    return scale
end

--- Pieces of the chosen dungeon or raid that beat what you wear, with the boss that drops them.
function GV:RefreshLoot(G, d)
    for _, r in ipairs(self.cands) do r:Hide() end
    local list = G.LootInstances()
    if #list == 0 then
        d.title:SetText(L["Dungeons"])
        d.worn:SetText("")
        d.head:SetText("")
        d.none:SetText(Theme.Hex("muted") .. L["No dungeon loot data: add the TemperedWorks_Journal folder next to TemperedWorks in the AddOns folder."])
        for _, r in ipairs(self.quests) do r:Hide() end
        return
    end
    if GV.lootView ~= "detail" then return self:RefreshLootList(G, d, list) end
    if not GV.lootIdx then -- first dungeon you have not outleveled
        local lvl = UnitLevel("player") or 1
        GV.lootIdx = #list
        for i, x in ipairs(list) do if x.maxLevel >= lvl then GV.lootIdx = i; break end end
    end
    GV.lootIdx = (GV.lootIdx - 1) % #list + 1
    local inst = list[GV.lootIdx]
    d.title:SetText(inst.name .. (inst.maxLevel > 0 and ("  " .. Theme.Hex("muted") .. format(L["level %d-%d"], inst.minLevel, inst.maxLevel)) or ""))
    d.worn:SetText(Theme.Hex("muted") .. format(L["Pieces up to 5 levels above you, %d of %d"], GV.lootIdx, #list))
    d.head:SetText(CW.Upper(L["Best upgrades"]))
    local scale = self:SpecFilter(G, d)
    local res, loading = G:ScanLoot(inst, scale)
    d.none:SetText(#res == 0 and (Theme.Hex("muted") .. (loading and L["Reading loot..."] or L["Nothing here beats what you wear."])) or "")
    GV.offset = math.min(GV.offset, math.max(0, #res - MAX_Q))
    for i, r in ipairs(self.quests) do
        local e = res[GV.offset + i]
        if e then
            r.link = e.link
            r.icon.tex:SetTexture(e.data and e.data.icon)
            r.name:SetText(qualityHex(e.data and e.data.quality) .. (e.data and e.data.name or "") .. "|r")
            r.sub:SetText(Theme.Hex("muted") .. e.boss .. "  " .. (LABELS[e.slot] or ""))
            r.delta:SetText(Theme.Hex("done") .. G:UpgradeText(e.link, e.delta, e.scale, G.LOOT_SLACK, scale) .. "|r")
            r:Show()
        else
            r:Hide()
        end
    end
    self:RetryWhileLoading(loading)
end

--- Summaries are computed a few dungeons per frame (a time budget, then yield), cached until gear or Pawn data change.
--- `force` also recomputes the ones that were waiting for item data.
function GV:PumpLoot(G, list, force)
    if self.pumping then return end
    self.pumping = true
    local done = {}
    for _, inst in ipairs(list) do
        local sm = G.lootCache[inst]
        if sm and not (force and sm.loading) then done[inst] = true end
    end
    local step
    local function run()
        if not (self.mode == "loot" and self.lootView == "list" and f:IsShown()) then self.pumping = false; return end
        local t0 = debugprofilestop and debugprofilestop() or 0
        local left = false
        for _, inst in ipairs(list) do
            if not done[inst] then
                if left then break end -- budget spent: the rest next frame
                G.lootCache[inst] = G:LootSummary(inst)
                done[inst] = true
                if debugprofilestop and debugprofilestop() - t0 > 6 then left = true end
            end
        end
        local more = false
        for _, inst in ipairs(list) do if not done[inst] then more = true; break end end
        if more and C_Timer then
            self:Refresh() -- progress
            C_Timer.After(0, step)
        else
            self.pumping = false
            self:Refresh()
        end
    end
    -- an error must never leave the pump "running" forever (nothing would load again)
    step = function()
        local ok, err = pcall(run)
        if not ok then
            self.pumping = false
            local h = geterrorhandler and geterrorhandler()
            if h then h(err) end
        end
    end
    step()
end

--- Every dungeon with, per Pawn scale, how many of its pieces are upgrades, and the estimated total. Click one for its pieces.
function GV:RefreshLootList(G, d, list)
    d.title:SetText(L["Dungeons"])
    d.worn:SetText(Theme.Hex("muted") .. L["Total: the best upgrade of each slot (each bounded at 100%), added up."])
    d.head:SetText(CW.Upper(L["Upgrades per dungeon"]))
    local scales, rows, loading, pending = G.PawnScales(), {}, false, 0
    local scale = self:SpecFilter(G, d)
    local SORTS = { total = L["Estimated total"], level = L["Level"], pieces = L["Pieces"], name = L["Name"] }
    d.sortBtn.text:SetText(format(L["Sort: %s"], SORTS[G.db.lootSort] or SORTS.total))
    for i, inst in ipairs(list) do
        local sm = G.lootCache[inst]
        if sm then
            loading = loading or sm.loading
            local pieces, total = sm.pieces, sm.total
            if scale then pieces, total = sm.byScale[scale] or 0, sm.scaleTotal[scale] or 0 end
            rows[#rows + 1] = { inst = inst, idx = i, sm = sm, pieces = pieces, total = total }
        else
            pending = pending + 1
        end
    end
    local key = G.db.lootSort
    table.sort(rows, function(a, b)
        if key == "level" then
            if a.inst.minLevel ~= b.inst.minLevel then return a.inst.minLevel < b.inst.minLevel end
        elseif key == "pieces" then
            if a.pieces ~= b.pieces then return a.pieces > b.pieces end
        elseif key == "name" then
            if a.inst.name ~= b.inst.name then return a.inst.name < b.inst.name end
        elseif a.total ~= b.total then
            return a.total > b.total
        end
        return a.idx < b.idx
    end)
    d.none:SetText(pending > 0 and (Theme.Hex("muted") .. format(L["Reading dungeons... %d/%d"], #list - pending, #list)) or "")
    GV.offset = math.min(GV.offset, math.max(0, #rows - MAX_Q))
    for i, r in ipairs(self.quests) do
        local e = rows[GV.offset + i]
        if e then
            local inst = e.inst
            r.link = nil
            r.icon.tex:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
            r.name:SetText(Theme.Hex(e.pieces > 0 and "text" or "muted") .. inst.name)
            r.sub:SetText(Theme.Hex("muted") .. (inst.maxLevel > 0 and format(L["level %d-%d"], inst.minLevel, inst.maxLevel) .. "   " or "")
                .. format(L["%d piece(s)"], e.pieces))
            local parts = {}
            for _, sc in ipairs(scales) do
                if (not scale or sc.name == scale) and e.sm.byScale[sc.name] then parts[#parts + 1] = G:Badge(sc.name) .. " " .. e.sm.byScale[sc.name] end
            end
            if e.pieces > 0 then parts[#parts + 1] = Theme.Hex("goldBright") .. format("~ +%.0f%%", e.total) end
            r.delta:SetText(Theme.Hex("done") .. (#parts > 0 and table.concat(parts, "  ") or Theme.Hex("muted") .. "-") .. "|r")
            r.onClick = function() GV.lootIdx = e.idx; GV.lootView = "detail"; GV.offset = 0; GV:Refresh() end
            r:Show()
        else
            r:Hide()
        end
    end
    local force = self.recompute
    self.recompute = nil
    if pending > 0 or (force and loading) then self:PumpLoot(G, list, force) end
    self:RetryWhileLoading(loading)
end
