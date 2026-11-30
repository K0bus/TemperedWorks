local ADDON_NAME, CW = ...
local L = CW.L

-- Loot profit: gold per minute from money looted, plus the value of the items looted at auction and at the vendor.
local Theme, HUD, Loot = CW.Theme, CW.HUD, CW.Loot
local M = Loot.mod

local P = {}
Loot.Profit = P

local function fresh() return { start = nil, money = 0, market = 0, vendor = 0, unpriced = 0 } end
P.s = fresh()

function Loot.ResetProfit() P.s = fresh() end

--- Pure: per-minute rates. The first minute counts as a full minute so a lucky first drop does not show a huge rate.
function P.Rates(s, now)
    local mins = math.max(((s.start and now - s.start) or 0) / 60, 1)
    return s.money / mins, s.market / mins, s.vendor / mins, s.start and (now - s.start) or 0
end

Loot.OnEntry(function(e)
    if not (M.enabled and M.db.profit) then return end
    local s = P.s
    s.start = s.start or e.t
    if e.kind == "money" then
        s.money = s.money + e.amount
    elseif e.kind == "item" then
        local n = e.count or 1
        if e.value then s.market = s.market + e.value * n else s.unpriced = s.unpriced + 1 end
        if e.vendor then s.vendor = s.vendor + e.vendor * n end
    end
end)

local function clock(sec) sec = math.floor(sec); return string.format("%d:%02d", math.floor(sec / 60), sec % 60) end

--- Session rates as tooltip lines (shown on the InfoBar's money block); nothing when the option or module is off.
function P.AddTooltip(tt)
    if not (M.enabled and M.db.profit) then return end
    local g, a, v, t = P.Rates(P.s, GetTime())
    tt:AddLine(" ")
    tt:AddDoubleLine(L["Loot profit"], clock(t), 1, 0.82, 0, 0.6, 0.6, 0.6)
    tt:AddDoubleLine(L["Gold / min"], Loot.Money(g), 0.8, 0.8, 0.8, 1, 1, 1)
    tt:AddDoubleLine(L["Auction / min"], Loot.Money(a) .. (P.s.unpriced > 0 and ("  (" .. P.s.unpriced .. " ?)") or ""), 0.8, 0.8, 0.8, 1, 1, 1)
    tt:AddDoubleLine(L["Vendor / min"], Loot.Money(v), 0.8, 0.8, 0.8, 1, 1, 1)
end
