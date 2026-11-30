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
    slider:SetObeyStepOnDrag(true)
    slider:SetValueStep(1)
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(Theme.WHITE)
    track:SetVertexColor(Theme.Color("border"))
    slider:SetThumbTexture(Theme.WHITE)
    local thumb = slider:GetThumbTexture()
    thumb:SetSize(8, 28)
    thumb:SetVertexColor(Theme.Color("gold"))

    local function visibleCount() return math_max(1, math_floor(f:GetHeight() / rowH)) end

    function list:Refresh()
        local n = visibleCount()
        local maxOff = math_max(0, #self.items - n)
        self.offset = math_min(math_max(self.offset, 0), maxOff)
        self.updating = true
        slider:SetMinMaxValues(0, maxOff)
        slider:SetValue(self.offset)
        self.updating = false
        slider:SetShown(maxOff > 0)
        for i = 1, n do
            local r = self.rows[i]
            if not r then
                r = createRow(f)
                self.rows[i] = r
                r:SetPoint("TOPLEFT", 0, -(i - 1) * rowH)
                r:SetPoint("TOPRIGHT", -12, -(i - 1) * rowH)
                r:SetHeight(rowH)
            end
            local item = self.items[self.offset + i]
            r.item, r.index = item, self.offset + i
            if item then bindRow(r, item, self.offset + i); r:Show() else r:Hide() end
        end
        for i = n + 1, #self.rows do self.rows[i]:Hide() end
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
        list.offset = math_floor(v + 0.5)
        list:Refresh()
    end)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta)
        list.offset = list.offset - delta * 3
        list:Refresh()
    end)
    f:SetScript("OnSizeChanged", function() list:Refresh() end)
    return list
end
