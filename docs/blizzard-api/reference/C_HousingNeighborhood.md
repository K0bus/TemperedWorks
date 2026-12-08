---
title: Ref API - C_HousingNeighborhood
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingNeighborhoodUI` (namespace `C_HousingNeighborhood`) : 30 fonctions, 13 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingNeighborhood.CanReturnAfterVisitingHouse() -> canReturn`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : canReturn: bool

### `C_HousingNeighborhood.CancelInviteToNeighborhood(playerName)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : playerName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.DemoteToResident(playerGUID)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : playerGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.GetCornerstoneHouseInfo() -> houseInfo`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 4 appels (HousingCornerstone)
- Retours : houseInfo: HouseInfo

### `C_HousingNeighborhood.GetCornerstoneNeighborhoodInfo() -> neighborhoodInfo`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 3 appels (HousingCornerstone)
- Retours : neighborhoodInfo: NeighborhoodInfo

### `C_HousingNeighborhood.GetCornerstonePurchaseMode() -> purchaseMode`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)
- Retours : purchaseMode: CornerstonePurchaseMode

### `C_HousingNeighborhood.GetCurrentNeighborhoodTextureSuffix() -> neighborhoodTextureSuffix`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Retours : neighborhoodTextureSuffix: cstring

### `C_HousingNeighborhood.GetDiscountedMovePrice() -> movePrice`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)
- Retours : movePrice: number

### `C_HousingNeighborhood.GetMoveCooldownTime() -> movecooldownTime`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)
- Retours : movecooldownTime: number

### `C_HousingNeighborhood.GetNeighborhoodMapData() -> neighborhoodPlots`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Retours : neighborhoodPlots: table<NeighborhoodPlotMapInfo>

### `C_HousingNeighborhood.GetNeighborhoodName() -> neighborhoodName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Retours : neighborhoodName: string

### `C_HousingNeighborhood.GetNeighborhoodPlotName(plotIndex) -> neighborhoodName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders)
- Arguments : plotIndex: number
- Retours : neighborhoodName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.GetPreviousHouseIdentifier() -> previousHouseIdentifier`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 2 appels (HousingCornerstone)
- Retours : previousHouseIdentifier: string

### `C_HousingNeighborhood.HasPermissionToPurchase() -> cantPurchaseReason`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)
- Retours : cantPurchaseReason: PurchaseHouseDisabledReason

### `C_HousingNeighborhood.InvitePlayerToNeighborhood(playerName)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : playerName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.IsNeighborhoodManager() -> isManager`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingBulletinBoard)
- Retours : isManager: bool

### `C_HousingNeighborhood.IsNeighborhoodOwner() -> isOwner`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Retours : isOwner: bool

### `C_HousingNeighborhood.IsPlayerInOtherPlayersPlot() -> isInUnownedPlot`
- Statut : **verifie en jeu : present**
- Role : This returns true if the player is in a plot that is owned by another player
- Retours : isInUnownedPlot: bool

### `C_HousingNeighborhood.IsPlotAvailableForPurchase() -> isAvailable`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Retours : isAvailable: bool

### `C_HousingNeighborhood.IsPlotOwnedByPlayer() -> isPlayerOwned`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Retours : isPlayerOwned: bool

### `C_HousingNeighborhood.OnBulletinBoardClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)

### `C_HousingNeighborhood.OnCornerstoneClosed()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingCornerstone)

### `C_HousingNeighborhood.PromoteToManager(playerGUID)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : playerGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.RequestNeighborhoodInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)

### `C_HousingNeighborhood.RequestNeighborhoodRoster()`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)

### `C_HousingNeighborhood.RequestPendingNeighborhoodInvites()`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)

### `C_HousingNeighborhood.TransferNeighborhoodOwnership(playerGUID)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : playerGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.TryEvictPlayer(plotID)`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a bulletin board game object
- Usage dans l'UI Blizzard : 1 appels (HousingBulletinBoard)
- Arguments : plotID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingNeighborhood.TryMoveHouse()`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)

### `C_HousingNeighborhood.TryPurchasePlot()`
- Statut : **verifie en jeu : present**
- Role : Only available when interacting with a cornerstone game object
- Usage dans l'UI Blizzard : 1 appels (HousingCornerstone)

## Evenements

### `CANCEL_NEIGHBORHOOD_INVITE_RESPONSE`
- Arguments : result: NeighborhoodInviteResult; playerName: cstring?

### `CLOSE_PLOT_CORNERSTONE`
- Arguments : aucun documente

### `NEIGHBORHOOD_INFO_UPDATED`
- Arguments : neighborhoodInfo: NeighborhoodInfo

### `NEIGHBORHOOD_INVITE_RESPONSE`
- Arguments : result: NeighborhoodInviteResult

### `NEIGHBORHOOD_MAP_DATA_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `NEIGHBORHOOD_NAME_UPDATED`
- Arguments : neighborhoodGuid: WOWGUID; neighborhoodName: cstring
- Restrictions : UniqueEvent

### `OPEN_PLOT_CORNERSTONE`
- Arguments : aucun documente

### `PENDING_NEIGHBORHOOD_INVITES_RECIEVED`
- Arguments : result: NeighborhoodInviteResult; pendingInviteList: table<string>?

### `PURCHASE_PLOT_RESULT`
- Arguments : result: number

### `SHOW_PLAYER_EVICTED_DIALOG`
- Arguments : aucun documente

### `UPDATE_BULLETIN_BOARD_MEMBER_TYPE`
- Arguments : player: WOWGUID; residentType: ResidentType

### `UPDATE_BULLETIN_BOARD_ROSTER`
- Arguments : neighborhoodInfo: NeighborhoodInfo; rosterMemberList: table<NeighborhoodRosterMemberInfo>

### `UPDATE_BULLETIN_BOARD_ROSTER_STATUSES`
- Arguments : rosterMemberList: table<NeighborhoodRosterMemberUpdateInfo>

## Types

### `CornerstonePurchaseMode` (Enumeration)
- Valeurs : Basic=0, Import=1, Move=2

