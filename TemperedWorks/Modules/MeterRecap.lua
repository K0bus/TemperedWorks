local ADDON_NAME, CW = ...
local L = CW.L

-- Combat recap: a full window with every fight the game keeps (left), one table of every metric for every player of the
-- chosen fight (top, click a column to sort), and the detail of the selected player (bottom): spells of the selected
-- column with their share, or the last hits before each death. Built from readable numbers: during a fight it keeps
-- what it showed and says it will update after.
local Theme = CW.Theme
local P = CW.Meter
local R = {}
CW.MeterRecap = R

local CreateFrame, format, floor, max, min = CreateFrame, string.format, math.floor, math.max, math.min
local f
local state = { scope = "current", sort = "damage", col = "damage", focus = nil }
local SEG_W, ROW_H, NAME_W, COL_W, DETAIL_H = 200, 20, 150, 70, 190

local function classRGB(class)
    if class == nil or P.IsSecret(class) then return nil end
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r, c.g, c.b end
end

local function shortName(n)
    if n == nil then return "?" end
    if P.IsSecret(n) or type(n) ~= "string" then return n end
    return (n:gsub("%-.*", ""))
end

local function colByKey(k)
    for _, c in ipairs(P.TABLE_COLUMNS) do if c.key == k then return c end end
    return P.TABLE_COLUMNS[1]
end

----------------------------------------------------------------------
-- Segments column
----------------------------------------------------------------------
local function segmentItems()
    local items = {
        { scope = "current", name = L["Current fight"] },
        { scope = "overall", name = L["Overall"], tip = L["since the last reset"] },
        { scope = "instance", name = L["This instance"], sub = P:InstanceState().label },
    }
    local segs = P:Segments()
    if #segs > 0 then items[#items + 1] = { header = L["Fight history"] } end
    for _, s in ipairs(segs) do items[#items + 1] = { scope = s.id, name = s.name, sub = s.duration and P.Clock(s.duration) } end
    return items
end

local function segRow(parent)
    local b = CreateFrame("Button", nil, parent)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints(); b.hl:SetTexture(Theme.WHITE)
    b.hl:SetVertexColor(Theme.Color("goldDim"))
    b.name = Theme.CreateFontString(b, 11, "text")
    b.name:SetPoint("LEFT", 8, 0); b.name:SetPoint("RIGHT", -44, 0)
    b.name:SetWordWrap(false)
    b.sub = Theme.CreateFontString(b, 10, "muted")
    b.sub:SetPoint("RIGHT", -6, 0)
    b.sub:SetJustifyH("RIGHT")
    b.sub:SetWidth(80)
    b.sub:SetWordWrap(false)
    b.name:SetPoint("RIGHT", b.sub, "LEFT", -4, 0)
    b:SetScript("OnClick", function(self)
        if not self.item or self.item.header then return end
        state.scope = self.item.scope
        R.Refresh()
    end)
    b:SetScript("OnEnter", function(self)
        if not self.item or self.item.header then return end
        self.hl:Show()
        if self.item.tip or (self.name.IsTruncated and self.name:IsTruncated()) then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.item.name, 1, 1, 1)
            if self.item.tip then GameTooltip:AddLine(self.item.tip, 0.8, 0.8, 0.8, true) end
            if self.item.sub then GameTooltip:AddLine(self.item.sub, 0.8, 0.8, 0.8) end
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self) self.hl:SetShown(self.item and self.item.scope == state.scope); GameTooltip:Hide() end)
    return b
end

local function bindSeg(b, item)
    b.item = item
    if item.header then
        b.name:SetText(item.header)
        b.name:SetTextColor(Theme.Color("goldBright"))
        b.sub:SetText(""); b.sub:SetWidth(1)
        b.hl:Hide()
        return
    end
    b.name:SetText(item.name)
    b.name:SetTextColor(Theme.Color(item.scope == state.scope and "goldBright" or "text"))
    b.sub:SetText(item.sub or "")
    -- the sub text takes only what it needs (at most 90 px): the name keeps the rest of the row
    b.sub:SetWidth(item.sub and min(90, (b.sub:GetStringWidth() or 0) + 2) or 1)
    b.hl:SetShown(item.scope == state.scope)
end

----------------------------------------------------------------------
-- Table
----------------------------------------------------------------------
local function cellText(row, col)
    local v = row.v[col.key]
    if v == nil then return "" end
    return P.Format(v, "short")
end

local function tableRow(parent)
    local b = CreateFrame("Button", nil, parent)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints(); b.hl:SetTexture(Theme.WHITE)
    b.hl:SetVertexColor(Theme.Color("goldDim"))
    b.zebra = b:CreateTexture(nil, "BACKGROUND", nil, -1)
    b.zebra:SetAllPoints(); b.zebra:SetTexture(Theme.WHITE)
    b.zebra:SetVertexColor(Theme.Color("bgRow"))
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(16, 16)
    b.icon:SetPoint("LEFT", 4, 0)
    b.name = Theme.CreateFontString(b, 11, "text")
    b.name:SetPoint("LEFT", 24, 0)
    b.name:SetWidth(NAME_W - 26)
    b.name:SetWordWrap(false)
    b.cells = {}
    for i, _ in ipairs(P.TABLE_COLUMNS) do
        local c = Theme.CreateFontString(b, 11, "text")
        c:SetPoint("LEFT", NAME_W + (i - 1) * COL_W, 0)
        c:SetWidth(COL_W - 6)
        c:SetJustifyH("RIGHT")
        c:SetWordWrap(false)
        b.cells[i] = c
    end
    b.mine = b:CreateTexture(nil, "OVERLAY")
    b.mine:SetTexture(Theme.WHITE); b.mine:SetWidth(2)
    b.mine:SetPoint("TOPLEFT"); b.mine:SetPoint("BOTTOMLEFT")
    b.mine:SetVertexColor(Theme.Color("goldBright"))
    b:SetScript("OnClick", function(self) if self.item then state.focus = self.item.key; R.RefreshTable(true); R.RefreshDetail() end end)
    b:SetScript("OnEnter", function(self) self.hl:Show() end)
    b:SetScript("OnLeave", function(self) self.hl:SetShown(self.item and self.item.key == state.focus) end)
    return b
end

local function bindRow(b, row, index)
    b.item = row
    b.zebra:SetShown(index % 2 == 0)
    b.hl:SetShown(row.key == state.focus)
    b.mine:SetShown(P.Truthy(row.me))
    b.name:SetText(shortName(row.name))
    local r, g, bl = classRGB(row.class)
    if r then b.name:SetTextColor(r, g, bl) else b.name:SetTextColor(Theme.Color("text")) end
    b.icon:SetTexCoord(0, 1, 0, 1)
    local ok = row.specIcon ~= nil and (P.IsSecret(row.specIcon) or row.specIcon ~= 0) and pcall(b.icon.SetTexture, b.icon, row.specIcon)
    b.icon:SetShown(ok and true or false)
    for i, col in ipairs(P.TABLE_COLUMNS) do
        local c = b.cells[i]
        c:SetText(cellText(row, col))
        c:SetTextColor(Theme.Color(col.key == state.col and "goldBright" or (col.key == state.sort and "sand" or "text")))
    end
end

----------------------------------------------------------------------
-- Detail
----------------------------------------------------------------------
local function detailRow(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:EnableMouse(true)
    b.bar = b:CreateTexture(nil, "BACKGROUND")
    b.bar:SetTexture(Theme.WHITE)
    b.bar:SetPoint("TOPLEFT"); b.bar:SetPoint("BOTTOMLEFT")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(16, 16)
    b.icon:SetPoint("LEFT", 4, 0)
    b.name = Theme.CreateFontString(b, 11, "text")
    b.name:SetPoint("LEFT", 24, 0)
    b.name:SetWordWrap(false)
    b.pct = Theme.CreateFontString(b, 11, "muted")
    b.pct:SetPoint("RIGHT", -6, 0); b.pct:SetWidth(44); b.pct:SetJustifyH("RIGHT")
    b.ps = Theme.CreateFontString(b, 11, "text")
    b.ps:SetPoint("RIGHT", b.pct, "LEFT", -6, 0); b.ps:SetWidth(70); b.ps:SetJustifyH("RIGHT")
    b.total = Theme.CreateFontString(b, 11, "sand")
    b.total:SetPoint("RIGHT", b.ps, "LEFT", -6, 0); b.total:SetWidth(80); b.total:SetJustifyH("RIGHT")
    b.name:SetPoint("RIGHT", b.total, "LEFT", -6, 0)
    b:SetScript("OnEnter", function(self)
        local it = self.item
        if not (it and it.details) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(it.name or "?", 1, 0.82, 0)
        local d = it.details
        -- one target or a list of targets, depending on the client (the type says a single structure)
        local list = d.unitName and { d } or d
        for i, t in ipairs(type(list) == "table" and list or {}) do
            if i > 10 then break end
            if type(t) == "table" then GameTooltip:AddDoubleLine(t.unitName or "?", P.Format(t.amount, "full"), 0.9, 0.9, 0.9, 1, 1, 1) end
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function bindDetail(b, it)
    b.item = it
    if it.icon then b.icon:SetTexture(it.icon); b.icon:Show() else b.icon:Hide() end
    b.name:SetText(it.name or "?")
    b.name:SetTextColor(Theme.Color(it.death and "remaining" or "text"))
    b.total:SetText(P.Format(it.total, "full"))
    b.ps:SetText(it.ps and P.Cat(P.Format(it.ps, "short", true), "/s") or (it.sub or ""))
    b.pct:SetText(it.pct and format("%d%%", floor(it.pct * 100 + 0.5)) or "")
    local w = (b:GetWidth() or 300) * (it.pct or 0)
    b.bar:SetWidth(max(1, w))
    local cr, cg, cb = Theme.Color(it.death and "remaining" or "gold")
    b.bar:SetVertexColor(cr, cg, cb, 0.22)
    b.bar:SetShown((it.pct or 0) > 0)
end

----------------------------------------------------------------------
-- Build
----------------------------------------------------------------------
local function headerButton(parent, col, i)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(COL_W, 22)
    b:SetPoint("LEFT", NAME_W + (i - 1) * COL_W, 0)
    b.text = Theme.CreateFontString(b, 11, "muted")
    b.text:SetPoint("RIGHT", -6, 0)
    b.text:SetWidth(COL_W - 6)
    b.text:SetJustifyH("RIGHT")
    b.text:SetWordWrap(false)
    b.text:SetText(col.head or col.label)
    b.col = col
    b:SetScript("OnClick", function(self)
        if state.sort == self.col.key and state.col == self.col.key then state.asc = not state.asc else state.asc = false end
        state.sort, state.col = self.col.key, self.col.key
        R.RefreshTable(); R.RefreshDetail()
    end)
    b:SetScript("OnEnter", function(self)
        self.text:SetTextColor(Theme.Color("goldBright"))
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(self.col.label, 1, 1, 1)
        GameTooltip:AddLine(L["Click: sort by this column and show its detail"], 0.8, 0.8, 0.8, true); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self) R.PaintHeaders(); GameTooltip:Hide() end)
    return b
end

local function build()
    f = CreateFrame("Frame", "TemperedWorksMeterRecap", UIParent, "BackdropTemplate")
    local tableW = NAME_W + #P.TABLE_COLUMNS * COL_W + 16
    f:SetSize(SEG_W + tableW + 48, 600)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if not Theme.ApplyWindow(f) then Theme.ApplyBackdrop(f, "bg", "border") end
    Theme.CloseOnEscape(f)

    f.title = Theme.CreateTitle(f, 18, "goldBright")
    f.title:SetPoint("TOPLEFT", 18, -16)
    f.title:SetText(L["Combat recap"])
    f.close = Theme.CreateIconButton(f, 22, "x", L["Close"])
    f.close:SetPoint("TOPRIGHT", -12, -12)
    f.close:SetScript("OnClick", function() f:Hide() end)
    f.reset = Theme.CreateButton(f, 120, 22, L["Reset all meters"])
    f.reset:SetPoint("RIGHT", f.close, "LEFT", -8, 0)
    f.reset:SetScript("OnClick", function() P:Reset(); P:Refresh(); state.scope = "current"; R.Refresh() end)
    f.cfg = Theme.CreateButton(f, 120, 22, L["Meter windows"])
    f.cfg:SetPoint("RIGHT", f.reset, "LEFT", -8, 0)
    -- buttons as wide as their (localized) label
    for _, b in ipairs({ f.reset, f.cfg }) do b:SetWidth(max(100, floor((b.text:GetStringWidth() or 0) + 28))) end
    f.cfg:SetScript("OnClick", function() if CW.MeterConfig then CW.MeterConfig.Open() end end)

    -- left: fights
    local seg = CreateFrame("Frame", nil, f, "BackdropTemplate")
    seg:SetPoint("TOPLEFT", 16, -48)
    seg:SetPoint("BOTTOMLEFT", 16, 16)
    seg:SetWidth(SEG_W)
    Theme.Surface(seg, "bgRow", "border")
    f.segList = CW.VirtualList.Create(seg, 24, segRow, bindSeg)
    f.segList.frame:SetPoint("TOPLEFT", 4, -4)
    f.segList.frame:SetPoint("BOTTOMRIGHT", -4, 4)

    -- summary line
    f.summary = Theme.CreateFontString(f, 12, "sand")
    f.summary:SetPoint("TOPLEFT", seg, "TOPRIGHT", 14, -4)
    f.summary:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    f.summary:SetWordWrap(false)
    f.banner = Theme.CreateFontString(f, 11, "orange")
    f.banner:SetPoint("TOPLEFT", f.summary, "BOTTOMLEFT", 0, -4)
    f.banner:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    f.banner:SetWordWrap(false)

    -- table
    local head = CreateFrame("Frame", nil, f)
    head:SetHeight(22)
    head:SetPoint("TOPLEFT", seg, "TOPRIGHT", 12, -40)
    head:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    head.name = Theme.CreateFontString(head, 11, "muted")
    head.name:SetPoint("LEFT", 24, 0)
    head.name:SetText(L["Name"])
    head.line = Theme.CreateDivider(head, "gold")
    head.line:SetPoint("BOTTOMLEFT"); head.line:SetPoint("BOTTOMRIGHT")
    head.buttons = {}
    for i, col in ipairs(P.TABLE_COLUMNS) do head.buttons[i] = headerButton(head, col, i) end
    f.head = head
    f.tableList = CW.VirtualList.Create(f, ROW_H, tableRow, bindRow)
    f.tableList.frame:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -2)
    f.tableList.frame:SetPoint("RIGHT", f, "RIGHT", -16, 0)
    f.tableList.frame:SetPoint("BOTTOM", f, "BOTTOM", 0, DETAIL_H + 30)
    f.empty = Theme.CreateFontString(f, 12, "muted")
    f.empty:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 8, -12)

    -- detail
    local det = CreateFrame("Frame", nil, f, "BackdropTemplate")
    det:SetPoint("BOTTOMLEFT", seg, "BOTTOMRIGHT", 12, 0)
    det:SetPoint("BOTTOMRIGHT", -16, 16)
    det:SetHeight(DETAIL_H)
    Theme.Surface(det, "bgRow", "border")
    det.title = Theme.CreateFontString(det, 12, "goldBright")
    det.title:SetPoint("TOPLEFT", 10, -8)
    det.title:SetPoint("TOPRIGHT", -10, -8)
    det.title:SetWordWrap(false)
    det.list = CW.VirtualList.Create(det, 20, detailRow, bindDetail)
    det.list.frame:SetPoint("TOPLEFT", 6, -28)
    det.list.frame:SetPoint("BOTTOMRIGHT", -6, 6)
    det.empty = Theme.CreateFontString(det, 11, "muted")
    det.empty:SetPoint("TOPLEFT", 10, -30)
    det.empty:SetPoint("RIGHT", -10, 0)
    f.detail = det
end

function R.PaintHeaders()
    if not f then return end
    for _, b in ipairs(f.head.buttons) do
        local k = b.col.key
        b.text:SetTextColor(Theme.Color(k == state.col and "goldBright" or (k == state.sort and "sand" or "muted")))
        b.text:SetText((b.col.head or b.col.label) .. (k == state.sort and (state.asc and " +" or " -") or ""))
    end
end

function R.RefreshTable(keep)
    if not f then return end
    local t = state.data
    if not keep then
        if t and not t.secret then P.SortRows(t.rows, state.sort, state.asc) end
    end
    f.tableList:SetItems(t and t.rows or {}, keep)
    R.PaintHeaders()
    local msg
    if t and t.err then msg = t.err elseif not t or #t.rows == 0 then msg = L["No data for this fight yet."] end
    f.empty:SetShown(msg ~= nil)
    f.empty:SetText(msg or "")
end

function R.RefreshDetail()
    if not f then return end
    local det, t = f.detail, state.data
    local row
    for _, r in ipairs(t and t.rows or {}) do if r.key == state.focus then row = r end end
    if not row and t and t.rows[1] then row = t.rows[1]; state.focus = row.key end
    local items = {}
    local col = colByKey(state.col)
    if not row then
        det.title:SetText(L["Details"])
        det.empty:SetText(L["Click a player to see the detail of the selected column."])
    elseif col.from == "deaths" then
        det.title:SetText(P.Fmt(L["%s — last hits before death"], shortName(row.name)))
        for _, ev in ipairs(P:DeathEvents(row.deathRecapID, 30)) do
            items[#items + 1] = { name = P.Cat(ev.name, ev.source and "  (" or nil, ev.source, ev.source and ")" or nil), icon = ev.icon, total = ev.amount,
                sub = P.Plain(ev.hp) and P.Cat(L["HP"], " ", P.Format(ev.hp, "short")) or "", death = true }
        end
        det.empty:SetText(L["No death recorded for this player in this fight."])
    else
        det.title:SetText(P.Fmt(L["%s — %s by spell"], shortName(row.name), col.label))
        local sp = P:Spells(state.scope, col.from, row)
        for _, s in ipairs(sp.list) do
            items[#items + 1] = { name = s.name or s.creature or ("#" .. tostring(s.spellID)), icon = s.icon, total = s.total, pct = s.pct,
                ps = (P.Plain(s.total) and t.duration and t.duration > 0) and s.total / t.duration or s.ps, details = s.details }
        end
        det.empty:SetText(sp.secret and L["Spell details come back after the fight."] or L["No spell recorded."])
    end
    det.list:SetItems(items)
    det.empty:SetShown(#items == 0)
end

function R.Refresh()
    if not f then return end
    f.segList:SetItems(segmentItems(), true)
    local combat = P:InCombat()
    if combat and state.data and state.data.scope == state.scope then
        f.banner:SetText(L["In combat: the recap updates when the fight ends."])
        return
    end
    state.data = P:BuildTable(state.scope)
    local t = state.data
    local parts = { P.ScopeLabel(state.scope) }
    if t.duration then parts[#parts + 1] = P.Clock(t.duration) end
    if t.totals.damage then parts[#parts + 1] = L["Damage"] .. " " .. P.Format(t.totals.damage) .. (t.totals.dps and (" (" .. P.Format(t.totals.dps, nil, true) .. "/s)") or "") end
    if t.totals.healing then parts[#parts + 1] = L["Healing"] .. " " .. P.Format(t.totals.healing) end
    if t.totals.deaths then parts[#parts + 1] = L["Deaths"] .. " " .. P.Format(t.totals.deaths) end
    f.summary:SetText(table.concat(parts, "   ·   "))
    local banner = ""
    if t.secret then banner = L["Numbers are hidden from addons during a fight: no sorting or percentages until it ends."]
    elseif t.stale then banner = L["Instance totals are summed after each fight."] end
    f.banner:SetText(banner)
    R.RefreshTable()
    R.RefreshDetail()
end

--- Open the recap. opts: scope, metric (column to select), focus (row key).
function R.Open(opts)
    if not P.enabled and CW.Modules.SetEnabled then CW.Modules.SetEnabled("Meter", true) end
    if not f then build() end
    opts = opts or {}
    if opts.scope ~= nil then state.scope = opts.scope end
    if opts.metric then
        local k = opts.metric
        for _, c in ipairs(P.TABLE_COLUMNS) do if c.key == k then state.sort, state.col = k, k end end
        if k == "enemy" then state.sort, state.col = "damage", "damage" end
    end
    if opts.focus then state.focus = opts.focus end
    f:Show()
    f:Raise()
    state.data = nil
    R.Refresh()
    if opts.focus and state.data then
        for i, r in ipairs(state.data.rows) do if r.key == opts.focus then f.tableList:ScrollTo(i) end end
    end
end

function R.Close() if f then f:Hide() end end
function R.IsShown() return f and f:IsShown() or false end
function R.Toggle() if R.IsShown() then R.Close() else R.Open() end end
