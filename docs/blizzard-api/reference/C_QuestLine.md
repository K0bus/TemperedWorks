---
title: Ref API - C_QuestLine
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestLineUI` (namespace `C_QuestLine`) : 7 fonctions, 0 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_QuestLine.GetAvailableQuestLines(uiMapID) -> questLines`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : questLines: table<QuestLineInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.GetForceVisibleQuests(uiMapID) -> questIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : questIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.GetQuestLineInfo(questID, uiMapID, displayableOnly) -> questLineInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedMapDataProviders, FrameXMLUtil, UIPanels_Game)
- Arguments : questID: number; uiMapID: number?; displayableOnly: bool = False
- Retours : questLineInfo: QuestLineInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.GetQuestLineQuests(questLineID) -> questIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, ObjectAPI)
- Arguments : questLineID: number
- Retours : questIDs: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.IsComplete(questLineID) -> isComplete`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectAPI)
- Arguments : questLineID: number
- Retours : isComplete: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.QuestLineIgnoresAccountCompletedFiltering(uiMapID, questLineID) -> questLineIgnoresAccountCompletedFiltering`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number; questLineID: number
- Retours : questLineIgnoresAccountCompletedFiltering: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_QuestLine.RequestQuestLinesForMap(uiMapID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `QuestLineFloorLocation` (Enumeration)
- Valeurs : Above=0, Below=1, Same=2

### `QuestLineInfo` (Structure)
- Champs : questLineName: cstring; questName: cstring; questLineID: number; questID: number; x: number; y: number; isHidden: bool; isLegendary: bool; isLocalStory: bool; isDaily: bool; isCampaign: bool; isImportant: bool; isAccountCompleted: bool; isCombatAllyQuest: bool; isMeta: bool; inProgress: bool; isQuestStart: bool; floorLocation: QuestLineFloorLocation; startMapID: number

