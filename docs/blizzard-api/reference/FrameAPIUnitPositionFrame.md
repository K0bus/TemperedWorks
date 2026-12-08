---
title: Ref API - FrameAPIUnitPositionFrame
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIUnitPositionFrame` (fonctions globales) : 12 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddUnit(unitTokenString, asset, width, height, r, g, b, a, sublayer, showFacing)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unitTokenString: cstring; asset: TextureAssetDisk; width: uiUnit?; height: uiUnit?; r: number?; g: number?; b: number?; a: number?; sublayer: number?; showFacing: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClearUnits()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `FinalizeUnits()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `GetMouseOverUnits() -> units`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : units: UnitTokenType

### `GetPlayerPingScale() -> scale`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : scale: number

### `GetUiMapID() -> mapID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : mapID: number

### `SetPlayerPingScale(scale)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPlayerPingTexture(textureType, asset, width, height)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : textureType: PingTextureType; asset: FileAsset; width: uiUnit = 0; height: uiUnit = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUiMapID(mapID)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : mapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUnitColor(unit, colorR, colorG, colorB, colorA)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : unit: UnitTokenType; colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StartPlayerPing(duration, fadeDuration)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : duration: number = 0; fadeDuration: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `StopPlayerPing()`
- Statut : **en jeu : ABSENT** (la doc le liste)

