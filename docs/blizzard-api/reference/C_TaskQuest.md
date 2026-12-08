---
title: Ref API - C_TaskQuest
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `QuestTaskInfo` (namespace `C_TaskQuest`) : 12 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TaskQuest.DoesMapShowTaskQuestObjectives(uiMapID) -> showsTaskQuestObjectives`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : showsTaskQuestObjectives: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestInfoByQuestID(questID) -> questTitle, factionID, capped, displayAsObjective`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (SharedMapDataProviders, ObjectiveTracker, FrameXML)
- Arguments : questID: number
- Retours : questTitle: cstring; factionID: number?; capped: bool?; displayAsObjective: bool?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestLocation(questID, uiMapID) -> locationX, locationY`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : questID: number; uiMapID: number
- Retours : locationX: number; locationY: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestProgressBarInfo(questID) -> progress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CovenantCallings, GameTooltip)
- Arguments : questID: number
- Retours : progress: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestTimeLeftMinutes(questID) -> minutesLeft`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : questID: number
- Retours : minutesLeft: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestTimeLeftSeconds(questID) -> secondsLeft`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game, FrameXMLUtil, CovenantCallings)
- Arguments : questID: number
- Retours : secondsLeft: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestUIWidgetSetByType(questID, type) -> widgetSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedMapDataProviders, AdventureMap, GameTooltip)
- Arguments : questID: number; type: MapIconUIWidgetSetType
- Retours : widgetSet: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestZoneID(questID) -> uiMapID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, CovenantCallings)
- Arguments : questID: number
- Retours : uiMapID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetQuestsOnMap(uiMapID) -> taskPOIs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : taskPOIs: table<QuestPOIMapInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.GetThreatQuests() -> quests`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Retours : quests: table<number>

### `C_TaskQuest.IsActive(questID) -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : questID: number
- Retours : active: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TaskQuest.RequestPreloadRewardData(questID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedMapDataProviders, UIPanels_Game)
- Arguments : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

