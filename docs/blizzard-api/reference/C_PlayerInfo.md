---
title: Ref API - C_PlayerInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PlayerLocationInfo` (namespace `C_PlayerInfo`) : 7 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PlayerInfo.GUIDIsPlayer(guid) -> isPlayer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : guid: WOWGUID
- Retours : isPlayer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.GetClass(playerLocation) -> className, classFilename, classID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Channels, SharedMapDataProviders, GamepadActionBars)
- Arguments : playerLocation: PlayerLocation
- Retours : className: cstring?; classFilename: cstring?; classID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.GetName(playerLocation) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : playerLocation: PlayerLocation
- Retours : name: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.GetRace(playerLocation) -> raceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : playerLocation: PlayerLocation
- Retours : raceID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.GetSex(playerLocation) -> sex`
- Statut : **verifie en jeu : present**
- Arguments : playerLocation: PlayerLocation
- Retours : sex: UnitSex?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.IsConnected(playerLocation) -> isConnected`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Channels)
- Arguments : playerLocation: PlayerLocation?
- Retours : isConnected: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerInfo.UnitIsSameServer(playerLocation) -> unitIsSameServer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopupShared)
- Arguments : playerLocation: PlayerLocation
- Retours : unitIsSameServer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

