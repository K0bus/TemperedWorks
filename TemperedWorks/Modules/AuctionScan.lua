local ADDON_NAME, CW = ...
local L = CW.L

-- Scan progress: a small badge (a magnifier in a gauge ring) on a corner of the auction house window that follows Auctionator's
-- scans (full and quick), whatever tab is open. Auctionator announces them on its own event bus (progress 0..1); the gauge eases
-- toward the value and shows elapsed time and an estimated time left, from how long your last scans took (kept in the account
-- settings, `scanTimes`). The result stays a few seconds, then it fades. Looks are options (background, text, scale, corner).
-- Nothing happens without Auctionator.
local Theme = CW.Theme
local format, floor, min, max, cos, sin = string.format, math.floor, math.min, math.max, math.cos, math.sin

local AS = {}
CW.AuctionScan = AS
local mod = CW.AuctionHouse:Part("scan")

local W, H, HOLD, FADE, KEEP = 232, 46, 4, 0.6, 10
local SEGS, RADIUS = 28, 17 -- gauge: the same 70%-of-a-circle arc as the Advisor recap ring

--- Next displayed value: eases toward the target (never backwards), reaches it for good within a small epsilon.
function AS.Ease(cur, target, dt)
    if target - cur < 0.002 then return target end
    return cur + (target - cur) * min(1, dt * 7)
end

--- "42 s" / "2:05".
function AS.Fmt(sec)
    sec = floor(max(0, sec) + 0.5)
    return sec < 60 and format("%d s", sec) or format("%d:%02d", floor(sec / 60), sec % 60)
end

--- Typical duration of a kind of scan: the median of the kept ones (nil with none).
function AS.Typical(list)
    if not list or #list == 0 then return nil end
    local t = {}
    for i, v in ipairs(list) do t[i] = v end
    table.sort(t)
    return t[floor((#t + 1) / 2)]
end

--- Seconds left. Auctionator's progress is not linear (it jumps to 0.1, 0.2, then climbs), so the typical duration leads and a
--- measured rate only joins once the scan is a quarter in. nil without history.
function AS.Eta(typical, elapsed, p)
    if not typical then return nil end
    local total = typical
    if p and p > 0.25 then total = (typical + elapsed / p) / 2 end
    return max(0, total - elapsed)
end

--- Keep a finished scan's duration (the last KEEP per kind).
function AS.Record(db, kind, secs)
    if not db or not secs or secs < 1 then return end
    db.scanTimes = db.scanTimes or {}
    local l = db.scanTimes[kind] or {}
    db.scanTimes[kind] = l
    l[#l + 1] = floor(secs + 0.5)
    while #l > KEEP do table.remove(l, 1) end
end

local bar
local state = { phase = "idle", shown = 0, target = 0, t0 = 0, kind = "full", hold = 0 }
AS.state = state

--- Place, scale and dress the badge from the settings.
function AS.Apply()
    local hf = _G.AuctionHouseFrame
    if not bar or not hf then return end
    local db = mod.db
    local corner = db.scanCorner or "TOPRIGHT"
    local vert = corner:find("TOP") and "BOTTOM" or "TOP"
    local horiz = corner:find("RIGHT") and "RIGHT" or "LEFT"
    bar:ClearAllPoints()
    bar:SetPoint(vert .. horiz, hf, corner, horiz == "RIGHT" and -4 or 4, vert == "BOTTOM" and 2 or -2)
    bar:SetScale((db.scanScale or 100) / 100)
    bar.bg:SetShown(db.scanBg ~= false)
    local text = db.scanText ~= false
    bar:SetWidth(text and W or H + 8)
    bar.title:SetShown(text); bar.pct:SetShown(text); bar.time:SetShown(text)
end

local function build()
    local hf = _G.AuctionHouseFrame
    if bar or not hf then return end
    bar = CreateFrame("Frame", nil, hf)
    bar:SetHeight(H)
    bar:Hide()
    bar.bg = CreateFrame("Frame", nil, bar, "BackdropTemplate") -- its own frame, so "no background" is one Hide
    bar.bg:SetAllPoints()
    Theme.Surface(bar.bg, "bgRow", "border")
    local c = CreateFrame("Frame", nil, bar) -- above the background
    c:SetAllPoints()
    local ring = CreateFrame("Frame", nil, c)
    ring:SetSize(H, H)
    ring:SetPoint("RIGHT", -4, 0)
    ring.segs = {}
    for i = 1, SEGS do
        local t = ring:CreateTexture(nil, "ARTWORK")
        t:SetTexture(Theme.WHITE)
        t:SetSize(4, 2)
        local x, y, a = CW.LevelingView.RingSegment(i, SEGS, RADIUS)
        t:SetPoint("CENTER", ring, "CENTER", x, y)
        if t.SetRotation then t:SetRotation(a) end
        ring.segs[i] = t
    end
    -- the game's own search icon (a path, nothing copied); it drifts in a small circle while a scan runs
    ring.icon = ring:CreateTexture(nil, "OVERLAY")
    ring.icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
    ring.icon:SetSize(16, 16)
    ring.icon:SetPoint("CENTER")
    bar.ring = ring
    bar.title = Theme.CreateFontString(c, 11, "sand")
    bar.title:SetPoint("TOPLEFT", 10, -9)
    bar.title:SetPoint("RIGHT", ring, "LEFT", -4, 0)
    bar.title:SetJustifyH("LEFT"); bar.title:SetWordWrap(false)
    bar.pct = Theme.CreateFontString(c, 13, "goldBright")
    bar.pct:SetPoint("BOTTOMLEFT", 10, 8)
    bar.time = Theme.CreateFontString(c, 11, "muted")
    bar.time:SetPoint("LEFT", bar.pct, "RIGHT", 8, 0)
    bar:SetScript("OnUpdate", CW.Modules.Wrap("AuctionScan badge", function(self, dt) AS.Tick(dt) end))
    AS.Apply()
end

local function titleFor(kind)
    return kind == "quick" and L["Auctionator · quick scan"] or L["Auctionator · full scan"]
end

local COLORS = { run = "gold", done = "done", failed = "remaining" }

local function timeText()
    local s = state
    local elapsed = (s.phase == "run" and GetTime() or s.t1 or GetTime()) - s.t0
    local txt = AS.Fmt(elapsed)
    if s.phase == "run" then
        local eta = AS.Eta(AS.Typical(mod.db.scanTimes and mod.db.scanTimes[s.kind]), elapsed, s.target)
        if eta then txt = txt .. "  " .. format(L["~%s left"], AS.Fmt(eta)) end
    end
    return txt
end

local function paint()
    local s = state
    local lit = CW.LevelingView.RingCounts(s.shown, 0, SEGS)
    local key = COLORS[s.phase] or "gold"
    for i, t in ipairs(bar.ring.segs) do
        if i <= lit then t:SetVertexColor(Theme.Color(key)); t:SetAlpha(1)
        else t:SetVertexColor(Theme.Color("muted")); t:SetAlpha(0.4) end -- readable with or without the background
    end
    bar.pct:SetText(floor(s.shown * 100 + 0.5) .. "%")
    bar.time:SetText(timeText())
    if s.phase == "run" then
        local a = (GetTime() - s.t0) * 4
        bar.ring.icon:SetPoint("CENTER", cos(a) * 2.5, sin(a) * 2.5)
    else
        bar.ring.icon:SetPoint("CENTER", 0, 0)
    end
end

--- One frame of the animation (called by the badge's OnUpdate; exposed for tests).
function AS.Tick(dt)
    local s = state
    if s.phase == "idle" or not bar then return end
    s.shown = AS.Ease(s.shown, s.target, dt)
    paint()
    if s.phase ~= "run" then
        s.hold = s.hold - dt
        bar:SetAlpha(s.hold < FADE and max(0, s.hold / FADE) or 1)
        if s.hold <= 0 then s.phase = "idle"; bar:Hide() end
    end
end

local function show(kind)
    build()
    if not bar then return end
    state.phase, state.kind, state.shown, state.target, state.t0, state.t1 = "run", kind, 0, 0, GetTime(), nil
    bar.title:SetText(titleFor(kind))
    bar:SetAlpha(1)
    bar:Show()
    paint()
end

local function finish(phase, text)
    if not bar or state.phase == "idle" then return end
    state.t1 = GetTime()
    if phase == "done" then
        state.target = 1
        AS.Record(mod.db, state.kind, state.t1 - state.t0)
    end
    state.phase, state.hold = phase, HOLD + FADE
    bar.title:SetText(text)
end

--- Auctionator event -> badge. `data`: progress 0..1 (progress) or the scan rows (complete).
function AS.Receive(kind, what, data)
    if not mod.enabled then return end
    if what == "start" then show(kind)
    elseif what == "progress" then
        if state.phase ~= "run" then show(kind) end -- joined mid-scan
        state.target = max(state.target, tonumber(data) or 0)
    elseif what == "complete" then
        if state.phase ~= "run" then return end
        local n = type(data) == "table" and #data or 0
        finish("done", n > 0 and format(L["Scan complete · %d items"], n) or L["Scan complete"])
    elseif what == "failed" then finish("failed", L["Scan failed"]) end
end

local listener, registered = {}, false
function listener:ReceiveEvent(event) end -- replaced below once the event names are known

local function register()
    local A = _G.Auctionator
    if registered or not (A and A.EventBus and A.FullScan and A.FullScan.Events) then return end
    local names = {}
    for kind, ev in pairs({ full = A.FullScan.Events, quick = A.IncrementalScan and A.IncrementalScan.Events }) do
        for what, key in pairs({ start = "ScanStart", progress = "ScanProgress", complete = "ScanComplete", failed = "ScanFailed" }) do
            if ev[key] then names[ev[key]] = { kind, what } end
        end
    end
    function listener:ReceiveEvent(event, data)
        local n = names[event]
        if n then AS.Receive(n[1], n[2], data) end
    end
    local list = {}
    for ev in pairs(names) do list[#list + 1] = ev end
    A.EventBus:Register(listener, list)
    registered = true
end
AS.Register = register

mod:On("AUCTION_HOUSE_SHOW", register)
mod:On("AUCTION_HOUSE_CLOSED", function() state.phase = "idle"; if bar then bar:Hide() end end)
function mod:OnDisable() state.phase = "idle"; if bar then bar:Hide() end end
function mod:OnOption() AS.Apply() end
