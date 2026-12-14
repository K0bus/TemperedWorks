local ADDON_NAME, CW = ...
local L = CW.L

-- Fishing panel (HUD widget "fishing", shown in fishing mode) and the small zone widget ("fishingCompact").
-- One column, lots of air, one accent: zone and clock, skill bar, catch chance, the fish of the place, the session.
-- Everything is read from CW.Fishing twice a second while a widget is shown; nothing is drawn while both are hidden.
local Theme, HUD, FD = CW.Theme, CW.HUD, CW.FishingData
local floor, max, min = math.floor, math.max, math.min
local format = string.format

local V = {}
CW.FishingView = V

local W, PAD, ROW = 300, 14, 18
local ROWS_TOP = 182 -- top of the fish rows, under the lure line and the chance
local LURE_BTN, MAX_LURES = 22, 4

local function pct(p) return p and format("%d%%", floor(p * 100 + 0.5)) or "?" end
local function dur(mins)
    if mins >= 60 then return format(L["%dh%02d"], floor(mins / 60), mins % 60) end
    return format(L["%d min"], mins)
end
local function waitText(mins) return mins and format(L["in %s"], dur(mins)) or "" end

local function itemInfo(id)
    local name, quality, icon
    if C_Item and C_Item.GetItemInfo then
        local n, _, q, _, _, _, _, _, _, tex = C_Item.GetItemInfo(id)
        name, quality, icon = n, q, tex
    end
    if not icon and C_Item and C_Item.GetItemIconByID then icon = C_Item.GetItemIconByID(id) end
    return name, quality, icon
end

local function qualityRGB(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c then return c.r, c.g, c.b end
    return Theme.Color("text")
end

V.ItemInfo, V.QualityRGB = itemInfo, qualityRGB

----------------------------------------------------------------------
-- Build
----------------------------------------------------------------------
local function fs(parent, size, color, justify)
    local f = Theme.CreateFontString(parent, size, color)
    if justify then f:SetJustifyH(justify) end
    f:SetWordWrap(false)
    return f
end

local function newRow(f, i)
    local r = CreateFrame("Frame", nil, f)
    r:SetHeight(ROW)
    r:SetPoint("TOPLEFT", f.rowsTop, "BOTTOMLEFT", 0, -(i - 1) * ROW - 4)
    r:SetPoint("RIGHT", f, "RIGHT", -PAD, 0)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(14, 14)
    r.icon:SetPoint("LEFT", 0, 0)
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.dot = r:CreateTexture(nil, "OVERLAY")
    r.dot:SetSize(4, 4)
    r.dot:SetColorTexture(Theme.Color("goldBright"))
    r.dot:SetPoint("TOPRIGHT", r.icon, "TOPRIGHT", 2, 2)
    r.share = fs(r, 11, "muted", "RIGHT")
    r.share:SetPoint("RIGHT", 0, 0)
    r.share:SetWidth(54)
    r.count = fs(r, 11, "sand", "RIGHT")
    r.count:SetPoint("RIGHT", r.share, "LEFT", -6, 0)
    r.count:SetWidth(30)
    r.name = fs(r, 12, "text")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
    r.name:SetPoint("RIGHT", r.count, "LEFT", -6, 0)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        if not self.id then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) end
        if self.hint then GameTooltip:AddLine(self.hint, Theme.Color("muted")) end
        local M = V.M
        local uses = M and M.CookingUses(self.id)
        for i = 1, min(3, uses and #uses or 0) do
            local name = M.RecipeName(uses[i].id)
            if name then GameTooltip:AddLine(format(L["Cooking: %s (%d)"], name, uses[i].low), Theme.Color("sand")) end
        end
        local SL = CW.ShoppingList
        local ah = SL and SL.GetAHPrice and SL.GetAHPrice(self.id)
        if ah and M then GameTooltip:AddLine(format(L["Auction: %s"], M.Money(ah)), Theme.Color("text")) end
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.rows[i] = r
    return r
end

local function stat(f, col, line)
    local c = CreateFrame("Frame", nil, f)
    c:SetSize((W - 2 * PAD) / 3, 30)
    c:SetPoint("TOPLEFT", f.statsTop, "BOTTOMLEFT", (col - 1) * (W - 2 * PAD) / 3, -(line - 1) * 34 - 8)
    c.value = fs(c, 14, "sand")
    c.value:SetPoint("TOPLEFT", 0, 0)
    c.value:SetPoint("RIGHT", -4, 0)
    c.label = fs(c, 9, "muted")
    c.label:SetPoint("TOPLEFT", c.value, "BOTTOMLEFT", 0, -2)
    c.label:SetPoint("RIGHT", -4, 0)
    -- hovering a number explains it
    c:EnableMouse(true)
    c:SetScript("OnEnter", function(self)
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(self.label:GetText() or "", Theme.Color("goldBright"))
        GameTooltip:AddLine(self.tip, Theme.Color("text"))
        if self.tip2 then GameTooltip:AddLine(self.tip2, Theme.Color("muted")) end
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return c
end

function V:BuildPanel()
    if self.panel then return self.panel end
    local f = HUD.Create("fishing", { w = W, h = 420, point = "RIGHT", x = -60, y = 40, label = L["Fishing panel"] })
    f.rows = {}
    -- header: zone and clock
    f.zone = Theme.CreateTitle(f, 17, "sand")
    f.zone:SetPoint("TOPLEFT", PAD, -PAD)
    f.zone:SetWordWrap(false)
    f.clock = fs(f, 13, "text", "RIGHT")
    f.clock:SetPoint("TOPRIGHT", -PAD, -PAD - 2)
    f.dayIcon = Theme.CreateIcon(f, "sun", 13, "gold")
    f.dayIcon:SetPoint("RIGHT", f.clock, "LEFT", -5, 0)
    f.zone:SetPoint("RIGHT", f.dayIcon, "LEFT", -8, 0)
    f.sub = fs(f, 11, "muted")
    f.sub:SetPoint("TOPLEFT", f.zone, "BOTTOMLEFT", 0, -3)
    f.contest = fs(f, 10, "goldBright", "RIGHT")
    f.contest:SetPoint("TOPRIGHT", f.clock, "BOTTOMRIGHT", 0, -5)
    f.sub:SetPoint("RIGHT", f.contest, "LEFT", -8, 0)
    local d1 = Theme.CreateDivider(f)
    d1:SetPoint("TOPLEFT", PAD, -56); d1:SetPoint("TOPRIGHT", -PAD, -56)
    -- skill
    f.skillLabel = fs(f, 10, "muted")
    f.skillLabel:SetPoint("TOPLEFT", PAD, -66)
    f.skillLabel:SetText(CW.Upper(L["Fishing"]))
    f.skill = fs(f, 12, "sand", "RIGHT")
    f.skill:SetPoint("TOPRIGHT", -PAD, -64)
    f.bar = Theme.CreateProgressBar(f, 8, "gold")
    f.bar:SetPoint("TOPLEFT", PAD, -82); f.bar:SetPoint("TOPRIGHT", -PAD, -82)
    V:BuildSkillFx(f)
    f.bonus = fs(f, 10, "muted")
    f.bonus:SetPoint("TOPLEFT", PAD, -102)
    f.bonus:SetWidth(W - 2 * PAD)
    f.lures = {}
    for i = 1, MAX_LURES do f.lures[i] = V:LureButton(f, i) end
    -- catch chance
    f.chance = fs(f, 24, "green")
    f.chance:SetFont(STANDARD_TEXT_FONT, 24, "")
    f.chance:SetPoint("TOPLEFT", PAD, -124)
    f.chanceText = fs(f, 11, "text")
    f.chanceText:SetPoint("TOPLEFT", PAD + 74, -124); f.chanceText:SetPoint("RIGHT", -PAD, 0)
    f.chanceNote = fs(f, 10, "muted")
    f.chanceNote:SetPoint("TOPLEFT", f.chanceText, "BOTTOMLEFT", 0, -3); f.chanceNote:SetPoint("RIGHT", -PAD, 0)
    local d2 = Theme.CreateDivider(f)
    d2:SetPoint("TOPLEFT", PAD, -158); d2:SetPoint("TOPRIGHT", -PAD, -158)
    -- fish
    f.fishLabel = fs(f, 10, "muted")
    f.fishLabel:SetPoint("TOPLEFT", PAD, -168)
    f.fishLabel:SetText(CW.Upper(L["Catches here"]))
    f.collect = fs(f, 10, "muted", "RIGHT")
    f.collect:SetPoint("TOPRIGHT", -PAD, -168)
    f.rowsTop = CreateFrame("Frame", nil, f)
    f.rowsTop:SetSize(1, 1)
    f.rowsTop:SetPoint("TOPLEFT", PAD, -(ROWS_TOP - 2))
    f.empty = fs(f, 11, "muted")
    f.empty:SetPoint("TOPLEFT", f.rowsTop, "BOTTOMLEFT", 0, -6)
    f.empty:SetText(L["No catch known here yet."])
    -- session (placed under the rows in Layout)
    f.d3 = Theme.CreateDivider(f)
    f.statsLabel = fs(f, 10, "muted")
    f.statsLabel:SetText(CW.Upper(L["Session"]))
    f.statsTop = CreateFrame("Frame", nil, f)
    f.statsTop:SetSize(1, 1)
    f.stats = { stat(f, 1, 1), stat(f, 2, 1), stat(f, 3, 1), stat(f, 1, 2), stat(f, 2, 2), stat(f, 3, 2) }
    local labels = { L["Time"], L["Catches"], L["Catches / hour"], L["Value"], L["Gold / hour"], L["Skill points"] }
    local tips = { L["Time spent fishing in this session (pauses over a minute do not count)."],
        L["Fish caught. When some got away: caught / casts."],
        L["Catches per hour of fishing, at this pace."],
        L["What the session's catches are worth: auction price (Auctionator), else the vendor price."],
        L["The session's value per hour of fishing."],
        L["Fishing points gained this session."] }
    for i, c in ipairs(f.stats) do c.label:SetText(CW.Upper(labels[i])); c.tip = tips[i] end
    -- footer
    f.d4 = Theme.CreateDivider(f)
    f.hint = fs(f, 10, "muted")
    f.leave = Theme.CreateButton(f, 64, 20, L["Leave"])
    f.leave:SetPoint("BOTTOMRIGHT", -PAD, PAD - 4)
    f.leave:SetScript("OnClick", function() if CW.FishingMode then CW.FishingMode:Leave("manual") end end)
    f.journal = Theme.CreateButton(f, 64, 20, L["Journal"])
    f.journal:SetWidth(max(64, floor((f.journal.text:GetStringWidth() or 0) + 20)))
    f.journal:SetPoint("RIGHT", f.leave, "LEFT", -6, 0)
    f.journal:SetScript("OnClick", function() if CW.FishingJournal then CW.FishingJournal:Toggle() end end)
    f.hint:SetPoint("LEFT", f, "BOTTOMLEFT", PAD, PAD + 6)
    f.hint:SetPoint("RIGHT", f.journal, "LEFT", -8, 0)
    -- flash on a rare catch (above the content)
    local over = CreateFrame("Frame", nil, f)
    over:SetAllPoints()
    over:SetFrameLevel(f:GetFrameLevel() + 15)
    f.flash = over:CreateTexture(nil, "OVERLAY")
    f.flash:SetAllPoints()
    f.flash:SetColorTexture(Theme.Color("goldBright"))
    f.flash:SetAlpha(0)
    local ag = f.flash:CreateAnimationGroup()
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(0.28); a:SetToAlpha(0); a:SetDuration(1.2); a:SetSmoothing("OUT")
    f.flashAnim = ag
    f.toast = fs(over, 12, "goldBright", "CENTER")
    f.toast:SetPoint("BOTTOM", f, "TOP", 0, 6)
    -- last catch, above the alert line
    f.catch = fs(over, 13, "text", "CENTER")
    f.catch:SetPoint("BOTTOM", f.toast, "TOP", 0, 4)
    -- cast bar: a thin line under the panel while the line is out, with the seconds left
    local cb = CreateFrame("Frame", nil, f)
    cb:SetHeight(16)
    cb:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -6)
    cb:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -6)
    cb.track = cb:CreateTexture(nil, "BACKGROUND")
    cb.track:SetTexture(Theme.WHITE)
    cb.track:SetVertexColor(Theme.Color("border"))
    cb.track:SetHeight(3)
    cb.track:SetPoint("TOPLEFT", 0, 0); cb.track:SetPoint("TOPRIGHT", 0, 0)
    cb.fill = cb:CreateTexture(nil, "ARTWORK")
    cb.fill:SetTexture(Theme.WHITE)
    cb.fill:SetVertexColor(Theme.Color("gold"))
    cb.fill:SetHeight(3)
    cb.fill:SetPoint("TOPLEFT", 0, 0)
    cb.label = fs(cb, 10, "muted")
    cb.label:SetPoint("TOPLEFT", 0, -6)
    cb.time = fs(cb, 10, "text", "RIGHT")
    cb.time:SetPoint("TOPRIGHT", 0, -6)
    cb:SetScript("OnUpdate", function(bar) V:UpdateCastBar(bar) end)
    cb:Hide()
    f.castBar = cb
    f:Hide()
    self.panel = f
    return f
end

function V:BuildCompact()
    if self.compact then return self.compact end
    local f = HUD.Create("fishingCompact", { w = 220, h = 40, point = "TOP", x = 0, y = -120, label = L["Fishing: zone"] })
    f.icon = Theme.CreateIcon(f, "fish", 18, "gold")
    f.icon:SetPoint("LEFT", 10, 0)
    f.line1 = fs(f, 12, "sand")
    f.line1:SetPoint("TOPLEFT", f.icon, "TOPRIGHT", 8, 6); f.line1:SetPoint("RIGHT", -10, 0)
    f.line2 = fs(f, 11, "muted")
    f.line2:SetPoint("TOPLEFT", f.line1, "BOTTOMLEFT", 0, -2); f.line2:SetPoint("RIGHT", -10, 0)
    f:Hide()
    self.compact = f
    return f
end

----------------------------------------------------------------------
-- Fill
----------------------------------------------------------------------
function V:Layout(f, nRows)
    local top = ROWS_TOP + max(1, nRows) * ROW + 10
    f.d3:ClearAllPoints()
    f.d3:SetPoint("TOPLEFT", PAD, -top); f.d3:SetPoint("TOPRIGHT", -PAD, -top)
    f.statsLabel:ClearAllPoints()
    f.statsLabel:SetPoint("TOPLEFT", PAD, -top - 10)
    f.statsTop:ClearAllPoints()
    f.statsTop:SetPoint("TOPLEFT", PAD, -top - 20)
    local bottom = top + 20 + 8 + 2 * 34 + 6
    f.d4:ClearAllPoints()
    f.d4:SetPoint("TOPLEFT", PAD, -bottom); f.d4:SetPoint("TOPRIGHT", -PAD, -bottom)
    f:SetHeight(bottom + 34)
end

function V:FillPanel(M)
    local f = self.panel
    local st = M:ZoneState()
    local h, m = M:Clock()
    local db = M.db
    -- header
    f.zone:SetText(st.zone ~= "" and st.zone or L["Unknown zone"])
    f.sub:SetText(st.sub or "")
    f.clock:SetText(format("%02d:%02d", h, m))
    local day = h >= 6 and h < 18
    f.dayIcon:SetTexture(Theme.IconPath(day and "sun" or "moon"))
    local _, _, _, wday = M:Clock()
    local cs, cm = FD.Contest(wday, h, m)
    if db.contest and cs == "on" then f.contest:SetText(format(L["Contest: %s left"], dur(cm)))
    elseif db.contest and cs == "soon" and cm <= 180 then f.contest:SetText(format(L["Contest %s"], waitText(cm)))
    else f.contest:SetText("") end
    -- skill
    local sk = st.skill
    if sk then
        f.skill:SetText(sk.mod ~= 0 and format("%d %s+%d|r / %d", sk.rank, Theme.Hex("muted"), sk.mod, sk.max) or format("%d / %d", sk.rank, sk.max))
        if not self.barAnim then f.bar:SetProgress(sk.rank, max(1, sk.max)) end
        local parts = {}
        local pole, isPole = M.Pole()
        if isPole then parts[#parts + 1] = FD.POLES[pole] and FD.POLES[pole] > 0 and format(L["Pole +%d"], FD.POLES[pole]) or L["Fishing pole"] end
        local lure = M.LureLeft()
        if lure then
            parts[#parts + 1] = (lure < 60 and Theme.Hex("orange") or Theme.Hex("green")) .. format(L["Lure %s"], FD.Clock(lure)) .. "|r"
        elseif isPole and not M:LureUseful() then
            parts[#parts + 1] = Theme.Hex("green") .. L["100 % here: no lure needed"] .. "|r"
        elseif isPole then
            parts[#parts + 1] = Theme.Hex("orange") .. L["No lure"] .. "|r"
        end
        if not isPole then parts[#parts + 1] = L["No fishing pole in hand"] end
        f.bonus:SetText(table.concat(parts, "  ·  "))
        self:FillLures(f, M, sk, isPole)
    else
        f.skill:SetText("-")
        f.bar:SetProgress(0, 1)
        f.bonus:SetText(L["Fishing is not learned"])
        self:FillLures(f, M, nil, false)
    end
    -- chance
    f.chance:SetText(st.chance and pct(st.chance) or "?")
    f.chance:SetTextColor(Theme.Color(FD.ChanceColor(st.chance)))
    if st.full then
        f.chanceText:SetText(format(st.learned and L["Zone %d (learned) · min %d"] or L["Zone %d · min %d"], st.full, st.min))
    else
        f.chanceText:SetText(L["Zone threshold unknown"])
    end
    local sure = {}
    if sk and st.chance and st.chance < 1 then
        for _, map in ipairs(FD.SureZones(sk.eff, 2, { [st.map or 0] = true })) do sure[#sure + 1] = M.MapName(map) end
    end
    if st.observed then f.chanceNote:SetText(format(L["Observed %s over %d casts"], pct(st.observed), st.casts))
    elseif #sure > 0 then f.chanceNote:SetText(format(L["Sure catches: %s"], table.concat(sure, ", ")))
    elseif st.chance and st.chance <= 0 then f.chanceNote:SetText(L["Too low: only junk comes up here"])
    else f.chanceNote:SetText(L["Estimate, refined by your casts"]) end
    -- fish
    local list = M:FishList(st, db.rows or 8)
    local have, total = M:Collection(st.data)
    f.collect:SetText(total > 0 and format(L["Collected %d/%d"], have, total) or "")
    for i, e in ipairs(list) do
        local r = f.rows[i] or newRow(f, i)
        local name, q, icon = itemInfo(e.id)
        r.id = e.id
        r.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        r.name:SetText(name or ("#" .. e.id))
        r.name:SetTextColor(qualityRGB(q))
        r.dot:SetShown(e.new)
        r.count:SetText(e.session > 0 and ("×" .. e.session) or "")
        r.hint = nil
        if e.window == "none" then
            r.share:SetText(waitText(e.wait))
            r:SetAlpha(0.45)
            r.hint = e.wait and format(L["Not biting now: back %s."], waitText(e.wait)) or L["Out of season."]
        else
            r.share:SetText(e.share and pct(e.share) or (e.window == "peak" and L["now"] or ""))
            r:SetAlpha(1)
            if e.window == "peak" then r.hint = L["Best time for this fish."] elseif e.window == "low" then r.hint = L["Bites, but rarely at this hour."] end
        end
        r:Show()
    end
    for i = #list + 1, #f.rows do f.rows[i]:Hide() end
    f.empty:SetShown(#list == 0)
    self:Layout(f, #list)
    -- session
    local s = M.cdb.session
    local S = f.stats
    if s then
        local ch, vh = FD.Rates(s)
        S[1].value:SetText(FD.Clock(s.active))
        S[2].value:SetText(s.escapes > 0 and format("%d %s/ %d|r", s.catches, Theme.Hex("muted"), s.casts) or tostring(s.catches))
        S[3].value:SetText(ch and format("%d", floor(ch + 0.5)) or "-")
        S[4].value:SetText(M.Money(s.value))
        S[5].value:SetText(vh and M.Money(vh) or "-")
        local pts = (s.skillNow or 0) - (s.skillStart or 0)
        local atMax = sk and sk.max > 0 and sk.rank >= sk.max
        S[6].value:SetText(atMax and L["max"] or format("+%d", pts))
        local eta = FD.NextPointETA(s, s.sinceUp)
        S[6].tip2 = atMax and L["Your fishing is at the maximum of your rank: learn the next one from a trainer."]
            or (eta and format(L["Next point in about %s, at the pace of your last points."], FD.Clock(eta))
            or L["The time to the next point shows once you gained a point in this session."])
    else
        for i = 1, 6 do S[i].value:SetText("-") end
    end
    -- footer: the key that fishes
    local key = db.oneKey and CW.FishingButton and CW.FishingButton.BoundKey()
    local mk = db.oneKey and db.modeKey ~= "" and db.modeKey:upper() or nil
    if key or mk then f.hint:SetText(format(L["%s: cast, then hook"], key or mk))
    elseif db.oneKey then f.hint:SetText(Theme.Hex("orange") .. L["No fishing key: Key Bindings > AddOns > TemperedWorks"] .. "|r")
    else f.hint:SetText("") end
end

function V:FillCompact(M)
    local f = self.compact
    local st = M:ZoneState()
    f.line1:SetText(st.full and format(L["%s · zone %d"], st.zone, st.full) or st.zone)
    local sk = st.skill
    if sk and st.chance then
        f.line2:SetText(format(L["Skill %d · catch %s"], sk.eff, pct(st.chance)))
        f.line2:SetTextColor(Theme.Color(FD.ChanceColor(st.chance)))
    else
        f.line2:SetText(sk and format(L["Skill %d"], sk.eff) or L["Fishing is not learned"])
        f.line2:SetTextColor(Theme.Color("muted"))
    end
end

----------------------------------------------------------------------
-- Visibility of the two widgets
----------------------------------------------------------------------
function V:Build(M)
    self.M = M
    self:BuildPanel()
    self:BuildCompact()
    self:HookMap()
    self:Apply()
    if not self.ticker and C_Timer and C_Timer.NewTicker then
        self.ticker = C_Timer.NewTicker(0.5, CW.Modules.Wrap("Fishing panel", function() V:Refresh() end))
    end
end

function V:Apply()
    local M = self.M
    if not (M and self.panel) then return end
    HUD.SetOpacity(self.panel, (M.db.opacity or 85) / 100)
    HUD.SetOpacity(self.compact, (M.db.opacity or 85) / 100)
    self:Refresh()
end

function V:SetMode(on)
    self.mode = on and true or false
    self:Refresh()
end

function V:WantPanel(M)
    return M.enabled and M.db.panel and (self.mode or HUD.editing) and true or false
end

function V:WantCompact(M)
    if not M.enabled or self.mode then return false end
    if HUD.editing then return true end
    local c = M.db.compact
    if c == "always" then return M:Skill() ~= nil end
    if c == "pole" then local _, isPole = M.Pole(); return isPole end
    return false
end

function V:Refresh()
    local M = self.M
    if not (M and self.panel) then return end
    local wantP, wantC = self:WantPanel(M), self:WantCompact(M)
    -- the panel holds secure lure buttons: no show / hide / resize of it in a fight (fishing mode ends before one)
    local combat = InCombatLockdown and InCombatLockdown()
    if not combat then
        if wantP then self:FillPanel(M) end
        if wantP ~= self.panel:IsShown() then self.panel:SetShown(wantP) end
    end
    if wantC then self:FillCompact(M) end
    if wantC ~= self.compact:IsShown() then self.compact:SetShown(wantC) end
    self:SyncCastBar(M)
end

function V:HideAll()
    if self.panel then self.panel:Hide() end
    if self.compact then self.compact:Hide() end
end

----------------------------------------------------------------------
-- Lures: the ones you carry, right of the lure line; a click puts it on the pole (a secure macro: /use lure, /use 16).
-- Attributes and visibility only change out of combat (fishing mode never runs in a fight).
----------------------------------------------------------------------
function V:LureButton(f, i)
    local b = CreateFrame("Button", nil, f, "SecureActionButtonTemplate")
    b:SetSize(LURE_BTN, LURE_BTN)
    b:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD - (i - 1) * (LURE_BTN + 4), -96)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.edge = Theme.CreateDivider(b, "gold") -- a thin gold line under the best one
    b.edge:ClearAllPoints()
    b.edge:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -1); b.edge:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -1)
    b.count = fs(b, 10, "white", "RIGHT")
    b.count:SetPoint("BOTTOMRIGHT", 1, -1)
    b.count:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    b:SetScript("OnEnter", function(self)
        if not self.id then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        if GameTooltip.SetItemByID then GameTooltip:SetItemByID(self.id) end
        GameTooltip:AddLine(self.note or "", Theme.Color(self.usable and "green" or "orange"))
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("PreClick", function(self) if self.usable and V.M then V.M.lureOnBonus = self.bonus end end)
    b:Hide()
    return b
end

--- Pure: the lures to offer from `bag` (id -> count): { id, count, bonus, min, usable }, best usable first, at most `n`.
function V.LureChoices(bag, skill, n)
    local out = {}
    for id, c in pairs(bag) do
        local l = FD.LURES[id]
        if l then out[#out + 1] = { id = id, count = c, bonus = l[1], min = l[2], usable = (skill or 0) >= l[2] } end
    end
    table.sort(out, function(a, b)
        if a.usable ~= b.usable then return a.usable end
        if a.bonus ~= b.bonus then return a.bonus > b.bonus end
        return a.id < b.id
    end)
    while #out > (n or MAX_LURES) do table.remove(out) end
    return out
end

function V:FillLures(f, M, sk, isPole)
    local combat = InCombatLockdown and InCombatLockdown()
    local list = (M.db.lureBar and isPole) and V.LureChoices(M.BagCounts(FD.LURES), sk and sk.rank or 0, MAX_LURES) or {}
    local needed = M:LureUseful()
    for i, b in ipairs(f.lures) do
        local e = list[i]
        if e then
            local _, _, icon = itemInfo(e.id)
            b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            local usable = e.usable and needed
            b.icon:SetDesaturated(not usable)
            b.count:SetText(e.count > 1 and e.count or "")
            b.edge:SetShown(i == 1 and usable)
            b.usable, b.bonus = usable, e.bonus
            b.note = (not needed and e.usable) and L["You already catch 100 % here: no lure needed."]
                or (e.usable and format(L["+%d fishing for 10 min. Click to put it on your pole."], e.bonus))
                or format(L["Needs fishing %d."], e.min)
            if not combat and b.id ~= e.id or (not combat and b.wasUsable ~= usable) then
                b.id, b.wasUsable = e.id, usable
                if usable then
                    b:SetAttribute("type", "macro")
                    b:SetAttribute("macrotext", "/use item:" .. e.id .. "\n/use 16")
                else
                    b:SetAttribute("type", nil)
                end
            end
            if not combat and not b:IsShown() then b:Show() end
        elseif not combat and b:IsShown() then
            b.id = nil
            b:Hide()
        end
    end
    f.bonus:SetWidth(W - 2 * PAD - #list * (LURE_BTN + 4))
end

--- Lure running out (`gone` = false, 30 s left) or gone: a flash, a line above the panel, a sound.
function V:LureAlert(gone)
    local f = self.panel
    if not (f and f:IsShown()) then return end
    local M = self.M
    local bag = M and M.BagCounts(FD.LURES) or {}
    local text = gone and L["Lure gone"] or L["Lure ends in 30 s"]
    if next(bag) and M.db.autoLure and M.db.oneKey then text = text .. " · " .. L["the fishing key puts a new one on"] end
    f.toast:SetText(text)
    f.flashAnim:Stop(); f.flashAnim:Play()
    if PlaySound then PlaySound((SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959) end
    if C_Timer then C_Timer.After(5, function() if f.toast:GetText() == text then f.toast:SetText("") end end) end
end

----------------------------------------------------------------------
-- Skill-up: the bar fills to the new rank with an ease-out, a gold glow flashes over it, a light sweeps across and
-- "+1" rises next to the rank. Everything is a texture or a font string animated by the game (no art file).
----------------------------------------------------------------------
--- Pure: ease-out cubic, t in 0..1.
function V.Ease(t)
    t = math.min(1, math.max(0, t))
    return 1 - (1 - t) ^ 3
end

--- Pure: the value the bar shows `elapsed` seconds into an animation { from, to, dur }; and whether it is over.
function V.BarValue(a, elapsed)
    local t = a.dur > 0 and elapsed / a.dur or 1
    return a.from + (a.to - a.from) * V.Ease(t), t >= 1
end

local BAR_TIME = 0.9

function V:BuildSkillFx(f)
    local fx = CreateFrame("Frame", nil, f)
    fx:SetPoint("TOPLEFT", f.bar, "TOPLEFT", -4, 4)
    fx:SetPoint("BOTTOMRIGHT", f.bar, "BOTTOMRIGHT", 4, -4)
    fx:SetFrameLevel(f.bar:GetFrameLevel() + 3)
    -- glow over the whole bar
    fx.glow = fx:CreateTexture(nil, "OVERLAY")
    fx.glow:SetAllPoints()
    fx.glow:SetTexture(Theme.WHITE)
    fx.glow:SetVertexColor(Theme.Color("goldBright"))
    fx.glow:SetBlendMode("ADD")
    fx.glow:SetAlpha(0)
    local g = fx.glow:CreateAnimationGroup()
    local a1 = g:CreateAnimation("Alpha"); a1:SetFromAlpha(0); a1:SetToAlpha(0.5); a1:SetDuration(0.15); a1:SetOrder(1)
    local a2 = g:CreateAnimation("Alpha"); a2:SetFromAlpha(0.5); a2:SetToAlpha(0); a2:SetDuration(1.1); a2:SetOrder(2); a2:SetSmoothing("OUT")
    fx.glowAnim = g
    -- light sweeping left to right
    fx.sheen = fx:CreateTexture(nil, "OVERLAY")
    fx.sheen:SetTexture(Theme.WHITE)
    fx.sheen:SetVertexColor(Theme.Color("white"))
    fx.sheen:SetBlendMode("ADD")
    fx.sheen:SetWidth(18)
    fx.sheen:SetPoint("TOPLEFT", f.bar, "TOPLEFT", 0, 0)
    fx.sheen:SetPoint("BOTTOMLEFT", f.bar, "BOTTOMLEFT", 0, 0)
    fx.sheen:SetAlpha(0)
    local sg = fx.sheen:CreateAnimationGroup()
    local sa = sg:CreateAnimation("Alpha"); sa:SetFromAlpha(0.55); sa:SetToAlpha(0.55); sa:SetDuration(BAR_TIME)
    fx.sheenMove = sg:CreateAnimation("Translation"); fx.sheenMove:SetDuration(BAR_TIME); fx.sheenMove:SetSmoothing("IN_OUT")
    local sf = sg:CreateAnimation("Alpha"); sf:SetFromAlpha(0.55); sf:SetToAlpha(0); sf:SetStartDelay(BAR_TIME - 0.25); sf:SetDuration(0.25)
    fx.sheenAnim = sg
    -- "+1" rising next to the rank
    fx.plus = Theme.CreateFontString(fx, 13, "goldBright")
    fx.plus:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
    fx.plus:SetPoint("RIGHT", f.skill, "LEFT", -8, 0)
    fx.plus:SetAlpha(0)
    local pg = fx.plus:CreateAnimationGroup()
    local p1 = pg:CreateAnimation("Alpha"); p1:SetFromAlpha(0); p1:SetToAlpha(1); p1:SetDuration(0.15); p1:SetOrder(1)
    local pm = pg:CreateAnimation("Translation"); pm:SetOffset(0, 14); pm:SetDuration(1.4); pm:SetOrder(1); pm:SetSmoothing("OUT")
    local p2 = pg:CreateAnimation("Alpha"); p2:SetFromAlpha(1); p2:SetToAlpha(0); p2:SetStartDelay(0.9); p2:SetDuration(0.5); p2:SetOrder(1)
    fx.plusAnim = pg
    -- the bar's fill, driven while the animation runs
    fx:SetScript("OnUpdate", function()
        local an = V.barAnim
        if not an then return end
        local v, over = V.BarValue(an, GetTime() - an.t0)
        f.bar:SetProgress(v, an.max)
        if over then V.barAnim = nil end
    end)
    f.skillFx = fx
end

--- The fishing rank went from `old` to `new` (out of `maxRank`): animate it when the panel is on screen.
function V:SkillUp(old, new, maxRank)
    local f = self.panel
    if not (f and f.skillFx and f:IsShown()) or not (old and new and new > old) then return end
    local fx = f.skillFx
    local m = math.max(1, maxRank or new)
    self.barAnim = { from = old, to = new, max = m, dur = BAR_TIME, t0 = GetTime() }
    fx.plus:SetText(format("+%d", new - old))
    local w = f.bar:GetWidth() or 0
    fx.sheenMove:SetOffset(math.max(0, w * math.min(1, new / m) - 18), 0)
    for _, ag in ipairs({ fx.glowAnim, fx.sheenAnim, fx.plusAnim }) do ag:Stop(); ag:Play() end
end

----------------------------------------------------------------------
-- Cast bar and catch line
----------------------------------------------------------------------
--- Pure: share of the channel done (0-1) and seconds left, from UnitChannelInfo's start / end (ms) and now (s).
function V.ChannelProgress(startMS, endMS, now)
    if not (startMS and endMS) or endMS <= startMS then return nil end
    local p = (now * 1000 - startMS) / (endMS - startMS)
    return math.min(1, math.max(0, p)), math.max(0, endMS / 1000 - now)
end

function V:UpdateCastBar(cb)
    local _, _, _, startMS, endMS
    if UnitChannelInfo then _, _, _, startMS, endMS = UnitChannelInfo("player") end
    local p, left = V.ChannelProgress(startMS, endMS, GetTime())
    if not p then cb:Hide(); return end
    local w = cb:GetWidth() or 0
    cb.fill:SetWidth(math.max(1, w * (1 - p))) -- the line shrinks as the bobber's time runs out
    cb.fill:SetVertexColor(Theme.Color(left < 5 and "orange" or "gold"))
    cb.time:SetText(format("%.1f s", left))
end

--- Show the cast bar (called each refresh): while the line is out and the option is on.
function V:SyncCastBar(M)
    local cb = self.panel and self.panel.castBar
    if not cb then return end
    local want = M.db.castBar and M.fishing and self.panel:IsShown()
    if want and not cb:IsShown() then cb.label:SetText(L["Bobber"]); cb:Show(); self:UpdateCastBar(cb)
    elseif not want and cb:IsShown() then cb:Hide() end
end

--- Pure: the catch line, "icon name ×n" for each item (`info(id)` -> name, quality, icon).
function V.CatchText(items, info)
    local parts = {}
    for _, it in ipairs(items) do
        local name, _, icon = info(it[1])
        local n = it[2] or 1
        parts[#parts + 1] = (icon and ("|T" .. icon .. ":14:14:0:0:64:64:5:59:5:59|t ") or "") .. (name or ("#" .. it[1])) .. (n > 1 and (" ×" .. n) or "")
    end
    return table.concat(parts, "   ")
end

function V:CatchNote(items)
    local f = self.panel
    local text = V.CatchText(items, itemInfo)
    if f and f:IsShown() then
        f.catch:SetText(text)
        if C_Timer then C_Timer.After(4, function() if f.catch:GetText() == text then f.catch:SetText("") end end) end
    elseif CW.Toast then
        local _, _, icon = itemInfo(items[1][1])
        CW.Toast.Show({ key = "fishing:catch", title = L["Caught"], text = text, icon = icon, duration = 4 })
    end
end

----------------------------------------------------------------------
-- Schools on the world map: small fish marks where you fished from a school (textures only: no mouse, no taint).
-- The holder is made with no parent and set under the canvas afterwards (see UI/NavMap.lua: Forever's gamepad interface).
----------------------------------------------------------------------
local marks = {}
function V:RefreshMap()
    local wm = _G.WorldMapFrame
    local M = self.M
    for _, t in ipairs(marks) do t:Hide() end
    if not (M and M.enabled and M.db.schoolPins and wm and wm.IsShown and wm:IsShown() and wm.GetCanvas and wm.GetMapID) then return end
    local canvas = wm:GetCanvas()
    local list = canvas and M.db.schools[wm:GetMapID()]
    if not list then return end
    if not self.mapHolder then
        self.mapHolder = CreateFrame("Frame")
        self.mapHolder:SetParent(canvas)
        self.mapHolder:SetAllPoints(canvas)
        self.mapHolder:SetFrameLevel((canvas:GetFrameLevel() or 1) + 50)
    end
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    for i, p in ipairs(list) do
        local t = marks[i]
        if not t then
            t = Theme.CreateIcon(self.mapHolder, "fish", 16, "goldBright")
            marks[i] = t
        end
        t:SetSize(w * 0.018, w * 0.018)
        t:ClearAllPoints()
        t:SetPoint("CENTER", canvas, "TOPLEFT", p[1] * w, -p[2] * h)
        t:Show()
    end
end

function V:HookMap()
    local wm = _G.WorldMapFrame
    if self.mapHooked or not (wm and wm.HookScript) then return end
    self.mapHooked = true
    wm:HookScript("OnShow", function() V:RefreshMap() end)
    if hooksecurefunc and wm.OnMapChanged then hooksecurefunc(wm, "OnMapChanged", function() V:RefreshMap() end) end
end

--- A rare or first catch: a flash and a line above the panel (and a sound).
function V:Alert(id, first)
    local f = self.panel
    if not f then return end
    local name = itemInfo(id) or ("#" .. id)
    f.toast:SetText(first and format(L["New: %s"], name) or name)
    if f:IsShown() then f.flashAnim:Stop(); f.flashAnim:Play() end
    if PlaySound and not first then PlaySound((SOUNDKIT and SOUNDKIT.UI_EPICLOOT_TOAST) or 31578) end
    if C_Timer then
        local text = f.toast:GetText()
        C_Timer.After(4, function() if f.toast:GetText() == text then f.toast:SetText("") end end)
    end
end
