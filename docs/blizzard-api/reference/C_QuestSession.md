---
title: Ref API - C_QuestSession
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestSession` (namespace `C_QuestSession`) : 14 fonctions, 8 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestSession.CanStart() -> allowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : allowed: bool

### `C_QuestSession.CanStop() -> allowed`
- Statut : **verifie en jeu : present**
- Retours : allowed: bool

### `C_QuestSession.Exists() -> exists`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (FriendsFrame, PTRFeedback, FrameXML)
- Retours : exists: bool

### `C_QuestSession.GetAvailableSessionCommand() -> command`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXML)
- Retours : command: QuestSessionCommand

### `C_QuestSession.GetPendingCommand() -> command`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : command: QuestSessionCommand

### `C_QuestSession.GetProposedMaxLevelForSession() -> proposedMaxLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : proposedMaxLevel: number

### `C_QuestSession.GetSessionBeginDetails() -> details`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML)
- Retours : details: QuestSessionPlayerDetails?

### `C_QuestSession.GetSuperTrackedQuest() -> questID`
- Statut : **verifie en jeu : present**
- Retours : questID: number?

### `C_QuestSession.HasJoined() -> hasJoined`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (LFGUtil)
- Retours : hasJoined: bool

### `C_QuestSession.HasPendingCommand() -> hasPendingCommand`
- Statut : **verifie en jeu : present**
- Retours : hasPendingCommand: bool

### `C_QuestSession.RequestSessionStart()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)

### `C_QuestSession.RequestSessionStop()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)

### `C_QuestSession.SendSessionBeginResponse(beginSession)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : beginSession: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestSession.SetQuestIsSuperTracked(questID, superTrack)`
- Statut : **verifie en jeu : present**
- Arguments : questID: number; superTrack: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `QUEST_SESSION_CREATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_SESSION_DESTROYED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_SESSION_ENABLED_STATE_CHANGED`
- Arguments : enabled: bool

### `QUEST_SESSION_JOINED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_SESSION_LEFT`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `QUEST_SESSION_MEMBER_CONFIRM`
- Arguments : aucun documente

### `QUEST_SESSION_MEMBER_START_RESPONSE`
- Arguments : guid: WOWGUID; response: bool

### `QUEST_SESSION_NOTIFICATION`
- Arguments : result: QuestSessionResult; guid: WOWGUID

## Types

### `QuestSessionPlayerDetails` (Structure)
- Champs : name: string; guid: WOWGUID

