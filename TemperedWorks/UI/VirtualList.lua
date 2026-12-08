local ADDON_NAME, CW = ...

-- Virtualized vertical list with a thin gold scrollbar. Only the visible rows exist as frames.
--   local list = CW.VirtualList.Create(parent, rowHeight, createRow, bindRow)
--   createRow(parent) -> row frame (anchors are set by the list)
--   bindRow(row, item, index)
--   list:SetItems(items)  list:Refresh()  list:ScrollTo(index)  list.frame
local Theme = CW.Theme
local VL = {}
CW.VirtualList = VL

local CreateFrame, math_max, math_min, math_floor = CreateFrame, math.max, math.min, math.floor

function VL.Create(parent, rowH, createRow, bindRow)
    local list = { items = {}, offset = 0, rows = {} }
    local f = CreateFrame("Frame", nil, parent)
    list.frame = f

    local slider = CreateFrame("Slider", nil, f)
    slider:SetOrientation("VERTICAL")
    slider:SetPoint("TOPRIGHT", 0, 0)
    slider:SetPoint("BOTTOMRIGHT", 0, 0)
    slider:SetWidth(8)
    slider:SetValueStep(0.01)
    f:SetClipsChildren(true) -- the first row slides partly out of view while scrolling
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(Theme.WHITE)
    track:SetVertexColor(Theme.Color("border"))
    slider:SetThumbTexture(Theme.WHITE)
    local thumb = slider:GetThumbTexture()
    thumb:SetSize(8, 28)
    thumb:SetVertexColor(Theme.Color("gold"))

    list.hint = Theme.CreateScrollHint(f, 12)
    local function visibleCount() return math_max(1, math_floor(f:GetHeight() / rowH)) end
    local function visibleExact() return math_max(1, f:GetHeight() / rowH) end -- rows in view, the last one possibly cut

    function list:Refresh()
        local vis = visibleExact()
        local maxOff = math_max(0, #self.items - vis)
        self.offset = math_min(math_max(self.offset, 0), maxOff)
        local first = math_floor(self.offset)
        local shift = (self.offset - first) * rowH
        self.updating = true
        slider:SetMinMaxValues(0, maxOff)
        slider:SetValue(self.offset)
        self.updating = false
        slider:SetShown(maxOff > 0)
        local shown = math.ceil(vis) + (shift > 0 and 1 or 0) -- a cut row at the bottom stays drawn (the list clips it), and one more while a row is partly scrolled out
        for i = 1, shown do
            local r = self.rows[i]
            if not r then
                r = createRow(f)
                self.rows[i] = r
                r:SetHeight(rowH)
            end
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, shift - (i - 1) * rowH)
            r:SetPoint("TOPRIGHT", -12, shift - (i - 1) * rowH)
            local item = self.items[first + i]
            r.item, r.index = item, first + i
            if item then bindRow(r, item, first + i); r:Show() else r:Hide() end
        end
        for i = shown + 1, #self.rows do self.rows[i]:Hide() end
        self.hint:Set(self.offset < maxOff - 0.01, self.offset > 0.01) -- more out of sight below / above
    end

    function list:SetItems(items, keepScroll)
        self.items = items or {}
        if not keepScroll then self.offset = 0 end
        self:Refresh()
    end

    function list:ScrollTo(index)
        local n = visibleCount()
        if index < self.offset + 1 then self.offset = index - 1
        elseif index > self.offset + n then self.offset = index - n end
        self:Refresh()
    end

    slider:SetScript("OnValueChanged", function(_, v)
        if list.updating then return end
        list.offset = v
        list:Refresh()
    end)
    Theme.SmoothWheel(f, function() return list.offset end, function(v) list.offset = v; list:Refresh() end,
        function() return math_max(0, #list.items - visibleExact()) end, 3, 0.01)
    f:SetScript("OnSizeChanged", function() list:Refresh() end)
    return list
end
