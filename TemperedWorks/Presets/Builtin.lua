local ADDON_NAME, CW = ...
local L = CW.L

-- Presets shipped with TemperedWorks. Each lists which modules are on (every other module is switched off) and the settings
-- level of the Settings window; module settings stay as they are. Presets saved in game are added as files with
-- Tools/make_preset.py (it wraps an exported string in a file of this folder).
local ALL = { "Pacing", "RepBar", "Tonic", "Gear", "InfoBar", "Skin", "Chat", "Visibility", "QuestTracker", "Tooltip", "ZoneBanner", "Notices",
    "Loot", "Dungeon", "BuffReminder", "Bags", "Guide", "Meter", "AuctionHouse", "CraftCooldowns", "Guides", "ProfGuide", "DungeonGuide", "ZoneGuide", "Comfort", "Advisor", "Cooldowns", "Buttons", "Auras", "CastBar", "UnitFrames", "Nameplates", "Tracker", "Journal", "TomTomSkin", "Navigation", "Minimap", "ClassTrainer", "TalentRoutes", "Specs", "ClassKit", "ClassAlerts", "Fishing", "Dispel", "ClassGuide" }

local function modules(on)
    local set, t = {}, {}
    for _, n in ipairs(on) do set[n] = true end
    for _, n in ipairs(ALL) do t[n] = set[n] or false end
    return t
end

CW.Presets.RegisterShipped("minimal", {
    title = L["Minimal"], desc = L["Only the essentials: XP pacing, food and drink, flight timer and the auction house list."],
    data = { core = { settingsMode = "simple" }, modules = modules({ "Pacing", "Navigation", "Tonic", "AuctionHouse" }), mod = {}, hud = {} },
})

CW.Presets.RegisterShipped("leveling", {
    title = L["Leveling"], desc = L["A levelling character: XP, quests, gear upgrades, loot, buffs, guide and comfort options."],
    data = { core = { settingsMode = "simple" }, mod = { AuctionHouse = { shopping = true, sell = true, quick = true }, Tooltip = { look = true, price = true, farm = true }, Navigation = { flight = true }, ClassTrainer = { book = true } }, hud = {},
        modules = modules({ "Pacing", "Navigation", "Tonic", "Gear", "QuestTracker", "ZoneBanner", "Guide", "Loot", "BuffReminder",
            "Comfort", "Dungeon", "AuctionHouse", "Tooltip", "Advisor", "Journal", "Guides", "ProfGuide", "DungeonGuide", "ZoneGuide", "ClassTrainer", "TalentRoutes", "Specs", "ClassKit", "ClassAlerts", "Fishing", "ClassGuide" }) },
})

CW.Presets.RegisterShipped("full", {
    title = L["Complete"], desc = L["Every module on: the full interface replacement."],
    data = { core = { settingsMode = "advanced" }, modules = modules(ALL), mod = { UnitFrames = { raid = true }, AuctionHouse = { shopping = true, sell = true, quick = true }, Tooltip = { look = true, price = true, farm = true }, Navigation = { flight = true }, ClassTrainer = { book = true } }, hud = {} },
})
