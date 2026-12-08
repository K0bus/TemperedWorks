---
title: Ref API - RaidMarkers
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `RaidMarkers` (fonctions globales) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanBeRaidTarget(target) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CompactRaidFrames)
- Arguments : target: UnitToken
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClearRaidMarker(raidMarkerIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (CompactRaidFrames, FrameXML, ChatFrameBase)
- Arguments : raidMarkerIndex: luaIndex
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `GetNextAvailableRaidTargetMarkerIndex(startIndex, reverseSearch, wrapSearch, treatDeadNonFriendlyAsAvailable) -> nextAvailableRaidTargetMarkerIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadTargeting, GamepadActionBars)
- Arguments : startIndex: luaIndex; reverseSearch: bool = False; wrapSearch: bool = False; treatDeadNonFriendlyAsAvailable: bool = False
- Retours : nextAvailableRaidTargetMarkerIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `GetRaidTargetIndex(target) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 18 appels (CompactRaidFrames, GamepadActionBars, FrameXML)
- Arguments : target: UnitToken
- Retours : result: luaIndex?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretReturns

### `IsRaidMarkerActive(index) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CompactRaidFrames, FrameXML)
- Arguments : index: luaIndex
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `IsRaidMarkerSystemEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CompactRaidFrames)
- Retours : enabled: bool

### `PlaceRaidMarker(index, token)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (FrameXML, CompactRaidFrames, ChatFrameBase)
- Arguments : index: luaIndex; token: cstring?
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `RemoveRaidTargets()`
- Statut : **verifie en jeu : present**
- Role : Removes all assigned raid target markers.
- Usage dans l'UI Blizzard : 2 appels (FrameXML, CompactRaidFrames)
- Restrictions : HasRestrictions

### `SetRaidTarget(target, userIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (FrameXML, CompactRaidFrames, UnitFrame)
- Arguments : target: UnitToken; userIndex: luaIndex
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

