C_TradeSkillUI = { GetRecipeSchematic = function(id) return { outputItemID = 900 + id, quantityMin = 1, quantityMax = 1,
  reagentSlotSchematics = { { reagentType = 1, quantityRequired = 2, reagents = { { itemID = 100 } } },
                            { reagentType = 1, quantityRequired = 1, reagents = { { itemID = 101 } } } } } end }
Enum = { CraftingReagentType = { Basic = 1 } }
C_Item = { GetItemCount = function(id) return id == 100 and 10 or 0 end, GetItemInfo = function(id) return "Item"..id end, GetItemInfoInstant = function() return 1,2,3,4,5 end }
local prices = { [100] = 1000, [101] = 5000, [912] = 40000 }
Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(c, id) return prices[id] end, GetVendorPriceByItemID = function() return nil end } } }
local CW = { db = {} }
local ld = function(f) assert(loadfile((os.getenv("CW_ROOT") or ".") .. "/TemperedWorks/" .. f))("TemperedWorks", CW) end
ld("ShoppingList.lua"); ld("Craft/SelfCraft.lua")
local steps = { { status = "active", recipeID = 12, remaining = 10, safe = 12 }, { status = "done", recipeID = 12, remaining = 0 } }
local list, sum = CW.ShoppingList:Compute(steps)
assert(sum.prices and sum.cost == 20*1000 + 10*5000, sum.cost)       -- 20x item100 + 10x item101
assert(sum.buy == 10*1000 + 10*5000, sum.buy)                        -- have 10 of item100
assert(math.abs(sum.resale - 10*40000*0.95) < 1e-6, sum.resale)
assert(math.abs(sum.net - (sum.cost - sum.resale)) < 1e-6)
Auctionator = nil
local _, s2 = CW.ShoppingList:Compute(steps); assert(not s2.prices)
print("price ok", sum.cost, sum.buy, sum.resale, sum.net)
