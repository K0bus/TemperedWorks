---
title: Ref API - C_Ping
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PingManager` (namespace `C_Ping`) : 6 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Ping.GetCooldownInfo() -> cooldownInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Retours : cooldownInfo: PingCooldownInfo

### `C_Ping.GetDefaultPingOptions() -> pingTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Retours : pingTypes: table<PingTypeInfo>

### `C_Ping.GetTextureKitForType(type) -> uiTextureKitID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Arguments : type: PingSubjectType
- Retours : uiTextureKitID: textureKit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Ping.IsPingSystemEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CompactRaidFrames)
- Retours : isEnabled: bool

### `C_Ping.SendMacroPing(macroInfo)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, PingUI)
- Arguments : macroInfo: PingMacroInfo
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Ping.TogglePingListener(down)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Game)
- Arguments : down: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `PING_SYSTEM_ERROR`
- Arguments : error: cstring

## Types

### `PingTypeInfo` (Structure)
- Champs : orderIndex: number; type: PingSubjectType; uiTextureKitID: textureKit

