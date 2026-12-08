---
title: Ref API - C_TransmogCollection
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TransmogrifyCollection` (namespace `C_TransmogCollection`) : 84 fonctions, 0 evenements, 8 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TransmogCollection.AccountCanCollectSource(sourceID) -> hasItemData, canCollect`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : sourceID: number
- Retours : hasItemData: bool; canCollect: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.AreAllCollectionTypeFiltersChecked() -> areAllCollectionTypeFiltersChecked`
- Statut : **verifie en jeu : present**
- Retours : areAllCollectionTypeFiltersChecked: bool

### `C_TransmogCollection.AreAllSourceTypeFiltersChecked() -> areAllSourceTypeFiltersChecked`
- Statut : **verifie en jeu : present**
- Retours : areAllSourceTypeFiltersChecked: bool

### `C_TransmogCollection.CanAppearanceHaveIllusion(appearanceID) -> canHaveIllusion`
- Statut : **verifie en jeu : present**
- Arguments : appearanceID: number
- Retours : canHaveIllusion: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.ClearNewAppearance(visualID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : visualID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.ClearSearch(searchType) -> completed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections, Transmog)
- Arguments : searchType: TransmogSearchType
- Retours : completed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.DeleteCustomSet(customSetID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : customSetID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.EndSearch()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

### `C_TransmogCollection.GetAllAppearanceSources(itemAppearanceID) -> itemModifiedAppearanceIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemAppearanceID: number
- Retours : itemModifiedAppearanceIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAllFactionsShown() -> shown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : shown: bool

### `C_TransmogCollection.GetAllRacesShown() -> shown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : shown: bool

### `C_TransmogCollection.GetAppearanceCameraID(itemAppearanceID, variation) -> cameraID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : itemAppearanceID: number; variation: TransmogCameraVariation?
- Retours : cameraID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAppearanceCameraIDBySource(itemModifiedAppearanceID, variation) -> cameraID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, Collections)
- Arguments : itemModifiedAppearanceID: number; variation: TransmogCameraVariation?
- Retours : cameraID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAppearanceInfoBySource(itemModifiedAppearanceID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (TransmogShared, UIPanels_Game, Transmog)
- Arguments : itemModifiedAppearanceID: number
- Retours : info: TransmogAppearanceInfoBySourceData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAppearanceSourceDrops(itemModifiedAppearanceID) -> encounterInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemModifiedAppearanceID: number
- Retours : encounterInfo: table<TransmogAppearanceJournalEncounterInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAppearanceSourceInfo(itemModifiedAppearanceID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 26 appels (Collections, TransmogShared, UIPanels_Game)
- Arguments : itemModifiedAppearanceID: number
- Retours : info: TransmogAppearanceSourceInfoData
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetAppearanceSources(appearanceID, categoryType, transmogLocation) -> sources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TransmogShared, FrameXMLUtil)
- Arguments : appearanceID: number; categoryType: TransmogCollectionType?; transmogLocation: TransmogLocation?
- Retours : sources: table<AppearanceSourceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetArtifactAppearanceStrings(appearanceID) -> name, hyperlink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Arguments : appearanceID: number
- Retours : name: cstring; hyperlink: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCategoryAppearances(category, transmogLocation, option) -> appearances`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : category: TransmogCollectionType; transmogLocation: TransmogLocation?; option: TransmogOutfitSlotOption?
- Retours : appearances: table<TransmogCategoryAppearanceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCategoryCollectedCount(category) -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : category: TransmogCollectionType
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCategoryForItem(itemModifiedAppearanceID) -> collectionCategory`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, UIPanels_Game)
- Arguments : itemModifiedAppearanceID: number
- Retours : collectionCategory: TransmogCollectionType
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCategoryInfo(category) -> name, isWeapon, canHaveIllusions, canMainHand, canOffHand, canRanged`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (Collections, FrameXMLUtil, UIPanels_Game)
- Arguments : category: TransmogCollectionType
- Retours : name: cstring; isWeapon: bool; canHaveIllusions: bool; canMainHand: bool; canOffHand: bool; canRanged: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCategoryTotal(category) -> total`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : category: TransmogCollectionType
- Retours : total: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetClassFilter() -> classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Collections, Transmog)
- Retours : classID: number

### `C_TransmogCollection.GetCollectedShown() -> shown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : shown: bool

### `C_TransmogCollection.GetCustomSetHyperlinkFromItemTransmogInfoList(itemTransmogInfoList) -> hyperlink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : itemTransmogInfoList: table<ItemTransmogInfo>
- Retours : hyperlink: cstring
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCustomSetInfo(customSetID) -> name, icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (Transmog, FrameXML)
- Arguments : customSetID: number
- Retours : name: cstring; icon: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCustomSetItemTransmogInfoList(customSetID) -> list`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Transmog, TransmogShared, FrameXML)
- Arguments : customSetID: number
- Retours : list: table<ItemTransmogInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetCustomSets() -> customSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Transmog, FrameXML)
- Retours : customSetID: table<number>

### `C_TransmogCollection.GetFallbackWeaponAppearance() -> appearanceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, TransmogShared)
- Retours : appearanceID: number?

### `C_TransmogCollection.GetFilteredCategoryCollectedCount(category) -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : category: TransmogCollectionType
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetFilteredCategoryTotal(category) -> total`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : category: TransmogCollectionType
- Retours : total: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetIllusionInfo(illusionID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXMLUtil, Collections, UIPanels_Game)
- Arguments : illusionID: number
- Retours : info: TransmogIllusionInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetIllusionStrings(illusionID) -> name, hyperlink, sourceText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (TransmogShared, UIPanels_Game, Transmog)
- Arguments : illusionID: number
- Retours : name: string; hyperlink: string; sourceText: string?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetIllusions(category) -> illusions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, Collections)
- Arguments : category: TransmogCollectionType?
- Retours : illusions: table<TransmogIllusionInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetInspectItemTransmogInfoList() -> list`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (InspectUI)
- Retours : list: table<ItemTransmogInfo>
- Restrictions : MayReturnNothing

### `C_TransmogCollection.GetIsAppearanceFavorite(itemAppearanceID) -> isFavorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, TransmogShared)
- Arguments : itemAppearanceID: number
- Retours : isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetItemInfo(itemInfo) -> itemAppearanceID, itemModifiedAppearanceID`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : itemAppearanceID: number; itemModifiedAppearanceID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetItemTransmogInfoListFromCustomSetHyperlink(hyperlink) -> list`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : hyperlink: cstring
- Retours : list: table<ItemTransmogInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetLatestAppearance() -> visualID, category`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Game)
- Retours : visualID: number; category: TransmogCollectionType
- Restrictions : MayReturnNothing

### `C_TransmogCollection.GetNumMaxCustomSets() -> maxCustomSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, FrameXML)
- Retours : maxCustomSets: number

### `C_TransmogCollection.GetNumTransmogSources() -> count`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Retours : count: number

### `C_TransmogCollection.GetPairedArtifactAppearance(itemModifiedAppearanceID) -> pairedItemModifiedAppearanceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UIPanels_Game, TransmogShared, FrameXML)
- Arguments : itemModifiedAppearanceID: number
- Retours : pairedItemModifiedAppearanceID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetSourceIcon(itemModifiedAppearanceID) -> icon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ObjectiveTracker, Collections, FrameXML)
- Arguments : itemModifiedAppearanceID: number
- Retours : icon: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetSourceInfo(sourceID) -> sourceInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 16 appels (Collections, Transmog, TransmogShared)
- Arguments : sourceID: number
- Retours : sourceInfo: AppearanceSourceInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetSourceItemID(itemModifiedAppearanceID) -> itemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, Transmog, PerksProgram)
- Arguments : itemModifiedAppearanceID: number
- Retours : itemID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetSourceRequiredHoliday(itemModifiedAppearanceID) -> holidayName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : itemModifiedAppearanceID: number
- Retours : holidayName: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.GetUncollectedShown() -> shown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : shown: bool

### `C_TransmogCollection.GetValidAppearanceSourcesForClass(appearanceID, classID, categoryType, transmogLocation) -> sources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : appearanceID: number; classID: number; categoryType: TransmogCollectionType?; transmogLocation: TransmogLocation?
- Retours : sources: table<AppearanceSourceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.HasAnyAppearance() -> hasAnyAppearance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, Collections)
- Retours : hasAnyAppearance: bool

### `C_TransmogCollection.HasFavorites() -> hasFavorites`
- Statut : **verifie en jeu : present**
- Retours : hasFavorites: bool

### `C_TransmogCollection.IsAppearanceHiddenVisual(appearanceID) -> isHiddenVisual`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Transmog, UIPanels_Game)
- Arguments : appearanceID: number
- Retours : isHiddenVisual: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsCategoryValidForItem(category, itemInfo) -> isValid`
- Statut : **verifie en jeu : present**
- Arguments : category: TransmogCollectionType; itemInfo: ItemInfo
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsNewAppearance(visualID) -> isNew`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections, Transmog)
- Arguments : visualID: number
- Retours : isNew: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsSearchDBLoading() -> isLoading`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Retours : isLoading: bool

### `C_TransmogCollection.IsSearchInProgress(searchType) -> inProgress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Collections, Transmog)
- Arguments : searchType: TransmogSearchType
- Retours : inProgress: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsSourceTypeFilterChecked(index) -> checked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : index: luaIndex
- Retours : checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsSpellItemEnchantmentHiddenVisual(spellItemEnchantmentID) -> isHiddenVisual`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : spellItemEnchantmentID: number
- Retours : isHiddenVisual: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsUsingDefaultFilters() -> isUsingDefaultFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Retours : isUsingDefaultFilters: bool

### `C_TransmogCollection.IsValidCustomSetName(name) -> isApproved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : name: cstring
- Retours : isApproved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.IsValidTransmogSource(source) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, Collections)
- Arguments : source: TransmogSource
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.ModifyCustomSet(customSetID, itemTransmogInfoList)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, FrameXML)
- Arguments : customSetID: number; itemTransmogInfoList: table<ItemTransmogInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.NewCustomSet(name, icon, itemTransmogInfoList) -> customSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : name: cstring; icon: fileID; itemTransmogInfoList: table<ItemTransmogInfo>
- Retours : customSetID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.PlayerCanCollectSource(sourceID) -> hasItemData, canCollect`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (FrameXMLUtil, TransmogShared, SharedXMLGame)
- Arguments : sourceID: number
- Retours : hasItemData: bool; canCollect: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.PlayerHasTransmog(itemID, itemAppearanceModID) -> hasTransmog`
- Statut : **verifie en jeu : present**
- Arguments : itemID: number; itemAppearanceModID: number = 0
- Retours : hasTransmog: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.PlayerHasTransmogByItemInfo(itemInfo) -> hasTransmog`
- Statut : **verifie en jeu : present**
- Arguments : itemInfo: ItemInfo
- Retours : hasTransmog: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance(itemModifiedAppearanceID) -> hasTransmog`
- Statut : **verifie en jeu : present**
- Arguments : itemModifiedAppearanceID: number
- Retours : hasTransmog: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.PlayerKnowsSource(sourceID) -> isKnown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : sourceID: number
- Retours : isKnown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.RenameCustomSet(customSetID, name)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : customSetID: number; name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SearchProgress(searchType) -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : searchType: TransmogSearchType
- Retours : progress: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SearchSize(searchType) -> size`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : searchType: TransmogSearchType
- Retours : size: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetAllCollectionTypeFilters(checked)`
- Statut : **verifie en jeu : present**
- Arguments : checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetAllFactionsShown(shown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : shown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetAllRacesShown(shown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : shown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetAllSourceTypeFilters(checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections, Transmog)
- Arguments : checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetClassFilter(classID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : classID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetCollectedShown(shown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Collections, Transmog)
- Arguments : shown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetDefaultFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)

### `C_TransmogCollection.SetIsAppearanceFavorite(itemAppearanceID, isFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TransmogShared, Collections)
- Arguments : itemAppearanceID: number; isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetSearch(searchType, searchText) -> completed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Collections, Transmog)
- Arguments : searchType: TransmogSearchType; searchText: string
- Retours : completed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetSearchAndFilterCategory(category)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : category: TransmogCollectionType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetSourceTypeFilter(index, checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : index: luaIndex; checked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.SetUncollectedShown(shown)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Arguments : shown: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogCollection.UpdateUsableAppearances()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

## Types

### `TransmogCameraVariation` (Enumeration)
- Valeurs : None=0, RightShoulder=1, CloakBackpack=1

### `TransmogAppearanceInfoBySourceData` (Structure)
- Champs : appearanceID: number; appearanceIsCollected: bool; sourceIsCollected: bool; sourceIsCollectedPermanent: bool; sourceIsCollectedConditional: bool; meetsTransmogPlayerCondition: bool; appearanceHasAnyNonLevelRequirements: bool; appearanceMeetsNonLevelRequirements: bool; appearanceIsUsable: bool; appearanceNumSources: number; sourceIsKnown: bool; canDisplayOnPlayer: bool; isAnySourceValidForPlayer: bool

### `TransmogAppearanceJournalEncounterInfo` (Structure)
- Champs : instance: string; instanceType: number; tiers: table<string>; encounter: string; difficulties: table<string>

### `TransmogAppearanceSourceInfoData` (Structure)
- Champs : category: TransmogCollectionType; itemAppearanceID: number; canHaveIllusion: bool; icon: fileID; isCollected: bool; itemLink: string; transmoglink: string; sourceType: luaIndex?; itemSubclass: number; ignoreModelAttachmentChecksForIllusion: bool

### `TransmogCategoryAppearanceInfo` (Structure)
- Champs : visualID: number; isCollected: bool; isFavorite: bool; isHideVisual: bool; canDisplayOnPlayer: bool; uiOrder: number; exclusions: number; isUsable: bool; hasRequiredHoliday: bool; hasActiveRequiredHoliday: bool; minIlvl: number; isValidForEquippedItem: bool; alwaysShowItem: bool?

### `TransmogCategoryInfo` (Structure)
- Champs : name: cstring; isWeapon: bool = False; canHaveIllusions: bool = False; canMainHand: bool = False; canOffHand: bool = False; canRanged: bool = False

### `TransmogCustomSetInfo` (Structure)
- Champs : name: cstring; icon: fileID

### `TransmogIllusionInfo` (Structure)
- Champs : visualID: number; sourceID: number; icon: fileID; isCollected: bool; isUsable: bool; isHideVisual: bool

