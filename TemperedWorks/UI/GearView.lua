local ADDON_NAME, CW = ...
local L = CW.L

-- Gear lists of the Advisor's Equipment tab (Upgrade menu): the quests in your log whose rewards beat what you wear, and the
-- dungeons with the pieces that would. The Recap page (UI/RecapView.lua) shows your worn pieces.
local Theme = CW.Theme
local GV = {}
CW.GearView = GV

local CreateFrame, ipairs, format, floor = CreateFrame, ipairs, string.format, math.floor
local PAD, MAX_Q = 14, 8

local LABELS = {}
for _, s in ipairs({ { 1, "HEADSLOT" }, { 2, "NECKSLOT" }, { 3, "SHOULDERSLOT" }, { 15, "BACKSLOT" }, { 5, "CHESTSLOT" },
    { 9, "WRISTSLOT" }, { 10, "HANDSSLOT" }, { 6, "WAISTSLOT" }, { 7, "LEGSSLOT" }, { 8, "FEETSLOT" }, { 11, "FINGER0SLOT" },
    { 12, "FINGER1SLOT" }, { 13, "TRINKET0SLOT" }, { 14, "TRINKET1SLOT" }, { 16, "MAINHANDSLOT" }, { 17, "SECONDARYHANDSLOT" },
    { 18, "RANGEDSLOT" } }) do LABELS[s[1]] = _G[s[2]] or s[2] end

local f
GV.quests = {}
GV.mode = "quests" -- "quests" | "loot"
GV.lootView = "list" -- Dungeons tab: "list" (every dungeon) | "detail" (one dungeon)
GV.offset = 0 -- first visible row of the Quests / Dungeons lists (mouse wheel)
GV.lootIdx = nil -- first run: the dungeon closest to your level

local function qualityHex(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    return c and c.hex or "|cffffffff"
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

--- `parent` is a container inside the Advisor's Equipment tab (UI/EquipmentView.lua), which owns the menu: no tab bar here.
function GV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    f.tabBar = { height = 0, SetActive = function() end }
    local TOP = f.tabBar.height + PAD

    local top = -TOP

    -- detail panel on the right
    local d = CreateFrame("Frame", nil, f, "BackdropTemplate")
    d:SetPoint("TOPLEFT", PAD, top)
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
    local S = CW.Specs
    if S and S.enabled then -- the focus of the talent group you play
        S.Profile(S.Active()).focus = nxt
        S.Changed()
    else
        G.db.focus = nxt
    end
    self:Refresh()
end

--- Item data arrived (GET_ITEM_INFO_RECEIVED): redraw the Quests / Dungeons pages once things settle, re-reading what was waiting.
function GV:OnItemInfo()
    if self.infoPending or not (f and f:IsShown()) or not C_Timer then return end
    self.infoPending = true
    C_Timer.After(1, function()
        self.infoPending = false
        if f:IsShown() then self.recompute = true; self.tries = 0; self:Refresh() end
    end)
end

--- The Equipment tab shows this view (or changes its mode): re-read whatever was still loading.
function GV:Open()
    self.recompute, self.tries = true, 0
    local G = CW.Modules.Get("Gear")
    -- the player opening the window is long after login: Pawn is up (see the gate in Gear.lua), no need to wait for a tooltip
    if G and G.enabled and G:UsePawn() and not G.pawnSeen then G.pawnSeen = true; G.ClearLoot(); G:Rescan() end
    self:Refresh()
end

function GV:Refresh()
    if not f then return end
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled) then return end
    local d = f.detail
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
    if GV.mode == "loot" then self:RefreshLoot(G, d) else self:RefreshQuests(G, d) end
end

--- Quests in your log that could bring a better piece.
function GV:RefreshQuests(G, d)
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
        C_Timer.After(0.8, function() self.retry = false; self.recompute = true; if f:IsShown() then self:Refresh() end end)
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
            r.sub:SetText(Theme.Hex("muted") .. e.boss .. (e.partLabel and (" (" .. e.partLabel .. ")") or "") .. "  " .. (LABELS[e.slot] or ""))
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
        local sm = G.lootCache[inst.key or inst]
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
                G.lootCache[inst.key or inst] = G:LootSummary(inst)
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
        local sm = G.lootCache[inst.key or inst]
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
