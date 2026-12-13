local ADDON_NAME, CW = ...
local L = CW.L

-- Talent routes: named profiles holding an ordered list of talent points ("route"), drawn over the game's own talent tree
-- (PlayerSpellsFrame.TalentsFrame, a C_Traits tree; never replaced, Blizzard's buttons stay the ones that spend points).
--   * Guide: the next points of the active profile glow on the tree, numbered in route order; points spent off the route are
--     tinted red. As many points glow "now" as the tree has unspent points, the next few are shown dimmed.
--   * Edit: a click catcher over each talent button. Left click = add a point to the route, right click = remove that talent's
--     last point, Shift + click on a choice talent = next choice. Nothing is spent while editing.
-- Profiles are account-wide (shared by the characters of a class), the active profile is per character.
-- A route step is { n = nodeID, e = entryID|nil } (e only for choice nodes).
local Theme = CW.Theme
local format, tinsert, tremove, floor, max, min = string.format, table.insert, table.remove, math.floor, math.max, math.min
local pairs, ipairs, pcall, tonumber, tostring, type = pairs, ipairs, pcall, tonumber, tostring, type

local TR = {}
CW.TalentRoutes = TR

local M = CW.Modules.Register("TalentRoutes", {
    category = "advisor", order = 6,
    title = L["Talent routes"],
    desc = L["Profiles of talent points in order: the next points to spend glow on the game's talent tree."],
    icon = "star",
    defaults = { profiles = {}, nextId = 1, panel = true, ahead = 3, offRoute = true },
    charDefaults = { active = nil },
    options = {
        { key = "panel", basic = true, group = L["Talent routes"], type = "check", label = L["Show the routes panel"],
          hint = L["A panel beside the talent window to pick, create and edit the profiles."] },
        { key = "ahead", group = L["Talent routes"], type = "number", min = 0, max = 10, step = 1, label = L["Upcoming points shown"],
          hint = L["How many points after the ones you can spend now are shown, dimmed, on the tree."] },
        { key = "offRoute", basic = true, group = L["Talent routes"], type = "check", label = L["Mark points off the route"],
          hint = L["Talents with more points than the route plans are tinted red."] },
    },
})
TR.mod = M

----------------------------------------------------------------------
-- Pure logic (tested offline)
----------------------------------------------------------------------

--- Steps not yet spent, in route order: { { index, step, rank } ... } where `rank` is the rank this step brings the talent to.
--- `rankOf(nodeID)` = points the talent has now (staged ones included).
function TR.Pending(steps, rankOf)
    local planned, out = {}, {}
    for i, s in ipairs(steps or {}) do
        local n = s.n
        planned[n] = (planned[n] or 0) + 1
        if (rankOf(n) or 0) < planned[n] then out[#out + 1] = { index = i, step = s, rank = planned[n] } end
    end
    return out
end

--- Points the route gives each talent: { [nodeID] = count }.
function TR.Planned(steps)
    local t = {}
    for _, s in ipairs(steps or {}) do t[s.n] = (t[s.n] or 0) + 1 end
    return t
end

--- Route positions of each talent: { [nodeID] = { i1, i2, ... } }.
function TR.Indexes(steps)
    local t = {}
    for i, s in ipairs(steps or {}) do
        local l = t[s.n]
        if not l then l = {}; t[s.n] = l end
        l[#l + 1] = i
    end
    return t
end

--- Remove the last point of `nodeID` from the route; true if one was removed.
function TR.RemoveLast(steps, nodeID)
    for i = #steps, 1, -1 do
        if steps[i].n == nodeID then tremove(steps, i); return true end
    end
    return false
end

local PREFIX = "TWT1"

--- Share string: TWT1;CLASS;node[.entry],node...;Name
function TR.Encode(p)
    local parts = {}
    for _, s in ipairs(p.steps or {}) do parts[#parts + 1] = s.e and (s.n .. "." .. s.e) or tostring(s.n) end
    return format("%s;%s;%s;%s", PREFIX, p.class or "", table.concat(parts, ","), p.name or "")
end

--- Profile table from a share string, or nil, error text.
function TR.Decode(text)
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local pre, class, list, name = text:match("^([^;]+);([^;]*);([^;]*);(.*)$")
    if pre ~= PREFIX then return nil, L["Not a talent route text."] end
    local steps = {}
    for item in list:gmatch("[^,]+") do
        local n, e = item:match("^(%d+)%.?(%d*)$")
        if not n then return nil, L["Not a talent route text."] end
        steps[#steps + 1] = { n = tonumber(n), e = e ~= "" and tonumber(e) or nil }
    end
    if name == "" then name = L["Imported route"] end
    return { name = name, class = class ~= "" and class or nil, steps = steps }
end

----------------------------------------------------------------------
-- Profiles
----------------------------------------------------------------------
local function playerClass()
    local _, token = UnitClass("player")
    return token
end

function TR.Profiles()
    local out, class = {}, playerClass()
    for id, p in pairs(M.db.profiles) do
        if not p.class or p.class == class then out[#out + 1] = { id = id, p = p } end
    end
    table.sort(out, function(a, b) return (a.p.name or "") < (b.p.name or "") end)
    return out
end

--- The route of the talent group you play (Specializations module: each group has its own; false = none chosen for that group),
--- else the character's route.
local function specProfile()
    local S = CW.Specs
    return S and S.enabled and S.Profile(S.Active()) or nil
end

--- Make `id` (or nil) the active route: for the talent group you play, and for the character.
function TR.SetActive(id)
    local sp = specProfile()
    if sp then sp.route = id or false end
    M.cdb.active = id
end

function TR.Active()
    local sp = specProfile()
    local id = M.cdb and M.cdb.active
    if sp and sp.route ~= nil then id = sp.route or nil end
    local p = id and M.db.profiles[id]
    if p and (not p.class or p.class == playerClass()) then return p, id end
    return nil
end

local function newId()
    local id = "r" .. (M.db.nextId or 1)
    M.db.nextId = (M.db.nextId or 1) + 1
    return id
end

function TR.Create(name, steps)
    local id = newId()
    M.db.profiles[id] = { name = name, class = playerClass(), steps = steps or {} }
    TR.SetActive(id)
    return id
end

function TR.Delete(id)
    M.db.profiles[id] = nil
    if M.cdb.active == id then M.cdb.active = nil end
    local S = CW.Specs
    if S then for g = 1, 2 do if S.Profile(g).route == id then S.Profile(g).route = nil end end end
end

----------------------------------------------------------------------
-- Game tree access (all guarded: the talent UI is load-on-demand and its methods are not ours)
----------------------------------------------------------------------
local tf -- PlayerSpellsFrame.TalentsFrame

local function call(obj, method, ...)
    local f = obj and obj[method]
    if type(f) ~= "function" then return nil end
    local ok, a, b = pcall(f, obj, ...)
    if ok then return a, b end
end

local function configID()
    return call(tf, "GetConfigID") or (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID())
end

local function nodeInfo(nodeID)
    local cfg = configID()
    if not (cfg and C_Traits and C_Traits.GetNodeInfo) then return nil end
    local ok, info = pcall(C_Traits.GetNodeInfo, cfg, nodeID)
    return ok and info or nil
end

local function rankOf(nodeID)
    local info = nodeInfo(nodeID)
    return info and (info.ranksPurchased or info.currentRank) or 0
end

--- Unspent points of the shown tree (staged spending counted), 0 if unknown.
local function unspent()
    local cfg, tree = configID(), call(tf, "GetTalentTreeID")
    if not (cfg and tree and C_Traits and C_Traits.GetTreeCurrencyInfo) then
        -- shortcut: no tree known -> the game's count of unspent points (staged spending not taken off)
        local ok, _, class, spec = pcall(C_ClassTalents.HasUnspentTalentPoints)
        return ok and ((class or 0) + (spec or 0)) or 0
    end
    local ok, list = pcall(C_Traits.GetTreeCurrencyInfo, cfg, tree, false)
    local n = 0
    for _, c in ipairs(ok and list or {}) do n = n + (c.quantity or 0) end
    return n
end

--- Talent name and icon of a node (an entry of it for choice nodes).
function TR.NodeLabel(nodeID, entryID)
    local info = nodeInfo(nodeID)
    entryID = entryID or (info and info.activeEntry and info.activeEntry.entryID) or (info and info.entryIDs and info.entryIDs[1])
    local cfg = configID()
    if entryID and cfg and C_Traits.GetEntryInfo then
        local ok, entry = pcall(C_Traits.GetEntryInfo, cfg, entryID)
        local def = ok and entry and entry.definitionID and C_Traits.GetDefinitionInfo and C_Traits.GetDefinitionInfo(entry.definitionID)
        if def then
            local spell = def.overriddenSpellID or def.spellID
            local name = def.overrideName or (spell and C_Spell.GetSpellName(spell))
            local icon = def.overrideIcon or (spell and C_Spell.GetSpellTexture(spell))
            if name then return name, icon, spell end
        end
    end
    return format(L["Talent %d"], nodeID), nil, nil
end

local function buttons()
    local out = {}
    if not tf then return out end
    local ok, iter, state, init = pcall(tf.EnumerateAllTalentButtons, tf)
    if not ok or type(iter) ~= "function" then return out end
    for b in iter, state, init do out[#out + 1] = b end
    return out
end

----------------------------------------------------------------------
-- Overlays on the talent buttons
----------------------------------------------------------------------
TR.editing = false
local overlays = {} -- [button] = overlay frame
local refresh -- forward

local function setOutline(o, key, a)
    local r, g, b = Theme.Color(key)
    for _, t in ipairs(o.edges) do t:SetVertexColor(r, g, b, a) end
end

local function overlayFor(b)
    local o = overlays[b]
    if o then return o end
    o = CreateFrame("Button", nil, b)
    o:SetAllPoints(b)
    o:SetFrameLevel(b:GetFrameLevel() + 6)
    o:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    o.glow = o:CreateTexture(nil, "BACKGROUND")
    o.glow:SetTexture(Theme.Art.glow or Theme.WHITE)
    o.glow:SetBlendMode("ADD")
    o.glow:SetPoint("TOPLEFT", -14, 14); o.glow:SetPoint("BOTTOMRIGHT", 14, -14)
    o.tint = o:CreateTexture(nil, "ARTWORK")
    o.tint:SetTexture(Theme.WHITE)
    o.tint:SetPoint("TOPLEFT", 3, -3); o.tint:SetPoint("BOTTOMRIGHT", -3, 3)
    o.edges = {}
    -- a 2 px square outline just outside the button: top, bottom (horizontal) then left, right (vertical)
    local function corner(pt) return pt:find("LEFT") and -2 or 2, pt:find("TOP") and 2 or -2 end
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = o:CreateTexture(nil, "OVERLAY")
        t:SetTexture(Theme.WHITE)
        t:SetPoint(side[1], corner(side[1]))
        t:SetPoint(side[2], corner(side[2]))
        if side[3] then t:SetHeight(2) else t:SetWidth(2) end
        o.edges[#o.edges + 1] = t
    end
    o.badgeBg = o:CreateTexture(nil, "OVERLAY", nil, 1)
    o.badgeBg:SetTexture(Theme.WHITE)
    o.badge = o:CreateFontString(nil, "OVERLAY", nil, 2) -- above its background (sublevel 1)
    o.badge:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    o.badge:SetPoint("TOPLEFT", o, "TOPLEFT", -4, 5)
    o.badgeBg:SetPoint("TOPLEFT", o.badge, "TOPLEFT", -2, 1)
    o.badgeBg:SetPoint("BOTTOMRIGHT", o.badge, "BOTTOMRIGHT", 2, -1)
    o.pulse = o:CreateAnimationGroup()
    o.pulse:SetLooping("BOUNCE")
    local a = o.pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.7)
    o:SetScript("OnClick", function(self, mouse) TR.EditClick(self, mouse) end)
    o:SetScript("OnEnter", function(self) TR.EditTooltip(self) end)
    o:SetScript("OnLeave", GameTooltip_Hide)
    overlays[b] = o
    return o
end

local function clear(o)
    o.glow:Hide(); o.tint:Hide(); o.badge:SetText(""); o.badgeBg:Hide()
    for _, t in ipairs(o.edges) do t:Hide() end
    o.pulse:Stop(); o:SetAlpha(1)
end

local function showEdges(o, on) for _, t in ipairs(o.edges) do t:SetShown(on) end end

local function badge(o, text, key)
    o.badge:SetText(text)
    o.badge:SetTextColor(Theme.Color(key))
    local r, g, b = Theme.Color("bg")
    o.badgeBg:SetVertexColor(r, g, b, 0.85)
    o.badgeBg:Show()
end

--- Draw guide or edit marks on every button of the shown tree.
local function paint()
    local p = TR.Active()
    local list = buttons()
    local live = {}
    for _, b in ipairs(list) do live[b] = true end
    for b, o in pairs(overlays) do if not live[b] then clear(o); o:EnableMouse(false); o:Hide() end end
    if not (M.enabled and p) then
        for _, o in pairs(overlays) do clear(o); o:EnableMouse(false) end
        return
    end
    local steps = p.steps
    if TR.editing then
        local idx = TR.Indexes(steps)
        for _, b in ipairs(list) do
            local o = overlayFor(b)
            clear(o); o:Show(); o:EnableMouse(true)
            o.nodeID = call(b, "GetNodeID")
            local l = o.nodeID and idx[o.nodeID]
            if l then
                local txt = #l > 3 and (l[1] .. "…" .. l[#l]) or table.concat(l, "·")
                badge(o, txt, "goldBright")
                showEdges(o, true); setOutline(o, "gold", 1)
            end
        end
        return
    end
    -- guide
    local pending = TR.Pending(steps, rankOf)
    local now = unspent()
    local shown = now + max(0, M.db.ahead or 0)
    if now == 0 then shown = max(shown, 1) end
    local mark = {} -- [nodeID] = { first index, count, isNow }
    for k = 1, min(#pending, shown) do
        local q = pending[k]
        local m = mark[q.step.n]
        if not m then m = { first = q.index, count = 0, now = k <= now }; mark[q.step.n] = m end
        m.count = m.count + 1
    end
    local planned = M.db.offRoute and TR.Planned(steps)
    for _, b in ipairs(list) do
        local o = overlayFor(b)
        clear(o); o:Show(); o:EnableMouse(false)
        local nodeID = call(b, "GetNodeID")
        o.nodeID = nodeID
        local m = nodeID and mark[nodeID]
        if m then
            -- now: bright gold, pulsing; upcoming: plain gold, steady (must still read on a greyed, unaffordable talent)
            local key = m.now and "goldBright" or "gold"
            local r, g, bl = Theme.Color(key)
            o.glow:SetVertexColor(r, g, bl, m.now and 0.9 or 0.6); o.glow:Show()
            showEdges(o, true); setOutline(o, key, m.now and 1 or 0.9)
            badge(o, m.count > 1 and format("%d +%d", m.first, m.count - 1) or tostring(m.first), key)
            if m.now then o.pulse:Play() end
        elseif planned and nodeID then
            local have = rankOf(nodeID)
            if have > (planned[nodeID] or 0) then
                local r, g, bl = Theme.Color("remaining")
                o.tint:SetVertexColor(r, g, bl, 0.35); o.tint:Show()
            end
        end
    end
end

----------------------------------------------------------------------
-- Editing
----------------------------------------------------------------------
local function nodeChoices(nodeID)
    local info = nodeInfo(nodeID)
    return info and info.entryIDs or {}, info and (info.maxRanks or info.totalMaxRanks) or 1
end

function TR.EditClick(o, mouse)
    local p = TR.Active()
    if not (TR.editing and p and o.nodeID) then return end
    local n = o.nodeID
    local entries, maxRanks = nodeChoices(n)
    if mouse == "RightButton" then
        TR.RemoveLast(p.steps, n)
    elseif IsShiftKeyDown() and #entries > 1 then
        -- next choice for every point of this talent
        local cur
        for _, s in ipairs(p.steps) do if s.n == n then cur = s.e end end
        local nxt = entries[1]
        for i, e in ipairs(entries) do if e == cur then nxt = entries[i % #entries + 1] end end
        local any
        for _, s in ipairs(p.steps) do if s.n == n then s.e = nxt; any = true end end
        if not any then tinsert(p.steps, { n = n, e = nxt }) end
    else
        local have = TR.Planned(p.steps)[n] or 0
        if have >= maxRanks then
            UIErrorsFrame:AddMessage(L["This talent is already at its maximum rank in the route."], Theme.Color("remaining"))
            return
        end
        local e
        if #entries > 1 then
            for _, s in ipairs(p.steps) do if s.n == n then e = s.e end end
            e = e or entries[1]
        end
        tinsert(p.steps, { n = n, e = e })
    end
    refresh()
    TR.EditTooltip(o)
end

function TR.EditTooltip(o)
    if not (TR.editing and o.nodeID) then return end
    local name, _, spell = TR.NodeLabel(o.nodeID)
    GameTooltip:SetOwner(o, "ANCHOR_RIGHT")
    if spell then GameTooltip:SetSpellByID(spell) else GameTooltip:SetText(name) end
    local p = TR.Active()
    local l = p and TR.Indexes(p.steps)[o.nodeID]
    local _, maxRanks = nodeChoices(o.nodeID)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(format(L["In the route: %d / %d"], l and #l or 0, maxRanks), Theme.Color("goldBright"))
    GameTooltip:AddLine(L["Left click: add a point. Right click: remove one."], Theme.Color("muted"))
    if #(nodeChoices(o.nodeID)) > 1 then GameTooltip:AddLine(L["Shift + click: next choice."], Theme.Color("muted")) end
    GameTooltip:Show()
end

--- A new route from the points spent now, top of the tree first (a starting point to reorder by hand).
function TR.FromTree()
    local nodes = {}
    for _, b in ipairs(buttons()) do
        local n = call(b, "GetNodeID")
        local info = n and nodeInfo(n)
        local have = info and (info.ranksPurchased or 0) or 0
        if have > 0 then nodes[#nodes + 1] = { n = n, have = have, y = info.posY or 0, x = info.posX or 0,
            e = info.entryIDs and #info.entryIDs > 1 and info.activeEntry and info.activeEntry.entryID or nil } end
    end
    table.sort(nodes, function(a, b) if a.y ~= b.y then return a.y < b.y end return a.x < b.x end)
    local steps = {}
    for _, d in ipairs(nodes) do for _ = 1, d.have do steps[#steps + 1] = { n = d.n, e = d.e } end end
    return steps
end

----------------------------------------------------------------------
-- Panel beside the talent window
----------------------------------------------------------------------
----------------------------------------------------------------------
-- Taking the next point: stage it in the config, as a click on the talent would. The game's own "Apply changes" button
-- still commits (a click by the player, never by us). C_Traits is called directly, not through the talent frame's methods,
-- so none of the frame's own state is written by addon code.
----------------------------------------------------------------------

--- The next route point and why it cannot be taken now (nil when it can).
function TR.NextPoint()
    local p = TR.Active()
    if not p then return nil, L["Pick or create a route."] end
    if TR.editing then return nil, L["Finish editing first."] end
    local q = TR.Pending(p.steps, rankOf)[1]
    if not q then return nil, L["The route is done."] end
    if unspent() <= 0 then return q, L["No talent point to spend."] end
    if C_ClassTalents and C_ClassTalents.GetStarterBuildActive and C_ClassTalents.GetStarterBuildActive() then
        return q, L["The starter build is active: take this point on the tree."]
    end
    return q, nil
end

--- Stage one point (the next of the route); true if the talent gained a rank.
local function stage(q)
    local cfg, n = configID(), q.step.n
    local info = nodeInfo(n)
    if not (cfg and info) then return false end
    local before = info.ranksPurchased or 0
    local entries = info.entryIDs or {}
    local ok, done
    if #entries > 1 and before == 0 then -- a choice talent is bought by picking its entry
        ok, done = pcall(C_Traits.SetSelection, cfg, n, q.step.e or entries[1])
    else
        ok, done = pcall(C_Traits.PurchaseRank, cfg, n)
    end
    return ok and done and rankOf(n) > before or false
end

--- Take the next point of the route, or with `all` every point you can spend now, in route order.
function TR.TakeNext(all)
    local q, why = TR.NextPoint()
    if why then UIErrorsFrame:AddMessage(why, Theme.Color("remaining")); return 0 end
    local taken = 0
    for _ = 1, 100 do
        if not stage(q) then
            if taken == 0 then UIErrorsFrame:AddMessage(format(L["%s cannot be taken yet (prerequisite or points missing)."], (TR.NodeLabel(q.step.n, q.step.e))), Theme.Color("remaining")) end
            break
        end
        taken = taken + 1
        if not all then break end
        q, why = TR.NextPoint()
        if why then break end
    end
    refresh()
    return taken
end

local panel

local function profileChoices()
    local out = { { "", L["(no route)"] } }
    for _, r in ipairs(TR.Profiles()) do out[#out + 1] = { r.id, r.p.name or r.id } end
    return out
end

local function say(msg) print("|cffc88e23TemperedWorks|r " .. msg) end

local function buildPanel()
    if panel then return end
    local psf = _G.PlayerSpellsFrame
    panel = CreateFrame("Frame", nil, tf, "BackdropTemplate")
    panel:SetSize(230, 500)
    panel:SetPoint("TOPLEFT", psf or tf, "TOPRIGHT", 4, -24)
    panel:SetFrameStrata(tf:GetFrameStrata())
    panel:EnableMouse(true)
    Theme.Surface(panel, "bg", "border")

    panel.title = Theme.CreateTitle(panel, 15, "sand")
    panel.title:SetPoint("TOPLEFT", 12, -10)
    panel.title:SetText(L["Talent routes"])

    local y = -36
    local function place(w, h, x) w:SetPoint("TOPLEFT", x or 10, y); y = y - (h or 26) - 6 end

    panel.dd = Theme.CreateDropdown(panel, 180, profileChoices, function(v)
        TR.SetActive(v ~= "" and v or nil)
        TR.editing = false
        refresh()
    end)
    panel.delBtn = Theme.CreateIconButton(panel, 24, "x", L["Delete this route (no undo)."], "tw-icon-trash")
    panel.delBtn:SetPoint("TOPRIGHT", -10, y + 1)
    panel.delBtn:SetScript("OnClick", function()
        local _, id = TR.Active(); if id then TR.Delete(id); TR.editing = false; refresh() end
    end)
    place(panel.dd, 22)

    panel.name = Theme.CreateEditBox(panel, 210, 22)
    panel.name:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        local p = TR.Active()
        local t = self:GetText():gsub("^%s+", ""):gsub("%s+$", "")
        if p and t ~= "" then p.name = t end
        refresh()
    end)
    place(panel.name, 22)

    local function row(defs)
        local x = 10
        local w = floor((210 - 6 * (#defs - 1)) / #defs)
        for _, d in ipairs(defs) do
            local b = Theme.CreateButton(panel, w, 24, d[1])
            b:SetPoint("TOPLEFT", x, y)
            b:SetScript("OnClick", d[2])
            if d[3] then
                b:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(d[1]); GameTooltip:AddLine(d[3], 1, 1, 1, true); GameTooltip:Show()
                end)
                b:SetScript("OnLeave", GameTooltip_Hide)
            end
            panel[d[4]] = b
            x = x + w + 6
        end
        y = y - 30
    end

    row({
        { L["New"], function()
            TR.Create(format(L["Route %d"], #TR.Profiles() + 1)); TR.editing = true; refresh()
        end, L["An empty route for this class, opened for editing."], "newBtn" },
        { L["From tree"], function()
            TR.Create(L["Current talents"], TR.FromTree()); TR.editing = true; refresh()
        end, L["A route made of the points spent now, top of the tree first: reorder it by removing and adding points."], "treeBtn" },
    })
    row({
        { L["Edit"], function() if TR.Active() then TR.editing = not TR.editing; refresh() end end,
          L["Click the talents in the order you want to spend the points. Nothing is spent while editing."], "editBtn" },
        { L["Undo"], function()
            local p = TR.Active(); if p and #p.steps > 0 then tremove(p.steps); refresh() end
        end, L["Remove the last point of the route."], "undoBtn" },
    })
    row({
        { L["Export"], function()
            local p = TR.Active(); if p then CW.ReportView.Show(p.name or "", TR.Encode(p)) end
        end, L["A text to share this route."], "exportBtn" },
        { L["Import"], function()
            CW.ReportView.Ask(L["Import a talent route"], function(text)
                local p, err = TR.Decode(text)
                if not p then say(err); return end
                if p.class and p.class ~= playerClass() then say(L["This route is for another class."]); return end
                TR.Create(p.name, p.steps); refresh(); say(format(L["Route imported: %s"], p.name))
            end)
        end, L["Paste a route shared by another player."], "importBtn" },
    })

    panel.status = Theme.CreateFontString(panel, 12, "text")
    panel.status:SetPoint("TOPLEFT", 12, y - 2); panel.status:SetPoint("RIGHT", -12, 0)
    panel.status:SetJustifyH("LEFT")
    y = y - 22
    panel.lines = {}
    for i = 1, 8 do
        local l = CreateFrame("Frame", nil, panel)
        l:SetSize(210, 20)
        -- chained under the status line, which wraps to two lines in French: the list follows its real height
        if i == 1 then l:SetPoint("TOPLEFT", panel.status, "BOTTOMLEFT", -2, -8) else l:SetPoint("TOPLEFT", panel.lines[i - 1], "BOTTOMLEFT", 0, -2) end
        l.icon = l:CreateTexture(nil, "ARTWORK")
        l.icon:SetSize(18, 18); l.icon:SetPoint("LEFT", 0, 0)
        l.text = Theme.CreateFontString(l, 12, "text")
        l.text:SetPoint("LEFT", l.icon, "RIGHT", 6, 0); l.text:SetPoint("RIGHT", 0, 0)
        l.text:SetJustifyH("LEFT"); l.text:SetWordWrap(false)
        panel.lines[i] = l
    end
    panel.hint = Theme.CreateFontString(panel, 11, "muted")
    panel.hint:SetPoint("BOTTOMLEFT", 12, 10); panel.hint:SetPoint("RIGHT", -12, 0)
    panel.take = Theme.CreatePrimaryButton(panel, 210, 26, L["Take the next point"])
    panel.take:SetPoint("BOTTOMLEFT", 10, 44)
    panel.take:SetScript("OnClick", function() TR.TakeNext(IsShiftKeyDown()) end)
    panel.take:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Take the next point"])
        local q, why = TR.NextPoint()
        if q then GameTooltip:AddLine(format("%d. %s (%d)", q.index, (TR.NodeLabel(q.step.n, q.step.e)), q.rank), Theme.Color("goldBright")) end
        if why then GameTooltip:AddLine(why, Theme.Color("remaining")) end
        GameTooltip:AddLine(L["Shift + click: every point you can spend now, in route order."], 1, 1, 1, true)
        GameTooltip:AddLine(L["The points are staged: click Apply changes on the talent window to learn them."], Theme.Color("muted"))
        GameTooltip:Show()
    end)
    panel.take:SetScript("OnLeave", GameTooltip_Hide)
    panel.hint:SetJustifyH("LEFT")
end

local function paintPanel()
    if not panel then return end
    local show = M.enabled and M.db.panel and tf and tf:IsVisible()
    panel:SetShown(show and true or false)
    if not show then return end
    local p, id = TR.Active()
    panel.dd:SetValue(id or "")
    if not panel.name:HasFocus() then panel.name:SetText(p and p.name or "") end
    for _, k in ipairs({ "editBtn", "undoBtn", "exportBtn", "delBtn" }) do panel[k]:SetEnabled(p and true or false) end
    local _, why = TR.NextPoint()
    panel.take:SetEnabled(not why)
    panel.take:SetAlpha(why and 0.45 or 1) -- the themed button has no disabled look of its own; its tooltip still says why
    panel.name:SetEnabled(p and true or false)
    panel.editBtn.text:SetText(TR.editing and L["Done"] or L["Edit"])
    Theme.SetBorderColor(panel.editBtn, TR.editing and "gold" or "border")
    for _, l in ipairs(panel.lines) do l:Hide() end
    if not p then
        panel.status:SetText(L["Pick or create a route."])
        panel.hint:SetText("")
        return
    end
    if TR.editing then
        panel.status:SetText(format(L["Editing: %d points"], #p.steps))
        panel.hint:SetText(L["Left click: add a point. Right click: remove one."])
        -- the last points added, newest first
        for i = 1, #panel.lines do
            local k = #p.steps - i + 1
            local s = p.steps[k]
            if not s then break end
            local l = panel.lines[i]
            local name, icon = TR.NodeLabel(s.n, s.e)
            l.icon:SetTexture(icon or Theme.IconPath("star"))
            l.text:SetText(format("%d. %s", k, name))
            l.text:SetTextColor(Theme.Color(i == 1 and "sand" or "text"))
            l:Show()
        end
        return
    end
    local pending = TR.Pending(p.steps, rankOf)
    local now = unspent()
    if #pending == 0 then
        panel.status:SetText(format(L["Route done (%d points)."], #p.steps))
    else
        panel.status:SetText(format(L["%d / %d points spent, %d to spend now"], #p.steps - #pending, #p.steps, min(now, #pending)))
    end
    panel.hint:SetText(#pending > 0 and L["Glowing talents: spend there, in number order."] or "")
    for i = 1, #panel.lines do
        local q = pending[i]
        if not q then break end
        local l = panel.lines[i]
        local name, icon = TR.NodeLabel(q.step.n, q.step.e)
        l.icon:SetTexture(icon or Theme.IconPath("star"))
        l.text:SetText(format("%d. %s (%d)", q.index, name, q.rank))
        l.text:SetTextColor(Theme.Color(i <= now and "goldBright" or (i == 1 and "sand" or "muted")))
        l:Show()
    end
end

----------------------------------------------------------------------
-- Wiring
----------------------------------------------------------------------
local queued
local function doRefresh()
    queued = false
    if not tf then return end
    if not M.enabled then TR.editing = false end
    paint()
    paintPanel()
end
refresh = function()
    if queued then return end
    queued = true
    C_Timer.After(0, doRefresh) -- one pass after the game has finished updating its buttons
end
TR.Refresh = refresh

local hooked
local function attach()
    if hooked then return end
    tf = _G.PlayerSpellsFrame and _G.PlayerSpellsFrame.TalentsFrame
    if not tf then return end
    hooked = true
    buildPanel()
    tf:HookScript("OnShow", refresh)
    tf:HookScript("OnHide", function() TR.editing = false; if panel then panel:Hide() end end)
    for _, method in ipairs({ "UpdateAllButtons", "OnTraitConfigUpdated", "SetConfigID", "SetTalentTreeID" }) do
        if type(tf[method]) == "function" then hooksecurefunc(tf, method, refresh) end
    end
    refresh()
end

for _, ev in ipairs({ "TRAIT_NODE_CHANGED", "TRAIT_CONFIG_UPDATED", "TRAIT_TREE_CURRENCY_INFO_UPDATED", "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE" }) do
    M:On(ev, function() if tf and tf:IsVisible() then refresh() end end)
end

function M:OnEnable()
    if CW.Specs and not self.specHooked then -- another talent group, another route
        self.specHooked = true
        CW.Specs.Listen(function(why) if self.enabled and why ~= "context" then TR.editing = false; refresh() end end)
    end
    if EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded("Blizzard_PlayerSpells", attach)
    else
        attach()
    end
    refresh()
end
function M:OnDisable() TR.editing = false; doRefresh() end
function M:OnOption() refresh() end

CW.Modules.RegisterCommand(M, "talents", function(_, arg, _, say2)
    local p = TR.Active()
    if not p then say2(L["No talent route active on this character."]); return end
    local pending = TR.Pending(p.steps, rankOf)
    say2(format("%s: %d / %d", p.name or "", #p.steps - #pending, #p.steps))
    for i = 1, min(5, #pending) do
        local q = pending[i]
        say2(format("  %d. %s (%d)", q.index, (TR.NodeLabel(q.step.n, q.step.e)), q.rank))
    end
end)
