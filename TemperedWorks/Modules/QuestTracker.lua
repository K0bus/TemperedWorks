local ADDON_NAME, CW = ...
local L = CW.L

-- QuestTracker: restyles the game's own quest tracker in place (font, sizes, colours, scale, background, position, item
-- buttons). The tracker itself is never hidden, re-parented or rebuilt: its secure item buttons, objectives and timers keep
-- working exactly as the game made them. Everything it touches is remembered and put back when the module is turned off.
-- The frame names differ between clients: `/tw quests probe` prints what this client has.
local Theme, HUD = CW.Theme, CW.HUD
local format, floor, max = string.format, math.floor, math.max

local Q = {}
CW.QuestTracker = Q

local ROOTS = { "ObjectiveTrackerFrame", "QuestWatchFrame" } -- first one that exists wins
local TITLE_MIN = 12.5 -- a tracker line drawn at least this big by the game is a quest title (heuristic, see probe)

----------------------------------------------------------------------
-- Pure helpers (tested offline)
----------------------------------------------------------------------

--- Progress shown as "3/10" (game), "30%" or "3/10 (30%)". Text without "n/m" is returned untouched.
function Q.FormatProgress(text, mode)
    if type(text) ~= "string" or mode == "count" or mode == nil then return text end
    return (text:gsub("(%d+)%s*/%s*(%d+)", function(a, b)
        a, b = tonumber(a), tonumber(b)
        if not b or b == 0 then return nil end
        local pct = format("%d%%", floor(a / b * 100 + 0.5))
        return mode == "percent" and pct or format("%d/%d (%s)", a, b, pct)
    end, 1))
end

--- True when an objective line reads as finished: "n/n" or the game's "(Complete)" / "Done" word.
function Q.IsDone(text)
    if type(text) ~= "string" then return false end
    local a, b = text:match("(%d+)%s*/%s*(%d+)")
    if a and tonumber(b) > 0 then return tonumber(a) >= tonumber(b) end
    return false
end

--- Title or objective, from the size the game drew the line at.
function Q.IsTitle(origSize) return (origSize or 0) >= TITLE_MIN end

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local FONTS = Theme.FontChoices()
local W, T, C, I, F = L["Window"], L["Text"], L["Content"], L["Items"], L["Colours"]
local Z, P, Y = L["Zone quests"], L["Progress window"], L["Tracker"]

local M = CW.Modules.Register("QuestTracker", {
    category = "world",
    title = L["Quest tracker"],
    desc = L["Customise the game's quest tracker: size, font, colours, background and position. Every detail, item buttons included, stays."],
    icon = "list",
    default = false,
    defaults = {
        move = false, scale = 100, bgAlpha = 0, border = false, strata = "default",
        font = "default", titleSize = 14, objSize = 12, outline = "none", lineGap = 0,
        progress = "count", dimDone = true,
        itemScale = 100, itemArea = "dim", itemGlow = true,
        custom = true, accordion = true, autoOpen = true, showAll = false, showLevel = true, listWidth = 260, -- (a stale unused `width` key may sit in old saved settings: the own tracker reads listWidth)
        failToast = true, autoTrack = false, zonePriority = true, untrackOthers = false,
        useMap = true, popup = true, popupInList = false, showJourney = true, hideSpfTracker = true, spfHidden = false, journeySteps = 5, popupTarget = true, popupProgress = true, popupHold = 6, popupLinger = 2, popupScale = 100, popupOpacity = 100, popupSparks = true, popupSize = 12,
        heatmap = true, heatAll = false, heatMini = true, heatRing = false, heatRingQuest = false, areaFromHeat = true, heatButton = true, hideVanilla = false, popupArea = true, popupStay = true, areaMargin = 25, areaLinger = 3,
        titleColorOn = false, titleColor = { 1, 0.82, 0 }, todoColor = { 1, 1, 1 }, doneColor = { 0.5, 0.5, 0.5 },
    },
    charDefaults = { open = {}, untrackedOpen = {}, retake = {}, seenFailed = {} }, -- zone sections left open in the own tracker; zones whose "not tracked" line is unfolded
    options = {
        { key = "custom", basic = true, group = Y, type = "check", label = L["Use TemperedWorks's own tracker"], hint = L["Replaces the game's tracker with one that groups quests by zone in folding sections. Turn off to keep the game's tracker (restyled by the other pages)."] },
        { key = "showJourney", basic = true, group = Y, type = "check", label = L["Show the Shortest Path journey"], hint = L["A \"Journey\" section at the top of the own tracker shows where Shortest Path Forever is guiding you: the destination, the time left and the next steps. Click pauses it, right click skips a step, shift-click stops it (a journey started by an addon). Needs the own tracker and Shortest Path Forever."] },
        { key = "hideSpfTracker", group = Y, type = "check", label = L["Hide Shortest Path's own tracker"], hint = L["Turns off the journey block of Shortest Path Forever's tracker (its setting \"journey tracker\") while the Journey section is shown, and back on afterwards. The arrow, the pins and the map line keep guiding."] },
        { key = "journeySteps", group = Y, type = "number", min = 1, max = 10, step = 1, label = L["Journey steps shown"], hint = L["How many steps of the journey are listed."] },
        { key = "accordion", basic = true, group = Y, type = "check", label = L["Accordion"], hint = L["Opening a zone folds the others."] },
        { key = "autoOpen", basic = true, group = Y, type = "check", label = L["Open the current zone"], hint = L["When you enter a zone, its section opens."] },
        { key = "showAll", group = Y, type = "check", label = L["Show every quest of the log"], hint = L["Not only the tracked ones: the whole quest log, by zone."] },
        { key = "showLevel", group = Y, type = "check", label = L["Show quest levels"], hint = L["The level in front of each quest name."] },
        { key = "failToast", group = Y, type = "check", label = L["Failed quest notification"], hint = L["A notification when a quest fails; clicking it abandons the quest and guides you to its giver to take it again."] },
        { key = "listWidth", group = Y, type = "number", min = 150, max = 500, step = 10, label = L["Tracker width"], hint = L["Width of the own tracker. Drag it while the widgets are unlocked (Settings > General)."] },
        { key = "move", group = W, type = "check", label = L["Use my own position"], hint = L["Anchors the tracker to a widget you can drag while the widgets are unlocked (Settings > General)."] },
        { key = "scale", basic = true, group = W, type = "number", min = 50, max = 200, step = 5, label = L["Scale (%)"], hint = L["Size of the whole tracker, item buttons included. In the widget editor, drag its bottom-right corner to resize it."] },
        { key = "bgAlpha", basic = true, group = W, type = "number", min = 0, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["A panel behind the tracker. 0 shows none."] },
        { key = "border", group = W, type = "check", label = L["Background border"], hint = L["A thin border around the background panel."] },
        { key = "strata", group = W, type = "choice", label = L["Layer"], hint = L["Whether the tracker draws over or under other windows."],
          choices = { { "default", L["Game default"] }, { "BACKGROUND", L["Behind"] }, { "MEDIUM", L["Normal"] }, { "HIGH", L["In front"] } } },
        { key = "font", basic = true, group = T, type = "choice", choices = FONTS, label = L["Font"], hint = L["The game's fonts; the first one follows your client's language."] },
        { key = "titleSize", group = T, type = "number", min = 8, max = 30, step = 1, label = L["Quest title size"], hint = L["Size of the quest names."] },
        { key = "objSize", group = T, type = "number", min = 8, max = 26, step = 1, label = L["Objective text size"], hint = L["Size of the objectives under each quest."] },
        { key = "outline", group = T, type = "choice", label = L["Text outline"], hint = L["Makes the text easier to read over bright scenery."],
          choices = { { "none", L["None"] }, { "OUTLINE", L["Thin"] }, { "THICKOUTLINE", L["Thick"] } } },
        { key = "progress", group = C, type = "choice", label = L["Progress format"], hint = L["How objective counts are written."],
          choices = { { "count", L["Count (3/10)"] }, { "percent", L["Percent (30%)"] }, { "both", L["Both (3/10 (30%))"] } } },
        { key = "dimDone", group = C, type = "check", label = L["Dim finished objectives"], hint = L["Finished objectives use the finished colour (Colours page)."] },
        { key = "itemScale", group = I, type = "number", min = 50, max = 200, step = 5, label = L["Item button size (%)"], hint = L["Size of the quest item buttons. The items stay usable exactly as in the game."] },
        { key = "itemArea", group = I, type = "choice", label = L["Item button outside the quest area"], hint = L["What the item button does when you are not in the quest's area (the blue zone). Quests without area data are never dimmed."],
          choices = { { "always", L["Always fully visible"] }, { "dim", L["Dimmed"] }, { "hide", L["Hidden"] } } },
        { key = "itemGlow", group = I, type = "check", label = L["Highlight it inside the area"], hint = L["A gold ring around the item button while you are in the quest's area."] },
        { key = "titleColorOn", group = F, type = "check", label = L["Use a fixed title colour"], hint = L["Otherwise the game's own difficulty colours are kept."] },
        { key = "titleColor", group = F, type = "color", label = L["Title colour"], hint = L["Used when the fixed title colour is on."] },
        { key = "todoColor", group = F, type = "color", label = L["Objective colour"], hint = L["Colour of objectives still to do."] },
        { key = "doneColor", group = F, type = "color", label = L["Finished objective colour"], hint = L["Colour of completed objectives."] },
        { key = "autoTrack", basic = true, group = Z, type = "check", label = L["Track the quests of the current zone"], hint = L["Quests listed under the zone you are in are added to the tracker automatically, up to the game's limit."] },
        { key = "useMap", basic = true, group = Z, type = "check", label = L["Use positions on the map"], hint = L["A quest counts as being in the current zone when it has a point (objective, giver or hand-in) on the map you are on, whatever header the quest log files it under."] },
        { key = "zonePriority", group = Z, type = "check", label = L["Zone quests first"], hint = L["The section of the current zone is always at the top of the own tracker, before the other zones."] },
        { key = "untrackOthers", group = Z, type = "check", label = L["Stop tracking other zones"], hint = L["Quests of other zones leave the tracker, which keeps room for the zone you are in. A quest you untrack yourself is not added back."] },
        { key = "heatmap", basic = true, group = Z, type = "check", label = L["Quest heat map on the world map"], hint = L["Draws a glow on the world map where the objectives of your tracked quests are found, brighter where several overlap. Needs Questie. Works without any guide."] },
        { key = "heatMini", group = Z, type = "check", label = L["Heat map on the minimap"], hint = L["The same glow on the minimap, around you, where the objectives of your quests are within its range."] },
        { key = "heatRing", group = Z, type = "check", label = L["Outline the heat map areas"], hint = L["Draws a line round the outside of the glow on the world map, the way the game outlines its quest areas."] },
        { key = "heatRingQuest", group = Z, type = "check", label = L["Outline each quest separately"], hint = L["The outline is drawn for each quest on its own, in its own colour, instead of one outline round all the areas together. The hover lists the quests whose circle is under the cursor."] },
        { key = "areaFromHeat", basic = true, group = Z, type = "check", label = L["Quest areas from the heat map"], hint = L["The quest tracker (progress window, item buttons) uses the areas the heat map computed from Questie, the same as the circles, to know whether you are in a quest's area. Falls back on the game's own area when a quest has none. Needs the heat map on."] },
        { key = "heatAll", group = Z, type = "check", label = L["Heat map: every quest of the log"], hint = L["Off: only the tracked quests."] },
        { key = "hideVanilla", basic = true, group = Z, type = "check", label = L["Hide the game's quest areas on the map"], hint = L["Hides the blue quest areas the game draws on the world map and the minimap; the quest markers stay. Right click the TemperedWorks button on the map to switch it."] },
        { key = "heatButton", basic = true, group = Z, type = "check", label = L["TemperedWorks button on the map"], hint = L["A button on the world map, next to the Questie ones. Left click: the heat map. Right click: the game's blue quest areas."] },
        { key = "popup", basic = true, group = P, type = "check", label = L["Show the progress window"], hint = L["A small window with a bar per objective of the quest you are working on."] },
        { key = "popupInList", basic = true, group = P, type = "check", label = L["Show it in the quest list"], hint = L["The progress bars become a section at the top of the own quest tracker, below the dungeon section when there is one, instead of a floating window. Needs the own tracker."] },
        { key = "popupTarget", group = P, type = "check", label = L["When I target an objective"], hint = L["Targeting or pointing at a creature a tracked quest asks for shows the window. The game gives no distance to objectives: this is the closest trigger."] },
        { key = "popupProgress", group = P, type = "check", label = L["When an objective advances"], hint = L["Shows the window each time a count goes up (a kill, an item picked up)."] },
        { key = "popupHold", group = P, type = "number", min = 1, max = 20, step = 1, label = L["Display time (seconds)"], hint = L["How long the window stays visible."] },
        { key = "popupLinger", group = P, type = "number", min = 0, max = 10, step = 1, label = L["Delay after losing the target (seconds)"], hint = L["The window stays up while you target a creature the quest asks for, then this long after the target is lost or dies."] },
        { key = "popupScale", group = P, type = "number", min = 50, max = 200, step = 5, label = L["Window scale (%)"], hint = L["Size of the progress window (not used when it is shown in the quest list). While the widgets are unlocked (Settings > General), drag it to move it and drag its bottom-right corner to resize it."] },
        { key = "popupOpacity", group = P, type = "number", min = 0, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["How opaque the progress window's background and border are; text and bars stay fully visible. Not used when it is shown in the quest list (that follows the tracker's own background opacity)."] },
        { key = "popupSparks", group = P, type = "check", label = L["Sparkles on progress bars"], hint = L["Small sparks at the end of a bar while it fills and a burst when the objective is done."] },
        { key = "popupArea", group = P, type = "check", label = L["When I enter a quest area"], hint = L["Shows the window when you walk into the area of a tracked quest (the blue zone on the minimap and map)."] },
        { key = "popupStay", group = P, type = "check", label = L["Keep it open while I am in the area"], hint = L["The window stays up, with live bars, as long as you are in the quest's area (margin included), then fades after the display time."] },
        { key = "areaMargin", group = P, type = "number", min = 0, max = 100, step = 5, label = L["Area margin (yards)"], hint = L["Extra distance around the area. With the game's area test, it keeps the window open that far outside the edge; with only a quest point, the area is a 60-yard circle plus this margin."] },
        { key = "areaLinger", group = P, type = "number", min = 0, max = 15, step = 1, label = L["Area exit delay (seconds)"], hint = L["The area still counts for this long after you step out of it, so its edge does not make the window flicker."] },
        { key = "popupSize", group = P, type = "number", min = 8, max = 20, step = 1, label = L["Window text size"], hint = L["Size of the objective names in the window; it uses the font of the Text page."] },
    },
    subpages = {
        { title = Y, icon = "list", groups = { Y }, desc = L["Which tracker is used and how its zone sections behave."] },
        { title = Z, icon = "pin", groups = { Z }, desc = L["Track the quests of the zone you are in, and keep them first."] },
        { title = P, icon = "star", groups = { P }, desc = L["The window with progress bars that appears as you work on an objective."] },
        { title = W, icon = "gear", groups = { W }, desc = L["Scale, background, layer and position of the tracker."] },
        { title = T, icon = "list", groups = { T }, desc = L["Font, sizes and outline."] },
        { title = C, icon = "pin", groups = { C }, desc = L["What the lines say and how finished ones look."] },
        { title = I, icon = "star", groups = { I }, desc = L["The quest item buttons, and what the quest area does to them."] },
        { title = F, icon = "coin_gold", groups = { F }, desc = L["Colours of titles and objectives."], extra = true },
    },
    extra = function(B, m)
        B:section(L["Reset"])
        B:row(L["Reset this module"], L["Puts every quest tracker setting back to its default."], function(rw)
            local b = CW.Theme.CreateButton(rw, 120, 22, L["Reset"])
            b:SetScript("OnClick", function()
                for k, v in pairs(m.def.defaults) do
                    if type(v) == "table" then m.db[k] = { v[1], v[2], v[3] } else m.db[k] = v end
                end
                m:OnOption()
                if CW.Settings.Refresh then CW.Settings:Refresh() end
            end)
            b:SetPoint("RIGHT", 0, 0)
            return b
        end)
    end,
})
Q.mod = M

--- Font, size and outline chosen on the Text page, on any font string we own.
function Q.SetFont(fs, size)
    local db = M.db
    local path = Theme.FontPath(db.font) or STANDARD_TEXT_FONT
    local flags = db.outline ~= "none" and db.outline or ""
    if not fs:SetFont(path, size, flags) then fs:SetFont(STANDARD_TEXT_FONT, size, flags) end
end

--- HUD resize callback: the dragged scale becomes the module's `key` setting (percent), and the open settings follow.
function Q.OnResize(key)
    return function(scale)
        M.db[key] = math.floor(scale * 100 + 0.5)
        if CW.Settings and CW.Settings.frame and CW.Settings.frame:IsShown() then CW.Settings:Refresh() end
    end
end

local root, bg, anchor
local gameHidden -- { alpha, scale } while the game's tracker is hidden for the own one
local orig = setmetatable({}, { __mode = "k" }) -- fontstring -> { path, size, flags, r, g, b }, frame -> {scale, strata}

local function findRoot()
    for _, n in ipairs(ROOTS) do if _G[n] then return _G[n], n end end
end

local function regionsOf(o, depth, out)
    out = out or {}
    if o.GetRegions then
        for _, r in ipairs({ o:GetRegions() }) do
            if r.GetObjectType and r:GetObjectType() == "FontString" then out[#out + 1] = r end
        end
    end
    if depth > 0 and o.GetChildren then
        for _, c in ipairs({ o:GetChildren() }) do regionsOf(c, depth - 1, out) end
    end
    return out
end

local function isItemButton(f)
    local n = f.GetName and f:GetName()
    return n and (n:find("QuestItem", 1, true) or n:find("WatchFrameItem", 1, true)) and true or false
end

local function itemButtons(o, depth, out)
    out = out or {}
    if o.GetChildren then
        for _, c in ipairs({ o:GetChildren() }) do
            if isItemButton(c) then out[#out + 1] = c else itemButtons(c, depth - 1, out) end
        end
    end
    return out
end

local function styleText(fs, db, on)
    local o = orig[fs]
    if not o then
        local path, size, flags = fs:GetFont()
        local r, g, b = fs:GetTextColor()
        o = { path = path, size = size or 12, flags = flags, r = r, g = g, b = b }
        orig[fs] = o
    end
    if not on then
        if o.path then fs:SetFont(o.path, o.size, o.flags) end
        fs:SetTextColor(o.r, o.g, o.b)
        return
    end
    local title = Q.IsTitle(o.size)
    local path = Theme.FontPath(db.font) or o.path or STANDARD_TEXT_FONT
    local flags = db.outline ~= "none" and db.outline or ""
    local size = title and db.titleSize or db.objSize
    if not fs:SetFont(path, size, flags) then fs:SetFont(STANDARD_TEXT_FONT, size, flags) end
    local txt = fs:GetText()
    local shown = title and txt or Q.FormatProgress(txt, db.progress)
    if shown ~= txt and shown then fs:SetText(shown) end
    if title then
        if db.titleColorOn then fs:SetTextColor(db.titleColor[1], db.titleColor[2], db.titleColor[3]) end
    else
        local c = (db.dimDone and Q.IsDone(txt)) and db.doneColor or db.todoColor
        fs:SetTextColor(c[1], c[2], c[3])
    end
end

local function ensureBg()
    if bg then return bg end
    bg = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    bg:SetFrameStrata("BACKGROUND")
    return bg
end

local function ensureAnchor()
    if anchor then return anchor end
    anchor = HUD.Create("questtracker", { w = 220, h = 120, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -40, y = -220, label = L["Quest tracker"], panel = false })
    return anchor
end

--- Apply (or undo, when the module is off) every setting. Safe to call often: it only sets what the game may have reset.
function M:Restyle(noList)
    local db, on = self.db, self.enabled
    if Q.List and not noList then Q.List.Refresh() end
    root = findRoot()
    if not root then return end
    local o = orig[root]
    if not o then o = { scale = root:GetScale(), strata = root:GetFrameStrata() }; orig[root] = o end

    -- own tracker: the game's one is made invisible (alpha 0 and a tiny scale, never Hide(): that would lose its data)
    if on and db.custom then
        if not gameHidden then
            gameHidden = { alpha = root:GetAlpha(), scale = o.scale }
            if root.HookScript and not o.hooked then
                o.hooked = true
                root:HookScript("OnShow", function(f) if gameHidden then f:SetAlpha(0); f:SetScale(0.001) end end)
            end
        end
        root:SetAlpha(0); root:SetScale(0.001)
        if bg then bg:Hide() end
        return
    elseif gameHidden then
        root:SetAlpha(gameHidden.alpha); root:SetScale(o.scale); gameHidden = nil
    end

    root:SetScale(on and db.scale / 100 or o.scale)
    root:SetFrameStrata((on and db.strata ~= "default") and db.strata or o.strata)
    if on and db.move then
        local a = ensureAnchor()
        root:ClearAllPoints()
        root:SetPoint("TOPRIGHT", a, "TOPRIGHT", 0, 0)
    end
    for _, fs in ipairs(regionsOf(root, 4)) do styleText(fs, db, on) end
    for _, b in ipairs(itemButtons(root, 4)) do
        local ob = orig[b] or { scale = b:GetScale() }
        orig[b] = ob
        b:SetScale(on and ob.scale * db.itemScale / 100 or ob.scale)
    end

    local panel = ensureBg()
    if on and db.bgAlpha > 0 then
        panel:SetParent(root)
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", root, "TOPLEFT", -8, 8)
        panel:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", 8, -8)
        Theme.ApplyBackdrop(panel, "bgRow", db.border and "border" or "bgRow")
        panel:SetAlpha(db.bgAlpha / 100)
        panel:Show()
    else
        panel:Hide()
    end
end

function M:OnOption() self:Restyle(); if Q.Journey then Q.Journey.Sync() end; if Q.Heat then Q.Heat.OnOption() end end
function M:OnEnable() self:Restyle() end
function M:OnDisable() self:Restyle(); if Q.Journey then Q.Journey.Sync(true) end; if Q.Heat then Q.Heat.OnOption() end end

-- The game rewrites its lines on every update: restyle after it, and once in a while as a safety net.
-- One handler per event on a module: extra files (QuestZone, QuestProgress) join through Q.Listen.
local listeners = {}
function Q.Listen(event, fn)
    if not listeners[event] then
        local list = {}
        listeners[event] = list
        M:On(event, function(self, ...) for _, f in ipairs(list) do f(self, ...) end end)
    end
    table.insert(listeners[event], fn)
end
-- Log.Entries() is cached (it built a table per quest on every tick): dropped here first, before any other handler of the event reads it
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "UNIT_QUEST_LOG_CHANGED", "PLAYER_ENTERING_WORLD" }) do
    Q.Listen(ev, function() Q.logCache = nil end)
end
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "PLAYER_ENTERING_WORLD" }) do
    Q.Listen(ev, function(self) self:Restyle() end)
end
M:Every(2, function(self) self:Restyle(true) end)

CW.Modules.RegisterCommand(M, "quests", function(self, arg, _, say)
    if arg == "probe" then Q.Probe(say)
    elseif arg == "sync" then Q.Sync(true); say(L["Quest tracking synchronised."])
    elseif arg == "popup" then Q.Preview()
    elseif arg == "area" then Q.areaDebug = not Q.areaDebug; say(Q.areaDebug and L["Quest area messages: on"] or L["Quest area messages: off"])
    else say(L["/tw quests probe | sync | popup | area  probe prints what this client has, sync applies zone tracking now, popup previews the progress window, area prints each time a quest area is entered or left."]) end
end)

--- What this client offers, to settle the frame names (sent back by the user).
function Q.Probe(say)
    for _, n in ipairs({ "ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame", "QuestLogFrame", "QuestMapFrame" }) do
        say(format("frame %s: %s", n, _G[n] and (_G[n].GetObjectType and _G[n]:GetObjectType() or "yes") or "no"))
    end
    for _, n in ipairs({ "GetNumQuestWatches", "GetQuestIndexForWatch", "GetQuestLogSpecialItemInfo", "QuestWatch_Update", "ObjectiveTracker_Update", "WatchFrame_Update" }) do
        say(format("function %s: %s", n, type(_G[n])))
    end
    say(format("C_QuestLog: %s, C_QuestLog.GetNumQuestWatches: %s", type(C_QuestLog), type(C_QuestLog) == "table" and type(C_QuestLog.GetNumQuestWatches) or "n/a"))
    for _, n in ipairs({ "GetNumQuestLogEntries", "GetQuestLogTitle", "IsQuestWatched", "AddQuestWatch", "RemoveQuestWatch", "GetNumQuestLeaderBoards", "GetQuestLogLeaderBoard" }) do
        say(format("function %s: %s", n, type(_G[n])))
    end
    say(format("C_QuestLog.GetInfo: %s, C_QuestLog.GetQuestObjectives: %s, MAX_WATCHABLE_QUESTS: %s", type(C_QuestLog) == "table" and type(C_QuestLog.GetInfo) or "n/a",
        type(C_QuestLog) == "table" and type(C_QuestLog.GetQuestObjectives) or "n/a", tostring(MAX_WATCHABLE_QUESTS)))
    if Q.AreaProbe then Q.AreaProbe(say) end
    if Q.Journey then Q.Journey.Probe(say) end
    local r, name = findRoot()
    if not r then return say(L["No quest tracker frame found."]) end
    say(format("root: %s", name))
    for _, fs in ipairs(regionsOf(r, 4)) do
        local _, size = fs:GetFont()
        say(format("  text %s size %s: %s", fs.GetName and fs:GetName() or "?", tostring(size), tostring(fs:GetText())))
    end
    for _, b in ipairs(itemButtons(r, 4)) do say("  item button: " .. tostring(b:GetName())) end
end
