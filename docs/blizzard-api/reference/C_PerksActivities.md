---
title: Ref API - C_PerksActivities
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PerksActivities` (namespace `C_PerksActivities`) : 10 fonctions, 4 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PerksActivities.AddTrackedPerksActivity(perksActivityID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Arguments : perksActivityID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksActivities.ClearPerksActivitiesPendingCompletion()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)

### `C_PerksActivities.GetAllPerksActivityTags() -> tags`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Retours : tags: PerksActivityTags

### `C_PerksActivities.GetPerksActivitiesInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (EncounterJournal, PerksProgram)
- Retours : info: PerksActivitiesInfo

### `C_PerksActivities.GetPerksActivitiesPendingCompletion() -> pending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterJournal)
- Retours : pending: PerksActivitiesPending

### `C_PerksActivities.GetPerksActivityChatLink(perksActivityID) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, EncounterJournal)
- Arguments : perksActivityID: number
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksActivities.GetPerksActivityInfo(perksActivityID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, FrameXML)
- Arguments : perksActivityID: number
- Retours : info: PerksActivityInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PerksActivities.GetPerksUIThemePrefix() -> kitPrefix`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PerksProgram, EncounterJournal)
- Retours : kitPrefix: string

### `C_PerksActivities.GetTrackedPerksActivities() -> trackedPerksActivities`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, EncounterJournal)
- Retours : trackedPerksActivities: PerksActivitiesTracked

### `C_PerksActivities.RemoveTrackedPerksActivity(perksActivityID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, EncounterJournal)
- Arguments : perksActivityID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `PERKS_ACTIVITIES_TRACKED_LIST_CHANGED`
- Arguments : perksActivityID: number; added: bool

### `PERKS_ACTIVITIES_TRACKED_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PERKS_ACTIVITIES_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `PERKS_ACTIVITY_COMPLETED`
- Arguments : perksActivityID: number

## Types

### `PerksActivitiesInfo` (Structure)
- Champs : activePerksMonth: number; displayMonthName: cstring; secondsRemaining: time_t; activities: table<PerksActivityInfo>; thresholds: table<PerksActivityThresholdInfo>

### `PerksActivitiesPending` (Structure)
- Champs : pendingIDs: table<number>

### `PerksActivitiesTracked` (Structure)
- Champs : trackedIDs: table<number>

### `PerksActivityCondition` (Structure)
- Champs : isMet: bool; text: cstring; uiPriority: number

### `PerksActivityInfo` (Structure)
- Champs : ID: number; activityName: cstring; description: string; thresholdContributionAmount: number; completed: bool; inProgress: bool; tracked: bool; supersedes: number; uiPriority: number; areAllConditionsMet: bool; conditions: table<PerksActivityCondition>; eventName: cstring?; eventStartTime: time_t?; eventEndTime: time_t?; requirementsList: table<CriteriaRequirement>; criteriaList: table<CriteriaRequiredValue>; tagNames: table<string>

### `PerksActivityTags` (Structure)
- Champs : tagName: table<string>

### `PerksActivityThresholdInfo` (Structure)
- Champs : thresholdOrderIndex: number; currencyAwardAmount: number; requiredContributionAmount: number; pendingReward: bool; itemReward: number?

