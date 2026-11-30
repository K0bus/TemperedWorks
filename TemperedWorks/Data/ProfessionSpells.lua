local ADDON_NAME, CW = ...

-- Spells tied to each profession, keyed by skill line. Hand-written: spell ids are the Classic ids and are
-- checked in-game with `/tw spells` (it prints which ids the client recognises).
--   kind   "main" = the profession's own spell, "track" = tracking, "utility" = other profession spells
--   ranks  spell ids from the lowest to the highest rank; the highest one the player knows is shown
local function main(ranks) return { kind = "main", ranks = ranks } end
local function track(ranks) return { kind = "track", ranks = ranks } end
local function utility(ranks) return { kind = "utility", ranks = ranks } end

CW.ProfessionSpells = {
    [164] = { main({ 2018, 3100, 3538, 9785, 29844 }) },                              -- Blacksmithing
    [165] = { main({ 2108, 3104, 3811, 10662, 32549 }) },                             -- Leatherworking
    [171] = { main({ 2259, 3101, 3464, 11611, 28596 }) },                             -- Alchemy
    [185] = { main({ 2550, 3102, 3413, 18260, 33359 }), utility({ 818 }) },           -- Cooking (+ Basic Campfire)
    [186] = { main({ 2575, 2576, 3564, 10248, 29354 }), utility({ 2656 }), track({ 2580 }) }, -- Mining, Smelting, Find Minerals
    [197] = { main({ 3908, 3909, 3910, 12180, 26790 }) },                             -- Tailoring
    [202] = { main({ 4036, 4037, 4038, 12656, 30350 }) },                             -- Engineering
    [333] = { main({ 7411, 7412, 7413, 13920, 28029 }), utility({ 13262 }) },         -- Enchanting (+ Disenchant)
    [129] = { main({ 3273, 3274, 7924, 10846, 27028 }) },                             -- First Aid
    [182] = { main({ 2366, 2368, 3570, 11993, 28695 }), track({ 2383 }) },            -- Herbalism, Find Herbs
    [393] = { main({ 8613, 8617, 8618, 10768, 32678 }) },                             -- Skinning
    [356] = { main({ 7620, 7731, 7732, 18248, 33095 }) },                             -- Fishing
}
