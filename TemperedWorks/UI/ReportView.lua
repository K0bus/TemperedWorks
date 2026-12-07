local ADDON_NAME, CW = ...
local L = CW.L

-- A themed window with a read-only multi-line text box and a "Select all" button: used by /tw selftest and /tw errors
-- so a report can be copied (Ctrl+C) and pasted as is. extras = { { label, onClick }, ... } adds buttons next to Close.
local Theme = CW.Theme
local RV = {}
CW.ReportView = RV

local CreateFrame, ipairs = CreateFrame, ipairs
local f
local extraButtons = {}

local function build()
    f = CreateFrame("Frame", "TemperedWorksReportFrame", UIParent, "BackdropTemplate")
    f:SetSize(680, 460)
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG") -- above the settings window (DIALOG), whose children sit at high frame levels
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Theme.Surface(f, "bgTop", "gold")
    Theme.CloseOnEscape(f)
    f.title = Theme.CreateTitle(f, 16, "goldBright")
    f.title:SetPoint("TOPLEFT", 16, -14)
    f.scroll = CreateFrame("ScrollFrame", nil, f)
    f.scroll:SetPoint("TOPLEFT", 16, -46)
    f.scroll:SetPoint("BOTTOMRIGHT", -16, 52)
    f.scroll:EnableMouseWheel(true)
    f.scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = self:GetVerticalScrollRange()
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 40)))
    end)
    f.edit = CreateFrame("EditBox", nil, f.scroll)
    f.edit:SetMultiLine(true)
    f.edit:SetAutoFocus(false)
    f.edit:SetFont(STANDARD_TEXT_FONT, 11, "")
    f.edit:SetTextColor(Theme.Color("text"))
    f.edit:SetWidth(640)
    f.edit:SetScript("OnEscapePressed", function() f:Hide() end)
    -- read-only: any edit puts the shown text back, the copy keeps working
    f.edit:SetMaxLetters(0)
    f.edit:SetScript("OnTextChanged", function(self, user)
        if user and self.shown and not self.editable then self:SetText(self.shown); self:HighlightText() end
    end)
    f.scroll:SetScrollChild(f.edit)
    f.close = Theme.CreateButton(f, 100, 26, L["Close"])
    f.close:SetPoint("BOTTOMRIGHT", -16, 14)
    f.close:SetScript("OnClick", function() f:Hide() end)
    f.copy = Theme.CreatePrimaryButton(f, 140, 26, L["Select all"])
    f.copy:SetPoint("RIGHT", f.close, "LEFT", -8, 0)
    f.copy:SetScript("OnClick", function() f.edit:SetFocus(); f.edit:HighlightText() end)
    f.hint = Theme.CreateFontString(f, 11, "muted")
    f.hint:SetPoint("TOPRIGHT", -16, -18)
    f.hint:SetJustifyH("RIGHT")
    f.hint:SetText(L["Select all, then Ctrl+C to copy."])
end

--- Show `text` under `title`. `extras`: extra buttons, laid out leftwards of "Select all".
function RV.Show(title, text, extras)
    if not f then build() end
    f.title:SetText(title or "")
    f.edit.editable = false
    f.hint:SetText(L["Select all, then Ctrl+C to copy."])
    f.edit.shown = text or ""
    f.edit:SetText(f.edit.shown)
    f.scroll:SetVerticalScroll(0)
    for _, b in ipairs(extraButtons) do b:Hide() end
    local prev = f.copy
    for i, x in ipairs(extras or {}) do
        local b = extraButtons[i]
        if not b then b = Theme.CreateButton(f, 150, 26, ""); extraButtons[i] = b end
        b.text:SetText(x.label)
        b:SetScript("OnClick", x.onClick)
        b:ClearAllPoints()
        b:SetPoint("RIGHT", prev, "LEFT", -8, 0)
        b:Show()
        prev = b
    end
    f:Show()
    f.edit:SetFocus()
    f.edit:HighlightText()
end

function RV.Text() return f and f.edit.shown or nil end

--- A box to paste text into (an exported preset): `onSubmit(text)` runs from the "Import" button.
function RV.Ask(title, onSubmit)
    RV.Show(title, "", { { label = L["Import"], onClick = function() onSubmit(f.edit:GetText()) end } })
    f.edit.editable = true
    f.hint:SetText(L["Paste the text here (Ctrl+V), then click Import."])
    f.edit:SetText("")
    f.edit:SetFocus()
end
