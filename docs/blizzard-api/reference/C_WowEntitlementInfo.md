---
title: Ref API - C_WowEntitlementInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `WowEntitlementInfo` (namespace `C_WowEntitlementInfo`) : 0 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Evenements

### `ENTITLEMENT_DELIVERED`
- Arguments : entitlementType: WoWEntitlementType; textureID: number; name: string; payloadID: number?; showFancyToast: bool

### `RAF_ENTITLEMENT_DELIVERED`
- Arguments : entitlementType: WoWEntitlementType; textureID: number; name: string; payloadID: number?; showFancyToast: bool; rafVersion: RecruitAFriendRewardsVersion

## Types

### `WoWEntitlementType` (Enumeration)
- Valeurs : Item=0, Mount=1, Battlepet=2, Toy=3, Appearance=4, AppearanceSet=5, GameTime=6, Title=7, Illusion=8, Invalid=9

