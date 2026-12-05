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
    defaults = { rows = 3, slack = 4, pinMobs = true, pinElites = false, pinNodes = false },
    options = {
        { key = "rows", basic = true, group = L["Tooltip"], type = "number", min = 1, max = 6, step = 1, label = L["Creatures listed"], hint = L["How many creatures the item tooltip lists."] },
        { key = "pinMobs", basic = true, group = L["World map"], type = "check", label = L["Creatures at your level"], hint = L["Areas of the world map where creatures near your level spawn (approximate centre, not exact spots)."] },
        { key = "pinElites", group = L["World map"], type = "check", label = L["Elites and rares"], hint = L["Areas where elites and rare creatures of the zone's level band spawn."] },
        { key = "pinNodes", group = L["World map"], type = "check", label = L["Herbs and ore"], hint = L["Areas where the crafting materials' nodes (herbs, ore...) are most common."] },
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

----------------------------------------------------------------------
-- World map pins: an approximate area (the centre of the spawns, a fixed radius), never exact spots.
----------------------------------------------------------------------
local COLORS = { mob = { 0.95, 0.75, 0.2 }, elite = { 0.9, 0.25, 0.2 }, node = { 0.3, 0.8, 0.35 } }

--- Pure: pins of a guide area. opts = { mobs, elites, nodes, level, slack }. Returns { { kind, name, x, y, n, lo, hi } } (x, y in 0-100).
function F.MapPins(data, area, opts)
    local out = {}
    if not (data and area) then return out end
    local C = data.C or {}
    if opts.mobs then
        for _, p in ipairs(data.Z and data.Z[area] or {}) do
            local c = C[p[1]]
            if c and opts.level >= c[2] - opts.slack and opts.level <= c[3] + opts.slack then
                out[#out + 1] = { kind = "mob", name = c[1], x = p[3], y = p[4], n = p[2], lo = c[2], hi = c[3] }
            end
        end
    end
    if opts.elites then
        for _, p in ipairs(data.E and data.E[area] or {}) do
            local c = C[p[1]]
            if c then out[#out + 1] = { kind = "elite", name = c[1], x = p[3], y = p[4], n = p[2], lo = c[2], hi = c[3] } end
        end
    end
    if opts.nodes then
        for _, p in ipairs(data.N and data.N[area] or {}) do
            local o = data.O and data.O[p[1]]
            if o then out[#out + 1] = { kind = "node", name = o[1], x = p[3], y = p[4], n = p[2] } end
        end
    end
    return out
end

local function areaOfMap(map)
    local guide = CW.Modules.Get("Guide")
    for _, z in ipairs(guide and guide.ZONES or {}) do if z.map == map then return z.area end end
end

local pool = {}
local function pin(canvas, i)
    local p = pool[i]
    if p then return p end
    p = CreateFrame("Frame", nil, canvas)
    p:EnableMouse(true)
    p.tex = p:CreateTexture(nil, "OVERLAY")
    p.tex:SetAllPoints()
    p.tex:SetColorTexture(1, 1, 1, 0.45)
    if p.CreateMaskTexture then -- round area (the game's own portrait mask)
        local m = p:CreateMaskTexture()
        m:SetAllPoints()
        m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        pcall(p.tex.AddMaskTexture, p.tex, m)
    end
    p:SetScript("OnEnter", function(self)
        if not self.info then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.info.name)
        if self.info.lo then
            local lv = self.info.lo == self.info.hi and tostring(self.info.lo) or self.info.lo .. "-" .. self.info.hi
            GameTooltip:AddLine(format(L["Levels %s"], lv) .. (self.info.kind == "elite" and (" - " .. L["Elite or rare"]) or ""), 0.9, 0.7, 0.3)
        end
        GameTooltip:AddLine(L["Approximate area"], 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    p:SetScript("OnLeave", function() GameTooltip:Hide() end)
    pool[i] = p
    return p
end

function F:RefreshMap()
    for _, p in ipairs(pool) do p:Hide() end
    local wm = _G.WorldMapFrame
    if not (self.enabled and wm and wm.IsShown and wm:IsShown() and wm.GetCanvas and wm.GetMapID) then return end
    local canvas = wm:GetCanvas()
    local area = areaOfMap(wm:GetMapID())
    if not (canvas and area) then return end
    local db = self.db
    local pins = F.MapPins(CW.Farm, area, { mobs = db.pinMobs, elites = db.pinElites, nodes = db.pinNodes, level = UnitLevel("player"), slack = db.slack })
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    local size = w * 0.045
    for i, info in ipairs(pins) do
        local p = pin(canvas, i)
        local c = COLORS[info.kind]
        p.info = info
        p.tex:SetColorTexture(c[1], c[2], c[3], 0.45)
        p:SetSize(size, size)
        p:ClearAllPoints()
        p:SetPoint("CENTER", canvas, "TOPLEFT", info.x / 100 * w, -info.y / 100 * h)
        p:Show()
    end
end
F.OnOption = F.RefreshMap

-- The map frame may load later than we do: hook it once it exists.
local hooked
local function hookMap(self)
    local wm = _G.WorldMapFrame
    if hooked or not (wm and wm.HookScript) then return end
    hooked = true
    wm:HookScript("OnShow", function() F:RefreshMap() end)
    wm:HookScript("OnHide", function() F:RefreshMap() end)
    if hooksecurefunc and wm.OnMapChanged then hooksecurefunc(wm, "OnMapChanged", function() F:RefreshMap() end) end
end
function F:OnEnable() hookMap(self); self:RefreshMap() end
function F:OnDisable() self:RefreshMap() end
F:On("PLAYER_ENTERING_WORLD", hookMap)
F:On("ADDON_LOADED", function(self) hookMap(self) end)
F:On("PLAYER_LEVEL_UP", function(self) self:RefreshMap() end)
