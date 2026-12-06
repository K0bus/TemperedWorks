local ADDON_NAME, CW = ...
local L = CW.L

-- Journal window: instances on the left (Dungeons / Raids tabs, search, count of quests still to do), the chosen
-- instance on the right with two tabs: its bosses (raid bosses marked killed from the saved lockouts) and its quests
-- (read from Questie). Only Theme widgets; built on first use.
local Theme = CW.Theme
local V = {}
CW.JournalView = V

local CreateFrame, format = CreateFrame, string.format
local LEFT_W, ROW_H, QROW_H, LROW_H, PAD, FILTER_H = 300, 30, 46, 44, 14, 26
local BOSS_SLOT, BOSS_GAP, PORTRAIT = 62, 8, 46 -- a boss row: its slot in the list, the gap between two cards, the round portrait
local f, tabs, search, list, bossList, questList, lootList, bossTitle, bossSub, rtabs, filters, lfilters, lhead, slotBtn, typeBtn, prog, note
V.raid, V.query, V.selected, V.tab = false, "", nil, "bosses"
-- the game's item quality colours (grey, white, green, blue, purple, orange)
local QUALITY = { [0] = { .62, .62, .62 }, { 1, 1, 1 }, { .12, 1, 0 }, { 0, .44, .87 }, { .64, .21, .93 }, { 1, .5, 0 } }

local function J() return CW.Modules.Get("Journal") end

local function levelText(inst)
    local lo, hi = J().LevelRange(inst)
    if not lo then return "" end
    return lo == hi and tostring(lo) or (lo .. "-" .. hi)
end

local function level() return UnitLevel and UnitLevel("player") or nil end

----------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------
local function newInstanceRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.level = Theme.CreateFontString(r, 12, "goldBright")
    r.level:SetPoint("RIGHT", -8, 0)
    r.level:SetJustifyH("RIGHT")
    r.badge = Theme.CreateFontString(r, 11, "remaining") -- quests still to do (the check mark beside it is green)
    r.badge:SetPoint("RIGHT", r.level, "LEFT", -8, 0)
    r.badge:SetJustifyH("RIGHT")
    r.check = Theme.CreateIcon(r, "check", 14, "done") -- every quest of the instance is done
    r.check:SetPoint("RIGHT", r.badge, "RIGHT", 0, 0)
    r.check:Hide()
    -- future content (no data anywhere): a small hoverable mark where the check mark would be
    r.future = CreateFrame("Frame", nil, r)
    r.future:SetSize(16, 16)
    r.future:SetPoint("RIGHT", r.badge, "RIGHT", 2, 0)
    r.future:EnableMouse(true)
    r.future.icon = Theme.CreateIcon(r.future, "star_empty", 14, "muted")
    r.future.icon:SetPoint("CENTER", 0, 0)
    r.future:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Content without data"])
        GameTooltip:AddLine(L["Not covered yet, or not in the game yet: no level, no loot and no Group Finder entry."], 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    r.future:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r.future:Hide()
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("LEFT", 8, 0)
    r.name:SetPoint("RIGHT", r.badge, "LEFT", -6, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        if self.item and self.name:IsTruncated() then -- long French names: the full one on hover
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(J().Name(self.item)); GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        Theme.SetBorderColor(self, self.item and self.item.id == V.selected and "gold" or "border")
    end)
    r:SetScript("OnClick", function(self) V:Select(self.item.id) end)
    return r
end

local function bindInstance(r, inst)
    r.name:SetText(J().Name(inst))
    r.level:SetText(levelText(inst))
    -- vanilla difficulty colour of the instance's average level against yours (UnitFrames owns the rules)
    local U = CW.Modules.Get("UnitFrames")
    local cr, cg, cb
    local lo, hi = J().LevelRange(inst)
    if U and U.LevelColor and lo then cr, cg, cb = U.LevelColor(math.floor((lo + hi) / 2 + 0.5)) end
    if cr then r.level:SetTextColor(cr, cg, cb) else r.level:SetTextColor(Theme.Color("goldBright")) end
    local n, total = J().OpenCount(inst.id, level())
    local allDone = n == 0 and total > 0
    r.badge:SetText(n and n > 0 and ("(" .. n .. ")") or "")
    r.badge:SetWidth(allDone and 14 or 0) -- room for the check mark (0 = as wide as the text)
    r.check:SetShown(allDone)
    local future = J().IsFuture(inst)
    r.future:SetShown(future)
    if future then r.badge:SetWidth(18) end
    Theme.SetBorderColor(r, inst.id == V.selected and "gold" or "border")
end

local function newBossRow(parent)
    local r = CreateFrame("Button", nil, parent) -- the slot; its card leaves a gap above and below. A click opens the boss's loot
    r.card = CreateFrame("Frame", nil, r, "BackdropTemplate")
    r.card:SetPoint("TOPLEFT", 0, -BOSS_GAP / 2)
    r.card:SetPoint("BOTTOMRIGHT", 0, BOSS_GAP / 2)
    Theme.Surface(r.card, "bgRow", "border")
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self.card, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self.card, "border") end)
    r:SetScript("OnClick", function(self)
        if not self.item then return end
        V.bossFilter, V.slot, V.type = self.item, nil, nil
        V.tab = "loot"; rtabs:SetActive("loot"); V:RefreshRight()
    end)
    -- round portrait: a dark disc, the boss's 3D model (a square inscribed in the ring, its corners hidden under the rim), the ring
    local pf = CreateFrame("Frame", nil, r.card)
    pf:SetSize(PORTRAIT, PORTRAIT)
    pf:SetPoint("LEFT", 10, 0)
    r.disc = pf:CreateTexture(nil, "BACKGROUND")
    r.disc:SetTexture(Theme.Art.unitMask)
    r.disc:SetAllPoints(pf)
    r.disc:SetVertexColor(Theme.Color("bg"))
    r.model = CreateFrame("PlayerModel", nil, pf)
    r.model:SetSize(PORTRAIT * 0.68, PORTRAIT * 0.68)
    r.model:SetPoint("CENTER", pf, "CENTER", 0, 0)
    r.skull = Theme.CreateIcon(pf, "role_skull", PORTRAIT * 0.5, "muted", "ARTWORK") -- when the creature is not known
    r.skull:SetPoint("CENTER", pf, "CENTER", 0, 0)
    local ringFrame = CreateFrame("Frame", nil, pf) -- the ring over the model
    ringFrame:SetAllPoints(pf)
    ringFrame:SetFrameLevel(r.model:GetFrameLevel() + 2)
    r.ring = ringFrame:CreateTexture(nil, "OVERLAY")
    r.ring:SetTexture(Theme.Art.unitRing)
    r.ring:SetAllPoints(ringFrame)
    r.level = Theme.CreateFontString(r.card, 15, "goldBright")
    r.level:SetPoint("RIGHT", -14, 0)
    r.level:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r.card, 15, "text")
    r.name:SetPoint("LEFT", pf, "RIGHT", 12, 6)
    r.name:SetPoint("RIGHT", r.level, "LEFT", -10, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.state = Theme.CreateFontString(r.card, 11, "done") -- Killed (raid lockout)
    r.state:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -4)
    r.state:SetJustifyH("LEFT")
    return r
end

local function bindBoss(r, boss, index)
    local j = J()
    r.name:SetText(j.Name(boss))
    local killed = j.Killed(V.lockouts or {}, V.inst, boss)
    r.state:SetText(killed == true and L["Killed"] or "")
    r.name:SetTextColor(Theme.Color(killed == true and "muted" or "text"))
    local lvl, est = j.BossLevel(boss)
    if lvl then
        local text, cr, cg, cb = j.LevelLabel(lvl, est)
        r.level:SetText(text)
        if cr then r.level:SetTextColor(cr, cg, cb) else r.level:SetTextColor(Theme.Color("goldBright")) end
    else
        r.level:SetText("")
    end
    if boss.npc then
        if r.npc ~= boss.npc then -- reset only when the boss changes: a model reload is not free
            r.npc = boss.npc
            r.model:ClearModel()
            r.model:SetCreature(boss.npc)
            if r.model.SetPortraitZoom then r.model:SetPortraitZoom(1) end
        end
        r.model:Show(); r.skull:Hide()
    else
        r.npc = nil
        r.model:Hide(); r.skull:Show()
    end
end

local function newLootRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(30, 30)
    r.icon:SetPoint("LEFT", 8, 0)
    r.price = Theme.CreateFontString(r, 11, "muted")
    r.price:SetPoint("RIGHT", -10, 0)
    r.price:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r.price, "LEFT", -8, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r, 11, "muted")
    r.sub:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 1)
    r.sub:SetPoint("RIGHT", r.price, "LEFT", -8, 0)
    r.sub:SetJustifyH("LEFT")
    r.sub:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        if self.item then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.item.id) else GameTooltip:SetHyperlink("item:" .. self.item.id) end
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) GameTooltip:Hide(); Theme.SetBorderColor(self, "border") end)
    return r
end

local function bindLoot(r, row)
    local j = J()
    local name, icon = j.ItemInfo(row.id)
    r.name:SetText(name or ("#" .. row.id)) -- the name arrives later for an item the client has not seen
    local q = QUALITY[row.q] or QUALITY[1]
    r.name:SetTextColor(q[1], q[2], q[3])
    r.icon:SetTexture(icon or 134400)
    local kind = j.TypeKey({ 0, 0, row.c, row.s, row.sl }) and j.TypeLabel(row.c .. ":" .. row.s) or j.SlotLabel(j.SlotKey({ 0, 0, row.c, row.s, row.sl }))
    r.sub:SetText(j.Name(row.boss) .. "  -  " .. kind)
    local price = j.Price(row.id)
    r.price:SetText(price and CW.Loot and CW.Loot.Money and CW.Loot.Money(price) or "")
end

local STATUS = { log = { L["In log"], "goldBright" }, avail = { L["Available"], "done" }, high = { L["Too high"], "muted" }, done = { L["Done"], "muted" } }

local function newQuestRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.level = Theme.CreateFontString(r, 13, "goldBright")
    r.level:SetPoint("TOPRIGHT", -10, -7)
    r.level:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", 10, -7)
    r.name:SetPoint("RIGHT", r.level, "LEFT", -8, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.state = Theme.CreateFontString(r, 11, "done")
    r.state:SetPoint("BOTTOMRIGHT", -10, 7)
    r.state:SetJustifyH("RIGHT")
    r.who = Theme.CreateFontString(r, 11, "muted")
    r.who:SetPoint("BOTTOMLEFT", 10, 7)
    r.who:SetPoint("RIGHT", r.state, "LEFT", -8, 0)
    r.who:SetJustifyH("LEFT")
    r.who:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        if self.item and self.item.starterId then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(self.item.name)
            GameTooltip:AddLine(L["Click to mark the quest giver on the map."], 0.7, 0.7, 0.7)
            GameTooltip:AddLine(L["Shift-click to send it to TomTom."], 0.7, 0.7, 0.7); GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) GameTooltip:Hide(); Theme.SetBorderColor(self, "border") end)
    r:SetScript("OnClick", function(self)
        if not (self.item and self.item.starterId) then return end
        if IsShiftKeyDown() then J().Waypoint(self.item) else J().ShowOnMap(self.item) end
    end)
    return r
end

local function bindQuest(r, q)
    local st = STATUS[q.status]
    r.name:SetText(q.name)
    r.name:SetTextColor(Theme.Color(q.status == "done" and "muted" or "text"))
    r.level:SetText(q.req > q.level and format("%d (%d)", q.level, q.req) or tostring(q.level))
    r.state:SetText(st[1])
    r.state:SetTextColor(Theme.Color(st[2]))
    r.who:SetText(q.starter and format(L["Starts with %s"], q.starter) or "")
end

----------------------------------------------------------------------
-- Refresh
----------------------------------------------------------------------
--- `keepScroll`: leave the list where it is (a click on an instance, a refresh: nothing may jump). Without it the list goes back
--- to the top (another tab, a new search). The selected instance is only scrolled into view when `V.reveal` is set (the journal
--- opened on an instance by `Show`).
function V:RefreshList(keepScroll)
    local j = J()
    local data = j.Data()
    V.items = data and j.Build(data, V.raid, V.query, level(), j.db.hideHigh, j.db.showNoData) or {}
    list:SetItems(V.items, keepScroll)
    if V.reveal and V.selected then
        V.reveal = nil
        for i, inst in ipairs(V.items) do if inst.id == V.selected then list:ScrollTo(i) break end end
    end
end

--- Next value of a cycling filter: nil (all), then each option in turn.
local function nextOf(options, current)
    if not current then return options[1] end
    for i, o in ipairs(options) do if o == current then return options[i + 1] end end
    return nil
end

local function inList(options, key)
    for _, o in ipairs(options) do if o == key then return true end end
    return false
end

--- Loot tab: the filters, the boss in front, the list.
function V:RefreshLoot()
    local j, inst = J(), V.inst
    if not j.HasLoot(inst) then
        note:SetText(L["No loot data for this instance yet."]); lootList:SetItems({}); lhead:SetText(""); return
    end
    local boss = V.bossFilter
    lhead:SetText(boss and format(L["Boss: %s (click to show all)"], j.Name(boss)) or L["All bosses"])
    -- options of the two cycling filters: what this scope holds
    local present, slots = {}, {}
    for _, r in ipairs(j.LootList(inst, boss)) do present[j.SlotKey({ 0, 0, r.c, r.s, r.sl })] = true end
    for _, g in ipairs(j.SLOT_GROUPS) do if present[g[1]] then slots[#slots + 1] = g[1] end end
    if present.other then slots[#slots + 1] = "other" end
    local types = j.LootTypes(inst, boss)
    if V.slot and not inList(slots, V.slot) then V.slot = nil end
    if V.type and not inList(types, V.type) then V.type = nil end
    V.slotOptions, V.typeOptions = slots, types
    slotBtn.text:SetText(format(L["Slot: %s"], V.slot and j.SlotLabel(V.slot) or L["All"]))
    typeBtn.text:SetText(format(L["Type: %s"], V.type and j.TypeLabel(V.type) or L["All"]))
    local class = j.cdb.mine and select(2, UnitClass("player")) or nil
    local rows = j.LootList(inst, boss, { slot = V.slot, type = V.type, class = class, level = level() })
    lootList:SetItems(rows, true)
    if #rows == 0 then note:SetText(L["No loot matches the filters."]) end
end

--- Right pane: the bosses, the loot or the quests (with their filters and the Questie state) of the selected instance.
function V:RefreshRight()
    local j, inst, tab = J(), V.inst, V.tab
    bossList.frame:SetShown(tab == "bosses")
    lootList.frame:SetShown(tab == "loot")
    lfilters:SetShown(tab == "loot")
    lhead:SetShown(tab == "loot")
    questList.frame:SetShown(tab == "quests")
    filters:SetShown(tab == "quests")
    prog:Hide()
    note:SetText("")
    note:ClearAllPoints()
    note:SetPoint("TOPLEFT", tab == "loot" and lhead or prog, "BOTTOMLEFT", 4, -18)
    note:SetPoint("RIGHT", note:GetParent(), "RIGHT", 0, 0)
    if not inst then bossList:SetItems({}); questList:SetItems({}); lootList:SetItems({}); return end
    if tab == "bosses" then bossList:SetItems(inst.bosses, true); return end
    if tab == "loot" then V:RefreshLoot(); return end
    local state = j.QuestieState()
    if state == "none" then
        note:SetText(L["Install Questie to see the quests."]); questList:SetItems({}); return
    elseif state == "loading" then
        note:SetText(L["Questie is still loading its quest data."]); questList:SetItems({}); return
    end
    local done, total = j.Progress(inst.id, level())
    if total and total > 0 then
        prog.done, prog.total = done, total
        prog.bar:SetProgress(done, total)
        prog.text:SetText(format(L["%d / %d quests done"], done, total))
        prog:Show()
    end
    local items = j.FilteredQuests(inst.id, level(), j.cdb.hideDone, j.cdb.myLevel) or {}
    questList:SetItems(items, true)
    if j.scanning then note:SetText(L["Searching for more quests..."])
    elseif #items == 0 then note:SetText(L["No quest to show for this instance."]) end
end

--- Item names arrived: redraw the loot rows.
function V:RefreshItems()
    if not lootList then return end
    if V.tab == "loot" then lootList:Refresh() elseif V.tab == "bosses" then bossList:Refresh() end
    list:Refresh() -- an estimated level may have become known
end

function V:Refresh()
    if not f then return end
    V.lockouts = J().Lockouts()
    V:RefreshList(true)
    V:RefreshRight()
end

--- Show the instance `id` on the right (and put its tab and list in front).
function V:Select(id)
    local j = J()
    local data = j.Data()
    if not data then return end
    V.selected, V.inst = id, nil
    V.bossFilter, V.slot, V.type = nil, nil, nil
    for _, inst in ipairs(data.instances) do if inst.id == id then V.inst = inst break end end
    if V.inst then V.raid = V.inst.raid; tabs:SetActive(V.raid and "raid" or "dungeon") end
    if RequestRaidInfo then RequestRaidInfo() end -- answer arrives with UPDATE_INSTANCE_INFO
    local inst = V.inst
    bossTitle:SetText(inst and j.Name(inst) or "")
    bossSub:SetText(inst and ((levelText(inst) ~= "" and (L["Level"] .. " " .. levelText(inst) .. "  -  ") or "")
        .. format(L["%d bosses"], #inst.bosses)) or "")
    if j.QuestieState() == "ready" then j.ScanQuests(function() V:Refresh() end) end
    V:Refresh()
    if bossList then bossList:SetItems(inst and inst.bosses or {}) end -- a new instance starts at the top
end

local function build()
    local j = J()
    f = CreateFrame("Frame", "TemperedWorksJournalFrame", UIParent, "BackdropTemplate")
    f:SetSize(830, 520)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Theme.Surface(f, "bgTop", "gold")
    Theme.CloseOnEscape(f)
    f.title = Theme.CreateTitle(f, 16, "goldBright")
    f.title:SetPoint("TOPLEFT", PAD, -14)
    f.title:SetText(L["Journal"])
    f.close = Theme.CreateButton(f, 80, 24, L["Close"])
    f.close:SetPoint("TOPRIGHT", -PAD, -10)
    f.close:SetScript("OnClick", function() f:Hide() end)

    -- admin tools (module option): paste loot copied by the browser extension, give it back, list what is missing
    f.adminBtns = {}
    local prev = f.close
    for _, def in ipairs({
        { L["Forget"], function()
            j.ClearImported()
            CW.ReportView.Show(L["Imported loot"], L["Forgotten. The rows already merged go away at the next /reload."])
        end },
        { L["Missing"], function() CW.ReportView.Show(L["Instances without loot data"], j.MissingLoot()) end },
        { L["Export"], function()
            CW.ReportView.Show(L["Imported loot (save it in TemperedWorks/Tools/loot/ and run Tools/build_journal.py --loot)"], j.ExportLoot(),
                { { label = L["Forget the imported loot"], onClick = function() j.ClearImported(); CW.ReportView.Show(L["Imported loot"], L["Forgotten. The rows already merged go away at the next /reload."]) end } })
        end },
        { L["Import"], function()
            CW.ReportView.Ask(L["Import loot"], function(text)
                local report = j.ImportLoot(text)
                V:Refresh()
                CW.ReportView.Show(L["Import loot"], report)
            end)
        end },
    }) do
        local b = Theme.CreateButton(f, 80, 24, def[1])
        b:SetPoint("RIGHT", prev, "LEFT", -6, 0)
        b:SetScript("OnClick", def[2])
        f.adminBtns[#f.adminBtns + 1] = b
        prev = b
    end

    local left = CreateFrame("Frame", nil, f)
    left:SetPoint("TOPLEFT", PAD, -46)
    left:SetPoint("BOTTOMLEFT", PAD, PAD)
    left:SetWidth(LEFT_W)
    tabs = Theme.CreateTabBar(left, { { id = "dungeon", label = L["Dungeons"] }, { id = "raid", label = L["Raids"] } }, function(id)
        V.raid = id == "raid"; tabs:SetActive(id); V:RefreshList()
    end)
    tabs:SetActive("dungeon")
    search = Theme.CreateEditBox(left, LEFT_W, 24)
    search:SetPoint("TOPLEFT", 0, -tabs.height - 12)
    search:SetScript("OnTextChanged", function(self) V.query = self:GetText(); V:RefreshList() end)
    local hint = Theme.CreateFontString(search, 11, "muted")
    hint:SetPoint("LEFT", 8, 0)
    hint:SetText(L["Search an instance or a boss"])
    search:HookScript("OnTextChanged", function(self) hint:SetShown(self:GetText() == "") end)
    -- content nobody has any data for yet (future content) is hidden unless this box is ticked: a row under the search field
    local noData = Theme.CreateCheckbox(left, nil, function(on) j.db.showNoData = on; V:RefreshList(true) end)
    noData:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -8)
    noData:SetChecked(j.db.showNoData)
    local noDataLabel = CreateFrame("Button", nil, left) -- the text toggles it too
    noDataLabel:SetPoint("LEFT", noData, "RIGHT", 6, 0)
    noDataLabel:SetSize(LEFT_W - 30, 16)
    noDataLabel.text = Theme.CreateFontString(noDataLabel, 11, "muted")
    noDataLabel.text:SetPoint("LEFT", 0, 0)
    noDataLabel.text:SetText(L["Show content without data"])
    noDataLabel:SetScript("OnClick", function() noData:Click() end)
    list = CW.VirtualList.Create(left, ROW_H + 4, newInstanceRow, bindInstance)
    list.frame:SetPoint("TOPLEFT", noData, "BOTTOMLEFT", 0, -8)
    list.frame:SetPoint("BOTTOMRIGHT", left, "BOTTOMRIGHT", 0, 0)

    local right = CreateFrame("Frame", nil, f)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", PAD, 0)
    right:SetPoint("BOTTOMRIGHT", -PAD, PAD)
    bossTitle = Theme.CreateTitle(right, 18, "goldBright")
    bossTitle:SetPoint("TOPLEFT", 0, 0)
    bossSub = Theme.CreateFontString(right, 12, "muted")
    bossSub:SetPoint("TOPLEFT", bossTitle, "BOTTOMLEFT", 0, -6)
    local holder = CreateFrame("Frame", nil, right) -- the tab bar fills its parent's width
    holder:SetPoint("TOPLEFT", 0, -50)
    holder:SetPoint("TOPRIGHT", 0, -50)
    holder:SetHeight(42)
    rtabs = Theme.CreateTabBar(holder, { { id = "bosses", label = L["Bosses"] }, { id = "loot", label = L["Loot"] }, { id = "quests", label = L["Quests"] } }, function(id)
        V.tab = id; rtabs:SetActive(id); V:RefreshRight()
    end)
    rtabs:SetActive("bosses")

    filters = CreateFrame("Frame", nil, right)
    filters:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -14)
    filters:SetPoint("TOPRIGHT", holder, "BOTTOMRIGHT", 0, -14)
    filters:SetHeight(FILTER_H)
    -- the checkbox label sits to the left of its box: right-aligned pair
    local myLevel = Theme.CreateCheckbox(filters, L["Only for my level"], function(on) j.cdb.myLevel = on; V:RefreshRight() end)
    myLevel:SetPoint("RIGHT", 0, 0)
    myLevel:SetChecked(j.cdb.myLevel)
    local hideDone = Theme.CreateCheckbox(filters, L["Hide completed quests"], function(on) j.cdb.hideDone = on; V:RefreshRight() end)
    hideDone:SetPoint("RIGHT", myLevel.label, "LEFT", -22, 0)
    hideDone:SetChecked(j.cdb.hideDone)

    prog = CreateFrame("Frame", nil, right) -- quests done / total
    prog:SetPoint("TOPLEFT", filters, "BOTTOMLEFT", 0, -4)
    prog:SetPoint("TOPRIGHT", filters, "BOTTOMRIGHT", 0, -4)
    prog:SetHeight(16)
    prog.text = Theme.CreateFontString(prog, 11, "muted")
    prog.text:SetPoint("LEFT", 0, 0)
    prog.text:SetWidth(150)
    prog.text:SetJustifyH("LEFT")
    prog.bar = Theme.CreateProgressBar(prog, 8, "gold")
    prog.bar:SetPoint("LEFT", prog.text, "RIGHT", 6, 0)
    prog.bar:SetPoint("RIGHT", 0, 0)
    -- the fill is sized from the bar's width, which only exists once the pane is laid out
    prog.bar:HookScript("OnSizeChanged", function() if prog.total then prog.bar:SetProgress(prog.done, prog.total) end end)
    lfilters = CreateFrame("Frame", nil, right) -- loot tab: two cycling filters and the class checkbox
    lfilters:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -14)
    lfilters:SetPoint("TOPRIGHT", holder, "BOTTOMRIGHT", 0, -14)
    lfilters:SetHeight(FILTER_H)
    slotBtn = Theme.CreateButton(lfilters, 150, 22, "")
    slotBtn:SetPoint("LEFT", 0, 0)
    slotBtn:SetScript("OnClick", function() V.slot = nextOf(V.slotOptions or {}, V.slot); V:RefreshRight() end)
    typeBtn = Theme.CreateButton(lfilters, 170, 22, "")
    typeBtn:SetPoint("LEFT", slotBtn, "RIGHT", 6, 0)
    typeBtn:SetScript("OnClick", function() V.type = nextOf(V.typeOptions or {}, V.type); V:RefreshRight() end)
    local mine = Theme.CreateCheckbox(lfilters, L["Only my class"], function(on) j.cdb.mine = on; V:RefreshRight() end)
    mine:SetPoint("RIGHT", 0, 0)
    mine:SetChecked(j.cdb.mine)
    lhead = CreateFrame("Button", nil, right) -- the boss in front; a click shows every boss again
    lhead:SetPoint("TOPLEFT", lfilters, "BOTTOMLEFT", 0, -4)
    lhead:SetPoint("TOPRIGHT", lfilters, "BOTTOMRIGHT", 0, -4)
    lhead:SetHeight(16)
    lhead.text = Theme.CreateFontString(lhead, 11, "muted")
    lhead.text:SetPoint("LEFT", 0, 0)
    lhead.SetText = function(self, t) self.text:SetText(t) end
    lhead:SetScript("OnClick", function() V.bossFilter = nil; V:RefreshRight() end)
    bossList = CW.VirtualList.Create(right, BOSS_SLOT, newBossRow, bindBoss)
    bossList.frame:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -14)
    bossList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    questList = CW.VirtualList.Create(right, QROW_H + 4, newQuestRow, bindQuest)
    questList.frame:SetPoint("TOPLEFT", prog, "BOTTOMLEFT", 0, -8)
    questList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    lootList = CW.VirtualList.Create(right, LROW_H + 4, newLootRow, bindLoot)
    lootList.frame:SetPoint("TOPLEFT", lhead, "BOTTOMLEFT", 0, -8)
    lootList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    V.bossList, V.questList, V.lootList, V.adminBtns, V.list = bossList, questList, lootList, f.adminBtns, list -- for the tests
    note = Theme.CreateFontString(right, 12, "muted")
    note:SetPoint("TOPLEFT", prog, "BOTTOMLEFT", 4, -18)
    note:SetPoint("RIGHT", right, "RIGHT", 0, 0)
    note:SetJustifyH("LEFT")

    local ev = CreateFrame("Frame", nil, f) -- the lockouts arrive after RequestRaidInfo
    ev:RegisterEvent("UPDATE_INSTANCE_INFO")
    ev:SetScript("OnEvent", function()
        if f:IsShown() and V.inst then V.lockouts = J().Lockouts(); bossList:Refresh() end
    end)
end

function V:Show(instanceId)
    if not f then build() end
    for _, b in ipairs(f.adminBtns) do b:SetShown(J().db.admin) end
    f:Show()
    if instanceId then V.reveal = true; V:Select(instanceId); return end
    V:Refresh()
    if not V.selected and V.items and V.items[1] then V:Select(V.items[1].id) end -- never open on an empty right pane
end

function V:Hide() if f then f:Hide() end end
function V:IsShown() return f and f:IsShown() or false end
