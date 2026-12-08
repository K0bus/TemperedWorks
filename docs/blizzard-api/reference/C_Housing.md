---
title: Ref API - C_Housing
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingUI` (namespace `C_Housing`) : 62 fonctions, 39 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Housing.AcceptNeighborhoodOwnership()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)

### `C_Housing.CanEditCharter() -> canEditCharter`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCharter)
- Retours : canEditCharter: bool

### `C_Housing.CanTakeReportScreenshot(plotIndex) -> reason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ReportFrameShared)
- Arguments : plotIndex: number
- Retours : reason: InvalidPlotScreenshotReason
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.CreateGuildNeighborhood(neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)
- Arguments : neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.CreateNeighborhoodCharter(neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)
- Arguments : neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.DeclineNeighborhoodOwnership()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)

### `C_Housing.DoesFactionMatchNeighborhood(neighborhoodGUID) -> factionMatches`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : neighborhoodGUID: WOWGUID
- Retours : factionMatches: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.EditNeighborhoodCharter(neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)
- Arguments : neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetCurrentHouseInfo() -> houseInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingDashboard, HousingCornerstone, HousingControls)
- Retours : houseInfo: HouseInfo?

### `C_Housing.GetCurrentHouseLevelFavor(houseGuid)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, StatusTrackingBar)
- Arguments : houseGuid: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetCurrentHouseRefundAmount() -> refundAmount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseSettings)
- Retours : refundAmount: number

### `C_Housing.GetCurrentNeighborhoodGUID() -> neighborhoodGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard)
- Retours : neighborhoodGUID: WOWGUID?

### `C_Housing.GetHouseLevelFavorForLevel(level) -> houseFavor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (HousingDashboard, StatusTrackingBar)
- Arguments : level: number
- Retours : houseFavor: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetHouseLevelRewardsForLevel(level)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Arguments : level: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetHousingAccessFlags() -> accessFlags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseSettings)
- Retours : accessFlags: HouseSettingFlags

### `C_Housing.GetMaxHouseLevel() -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, StatusTrackingBar)
- Retours : level: number

### `C_Housing.GetNeighborhoodTextureSuffix(neighborhoodGUID) -> neighborhoodTextureSuffix`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HousingHouseFinder, HousingDashboard)
- Arguments : neighborhoodGUID: WOWGUID
- Retours : neighborhoodTextureSuffix: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetOthersOwnedHouses(playerGUID, bnetID, isInPlayersGuild)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseList)
- Arguments : playerGUID: WOWGUID?; bnetID: number?; isInPlayersGuild: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetPlayerOwnedHouses()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTutorials, HousingDashboard)

### `C_Housing.GetTrackedHouseGuid() -> trackedHouse`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (StatusTrackingBar, HousingDashboard)
- Retours : trackedHouse: WOWGUID?

### `C_Housing.GetUIMapIDForNeighborhood(neighborhoodGuid) -> uiMapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : neighborhoodGuid: WOWGUID
- Retours : uiMapID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.GetVisitCooldownInfo() -> spellCooldownInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : spellCooldownInfo: SpellCooldownInfo
- Restrictions : MayReturnNothing

### `C_Housing.HasHousingExpansionAccess() -> hasAccess`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : hasAccess: bool

### `C_Housing.HouseFinderDeclineNeighborhoodInvitation()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)

### `C_Housing.HouseFinderIgnoreNeighborhood(neighborhoodGuid)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : neighborhoodGuid: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.HouseFinderRequestNeighborhoods()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingHouseFinder)

### `C_Housing.HouseFinderRequestReservationAndPort(neighborhoodGuid, plotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : neighborhoodGuid: WOWGUID; plotID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.IsHousingMarketCartFullRemoveEnabled() -> isHousingMarketCartFullRemoveEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Retours : isHousingMarketCartFullRemoveEnabled: bool

### `C_Housing.IsHousingMarketEnabled() -> isHousingMarketEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : isHousingMarketEnabled: bool

### `C_Housing.IsHousingMarketShopEnabled() -> isHousingMarketShopEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HouseEditor)
- Retours : isHousingMarketShopEnabled: bool

### `C_Housing.IsHousingServiceEnabled() -> isAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, MicroMenu)
- Retours : isAvailable: bool

### `C_Housing.IsInsideHouse() -> isInside`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (HouseEditor, HousingTemplates, HousingEventHandler)
- Retours : isInside: bool

### `C_Housing.IsInsideHouseOrPlot() -> isInside`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Game)
- Retours : isInside: bool

### `C_Housing.IsInsideOwnedHouse() -> isInsideOwnedHouse`
- Statut : **verifie en jeu : present**
- Retours : isInsideOwnedHouse: bool

### `C_Housing.IsInsideOwnedHouseOrPlot() -> isInsideOwnedHouseOrPlot`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingBlueprint)
- Retours : isInsideOwnedHouseOrPlot: bool

### `C_Housing.IsInsideOwnedPlot() -> isInside`
- Statut : **verifie en jeu : present**
- Retours : isInside: bool

### `C_Housing.IsInsidePlot() -> isInside`
- Statut : **verifie en jeu : present**
- Retours : isInside: bool

### `C_Housing.IsOnNeighborhoodMap() -> isOnNeighborhoodMap`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : isOnNeighborhoodMap: bool

### `C_Housing.LeaveHouse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingControls)

### `C_Housing.OnCharterConfirmationAccepted()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)

### `C_Housing.OnCharterConfirmationClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)

### `C_Housing.OnCreateCharterNeighborhoodClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)

### `C_Housing.OnCreateGuildNeighborhoodClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)

### `C_Housing.OnHouseFinderClickPlot(plotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : plotID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.OnRequestSignatureClicked()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCharter)

### `C_Housing.OnSignCharterClicked(charterOwnerGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCharter)
- Arguments : charterOwnerGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.RelinquishHouse(houseGuid)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseSettings)
- Arguments : houseGuid: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.RequestCurrentHouseInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingHouseSettings, HousingCornerstone)

### `C_Housing.RequestHouseFinderNeighborhoodData(neighborhoodGuid, neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingHouseFinder)
- Arguments : neighborhoodGuid: WOWGUID; neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.RequestPlayerCharacterList()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingHouseSettings)

### `C_Housing.ResetHouse(resetScope)`
- Statut : **verifie en jeu : present**
- Role : Resets all contents of the house, based on the provided scope; API restricted to ensure this can't be triggered without the player getting ample notice and confirmation
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : resetScope: HousingHouseScope
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Housing.ReturnAfterVisitingHouse()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, FrameXML)
- Restrictions : HasRestrictions

### `C_Housing.SaveHouseSettings(playerGUID, accessFlags)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseSettings)
- Arguments : playerGUID: WOWGUID; accessFlags: HouseSettingFlags
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.SearchBNetFriendNeighborhoods(bnetName) -> isValidBnetFriend`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : bnetName: cstring
- Retours : isValidBnetFriend: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.SearchBNetFriendNeighborhoodsByID(bnetID) -> isValidBnetFriend`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingHouseFinder)
- Arguments : bnetID: number
- Retours : isValidBnetFriend: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.SetTrackedHouseGuid(trackedHouse)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard)
- Arguments : trackedHouse: WOWGUID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.StartTutorial()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)

### `C_Housing.TeleportHome(neighborhoodGUID, houseGUID, plotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, FrameXML)
- Arguments : neighborhoodGUID: WOWGUID; houseGUID: WOWGUID; plotID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Housing.TryRenameNeighborhood(neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.ValidateCreateGuildNeighborhoodSize()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingCreateNeighborhood)

### `C_Housing.ValidateNeighborhoodName(neighborhoodName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingCreateNeighborhood, HousingBulletinBoard)
- Arguments : neighborhoodName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Housing.VisitHouse(neighborhoodGUID, houseGUID, plotID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseList, FrameXML)
- Arguments : neighborhoodGUID: WOWGUID; houseGUID: WOWGUID; plotID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `ADD_NEIGHBORHOOD_CHARTER_SIGNATURE`
- Arguments : signature: cstring

### `B_NET_NEIGHBORHOOD_LIST_UPDATED`
- Arguments : result: HousingResult; neighborhoodInfos: table<NeighborhoodInfo>?

### `CLOSE_CHARTER_CONFIRMATION_UI`
- Arguments : aucun documente

### `CLOSE_CREATE_CHARTER_NEIGHBORHOOD_UI`
- Arguments : aucun documente

### `CLOSE_CREATE_GUILD_NEIGHBORHOOD_UI`
- Arguments : aucun documente

### `CREATE_NEIGHBORHOOD_RESULT`
- Arguments : result: HousingResult; neighborhoodName: cstring?

### `CURRENT_HOUSE_INFO_RECIEVED`
- Arguments : houseInfo: HouseInfo

### `CURRENT_HOUSE_INFO_UPDATED`
- Arguments : houseInfo: HouseInfo

### `DECLINE_NEIGHBORHOOD_INVITATION_RESPONSE`
- Arguments : success: bool

### `FORCE_REFRESH_HOUSE_FINDER`
- Arguments : aucun documente

### `HOUSE_FINDER_NEIGHBORHOOD_DATA_RECIEVED`
- Arguments : neighborhoodPlots: table<NeighborhoodPlotMapInfo>

### `HOUSE_INFO_UPDATED`
- Arguments : aucun documente

### `HOUSE_LEVEL_CHANGED`
- Arguments : newHouseLevelInfo: HouseLevelInfo?

### `HOUSE_LEVEL_FAVOR_UPDATED`
- Arguments : houseLevelFavor: HouseLevelFavor

### `HOUSE_PLOT_ENTERED`
- Arguments : aucun documente

### `HOUSE_PLOT_EXITED`
- Arguments : aucun documente

### `HOUSE_RESERVATION_RESPONSE_RECIEVED`
- Arguments : result: HousingResult

### `HOUSE_RESET_COMPLETED`
- Arguments : aucun documente

### `HOUSE_RESET_FAILED`
- Arguments : result: HousingResult

### `HOUSING_MARKET_AVAILABILITY_UPDATED`
- Arguments : aucun documente

### `HOUSING_SERVICES_AVAILABILITY_UPDATED`
- Arguments : aucun documente

### `IGNORE_NEIGHBORHOOD_RESPONSE`
- Arguments : success: bool; neighborhoodGuid: WOWGUID

### `MOVE_OUT_RESERVATION_UPDATED`
- Arguments : aucun documente

### `NEIGHBORHOOD_GUILD_SIZE_VALIDATED`
- Arguments : approved: bool

### `NEIGHBORHOOD_LIST_UPDATED`
- Arguments : result: HousingResult; neighborhoodInfos: table<NeighborhoodInfo>?

### `NEIGHBORHOOD_NAME_VALIDATED`
- Arguments : approved: bool

### `NEW_HOUSING_ITEM_ACQUIRED`
- Arguments : itemType: HousingItemToastType; itemName: cstring; icon: fileID?

### `OPEN_CHARTER_CONFIRMATION_UI`
- Arguments : neighborhoodName: string; locationName: string

### `OPEN_CREATE_CHARTER_NEIGHBORHOOD_UI`
- Arguments : locationName: cstring

### `OPEN_CREATE_GUILD_NEIGHBORHOOD_UI`
- Arguments : locationName: cstring

### `OPEN_NEIGHBORHOOD_CHARTER`
- Arguments : neighborhoodInfo: NeighborhoodInfo; signatures: table<string>; requiredSignatures: number

### `OPEN_NEIGHBORHOOD_CHARTER_SIGNATURE_REQUEST`
- Arguments : neighborhoodInfo: NeighborhoodInfo

### `PLAYER_CHARACTER_LIST_UPDATED`
- Arguments : characterInfos: table<HouseOwnerCharacterInfo>; ownerListIndex: number

### `PLAYER_HOUSE_LIST_UPDATED`
- Arguments : houseInfos: table<HouseInfo>

### `RECEIVED_HOUSE_LEVEL_REWARDS`
- Arguments : level: number; rewards: table<HouseLevelReward>

### `REMOVE_NEIGHBORHOOD_CHARTER_SIGNATURE`
- Arguments : signature: cstring

### `SHOW_NEIGHBORHOOD_OWNERSHIP_TRANSFER_DIALOG`
- Arguments : neighborhoodName: cstring; cosmeticOwnerName: cstring

### `TRACKED_HOUSE_CHANGED`
- Arguments : trackedHouse: WOWGUID?

### `VIEW_HOUSES_LIST_RECIEVED`
- Arguments : houseInfos: table<HouseInfo>

## Types

### `CreateNeighborhoodErrorType` (Enumeration)
- Valeurs : None=0, Profanity=1, UndersizedGuild=2, OversizedGuild=3

### `HousingItemToastType` (Enumeration)
- Valeurs : Room=0, Fixture=1, Customization=2, Decor=3, HouseType=4

