local ADDON_NAME, CW = ...
local L = CW.L

-- RepBar: a bar for the reputation you are watching (the one ticked in the game's reputation pane), and the shared
-- reading of it (CW.Rep) used by the information bar's Reputation block.
local Theme = CW.Theme
local format, floor, max = string.format, math.floor, math.max

local Rep = {}
CW.Rep = Rep

--- The watched faction as { name, standing, cur, max, value, id } (cur/max inside the current standing), or nil.
--- Both the modern (C_Reputation) and the classic API are read; at the top standing the bar is simply full.
function Rep.Watched()
    local name, standing, lo, hi, val, id
    if C_Reputation and C_Reputation.GetWatchedFactionData then
        local d = C_Reputation.GetWatchedFactionData()
        if d and d.name and d.name ~= "" then
            name, standing, lo, hi, val, id = d.name, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding, d.factionID
        end
    elseif GetWatchedFactionInfo then
        name, standing, lo, hi, val, id = GetWatchedFactionInfo()
    end
    if not name or name == "" then return nil end
    lo, hi, val = lo or 0, hi or 0, val or 0
    local cur, mx = val - lo, hi - lo
    if mx <= 0 then cur, mx = 1, 1 end
    return { name = name, standing = standing or 4, cur = cur, max = mx, value = val, id = id }
end

function Rep.StandingLabel(s) return _G["FACTION_STANDING_LABEL" .. (s or 4)] or tostring(s) end

--- r, g, b of a standing (the game's own colors).
function Rep.Color(s)
    local c = FACTION_BAR_COLORS and FACTION_BAR_COLORS[s or 4]
    if c then return c.r, c.g, c.b end
    return 0.2, 0.7, 0.2
end

function Rep.Pct(w) return floor(w.cur / max(1, w.max) * 100) end

function Rep.Tooltip(w)
    GameTooltip:SetText(w.name)
    local r, g, b = Rep.Color(w.standing)
    GameTooltip:AddDoubleLine(Rep.StandingLabel(w.standing), format("%d / %d (%d%%)", w.cur, w.max, Rep.Pct(w)), r, g, b, 1, 1, 1)
end

local R = CW.Modules.Register("RepBar", {
    category = "world",
    title = L["Reputation bar"],
    desc = L["A bar for the reputation you are watching, with its standing and progress."],
    icon = "arrow",
    defaults = { showBar = true, barNumbers = true, barWidth = 460, showBackground = true, opacity = 85 },
    options = {
        { key = "showBar", basic = true, group = L["Reputation bar"], type = "check", label = L["Show the reputation bar"], hint = L["Shows the faction ticked as watched in the game's reputation pane; hidden when none is."] },
        { key = "barNumbers", basic = true, group = L["Reputation bar"], type = "check", label = L["Numbers on the bar"], hint = L["Show current and needed reputation on the bar; otherwise they appear on hover only."] },
        { key = "barWidth", group = L["Reputation bar"], type = "number", min = 240, max = 900, step = 20, label = L["Reputation bar width"], hint = L["Width of the reputation bar in pixels."] },
        { key = "showBackground", basic = true, group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text and the bar, without panel or border."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget backgrounds (not the text or the bar)."] },
    },
})
R.Rep = Rep

function R:Build()
    if self.frame then return end
    local f = CW.HUD.Create("repbar", { w = 460, h = 40, point = "BOTTOM", x = 0, y = 190, label = L["Reputation bar"] })
    f.left = Theme.CreateFontString(f, 12, "sand")
    f.left:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    f.left:SetPoint("TOPLEFT", 12, -7)
    f.right = Theme.CreateFontString(f, 11, "text")
    f.right:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    f.right:SetPoint("TOPRIGHT", -12, -8)
    f.right:SetJustifyH("RIGHT")
    f.bar = Theme.CreateProgressBar(f, 9, "gold")
    f.bar:SetPoint("BOTTOMLEFT", 12, 8)
    f.bar:SetPoint("BOTTOMRIGHT", -12, 8)
    f:EnableMouse(true)
    f:SetScript("OnEnter", function(s)
        s.hover = true; R:Update()
        local w = Rep.Watched()
        if w then GameTooltip:SetOwner(s, "ANCHOR_BOTTOMLEFT"); Rep.Tooltip(w); GameTooltip:Show() end
    end)
    f:SetScript("OnLeave", function(s) s.hover = false; GameTooltip:Hide(); R:Update() end)
    self.frame = f
end

function R:ApplyOptions()
    if self.enabled and self.db.showBar then self:Build() end
    local f = self.frame
    if not f then return end
    f:SetWidth(self.db.barWidth or 460)
    CW.HUD.SetBackground(f, self.db.showBackground ~= false)
    CW.HUD.SetOpacity(f, (self.db.opacity or 85) / 100)
    self:Update()
end
R.OnOption = R.ApplyOptions

function R:Update()
    local f = self.frame
    if not f then return end
    local w = self.enabled and self.db.showBar and Rep.Watched()
    f:SetShown(w and true or false)
    if not w then return end
    local r, g, b = Rep.Color(w.standing)
    f.bar.fill:SetVertexColor(r, g, b)
    f.bar:SetProgress(w.cur, w.max)
    f.left:SetText(w.name .. "   " .. Rep.StandingLabel(w.standing))
    f.left:SetTextColor(r, g, b)
    local pct = Rep.Pct(w) .. "%"
    f.right:SetText((self.db.barNumbers or f.hover) and format("%d / %d  (%s)", w.cur, w.max, pct) or pct)
end

function R:OnEnable() self:ApplyOptions() end
function R:OnDisable() if self.frame then self.frame:Hide() end end
R:On("UPDATE_FACTION", function(self) self:Update() end)
R:On("PLAYER_ENTERING_WORLD", function(self) self:Update() end)
