local ADDON_NAME, CW = ...
local L = CW.L

-- Overlay to pick a recipe for a step: search box + virtual scrolling list of the profession's recipes.
local Theme = CW.Theme
local Picker = {}
CW.RecipePicker = Picker

local CreateFrame, math_max, math_min, math_floor = CreateFrame, math.max, math.min, math.floor
local ROW_H = 28

local overlay, search, list, slider, hint, openBtn
local rows = {}
Picker.filtered, Picker.offset = {}, 0

local function createRow(i)
    local r = CreateFrame("Button", nil, list, "BackdropTemplate")
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    r:SetPoint("TOPRIGHT", 0, -(i - 1) * ROW_H)
    Theme.ApplyBackdrop(r, "bgRow", "bgRow")
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(22, 22)
    r.icon:SetPoint("LEFT", 4, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.tag = Theme.CreateFontString(r, 10, "muted")
    r.tag:SetPoint("RIGHT", -8, 0)
    r.name = Theme.CreateFontString(r, 12, "text")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.tag, "LEFT", -6, 0)
    r.name:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        self:SetBackdropColor(Theme.Color("bgRowHover")); Theme.SetBorderColor(self, "gold")
        if self.entry then CW.Tooltip.Recipe(self, self.entry.id, "ANCHOR_LEFT") end
    end)
    r:SetScript("OnLeave", function(self)
        self:SetBackdropColor(Theme.Color("bgRow")); Theme.SetBorderColor(self, "bgRow"); CW.Tooltip.Hide()
    end)
    r:SetScript("OnClick", function(self)
        local cb, entry = Picker.onPick, self.entry
        Picker:Close()
        if cb and entry then cb(entry) end
    end)
    rows[i] = r
    return r
end

local function update()
    if not overlay or not overlay:IsShown() then return end
    local items = Picker.filtered
    local n = math_max(1, math_floor(list:GetHeight() / ROW_H))
    local maxOff = math_max(0, #items - n)
    Picker.offset = math_min(math_max(Picker.offset, 0), maxOff)
    Picker.updating = true
    slider:SetMinMaxValues(0, maxOff)
    slider:SetValue(Picker.offset)
    Picker.updating = false
    slider:SetShown(maxOff > 0)
    for i = 1, n do
        local r = rows[i] or createRow(i)
        local e = items[Picker.offset + i]
        r.entry = e
        if e then
            r.icon:SetTexture(e.icon)
            r.icon:SetDesaturated(not e.learned)
            r.name:SetText(e.name)
            r.name:SetTextColor(Theme.Color(e.learned and "text" or "muted"))
            r.tag:SetText(e.learned and "" or L["not learned"])
            r:Show()
        else
            r:Hide()
        end
    end
    for i = n + 1, #rows do rows[i]:Hide() end
end

local function rebuild()
    local RM = CW.RouteManager
    local all = Picker.key and CW.Recipes.PickerList(Picker.key)
    local q = (search:GetText() or ""):lower()
    local out = {}
    if all then
        -- learned recipes first, alphabetical within each group (source list is already sorted)
        for pass = 1, 2 do
            for _, e in ipairs(all) do
                if (pass == 1) == e.learned and (q == "" or e.name:lower():find(q, 1, true)) then out[#out + 1] = e end
            end
        end
    end
    Picker.filtered = out

    if not all then
        hint:SetText(L["TemperedWorks reads a profession's recipe list when its window is open.\nOpen it once, then come back here."])
        openBtn:Show()
    elseif #out == 0 then
        hint:SetText(L["No recipe matches your search."])
        openBtn:Hide()
    else
        hint:SetText("")
        openBtn:Hide()
    end
    update()
end

function Picker:Create(frame, content)
    -- Dimmed backdrop over the whole content area; click outside the dialog to cancel.
    overlay = CreateFrame("Frame", nil, frame)
    overlay:SetAllPoints(content)
    overlay:SetFrameLevel(frame:GetFrameLevel() + 10)
    overlay:EnableMouse(true)
    overlay:SetScript("OnMouseDown", function() Picker:Close() end)
    local dim = overlay:CreateTexture(nil, "BACKGROUND")
    dim:SetAllPoints()
    dim:SetTexture(Theme.WHITE)
    dim:SetVertexColor(0, 0, 0, 0.6)
    overlay:Hide()

    local panel = CreateFrame("Frame", nil, overlay, "BackdropTemplate")
    panel:SetSize(460, 520)
    panel:SetPoint("CENTER")
    panel:EnableMouse(true)
    panel:EnableMouseWheel(true)
    Theme.ApplyBackdrop(panel, "bg", "gold")
    panel:SetBackdropColor(0.07, 0.075, 0.09, 0.99)
    -- shrink on small windows
    overlay:SetScript("OnSizeChanged", function(_, w, h)
        panel:SetSize(math_min(460, w - 40), math_min(520, h - 40))
    end)

    overlay.title = Theme.CreateFontString(panel, 14, "goldBright")
    overlay.title:SetPoint("TOPLEFT", 16, -16)

    local cancel = Theme.CreateButton(panel, 64, 22, L["Cancel"])
    cancel:SetPoint("TOPRIGHT", -14, -12)
    cancel:SetScript("OnClick", function() Picker:Close() end)

    search = Theme.CreateEditBox(panel, 10, 26)
    search:SetPoint("TOPLEFT", 14, -46)
    search:SetPoint("TOPRIGHT", -14, -46)
    search:SetScript("OnTextChanged", function() Picker.offset = 0; rebuild() end)
    search.placeholder = Theme.CreateFontString(search, 11, "muted")
    search.placeholder:SetPoint("LEFT", 8, 0)
    search.placeholder:SetText(L["Search"])
    search:HookScript("OnTextChanged", function(self) self.placeholder:SetShown(self:GetText() == "") end)

    list = CreateFrame("Frame", nil, panel)
    list:SetPoint("TOPLEFT", 14, -84)
    list:SetPoint("BOTTOMRIGHT", -30, 14)
    list:SetScript("OnSizeChanged", update)

    slider = CreateFrame("Slider", nil, panel)
    slider:SetOrientation("VERTICAL")
    slider:SetPoint("TOPRIGHT", -14, -84)
    slider:SetPoint("BOTTOMRIGHT", -14, 14)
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
    slider:SetScript("OnValueChanged", function(_, v)
        if Picker.updating then return end
        Picker.offset = math_floor(v + 0.5)
        update()
    end)

    panel:SetScript("OnMouseWheel", function(_, delta)
        Picker.offset = Picker.offset - delta * 3
        update()
    end)

    hint = Theme.CreateFontString(panel, 12, "muted")
    hint:SetPoint("CENTER", 0, 30)
    hint:SetWidth(340)
    hint:SetJustifyH("CENTER")

    openBtn = Theme.CreateSecureSpellButton(panel, 170, 28, L["Open profession window"])
    openBtn:SetPoint("CENTER", panel, "CENTER", 0, -26) -- protected frames cannot anchor to FontStrings
end

--- Open for profession `key`; `onPick(entry)` receives { id, name, icon, learned }.
function Picker:Open(key, onPick, title)
    Picker.key, Picker.onPick, Picker.offset = key, onPick, 0
    overlay.title:SetText(title or L["Choose a recipe"])
    local prof = CW.RouteManager:GetProfession(key)
    if prof then openBtn:SetSpell(prof.openSpell or prof.name) end
    search:SetText("")
    overlay:Show()
    rebuild()
    search:SetFocus()
end

function Picker:Close()
    if overlay and overlay:IsShown() then
        search:ClearFocus()
        overlay:Hide()
    end
    Picker.onPick = nil
end

function Picker:Refresh()
    if overlay and overlay:IsShown() then rebuild() end
end
