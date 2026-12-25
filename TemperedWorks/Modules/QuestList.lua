local ADDON_NAME, CW = ...
local L = CW.L

-- QuestList: the module's own quest tracker. Quests are grouped under their zone in folding sections (an accordion: opening
-- one can fold the others), the current zone first. Everything the game's tracker gives stays: objectives with progress, the
-- quest item button (a real secure button: it works in combat), click to open the quest log, shift-click to link it in an open chat box (else untrack), right-click for a menu.
-- The game's tracker is only made invisible by the module (see Restyle in QuestTracker.lua), never hidden.
local Theme, HUD = CW.Theme, CW.HUD
local Q = CW.QuestTracker
local M, Log = Q.mod, Q.Log
local ipairs, pairs, next, max = ipairs, pairs, next, math.max
local format = string.format

local List = {}
Q.List = List
Q.Providers = {} -- functions returning { title, order, click(button), tip = { title, line... }, rows = { { name, dead, ready, head, sub, bar = { cur, max, done } } } } or nil: sections drawn above the quests (lowest `order` first, default 0, then registration order)

----------------------------------------------------------------------
-- Pure helpers (tested offline)
----------------------------------------------------------------------

--- Zone sections: { { zone, quests = { entries } } }, in quest log order; the current zone first when `zoneFirst`.
--- `here` = { [questID] = true }: quests with a point on the map the player is on are put in the current zone's section.
function Q.GroupByZone(entries, zone, zoneFirst, onlyWatched, here)
    local groups, by = {}, {}
    for _, e in ipairs(entries) do
        local z = e.zone or "?"
        if here and e.id and here[e.id] and zone and zone ~= "" then z = zone end -- a point on this map: filed under the zone you are in
        if e.watched or not onlyWatched then
            if not by[z] then by[z] = { zone = z, quests = {}, ready = {}, untracked = {} }; groups[#groups + 1] = by[z] end
            local q = e.done and by[z].ready or by[z].quests -- finished quests leave the list: only counted as "to turn in"
            q[#q + 1] = e
        elseif z == zone then -- untracked quests are not listed, but those of the zone you are in are offered in a folded grey line
            if not by[z] then by[z] = { zone = z, quests = {}, ready = {}, untracked = {} }; groups[#groups + 1] = by[z] end
            by[z].untracked[#by[z].untracked + 1] = e
        end
    end
    if zoneFirst and by[zone] and groups[1] ~= by[zone] then
        for i, g in ipairs(groups) do if g == by[zone] then table.remove(groups, i); break end end
        table.insert(groups, 1, by[zone])
    end
    return groups
end

--- Pure: the groups kept inside an instance: the one of `zone`, plus every quest whose id is in `ids` (the instance's own
--- quests, which the quest log often files under another header: the zone of the quest giver, another name of the dungeon).
--- Those are moved into the `zone` group, created when missing.
function Q.KeepHere(groups, zone, ids)
    local here
    for _, g in ipairs(groups) do if g.zone == zone then here = g end end
    for _, g in ipairs(groups) do
        if g ~= here and ids then
            for _, list in ipairs({ "quests", "ready" }) do
                for _, e in ipairs(g[list]) do
                    if e.id and ids[e.id] then
                        here = here or { zone = zone, quests = {}, ready = {}, untracked = {} }
                        table.insert(here[list], e)
                    end
                end
            end
        end
    end
    return { here }
end

--- Quests drawn under a zone: the unfinished ones, plus the finished ones when the zone's "to turn in" line was clicked;
--- the pinned (active) quest first.
function Q.Shown(g, showReady, active)
    local out = {}
    for _, e in ipairs(g.quests) do out[#out + 1] = e end
    if showReady then for _, e in ipairs(g.ready) do out[#out + 1] = e end end
    if active then
        for i, e in ipairs(out) do
            if e.key == active then table.remove(out, i); table.insert(out, 1, e); break end
        end
    end
    return out
end

--- "28% XP" of the player's level bar earned by turning in `ready`; nil when the XP is unknown (max level, no API data).
function Q.ReadyXPPercent(ready, xpMax)
    local sum = 0
    for _, e in ipairs(ready) do sum = sum + (e.xp or 0) end
    if sum <= 0 or not xpMax or xpMax <= 0 then return nil end
    return math.floor(sum / xpMax * 100 + 0.5)
end

--- Open a zone section (`open` = { [zone] = true }); with `accordion` the others fold.
function Q.OpenZone(open, zone, accordion)
    if accordion then for k in pairs(open) do open[k] = nil end end
    open[zone] = true
end

--- Click on a section header: close it when open, open it otherwise.
function Q.ToggleZone(open, zone, accordion)
    if open[zone] then open[zone] = nil else Q.OpenZone(open, zone, accordion) end
end

--- Quest name colour from its level against yours (the game's own colours when it has the function).
function Q.DifficultyColor(level, mine)
    if GetQuestDifficultyColor and level then
        local c = GetQuestDifficultyColor(level)
        if c then return c.r, c.g, c.b end
    end
    local d = (level or 0) - (mine or 0)
    if d >= 5 then return 1, 0.1, 0.1 end
    if d >= 3 then return 1, 0.5, 0.25 end
    if d >= -2 then return 1, 0.82, 0 end
    if d >= -8 then return 0.25, 0.75, 0.25 end
    return 0.5, 0.5, 0.5
end

----------------------------------------------------------------------
-- Frame and row pools
----------------------------------------------------------------------
local PAD, INDENT, ITEM = 8, 14, 26
local frame
local pools = { header = {}, title = {}, obj = {}, item = {}, ready = {}, pin = {}, bar = {}, untracked = {}, retake = {}, rowicon = {}, cast = {} }
local used = { header = 0, title = 0, obj = 0, item = 0, ready = 0, pin = 0, bar = 0, untracked = 0, retake = 0, rowicon = 0, cast = 0 }
local revealed = {} -- zone -> true: finished quests shown until the pointer leaves the tracker
local dirty, pendingItems, lastZone

local function build()
    if frame then return frame end
    local f = HUD.Create("questlist", { w = 260, h = 40, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -40, y = -220, label = L["Quest tracker"], panel = false, top = true,
        resize = { min = 0.5, max = 2, onChange = Q.OnResize("scale") } })
    f.bg = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.bg:SetPoint("TOPLEFT", -4, 4); f.bg:SetPoint("BOTTOMRIGHT", 4, -4)
    f.bg:SetFrameLevel(max(f:GetFrameLevel() - 1, 0))
    -- small button above the top-right corner: fold every section at once
    local c = CreateFrame("Button", nil, f, "BackdropTemplate")
    c:SetSize(16, 16)
    c:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 3)
    Theme.ApplyBackdrop(c, "bgRow", "border")
    c.icon = Theme.CreateIcon(c, "minus", 10, "muted")
    c.icon:SetPoint("CENTER")
    c:SetScript("OnEnter", function(self)
        Theme.SetBorderColor(self, "gold"); self.icon:SetVertexColor(Theme.Color("goldBright"))
        GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText(L["Collapse all"]); GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function(self)
        Theme.SetBorderColor(self, "border"); self.icon:SetVertexColor(Theme.Color("muted")); GameTooltip:Hide()
    end)
    c:SetScript("OnClick", function()
        for k in pairs(M.cdb.open) do M.cdb.open[k] = nil end
        List.Refresh()
    end)
    f.collapse = c
    frame = f
    return f
end

local function colorText(fs, r, g, b) fs:SetTextColor(r, g, b) end

local function acquire(kind, make)
    used[kind] = used[kind] + 1
    local p = pools[kind]
    if not p[used[kind]] then p[used[kind]] = make(used[kind]) end
    local o = p[used[kind]]
    if o.SetAlpha then o:SetAlpha(1) end -- a reused row may have been left mid-reveal
    o:Show()
    return o
end

local function makeHeader()
    local b = CreateFrame("Button", nil, frame)
    b.sign = Theme.CreateFontString(b, 12, "goldBright")
    b.sign:SetPoint("LEFT", 0, 0)
    b.text = Theme.CreateFontString(b, 12, "goldBright")
    b.text:SetPoint("LEFT", 14, 0)
    b.count = Theme.CreateFontString(b, 11, "muted")
    b.count:SetPoint("RIGHT", 0, 0)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnEnter", function(self)
        if not (self.tip and GameTooltip) then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(self.tip[1])
        for i = 2, #self.tip do GameTooltip:AddLine(self.tip[i], 0.8, 0.8, 0.8, true) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self, button)
        if not self.zone then -- a provider's section is always open; it may answer clicks (`click` of its table)
            if self.click then self.click(button) end
            return
        end
        Q.ToggleZone(M.cdb.open, self.zone, M.db.accordion)
        List.Refresh()
    end)
    return b
end

local function openLog(e)
    if QuestLog_OpenToQuest then QuestLog_OpenToQuest(e.idx)
    elseif e.id and QuestMapFrame_OpenToQuestDetails then QuestMapFrame_OpenToQuestDetails(e.id)
    elseif ShowUIPanel and QuestLogFrame then
        ShowUIPanel(QuestLogFrame)
        if QuestLog_SetSelection then QuestLog_SetSelection(e.idx) end
    end
end

----------------------------------------------------------------------
-- Right-click menu: every action on a quest, with an icon each
----------------------------------------------------------------------
local menu
local ROW_H = 22

local function confirmAbandon(e)
    StaticPopupDialogs["TEMPEREDWORKS_ABANDON_QUEST"] = StaticPopupDialogs["TEMPEREDWORKS_ABANDON_QUEST"] or {
        text = L["Abandon \"%s\"?"], button1 = YES, button2 = NO, timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function(_, entry) Log.Abandon(entry); dirty = true end,
    }
    StaticPopup_Show("TEMPEREDWORKS_ABANDON_QUEST", e.title, nil, e)
end

local function guideSay(why)
    local tag = "|cffffb000TemperedWorks|r "
    print(tag .. (why == "place" and L["No known place for this quest."] or L["Shortest Path finds no route to this quest (instance or unreachable place)."]))
end

--- Failed quest: confirm, abandon it, and guide to the giver to take it again.
function List.Retake(e)
    StaticPopupDialogs["TEMPEREDWORKS_RETAKE_QUEST"] = StaticPopupDialogs["TEMPEREDWORKS_RETAKE_QUEST"] or {
        text = L["Abandon \"%s\" and take it again from its giver?"], button1 = YES, button2 = NO, timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function(_, entry)
            for _, f in ipairs(Log.Entries()) do if f.key == entry.key then entry = f; break end end -- the log may have shifted since the click
            Log.Retake(entry, guideSay); dirty = true
        end,
    }
    StaticPopup_Show("TEMPEREDWORKS_RETAKE_QUEST", e.title, nil, e)
end

local function buildMenu()
    local m = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    m:SetFrameStrata("FULLSCREEN_DIALOG")
    m:EnableMouse(true)
    Theme.ApplyBackdrop(m, "bg", "border")
    m.catcher = CreateFrame("Button", nil, m) -- invisible full-screen layer: a click anywhere else closes the menu
    m.catcher:SetFrameStrata("FULLSCREEN")
    m.catcher:SetAllPoints(UIParent)
    m.catcher:RegisterForClicks("AnyUp")
    m.catcher:SetScript("OnClick", function() m:Hide() end)
    m.rows = {}
    m:Hide()
    return m
end

local function menuRow(i)
    local r = menu.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, menu)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 3, -3 - (i - 1) * ROW_H)
    r:SetPoint("TOPRIGHT", -3, -3 - (i - 1) * ROW_H)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(Theme.Color("bgRowHover"))
    r.hl:Hide()
    r.icon = Theme.CreateIcon(r, "list", 14, "gold")
    r.icon:SetPoint("LEFT", 4, 0)
    r.text = Theme.CreateFontString(r, 12, "text")
    r.text:SetPoint("LEFT", 24, 0)
    r:SetScript("OnEnter", function(self) self.hl:Show() end)
    r:SetScript("OnLeave", function(self) self.hl:Hide() end)
    r:SetScript("OnClick", function(self) menu:Hide(); if self.fn then self.fn() end end)
    menu.rows[i] = r
    return r
end

--- Open the menu of quest `e` under the cursor.
function List.Menu(owner, e)
    menu = menu or buildMenu()
    local actions = {
        { "list", L["Open in quest log"], function() openLog(e) end },
        e.watched and { "cross", L["Stop tracking"], function() Log.Unwatch(e); Log.Dismiss(e); dirty = true end }
            or { "pin", L["Track"], function() Log.Watch(e); Log.Undismiss(e); dirty = true end },
        { "chat", L["Link in chat"], function()
            if not Log.LinkToChat(e) and ChatFrame_OpenChat and Log.Link(e) then ChatFrame_OpenChat(Log.Link(e)) end
        end },
    }
    if CW.Travel and CW.Travel.Available() then
        table.insert(actions, 2, { "pin", L["Waypoint (Shortest Path)"], function()
            local tag = "|cffffb000TemperedWorks|r "
            Log.Guide(e, function(ok, why, secs)
                if ok then print(tag .. string.format(L["Route to \"%s\": ~%s."], e.title, CW.Travel.Format(secs)))
                elseif why == "place" then print(tag .. L["No known place for this quest."])
                else print(tag .. L["Shortest Path finds no route to this quest (instance or unreachable place)."]) end
            end)
        end })
    end
    if e.failed then table.insert(actions, 1, { "pin", L["Retake the quest"], function() List.Retake(e) end }) end
    local grouped = IsInGroup and IsInGroup()
    actions[#actions + 1] = { "micro_social", L["Share with party"], function()
        if grouped then Log.Share(e) else print("|cffffb000TemperedWorks|r " .. L["You are not in a group."]) end
    end, grouped and "text" or "muted" }
    actions[#actions + 1] = { "trash", L["Abandon quest"], function() confirmAbandon(e) end, "remaining" }
    local widest = 0
    for i, a in ipairs(actions) do
        local r = menuRow(i)
        r.fn = a[3]
        r.icon:SetTexture(Theme.IconPath(a[1]))
        r.icon:SetVertexColor(Theme.Color(a[4] == "muted" and "muted" or a[4] == "remaining" and "remaining" or "gold"))
        r.text:SetText(a[2])
        r.text:SetTextColor(Theme.Color(a[4] or "text"))
        r:Show()
        widest = max(widest, r.text:GetStringWidth() or 0)
    end
    for i = #actions + 1, #menu.rows do menu.rows[i]:Hide() end
    menu:SetSize(widest + 36, #actions * ROW_H + 6)
    local x, y = GetCursorPosition()
    local sc = UIParent:GetEffectiveScale()
    menu:SetScale(1)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / sc, y / sc)
    menu:Show()
end

local function makeTitle()
    local b = CreateFrame("Button", nil, frame)
    b.text = Theme.CreateFontString(b, 13, "text")
    b.text:SetPoint("TOPLEFT", 0, 0)
    b.text:SetJustifyH("LEFT")
    b.text:SetWordWrap(false)
    b.dungeon = Theme.CreateIcon(b, "portal", 12, "goldBright")
    b.dungeon:Hide()
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function(self, button)
        local e = self.entry
        if button == "RightButton" then List.Menu(self, e)
        elseif IsShiftKeyDown and IsShiftKeyDown() then
            if not Log.LinkToChat(e) then -- an open chat box takes the link, otherwise shift-click untracks (or tracks)
                if e.watched then Log.Unwatch(e); Log.Dismiss(e) else Log.Watch(e); Log.Undismiss(e) end
                dirty = true
            end
        else
            openLog(e)
        end
    end)
    return b
end

local function makeReady()
    local b = CreateFrame("Button", nil, frame)
    b.text = Theme.CreateFontString(b, 12, "muted")
    b.text:SetPoint("LEFT", 0, 0)
    b.text:SetJustifyH("LEFT")
    b:SetScript("OnClick", function(self)
        revealed[self.zone] = not revealed[self.zone] or nil
        dirty = true
    end)
    return b
end

local function makeUntracked()
    local b = CreateFrame("Button", nil, frame)
    b.text = Theme.CreateFontString(b, 12, "muted")
    b.text:SetPoint("LEFT", 0, 0)
    b.text:SetJustifyH("LEFT")
    b:SetScript("OnClick", function(self)
        local o = M.cdb.untrackedOpen
        o[self.zone] = not o[self.zone] or nil
        dirty = true
    end)
    return b
end

local function makeRetake()
    local b = CreateFrame("Button", nil, frame)
    b.text = Theme.CreateFontString(b, 12, "remaining")
    b.text:SetPoint("LEFT", 0, 0)
    b.text:SetJustifyH("LEFT")
    b:SetScript("OnClick", function(self) if self.entry then List.Retake(self.entry) end end)
    return b
end

local function makePin()
    local b = CreateFrame("Button", nil, frame)
    b:SetSize(12, 12)
    b.icon = b:CreateTexture(nil, "ARTWORK") -- a plain dot, like the nav entries': dark = inactive, accent = active quest
    b.icon:SetColorTexture(1, 1, 1)
    b.icon:SetSize(6, 6)
    b.icon:SetPoint("CENTER")
    b:SetScript("OnClick", function(self)
        local k = self.entry.key
        M.cdb.active = M.cdb.active ~= k and k or nil
        local st = _G.C_SuperTrack
        if st and st.SetSuperTrackedQuestID and self.entry.id then st.SetSuperTrackedQuestID(M.cdb.active and self.entry.id or 0) end
        dirty = true
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText(L["Active quest"]); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function makeObj()
    local fs = Theme.CreateFontString(frame, 12, "text")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    return fs
end

----------------------------------------------------------------------
-- Animated progress bars, as in the info messages: the bar eases to its value, a halo and sparks ride its tip while it moves
-- (and in a burst when the objective is done), and the fill turns from gold to green. Used by the list and the progress window.
----------------------------------------------------------------------
local Anim = {}
Q.Anim = Anim
local animBars, driver = {}, nil
local DONE_FADE, SPARKS = 0.6, 5

local function ease(t) if t >= 1 then return 1 elseif t <= 0 then return 0 end local u = 1 - t return 1 - u * u * u end
-- one spark of the bar tip at time t: dx, dy, alpha, size
local function spark(t, i)
    local phase = (t * 1.5 + i / SPARKS) % 1
    local a = (i / SPARKS) * 2 * math.pi + i
    local fade = phase < 0.2 and phase / 0.2 or (1 - phase) / 0.8
    return math.cos(a) * phase * 11, math.sin(a) * phase * 11, 0.9 * fade, 3 + 6 * (1 - phase)
end

-- Lines that appear cleanly: opacity 0 -> 100 while sliding down a few pixels, each line a little after the one above.
local Reveal = { list = {}, fixed = {}, DUR = 0.3, STAGGER = 0.12, OFFSET = 10 }
Q.Reveal = Reveal
local revealT0 = {} -- list line key -> time it first appeared (forgotten once the line is gone, so it reveals again later)

--- Pure: progress 0..1 of a line that began at `t0` and waits `delay` seconds.
function Reveal.Progress(now, t0, delay) return ease((now - t0 - (delay or 0)) / Reveal.DUR) end

-- rec = { t0, delay, els = { { obj, pts = { { point, relTo, relPoint, x, y } } } } }: `pts` is the line's anchor (none = fade only)
local function applyReveal(rec, now)
    local e = Reveal.Progress(now, rec.t0, rec.delay)
    for _, el in ipairs(rec.els) do
        el.obj:SetAlpha(e)
        if el.pts then
            local off = (1 - e) * Reveal.OFFSET
            el.obj:ClearAllPoints()
            for _, p in ipairs(el.pts) do el.obj:SetPoint(p[1], p[2], p[3], p[4], p[5] + off) end
        end
    end
    return e >= 1
end

local startDriver
--- Start a reveal (applied at once, so the first frame is already hidden); `set` is Reveal.list or Reveal.fixed.
function Reveal.Add(set, rec)
    startDriver()
    if not applyReveal(rec, GetTime()) then set[#set + 1] = rec end
end

function startDriver()
    if driver then return end
    driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", CW.Modules.Wrap("Quest progress bars", function(_, dt)
        local now = GetTime()
        for _, a in ipairs(animBars) do
            if a.target and a.bar:IsVisible() then Anim.Step(a, now, dt or 0.016) end
        end
        for _, set in ipairs({ Reveal.list, Reveal.fixed }) do
            for i = #set, 1, -1 do
                if applyReveal(set[i], now) then table.remove(set, i) end
            end
        end
    end))
end

--- A bar with its count text, tip halo and sparks, all drawn in `parent`. Anchor `a.bar` and `a.count` yourself.
function Anim.New(parent, size)
    local a = {}
    a.bar = Theme.CreateProgressBar(parent, 8, "gold")
    a.count = Theme.CreateFontString(parent, size or 11, "muted")
    a.tip = parent:CreateTexture(nil, "OVERLAY")
    a.tip:SetTexture(Theme.Art.glow); a.tip:SetBlendMode("ADD"); a.tip:SetSize(26, 26); a.tip:SetAlpha(0)
    a.sparks = {}
    for i = 1, SPARKS do
        local sp = Theme.CreateIcon(parent, "star", 8, "goldBright")
        sp:SetBlendMode("ADD"); sp:SetAlpha(0)
        a.sparks[i] = sp
    end
    animBars[#animBars + 1] = a
    startDriver()
    return a
end

--- Stop drawing the effects of a bar that is no longer used.
function Anim.Hide(a)
    a.key, a.target = nil, nil
    a.tip:SetAlpha(0)
    for _, sp in ipairs(a.sparks) do sp:SetAlpha(0) end
end

local seen = {} -- objective key -> last count seen, so only a real rise animates (not the first sight, not a window reopening)

--- Record a count without animating it: called for every tracked objective on each log update.
function Anim.Remember(key, cur) seen[key] = cur end

--- Give a bar its objective: `key` tells one objective from another. The bar animates only when the count went up since it was
--- last seen (it fills from the old value, the sparks pulse); otherwise it shows its value at once. `delay` waits before the
--- fill starts (a window still fading in); `sparks` turns the effects on.
function Anim.Set(a, key, cur, max, done, delay, sparks)
    local now = GetTime()
    local prev = seen[key]
    local target = max > 0 and math.min(1, cur / max) or 0
    if prev and cur > prev and max > 0 then
        if a.key ~= key or a.disp >= target - 0.002 then a.disp = math.min(1, prev / max) end -- already easing: carry on from there
        a.pulse, a.doneAt, a.start = now, nil, now + (delay or 0)
    elseif a.key ~= key or cur < (a.cur or 0) then
        a.disp, a.start, a.pulse = target, nil, nil
        a.doneAt = done and now - 5 or nil -- already finished: green at once, no burst
    end
    a.key, a.cur, a.max, a.done, a.sparksOn = key, cur, max, done and true or false, sparks ~= false
    seen[key] = cur
    a.target = target
    a.count:SetText(string.format("%d/%d", cur, max))
    Anim.Step(a, now, 0)
end

--- One animation step (`dt` seconds): ease to the value, turn green once done, sparks and halo at the tip.
function Anim.Step(a, now, dt)
    local waiting = a.start and now < a.start
    local moving = not waiting and math.abs(a.target - a.disp) > 0.002
    if not waiting then a.disp = moving and a.disp + (a.target - a.disp) * math.min(1, dt * 6) or a.target end
    if not waiting and not moving and a.done and not a.doneAt then a.doneAt = now end
    local k = a.doneAt and ease((now - a.doneAt) / DONE_FADE) or 0
    local g1, g2, g3 = Theme.Color("gold")
    local d1, d2, d3 = Theme.Color("done")
    local fr, fg, fb = g1 + (d1 - g1) * k, g2 + (d2 - g2) * k, g3 + (d3 - g3) * k
    a.bar:SetProgress(a.disp, 1)
    a.bar.fill:SetVertexColor(fr, fg, fb)
    local burst = a.doneAt and now - a.doneAt < 0.9
    local live = a.sparksOn and (moving or burst or (a.pulse and now - a.pulse < 0.9))
    local inner = (a.bar:GetWidth() or 0) - 4
    for i, sp in ipairs(a.sparks) do
        if live then
            local dx, dy, al, sz = spark(now, i)
            sp:ClearAllPoints()
            sp:SetPoint("CENTER", a.bar, "LEFT", 2 + inner * a.disp + dx, dy)
            sp:SetSize(sz, sz); sp:SetVertexColor(fr + (1 - fr) * 0.4, fg + (1 - fg) * 0.4, fb + (1 - fb) * 0.4)
            sp:SetAlpha(al * (burst and 1 or 0.7))
        else
            sp:SetAlpha(0)
        end
    end
    if live then
        a.tip:ClearAllPoints(); a.tip:SetPoint("CENTER", a.bar, "LEFT", 2 + inner * a.disp, 0)
        a.tip:SetVertexColor(fr, fg, fb); a.tip:SetAlpha(burst and 0.9 or 0.55)
    else
        a.tip:SetAlpha(0)
    end
end

local function makeBar()
    local b = CreateFrame("Frame", nil, frame)
    b:SetHeight(8)
    b.a = Anim.New(b, 11)
    b.a.bar:SetPoint("TOPLEFT"); b.a.bar:SetPoint("TOPRIGHT", b, "TOPRIGHT", -44, 0)
    b.a.count:SetPoint("LEFT", b.a.bar, "RIGHT", 6, 0)
    return b
end

local function makeRowIcon() return frame:CreateTexture(nil, "OVERLAY") end

--- A provider row's action button: uses an item or casts a spell by name (secure: set and shown out of combat only).
local function makeCast(n)
    local b = CreateFrame("Button", "TemperedWorksQuestCast" .. n, frame, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.ring = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.ring:SetPoint("TOPLEFT", -2, 2); b.ring:SetPoint("BOTTOMRIGHT", 2, -2)
    Theme.ApplyBackdrop(b.ring, "bg", "goldBright")
    b.ring:SetBackdropColor(0, 0, 0, 0)
    b:SetScript("OnEnter", function(self)
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText(self.tip); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function makeItem(n)
    local b = CreateFrame("Button", "TemperedWorksQuestItem" .. n, frame, "SecureActionButtonTemplate")
    b.ring = CreateFrame("Frame", nil, b, "BackdropTemplate") -- gold frame while you are in the quest's area (a plain child: shown in combat too)
    b.ring:SetPoint("TOPLEFT", -2, 2); b.ring:SetPoint("BOTTOMRIGHT", 2, -2)
    Theme.ApplyBackdrop(b.ring, "bg", "goldBright")
    b.ring:SetBackdropColor(0, 0, 0, 0)
    b.ring:Hide()
    b:SetAttribute("type", "item")
    b:RegisterForClicks("AnyUp", "AnyDown")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.count = Theme.CreateFontString(b, 10, "text")
    b.count:SetPoint("BOTTOMRIGHT", -1, 1)
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints()
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        if GameTooltip.SetQuestLogSpecialItem then GameTooltip:SetQuestLogSpecialItem(self.idx) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

--- Item button look from the quest's area: dimmed or hidden outside it, a gold ring inside. Only alpha and a child frame change, which
--- the game allows in combat. An unknown area (no data) never dims anything.
local function paintItem(b)
    local db = M.db
    local inside = b.key and Q.Area and Q.Area.State(b.key)
    local a = 1
    if inside == false then a = db.itemArea == "hide" and 0 or db.itemArea == "dim" and 0.35 or 1 end
    b:SetAlpha(a)
    b.ring:SetShown(inside == true and db.itemGlow and true or false)
    if not (InCombatLockdown and InCombatLockdown()) then b:EnableMouse(a > 0) end
end

--- Repaint the item buttons of the list (called by the area detection when something may have changed).
function List.UpdateItems()
    for i = 1, used.item do paintItem(pools.item[i]) end
end
List.pools = pools

--- { name, icon, charges } of the quest's usable item, or nil.
local function itemOf(e)
    if not GetQuestLogSpecialItemInfo then return nil end
    local link, icon, charges = GetQuestLogSpecialItemInfo(e.idx)
    local name = type(link) == "string" and link:match("%[(.-)%]")
    if not name then return nil end
    return name, icon, charges
end

----------------------------------------------------------------------
-- Layout
----------------------------------------------------------------------
local function reset()
    for _, kind in ipairs({ "header", "title", "obj", "ready", "pin", "bar", "untracked", "retake", "rowicon" }) do used[kind] = 0 end
    used.item = 0; used.cast = 0
end

local function hideUnused()
    for _, kind in ipairs({ "header", "title", "obj", "ready", "pin", "bar", "untracked", "retake", "rowicon" }) do
        for i = used[kind] + 1, #pools[kind] do pools[kind][i]:Hide() end
    end
    -- secure buttons cannot be shown or hidden in combat: the pass is repeated when it ends
    if InCombatLockdown and InCombatLockdown() then pendingItems = true; return end
    for i = used.item + 1, #pools.item do pools.item[i]:Hide() end
    for i = used.cast + 1, #pools.cast do pools.cast[i]:Hide() end
end

--- Ask for a redraw at the next tick (a provider's data changed).
function List.Dirty() dirty = true end

function List.Refresh()
    local db = M.db
    if not (M.enabled and db and db.custom) then
        if frame and not (InCombatLockdown and InCombatLockdown()) then frame:Hide() end
        return
    end
    dirty = false
    local f = build()
    local combat = InCombatLockdown and InCombatLockdown()
    -- The item buttons are secure and anchored to this frame, so the game treats the frame as protected too: scale, strata, size,
    -- position and Show/Hide of it wait for the end of combat (the rows inside still update).
    if not combat then
        HUD.SetScale(f, db.scale / 100)
        if db.strata ~= "default" then f:SetFrameStrata(db.strata) end
    end
    local zone = GetRealZoneText and GetRealZoneText() or ""
    if zone ~= lastZone then
        lastZone = zone
        if db.autoOpen and zone ~= "" then Q.OpenZone(M.cdb.open, zone, db.accordion) end
    end

    local groups = Q.GroupByZone(Log.Entries(), zone, db.zonePriority, not db.showAll, db.useMap and Log.OnMap() or nil)
    if Q.OnlyHere and Q.OnlyHere() then -- boss list on: only the quests of the instance stay
        groups = Q.KeepHere(groups, zone, Q.HereIds and Q.HereIds())
    end
    local w = max(db.listWidth or 260, 150) -- never narrower than the settings allow
    local ts, os = db.titleSize, db.objSize
    local mine = UnitLevel and UnitLevel("player") or 0
    local y = -PAD
    reset()
    pendingItems = false

    local secs = {}
    for i, provide in ipairs(Q.Providers) do
        local s = provide()
        if s then s.idx = i; secs[#secs + 1] = s end
    end
    table.sort(secs, function(a, b)
        local oa, ob = a.order or 0, b.order or 0
        if oa ~= ob then return oa < ob end
        return a.idx < b.idx
    end)
    local nsec = #secs
    Reveal.list = {}
    local newT0, now = {}, GetTime()
    --- Reveal one line of a section: `idx` 0 = the title, then the rows one after the other.
    local function reveal(key, idx, els)
        local t0 = revealT0[key] or now
        newT0[key] = t0
        if now < t0 + idx * Reveal.STAGGER + Reveal.DUR then Reveal.Add(Reveal.list, { t0 = t0, delay = idx * Reveal.STAGGER, els = els }) end
    end
    for _, sec in ipairs(secs) do -- sections above the quests (instance bosses, progress bars)
    do
        local hy = y
        local h = acquire("header", makeHeader)
        h.zone = false
        h.click, h.tip = sec.click, sec.tip
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, y)
        h:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, y)
        h:SetHeight(ts + 6)
        Q.SetFont(h.sign, ts); Q.SetFont(h.text, ts); Q.SetFont(h.count, os)
        h.sign:SetText(""); h.count:SetText(sec.count or "")
        colorText(h.count, Theme.Color(sec.count and "goldBright" or "muted"))
        h.text:SetText(sec.title)
        if not (h.text:SetFont(Theme.TitleFont(), ts + 2, "")) then Q.SetFont(h.text, ts) end -- the game's serif title font
        y = y - (ts + 8)
        reveal(sec.title .. "|", 0, { { obj = h, pts = { { "TOPLEFT", f, "TOPLEFT", PAD, hy }, { "TOPRIGHT", f, "TOPRIGHT", -PAD, hy } } } })
        for ri, row in ipairs(sec.rows) do
            local fs = acquire("obj", makeObj)
            fs:ClearAllPoints()
            local ind = row.sub and INDENT * 2 or INDENT
            local ry = y
            local isz = os + 4 -- a row's own icon (row.icon: a Theme icon name) leads the text
            local lead = row.icon and (isz + 4) or 0
            local trail = (row.cast and not combat) and (os + 12) or 0 -- an action button (row.cast) closes the row, out of combat
            local els = { { obj = fs, pts = { { "TOPLEFT", f, "TOPLEFT", PAD + ind + lead, ry } } } }
            fs:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + ind + lead, y)
            fs:SetWidth(w - 2 * PAD - ind - lead - trail)
            Q.SetFont(fs, row.head and ts - 1 or os)
            fs:SetText(row.name)
            local c = row.color or row.head and { Theme.Color("gold") } or row.ready and { Theme.Color("green") } or row.dead and db.doneColor or db.todoColor
            colorText(fs, c[1], c[2], c[3])
            local rh = (fs:GetStringHeight() or os) + 2
            if row.icon then
                local ic = acquire("rowicon", makeRowIcon)
                ic:ClearAllPoints()
                ic:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + ind, y - 1)
                ic:SetSize(isz, isz)
                ic:SetTexture(Theme.IconPath(row.icon))
                local ic3 = row.iconColor or { Theme.Color("muted") }
                ic:SetVertexColor(ic3[1], ic3[2], ic3[3])
                els[#els + 1] = { obj = ic, pts = { { "TOPLEFT", f, "TOPLEFT", PAD + ind, y - 1 } } }
            end
            if row.cast then
                if combat then pendingItems = true
                else
                    local cb = acquire("cast", makeCast)
                    cb:SetAttribute("type", row.cast.type)
                    cb:SetAttribute("spell", row.cast.type == "spell" and row.cast.value or nil)
                    cb:SetAttribute("item", row.cast.type == "item" and row.cast.value or nil)
                    cb:SetSize(os + 8, os + 8)
                    cb:ClearAllPoints()
                    cb:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, y)
                    cb.icon:SetTexture(row.cast.icon)
                    cb.tip = row.cast.tip
                    rh = max(rh, os + 10)
                end
            end
            y = y - rh
            if row.bar then
                local bb = acquire("bar", makeBar)
                bb:ClearAllPoints()
                bb:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + ind, y - 1)
                bb:SetWidth(w - 2 * PAD - ind)
                Q.SetFont(bb.a.count, os)
                Anim.Set(bb.a, sec.title .. "|" .. (row.key or row.name), row.bar.cur, row.bar.max, row.bar.done, 0, db.popupSparks)
                els[#els + 1] = { obj = bb, pts = { { "TOPLEFT", f, "TOPLEFT", PAD + ind, y - 1 } } }
                y = y - 12
            end
            reveal(sec.title .. "|" .. (row.key or row.name), ri, els)
        end
        y = y - 4
    end
    end
    revealT0 = newT0
    for _, g in ipairs(groups) do
        local open = M.cdb.open[g.zone] or HUD.editing -- edit mode shows the full size: place the list for its largest extent
        local h = acquire("header", makeHeader)
        h.zone = g.zone
        h.click, h.tip = nil, nil
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, y)
        h:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, y)
        h:SetHeight(ts + 6)
        Q.SetFont(h.sign, ts); Q.SetFont(h.text, ts); Q.SetFont(h.count, os)
        h.sign:SetText(open and "-" or "+")
        h.text:SetText(g.zone)
        h.count:SetText("(" .. (#g.quests + #g.ready) .. ")")
        colorText(h.count, Theme.Color("muted"))
        y = y - (ts + 8)
        if open then
            if #g.ready > 0 then
                local pct = Q.ReadyXPPercent(g.ready, UnitXPMax and UnitXPMax("player"))
                local rb = acquire("ready", makeReady)
                local fs = rb.text
                rb.zone = g.zone
                rb:ClearAllPoints()
                rb:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT, y)
                fs:SetWidth(w - 2 * PAD - INDENT)
                Q.SetFont(fs, os)
                fs:SetText((revealed[g.zone] and "- " or "+ ") .. string.format(#g.ready == 1 and L["%d quest to turn in"] or L["%d quests to turn in"], #g.ready) .. (pct and (" " .. string.format(L["(%d%% XP)"], pct)) or ""))
                colorText(fs, db.doneColor[1], db.doneColor[2], db.doneColor[3])
                local fh = (fs:GetStringHeight() or os) + 4
                rb:SetSize(w - 2 * PAD - INDENT, fh)
                y = y - fh
            end
            local untracked = g.untracked or {}
            if #untracked > 0 then -- the zone's quests you chose not to track: one folded grey line, opened on click
                M.cdb.untrackedOpen = M.cdb.untrackedOpen or {}
                local uopen = M.cdb.untrackedOpen[g.zone]
                local ub = acquire("untracked", makeUntracked)
                ub.zone = g.zone
                ub:ClearAllPoints()
                ub:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT, y)
                ub.text:SetWidth(w - 2 * PAD - INDENT)
                Q.SetFont(ub.text, os)
                ub.text:SetText((uopen and "- " or "+ ") .. string.format(#untracked == 1 and L["%d quest not tracked"] or L["%d quests not tracked"], #untracked))
                colorText(ub.text, Theme.Color("muted"))
                local uh = (ub.text:GetStringHeight() or os) + 4
                ub:SetSize(w - 2 * PAD - INDENT, uh)
                y = y - uh
                if uopen then
                    for _, e in ipairs(untracked) do
                        local t = acquire("title", makeTitle)
                        t.entry = e
                        t:ClearAllPoints()
                        t:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT * 2, y)
                        t:SetSize(w - 2 * PAD - INDENT * 2, os + 4)
                        Q.SetFont(t.text, os)
                        t.text:SetWidth(w - 2 * PAD - INDENT * 2)
                        t.dungeon:Hide()
                        t.text:ClearAllPoints(); t.text:SetPoint("TOPLEFT", 0, 0)
                        t.text:SetText((db.showLevel and e.level and ("[" .. e.level .. (e.elite and "+" or "") .. "] ") or "") .. e.title)
                        colorText(t.text, Theme.Color("muted"))
                        y = y - (os + 4)
                    end
                end
            end
            for _, e in ipairs(Q.Shown(g, revealed[g.zone], M.cdb.active)) do
                local objs = Log.Objectives(e)
                local item, icon, charges = itemOf(e)
                local textW = w - 2 * PAD - INDENT - (item and (ITEM * db.itemScale / 100 + 4) or 0)
                local t = acquire("title", makeTitle)
                t.entry = e
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT, y)
                t:SetSize(textW, ts + 4)
                Q.SetFont(t.text, ts)
                t.text:SetWidth(textW)
                -- level tag: "[24+]" for an elite quest; a dungeon icon leads the title of a dungeon quest
                local lvl = db.showLevel and e.level and ("[" .. e.level .. (e.elite and "+" or "") .. "] ") or ""
                t.dungeon:ClearAllPoints()
                t.text:ClearAllPoints()
                if e.dungeon then
                    t.dungeon:SetSize(ts, ts)
                    t.dungeon:SetPoint("TOPLEFT", 0, -1)
                    t.dungeon:Show()
                    t.text:SetPoint("TOPLEFT", ts + 3, 0)
                    t.text:SetWidth(textW - ts - 3)
                else
                    t.dungeon:Hide()
                    t.text:SetPoint("TOPLEFT", 0, 0)
                end
                t.text:SetText(lvl .. e.title .. (e.failed and (" " .. L["(Failed)"]) or ""))
                if e.failed then colorText(t.text, Theme.Color("remaining")) -- a failed quest: red, whatever the difficulty colour
                elseif db.titleColorOn then colorText(t.text, db.titleColor[1], db.titleColor[2], db.titleColor[3])
                else colorText(t.text, Q.DifficultyColor(e.level, mine)) end
                local pin = acquire("pin", makePin)
                pin.entry = e
                pin:ClearAllPoints()
                pin:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + 1, y - 2)
                pin.icon:SetVertexColor(Theme.Color(M.cdb.active == e.key and "goldBright" or "muted"))
                local top = y
                y = y - (ts + 4)
                for _, o in ipairs(objs) do
                    local fs = acquire("obj", makeObj)
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT * 2, y)
                    fs:SetWidth(textW - INDENT)
                    Q.SetFont(fs, os)
                    fs:SetText(Q.FormatProgress(o.text, db.progress))
                    local c = (db.dimDone and (o.done or Q.IsDone(o.text))) and db.doneColor or db.todoColor
                    colorText(fs, c[1], c[2], c[3])
                    y = y - ((fs:GetStringHeight() or os) + 2)
                end
                if e.failed then -- how to take it up again: abandon it, then go to its giver
                    local g = Log.Giver(e)
                    local rb = acquire("retake", makeRetake)
                    rb.entry = e
                    rb:ClearAllPoints()
                    rb:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + INDENT * 2, y)
                    rb.text:SetWidth(textW - INDENT)
                    Q.SetFont(rb.text, os)
                    rb.text:SetText(g and g.npc and string.format(L["Failed: retake from %s (%s)"], g.npc, g.zone or "?") or L["Failed: abandon it and take it again"])
                    colorText(rb.text, Theme.Color("remaining"))
                    local rh = (rb.text:GetStringHeight() or os) + 2
                    rb:SetSize(textW - INDENT, rh)
                    y = y - rh
                end
                if item then
                    if combat then pendingItems = true
                    else
                        local b = acquire("item", makeItem)
                        b.idx, b.key = e.idx, e.key
                        b:SetAttribute("item", item)
                        b:SetSize(ITEM * db.itemScale / 100, ITEM * db.itemScale / 100)
                        b:ClearAllPoints()
                        b:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, top)
                        b.icon:SetTexture(icon)
                        paintItem(b)
                        b.count:SetText(charges and charges > 1 and charges or "")
                        if GetQuestLogSpecialItemCooldown and CooldownFrame_Set then
                            local s, d, en = GetQuestLogSpecialItemCooldown(e.idx)
                            if s then CooldownFrame_Set(b.cd, s, d, en) end
                        end
                    end
                end
                y = y - 2
            end
        end
    end
    hideUnused()

    if combat then pendingItems = true else
        -- the top-left corner stays put whatever the saved anchor is: the list grows downward, never around its centre
        local l, t = f:GetLeft(), f:GetTop()
        f:SetSize(w, max(-y + PAD, 40))
        if l and t then f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t); HUD.SavePosition(f) end
        HUD.Clamp(f) -- a wider list or a bigger scale must not run off the screen edge
    end
    if db.bgAlpha > 0 then
        Theme.ApplyBackdrop(f.bg, "bgRow", db.border and "border" or "bgRow")
        f.bg:SetAlpha(db.bgAlpha / 100)
        f.bg:Show()
    else
        f.bg:Hide()
    end
    if not combat then f:SetShown(#groups > 0 or nsec > 0 or HUD.editing) end
    f.collapse:SetShown(next(M.cdb.open) ~= nil and not HUD.editing)
end

----------------------------------------------------------------------
-- Triggers: a change marks the list dirty; a light ticker redraws it (events come in bursts)
----------------------------------------------------------------------
for _, ev in ipairs({ "QUEST_LOG_UPDATE", "QUEST_WATCH_LIST_CHANGED", "QUEST_ACCEPTED", "UNIT_QUEST_LOG_CHANGED", "ZONE_CHANGED_NEW_AREA",
    "ZONE_CHANGED", "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "BAG_UPDATE_COOLDOWN", "PLAYER_REGEN_ENABLED" }) do
    Q.Listen(ev, function() dirty = true end)
end
local function f_over() return frame and frame.IsMouseOver and not frame:IsMouseOver() end
local wasEditing
M:Every(0.25, function()
    if wasEditing ~= HUD.editing then wasEditing = HUD.editing; dirty = true end
    if next(revealed) and f_over() then revealed = {}; dirty = true end -- pointer left the tracker: finished quests hide again
    if dirty or pendingItems and not (InCombatLockdown and InCombatLockdown()) then List.Refresh() end
end)

-- Section above the quests: the failed quests abandoned and still to take again, where their giver stands.
Q.Providers[#Q.Providers + 1] = function()
    local r = M.cdb and M.cdb.retake
    if not (r and next(r)) then return nil end
    local inLog = {}
    for _, e in ipairs(Log.Entries()) do if e.id then inLog[e.id] = true end end
    local rows = {}
    for id, v in pairs(r) do
        if inLog[id] and ((time or os.time)() - (v.t or 0)) > 10 then r[id] = nil -- taken again (its event was missed)
        else rows[#rows + 1] = { name = v.name .. (v.npc and (" - " .. v.npc .. (v.zone and (" (" .. v.zone .. ")") or "")) or ""), dead = true, key = "retake" .. id } end
    end
    if #rows == 0 then return nil end
    table.sort(rows, function(a, b) return a.name < b.name end)
    return { title = L["To take again"], order = 5, rows = rows }
end
