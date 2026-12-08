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

-- The game's window stays open under ours at alpha 0. A small button on our header reveals it when needed (it is then raised
-- above our window); a watcher keeps it invisible otherwise, whatever the game does to its alpha.
local L = CW.L
T.revealed = false
local pfStrata
local watch = CreateFrame("Frame")
watch:Hide()
watch:SetScript("OnUpdate", CW.Modules.Wrap("Takeover watch", function()
    local pf = _G.ProfessionsFrame
    if pf and T.active and not T.revealed and pf:GetAlpha() > 0 then pf:SetAlpha(0) end
end))

local function applyReveal()
    local pf = _G.ProfessionsFrame
    if not pf then return end
    local safe = not (InCombatLockdown and InCombatLockdown())
    if T.revealed then
        if safe then pfStrata = pfStrata or pf:GetFrameStrata(); pf:SetFrameStrata("FULLSCREEN") end
        pf:SetAlpha(1)
    else
        pf:SetAlpha(0)
        if pfStrata and safe then pf:SetFrameStrata(pfStrata); pfStrata = nil end
    end
end

local function syncRevealButton()
    local b = T.revealBtn
    if not b then return end
    b:SetShown(T.active and true or false)
    b:SetAlpha(T.revealed and 1 or 0.6)
end

function T.SetRevealed(on)
    T.revealed = on and true or false
    if T.active then applyReveal() end
    syncRevealButton()
end

local function createRevealButton(frame)
    if T.revealBtn or not frame.header then return end
    local b = CW.Theme.CreateIconButton(frame.header, 22, "B", L["Show or hide the game's profession window"])
    b:SetPoint("RIGHT", frame.header, "RIGHT", CW.Theme.CanSlice() and -50 or -36, 0)
    b:SetFrameStrata("FULLSCREEN_DIALOG") -- stays clickable above the game's window once it is raised
    b:SetScript("OnClick", function() T.SetRevealed(not T.revealed) end)
    b:Hide()
    T.revealBtn = b
end

local function closeTradeSkill()
    if C_TradeSkillUI and C_TradeSkillUI.CloseTradeSkill then pcall(C_TradeSkillUI.CloseTradeSkill) end
end

--- Show our window on the profession that is open in Blizzard's.
function T.ShowOurs()
    if not (T.active and replacing() and CW.charDB) then return end
    if T.quiet then return end -- the guide opens the profession only to craft: no window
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
    pf:SetAlpha(T.revealed and 1 or 0) -- before the first draw: no flash of the Blizzard window
    T.active = true
    watch:Show()
    syncRevealButton()
    T.ShowOurs()
    C_Timer.After(0, T.ShowOurs)
end

function T.OnBlizzardHide()
    local pf = _G.ProfessionsFrame
    watch:Hide()
    T.revealed = false
    if pf and pfStrata and not (InCombatLockdown and InCombatLockdown()) then pf:SetFrameStrata(pfStrata); pfStrata = nil end
    if pf then pf:SetAlpha(1) end
    if T.active then
        T.active = false
        T.viewingOther = nil
        local frame = CW.MainFrame:GetFrame()
        if frame and frame:IsShown() then frame:Hide() end
    end
    syncRevealButton()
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
    createRevealButton(frame)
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

--- /tw frames: walk ProfessionsFrame (children + regions) into db.framesDump, readable in the SavedVariables file
--- after /reload. Used to decide what a reskin of the game's window must hide or repaint.
function T.DumpFrames()
    local root = _G.ProfessionsFrame
    if not root then return nil end
    local out, n = {}, 0
    local function f1(v) return type(v) == "number" and format("%.0f", v) or "?" end
    local function add(s) n = n + 1; if n <= 2500 then out[n] = s end end
    local function node(fr, path, depth)
        local ok, info = pcall(function()
            local p, rel, rp, x, y = fr:GetPoint(1)
            return format("%s [%s] shown=%s a=%.2f %sx%s lvl=%s prot=%s pt=%s>%s", path, fr:GetObjectType(), tostring(fr:IsShown()),
                fr:GetAlpha(), f1(fr:GetWidth()), f1(fr:GetHeight()), tostring(fr:GetFrameLevel()), tostring(fr:IsProtected()),
                tostring(p), tostring(rel and rel.GetName and rel:GetName() or rp))
        end)
        add(ok and info or (path .. " [error]"))
        for _, r in ipairs({ fr:GetRegions() }) do
            local k = r.GetObjectType and r:GetObjectType()
            if k == "Texture" or k == "FontString" then
                local ok2, line = pcall(function()
                    local detail = k == "Texture" and tostring(r:GetAtlas() or r:GetTexture()) or tostring(r:GetText())
                    return format("  . %s %s %sx%s a=%.2f %s", k, tostring(r:GetName() or r:GetDrawLayer()), f1(r:GetWidth()), f1(r:GetHeight()), r:GetAlpha(), detail)
                end)
                add(ok2 and line or "  . region error")
            end
        end
        if depth >= 6 then return end
        for _, c in ipairs({ fr:GetChildren() }) do
            local name = c.GetName and c:GetName()
            local key
            for k, v in pairs(fr) do if v == c and type(k) == "string" then key = k break end end
            node(c, path .. "." .. (key or name or "?"), depth + 1)
        end
    end
    node(root, "ProfessionsFrame", 0)
    CW.db.framesDump = out
    return n
end

--- Transparent secure button over `host` (a card, a tab): the player's click casts the profession, so the game opens
--- its window and ours follows (TRADE_SKILL_SHOW) - one click instead of "open the view, then Open to craft".
--- Addons cannot cast a profession from code, only a secure button clicked by the player can.
--- host keeps its own OnEnter/OnLeave (forwarded); shift+click does nothing secure and goes to onShift.
function T.AttachOpener(host, onClick, onShift)
    local b = CreateFrame("Button", nil, host, "SecureActionButtonTemplate")
    b:SetAllPoints(host)
    b:SetFrameLevel(host:GetFrameLevel() + 1)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("type1", "spell")
    b:SetAttribute("shift-type1", "none")
    b:SetScript("OnEnter", function() local f = host:GetScript("OnEnter"); if f then f(host) end end)
    b:SetScript("OnLeave", function() local f = host:GetScript("OnLeave"); if f then f(host) end end)
    b:SetScript("PostClick", function(_, _, down)
        if down then return end
        if IsShiftKeyDown() then if onShift then onShift() end return end
        if onClick then onClick() end
    end)
    --- name: the profession's spell; nil (gathering without a window) hides the overlay so host's own click works.
    function b:SetOpen(name)
        if InCombatLockdown() then return end
        self:SetAttribute("spell", name)
        self:SetShown(name ~= nil)
    end
    b:Hide()
    return b
end
