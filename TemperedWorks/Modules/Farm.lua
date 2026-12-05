local ADDON_NAME, CW = ...
local L = CW.L

-- Farm: item tooltips say where to farm a profession reagent (creatures near your level that drop it, and the nodes it comes from).
-- Data/Farm.lua comes from QuestieDB, which has no drop rates: creatures are ordered by how densely they spawn, never by a chance.
local format, min, abs = string.format, math.min, math.abs

local F = CW.Modules.Register("Farm", {
    category = "world",
    title = L["Farm"],
    desc = L["Item tooltips tell where to farm a crafting material: creatures near your level that drop it and the nodes it comes from."],
    icon = "pin",
    default = false,
    defaults = { rows = 3, slack = 4 },
    options = {
        { key = "rows", basic = true, group = L["Tooltip"], type = "number", min = 1, max = 6, step = 1, label = L["Creatures listed"], hint = L["How many creatures the item tooltip lists."] },
        { key = "slack", group = L["Tooltip"], type = "number", min = 0, max = 10, step = 1, label = L["Level margin"], hint = L["A creature is listed when its level is at most this far from yours."] },
    },
})

--- Pure: where to farm `item` at `level`. Returns { creatures = { { id, name, lo, hi, area } }, nodes = { names } } or nil.
--- Creatures whose level is within `slack` of yours, in the data's order (densest first), at most `rows`; up to 2 node names.
function F.Pick(data, item, level, rows, slack)
    local e = data and data.I and data.I[item]
    if not e then return nil end
    local out = { creatures = {}, nodes = {} }
    for _, id in ipairs(e.c or {}) do
        local c = data.C[id]
        if c and #out.creatures < rows and level >= c[2] - slack and level <= c[3] + slack then
            out.creatures[#out.creatures + 1] = { id = id, name = c[1], lo = c[2], hi = c[3], area = c[5] }
        end
    end
    for _, o in ipairs(e.o or {}) do
        local n = data.O and data.O[o]
        if n and #out.nodes < 2 then out.nodes[#out.nodes + 1] = n[1] end
    end
    if #out.creatures == 0 and #out.nodes == 0 then return nil end
    return out
end

--- Localized name of a guide zone from Questie's area id, or nil.
local function areaName(area)
    local guide = CW.Modules.Get("Guide")
    for _, z in ipairs(guide and guide.ZONES or {}) do
        if z.area == area then return guide.Name(z) end
    end
end

local function tooltipPostCall(tip, data)
    if not (F.enabled and data and data.id) then return end
    local T = Enum and Enum.TooltipDataType
    if not (T and data.type == T.Item) then return end
    local pick = F.Pick(CW.Farm, data.id, UnitLevel("player"), F.db.rows, F.db.slack)
    if not pick then return end
    tip:AddLine(" ")
    tip:AddLine(L["Where to farm"], 1, 0.82, 0)
    for _, c in ipairs(pick.creatures) do
        local zone = areaName(c.area)
        local lv = c.lo == c.hi and tostring(c.lo) or c.lo .. "-" .. c.hi
        tip:AddLine(zone and format(L["%s (levels %s, %s)"], c.name, lv, zone) or format(L["%s (levels %s)"], c.name, lv), 0.9, 0.7, 0.3)
    end
    if #pick.nodes > 0 then tip:AddLine(format(L["Nodes: %s"], table.concat(pick.nodes, ", ")), 0.9, 0.7, 0.3) end
    tip:Show()
end
F.TooltipPostCall = tooltipPostCall -- for the tests
if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    local T = Enum and Enum.TooltipDataType
    if T and T.Item then pcall(TooltipDataProcessor.AddTooltipPostCall, T.Item, tooltipPostCall) end
end
