local ADDON_NAME, CW = ...
local L = CW.L

-- Journal tab of the Advisor window: instances on the left (Dungeons / Raids tabs, search, count of quests still to do), the chosen
-- instance on the right with two tabs: its bosses (raid bosses marked killed from the saved lockouts) and its quests
-- (read from Questie). Only Theme widgets; built on first use.
local Theme = CW.Theme
local V = {}
CW.JournalView = V

local CreateFrame, format = CreateFrame, string.format
local LEFT_W, ROW_H, QROW_H, LROW_H, FILTER_H = 300, 30, 36, 44, 26
local BANNER_H, BANNER_PORTRAIT, BANNER_MAX, DROP, DROPS = 100, 32, 9, 28, 4 -- instance banner; best drops shown on a boss card
local PART_H = 28 -- height of the part selector row of a multi-part instance (under the banner)
local BOSS_SLOT, BOSS_GAP, PORTRAIT = 62, 8, 46 -- a boss row: its slot in the list, the gap between two cards, the round portrait
local leftF, rightF, pageHome, pageGuides, partBar, holder
local f, banner, tabs, search, list, bossList, questList, lootList, bossTitle, bossSub, rtabs, filters, lfilters, lhead, slotBtn, typeBtn, note
V.raid, V.query, V.selected, V.tab, V.page = false, "", nil, "bosses", "home"
V.part = nil -- part of a multi-part instance in front (CW.Dungeons key), nil = all parts
-- the game's item quality colours (grey, white, green, blue, purple, orange)
local QUALITY = { [0] = { .62, .62, .62 }, { 1, 1, 1 }, { .12, 1, 0 }, { 0, .44, .87 }, { .64, .21, .93 }, { 1, .5, 0 } }

local function J() return CW.Modules.Get("Journal") end

local function levelText(inst, partKey)
    local lo, hi = J().LevelRange(inst, partKey)
    if not lo then return "" end
    return lo == hi and tostring(lo) or (lo .. "-" .. hi)
end

local function level() return UnitLevel and UnitLevel("player") or nil end

----------------------------------------------------------------------
-- Parts of multi-part instances (Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery, Maraudon). Pure helpers.
----------------------------------------------------------------------
--- Is `inst` split in parts (CW.Dungeons)?
function V.IsMulti(inst)
    local D = CW.Dungeons
    return inst ~= nil and D ~= nil and D.IsMultiPart(inst.id) and true or false
end

--- Choices of the part selector: { { key = nil, label = "All parts" }, { key, label = short label } ... }, nil for a single-part instance.
function V.PartChoices(inst)
    if not V.IsMulti(inst) then return nil end
    local D, out = CW.Dungeons, { { label = L["All parts"] } }
    for _, p in ipairs(D.Parts(inst.id)) do out[#out + 1] = { key = p.key, label = D.ShortLabel(inst.id, p.key) or p.key } end
    return out
end

--- The part to show after selecting instance `id` (with `partKey` when the caller names one): the previous part is kept when the
--- same instance is opened again without one; another instance starts on all parts; an unknown key is dropped.
function V.ResolvePart(prevId, prevPart, id, partKey)
    local D = CW.Dungeons
    if partKey ~= nil then return D and D.PartByKey(id, partKey) and partKey or nil end
    if prevId == id then return prevPart end
    return nil
end

--- Parts of an instance with their cleared mark: { { key, short, cleared } }, nil for a single-part instance.
function V.PartsInfo(inst, isCleared)
    if not V.IsMulti(inst) then return nil end
    local D, out = CW.Dungeons, {}
    for _, p in ipairs(D.Parts(inst.id)) do
        out[#out + 1] = { key = p.key, short = D.ShortLabel(inst.id, p.key) or p.key, cleared = isCleared and isCleared(inst.id, p.key) or false }
    end
    return out
end

--- Subtle text under/after an instance name in the list: the short part labels (green once cleared, grey otherwise), or "N parts"
--- when the labels would not fit. "" for a single-part instance.
function V.PartsText(inst, isCleared)
    local info = V.PartsInfo(inst, isCleared)
    if not info then return "" end
    local names, all = {}, true
    for _, p in ipairs(info) do names[#names + 1] = p.short; if not p.cleared then all = false end end
    if #table.concat(names, " / ") > 24 then
        return Theme.Hex(all and "done" or "muted") .. format(L["%d parts"], #info) .. "|r"
    end
    local bits = {}
    for _, p in ipairs(info) do bits[#bits + 1] = Theme.Hex(p.cleared and "done" or "muted") .. p.short .. "|r" end
    return table.concat(bits, Theme.Hex("muted") .. " / |r")
end

--- The bosses of the instance in front for the part in front.
function V.Bosses(inst, partKey)
    if not inst then return {} end
    return J().PartBosses(inst, partKey)
end

--- A stand-in for `inst` whose boss list is one part's, for the loot helpers of the journal (they walk `inst.bosses`).
local scopes = setmetatable({}, { __mode = "k" })
function V.Scope(inst, partKey)
    if not (inst and partKey) then return inst end
    local bosses = V.Bosses(inst, partKey)
    local c = scopes[inst]
    if c and c.part == partKey and c.n == #bosses then return c.view end
    local view = setmetatable({ bosses = bosses }, { __index = inst })
    scopes[inst] = { part = partKey, n = #bosses, view = view }
    return view
end

--- Gain of an item over what you wear, from the Gear module: { delta, slot } when it is an upgrade, false when it is not,
--- nil while item data is missing (or Gear is off). Cached until the next refresh (V.up).
local function upgrade(id)
    local G = CW.Modules.Get("Gear")
    if not (G and G.enabled) then return nil end
    local c = V.up[id]
    if c ~= nil then return c end
    if not V.worn then
        local worn, pending = G:Worn()
        if pending then return nil end
        V.worn = worn
    end
    local delta, slot, d = G:DeltaFor("item:" .. id, V.worn, G.LOOT_SLACK)
    if d == nil then return nil end
    c = delta and delta > 0.01 and { delta = delta, slot = slot } or false
    V.up[id] = c
    return c
end
V.up = {}

local function itemQuality(q) return QUALITY[q] or QUALITY[1] end

--- A small item button: quality edge, icon, a green mark when it is an upgrade, the item tooltip on hover.
local function newDrop(parent, size)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(size, size)
    Theme.ApplyBackdrop(b, "bgRow", "border")
    b.edge = b:CreateTexture(nil, "BACKGROUND")
    b.edge:SetTexture(Theme.WHITE)
    b.edge:SetPoint("TOPLEFT", 1, -1)
    b.edge:SetPoint("BOTTOMRIGHT", -1, 1)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 3, -3)
    b.icon:SetPoint("BOTTOMRIGHT", -3, 3)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.dot = b:CreateTexture(nil, "OVERLAY")
    b.dot:SetTexture(Theme.WHITE)
    b.dot:SetSize(8, 8)
    b.dot:SetPoint("TOPRIGHT", 1, 1)
    b.dot:SetVertexColor(Theme.Color("done"))
    b:SetScript("OnEnter", function(self)
        if self.row then Theme.SetBorderColor(self.row.card, "gold") end
        if self.id then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) else GameTooltip:SetHyperlink("item:" .. self.id) end
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self) GameTooltip:Hide(); if self.row then Theme.SetBorderColor(self.row.card, "border") end end)
    b:SetScript("OnClick", function(self) if self.row then self.row:GetScript("OnClick")(self.row) end end)
    return b
end

local function bindDrop(b, row)
    local _, icon = J().ItemInfo(row.id)
    b.id = row.id
    b.icon:SetTexture(icon or 134400)
    local q = itemQuality(row.q)
    b.edge:SetVertexColor(q[1], q[2], q[3], 0.55) -- a softer edge than the loot stripe
    b.dot:SetShown(upgrade(row.id) and true or false)
    b:Show()
end

--- The best pieces of a boss to show on its card: upgrades first (largest gain), then rarest; only green quality and above.
local function topDrops(boss)
    local out = {}
    for _, r in ipairs(boss.loot or {}) do
        if r[2] >= 2 then
            local u = upgrade(r[1])
            out[#out + 1] = { id = r[1], q = r[2], gain = u and u.delta or 0 }
        end
    end
    table.sort(out, function(a, b)
        if a.gain ~= b.gain then return a.gain > b.gain end
        if a.q ~= b.q then return a.q > b.q end
        return a.id < b.id
    end)
    while #out > DROPS do out[#out] = nil end
    return out
end

--- Round portrait (dark disc, the creature's 3D model, the ring over it) of `size` pixels, in a frame of its own.
local function newPortrait(parent, size)
    local pf = CreateFrame("Frame", nil, parent)
    pf:SetSize(size, size)
    pf.disc = pf:CreateTexture(nil, "BACKGROUND")
    pf.disc:SetTexture(Theme.Art.unitMask)
    pf.disc:SetAllPoints(pf)
    pf.disc:SetVertexColor(Theme.Color("bg"))
    pf.model = CreateFrame("PlayerModel", nil, pf)
    pf.model:SetSize(size * 0.68, size * 0.68)
    pf.model:SetPoint("CENTER", pf, "CENTER", 0, 0)
    pf.skull = Theme.CreateIcon(pf, "role_skull", size * 0.5, "muted", "ARTWORK") -- when the creature is not known
    pf.skull:SetPoint("CENTER", pf, "CENTER", 0, 0)
    local ringFrame = CreateFrame("Frame", nil, pf) -- the ring over the model
    ringFrame:SetAllPoints(pf)
    ringFrame:SetFrameLevel(pf.model:GetFrameLevel() + 2)
    pf.ring = ringFrame:CreateTexture(nil, "OVERLAY")
    pf.ring:SetTexture(Theme.Art.unitRing)
    pf.ring:SetAllPoints(ringFrame)
    return pf
end

--- Models of creatures the client has not cached stay empty: after a moment, show the skull instead of an empty ring
--- (and the model again when it did load, later).
local function checkModel(pf, npc, wait)
    C_Timer.After(wait, function()
        if pf.npc ~= npc then return end
        local m = pf.model.GetModelFileID and pf.model:GetModelFileID() or (pf.model.GetModel and pf.model:GetModel())
        local loaded = m ~= nil and m ~= 0 and m ~= ""
        pf.model:SetShown(loaded); pf.skull:SetShown(not loaded)
    end)
end

--- Show the creature `npc` in a portrait (the model is only reset when the creature changes: a reload is not free).
local function setCreature(pf, npc)
    if npc then
        if pf.npc ~= npc then
            pf.npc = npc
            pf.model:ClearModel()
            pf.model:SetCreature(npc)
            if pf.model.SetPortraitZoom then pf.model:SetPortraitZoom(1) end
            checkModel(pf, npc, 1.5); checkModel(pf, npc, 6)
        end
        pf.model:Show(); pf.skull:Hide()
    else
        pf.npc = nil
        pf.model:Hide(); pf.skull:Show()
    end
end

----------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------
--- Row of the instance list: a section header ({ header = text }) or an instance card with a thin quest progress bar.
local function newInstanceRow(parent)
    local r = CreateFrame("Button", nil, parent)
    local c = CreateFrame("Frame", nil, r, "BackdropTemplate") -- the card (hidden for a header)
    c:SetAllPoints(r)
    Theme.Surface(c, "bgRow", "border")
    r.card = c
    r.hdr = Theme.CreateFontString(r, 11, "gold")
    r.hdr:SetPoint("BOTTOMLEFT", 4, 8)
    r.hline = r:CreateTexture(nil, "ARTWORK")
    r.hline:SetTexture(Theme.WHITE)
    r.hline:SetHeight(1)
    r.hline:SetPoint("BOTTOMLEFT", 0, 4)
    r.hline:SetPoint("BOTTOMRIGHT", 0, 4)
    r.hline:SetVertexColor(Theme.Color("goldDim"))
    r.level = Theme.CreateFontString(c, 12, "goldBright")
    r.level:SetPoint("RIGHT", -8, 3)
    r.level:SetJustifyH("RIGHT")
    r.badge = Theme.CreateFontString(c, 11, "remaining") -- quests still to do (the check mark beside it is green)
    r.badge:SetPoint("RIGHT", r.level, "LEFT", -8, 0)
    r.badge:SetJustifyH("RIGHT")
    r.check = Theme.CreateIcon(c, "check", 14, "done") -- every quest of the instance is done
    r.check:SetPoint("RIGHT", r.badge, "RIGHT", 0, 0)
    r.check:Hide()
    -- future content (no data anywhere): a small hoverable mark where the check mark would be
    r.future = CreateFrame("Frame", nil, c)
    r.future:SetSize(16, 16)
    r.future:SetPoint("RIGHT", r.badge, "RIGHT", 2, 0)
    r.future:EnableMouse(true)
    r.future.icon = Theme.CreateIcon(r.future, "star_empty", 14, "muted")
    r.future.icon:SetPoint("CENTER", 0, 0)
    r.future:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local inst = r.item
        if inst and inst.open and not J().Opened(inst) then
            GameTooltip:SetText(L["Not open yet"])
            GameTooltip:AddLine(J().OpenText(inst), 0.8, 0.8, 0.8, true)
        else
            GameTooltip:SetText(L["Content without data"])
            GameTooltip:AddLine(L["Not covered yet, or not in the game yet: no level, no loot and no Group Finder entry."], 0.8, 0.8, 0.8, true)
        end
        GameTooltip:Show()
    end)
    r.future:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r.future:Hide()
    r.name = Theme.CreateFontString(c, 13, "text")
    r.name:SetPoint("LEFT", 8, 3)
    r.name:SetPoint("RIGHT", r.badge, "LEFT", -6, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.bar = CreateFrame("StatusBar", nil, c) -- quests done / total, under the name
    r.bar:SetHeight(3)
    r.bar:SetPoint("BOTTOMLEFT", 8, 4)
    r.bar:SetPoint("BOTTOMRIGHT", -8, 4)
    r.bar:SetStatusBarTexture(Theme.WHITE)
    r.bar:SetStatusBarColor(Theme.Color("gold"))
    r.bar.track = r.bar:CreateTexture(nil, "BACKGROUND")
    r.bar.track:SetTexture(Theme.WHITE)
    r.bar.track:SetAllPoints()
    r.bar.track:SetVertexColor(Theme.Color("border"))
    r:SetScript("OnEnter", function(self)
        if not self.item or self.item.header then return end
        Theme.SetBorderColor(self.card, "gold")
        if self.name:IsTruncated() then -- long French names: the full one on hover
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(J().Name(self.item)); GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
        if self.item and not self.item.header then Theme.SetBorderColor(self.card, self.item.id == V.selected and "gold" or "border") end
    end)
    r:SetScript("OnClick", function(self) if self.item and self.item.id then V:Select(self.item.id) end end)
    return r
end

local function currentInstanceId()
    if not (IsInInstance and IsInInstance()) then return nil end
    return (select(8, GetInstanceInfo()))
end

local function bindInstance(r, inst)
    r.card:SetShown(not inst.header)
    r.hdr:SetShown(inst.header ~= nil)
    r.hline:SetShown(inst.header ~= nil)
    r:EnableMouse(inst.header == nil)
    if inst.header then r.hdr:SetText(CW.Upper(inst.header)); return end
    local sub = V.PartsText(inst, J().IsPartCleared)
    r.name:SetText(J().Name(inst) .. (sub ~= "" and ("  " .. sub) or ""))
    r.name:SetTextColor(Theme.Color(inst.id == V.here and "goldBright" or "text"))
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
    local showBar = total and total > 0 and not allDone
    r.bar:SetShown(showBar and true or false)
    if showBar then r.bar:SetMinMaxValues(0, total); r.bar:SetValue(total - n) end
    local future = J().IsFuture(inst) or (inst.open and not J().Opened(inst)) or false
    r.future:SetShown(future)
    if future then r.badge:SetWidth(18) end
    Theme.SetBorderColor(r.card, inst.id == V.selected and "gold" or "border")
end

local function newBossRow(parent)
    local r = CreateFrame("Button", nil, parent) -- the slot; its card leaves a gap above and below. A click opens the boss's loot
    r.card = CreateFrame("Frame", nil, r, "BackdropTemplate")
    r.card:SetPoint("TOPLEFT", 0, -BOSS_GAP / 2)
    r.card:SetPoint("BOTTOMRIGHT", 0, BOSS_GAP / 2)
    Theme.Surface(r.card, "bgRow", "border")
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self.card, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self.card, "border") end)
    r:SetScript("OnClick", function(self) if self.item then V.OpenBossLoot(self.item) end end)
    local pf = newPortrait(r.card, PORTRAIT)
    pf:SetPoint("LEFT", 10, 0)
    r.portrait = pf
    r.drops = {} -- the best pieces of the boss, right-aligned on the card
    for i = 1, DROPS do
        r.drops[i] = newDrop(r.card, DROP)
        r.drops[i].row = r
        r.drops[i]:Hide()
    end
    r.name = Theme.CreateFontString(r.card, 15, "text")
    r.name:SetPoint("LEFT", pf, "RIGHT", 12, 6)
    r.name:SetPoint("RIGHT", r.card, "RIGHT", -(DROPS * (DROP + 4) + 18), 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.state = Theme.CreateFontString(r.card, 11, "muted") -- level, number of pieces, Killed (raid lockout)
    r.state:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -4)
    r.state:SetJustifyH("LEFT")
    return r
end

local function bindBoss(r, boss, index)
    local j = J()
    r.name:SetText(j.Name(boss))
    local killed = j.Killed(V.lockouts or {}, V.inst, boss)
    r.name:SetTextColor(Theme.Color(killed == true and "muted" or "text"))
    local bits = {}
    if killed == true then bits[#bits + 1] = Theme.Hex("done") .. L["Killed"] .. "|r" end
    local lvl, est = j.BossLevel(boss)
    if lvl then bits[#bits + 1] = L["Level"] .. " " .. (j.LevelLabel(lvl, est)) end
    if boss.loot and #boss.loot > 0 then bits[#bits + 1] = format(L["%d pieces"], #boss.loot) end
    r.state:SetText(table.concat(bits, "  -  "))
    setCreature(r.portrait, boss.npc)
    local drops = topDrops(boss)
    for i, d in ipairs(r.drops) do
        local row = drops[#drops - i + 1] -- the best one is leftmost
        if row then
            d:ClearAllPoints()
            d:SetPoint("RIGHT", r.card, "RIGHT", -14 - (i - 1) * (DROP + 4), 0)
            bindDrop(d, row)
        else
            d:Hide()
        end
    end
end

local function newLootRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(30, 30)
    r.icon:SetPoint("LEFT", 10, 0)
    r.edge = r:CreateTexture(nil, "ARTWORK") -- quality colour along the left side
    r.edge:SetTexture(Theme.WHITE)
    r.edge:SetWidth(3)
    r.edge:SetPoint("TOPLEFT", 1, -1)
    r.edge:SetPoint("BOTTOMLEFT", 1, 1)
    r.price = Theme.CreateFontString(r, 11, "muted")
    r.price:SetPoint("BOTTOMRIGHT", -10, 7)
    r.price:SetJustifyH("RIGHT")
    r.up = Theme.CreateFontString(r, 12, "done") -- gain over what you wear (Gear module)
    r.up:SetPoint("TOPRIGHT", -10, -7)
    r.up:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r.up, "LEFT", -8, 0)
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
    r.edge:SetVertexColor(q[1], q[2], q[3])
    r.icon:SetTexture(icon or 134400)
    local u = upgrade(row.id)
    local G = u and CW.Modules.Get("Gear")
    r.up:SetText(u and (G.PctText(u.delta) .. " " .. L["upgrade"]) or "")
    local kind = j.TypeKey({ 0, 0, row.c, row.s, row.sl }) and j.TypeLabel(row.c .. ":" .. row.s) or j.SlotLabel(j.SlotKey({ 0, 0, row.c, row.s, row.sl }))
    r.sub:SetText(j.Name(row.boss) .. "  -  " .. kind)
    local price = j.Price(row.id)
    r.price:SetText(price and CW.Loot and CW.Loot.Money and CW.Loot.Money(price) or "")
end

local STATUS = { log = { L["In log"], "goldBright" }, avail = { L["Available"], "done" }, high = { L["Too high"], "muted" }, locked = { L["Prerequisite needed"], "muted" }, done = { L["Done"], "muted" } }

--- Row of the quest list: a status header ({ header, key }; the Done one folds) or a quest card with a status stripe,
--- its level, quest giver, XP (Guide module) and a chevron when the giver can be shown on the map.
local function newQuestRow(parent)
    local r = CreateFrame("Button", nil, parent)
    local c = CreateFrame("Frame", nil, r, "BackdropTemplate")
    c:SetAllPoints(r)
    Theme.Surface(c, "bgRow", "border")
    r.card = c
    r.hdr = Theme.CreateFontString(r, 11, "gold")
    r.hdr:SetPoint("BOTTOMLEFT", 4, 8)
    r.hline = r:CreateTexture(nil, "ARTWORK")
    r.hline:SetTexture(Theme.WHITE)
    r.hline:SetHeight(1)
    r.hline:SetPoint("BOTTOMLEFT", 0, 4)
    r.hline:SetPoint("BOTTOMRIGHT", 0, 4)
    r.hline:SetVertexColor(Theme.Color("goldDim"))
    r.hchev = Theme.CreateIcon(r, "chevron_right", 12, "gold") -- the Done header folds
    r.hchev:SetPoint("BOTTOMRIGHT", -6, 7)
    r.stripe = c:CreateTexture(nil, "ARTWORK")
    r.stripe:SetTexture(Theme.WHITE)
    r.stripe:SetWidth(3)
    r.stripe:SetPoint("TOPLEFT", 1, -1)
    r.stripe:SetPoint("BOTTOMLEFT", 1, 1)
    r.chev = Theme.CreateIcon(c, "chevron_right", 10, "muted")
    r.chev:SetPoint("RIGHT", -10, 0)
    r.level = Theme.CreateFontString(c, 13, "goldBright")
    r.level:SetPoint("TOPRIGHT", -28, -6)
    r.level:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(c, 13, "text")
    r.name:SetPoint("TOPLEFT", 12, -6)
    r.name:SetPoint("RIGHT", r.level, "LEFT", -8, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.xp = Theme.CreateFontString(c, 11, "gold")
    r.xp:SetPoint("BOTTOMRIGHT", -28, 6)
    r.xp:SetJustifyH("RIGHT")
    r.who = Theme.CreateFontString(c, 11, "muted")
    r.who:SetPoint("BOTTOMLEFT", 12, 6)
    r.who:SetPoint("RIGHT", r.xp, "LEFT", -8, 0)
    r.who:SetJustifyH("LEFT")
    r.who:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if not self.item or self.item.header then return end
        Theme.SetBorderColor(self.card, "gold")
        if self.item.starterId then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(self.item.name)
            GameTooltip:AddLine(L["Click to mark the quest giver on the map."], 0.7, 0.7, 0.7)
            GameTooltip:AddLine(L["Shift-click to send it to TomTom."], 0.7, 0.7, 0.7); GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self) GameTooltip:Hide(); if self.item and not self.item.header then Theme.SetBorderColor(self.card, "border") end end)
    r:SetScript("OnClick", function(self)
        local q = self.item
        if not q then return end
        if q.header then
            if q.key == "done" then V.doneOpen = not V.doneOpen; V:RefreshRight() end
            return
        end
        if not q.starterId then return end
        if IsShiftKeyDown() then J().Waypoint(q) else J().ShowOnMap(q) end
    end)
    return r
end

local function bindQuest(r, q)
    local header = q.header ~= nil
    r.card:SetShown(not header)
    r.hdr:SetShown(header)
    r.hline:SetShown(header)
    r.hchev:SetShown(header and q.key == "done")
    r:EnableMouse(not header or q.key == "done")
    if header then
        r.hdr:SetText(CW.Upper(q.header))
        r.hchev:SetTexture(Theme.IconPath(V.doneOpen and "chevron_down" or "chevron_right"))
        return
    end
    local st = STATUS[q.status]
    r.name:SetText(q.name)
    r.name:SetTextColor(Theme.Color(q.status == "done" and "muted" or "text"))
    r.level:SetText(q.req > q.level and format("%d (%d)", q.level, q.req) or tostring(q.level))
    r.stripe:SetVertexColor(Theme.Color(st[2]))
    local who = q.starter and format(L["Starts with %s"], q.starter) or ""
    r.who:SetText(q.pre and (L["Prerequisite"] .. (who ~= "" and " - " .. who or "")) or who)
    local G = q.status ~= "done" and CW.Modules.Get("Guide")
    local ok, xp = false, nil
    if G and G.QuestXP then ok, xp = pcall(G.QuestXP, q.id, level() or 1) end
    xp = ok and tonumber(xp) or nil
    r.xp:SetText(xp and xp > 0 and format(L["+%s XP"], xp) or "")
    r.chev:SetShown(q.starterId ~= nil)
end

----------------------------------------------------------------------
-- Refresh
----------------------------------------------------------------------
--- Level band of an instance (tens, the last band being the level cap), -1 when its level is unknown.
local function bandOf(inst)
    local lo = J().LevelRange(inst)
    if not lo then return -1 end
    local cap = GetMaxPlayerLevel and GetMaxPlayerLevel() or 60
    return lo >= cap and cap or math.floor(lo / 10) * 10
end

local function bandLabel(k)
    local cap = GetMaxPlayerLevel and GetMaxPlayerLevel() or 60
    if k < 0 then return L["Level unknown"] end
    if k >= cap then return format(L["Level %d"], k) end
    return format(L["Levels %d-%d"], k, k + 9)
end

--- The instances (already sorted by level) with a header above each level band, the instance you stand in pinned on top.
function V.Group(items, here)
    local out, band = {}, nil
    for _, inst in ipairs(items) do
        if inst.id == here then
            out[#out + 1] = { header = L["You are here"] }
            out[#out + 1] = inst
            break
        end
    end
    for _, inst in ipairs(items) do
        if inst.id ~= here then
            local k = bandOf(inst)
            if k ~= band then band = k; out[#out + 1] = { header = bandLabel(k) } end
            out[#out + 1] = inst
        end
    end
    return out
end

--- `keepScroll`: leave the list where it is (a click on an instance, a refresh: nothing may jump). Without it the list goes back
--- to the top (another tab, a new search). The selected instance is only scrolled into view when `V.reveal` is set (the journal
--- opened on an instance by `Show`).
function V:RefreshList(keepScroll)
    local j = J()
    local data = j.Data()
    V.items = data and j.Build(data, V.raid, V.query, level(), j.db.hideHigh, j.db.showNoData) or {}
    V.here = currentInstanceId()
    V.flat = V.Group(V.items, V.here)
    list:SetItems(V.flat, keepScroll)
    if V.reveal and V.selected then
        V.reveal = nil
        for i, inst in ipairs(V.flat) do if inst.id == V.selected then list:ScrollTo(i) break end end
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
    local j, inst = J(), V.Scope(V.inst, V.part)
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

--- The quests under a header per status (in log, available, too high, locked, done); the Done group is folded until it is clicked.
function V.GroupQuests(items)
    local by, out = {}, {}
    for _, q in ipairs(items) do by[q.status] = by[q.status] or {}; table.insert(by[q.status], q) end
    for _, key in ipairs({ "log", "avail", "high", "locked", "done" }) do
        local g = by[key]
        if g then
            out[#out + 1] = { header = format("%s (%d)", STATUS[key][1], #g), key = key }
            if key ~= "done" or V.doneOpen then for _, q in ipairs(g) do out[#out + 1] = q end end
        end
    end
    return out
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
    note:SetText("")
    note:ClearAllPoints()
    note:SetPoint("TOPLEFT", tab == "loot" and lhead or filters, "BOTTOMLEFT", 4, -18)
    note:SetPoint("RIGHT", note:GetParent(), "RIGHT", 0, 0)
    if not inst then
        bossList:SetItems({}); questList:SetItems({}); lootList:SetItems({})
        local _, why = j.Data()
        note:SetText(j.enabled and (why or "") or L["The journal module is off: turn it on in the settings."])
        return
    end
    if tab == "bosses" then bossList:SetItems(V.Bosses(inst, V.part), true); return end
    if tab == "loot" then V:RefreshLoot(); return end
    local state = j.QuestieState()
    if state == "none" then
        note:SetText(L["Install Questie to see the quests."]); questList:SetItems({}); return
    elseif state == "loading" then
        note:SetText(L["Questie is still loading its quest data."]); questList:SetItems({}); return
    end
    local items = j.FilteredQuests(inst.id, level(), j.cdb.hideDone, j.cdb.myLevel, V.part) or {}
    questList:SetItems(V.GroupQuests(items), true)
    if j.scanning then note:SetText(L["Searching for more quests..."])
    elseif #items == 0 then note:SetText(L["No quest to show for this instance."]) end
end

--- A click on a boss (card or banner portrait): its loot.
function V.OpenBossLoot(boss)
    V.bossFilter, V.slot, V.type = boss, nil, nil
    V.tab = "loot"; rtabs:SetActive("loot"); V:RefreshRight()
end

--- Banner of the selected instance: progress figures (bosses killed, quests done, upgrades among the loot) and one round
--- portrait per boss, dimmed once killed.
function V:RefreshBanner()
    local j, inst = J(), V.inst
    if not banner then return end
    local parts = {}
    if inst then
        local killed, known = 0, false
        local bosses = V.Bosses(inst, V.part)
        for _, b in ipairs(bosses) do
            local k = j.Killed(V.lockouts or {}, inst, b)
            if k ~= nil then known = true end
            if k then killed = killed + 1 end
        end
        if known then parts[#parts + 1] = Theme.Hex("goldBright") .. format(L["Bosses %d/%d"], killed, #bosses) .. "|r" end
        local done, total = j.Progress(inst.id, level(), V.part)
        if total and total > 0 then parts[#parts + 1] = Theme.Hex("goldBright") .. format(L["Quests %d/%d"], done, total) .. "|r" end
        local G = CW.Modules.Get("Gear")
        if G and G.enabled then
            local n = 0
            for _, b in ipairs(bosses) do for _, r in ipairs(b.loot or {}) do if upgrade(r[1]) then n = n + 1 end end end
            parts[#parts + 1] = Theme.Hex(n > 0 and "done" or "muted") .. format(L["Upgrades %d"], n) .. "|r"
        end
    end
    banner.stats:SetText(table.concat(parts, "     "))
    local pic = inst and CW.Legacy.BANNERS[inst.id]
    if pic then banner.art:SetTexture(format("Interface\\AddOns\\TemperedWorks_Journal\\Banners\\%d", inst.id)) end
    for _, t in ipairs({ banner.art, banner.shade, banner.shadeL, banner.shadeB }) do t:SetShown(pic and true or false) end
    local shown = V.Bosses(inst, V.part)
    for i = 1, BANNER_MAX do
        local p, boss = banner.portraits[i], shown[i]
        if boss then
            if not p then
                p = CreateFrame("Button", nil, banner)
                p:SetSize(BANNER_PORTRAIT, BANNER_PORTRAIT)
                p.pf = newPortrait(p, BANNER_PORTRAIT)
                p.pf:SetAllPoints(p)
                p.pf.model:EnableMouse(false)
                p:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT", 12 + (i - 1) * (BANNER_PORTRAIT + 6), 10)
                p:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(J().Name(self.boss))
                    if self.killed then GameTooltip:AddLine(L["Killed"], 0.4, 0.8, 0.4) end
                    GameTooltip:AddLine(L["Click to show its loot."], 0.7, 0.7, 0.7); GameTooltip:Show()
                end)
                p:SetScript("OnLeave", function() GameTooltip:Hide() end)
                p:SetScript("OnClick", function(self) V.OpenBossLoot(self.boss) end)
                banner.portraits[i] = p
            end
            p.boss = boss
            p.killed = j.Killed(V.lockouts or {}, inst, boss) == true
            setCreature(p.pf, boss.npc)
            p:SetAlpha(p.killed and 0.4 or 1)
            p:Show()
        elseif p then
            p:Hide()
        end
    end
    local extra = #shown - BANNER_MAX
    banner.more:SetText(extra > 0 and ("+" .. extra) or "")
end

--- Item names arrived: redraw the loot rows.
function V:RefreshItems()
    if not lootList then return end
    if V.tab == "loot" then lootList:Refresh() elseif V.tab == "bosses" then bossList:Refresh() end
    list:Refresh() -- an estimated level may have become known
    V:RefreshBanner()
end

--- Show the instance `id` on the right (and put its tab and list in front).
function V:Select(id, partKey)
    local j = J()
    local data = j.Data()
    if not (data and tabs) then return end
    V.part = V.ResolvePart(V.selected, V.part, id, partKey)
    V.selected, V.inst = id, nil
    V.bossFilter, V.slot, V.type = nil, nil, nil
    for _, inst in ipairs(data.instances) do if inst.id == id then V.inst = inst break end end
    if V.inst then V.page = V.inst.raid and "raid" or "dungeon"; V:ApplyPage() end
    if RequestRaidInfo then RequestRaidInfo() end -- answer arrives with UPDATE_INSTANCE_INFO
    if V.inst and not V.IsMulti(V.inst) then V.part = nil end
    if j.QuestieState() == "ready" then j.ScanQuests(function() V:Refresh() end) end
    V:RefreshTitle()
    V:Refresh()
    if bossList then bossList:SetItems(V.Bosses(V.inst, V.part)) end -- a new instance starts at the top
end

--- Title and sub-title of the banner (level and boss count follow the part in front), then the part selector.
function V:RefreshTitle()
    local j, inst, part = J(), V.inst, V.part
    if not bossTitle then return end
    local lvl = inst and levelText(inst, part) or ""
    bossTitle:SetText(inst and j.Name(inst) or "")
    bossSub:SetText(inst and ((lvl ~= "" and (L["Level"] .. " " .. lvl .. "  -  ") or "")
        .. format(L["%d bosses"], #V.Bosses(inst, part))
        .. (inst.open and not j.Opened(inst) and ("  -  " .. j.OpenText(inst)) or "")) or "")
    V:RefreshPartBar()
end

--- A click on a pill of the part selector (key nil = all parts).
function V:SetPart(key)
    if V.part == key then return end
    V.part = key
    V.bossFilter, V.slot, V.type = nil, nil, nil
    V:RefreshTitle()
    V:RefreshRight()
    V:RefreshBanner()
    if bossList then bossList:SetItems(V.Bosses(V.inst, V.part)) end
end

--- Part selector under the banner (multi-part instances only); the tab bar and what hangs under it move down by its height.
function V:RefreshPartBar()
    if not partBar then return end
    local choices = V.PartChoices(V.inst)
    partBar:SetShown(choices ~= nil)
    holder:ClearAllPoints()
    holder:SetPoint("TOPLEFT", 0, -(BANNER_H + 8 + (choices and PART_H or 0)))
    holder:SetPoint("TOPRIGHT", 0, -(BANNER_H + 8 + (choices and PART_H or 0)))
    if not choices then return end
    local x = 0
    for i, c in ipairs(choices) do
        local b = partBar.pills[i]
        if not b then
            b = Theme.CreateButton(partBar, 80, 20, "")
            partBar.pills[i] = b
            b:SetScript("OnClick", function(self) V:SetPart(self.key) end)
            b:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold"); self.text:SetTextColor(Theme.Color("goldBright")) end)
            b:SetScript("OnLeave", function(self) V:SkinPill(self) end)
        end
        b.key = c.key
        b.text:SetText(c.label)
        local w = math.max(60, math.min(190, (b.text:GetStringWidth() or 40) + 22))
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("LEFT", partBar, "LEFT", x, 0)
        x = x + w + 6
        V:SkinPill(b)
        b:Show()
    end
    for i = #choices + 1, #partBar.pills do partBar.pills[i]:Hide() end
end

--- Pill look: gold edge and text for the part in front.
function V:SkinPill(b)
    local on = b.key == V.part
    Theme.SetBorderColor(b, on and "gold" or "border")
    b.text:SetTextColor(Theme.Color(on and "goldBright" or "text"))
end

local function build()
    local j = J()
    local right
    local top = CreateFrame("Frame", nil, f) -- the page tabs span the whole window
    top:SetPoint("TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", 0, 0)
    top:SetHeight(28)
    tabs = Theme.CreateSubTabs(top, { { id = "home", label = L["Home"] }, { id = "dungeon", label = L["Dungeons"] }, { id = "raid", label = L["Raids"] },
        { id = "guides", label = L["Guides"] } }, function(id) V:SetPage(id) end)
    local below = tabs.height + 10
    local left = CreateFrame("Frame", nil, f)
    left:SetPoint("TOPLEFT", 0, -below)
    left:SetPoint("BOTTOMLEFT", 0, 0)
    left:SetWidth(LEFT_W)
    leftF = left
    search = Theme.CreateEditBox(left, LEFT_W, 24)
    search:SetPoint("TOPLEFT", 0, 0)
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

    right = CreateFrame("Frame", nil, f)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 14, 0)
    right:SetPoint("BOTTOMRIGHT", 0, 0)
    rightF = right
    banner = CreateFrame("Frame", nil, right, "BackdropTemplate")
    banner:SetPoint("TOPLEFT", 0, 0)
    banner:SetPoint("TOPRIGHT", 0, 0)
    banner:SetHeight(BANNER_H)
    Theme.Surface(banner, "bgRow", "border")
    banner.art = banner:CreateTexture(nil, "BACKGROUND", nil, 2) -- the dungeon's picture, a band of it
    banner.art:SetPoint("TOPLEFT", 1, -1)
    banner.art:SetPoint("BOTTOMRIGHT", -1, 1)
    -- gradients melt the picture into the window: a light veil, dark on the left under the title, dark at the bottom under the portraits
    local dark, clear = CreateColor(0.07, 0.065, 0.06, 0.92), CreateColor(0.07, 0.065, 0.06, 0)
    banner.shade = banner:CreateTexture(nil, "BACKGROUND", nil, 3)
    banner.shade:SetAllPoints(banner.art)
    banner.shade:SetTexture(Theme.WHITE)
    banner.shade:SetVertexColor(0, 0, 0, 0.18)
    banner.shadeL = banner:CreateTexture(nil, "BACKGROUND", nil, 4)
    banner.shadeL:SetTexture(Theme.WHITE)
    banner.shadeL:SetPoint("TOPLEFT", banner.art, "TOPLEFT", 0, 0)
    banner.shadeL:SetPoint("BOTTOMLEFT", banner.art, "BOTTOMLEFT", 0, 0)
    banner.shadeL:SetGradient("HORIZONTAL", dark, clear)
    banner.shadeB = banner:CreateTexture(nil, "BACKGROUND", nil, 5)
    banner.shadeB:SetTexture(Theme.WHITE)
    banner.shadeB:SetPoint("BOTTOMLEFT", banner.art, "BOTTOMLEFT", 0, 0)
    banner.shadeB:SetPoint("BOTTOMRIGHT", banner.art, "BOTTOMRIGHT", 0, 0)
    banner.shadeB:SetHeight(64)
    banner.shadeB:SetGradient("VERTICAL", dark, clear)
    banner.art:Hide(); banner.shade:Hide(); banner.shadeL:Hide(); banner.shadeB:Hide()
    banner:SetScript("OnSizeChanged", function(self, w, h)
        if w and h and w > 0 then
            local frac = math.min(1, h * 4 / w) -- the picture is 4:1: show the middle band that fits
            self.art:SetTexCoord(0, 1, (1 - frac) / 2, (1 + frac) / 2)
            self.shadeL:SetWidth(w * 0.7)
        end
    end)
    bossTitle = Theme.CreateTitle(banner, 17, "goldBright")
    bossTitle:SetPoint("TOPLEFT", 12, -10)
    bossTitle:SetPoint("RIGHT", banner, "RIGHT", -12, 0)
    bossTitle:SetJustifyH("LEFT")
    bossTitle:SetWordWrap(false)
    bossSub = Theme.CreateFontString(banner, 12, "muted")
    bossSub:SetPoint("TOPLEFT", bossTitle, "BOTTOMLEFT", 0, -4)
    -- top right of the banner: go to the entrance (Shortest Path Forever / TomTom) and start the quest guide
    banner.guide = Theme.CreateButton(banner, 90, 22, L["Guide"])
    banner.guide:SetPoint("TOPRIGHT", -10, -8)
    banner.guide:SetScript("OnClick", function() local g = CW.Modules.Get("DungeonGuide"); if V.inst and g then g:Open(V.inst, V.part) end end)
    banner.guide:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); GameTooltip:SetText(L["Guide"])
        GameTooltip:AddLine(L["Step-by-step order for this instance's quests, prerequisites included."], 0.7, 0.7, 0.7, true); GameTooltip:Show()
    end)
    banner.guide:HookScript("OnLeave", function() GameTooltip:Hide() end)
    banner.go = Theme.CreateButton(banner, 170, 22, L["Go to the dungeon"])
    banner.go:SetPoint("RIGHT", banner.guide, "LEFT", -6, 0)
    banner.go:SetScript("OnClick", function() if V.inst then J().GoToDungeon(V.inst, V.part) end end)
    banner.go:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); GameTooltip:SetText(L["Go to the dungeon"])
        GameTooltip:AddLine(L["Sets a waypoint to the entrance (Shortest Path Forever, TomTom or the map pin)."], 0.7, 0.7, 0.7, true); GameTooltip:Show()
    end)
    banner.go:HookScript("OnLeave", function() GameTooltip:Hide() end)
    banner.stats = Theme.CreateFontString(banner, 12, "text") -- bosses killed, quests done, upgrades
    banner.stats:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -12, 12)
    banner.stats:SetJustifyH("RIGHT")
    banner.portraits = {}
    banner.more = Theme.CreateFontString(banner, 12, "muted") -- bosses that did not fit
    banner.more:SetPoint("BOTTOMLEFT", banner, "BOTTOMLEFT", 12 + BANNER_MAX * (BANNER_PORTRAIT + 6), 20)
    partBar = CreateFrame("Frame", nil, right) -- part selector (multi-part instances)
    partBar:SetPoint("TOPLEFT", 0, -(BANNER_H + 8))
    partBar:SetPoint("TOPRIGHT", 0, -(BANNER_H + 8))
    partBar:SetHeight(PART_H - 6)
    partBar.pills = {}
    partBar:Hide()
    holder = CreateFrame("Frame", nil, right) -- the tab bar fills its parent's width
    holder:SetPoint("TOPLEFT", 0, -(BANNER_H + 8))
    holder:SetPoint("TOPRIGHT", 0, -(BANNER_H + 8))
    holder:SetHeight(28)
    rtabs = Theme.CreateSubTabs(holder, { { id = "bosses", label = L["Bosses"] }, { id = "loot", label = L["Loot"] }, { id = "quests", label = L["Quests"] } }, function(id)
        V.tab = id; rtabs:SetActive(id); V:RefreshRight()
    end)
    rtabs:SetActive("bosses")

    filters = CreateFrame("Frame", nil, right)
    filters:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -10)
    filters:SetPoint("TOPRIGHT", holder, "BOTTOMRIGHT", 0, -10)
    filters:SetHeight(FILTER_H)
    -- the checkbox label sits to the left of its box: right-aligned pair
    local myLevel = Theme.CreateCheckbox(filters, L["Only for my level"], function(on) j.cdb.myLevel = on; V:RefreshRight() end)
    myLevel:SetPoint("RIGHT", 0, 0)
    myLevel:SetChecked(j.cdb.myLevel)
    local hideDone = Theme.CreateCheckbox(filters, L["Hide completed quests"], function(on) j.cdb.hideDone = on; V:RefreshRight() end)
    hideDone:SetPoint("RIGHT", myLevel.label, "LEFT", -22, 0)
    hideDone:SetChecked(j.cdb.hideDone)

    lfilters = CreateFrame("Frame", nil, right) -- loot tab: two cycling filters and the class checkbox
    lfilters:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -10)
    lfilters:SetPoint("TOPRIGHT", holder, "BOTTOMRIGHT", 0, -10)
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
    bossList.frame:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -10)
    bossList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    questList = CW.VirtualList.Create(right, QROW_H + 4, newQuestRow, bindQuest)
    questList.frame:SetPoint("TOPLEFT", filters, "BOTTOMLEFT", 0, -8)
    questList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    lootList = CW.VirtualList.Create(right, LROW_H + 4, newLootRow, bindLoot)
    lootList.frame:SetPoint("TOPLEFT", lhead, "BOTTOMLEFT", 0, -8)
    lootList.frame:SetPoint("BOTTOMRIGHT", 0, 0)
    V.bossList, V.questList, V.lootList, V.list = bossList, questList, lootList, list -- for the tests
    note = Theme.CreateFontString(right, 12, "muted")
    note:SetPoint("TOPLEFT", filters, "BOTTOMLEFT", 4, -18)
    note:SetPoint("RIGHT", right, "RIGHT", 0, 0)
    note:SetJustifyH("LEFT")

    local ev = CreateFrame("Frame", nil, f) -- the lockouts arrive after RequestRaidInfo
    ev:RegisterEvent("UPDATE_INSTANCE_INFO")
    ev:SetScript("OnEvent", function()
        if f:IsShown() and V.inst then V.lockouts = J().Lockouts(); bossList:Refresh() end
    end)
    pageHome = CW.JournalPages.CreateHome(f, function(id, part) V:Select(id, part) end)
    pageGuides = CW.JournalPages.CreateGuides(f)
    for _, page in ipairs({ pageHome, pageGuides }) do
        page.frame:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -below)
        page.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    end
    V:ApplyPage()
end

--- Show the page `V.page`: Home and Guides fill the window, the two instance pages use the list and the right pane.
function V:ApplyPage()
    local id = V.page
    local inst = id == "dungeon" or id == "raid"
    if inst then V.raid = id == "raid" end
    tabs:SetActive(id)
    leftF:SetShown(inst); rightF:SetShown(inst)
    pageHome.frame:SetShown(id == "home"); pageGuides.frame:SetShown(id == "guides")
end

--- Redraw the Home or Guides page when it is the one shown.
function V:RefreshPage()
    if V.page == "home" then pageHome:Refresh() elseif V.page == "guides" then pageGuides:Refresh() end
end

function V:SetPage(id)
    V.page = id
    V:ApplyPage()
    if id == "home" or id == "guides" then
        if id == "guides" then pageGuides:Refresh(true) else pageHome:Refresh() end
    else
        V:RefreshList()
    end
end

--- The view of the Advisor's Journal tab (frame created once, content built on first Refresh).
function V:Create(parent, pad, anchorTop)
    f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, anchorTop)
    f:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -pad, pad)
    self.frame = f
end

--- Open the Advisor on the Journal tab (on the instance `instanceId` when given).
--- `partKey`: the part of a multi-part instance to open on; when the player stands in `instanceId` and none is given, the part he is in.
function V:Show(instanceId, partKey)
    CW.MainFrame:OpenJournal()
    if instanceId then
        if partKey == nil and instanceId == currentInstanceId() and J().CurrentPart then
            local cur, inst = J().CurrentPart()
            if inst and inst.id == instanceId then partKey = cur end
        end
        V.reveal = true; V:Select(instanceId, partKey)
    end
end

function V:Refresh()
    if not f then return end
    if not tabs then build() end
    V.lockouts = J().Lockouts()
    V.up, V.worn = {}, nil -- what you wear may have changed
    V:RefreshList(true)
    V:RefreshRight()
    V:RefreshBanner()
    if not V.selected and V.items and V.items[1] then -- never open on an empty right pane
        local page = V.page
        V:Select(V.items[1].id)
        V.page = page
        V:ApplyPage()
    end
    if V.page == "home" or V.page == "guides" then V:RefreshPage() end
    V:ScheduleOpening()
end

--- A raid that is not open yet: redraw when it opens so its "Opens on" mark goes away without reopening the window.
function V:ScheduleOpening()
    local j, soon = J(), nil
    for _, inst in ipairs(j.data and j.data.instances or {}) do
        if inst.open and not j.Opened(inst) then soon = math.min(soon or inst.open, inst.open) end
    end
    local wait = soon and math.max(soon - (GetServerTime and GetServerTime() or time()), 0) + 1
    if not soon or V.timerFor == soon .. ":" .. math.min(wait, 3600) then return end
    V.timerFor = soon .. ":" .. math.min(wait, 3600) -- a long wait is cut in hours: the next draw arms the rest
    C_Timer.After(math.min(wait, 3600), function()
        if f and f:IsShown() then V:Refresh() end
    end)
end

function V:Hide() if f then f:Hide() end; CW.MainFrame:HideAdvisor() end
function V:IsShown() return f and f:IsShown() or false end
