local ADDON_NAME, CW = ...
local L = CW.L

-- Popout shown outside the right edge of the main window (with a handle to fold it) while inspecting someone else's profession (a link or a guild member):
-- who owns it, their skill, and - when that player is a unit we can see (target, party, raid) - their
-- level/race/class and a 3D preview. The game gives no way to build a model for an arbitrary player, so
-- without a visible unit the panel keeps the name and skill and explains how to get the preview.
local Theme = CW.Theme
local OP = {}
CW.OwnerPanel = OP

local CreateFrame, format = CreateFrame, string.format
OP.WIDTH = 230
OP.seen = {} -- name -> { level, race, class, classFile } remembered once the player was visible

local f, handle
local UNITS = { "target", "focus", "mouseover", "player" }
for i = 1, 4 do UNITS[#UNITS + 1] = "party" .. i end
for i = 1, 40 do UNITS[#UNITS + 1] = "raid" .. i end

--- Name of the player whose profession is open, or nil (guild window: nil name, isGuild true).
function OP.Owner()
    local t = C_TradeSkillUI
    if not t then return nil, false end
    local name, guild = nil, false
    if t.IsTradeSkillLinked then
        local ok, linked, who = pcall(t.IsTradeSkillLinked)
        if ok and linked and type(who) == "string" and who ~= "" then name = who end
    end
    if t.IsTradeSkillGuild then
        local ok, g = pcall(t.IsTradeSkillGuild)
        guild = ok and g and true or false
    end
    return name, guild
end

local function bare(name) return name and name:match("^([^%-]+)") or name end

--- Open a whisper to the owner.
function OP.Whisper(name)
    if not name then return false end
    -- literal "/w": ChatFrame_SendTell uses the locale's first alias, which is "/cw" on the French client
    if ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. name .. " ") return true end
    return false
end

--- A unit token currently showing player `name` (realm ignored), or nil.
function OP.FindUnit(name)
    if not name or not UnitExists then return nil end
    for _, u in ipairs(UNITS) do
        if UnitExists(u) and UnitIsPlayer and UnitIsPlayer(u) and bare(UnitName(u)) == bare(name) then return u end
    end
end

local function remember(name, unit)
    local class, classFile = UnitClass(unit)
    local race = UnitRace and UnitRace(unit)
    OP.seen[bare(name)] = { level = UnitLevel and UnitLevel(unit), race = race, class = class, classFile = classFile }
end

local HANDLE_W = 22

local function collapsed() return CW.db and CW.db.ownerCollapsed end

--- Create the popout (once) as a child of the main window, anchored outside its right edge.
function OP:Create(parent)
    if f then return f end
    handle = CreateFrame("Button", nil, parent, "BackdropTemplate")
    handle:SetSize(HANDLE_W, 76)
    handle:SetPoint("TOPLEFT", parent, "TOPRIGHT", -2, -90)
    Theme.Surface(handle, "bgTop", "border")
    handle.arrow = Theme.CreateIcon(handle, "chevron_right", 12, "gold")
    handle.arrow:SetPoint("CENTER", 1, 0)
    handle:SetScript("OnClick", function() OP:Toggle() end)
    handle:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold")
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(collapsed() and L["Show the player panel"] or L["Hide the player panel"])
        GameTooltip:Show()
    end)
    handle:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "border"); GameTooltip:Hide() end)
    handle:Hide()

    f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetWidth(OP.WIDTH)
    f.parentFrame = parent
    self.frame, self.handle = f, handle
    Theme.Surface(f, "bgTop", "border")

    f.label = Theme.CreateFontString(f, 10, "muted")
    f.label:SetPoint("TOPLEFT", 14, -14)
    f.label:SetText(CW.Upper(L["Profession of"]))
    f.name = Theme.CreateFontString(f, 17, "goldBright")
    f.name:SetPoint("TOPLEFT", f.label, "BOTTOMLEFT", 0, -6)
    f.name:SetPoint("RIGHT", f, "RIGHT", -14, 0)
    f.name:SetWordWrap(false)
    f.sub = Theme.CreateFontString(f, 11, "muted")
    f.sub:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", 0, -4)
    f.sub:SetPoint("RIGHT", f, "RIGHT", -14, 0)
    f.sub:SetWordWrap(false)

    f.modelBox = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.modelBox:SetPoint("TOPLEFT", 12, -78)
    f.modelBox:SetPoint("BOTTOMRIGHT", -12, 118)
    Theme.Surface(f.modelBox, "bg", "border")
    f.model = CreateFrame("PlayerModel", nil, f.modelBox)
    f.model:SetPoint("TOPLEFT", 2, -2)
    f.model:SetPoint("BOTTOMRIGHT", -2, 2)

    f.prof = Theme.CreateFontString(f, 13, "text")
    f.prof:SetPoint("BOTTOMLEFT", 14, 88)
    f.prof:SetPoint("RIGHT", f, "RIGHT", -14, 0)
    f.prof:SetWordWrap(false)
    f.skill = Theme.CreateFontString(f, 11, "muted")
    f.skill:SetPoint("BOTTOMLEFT", 14, 70)
    f.bar = Theme.CreateProgressBar(f, 8, "gold")
    f.bar:SetPoint("BOTTOMLEFT", 14, 52)
    f.bar:SetPoint("BOTTOMRIGHT", -14, 52)

    f.whisper = Theme.CreatePrimaryButton(f, OP.WIDTH - 28, 26, L["Send a message"])
    f.whisper:SetPoint("BOTTOM", 0, 14)
    f.whisper:SetScript("OnClick", function() OP.Whisper(f.owner) end)

    f:SetScript("OnShow", function()
        f:RegisterEvent("PLAYER_TARGET_CHANGED")
        f:RegisterEvent("GROUP_ROSTER_UPDATE")
    end)
    f:SetScript("OnHide", function() f:UnregisterAllEvents() end)
    f:SetScript("OnEvent", function() OP:Refresh() end)
    f:Hide()
    return f
end

--- Tall panel with the 3D preview, or a compact card (name, level, skill) when there is no model to show.
function OP:Layout(withModel)
    if withModel == self.withModel then return end
    self.withModel = withModel
    local parent = f.parentFrame
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", parent, "TOPRIGHT", HANDLE_W - 4, -40)
    if withModel then
        f:SetPoint("BOTTOMLEFT", parent, "BOTTOMRIGHT", HANDLE_W - 4, 150)
    else
        f:SetHeight(206)
    end
    f.modelBox:SetShown(withModel)
end

--- Show/hide the popout (and its handle) as the open profession is someone else's or not.
function OP:SetViewing(other)
    if not other and not f then return end
    if other then
        local MF = CW.MainFrame:GetFrame()
        if not MF then return end
        self:Create(MF)
    end
    self.viewing = other and true or false
    handle:SetShown(self.viewing)
    f:SetShown(self.viewing and not collapsed())
    handle.arrow:SetRotation(collapsed() and 0 or math.pi) -- points where the click sends the panel
    self:Refresh()
end

function OP:Toggle()
    if not CW.db then return end
    CW.db.ownerCollapsed = not CW.db.ownerCollapsed
    self:SetViewing(self.viewing)
end

function OP:Refresh()
    if not f or not f:IsShown() then return end
    local _, base = CW.Recipes.OpenKey()
    local name, guild = OP.Owner()
    f.owner = name
    f.whisper:SetShown(name ~= nil)
    local unit = OP.FindUnit(name)
    if unit then remember(name, unit) end
    local info = name and OP.seen[bare(name)]

    f.name:SetText(name or (guild and L["A guild member"]) or L["Another player"])
    local classColor = info and info.classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[info.classFile]
    if classColor then f.name:SetTextColor(classColor.r, classColor.g, classColor.b) else f.name:SetTextColor(Theme.Color("goldBright")) end
    if info and info.level then
        f.sub:SetText(format(L["Level %d %s %s"], info.level, info.race or "", info.class or ""))
    else
        f.sub:SetText(guild and L["Guild profession"] or L["Profession link"])
    end

    local shown = false
    if unit and f.model.SetUnit then
        shown = pcall(function()
            f.model:SetUnit(unit)
            if f.model.SetPortraitZoom then f.model:SetPortraitZoom(0) end
            if f.model.SetCamDistanceScale then f.model:SetCamDistanceScale(1.1) end
        end)
    end
    f.model:SetShown(shown)
    self:Layout(shown)

    local pname = base and base.professionName
    local rank, max = base and base.skillLevel, base and base.maxSkillLevel
    f.prof:SetText(pname or L["Profession"])
    if rank and max and max > 0 then
        f.skill:SetText(format(L["Skill %d / %d"], rank, max))
        f.bar:SetProgress(rank, max)
        f.skill:Show(); f.bar:Show()
    else
        f.skill:Hide(); f.bar:Hide()
    end
end

--- /cw owner: print what the client gives for the open profession (to check these APIs in-game).
function OP.Report(say)
    local t = C_TradeSkillUI
    say("open: " .. tostring(CW.Recipes.OpenKey()))
    for _, fn in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild" }) do
        if t and t[fn] then
            local r = { pcall(t[fn]) }
            say(format("%s -> %s", fn, table.concat((function() local o = {} for i = 2, #r do o[#o + 1] = tostring(r[i]) end return o end)(), ", ")))
        else
            say(fn .. " -> missing")
        end
    end
    local _, base = CW.Recipes.OpenKey()
    for k, v in pairs(base or {}) do say("  base." .. tostring(k) .. " = " .. tostring(v)) end
    local name = OP.Owner()
    say("unit for owner: " .. tostring(OP.FindUnit(name)))
    say("PlayerModel:SetUnit " .. tostring(CreateFrame("PlayerModel").SetUnit ~= nil))
end
