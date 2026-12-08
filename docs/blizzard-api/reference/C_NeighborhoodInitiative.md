---
title: Ref API - C_NeighborhoodInitiative
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `NeighborhoodInitiative` (namespace `C_NeighborhoodInitiative`) : 20 fonctions, 6 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_NeighborhoodInitiative.AddTrackedInitiativeTask(initiativeTaskID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard)
- Arguments : initiativeTaskID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.GetActiveNeighborhood() -> neighborhoodGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : neighborhoodGUID: WOWGUID

### `C_NeighborhoodInitiative.GetAvailableHouseXP() -> availabeXP`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingDashboard)
- Retours : availabeXP: number

### `C_NeighborhoodInitiative.GetInitiativeActivityLogInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : info: InitiativeActivityLogInfo?

### `C_NeighborhoodInitiative.GetInitiativeTaskChatLink(initiativeTaskID) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker, HousingDashboard)
- Arguments : initiativeTaskID: number
- Retours : link: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.GetInitiativeTaskInfo(initiativeTaskID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Arguments : initiativeTaskID: number
- Retours : info: InitiativeTaskInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.GetInitiativeTaskRewardScaling(taskID, numItems) -> scaledAmount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil)
- Arguments : taskID: number; numItems: number
- Retours : scaledAmount: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : info: NeighborhoodInitiativeInfo?

### `C_NeighborhoodInitiative.GetRequiredLevel() -> reqLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : reqLevel: number

### `C_NeighborhoodInitiative.GetTrackedInitiativeTasks() -> trackedInitiativeTasks`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker, HousingDashboard)
- Retours : trackedInitiativeTasks: InitiativeTasksTracked

### `C_NeighborhoodInitiative.IsInitiativeEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : enabled: bool

### `C_NeighborhoodInitiative.IsPlayerInNeighborhoodGroup() -> inValidGroup`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : inValidGroup: bool

### `C_NeighborhoodInitiative.IsViewingActiveNeighborhood() -> isViewingActiveNeighborhood`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : isViewingActiveNeighborhood: bool

### `C_NeighborhoodInitiative.PlayerHasInitiativeAccess() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : success: bool

### `C_NeighborhoodInitiative.PlayerMeetsRequiredLevel() -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Retours : success: bool

### `C_NeighborhoodInitiative.RemoveTrackedInitiativeTask(initiativeTaskID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingDashboard, ObjectiveTracker)
- Arguments : initiativeTaskID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.RequestInitiativeActivityLog()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)

### `C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HousingDashboard, ObjectiveTracker)

### `C_NeighborhoodInitiative.SetActiveNeighborhood(neighborhoodGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Arguments : neighborhoodGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_NeighborhoodInitiative.SetViewingNeighborhood(neighborhoodGUID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingDashboard)
- Arguments : neighborhoodGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `INITIATIVE_ACTIVITY_LOG_UPDATED`
- Arguments : aucun documente

### `INITIATIVE_COMPLETED`
- Arguments : initiativeTitle: string

### `INITIATIVE_TASK_COMPLETED`
- Arguments : taskName: string

### `INITIATIVE_TASKS_TRACKED_LIST_CHANGED`
- Arguments : initiativeTaskID: number; added: bool

### `INITIATIVE_TASKS_TRACKED_UPDATED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `NEIGHBORHOOD_INITIATIVE_UPDATED`
- Arguments : aucun documente

## Types

### `InitiativeActivityLogEntry` (Structure)
- Champs : taskID: number; playerName: string; taskName: cstring; completionTime: time_t; amount: number

### `InitiativeActivityLogInfo` (Structure)
- Champs : isLoaded: bool; neighborhoodGUID: WOWGUID; nextUpdateTime: time_t; taskActivity: table<InitiativeActivityLogEntry>

### `InitiativeMilestoneInfo` (Structure)
- Champs : milestoneOrderIndex: number; requiredContributionAmount: number; rewards: table<InitiativeMilestoneRewardInfo>

### `InitiativeMilestoneRewardInfo` (Structure)
- Champs : title: string; description: string; decorID: number; decorQuantity: number; favor: number; money: WOWMONEY; rewardQuestID: number

### `InitiativeTaskInfo` (Structure)
- Champs : ID: number; taskName: cstring; description: string; progressContributionAmount: number; tracked: bool; supersedes: number; timesCompleted: number; completed: bool; inProgress: bool; taskType: NeighborhoodInitiativeTaskType; sortOrder: number; rewardQuestID: number; requirementsList: table<CriteriaRequirement>; criteriaList: table<CriteriaRequiredValue>

### `InitiativeTasksTracked` (Structure)
- Champs : trackedIDs: table<number>

### `NeighborhoodInitiativeInfo` (Structure)
- Champs : isLoaded: bool; neighborhoodGUID: WOWGUID; initiativeID: number; currentCycleID: number; progressRequired: number; currentProgress: number; playerTotalContribution: number; duration: time_t; tasks: table<InitiativeTaskInfo>; milestones: table<InitiativeMilestoneInfo>; title: string; description: string

