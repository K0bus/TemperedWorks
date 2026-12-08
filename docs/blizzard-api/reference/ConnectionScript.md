---
title: Ref API - ConnectionScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ConnectionScript` (fonctions globales) : 13 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CancelLogout()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (StaticPopup_Game, Game)

### `ForceLogout()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (ClassTrial, ExpansionTrial, Kiosk)

### `ForceQuit()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `GetNativeRealmID() -> nativeRealmID`
- Statut : **verifie en jeu : present**
- Retours : nativeRealmID: number

### `GetNetIpTypes() -> ipTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerformanceBar)
- Retours : ipTypes: ConnectionIptype

### `GetNetStats() -> in, out, latencyList`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (PerformanceBar, MicroMenu)
- Retours : in: number; out: number; latencyList: number

### `GetProtocolTypes() -> protocolTypes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerformanceBar)
- Retours : protocolTypes: ConnectionProtocol

### `GetRealmID() -> realmID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (FriendsFrame)
- Retours : realmID: number

### `GetRealmName() -> realmName`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (RecruitAFriend, FriendsFrame)
- Retours : realmName: cstring

### `IsOnTournamentRealm() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: bool

### `Logout()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (StaticPopup_Game, ClassTrial, ChatFrameBase)

### `Quit()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)

### `SelectedRealmName() -> selectedRealmName`
- Statut : **verifie en jeu : present**
- Retours : selectedRealmName: cstring

