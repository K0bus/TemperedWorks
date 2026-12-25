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
    -- 8: the three auction house modules become one, AuctionHouse, with a switch per part. Each part keeps the state it had (a module
    -- never touched counts as its default: shopping list on, the others off); the sale duration and minimum gain move over.
    function(db)
        db.mod, db.modules = db.mod or {}, db.modules or {}
        local old = { { "AuctionList", "shopping" }, { "AuctionSellList", "sell" }, { "AuctionSell", "quick" } }
        local seen
        for _, o in ipairs(old) do if db.modules[o[1]] ~= nil or db.mod[o[1]] ~= nil then seen = true end end
        if not seen then return end
        local ah, any = db.mod.AuctionHouse or {}, false
        for _, o in ipairs(old) do
            local name, key = o[1], o[2]
            local on = db.modules[name]
            if on == nil then on = (name == "AuctionList") end
            ah[key], any = on and true or false, any or on
            for _, k in ipairs({ "duration", "minGain" }) do
                if ah[k] == nil and type(db.mod[name]) == "table" then ah[k] = db.mod[name][k] end
            end
            db.modules[name], db.mod[name] = nil, nil
            if db.autoDisabled then db.autoDisabled[name] = nil end
        end
        db.modules.AuctionHouse, db.mod.AuctionHouse = any, ah
    end,
    -- 9: four more merges. PriceTip and Farm become parts of Tooltip (switches price, farm; Tooltip's own look is the switch look), SpellBook a
    -- part of ClassTrainer (switch book), Flight a part of Navigation (switch flight). A part keeps the state it had (a module never touched
    -- counts as its default) and brings its settings; the module is on when any of its old pieces was. A reskin-only spell book (trainer off)
    -- starts with the trainer notifications off; a Flight-only setup now also has Navigation on.
    function(db)
        db.mod, db.modules = db.mod or {}, db.modules or {}
        local function state(name, default)
            local v = db.modules[name]
            if v == nil then v = default end
            return v and true or false
        end
        -- into: the module that stays; baseSwitch: the switch standing for the stay-behind module's own feature (nil: it is the module itself)
        local function fold(into, intoDefault, baseSwitch, parts)
            local seen = db.modules[into] ~= nil or db.mod[into] ~= nil
            for _, p in ipairs(parts) do if db.modules[p[1]] ~= nil or db.mod[p[1]] ~= nil then seen = true end end
            if not seen then return end
            local t = db.mod[into] or {}
            local baseOn = state(into, intoDefault)
            local any = baseOn
            if baseSwitch then t[baseSwitch] = baseOn end
            for _, p in ipairs(parts) do
                local name, switch, default = p[1], p[2], p[3]
                local on = state(name, default)
                t[switch], any = on, any or on
                local src = db.mod[name]
                if type(src) == "table" then
                    for i = 4, #p do if src[p[i]] ~= nil then t[p[i]] = src[p[i]] end end
                end
                db.modules[name], db.mod[name] = nil, nil
                if db.autoDisabled then db.autoDisabled[name] = nil end
            end
            db.modules[into], db.mod[into] = any, t
            return t, baseOn
        end
        fold("Tooltip", false, "look", {
            { "PriceTip", "price", false, "auction", "vendor", "best" },
            { "Farm", "farm", false, "rows", "slack", "pinMobs", "pinElites", "pinNodes" } })
        local ct, ctOn = fold("ClassTrainer", true, nil, { { "SpellBook", "book", true, "skin", "tab" } })
        if ct and not ctOn then ct.remind, ct.ranks = false, false end
        fold("Navigation", true, nil, { { "Flight", "flight", true, "width", "routes", "speed" } })
    end,
    -- the profession and dungeon guides became children of one "Guides" module: their account-wide options move to it
    function(db)
        db.mod, db.modules = db.mod or {}, db.modules or {}
        local into = db.mod.Guides or {}
        local moved
        for _, name in ipairs({ "ProfGuide", "DungeonGuide" }) do
            for k, v in pairs(db.mod[name] or {}) do
                if into[k] == nil then into[k], moved = v, true end
            end
            db.mod[name] = nil
            if db.modules[name] == false and db.modules.Guides == nil then db.modules.Guides = false end -- a guide switched off by hand: keep it off
        end
        if moved then db.mod.Guides = into end
    end,
    -- the raid frames became a part of the unit frames (switch raid): their settings move over as "raid" + the old key (width ->
    -- raidWidth). Raid frames on with the unit frames off: the unit frames come on with only the raid part, every other frame off and
    -- the game's own player, target, focus, pet and party frames left as they were.
    function(db)
        db.mod, db.modules = db.mod or {}, db.modules or {}
        if db.modules.RaidFrames == nil and db.mod.RaidFrames == nil then return end
        local uf = db.mod.UnitFrames or {}
        for k, v in pairs(type(db.mod.RaidFrames) == "table" and db.mod.RaidFrames or {}) do
            if type(k) == "string" then uf["raid" .. k:sub(1, 1):upper() .. k:sub(2)] = v end
        end
        local rfOn = db.modules.RaidFrames == true -- the raid frames were off unless chosen
        uf.raid = rfOn
        if rfOn and db.modules.UnitFrames ~= true then
            db.modules.UnitFrames = true
            for _, k in ipairs({ "showPlayer", "showTarget", "showFocus", "showPet", "showToT", "showParty",
                "hidePlayer", "hideTarget", "hideFocus", "hidePet", "hideParty" }) do uf[k] = false end
        end
        db.modules.RaidFrames, db.mod.RaidFrames = nil, nil
        if db.autoDisabled then db.autoDisabled.RaidFrames = nil end
        db.mod.UnitFrames = uf
    end,
    -- class kit cooldown bar: the icon keeps its colours while it recharges (grey looked like another icon)
    function(db)
        local ck = db.mod and db.mod.ClassKit
        if ck then ck.cdDesat = false end
    end,
    -- quest tracker: only the quests the player tracks are listed (the others sit in a folded line), so the zone auto-tracking is off
    function(db)
        local qt = db.mod and db.mod.QuestTracker
        if qt then qt.autoTrack = false end
    end,
    -- compact frames: the party block has its own saved place now (it shared the raid block's); start it where the player had put the raid
    function(db)
        local hud = db.hud
        if type(hud) == "table" and type(hud.raid_frames) == "table" and hud.party_frames == nil then
            local c = {}
            for k, v in pairs(hud.raid_frames) do c[k] = v end
            hud.party_frames = c
        end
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
