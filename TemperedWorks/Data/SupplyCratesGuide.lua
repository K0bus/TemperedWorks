-- Guide texts of the Crates tab (UI/CratesView.lua). Written for TemperedWorks from the facts of the Forever crates system;
-- hand-editable: English is the key, the French lines are in Locales/frFR.lua.
local ADDON_NAME, CW = ...
local L = CW.L

CW.SupplyCratesGuide = {
    { id = "basics", title = L["What waylaid crates are"], bullets = {
        L["Monsters from level 10 can drop an unlabeled waylaid crate; they also turn up in damaged chests and dungeons."],
        L["Drop rates are low, roughly 0.4% to 4% per kill."],
        L["Right-click it to read the label: it becomes one of 30 typed crates (plants, ore, textiles, curiosities, cloth and hides, bars, engineering parts)."],
        L["Tiers need these levels: Apprentice 10, Journeyman 10, Expert 20, Artisan 35. The tier follows the level of the monster that dropped it."],
        L["Empty crates are not bound, so you can trade, mail or sell them on the auction house, often cheaply. Buying them is the quick way to get some."],
    } },
    { id = "filling", title = L["Filling a crate"], bullets = {
        L["A crate needs only ONE lot from its list. The lots are alternatives, not a shopping list, and the favor is the same whichever lot you use."],
        L["No profession is needed, only the level of the crate. Herbs or ore bought at the auction house work fine."],
        L["You can add materials in several steps. Once the lot is complete, the crate becomes a sealed crate bound to you, and sealed crates stack up to 5."],
        L["Quirk: the 40 linen cloth lot of the apprentice textile crate may be refused, because linen stacks by 20. Use the 20 light leather lot instead."],
    } },
    { id = "turnin", title = L["Turning in crates and what they pay"], bullets = {
        L["Alliance: Marcy Fournier at Three Corners, Redridge Mountains (9.5, 71.0), for the Azeroth Commerce Authority."],
        L["Horde: Dokimi, just west of the Crossroads in The Barrens (50.0, 29.2), for Durotar Supply and Logistics."],
        L["Each sealed crate is a short repeatable quest that pays favor and a little money: 50 copper per favor."],
        L["Raw-material crates pay 5 favor (Apprentice), 10 (Journeyman) and 15 (Expert); processed crates pay double, 10, 20 and 30. Artisan reward not confirmed yet."],
        L["Your very first crate also gives a one-time Shipping Label quest at the camp: 50 favor and 2000 reputation. It does not use up the crate."],
    } },
    { id = "reputation", title = L["Favor versus reputation"], bullets = {
        L["Favor is what you spend, and it belongs to one character: it cannot be traded or mailed. Reputation is the gate that decides which recipes you may buy."],
        L["Turned-in crates give favor but no reputation, except the very first one. Reputation comes from craftsman commissions and Forged Delivery Receipts."],
        L["Craftsman commissions give 75 reputation (Journeyman), 125 (Expert) and 200 (Artisan), once a day each. No profession is needed."],
        L["A Forged Delivery Receipt costs 15 favor (Friendly) and turns any empty crate into 50 reputation. It is unlimited, so it turns spare favor into reputation."],
        L["Thresholds: 3000 for Friendly, then 6000 more for Honored, 12000 for Revered and 21000 for Exalted (42000 in total). The Diplomat heritage talent adds 10% reputation."],
    } },
    { id = "rewards", title = L["What favor buys"], bullets = {
        L["Over 300 recipes across seven professions: leatherworking, tailoring, blacksmithing, enchanting, alchemy, engineering and cooking. Prices run from 30 to 360 favor."],
        L["Neutral: cheapest recipes and profession certifications. Friendly: mid-tier recipes. Certifications cost 1000 favor each and unlock a title for the whole account."],
        L["Honored unlocks the best recipes, the toy quest and the Forger's Quill. Revered unlocks the pet, and Exalted the mount and the tabard."],
        L["Reins of the Pack Kodo: 6000 favor, Exalted, level 60, account-wide mount. Packmule Treat: 1500 favor, Revered."],
        L["Advertising License Application: 1200 favor, Honored, starts the toy quest. Faction tabard: 200 favor, Exalted."],
        L["Most recipe patterns are bind-on-pickup and meant for your own use, and the gear sells poorly. Enchants, consumables, bags and engineering gadgets are the ones worth selling."],
    } },
    { id = "cheap", title = L["Getting favor cheaply"], bullets = {
        L["Compare crates by the cost of one favor: (empty crate price + cheapest lot price - money paid back) / favor. Not by their sticker price."],
        L["Processed crates pay double, and curiosities, engineering parts and bars are often the cheapest favor. Plants and ore are usually the most expensive."],
        L["If your own herbs or ore sell for more than the favor is worth, sell them and buy a cheaper crate instead."],
        L["Never vendor or delete an empty crate you won't fill: sell it to other players, or use a receipt to turn it into 50 reputation. Engineers can craft the parts."],
        L["Turn in several sealed crates at once when you pass the camp, and buy only the recipes you will really use."],
    } },
    { id = "talent", title = L["The Performance Bonus talent"], bullets = {
        L["Heritage talent in the Professions tree, 3 ranks: each rank gives a 5% chance, up to 15%, that a turned-in crate pays double favor."],
        L["Average gain: +5%, +10% or +15% favor. It requires Bountiful Harvest at 5/5 first."],
        L["It is worth it only if you turn in many crates. Moving the points later costs gold."],
    } },
    { id = "camps", title = L["The two camps"], bullets = {
        L["Each camp has a crate intake NPC, a supply officer (pet, toy, tabard), a mount handler and one recipe vendor per profession."],
        L["Alliance, Three Corners: Marcy Fournier 9.5, 71.0; Tamelyn Aldridge (officer) 10.6, 71.4; Huey Valradieux (mount) 8.5, 72.0."],
        L["Horde, Crossroads: Dokimi 50.0, 29.2; Gishah (officer) 49.4, 29.4; Okamache (mount) 49.6, 28.8."],
        L["Crates, rewards, prices and reputation are identical for both factions."],
        L["Three wandering NPCs change daily in each camp, for example an auctioneer or a banker."],
    } },
}
