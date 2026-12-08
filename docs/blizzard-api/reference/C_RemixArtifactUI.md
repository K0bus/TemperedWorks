---
title: Ref API - C_RemixArtifactUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RemixArtifactUI` (namespace `C_RemixArtifactUI`) : 8 fonctions, 2 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_RemixArtifactUI.ClearRemixArtifactItem()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactUI)

### `C_RemixArtifactUI.GetAppearanceInfoByID(artifactAppearanceID) -> uiCameraID, altHandUICameraID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactUI)
- Arguments : artifactAppearanceID: number
- Retours : uiCameraID: number; altHandUICameraID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_RemixArtifactUI.GetArtifactArtInfo() -> artifactArtInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RemixArtifactUI)
- Retours : artifactArtInfo: RemixArtifactArtInfo
- Restrictions : MayReturnNothing

### `C_RemixArtifactUI.GetArtifactItemInfo() -> itemID, altItemID, artifactAppearanceID, appearanceModID, itemAppearanceID, altItemAppearanceID, altOnTop`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactUI)
- Retours : itemID: number; altItemID: number?; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool
- Restrictions : MayReturnNothing

### `C_RemixArtifactUI.GetCurrArtifactItemID() -> reqitemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactUI)
- Retours : reqitemID: number?

### `C_RemixArtifactUI.GetCurrItemSpecIndex() -> specIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RemixArtifactTutorialUI)
- Retours : specIndex: luaIndex?

### `C_RemixArtifactUI.GetCurrTraitTreeID() -> traitTreeID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactUI)
- Retours : traitTreeID: number?

### `C_RemixArtifactUI.ItemInSlotIsRemixArtifact(invSlot) -> isRemixArtifact`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (RemixArtifactTutorialUI)
- Arguments : invSlot: luaIndex
- Retours : isRemixArtifact: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `REMIX_ARTIFACT_ITEM_SPECS_LOADED`
- Arguments : success: bool

### `REMIX_ARTIFACT_UPDATE`
- Arguments : aucun documente

## Types

### `RemixArtifactAppearanceInfo` (Structure)
- Champs : uiCameraID: number; altHandUICameraID: number?

### `RemixArtifactArtInfo` (Structure)
- Champs : textureKit: textureKit; titleName: string; uiModelSceneID: number; spellVisualKitID: number

### `RemixArtifactInfo` (Structure)
- Champs : itemID: number; altItemID: number?; artifactAppearanceID: number; appearanceModID: number; itemAppearanceID: number?; altItemAppearanceID: number?; altOnTop: bool

