---
title: Ref API - FrameAPICinematicModel
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPICinematicModel` (fonctions globales) : 18 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `EquipItem(itemID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : itemID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `InitializeCamera(scaleFactor)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scaleFactor: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `InitializePanCamera(scaleFactor)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scaleFactor: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `RefreshCamera()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `SetAnimOffset(offset)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : offset: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraPosition(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCameraTarget(positionX, positionY, positionZ)`
- Statut : **verifie en jeu : present**
- Arguments : positionX: number; positionY: number; positionZ: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCreatureData(creatureID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : creatureID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFacingLeft(isFacingLeft)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : isFacingLeft: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFadeTimes(fadeInSeconds, fadeOutSeconds)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : fadeInSeconds: number; fadeOutSeconds: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHeightFactor(factor)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : factor: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJumpInfo(jumpLength, jumpHeight)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : jumpLength: number; jumpHeight: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPanDistance(scale)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpellVisualKit(visualKitID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 2 appels (PerksProgram)
- Arguments : visualKitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTargetDistance(scale)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StartPan(panType, durationSeconds, doFade, visKitID, startPositionScale, speedMultiplier)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : panType: luaIndex; durationSeconds: number; doFade: bool = False; visKitID: number = 0; startPositionScale: number = 0; speedMultiplier: number = 1
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StopPan()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `UnequipItems()`
- Statut : **en jeu : ABSENT** (la doc le liste)

