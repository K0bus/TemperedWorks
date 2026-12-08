---
title: Ref API - C_AuctionHouse
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AuctionHouse` (namespace `C_AuctionHouse`) : 86 fonctions, 47 evenements, 16 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AuctionHouse.CalculateCommodityDeposit(itemID, duration, quantity) -> depositCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemID: number; duration: luaIndex; quantity: number
- Retours : depositCost: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.CalculateItemDeposit(item, duration, quantity) -> depositCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation; duration: luaIndex; quantity: number
- Retours : depositCost: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.CanCancelAuction(ownedAuctionID) -> canCancelAuction`
- Statut : **verifie en jeu : present**
- Arguments : ownedAuctionID: number
- Retours : canCancelAuction: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.CancelAuction(ownedAuctionID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : ownedAuctionID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.CancelCommoditiesPurchase()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)

### `C_AuctionHouse.CancelSell()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)

### `C_AuctionHouse.CloseAuctionHouse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI, Game)

### `C_AuctionHouse.ConfirmCommoditiesPurchase(itemID, quantity)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemID: number; quantity: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.ConfirmPostCommodity(item, duration, quantity, unitPrice)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation; duration: luaIndex; quantity: number; unitPrice: BigUInteger
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.ConfirmPostItem(item, duration, quantity, bid, buyout)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation; duration: luaIndex; quantity: number; bid: BigUInteger?; buyout: BigUInteger?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.FavoritesAreAvailable() -> favoritesAreAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Retours : favoritesAreAvailable: bool

### `C_AuctionHouse.GetAuctionInfoByID(auctionID) -> priceInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : auctionID: number
- Retours : priceInfo: AuctionInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetAuctionItemSubClasses(classID) -> subClasses`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : classID: number
- Retours : subClasses: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetAvailablePostCount(item) -> listCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation
- Retours : listCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetBidInfo(bidIndex) -> bid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : bidIndex: luaIndex
- Retours : bid: BidInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetBidType(bidTypeIndex) -> typeItemKey`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : bidTypeIndex: luaIndex
- Retours : typeItemKey: ItemKey?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetBids() -> bids`
- Statut : **verifie en jeu : present**
- Retours : bids: table<BidInfo>

### `C_AuctionHouse.GetBrowseResults() -> browseResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Retours : browseResults: table<BrowseResultInfo>

### `C_AuctionHouse.GetCancelCost(ownedAuctionID) -> cancelCost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : ownedAuctionID: number
- Retours : cancelCost: BigUInteger
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetCommoditySearchResultInfo(itemID, commoditySearchResultIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AuctionHouseUI)
- Arguments : itemID: number; commoditySearchResultIndex: luaIndex
- Retours : result: CommoditySearchResultInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetCommoditySearchResultsQuantity(itemID) -> totalQuantity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemID: number
- Retours : totalQuantity: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetExtraBrowseInfo(itemKey) -> extraInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : extraInfo: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetFilterGroups() -> filterGroups`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders, AuctionHouseUI)
- Retours : filterGroups: table<AuctionHouseFilterGroup>

### `C_AuctionHouse.GetItemCommodityStatus(item) -> isCommodity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation
- Retours : isCommodity: ItemCommodityStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemKeyFromItem(item) -> itemKey`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AuctionHouseUI)
- Arguments : item: ItemLocation
- Retours : itemKey: ItemKey
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemKeyInfo(itemKey, restrictQualityToFilter) -> itemKeyInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 22 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; restrictQualityToFilter: bool = False
- Retours : itemKeyInfo: ItemKeyInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemKeyRequiredLevel(itemKey) -> requiredLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : requiredLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemKeySampleLink(itemKey) -> sampleItemLink`
- Statut : **verifie en jeu : present**
- Role : Returns a link for an item in this key's results with player-applied enchants, gems and reforges stripped
- Usage dans l'UI Blizzard : 5 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : sampleItemLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemSearchResultInfo(itemKey, itemSearchResultIndex) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; itemSearchResultIndex: luaIndex
- Retours : result: ItemSearchResultInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetItemSearchResultsQuantity(itemKey) -> totalQuantity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : totalQuantity: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetMaxBidItemBid() -> maxBid`
- Statut : **verifie en jeu : present**
- Retours : maxBid: BigUInteger?

### `C_AuctionHouse.GetMaxBidItemBuyout() -> maxBuyout`
- Statut : **verifie en jeu : present**
- Retours : maxBuyout: BigUInteger?

### `C_AuctionHouse.GetMaxCommoditySearchResultPrice(itemID) -> maxUnitPrice`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number
- Retours : maxUnitPrice: BigUInteger?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetMaxItemSearchResultBid(itemKey) -> maxBid`
- Statut : **verifie en jeu : present**
- Arguments : itemKey: ItemKey
- Retours : maxBid: BigUInteger?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetMaxItemSearchResultBuyout(itemKey) -> maxBuyout`
- Statut : **verifie en jeu : present**
- Arguments : itemKey: ItemKey
- Retours : maxBuyout: BigUInteger?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetMaxOwnedAuctionBid() -> maxBid`
- Statut : **verifie en jeu : present**
- Retours : maxBid: BigUInteger?

### `C_AuctionHouse.GetMaxOwnedAuctionBuyout() -> maxBuyout`
- Statut : **verifie en jeu : present**
- Retours : maxBuyout: BigUInteger?

### `C_AuctionHouse.GetNumBidTypes() -> numBidTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Retours : numBidTypes: number

### `C_AuctionHouse.GetNumBids() -> numBids`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Retours : numBids: number

### `C_AuctionHouse.GetNumCommoditySearchResults(itemID) -> numSearchResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AuctionHouseUI)
- Arguments : itemID: number
- Retours : numSearchResults: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetNumItemSearchResults(itemKey) -> numItemSearchResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : numItemSearchResults: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetNumOwnedAuctionTypes() -> numOwnedAuctionTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Retours : numOwnedAuctionTypes: number

### `C_AuctionHouse.GetNumOwnedAuctions() -> numOwnedAuctions`
- Statut : **verifie en jeu : present**
- Retours : numOwnedAuctions: number

### `C_AuctionHouse.GetNumReplicateItems() -> numReplicateItems`
- Statut : **verifie en jeu : present**
- Retours : numReplicateItems: number

### `C_AuctionHouse.GetOwnedAuctionInfo(ownedAuctionIndex) -> ownedAuction`
- Statut : **verifie en jeu : present**
- Arguments : ownedAuctionIndex: luaIndex
- Retours : ownedAuction: OwnedAuctionInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetOwnedAuctionType(ownedAuctionTypeIndex) -> typeItemKey`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : ownedAuctionTypeIndex: luaIndex
- Retours : typeItemKey: ItemKey?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetOwnedAuctions() -> ownedAuctions`
- Statut : **verifie en jeu : present**
- Retours : ownedAuctions: table<OwnedAuctionInfo>

### `C_AuctionHouse.GetQuoteDurationRemaining() -> quoteDurationSeconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Retours : quoteDurationSeconds: number

### `C_AuctionHouse.GetReplicateItemBattlePetInfo(index) -> creatureID, displayID`
- Statut : **verifie en jeu : present**
- Arguments : index: number
- Retours : creatureID: number; displayID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetReplicateItemInfo(index) -> name, texture, count, qualityID, usable, level, levelType, minBid, minIncrement, buyoutPrice, bidAmount, highBidder, bidderFullName, owner, ownerFullName, saleStatus, itemID, hasAllInfo`
- Statut : **verifie en jeu : present**
- Arguments : index: number
- Retours : name: string?; texture: fileID?; count: number; qualityID: number; usable: bool?; level: number; levelType: string?; minBid: BigUInteger; minIncrement: BigUInteger; buyoutPrice: BigUInteger; bidAmount: BigUInteger; highBidder: string?; bidderFullName: string?; owner: string?; ownerFullName: string?; saleStatus: number; itemID: number; hasAllInfo: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetReplicateItemLink(index) -> itemLink`
- Statut : **verifie en jeu : present**
- Arguments : index: number
- Retours : itemLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetReplicateItemTimeLeft(index) -> timeLeft`
- Statut : **verifie en jeu : present**
- Arguments : index: number
- Retours : timeLeft: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.GetTimeLeftBandInfo(timeLeftBand) -> timeLeftMinSeconds, timeLeftMaxSeconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : timeLeftBand: AuctionHouseTimeLeftBand
- Retours : timeLeftMinSeconds: number; timeLeftMaxSeconds: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.HasFavorites() -> hasFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AuctionHouseUI)
- Retours : hasFavorites: bool

### `C_AuctionHouse.HasFullBidResults() -> hasFullBidResults`
- Statut : **verifie en jeu : present**
- Retours : hasFullBidResults: bool

### `C_AuctionHouse.HasFullBrowseResults() -> hasFullBrowseResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Retours : hasFullBrowseResults: bool

### `C_AuctionHouse.HasFullCommoditySearchResults(itemID) -> hasFullResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemID: number
- Retours : hasFullResults: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.HasFullItemSearchResults(itemKey) -> hasFullResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : hasFullResults: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.HasFullOwnedAuctionResults() -> hasFullOwnedAuctionResults`
- Statut : **verifie en jeu : present**
- Retours : hasFullOwnedAuctionResults: bool

### `C_AuctionHouse.HasMaxFavorites() -> hasMaxFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Retours : hasMaxFavorites: bool

### `C_AuctionHouse.HasSearchResults(itemKey) -> hasSearchResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : hasSearchResults: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.IsFavoriteItem(itemKey) -> isFavorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.IsSellItemValid(item, displayError) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AuctionHouseUI, UIPanels_Game)
- Arguments : item: ItemLocation; displayError: bool = True
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.IsThrottledMessageSystemReady() -> canSendThrottledMessage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Retours : canSendThrottledMessage: bool

### `C_AuctionHouse.MakeItemKey(itemID, itemLevel, itemSuffix, battlePetSpeciesID) -> itemKey`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (AuctionHouseUI)
- Arguments : itemID: number; itemLevel: number = 0; itemSuffix: number = 0; battlePetSpeciesID: number = 0
- Retours : itemKey: ItemKey
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.PlaceBid(auctionID, bidAmount)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : auctionID: number; bidAmount: BigUInteger
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.PostCommodity(item, duration, quantity, unitPrice) -> needsConfirmation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation; duration: luaIndex; quantity: number; unitPrice: BigUInteger
- Retours : needsConfirmation: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.PostItem(item, duration, quantity, bid, buyout) -> needsConfirmation`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : item: ItemLocation; duration: luaIndex; quantity: number; bid: BigUInteger?; buyout: BigUInteger?
- Retours : needsConfirmation: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.QueryBids(sorts, auctionIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : sorts: table<AuctionHouseSortType>; auctionIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.QueryOwnedAuctions(sorts)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : sorts: table<AuctionHouseSortType>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.RefreshCommoditySearchResults(itemID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.RefreshItemSearchResults(itemKey, minLevelFilter, maxLevelFilter)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; minLevelFilter: number?; maxLevelFilter: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.ReplicateItems()`
- Statut : **verifie en jeu : present**
- Role : This function should be used in place of an 'allItem' QueryAuctionItems call to query the entire auction house.

### `C_AuctionHouse.RequestMoreBrowseResults()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)

### `C_AuctionHouse.RequestMoreCommoditySearchResults(itemID) -> hasFullResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemID: number
- Retours : hasFullResults: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.RequestMoreItemSearchResults(itemKey) -> hasFullResults`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey
- Retours : hasFullResults: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.RequestOwnedAuctionBidderInfo(auctionID) -> bidderName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : auctionID: number
- Retours : bidderName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SearchForFavorites(sorts)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : sorts: table<AuctionHouseSortType>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SearchForItemKeys(itemKeys, sorts)`
- Statut : **verifie en jeu : present**
- Arguments : itemKeys: table<ItemKey>; sorts: table<AuctionHouseSortType>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SendBrowseQuery(query)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : query: AuctionHouseBrowseQuery
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SendSearchQuery(itemKey, sorts, separateOwnerItems, minLevelFilter, maxLevelFilter)`
- Statut : **verifie en jeu : present**
- Role : Search queries are restricted to 100 calls per minute. These should not be used to query the entire auction house. See ReplicateItems
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; sorts: table<AuctionHouseSortType>; separateOwnerItems: bool; minLevelFilter: number = 0; maxLevelFilter: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SendSellSearchQuery(itemKey, sorts, separateOwnerItems)`
- Statut : **verifie en jeu : present**
- Role : Search queries are restricted to 100 calls per minute. These should not be used to query the entire auction house. See ReplicateItems. ItemKey should have its iLVL and suffix cleared before calling.
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; sorts: table<AuctionHouseSortType>; separateOwnerItems: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SetFavoriteItem(itemKey, setFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AuctionHouseUI)
- Arguments : itemKey: ItemKey; setFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.ShouldAutoPopulatePrice() -> shouldAutoPopulatePrice`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI)
- Retours : shouldAutoPopulatePrice: bool

### `C_AuctionHouse.StartCommoditiesPurchase(itemID, quantity)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AuctionHouseUI)
- Arguments : itemID: number; quantity: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AuctionHouse.SupportsCopperValues() -> supportsCopperValues`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (AuctionHouseUI, MoneyFrame)
- Retours : supportsCopperValues: bool

## Evenements

### `AUCTION_CANCELED`
- Arguments : auctionID: number

### `AUCTION_HOUSE_AUCTION_CREATED`
- Role : This signal is not used in the base UI but is included for AddOn ease-of-use.
- Arguments : auctionID: number

### `AUCTION_HOUSE_AUCTIONS_EXPIRED`
- Arguments : auctionID: number

### `AUCTION_HOUSE_BROWSE_FAILURE`
- Arguments : aucun documente

### `AUCTION_HOUSE_BROWSE_RESULTS_ADDED`
- Arguments : addedBrowseResults: table<BrowseResultInfo>

### `AUCTION_HOUSE_BROWSE_RESULTS_UPDATED`
- Arguments : aucun documente

### `AUCTION_HOUSE_CLOSED`
- Arguments : aucun documente

### `AUCTION_HOUSE_DISABLED`
- Arguments : aucun documente

### `AUCTION_HOUSE_FAVORITES_UPDATED`
- Arguments : aucun documente

### `AUCTION_HOUSE_ITEM_DELIVERY_DELAY_UPDATE`
- Arguments : purchasedItemDeliveryDelay: number; cancelledItemDeliveryDelay: number

### `AUCTION_HOUSE_NEW_BID_RECEIVED`
- Arguments : auctionID: number

### `AUCTION_HOUSE_NEW_RESULTS_RECEIVED`
- Role : This signal is not used in the base UI but is included for AddOn ease-of-use. Payload is nil for browse queries.
- Arguments : itemKey: ItemKey?

### `AUCTION_HOUSE_POST_ERROR`
- Arguments : aucun documente

### `AUCTION_HOUSE_POST_WARNING`
- Arguments : aucun documente

### `AUCTION_HOUSE_PURCHASE_COMPLETED`
- Arguments : auctionID: number

### `AUCTION_HOUSE_SCRIPT_DEPRECATED`
- Arguments : aucun documente

### `AUCTION_HOUSE_SHOW`
- Arguments : aucun documente

### `AUCTION_HOUSE_SHOW_COMMODITY_WON_NOTIFICATION`
- Arguments : commodityName: string; commodityQuantity: number

### `AUCTION_HOUSE_SHOW_ERROR`
- Arguments : error: AuctionHouseError

### `AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION`
- Arguments : notification: AuctionHouseNotification; text: string; auctionID: number?

### `AUCTION_HOUSE_SHOW_NOTIFICATION`
- Arguments : notification: AuctionHouseNotification

### `AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED`
- Arguments : aucun documente

### `AUCTION_HOUSE_THROTTLED_MESSAGE_QUEUED`
- Arguments : aucun documente

### `AUCTION_HOUSE_THROTTLED_MESSAGE_RESPONSE_RECEIVED`
- Arguments : aucun documente

### `AUCTION_HOUSE_THROTTLED_MESSAGE_SENT`
- Arguments : aucun documente

### `AUCTION_HOUSE_THROTTLED_SYSTEM_READY`
- Arguments : aucun documente

### `AUCTION_MULTISELL_FAILURE`
- Arguments : aucun documente

### `AUCTION_MULTISELL_START`
- Arguments : numRepetitions: number

### `AUCTION_MULTISELL_UPDATE`
- Arguments : createdCount: number; totalToCreate: number

### `BID_ADDED`
- Arguments : bidID: number

### `BIDS_UPDATED`
- Arguments : aucun documente

### `COMMODITY_PRICE_UNAVAILABLE`
- Arguments : aucun documente

### `COMMODITY_PRICE_UPDATED`
- Arguments : updatedUnitPrice: BigUInteger; updatedTotalPrice: BigUInteger

### `COMMODITY_PURCHASE_FAILED`
- Arguments : aucun documente

### `COMMODITY_PURCHASE_SUCCEEDED`
- Arguments : aucun documente

### `COMMODITY_PURCHASED`
- Arguments : itemID: number; quantity: number

### `COMMODITY_SEARCH_RESULTS_ADDED`
- Arguments : itemID: number

### `COMMODITY_SEARCH_RESULTS_RECEIVED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `COMMODITY_SEARCH_RESULTS_UPDATED`
- Arguments : itemID: number
- Restrictions : UniqueEvent

### `EXTRA_BROWSE_INFO_RECEIVED`
- Arguments : itemID: number

### `ITEM_KEY_ITEM_INFO_RECEIVED`
- Arguments : itemID: number

### `ITEM_PURCHASED`
- Arguments : itemID: number

### `ITEM_SEARCH_RESULTS_ADDED`
- Arguments : itemKey: ItemKey

### `ITEM_SEARCH_RESULTS_UPDATED`
- Arguments : itemKey: ItemKey; newAuctionID: number?
- Restrictions : UniqueEvent

### `OWNED_AUCTION_BIDDER_INFO_RECEIVED`
- Arguments : auctionID: number; bidderName: cstring

### `OWNED_AUCTIONS_UPDATED`
- Arguments : aucun documente

### `REPLICATE_ITEM_LIST_UPDATE`
- Arguments : aucun documente

## Types

### `AuctionHouseFilterCategory` (Enumeration)
- Valeurs : Uncategorized=0, Equipment=1, Rarity=2

### `AuctionStatus` (Enumeration)
- Valeurs : Active=0, Sold=1

### `ItemCommodityStatus` (Enumeration)
- Valeurs : Unknown=0, Item=1, Commodity=2

### `AuctionHouseBrowseQuery` (Structure)
- Champs : searchString: string; sorts: table<AuctionHouseSortType>; minLevel: number?; maxLevel: number?; filters: table<AuctionHouseFilter>?; itemClassFilters: table<AuctionHouseItemClassFilter>?

### `AuctionHouseFilterGroup` (Structure)
- Champs : category: AuctionHouseFilterCategory; filters: table<AuctionHouseFilter>

### `AuctionHouseItemClassFilter` (Structure)
- Champs : classID: number; subClassID: number?; inventoryType: InventoryType?

### `AuctionHouseSortType` (Structure)
- Champs : sortOrder: AuctionHouseSortOrder; reverseSort: bool

### `AuctionInfo` (Structure)
- Champs : itemKey: ItemKey; itemLink: string?; minBid: WOWMONEY?; bidAmount: WOWMONEY?; buyoutAmount: WOWMONEY?; bidder: WOWGUID?

### `BidInfo` (Structure)
- Champs : auctionID: number; itemKey: ItemKey; itemLink: string?; timeLeft: AuctionHouseTimeLeftBand; minBid: BigUInteger?; bidAmount: BigUInteger?; buyoutAmount: BigUInteger?; bidder: WOWGUID?

### `BrowseResultInfo` (Structure)
- Champs : itemKey: ItemKey; appearanceLink: string?; totalQuantity: number; minPrice: BigUInteger; containsOwnerItem: bool

### `CommoditySearchResultInfo` (Structure)
- Champs : itemID: number; quantity: number; unitPrice: BigUInteger; auctionID: number; owners: table<string>; totalNumberOfOwners: number; timeLeftSeconds: number?; numOwnerItems: number; containsOwnerItem: bool; containsAccountItem: bool

### `ItemKey` (Structure)
- Champs : itemID: number; itemLevel: number = 0; itemSuffix: number = 0; battlePetSpeciesID: number = 0

### `ItemKeyInfo` (Structure)
- Champs : itemID: number; battlePetSpeciesID: number; itemName: string; battlePetLink: string?; appearanceLink: string?; quality: ItemQuality; iconFileID: number; isPet: bool; isCommodity: bool; isEquipment: bool

### `ItemSearchResultInfo` (Structure)
- Champs : itemKey: ItemKey; owners: table<string>; totalNumberOfOwners: number; timeLeft: AuctionHouseTimeLeftBand; auctionID: number; quantity: number; itemLink: string?; containsOwnerItem: bool; containsAccountItem: bool; containsSocketedItem: bool; bidder: WOWGUID?; minBid: BigUInteger?; bidAmount: BigUInteger?; buyoutAmount: BigUInteger?; timeLeftSeconds: number?

### `OwnedAuctionInfo` (Structure)
- Champs : auctionID: number; itemKey: ItemKey; itemLink: string?; status: AuctionStatus; quantity: number; timeLeftSeconds: number?; timeLeft: AuctionHouseTimeLeftBand?; bidAmount: BigUInteger?; buyoutAmount: BigUInteger?; bidder: string?

### `ReplicateItemInfo` (Structure)
- Champs : name: string?; texture: fileID?; count: number; qualityID: number; usable: bool?; level: number; levelType: string?; minBid: BigUInteger; minIncrement: BigUInteger; buyoutPrice: BigUInteger; bidAmount: BigUInteger; highBidder: string?; bidderFullName: string?; owner: string?; ownerFullName: string?; saleStatus: number; itemID: number; hasAllInfo: bool?

