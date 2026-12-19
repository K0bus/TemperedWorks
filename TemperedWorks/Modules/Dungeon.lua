local ADDON_NAME, CW = ...
local L = CW.L

-- Dungeon tracker: from the first combat inside a 5-player dungeon, counts the XP, the gold looted and the value
-- of the items you loot (auction value, vendor price when unpriced), with per-hour rates. A widget shows the run live, a toast summarises it when you leave, `/tw dungeon` prints it.
local Theme = CW.Theme
local format, floor, max = string.format, math.floor, math.max

local D = CW.Modules.Register("Dungeon", {
    category = "world",
    title = L["Dungeon tracker"],
    desc = L["XP and gold earned in a dungeon, counted from the first combat, with hourly rates and a summary when you leave."],
    icon = "coin_gold",
    defaults = { showWidget = true, inTracker = true, summary = true, showBackground = true, opacity = 85 },
    options = {
        { key = "showWidget", basic = true, group = L["Widget"], type = "check", label = L["Show the dungeon widget"], hint = L["XP and gold of the current run, on screen."] },
        { key = "inTracker", basic = true, group = L["Widget"], type = "check", label = L["Put the run in the quest tracker"], hint = L["XP, gold and items of the run become a section of the own quest tracker instead of a separate widget."] },
        { key = "summary", basic = true, group = L["Widget"], type = "check", label = L["Summary when leaving"], hint = L["A notification with the totals when you leave the dungeon."] },
        { key = "showBackground", group = L["Appearance"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text, without panel or border."] },
        { key = "opacity", group = L["Appearance"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget background (not the text)."] },
    },
})

local function fmtNum(n)
    local out = tostring(floor((n or 0) + 0.5)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (out:gsub("^ ", ""))
end

local function fmtDuration(sec)
    sec = floor(sec or 0)
    return format("%d:%02d", floor(sec / 60), sec % 60)
end

local function money(c) return CW.Loot and CW.Loot.Money and CW.Loot.Money(c) or tostring(c) end

----------------------------------------------------------------------
-- Pure logic (no game calls: tested offline). The run lives in mod.cdb.run so it survives a /reload.
----------------------------------------------------------------------
--- Begin a run on the first combat. `id` is the instance id, `xp, xpMax` the current XP reading.
function D:Begin(id, name, now, xp, xpMax)
    self.cdb.run = { id = id, name = name, start = now, xp = 0, gold = 0, items = 0, lastXP = xp, lastMax = xpMax }
    -- a new run of the same dungeon starts with a clean boss list (kills and kill times of the previous run are stale)
    local J = CW.Modules.Get and CW.Modules.Get("Journal")
    if J and J.cdb and J.cdb.kills and id then J.cdb.kills[id] = nil end
end

function D:Run() return self.cdb.run end

--- Pure: the instance copy a creature GUID belongs to ("Creature-0-server-map-zoneUID-npc-spawn"): every copy
--- of a dungeon (each reset) has its own zoneUID, the map id alone cannot tell two runs apart. Nil for players and
--- objects, and for a secret GUID (Forever hides unit identity in some states: seen in game on nameplates, 1.181.6).
function D.CopyOf(guid)
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then return nil end
    local kind, map, zone = guid:match("^(%a+)%-[^-]*%-[^-]*%-([^-]*)%-([^-]*)%-")
    if (kind == "Creature" or kind == "Vehicle") and zone and zone ~= "0" then return map .. ":" .. zone end
    return nil
end

--- A creature of the copy `copy` was seen in the dungeon. The first one names the run's copy; one of another copy
--- means the dungeon was reset: the old run ends (returns true) and the next combat starts a new one.
function D:SeeCopy(copy)
    if not copy then return false end
    self.copy = copy
    local r = self.cdb.run
    if not r then return false end
    if not r.copy then r.copy = copy; return false end
    return r.copy ~= copy
end

--- New XP reading: a drop means a level-up (the rest of the old bar plus the new XP).
function D:AddXP(xp, xpMax)
    local r = self.cdb.run
    if not (r and r.start) then return 0 end
    local gain = xp - r.lastXP
    if gain < 0 then gain = (r.lastMax - r.lastXP) + xp end
    r.lastXP, r.lastMax = xp, xpMax
    r.xp = r.xp + max(gain, 0)
    return gain
end

function D:AddGold(copper)
    local r = self.cdb.run
    if r and r.start and copper then r.gold = r.gold + copper end
end

--- Value of one looted item stack, in copper (auction value, else vendor price).
function D:AddItem(value, count)
    local r = self.cdb.run
    if r and r.start and value then r.items = (r.items or 0) + value * (count or 1) end
end

--- Totals and per-hour rates. The first minute counts as a minute so an early drop does not read as a huge rate.
function D:Summary(now)
    local r = self.cdb.run
    if not (r and r.start) then return nil end
    local dur = max(now - r.start, 0)
    local hours = max(dur, 60) / 3600
    return { name = r.name, duration = dur, xp = r.xp, gold = r.gold, items = r.items or 0, xpRate = r.xp / hours, goldRate = r.gold / hours, itemsRate = (r.items or 0) / hours }
end

----------------------------------------------------------------------
-- Game glue
----------------------------------------------------------------------
local function inDungeon()
    local inside, kind = IsInInstance()
    if not (inside and kind == "party") then return false end
    local name, _, _, _, _, _, _, id = GetInstanceInfo()
    return true, id, name
end

local function xpNow() return UnitXP("player") or 0, UnitXPMax("player") or 1 end

function D:Finish()
    local s = self:Summary(time())
    if not s then return end
    self.cdb.last, self.cdb.run = s, nil
    if self.db.summary and s.xp + s.gold > 0 then
        CW.Toast.Show({ key = "dungeon-run", title = format(L["%s finished"], s.name or L["Dungeon"]), duration = 12,
            text = format(L["%s XP, %s + %s items in %s"], fmtNum(s.xp), money(s.gold), money(s.items), fmtDuration(s.duration)) })
    end
end

D:On("PLAYER_REGEN_DISABLED", function(self)
    local inside, id, name = inDungeon()
    if inside and not self.cdb.run then self:Begin(id, name, time(), xpNow()); self.cdb.run.copy = self.copy end
    self:Update()
end)

-- Creatures seen in the dungeon name its copy (nameplates, target, mouseover: no combat log needed).
local function look(self, unit)
    if not (unit and UnitGUID and inDungeon()) then return end
    if self:SeeCopy(D.CopyOf(UnitGUID(unit))) then
        self:Finish()
        local J = CW.Modules.Get and CW.Modules.Get("Journal")
        local _, id = inDungeon()
        if J and J.cdb and J.cdb.kills and id then J.cdb.kills[id] = nil end -- the boss list of the old copy is stale
        if CW.QuestTracker and CW.QuestTracker.List and CW.QuestTracker.List.Refresh then CW.QuestTracker.List.Refresh() end
    end
end
D:On("NAME_PLATE_UNIT_ADDED", function(self, _, unit) look(self, unit) end)
D:On("PLAYER_TARGET_CHANGED", function(self) look(self, "target") end)
D:On("UPDATE_MOUSEOVER_UNIT", function(self) look(self, "mouseover") end)

D:On("PLAYER_XP_UPDATE", function(self) self:AddXP(xpNow()); self:Update() end)

D:On("CHAT_MSG_LOOT", function(self, _, msg)
    local Loot = CW.Loot
    if not (Loot and self.cdb.run) then return end
    local link, count = Loot.ParseItem(msg)
    if link then
        local e = Loot.ItemInfo(link, count)
        self:AddItem(e.value or e.vendor, e.count)
        self:Update()
    end
end)

D:On("CHAT_MSG_MONEY", function(self, _, msg)
    if CW.Loot and CW.Loot.ParseMoney then self:AddGold(CW.Loot.ParseMoney(msg)) end
    self:Update()
end)

-- Leaving the dungeon (or entering another one) ends the run; a /reload inside the same dungeon keeps it, and so
-- does leaving it dead (released at the graveyard, the corpse run brings you back in). A reset dungeon is told
-- apart by its creatures (SeeCopy). Coming back to life outside (spirit healer) ends the run.
D:On("PLAYER_ENTERING_WORLD", function(self)
    self.copy = nil
    local run = self.cdb.run
    local inside, id = inDungeon()
    if run and inside and id ~= run.id then self:Finish()
    elseif run and not inside then
        if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then run.away = true else self:Finish() end
    elseif run then run.away = nil end
    self:Update()
end)

local function revived(self)
    local run = self.cdb.run
    -- PLAYER_ALIVE also fires on release (alive as a ghost): only a real return to life counts
    if run and run.away and not inDungeon() and not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then self:Finish(); self:Update() end
end
D:On("PLAYER_UNGHOST", revived)
D:On("PLAYER_ALIVE", revived)

function D:OnEnable() self:BuildWidget(); self:ApplyOptions() end
function D:OnDisable() if self.frame then self.frame:Hide() end end

function D:BuildWidget()
    if self.frame then return end
    local f = CW.HUD.Create("dungeon", { w = 310, h = 92, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -30, y = -300, label = L["Dungeon tracker"] })
    f.title = Theme.CreateFontString(f, 12, "text")
    f.title:SetPoint("TOPLEFT", 12, -8)
    f.title:SetPoint("RIGHT", f, "RIGHT", -12, 0)
    f.title:SetJustifyH("LEFT"); f.title:SetWordWrap(false)
    -- grid: label | total | per hour; each cell has its own column so nothing overlaps
    local function cell(row, point, x, w, color, justify)
        local fs = Theme.CreateFontString(f, 12, color)
        fs:SetPoint(point, f, "TOPLEFT", x, -(26 + row * 16))
        fs:SetWidth(w); fs:SetJustifyH(justify); fs:SetWordWrap(false)
        return fs
    end
    f.hdrTotal = cell(0, "TOPLEFT", 74, 108, "muted", "RIGHT"); f.hdrTotal:SetText(L["Total"])
    f.hdrRate = cell(0, "TOPLEFT", 190, 108, "muted", "RIGHT"); f.hdrRate:SetText(L["Per hour"])
    f.rows = {}
    for r, name in ipairs({ L["XP"], L["Gold"], L["Items"] }) do
        local label = cell(r, "TOPLEFT", 12, 60, "muted", "LEFT"); label:SetText(name)
        f.rows[r] = {
            total = cell(r, "TOPLEFT", 74, 108, r == 1 and "goldBright" or "text", "RIGHT"),
            rate = cell(r, "TOPLEFT", 190, 108, "text", "RIGHT"),
        }
    end
    self.frame = f
end

local function integrated()
    local qm = CW.QuestTracker.mod
    return D.db.inTracker and qm.enabled and qm.db.custom
end

--- Timer text and gain rows for the quest tracker section (nil without a run); the section itself is built in JournalBosses.lua.
function D.TrackerParts()
    local s = D.enabled and D.db.showWidget and integrated() and D:Summary(time())
    if not s then return nil end
    local function rate(c) return money(floor(c / 100) * 100) end -- the tracker is narrow: hourly rates without the copper
    return s.name, fmtDuration(s.duration), {
        { name = format("%s: %s (%s/h)", L["XP"], fmtNum(s.xp), fmtNum(s.xpRate)), sub = true },
        { name = format("%s: %s (%s/h)", L["Gold"], money(s.gold), rate(s.goldRate)), sub = true },
        { name = format("%s: %s (%s/h)", L["Items"], money(s.items), rate(s.itemsRate)), sub = true },
    }
end

function D:Update()
    local f = self.frame
    if not f then return end
    local s = self.enabled and self.db.showWidget and not integrated() and self:Summary(time())
    f:SetShown(s and true or false)
    if not s then return end
    f.title:SetText(format("%s  %s", s.name or L["Dungeon"], fmtDuration(s.duration)))
    local r = f.rows
    r[1].total:SetText(fmtNum(s.xp)); r[1].rate:SetText(fmtNum(s.xpRate))
    r[2].total:SetText(money(s.gold)); r[2].rate:SetText(money(s.goldRate))
    r[3].total:SetText(money(s.items)); r[3].rate:SetText(money(s.itemsRate))
end

-- The tracker section moves with time and totals: its own list is redrawn once a second.
D:Every(1, function() local L2 = CW.QuestTracker.List; if L2 and integrated() and D:Run() then L2.Refresh() end end)

function D:ApplyOptions()
    if not self.frame then return end
    CW.HUD.SetBackground(self.frame, self.db.showBackground ~= false)
    CW.HUD.SetOpacity(self.frame, (self.db.opacity or 85) / 100)
    self:Update()
end

D.OnOption = D.ApplyOptions

D:Every(1, function(self) self:Update() end) -- the clock and the hourly rates move with time

CW.Modules.RegisterCommand(D, "dungeon", function(self, arg, _, say)
    if arg == "reset" then
        local J, r = CW.Modules.Get("Journal"), self.cdb.run
        if J and J.cdb and J.cdb.kills and r and r.id then J.cdb.kills[r.id] = nil end
        self.cdb.run = nil; self:Update(); say(L["Dungeon run reset."]) return end
    local s = self:Summary(time()) or self.cdb.last
    if not s then say(L["No dungeon run yet: it starts at your first combat in a dungeon."]) return end
    say(format(L["%s: %s XP (%s/h), %s gold (%s/h), %s items (%s/h) in %s."], s.name or L["Dungeon"], fmtNum(s.xp), fmtNum(s.xpRate),
        money(s.gold), money(s.goldRate), money(s.items), money(s.itemsRate), fmtDuration(s.duration)))
end)
