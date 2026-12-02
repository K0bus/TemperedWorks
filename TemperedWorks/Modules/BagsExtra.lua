local ADDON_NAME, CW = ...
local L = CW.L

-- "Extra button": items that start a quest, and quest items with a "Use:" effect, get a big button of their own (movable with /tw hud), shown only while
-- they can be used: the target is in range of the item, or (no range rule) the game says the item is usable here.
-- A quest item is shown only inside its quest's area (the blue zone of the minimap, with the quest tracker's margin) when the client
-- can tell (Bags option "extraArea"); otherwise only in the quest's zone.
-- shortcut: other zone-bound items rely on IsUsableItem; upgrade if the client reports them usable in the wrong zone.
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
        if q then return q.title, q.isHeader, q.questID end
        return
    end
    if GetQuestLogTitle then local title, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(i); return title, isHeader, questID end
end

--- The quest log's special-item entry for this item: its zone heading, its range answer (1 in, 0 out, nil none) and its quest id.
--- Returns nil when the log does not list the item.
local function questEntry(id)
    local info = (C_QuestLog and C_QuestLog.GetQuestLogSpecialItemInfo) or GetQuestLogSpecialItemInfo
    local inRange = (C_QuestLog and C_QuestLog.IsQuestLogSpecialItemInRange) or IsQuestLogSpecialItemInRange
    local n = (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetNumQuestLogEntries()) or (GetNumQuestLogEntries and GetNumQuestLogEntries())
    if not (info and n and type(n) == "number") then return end
    local zone
    for i = 1, n do
        local title, isHeader, questID = logEntry(i)
        if isHeader then zone = title
        else
            local link = info(i)
            if type(link) == "string" and tonumber(link:match("item:(%d+)")) == id then
                return zone, inRange and inRange(i) or nil, questID
            end
        end
    end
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

--- Shown when the item has a use effect and either the target is in its range or the game says it is usable here.
--- Returns shown, and the raw answers (for /tw bags extra).
function Bags.ExtraCheck(e)
    local name = spellOf(e.itemID)
    local range = hasRange(e.itemID)
    local inr = (C_Item and C_Item.IsItemInRange or IsItemInRange)(e.itemID, "target")
    local iu, su = itemUsable(e.itemID), spellUsable(e.itemID)
    local zone, qr, qid = questEntry(e.itemID)
    local area
    if zone ~= nil then area = inQuestArea(qid) end -- (not `and ... or nil`: that would turn false into nil)
    local ok
    if range and inr then ok = true -- a target in range of the item: always
    elseif area ~= nil then ok = area and iu and su and qr ~= 0 -- a quest item: only inside its quest's area (the blue zone, with a margin)
    elseif zone ~= nil then ok = inZone(zone) and iu and su and qr ~= 0 -- no area data: the quest's zone
    else ok = iu and su end
    return (name ~= nil and ok) and true or false, string.format("spell=%s hasRange=%s inRange=%s itemUsable=%s spellUsable=%s questZone=%s questRange=%s questArea=%s here=%s",
        tostring(name), tostring(range), tostring(inr), tostring(iu), tostring(su), tostring(zone), tostring(qr), tostring(area), tostring(GetRealZoneText and GetRealZoneText()))
end

local function usableNow(e) return (Bags.ExtraCheck(e)) end

--- Items that start a quest (always) then quest items with a use effect that can be used now; first MAXB of them.
function Bags.ExtraItems()
    local starters, others = {}, {}
    for _, c in ipairs(Bags.Scan(Bags.BagIDs())) do
        for _, e in ipairs(c.items) do
            if e.link and e.itemID then
                if Bags.QuestKind(e) == "starter" then starters[#starters + 1] = e
                else
                    local class = C_Item and C_Item.GetItemInfoInstant and select(6, C_Item.GetItemInfoInstant(e.itemID))
                    if class == 12 and spellOf(e.itemID) and usableNow(e) then others[#others + 1] = e end
                end
            end
        end
    end
    local out = {}
    for _, list in ipairs({ starters, others }) do
        for _, e in ipairs(list) do
            if #out >= MAXB then return out end
            out[#out + 1] = e
        end
    end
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
