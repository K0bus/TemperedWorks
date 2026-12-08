---
title: Ref API - C_CovenantPreview
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CovenantPreview` (namespace `C_CovenantPreview`) : 2 fonctions, 2 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CovenantPreview.CloseFromUI()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CovenantPreviewUI)

### `C_CovenantPreview.GetCovenantInfoForPlayerChoiceResponseID(playerChoiceResponseID) -> previewInfo`
- Statut : **verifie en jeu : present**
- Arguments : playerChoiceResponseID: number
- Retours : previewInfo: CovenantPreviewInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

## Evenements

### `COVENANT_PREVIEW_CLOSE`
- Arguments : aucun documente

### `COVENANT_PREVIEW_OPEN`
- Arguments : previewInfo: CovenantPreviewInfo

## Types

### `CovenantAbilityInfo` (Structure)
- Champs : spellID: number; type: CovenantAbilityType

### `CovenantFeatureInfo` (Structure)
- Champs : name: cstring; description: cstring; texture: number

### `CovenantPreviewInfo` (Structure)
- Champs : textureKit: textureKit; transmogSetID: number; mountID: number; covenantName: string; covenantZone: string; description: string; covenantCrest: textureAtlas; covenantAbilities: table<CovenantAbilityInfo>; fromPlayerChoice: bool; covenantSoulbinds: table<CovenantSoulbindInfo>; featureInfo: CovenantFeatureInfo

### `CovenantSoulbindInfo` (Structure)
- Champs : spellID: number; uiTextureKit: textureKit; name: cstring; description: cstring; sortOrder: number

