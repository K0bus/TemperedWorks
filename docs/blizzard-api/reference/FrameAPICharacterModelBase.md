---
title: Ref API - FrameAPICharacterModelBase
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPICharacterModelBase` (fonctions globales) : 24 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ApplySpellVisualKit(spellVisualKitID, oneShot)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : spellVisualKitID: number; oneShot: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CanSetUnit(unit)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unit: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted

### `FreezeAnimation(anim, variation, frame)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : anim: AnimationDataEnum; variation: number; frame: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetDisplayInfo() -> displayID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : displayID: number

### `GetDoBlend() -> doBlend`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : doBlend: bool

### `GetKeepModelOnHide() -> keepModelOnHide`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : keepModelOnHide: bool

### `HasAnimation(anim) -> hasAnimation`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : anim: AnimationDataEnum
- Retours : hasAnimation: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `PlayAnimKit(animKit, loop)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : animKit: number; loop: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `RefreshCamera()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `RefreshUnit()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `SetAnimation(anim, variation)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : anim: AnimationDataEnum; variation: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetBarberShopAlternateForm()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `SetCamDistanceScale(scale)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCreature(creatureID, displayID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : creatureID: number; displayID: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDisplayInfo(displayID, mountDisplayID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : displayID: number; mountDisplayID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDoBlend(doBlend)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : doBlend: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetItem(itemID, appearanceModID, itemVisualID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : itemID: number; appearanceModID: number?; itemVisualID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetItemAppearance(itemAppearanceID, itemVisualID, itemSubclass)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : itemAppearanceID: number; itemVisualID: number?; itemSubclass: ItemWeaponSubclass?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetKeepModelOnHide(keepModelOnHide)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : keepModelOnHide: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPortraitZoom(zoom)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : zoom: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRotation(radians, animate)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number; animate: bool = True
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUnit(unit, blend, useNativeForm) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unit: UnitToken; blend: bool = True; useNativeForm: bool?
- Retours : success: bool
- Restrictions : RequiresDeclassifiedUnitIdentity, SecretArguments=AllowedWhenUntainted

### `StopAnimKit()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `ZeroCachedCenterXY()`
- Statut : **en jeu : ABSENT** (la doc le liste)

