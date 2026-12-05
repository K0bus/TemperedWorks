local ADDON_NAME, CW = ...
local L = CW.L

-- Minimap button: left-click opens the settings, right-click opens a menu of the addon's screens, drag to move.
local Theme = CW.Theme
local M = {}
CW.Minimap = M

local btn

local function place()
    local angle = math.rad(CW.db.minimapAngle or 215)
    local x, y = math.cos(angle), math.sin(angle)
    local half = Minimap:GetWidth() / 2
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    if shape == "SQUARE" then
        local m = math.max(math.abs(x), math.abs(y))
        x, y = x / m, y / m
    end
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x * (half + 4), y * (half + 4))
end

local function dragging()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local s = Minimap:GetEffectiveScale()
    CW.db.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
    place()
end

local function openMenu(anchor)
    local MF = CW.MainFrame
    local function hub() MF:ShowHub(); MF:GetFrame():Show() end
    if not (_G.MenuUtil and MenuUtil.CreateContextMenu) then return hub() end
    MenuUtil.CreateContextMenu(anchor, function(_, root)
        if root.CreateTitle then root:CreateTitle("TemperedWorks") end
        root:CreateButton(L["Professions"], hub)
        if CW.Modules.IsEnabled("Gear") then root:CreateButton(L["Gear"], function() MF:OpenGear() end) end
        if CW.Modules.IsEnabled("Advisor") then root:CreateButton(L["Advisor"], function() MF:OpenAdvisor() end) end
        if CW.Modules.IsEnabled("ClassTrainer") then root:CreateButton(L["Class trainer"], function() MF:OpenTrainer() end) end
        if CW.Modules.IsEnabled("Guide") then root:CreateButton(L["Leveling guide"], function() MF:OpenGuide() end) end
        if CW.Modules.IsEnabled("Journal") then root:CreateButton(L["Journal"], function() CW.Modules.Get("Journal"):Open() end) end
        root:CreateButton(L["Recipe sources"], function() MF:OpenAdmin() end)
        root:CreateButton(L["Settings"], function() MF:OpenSettings() end)
    end)
end

function M.Apply()
    if not btn or not CW.db then return end
    btn:SetShown(CW.db.showMinimap ~= false)
    place()
end

function M.Setup()
    if btn or not Minimap or not CW.db then return end
    btn = CreateFrame("Button", "TemperedWorksMinimapButton", Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetAllPoints()
    btn.icon:SetTexture(Theme.Art.minimap)
    Theme.Tint(btn.icon, "minimap")
    btn.glow = btn:CreateTexture(nil, "HIGHLIGHT")
    btn.glow:SetAllPoints()
    btn.glow:SetTexture(Theme.Art.glow)
    btn.glow:SetBlendMode("ADD")
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then openMenu(btn) else CW.MainFrame:OpenSettings() end
    end)
    btn:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", dragging) end)
    btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("TemperedWorks", Theme.Color("goldBright"))
        GameTooltip:AddLine(L["Left-click: settings"], 1, 1, 1)
        GameTooltip:AddLine(L["Right-click: menu"], 1, 1, 1)
        GameTooltip:AddLine(L["Drag: move this button"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    M.Apply()
end
