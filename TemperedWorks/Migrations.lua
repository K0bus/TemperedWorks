local ADDON_NAME, CW = ...

-- Versioned saved-variable migrations. Each step runs once, in order, on login; db.dbVersion remembers the last one.
-- Add a step at the end of the list to change the shape of TemperedWorksDB / TemperedWorksCharDB.
local Migrations = {}
CW.Migrations = Migrations

-- Step 4 adopts the saved variables of the addon's previous name (Craftwright). Those are loaded only if the old
-- WTF file was copied next to the new one (Tools/migrate_wtf.sh). Since 1.17 the .toc no longer declares them, so this step
-- is inert (the globals are nil) and kept only so the step numbering stays stable.
local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = deepCopy(x) end
    return t
end

local function adopt(dst, src)
    if type(src) ~= "table" or dst.migratedFromCraftwright then return end
    for k, v in pairs(src) do
        if k ~= "dbVersion" then dst[k] = deepCopy(v) end -- dst is still fresh defaults: the user's old values win
    end
    dst.migratedFromCraftwright = true
end

local steps = {
    -- 1: module framework (per-module on/off flags and settings, account and character level)
    function(db, cdb)
        db.modules = db.modules or {}
        db.mod = db.mod or {}
        cdb.mod = cdb.mod or {}
    end,
    -- 2: HUD frame positions
    function(db)
        db.hud = db.hud or {}
    end,
    -- 3: Skin: every bar gets its own panel by default (they were all "off" but the main bar)
    function(db)
        local sk = db.mod and db.mod.Skin
        if not sk then return end
        for id, g in pairs({ bl = "B", br = "C", right = "D", left = "E" }) do
            if sk[id .. "_group"] == "off" then sk[id .. "_group"] = g end
        end
    end,
    -- 4: adopt Craftwright's data (account and character level)
    function(db, cdb)
        adopt(db, _G.CraftwrightDB)
        adopt(cdb, _G.CraftwrightCharDB)
    end,
    -- 5: layout registry: the bag window's position moves to the shared widget positions (db.hud)
    function(db)
        local bags = db.mod and db.mod.Bags
        if bags and type(bags.pos) == "table" then
            db.hud = db.hud or {}
            if not db.hud.bagswindow then
                db.hud.bagswindow = { point = bags.pos.point, relPoint = bags.pos.relPoint, x = bags.pos.x, y = bags.pos.y }
            end
            bags.pos = false
        end
    end,
    -- 6: Unit frames: the first version shipped at 220x44 with the game's target frame left visible (the bars came out too thin and the
    -- old frame showed through): adopt the new default size and hide it
    function(db)
        local u = db.mod and db.mod.UnitFrames
        if not u then return end
        if u.height == 44 then u.height = 56 end
        if u.width == 220 then u.width = 230 end
        if u.hideTarget == false then u.hideTarget = true end
    end,
    -- 7: the minimap leaves the Skin module for a module of its own (Minimap, with the clock as a sub-module): its settings move over
    -- and it starts in the state Skin had, so nothing changes for the player. The short-lived MinimapClock module folds into it too.
    function(db)
        db.mod = db.mod or {}
        db.modules = db.modules or {}
        local sk = db.mod.Skin
        local mm = db.mod.Minimap or {}
        if sk then
            for _, k in ipairs({ "minimap", "ringScale", "mapMove", "mapX", "mapY", "addonButtons", "bagColumns", "bagX", "bagY", "bagDir",
                "trackMode", "trackX", "trackY", "trackDir", "mail", "showAddons", "showClock", "showZone", "showCalendar", "calendarStyle",
                "calendarX", "calendarY", "hearth", "hearthX", "hearthY" }) do
                if sk[k] ~= nil then mm[k] = sk[k]; sk[k] = nil end
            end
            if db.modules.Skin ~= nil and db.modules.Minimap == nil then db.modules.Minimap = db.modules.Skin end
        end
        local ck = db.mod.MinimapClock
        if ck then
            for old, new in pairs({ source = "clockSource", format = "clockFormat", seconds = "clockSeconds", showDate = "clockDate",
                plate = "clockPlate", size = "clockSize", font = "clockFont", outline = "clockOutline", colorMode = "clockColors",
                timeColor = "clockTimeColor", dateColor = "clockDateColor", posX = "clockX", posY = "clockY" }) do
                if ck[old] ~= nil then mm[new] = ck[old] end
            end
            db.mod.MinimapClock = nil
        end
        if db.modules.MinimapClock ~= nil then
            mm.clockOn = db.modules.MinimapClock and true or false
            if mm.clockOn then db.modules.Minimap = true end
            db.modules.MinimapClock = nil
        end
        if next(mm) then db.mod.Minimap = mm end
    end,
}
Migrations.steps = steps
Migrations.LATEST = #steps

function Migrations.Run(db, cdb)
    local from = tonumber(db.dbVersion) or 0
    for i = from + 1, #steps do
        local ok, err = pcall(steps[i], db, cdb)
        if not ok then
            -- stop here: the next login retries from the failed step instead of running on a half-migrated database
            if geterrorhandler then geterrorhandler()(err) end
            return false, i
        end
        db.dbVersion = i
    end
    return true
end
