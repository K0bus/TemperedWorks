local ADDON_NAME, CW = ...
local L = CW.L

-- Auction house: ONE module made of three parts, each with its own switch in its settings: the Shopping list tab (AuctionList.lua),
-- the To sell tab (AuctionSellList.lua) and the quick sale panel (AuctionSell.lua). Each file gets its part with `AH:Part(key)`
-- (Modules.lua): events, ticker and settings like a module, running only while the module and its switch are on.

local DURATION = { { 1, L["12 hours"] }, { 2, L["24 hours"] }, { 3, L["48 hours"] } }

local CORNERS = { { "TOPRIGHT", L["Top right"] }, { "TOPLEFT", L["Top left"] }, { "BOTTOMRIGHT", L["Bottom right"] }, { "BOTTOMLEFT", L["Bottom left"] } }

local AH = CW.Modules.Register("AuctionHouse", {
    category = "economy",
    title = L["Auction house"],
    desc = L["Tabs and panels added to the auction house: the shopping list of missing materials, your items to sell and a quick sale."],
    defaults = { shopping = true, sell = false, quick = false, scan = true, scanBg = true, scanText = true, scanScale = 100, scanCorner = "TOPRIGHT", duration = 2, minGain = 0 },
    options = {
        { key = "shopping", basic = true, group = L["Tabs and panels"], type = "check", label = L["Shopping list tab"],
          hint = L["A Shopping list tab to search and buy the missing materials of your list (commodities)."] },
        { key = "sell", basic = true, group = L["Tabs and panels"], type = "check", label = L["To sell tab"],
          hint = L["A To sell tab: your commodities by category, auction vs vendor, sold in two clicks."] },
        { key = "quick", basic = true, group = L["Tabs and panels"], type = "check", label = L["Quick sale panel"],
          hint = L["Next to the Sell tab: the current lowest price, the total and deposit, and one Confirm click to post a commodity."] },
        { key = "scan", basic = true, group = L["Tabs and panels"], type = "check", label = L["Scan progress bar"],
          hint = L["A magnifier gauge above the top right corner of the auction house window that follows Auctionator's scans, whatever tab is open."] },
        { key = "scanBg", basic = true, group = L["Scan progress bar"], type = "check", label = L["Background"],
          hint = L["The panel behind the scan gauge. Off: only the magnifier, the gauge and the text."] },
        { key = "scanText", group = L["Scan progress bar"], type = "check", label = L["Text"],
          hint = L["Title, percentage, elapsed time and estimated time left next to the gauge. Off: the gauge alone."] },
        { key = "scanScale", group = L["Scan progress bar"], type = "number", min = 60, max = 200, step = 10, label = L["Scan gauge size (%)"],
          hint = L["Size of the scan gauge."] },
        { key = "scanCorner", group = L["Scan progress bar"], type = "choice", choices = CORNERS, label = L["Scan gauge corner"],
          hint = L["Which corner of the auction house window the scan gauge sits on, outside it."] },
        { key = "duration", basic = true, group = L["Sale"], type = "choice", choices = DURATION,
          label = L["Duration"], hint = L["How long the auction lasts."] },
        { key = "minGain", group = L["Sale"], type = "number", min = 0, max = 100, step = 1, label = L["Minimum gain over the vendor (%)"],
          hint = L["The auction is advised only when it nets at least this much more than the vendor pays."] },
    },
})
CW.AuctionHouse = AH
