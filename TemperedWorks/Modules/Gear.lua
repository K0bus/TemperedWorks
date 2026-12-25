local ADDON_NAME, CW = ...
local L = CW.L

-- GearGap: shows what would be a direct upgrade (bags, quest rewards, vendors, quest log). Outdated worn pieces are only
-- listed in the Gear window and /tw gear list, never pushed at you.
local Theme = CW.Theme
local format, max = string.format, math.max

local G = CW.Modules.Register("Gear", {
    category = "items",
    title = L["Gear"],
    desc = L["Direct upgrades from your bags, quest rewards, quest log and vendors."],
    charDefaults = { ignored = {} },
    subpages = { -- sub-menu of the Gear entry in Settings
        { title = L["Tooltips"], icon = "list", groups = { L["Tooltips"] },
          desc = L["What item tooltips show: Pawn, TemperedWorks's upgrade and stats blocks."] },
        { title = L["Bags and detection"], icon = "pin", groups = { L["Bag upgrades"], L["Detection"] },
          desc = L["The bag upgrades widget, notifications and outdated pieces."] },
        { title = L["Pawn scales"], icon = "role_melee", extra = true, stale = function() local g = CW.Modules.Get("Gear"); return g.ScalesSig() ~= g.scalesBuilt end,
          desc = L["Which Pawn scales appear in item tooltips, the name shown for each (type it in the box), and its icon."] },
    },
    defaults = { usePawn = true, pawnScale = "all", scaleRoles = {}, scaleHidden = {}, scaleNames = {}, lootSort = "total", lootScale = "all", tooltipMode = "both", tooltipShow = "up", statsMode = "both", tooltipCompare = "auto", bagWidget = true, bagPrefOnly = false, bagToast = true, offSpecArrow = true, focus = "auto", questAdvice = true, vendorMark = true, lateBy = 8, alertOnLevel = true, showBackground = true, opacity = 85 },
    options = {
        { key = "usePawn", basic = true, group = L["Comparison"], type = "check", label = L["Use Pawn when installed"],
          hint = L["With the Pawn addon, upgrades come from your Pawn scales (shown as a percentage) instead of the built-in score."] },
        { key = "tooltipMode", basic = true, group = L["Tooltips"], type = "choice", label = L["Item tooltip content"],
          hint = L["What item tooltips show: Pawn's own lines, TemperedWorks's upgrade block, both, or nothing."],
          choices = { { "both", L["Pawn and TemperedWorks"] }, { "pawn", L["Pawn only"] }, { "ours", L["TemperedWorks only"] }, { "none", L["Nothing"] } } },
        { key = "statsMode", group = L["Tooltips"], type = "choice", label = L["Item stats"],
          hint = L["What item tooltips show for stats: the game's own lines, TemperedWorks's block with icons, or both."],
          choices = { { "vanilla", L["Vanilla only"] }, { "both", L["Vanilla and TemperedWorks"] }, { "addon", L["TemperedWorks only"] } } },
        { key = "tooltipCompare", group = L["Tooltips"], type = "choice", label = L["Compare stats with what you wear"],
          hint = L["Adds the gain or loss against the piece you wear in the same slot. Automatic follows the Shift key."],
          choices = { { "auto", L["With Shift"] }, { "always", L["Always"] }, { "never", L["Never"] } } },
        { key = "tooltipShow", group = L["Tooltips"], type = "choice", label = L["TemperedWorks block shows"],
          hint = L["Only the scales that see an upgrade, or every ticked scale with its gain or loss."],
          choices = { { "up", L["Upgrades only"] }, { "all", L["Upgrades and downgrades"] } } },
        { key = "focus", basic = true, group = L["Comparison"], type = "choice", label = L["Play focus"],
          hint = L["What counts as better when the Specializations module is off (it gives each talent group its own focus). Automatic uses your class default."],
          choices = { { "auto", L["Automatic"] }, { "melee", L["Melee"] }, { "caster", L["Caster"] }, { "healer", L["Healer"] },
              { "tank", L["Tank"] }, { "hunter", L["Hunter"] } } },
        { key = "questAdvice", basic = true, group = L["Comparison"], type = "check", label = L["Advise quest rewards"],
          hint = L["Mark the best reward on the quest window: the biggest upgrade for you, or the best sale price when none helps."] },
        { key = "vendorMark", basic = true, group = L["Comparison"], type = "check", label = L["Highlight upgrades at vendors"],
          hint = L["Mark vendor items that beat what you wear, and tell you how many a vendor has."] },
        { key = "bagWidget", basic = true, group = L["Bag upgrades"], type = "check", label = L["Show the bag upgrades widget"],
          hint = L["Lists the pieces in your bags that beat what you wear, so you never forget to equip one. Use its X to stop tracking a piece."] },
        { key = "bagPrefOnly", basic = true, group = L["Bag upgrades"], type = "check", label = L["Preferred scale only"],
          hint = L["The widget (and its notifications) lists only the pieces that are upgrades on your preferred Pawn scale. Without a preferred scale (Pawn scales), everything is listed. The arrows in the bags are not affected."] },
        { key = "bagToast", basic = true, group = L["Bag upgrades"], type = "check", label = L["Notify on a new bag upgrade"],
          hint = L["Notification when a piece that beats what you wear enters your bags."] },
        { key = "offSpecArrow", basic = true, group = L["Bag upgrades"], type = "check", label = L["Arrow for your other spec"],
          hint = L["A blue arrow marks the bag pieces your other talent group would wear (Specializations module, group kept)."] },
        { key = "lateBy", group = L["Detection"], type = "number", min = 2, max = 30, step = 1, label = L["Levels behind"], hint = L["A piece is outdated when its required level is at least this far below yours."] },
        { key = "alertOnLevel", group = L["Detection"], type = "check", label = L["Notify on level up"], hint = L["After you gain a level, a notification tells how many pieces in your bags beat what you wear."] },
        { key = "showBackground", basic = true, group = L["Bag upgrades"], type = "check", label = L["Show the background"], hint = L["Turn off to show only the text, without panel or border."] },
        { key = "opacity", basic = true, group = L["Bag upgrades"], type = "number", min = 20, max = 100, step = 5, label = L["Background opacity (%)"], hint = L["Opacity of the widget backgrounds (not the text or the bar)."] },
    },
})

-- Equipment slots checked: id, global name of its label. `core` slots are expected to be filled from level 10 on.
G.SLOTS = {
    { 1, "HEADSLOT", true }, { 2, "NECKSLOT" }, { 3, "SHOULDERSLOT", true }, { 15, "BACKSLOT", true },
    { 5, "CHESTSLOT", true }, { 9, "WRISTSLOT", true }, { 10, "HANDSSLOT", true }, { 6, "WAISTSLOT", true },
    { 7, "LEGSSLOT", true }, { 8, "FEETSLOT", true }, { 11, "FINGER0SLOT" }, { 12, "FINGER1SLOT" },
    { 13, "TRINKET0SLOT" }, { 14, "TRINKET1SLOT" }, { 16, "MAINHANDSLOT", true }, { 17, "SECONDARYHANDSLOT" },
    { 18, "RANGEDSLOT" },
}
local FILL_FROM = 10

local function slotLabel(name) return _G[name] or name end

--- Pure check: gap in levels for a worn piece (nil when it has no level requirement).
function G.Gap(playerLevel, reqLevel)
    if not reqLevel or reqLevel <= 0 then return nil end
    return playerLevel - reqLevel
end

--- { slot, label, name, link, req, gap, empty } for every outdated or missing piece; `pending` when item data is missing.
function G:Scan()
    local level = UnitLevel("player") or 1
    local lateBy = self.db.lateBy or 8
    local list, pending = {}, false
    if not GetInventoryItemLink then self.late, self.pending = list, false; return list end
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    for _, s in ipairs(self.SLOTS) do
        local slot, label = s[1], slotLabel(s[2])
        local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
        if link then
            local name, _, _, _, req = getInfo(link)
            if not name then
                pending = true
            else
                local gap = self.Gap(level, req)
                if gap and gap >= lateBy then
                    list[#list + 1] = { slot = slot, label = label, name = name, link = link, req = req, gap = gap }
                end
            end
        elseif s[3] and level >= FILL_FROM then
            list[#list + 1] = { slot = slot, label = label, empty = true, gap = 99 }
        end
    end
    table.sort(list, function(a, b) return a.gap > b.gap end)
    self.late, self.pending = list, pending
    return list
end

local function now() return GetTime() end

--- After a level-up: how many pieces in your bags would be a direct upgrade (nothing else is announced).
function G:Notify()
    local list = self:BagUpgrades()
    if #list == 0 then return end
    CW.Toast.Show({ key = "gear-levelup", title = L["Upgrade in your bags"], duration = 10, icon = list[1].data.icon,
        text = format(L["%d piece(s) in your bags beat what you wear."], #list) })
end

-- Pawn adds its lines through PawnUpdateTooltip(tooltipName, ...): swallow those calls on the player-facing tooltips when
-- the chosen mode hides Pawn. Pawn's private scanning tooltips ("Pawn...") are never touched.
local function hidePawnLines() return G.enabled and (G.db.tooltipMode == "ours" or G.db.tooltipMode == "none") end
local function wrapPawn()
    if G.pawnWrapped or type(PawnUpdateTooltip) ~= "function" then return end
    local orig = PawnUpdateTooltip
    PawnUpdateTooltip = function(name, ...)
        if not G.pawnSeen then
            -- Pawn caches each item's values per scale the first time it reads the item. Asked before its scale plugins
            -- (the "Forever" scales) are up, a value is cached as 0 for the whole session: so we never ask Pawn about
            -- an item until Pawn itself has started serving tooltips.
            G.pawnSeen = true
            if C_Timer then C_Timer.After(0.2, function() if G.enabled then G.ClearLoot(); G:Rescan(); if CW.GearView and CW.GearView.Refresh then CW.GearView:Refresh() end end end) end
        end
        if hidePawnLines() and not (type(name) == "string" and name:find("^Pawn")) then return end
        return orig(name, ...)
    end
    G.pawnWrapped = true
end

function G:OnInit()
    if self.db.tooltipUpgrade == false then self.db.tooltipMode = "pawn" end -- the old on/off switch
    self.db.tooltipUpgrade = nil
    if self.db.tooltipStats == false then self.db.statsMode = "vanilla" end -- the old on/off switch
    self.db.tooltipStats = nil
    -- 1.171.0 copied the old account focus into the active talent group; the Specs module now reads each group's spec from
    -- its talent trees, so that copy only hid the detection: undone once (a group still set to that same focus goes back
    -- to Automatic). The account focus itself stays, for when the Specs module is off.
    local S = CW.Specs
    if S and S.cdb and S.cdb.focusMigrated and not S.cdb.focusUnmigrated then
        for _, p in pairs(S.cdb.groups or {}) do
            if type(p) == "table" and p.focus and p.focus ~= "auto" and p.focus == self.db.focus then p.focus = "auto" end
        end
        S.cdb.focusUnmigrated = true
    end
end

function G:OnEnable()
    wrapPawn()
    self:ApplyOptions()
    self:Rescan()
end
function G:OnDisable() if self.bagFrame and not (InCombatLockdown and InCombatLockdown()) then self.bagFrame:Hide() end end

function G:Rescan()
    self.ForgetPawn()
    self.offTables = nil
    self:Scan()
    self:RefreshBags()
end

local function rescanSoon(self)
    if self.rescanPending or not C_Timer then return end
    self.rescanPending = true
    C_Timer.After(0.5, function()
        self.rescanPending = false
        if self.enabled then self:Rescan() end
    end)
end
G:On("PLAYER_EQUIPMENT_CHANGED", function(self, ...) G.ClearLoot(); rescanSoon(self, ...) end)
G:On("BAG_UPDATE_DELAYED", rescanSoon)
G:On("PLAYER_REGEN_ENABLED", function(self) if self.useDirty then self.useDirty = false; self:RefreshBags() end end)
G:On("PLAYER_ENTERING_WORLD", rescanSoon)
-- Ctrl shows the real gain instead of the infinity sign: redraw the item tooltip being shown
G:On("MODIFIER_STATE_CHANGED", function(self, _, key)
    if not (key and key:find("CTRL")) then return end
    local tip = GameTooltip
    if not (tip and tip.IsShown and tip:IsShown() and tip.GetItem and select(2, tip:GetItem() or nil)) then return end
    pcall(function()
        if tip.RefreshData then return tip:RefreshData() end
        local o = tip:GetOwner()
        local h = o and o.GetScript and o:GetScript("OnEnter")
        if h then h(o) end
    end)
end)
G:On("GET_ITEM_INFO_RECEIVED", function(self)
    if self.pending then rescanSoon(self) end
    if CW.GearView and CW.GearView.OnItemInfo then CW.GearView:OnItemInfo() end
end)
G:On("PLAYER_LEVEL_UP", function(self)
    if not C_Timer then return end
    C_Timer.After(1.5, function()
        if not self.enabled then return end
        G.ClearLoot()
        self:Rescan()
        if self.db.alertOnLevel then self:Notify() end
    end)
end)

function G:ApplyOptions() G.ClearLoot(); self:RefreshBags() end

-- a change of talent group, PvE/PvP context or spec settings: everything is judged again
if CW.Specs then
    CW.Specs.Listen(function()
        if not G.enabled then return end
        G.ClearLoot(); G:Rescan()
        if CW.GearView and CW.GearView.Refresh then pcall(CW.GearView.Refresh, CW.GearView) end
    end)
end
G.OnOption = G.ApplyOptions

----------------------------------------------------------------------
-- Comparison: worn piece vs what you carry
----------------------------------------------------------------------
local GS = CW.GearScore
local function playerClass() local _, c = UnitClass("player"); return c end

--- How gear is judged for a talent group (default: the active one): focus and weights of the built-in score, the Pawn
--- scales that count (nil = every scale) and the main scale, whose gain wins when it sees one. Without the Specs module:
--- the account focus and preferred scale, as before. Cheap: built again on every call, so a setting change shows at once.
function G:Judge(group)
    local S = CW.Specs
    local on = S and S.enabled
    local focus = on and S.Focus(group) or GS.Focus(playerClass(), self.db.focus or "auto")
    local j = { group = group or (on and S.Active()) or 1, focus = focus, weights = GS.Weights(focus) }
    if on then j.scales = S.Scales(j.group); j.main = S.MainScale(j.group) end
    local pref = self.db.pawnScale
    if not j.main and pref and pref ~= "all" and (not j.scales or j.scales[pref]) then j.main = pref end
    return j
end
function G:Focus(group) return self:Judge(group).focus end
--- The main scale of the active spec (nil: the best scale wins).
function G:MainScale() return self:Judge().main end

--- Is Pawn installed (and allowed)? Then it decides what an upgrade is.
function G:UsePawn()
    return (self.db.usePawn ~= false and PawnGetItemData and PawnIsItemAnUpgrade) and true or false
end

-- Role icons for Pawn scales (what the scale is for): chosen per scale in the settings.
G.ROLES = { "heal", "melee", "ranged", "tank", "fire", "bolt", "leaf", "skull", "other" }
G.ROLE_COLORS = { heal = { 0.40, 0.90, 0.50 }, ranged = { 1.00, 0.69, 0.00 }, melee = { 0.92, 0.40, 0.35 },
    tank = { 0.45, 0.65, 0.95 }, fire = { 1.00, 0.50, 0.15 }, bolt = { 0.55, 0.75, 1.00 }, leaf = { 0.45, 0.85, 0.40 },
    skull = { 0.88, 0.88, 0.88 }, other = { 0.72, 0.72, 0.72 } }
function G.RoleLabel(role)
    return ({ heal = L["Healer"], ranged = L["Ranged DPS"], melee = L["Melee DPS"], tank = L["Tank"], fire = L["Fireball"],
        bolt = L["Lightning"], leaf = L["Nature"], skull = L["Death"], other = L["Other"] })[role] or role
end
function G:RoleOf(scale) return (scale and self.db.scaleRoles[scale]) or "other" end

--- Inline icon (texture escape) of a scale's role, tinted with the role color.
function G:Badge(scale, size)
    if not scale then return "" end
    local role = self:RoleOf(scale)
    local c = self.ROLE_COLORS[role] or self.ROLE_COLORS.other
    size = size or 14
    return format("|T%s:%d:%d:0:0:32:32:0:32:0:32:%d:%d:%d|t", Theme.IconPath("role_" .. role), size, size,
        math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255))
end

--- The name shown for a scale: the player's own, else Pawn's localized name.
function G.ScaleLabel(scale)
    local label = G.db and G.db.scaleNames and G.db.scaleNames[scale]
    if label then return label end
    label = scale
    pcall(function() if PawnGetScaleLocalizedName then label = PawnGetScaleLocalizedName(scale) or scale end end)
    return label
end

--- A gain in percent. A worn piece worth almost nothing to the scale (a 2H mace for Enhancement) makes it absurd: past 999% a
--- gold infinity sign, unless `real` (Ctrl held, or a list) asks for the value itself, bounded at 9999%.
function G.PctText(pct, real)
    if pct > 999 and not real then return format("+ |T%s:14:14:0:0:32:32:0:32:0:32:255:200:40|t", Theme.IconPath("infinity")) end
    return format("%+.0f%%", math.min(pct, 9999))
end

--- Format a gain: a percentage with Pawn ("+12%", prefixed with the role icon of the scale that gave it), else points.
function G:Fmt(d, scale)
    if self:UsePawn() then
        local text = G.PctText(d, G.realValues)
        return (scale and (self:Badge(scale) .. " ") or "") .. text
    end
    return format("%+.0f", d)
end

--- Pawn scales: { { name, label } }, from Pawn itself plus the ones seen in upgrade results.
G.knownScales = {}
function G.PawnScales()
    local names, out = {}, {}
    local labels = {}
    local function add(e)
        local name, listed = e, nil
        if type(e) == "table" then name, listed = e.Name, e.IsVisible; labels[name] = e.LocalizedName end
        -- "visible" = the scales the player ticked in Pawn (not every scale Pawn lists)
        local visible = listed
        if PawnIsScaleVisible then visible = PawnIsScaleVisible(name) and true or false end -- nil means "not ticked"
        if type(name) == "string" and visible ~= false then names[name] = true end
    end
    -- Pawn's own listing (it includes the built-in scales), then its saved table
    pcall(function()
        if PawnGetAllScalesEx then for _, e in ipairs(PawnGetAllScalesEx()) do add(e) end end
    end)
    pcall(function() for name in pairs(PawnCommon and PawnCommon.Scales or {}) do add(name) end end)
    for name in pairs(G.knownScales) do names[name] = true end
    for name in pairs(names) do
        local label = labels[name] or name
        pcall(function() if not labels[name] and PawnGetScaleLocalizedName then label = PawnGetScaleLocalizedName(name) or name end end)
        out[#out + 1] = { name = name, default = label, label = (G.db and G.db.scaleNames and G.db.scaleNames[name]) or label }
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

--- The scale list as one string: the settings page is built again when it changes (a scale imported or ticked in Pawn).
function G.ScalesSig()
    local t = { (PawnGetItemData and PawnIsItemAnUpgrade) and "pawn" or "none" }
    for _, sc in ipairs(G.PawnScales()) do t[#t + 1] = sc.name end
    return table.concat(t, "\n")
end

local pawnCache = {}
--- Same item even when the two links are spelled differently (Pawn may normalise the link it reports).
local function sameItem(a, b)
    if a == b then return true end
    if not (a and b) then return false end
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local ia, ib = instant(a), instant(b)
    return ia ~= nil and ia == ib
end
--- Pawn's upgrade of `link` for one equipment slot: percent (0 when it is not an upgrade there) and the scale that gave
--- it. Pawn reports the piece each scale would replace; a slot matches when that is the piece worn there (or it is empty).
--- With a preferred scale set, that scale wins whenever it sees an upgrade; otherwise the best scale does.
--- `rescanOK` is for a tooltip the player is looking at only. Pawn computes its "best item per slot" lists lazily on the
--- first upgrade question and keeps them until the gear changes: asked at login (bags and gear not loaded yet) or for
--- pieces nobody holds, it would keep wrong lists and every Pawn value would drift. So background scans pass
--- DoNotRescan and an unanswered question is not cached.
function G:PawnDelta(link, slot, worn, rescanOK, judge)
    if not G.pawnSeen then return 0 end
    judge = judge or self:Judge()
    local ups = pawnCache[link]
    if ups == nil then
        local ok, res = pcall(function()
            local item = PawnGetItemData(link)
            return item and PawnIsItemAnUpgrade(item, not rescanOK) or false
        end)
        ups = ok and res or false
        if ups or rescanOK then pawnCache[link] = ups end
    end
    if not ups then return 0 end
    local cur = worn[slot]
    local best, bestScale = 0, nil
    local pref, only = judge.main, judge.scales -- only: the scales linked to the spec (nil = all)
    local prefPct
    for _, u in ipairs(ups) do
        if u.ScaleName then G.knownScales[u.ScaleName] = true end
        local pct = (u.PercentUpgrade or 0) * 100
        local match
        if cur then
            match = sameItem(u.ExistingItemLink, cur.data.link)
        else
            match = not u.ExistingItemLink
            if match then pct = math.max(pct, 100) end -- an empty slot: anything is an upgrade
        end
        if match and pct > 0 and (not only or only[u.ScaleName]) then
            if pct > best then best, bestScale = pct, u.ScaleName end
            if pref and u.ScaleName == pref then prefPct = pct end
        end
    end
    if prefPct then return prefPct, pref end
    return best, bestScale
end
function G.ForgetPawn() pawnCache = {} end
-- dungeon -> its summary. Emptied when what it depends on changes (worn gear, level, options, Pawn becoming ready), NOT by
-- Rescan: item-data events fire Rescan all the time while a list loads, which would restart it forever.
G.lootCache = {}
function G.ClearLoot() G.lootCache = {}; G.offTables = nil end

local statCache = {}
--- Stats of an item link (nil while the client has not loaded it).
function G.Stats(link)
    if not link then return nil end
    if statCache[link] then return statCache[link] end
    local fn = (C_Item and C_Item.GetItemStats) or GetItemStats
    local st = fn and fn(link)
    if st then statCache[link] = st end
    return st
end

--- { name, quality, req, equipLoc, armorSub, icon } for a link, or nil while not loaded.
function G.ItemData(link)
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local _, _, _, equipLoc, icon, classID, subClassID = instant(link)
    local name, _, quality, _, req = getInfo(link)
    if not name then return nil end
    return { name = name, quality = quality, req = req or 0, equipLoc = equipLoc, icon = icon,
        armorSub = classID == 4 and subClassID or nil, link = link }
end

--- Everything worn: slot -> { data, score } (pending when an item is not loaded).
function G:Worn(judge)
    local weights = (judge or self:Judge()).weights
    local out, pending = {}, false
    for _, s in ipairs(self.SLOTS) do
        local link = GetInventoryItemLink and GetInventoryItemLink("player", s[1])
        if link then
            local d, st = self.ItemData(link), self.Stats(link)
            if d and (st or self:UsePawn()) then out[s[1]] = { data = d, score = st and GS.Score(st, weights) or 0, stats = st } else pending = true end
        end
    end
    return out, pending
end

--- Links of the bag items that could be worn (deduplicated).
function G.BagLinks()
    local out, seen = {}, {}
    local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local getLink = C_Container and C_Container.GetContainerItemLink
    if not (numSlots and getLink) then return out end
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, numSlots(bag) or 0 do
            local link = getLink(bag, slot)
            if link and not seen[link] then seen[link] = true; out[#out + 1] = link end
        end
    end
    return out
end

--- Candidates from the bags for an equipment slot, best first: { data, score, delta } (delta = vs the worn piece).
function G:Candidates(slot, worn, rescanOK)
    local weights = self:Judge().weights
    local level = UnitLevel("player") or 1
    local class = playerClass()
    local cur = worn and worn[slot]
    local out = {}
    for _, link in ipairs(self.BagLinks()) do
        local d = self.ItemData(link)
        if d and d.equipLoc and d.req <= level and GS.Usable(class, d.equipLoc, d.armorSub) then
            local fits = false
            for _, sl in ipairs(GS.SlotsFor(d.equipLoc)) do if sl == slot then fits = true end end
            -- weapons are only compared with the same kind of weapon (we do not model proficiencies)
            if fits and GS.IsWeaponSlot(slot) then
                fits = cur ~= nil and cur.data.equipLoc == d.equipLoc
            end
            local st = fits and self.Stats(link)
            if fits and self:UsePawn() then
                local pd, ps = self:PawnDelta(link, slot, worn or {}, rescanOK)
                out[#out + 1] = { data = d, score = 0, delta = pd, scale = ps, ignored = self:IsIgnored(link) }
            elseif st then
                local score = GS.Score(st, weights)
                out[#out + 1] = { data = d, score = score, delta = score - (cur and cur.score or 0),
                    ignored = self:IsIgnored(link) }
            end
        end
    end
    table.sort(out, function(a, b) return a.delta > b.delta end)
    return out
end

--- Slots where a bag item beats the worn piece: slot -> best candidate.
function G:Upgrades(worn, rescanOK)
    local out = {}
    for _, s in ipairs(self.SLOTS) do
        for _, c in ipairs(self:Candidates(s[1], worn, rescanOK)) do
            if c.delta > 0.01 and not c.ignored then out[s[1]] = c; break end -- first = best (sorted)
        end
    end
    return out
end

----------------------------------------------------------------------
-- Bag upgrades: pieces to equip, with a way to stop tracking one
----------------------------------------------------------------------
local function itemIDOf(link) return link and (tonumber(link:match("item:(%d+)")) or link) end -- the link itself if it has no id

function G:IsIgnored(link)
    local id = itemIDOf(link)
    return id and self.cdb.ignored[id] and true or false
end

function G:Ignore(link)
    local id = itemIDOf(link)
    if id then self.cdb.ignored[id] = true end
    self:RefreshBags()
end

function G:ClearIgnored()
    self.cdb.ignored = {}
    self:RefreshBags()
end

--- Pieces in the bags that beat what you wear (not ignored), one entry per item, best first:
--- { link, slot, delta, data }.
function G:BagUpgrades()
    local worn = self:Worn()
    local out = {}
    -- Pawn does not answer the first questions of a batch (it builds its best-item lists then, and the answers are
    -- lost); the next pass gets real answers. So with Pawn a first pass only warms it up and its result is dropped.
    for pass = 1, self:UsePawn() and 2 or 1 do
        out = {}
        for _, link in ipairs(self.BagLinks()) do
            local delta, slot, d, scale = self:DeltaFor(link, worn) -- the same judgement as vendors and quest rewards
            if delta and delta > 0.01 and d and not self:IsIgnored(link) then
                out[#out + 1] = { link = link, slot = slot, delta = delta, data = d, scale = scale }
            end
        end
    end
    table.sort(out, function(x, y) return x.delta > y.delta end)
    return out
end

--- Value of an item for a spec's judge: the best raw Pawn value over the spec's linked scales, else the built-in score.
--- nil while it cannot be told (item not loaded, Pawn not serving values yet).
function G:SpecValue(link, j)
    if self:UsePawn() and j.scales then
        if not G.pawnSeen then return nil end
        local ok, best = pcall(function()
            local item, b = PawnGetItemData(link), nil
            if not item then return nil end
            for scale in pairs(j.scales) do
                local v = PawnGetSingleValueFromItem(item, scale)
                if v and (not b or v > b) then b = v end
            end
            return b
        end)
        return ok and best or nil
    end
    local st = self.Stats(link)
    return st and GS.Score(st, j.weights) or nil
end

-- Slots worn in pairs: rings and trinkets (their list is kept under the first slot).
local PAIRS = { [11] = { 11, 12 }, [13] = { 13, 14 } }

--- Pure: from bag candidates of one slot { { id, v } } (any order) and the values of the pieces worn there, the ones the
--- spec would put on: the best `#worn` candidates, each against the weakest worn piece left. Returns { [id] = gain }.
function G.PickLoadout(cands, wornValues)
    table.sort(cands, function(a, b) return a.v > b.v end)
    local bars = {}
    for i, v in ipairs(wornValues) do bars[i] = v or 0 end
    table.sort(bars)
    local out = {}
    for i = 1, math.min(#cands, #bars) do
        local c, bar = cands[i], bars[i]
        if c.v > bar + 0.01 then out[c.id] = { gain = c.v - bar, bar = bar } end
    end
    return out
end

--- Bag pieces another tracked spec would put on (its best piece per slot, two for rings and trinkets, when it beats what
--- you wear there for that spec): item id -> { link, group, delta }. Weapons are one list per hand whatever their kind
--- (a one-hand mace to heal, a two-hander to fight). Empty without the Specs module.
function G:OffSpecUpgrades()
    local out = {}
    for _, t in ipairs(self:OffSpecTables()) do
        for id, e in pairs(t.keep) do if not out[id] then out[id] = e end end
    end
    return out
end

--- A gain as shown: percent of the bar with Pawn (like Pawn's own upgrades), points of the built-in score without.
local function offDelta(self, gain, bar)
    if self:UsePawn() then return bar > 0 and gain / bar * 100 or 100 end
    return gain
end

--- Per non-active tracked spec: { j, keep = id -> { link, group, delta }, bars = first slot -> value a new piece must beat }.
--- The bar is the weakest piece of the spec's best loadout among what you wear and carry. Cached until the next rescan.
function G:OffSpecTables()
    local S, res = CW.Specs, {}
    local tracked = S and S.enabled and S.Tracked() or {}
    local key = table.concat(tracked, ",")
    if self.offTables and self.offKey == key then return self.offTables end
    self.offTables, self.offKey = nil, key
    if #tracked < 2 then return res end
    local links, level, class = self.BagLinks(), UnitLevel("player") or 1, playerClass()
    local complete = true
    for k = 2, #tracked do
        local j = self:Judge(tracked[k])
        local bySlot, linkOf = {}, {}
        for _, link in ipairs(links) do
            local d = self.ItemData(link)
            local first = d and d.equipLoc and GS.SlotsFor(d.equipLoc)[1]
            if first and d.req <= level and GS.Usable(class, d.equipLoc, d.armorSub) then
                local v = self:SpecValue(link, j)
                local id = itemIDOf(link)
                if v == nil then complete = false end
                if v and v > 0 and id then
                    bySlot[first] = bySlot[first] or {}
                    table.insert(bySlot[first], { id = id, v = v })
                    linkOf[id] = link
                end
            end
        end
        local t = { j = j, keep = {}, bars = {} }
        local function wornValues(slot)
            local vals = {}
            for _, ws in ipairs(PAIRS[slot] or { slot }) do
                local wl = GetInventoryItemLink and GetInventoryItemLink("player", ws)
                vals[#vals + 1] = wl and self:SpecValue(wl, j) or 0
            end
            return vals
        end
        for slot, cands in pairs(bySlot) do
            local wv = wornValues(slot)
            local picked = G.PickLoadout(cands, wv)
            for id, e in pairs(picked) do
                t.keep[id] = { link = linkOf[id], group = j.group, delta = offDelta(self, e.gain, e.bar) }
            end
            -- the loadout after the swaps: worn values, each replaced by the bag piece picked against it
            local all = {}
            for _, v in ipairs(wv) do all[#all + 1] = v end
            for _, c in ipairs(cands) do all[#all + 1] = c.v end
            table.sort(all, function(x, y) return x > y end)
            t.bars[slot] = all[#wv] or 0
        end
        t.wornValues = wornValues
        res[#res + 1] = t
    end
    if complete then self.offTables = res end -- values still loading: ask again next time
    return res
end

--- Gain of `link` for your other tracked spec(s): { group, delta, scale } of the best one, or nil. A bag piece counts when that
--- spec's best loadout takes it; any other piece (quest reward, loot) when it beats the weakest piece of that loadout.
function G:OffSpecGain(link, slack)
    local d = link and self.ItemData(link)
    local first = d and d.equipLoc and d.equipLoc ~= "" and GS.SlotsFor(d.equipLoc)[1]
    if not first then return nil end
    if d.req > (UnitLevel("player") or 1) + (slack or 0) or not GS.Usable(playerClass(), d.equipLoc, d.armorSub) then return nil end
    local id, best = itemIDOf(link), nil
    local inBags = self.FindInBags(link) ~= nil
    for _, t in ipairs(self:OffSpecTables()) do
        local e
        if inBags then
            local k = t.keep[id]
            if k then e = { group = k.group, delta = k.delta } end
        else
            local v = self:SpecValue(link, t.j)
            local bar = t.bars[first]
            if bar == nil then
                local wv = t.wornValues(first)
                table.sort(wv)
                bar = wv[1] or 0
            end
            if v and v > bar then e = { group = t.j.group, delta = offDelta(self, v - bar, bar) } end
        end
        if e and e.delta > 0.01 and (not best or e.delta > best.delta) then e.scale = t.j.main; best = e end
    end
    return best
end

--- Item ids a vendor must not take: upgrades for the active spec and the pieces another tracked spec would use.
function G:KeepIDs()
    local keep = {}
    for _, e in ipairs(self:BagUpgrades()) do local id = itemIDOf(e.link); if id then keep[id] = true end end
    for id in pairs(self:OffSpecUpgrades()) do keep[id] = true end
    return keep
end

--- Can the bag judgement be trusted? With Pawn, not before Pawn serves values (until then every gain reads 0).
function G:Ready() return not self:UsePawn() or G.pawnSeen and true or false end

local BAG_ROWS = 4

--- The bag window opens long after login: Pawn is up, no need to wait for a tooltip to start asking it.
function G:OnBagsShown()
    if self.enabled and self:UsePawn() and not self.pawnSeen then self.pawnSeen = true; G.ClearLoot(); self:Rescan() end
end

--- Is this bag item a piece to equip (what the bag window marks with an arrow)? Pawn decides when it is installed.
--- Returns nil, 1 (an upgrade), 2 (an upgrade on the preferred Pawn scale) or 3 (a piece your other tracked spec would wear).
function G:IsBagUpgrade(link)
    local up = self.enabled and link and self.bagUpLinks
    return up and (up[link] or up[itemIDOf(link)]) or nil
end

--- Where a bag item sits: bag, slot (nil when it is not in the bags).
function G.FindInBags(link)
    local numSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local getLink = C_Container and C_Container.GetContainerItemLink
    if not (numSlots and getLink) then return nil end
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, numSlots(bag) or 0 do
            if getLink(bag, slot) == link then return bag, slot end
        end
    end
end

function G:BuildBagWidget()
    if self.bagFrame then return end
    local f = CW.HUD.Create("gearbag", { w = 200, h = 70, point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -30, y = -345, label = L["Bag upgrades"] })
    f.head = Theme.CreateFontString(f, 15, "goldBright")
    f.head:SetPoint("TOPLEFT", 12, -10)
    f.rows = {}
    for i = 1, BAG_ROWS do
        local r = CreateFrame("Button", nil, f)
        r:SetHeight(34)
        r:SetPoint("TOPLEFT", 8, -36 - (i - 1) * 38)
        r:SetPoint("RIGHT", f, "RIGHT", -8, 0)
        r.icon = Theme.CreateIconFrame(r, 32)
        r.icon:SetPoint("LEFT", 0, 0)
        r.delta = Theme.CreateFontString(r, 16, "text")
        r.delta:SetPoint("LEFT", r.icon, "RIGHT", 10, 0)
        r.delta:SetPoint("RIGHT", r, "RIGHT", -28, 0)
        r.delta:SetJustifyH("LEFT")
        -- the icon is a secure button: a click equips the piece (item attribute "bag slot"); only set out of combat
        r.use = CreateFrame("Button", nil, r, "SecureActionButtonTemplate")
        r.use:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0) -- the icon and the gain: all of the row but its X
        r.use:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -26, 0)
        r.use:RegisterForClicks("AnyUp")
        r.use:SetAttribute("useOnKeyDown", false) -- act on release, as the extra button does: with the client's "on key down" setting an up-only button never fired
        r.use:SetAttribute("type1", "item")  -- left click equips
        r.use:SetAttribute("type2", "")      -- right click does nothing secure: it opens the gear window (PostClick)
        r.use.hl = r.use:CreateTexture(nil, "HIGHLIGHT")
        r.use.hl:SetAllPoints()
        r.use.hl:SetColorTexture(Theme.Color("goldDim"))
        r.use.hl:SetAlpha(0.35)
        r.use:SetFrameLevel(r:GetFrameLevel() + 3)
        r.use:SetScript("OnEnter", function() if r:GetScript("OnEnter") then r:GetScript("OnEnter")(r) end end)
        r.use:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r.use:HookScript("PostClick", function(_, button)
            if button == "RightButton" then
                if r.slot and CW.RecapView then CW.RecapView.selected = r.slot end
                if CW.GearView then CW.GearView.mode = "compare" end
                G:OpenView()
            end
        end)
        r.use:HookScript("PreClick", function() -- shift-click: link the item in the chat instead of equipping
            if IsModifiedClick and IsModifiedClick("CHATLINK") and r.link and HandleModifiedItemClick then HandleModifiedItemClick(r.link) end
        end)
        r.skip = Theme.CreateIconButton(r, 22, "x", L["Stop tracking this piece"], nil)
        r.skip:SetPoint("RIGHT", 0, 0)
        r.skip:SetScript("OnClick", function() if r.link then G:Ignore(r.link) end end)
        r:SetScript("OnClick", function()
            if r.slot and CW.RecapView then CW.RecapView.selected = r.slot end
            if CW.GearView then CW.GearView.mode = "compare" end -- opens the Recap page
            G:OpenView()
        end)
        r:SetScript("OnEnter", function(self_)
            if self_.link then
                GameTooltip:SetOwner(self_, "ANCHOR_LEFT")
                GameTooltip:SetHyperlink(self_.link)
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(Theme.Hex("muted") .. L["Click: equip - Right-click: compare"], 1, 1, 1)
                GameTooltip:Show()
            end
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f.rows[i] = r
    end
    self.bagFrame = f
end

function G:RefreshBags()
    if not self.enabled then return end
    self:BuildBagWidget()
    local f = self.bagFrame
    CW.HUD.SetBackground(f, self.db.showBackground ~= false)
    CW.HUD.SetOpacity(f, (self.db.opacity or 85) / 100)
    local all = self:BagUpgrades()
    local list = self.db.bagWidget and all or {}
    local pref = self:MainScale() or "all"
    if self.db.bagPrefOnly and self:UsePawn() and pref and pref ~= "all" then
        local only = {}
        for _, e in ipairs(list) do if e.scale == pref then only[#only + 1] = e end end
        list = only
    end
    self.bagList = list
    -- links the bag window marks with its green arrow (BagsView.lua), repainted when the set changes
    local up, sig = {}, {}
    for _, e in ipairs(all) do
        local best = (self:UsePawn() and pref and pref ~= "all" and e.scale == pref) and 2 or 1 -- 2: judged on the preferred scale
        up[e.link] = best; up[itemIDOf(e.link)] = math.max(best, up[itemIDOf(e.link)] or 0)
        sig[#sig + 1] = e.link .. best
    end
    -- pieces your other tracked spec would wear: their own arrow (3), never over an upgrade for the spec you play
    if self.db.offSpecArrow ~= false then
        for id, e in pairs(self:OffSpecUpgrades()) do
            if not up[id] then up[id] = 3; sig[#sig + 1] = tostring(id) .. "off" end
        end
    end
    table.sort(sig)
    sig = table.concat(sig, "|")
    self.bagUpLinks = up
    if sig ~= self.bagUpSig then
        self.bagUpSig = sig
        local B = CW.Bags
        if B and B.Refresh then B.Refresh("TW_UPGRADES") end
    end
    local shown = math.min(#list, BAG_ROWS)
    local locked = InCombatLockdown and InCombatLockdown()
    if locked then self.useDirty = true end -- show/hide of secure rows redone when combat ends
    f.head:SetText(format(L["%d to equip"], #list))
    for i, r in ipairs(f.rows) do
        local e = list[i]
        if e then
            r.link, r.slot = e.link, e.slot
            r.icon.tex:SetTexture(e.data.icon)
            if InCombatLockdown and InCombatLockdown() then
                self.useDirty = true -- secure attributes cannot change in combat: redone when it ends
            else
                local bag, slot = G.FindInBags(e.link)
                r.use:SetAttribute("item", bag and format("%d %d", bag, slot) or nil)
            end
            r.delta:SetText(Theme.Hex("done") .. self:Fmt(e.delta, e.scale) .. "|r")
            if not locked then r:Show() end
        elseif not locked then
            r:Hide() -- a parent of a secure button: protected in combat
        end
    end
    if not locked then
        f:SetHeight(44 + math.max(1, shown) * 38 - (shown == 0 and 38 or 0))
        f:SetShown(self.db.bagWidget and (#list > 0 or CW.HUD.editing) and true or false)
    end
    -- notify about pieces we have not seen before (not on the first scan after login)
    self.seenUp = self.seenUp or {}
    local first = not self.bagSeeded
    for _, e in ipairs(list) do
        local id = itemIDOf(e.link)
        if id and not self.seenUp[id] then
            self.seenUp[id] = true
            if not first and self.db.bagToast then
                CW.Toast.Show({ key = "gear-bag-" .. id, title = L["Upgrade in your bags"], duration = 8, icon = e.data.icon,
                    text = format(L["%s beats what you wear (%s)."], e.data.name, self:Fmt(e.delta, e.scale)) })
            end
        end
    end
    if not self.pending then self.bagSeeded = true end
end

--- Score change if `link` replaced the worn piece of its slot, with that slot. nil when it cannot be compared.
function G:DeltaFor(link, worn, slack, judge)
    local d, st = self.ItemData(link), self.Stats(link)
    local pawn = self:UsePawn()
    if not (d and (st or pawn) and d.equipLoc) then return nil, nil, d end
    if d.req > (UnitLevel("player") or 1) + (slack or 0) or not GS.Usable(playerClass(), d.equipLoc, d.armorSub) then return nil, nil, d end
    judge = judge or self:Judge()
    local score = st and GS.Score(st, judge.weights) or 0
    local best, bestSlot
    if pawn then -- Pawn judges: the best gain over the slots this piece fits
        local bestScale
        for _, slot in ipairs(GS.SlotsFor(d.equipLoc)) do
            if not GS.IsWeaponSlot(slot) or (worn[slot] and worn[slot].data.equipLoc == d.equipLoc) then
                local delta, scale = self:PawnDelta(link, slot, worn, nil, judge)
                if not best or delta > best then best, bestSlot, bestScale = delta, slot, scale end
            end
        end
        return best, bestSlot, d, bestScale
    end
    for _, slot in ipairs(GS.SlotsFor(d.equipLoc)) do
        local cur = worn[slot]
        if GS.IsWeaponSlot(slot) and not (cur and cur.data.equipLoc == d.equipLoc) then
            -- weapons only against the same kind of weapon
        else
            local delta = score - (cur and cur.score or 0)
            if not best or delta < best then best, bestSlot = delta, slot end -- rings/trinkets: replace the weaker one
        end
    end
    return best, bestSlot, d
end

--- Advice for a list of reward links: { { link, delta, slot, sell, upgrade, best, loading } }, best flagged.
function G:AdviseRewards(links)
    local worn = self:Worn()
    local out, anyLoading = {}, false
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    for i, link in ipairs(links) do
        local delta, slot, d, scale = self:DeltaFor(link, worn)
        local sell = select(11, getInfo(link)) or 0
        local loading = d == nil or (d.equipLoc and d.equipLoc ~= "" and self.Stats(link) == nil)
        if loading then anyLoading = true end
        local okOff, off = pcall(self.OffSpecGain, self, link, 0)
        out[i] = { link = link, delta = delta, slot = slot, scale = scale, sell = sell, upgrade = delta and delta > 0.01 or false, loading = loading,
            off = okOff and off or nil }
    end
    local best
    for i, e in ipairs(out) do
        if e.upgrade and (not best or e.delta > out[best].delta) then best = i end
    end
    if not best then -- nothing for the spec you play: the biggest gain for your other spec
        for i, e in ipairs(out) do
            if e.off and (not best or e.off.delta > out[best].off.delta) then best = i end
        end
        if best then out[best].offBest = true end
    end
    if not best then -- nothing helps you: take the one that sells best
        for i, e in ipairs(out) do
            if not best or e.sell > out[best].sell then best = i end
        end
        if best then out[best].sellBest = true end
    end
    if best then out[best].best = true end
    return out, anyLoading
end

local function rewardButton(i) return _G["QuestInfoItem" .. i] end

local function mark(btn)
    if btn.cwMark then return btn.cwMark end
    local m = CreateFrame("Frame", nil, btn)
    m:SetAllPoints(btn)
    m:SetFrameLevel(btn:GetFrameLevel() + 5)
    m.edge = m:CreateTexture(nil, "OVERLAY")
    m.edge:SetTexture(Theme.WHITE)
    m.edge:SetAllPoints()
    m.edge:SetVertexColor(Theme.Color("gold"))
    m.edge:SetAlpha(0.12)
    m.text = Theme.CreateFontString(m, 10, "goldBright", "OVERLAY")
    m.text:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    m.text:SetPoint("BOTTOMRIGHT", -4, 3)
    m.text:SetJustifyH("RIGHT")
    btn.cwMark = m
    return m
end

--- Mark the reward choices of the open quest window.
function G:MarkRewards()
    if not self.enabled or not self.db.questAdvice then return end
    local inLog = QuestInfoFrame and QuestInfoFrame.questLog -- the quest log previews rewards through other getters
    local getNum = inLog and GetNumQuestLogChoices or GetNumQuestChoices
    local getLink = inLog and GetQuestLogItemLink or GetQuestItemLink
    if not (getNum and getLink) then return end
    local qid = inLog and ((C_QuestLog and C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest()) or (QuestInfoFrame.questID))
    if inLog and not qid then return end
    local n = (inLog and getNum(qid, true) or (not inLog and getNum())) or 0
    for i = 1, 8 do local b = rewardButton(i); if b and b.cwMark then b.cwMark:Hide() end end
    if n < 2 then return end
    local links = {}
    for i = 1, n do links[i] = getLink("choice", i, qid) end
    for i = 1, n do if not links[i] then return end end
    local adv, loading = self:AdviseRewards(links)
    for i, e in ipairs(adv) do
        local btn = rewardButton(i)
        if btn then
            local m = mark(btn)
            local label
            local offText = e.off and (Theme.Hex("offSpec") .. format(L["%s: %s"], CW.Specs.Label(e.off.group), self:OffText(e.off)))
            if e.best and e.sellBest then label = Theme.Hex("goldBright") .. L["Best sale"]
            elseif e.best and e.offBest then label = Theme.Hex("goldBright") .. L["Best choice"] .. "\n" .. offText
            elseif e.best then label = Theme.Hex("goldBright") .. L["Best choice"] .. " " .. Theme.Hex("done") .. self:Fmt(e.delta, e.scale)
            elseif e.upgrade then label = Theme.Hex("done") .. self:Fmt(e.delta, e.scale)
            elseif e.delta and e.delta < -0.01 then label = Theme.Hex("remaining") .. self:Fmt(e.delta)
            elseif offText then label = offText
            else label = Theme.Hex("muted") .. "-" end
            if offText and e.upgrade then label = label .. "\n" .. offText end
            m.text:SetText(label)
            m.edge:SetShown(e.best and true or false)
            m:Show()
        end
    end
    if loading and C_Timer and not self.rewardRetry then
        self.rewardRetry = true
        C_Timer.After(0.6, function() self.rewardRetry = false; self:MarkRewards() end)
    end
end
G:On("QUEST_COMPLETE", function(self) if C_Timer then C_Timer.After(0.15, function() self:MarkRewards() end) end end)
G:On("QUEST_ITEM_UPDATE", function(self) self:MarkRewards() end)
-- every reward display (quest window and quest log) goes through QuestInfo_ShowRewards
if hooksecurefunc and QuestInfo_ShowRewards then hooksecurefunc("QuestInfo_ShowRewards", function() G:MarkRewards() end) end

----------------------------------------------------------------------
-- Vendors: mark the items that beat what you wear
----------------------------------------------------------------------
local PER_PAGE = MERCHANT_ITEMS_PER_PAGE or 10

local function merchantMark(btn)
    if btn.cwMark then return btn.cwMark end
    local m = CreateFrame("Frame", nil, btn)
    m:SetAllPoints(btn)
    m:SetFrameLevel(btn:GetFrameLevel() + 5)
    m.edge = m:CreateTexture(nil, "OVERLAY")
    m.edge:SetTexture(Theme.WHITE)
    m.edge:SetAllPoints()
    m.edge:SetVertexColor(Theme.Color("done"))
    m.edge:SetAlpha(0.1)
    m.text = Theme.CreateFontString(m, 11, "done", "OVERLAY")
    m.text:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    m.text:SetPoint("TOPRIGHT", -4, -3)
    m.text:SetJustifyH("RIGHT")
    btn.cwMark = m
    return m
end

--- Score gain of every vendor item that beats what you wear: index -> delta.
function G:VendorUpgrades()
    local out, n, scales = {}, 0, {}
    if not (GetMerchantNumItems and GetMerchantItemLink) then return out, 0, scales end
    local worn = self:Worn()
    for i = 1, GetMerchantNumItems() do
        local link = GetMerchantItemLink(i)
        if link then
            local delta, _, _, scale = self:DeltaFor(link, worn)
            if delta and delta > 0.01 then out[i] = delta; scales[i] = scale; n = n + 1 end
        end
    end
    return out, n, scales
end

--- Mark the vendor buttons of the visible page.
function G:MarkMerchant()
    local page = (MerchantFrame and MerchantFrame.page) or 1
    for i = 1, PER_PAGE do
        local btn = _G["MerchantItem" .. i]
        if btn and btn.cwMark then btn.cwMark:Hide() end
    end
    if not self.enabled or not self.db.vendorMark then return end
    local ups, _, scales = self:VendorUpgrades()
    for i = 1, PER_PAGE do
        local d = ups[(page - 1) * PER_PAGE + i]
        local btn = _G["MerchantItem" .. i]
        if d and btn then
            local m = merchantMark(btn)
            m.text:SetText(self:Fmt(d, scales[(page - 1) * PER_PAGE + i]))
            m:Show()
        end
    end
end

G:On("MERCHANT_SHOW", function(self)
    if not self.db.vendorMark then return end
    self:MarkMerchant()
    local _, n = self:VendorUpgrades()
    if n > 0 then
        CW.Toast.Show({ key = "gear-vendor", title = L["Better at this vendor"], duration = 8,
            text = format(L["%d item(s) here beat what you wear."], n) })
    end
end)
G:On("MERCHANT_UPDATE", function(self) self:MarkMerchant() end)
G:On("BAG_UPDATE_DELAYED", function(self) if MerchantFrame and MerchantFrame:IsShown() then self:MarkMerchant() end end)
if hooksecurefunc and MerchantFrame_UpdateMerchantInfo then
    hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function()
        if G.enabled then G:MarkMerchant() end
    end)
end

----------------------------------------------------------------------
-- Quest log: which of your current quests could bring a better piece
----------------------------------------------------------------------
--- Reward item links of a quest (choices and fixed rewards), read through whichever quest log API the client has.
--- Returns links, numChoices.
function G.QuestLinks(questID, logIndex)
    local links, numChoices = {}, 0
    -- reading a quest's rewards needs it to be the selected entry on some clients: select it, then put the old one back
    local oldSel = (C_QuestLog and C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest())
        or (GetQuestLogSelection and GetQuestLogSelection())
    if C_QuestLog and C_QuestLog.SetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, questID)
    elseif SelectQuestLogEntry and logIndex then pcall(SelectQuestLogEntry, logIndex) end
    pcall(function()
        numChoices = (GetNumQuestLogChoices and GetNumQuestLogChoices(questID, true)) or 0
        for i = 1, numChoices do
            local l = GetQuestLogItemLink and GetQuestLogItemLink("choice", i, questID)
            if l then links[#links + 1] = l end
        end
        local nr = (GetNumQuestLogRewards and GetNumQuestLogRewards(questID)) or 0
        for i = 1, nr do
            local l = GetQuestLogItemLink and GetQuestLogItemLink("reward", i, questID)
            if l then links[#links + 1] = l end
        end
    end)
    if oldSel then
        if C_QuestLog and C_QuestLog.SetSelectedQuest and C_QuestLog.GetSelectedQuest then pcall(C_QuestLog.SetSelectedQuest, oldSel)
        elseif SelectQuestLogEntry then pcall(SelectQuestLogEntry, oldSel) end
    end
    return links, numChoices
end

--- Every gain of a piece in the lists: one "icon +N%" per Pawn scale that sees an upgrade (values bounded at 9999%),
--- or the single gain with the built-in score.
function G:UpgradeText(link, delta, scale, slack, only)
    if self:UsePawn() then
        local parts = {}
        for _, e in ipairs(self:TooltipUpgrades(link, slack)) do
            if e.pct > 0.01 and (not only or e.scale == only) then parts[#parts + 1] = self:Badge(e.scale) .. " " .. G.PctText(e.pct, true) end
        end
        if #parts > 0 then return table.concat(parts, "  ") end
    end
    G.realValues = true
    local text = self:Fmt(delta, scale)
    G.realValues = nil
    return text
end

--- Current quests whose rewards include a better piece than what you wear: { questID, title, complete, link, delta, slot,
--- data, choices }, best first. `loading` is true while item data is still arriving.
function G:ScanQuests()
    local out, loading = {}, false
    local worn = self:Worn()
    local n = (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetNumQuestLogEntries()) or 0
    for i = 1, n do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and info.questID then
            local links, numChoices = self.QuestLinks(info.questID, i)
            for _, link in ipairs(links) do
                local delta, slot, d, scale = self:DeltaFor(link, worn)
                if d == nil or (d.equipLoc and d.equipLoc ~= "" and self.Stats(link) == nil) then loading = true end
                if delta and delta > 0.01 then -- every reward that beats what you wear, not only the best one
                    out[#out + 1] = { questID = info.questID, title = info.title, complete = info.isComplete and true or false,
                        link = link, delta = delta, slot = slot, data = d, scale = scale, choices = numChoices }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.complete ~= b.complete then return a.complete end -- turn-in ready first
        return a.delta > b.delta
    end)
    self.questUpgrades = out
    return out, loading
end

----------------------------------------------------------------------
-- Dungeon loot, read from our own journal (TemperedWorks_Journal, see Modules/Journal.lua)
----------------------------------------------------------------------
local LOOT_SLACK = 5 -- show pieces up to this many levels above you: what the next dungeons will bring

--- Dungeons and raids with their bosses and loot, from the journal data (only worn gear counts: weapons and armor):
--- { { name, minLevel, maxLevel, key, instId, partKey, partLabel, bosses = { { name, items = { itemID } } } } }, by level
--- (one entry per part for multi-entrance instances, see Data/Dungeons.lua; `key` = instId..":"..(partKey or "-")). Empty when the data addon is missing
--- or nothing was captured. The levels are the journal's (Group Finder ranges), which may only be known a while after login:
--- the list is kept for good once they are, else for a minute.
function G.LootInstances()
    local now = GetTime and GetTime() or 0
    if G.lootList and (G.lootFinal or now - (G.lootAt or 0) < 60) then return G.lootList end
    local J = CW.Modules.Get("Journal")
    local data = J and J.Data()
    local out = {}
    local Dg = CW.Dungeons
    for _, inst in ipairs(data and data.instances or {}) do
        -- a multi-entrance instance (Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery, Maraudon) gives one entry per part
        local multi = Dg and Dg.IsMultiPart(inst.id)
        local groups, order = {}, {}
        for _, b in ipairs(inst.bosses) do
            local items = {}
            for _, r in ipairs(b.loot or {}) do
                if (r[3] == 2 or r[3] == 4) and r[5] > 0 then items[#items + 1] = r[1] end
            end
            if #items > 0 then
                local pk = multi and (Dg.PartOfBoss(inst.id, b.id) or Dg.PartOfBoss(inst.id, b.en)) or nil
                local g = groups[pk or false]
                if not g then g = {}; groups[pk or false] = g; order[#order + 1] = pk or false end
                g[#g + 1] = { name = J.Name(b), items = items }
            end
        end
        for _, pk in ipairs(order) do
            local lo, hi = J.LevelRange(inst, pk or nil) -- the part's own range when the journal knows it, else the instance's
            out[#out + 1] = { name = pk and Dg.Label(inst.id, pk) or J.Name(inst), minLevel = lo or 0, maxLevel = hi or lo or 0,
                bosses = groups[pk], instId = inst.id, partKey = pk or nil, key = tostring(inst.id) .. ":" .. (pk or "-"),
                partLabel = pk and Dg.ShortLabel(inst.id, pk) or nil }
        end
    end
    table.sort(out, function(a, b)
        if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
        if a.name ~= b.name then return a.name < b.name end
        return a.key < b.key
    end)
    G.lootAt, G.lootFinal = now, J and next(J.LFGListRanges()) ~= nil or false
    G.lootList = #out > 0 and out or nil
    return out
end

--- Pieces of one dungeon that beat what you wear (`only`: as seen by that Pawn scale): { link, delta, slot, data, scale, boss }, best first.
--- `loading` is true while item data is still arriving.
function G:ScanLoot(inst, only)
    local out, loading = {}, false
    local worn = self:Worn()
    for _, boss in ipairs(inst.bosses) do
        for _, id in ipairs(boss.items) do
            local link = "item:" .. id
            local delta, slot, d, scale = self:DeltaFor(link, worn, LOOT_SLACK)
            if d == nil or (d.equipLoc and d.equipLoc ~= "" and self.Stats(link) == nil) then loading = true end
            if only and delta and delta > 0.01 then -- one spec: only what that scale sees as an upgrade, ranked by its gain
                delta, scale = 0, only
                for _, e in ipairs(self:TooltipUpgrades(link, LOOT_SLACK)) do
                    if e.scale == only and e.pct > 0.01 then delta = e.pct end
                end
            end
            if delta and delta > 0.01 then
                out[#out + 1] = { link = link, delta = delta, slot = slot, data = d, scale = scale, boss = boss.name, partKey = inst.partKey, partLabel = inst.partLabel }
            end
        end
    end
    table.sort(out, function(a, b) return a.delta > b.delta end)
    return out, loading
end

G.LOOT_SLACK = LOOT_SLACK

--- Overview of one dungeon: { pieces, byScale = { [scale] = pieces that scale sees as an upgrade }, total, loading }.
--- `total` estimates what clearing it could bring: the best upgrade of each slot, each bounded at 100%, added up.
function G:LootSummary(inst)
    local sum = { pieces = 0, byScale = {}, total = 0, scaleTotal = {}, loading = false }
    local bestBySlot, bestScaleSlot, worn, pawn = {}, {}, self:Worn(), self:UsePawn()
    if pawn and not G.pawnSeen then sum.loading = true end -- Pawn is not asked yet: not a real "0 upgrades"
    for _, boss in ipairs(inst.bosses) do
        for _, id in ipairs(boss.items) do
            local link = "item:" .. id
            local delta, slot, d = self:DeltaFor(link, worn, LOOT_SLACK)
            if d == nil or (d.equipLoc and d.equipLoc ~= "" and self.Stats(link) == nil) then sum.loading = true end
            if delta and delta > 0.01 then
                sum.pieces = sum.pieces + 1
                if pawn then
                    for _, e in ipairs(self:TooltipUpgrades(link, LOOT_SLACK)) do
                        if e.pct > 0.01 then
                            sum.byScale[e.scale] = (sum.byScale[e.scale] or 0) + 1
                            bestScaleSlot[e.scale] = bestScaleSlot[e.scale] or {}
                            bestScaleSlot[e.scale][slot] = math.max(bestScaleSlot[e.scale][slot] or 0, math.min(e.pct, 100))
                        end
                    end
                end
                bestBySlot[slot] = math.max(bestBySlot[slot] or 0, math.min(delta, 100))
            end
        end
    end
    for _, v in pairs(bestBySlot) do sum.total = sum.total + v end
    for scale, slots in pairs(bestScaleSlot) do
        local t = 0
        for _, v in pairs(slots) do t = t + v end
        sum.scaleTotal[scale] = t
    end
    return sum
end

----------------------------------------------------------------------
-- Item tooltips: the upgrade of each Pawn scale, with its role icon
----------------------------------------------------------------------
--- Gain (percent, negative for a downgrade) of `link` for one scale: its Pawn value against the worn piece of the best slot.
function G:ValueDelta(link, scale, slots, worn)
    if not G.pawnSeen then return nil end
    local item = PawnGetItemData(link)
    local new = item and PawnGetSingleValueFromItem and PawnGetSingleValueFromItem(item, scale)
    if not new then return nil end
    local best
    for _, slot in ipairs(slots) do
        local cur, pct = worn[slot]
        if not cur then pct = 100
        else
            local ci = PawnGetItemData(cur.data.link)
            local old = ci and PawnGetSingleValueFromItem(ci, scale) or 0
            pct = old > 0 and (new - old) / old * 100 or (new > 0 and 100 or 0)
        end
        if not best or pct > best then best = pct end -- rings, trinkets: against the weaker piece
    end
    return best
end

--- { { scale, pct } } for every scale that sees `link` as an upgrade over what you wear (best slot per scale), best first.
function G:TooltipUpgrades(link, slack)
    if not self:UsePawn() then return {} end
    local d = self.ItemData(link)
    if not (d and d.equipLoc and d.equipLoc ~= "") then return {} end
    if d.req > (UnitLevel("player") or 1) + (slack or 0) or not GS.Usable(playerClass(), d.equipLoc, d.armorSub) then return {} end
    local worn = self:Worn()
    local per, slots = {}, {}
    for _, slot in ipairs(GS.SlotsFor(d.equipLoc)) do
        if not GS.IsWeaponSlot(slot) or (worn[slot] and worn[slot].data.equipLoc == d.equipLoc) then
            slots[#slots + 1] = slot
            local pct, scale = self:PawnDelta(link, slot, worn, true)
            if scale and pct > 0.01 and (not per[scale] or pct > per[scale]) then per[scale] = pct end
            -- other scales' gains for this slot
            for _, u in ipairs(pawnCache[link] or {}) do
                local cur = worn[slot]
                local match = cur and sameItem(u.ExistingItemLink, cur.data.link) or (not cur and not u.ExistingItemLink)
                local p = (u.PercentUpgrade or 0) * 100
                if match and u.ScaleName and p > 0.01 and (not per[u.ScaleName] or p > per[u.ScaleName]) then per[u.ScaleName] = p end
            end
        end
    end
    if self.db.tooltipShow == "all" then -- also the scales that see no upgrade: their Pawn value against the worn piece
        for _, sc in ipairs(G.PawnScales()) do
            if per[sc.name] == nil then
                local ok, pct = pcall(self.ValueDelta, self, link, sc.name, slots, worn)
                if ok and pct then per[sc.name] = pct end
            end
        end
    end
    local out = {}
    for scale, pct in pairs(per) do
        if not self.db.scaleHidden[scale] then out[#out + 1] = { scale = scale, pct = pct } end
    end
    table.sort(out, function(a, b)
        local main = self:MainScale()
        local pa, pb = a.scale == main, b.scale == main
        if pa ~= pb then return pa end -- the preferred scale first
        return a.pct > b.pct
    end)
    return out
end


--- Advice for a group-loot roll: `list` as TooltipUpgrades (the preferred scale always there, even as a downgrade) and the
--- advised choice ("need" when the first scale sees an upgrade, else "greed"). nil = not known yet, false = not gear.
function G:RollAdvice(link)
    if not (self:UsePawn() and G.pawnSeen) then return nil end
    local d = self.ItemData(link)
    if not d then return nil end
    if not (d.equipLoc and d.equipLoc ~= "") then return false end
    local list = self:TooltipUpgrades(link, 99)
    local pref = self:MainScale() or "all"
    if pref and pref ~= "all" and not self.db.scaleHidden[pref] then
        local has
        for _, e in ipairs(list) do if e.scale == pref then has = true end end
        if not has then
            local worn, slots = self:Worn(), {}
            for _, slot in ipairs(GS.SlotsFor(d.equipLoc)) do
                if not GS.IsWeaponSlot(slot) or (worn[slot] and worn[slot].data.equipLoc == d.equipLoc) then slots[#slots + 1] = slot end
            end
            local ok, pct = pcall(self.ValueDelta, self, link, pref, slots, worn)
            if ok and pct then table.insert(list, 1, { scale = pref, pct = pct }) end
        end
    end
    local okOff, off = pcall(self.OffSpecGain, self, link, 99)
    return list, (list[1] and list[1].pct > 0.01) and "need" or "greed", okOff and off or nil
end

----------------------------------------------------------------------
-- Stats block of item tooltips: one line per stat, icon + name on the left, value (and gain vs worn) on the right
----------------------------------------------------------------------
-- first match wins: { key fragment, icon, color }
local STAT_STYLE = {
    { "RESISTANCE0", "role_tank", { 0.70, 0.75, 0.85 } }, { "ARMOR", "role_tank", { 0.70, 0.75, 0.85 } },
    { "STRENGTH", "stat_str", { 1.00, 0.55, 0.40 } }, { "AGILITY", "stat_agi", { 0.50, 0.90, 0.45 } },
    { "STAMINA", "stat_sta", { 0.95, 0.50, 0.60 } }, { "INTELLECT", "stat_int", { 0.45, 0.70, 1.00 } },
    { "SPIRIT", "stat_spi", { 0.80, 0.70, 1.00 } },
    { "ATTACK_POWER", "role_melee", { 0.95, 0.60, 0.30 } }, { "DAMAGE_PER_SECOND", "role_melee", { 1.00, 0.80, 0.40 } },
    { "HEALING", "role_heal", { 0.40, 0.90, 0.50 } }, { "SPELL", "role_bolt", { 0.55, 0.75, 1.00 } },
    { "CRIT", "role_other", { 1.00, 0.85, 0.30 } }, { "HIT", "stat_hit", { 1.00, 0.70, 0.20 } },
    { "HASTE", "role_bolt", { 1.00, 0.90, 0.40 } }, { "DEFENSE", "role_tank", { 0.50, 0.70, 1.00 } },
    { "DODGE", "stat_agi", { 0.70, 0.90, 1.00 } }, { "PARRY", "role_melee", { 0.80, 0.80, 0.90 } },
    { "BLOCK", "role_tank", { 0.60, 0.60, 0.70 } }, { "MANA", "stat_mana", { 0.40, 0.60, 1.00 } },
    { "POWER_REGEN", "stat_mana", { 0.40, 0.60, 1.00 } },
    { "RESISTANCE2", "role_fire", { 1.00, 0.50, 0.15 } }, { "RESISTANCE3", "role_leaf", { 0.45, 0.85, 0.40 } },
    { "RESISTANCE5", "role_skull", { 0.75, 0.55, 0.90 } },
}
-- display order: the primary stats first, the rest alphabetical
local STAT_ORDER = { "RESISTANCE0_NAME", "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_SHORT", "ITEM_MOD_STAMINA_SHORT",
    "ITEM_MOD_INTELLECT_SHORT", "ITEM_MOD_SPIRIT_SHORT" }

function G.StatStyle(key)
    for _, st in ipairs(STAT_STYLE) do
        if key:find(st[1], 1, true) then return st[2], st[3] end
    end
    return "role_other", { 0.72, 0.72, 0.72 }
end

local function statBadge(key)
    local icon, c = G.StatStyle(key)
    return format("|T%s:14:14:0:0:32:32:0:32:0:32:%d:%d:%d|t", Theme.IconPath(icon),
        math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255))
end

local function statNum(v, signed)
    local whole = math.abs(v - math.floor(v + 0.5)) < 0.05
    return format(whole and (signed and "%+d" or "%d") or (signed and "%+.1f" or "%.1f"), whole and math.floor(v + 0.5) or v)
end

--- The worn slot a piece would replace (the weakest worn one among the slots it fits), or nil.
function G:CompareSlot(d, worn)
    local pick, pickScore
    for _, slot in ipairs(GS.SlotsFor(d.equipLoc)) do
        if not GS.IsWeaponSlot(slot) or (worn[slot] and worn[slot].data.equipLoc == d.equipLoc) then
            local sc = worn[slot] and worn[slot].score or -1
            if not pick or sc < pickScore then pick, pickScore = slot, sc end
        end
    end
    return pick
end

function G:Comparing()
    local m = self.db.tooltipCompare
    if m == "never" then return false elseif m == "always" then return true end
    return (IsShiftKeyDown and IsShiftKeyDown()) or (GetCVar and GetCVar("alwaysCompareItems") == "1") or false
end

--- { { key, label, value, diff } } for an equippable item; `diff` (vs the worn piece of its slot) only when comparing.
function G:StatLines(link)
    local d = self.ItemData(link)
    if not (d and d.equipLoc and d.equipLoc ~= "") then return {} end
    local st = self.Stats(link)
    if not st then return {} end
    local old
    if self:Comparing() then
        local worn = self:Worn()
        local slot = self:CompareSlot(d, worn)
        local cur = slot and worn[slot]
        if cur and cur.data.link ~= link then old = cur.stats or self.Stats(cur.data.link) or {}
        elseif not cur and slot then old = {} end -- an empty slot: everything is a gain
    end
    local keys, seen = {}, {}
    for k in pairs(st) do keys[#keys + 1] = k; seen[k] = true end
    for k in pairs(old or {}) do if not seen[k] then keys[#keys + 1] = k end end
    local rank = {}
    for i, k in ipairs(STAT_ORDER) do rank[k] = i end
    table.sort(keys, function(a, b)
        local ra, rb = rank[a] or 99, rank[b] or 99
        if ra ~= rb then return ra < rb end
        return a < b
    end)
    local out = {}
    for _, k in ipairs(keys) do
        local v = st[k] or 0
        local diff = old and (v - (old[k] or 0)) or nil
        out[#out + 1] = { key = k, label = _G[k] or k, value = v, diff = diff }
    end
    return out
end

local function addStatLines(tip, lines)
    if #lines == 0 then return end
    tip:AddLine(" ")
    tip:AddLine(L["Stats"], 1, 0.69, 0)
    for _, e in ipairs(lines) do
        local right = statNum(e.value)
        local r, g, b = 0.9, 0.9, 0.9
        if e.diff and math.abs(e.diff) > 0.001 then
            right = format("%s  %s%s|r", right, e.diff > 0 and "|cff66e680" or "|cffe65a4d", statNum(e.diff, true))
        end
        if e.value == 0 then r, g, b = 0.6, 0.6, 0.6 end
        tip:AddDoubleLine(statBadge(e.key) .. " " .. e.label, right, 0.9, 0.9, 0.9, r, g, b)
    end
end

-- The game's own stat lines ("+11 Force", "Armure : 64"): turn each global format string into a pattern.
--- Plain text of a tooltip line: colour codes and textures removed, every kind of space (no-break, narrow...) turned into a
--- normal one, ends trimmed.
local function plainText(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", ""):gsub("|T.-|t", "")
    text = text:gsub("\194\160", " "):gsub("\226\128[\128-\175]", " "):gsub("\226\129\159", " ")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function statPattern(fmt)
    fmt = plainText(fmt)
    fmt = fmt:gsub("%%c", "\1"):gsub("%%[di]", "\2"):gsub("%%s", "\3"):gsub("%%%d%$", "")
    fmt = fmt:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
    return "^" .. fmt:gsub("\1", "[%%+%%-]"):gsub("\2", "[%%d%%.,]+"):gsub("\3", ".+") .. "$"
end

--- Blank the game's stat lines of `tip` (the stats listed in `stats`); weapon damage lines are left alone.
function G.HideVanillaStats(tip, stats)
    local name = tip.GetName and tip:GetName()
    if not (name and tip.NumLines) then return end
    local pats = {}
    for key in pairs(stats) do
        local fmt
        if key == "RESISTANCE0_NAME" then fmt = ARMOR_TEMPLATE or ((_G[key] or "Armor") .. ": %d")
        elseif key:find("^ITEM_MOD_") and not key:find("DAMAGE_PER_SECOND", 1, true) then fmt = _G[key:gsub("_SHORT$", "")] end
        if fmt then pats[#pats + 1] = statPattern(fmt) end
    end
    local hid
    for i = 2, tip:NumLines() do -- line 1 is the item name
        local left = _G[name .. "TextLeft" .. i]
        local text = left and left:GetText()
        if text then
            text = plainText(text)
            for _, pat in ipairs(pats) do
                if text:find(pat) then
                    left:SetText("")
                    local right = _G[name .. "TextRight" .. i]
                    if right then right:SetText("") end
                    hid = true
                    break
                end
            end
        end
    end
    if hid and tip.Show then tip:Show() end -- lay the tooltip out again
end

--- Temporary diagnostic (/tw gear pawn): Pawn's own numbers for an item and for what you wear in its slots.
function G:PawnDump(link)
    local function stats(item)
        local t = {}
        for k, v in pairs(item and item.Stats or {}) do t[#t + 1] = k .. "=" .. tostring(v) end
        table.sort(t)
        return format("lines=%s lvl=%s stats{%s}", tostring(item and item.NumLines), tostring(item and item.Level), table.concat(t, ","))
    end
    local function values(item)
        local t = {}
        for _, sc in ipairs(G.PawnScales()) do
            local v = item and PawnGetSingleValueFromItem(item, sc.name)
            t[#t + 1] = format("%s=%.1f", sc.default, tonumber(v) or -1)
        end
        return table.concat(t, " ")
    end
    local item = PawnGetItemData(link)
    print("|cffffd100CW pawn|r", link, stats(item))
    print("   values:", values(item))
    for _, e in ipairs(item and PawnIsItemAnUpgrade(item, true) or {}) do
        print(format("   raw upgrade: %s %+.0f%% over %s", tostring(e.ScaleName), (e.PercentUpgrade or 0) * 100, tostring(e.ExistingItemLink)))
    end
    local d = self.ItemData(link)
    for _, slot in ipairs(d and d.equipLoc and GS.SlotsFor(d.equipLoc) or {}) do
        local wl = GetInventoryItemLink("player", slot)
        local wi = wl and PawnGetItemData(wl)
        print(format("   worn slot %d: %s %s", slot, tostring(wl), stats(wi)))
        print("      values:", values(wi))
    end
end

local decorating -- Pawn reads items through its own tooltips, which fire this hook again: never re-enter
function G:DecorateTooltip(tip, data)
    if decorating then return end
    if not (self.enabled and self.db and tip and tip.GetItem) then return end -- tooltips fire during other modules' init
    local mode, sm = self.db.tooltipMode, self.db.statsMode
    local wantUp = mode == "both" or mode == "ours"
    local wantStats = sm == "both" or sm == "addon"
    if not (wantUp or wantStats) then return end
    local tipName = tip.GetName and tip:GetName()
    -- Never decorate a scanning tooltip: Pawn reads its own private tooltip ("PawnPrivateTooltip") to get an item's stats, and
    -- lines we add there (our Stats and Upgrade blocks) get parsed as item text and cached, which corrupts every Pawn value.
    if tipName and (tipName:find("^Pawn") or tipName:find("Scan") or tipName:find("ShoppingTooltip")) then return end -- also the equipped-item comparison
    local ok, _, link = pcall(tip.GetItem, tip)
    if not (ok and link) then link = data and data.hyperlink end -- quest-log and reward tooltips carry the link in their data
    if not link then return end
    if self.pawnDebug and tipName == "GameTooltip" then pcall(self.PawnDump, self, link) end
    local okList, list = true, {}
    if wantUp then
        decorating = true
        okList, list = pcall(self.TooltipUpgrades, self, link)
        decorating = false
    end
    if not okList then
        local h = geterrorhandler and geterrorhandler()
        if h then h(list) end -- surface the error (BugSack) instead of silently showing nothing
        return
    end
    if wantStats then
        local okS, lines = pcall(self.StatLines, self, link)
        if okS then addStatLines(tip, lines) end
        if sm == "addon" then
            local st = self.Stats(link)
            if st then pcall(G.HideVanillaStats, tip, st) end
        end
    end
    local off
    if wantUp then
        decorating = true
        local okOff, o = pcall(self.OffSpecGain, self, link, 99)
        decorating = false
        off = okOff and o or nil
    end
    if #list == 0 and not off then return end
    tip:AddLine(" ")
    tip:AddLine(L["Upgrade"], 1, 0.69, 0)
    for i, e in ipairs(list) do
        local label = G.ScaleLabel(e.scale)
        tip:AddDoubleLine(self:Badge(e.scale) .. " " .. label, G.PctText(e.pct, IsControlKeyDown and IsControlKeyDown()), 0.9, 0.9, 0.9, unpack(e.pct < -0.01 and { 0.9, 0.4, 0.35 } or { 0.4, 0.9, 0.5 }))
    end
    if off then -- judged against what that spec would wear, not against your current gear
        local r, g, b = Theme.Color("offSpec")
        tip:AddDoubleLine(format(L["For %s"], CW.Specs.Label(off.group)), self:OffText(off), r, g, b, r, g, b)
    end
end

--- An off-spec gain as text ("+12%" with Pawn, points without), with the badge of that spec's main scale.
function G:OffText(off)
    G.realValues = true
    local t = self:Fmt(off.delta, off.scale)
    G.realValues = nil
    return t
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data) G:DecorateTooltip(tip, data) end)
elseif GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetItem", function(tip) G:DecorateTooltip(tip) end)
end

function G:OpenView()
    if CW.MainFrame and CW.MainFrame.OpenGear then CW.MainFrame:OpenGear() end
end

CW.Modules.RegisterCommand(G, "gear", function(self, arg, _, say)
    if arg == "stats" then -- what the client returns as stats for the worn pieces (to tune the weights)
        for _, s in ipairs(self.SLOTS) do
            local link = GetInventoryItemLink and GetInventoryItemLink("player", s[1])
            local st = link and self.Stats(link)
            if st then
                local parts = {}
                for k, v in pairs(st) do parts[#parts + 1] = k .. "=" .. tostring(v) end
                table.sort(parts)
                say(format("  %s: %s", slotLabel(s[2]), table.concat(parts, " ")))
            end
        end
        say(format("focus: %s", self:Focus()))
        return
    end
    if arg == "pawn" then -- temporary diagnostic: what Pawn itself reports for each item you hover
        self.pawnDebug = not self.pawnDebug
        say("Pawn diagnostic " .. (self.pawnDebug and "ON: hover items, then copy the lines" or "OFF"))
        return
    end
    if arg == "bagup" then -- diagnostic: what the bag window's green arrows are based on
        if self:UsePawn() and not self.pawnSeen then
            self:OnBagsShown()
            say("Pawn was not asked yet: started now, run /tw gear bagup again in a second.")
            return
        end
        say(format("Pawn: %s, pawnSeen: %s, enabled: %s", tostring(self:UsePawn()), tostring(self.pawnSeen), tostring(self.enabled)))
        local list = self:BagUpgrades()
        say(format("%d bag upgrade(s), preferred scale: %s", #list, tostring(self:MainScale())))
        for _, e in ipairs(list) do say(format("  %s  slot %s  +%.1f  %s  -> arrow %s", e.link, tostring(e.slot), e.delta, tostring(e.scale), self:IsBagUpgrade(e.link) == 2 and "GOLD" or "white")) end
        local worn = self:Worn()
        local level, class = UnitLevel("player") or 1, playerClass()
        for _, link in ipairs(self.BagLinks()) do -- every piece of equipment in the bags and why it is (not) an upgrade
            local d = self.ItemData(link)
            if d and d.equipLoc and d.equipLoc ~= "" then
                local usable = GS.Usable(class, d.equipLoc, d.armorSub)
                local delta, slot, _, scale = self:DeltaFor(link, worn, 99)
                say(format("  %s req %s usable %s -> delta %s slot %s scale %s ignored %s", link, tostring(d.req), tostring(usable), tostring(delta), tostring(slot), tostring(scale), tostring(self:IsIgnored(link))))
            end
        end
        return
    end
    if arg == "unignore" then self:ClearIgnored(); say(L["Bag upgrade tracking restored for every piece."]); return end
    if arg ~= "list" then self:OpenView(); return end
    local list = self:Scan()
    if #list == 0 then say(L["Everything is up to date."]) end
    for _, e in ipairs(list) do
        say(e.empty and format("  %s: %s", e.label, L["Empty"]) or format("  %s: %s (%s)", e.label, e.name, format(L["%d levels behind"], e.gap)))
    end
    if self.pending then say(L["Some items are still loading: try again in a moment."]) end
    self:Refresh()
end)

-- Extra settings rows (built by the Settings view): preferred Pawn scale and the role icon of each scale.
G.def.extra = function(B, m)
    local Theme = CW.Theme
    B:section(L["Pawn scales"])
    local scales = G.PawnScales()
    G.scalesBuilt = G.ScalesSig()
    if not (PawnGetItemData and PawnIsItemAnUpgrade) then
        B:row(L["Pawn is not installed"], L["Install Pawn to compare with your own scales; the built-in score is used meanwhile."], function(rw)
            return Theme.CreateFontString(rw, 11, "muted")
        end)
        return
    end
    if #scales == 0 then
        B:row(L["No Pawn scale found"], L["Create or enable a scale in Pawn (/pawn), then /reload."], function(rw)
            return Theme.CreateFontString(rw, 11, "muted")
        end)
    end
    -- preferred scale: "all" or one of the scales
    B:row(L["Preferred scale"], L["The scale that counts first (your main spec or BiS list). Others still show when only they see an upgrade."], function(rw)
        local btn = Theme.CreateButton(rw, 190, 22, "")
        local function label(v)
            if v == "all" or not v then return L["All scales"] end
            for _, sc in ipairs(G.PawnScales()) do if sc.name == v then return sc.label end end
            return v
        end
        btn.refresh = function() btn.text:SetText(label(m.db.pawnScale)) end
        btn:SetScript("OnClick", function()
            local list = { "all" }
            for _, sc in ipairs(G.PawnScales()) do list[#list + 1] = sc.name end
            local nxt = list[1]
            for i, v in ipairs(list) do if v == (m.db.pawnScale or "all") then nxt = list[i % #list + 1] end end
            m.db.pawnScale = nxt
            G.ForgetPawn(); btn.refresh()
            G:RefreshBags()
        end)
        btn:SetPoint("RIGHT", 0, 0)
        G.settingsRefresh = G.settingsRefresh or {}
        G.settingsRefresh[#G.settingsRefresh + 1] = btn.refresh
        return btn
    end)
    -- per scale: shown in tooltips or not, and its icon (a palette of every icon)
    for _, sc in ipairs(scales) do
        local nameRow = B:row(sc.default, nil, function(rw)
            local cb = Theme.CreateCheckbox(rw, nil, function(on)
                m.db.scaleHidden[sc.name] = (not on) or nil
                G.ClearLoot()
            end)
            cb:SetPoint("RIGHT", 0, 0)
            local btns, prev = {}, cb
            local function refresh()
                cb:SetChecked(not m.db.scaleHidden[sc.name])
                local cur = G:RoleOf(sc.name)
                for role, b in pairs(btns) do
                    Theme.SetBorderColor(b, role == cur and "gold" or "border")
                    b.icon:SetAlpha(role == cur and 1 or 0.45)
                end
            end
            for i = #G.ROLES, 1, -1 do
                local role = G.ROLES[i]
                local b = CreateFrame("Button", nil, rw, "BackdropTemplate")
                b:SetSize(22, 22)
                Theme.ApplyBackdrop(b, "bgRow", "border")
                b.icon = Theme.CreateIcon(b, "role_" .. role, 14)
                b.icon:SetPoint("CENTER")
                b.icon:SetVertexColor(unpack(G.ROLE_COLORS[role]))
                b:SetPoint("RIGHT", prev, "LEFT", prev == cb and -12 or -2, 0)
                b:SetScript("OnClick", function()
                    m.db.scaleRoles[sc.name] = role
                    refresh()
                    G:RefreshBags()
                end)
                b:SetScript("OnEnter", function(self_)
                    GameTooltip:SetOwner(self_, "ANCHOR_TOP")
                    GameTooltip:SetText(G.RoleLabel(role))
                    GameTooltip:Show()
                end)
                b:SetScript("OnLeave", function() GameTooltip:Hide() end)
                btns[role], prev = b, b
            end
            G.settingsRefresh = G.settingsRefresh or {}
            G.settingsRefresh[#G.settingsRefresh + 1] = refresh
            return cb
        end, 24 * #G.ROLES + 44)
        -- the name shown in tooltips and lists: empty goes back to Pawn's own name
        local box = Theme.CreateEditBox(nameRow, 200, 20)
        box:SetPoint("TOPLEFT", nameRow, "TOPLEFT", 0, -24)
        box:SetMaxLetters(30)
        box:SetAutoFocus(false)
        local function commit()
            local t = (box:GetText() or ""):match("^%s*(.-)%s*$")
            m.db.scaleNames[sc.name] = (t ~= "" and t ~= sc.default) and t or nil
            box:SetText(m.db.scaleNames[sc.name] or sc.default)
            for _, fn in ipairs(G.settingsRefresh or {}) do fn() end
        end
        box:SetScript("OnEditFocusLost", function(self_) Theme.SetBorderColor(self_, "border"); self_:HighlightText(0, 0); commit() end)
        box:SetScript("OnEnterPressed", function(self_) self_:ClearFocus() end)
        box:SetText(m.db.scaleNames[sc.name] or sc.default)
    end
end
