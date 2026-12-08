---
title: Ref API - C_SocialUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SocialUI` (namespace `C_SocialUI`) : 1 fonctions, 1 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SocialUI.IsSystemEnabled() -> isSocialUISystemEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (FriendsFrame, SocialUIShared, RecruitAFriend)
- Retours : isSocialUISystemEnabled: bool

## Evenements

### `SOCIAL_UI_SYSTEM_STATUS_UPDATED`
- Arguments : aucun documente

## Types

### `SocialSystemType` (Enumeration)
- Valeurs : Friends=0, QuickJoin=1, RaidList=2, RecruitAFriend=3, RecentAllies=4

### `SocialUIBlockType` (Enumeration)
- Valeurs : None=0, Ignore=1, BattleNetInviteBlock=2

### `SocialUIPresenceType` (Enumeration)
- Valeurs : Unknown=0, Online=1, Offline=2, Away=3, Busy=4, AppearOffline=5

