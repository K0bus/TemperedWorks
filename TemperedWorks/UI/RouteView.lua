local ADDON_NAME, CW = ...
local L = CW.L

-- Route editor. Left: overall progress + one card per skill range (recipe, "until skill" stepper,
-- crafts estimate, reorder/split/remove). Right: materials panel (scrolls, clipped to the window).
local Theme = CW.Theme
local RV = {}
CW.RouteView = RV

local CreateFrame, ipairs, format, math_max, math_min = CreateFrame, ipairs, string.format, math.max, math.min
local ROW_H, ROW_GAP = 80, 6
local PANEL_W = 300
local PAD = 14
local STEP_DELTA = 5
-- Profession ranks as { first skill point, name }: each rank is capped where the next one starts (75, 125, 215),
-- the last one at 300.
local TIERS = {
    { 1, L["Apprentice"] }, { 75, L["Journeyman"] }, { 125, L["Expert"] }, { 215, L["Artisan"] },
}
local TIERS_END = 300
local STATUS_COLOR = { done = "done", active = "gold", pending = "border" }

local f, scroll, content, panel
local rows = {}

local function refresh() CW.MainFrame:Refresh() end

----------------------------------------------------------------------
-- Step rows
----------------------------------------------------------------------
local function commitTarget(box)
    local r = box.row -- the box lives in r.stepper, so GetParent() would not be the row
    if not r then return end
    local v = tonumber(box:GetText())
    if v and v ~= r.targetSkill then CW.RouteManager:SetStepTarget(RV.key, r.index, v) end
    refresh()
end

local function createRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    r:SetHeight(ROW_H)
    Theme.Surface(r, "bgRow", "border")

    r.accent = r:CreateTexture(nil, "ARTWORK")
    r.accent:SetTexture(Theme.WHITE)
    r.accent:SetWidth(3)
    r.accent:SetPoint("TOPLEFT", 1, -1)
    r.accent:SetPoint("BOTTOMLEFT", 1, 1)

    -- Step number badge
    r.badge = CreateFrame("Frame", nil, r, "BackdropTemplate")
    r.badge:SetSize(26, 26)
    r.badge:SetPoint("LEFT", 14, 0)
    Theme.ApplyBackdrop(r.badge, "bg", "border")
    r.badge.text = Theme.CreateFontString(r.badge, 12, "muted")
    r.badge.text:SetPoint("CENTER")
    r.badge.text:SetJustifyH("CENTER")
    r.badge.check = Theme.CreateIcon(r.badge, "check", 14, "done")
    r.badge.check:SetPoint("CENTER")
    r.badge.check:Hide()

    r.icon = Theme.CreateIconFrame(r, 46)
    r.icon:SetPoint("LEFT", r.badge, "RIGHT", 12, 0)

    -- Actions: 2x2 grid at the right edge ([up][down] / [split][remove])
    local function act(fallback, tip, atlas, rotation, fn)
        local b = Theme.CreateIconButton(r, 22, fallback, tip, atlas, rotation)
        b:SetScript("OnClick", function() fn(r) end)
        return b
    end
    local HALF_PI = math.pi / 2
    r.btnDown = act("v", L["Swap recipe with the range below"], "common-icon-forwardarrow", -HALF_PI,
        function(row) CW.RouteManager:SwapRecipes(RV.key, row.index, row.index + 1); refresh() end)
    r.btnUp = act("^", L["Swap recipe with the range above"], "common-icon-forwardarrow", HALF_PI,
        function(row) CW.RouteManager:SwapRecipes(RV.key, row.index, row.index - 1); refresh() end)
    r.btnSplit = act("+", L["Split this range in two (use another recipe for the second half)"], "common-icon-plus", nil,
        function(row) CW.RouteManager:SplitStep(RV.key, row.index); refresh() end)
    r.btnRemove = act("x", L["Remove this range"], "common-icon-redx", nil,
        function(row) CW.RouteManager:RemoveStep(RV.key, row.index); refresh() end)
    r.btnDown:SetPoint("RIGHT", r, "RIGHT", -12, 13)
    r.btnUp:SetPoint("RIGHT", r.btnDown, "LEFT", -3, 0)
    r.btnRemove:SetPoint("RIGHT", r, "RIGHT", -12, -13)
    r.btnSplit:SetPoint("RIGHT", r.btnRemove, "LEFT", -3, 0)

    -- Crafts estimate
    r.crafts = Theme.CreateFontString(r, 17, "goldBright")
    r.crafts:SetPoint("RIGHT", r, "RIGHT", -73, 9)
    r.crafts:SetWidth(84)
    r.crafts:SetJustifyH("RIGHT")
    r.craftsSub = Theme.CreateFontString(r, 10, "muted")
    r.craftsSub:SetPoint("TOPRIGHT", r.crafts, "BOTTOMRIGHT", 0, -2)
    r.craftsSub:SetWidth(84)
    r.craftsSub:SetJustifyH("RIGHT")

    -- "Until skill" stepper
    r.stepLabel = Theme.CreateFontString(r, 9, "muted")
    r.stepLabel:SetText(L["UNTIL SKILL"])
    r.stepper = CreateFrame("Frame", nil, r)
    r.stepper:SetSize(104, 22)
    r.stepper:SetPoint("RIGHT", r, "RIGHT", -171, -7)
    r.stepLabel:SetPoint("BOTTOMLEFT", r.stepper, "TOPLEFT", 0, 5)
    r.minus = Theme.CreateIconButton(r.stepper, 22, "-", format(L["Lower by %d"], STEP_DELTA), "common-icon-minus")
    r.minus:SetPoint("LEFT")
    r.to = Theme.CreateEditBox(r.stepper, 48, 22, true)
    r.to:SetPoint("LEFT", r.minus, "RIGHT", 4, 0)
    r.plus = Theme.CreateIconButton(r.stepper, 22, "+", format(L["Raise by %d"], STEP_DELTA), "common-icon-plus")
    r.to.row = r
    r.plus:SetPoint("LEFT", r.to, "RIGHT", 4, 0)
    r.to:HookScript("OnEnterPressed", commitTarget)
    r.to:HookScript("OnEditFocusLost", commitTarget)
    r.minus:SetScript("OnClick", function()
        CW.RouteManager:SetStepTarget(RV.key, r.index, r.targetSkill - STEP_DELTA); refresh()
    end)
    r.plus:SetScript("OnClick", function()
        CW.RouteManager:SetStepTarget(RV.key, r.index, r.targetSkill + STEP_DELTA); refresh()
    end)

    -- Recipe button (icon + name + range summary): click to change the recipe
    r.recipe = CreateFrame("Button", nil, r)
    r.recipe:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 12, 0)
    r.recipe:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -290, (ROW_H - 46) / 2)
    r.name = Theme.CreateFontString(r.recipe, 14, "text")
    r.name:SetPoint("TOPLEFT", 0, -3)
    r.name:SetPoint("RIGHT", 0, 0)
    r.name:SetWordWrap(false)
    r.sub = Theme.CreateFontString(r.recipe, 11, "muted")
    r.sub:SetPoint("BOTTOMLEFT", 0, 3)
    r.hint = Theme.CreateFontString(r.recipe, 10, "gold")
    r.hint:SetPoint("LEFT", r.sub, "RIGHT", 10, 0)
    r.hint:Hide()
    r.recipe:SetScript("OnEnter", function(self)
        r.name:SetTextColor(Theme.Color("goldBright"))
        if r.step then CW.Tooltip.Recipe(self, r.step.recipeID) end
    end)
    r.recipe:SetScript("OnLeave", function(self)
        r.name:SetTextColor(Theme.Color(r.step and r.step.status == "pending" and "muted" or "text"))
        CW.Tooltip.Hide()
    end)
    r.icon:EnableMouse(true)
    r.icon:SetScript("OnEnter", function(self) if r.step then CW.Tooltip.Recipe(self, r.step.recipeID) end end)
    r.icon:SetScript("OnLeave", CW.Tooltip.Hide)
    r.recipe:SetScript("OnClick", function()
        if RV.fixed then return end
        CW.RecipePicker:Open(RV.key, function(entry)
            CW.RouteManager:SetStepRecipe(RV.key, r.index, entry)
            refresh()
        end, format(L["Recipe for skill %d -> %d"], r.fromSkill, r.targetSkill))
    end)
    return r
end

local function bindRow(r, i, e, count)
    r.index, r.step = i, e
    r.fromSkill, r.targetSkill = e.fromSkill, e.targetSkill
    local active = e.status == "active"
    local sc = STATUS_COLOR[e.status] or "border"
    Theme.SetFill(r, active and "goldDim" or "bgRow")
    Theme.SetBorderColor(r, active and "gold" or "border")
    r.accent:SetVertexColor(Theme.Color(sc))
    r.accent:SetShown(e.status ~= "pending")
    Theme.SetBorderColor(r.badge, sc)
    r.badge.text:SetText(e.status == "done" and "" or tostring(i))
    r.badge.check:SetShown(e.status == "done")
    r.badge.text:SetTextColor(Theme.Color(e.status == "pending" and "muted" or sc))
    r.icon.tex:SetTexture(e.icon or 134400)
    r.icon.tex:SetDesaturated(e.status == "done")
    r.name:SetText(e.name)
    r.name:SetTextColor(Theme.Color(e.status == "pending" and "muted" or "text"))
    r.sub:SetText(format(L["Skill %d -> %d"], e.fromSkill, e.targetSkill))
    if not r.to:HasFocus() then r.to:SetText(tostring(e.targetSkill)) end

    if e.status == "done" then
        r.crafts:SetText(L["done"]); r.crafts:SetTextColor(Theme.Color("done")); r.craftsSub:SetText("")
    elseif e.err then
        r.crafts:SetText(L["grey!"]); r.crafts:SetTextColor(Theme.Color("remaining")); r.craftsSub:SetText(L["before target"])
    else
        r.crafts:SetText(format("x%d", e.remaining or 0)); r.crafts:SetTextColor(Theme.Color("goldBright"))
        r.craftsSub:SetText(format(L["~%d safe"], e.safe or 0))
    end
    r.btnUp:SetEnabled(i > 1); r.btnUp:SetAlpha(i > 1 and 1 or 0.3)
    r.btnDown:SetEnabled(i < count); r.btnDown:SetAlpha(i < count and 1 or 0.3)
end

----------------------------------------------------------------------
-- Learning rows: ranks, trainer recipes, patterns and quests, listed before the step that needs them (Craft/Learning.lua)
----------------------------------------------------------------------
local LEARN_H = 46
local learnRows = {}
local LEARN_ICON = { rank = "micro_book", trainer = "micro_book", item = "micro_store", quest = "micro_quest" }

local function recipeName(id)
    return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or format(L["recipe %d"], id)
end

local function createLearnRow(parent)
    local r = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    r:SetHeight(LEARN_H)
    Theme.Surface(r, "bg", "border")
    r.glyph = Theme.CreateIcon(r, "micro_book", 20, "gold")
    r.glyph:SetPoint("LEFT", 16, 0)
    r.cost = Theme.CreateFontString(r, 12, "text")
    r.cost:SetPoint("RIGHT", -12, 0)
    r.cost:SetJustifyH("RIGHT")
    r.name = Theme.CreateFontString(r, 13, "goldBright")
    r.name:SetPoint("TOPLEFT", 48, -7)
    r.name:SetPoint("RIGHT", r.cost, "LEFT", -10, 0)
    r.name:SetWordWrap(false)
    r.name:SetJustifyH("LEFT")
    r.sub = Theme.CreateFontString(r, 10, "muted")
    r.sub:SetPoint("BOTTOMLEFT", 48, 7)
    r.sub:SetPoint("RIGHT", r.cost, "LEFT", -10, 0)
    r.sub:SetWordWrap(false)
    r.sub:SetJustifyH("LEFT")
    return r
end

local function bindLearnRow(r, e)
    r.glyph:SetTexture(Theme.IconPath(LEARN_ICON[e.kind] or "micro_book"))
    if e.kind == "rank" then
        r.name:SetText(format(L["Train the next rank: skill cap %d"], e.cap))
        r.sub:SetText(format(L["Needs skill %d and level %d"], e.skill or 0, e.level or 0))
    elseif e.kind == "trainer" then
        r.name:SetText(format(L["Learn %s"], recipeName(e.id)))
        r.sub:SetText(e.guess and L["From a trainer (price not known)"] or L["From a trainer"])
    elseif e.kind == "item" then
        local item = e.item and C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(e.item)
        r.name:SetText(format(L["Obtain %s"], item or format(L["item %d"], e.item or 0)))
        r.sub:SetText(format(L["Teaches %s"], recipeName(e.id)))
    else
        r.name:SetText(format(L["Learn %s (quest: %s)"], recipeName(e.id), e.quest and e.quest.name or "?"))
        r.sub:SetText(L["Taught by a quest: its effort is not counted"])
    end
    if e.cost and e.cost > 0 then
        r.cost:SetText(CW.MaterialsPanel.Money(e.cost)); r.cost:SetTextColor(Theme.Color("text"))
    elseif e.cost then
        r.cost:SetText(L["free"]); r.cost:SetTextColor(Theme.Color("muted"))
    else
        r.cost:SetText(L["no price"]); r.cost:SetTextColor(Theme.Color("muted"))
    end
end

----------------------------------------------------------------------
-- View
----------------------------------------------------------------------
function RV:Create(parent)
    f = CreateFrame("Frame", nil, parent)
    f:SetAllPoints(parent)
    self.frame = f

    ------------------------------------------------------------ materials panel (right)
    self.mp = CW.MaterialsPanel.Create(f, {
        title = L["Materials"], subtitle = L["For all remaining crafts. Stock includes bank."],
        emptyText = L["Nothing to buy: add steps to your route to see the reagents you need."],
    })
    panel = self.mp.frame
    panel:SetWidth(PANEL_W)
    panel:SetPoint("TOPRIGHT", -PAD, -PAD)
    panel:SetPoint("BOTTOMRIGHT", -PAD, PAD)

    ------------------------------------------------------------ left column
    local left = CreateFrame("Frame", nil, f)
    self.left = left
    left:SetPoint("TOPLEFT", PAD, -PAD)
    left:SetPoint("BOTTOMRIGHT", panel, "BOTTOMLEFT", -PAD, 0)

    -- Overview: overall route progress and start skill
    local ov = CreateFrame("Frame", nil, left, "BackdropTemplate")
    ov:SetPoint("TOPLEFT")
    ov:SetPoint("TOPRIGHT")
    ov:SetHeight(110)
    Theme.Surface(ov, "bgTop", "border")
    ov.title = Theme.CreateFontString(ov, 14, "goldBright")
    ov.title:SetPoint("TOPLEFT", 14, -12)
    ov.title:SetText(L["Leveling route"])
    -- route selector: several saved routes per profession, "New route..." at the end of the list
    self.routeDD = Theme.CreateDropdown(ov, 170, function()
        local out = {}
        for _, n in ipairs((CW.RouteManager:GetRouteNames(RV.key))) do out[#out + 1] = { n, n } end
        out[#out + 1] = { "__new", "+ " .. L["New route..."] }
        return out
    end, function(v)
        if v == "__new" then
            RV.routeDD:SetValue(select(2, CW.RouteManager:GetRouteNames(RV.key)))
            CW.RouteDialogs.Prompt(f, L["Name of the new route"], L["Route"], function(name)
                CW.RouteManager:AddRoute(RV.key, name)
                refresh()
            end)
        else
            CW.RouteManager:SwitchRoute(RV.key, v)
            refresh()
        end
    end)
    self.routeDD:SetPoint("LEFT", ov.title, "RIGHT", 14, 0)
    self.autoBtn = Theme.CreateButton(ov, 52, 22, L["Auto"])
    self.autoBtn:SetPoint("LEFT", self.routeDD, "RIGHT", 6, 0)
    self.autoBtn:HookScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText(L["Auto route"])
        GameTooltip:AddLine(L["Build the cheapest route from skill 1 to 300."], 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    self.autoBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
    self.autoBtn:SetScript("OnClick", function() CW.RouteDialogs.Auto(f, RV.key, refresh) end)
    -- opens the step-by-step guide built from this route (the Profession guide module's widget)
    self.guideBtn = Theme.CreateButton(ov, 60, 22, L["Guide"])
    self.guideBtn:SetPoint("LEFT", self.autoBtn, "RIGHT", 6, 0)
    self.guideBtn:HookScript("OnEnter", function(b)
        GameTooltip:SetOwner(b, "ANCHOR_TOP")
        GameTooltip:SetText(L["Profession guide"])
        GameTooltip:AddLine(L["Build a step-by-step guide from this route and show it. Click again after changing the route."], 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    self.guideBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
    self.guideBtn:SetScript("OnClick", function()
        local p = CW.RouteManager:GetProfession(RV.key)
        if CW.ProfGuideModule then CW.ProfGuideModule:Open(RV.key, p and p.name) end
    end)
    ov.range = Theme.CreateFontString(ov, 12, "text")
    ov.range:SetPoint("TOPRIGHT", -14, -14)
    ov.range:SetJustifyH("RIGHT")
    ov.bar = Theme.CreateProgressBar(ov, 8, "gold")
    ov.bar:SetPoint("TOPLEFT", 14, -52)
    ov.bar:SetPoint("TOPRIGHT", -14, -52)
    -- Milestone marks (one per step target) drawn over the bar, with their skill value underneath.
    ov.tickLayer = CreateFrame("Frame", nil, ov.bar)
    ov.tickLayer:SetAllPoints(ov.bar)
    ov.tickLayer:SetFrameLevel(ov.bar:GetFrameLevel() + 3)
    ov.ticks = {}
    ov.tiers = {}
    ov.bar:HookScript("OnSizeChanged", function() RV:LayoutTicks() end)
    ov.skill = Theme.CreateFontString(ov, 11, "muted")
    ov.skill:SetPoint("BOTTOMLEFT", 14, 12)
    local startLabel = Theme.CreateFontString(ov, 11, "muted")
    startLabel:SetText(L["Route starts at skill"])
    self.startBox = Theme.CreateEditBox(ov, 48, 22, true)
    self.startBox:SetPoint("BOTTOMRIGHT", -14, 8)
    startLabel:SetPoint("RIGHT", self.startBox, "LEFT", -8, 0)
    self.startLabel = startLabel
    local function applyStart(box)
        local v = tonumber(box:GetText())
        if v then CW.RouteManager:SetStartSkill(RV.key, v) end
        refresh()
    end
    self.startBox:HookScript("OnEnterPressed", applyStart)
    self.startBox:HookScript("OnEditFocusLost", applyStart)
    self.ov = ov

    -- Footer
    local footer = CreateFrame("Frame", nil, left)
    footer:SetHeight(34)
    footer:SetPoint("BOTTOMLEFT")
    footer:SetPoint("BOTTOMRIGHT")
    local function footBtn(icon, fallback, tip, primary)
        local b = primary and Theme.CreatePrimaryButton(footer, 32, 32) or Theme.CreateButton(footer, 32, 32)
        Theme.SetButtonIcon(b, icon, fallback, nil, 20)
        if b.tex then b.tex:SetVertexColor(Theme.Color(primary and (b.skin and "onGold" or "goldBright") or "text")) end
        b:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(type(tip) == "function" and tip() or tip)
            GameTooltip:Show()
        end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        return b
    end
    self.addBtn = footBtn("tw-icon-plus", "+", L["Add a step: choose its recipe"], true)
    self.addBtn:SetPoint("LEFT", 0, 0)
    self.addBtn:SetScript("OnClick", function()
        CW.RecipePicker:Open(RV.key, function(entry)
            CW.RouteManager:AddStep(RV.key, entry)
            refresh()
            scroll:SetVerticalScroll(math_max(0, content:GetHeight() - scroll:GetHeight()))
        end, L["Add a step: choose its recipe"])
    end)
    self.sendBtn = footBtn("tw-icon-store", "L", L["Send to shopping list"])
    self.sendBtn:SetPoint("LEFT", self.addBtn, "RIGHT", 8, 0)
    self.sendBtn:SetScript("OnClick", function()
        local prof = CW.RouteManager:GetProfession(RV.key)
        local ev = CW.RouteManager:Evaluate(RV.key)
        local n = CW.Plan.AddRoute(RV.key, prof and prof.name, ev.steps, CW.db.useSafeEstimate)
        CW.Toast.Show({ key = "routeToList", title = "TemperedWorks",
            text = n > 0 and format(n > 1 and L["%d steps sent to the shopping list."] or L["%d step sent to the shopping list."], n)
                or L["Nothing to send: no step left to craft."], duration = 5 })
        refresh()
    end)
    -- Craft the current step: the right number of crafts, limited by the bags (needs the profession window open)
    self.craftBtn = footBtn("tw-icon-hammer", "C", function()
        local c = RV.craft
        if not c then return L["Nothing to craft."] end
        return format(L["Craft x%d"], c.n > 0 and c.n or c.want) .. " - " .. c.name
    end, true)
    self.craftBtn:SetPoint("LEFT", self.sendBtn, "RIGHT", 8, 0)
    self.craftBtn:SetScript("OnClick", function()
        local c = RV.craft
        if not c then return end
        if c.n <= 0 then CW.Toast.Show({ key = "routeCraft", title = "TemperedWorks", text = L["Not enough materials in your bags."], duration = 4 }); return end
        local ok, err = CW.Recipes.Craft(c.recipeID, c.n, RV.key)
        if ok then
            CW.Toast.Show({ key = "routeCraft", title = "TemperedWorks", text = format(L["Crafting x%d: %s"], c.n, c.name), duration = 4 })
        elseif err ~= "closed" then -- the client refused the call: show why
            CW.Toast.Show({ key = "routeCraft", title = "TemperedWorks", text = tostring(err), duration = 10 })
        else
            local prof = CW.RouteManager:GetProfession(RV.key)
            CW.Toast.Show({ key = "routeCraft", title = "TemperedWorks", text = format(L["Open the %s window first."], prof and prof.name or "?")
                , duration = 8 })
        end
    end)
    self.delBtn = footBtn("tw-icon-trash", "x", L["Delete route"])
    self.delBtn:SetPoint("RIGHT", 0, 0)
    self.fixedNote = Theme.CreateFontString(footer, 11, "gold")
    self.fixedNote:SetPoint("RIGHT", 0, 0)
    self.fixedNote:SetJustifyH("RIGHT")
    self.fixedNote:SetText(L["Fixed route of the addon: it cannot be edited or deleted."])
    self.fixedNote:Hide()
    self.delBtn:SetScript("OnClick", function(btn)
        if btn.confirm then
            btn.confirm = nil
            CW.RouteManager:DeleteRoute(RV.key)
            refresh()
        else
            btn.confirm = true
            if btn.tex then btn.tex:SetVertexColor(Theme.Color("remaining")) end
            CW.Toast.Show({ key = "routeDel", title = "TemperedWorks", text = L["Click again to delete the route."], duration = 3 })
            C_Timer.After(3, function()
                if btn.confirm then btn.confirm = nil; if btn.tex then btn.tex:SetVertexColor(Theme.Color("text")) end end
            end)
        end
    end)

    -- Scrolling list of ranges
    scroll = CreateFrame("ScrollFrame", nil, left)
    scroll:SetPoint("TOPLEFT", ov, "BOTTOMLEFT", 0, -10)
    scroll:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", 0, 8)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(_, w) content:SetWidth(w) end)
    scroll:EnableMouseWheel(true)
    Theme.SmoothScroll(scroll, content, ROW_H + ROW_GAP)

    self.empty = Theme.CreateFontString(f, 12, "muted")
    self.empty:SetPoint("CENTER", scroll, "CENTER", 0, 10)
    self.empty:SetWidth(360)
    self.empty:SetJustifyH("CENTER")
    self.empty:SetText(L["This route has no steps yet.\nClick \"+ Add step\", pick a recipe, then set where its range ends.\nChain several steps up to your target skill."])
    -- Empty state when the profession has no route yet
    self.noRoute = CreateFrame("Frame", nil, f)
    self.noRoute:SetAllPoints(f)
    self.noRoute.text = Theme.CreateFontString(self.noRoute, 13, "muted")
    self.noRoute.text:SetPoint("CENTER", 0, 30)
    self.noRoute.text:SetWidth(380)
    self.noRoute.text:SetJustifyH("CENTER")
    self.noRoute.text:SetText(L["No leveling route for this profession yet.\nPlan which recipe to craft for each skill range and see the total cost."])
    self.noRoute.btn = Theme.CreatePrimaryButton(self.noRoute, 160, 30, L["Create route"])
    self.noRoute.btn:SetPoint("TOP", self.noRoute.text, "BOTTOM", 0, -18)
    self.noRoute.btn:SetScript("OnClick", function()
        CW.RouteManager:CreateRoute(RV.key)
        refresh()
    end)
    self.noRoute.fixed = Theme.CreateButton(self.noRoute, 160, 30, L["Use the guide route"])
    self.noRoute.fixed:SetScript("OnClick", function() CW.RouteManager:UseFixed(RV.key); refresh() end)
    self.noRoute.auto = Theme.CreateButton(self.noRoute, 160, 30, L["Auto route"])
    self.noRoute.auto:SetPoint("TOP", self.noRoute.btn, "BOTTOM", 0, -8)
    self.noRoute.fixed:SetPoint("TOP", self.noRoute.auto, "BOTTOM", 0, -8)
    self.noRoute.auto:SetScript("OnClick", function() CW.RouteDialogs.Auto(f, RV.key, refresh) end)
    self.noRoute:Hide()
    return f
end

function RV:Show(key)
    self.key = key
    local prof = CW.RouteManager:GetProfession(key)
    CW.MainFrame:SetTitle(prof and prof.name or L["Route"])
    scroll:SetVerticalScroll(0)
    self.mp:Reset()
    self:Refresh(key)
    -- Layout may not be final yet: scroll now and once more next frame.
    self:ScrollToActive()
    C_Timer.After(0, function() if RV.key == key and f:IsShown() then RV:ScrollToActive() end end)
end

--- Center the current step (or the last one when the route is complete) in the list.
function RV:ScrollToActive()
    local n = self.stepCount or 0
    if n == 0 then return end
    local index = self.activeIndex or n
    local view = scroll:GetHeight()
    local offset = (self.rowY and self.rowY[index] or (index - 1) * (ROW_H + ROW_GAP)) - (view - ROW_H) / 2
    local maxScroll = math_max(0, content:GetHeight() - view)
    scroll:SetVerticalScroll(math_min(maxScroll, math_max(0, offset)))
end

--- Place a mark + label on the overview bar for every step target (and the start value).
function RV:LayoutTicks()
    local ov, marks = self.ov, self.marks
    if not ov or not marks then return end
    local width = ov.bar:GetWidth() - 4
    local span = math_max(1, marks.final - marks.start)
    local lastX, used = -1000, 0
    for i, m in ipairs(marks) do
        local t = ov.ticks[i]
        if not t then
            t = { line = ov.tickLayer:CreateTexture(nil, "OVERLAY"), label = Theme.CreateFontString(ov, 10, "muted") }
            t.line:SetTexture(Theme.WHITE)
            t.line:SetWidth(2)
            ov.ticks[i] = t
        end
        local x = 2 + width * (m.value - marks.start) / span
        t.line:ClearAllPoints()
        t.line:SetPoint("TOP", ov.bar, "TOPLEFT", x, 0)
        t.line:SetPoint("BOTTOM", ov.bar, "BOTTOMLEFT", x, 0)
        t.line:SetVertexColor(Theme.Color(m.done and "done" or "goldBright"))
        t.line:Show()
        -- Skip labels that would collide with the previous one (the final target always wins).
        local show = x - lastX >= 30 or m.final
        if show and m.final and used > 0 and x - lastX < 30 then
            local prev = ov.ticks[used]; if prev then prev.label:Hide() end
        end
        t.label:ClearAllPoints()
        t.label:SetPoint("TOP", ov.bar, "BOTTOMLEFT", x, -3)
        t.label:SetText(tostring(m.value))
        t.label:SetTextColor(Theme.Color(m.done and "done" or "muted"))
        t.label:SetShown(show)
        if show then lastX = x end
        used = i
    end
    for i = #marks + 1, #ov.ticks do ov.ticks[i].line:Hide(); ov.ticks[i].label:Hide() end

    -- Profession rank bands (Apprentice, Journeyman...) above the bar, divided at each rank threshold.
    local function xOf(v) return 2 + width * (v - marks.start) / span end
    local n = 0
    for i, tier in ipairs(TIERS) do
        local lo, hi = tier[1], TIERS[i + 1] and TIERS[i + 1][1] or TIERS_END
        if hi > marks.start and lo < marks.final then
            n = n + 1
            local t = ov.tiers[n]
            if not t then
                t = { line = ov.tickLayer:CreateTexture(nil, "OVERLAY"), label = Theme.CreateFontString(ov, 11, "gold") }
                t.line:SetTexture(Theme.WHITE)
                t.line:SetWidth(1)
                t.label:SetJustifyH("LEFT")
                t.label:SetWordWrap(false)
                ov.tiers[n] = t
            end
            local x0, x1 = xOf(math_max(lo, marks.start)), xOf(math_min(hi, marks.final))
            t.label:ClearAllPoints()
            t.label:SetPoint("BOTTOMLEFT", ov.bar, "TOPLEFT", x0 + 4, 8)
            t.label:SetWidth(math_max(1, x1 - x0 - 6))
            t.label:SetText(tier[2])
            t.label:Show()
            t.line:ClearAllPoints()
            t.line:SetPoint("TOP", ov.bar, "TOPLEFT", x0, 16)
            t.line:SetPoint("BOTTOM", ov.bar, "BOTTOMLEFT", x0, 0)
            t.line:SetVertexColor(Theme.Color("gold"))
            t.line:Show()
        end
    end
    for i = n + 1, #ov.tiers do ov.tiers[i].line:Hide(); ov.tiers[i].label:Hide() end
end

function RV:Refresh()
    local RM = CW.RouteManager
    local ev = RM:Evaluate(self.key)
    self.noRoute:SetShown(not ev.route)
    self.noRoute.auto:SetShown(CW.RecipeData and CW.RecipeData[self.key] and true or false)
    self.noRoute.fixed:SetShown(RM:HasFixed(self.key))
    local fixed = RM:IsFixed(self.key)
    self.fixed = fixed
    self.addBtn:SetShown(not fixed); self.delBtn:SetShown(not fixed)
    self.startBox:SetShown(not fixed); self.startLabel:SetShown(not fixed)
    self.fixedNote:SetShown(fixed)
    self.autoBtn:SetShown(CW.RecipeData and CW.RecipeData[self.key] and true or false)
    self.guideBtn:SetShown(self.autoBtn:IsShown() and ev.route ~= nil and #ev.steps > 0) -- a guide needs a route with steps
    self.routeDD:SetValue(select(2, RM:GetRouteNames(self.key)))
    self.left:SetShown(ev.route ~= nil)
    panel:SetShown(ev.route ~= nil)
    if not ev.route then self.empty:Hide(); return end -- the "no steps yet" text belongs to an existing, empty route (it overlapped the "no route" box)

    local start = ev.route.startSkill or 1
    local last = ev.steps[#ev.steps]
    local final = last and last.targetSkill or start
    self.ov.range:SetText(last and format("%d -> %d", start, final) or L["No steps"])
    self.ov.bar:SetProgress(math_max(0, ev.current - start), math_max(1, final - start))
    local marks = { start = start, final = math_max(final, start + 1) }
    for i, e in ipairs(ev.steps) do
        marks[#marks + 1] = { value = e.targetSkill, done = e.status == "done", final = i == #ev.steps }
    end
    self.marks = marks
    self:LayoutTicks()
    self.ov.skill:SetText(format(L["Current skill %d / %d"], ev.current, ev.max))
    if not self.startBox:HasFocus() then self.startBox:SetText(tostring(start)) end

    local n = #ev.steps
    self.stepCount, self.activeIndex = n, ev.active
    self.empty:SetShown(n == 0)
    local learn = CW.Learning.For(self.key, ev.steps)
    local y, li = 0, 0
    self.rowY = {}
    for i, e in ipairs(ev.steps) do
        for _, le in ipairs(learn.before[i] or {}) do
            li = li + 1
            local lr = learnRows[li]
            if not lr then lr = createLearnRow(content); learnRows[li] = lr end
            lr:ClearAllPoints()
            lr:SetPoint("TOPLEFT", 0, -y)
            lr:SetPoint("TOPRIGHT", 0, -y)
            bindLearnRow(lr, le)
            lr:Show()
            y = y + LEARN_H + ROW_GAP
        end
        local r = rows[i]
        if not r then r = createRow(content); rows[i] = r end
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:SetPoint("TOPRIGHT", 0, -y)
        self.rowY[i] = y
        y = y + ROW_H + ROW_GAP
        bindRow(r, i, e, n)
        for _, w in ipairs({ r.btnUp, r.btnDown, r.btnSplit, r.btnRemove, r.stepper }) do w:SetShown(not fixed) end
        r:Show()
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    for i = li + 1, #learnRows do learnRows[i]:Hide() end
    content:SetHeight(math_max(1, y))

    local act = ev.active and ev.steps[ev.active]
    local want = act and not act.err and math.ceil(act.remaining or 0) or 0
    local can = want > 0 and CW.Recipes.Craftable(act.recipeID) or 0
    self.craft = want > 0 and { recipeID = act.recipeID, name = act.name, want = want, n = math.min(want, can) } or nil
    self.craftBtn:SetShown(want > 0)
    self.craftBtn:SetAlpha(can > 0 and 1 or 0.4)

    local items, summary = CW.ShoppingList:Compute(ev.steps, CW.db and CW.db.useSafeEstimate)
    -- the price of everything to learn joins the cost of the route
    summary.learn = learn.total
    summary.net = summary.net + learn.total
    summary.unpricedMats = summary.unpricedMats + learn.unpriced
    self.mp:SetData(items, summary)
end
