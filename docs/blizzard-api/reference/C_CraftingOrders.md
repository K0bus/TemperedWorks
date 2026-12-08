---
title: Ref API - C_CraftingOrders
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CraftingOrderUI` (namespace `C_CraftingOrders`) : 36 fonctions, 24 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CraftingOrders.AreOrderNotesDisabled() -> areNotesDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Professions, ProfessionsCustomerOrders)
- Retours : areNotesDisabled: bool

### `C_CraftingOrders.CalculateCraftingOrderPostingFee(skillLineAbilityID, orderType, orderDuration) -> deposit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Arguments : skillLineAbilityID: number; orderType: CraftingOrderType; orderDuration: CraftingOrderDuration
- Retours : deposit: WOWMONEY
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.CanOrderSkillAbility(skillLineAbilityID) -> canOrder`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Arguments : skillLineAbilityID: number
- Retours : canOrder: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.CancelOrder(orderID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders)
- Arguments : orderID: BigUInteger
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.ClaimOrder(orderID, profession)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : orderID: BigUInteger; profession: Profession
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.CloseCrafterCraftingOrders()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)

### `C_CraftingOrders.CloseCustomerCraftingOrders()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)

### `C_CraftingOrders.FulfillOrder(orderID, crafterNote, profession)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : orderID: BigUInteger; crafterNote: string; profession: Profession
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.GetClaimedOrder() -> order`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Professions)
- Retours : order: CraftingOrderInfo?

### `C_CraftingOrders.GetCrafterBuckets() -> buckets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : buckets: table<CraftingOrderBucketInfo>

### `C_CraftingOrders.GetCrafterOrders() -> orders`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Retours : orders: table<CraftingOrderInfo>

### `C_CraftingOrders.GetCraftingOrderTime() -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsTemplates)
- Retours : time: BigUInteger

### `C_CraftingOrders.GetCustomerCategories() -> categories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Retours : categories: table<CraftingOrderCustomerCategory>

### `C_CraftingOrders.GetCustomerOptions(params) -> results`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Arguments : params: CraftingOrderCustomerSearchParams
- Retours : results: CraftingOrderCustomerSearchResults
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.GetCustomerOrders() -> customerOrders`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsCustomerOrders)
- Retours : customerOrders: table<CraftingOrderInfo>

### `C_CraftingOrders.GetDefaultOrdersSkillLine() -> skillLineID`
- Statut : **verifie en jeu : present**
- Retours : skillLineID: number?

### `C_CraftingOrders.GetMyOrders() -> myOrders`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Retours : myOrders: table<CraftingOrderInfo>

### `C_CraftingOrders.GetNumFavoriteCustomerOptions() -> numFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsCustomerOrders)
- Retours : numFavorites: BigUInteger

### `C_CraftingOrders.GetOrderClaimInfo(profession) -> claimInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Professions)
- Arguments : profession: Profession
- Retours : claimInfo: CraftingOrderClaimsRemainingInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.GetPersonalOrdersInfo() -> infos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)
- Retours : infos: table<CraftingOrderPersonalOrdersInfo>

### `C_CraftingOrders.HasFavoriteCustomerOptions() -> hasFavorites`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsCustomerOrders)
- Retours : hasFavorites: bool

### `C_CraftingOrders.IsCustomerOptionFavorited(recipeID) -> favorited`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsCustomerOrders)
- Arguments : recipeID: number
- Retours : favorited: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.ListMyOrders(request)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Arguments : request: CraftingOrderRequestMyOrdersInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.OpenCrafterCraftingOrders()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)

### `C_CraftingOrders.OpenCustomerCraftingOrders()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)

### `C_CraftingOrders.OrderCanBeRecrafted(orderID) -> recraftable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : orderID: BigUInteger
- Retours : recraftable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.ParseCustomerOptions()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)

### `C_CraftingOrders.PlaceNewOrder(orderInfo)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Arguments : orderInfo: NewCraftingOrderInfo
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.RejectOrder(orderID, crafterNote, profession)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Arguments : orderID: BigUInteger; crafterNote: string; profession: Profession
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.ReleaseOrder(orderID, profession)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : orderID: BigUInteger; profession: Profession
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.RequestCrafterOrders(request)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : request: CraftingOrderRequestInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.RequestCustomerOrders(request)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ProfessionsCustomerOrders)
- Arguments : request: CraftingOrderRequestInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.SetCustomerOptionFavorited(recipeID, favorited)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ProfessionsCustomerOrders)
- Arguments : recipeID: number; favorited: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.ShouldShowCraftingOrderTab() -> showTab`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Professions)
- Retours : showTab: bool

### `C_CraftingOrders.SkillLineHasOrders(skillLineID) -> hasOrders`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)
- Arguments : skillLineID: number
- Retours : hasOrders: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CraftingOrders.UpdateIgnoreList()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Professions)

## Evenements

### `CRAFTING_HOUSE_DISABLED`
- Arguments : aucun documente

### `CRAFTINGORDERS_CAN_REQUEST`
- Arguments : aucun documente

### `CRAFTINGORDERS_CLAIM_ORDER_RESPONSE`
- Arguments : result: CraftingOrderResult; orderID: BigUInteger

### `CRAFTINGORDERS_CLAIMED_ORDER_ADDED`
- Arguments : aucun documente

### `CRAFTINGORDERS_CLAIMED_ORDER_REMOVED`
- Arguments : aucun documente

### `CRAFTINGORDERS_CLAIMED_ORDER_UPDATED`
- Arguments : orderID: BigUInteger

### `CRAFTINGORDERS_CRAFT_ORDER_RESPONSE`
- Arguments : result: CraftingOrderResult; orderID: BigUInteger

### `CRAFTINGORDERS_CUSTOMER_FAVORITES_CHANGED`
- Arguments : aucun documente

### `CRAFTINGORDERS_CUSTOMER_OPTIONS_PARSED`
- Arguments : aucun documente

### `CRAFTINGORDERS_DISPLAY_CRAFTER_FULFILLED_MSG`
- Arguments : orderTypeString: cstring; itemNameString: cstring; playerNameString: cstring; tipAmount: WOWMONEY; quantityCrafted: number

### `CRAFTINGORDERS_FULFILL_ORDER_RESPONSE`
- Arguments : result: CraftingOrderResult; orderID: BigUInteger

### `CRAFTINGORDERS_HIDE_CRAFTER`
- Arguments : aucun documente

### `CRAFTINGORDERS_HIDE_CUSTOMER`
- Arguments : aucun documente

### `CRAFTINGORDERS_ORDER_CANCEL_RESPONSE`
- Arguments : result: CraftingOrderResult

### `CRAFTINGORDERS_ORDER_PLACEMENT_RESPONSE`
- Arguments : result: CraftingOrderResult

### `CRAFTINGORDERS_REJECT_ORDER_RESPONSE`
- Arguments : result: CraftingOrderResult; orderID: BigUInteger

### `CRAFTINGORDERS_RELEASE_ORDER_RESPONSE`
- Arguments : result: CraftingOrderResult; orderID: BigUInteger

### `CRAFTINGORDERS_SHOW_CRAFTER`
- Arguments : aucun documente

### `CRAFTINGORDERS_SHOW_CUSTOMER`
- Arguments : aucun documente

### `CRAFTINGORDERS_UNEXPECTED_ERROR`
- Arguments : aucun documente

### `CRAFTINGORDERS_UPDATE_CUSTOMER_NAME`
- Arguments : customerName: cstring; orderID: BigUInteger

### `CRAFTINGORDERS_UPDATE_ORDER_COUNT`
- Arguments : orderType: CraftingOrderType; numOrders: number

### `CRAFTINGORDERS_UPDATE_PERSONAL_ORDER_COUNTS`
- Arguments : aucun documente

### `CRAFTINGORDERS_UPDATE_REWARDS`
- Arguments : npcOrderRewards: table<CraftingOrderRewardInfo>; orderID: BigUInteger

## Types

### `CraftingOrderRequestInfo` (Structure)
- Champs : orderType: CraftingOrderType; selectedSkillLineAbility: number?; searchFavorites: bool; initialNonPublicSearch: bool; primarySort: CraftingOrderSortInfo; secondarySort: CraftingOrderSortInfo; forCrafter: bool; offset: number; callback: CraftingOrderRequestCallback; profession: Profession?

### `CraftingOrderRequestMyOrdersInfo` (Structure)
- Champs : primarySort: CraftingOrderSortInfo; secondarySort: CraftingOrderSortInfo; offset: number; callback: CraftingOrderRequestMyOrdersCallback

