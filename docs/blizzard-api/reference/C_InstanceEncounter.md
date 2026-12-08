---
title: Ref API - C_InstanceEncounter
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `InstanceEncounter` (namespace `C_InstanceEncounter`) : 4 fonctions, 6 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_InstanceEncounter.IsEncounterInProgress() -> isInProgress`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (UnitPopupShared, EncounterWarnings, EncounterTimeline)
- Retours : isInProgress: bool

### `C_InstanceEncounter.IsEncounterLimitingResurrections() -> isLimitingResurrections`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, DeprecatedInstanceEncounter)
- Retours : isLimitingResurrections: bool

### `C_InstanceEncounter.IsEncounterSuppressingRelease() -> isSuppressingRelease`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedInstanceEncounter, StaticPopup_Game)
- Retours : isSuppressingRelease: bool

### `C_InstanceEncounter.ShouldShowTimelineForEncounter() -> shouldShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : shouldShow: bool

## Evenements

### `ENCOUNTER_STATE_CHANGED`
- Role : Signaled when the in-progress state of an encounter changes.
- Arguments : isInProgress: bool
- Restrictions : CallbackEvent

### `INSTANCE_ENCOUNTER_ADD_TIMER`
- Arguments : timeRemaining: number

### `INSTANCE_ENCOUNTER_ENGAGE_UNIT`
- Arguments : aucun documente

### `INSTANCE_ENCOUNTER_OBJECTIVE_COMPLETE`
- Arguments : objectiveID: number

### `INSTANCE_ENCOUNTER_OBJECTIVE_START`
- Arguments : objectiveID: number; objectiveProgress: number

### `INSTANCE_ENCOUNTER_OBJECTIVE_UPDATE`
- Arguments : objectiveID: number; objectiveProgress: number

