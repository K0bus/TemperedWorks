-- What Merchant's Favor buys, from the Forever guides (not read from the game). Hand-written.
-- Reputation is the faction's cumulative standing: Neutral 0, Friendly 3000, Honored 9000, Revered 21000, Exalted 42000.
-- Item ids are Wowhead Forever's; a { alliance, horde } pair when the item differs by faction.
local ADDON_NAME, CW = ...
local L = CW.L

CW.SupplyCratesRewards = {
    faction = { 2586, 2587 }, -- { Azeroth Commerce Authority (Alliance), Durotar Supply and Logistics (Horde) }
    ranks = { { L["Neutral"], 0 }, { L["Friendly"], 3000 }, { L["Honored"], 9000 }, { L["Revered"], 21000 }, { L["Exalted"], 42000 } },
    -- name, favor cost, rank needed (1 Neutral .. 5 Exalted), note, item id
    items = {
        { name = L["Profession certification (x6)"], cost = 1000, rank = 1, note = L["Unlocks a title for your account; 300 skill in the profession to wear it."], id = 271621 },
        { name = L["Forged Delivery Receipt"], cost = 15, rank = 2, note = L["Turns an empty crate into 50 reputation. Unlimited."], id = 262902 },
        { name = L["Forger's Quill"], cost = 15, rank = 3, note = L["Swaps a craftsman commission for another of the same tier."], id = 262896 },
        { name = L["Advertising License Application"], cost = 1200, rank = 3, note = L["Starts the quest that gives the Tradeskill Sign toy."], id = { 270888, 270887 } },
        { name = L["Packmule Treat"], cost = 1500, rank = 4, note = L["The Minimule companion."], id = 284664 },
        { name = L["Faction tabard"], cost = 200, rank = 5, note = L["Tabard of the faction you trade with."], id = { 262765, 262764 } },
        { name = L["Reins of the Pack Kodo"], cost = 6000, rank = 5, note = L["Account-wide mount; needs level 60 and Journeyman Riding."], id = 262766 },
    },
    -- recipes per profession: skill line (banner), count, favor price per rank (Neutral, Friendly, Honored), vendor { alliance, horde }
    professions = {
        { line = 165, name = L["Leatherworking"], count = 81, tiers = { { 30 }, { 60 }, { 90 } }, vendor = { "Daniel Chantepoint", "Pawani" } },
        { line = 197, name = L["Tailoring"], count = 67, tiers = { { 30 }, { 60 }, { 90 } }, vendor = { "Mivin Tissombre", "Jim'bek" } },
        { line = 164, name = L["Blacksmithing"], count = 61, tiers = { { 30 }, { 60 }, { 90, 120 } }, vendor = { "Stondry Sombremartel", "Gor'mak" } },
        { line = 333, name = L["Enchanting"], count = 39, tiers = { { 45 }, { 120 }, { 180, 240 } }, vendor = { "Alynsia", "Bénéris" } },
        { line = 171, name = L["Alchemy"], count = 28, tiers = { { 45 }, { 120 }, { 180, 240 } }, vendor = { "Nina Feucertain", "Apothicaire Durelle" } },
        { line = 202, name = L["Engineering"], count = 28, tiers = { { 45 }, { 180 }, { 270, 360 } }, vendor = { "Fritz Féplouf", "Foiramorce" } },
        { line = 185, name = L["Cooking"], count = 6, tiers = { { 30 }, { 60 }, { 90 } }, vendor = { "Kalsey Sanden", "Aza'bek" } },
    },
}
