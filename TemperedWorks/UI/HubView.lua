local ADDON_NAME, CW = ...
local L = CW.L

-- Hub: primary professions (two large rows) and secondary professions (3-column grid).
-- Each card shows skill progress and the next step of the route, or a "Create route" call to action.
local Theme = CW.Theme
local Hub = {}
CW.HubView = Hub

local CreateFrame, ipairs, format, math_max, math_floor, math_min = CreateFrame, ipairs, string.format, math.max, math.floor, math.min
local PAD, GAP = 14, 10
local BIG_H, SMALL_H, COLS = 124, 104, 3

-- Tradeskill Heritage points: one at 150, 225 and 300 on each non-gathering primary profession
local HERITAGE = { 150, 225, 300 }
local HERITAGE_W = 190

local f, scroll, content
Hub.cards = { big = {}, small = {} }

----------------------------------------------------------------------
-- Text helpers
----------------------------------------------------------------------
local function countDone(ev)
    local done = 0
    for _, e in ipairs(ev.steps) do if e.status == "done" then done = done + 1 end end
    return done
end

local function nextStepText(ev)
    if not ev.route then return Theme.Hex("muted") .. L["No route yet - plan your leveling path in a few clicks."] end
    if #ev.steps == 0 then return Theme.Hex("muted") .. L["Route is empty - add your first step."] end
    local e = ev.steps[ev.active or 0]
    if not e then return Theme.Hex("done") .. L["Route complete!"] end
    if e.err then
        return format(L["%sNext|r  %s   %s%d -> %d|r   %sturns grey before the target|r"],
            Theme.Hex("muted"), e.name, Theme.Hex("gold"), e.fromSkill, e.targetSkill, Theme.Hex("remaining"))
    end
    return format(L["%sNext|r  %s   %s%d -> %d|r   %s%d %s|r"],
        Theme.Hex("muted"), e.name, Theme.Hex("gold"), math_max(ev.current, e.fromSkill), e.targetSkill,
        Theme.Hex("goldBright"), e.remaining or 0, (e.remaining or 0) == 1 and L["craft"] or L["crafts"])
end

----------------------------------------------------------------------
-- Cards
----------------------------------------------------------------------
local function gatherText(p, guide)
    local idx, range = CW.Gathering.GetCurrent(p.key, p.rank)
    if not idx then return Theme.Hex("done") .. L["Guide complete!"] end
    local names = {}
    for _, entry in ipairs(range.entries) do
        if p.rank >= entry.min then
            local name = entry.item and C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(entry.item)
            names[#names + 1] = name or entry.name
        end
    end
    local what = #names > 0 and table.concat(names, ", ") or "-"
    return format(L["%sNow|r  %s   %s%d - %d|r"], Theme.Hex("muted"), what, Theme.Hex("gold"), range.from, range.to)
end

-- AbandonSkill wants the index in the skills list (not the profession id): find it by name
local function abandonProfession(name, line)
    local function say(msg) print("|cffffd100TemperedWorks|r: " .. msg) end
    if not AbandonSkill then say(L["Abandon is not available on this client."]) return end
    -- retail-style clients: AbandonSkill takes the skill line id (what Blizzard's UNLEARN_SKILL popup passes)
    if not (GetNumSkillLines and GetSkillLineInfo) then
        local ok, err = pcall(AbandonSkill, line)
        if not ok then say(tostring(err)) end
        return
    end
    local want = strlower(name or "")
    for i = 1, GetNumSkillLines() do
        local skillName, isHeader = GetSkillLineInfo(i)
        if not isHeader and skillName and strlower(skillName) == want then
            local ok, err = pcall(AbandonSkill, i)
            if not ok then say(tostring(err)) end
            return
        end
    end
    say(format(L["Skill \"%s\" not found in the skills list."], name or "?"))
end

local function confirmAbandon(card)
    -- no AbandonSkill on this client: hand over to Blizzard's own "unlearn" popup, whose accept handler knows the right call
    if not AbandonSkill and StaticPopupDialogs and StaticPopupDialogs["UNLEARN_SKILL"] then
        StaticPopup_Show("UNLEARN_SKILL", card.profName, nil, card.key)
        return
    end
    StaticPopupDialogs["TEMPEREDWORKS_ABANDON_PROFESSION"] = StaticPopupDialogs["TEMPEREDWORKS_ABANDON_PROFESSION"] or {
        text = L["Abandon \"%s\"? Your skill and recipes will be lost."], button1 = YES, button2 = NO,
        timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function(_, data) abandonProfession(data.name, data.key) end,
    }
    StaticPopup_Show("TEMPEREDWORKS_ABANDON_PROFESSION", card.profName, nil, { name = card.profName, key = card.key })
end

local function createCard(parent, big)
    local card = CreateFrame("Button", nil, parent, "BackdropTemplate")
    card.big = big
    if not (Theme.ApplyMetalBanner(card) or Theme.ApplyBanner(card)) then
        Theme.ApplyBackdrop(card, "bgRow", "border")
        Theme.AddGradient(card, "bgTop", "bgRow")
    end

    local padX = big and 26 or 20
    -- the profession silhouette sits at the left (height * 0.72 wide): text starts after it
    local padL = card.banner and (big and 116 or 98) or padX
    card.name = Theme.CreateFontString(card, big and 18 or 14, "text")
    card.name:SetPoint("TOPLEFT", padL, big and -20 or -16)

    card.skill = Theme.CreateFontString(card, big and 14 or 12, "goldBright")
    if big then
        card.skill:SetPoint("TOPRIGHT", -padX, -22)
        card.skill:SetJustifyH("RIGHT")
    else
        card.skill:SetPoint("TOPLEFT", padL, -34)
    end

    card.bar = Theme.CreateProgressBar(card, big and 8 or 8, "gold")
    card.bar:SetPoint("TOPLEFT", padL, big and -50 or -56)
    card.bar:SetPoint("RIGHT", card, "RIGHT", -padX, 0)
    card.padX = padX

    if big then
        card.routeLine = Theme.CreateFontString(card, 11, "muted")
        card.routeLine:SetPoint("TOPLEFT", card.bar, "BOTTOMLEFT", 0, -8)
    end

    card.nextLine = Theme.CreateFontString(card, big and 12 or 10, "text")
    card.nextLine:SetWordWrap(false)
    card.nextLine:SetPoint("BOTTOMLEFT", padL, big and 18 or 16)
    card.nextLine:SetPoint("RIGHT", card, "RIGHT", -(padX + 60), 0)

    if big then
        -- right part of a crafting card: Heritage points, three diamonds in a staggered (quincunx) row under a title
        local h = CreateFrame("Frame", nil, card)
        h:SetWidth(HERITAGE_W)
        h:SetPoint("TOPRIGHT", -padX, -10)
        h:SetPoint("BOTTOMRIGHT", -padX, 10)
        h.sep = Theme.CreateDivider(h, "border")
        h.sep:SetWidth(1)
        h.sep:SetPoint("TOPLEFT", 0, -6); h.sep:SetPoint("BOTTOMLEFT", 0, 6)
        h.title = Theme.CreateFontString(h, 11, "muted")
        h.title:SetPoint("TOP", 0, -8)
        h.stars = {}
        for i = 1, #HERITAGE do
            -- quincunx: neighbours sit half a diamond apart both ways, so the points almost touch (1 and 3 high, 2 low)
            local t = Theme.CreateIcon(h, "heritage", 32)
            t:SetPoint("CENTER", h, "CENTER", (i - 2) * 17, i % 2 == 0 and -8.5 or 8.5)
            h.stars[i] = t
        end
        h:EnableMouse(true)
        h:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(L["Heritage points"])
            for i, need in ipairs(HERITAGE) do
                local ok = (card.rank or 0) >= need
                GameTooltip:AddLine(format(L["Skill %d"], need), ok and 0.3 or 0.7, ok and 1 or 0.7, ok and 0.3 or 0.7)
            end
            GameTooltip:Show()
        end)
        h:SetScript("OnLeave", function() GameTooltip:Hide() end)
        card.heritage = h
    end

    -- link the profession in chat (also Shift+click on the card)
    card.link = Theme.CreateButton(card, 24, 24, "")
    Theme.SetButtonIcon(card.link, "chat-icon", "", nil, 14)
    card.link:SetPoint("BOTTOMRIGHT", -(padX - 6), big and 12 or 10)
    card.link:SetScript("OnClick", function() if card.key then CW.Links.Send(card.key) end end)
    card.link:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L["Link in chat"])
        GameTooltip:AddLine(L["Shift + click the profession card does the same."], 0.8, 0.8, 0.8, true)
        if card.key and not CW.Links.Get(card.key) and CW.Links.Linkable(card.key) then
            GameTooltip:AddLine(L["Open this profession once, then you can link it."], 1, 0.82, 0.2, true)
        end
        GameTooltip:Show()
    end)
    card.link:HookScript("OnLeave", function() GameTooltip:Hide() end)

    -- abandon the profession (confirmation popup)
    card.abandon = Theme.CreateButton(card, 24, 24, "")
    Theme.SetButtonIcon(card.abandon, "common-icon-redx", "x", nil, 12)
    card.abandon:SetPoint("RIGHT", card.link, "LEFT", -4, 0)
    card.abandon:SetScript("OnClick", function() if card.profName then confirmAbandon(card) end end)
    card.abandon:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L["Abandon profession"])
        GameTooltip:Show()
    end)
    card.abandon:HookScript("OnLeave", function() GameTooltip:Hide() end)

    card:SetScript("OnEnter", function(self) Theme.SetBorderColor(self, "gold") end)
    card:SetScript("OnLeave", function(self) Theme.SetBorderColor(self, "border") end)
    -- one click: casts the profession (game window + ours); the card's own OnClick stays as the fallback
    card.opener = CW.Takeover.AttachOpener(card,
        function() CW.MainFrame:OpenProfession(card.key) end,
        function() if card.key then CW.Links.Send(card.key) end end)
    if card.heritage then card.heritage:SetFrameLevel(card.opener:GetFrameLevel() + 1) end
    card.link:SetFrameLevel(card.opener:GetFrameLevel() + 2)
    card.abandon:SetFrameLevel(card.opener:GetFrameLevel() + 2)
    card:SetScript("OnClick", function(self)
        if not self.key then return end
        if IsShiftKeyDown and IsShiftKeyDown() then CW.Links.Send(self.key) return end
        CW.MainFrame:OpenProfession(self.key)
    end)
    return card
end

local function bindCard(card, p, ev)
    card.key = p.key
    card.profName = p.name
    card.rank = p.rank
    card.opener:SetOpen(p.openSpell or p.name)
    card.link:SetShown(CW.Links.Linkable(p.key))
    card.link:SetAlpha(CW.Links.Get(p.key) and 1 or 0.45)
    Theme.SetBanner(card, p.key)
    card.name:SetText(p.name)
    card.skill:SetText(format("%d / %d", p.rank, p.max))
    card.bar:SetProgress(p.rank, p.max)
    local guide = CW.Gathering.Get(p.key)
    if card.heritage then
        local show, n = p.primary and not guide, 0
        card.heritage:SetShown(show)
        -- left part (general XP) stops before the Heritage part
        local inset = card.padX + (show and HERITAGE_W + 16 or 0)
        card.bar:SetPoint("RIGHT", card, "RIGHT", -inset, 0)
        card.skill:SetPoint("TOPRIGHT", -inset, -22)
        card.nextLine:SetPoint("RIGHT", card, "RIGHT", -(show and inset or card.padX + 60), 0)
        local t = Theme.BannerRGB(p.key)
        for i, need in ipairs(HERITAGE) do
            local on = p.rank >= need
            n = n + (on and 1 or 0)
            local st = card.heritage.stars[i]
            -- earned: the grey diamond tinted with the card's colour (lightened); not yet: dark grey
            if on then st:SetVertexColor(math_min(1, t[1] / 255 + 0.35), math_min(1, t[2] / 255 + 0.35), math_min(1, t[3] / 255 + 0.35), 1)
            else st:SetVertexColor(0.3, 0.3, 0.32, 0.8) end
        end
        card.heritage.title:SetText(format("%s  %s%d/3|r", L["Heritage points"], Theme.Hex("gold"), n))
    end
    card.nextLine:SetText(guide and gatherText(p, guide) or nextStepText(ev))
    if card.routeLine then
        if guide then
            card.routeLine:SetText(format(L["%s - guide by skill range"], guide.title))
        elseif ev.route and #ev.steps > 0 then
            card.routeLine:SetText(format(L["Route: %d / %d steps done"], countDone(ev), #ev.steps))
        elseif ev.route then
            card.routeLine:SetText(L["Route: no steps"])
        else
            card.routeLine:SetText("")
        end
    end
    card:Show()
end

----------------------------------------------------------------------
-- Layout
----------------------------------------------------------------------
function Hub:Layout()
    if not content then return end
    local W = math_max(300, scroll:GetWidth())
    content:SetWidth(W)
    local y = 0

    local function placeSection(label, line, hasAny)
        label:SetShown(hasAny); line:SetShown(hasAny)
        if hasAny then
            label:ClearAllPoints()
            label:SetPoint("TOPLEFT", PAD, -(y + 4))
            y = y + 24
        end
    end

    placeSection(self.primaryLabel, self.primaryLine, #self.bigList > 0)
    for i, card in ipairs(self.bigList) do
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", PAD, -y)
        card:SetPoint("TOPRIGHT", -PAD, -y)
        card:SetHeight(BIG_H)
        y = y + BIG_H + GAP
    end

    if #self.smallList > 0 then y = y + 6 end
    placeSection(self.secondaryLabel, self.secondaryLine, #self.smallList > 0)
    local colW = math_floor((W - PAD * 2 - GAP * (COLS - 1)) / COLS)
    for i, card in ipairs(self.smallList) do
        local col, row = (i - 1) % COLS, math_floor((i - 1) / COLS)
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", PAD + col * (colW + GAP), -(y + row * (SMALL_H + GAP)))
        card:SetSize(colW, SMALL_H)
    end
    if #self.smallList > 0 then y = y + math.ceil(#self.smallList / COLS) * (SMALL_H + GAP) end
    content:SetHeight(math_max(1, y + PAD))
end

----------------------------------------------------------------------
-- View
----------------------------------------------------------------------
function Hub:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    scroll = CreateFrame("ScrollFrame", nil, f)
    scroll:SetPoint("TOPLEFT", 0, -10)
    scroll:SetPoint("BOTTOMRIGHT", 0, 0)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function() Hub:Layout() end)
    scroll:EnableMouseWheel(true)
    Theme.SmoothScroll(scroll, content, 60)

    self.primaryLabel, self.primaryLine = Theme.CreateSectionLabel(content, L["Primary professions"])
    self.secondaryLabel, self.secondaryLine = Theme.CreateSectionLabel(content, L["Secondary professions"])
    self.bigList, self.smallList = {}, {}

    self.empty = Theme.CreateFontString(f, 13, "muted")
    self.empty:SetPoint("CENTER", 0, 20)
    self.empty:SetText(L["No profession learned yet."])
    self.empty:Hide()
    return f
end

function Hub:Show() CW.MainFrame:SetTitle("TemperedWorks"); scroll:SetVerticalScroll(0); self:Refresh() end

function Hub:Refresh()
    local RM = CW.RouteManager
    local profs = RM:GetProfessions()
    self.empty:SetShown(#profs == 0)
    self.bigList, self.smallList = {}, {}
    local nb, ns = 0, 0
    for _, p in ipairs(profs) do
        local ev = RM:Evaluate(p.key)
        local card
        if p.primary then
            nb = nb + 1
            card = Hub.cards.big[nb] or createCard(content, true)
            Hub.cards.big[nb] = card
            self.bigList[#self.bigList + 1] = card
        else
            ns = ns + 1
            card = Hub.cards.small[ns] or createCard(content, false)
            Hub.cards.small[ns] = card
            self.smallList[#self.smallList + 1] = card
        end
        bindCard(card, p, ev)
    end
    for i = nb + 1, #Hub.cards.big do Hub.cards.big[i]:Hide() end
    for i = ns + 1, #Hub.cards.small do Hub.cards.small[i]:Hide() end
    self:Layout()
end
