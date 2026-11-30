local ADDON_NAME, CW = ...
local L = CW.L

-- Guide view: zones for your level, current zone marked, Questie quest counts per zone when available.
-- Click a zone to unfold it (accordion): its quests with levels and details, and a button to open the world map.
local Theme = CW.Theme
local V = {}
CW.GuideView = V

local CreateFrame, ipairs, pairs, format, max, min = CreateFrame, ipairs, pairs, string.format, math.max, math.min
local PAD, ROW_H, GAP, INDENT = 14, 50, 4, 16
local QROW_H, QROW_H3, SEC_H = 42, 58, 26 -- quest row (two lines / three lines), status section header
local f, scroll, content
V.rows, V.qrows, V.open = {}, {}, nil

local function newRow()
    local r = CreateFrame("Button", nil, content, "BackdropTemplate")
    r:SetHeight(ROW_H)
    Theme.Surface(r, "bgRow", "border")
    r.name = Theme.CreateFontString(r, 14, "text")
    r.name:SetPoint("TOPLEFT", 12, -8)
    r.levels = Theme.CreateFontString(r, 13, "goldBright")
    r.levels:SetPoint("TOPRIGHT", -12, -9)
    r.levels:SetJustifyH("RIGHT")
    r.here = Theme.CreateFontString(r, 10, "done")
    r.here:SetPoint("RIGHT", r.levels, "LEFT", -10, 0)
    r.info = Theme.CreateFontString(r, 11, "muted")
    r.info:SetPoint("BOTTOMLEFT", 12, 8)
    r.info:SetPoint("RIGHT", r, "RIGHT", -12, 0)
    r.info:SetJustifyH("LEFT")
    r.info:SetWordWrap(false)
    r:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold") end)
    r:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, (self.current or self.open) and "gold" or "border") end)
    r:SetScript("OnClick", function(self)
        V.open = V.open ~= self.area and self.area or nil -- accordion: one zone unfolded at a time
        V.focus = V.open -- the unfolded zone's header is brought to the top, a folding keeps the scroll where it is
        V:Refresh()
    end)
    return r
end

local function newQuestRow()
    local r = CreateFrame("Frame", nil, content, "BackdropTemplate")
    Theme.Surface(r, "bgRow", "border")
    r.stripe = r:CreateTexture(nil, "ARTWORK")
    r.stripe:SetWidth(3)
    r.stripe:SetPoint("TOPLEFT", 1, -1); r.stripe:SetPoint("BOTTOMLEFT", 1, 1)
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", 14, -6)
    r.name:SetPoint("RIGHT", r, "RIGHT", -80, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.level = Theme.CreateFontString(r, 13, "goldBright")
    r.level:SetPoint("TOPRIGHT", -12, -6)
    r.level:SetJustifyH("RIGHT")
    r.who = Theme.CreateFontString(r, 11, "muted") -- who gives / takes the quest
    r.who:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -4)
    r.who:SetPoint("RIGHT", r, "RIGHT", -12, 0)
    r.who:SetJustifyH("LEFT")
    r.who:SetWordWrap(false)
    r.extra = Theme.CreateFontString(r, 11, "text") -- prerequisites, level requirement, tags
    r.extra:SetPoint("TOPLEFT", r.who, "BOTTOMLEFT", 0, -3)
    r.extra:SetPoint("RIGHT", r, "RIGHT", -12, 0)
    r.extra:SetJustifyH("LEFT")
    r.extra:SetWordWrap(false)
    return r
end

local STATUS = { -- label, colour key
    avail = { L["Available"], "done" }, log = { L["In log"], "text" }, ["next"] = { L["Next"], "goldBright" }, soon = { L["Upcoming"], "remaining" },
}

local function countsText(c)
    local parts = {}
    local function add(n, key, label) if n > 0 then parts[#parts + 1] = Theme.Hex(key) .. format(label, n) .. "|r" end end
    add(c.avail, "done", L["%d available"])
    add(c["next"], "goldBright", L["%d next"])
    add(c.soon, "remaining", L["%d upcoming"])
    add(c.log, "text", L["%d in log"])
    add(c.done, "muted", L["%d done"])
    return #parts > 0 and table.concat(parts, "   ") or Theme.Hex("muted") .. L["No quests found"]
end

local ARROW = " > "
local function whoText(q)
    local parts = {}
    if q.starter then parts[#parts + 1] = Theme.Hex("muted") .. L["Start"] .. "|r " .. q.starter end
    if q.finisher and q.finisher ~= q.starter then parts[#parts + 1] = Theme.Hex("muted") .. L["End"] .. "|r " .. q.finisher end
    return table.concat(parts, Theme.Hex("muted") .. ARROW .. "|r")
end

local function extraText(q, level)
    local parts = {}
    if q.preq then
        local n = #q.preq
        parts[#parts + 1] = Theme.Hex("goldBright") .. L["After"] .. "|r " .. table.concat(q.preq, ", ", 1, math.min(n, 3)) .. (n > 3 and "..." or "")
    end
    if q.req > level then parts[#parts + 1] = Theme.Hex("remaining") .. format(L["Requires level %d"], q.req) .. "|r" end
    if q.group then parts[#parts + 1] = Theme.Hex("goldBright") .. L["Group"] .. "|r" end
    if q.dungeon then parts[#parts + 1] = Theme.Hex("goldBright") .. L["Dungeon"] .. "|r" end
    return table.concat(parts, "     ")
end

function V:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    self.head = Theme.CreateFontString(f, 13, "text")
    self.head:SetPoint("TOPLEFT", PAD, -12)
    self.note = Theme.CreateFontString(f, 11, "muted")
    self.note:SetPoint("TOPLEFT", self.head, "BOTTOMLEFT", 0, -4)

    scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", 0, -56)
    scroll:SetPoint("BOTTOMRIGHT", 0, 0)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function() V:Layout() end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        self:SetVerticalScroll(math.min(max(0, content:GetHeight() - self:GetHeight()), max(0, self:GetVerticalScroll() - delta * 60)))
    end)

    -- the unfolded zone's panel: a tinted backdrop behind everything, the map button, one header per status, the quests
    self.panelBg = CreateFrame("Frame", nil, content, "BackdropTemplate")
    Theme.Surface(self.panelBg, "bg", "border")
    self.panelBg:Hide()
    self.sec = {}
    for status, st in pairs(STATUS) do
        local fs, line = Theme.CreateSectionLabel(content, st[1])
        fs:Hide(); line:Hide()
        self.sec[status] = { fs = fs, line = line, label = st[1] }
    end
    self.mapBtn = Theme.CreateButton(content, 150, 24, L["Open map"])
    self.mapBtn:SetScript("OnClick", function(b) if b.map and OpenWorldMap then pcall(OpenWorldMap, b.map) end end)
    self.mapBtn:Hide()
    self.panelNote = Theme.CreateFontString(content, 11, "muted")
    self.panelNote:Hide()
    return f
end

function V:Layout()
    if not content then return end
    content:SetWidth(max(300, scroll:GetWidth()))
    local y = 0
    local lvl = content:GetFrameLevel()
    local function place(fr, indent, h)
        fr:ClearAllPoints()
        fr:SetPoint("TOPLEFT", PAD + indent, -y)
        fr:SetPoint("TOPRIGHT", -PAD - (indent > 0 and 8 or 0), -y)
        fr:SetHeight(h)
        y = y + h + GAP
    end
    self.mapBtn:Hide(); self.panelNote:Hide(); self.panelBg:Hide()
    for _, s_ in pairs(self.sec) do s_.fs:Hide(); s_.line:Hide() end
    for _, r in ipairs(self.qrows) do r:Hide() end
    local focusY
    for _, r in ipairs(self.shown or {}) do
        if r.area == self.open then focusY = y end
        place(r, 0, ROW_H)
        if r.area == self.open then
            local top = y
            self.mapBtn.map = r.map
            self.mapBtn:ClearAllPoints()
            self.mapBtn:SetPoint("TOPLEFT", PAD + INDENT, -(y + 6))
            self.mapBtn:SetFrameLevel(lvl + 3)
            self.mapBtn:Show()
            self.panelNote:ClearAllPoints()
            self.panelNote:SetPoint("LEFT", self.mapBtn, "RIGHT", 12, 0)
            self.panelNote:SetText(self.panelText or "")
            self.panelNote:Show()
            y = y + 6 + 24 + 10
            local last
            for i, q in ipairs(self.openList or {}) do
                if q.status ~= last then -- a header per status: available / in log / next / upcoming
                    last = q.status
                    local sec = self.sec[q.status]
                    local n = 0
                    for _, o in ipairs(self.openList) do if o.status == q.status then n = n + 1 end end
                    sec.fs:SetText(Theme.Hex(STATUS[q.status][2]) .. CW.Upper(sec.label) .. "|r  " .. Theme.Hex("muted") .. n .. "|r")
                    sec.fs:ClearAllPoints()
                    sec.fs:SetPoint("TOPLEFT", PAD + INDENT + 6, -(y + 6))
                    sec.fs:Show(); sec.line:Show()
                    y = y + SEC_H
                end
                local qr = self.qrows[i] or newQuestRow()
                self.qrows[i] = qr
                local extra = extraText(q, self.level or 1)
                qr.stripe:SetColorTexture(Theme.Color(STATUS[q.status][2]))
                qr.name:SetText(q.name)
                qr.level:SetText(format(L["Lv %d"], q.level))
                local col = GetQuestDifficultyColor and GetQuestDifficultyColor(q.level)
                if col then qr.level:SetTextColor(col.r, col.g, col.b) end
                qr.who:SetText(whoText(q))
                qr.extra:SetText(extra)
                qr:SetFrameLevel(lvl + 3)
                qr:SetAlpha(q.status == "soon" and 0.75 or 1)
                place(qr, INDENT + 8, extra ~= "" and QROW_H3 or QROW_H)
                qr:Show()
            end
            y = y + 6
            self.panelBg:ClearAllPoints()
            self.panelBg:SetPoint("TOPLEFT", PAD + INDENT - 4, -(top - GAP))
            self.panelBg:SetPoint("TOPRIGHT", -PAD, -(top - GAP))
            self.panelBg:SetHeight(max(1, y - top + GAP - GAP))
            self.panelBg:SetFrameLevel(lvl + 1)
            self.panelBg:Show()
            y = y + GAP
        end
    end
    content:SetHeight(max(1, y + PAD))
    if self.focus and focusY then -- bring the unfolded zone's header to the top
        scroll:SetVerticalScroll(min(focusY, max(0, y + PAD - scroll:GetHeight())))
    end
    self.focus = nil
end

function V:Show() CW.MainFrame:SetTitle(L["Leveling guide"]); scroll:SetVerticalScroll(0); self:Refresh() end

function V:Refresh()
    local G = CW.Modules.Get("Guide")
    if not (G and G.enabled and f) then return end
    local level = UnitLevel("player") or 1
    local faction = UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "H" or "A"
    local list, here = G.Build(level, faction), G.CurrentMap()
    local state = G.QuestieState()
    local questie = state == "ready"
    self.level = level
    self.head:SetText(format(L["Level %d"], level))
    self.note:SetText(({ ready = "", loading = L["Questie is still building its zone data: reopen the guide in a moment."] })[state]
        or L["Install Questie to see the available and upcoming quests of each zone."])
    self.openList, self.panelText = nil, ""
    for i, e in ipairs(list) do
        local r = V.rows[i] or newRow()
        V.rows[i] = r
        local zone = e.zone
        r.map, r.area, r.current = zone.map, zone.area, zone.map == here
        r.name:SetText((zone.area == self.open and Theme.Hex("goldBright") .. "- " or "+ ") .. G.Name(zone))
        r.levels:SetText(e.min and format("%d - %d", e.min, e.max) or "?")
        r.here:SetText(r.current and L["You are here"] or "")
        local c = questie and G.Counts(zone.area, level, G.db.ahead)
        r.info:SetText(c and countsText(c) or "")
        if zone.area == self.open and questie then
            self.openList = G.Quests(zone.area, level, G.db.ahead)
            if self.openList and #self.openList == 0 then self.panelText = L["No quest to do here for now."] end
        end
        r:SetAlpha(e.state == "past" and 0.55 or 1)
        r.open = zone.area == self.open
        Theme.SetBorderColor(r, (r.current or r.open) and "gold" or "border")
        r:Show()
    end
    for i = #list + 1, #V.rows do V.rows[i]:Hide() end
    local shown = {}
    for i = 1, #list do shown[i] = V.rows[i] end
    self.shown = shown
    if self.open and not self.openList and not questie then self.panelText = L["Install Questie to see the quest list."] end
    self:Layout()
end
