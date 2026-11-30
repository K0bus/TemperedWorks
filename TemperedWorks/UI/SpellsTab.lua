local ADDON_NAME, CW = ...
local L = CW.L

-- Spells tab: the spells a profession gives (fishing, find herbs, smelting...). Drag an icon onto an action bar;
-- a plain click casts it. Rows are secure buttons, so the layout is never touched while in combat.
local Theme = CW.Theme
local SV = {}
CW.SpellsTab = SV

local CreateFrame, ipairs, format = CreateFrame, ipairs, string.format
local PAD, ROW_H, GAP, SECTION_H = 14, 54, 6, 28

local SECTION_LABEL = {
    main = L["Profession"],
    track = L["Tracking"],
    utility = L["Utilities"],
}

local f, hint
local sections, rows = {}, {}

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    r:SetHeight(ROW_H)
    Theme.Surface(r, "bgRow", "border")

    local b = CreateFrame("Button", nil, r, "SecureActionButtonTemplate,BackdropTemplate")
    b:SetSize(40, 40)
    b:SetPoint("LEFT", 8, 0)
    Theme.ApplyBackdrop(b, "bg", "border")
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", 2, -2)
    b.tex:SetPoint("BOTTOMRIGHT", -2, 2)
    b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetAttribute("type", "spell")
    b:SetScript("OnDragStart", function(self)
        -- no cast on the mouse-up that ends the drag
        self:SetAttribute("type", nil)
        CW.Spells.Pickup(self.spellID)
    end)
    b:SetScript("OnDragStop", function(self)
        C_Timer.After(0.2, function()
            if not (InCombatLockdown and InCombatLockdown()) then self:SetAttribute("type", "spell") end
        end)
    end)
    b:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        CW.Tooltip.Spell(self, self.spellID)
    end)
    b:SetScript("OnLeave", function(self)
        Theme.SetBorderColor(self, "border")
        CW.Tooltip.Hide()
    end)
    r.icon = b

    r.rank = Theme.CreateFontString(r, 11, "muted")
    r.rank:SetPoint("TOPRIGHT", -14, -10)
    r.rank:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "text")
    r.name:SetPoint("TOPLEFT", b, "TOPRIGHT", 10, -3)
    r.name:SetPoint("RIGHT", r.rank, "LEFT", -8, 0)
    r.name:SetWordWrap(false)
    r.desc = Theme.CreateFontString(r, 11, "muted")
    r.desc:SetPoint("BOTTOMLEFT", b, "BOTTOMRIGHT", 10, 2)
    r.desc:SetPoint("RIGHT", r, "RIGHT", -14, 0)
    r.desc:SetWordWrap(false)
    return r
end

function SV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    hint = Theme.CreateFontString(f, 12, "muted")
    hint:SetPoint("TOPLEFT", PAD, -PAD)
    hint:SetPoint("RIGHT", f, "RIGHT", -PAD, 0)
    hint:SetWordWrap(false)
    hint:SetText(L["Drag a spell onto an action bar. A click casts it."])

    for _, kind in ipairs(CW.Spells.KINDS) do
        local fs, line = Theme.CreateSectionLabel(f, SECTION_LABEL[kind])
        sections[kind] = { label = fs, line = line }
    end
    return f
end

function SV:Show(key)
    self.key = key
    local prof = CW.RouteManager:GetProfession(key)
    CW.MainFrame:SetTitle(prof and prof.name or L["Profession"])
    self:Refresh()
end

function SV:Refresh()
    if not self.key then return end
    if InCombatLockdown and InCombatLockdown() then return end -- secure rows: bound again when combat ends
    local list = CW.Spells.ForProfession(self.key)
    local y, used = PAD + 24, 0
    for _, kind in ipairs(CW.Spells.KINDS) do
        local sec, any = sections[kind], false
        for _, s in ipairs(list) do
            if s.kind == kind then
                if not any then
                    any = true
                    sec.label:ClearAllPoints()
                    sec.label:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -y)
                    sec.label:Show(); sec.line:Show()
                    y = y + SECTION_H
                end
                used = used + 1
                local r = rows[used]
                if not r then r = createRow(f); rows[used] = r end
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -y)
                r:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, -y)
                r.icon.spellID = s.id
                r.icon.tex:SetTexture(s.icon)
                r.icon:SetAttribute("spell", s.name)
                r.name:SetText(s.name)
                r.rank:SetText(s.ranks > 1 and format(L["Rank %d"], s.rank) or "")
                r.desc:SetText(CW.Spells.Description(s.id) or "")
                r:Show()
                y = y + ROW_H + GAP
            end
        end
        if not any then sec.label:Hide(); sec.line:Hide() end
        if any then y = y + 6 end
    end
    for i = used + 1, #rows do rows[i]:Hide() end
end
