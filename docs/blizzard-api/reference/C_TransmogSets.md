---
title: Ref API - C_TransmogSets
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TransmogrifySets` (namespace `C_TransmogSets`) : 42 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TransmogSets.ClearLatestSource()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)

### `C_TransmogSets.ClearNewSource(sourceID)`
- Statut : **verifie en jeu : present**
- Arguments : sourceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.ClearSetNewSourcesForSlot(transmogSetID, slot)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : transmogSetID: number; slot: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetAllSets() -> sets`
- Statut : **verifie en jeu : present**
- Retours : sets: table<TransmogSetInfo>

### `C_TransmogSets.GetAllSourceIDs(transmogSetID) -> sources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXMLGame, CovenantPreviewUI, AccountStore)
- Arguments : transmogSetID: number
- Retours : sources: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetAvailableSets() -> sets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Retours : sets: table<TransmogSetInfo>

### `C_TransmogSets.GetBaseSetID(transmogSetID) -> baseTransmogSetID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (Collections, TransmogShared, Transmog)
- Arguments : transmogSetID: number
- Retours : baseTransmogSetID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetBaseSets() -> sets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Retours : sets: table<TransmogSetInfo>

### `C_TransmogSets.GetBaseSetsFilter(index) -> isChecked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : index: luaIndex
- Retours : isChecked: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetCameraIDs() -> detailsCameraID, vendorCameraID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Transmog, Collections)
- Retours : detailsCameraID: number?; vendorCameraID: number?

### `C_TransmogSets.GetFilteredBaseSetsCounts() -> numCollected, numTotal`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : numCollected: number; numTotal: number

### `C_TransmogSets.GetFullBaseSetsCounts() -> numCollected, numTotal`
- Statut : **verifie en jeu : present**
- Retours : numCollected: number; numTotal: number

### `C_TransmogSets.GetIsFavorite(transmogSetID) -> isFavorite, isGroupFavorite`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : transmogSetID: number
- Retours : isFavorite: bool; isGroupFavorite: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetLatestSource() -> sourceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Retours : sourceID: number

### `C_TransmogSets.GetSetInfo(transmogSetID) -> set`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Collections, Transmog, FrameXMLUtil)
- Arguments : transmogSetID: number
- Retours : set: TransmogSetInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSetNewSources(transmogSetID) -> sourceIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : transmogSetID: number
- Retours : sourceIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSetPrimaryAppearances(transmogSetID) -> apppearances`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TransmogShared)
- Arguments : transmogSetID: number
- Retours : apppearances: table<TransmogSetPrimaryAppearanceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSetsContainingSourceID(sourceID) -> setIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : sourceID: number
- Retours : setIDs: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSetsFilter(index) -> isChecked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : index: luaIndex
- Retours : isChecked: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSourceIDsForSlot(transmogSetID, slot) -> sources`
- Statut : **verifie en jeu : present**
- Arguments : transmogSetID: number; slot: luaIndex
- Retours : sources: table<number>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetSourcesForSlot(transmogSetID, slot) -> sources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections, Transmog)
- Arguments : transmogSetID: number; slot: luaIndex
- Retours : sources: table<AppearanceSourceInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetTransmogSetsClassFilter() -> classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : classID: number

### `C_TransmogSets.GetUsableSets() -> sets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TransmogShared)
- Retours : sets: table<TransmogSetInfo>

### `C_TransmogSets.GetValidBaseSetsCountsForCharacter() -> numCollected, numTotal`
- Statut : **verifie en jeu : present**
- Retours : numCollected: number; numTotal: number

### `C_TransmogSets.GetValidClassForSet(transmogSetID) -> classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : transmogSetID: number
- Retours : classID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.GetVariantSets(transmogSetID) -> sets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (TransmogShared, Transmog, Collections)
- Arguments : transmogSetID: number
- Retours : sets: table<TransmogSetInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.HasAnyValidSets() -> hasAnyValidSets`
- Statut : **verifie en jeu : present**
- Retours : hasAnyValidSets: bool

### `C_TransmogSets.HasAvailableSets() -> hasAvailableSets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : hasAvailableSets: bool

### `C_TransmogSets.HasUsableSets() -> hasUsableSets`
- Statut : **verifie en jeu : present**
- Retours : hasUsableSets: bool

### `C_TransmogSets.IsBaseSetCollected(transmogSetID) -> isCollected`
- Statut : **verifie en jeu : present**
- Arguments : transmogSetID: number
- Retours : isCollected: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.IsNewSource(sourceID) -> isNew`
- Statut : **verifie en jeu : present**
- Arguments : sourceID: number
- Retours : isNew: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.IsSetVisible(transmogSetID) -> isVisible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : transmogSetID: number
- Retours : isVisible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.IsUsingDefaultBaseSetsFilters() -> isUsingDefaultBaseSetsFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Retours : isUsingDefaultBaseSetsFilters: bool

### `C_TransmogSets.IsUsingDefaultSetsFilters() -> isUsingDefaultSetsFilters`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Retours : isUsingDefaultSetsFilters: bool

### `C_TransmogSets.SetBaseSetsFilter(index, isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)
- Arguments : index: luaIndex; isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.SetDefaultBaseSetsFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Collections)

### `C_TransmogSets.SetDefaultSetsFilters()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)

### `C_TransmogSets.SetHasNewSources(transmogSetID) -> hasNewSources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (TransmogShared, Collections)
- Arguments : transmogSetID: number
- Retours : hasNewSources: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.SetHasNewSourcesForSlot(transmogSetID, slot) -> hasNewSources`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Arguments : transmogSetID: number; slot: luaIndex
- Retours : hasNewSources: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.SetIsFavorite(transmogSetID, isFavorite)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Transmog, Collections)
- Arguments : transmogSetID: number; isFavorite: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.SetSetsFilter(index, isChecked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Transmog)
- Arguments : index: luaIndex; isChecked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TransmogSets.SetTransmogSetsClassFilter(classID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Collections)
- Arguments : classID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `TransmogSetInfo` (Structure)
- Champs : setID: number; name: string; baseSetID: number?; description: cstring?; label: cstring?; expansionID: number; patchID: number; uiOrder: number; classMask: number; hiddenUntilCollected: bool; requiredFaction: cstring?; collected: bool; favorite: bool; limitedTimeSet: bool; validForCharacter: bool; grantAsPrecedingVariant: bool

### `TransmogSetPrimaryAppearanceInfo` (Structure)
- Champs : appearanceID: number; collected: bool

