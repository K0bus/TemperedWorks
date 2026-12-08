---
title: Ref API - HousingCatalogSearcherAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingCatalogSearcherAPI` (fonctions globales) : 46 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAllSearchItems() -> matchingEntryVariantIDs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns all catalog entries being searched (note these are NOT search results, this is the source collection of what's being searched)
- Retours : matchingEntryVariantIDs: table<HousingCatalogEntryVariantID>

### `GetCatalogSearchResults() -> matchingEntryVariantIDs`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the most recent search result entries
- Retours : matchingEntryVariantIDs: table<HousingCatalogEntryVariantID>

### `GetEditorModeContext() -> editorModeContext`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : editorModeContext: HouseEditorMode?

### `GetFilterTagStatus(groupID, tagID) -> active`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : groupID: number; tagID: number
- Retours : active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFilteredCategoryID() -> categoryID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : categoryID: number?

### `GetFilteredSubcategoryID() -> subcategoryID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : subcategoryID: number?

### `GetNumSearchItems() -> numSearchItems`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the total number of entries being searched through
- Retours : numSearchItems: number

### `GetSearchCount() -> searchCount`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the total number of owned instances across all most recent search result entries
- Retours : searchCount: number

### `GetSearchText() -> searchText`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : searchText: string?

### `GetSortType() -> sortType`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : sortType: HousingCatalogSortType

### `IsAllowedIndoorsActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsAllowedOutdoorsActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsBaseVariantOnlyActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsCollectedActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsCustomizableOnlyActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsFirstAcquisitionBonusOnlyActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsSearchInProgress() -> isSearchInProgress`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isSearchInProgress: bool

### `IsStoredOnlyActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `IsUncollectedActive() -> isActive`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isActive: bool

### `RunSearch()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Run search with all current param values

### `SetAllInFilterTagGroup(groupID, active)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Set the toggle state of all filter tags within a specific group; If active, only entries that match Any of the tags in the group will be included in search results
- Arguments : groupID: number; active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAllowedIndoors(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, entries that can be placed in house interiors will be included in the search; Note many decor objects can be placed both indoors and outdoors, so having only this toggled on may still include decor that can also be placed outdoors
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAllowedOutdoors(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, entries that can be placed outside in plots will be included in the search; Note many decor objects can be placed both indoors and outdoors, so having only this toggled on may still include decor that can also be placed indoors
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAutoUpdateOnParamChanges(autoUpdateActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : If true, searcher automatically updates results whenever search param values are changed
- Arguments : autoUpdateActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetBaseVariantOnly(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, only the base variant of each decor entry will be included
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCollected(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, includes all owned entries, including those that are in storage OR placed in an owned house or plot; See IsStoredOnlyActive for a more exclusive toggle
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCustomizableOnly(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, catalog entries that cannot be customized (ie dyed) will be excluded from the search
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetEditorModeContext(editorModeContext)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If set, limits search results to only entries that are used/valid in the specified editor mode
- Arguments : editorModeContext: HouseEditorMode?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFilterTagStatus(groupID, tagID, active)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Set the toggle state of a single filter tag within a specific group
- Arguments : groupID: number; tagID: number; active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFilteredCategoryID(categoryID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If set, limits search results to only those within the specified category
- Arguments : categoryID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFilteredSubcategoryID(subcategoryID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If set, limits search results to only those within the specified subcategory
- Arguments : subcategoryID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFirstAcquisitionBonusOnly(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, excludes any entries that do not reward house xp when acquired for the first time
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetResultsUpdatedCallback(callback)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : callback: HousingCatalogSearchResultsUpdatedCallback
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSearchText(searchText)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If set, multiple text fields are checked for instances of the text, including name, category, subcategory, and data tags
- Arguments : searchText: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSortType(sortType)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : sortType: HousingCatalogSortType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStoredOnly(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, only entries that you have instances of available in storage will be included; This does not include entries that you own but have all been placed in a house; See IsCollectedActive for param that includes placed entries
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUncollected(isActive)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Search parameter; If true, includes entries that are not owned, meaning not available in storage nor placed in any owned houses or plots
- Arguments : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ToggleAllowedIndoors()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleAllowedOutdoors()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleBaseVariantOnly()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleCollected()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleCustomizableOnly()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleFilterTag(groupID, tagID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : groupID: number; tagID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ToggleFirstAcquisitionBonusOnly()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleStoredOnly()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ToggleUncollected()`
- Statut : **en jeu : ABSENT** (la doc le liste)

## Types

### `HousingCatalogSearchResultsUpdatedCallback` (CallbackType)

