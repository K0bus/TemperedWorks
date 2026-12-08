---
title: Ref API - C_ScenarioInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ScenarioInfo` (namespace `C_ScenarioInfo`) : 10 fonctions, 9 evenements, 7 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ScenarioInfo.GetCriteriaInfo(criteriaIndex) -> scenarioCriteriaInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ObjectiveTracker)
- Arguments : criteriaIndex: number
- Retours : scenarioCriteriaInfo: ScenarioCriteriaInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ScenarioInfo.GetCriteriaInfoByStep(stepID, criteriaIndex) -> scenarioCriteriaInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectiveTracker)
- Arguments : stepID: number; criteriaIndex: number
- Retours : scenarioCriteriaInfo: ScenarioCriteriaInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ScenarioInfo.GetDisplayInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ObjectiveTracker, UIWidgets, TieredEntranceTraits)
- Retours : info: ScenarioDisplayInfo
- Restrictions : MayReturnNothing

### `C_ScenarioInfo.GetJailersTowerTypeString(runType) -> typeString`
- Statut : **verifie en jeu : present**
- Arguments : runType: JailersTowerType
- Retours : typeString: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ScenarioInfo.GetScenarioIconInfo(uiMapID) -> scenarioInfos`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : scenarioInfos: table<ScenarioIconInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ScenarioInfo.GetScenarioInfo() -> scenarioInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PTRFeedback)
- Retours : scenarioInfo: ScenarioInformation
- Restrictions : MayReturnNothing

### `C_ScenarioInfo.GetScenarioStepInfo(scenarioStepID) -> scenarioStepInfo`
- Statut : **verifie en jeu : present**
- Arguments : scenarioStepID: number?
- Retours : scenarioStepInfo: ScenarioStepInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_ScenarioInfo.GetTieredEntranceActiveSpells() -> spellIDs`
- Statut : **verifie en jeu : present**
- Role : Returns list of active challenge spells if inside a tiered entrance scenario
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : spellIDs: table<number>?

### `C_ScenarioInfo.GetUnitCriteriaProgressValues(unit) -> actualValue, percentValue, percentValueString`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : actualValue: number; percentValue: number; percentValueString: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenUnitIdentityRestricted

### `C_ScenarioInfo.IsTieredEntranceScenario() -> isTieredEntrance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ObjectiveTracker)
- Retours : isTieredEntrance: bool

## Evenements

### `JAILERS_TOWER_LEVEL_UPDATE`
- Arguments : level: number; type: JailersTowerType

### `SCENARIO_BONUS_OBJECTIVE_COMPLETE`
- Arguments : bonusObjectiveID: number

### `SCENARIO_BONUS_VISIBILITY_UPDATE`
- Arguments : aucun documente

### `SCENARIO_COMPLETED`
- Arguments : questID: number?; xp: number?; money: number?

### `SCENARIO_CRITERIA_SHOW_STATE_UPDATE`
- Arguments : show: bool

### `SCENARIO_CRITERIA_UPDATE`
- Arguments : criteriaID: number

### `SCENARIO_POI_UPDATE`
- Arguments : aucun documente

### `SCENARIO_SPELL_UPDATE`
- Arguments : aucun documente

### `SCENARIO_UPDATE`
- Arguments : newStep: bool?

## Types

### `JailersTowerType` (Enumeration)
- Valeurs : TwistingCorridors=0, SkoldusHalls=1, FractureChambers=2, Soulforges=3, Coldheart=4, Mortregar=5, UpperReaches=6, ArkobanHall=7, TormentChamberJaina=8, TormentChamberThrall=9, TormentChamberAnduin=10, AdamantVaults=11, ForgottenCatacombs=12, Ossuary=13, BossRush=14

### `ScenarioCriteriaInfo` (Structure)
- Champs : description: string; criteriaType: number = 0; completed: bool = False; quantity: number = 0; totalQuantity: number = 0; flags: number = 0; assetID: number = 0; criteriaID: number; duration: number = 0; elapsed: number = 0; failed: bool = False; isWeightedProgress: bool = False; isFormatted: bool = False; quantityString: string

### `ScenarioDisplayInfo` (Structure)
- Champs : themeColor: colorRGB?; startSoundKitID: number?

### `ScenarioIconInfo` (Structure)
- Champs : x: number; y: number; atlas: textureAtlas; description: cstring

### `ScenarioInformation` (Structure)
- Champs : name: string; currentStage: number; numStages: number; flags: number; isComplete: bool; xp: number; money: number; type: number; area: string; uiTextureKit: textureKit; scenarioID: number

### `ScenarioStepInfo` (Structure)
- Champs : title: string; description: string; numCriteria: number; stepFailed: bool; isBonusStep: bool; isForCurrentStepOnly: bool; shouldShowBonusObjective: bool; spells: table<ScenarioStepSpellInfo>; weightedProgress: number?; rewardQuestID: number; widgetSetID: number?; stepID: number

### `ScenarioStepSpellInfo` (Structure)
- Champs : spellID: number; name: string; icon: number

