local ADDON_NAME, CW = ...
local L = CW.L

-- In-game changelog (/tw changelog): one card per release (data in ChangelogData.lua, localized through L[]).
local Theme = CW.Theme
local CL = {}
CW.Changelog = CL

local f

local CARD_W, GAP = 580, 8
local cards = {}

local function card(i)
    local c = cards[i]
    if c then return c end
    c = CreateFrame("Frame", nil, f.content, "BackdropTemplate")
    Theme.Surface(c, "bgRow", "border")
    c.ver = Theme.CreateFontString(c, 13, "goldBright")
    c.ver:SetPoint("TOPLEFT", 12, -9)
    c.date = Theme.CreateFontString(c, 11, "muted")
    c.date:SetPoint("TOPRIGHT", -12, -11)
    c.title = Theme.CreateFontString(c, 12, "text")
    c.title:SetPoint("LEFT", c.ver, "RIGHT", 10, 0)
    c.title:SetPoint("RIGHT", c.date, "LEFT", -10, 0)
    c.title:SetJustifyH("LEFT")
    c.title:SetWordWrap(false)
    c.body = Theme.CreateFontString(c, 11, "muted")
    c.body:SetPoint("TOPLEFT", 12, -32)
    c.body:SetWidth(CARD_W - 24)
    c.body:SetJustifyH("LEFT")
    c.body:SetJustifyV("TOP")
    c.body:SetWordWrap(true)
    c:SetWidth(CARD_W)
    cards[i] = c
    return c
end

local function render()
    local y = 0
    for i, e in ipairs(CW.ChangelogData) do
        local c = card(i)
        c.ver:SetText(e[1])
        c.date:SetText(e[2])
        c.title:SetText(e[3])
        local h = 30
        if #e[4] > 0 then
            c.body:SetText("- " .. table.concat(e[4], "\n- "))
            c.body:Show()
            h = 38 + c.body:GetStringHeight()
        else
            c.body:Hide()
        end
        c:SetHeight(h)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", f.content, "TOPLEFT", 0, -y)
        c:Show()
        y = y + h + GAP
    end
    f.content:SetHeight(y)
end

local function build()
    f = CreateFrame("Frame", "TemperedWorksChangelog", UIParent, "BackdropTemplate")
    f:SetSize(640, 440)
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG") -- above the settings window it is opened from
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    Theme.Surface(f, "bgTop", "gold")
    Theme.CloseOnEscape(f)
    f.title = Theme.CreateTitle(f, 18, "goldBright")
    f.title:SetPoint("TOPLEFT", 20, -16)
    f.title:SetText(L["What's new"])
    f.scroll = CreateFrame("ScrollFrame", nil, f)
    f.scroll:SetPoint("TOPLEFT", 20, -52)
    f.scroll:SetPoint("BOTTOMRIGHT", -20, 54)
    f.content = CreateFrame("Frame", nil, f.scroll)
    f.content:SetSize(CARD_W, 10)
    f.scroll:SetScrollChild(f.content)
    Theme.SmoothScroll(f.scroll, f.content, 40)
    f.close = Theme.CreateButton(f, 100, 26, L["Close"])
    f.close:SetPoint("BOTTOMRIGHT", -20, 16)
    f.close:SetScript("OnClick", function() f:Hide() end)
end

function CL.Show()
    if not f then build() end
    render()
    f.scroll:SetVerticalScroll(0)
    f:Show()
    f:Raise()
    if CW.db then CW.db.changelogSeen = CL.Version() end
end

function CL.Version()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return get and get(ADDON_NAME, "Version") or ""
end

--- At login: one toast when the addon was updated since the changelog was last read (not on a fresh install).
function CL.Maybe()
    local db, v = CW.db, CL.Version()
    if not db or v == "" or db.changelogSeen == v then return end
    if not db.onboarded then db.changelogSeen = v; return end -- first run: the welcome assistant comes first
    if CW.Toast then
        CW.Toast.Show({ key = "changelog", title = format(L["TemperedWorks updated to %s"], v), text = L["Click to read what's new."],
            duration = 12, onClick = CL.Show })
    end
end
