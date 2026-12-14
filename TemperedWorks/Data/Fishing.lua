local ADDON_NAME, CW = ...

-- Fishing data and pure rules (tested offline in tests/test_fishing.lua).
--
-- Zones: `full` = the fishing skill at which nothing gets away any more (Classic rule: about 5x the zone's mob level;
-- values from the warcraft.wiki "Fishing locations" table for zones the Cataclysm did not rebuild, rule of thumb for the
-- others). The lowest skill that catches anything is `full - 95` (Classic thresholds: Ashenvale 55/150, Dun Morogh 1/25).
-- These are estimates: the module learns the real threshold of every zone from your own casts (see FD.Learned).
-- Fish lists are the TYPICAL catches of the zone's skill bracket and waters (item ids; names and icons come from the
-- client, so they are localized). What you really caught somewhere is recorded and shown first.
local FD = {}
CW.FishingData = FD

local floor, max = math.floor, math.max

----------------------------------------------------------------------
-- Items
----------------------------------------------------------------------
-- kinds: fish, rare (trophy fish: sell to a vendor or Nat Pagle), chest, clam, quest
FD.ITEMS = {
    -- 1-75
    [6291] = "fish",  -- Raw Brilliant Smallfish
    [6303] = "fish",  -- Raw Slitherskin Mackerel
    [6299] = "fish",  -- Sickly Looking Fish
    [6643] = "clam",  -- Bloated Smallfish (opens)
    [6289] = "fish",  -- Raw Longjaw Mud Snapper
    [6317] = "fish",  -- Raw Loch Frenzy
    [6522] = "fish",  -- Deviate Fish
    [12238] = "quest", -- Darkshore Grouper
    [6645] = "clam",  -- Bloated Mud Snapper
    [6292] = "rare",  -- 10 Pound Mud Snapper
    [6294] = "rare",  -- 12 Pound Mud Snapper
    [6295] = "rare",  -- 15 Pound Mud Snapper
    -- 75-225
    [6308] = "fish",  -- Raw Bristle Whisker Catfish
    [6361] = "fish",  -- Raw Rainbow Fin Albacore
    [6358] = "fish",  -- Oily Blackmouth
    [21071] = "fish", -- Raw Sagefish
    [6362] = "fish",  -- Raw Rockscale Cod
    [6359] = "fish",  -- Firefin Snapper
    [8365] = "fish",  -- Raw Mithril Head Trout
    [6647] = "clam",  -- Bloated Catfish
    [6309] = "rare",  -- 17 Pound Catfish
    [6310] = "rare",  -- 19 Pound Catfish
    [6311] = "rare",  -- 22 Pound Catfish
    -- 225-300+
    [4603] = "fish",  -- Raw Spotted Yellowtail
    [21153] = "fish", -- Raw Greater Sagefish
    [13422] = "fish", -- Stonescale Eel
    [8366] = "clam",  -- Bloated Trout
    [13754] = "fish", -- Raw Glossy Mightfish
    [13755] = "fish", -- Winter Squid
    [13756] = "fish", -- Raw Summer Bass
    [13757] = "fish", -- Lightning Eel
    [13758] = "fish", -- Raw Redgill
    [13759] = "fish", -- Raw Nightfin Snapper
    [13760] = "fish", -- Raw Sunscale Salmon
    [13888] = "fish", -- Darkclaw Lobster
    [13889] = "fish", -- Raw Whitescale Salmon
    [13893] = "fish", -- Large Raw Mightfish
    [13881] = "clam", -- Bloated Redgill
    [13891] = "clam", -- Bloated Salmon
    -- clams
    [5523] = "clam",  -- Small Barnacled Clam
    [5524] = "clam",  -- Thick-shelled Clam
    [7973] = "clam",  -- Big-mouth Clam
    [15874] = "clam", -- Soft-shelled Clam
    -- floating crates and chests
    [6351] = "chest", [6352] = "chest", [6353] = "chest", [6354] = "chest", [6355] = "chest", [6356] = "chest", [6357] = "chest",
    [13874] = "chest", [13875] = "chest", [13918] = "chest", [21113] = "chest", [21150] = "chest", [21228] = "chest",
    -- Nat Pagle and the Stranglethorn contest
    [16967] = "quest", -- Feralas Ahi
    [16968] = "quest", -- Sar'theris Striker
    [16969] = "quest", -- Savage Coast Blue Sailfin
    [16970] = "quest", -- Misty Reed Mahi Mahi
    [19807] = "quest", -- Speckled Tastyfish
}

-- Fish caught only at some hours (server time) or seasons. Hours: four 6-hour blocks, "peak" / "low" / nil (none).
-- Classic: Nightfin peaks 0-6 h, none 12-18 h; Sunscale peaks 12-18 h, none 0-6 h. Summer Bass in the warm half of
-- the year, Winter Squid in the cold half (months, approximate).
FD.TIMED = {
    [13759] = { hours = { "peak", "low", nil, "low" } },  -- blocks 0-6, 6-12, 12-18, 18-24
    [13760] = { hours = { nil, "low", "peak", "low" } },
    [13756] = { months = { [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1 } },
    [13755] = { months = { [10] = 1, [11] = 1, [12] = 1, [1] = 1, [2] = 1, [3] = 1 } },
}

-- Typical catches per skill bracket (the zone's `full`) and kind of water.
local B = {
    [25]  = { fresh = { 6291, 6299, 6643 }, sea = { 6303, 6291, 6643 }, chest = { 6351, 6352 } },
    [75]  = { fresh = { 6289, 6308, 6299, 21071, 6645, 6292, 6294, 6295 }, sea = { 6303, 6361, 6358, 5523 }, chest = { 6352, 6353, 6354 } },
    [150] = { fresh = { 6308, 8365, 21071, 6647, 6309, 6310, 6311 }, sea = { 6361, 6362, 6358, 6359, 5524 }, chest = { 6355, 6356, 6357 } },
    [225] = { fresh = { 8365, 21153, 8366 }, sea = { 4603, 6362, 6359, 6358, 13422, 7973 }, chest = { 13874, 13875 } },
    [300] = { fresh = { 13758, 13759, 13760, 13754, 21153, 13889, 13881, 13891 },
              sea = { 13754, 13756, 13755, 13757, 13893, 13888, 13422, 4603, 15874 }, chest = { 13918, 21113, 21150, 21228 } },
}
FD.BRACKETS = B

----------------------------------------------------------------------
-- Zones (Classic uiMapIDs, same as Data/Gathering.lua). water: "fresh", "sea" or "both".
----------------------------------------------------------------------
local function z(full, water, extra) return { full = full, water = water, extra = extra } end
FD.ZONES = {
    [1429] = z(25, "fresh"),                -- Elwynn Forest
    [1426] = z(25, "fresh"),                -- Dun Morogh
    [1420] = z(25, "fresh"),                -- Tirisfal Glades
    [1411] = z(25, "sea"),                  -- Durotar
    [1412] = z(25, "fresh"),                -- Mulgore
    [1438] = z(25, "both"),                 -- Teldrassil
    [1455] = z(25, "fresh"),                -- Ironforge
    [1457] = z(25, "fresh"),                -- Darnassus
    [1454] = z(25, "fresh"),                -- Orgrimmar
    [1456] = z(25, "fresh"),                -- Thunder Bluff
    [1453] = z(75, "both"),                 -- Stormwind City
    [1458] = z(75, "fresh"),                -- Undercity
    [1436] = z(75, "sea"),                  -- Westfall
    [1432] = z(75, "fresh", { 6317 }),      -- Loch Modan
    [1433] = z(75, "fresh"),                -- Redridge Mountains
    [1421] = z(75, "both"),                 -- Silverpine Forest
    [1439] = z(75, "sea", { 12238 }),       -- Darkshore
    [1413] = z(75, "both", { 6522 }),       -- The Barrens (Deviate Fish in the oases)
    [1431] = z(150, "fresh"),               -- Duskwood
    [1437] = z(150, "both"),                -- Wetlands
    [1424] = z(150, "both"),                -- Hillsbrad Foothills
    [1440] = z(150, "both"),                -- Ashenvale
    [1442] = z(150, "fresh"),               -- Stonetalon Mountains
    [1417] = z(150, "both"),                -- Arathi Highlands (Forbidding Sea: higher)
    [1441] = z(225, "fresh"),               -- Thousand Needles
    [1434] = z(225, "sea", { 16969, 19807 }), -- Stranglethorn Vale
    [1443] = z(225, "sea", { 16968 }),      -- Desolace
    [1445] = z(225, "both"),                -- Dustwallow Marsh
    [1425] = z(225, "fresh"),               -- The Hinterlands
    [1422] = z(225, "fresh"),               -- Western Plaguelands
    [1435] = z(300, "fresh", { 16970 }),    -- Swamp of Sorrows
    [1444] = z(300, "both", { 16967 }),     -- Feralas
    [1446] = z(300, "sea"),                 -- Tanaris
    [1447] = z(300, "sea"),                 -- Azshara
    [1448] = z(300, "fresh"),               -- Felwood
    [1450] = z(300, "fresh"),               -- Moonglade
    [1423] = z(300, "fresh"),               -- Eastern Plaguelands
    [1449] = z(375, "fresh"),               -- Un'Goro Crater
    [1430] = z(425, "fresh"),               -- Deadwind Pass
    [1451] = z(425, "sea"),                 -- Silithus
    [1452] = z(425, "fresh"),               -- Winterspring
}

-- Fishing poles (main hand) and lures (temporary enchant). Bonuses are the Classic ones; the game's own skill modifier is
-- what the module trusts, these only name the parts of it.
FD.POLES = { [6256] = 0, [6365] = 5, [12225] = 3, [6366] = 15, [6367] = 20, [19022] = 25, [19970] = 35 }
FD.LURES = {            -- { bonus, minimum skill }
    [6529] = { 25, 1 },     -- Shiny Bauble
    [6530] = { 50, 50 },    -- Nightcrawlers
    [6811] = { 50, 50 },    -- Aquadynamic Fish Lens
    [6532] = { 75, 100 },   -- Bright Baubles
    [7307] = { 75, 100 },   -- Flesh Eating Worm
    [6533] = { 100, 100 },  -- Aquadynamic Fish Attractor
}
-- Fishing schools (game objects): loot from one of them marks a school, its spot is remembered.
FD.SCHOOLS = { [180582] = true, [180655] = true, [180656] = true, [180657] = true, [180658] = true, [180662] = true,
    [180663] = true, [180664] = true, [180682] = true, [180683] = true, [180684] = true, [180685] = true, [180712] = true,
    [180750] = true, [180751] = true, [180752] = true, [180184] = true, [180248] = true }
FD.SPELLS = { 7620, 7731, 7732, 18248, 33095 } -- Fishing ranks (the cast is the same spell name)
FD.SKILL_LINE = 356

----------------------------------------------------------------------
-- Pure rules
----------------------------------------------------------------------
--- Lowest skill that catches anything in a zone whose no-get-away skill is `full`.
function FD.Min(full) return max(1, (full or 1) - 95) end

--- Skill bracket of a zone (the key of FD.BRACKETS).
function FD.Bracket(full)
    if not full or full <= 25 then return 25 elseif full <= 75 then return 75 elseif full <= 150 then return 150
    elseif full <= 225 then return 225 end
    return 300
end

--- Estimated chance (0-1) that a cast at effective skill `eff` lands a catch where nothing gets away from `full` on.
--- Under the minimum nothing but junk comes up (0); in between the chance grows linearly (an estimate: the real curve
--- is not published, the module corrects it with what you observe).
function FD.CatchChance(eff, full)
    if not (eff and full) then return nil end
    local lo = FD.Min(full)
    if eff >= full then return 1 end
    if eff < lo then return 0 end
    if full <= lo then return 1 end
    return (eff - lo) / (full - lo)
end

local cache = {}
--- The zone's entry with its typical fish: { full, water, fish = { item ids, extras first } } or nil.
function FD.Zone(mapID)
    local zd = mapID and FD.ZONES[mapID]
    if not zd then return nil end
    if cache[mapID] then return cache[mapID] end
    local b, seen, list = B[FD.Bracket(zd.full)], {}, {}
    local function add(id) if not seen[id] then seen[id] = true; list[#list + 1] = id end end
    for _, id in ipairs(zd.extra or {}) do add(id) end
    if zd.water ~= "sea" then for _, id in ipairs(b.fresh) do add(id) end end
    if zd.water ~= "fresh" then for _, id in ipairs(b.sea) do add(id) end end
    for _, id in ipairs(b.chest) do add(id) end
    local out = { full = zd.full, water = zd.water, fish = list }
    cache[mapID] = out
    return out
end

--- Availability of `item` at server `hour` (0-23) and `month` (1-12): "peak", "low", "none", or nil (no rule: always).
function FD.Window(item, hour, month)
    local t = FD.TIMED[item]
    if not t then return nil end
    if t.hours and hour then
        local w = t.hours[floor(hour / 6) % 4 + 1]
        if not w then return "none" end
        if w == "peak" then return "peak" end
        return "low"
    end
    if t.months and month then return t.months[month] and "peak" or "none" end
    return nil
end

--- Minutes until `item` can be caught again (0 when it can now, nil when it has no hour rule).
function FD.MinutesUntil(item, hour, minute)
    local t = FD.TIMED[item]
    if not (t and t.hours and hour) then return nil end
    local now = hour * 60 + (minute or 0)
    for step = 0, 4 do
        local block = (floor(hour / 6) + step) % 4
        if t.hours[block + 1] then
            if step == 0 then return 0 end
            local start = (floor(hour / 6) + step) * 360
            return start - now
        end
    end
    return nil
end

--- Stranglethorn Fishing Extravaganza: Sunday 14:00-16:00 server time. `wday` 1 = Sunday (os/date convention).
--- Returns "on", minutes left | "soon", minutes to the start (within 24 h) | nil.
function FD.Contest(wday, hour, minute)
    if not (wday and hour) then return nil end
    local now = hour * 60 + (minute or 0)
    if wday == 1 and now >= 14 * 60 and now < 16 * 60 then return "on", 16 * 60 - now end
    if wday == 1 and now < 14 * 60 then return "soon", 14 * 60 - now end
    if wday == 7 then return "soon", 24 * 60 - now + 14 * 60 end
    return nil
end

--- Best lure from `bag` (itemID -> count) usable at base skill `skill` (highest bonus first). Returns its id or nil.
function FD.BestLure(bag, skill)
    local best, bonus
    for id, l in pairs(FD.LURES) do
        if (bag[id] or 0) > 0 and (skill or 0) >= l[2] and (not bonus or l[1] > bonus or (l[1] == bonus and id < best)) then
            best, bonus = id, l[1]
        end
    end
    return best
end

--- Best fishing pole in `bag` (itemID -> count), or nil.
function FD.BestPole(bag)
    local best, bonus
    for id, b in pairs(FD.POLES) do
        if (bag[id] or 0) > 0 and (not bonus or b > bonus or (b == bonus and id < best)) then best, bonus = id, b end
    end
    return best
end

local CITIES = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }
--- Zones where `eff` catches everything (no get-away), the hardest first (closest to your skill): up to `n` mapIDs.
--- Cities are left out. Zones in `exclude` (a set) too.
function FD.SureZones(eff, n, exclude)
    local list = {}
    for map, zd in pairs(FD.ZONES) do
        if not CITIES[map] and not (exclude and exclude[map]) and eff and zd.full <= eff then list[#list + 1] = map end
    end
    table.sort(list, function(a, b)
        local fa, fb = FD.ZONES[a].full, FD.ZONES[b].full
        if fa ~= fb then return fa > fb end
        return a < b
    end)
    while #list > (n or 3) do table.remove(list) end
    return list
end

----------------------------------------------------------------------
-- Learning: one record per zone (and per place inside it): rec = { casts, catches, escapes, items = { [id] = n },
-- gotAway = highest effective skill a fish got away at, clean = { [skill] = casts without escape } }
----------------------------------------------------------------------
function FD.NewRecord() return { casts = 0, catches = 0, escapes = 0, items = {}, clean = {} } end

--- A cast ended in a catch of `items` (list of { id, count }) at effective skill `eff`.
function FD.RecordCatch(rec, items, eff)
    rec.casts, rec.catches = rec.casts + 1, rec.catches + 1
    for _, it in ipairs(items or {}) do rec.items[it[1]] = (rec.items[it[1]] or 0) + (it[2] or 1) end
    if eff then rec.clean[eff] = (rec.clean[eff] or 0) + 1 end
end

--- A fish got away at effective skill `eff`.
function FD.RecordEscape(rec, eff)
    rec.casts, rec.escapes = rec.casts + 1, rec.escapes + 1
    if eff and (not rec.gotAway or eff > rec.gotAway) then rec.gotAway = eff end
end

--- The no-get-away skill your casts prove: higher than the highest skill a fish got away at, and at most the lowest skill
--- that made `need` clean casts in a row above it. Returns lo, hi (either may be nil) - `full` lies in (lo, hi].
function FD.Learned(rec, need)
    need = need or 20
    if not rec then return nil end
    local lo = rec.gotAway and rec.gotAway + 1 or nil
    local hi, run = nil, 0
    local skills = {}
    for s in pairs(rec.clean) do if not lo or s >= lo then skills[#skills + 1] = s end end
    table.sort(skills)
    for _, s in ipairs(skills) do
        run = run + rec.clean[s]
        if run >= need then hi = s; break end
    end
    return lo, hi
end

--- The zone threshold to use: the shipped estimate moved inside what your casts proved.
function FD.Threshold(full, rec)
    local lo, hi = FD.Learned(rec)
    local f = full
    if lo and (not f or f < lo) then f = lo end
    if hi and (not f or f > hi) then f = hi end
    return f, (lo or hi) and true or false
end

--- Observed catch share (0-1) and the number of casts behind it; nil under `minCasts`.
function FD.Observed(rec, minCasts)
    if not rec or rec.casts < (minCasts or 10) then return nil, rec and rec.casts or 0 end
    return rec.catches / rec.casts, rec.casts
end

--- Share (0-1) of `item` among everything caught in `rec`, or nil.
function FD.ItemShare(rec, item)
    if not rec then return nil end
    local total = 0
    for _, n in pairs(rec.items) do total = total + n end
    if total == 0 then return nil end
    return (rec.items[item] or 0) / total
end

----------------------------------------------------------------------
-- Session
----------------------------------------------------------------------
function FD.NewSession(t)
    return { start = t, active = 0, casts = 0, catches = 0, escapes = 0, items = {}, value = 0, skillStart = nil,
        skillNow = nil, ups = {} }
end

--- Per-hour rates of a session: catches/h, value/h (copper), or nil while under a minute of active fishing.
function FD.Rates(s)
    if not s or s.active < 60 then return nil end
    local h = s.active / 3600
    return s.catches / h, s.value / h
end

--- A skill point was gained after `casts` casts since the previous one: remember the last few (for the ETA).
function FD.RecordSkillUp(s, casts)
    local u = s.ups
    u[#u + 1] = casts
    if #u > 6 then table.remove(u, 1) end
end

--- Casts expected for the next point: the mean of the last points (nil before the first one).
function FD.CastsPerPoint(s)
    if not s or #s.ups == 0 then return nil end
    local sum = 0
    for _, n in ipairs(s.ups) do sum = sum + n end
    return sum / #s.ups
end

--- Seconds until the next skill point: casts per point x seconds per cast, minus the casts made since the last point.
function FD.NextPointETA(s, sinceLast)
    local per = FD.CastsPerPoint(s)
    if not per or s.casts == 0 or s.active <= 0 then return nil end
    local left = max(0, per - (sinceLast or 0))
    return left * s.active / s.casts
end

--- "h:mm:ss" (or "m:ss" under an hour).
function FD.Clock(sec)
    sec = max(0, floor(sec or 0))
    local h, m, s = floor(sec / 3600), floor(sec % 3600 / 60), sec % 60
    if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
    return string.format("%d:%02d", m, s)
end

--- Colour key of a catch chance (Theme palette): red under the minimum, orange, yellow, then green at 100 %.
function FD.ChanceColor(p)
    if not p then return "muted" end
    if p <= 0 then return "remaining" elseif p < 0.5 then return "orange" elseif p < 1 then return "yellow" end
    return "green"
end


----------------------------------------------------------------------
-- Angler's journal (account-wide): every item ever fished, totals, records, milestones.
-- j = { items = { [id] = { n, first, last, firstMap, zones = { [mapID] = n }, best (most in one session) } },
--       totals = { casts, catches, escapes, active, value, sessions }, records = { [key] = { v, t, map } } }
----------------------------------------------------------------------
function FD.NewJournal()
    return { items = {}, totals = { casts = 0, catches = 0, escapes = 0, active = 0, value = 0, sessions = 0 }, records = {} }
end

function FD.JournalCast(j) j.totals.casts = j.totals.casts + 1 end
function FD.JournalEscape(j) j.totals.escapes = j.totals.escapes + 1 end

--- A catch of `items` ({ id, count }) at time `t` in zone `map`; `ses` = the session's own counts (for "most in one session").
function FD.JournalCatch(j, items, t, map, ses)
    j.totals.catches = j.totals.catches + 1
    for _, it in ipairs(items or {}) do
        local id, n = it[1], it[2] or 1
        local e = j.items[id]
        if not e then e = { n = 0, first = t, firstMap = map, zones = {} }; j.items[id] = e end
        e.n, e.last = e.n + n, t
        if map then e.zones[map] = (e.zones[map] or 0) + n end
        local s = ses and ses[id]
        if s and s > (e.best or 0) then e.best = s end
    end
end

--- Fill an empty journal from the per-zone learning records (catches made before the journal existed).
function FD.JournalBackfill(j, learn)
    for map, e in pairs(learn or {}) do
        local rec = e.zone
        if rec then
            j.totals.casts = j.totals.casts + (rec.casts or 0)
            j.totals.catches = j.totals.catches + (rec.catches or 0)
            j.totals.escapes = j.totals.escapes + (rec.escapes or 0)
            for id, n in pairs(rec.items or {}) do
                local it = j.items[id]
                if not it then it = { n = 0, zones = {}, firstMap = map }; j.items[id] = it end
                it.n = it.n + n
                it.zones[map] = (it.zones[map] or 0) + n
            end
        end
    end
    return j
end

--- Mastery tier of a fish caught `n` times: 0-5 (10, 50, 100, 250, 500), and the next goal (nil at the top).
FD.MASTERY = { 10, 50, 100, 250, 500 }
function FD.Mastery(n)
    local tier = 0
    for i, goal in ipairs(FD.MASTERY) do if (n or 0) >= goal then tier = i end end
    return tier, FD.MASTERY[tier + 1]
end

--- The zone where an item was caught the most (mapID, count), or nil.
function FD.BestZone(e)
    local best, bn
    for map, n in pairs(e and e.zones or {}) do
        if not bn or n > bn or (n == bn and map < best) then best, bn = map, n end
    end
    return best, bn
end

--- A finished session (summary from the module: active, catches, casts, value, points, map, t) updates totals and records.
--- Records: longest, most catches, best catches/hour and gold/hour (sessions of 10 minutes or more), most points.
function FD.JournalSession(j, s)
    j.totals.sessions = (j.totals.sessions or 0) + 1
    local function rec(key, v)
        if v and v > 0 and (not j.records[key] or v > j.records[key].v) then j.records[key] = { v = v, t = s.t, map = s.map } end
    end
    rec("longest", s.active)
    rec("catches", s.catches)
    rec("points", s.points)
    if (s.active or 0) >= 600 then
        rec("perHour", s.catches / (s.active / 3600))
        rec("goldHour", (s.value or 0) / (s.active / 3600))
    end
end

--- Fish worth collecting (fish, trophies, quest fish), in id order.
function FD.Collectible()
    local out = {}
    for id, k in pairs(FD.ITEMS) do if k == "fish" or k == "rare" or k == "quest" then out[#out + 1] = id end end
    table.sort(out)
    return out
end

--- Zones whose typical list holds `item` (mapIDs, sorted).
function FD.ZonesOf(item)
    local out = {}
    for map in pairs(FD.ZONES) do
        for _, id in ipairs(FD.Zone(map).fish) do if id == item then out[#out + 1] = map; break end end
    end
    table.sort(out)
    return out
end

local NAT_PAGLE = { 16967, 16968, 16969, 16970 }
FD.NAT_PAGLE = NAT_PAGLE

----------------------------------------------------------------------
-- Milestones: a catalogue of goals, each read from the journal. { id, cat, goal, v = value key or item = id, icon }
-- `icon` = an item id (its icon) or one of our icon names. Titles and texts live in UI/FishingJournal.lua.
----------------------------------------------------------------------
FD.GOAL_CATS = { "catches", "collection", "fish", "rare", "treasure", "zones", "time", "skill", "sessions" }
local G = {}
local function goal(id, cat, n, v, icon) G[#G + 1] = { id = id, cat = cat, goal = n, v = type(v) == "string" and v or nil, item = type(v) == "number" and v or nil, icon = icon } end
-- catches
for _, n in ipairs({ 1, 10, 50, 100, 250, 500, 1000, 2500, 5000, 10000 }) do goal("c" .. n, "catches", n, "catches", "fish") end
goal("escape50", "catches", 50, "escapes", "fish")
-- collection
for _, n in ipairs({ 5, 10, 20, 30 }) do goal("d" .. n, "collection", n, "distinct", "actions_codex_book") end
goal("dall", "collection", 0, "distinct", "actions_codex_book") -- goal = every fish of the journal (set below)
goal("m3", "collection", 1, "mastery3", "fantasy_swords_crest")
goal("m5", "collection", 1, "mastery5", "fantasy_swords_crest")
goal("m5x5", "collection", 5, "mastery5", "fantasy_swords_crest")
-- remarkable fish
goal("night1", "fish", 1, 13759, 13759); goal("night20", "fish", 20, 13759, 13759)
goal("sun1", "fish", 1, 13760, 13760); goal("sun20", "fish", 20, 13760, 13760)
goal("bass", "fish", 1, 13756, 13756); goal("squid", "fish", 1, 13755, 13755)
goal("deviate", "fish", 20, 6522, 6522); goal("grouper", "fish", 10, 12238, 12238)
goal("oily", "fish", 40, 6358, 6358); goal("firefin", "fish", 40, 6359, 6359)
goal("eel", "fish", 40, 13422, 13422); goal("lightning", "fish", 10, 13757, 13757)
goal("sage", "fish", 20, 21153, 21153); goal("lobster", "fish", 20, 13888, 13888)
goal("whitescale", "fish", 50, 13889, 13889); goal("mightfish", "fish", 20, 13893, 13893)
goal("tasty", "fish", 40, 19807, 19807); goal("pagle", "fish", #NAT_PAGLE, "natPagle", 16967)
-- trophies
goal("t1", "rare", 1, "trophies", 6295); goal("t10", "rare", 10, "trophies", 6295); goal("t50", "rare", 50, "trophies", 6311)
goal("tk3", "rare", 3, "trophyKinds", 6309); goal("tkall", "rare", 6, "trophyKinds", 6311)
-- treasure
goal("chest1", "treasure", 1, "chests", "fantasy_winged_chest"); goal("chest10", "treasure", 10, "chests", "fantasy_winged_chest")
goal("chest50", "treasure", 50, "chests", "fantasy_winged_chest")
goal("clam10", "treasure", 10, "clams", 5523); goal("clam50", "treasure", 50, "clams", 5524); goal("clam200", "treasure", 200, "clams", 7973)
goal("gold1", "treasure", 10000, "value", "nav_money_bag"); goal("gold10", "treasure", 100000, "value", "nav_money_bag")
goal("gold100", "treasure", 1000000, "value", "nav_money_bag")
-- zones
for _, n in ipairs({ 3, 5, 10, 20, 30 }) do goal("z" .. n, "zones", n, "zones", "nav_treasure_map") end
-- time
for _, n in ipairs({ 1, 5, 10, 24, 50, 100 }) do goal("h" .. n, "time", n, "hours", "nav_clock") end
-- skill
for _, n in ipairs({ 75, 150, 225, 300 }) do goal("s" .. n, "skill", n, "skill", "micro_prof") end
-- sessions and records
goal("ses10", "sessions", 10, "sessions", "fantasy_banner_guild"); goal("ses50", "sessions", 50, "sessions", "fantasy_banner_guild")
goal("rc50", "sessions", 50, "recordCatches", "role_bolt"); goal("rc100", "sessions", 100, "recordCatches", "role_bolt")
goal("rc200", "sessions", 200, "recordCatches", "role_bolt")
goal("ph100", "sessions", 100, "recordPerHour", "role_bolt"); goal("ph150", "sessions", 150, "recordPerHour", "role_bolt")
goal("gh1", "sessions", 10000, "recordGold", "nav_money_bag"); goal("gh5", "sessions", 50000, "recordGold", "nav_money_bag")
goal("pts10", "sessions", 10, "recordPoints", "micro_prof")
FD.GOALS = G

--- The values the goals read, from the journal `j` and the current fishing rank `skill`.
function FD.GoalContext(j, skill)
    local items, T, R = j.items, j.totals, j.records or {}
    local c = { catches = T.catches or 0, escapes = T.escapes or 0, value = T.value or 0, sessions = T.sessions or 0,
        hours = floor((T.active or 0) / 3600), skill = skill or 0, distinct = 0, mastery3 = 0, mastery5 = 0, trophies = 0,
        trophyKinds = 0, chests = 0, clams = 0, zones = 0, natPagle = 0,
        recordCatches = R.catches and R.catches.v or 0, recordPerHour = R.perHour and R.perHour.v or 0,
        recordGold = R.goldHour and R.goldHour.v or 0, recordPoints = R.points and R.points.v or 0 }
    local maps = {}
    for id, e in pairs(items) do
        local k, n = FD.ITEMS[id], e.n or 0
        if n > 0 then
            if k == "fish" or k == "rare" or k == "quest" then c.distinct = c.distinct + 1 end
            if k == "rare" then c.trophies = c.trophies + n; c.trophyKinds = c.trophyKinds + 1 end
            if k == "chest" then c.chests = c.chests + n end
            if k == "clam" then c.clams = c.clams + n end
            local tier = FD.Mastery(n)
            if tier >= 3 then c.mastery3 = c.mastery3 + 1 end
            if tier >= 5 then c.mastery5 = c.mastery5 + 1 end
            for map in pairs(e.zones or {}) do maps[map] = true end
        end
    end
    for _ in pairs(maps) do c.zones = c.zones + 1 end
    for _, id in ipairs(NAT_PAGLE) do if items[id] and items[id].n > 0 then c.natPagle = c.natPagle + 1 end end
    return c
end

--- Every goal with its progress: { g = goal, have, goal, done, at (time it was first seen done) }.
function FD.Milestones(j, skill)
    local c, out = FD.GoalContext(j, skill), {}
    local all = #FD.Collectible()
    for _, g in ipairs(G) do
        local n = g.goal
        if g.id == "dall" then n = all end
        local have = g.item and (j.items[g.item] and j.items[g.item].n or 0) or c[g.v] or 0
        out[#out + 1] = { g = g, id = g.id, have = math.min(have, n), goal = n, done = have >= n and n > 0, at = j.goals and j.goals[g.id] }
    end
    return out
end

--- Marks the goals reached since last time (j.goals[id] = time `t`) and returns them (a list of milestone entries).
function FD.UpdateGoals(j, skill, t)
    j.goals = j.goals or {}
    local new = {}
    for _, m in ipairs(FD.Milestones(j, skill)) do
        if m.done and not j.goals[m.id] then j.goals[m.id] = t; m.at = t; new[#new + 1] = m end
    end
    return new
end
