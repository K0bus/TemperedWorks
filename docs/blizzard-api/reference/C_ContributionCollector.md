---
title: Ref API - C_ContributionCollector
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ContributionCollector` (namespace `C_ContributionCollector`) : 18 fonctions, 4 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ContributionCollector.Close()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)

### `C_ContributionCollector.Contribute(contributionID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetActive() -> contributionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Retours : contributionID: number

### `C_ContributionCollector.GetAtlases(contributionID) -> atlasName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Retours : atlasName: table<textureAtlas>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetBuffs(contributionID) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Retours : spellID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetContributionAppearance(contributionID, contributionState) -> appearance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Contribution, SharedMapDataProviders)
- Arguments : contributionID: number; contributionState: ContributionState
- Retours : appearance: ContributionAppearance?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetContributionCollectorsForMap(uiMapID) -> contributionCollectors`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : contributionCollectors: table<ContributionMapInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetContributionResult(contributionID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Retours : result: ContributionResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetDescription(contributionID) -> description`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Retours : description: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetManagedContributionsForCreatureID(creatureID) -> contributionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : creatureID: number
- Retours : contributionID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetName(contributionID) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedMapDataProviders, Contribution)
- Arguments : contributionID: number
- Retours : name: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetOrderIndex(contributionID) -> orderIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Contribution)
- Arguments : contributionID: number
- Retours : orderIndex: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetRequiredContributionCurrency(contributionID) -> currencyID, currencyAmount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Contribution)
- Arguments : contributionID: number
- Retours : currencyID: number; currencyAmount: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetRequiredContributionItem(contributionID) -> itemID, itemCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Contribution)
- Arguments : contributionID: number
- Retours : itemID: number; itemCount: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetRewardQuestID(contributionID) -> questID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Contribution)
- Arguments : contributionID: number
- Retours : questID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.GetState(contributionID) -> contributionState, contributionPercentageComplete, timeOfNextStateChange, startTime`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Contribution, SharedMapDataProviders)
- Arguments : contributionID: number
- Retours : contributionState: ContributionState; contributionPercentageComplete: number; timeOfNextStateChange: time_t?; startTime: time_t
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.HasPendingContribution(contributionID) -> hasPending`
- Statut : **verifie en jeu : present**
- Arguments : contributionID: number
- Retours : hasPending: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ContributionCollector.IsAwaitingRewardQuestData(contributionID) -> awaitingData`
- Statut : **verifie en jeu : present**
- Arguments : contributionID: number
- Retours : awaitingData: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CONTRIBUTION_CHANGED`
- Arguments : state: ContributionState; result: ContributionResult; name: string; contributionID: number

### `CONTRIBUTION_COLLECTOR_PENDING`
- Arguments : contributionID: number; isPending: bool; result: number

### `CONTRIBUTION_COLLECTOR_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `CONTRIBUTION_COLLECTOR_UPDATE_SINGLE`
- Arguments : contributionID: number

## Types

### `ContributionResult` (Enumeration)
- Valeurs : Success=0, MustBeNearNpc=1, IncorrectState=2, InvalidID=3, QuestDataMissing=4, FailedConditionCheck=5, UnableToCompleteTurnIn=6, InternalError=7

### `ContributionAppearance` (Structure)
- Champs : stateName: cstring; stateColor: colorRGB; tooltipLine: cstring; tooltipUseTimeRemaining: bool; statusBarAtlas: textureAtlas; borderAtlas: textureAtlas; bannerAtlas: textureAtlas

### `ContributionMapInfo` (Structure)
- Champs : areaPoiID: number; position: vector2; name: cstring; atlasName: string; collectorCreatureID: number

