---
title: Ref API - C_Flyout
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Flyout` (namespace `C_Flyout`) : 6 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Flyout.FlyoutHasSpell(flyoutID, spellID) -> hasSpell`
- Statut : **verifie en jeu : present**
- Arguments : flyoutID: number; spellID: number
- Retours : hasSpell: bool
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Flyout.GetFlyoutID(index) -> flyoutID`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : flyoutID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Flyout.GetFlyoutInfo(flyoutID) -> info`
- Statut : **verifie en jeu : present**
- Arguments : flyoutID: number
- Retours : info: FlyoutInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Flyout.GetFlyoutSlotInfo(flyoutID, slotIndex) -> slotInfo`
- Statut : **verifie en jeu : present**
- Arguments : flyoutID: number; slotIndex: luaIndex
- Retours : slotInfo: FlyoutSlotInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Flyout.GetFlyoutTexture(flyoutID) -> textureID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GamepadActionBars)
- Arguments : flyoutID: number
- Retours : textureID: fileID
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

### `C_Flyout.GetNumFlyouts() -> numFlyouts`
- Statut : **verifie en jeu : present**
- Retours : numFlyouts: number

## Types

### `FlyoutInfo` (Structure)
- Champs : name: string; description: string; numSlots: number; isKnown: bool

### `FlyoutSlotInfo` (Structure)
- Champs : spellID: number; overrideSpellID: number; isKnown: bool; name: string?; specID: number?

