---
title: Ref API - C_LobbyMatchmakerInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LobbyMatchmakerInfo` (namespace `C_LobbyMatchmakerInfo`) : 8 fonctions, 5 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LobbyMatchmakerInfo.AbandonQueue()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI, QueueStatusFrame)

### `C_LobbyMatchmakerInfo.EnterQueue(playlistEntry)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Arguments : playlistEntry: PartyPlaylistEntry
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LobbyMatchmakerInfo.GetCurrQueuePlaylistEntry() -> playlistEntry`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (LFGUtil, QueueStatusFrame)
- Retours : playlistEntry: PartyPlaylistEntry

### `C_LobbyMatchmakerInfo.GetCurrQueueState() -> queueState`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Retours : queueState: PlunderstormQueueState

### `C_LobbyMatchmakerInfo.GetQueueFromMainlineEnabled() -> queueFromMainlineEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GroupFinder, PVPUI)
- Retours : queueFromMainlineEnabled: bool

### `C_LobbyMatchmakerInfo.GetQueueStartTime() -> queueStartTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QueueStatusFrame)
- Retours : queueStartTime: number

### `C_LobbyMatchmakerInfo.IsInQueue() -> isInQueue`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (PVPUI, Collections, GroupFinder)
- Retours : isInQueue: bool

### `C_LobbyMatchmakerInfo.RespondToQueuePop(acceptQueue)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LFGUtil)
- Arguments : acceptQueue: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LOBBY_MATCHMAKER_QUEUE_ABANDONED`
- Arguments : aucun documente

### `LOBBY_MATCHMAKER_QUEUE_ERROR`
- Arguments : aucun documente

### `LOBBY_MATCHMAKER_QUEUE_EXPIRED`
- Arguments : aucun documente

### `LOBBY_MATCHMAKER_QUEUE_POPPED`
- Arguments : aucun documente

### `LOBBY_MATCHMAKER_QUEUE_STATUS_UPDATE`
- Arguments : aucun documente

## Types

### `PlunderstormQueueState` (Enumeration)
- Valeurs : None=0, Queued=1, Proposed=2, Suspended=3

### `LobbyMatchmakerQueueInfo` (Structure)
- Champs : isQueueActive: bool = False; playlistEntryID: PartyPlaylistEntry; queueState: PlunderstormQueueState; queueStartTime: number

