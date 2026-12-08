---
title: Ref API - C_CatalogShop
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CatalogShop` (namespace `C_CatalogShop`) : 38 fonctions, 18 evenements, 13 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CatalogShop.BulkPurchaseProducts(productIDs) -> canPurchaseProducts`
- Statut : **verifie en jeu : present**
- Arguments : productIDs: table<number>
- Retours : canPurchaseProducts: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.BulkRefundDecors(decorGUIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShopRefundFlow)
- Arguments : decorGUIDs: table<WOWGUID>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.CloseCatalogShopInteraction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor, CatalogShop)

### `C_CatalogShop.ConfirmHousingPurchase(productIDs)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingMarketCart, CatalogShop)
- Arguments : productIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.FindBestCurrencyProductForNeededAmount(vcCurrencyCode, amountNeeded) -> vcProductID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : vcCurrencyCode: string; amountNeeded: number
- Retours : vcProductID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetAvailableCategoryIDs() -> categoryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShop)
- Retours : categoryIDs: table<number>

### `C_CatalogShop.GetAvailableTransmogRaceInfos() -> raceIDs`
- Statut : **verifie en jeu : present**
- Retours : raceIDs: table<AvailableRaceInfo>

### `C_CatalogShop.GetCatalogShopProductDisplayInfo(catalogShopProductID) -> item`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 19 appels (CatalogShop, CatalogShopSharedUtil, CatalogShopSharedTemplates)
- Arguments : catalogShopProductID: number
- Retours : item: CatalogShopProductDisplayInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetCategoryInfo(categoryID) -> categoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CatalogShop)
- Arguments : categoryID: number
- Retours : categoryInfo: CatalogShopCategoryInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetCategorySectionInfo(categoryID, sectionID) -> sectionInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CatalogShop)
- Arguments : categoryID: number; sectionID: number
- Retours : sectionInfo: CatalogShopSectionInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetFailureInfo() -> errorResultEnum, errorResultRaw`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Retours : errorResultEnum: StoreError?; errorResultRaw: number?

### `C_CatalogShop.GetFirstCategoryByProductID(productID) -> categoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Arguments : productID: number
- Retours : categoryInfo: CatalogShopCategoryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetNewProducts() -> newProducts`
- Statut : **verifie en jeu : present**
- Retours : newProducts: table<number>

### `C_CatalogShop.GetProductAvailabilityTimeRemainingSecs(catalogShopProductID) -> timeRemainingSecs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShopSharedTemplates, CatalogShop)
- Arguments : catalogShopProductID: number
- Retours : timeRemainingSecs: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetProductIDsForBundle(bundleProductID) -> childIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CatalogShop, CatalogShopSharedUtil)
- Arguments : bundleProductID: number
- Retours : childIDs: table<CatalogShopBundleChildInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetProductIDsForCategory(categoryID) -> productIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShop)
- Arguments : categoryID: number
- Retours : productIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetProductIDsForCategorySection(categoryID, sectionID) -> productIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Arguments : categoryID: number; sectionID: number
- Retours : productIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetProductInfo(productID) -> productInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (CatalogShopTopUpFlow, SecureTransferUI, HouseEditor)
- Arguments : productID: number
- Retours : productInfo: CatalogShopProductInfo?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetProductSortOrder(categoryID, sectionID, productID) -> sortOrder`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShop)
- Arguments : categoryID: number; sectionID: number; productID: number
- Retours : sortOrder: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetRefundableDecors(productIdFilterOpt) -> refundableDecorInfos, minTimeRemainingSeconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CatalogShop, CatalogShopRefundFlow)
- Arguments : productIdFilterOpt: number?
- Retours : refundableDecorInfos: table<RefundableDecorInfo>; minTimeRemainingSeconds: time_t
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetSectionIDsForCategory(categoryID) -> sectionIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Arguments : categoryID: number
- Retours : sectionIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetSpellVisualInfoForMount(spellVisualID) -> spellVisualInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShopSharedUtil, CatalogShop)
- Arguments : spellVisualID: number
- Retours : spellVisualInfo: CatalogShopSpellVisualInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.GetVCProductInfos() -> vcProductInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShopTopUpFlow)
- Retours : vcProductInfos: table<CatalogShopVCProductInfo>

### `C_CatalogShop.GetVirtualCurrencyBalance(currencyCode) -> balance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (CatalogShop, HousingMarketCart)
- Arguments : currencyCode: string
- Retours : balance: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.HasNewProducts() -> hasNewProducts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CharacterSelectNavBar, MicroMenu)
- Retours : hasNewProducts: bool

### `C_CatalogShop.IsProductIncludedInAnyBundle(productID) -> isIncludedInAnyBundle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Arguments : productID: number
- Retours : isIncludedInAnyBundle: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.IsShop2Enabled() -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 20 appels (StoreUI, GlueXML, UIPanels_Game)
- Retours : value: bool?

### `C_CatalogShop.OnLegalDisclaimerClicked(catalogShopProductID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShop)
- Arguments : catalogShopProductID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.OnLegalPersonalizedOptOutClicked()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)

### `C_CatalogShop.OpenCatalogShopInteractionFromHouse() -> shoppingSessionUUIDStr`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : shoppingSessionUUIDStr: string

### `C_CatalogShop.OpenCatalogShopInteractionFromShop() -> shoppingSessionUUIDStr`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Retours : shoppingSessionUUIDStr: string

### `C_CatalogShop.ProductDisplayedTelemetry(categoryId, sectionId, catalogShopProductID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShopSharedTemplates)
- Arguments : categoryId: number; sectionId: number; catalogShopProductID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.ProductSelectedTelemetry(categoryId, sectionId, catalogShopProductID, wasCodeSelection)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShop)
- Arguments : categoryId: number; sectionId: number; catalogShopProductID: number; wasCodeSelection: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.PurchaseProduct(productID) -> canPurchase`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SecureTransferUI, CatalogShopTopUpFlow, CatalogShop)
- Arguments : productID: number
- Retours : canPurchase: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.RefreshRefundableDecors()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShopRefundFlow)

### `C_CatalogShop.RefreshVirtualCurrencyBalance(currencyCode)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (HousingMarketCart, CatalogShop)
- Arguments : currencyCode: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CatalogShop.ShouldShowHousingWarning() -> shouldShowHousingWarning`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CatalogShop)
- Retours : shouldShowHousingWarning: bool

### `C_CatalogShop.StartHousingVCPurchaseConfirmation(productID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CatalogShopTopUpFlow)
- Arguments : productID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BULK_PURCHASE_RESULT_RECEIVED`
- Arguments : result: BulkPurchaseResult; productResults: table<BulkPurchaseIndividualProductResult>; bestTopUpProductID: number?; totalCost: number?

### `BULK_REFUND_RESULT_RECEIVED`
- Arguments : result: BulkRefundResult

### `CATALOG_SHOP_ADD_PENDING_PRODUCT`
- Arguments : productID: number

### `CATALOG_SHOP_DATA_REFRESH`
- Arguments : shoppingSessionUUIDStr: string?

### `CATALOG_SHOP_DISABLED`
- Arguments : aucun documente

### `CATALOG_SHOP_FETCH_FAILURE`
- Arguments : shoppingSessionUUIDStr: string?

### `CATALOG_SHOP_FETCH_SUCCESS`
- Arguments : shoppingSessionUUIDStr: string?

### `CATALOG_SHOP_OPEN_SIMPLE_CHECKOUT`
- Arguments : checkoutID: number

### `CATALOG_SHOP_PURCHASE_SUCCESS`
- Arguments : productID: number

### `CATALOG_SHOP_REBUILD_SCROLL_BOX`
- Arguments : aucun documente

### `CATALOG_SHOP_REFUNDABLE_DECORS_UPDATED`
- Arguments : aucun documente

### `CATALOG_SHOP_REMOVE_PENDING_PRODUCT`
- Arguments : productID: number

### `CATALOG_SHOP_RESULT_ERROR`
- Arguments : aucun documente

### `CATALOG_SHOP_SPECIFIC_PRODUCT_REFRESH`
- Arguments : productID: number

### `CATALOG_SHOP_VIRTUAL_CURRENCY_BALANCE_UPDATE`
- Arguments : currencyCode: string; balance: string

### `CATALOG_SHOP_VIRTUAL_CURRENCY_BALANCE_UPDATE_FAILURE`
- Arguments : currencyCode: string

### `SET_SEEN_PRODUCTS`
- Arguments : productIds: table<number>

### `SHOW_NEW_PRODUCT_NOTIFICATION`
- Arguments : aucun documente

## Types

### `AvailableRaceInfo` (Structure)
- Champs : raceID: number; displayName: string

### `BulkPurchaseIndividualProductResult` (Structure)
- Champs : recordId: number; parentProductId: number?; entitlementId: string; externalTransactionId: string; status: SimpleOrderStatus

### `CatalogShopBundleChildInfo` (Structure)
- Champs : childProductID: number; displayOrder: number; quantityInBundle: number

### `CatalogShopCategoryInfo` (Structure)
- Champs : ID: number; displayName: string; iconTexture: string; linkTag: string; isDisabled: bool; showPersistentRefundButton: bool

### `CatalogShopProductDisplayInfo` (Structure)
- Champs : defaultPreviewModelSceneID: number; defaultCardModelSceneID: number; defaultWideCardModelSceneID: number; itemID: number; overridePreviewModelSceneID: number?; overrideCardModelSceneID: number?; overrideWideCardModelSceneID: number?; creatureDisplayInfoIDs: table<number>; spellVisualIDs: table<number>; mainHandItemModifiedAppearanceID: number?; offHandItemModifiedAppearanceID: number?; itemModifiedAppearanceIDs: table<number>; iconFileDataID: number?; iconTextureKit: textureKit?; productType: string?; itemDescription: string?; hasUnknownLicense: bool; productPMTURL: string?; additionalProductPMTURLs: table<string>; otherProductImageAtlasName: string?; otherProductGameTitleBaseTag: string?; otherProductGameType: string?; customLoopingSoundStart: number?; customLoopingSoundMiddle: number?; customLoopingSoundEnd: number?; specialActorID_1: string?; specialActorID_2: string?; specialActorID_3: string?; specialActorID_4: string?; specialActorID_5: string?; gameFlavorID: number?; decorFileDataID: number?; quantity: number?; houseTextureAtlas: textureAtlas?

### `CatalogShopProductInfo` (Structure)
- Champs : catalogShopProductID: number; name: string; type: string?; description: string; iconTexture: string; isFullyOwned: bool; isPurchasePending: bool; refundable: bool; price: string; originalPrice: string; discountPercentage: number; itemID: number; mountID: number; mountTypeName: string; speciesID: number; transmogSetID: number; itemModifiedAppearanceID: number; subItems: table<CatalogShopSubItemInfo>; subItemsLoaded: bool; backgroundTexture: string; foregroundTexture: string?; smallCardBGTexture: string?; smallCardFGTexture: string?; wideCardBGTexture: string?; wideCardFGTexture: string?; previewIconTexture: string?; optionalWideCardBackgroundTexture: string?; isBundle: bool; bundleChildrenSize: number; licenseTermType: number; licenseTermDuration: number; virtualCurrencies: table<CatalogShopVirtualCurrency>; isHidden: bool; isMystery: bool; hasPendingOrders: bool; numBundleDetailCards: number; isDynamicallyDiscounted: bool; shouldShowOriginalPrice: bool; wideCardBGOverrideProductURL: string?; previewBGOverrideProductURL: string?; previewSmallBGOverrideProductURL: string?; decorQuantity: DecorQuantity?; isVCProduct: bool; containsHousingItem: bool; deferredGameTimeDays: number

### `CatalogShopSectionInfo` (Structure)
- Champs : ID: number; displayName: string; parentCatalogShopCategoryInfoID: number?; cardType: string?; scrollGridSize: number?; shouldShowRecommendationOptOutDisclaimer: bool

### `CatalogShopSpellVisualInfo` (Structure)
- Champs : animID: number?; spellVisualKitID: number?

### `CatalogShopSubItemInfo` (Structure)
- Champs : name: string; itemID: number; itemAppearanceID: number; invType: string; quality: ItemQuality

### `CatalogShopVCProductInfo` (Structure)
- Champs : vcProductID: number

### `CatalogShopVirtualCurrency` (Structure)
- Champs : amount: number; currencyCode: string

### `DecorQuantity` (Structure)
- Champs : placedQuantity: number; storedQuantity: number

### `RefundableDecorInfo` (Structure)
- Champs : decorGUID: WOWGUID; timeRemainingSeconds: time_t; name: string; price: string

