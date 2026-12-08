---
title: Ref API - C_AnimaDiversion
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AnimaDiversionInfo` (namespace `C_AnimaDiversion`) : 7 fonctions, 3 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AnimaDiversion.CloseUI()`
- Statut : **verifie en jeu : present**

### `C_AnimaDiversion.GetAnimaDiversionNodes() -> animaNodes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (AnimaDiversionUI)
- Retours : animaNodes: table<AnimaDiversionNodeInfo>
- Restrictions : MayReturnNothing

### `C_AnimaDiversion.GetOriginPosition() -> normalizedPosition`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AnimaDiversionUI)
- Retours : normalizedPosition: vector2?

### `C_AnimaDiversion.GetReinforceProgress() -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AnimaDiversionUI)
- Retours : progress: number

### `C_AnimaDiversion.GetTextureKit() -> textureKit`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AnimaDiversionUI)
- Retours : textureKit: textureKit

### `C_AnimaDiversion.OpenAnimaDiversionUI()`
- Statut : **verifie en jeu : present**

### `C_AnimaDiversion.SelectAnimaNode(talentID, temporary)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (AnimaDiversionUI)
- Arguments : talentID: number; temporary: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `ANIMA_DIVERSION_CLOSE`
- Arguments : aucun documente

### `ANIMA_DIVERSION_OPEN`
- Arguments : info: AnimaDiversionFrameInfo

### `ANIMA_DIVERSION_TALENT_UPDATED`
- Arguments : aucun documente

## Types

### `AnimaDiversionNodeState` (Enumeration)
- Valeurs : Unavailable=0, Available=1, SelectedTemporary=2, SelectedPermanent=3, Cooldown=4

### `AnimaDiversionCostInfo` (Structure)
- Champs : currencyID: number; quantity: number

### `AnimaDiversionFrameInfo` (Structure)
- Champs : textureKit: textureKit; title: string; mapID: number

### `AnimaDiversionNodeInfo` (Structure)
- Champs : talentID: number; name: string; description: string; costs: table<AnimaDiversionCostInfo>; currencyID: number; icon: number; normalizedPosition: vector2; state: AnimaDiversionNodeState

