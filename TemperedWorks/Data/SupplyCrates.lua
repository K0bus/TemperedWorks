-- Waylaid crates (Merchant's Favor). Hand-written from Wowhead Forever (crate item pages: item ids, rank, lots) and the
-- crate table of the Forever guides. A lot = { itemID, qty }: a crate is filled with ONE lot of its list, whatever the lot.
-- fam: "raw" crates (plants, ore, textiles, curiosities) give half the favor of "processed" ones (cloth, bars, parts).
-- rank: 1 apprentice, 2 journeyman, 3 expert, 4 artisan.
local ADDON_NAME, CW = ...

CW.SupplyCrates = {
    -- favor per rank (nil = not confirmed yet: artisan crates), by family
    favor = { raw = { 5, 10, 15 }, processed = { 10, 20, 30 } },
    refundPerFavor = 50, -- copper paid on top of the favor: 2.5 silver for 5 favor, 5 for 10, 7.5 for 15 (guides)
    -- "kind" = the crate's family label; plants split in two from the expert rank
    crates = {
        -- plants
        { id = 248682, kind = "plants", rank = 1, fam = "raw", lots = { { 2447, 20 }, { 765, 20 }, { 2449, 10 }, { 785, 10 }, { 2450, 10 } } },
        { id = 248686, kind = "plants", rank = 2, fam = "raw", lots = { { 3820, 10 }, { 2453, 10 }, { 3355, 10 }, { 3369, 10 }, { 3356, 10 } } },
        { id = 248690, kind = "earthyPlants", rank = 3, fam = "raw", lots = { { 3357, 20 }, { 3818, 10 }, { 3821, 10 }, { 3358, 10 } } },
        { id = 248691, kind = "floweringPlants", rank = 3, fam = "raw", lots = { { 3819, 10 }, { 4625, 10 }, { 8831, 20 }, { 8836, 10 } } },
        { id = 248695, kind = "earthyPlants", rank = 4, fam = "raw", lots = { { 13464, 10 }, { 8838, 20 }, { 8839, 10 }, { 8845, 10 }, { 8846, 10 } } },
        { id = 248696, kind = "floweringPlants", rank = 4, fam = "raw", lots = { { 13463, 20 }, { 13465, 20 }, { 13466, 20 }, { 13467, 20 } } },
        -- ore
        { id = 248683, kind = "ore", rank = 1, fam = "raw", lots = { { 2770, 20 }, { 2771, 20 } } },
        { id = 248687, kind = "ore", rank = 2, fam = "raw", lots = { { 2775, 10 }, { 2772, 20 } } },
        { id = 248692, kind = "ore", rank = 3, fam = "raw", lots = { { 2776, 10 }, { 3858, 20 } } },
        { id = 248697, kind = "ore", rank = 4, fam = "raw", lots = { { 7911, 10 }, { 10620, 20 }, { 11370, 20 } } },
        -- textiles
        { id = 248684, kind = "textiles", rank = 1, fam = "raw", lots = { { 2589, 40 }, { 2318, 20 } } },
        { id = 248688, kind = "textiles", rank = 2, fam = "raw", lots = { { 2592, 20 }, { 4306, 40 }, { 2319, 20 } } },
        { id = 248693, kind = "textiles", rank = 3, fam = "raw", lots = { { 4338, 40 }, { 4234, 20 } } },
        { id = 248698, kind = "textiles", rank = 4, fam = "raw", lots = { { 14047, 40 }, { 4304, 20 }, { 8170, 20 } } },
        -- curiosities (enchanting materials)
        { id = 248685, kind = "curiosities", rank = 1, fam = "raw", lots = { { 10940, 20 }, { 10939, 4 }, { 10978, 6 }, { 11084, 2 } } },
        { id = 248689, kind = "curiosities", rank = 2, fam = "raw", lots = { { 11083, 20 }, { 11082, 4 }, { 11138, 6 }, { 11139, 2 } } },
        { id = 248694, kind = "curiosities", rank = 3, fam = "raw", lots = { { 11137, 20 }, { 11135, 4 }, { 11177, 6 }, { 11178, 2 } } },
        { id = 248699, kind = "curiosities", rank = 4, fam = "raw", lots = { { 11176, 20 }, { 11175, 4 }, { 14343, 6 }, { 14344, 2 } } },
        -- cloth and leather (processed)
        { id = 248702, kind = "fabrics", rank = 1, fam = "processed", lots = { { 4231, 2 }, { 2996, 20 } } },
        { id = 248705, kind = "fabrics", rank = 2, fam = "processed", lots = { { 2997, 6 }, { 4305, 10 }, { 4233, 2 } } },
        { id = 248708, kind = "fabrics", rank = 3, fam = "processed", lots = { { 4339, 8 }, { 4236, 2 } } },
        { id = 248711, kind = "fabrics", rank = 4, fam = "processed", lots = { { 14048, 8 }, { 8172, 2 } } },
        -- bars
        { id = 248703, kind = "ingots", rank = 1, fam = "processed", lots = { { 2840, 20 }, { 3576, 20 }, { 2841, 10 } } },
        { id = 248706, kind = "ingots", rank = 2, fam = "processed", lots = { { 2842, 10 }, { 3575, 20 } } },
        { id = 248709, kind = "ingots", rank = 3, fam = "processed", lots = { { 3860, 20 }, { 3859, 15 }, { 3577, 10 } } },
        { id = 248712, kind = "ingots", rank = 4, fam = "processed", lots = { { 11371, 2 }, { 6037, 10 }, { 12359, 20 } } },
        -- engineering parts
        { id = 248704, kind = "parts", rank = 1, fam = "processed", lots = { { 4359, 16 }, { 4361, 16 }, { 4363, 4 } } },
        { id = 248707, kind = "parts", rank = 2, fam = "processed", lots = { { 4371, 8 }, { 4375, 7 }, { 4382, 4 }, { 10558, 45 } } },
        { id = 248710, kind = "parts", rank = 3, fam = "processed", lots = { { 4387, 8 }, { 10559, 5 }, { 10560, 12 }, { 10561, 5 } } },
        { id = 248713, kind = "parts", rank = 4, fam = "processed", lots = { { 15994, 5 }, { 18631, 5 }, { 16000, 2 } } },
    },
}
