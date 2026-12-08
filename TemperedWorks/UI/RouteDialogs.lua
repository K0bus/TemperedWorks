local ADDON_NAME, CW = ...
local L = CW.L

-- Small modal panels of the route view: a name prompt, and the auto-route analysis (trainer recipes only, or also
-- recipes taught by items). Both live inside the route view frame, over a dimmer that swallows clicks.
local Theme = CW.Theme
local D = {}
CW.RouteDialogs = D

local CreateFrame, format = CreateFrame, string.format
local WIDTH = 500

local function money(c) return CW.MaterialsPanel.Money(math.floor(c + 0.5)) end

local function newModal(parent, height)
    local dim = CreateFrame("Button", nil, parent)
    dim:SetAllPoints(parent)
    dim:SetFrameLevel(parent:GetFrameLevel() + 40)
    dim.bg = dim:CreateTexture(nil, "BACKGROUND")
    dim.bg:SetAllPoints()
    dim.bg:SetTexture(Theme.WHITE)
    dim.bg:SetVertexColor(0, 0, 0, 0.55)
    dim:EnableMouse(true)
    local p = CreateFrame("Frame", nil, dim, "BackdropTemplate")
    p:SetSize(WIDTH, height)
    p:SetPoint("CENTER")
    p:SetFrameLevel(dim:GetFrameLevel() + 2)
    p:EnableMouse(true)
    Theme.Surface(p, "bg", "gold")
    p.title = Theme.CreateFontString(p, 14, "goldBright")
    p.title:SetPoint("TOPLEFT", 16, -14)
    dim:Hide()
    return dim, p
end

----------------------------------------------------------------------
-- Name prompt
----------------------------------------------------------------------
local prompt
--- D.Prompt(parent, title, default, onAccept(name))
function D.Prompt(parent, title, default, onAccept)
    if not prompt or prompt.parent ~= parent then
        local dim, p = newModal(parent, 120)
        prompt = { dim = dim, p = p, parent = parent }
        p.box = Theme.CreateEditBox(p, WIDTH - 32, 26)
        p.box:SetPoint("TOPLEFT", 16, -46)
        p.box:SetMaxLetters(32)
        p.ok = Theme.CreatePrimaryButton(p, 110, 26, L["Create"])
        p.ok:SetPoint("BOTTOMRIGHT", -16, 14)
        p.cancel = Theme.CreateButton(p, 110, 26, L["Cancel"])
        p.cancel:SetPoint("RIGHT", p.ok, "LEFT", -8, 0)
        p.cancel:SetScript("OnClick", function() dim:Hide() end)
        p.box:HookScript("OnEscapePressed", function() dim:Hide() end)
        p.ok:SetScript("OnClick", function()
            dim:Hide()
            if prompt.accept then prompt.accept(p.box:GetText()) end
        end)
        p.box:HookScript("OnEnterPressed", function() p.ok:Click() end)
    end
    prompt.accept = onAccept
    prompt.p.title:SetText(title)
    prompt.p.box:SetText(default or "")
    prompt.dim:Show()
    prompt.p.box:SetFocus()
end

----------------------------------------------------------------------
-- Auto route
----------------------------------------------------------------------
local auto
local MODES = {
    { id = "trainer", name = L["Trainer recipes only"], route = L["Auto: trainer"],
      desc = L["Recipes your trainer teaches, and the ones you already know."] },
    { id = "items", name = L["Trainer + looted recipes"], route = L["Auto: trainer + recipes"],
      desc = L["Also recipes taught by an item (vendor, drop, quest), priced from the auction house."] },
}

local function selectMode(mode)
    auto.mode = mode
    for _, o in ipairs(auto.opts) do
        Theme.SetBorderColor(o, o.mode.id == mode and "gold" or "border")
    end
    local res = auto.analysis and auto.analysis[mode]
    auto.create:SetAlpha(res and 1 or 0.4)
    auto.create:EnableMouse(res and true or false)
end

local function detail(mode, a)
    local res, err = a[mode], a[mode .. "Err"]
    if res then
        local fmt = not res.net and L["%s cost, about %d crafts, %d steps."]
            or (res.craftCost < 0 and L["%s profit, about %d crafts, %d steps."] or L["%s net cost, about %d crafts, %d steps."])
        local t = { format(fmt, money(math.abs(res.craftCost)), res.crafts, #res.steps) }
        if not res.net and res.saleTotal > 0 then
            t[#t + 1] = format(L["Resale value of what is crafted: %s."], money(res.saleTotal))
        end
        if mode == "items" then
            if res.acquireCost > 0 or res.unsure > 0 then
                t[#t + 1] = format(L["Recipes to obtain: %s."], money(res.acquireCost))
            end
            if res.unsure > 0 then
                t[#t + 1] = Theme.Hex("yellow") .. format(L["%d of them are drops or reputation rewards: their cost is a guess."], res.unsure) .. "|r"
            end
        end
        if res.craftSecs and res.craftSecs > 0 then
            t[#t + 1] = format(L["Crafting time: %s."], CW.Travel.Format(res.craftSecs))
        end
        if res.travelSecs and res.travelSecs > 0 then
            t[#t + 1] = format(L["Trips to trainers: %s."], CW.Travel.Format(res.travelSecs))
        end
        if res.repLocked and res.repLocked > 0 then
            t[#t + 1] = Theme.Hex("yellow") .. format(L["%d recipes need more reputation than you have: left out."], res.repLocked) .. "|r"
        end
        if res.toolsCost and res.toolsCost > 0 then
            t[#t + 1] = format(L["Tools to buy: %s."], money(res.toolsCost))
        end
        if res.ladderItems and res.ladderItems > 0 then
            t[#t + 1] = format(L["Prices rise with the quantity for %d materials (estimate)."], res.ladderItems)
        end
        if res.saleItems and res.saleItems > 0 then
            t[#t + 1] = format(L["Resale prices fall with the quantity for %d crafted items (estimate)."], res.saleItems)
        end
        if res.quests and res.quests > 0 then
            t[#t + 1] = Theme.Hex("yellow") .. format(L["%d recipes are taught by quests: the quest is not counted in the cost."], res.quests) .. "|r"
        end
        if res.rankCost and res.rankCost > 0 then
            t[#t + 1] = format(L["Profession ranks: %s."], money(res.rankCost))
        end
        if res.relaxed then
            t[#t + 1] = Theme.Hex("yellow") .. L["Some trainer requirements had to be guessed loosely to find a route."] .. "|r"
        end
        if res.unpriced > 0 then
            t[#t + 1] = Theme.Hex("yellow") .. format(L["%d steps use a material with no auction price: their cost is a guess."], res.unpriced) .. "|r"
        end
        return table.concat(t, "\n"), true
    end
    if err[1] == "prices" then return Theme.Hex("remaining") .. L["Needs Auctionator to price the materials."] .. "|r" end
    if err[1] == "data" then return Theme.Hex("remaining") .. L["No recipe data for this profession."] .. "|r" end
    return Theme.Hex("remaining") .. format(L["Not possible: no recipe available from skill %d."], err[2] or 1) .. "|r"
end

--- The two option boxes grow with their text (French lines are longer, and the info block has up to five lines): stacked
--- name / description / info, then the modal is as tall as they need.
local function layoutAuto()
    local y = 86
    for _, o in ipairs(auto.opts) do
        local h = 28 + (o.desc:GetStringHeight() or 14) + 6 + (o.info:GetStringHeight() or 14) + 12
        o:SetHeight(h)
        o:ClearAllPoints()
        o:SetPoint("TOPLEFT", 16, -y)
        o:SetPoint("TOPRIGHT", -16, -y)
        y = y + h + 8
    end
    auto.p:SetHeight(y + 72) -- room for the "deduct resale" checkbox and the buttons under the boxes
end

local function ensureAuto(parent)
    if auto and auto.parent == parent then return end
    local dim, p = newModal(parent, 366)
    auto = { dim = dim, p = p, parent = parent, opts = {} }
    p.title:SetText(L["Auto route: 1 to 300"])
    local note = Theme.CreateFontString(p, 11, "muted")
    note:SetPoint("TOPLEFT", 16, -40)
    note:SetWidth(WIDTH - 32)
    note:SetJustifyH("LEFT")
    note:SetText(L["The cheapest recipes to go from skill 1 to 300, at current prices (the cheaper of auction and vendor). Recipes with a cooldown are left out. Requirements are estimated where the data is missing."])
    for i, m in ipairs(MODES) do
        local o = CreateFrame("Button", nil, p, "BackdropTemplate")
        o:SetPoint("TOPLEFT", 16, -86 - (i - 1) * 100) -- placed for real by layoutAuto() once the texts are set
        o:SetPoint("TOPRIGHT", -16, -86 - (i - 1) * 100)
        o:SetHeight(92)
        Theme.Surface(o, "bgRow", "border")
        o.mode = m
        o.name = Theme.CreateFontString(o, 13, "text")
        o.name:SetPoint("TOPLEFT", 12, -10)
        o.name:SetText(m.name)
        o.desc = Theme.CreateFontString(o, 11, "muted")
        o.desc:SetPoint("TOPLEFT", 12, -28)
        o.desc:SetWidth(WIDTH - 32 - 24)
        o.desc:SetJustifyH("LEFT")
        o.desc:SetText(m.desc)
        o.info = Theme.CreateFontString(o, 11, "text")
        o.info:SetPoint("TOPLEFT", o.desc, "BOTTOMLEFT", 0, -6)
        o.info:SetWidth(WIDTH - 32 - 24)
        o.info:SetJustifyH("LEFT")
        o:SetScript("OnClick", function() selectMode(m.id) end)
        auto.opts[i] = o
    end
    auto.netBox = Theme.CreateCheckbox(p, L["Subtract what a vendor pays for what is crafted"], function(on)
        CW.db.autoNet = on and true or false
        D.Analyse()
    end)
    auto.netBox:SetPoint("BOTTOMRIGHT", -16, 54)
    auto.create = Theme.CreatePrimaryButton(p, 140, 26, L["Create route"])
    auto.create:SetPoint("BOTTOMRIGHT", -16, 14)
    auto.cancel = Theme.CreateButton(p, 110, 26, L["Cancel"])
    auto.cancel:SetPoint("RIGHT", auto.create, "LEFT", -8, 0)
    auto.cancel:SetScript("OnClick", function() dim:Hide() end)
    auto.create:SetScript("OnClick", function()
        local res = auto.analysis and auto.analysis[auto.mode]
        if not res then return end
        local names = {}
        for _, e in ipairs(CW.Recipes.PickerList(auto.key) or {}) do names[e.id] = e end
        local steps = {}
        for i, s in ipairs(res.steps) do
            local e = names[s.id]
            steps[i] = { id = s.id, to = s.to, name = e and e.name, icon = e and e.icon }
        end
        local mode
        for _, m in ipairs(MODES) do if m.id == auto.mode then mode = m end end
        CW.RouteManager:SetAutoRoute(auto.key, mode.route, steps)
        dim:Hide()
        if auto.done then auto.done() end
    end)
end

--- D.Auto(parent, key, done): analyse both recipe sets for profession `key`, let the player pick one.
local function analyse()
    auto.analysis = CW.AutoRoute.Analyze(auto.key, CW.db.autoNet ~= false)
    for _, o in ipairs(auto.opts) do
        o.info:SetText((detail(o.mode.id, auto.analysis)))
    end
    layoutAuto()
    -- default: the cheaper feasible set, trainer first on a tie
    local t, i = auto.analysis.trainer, auto.analysis.items
    local pick = (t and (not i or t.total <= i.total)) and "trainer" or (i and "items") or "trainer"
    selectMode(pick)
end
D.Analyse = function() if auto then analyse() end end

--- D.Auto(parent, key, done): analyse both recipe sets for profession `key`, let the player pick one.
function D.Auto(parent, key, done)
    ensureAuto(parent)
    auto.key, auto.done = key, done
    auto.netBox:SetChecked(CW.db.autoNet ~= false)
    analyse()
    -- Shortest Path Forever measures the trips a few per frame; the route is computed again when it learned something
    if CW.Travel.Available() then
        CW.AutoRoute.Warm(key, function(changed)
            if changed and auto and auto.key == key and auto.dim:IsShown() then analyse() end
        end)
    end
    auto.dim:Show()
end
