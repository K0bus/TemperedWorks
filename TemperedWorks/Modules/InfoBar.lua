local ADDON_NAME, CW = ...
local L = CW.L

-- InfoBar: a full-width bar at the top or bottom of the screen made of blocks (bags, micro menu, money, clock,
-- professions). Each block is placed in the left / centre / right zone (or hidden) and ordered from Settings; the
-- Blizzard micro menu and bag bar can be removed since the bar replaces them.
--
-- New block: CW.InfoBar.RegisterBlock(id, { title, zone, order, events, tick, build(parent) -> frame, update(frame) })
-- *before* this module registers (below), so its placement options are generated.
local Theme, HUD = CW.Theme, CW.HUD
local format, floor, abs = string.format, math.floor, math.abs

local IB = {}
CW.InfoBar = IB
local blocks, byId = {}, {}

function IB.RegisterBlock(id, def)
    def.id = id
    blocks[#blocks + 1] = def
    byId[id] = def
end

local ZONES = { left = true, center = true, right = true }

--- Pure: block ids per zone, ordered by their saved `<id>_order` (ties by id). Unknown/"off" zones are left out.
function IB.Layout(db)
    local out = { left = {}, center = {}, right = {} }
    for _, b in ipairs(blocks) do
        local z = db[b.id .. "_zone"]
        if ZONES[z] then out[z][#out[z] + 1] = b.id end
    end
    for _, list in pairs(out) do
        table.sort(list, function(a, c)
            local oa, oc = db[a .. "_order"] or 0, db[c .. "_order"] or 0
            if oa ~= oc then return oa < oc end
            return a < c
        end)
    end
    return out
end

--- Pure: put block `id` in `zone` ("left" / "center" / "right", or "off" to hide it) at `index` (1 = first, default last),
--- then number every zone 1..n so the saved orders stay dense.
function IB.Move(db, id, zone, index)
    if not byId[id] or not (ZONES[zone] or zone == "off") then return end
    local lay = IB.Layout(db)
    for _, list in pairs(lay) do
        for i = #list, 1, -1 do if list[i] == id then table.remove(list, i) end end
    end
    if ZONES[zone] then
        local list = lay[zone]
        table.insert(list, math.max(1, math.min(index or #list + 1, #list + 1)), id)
    end
    db[id .. "_zone"] = zone
    for _, list in pairs(lay) do for i, bid in ipairs(list) do db[bid .. "_order"] = i end end
end

--- Pure: "14:05" (24 h) or "2:05 PM".
function IB.FormatTime(h, m, is24)
    if is24 then return format("%02d:%02d", h, m) end
    local h12 = h % 12
    if h12 == 0 then h12 = 12 end
    return format("%d:%02d %s", h12, m, h < 12 and "AM" or "PM")
end

----------------------------------------------------------------------
-- Widgets shared by the blocks
----------------------------------------------------------------------
local function textButton(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(20)
    b.color = "text"
    b.text = Theme.CreateFontString(b, 12, "text")
    b.text:SetPoint("CENTER")
    b.text:SetJustifyH("CENTER")
    b:SetScript("OnEnter", function(s) s.text:SetTextColor(Theme.Color("goldBright")) end)
    b:SetScript("OnLeave", function(s) s.text:SetTextColor(Theme.Color(s.color)); GameTooltip:Hide() end)
    return b
end

--- Icon-only button (tinted by hover), 22 px wide.
local function iconButton(parent, icon)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(22, 20)
    b.icon = Theme.CreateIcon(b, icon, 18, "text", "ARTWORK")
    b.icon:SetPoint("CENTER")
    b:SetScript("OnEnter", function(s) s.icon:SetVertexColor(Theme.Color("goldBright")) end)
    b:SetScript("OnLeave", function(s) s.icon:SetVertexColor(Theme.Color("text")); GameTooltip:Hide() end)
    return b
end

local function setWidth(fr, w)
    if fr:GetWidth() ~= w then fr:SetWidth(w); IB.dirty = true end
end

--- Text of a button; the button is as wide as its text (default width when the client cannot measure it).
local function setText(b, text, defW)
    b.text:SetText(text)
    local w = b.text:GetStringWidth()
    setWidth(b, w and (w + 6) or defW or 60)
end

--- Tooltip on hover, below a top bar and above a bottom bar.
local function tooltip(b, fn)
    b:HookScript("OnEnter", function(self)
        local top = IB.mod and IB.mod.db.position == "top"
        GameTooltip:SetOwner(self, top and "ANCHOR_BOTTOM" or "ANCHOR_TOP")
        fn(self)
        GameTooltip:Show()
    end)
end

local GAP = 10 -- between two blocks of the bar (the "Spacing" option)

--- Line up the visible buttons of a container left to right; the container takes their total width. `gap` is the space
--- between two buttons of the same block (not the bar's spacing option: a pack of icons stays stacked).
local function chain(container, btns, gap)
    gap = gap or 10
    local x = 0
    for _, b in ipairs(btns) do
        if b:IsShown() then
            b:ClearAllPoints()
            b:SetPoint("LEFT", container, "LEFT", x, 0)
            x = x + b:GetWidth() + gap
        end
    end
    setWidth(container, math.max(1, x - gap))
end

----------------------------------------------------------------------
-- Blocks
----------------------------------------------------------------------
local function bagSlots()
    local free, total = 0, 0
    local last = NUM_BAG_SLOTS or 4
    for bag = 0, last do
        local f, n
        if C_Container and C_Container.GetContainerNumSlots then
            n, f = C_Container.GetContainerNumSlots(bag), C_Container.GetContainerNumFreeSlots(bag)
        elseif GetContainerNumSlots then
            n, f = GetContainerNumSlots(bag), GetContainerNumFreeSlots(bag)
        end
        total, free = total + (n or 0), free + (f or 0)
    end
    return free, total
end
IB.bagSlots = bagSlots

IB.RegisterBlock("bags", { title = L["Bags"], zone = "left", order = 1, events = { "BAG_UPDATE_DELAYED" },
    build = function(p)
        local b = textButton(p)
        b:SetScript("OnClick", function() if ToggleAllBags then ToggleAllBags() end end)
        tooltip(b, function()
            local free, total = bagSlots()
            GameTooltip:SetText(L["Bags"])
            GameTooltip:AddDoubleLine(L["Free slots"], format("%d / %d", free, total), 0.8, 0.8, 0.8, 1, 1, 1)
            GameTooltip:AddLine(L["Click: open or close all bags"], 0.6, 0.6, 0.6)
        end)
        return b
    end,
    update = function(b)
        local free, total = bagSlots()
        setText(b, format(L["Bags %d/%d"], free, total), 70)
    end })

-- Full-level professions: green rank alone (the "/max" adds nothing); the others stay gold "rank/max".
local function rankText(pr)
    if pr.rank >= pr.max then return format("%s%d|r", Theme.Hex("green"), pr.rank) end
    return format("%s%d/%d|r", Theme.Hex("gold"), pr.rank, pr.max)
end

-- The game's micro menu as icons. Each entry: id, Art/Icon name, tooltip, the game's micro buttons it may be called (first
-- one that exists wins; names differ between clients, /tw infobar lists what this one has), glow condition.
-- A click is a secure macro (`/click <micro button>`): calling the game's toggle functions from our code taints the
-- windows they open (the character sheet then breaks its own health bar).
local function positive(v)
    if type(v) == "number" then return not (issecretvalue and issecretvalue(v)) and v > 0 end
    return v == true
end
local function try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return v end
end

-- Several ways to ask "any unspent talent point?": the client may offer any of them.
local function talentProbes()
    local CT, SI = C_ClassTalents, C_SpecializationInfo
    return {
        { "GetUnspentTalentPoints()", function() return try(GetUnspentTalentPoints) end },
        { "GetUnspentTalentPoints(false,false,group)", function() return try(GetUnspentTalentPoints, false, false, try(GetActiveTalentGroup) or 1) end },
        { "UnitCharacterPoints(player)", function() return try(UnitCharacterPoints, "player") end },
        { "C_ClassTalents.HasUnspentTalentPoints()", function() return CT and try(CT.HasUnspentTalentPoints) end },
        { "C_SpecializationInfo.GetNumUnspentTalents()", function() return SI and try(SI.GetNumUnspentTalents) end },
    }
end

-- "Heritage" is this client's own system: its API is found by name (a getter whose name mentions heritage/legacy and
-- unspent/available points). /tw infobar glow lists what was found.
local heritageFound
local function heritageProbes()
    if heritageFound then return heritageFound end
    heritageFound = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and type(v) == "function" then
            local l = k:lower()
            if (l:find("heritage", 1, true) or l:find("legacy", 1, true)) and (l:find("unspent", 1, true) or l:find("available", 1, true) or l:find("points", 1, true))
                and (k:find("^Get") or k:find("^Has") or k:find("^Is")) then
                heritageFound[#heritageFound + 1] = { k .. "()", function() return try(v) end }
            end
        end
    end
    table.sort(heritageFound, function(a, b) return a[1] < b[1] end)
    return heritageFound
end

local function anyPositive(probes)
    for _, p in ipairs(probes) do if positive(p[2]()) then return true end end
    return false
end
local function unspentTalents() return anyPositive(talentProbes()) end
local function unspentHeritage() return anyPositive(heritageProbes()) end

-- An entry with a 6th field runs it from a plain click handler instead of clicking the game's button: the professions
-- window is TemperedWorks's own, and the game menu opens with ToggleFrame(GameMenuFrame).
local function openProfessions() if CW.MainFrame then CW.MainFrame:Toggle() end end
-- ToggleFrame(GameMenuFrame) from a plain click works out of combat (the secure click on the game's button did nothing here)
local function openGameMenu() if not (InCombatLockdown and InCombatLockdown()) then ToggleFrame(GameMenuFrame) end end
local MICRO = {
    { "char", "micro_char", L["Character"], { "CharacterMicroButton" } },
    { "prof", "micro_prof", L["Professions"], { "ProfessionMicroButton" }, nil, openProfessions },
    { "spells", "micro_book", L["Spellbook"], { "SpellbookMicroButton", "PlayerSpellsMicroButton" } },
    { "talents", "micro_talents", L["Talents"], { "TalentMicroButton" }, unspentTalents },
    { "heritage", "micro_heritage", L["Heritage"], { "HeritageMicroButton", "LegacyMicroButton", "HeirloomMicroButton" }, unspentHeritage },
    { "quests", "micro_quest", L["Quest log"], { "QuestLogMicroButton" } },
    { "guild", "micro_guild", L["Guild and communities"], { "GuildMicroButton", "CommunitiesMicroButton" } },
    { "lfg", "micro_lfg", L["Group finder"], { "LFDMicroButton", "LFGMicroButton", "GroupFinderMicroButton" } },
    { "collect", "micro_collect", L["Account collections"], { "CollectionsMicroButton" } },
    { "store", "micro_store", L["Shop"], { "StoreMicroButton" } },
    { "menu", "micro_menu", L["Game menu"], { "MainMenuMicroButton" }, nil, openGameMenu },
}
IB.MICRO = MICRO

local function microTarget(m)
    if m[6] then return "handler" end
    for _, n in ipairs(m[4]) do if _G[n] then return n end end
end

--- Soft pulsing glow behind a button (art/glow.tga, additive, animated); `on` starts or stops it.
local function setGlow(b, on)
    if not b.glow then
        b.glow = b:CreateTexture(nil, "BACKGROUND")
        b.glow:SetTexture(Theme.Art.glow)
        b.glow:SetBlendMode("ADD")
        b.glow:SetVertexColor(Theme.Color("goldBright"))
        b.glow:SetPoint("TOPLEFT", b, "TOPLEFT", -12, 12)
        b.glow:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 12, -12)
        local ag = b.CreateAnimationGroup and b:CreateAnimationGroup()
        if ag then
            ag:SetLooping("BOUNCE")
            local an = ag:CreateAnimation("Alpha")
            if an then an:SetFromAlpha(0.35); an:SetToAlpha(1); an:SetDuration(0.9); an:SetSmoothing("IN_OUT") end
            b.glowAnim = ag
        end
    end
    b.glow:SetShown(on and true or false)
    if b.glowAnim then
        if on then if not b.glowAnim:IsPlaying() then b.glowAnim:Play() end else b.glowAnim:Stop() end
    end
end

IB.RegisterBlock("micro", { title = L["Micro menu"], zone = "left", order = 2, tick = true,
    build = function(p)
        local f = CreateFrame("Frame", nil, p)
        f.btns = {}
        for i, m in ipairs(MICRO) do
            local b = CreateFrame("Button", nil, f, "SecureActionButtonTemplate")
            b:SetSize(22, 20)
            b.def = m
            -- secure clicks: the client decides on key down or up (ActionButtonUseKeyDown); a handler entry runs once, on release
            b:RegisterForClicks(m[6] and "AnyUp" or "AnyDown", m[6] and nil or "AnyUp")
            if m[6] then b:HookScript("OnClick", function() m[6]() end) end
            b.icon = Theme.CreateIcon(b, m[2], 18, "text", "ARTWORK")
            b.icon:SetPoint("CENTER")
            b:HookScript("OnEnter", function(s) s.icon:SetVertexColor(Theme.Color("goldBright")) end)
            b:HookScript("OnLeave", function(s) s.icon:SetVertexColor(Theme.Color("text")); GameTooltip:Hide() end)
            tooltip(b, function(self) GameTooltip:SetText(self.def[3]) end)
            f.btns[i] = b
        end
        return f
    end,
    update = function(f)
        local db = IB.mod.db
        local inCombat = InCombatLockdown and InCombatLockdown()
        for _, b in ipairs(f.btns) do
            local m = b.def
            -- the glow is plain art: it follows the condition even in combat
            setGlow(b, m[5] and m[5]() or false)
            if not inCombat then -- secure buttons cannot change in combat: the layout waits for the end of it
                local target = db["micro_" .. m[1]] ~= false and microTarget(m) or nil
                -- `false` (not nil) for "none": a fresh button has no state yet and must be hidden if it is off
                if b.cwTarget ~= (target or false) then
                    b.cwTarget = target or false
                    if target and not m[6] then
                        -- a secure click on the game's own micro button (a plain `type=click`, no macro text to parse)
                        b:SetAttribute("type", "click")
                        b:SetAttribute("clickbutton", _G[target])
                    end
                    b:SetShown(target ~= nil)
                    IB.dirty = true
                end
            end
        end
        if IB.dirty or not f.laidOut then
            if not inCombat then chain(f, f.btns, 2); f.laidOut = true end
        end
    end })

IB.RegisterBlock("professions", { title = L["Professions"], zone = "center", order = 1, events = { "SKILL_LINES_CHANGED" },
    build = function(p)
        local f = CreateFrame("Frame", nil, p)
        f.btns = {}
        return f
    end,
    update = function(f)
        if InCombatLockdown() then return end -- the buttons carry a secure overlay: no resize or move in combat
        local list = CW.RouteManager:GetProfessions()
        for i, pr in ipairs(list) do
            local b = f.btns[i]
            if not b then
                b = textButton(f)
                b:SetScript("OnClick", function(self) if self.key then CW.MainFrame:OpenProfession(self.key) end end)
                tooltip(b, function(self)
                    GameTooltip:SetText(self.name or "")
                    GameTooltip:AddLine(L["Click: open this profession in TemperedWorks"], 0.6, 0.6, 0.6)
                end)
                -- one click: casts the profession, the game's window opens and ours follows
                b.opener = CW.Takeover.AttachOpener(b, function() if b.key then CW.MainFrame:OpenProfession(b.key) end end)
                f.btns[i] = b
            end
            b.key, b.name = pr.key, pr.name
            b.opener:SetOpen(pr.openSpell or pr.name)
            b:Show()
            local path = IB.mod.db.profIcons and (Theme.TabGlyphPath(pr.key) or pr.icon)
            if path then
                if not b.pic then
                    b.pic = b:CreateTexture(nil, "ARTWORK")
                    b.pic:SetSize(16, 16)
                end
                b.pic:SetTexture(path)
                b.pic:Show()
                b.text:SetText(rankText(pr))
                b.text:ClearAllPoints()
                b.text:SetPoint("LEFT", b.pic, "RIGHT", 4, 0)
                b.pic:ClearAllPoints()
                b.pic:SetPoint("LEFT", b, "LEFT", 0, 0)
                setWidth(b, 20 + (b.text:GetStringWidth() or 40))
            else
                if b.pic then b.pic:Hide() end
                b.text:ClearAllPoints()
                b.text:SetPoint("CENTER")
                setText(b, pr.name .. " " .. rankText(pr), 110)
            end
        end
        for i = #list + 1, #f.btns do f.btns[i]:Hide() end
        chain(f, f.btns)
    end })

IB.RegisterBlock("gold", { title = L["Money"], zone = "right", order = 2, events = { "PLAYER_MONEY" },
    build = function(p)
        local b = textButton(p)
        b.color = "goldBright"
        b.text:SetTextColor(Theme.Color("goldBright"))
        tooltip(b, function()
            GameTooltip:SetText(L["Money"])
            if CW.Loot and CW.Loot.Profit then CW.Loot.Profit.AddTooltip(GameTooltip) end
        end)
        return b
    end,
    update = function(b)
        local m = GetMoney and GetMoney() or 0
        -- the addon's own coin icons (same as the crafting window), the game's coin string as a fallback
        local MP = CW.MaterialsPanel
        setText(b, MP and MP.Money and MP.Money(m) or (GetCoinTextureString and GetCoinTextureString(m)) or tostring(m), 110)
    end })

IB.RegisterBlock("clock", { title = L["Clock"], zone = "right", order = 1, tick = true,
    build = function(p)
        local b = textButton(p)
        tooltip(b, function()
            local t = date("*t")
            local sh, sm = GetGameTime()
            local is24 = IB.mod.db.clock24
            GameTooltip:SetText(L["Clock"])
            GameTooltip:AddDoubleLine(L["Local time"], IB.FormatTime(t.hour, t.min, is24), 0.8, 0.8, 0.8, 1, 1, 1)
            GameTooltip:AddDoubleLine(L["Server time"], IB.FormatTime(sh or 0, sm or 0, is24), 0.8, 0.8, 0.8, 1, 1, 1)
        end)
        return b
    end,
    update = function(b)
        local db = IB.mod.db
        local h, m
        if db.clockServer and GetGameTime then h, m = GetGameTime() end
        if not h then local t = date("*t"); h, m = t.hour, t.min end
        setText(b, IB.FormatTime(h, m, db.clock24), 56)
    end })

-- Armor durability: the worst equipped piece, colored; the tooltip lists every damaged piece.
local function durability()
    local worst, sum, n, damaged = 100, 0, 0, {}
    for slot = 1, 18 do
        local cur, max
        if GetInventoryItemDurability then cur, max = GetInventoryItemDurability(slot) end -- "a and f()" would keep only one return value
        if cur and max and max > 0 then
            local pct = cur / max * 100
            sum, n = sum + pct, n + 1
            if pct < worst then worst = pct end
            if pct < 100 then damaged[#damaged + 1] = { slot, pct } end
        end
    end
    return worst, n > 0 and sum / n or 100, damaged, n
end
IB.durability = durability

IB.RegisterBlock("durability", { title = L["Durability"], zone = "right", order = 0, tick = true,
    build = function(p)
        local b = textButton(p)
        tooltip(b, function()
            local _, avg, damaged, n = durability()
            GameTooltip:SetText(L["Durability"])
            if n == 0 then GameTooltip:AddLine(L["Nothing to repair"], 0.6, 0.6, 0.6); return end
            GameTooltip:AddDoubleLine(L["Average"], format("%d%%", avg + 0.5), 0.8, 0.8, 0.8, 1, 1, 1)
            for _, d in ipairs(damaged) do
                local link = GetInventoryItemLink and GetInventoryItemLink("player", d[1])
                GameTooltip:AddDoubleLine(link or ("#" .. d[1]), format("%d%%", d[2] + 0.5), 1, 1, 1, 0.8, 0.8, 0.8)
            end
        end)
        return b
    end,
    update = function(b)
        local worst, _, _, n = durability()
        if n == 0 then b.text:SetText(""); setWidth(b, 1); return end
        local c = worst > 50 and "ff40d040" or (worst > 25 and "ffffd100" or "ffff4040")
        setText(b, format("%s |c%s%d%%|r", L["Armor"], c, worst + 0.5), 70)
    end })

-- System: frame rate, latency and (optionally) add-on memory in one block; the tooltip gives the detail.
local function addonMemory()
    local A = C_AddOns or {}
    local update, count = A.UpdateAddOnMemoryUsage or UpdateAddOnMemoryUsage, A.GetNumAddOns or GetNumAddOns
    local usage, info = A.GetAddOnMemoryUsage or GetAddOnMemoryUsage, A.GetAddOnInfo or GetAddOnInfo
    if not (update and count and usage) then return end
    update()
    local kb, mine = 0, 0
    for i = 1, count() do
        local m = usage(i) or 0
        kb = kb + m
        if info then
            local n = info(i)
            if type(n) == "table" then n = n.name end
            if n == ADDON_NAME then mine = m end
        end
    end
    return kb, mine
end
local function fmtMem(kb) return kb >= 1024 and format("%.1f MB", kb / 1024) or format("%d KB", kb) end

-- Resource monitor: opened by a left click on the System block. Per add-on memory (and CPU in ms/s when the
-- `scriptProfile` CVar is on), refreshed every second while shown.
local MON_ROWS = 14
local monitor, prevCpu, prevT = nil, {}, nil

local function addonStats()
    local A = C_AddOns or {}
    local count, info = A.GetNumAddOns or GetNumAddOns, A.GetAddOnInfo or GetAddOnInfo
    local memU, mem = A.UpdateAddOnMemoryUsage or UpdateAddOnMemoryUsage, A.GetAddOnMemoryUsage or GetAddOnMemoryUsage
    if not (count and info and mem) then return end
    local prof = GetCVar and GetCVar("scriptProfile") == "1"
    local cpuU, cpu = A.UpdateAddOnCPUUsage or UpdateAddOnCPUUsage, A.GetAddOnCPUUsage or GetAddOnCPUUsage
    prof = prof and cpuU and cpu
    if memU then memU() end
    if prof then cpuU() end
    local now = GetTime and GetTime() or 0
    local dt = prevT and now - prevT > 0 and now - prevT or nil
    local list, cur = {}, {}
    local totMem, totCpu = 0, 0
    for i = 1, count() do
        local n = info(i)
        if type(n) == "table" then n = n.name end
        local m = mem(i) or 0
        local e = { name = n or "?", mem = m }
        totMem = totMem + m
        if prof then
            local c = cpu(i) or 0
            cur[e.name] = c
            e.cpu = dt and prevCpu[e.name] and (c - prevCpu[e.name]) / dt or 0 -- ms per second since last sample
            totCpu = totCpu + e.cpu
        end
        list[#list + 1] = e
    end
    prevCpu, prevT = cur, now
    table.sort(list, function(a, b) if a.mem ~= b.mem then return a.mem > b.mem end return a.name < b.name end)
    return list, totMem, prof and totCpu or nil
end

local function refreshMonitor()
    local m = monitor
    if not (m and m:IsShown()) then return end
    local fps = GetFramerate and GetFramerate() or 0
    local home, world = 0, 0
    if GetNetStats then local _, _, h, w = GetNetStats(); home, world = h or 0, w or 0 end
    m.head:SetText(format("%d fps   %d / %d ms", fps + 0.5, home, world))
    local list, totMem, totCpu = addonStats()
    if not list then return end
    m.cpuHead:SetText(totCpu and "CPU" or "")
    m.total:SetText(format("%s: %s%s", L["Total"], fmtMem(totMem), totCpu and format("   %.1f ms/s", totCpu) or ""))
    for i, r in ipairs(m.rows) do
        local e = list[i]
        r.name:SetText(e and e.name or "")
        r.mem:SetText(e and fmtMem(e.mem) or "")
        r.cpu:SetText(e and e.cpu and format("%.1f", e.cpu) or "")
    end
    m.hint:SetText(totCpu and "" or L["CPU: /console scriptProfile 1, then /reload."])
end

local function buildMonitor()
    local m = CreateFrame("Frame", "TemperedWorksMonitor", UIParent, "BackdropTemplate")
    m:SetSize(300, 70 + MON_ROWS * 15)
    m:SetFrameStrata("DIALOG")
    m:SetClampedToScreen(true)
    Theme.Surface(m, "bg", "border")
    local title = Theme.CreateFontString(m, 12, "gold")
    title:SetPoint("TOPLEFT", 10, -9)
    title:SetText(L["Resource monitor"])
    m.head = Theme.CreateFontString(m, 11, "text")
    m.head:SetPoint("TOPRIGHT", -10, -9)
    m.total = Theme.CreateFontString(m, 11, "muted")
    m.total:SetPoint("TOPLEFT", 10, -28)
    m.cpuHead = Theme.CreateFontString(m, 11, "muted")
    m.cpuHead:SetPoint("TOPRIGHT", -10, -28)
    m.rows = {}
    for i = 1, MON_ROWS do
        local y = -28 - i * 15
        local r = {}
        r.name = Theme.CreateFontString(m, 11, "text")
        r.name:SetPoint("TOPLEFT", 10, y)
        r.name:SetWidth(150); r.name:SetJustifyH("LEFT"); r.name:SetWordWrap(false)
        r.mem = Theme.CreateFontString(m, 11, "muted")
        r.mem:SetPoint("TOPRIGHT", -70, y)
        r.cpu = Theme.CreateFontString(m, 11, "muted")
        r.cpu:SetPoint("TOPRIGHT", -10, y)
        m.rows[i] = r
    end
    m.hint = Theme.CreateFontString(m, 10, "muted")
    m.hint:SetPoint("BOTTOMLEFT", 10, 8)
    local t = 0
    m:SetScript("OnUpdate", CW.Modules.Wrap("InfoBar monitor", function(_, el) t = t + el; if t >= 1 then t = 0; refreshMonitor() end end))
    m:SetScript("OnShow", function() prevT = nil; refreshMonitor() end)
    m:Hide()
    return m
end

IB.RegisterBlock("system", { title = L["System"], zone = "right", order = -1, tick = true,
    build = function(p)
        local b = textButton(p)
        b:SetScript("OnClick", function(self)
            monitor = monitor or buildMonitor()
            if monitor:IsShown() then monitor:Hide(); return end
            GameTooltip:Hide()
            local top = IB.mod and IB.mod.db.position == "top"
            monitor:ClearAllPoints()
            local cx = self:GetCenter()
            local right = cx and cx > UIParent:GetWidth() / 2 -- keep the panel on screen: grow inward from the block's edge
            local v, rv = top and "TOP" or "BOTTOM", top and "BOTTOM" or "TOP"
            monitor:SetPoint(v .. (right and "RIGHT" or "LEFT"), self, rv .. (right and "RIGHT" or "LEFT"), 0, top and -4 or 4)
            monitor:Show()
        end)
        tooltip(b, function()
            GameTooltip:SetText(L["System"])
            local fps = GetFramerate and GetFramerate() or 0
            GameTooltip:AddDoubleLine(L["Frame rate"], format("%d fps", fps + 0.5), 0.8, 0.8, 0.8, 1, 1, 1)
            if GetNetStats then
                local bin, bout, home, world = GetNetStats()
                GameTooltip:AddDoubleLine(L["Home latency"], format("%d ms", home or 0), 0.8, 0.8, 0.8, 1, 1, 1)
                GameTooltip:AddDoubleLine(L["World latency"], format("%d ms", world or 0), 0.8, 0.8, 0.8, 1, 1, 1)
                GameTooltip:AddDoubleLine(L["Bandwidth in / out"], format("%.1f / %.1f KB/s", bin or 0, bout or 0), 0.8, 0.8, 0.8, 1, 1, 1)
            end
            local kb, mine = addonMemory()
            if kb then
                GameTooltip:AddDoubleLine(L["Add-on memory"], fmtMem(kb), 0.8, 0.8, 0.8, 1, 1, 1)
                GameTooltip:AddDoubleLine("TemperedWorks", fmtMem(mine), 0.8, 0.8, 0.8, 1, 1, 1)
            end
            GameTooltip:AddLine(L["Click: resource monitor."], 0.6, 0.6, 0.6)
        end)
        return b
    end,
    update = function(b)
        local db = IB.mod.db
        local parts = {}
        if db.sysFps then
            local fps = GetFramerate and GetFramerate() or 0
            local c = fps >= 40 and "ff40d040" or (fps >= 20 and "ffffd100" or "ffff4040")
            parts[#parts + 1] = format("|c%s%d|r fps", c, fps + 0.5)
        end
        if db.sysPing and GetNetStats then
            local _, _, home = GetNetStats()
            home = home or 0
            local c = home < 100 and "ff40d040" or (home < 250 and "ffffd100" or "ffff4040")
            parts[#parts + 1] = format("|c%s%d|r ms", c, home)
        end
        if db.sysMem then
            local kb = addonMemory()
            if kb then parts[#parts + 1] = fmtMem(kb) end
        end
        setText(b, table.concat(parts, "  "), 110)
    end })

-- Sound: wheel = master volume (5 % steps), click = mixer (stepped sliders + on/off per channel).
local CHANNELS = {
    { "Master", L["Master"], "Sound_MasterVolume", "Sound_EnableAllSound" },
    { "Music", L["Music"], "Sound_MusicVolume", "Sound_EnableMusic" },
    { "SFX", L["Sound effects"], "Sound_SFXVolume", "Sound_EnableSFX" },
    { "Ambience", L["Ambience"], "Sound_AmbienceVolume", "Sound_EnableAmbience" },
    { "Dialog", L["Dialog"], "Sound_DialogVolume", "Sound_EnableDialog" },
}
local VOL_STEP = 0.05

local function getVol(cvar) return tonumber(GetCVar and GetCVar(cvar)) or 0 end
local function isOn(cvar) return GetCVar and GetCVar(cvar) ~= "0" end
--- Pure: volume moved by `n` steps, kept in 0..1 on the 5 % grid.
function IB.StepVolume(v, n) return math.max(0, math.min(1, floor((v + n * VOL_STEP) / VOL_STEP + 0.5) * VOL_STEP)) end

local mixer
local function refreshMixer()
    if not (mixer and mixer:IsShown()) then return end
    for _, row in ipairs(mixer.rows) do
        row.slider:SetValue(getVol(row.vol))
        row.cb:SetChecked(isOn(row.on))
    end
end

local function buildMixer(anchor)
    mixer = CreateFrame("Frame", "TemperedWorksMixer", UIParent, "BackdropTemplate")
    mixer:SetSize(250, 52 + #CHANNELS * 34)
    mixer:SetFrameStrata("DIALOG")
    Theme.Surface(mixer, "bg", "border")
    mixer.rows = {}
    local title = Theme.CreateFontString(mixer, 12, "gold")
    title:SetPoint("TOPLEFT", 10, -9)
    title:SetText(L["Sound"])
    for i, c in ipairs(CHANNELS) do
        local row = { vol = c[3], on = c[4] }
        local y = -22 - i * 34 + 12
        local name = Theme.CreateFontString(mixer, 11, "text")
        name:SetPoint("TOPLEFT", 10, y)
        name:SetText(c[2])
        local pct = Theme.CreateFontString(mixer, 11, "muted")
        pct:SetPoint("TOPRIGHT", -34, y)
        row.cb = Theme.CreateCheckbox(mixer, nil, function(v) SetCVar(c[4], v and 1 or 0) end)
        row.cb:SetPoint("TOPRIGHT", -10, y + 2)
        local s = CreateFrame("Slider", nil, mixer)
        s:SetOrientation("HORIZONTAL")
        s:SetSize(200, 12)
        s:SetPoint("TOPLEFT", 10, y - 16)
        s:SetMinMaxValues(0, 1)
        s:SetValueStep(VOL_STEP)
        if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
        local track = s:CreateTexture(nil, "BACKGROUND")
        track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(4)
        track:SetColorTexture(Theme.Color("border"))
        local thumb = s:CreateTexture(nil, "OVERLAY")
        thumb:SetSize(8, 14)
        thumb:SetColorTexture(Theme.Color("gold"))
        s:SetThumbTexture(thumb)
        s:SetScript("OnValueChanged", function(self, v)
            v = IB.StepVolume(v, 0)
            pct:SetText(format("%d%%", v * 100 + 0.5))
            if self.cwInit and math.abs(getVol(c[3]) - v) > 0.001 then SetCVar(c[3], v) end
        end)
        row.slider = s
        mixer.rows[i] = row
    end
    mixer:SetScript("OnShow", function(self)
        for _, r in ipairs(self.rows) do r.slider.cwInit = nil end
        refreshMixer()
        for _, r in ipairs(self.rows) do r.slider.cwInit = true end
    end)
    mixer:Hide()
end

IB.RegisterBlock("volume", { title = L["Sound"], zone = "right", order = 0, tick = true,
    build = function(p)
        local b = textButton(p)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel", function(_, d)
            local v = IB.StepVolume(getVol("Sound_MasterVolume"), d > 0 and 1 or -1)
            SetCVar("Sound_MasterVolume", v)
            if d > 0 and not isOn("Sound_EnableAllSound") then SetCVar("Sound_EnableAllSound", 1) end
            byId.volume.update(b) -- show it now, not at the next tick
        end)
        b:SetScript("OnClick", function(self)
            if not mixer then buildMixer(self) end
            if mixer:IsShown() then mixer:Hide(); return end
            local top = IB.mod and IB.mod.db.position == "top"
            mixer:ClearAllPoints()
            mixer:SetPoint(top and "TOP" or "BOTTOM", self, top and "BOTTOM" or "TOP", 0, top and -4 or 4)
            mixer:Show()
        end)
        tooltip(b, function()
            GameTooltip:SetText(L["Sound"])
            GameTooltip:AddLine(L["Wheel: master volume. Click: mixer."], 0.8, 0.8, 0.8)
        end)
        return b
    end,
    update = function(b)
        local on = isOn("Sound_EnableAllSound")
        b.text:SetText("")
        setText(b, on and format("%s %d%%", L["Vol"], getVol("Sound_MasterVolume") * 100 + 0.5) or (L["Vol"] .. " " .. L["off"]), 60)
        refreshMixer()
    end })

-- Pending mail (the Skin module can hide the minimap's mail icon and leave this block to show it).
IB.RegisterBlock("mail", { title = L["Mail"], zone = "off", order = 3, tick = true,
    build = function(p)
        local b = textButton(p)
        b:SetHeight(20)
        b.icon = Theme.CreateIcon(b, "mail", 18, "goldBright", "ARTWORK") -- an envelope, not an item icon
        b.icon:SetPoint("CENTER")
        -- the glow pulses until the pointer goes over the icon; the envelope then stays, quiet
        b:HookScript("OnEnter", function(self) self.cwSeen = true; setGlow(self, false) end)
        tooltip(b, function()
            GameTooltip:SetText(L["Mail"])
            local s1, s2, s3 = nil, nil, nil
            if GetLatestThreeSenders then s1, s2, s3 = GetLatestThreeSenders() end
            if s1 then
                for _, s in ipairs({ s1, s2 or false, s3 or false }) do if s then GameTooltip:AddLine(s, 1, 1, 1) end end
            else
                GameTooltip:AddLine(L["No new mail"], 0.6, 0.6, 0.6)
            end
        end)
        return b
    end,
    update = function(b)
        local new = HasNewMail and HasNewMail()
        if new and not b.cwHadMail then b.cwSeen = false end -- new mail again: it pulses again
        b.cwHadMail = new
        setGlow(b, new and not b.cwSeen)
        b.icon:SetShown(new and true or false)
        b.text:SetText("")
        setWidth(b, new and 20 or 1) -- nothing to show without mail
    end })

-- Reputation: the watched faction (ticked in the game's reputation pane), colored by standing.
IB.RegisterBlock("reputation", { title = L["Reputation"], zone = "off", order = 4, events = { "UPDATE_FACTION" }, tick = true,
    build = function(p)
        local b = textButton(p)
        tooltip(b, function()
            local w = CW.Rep and CW.Rep.Watched()
            if w then CW.Rep.Tooltip(w) else GameTooltip:SetText(L["Reputation"]); GameTooltip:AddLine(L["No faction watched"], 0.6, 0.6, 0.6) end
        end)
        return b
    end,
    update = function(b)
        local w = CW.Rep and CW.Rep.Watched()
        if not w then b.text:SetText(""); setWidth(b, 1); return end
        local r, g, bl = CW.Rep.Color(w.standing)
        b.text:SetTextColor(r, g, bl) -- hover resets it to "text"; the tick restores it
        setText(b, format("%s %d%%", w.name, CW.Rep.Pct(w)), 110)
    end })

----------------------------------------------------------------------
-- Module
----------------------------------------------------------------------
local ZONE_CHOICES = { { "off", L["Hidden"] }, { "left", L["Left"] }, { "center", L["Center"] }, { "right", L["Right"] } }

local defaults = { position = "bottom", height = 28, showBackground = true, opacity = 85,
    hideBlizzMicro = false, hideBlizzBags = false, clock24 = true, clockServer = false, sysFps = true, sysPing = true, sysMem = false, bagDock = true, gap = 10, separators = false, profIcons = false }
for _, m in ipairs(MICRO) do defaults["micro_" .. m[1]] = true end
local options = {
    { key = "position", basic = true, group = L["Bar"], type = "choice", label = L["Position"], hint = L["Show the bar at the top or at the bottom of the screen."],
      choices = { { "bottom", L["Bottom"] }, { "top", L["Top"] } } },
    { key = "height", basic = true, group = L["Bar"], type = "number", min = 20, max = 48, step = 2, label = L["Bar height"], hint = L["Height of the bar in pixels."] },
    { key = "gap", group = L["Bar"], type = "number", min = 2, max = 40, step = 2, label = L["Spacing between elements"], hint = L["Space between two blocks of the bar, in pixels."] },
    { key = "separators", group = L["Bar"], type = "check", label = L["Show separators"], hint = L["A thin line between two blocks."] },
    { key = "showBackground", basic = true, group = L["Bar"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text and the bar, without panel or border."] },
    { key = "opacity", basic = true, group = L["Bar"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget backgrounds (not the text or the bar)."] },
    { key = "hideBlizzMicro", basic = true, group = L["Blizzard interface"], type = "check", label = L["Remove the Blizzard micro menu"], hint = L["Hides the game's own micro menu; the Micro menu block of this bar replaces it."] },
    { key = "hideBlizzBags", basic = true, group = L["Blizzard interface"], type = "check", label = L["Remove the Blizzard bag bar"], hint = L["Hides the game's own bag buttons; bags still open with their key bindings and the Bags block."] },
    { key = "clock24", basic = true, group = L["Clock"], type = "check", label = L["24-hour clock"], hint = L["Show the time as 14:05 instead of 2:05 PM."] },
    { key = "bagDock", group = L["Blizzard interface"], type = "check", label = L["Show the bag slots under open bags"], hint = L["With the game's bag bar removed, a small bar with the bag slots appears under your open bags so you can still swap bags."] },
    { key = "sysFps", basic = true, group = L["System"], type = "check", label = L["Show the frame rate"], hint = L["Frames per second, colored by how smooth it is."] },
    { key = "sysPing", group = L["System"], type = "check", label = L["Show the latency"], hint = L["Your latency to the realm (home); the tooltip also gives the world latency and bandwidth."] },
    { key = "sysMem", group = L["System"], type = "check", label = L["Show the add-on memory"], hint = L["Memory used by your add-ons; measured each time, so it costs a little."] },
    { key = "profIcons", group = L["Professions"], type = "check", label = L["Show profession icons"], hint = L["Show an icon instead of the profession name."] },
    { key = "clockServer", group = L["Clock"], type = "check", label = L["Server time"], hint = L["The clock shows the realm time instead of your local time."] },
}
local events = {}
for _, b in ipairs(blocks) do
    defaults[b.id .. "_zone"], defaults[b.id .. "_order"] = b.zone, b.order
    for _, ev in ipairs(b.events or {}) do events[ev] = true end
end
-- which buttons the micro menu shows
for _, m in ipairs(MICRO) do
    options[#options + 1] = { key = "micro_" .. m[1], group = L["Micro menu"], type = "check", label = m[3],
        hint = L["Show this button in the micro menu (only if the game has it)."] }
end

local M = CW.Modules.Register("InfoBar", {
    category = "interface",
    subpages = {
        { title = L["Blocks"], icon = "list", extra = true, groups = {}, desc = L["Drag the blocks to place them on the bar: left, centre, right, or hidden."] },
        { title = L["Micro menu"], icon = "list", groups = { L["Micro menu"] }, desc = L["Which buttons of the micro menu to show."] },
    },
    title = L["Information bar"],
    desc = L["A bar at the top or bottom of the screen with bags, micro menu, money, clock and professions, in the order you choose."],
    icon = "list",
    default = false,
    defaults = defaults,
    options = options,
})
IB.mod = M

----------------------------------------------------------------------
-- Settings > Blocks: drag the blocks between the zones of the bar
----------------------------------------------------------------------
local CHIP_W, CHIP_H, CHIP_GAP, LANE_PAD = 128, 26, 6, 8

M.def.extra = function(B, m)
    local db = m.db
    local lanes, ghost, drag, update = {}, nil, nil, nil
    local function changed() m:OnOption(); update() end

    B:section(L["Place the blocks"])
    B:row(L["Drag to arrange"], L["Drop a block in a zone to show it there, between two blocks to order it, or in Hidden to remove it from the bar."], function(rw)
        local reset = Theme.CreateButton(rw, 150, 22, L["Default placement"])
        reset:SetPoint("RIGHT", 0, 0)
        reset:SetScript("OnClick", function()
            for _, b in ipairs(blocks) do db[b.id .. "_zone"], db[b.id .. "_order"] = b.zone, b.order end
            changed()
        end)
        return reset
    end, 170)
    local startY = B.y

    ghost = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    ghost:SetSize(CHIP_W, CHIP_H)
    ghost:SetFrameStrata("TOOLTIP")
    Theme.Surface(ghost, "bgRow", "gold")
    ghost.text = Theme.CreateFontString(ghost, 12, "goldBright")
    ghost.text:SetPoint("CENTER")
    ghost:Hide()

    local marker = B.frame:CreateTexture(nil, "OVERLAY")
    marker:SetColorTexture(Theme.Color("goldBright"))
    marker:SetSize(3, CHIP_H)
    marker:Hide()

    local function lanePoint(lane, i, per)
        return LANE_PAD + ((i - 1) % per) * (CHIP_W + CHIP_GAP), -LANE_PAD - math.floor((i - 1) / per) * (CHIP_H + CHIP_GAP)
    end
    local function perRow(lane)
        local w = lane:GetWidth() or 0
        if w < 100 then w = 440 end
        return math.max(1, math.floor((w - LANE_PAD * 2 + CHIP_GAP) / (CHIP_W + CHIP_GAP)))
    end

    -- where would the dragged block land: the lane under the cursor and the index among that lane's other blocks
    local function target()
        local x, y = GetCursorPosition()
        for _, lane in ipairs(lanes) do
            local l, b, w, h = lane:GetRect()
            local s = lane:GetEffectiveScale()
            if l and x / s >= l and x / s <= l + w and y / s >= b and y / s <= b + h then
                local idx = 1
                for _, chip in ipairs(lane.chips) do
                    if chip.id ~= drag then
                        local cl, cb, cw, ch = chip:GetRect()
                        if cl and (y / s < cb or (y / s <= cb + ch and x / s > cl + cw / 2)) then idx = idx + 1 end
                    end
                end
                return lane, idx
            end
        end
    end

    local function showMarker(lane, idx)
        marker:Hide()
        if not lane then return end
        local others = {}
        for _, chip in ipairs(lane.chips) do if chip.id ~= drag then others[#others + 1] = chip end end
        local per, i = perRow(lane), math.min(idx, #others + 1)
        marker:ClearAllPoints()
        local x, y = lanePoint(lane, i, per)
        -- the others are drawn in place (the dragged one is only dimmed), so the slot is between two of their positions
        local ref = others[i] or others[#others]
        if ref then
            local point = others[i] and "RIGHT" or "LEFT"
            marker:SetPoint(point, ref, others[i] and "LEFT" or "RIGHT", others[i] and -2 or 2, 0)
        else
            marker:SetPoint("TOPLEFT", lane, "TOPLEFT", x, y)
        end
        marker:Show()
    end

    local function onUpdate()
        if not drag then return end
        local x, y = GetCursorPosition()
        local s = UIParent:GetEffectiveScale()
        ghost:ClearAllPoints()
        ghost:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s, y / s)
        local lane, idx = target()
        for _, ln in ipairs(lanes) do Theme.SetBorderColor(ln, ln == lane and "gold" or "border") end
        showMarker(lane, idx)
    end

    local function buildChip(lane)
        local chip = Theme.CreateButton(lane, CHIP_W, CHIP_H, "")
        chip:RegisterForDrag("LeftButton")
        chip:HookScript("OnEnter", function(self) HUD.Highlight(m.blocks and { m.blocks[self.id] }, byId[self.id].title) end)
        chip:HookScript("OnLeave", function() if not drag then HUD.Highlight(nil) end end)
        chip:SetScript("OnDragStart", function(self)
            drag = self.id
            ghost.text:SetText(self.text:GetText())
            ghost:Show()
            self:SetAlpha(0.35)
            ghost:SetScript("OnUpdate", onUpdate)
        end)
        chip:SetScript("OnDragStop", function(self)
            local lane2, idx = target()
            drag = nil
            ghost:Hide(); ghost:SetScript("OnUpdate", nil); marker:Hide()
            HUD.Highlight(nil)
            self:SetAlpha(1)
            for _, ln in ipairs(lanes) do Theme.SetBorderColor(ln, "border") end
            if lane2 then IB.Move(db, self.id, lane2.zone, lane2.zone ~= "off" and idx or nil); changed() end
        end)
        return chip
    end

    for _, z in ipairs(ZONE_CHOICES) do
        local lane = CreateFrame("Frame", nil, B.frame, "BackdropTemplate")
        Theme.Surface(lane, "bg", "border")
        lane.zone, lane.chips = z[1], {}
        lane.title = Theme.CreateFontString(B.frame, 11, "muted")
        lane.title:SetText(CW.Upper(z[2]))
        lane.empty = Theme.CreateFontString(lane, 11, "muted")
        lane.empty:SetPoint("LEFT", LANE_PAD + 4, 0)
        lane.empty:SetText(L["Drop blocks here"])
        lanes[#lanes + 1] = lane
    end

    function update()
        local lay = IB.Layout(db)
        local placed = {}
        local y = startY - 6
        for _, lane in ipairs(lanes) do
            local list = {}
            if lane.zone == "off" then
                for _, b in ipairs(blocks) do if not ZONES[db[b.id .. "_zone"]] then list[#list + 1] = b.id end end
            else
                list = lay[lane.zone]
            end
            local per = perRow(lane)
            for i, id in ipairs(list) do
                local chip = lane.chips[i]
                if not chip then chip = buildChip(lane); lane.chips[i] = chip end
                chip.id = id
                chip.text:SetText(byId[id].title)
                chip:ClearAllPoints()
                chip:SetPoint("TOPLEFT", lane, "TOPLEFT", lanePoint(lane, i, per))
                chip:Show()
                placed[#placed + 1] = chip
            end
            for i = #list + 1, #lane.chips do lane.chips[i]:Hide() end
            lane.empty:SetShown(#list == 0)
            local h = LANE_PAD * 2 + math.max(1, math.ceil(#list / per)) * (CHIP_H + CHIP_GAP) - CHIP_GAP
            lane.title:ClearAllPoints()
            lane.title:SetPoint("TOPLEFT", 24, y)
            lane:ClearAllPoints()
            lane:SetPoint("TOPLEFT", 24, y - 16)
            lane:SetPoint("TOPRIGHT", -24, y - 16)
            lane:SetHeight(h)
            y = y - 16 - h - 10
        end
        B.y = y
        B.frame.contentHeight = -y + 24
        B.frame:SetHeight(B.frame.contentHeight)
        local st = CW.Settings
        if st and st.updateThumb then st.updateThumb() end
    end

    m.settingsRefresh = m.settingsRefresh or {}
    m.settingsRefresh[#m.settingsRefresh + 1] = update
    update()
end

----------------------------------------------------------------------
-- Blizzard frames hidden by the options
----------------------------------------------------------------------
local MICRO_FRAMES = { "MicroMenuContainer", "MicroMenu", "MicroButtonAndBagsBar" }
local BAG_FRAMES = { "BagsBar", "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot",
    "CharacterBag3Slot", "CharacterReagentBag0Slot" }
IB.MICRO_FRAMES, IB.BAG_FRAMES = MICRO_FRAMES, BAG_FRAMES

local hider = CreateFrame("Frame")
hider:Hide()
local saved = {} -- frame -> original parent

local function setHidden(names, on, target)
    for _, name in ipairs(names) do
        local fr = _G[name]
        if fr and fr.SetParent then
            -- the game menu button stays shown (alpha 0, no mouse): a click on a button under a hidden parent does not open the menu
            local keep = name == "MainMenuMicroButton" and not target
            if on then
                if not saved[fr] then
                    saved[fr] = fr:GetParent() or UIParent
                    fr:SetParent(keep and UIParent or target or hider)
                    if keep then fr:SetAlpha(0); fr:EnableMouse(false) end
                end
            elseif saved[fr] then
                fr:SetParent(saved[fr]); saved[fr] = nil
                if keep then fr:SetAlpha(1); fr:EnableMouse(true) end
            end
        end
    end
end

local function microNames()
    local all = {}
    for _, n in ipairs(MICRO_FRAMES) do all[#all + 1] = n end
    for _, n in ipairs(type(MICRO_BUTTONS) == "table" and MICRO_BUTTONS or {}) do all[#all + 1] = n end
    return all
end

-- Bag slots shown under the open bags while the game's bag bar is removed: the real bag buttons move into a small dock.
local BAG_BUTTONS = { "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "CharacterReagentBag0Slot" }
local CONTAINERS = { "ContainerFrameCombinedBags" }
for i = 1, 13 do CONTAINERS[#CONTAINERS + 1] = "ContainerFrame" .. i end
local dock

local function dockFrame()
    if dock then return dock end
    dock = CreateFrame("Frame", "TemperedWorksBagDock", UIParent) -- no background: the round icons are the design
    dock:SetFrameStrata("HIGH")
    dock:SetClampedToScreen(true)
    dock:Hide()
    return dock
end

-- Look of each bag button: round icon in a ring. Main bag big, equipped bags small, the reagent bag small, apart and blue.
local BIG, SMALL, DOCK_GAP, APART = 46, 30, 6, 16
local STYLE = {
    MainMenuBarBackpackButton = { BIG, "goldBright" },
    CharacterBag0Slot = { SMALL, "gold" }, CharacterBag1Slot = { SMALL, "gold" },
    CharacterBag2Slot = { SMALL, "gold" }, CharacterBag3Slot = { SMALL, "gold" },
    CharacterReagentBag0Slot = { SMALL, "rested", apart = true },
}

local function iconOf(btn, name)
    return btn.icon or btn.Icon or _G[name .. "IconTexture"]
end

--- Round it (mask + ring) and size it; `undo` puts the game's look back.
local function styleButton(btn, name, on)
    local st = STYLE[name]
    if on then
        if not btn.cwSaved then
            local w, h = btn:GetSize()
            btn.cwSaved = { w = w, h = h }
        end
        btn:SetSize(st[1], st[1])
        local icon = iconOf(btn, name)
        if icon and icon.AddMaskTexture and btn.CreateMaskTexture then
            if not btn.cwMask then
                btn.cwMask = btn:CreateMaskTexture()
                if btn.cwMask then
                    btn.cwMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                    btn.cwMask:SetAllPoints(btn)
                end
            end
            if btn.cwMask then
                icon:ClearAllPoints(); icon:SetAllPoints(btn)
                -- a texture takes 3 masks at most: add ours once (ApplyBlizzard runs many times)
                if not btn.cwMasked then btn.cwMasked = true; pcall(icon.AddMaskTexture, icon, btn.cwMask) end
            end
        end
        if not btn.cwRing and btn.CreateTexture then
            btn.cwRing = btn:CreateTexture(nil, "OVERLAY", nil, 7)
            if btn.cwRing then
                btn.cwRing:SetTexture(Theme.Art.bagRing)
                btn.cwRing:SetPoint("TOPLEFT", btn, "TOPLEFT", -2, 2)
                btn.cwRing:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 2, -2)
            end
        end
        if btn.cwRing then btn.cwRing:SetVertexColor(Theme.Color(st[2])); btn.cwRing:Show() end
        local nt = btn.GetNormalTexture and btn:GetNormalTexture()
        if nt and nt.SetAlpha then btn.cwNt = nt:GetAlpha(); nt:SetAlpha(0) end
        if btn.IconBorder and btn.IconBorder.SetAlpha then btn.IconBorder:SetAlpha(0) end
        -- every other texture of the button (square slot, borders) goes transparent: only the icon and our ring stay
        for _, r in ipairs({ btn:GetRegions() }) do
            if r ~= icon and r ~= btn.cwRing and r.GetObjectType and r:GetObjectType() == "Texture" then
                if r.cwA == nil then r.cwA = r:GetAlpha() end
                r:SetAlpha(0)
            end
        end
    elseif btn.cwSaved then
        btn:SetSize(btn.cwSaved.w, btn.cwSaved.h)
        local icon = iconOf(btn, name)
        if icon and btn.cwMask and btn.cwMasked and icon.RemoveMaskTexture then icon:RemoveMaskTexture(btn.cwMask); btn.cwMasked = nil end
        if btn.cwRing then btn.cwRing:Hide() end
        local nt = btn.GetNormalTexture and btn:GetNormalTexture()
        if nt and nt.SetAlpha and btn.cwNt then nt:SetAlpha(btn.cwNt) end
        if btn.IconBorder and btn.IconBorder.SetAlpha then btn.IconBorder:SetAlpha(1) end
        for _, r in ipairs({ btn:GetRegions() }) do
            if r.cwA ~= nil then r:SetAlpha(r.cwA); r.cwA = nil end
        end
        btn.cwSaved = nil
    end
end

local function layoutDock()
    local d = dockFrame()
    local x, last = 0, 0
    for i = #BAG_BUTTONS, 1, -1 do -- reversed: reagent bag, equipped bags, then the main bag at the right
        local name = BAG_BUTTONS[i]
        local b = _G[name]
        if b then
            local st = STYLE[name]
            styleButton(b, name, true)
            b:SetFrameStrata(d:GetFrameStrata()); b:SetFrameLevel(d:GetFrameLevel() + 2)
            b:ClearAllPoints(); b:SetPoint("LEFT", d, "LEFT", x, 0)
            last = st.apart and APART or DOCK_GAP
            x = x + st[1] + last
        end
    end
    d:SetSize(math.max(x - DOCK_GAP, 1), BIG)
end

local function undockStyle()
    for _, name in ipairs(BAG_BUTTONS) do
        local b = _G[name]
        if b then styleButton(b, name, false) end
    end
end

--- Show the dock under the lowest open bag, hide it when no bag is open.
function M:UpdateDock()
    if not dock then return end
    if not (self.enabled and self.db.hideBlizzBags and self.db.bagDock) then dock:Hide(); return end
    local low
    for _, name in ipairs(CONTAINERS) do
        local f = _G[name]
        if f and f:IsShown() and f:GetBottom() and (not low or f:GetBottom() < low:GetBottom()) then low = f end
    end
    if not low then dock:Hide(); return end
    if dock.under ~= low then
        dock.under = low
        dock:ClearAllPoints()
        dock:SetPoint("TOPRIGHT", low, "BOTTOMRIGHT", 0, -4)
    end
    dock:Show()
end
M:Every(0.2, function(self) self:UpdateDock() end)

--- Reparenting is not allowed in combat: wait for PLAYER_REGEN_ENABLED.
function M:ApplyBlizzard()
    if InCombatLockdown and InCombatLockdown() then self.pendingBlizz = true; return end
    self.pendingBlizz = nil
    setHidden(microNames(), self.enabled and self.db.hideBlizzMicro)
    local hide = self.enabled and self.db.hideBlizzBags
    local dockOn = hide and self.db.bagDock
    setHidden(BAG_FRAMES, hide and not dockOn)
    if dockOn then
        setHidden(BAG_FRAMES, false)
        setHidden({ "BagsBar" }, true)                 -- the game's container stays out of sight...
        setHidden(BAG_BUTTONS, true, dockFrame())      -- ...its buttons move into the dock
        layoutDock()
    else
        undockStyle()
    end
    self:UpdateDock()
end

M:On("PLAYER_REGEN_ENABLED", function(self)
    if self.pendingBlizz then self:ApplyBlizzard() end
    if self.pendingLayout then self.pendingLayout = nil; self:Update(); self:Layout() end
end)
M:On("PLAYER_ENTERING_WORLD", function(self) self:ApplyBlizzard() end) -- the game may re-parent its bars on a loading screen

----------------------------------------------------------------------
-- Bar
----------------------------------------------------------------------
local PAD = 10

function M:Build()
    if self.frame then return end
    local f = HUD.Create("infobar", { w = 800, h = self.db.height, point = "BOTTOM", fixed = true, panel = false })
    f:SetFrameStrata("BACKGROUND")
    -- flat fill and one hairline on the edge facing the screen: no rounded corners, no border on the other sides
    f.cwFill = f:CreateTexture(nil, "BACKGROUND")
    f.cwFill:SetAllPoints()
    f.cwLine = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    f.cwLine:SetHeight(1)
    self.frame = f
    self.blocks = {}
    self.seps = {}
    for _, b in ipairs(blocks) do
        local fr = b.build(f)
        fr:SetHeight(self.db.height - 4)
        fr:Hide()
        self.blocks[b.id] = fr
    end
end

function M:Layout()
    local f = self.frame
    if not f then return end
    -- the micro buttons are secure: nothing they hang on may move in combat
    if InCombatLockdown and InCombatLockdown() then self.pendingLayout = true; return end
    local lay = IB.Layout(self.db)
    local placed = {}
    local function width(id) return self.blocks[id]:GetWidth() end
    local function put(id, point, rel, x)
        local fr = self.blocks[id]
        placed[id] = true
        fr:ClearAllPoints()
        fr:SetPoint(point, f, rel, x, 0)
        fr:Show()
    end
    -- empty blocks (width 1: no mail, nothing to repair...) take no space; a separator sits in the gap between two others
    local seps, nsep = self.seps, 0
    local function sep(point, rel, x)
        if not self.db.separators then return end
        nsep = nsep + 1
        local t = seps[nsep]
        if not t then
            t = f:CreateTexture(nil, "ARTWORK")
            t:SetWidth(1)
            seps[nsep] = t
        end
        t:SetColorTexture(Theme.Color("gold"))
        t:SetAlpha(0.6)
        t:SetHeight(math.max(8, self.db.height * 0.5))
        t:ClearAllPoints()
        t:SetPoint("CENTER", f, rel, x, 0)
        t:Show()
    end
    local function live(list)
        local out = {}
        for _, id in ipairs(list) do if width(id) > 1 then out[#out + 1] = id end end
        return out
    end
    local left, center, right = live(lay.left), live(lay.center), live(lay.right)
    for _, id in ipairs(lay.left) do if width(id) <= 1 then put(id, "LEFT", "LEFT", PAD) end end
    for _, id in ipairs(lay.center) do if width(id) <= 1 then put(id, "LEFT", "CENTER", 0) end end
    for _, id in ipairs(lay.right) do if width(id) <= 1 then put(id, "RIGHT", "RIGHT", -PAD) end end
    local x = PAD
    for i, id in ipairs(left) do
        put(id, "LEFT", "LEFT", x); x = x + width(id) + GAP
        if i < #left then sep("LEFT", "LEFT", x - GAP / 2) end
    end
    x = PAD
    for i = #right, 1, -1 do
        local id = right[i]
        put(id, "RIGHT", "RIGHT", -x); x = x + width(id) + GAP
        if i > 1 then sep("RIGHT", "RIGHT", -(x - GAP / 2)) end
    end
    local total = -GAP
    for _, id in ipairs(center) do total = total + width(id) + GAP end
    x = -total / 2
    for i, id in ipairs(center) do
        put(id, "LEFT", "CENTER", x); x = x + width(id) + GAP
        if i < #center then sep("CENTER", "CENTER", x - GAP / 2) end
    end
    for i = nsep + 1, #seps do seps[i]:Hide() end
    for id, fr in pairs(self.blocks) do if not placed[id] then fr:Hide() end end
end

--- Refresh the blocks (only the ticking ones with `tickOnly`); re-lay out when a block changed size.
function M:Update(tickOnly)
    if not self.frame then return end
    IB.dirty = false
    for _, b in ipairs(blocks) do
        if not tickOnly or b.tick then
            local ok, err = pcall(b.update, self.blocks[b.id])
            if not ok then geterrorhandler()(err) end
        end
    end
    if IB.dirty then self:Layout() end
end

function M:Apply()
    local f = self.frame
    if not f then return end
    local top = self.db.position == "top"
    local edge = top and "TOP" or "BOTTOM"
    if GAP ~= (self.db.gap or 10) then -- spacing changed: blocks that chain their buttons measure themselves again
        GAP = self.db.gap or 10
        for _, fr in pairs(self.blocks) do fr.laidOut = nil end
    end
    f:SetHeight(self.db.height)
    f:ClearAllPoints()
    f:SetPoint(edge .. "LEFT", UIParent, edge .. "LEFT", 0, 0)
    f:SetPoint(edge .. "RIGHT", UIParent, edge .. "RIGHT", 0, 0)
    for _, fr in pairs(self.blocks) do fr:SetHeight(self.db.height - 4) end
    local on = self.db.showBackground ~= false
    local r, g, b = Theme.Color("bg")
    f.cwFill:SetColorTexture(r, g, b, (self.db.opacity or 85) / 100)
    f.cwFill:SetShown(on)
    f.cwLine:SetColorTexture(Theme.Color("gold"))
    f.cwLine:ClearAllPoints()
    local lineEdge = top and "BOTTOM" or "TOP" -- the edge that faces the middle of the screen
    f.cwLine:SetPoint(lineEdge .. "LEFT", f, lineEdge .. "LEFT", 0, 0)
    f.cwLine:SetPoint(lineEdge .. "RIGHT", f, lineEdge .. "RIGHT", 0, 0)
    f.cwLine:SetShown(on)
    f:SetShown(self.enabled)
    self:Update()
    self:Layout()
    self:ApplyBlizzard()
end
M.OnOption = M.Apply

function M:OnEnable()
    self:Build()
    self:Apply()
end

function M:OnDisable()
    if self.frame then self.frame:Hide() end
    self:ApplyBlizzard() -- puts the Blizzard bars back
end

for ev in pairs(events) do M:On(ev, function(self) self:Update() end) end
M:Every(1, function(self) self:Update(true) end)

--- /tw infobar: which Blizzard frames this client has (to adjust the lists above for Forever).
--- /tw infobar glow: what each "unspent points" probe answers on this client (to wire the talent / heritage glows).
local function glowReport(say)
    say("talents:")
    for _, p in ipairs(talentProbes()) do say("  " .. p[1] .. " = " .. tostring(p[2]())) end
    say("heritage (getters found by name):")
    for _, p in ipairs(heritageProbes()) do say("  " .. p[1] .. " = " .. tostring(p[2]())) end
    local names = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and (type(v) == "function" or type(v) == "table") then
            local l = k:lower()
            if l:find("heritage", 1, true) or l:find("legacy", 1, true) then names[#names + 1] = k end
        end
    end
    table.sort(names)
    say("globals mentioning heritage/legacy: " .. (#names > 0 and table.concat(names, ", ", 1, math.min(#names, 40)) or "none"))
end

CW.Modules.RegisterCommand(M, "infobar", function(_, sub, _, say)
    if sub == "glow" then glowReport(say); return end
    for _, name in ipairs(microNames()) do say(name .. ": " .. (_G[name] and "found" or "absent")) end
    for _, name in ipairs(BAG_FRAMES) do say(name .. ": " .. (_G[name] and "found" or "absent")) end
    for _, m in ipairs(MICRO) do say(m[1] .. ": " .. (microTarget(m) or "absent") .. "  (tried " .. table.concat(m[4], ", ") .. ")") end
    if type(MICRO_BUTTONS) == "table" then say("MICRO_BUTTONS: " .. table.concat(MICRO_BUTTONS, ", ")) end
end)
