---
title: Ref API - C_NamePlateManager
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `NamePlateManager` (namespace `C_NamePlateManager`) : 4 fonctions, 7 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_NamePlateManager.GetNamePlateHitTestInsets(type) -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Role : Returns the values used to adjust the hit testing area for nameplates.
- Arguments : type: NamePlateType
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NamePlateManager.IsNamePlateUnitBehindCamera(unitToken) -> isBehindCamera`
- Statut : **verifie en jeu : present**
- Role : Returns whether the unit to which the nameplate is attached is behind the player's camera.
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : unitToken: UnitTokenNamePlate
- Retours : isBehindCamera: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NamePlateManager.SetNamePlateHitTestInsets(type, left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Role : Provide values to adjust the hit testing area for nameplates. Positive values will decrease the hit test area, negative values will increase it. Note that all hit testing is clamped to the bounds of the nameplate and can not be moved outside it.
- Arguments : type: NamePlateType; left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : HasRestrictions, SecretArguments=NotAllowed

### `C_NamePlateManager.SetNamePlateSimplified(unitToken, isSimplified)`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Set whether the nameplate attached to a unit is considered simplified, which can change the way it's displayed.
- Usage dans l'UI Blizzard : 1 appels (NamePlates)
- Arguments : unitToken: UnitTokenNamePlate; isSimplified: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `FORBIDDEN_NAME_PLATE_CREATED`
- Arguments : namePlateFrame: NamePlateFrame

### `FORBIDDEN_NAME_PLATE_UNIT_ADDED`
- Arguments : unitToken: UnitTokenType

### `FORBIDDEN_NAME_PLATE_UNIT_REMOVED`
- Arguments : unitToken: UnitTokenType

### `NAME_PLATE_CREATED`
- Arguments : namePlateFrame: NamePlateFrame

### `NAME_PLATE_UNIT_ADDED`
- Arguments : unitToken: UnitTokenType

### `NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED`
- Arguments : unitTarget: UnitTokenVariant; isBehindCamera: bool

### `NAME_PLATE_UNIT_REMOVED`
- Arguments : unitToken: UnitTokenType

