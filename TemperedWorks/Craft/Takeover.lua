local ADDON_NAME, CW = ...

-- Replaces Blizzard's profession window by covering it: ProfessionsFrame stays open at alpha 0
-- (hiding it would fire OnHide -> CloseTradeSkill and lose the recipe data) and our window shows instead.
local T = {}
CW.Takeover = T

local pcall, C_Timer = pcall, C_Timer
T.active = false -- true while our window is standing in for an open Blizzard profession window

function T.IsAddOnLoaded(name)
    local fn = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    return fn and fn(name) and true or false
end

local function replacing()
    return CW.db and CW.db.replaceBlizzard ~= false
end
T.Replacing = replacing

local function closeTradeSkill()
    if C_TradeSkillUI and C_TradeSkillUI.CloseTradeSkill then pcall(C_TradeSkillUI.CloseTradeSkill) end
end

--- Show our window on the profession that is open in Blizzard's.
function T.ShowOurs()
    if not (T.active and replacing() and CW.charDB) then return end
    local key = CW.Recipes.OpenKey()
    if not key then return end -- data not ready: TRADE_SKILL_* events will call again
    local MF = CW.MainFrame
    MF:Create()
    CW.Recipes.Collect()
    CW.RouteManager:CacheRecipes() -- saved right away, so the Recipes tab also works with the window closed
    local frame = MF:GetFrame()
    if not frame:IsShown() then frame:Show() end
    local other = CW.Recipes.IsOther()
    if other ~= T.viewingOther then -- switched between our profession and someone else's: tabs change
        T.viewingOther = other
        MF:OpenProfession(key, "recipes")
    elseif MF.currentView ~= "profession" or MF.currentKey ~= key then
        MF:OpenProfession(key, "recipes")
    end
    MF:Refresh()
end

function T.OnBlizzardShow()
    if not replacing() then return end
    local pf = _G.ProfessionsFrame
    pf:SetAlpha(0) -- before the first draw: no flash of the Blizzard window
    T.active = true
    T.ShowOurs()
    C_Timer.After(0, T.ShowOurs)
end

function T.OnBlizzardHide()
    local pf = _G.ProfessionsFrame
    if pf then pf:SetAlpha(1) end
    if T.active then
        T.active = false
        T.viewingOther = nil
        local frame = CW.MainFrame:GetFrame()
        if frame and frame:IsShown() then frame:Hide() end
    end
end

local hooked = false
local function hookBlizzard()
    local pf = _G.ProfessionsFrame
    if hooked or not pf then return end
    hooked = true
    pf:HookScript("OnShow", T.OnBlizzardShow)
    pf:HookScript("OnHide", T.OnBlizzardHide)
    if pf:IsShown() then T.OnBlizzardShow() end
end

--- Our window was closed by the player (X, Escape): close the profession too.
local function hookOurFrame()
    local frame = CW.MainFrame:GetFrame()
    if not frame or frame.temperedWorksTakeoverHooked then return end
    frame.temperedWorksTakeoverHooked = true
    frame:HookScript("OnHide", function()
        if T.active then
            T.active = false
            closeTradeSkill()
        end
    end)
end

function T.Setup()
    hookBlizzard()
    CW.MainFrame:Create()
    hookOurFrame()
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("ADDON_LOADED")
    ev:SetScript("OnEvent", function(_, _, name)
        if name == "Blizzard_Professions" then hookBlizzard() end
    end)
end

--- Called on TRADE_SKILL_CLOSE: nothing to cover anymore.
function T.OnTradeSkillClosed()
    if T.active then T.OnBlizzardHide() end
end

--- Turn the replacement on/off live.
function T.SetReplacing(on)
    CW.db.replaceBlizzard = on and true or false
    local pf = _G.ProfessionsFrame
    if not on then
        T.OnBlizzardHide()
    elseif pf and pf:IsShown() then
        T.OnBlizzardShow()
    end
end
