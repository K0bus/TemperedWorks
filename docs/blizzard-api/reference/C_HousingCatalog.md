---
title: Ref API - C_HousingCatalog
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingCatalogUI` (namespace `C_HousingCatalog`) : 34 fonctions, 8 evenements, 10 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingCatalog.CreateCatalogSearcher() -> searcher`
- Statut : **verifie en jeu : present**
- Role : Creates a new instance of a HousingCatalog searcher; This can be used to asynchronously search/filter the HousingCatalog without affecting/being restricted by the filter state of other Housing Catalog UI displays
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard, HouseEditor)
- Retours : searcher: HousingCatalogSearcher

### `C_HousingCatalog.DeletePreviewCartDecor(decorGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingMarketCart)
- Arguments : decorGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.DestroyEntry(entryVariantID, destroyAll)`
- Statut : **verifie en jeu : present**
- Role : Attempt to delete the entry from storage
- Usage dans l'UI Blizzard : 3 appels (Deprecated, HousingTemplates)
- Arguments : entryVariantID: HousingCatalogEntryVariantID; destroyAll: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetAllFilterTagGroups() -> filterTagGroups`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Retours : filterTagGroups: table<HousingCatalogFilterTagGroupInfo>

### `C_HousingCatalog.GetAllVariantInfosForEntry(entryID) -> variantInfos`
- Statut : **verifie en jeu : present**
- Role : Returns variant info for all variants of a given catalog entry; Variants represent different visual modifications of the same base entry (ex: dyed versions)
- Usage dans l'UI Blizzard : 2 appels (HousingModelPreview, HousingBlueprint)
- Arguments : entryID: HousingCatalogEntryID
- Retours : variantInfos: table<HousingCatalogEntryVariantInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetBundleInfo(bundleCatalogShopProductID) -> bundleInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : bundleCatalogShopProductID: number
- Retours : bundleInfo: HousingBundleInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCartSizeLimit() -> cartSizeLimit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Retours : cartSizeLimit: number

### `C_HousingCatalog.GetCatalogCategoryAndSubcategoryNames(subcategoryID) -> categoryName, subcategoryName`
- Statut : **verifie en jeu : present**
- Role : If found, returns the names of the parent category and the specified subcategory
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Arguments : subcategoryID: number
- Retours : categoryName: string; subcategoryName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogCategoryInfo(categoryID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingTemplates)
- Arguments : categoryID: number
- Retours : info: HousingCatalogCategoryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogEntryInfo(entryID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (HousingTemplates, HousingDashboard, HousingMarketCart)
- Arguments : entryID: HousingCatalogEntryID
- Retours : info: HousingCatalogEntryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogEntryInfoByItem(itemInfo) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Deprecated, HousingEventHandler)
- Arguments : itemInfo: ItemInfo
- Retours : info: HousingCatalogEntryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogEntryInfoByRecordID(entryType, recordID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (HousingTemplates, HousingMarketCart, Deprecated)
- Arguments : entryType: HousingCatalogEntryType; recordID: number
- Retours : info: HousingCatalogEntryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogEntryRefundTimeStampByRecordID(entryType, recordID) -> refundTimeStamp`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : entryType: HousingCatalogEntryType; recordID: number
- Retours : refundTimeStamp: time_t?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogEntryVariantInfo(entryVariantID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingTemplates, HousingEventHandler, HousingDashboard)
- Arguments : entryVariantID: HousingCatalogEntryVariantID
- Retours : info: HousingCatalogEntryVariantInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetCatalogSubcategoryInfo(subcategoryID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : subcategoryID: number
- Retours : info: HousingCatalogSubcategoryInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetDecorMaxOwnedCount() -> maxOwnedCount`
- Statut : **verifie en jeu : present**
- Role : Returns the maximum total number of decor that can be in storage/in the house chest; Note that not all decor entries in storage count towards this limit (see GetDecorTotalOwnedCount)
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : maxOwnedCount: number

### `C_HousingCatalog.GetDecorTotalOwnedCount() -> totalOwnedCount, exemptDecorCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : totalOwnedCount: number; exemptDecorCount: number

### `C_HousingCatalog.GetDestroyableInstanceCount(entryVariantID) -> destroyableInstanceCount`
- Statut : **verifie en jeu : present**
- Role : Returns the number of instances that can be to be destroyed in storage; These instances count towards the max storage limit
- Arguments : entryVariantID: HousingCatalogEntryVariantID
- Retours : destroyableInstanceCount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.GetFeaturedBundles() -> bundleInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : bundleInfos: table<HousingBundleInfo>

### `C_HousingCatalog.GetFeaturedSmallProducts() -> infos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HouseEditor, Deprecated)
- Retours : infos: table<HousingFeaturedSmallProductInfo>

### `C_HousingCatalog.GetMarketInfoForDecor(decorID) -> marketInfo`
- Statut : **verifie en jeu : present**
- Role : Returns market info for a specific decor. This is decor-only for now but should be extended to support entry type and recordID generically
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : decorID: number
- Retours : marketInfo: HousingMarketInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.HasFeaturedEntries() -> hasEntries`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HouseEditor)
- Retours : hasEntries: bool

### `C_HousingCatalog.HousingMarketActionAddToCart(productID, withPreview)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : productID: number; withPreview: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.HousingMarketActionClearCart()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Restrictions : HasRestrictions

### `C_HousingCatalog.HousingMarketActionRemoveFromCart(productID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : productID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.HousingMarketActionViewBundle(productID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Arguments : productID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.HousingMarketActionViewInStore(productID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : productID: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.IsPreviewCartItemShown(decorGUID) -> isShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : decorGUID: WOWGUID
- Retours : isShown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.PromotePreviewDecor(decorID, previewDecorGUID) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : decorID: number; previewDecorGUID: WOWGUID
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.RequestHousingMarketInfoRefresh()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingCatalog.RequestHousingMarketRefundInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingCatalog.SearchCatalogCategories(searchParams) -> categoryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : searchParams: HousingCategorySearchInfo
- Retours : categoryIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.SearchCatalogSubcategories(searchParams) -> subcategoryIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Arguments : searchParams: HousingCategorySearchInfo
- Retours : subcategoryIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingCatalog.SetPreviewCartItemShown(decorGUID, shown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingMarketCart)
- Arguments : decorGUID: WOWGUID; shown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_CATALOG_CATEGORY_UPDATED`
- Arguments : categoryID: number
- Restrictions : UniqueEvent

### `HOUSING_CATALOG_SUBCATEGORY_UPDATED`
- Arguments : subcategoryID: number
- Restrictions : UniqueEvent

### `HOUSING_DECOR_ADD_TO_PREVIEW_LIST`
- Arguments : previewItemData: HousingPreviewItemData

### `HOUSING_DECOR_PREVIEW_LIST_REMOVE_FROM_WORLD`
- Arguments : decorGUID: WOWGUID

### `HOUSING_DECOR_PREVIEW_LIST_UPDATED`
- Arguments : aucun documente

### `HOUSING_REFUND_LIST_UPDATED`
- Arguments : aucun documente

### `HOUSING_STORAGE_ENTRY_UPDATED`
- Arguments : entryVariantID: HousingCatalogEntryVariantID
- Restrictions : UniqueEvent

### `HOUSING_STORAGE_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

## Types

### `HousingBundleDecorEntryInfo` (Structure)
- Champs : decorID: number; quantity: number

### `HousingBundleInfo` (Structure)
- Champs : productID: number; price: number; originalPrice: number?; nonDecorProducts: table<number>; decorEntries: table<HousingBundleDecorEntryInfo>; canPreview: bool = True

### `HousingCatalogCategoryInfo` (Structure)
- Champs : ID: number; orderIndex: number; name: cstring?; icon: textureAtlas?; subcategoryIDs: table<number>; anyStoredEntries: bool

### `HousingCatalogEntryInfo` (Structure)
- Role : Base information about an object in the Catalog; For info for a specific owned stack of this object, see HousingCatalogEntryVariantInfo
- Champs : recordID: number; entryType: HousingCatalogEntryType; itemID: number?; name: cstring; asset: ModelAsset?; iconTexture: FileAsset?; iconAtlas: textureAtlas?; uiModelSceneID: number?; categoryIDs: table<number>; subcategoryIDs: table<number>; dataTagsByID: LuaValueVariant; size: HousingCatalogEntrySize; placementCost: number; totalNumStored: number; remainingRedeemable: number; totalNumPlaced: number; destroyableInstanceCount: number; isUniqueTrophy: bool; isAllowedOutdoors: bool; isAllowedIndoors: bool; canCustomize: bool; isPrefab: bool; quality: ItemQuality?; firstAcquisitionBonus: number; sourceText: cstring

### `HousingCatalogEntryVariantInfo` (Structure)
- Role : Represents a single stack of instances of an object in the Catalog, that are all of a specific variation; For example, a stack of undyed chairs, or blue-dyed tables
- Champs : entryVariantID: HousingCatalogEntryVariantID; numStored: number; dyeSlots: table<HousingDecorDyeSlot>

### `HousingCatalogSubcategoryInfo` (Structure)
- Champs : ID: number; orderIndex: number; parentCategoryID: number; name: cstring?; icon: textureAtlas?; anyStoredEntries: bool

### `HousingCategorySearchInfo` (Structure)
- Champs : withStoredEntriesOnly: bool = False; includeFeaturedCategory: bool = False; editorModeContext: HouseEditorMode?

### `HousingFeaturedSmallProductInfo` (Structure)
- Champs : entryVariantID: HousingCatalogEntryVariantID?; productID: number; price: number; originalPrice: number?; canPreview: bool

### `HousingMarketInfo` (Structure)
- Champs : price: number; productID: number; bundleIDs: table<number>

### `HousingPreviewItemData` (Structure)
- Champs : decorGUID: WOWGUID?; productID: number?; bundleCatalogShopProductID: number?; isBundleParent: bool; isBundleChild: bool; id: number; decorID: number; name: string; icon: number; price: number; salePrice: number?

