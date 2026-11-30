local ADDON_NAME, CW = ...
local L = CW.L

-- Loot feed: one line per thing gained (item, gold, reputation, experience, skill-up) in a movable HUD widget.
local Theme, HUD, Loot = CW.Theme, CW.HUD, CW.Loot
local format = string.format
local M = Loot.mod

local ROW_H, MAX_ROWS = 20, 14
local F = { lines = {}, rows = {} }
Loot.Feed = F

-- Same colours as the default chat lines (ChatTypeInfo), with fallbacks.
local FALLBACK = { COMBAT_FACTION_CHANGE = { 0.0, 0.39, 0.88 }, COMBAT_XP_GAIN = { 0.58, 0.0, 0.55 }, SKILL = { 0.33, 0.33, 1.0 } }
local function tint(chatType, text)
    local c = ChatTypeInfo and ChatTypeInfo[chatType] or FALLBACK[chatType]
    return format("|cff%02x%02x%02x%s|r", (c.r or c[1]) * 255, (c.g or c[2]) * 255, (c.b or c[3]) * 255, text)
end

--- Pure: { text, right, icon, show } for an entry under the module settings `db`.
function F.Describe(e, db)
    local k = e.kind
    if k == "item" then
        if (e.quality or 1) < (db.minQuality or 0) then return nil end
        return { show = db.showItems, text = (e.link or e.name or "?") .. ((e.count or 1) > 1 and (" x" .. e.count) or ""),
            right = e.value and Loot.Money(e.value * (e.count or 1)) or nil, icon = e.icon }
    elseif k == "money" then
        return { show = db.showMoney, text = Loot.Money(e.amount), icon = Theme.IconPath("coin_gold") }
    elseif k == "rep" then
        return { show = db.showRep, text = tint("COMBAT_FACTION_CHANGE", format(L["%s reputation %+d"], e.name, e.amount)), icon = Theme.IconPath("star") }
    elseif k == "xp" then
        return { show = db.showXP, text = tint("COMBAT_XP_GAIN", format(L["+%d XP"], e.amount)), icon = Theme.IconPath("arrow") }
    elseif k == "skill" then
        return { show = db.showSkill, text = tint("SKILL", format(L["%s skill: %d"], e.name, e.rank or 0)), icon = Theme.IconPath("plus") }
    end
end

local frame
local function build()
    if frame then return frame end
    frame = HUD.Create("lootfeed", { w = 300, h = MAX_ROWS * ROW_H, point = "RIGHT", relPoint = "RIGHT", x = -40, y = 0, label = L["Loot feed"], panel = false })
    for i = 1, MAX_ROWS do
        local r = CreateFrame("Frame", nil, frame)
        r:SetSize(300, ROW_H)
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(ROW_H - 3, ROW_H - 3); r.icon:SetPoint("LEFT", 0, 0)
        r.text = Theme.CreateFontString(r, 12, "text"); r.text:SetPoint("LEFT", r.icon, "RIGHT", 5, 0)
        r.right = Theme.CreateFontString(r, 11, "sand"); r.right:SetPoint("RIGHT", 0, 0)
        r.text:SetPoint("RIGHT", r.right, "LEFT", -6, 0)
        r.text:SetWordWrap(false)
        r:Hide()
        F.rows[i] = r
    end
    return frame
end

function F.Add(e)
    if not (M.enabled and M.db.feed) then return end
    local d = F.Describe(e, M.db)
    if not (d and d.show) then return end
    d.born = GetTime()
    F.idle = false
    local lines = F.lines
    lines[#lines + 1] = d
    while #lines > math.min(M.db.feedLines or 8, MAX_ROWS) do table.remove(lines, 1) end
end
Loot.OnEntry(F.Add)

--- Draw the lines: newest first when `feedUp`, fading over the last second; sample lines while HUD editing.
function F.Refresh()
    if F.idle and not HUD.editing then return end -- nothing shown and nothing added since the last pass
    local f = build()
    local db, now = M.db, GetTime()
    local lines = F.lines
    for i = #lines, 1, -1 do
        if now - lines[i].born > (db.feedDuration or 8) then table.remove(lines, i) end
    end
    local shown = lines
    if HUD.editing and #lines == 0 then
        shown = { { text = L["Item"] .. " x2", right = Loot.Money(12345), born = now }, { text = L["+%d XP"]:format(120), born = now } }
    end
    f:SetShown(db.feed and true or false)
    for i, r in ipairs(F.rows) do
        local d = shown[i]
        if not d then
            r:Hide()
        else
            local k = #shown - i + 1 -- 1 = newest
            r:ClearAllPoints()
            if db.feedUp then r:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(k - 1) * ROW_H)
            else r:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, (k - 1) * ROW_H) end
            if d.icon then r.icon:SetTexture(d.icon); r.icon:Show() else r.icon:Hide() end
            r.text:SetText(d.text)
            r.right:SetText(d.right or "")
            local left = (db.feedDuration or 8) - (now - d.born)
            r:SetAlpha(left < 1 and math.max(left, 0) or 1)
            r:Show()
        end
    end
    F.idle = #shown == 0
end

M:Every(0.1, function() F.Refresh() end)
Loot.Hook("enable", function() F.idle = false; build() end)
Loot.Hook("option", function() F.idle = false end)
Loot.Hook("disable", function() if frame then frame:Hide() end F.lines = {} end)
