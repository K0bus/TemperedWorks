---
title: Ref API - C_CurrencyInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CurrencySystem` (namespace `C_CurrencyInfo`) : 43 fonctions, 8 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CurrencyInfo.CanTransferCurrency(currencyID) -> canTransferCurrency, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Arguments : currencyID: number
- Retours : canTransferCurrency: bool; failureReason: AccountCurrencyTransferResult?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.DoesCurrentFilterRequireAccountCurrencyData() -> doesCurrentFilterRequireAccountCurrencyData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TokenUI)
- Retours : doesCurrentFilterRequireAccountCurrencyData: bool

### `C_CurrencyInfo.DoesWarModeBonusApply(currencyID) -> warModeApplies, limitOncePerTooltip`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : currencyID: number
- Retours : warModeApplies: bool?; limitOncePerTooltip: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.ExpandCurrencyList(index, expand)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TokenUI)
- Arguments : index: luaIndex; expand: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.FetchCurrencyDataFromAccountCharacters(currencyID) -> accountCurrencyData`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : currencyID: number
- Retours : accountCurrencyData: table<CharacterCurrencyData>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.FetchCurrencyTransferTransactions() -> currencyTransferTransactions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Retours : currencyTransferTransactions: table<CurrencyTransferTransaction>

### `C_CurrencyInfo.GetAzeriteCurrencyID() -> azeriteCurrencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, PartyPoseUI)
- Retours : azeriteCurrencyID: number

### `C_CurrencyInfo.GetBackpackCurrencyInfo(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Arguments : index: luaIndex
- Retours : info: BackpackCurrencyInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetBasicCurrencyInfo(currencyType, quantity) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TokenUI, PVPUI)
- Arguments : currencyType: number; quantity: number?
- Retours : info: CurrencyDisplayInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCoinIcon(amount) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MailFrame)
- Arguments : amount: WOWMONEY
- Retours : result: fileID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCoinText(amount, separator) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MoneyFrame)
- Arguments : amount: WOWMONEY; separator: cstring = , 
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCoinTextureString(amount, fontHeight) -> result`
- Statut : **verifie en jeu : present**
- Arguments : amount: WOWMONEY; fontHeight: number = 14
- Retours : result: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCostToTransferCurrency(currencyID, quantity) -> totalQuantityConsumed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : currencyID: number; quantity: number
- Retours : totalQuantityConsumed: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyContainerInfo(currencyType, quantity) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerChoice, FrameXMLUtil)
- Arguments : currencyType: number; quantity: number
- Retours : info: CurrencyDisplayInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyDescription(type) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : type: number
- Retours : description: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyFilter() -> filterType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Retours : filterType: CurrencyFilterType

### `C_CurrencyInfo.GetCurrencyIDFromLink(currencyLink) -> currencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsTemplates, PVPMatch, FrameXMLUtil)
- Arguments : currencyLink: cstring
- Retours : currencyID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyInfo(type) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 104 appels (GarrisonUI, UIPanels_Game, PerksProgram)
- Arguments : type: number
- Retours : info: CurrencyInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyInfoFromLink(link) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : link: string
- Retours : info: CurrencyInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyLink(type, amount) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ProfessionsTemplates, TokenUI, Professions)
- Arguments : type: number; amount: number?
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyListInfo(index) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (TokenUI)
- Arguments : index: luaIndex
- Retours : info: CurrencyInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyListLink(index) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (TokenUI, PTRFeedback)
- Arguments : index: luaIndex
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetCurrencyListSize() -> currencyListSize`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (TokenUI, UIPanels_Game, MicroMenu)
- Retours : currencyListSize: number

### `C_CurrencyInfo.GetDragonIslesSuppliesCurrencyID() -> dragonIslesSuppliesCurrencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : dragonIslesSuppliesCurrencyID: number

### `C_CurrencyInfo.GetFactionGrantedByCurrency(currencyID) -> factionID`
- Statut : **verifie en jeu : present**
- Role : Gets the faction ID for currency that is immediately converted into reputation with that faction instead.
- Usage dans l'UI Blizzard : 4 appels (FrameXMLUtil, UIPanels_Game)
- Arguments : currencyID: number
- Retours : factionID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetMaxTransferableAmountFromQuantity(currencyID, requestedQuantity) -> maxTransferableAmount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : currencyID: number; requestedQuantity: number
- Retours : maxTransferableAmount: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetPlayerCurrencyCategoryInfo(categoryID, includeAccountWide) -> info`
- Statut : **verifie en jeu : present**
- Arguments : categoryID: number; includeAccountWide: bool = True
- Retours : info: PlayerCurrencyCategoryInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.GetWarResourcesCurrencyID() -> warResourceCurrencyID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : warResourceCurrencyID: number

### `C_CurrencyInfo.IsAccountCharacterCurrencyDataReady() -> isReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TokenUI)
- Retours : isReady: bool

### `C_CurrencyInfo.IsAccountTransferableCurrency(currencyID) -> isAccountTransferableCurrency`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : currencyID: number
- Retours : isAccountTransferableCurrency: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.IsAccountWideCurrency(currencyID) -> isAccountWideCurrency`
- Statut : **verifie en jeu : present**
- Arguments : currencyID: number
- Retours : isAccountWideCurrency: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.IsCurrencyContainer(currencyID, quantity) -> isCurrencyContainer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (GarrisonUI, FrameXMLUtil, GroupFinder)
- Arguments : currencyID: number; quantity: number
- Retours : isCurrencyContainer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.IsCurrencyTransferInProgress() -> currencyTransferInProgress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (TokenUI)
- Retours : currencyTransferInProgress: bool

### `C_CurrencyInfo.IsCurrencyTransferTransactionDataReady() -> isReady`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Retours : isReady: bool

### `C_CurrencyInfo.PickupCurrency(type)`
- Statut : **verifie en jeu : present**
- Arguments : type: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.PlayerHasMaxQuantity(currencyID) -> hasMaxQuantity`
- Statut : **verifie en jeu : present**
- Arguments : currencyID: number
- Retours : hasMaxQuantity: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.PlayerHasMaxWeeklyQuantity(currencyID) -> hasMaxWeeklyQuantity`
- Statut : **verifie en jeu : present**
- Arguments : currencyID: number
- Retours : hasMaxWeeklyQuantity: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.RequestCurrencyDataForAccountCharacters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)

### `C_CurrencyInfo.RequestCurrencyFromAccountCharacter(sourceCharacterGUID, currencyID, quantity)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TokenUI)
- Arguments : sourceCharacterGUID: WOWGUID; currencyID: number; quantity: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.SetCurrencyBackpack(index, backpack)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Arguments : index: luaIndex; backpack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.SetCurrencyBackpackByID(currencyType, backpack)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Arguments : currencyType: number; backpack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.SetCurrencyFilter(filterType)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TokenUI)
- Arguments : filterType: CurrencyFilterType
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CurrencyInfo.SetCurrencyUnused(index, unused)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TokenUI)
- Arguments : index: luaIndex; unused: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED`
- Arguments : aucun documente

### `ACCOUNT_MONEY`
- Arguments : aucun documente

### `CURRENCY_DISPLAY_UPDATE`
- Arguments : currencyType: number?; quantity: number?; quantityChange: number?; quantityGainSource: number?; destroyReason: number?

### `CURRENCY_TRANSFER_FAILED`
- Arguments : failureReason: AccountCurrencyTransferResult

### `CURRENCY_TRANSFER_INITIATED`
- Arguments : aucun documente

### `CURRENCY_TRANSFER_LOG_UPDATE`
- Arguments : aucun documente

### `CURRENCY_TRANSFER_SUCCESS`
- Arguments : aucun documente

### `PLAYER_MONEY`
- Arguments : aucun documente

## Types

### `BackpackCurrencyInfo` (Structure)
- Champs : name: string; quantity: number; iconFileID: fileID; currencyTypesID: number

### `CharacterCurrencyData` (Structure)
- Champs : characterGUID: WOWGUID; characterName: string; fullCharacterName: string; currencyID: number; quantity: number

### `CurrencyDisplayInfo` (Structure)
- Champs : name: string; description: string; icon: number; quality: number; displayAmount: number; actualAmount: number

### `CurrencyInfo` (Structure)
- Champs : name: cstring; description: cstring; currencyID: number; isHeader: bool; isHeaderExpanded: bool; currencyListDepth: number; isTypeUnused: bool; isShowInBackpack: bool; quantity: number; trackedQuantity: number; iconFileID: fileID; maxQuantity: number; canEarnPerWeek: bool; quantityEarnedThisWeek: number; isTradeable: bool; quality: ItemQuality; maxWeeklyQuantity: number; totalEarned: number; discovered: bool; useTotalEarnedForMaxQty: bool; isAccountWide: bool; isAccountTransferable: bool; transferPercentage: number?; rechargingCycleDurationMS: number; rechargingAmountPerCycle: number

### `CurrencyTransferTransaction` (Structure)
- Champs : sourceCharacterGUID: WOWGUID; sourceCharacterName: string = ; fullSourceCharacterName: string = ; destinationCharacterGUID: WOWGUID; destinationCharacterName: string = ; fullDestinationCharacterName: string = ; currencyType: number; quantityTransferred: number; totalQuantityConsumed: number; timestamp: time_t

### `PlayerCurrencyCategoryInfo` (Structure)
- Champs : categoryName: cstring; currencyTypes: table<number>; childCategories: table<number>

