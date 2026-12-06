local ADDON_NAME, CW = ...
local L = CW.L

-- "Extra button": the items of the quests in your log that have a "Use:" effect (the quest log's special items), and items that start a
-- quest, get a big button of their own (movable with /tw hud), shown only while they can be used: the target is in range of the item, or
-- you are inside the quest's area (the blue zone of the minimap, with the quest tracker's margin; Bags option "extraArea"), or else in
-- its zone. Finished quests, and items the log does not list, never show.
local Theme, Bags, HUD = CW.Theme, CW.Bags, CW.HUD
local M = Bags.mod
local MAXB, SIZE, GAP = 3, 48, 6
local frame, btns = nil, {}

local function spellOf(id)
    local f = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    if not f then return end
    return f(id)
end

local function hasRange(id)
    local f = (C_Item and C_Item.ItemHasRange) or ItemHasRange
    return f and f(id) and true or false
end

local function itemUsable(id)
    local f = (C_Item and C_Item.IsUsableItem) or IsUsableItem
    if not f then return true end
    local ok = f(id)
    return ok and true or false
end

local function spellUsable(id)
    local _, spellID = spellOf(id)
    local f = (C_Spell and C_Spell.IsSpellUsable) or IsUsableSpell
    if not (f and spellID) then return true end
    return f(spellID) and true or false
end

local function logEntry(i)
    if C_QuestLog and C_QuestLog.GetInfo then
        local q = C_QuestLog.GetInfo(i)
        if q then return q.title, q.isHeader, q.questID, q.isComplete end
        return
    end
    if GetQuestLogTitle then
        local title, _, _, isHeader, _, complete, _, questID = GetQuestLogTitle(i)
        return title, isHeader, questID, complete == 1
    end
end

--- Whether the quest is tracked (true / false); nil when the client cannot tell (then nothing is filtered on it).
local function watchedOf(i, qid)
    if C_QuestLog and C_QuestLog.GetQuestWatchType and qid then return C_QuestLog.GetQuestWatchType(qid) ~= nil end
    if IsQuestWatched then return IsQuestWatched(i) and true or false end
end

local function questDone(qid, logComplete)
    if logComplete then return true end
    local f = C_QuestLog and C_QuestLog.IsComplete
    return (f and qid and f(qid)) and true or false
end

--- The quest log's special items, the one source of truth for "this item belongs to a quest I am on":
--- { [itemID] = { zone = heading, range = 1 in / 0 out / nil none, id = quest id, complete, watched } }.
local function questMap()
    local info = (C_QuestLog and C_QuestLog.GetQuestLogSpecialItemInfo) or GetQuestLogSpecialItemInfo
    local inRange = (C_QuestLog and C_QuestLog.IsQuestLogSpecialItemInRange) or IsQuestLogSpecialItemInRange
    local n = (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetNumQuestLogEntries()) or (GetNumQuestLogEntries and GetNumQuestLogEntries())
    local map, zone = {}, nil
    if not (info and type(n) == "number") then return map end
    for i = 1, n do
        local title, isHeader, qid, complete = logEntry(i)
        if isHeader then zone = title
        else
            local link = info(i)
            local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
            if id and not map[id] then
                map[id] = { zone = zone, range = inRange and inRange(i) or nil, id = qid, complete = questDone(qid, complete), watched = watchedOf(i, qid) }
            end
        end
    end
    return map
end

local function inZone(zone)
    if not zone then return false end
    for _, f in ipairs({ GetRealZoneText, GetZoneText, GetSubZoneText }) do
        if f and f() == zone then return true end
    end
    return false
end

--- true / false whether you stand in the area of the quest (the blue zone) with the quest tracker's margin; nil without area data
--- or when the option is off.
local function inQuestArea(qid)
    local Q = CW.QuestTracker
    if not (M.db.extraArea and qid and Q and Q.Area) then return nil end
    local t = Q.mod and Q.mod.db
    return Q.Area.Held(qid, t and t.areaMargin, t and t.areaLinger)
end

--- The quest tracker already draws a button for tracked quests' items.
local function trackerShows()
    local Q = CW.QuestTracker
    return Q and Q.mod and Q.mod.enabled and Q.mod.db and Q.mod.db.custom and true or false
end

--- A quest-starting item is worth a button while it can be used and its quest is not already done.
local function starterOk(e)
    if M.db.extraStarter == false or not itemUsable(e.itemID) then return false end
    local q = C_Container and C_Container.GetContainerItemQuestInfo and e.bag and e.slot and C_Container.GetContainerItemQuestInfo(e.bag, e.slot)
    local done = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    return not (q and q.questID and done and done(q.questID))
end

--- Whether the item gets a button. Returns shown, the raw answers (for /tw bags extra) and a rank (1 in the quest's area or a target in
--- range, 2 usable in the quest's zone, 3 quest starter; lower comes first). `map` = questMap(), passed when checking many items.
--- Only items of a quest in the log qualify (plus starters): a leftover quest item with a use effect never shows.
function Bags.ExtraCheck(e, map)
    local q = (map or questMap())[e.itemID]
    if not q then
        if Bags.QuestKind(e) == "starter" then
            local ok = starterOk(e)
            return ok, "starter, usable and not done: " .. tostring(ok), 3
        end
        return false, "not an item of a quest in the log", 0
    end
    local name = spellOf(e.itemID)
    local range = hasRange(e.itemID)
    local inr = (C_Item and C_Item.IsItemInRange or IsItemInRange)(e.itemID, "target")
    local iu, su = itemUsable(e.itemID), spellUsable(e.itemID)
    local area = inQuestArea(q.id) -- true / false / nil
    local why = string.format("spell=%s hasRange=%s inRange=%s itemUsable=%s spellUsable=%s questZone=%s questRange=%s questArea=%s complete=%s watched=%s here=%s",
        tostring(name), tostring(range), tostring(inr), tostring(iu), tostring(su), tostring(q.zone), tostring(q.range), tostring(area),
        tostring(q.complete), tostring(q.watched), tostring(GetRealZoneText and GetRealZoneText()))
    if name == nil or q.complete then return false, why, 0 end
    if M.db.extraWatched and q.watched == false then return false, why, 0 end
    if M.db.extraSkipTracked and q.watched ~= false and trackerShows() then return false, why, 0 end
    local ok, rank
    if range and inr then ok, rank = true, 1 -- a target in range of the item
    elseif area ~= nil then ok, rank = area and iu and su and q.range ~= 0, 1 -- inside its quest's area (the blue zone, with a margin)
    else ok, rank = inZone(q.zone) and iu and su and q.range ~= 0, 2 end -- no area data: the quest's zone
    return ok and true or false, why, rank
end

--- Quest items to show: those usable now, one per item, nearest-to-the-quest first, starters last; first MAXB of them.
function Bags.ExtraItems()
    local map, seen, list = questMap(), {}, {}
    for _, c in ipairs(Bags.Scan(Bags.BagIDs())) do
        for _, e in ipairs(c.items) do
            if e.link and e.itemID and not seen[e.itemID] then
                local ok, _, rank = Bags.ExtraCheck(e, map)
                if ok then seen[e.itemID] = true; list[#list + 1] = { e = e, rank = rank, n = #list } end
            end
        end
    end
    table.sort(list, function(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.n < b.n end)
    local out = {}
    for i = 1, math.min(#list, MAXB) do out[i] = list[i].e end
    return out
end

local function build()
    if frame then return frame end
    frame = HUD.Create("bagsextra", { w = MAXB * (SIZE + GAP) - GAP, h = SIZE, point = "CENTER", x = 0, y = -150, label = L["Extra button"], panel = false })
    for i = 1, MAXB do
        local b = CreateFrame("Button", nil, frame, "SecureActionButtonTemplate,BackdropTemplate")
        b:SetSize(SIZE, SIZE)
        b:RegisterForClicks("AnyUp")
        b:SetAttribute("useOnKeyDown", false)
        b:SetAttribute("type", "item")
        Theme.ApplyBackdrop(b, "bgRow", "gold")
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetPoint("TOPLEFT", 2, -2); b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
        b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
        b.cd:SetAllPoints(b.icon)
        b.count = Theme.CreateFontString(b, 12, "white", "OVERLAY"); b.count:SetPoint("BOTTOMRIGHT", -3, 3)
        b.mark = Theme.CreateFontString(b, 26, "yellow", "OVERLAY") -- same big yellow "!" as the bag slots
        b.mark:SetFont(STANDARD_TEXT_FONT, math.floor(SIZE * 0.75), "THICKOUTLINE"); b.mark:SetPoint("TOPLEFT", 3, 0)
        b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(Theme.Color("goldDim"))
        CW.Tooltip.Bind(b, function(self)
            if not (self.entry and GameTooltip) then return false end
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetBagItem(self.entry.bag, self.entry.slot); GameTooltip:Show()
            return true
        end)
        btns[i] = b
    end
    frame:SetSize(MAXB * (SIZE + GAP) - GAP, SIZE) -- fixed: the buttons are centred on the anchor, never on a corner
    local t, driver = 0, CreateFrame("Frame") -- separate and always shown: a hidden frame gets no OnUpdate
    driver:SetScript("OnUpdate", CW.Modules.Wrap("Bags extra button", function(_, dt) t = t + dt; if t >= 2 then t = 0; if M.enabled and M.db.extraButton then Bags.RefreshExtra() end end end)) -- range changes without an event
    return frame
end

--- Rebuild the buttons. Secure attributes and sizes change out of combat only: combat just refreshes cooldowns.
function Bags.RefreshExtra()
    local f = build()
    if not (M.enabled and M.db.extraButton) then f:Hide(); return end
    if InCombatLockdown() then
        for _, b in ipairs(btns) do
            local e = b.entry
            if e and C_Container and C_Container.GetContainerItemCooldown then
                local s, d, en = C_Container.GetContainerItemCooldown(e.bag, e.slot)
                if s and d and d > 0 and en ~= 0 then b.cd:SetCooldown(s, d) else b.cd:Clear() end
            end
        end
        return
    end
    local list = Bags.ExtraItems()
    for i, b in ipairs(btns) do
        local e = list[i]
        b.entry = e
        if e then
            b:ClearAllPoints(); b:SetPoint("CENTER", f, "CENTER", (i - (#list + 1) / 2) * (SIZE + GAP), 0)
            b:SetAttribute("item", e.bag .. " " .. e.slot)
            b.icon:SetTexture(e.icon)
            b.count:SetText((e.count or 1) > 1 and tostring(e.count) or "")
            local starter = Bags.QuestKind(e) == "starter"
            b.mark:SetText(starter and "!" or "")
            Theme.SetBorderColor(b, starter and "yellow" or "gold")
            local s, d, en = 0, 0, 1
            if C_Container and C_Container.GetContainerItemCooldown then s, d, en = C_Container.GetContainerItemCooldown(e.bag, e.slot) end
            if s and d and d > 0 and en ~= 0 then b.cd:SetCooldown(s, d) else b.cd:Clear() end
            b:Show()
        else b:Hide() end
    end
    f:SetShown(#list > 0 or HUD.editing)
end

Bags.Hook("enable", function() Bags.RefreshExtra() end)
Bags.Hook("disable", function() if frame then frame:Hide() end end)
Bags.Hook("option", function() Bags.RefreshExtra() end)
Bags.Hook("refresh", function() Bags.RefreshExtra() end)
