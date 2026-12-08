---
title: Ref API - C_EncounterWarnings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncounterWarnings` (namespace `C_EncounterWarnings`) : 10 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EncounterWarnings.GetColorForSeverity(severity) -> color`
- Statut : **verifie en jeu : present**
- Arguments : severity: EncounterEventSeverity
- Retours : color: colorRGBA
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterWarnings.GetEditModeWarningInfo(severity) -> warningInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterWarnings)
- Arguments : severity: EncounterEventSeverity
- Retours : warningInfo: EncounterWarningInfo
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterWarnings.GetPlayCustomSoundsWhenHidden() -> play`
- Statut : **verifie en jeu : present**
- Role : Returns true if custom sound alerts are allowed to play for hidden warning messages.
- Retours : play: bool

### `C_EncounterWarnings.GetSoundKitForSeverity(severity) -> soundKitID`
- Statut : **verifie en jeu : present**
- Arguments : severity: EncounterEventSeverity
- Retours : soundKitID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterWarnings.GetWarningsShown() -> shown`
- Statut : **verifie en jeu : present**
- Role : Returns true if text messages for encounter events are allowed to be shown.
- Retours : shown: bool

### `C_EncounterWarnings.IsFeatureAvailable() -> isAvailable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Frame)
- Retours : isAvailable: bool

### `C_EncounterWarnings.IsFeatureEnabled() -> isAvailableAndEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : isAvailableAndEnabled: bool

### `C_EncounterWarnings.PlaySound(severity) -> soundHandle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterWarnings)
- Arguments : severity: EncounterEventSeverity
- Retours : soundHandle: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EncounterWarnings.SetPlayCustomSoundsWhenHidden(play)`
- Statut : **verifie en jeu : present**
- Role : Controls whether custom sound alerts for encounter events are allowed to play for warning messages that are hidden.
- Arguments : play: bool
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterWarnings.SetWarningsShown(shown)`
- Statut : **verifie en jeu : present**
- Role : Controls whether text messages for encounter events are allowed to be shown.
- Arguments : shown: bool
- Restrictions : SecretArguments=NotAllowed

## Evenements

### `ENCOUNTER_WARNING`
- Arguments : encounterWarningInfo: EncounterWarningInfo

## Types

### `EncounterWarningInfo` (Structure)
- Champs : text: cstring; casterGUID: WOWGUID; casterName: cstring; targetGUID: WOWGUID; targetName: cstring; iconFileID: number; tooltipSpellID: number; isDeadly: bool; color: colorRGBA; duration: Seconds; severity: EncounterEventSeverity; shouldPlaySound: bool; shouldShowChatMessage: bool; shouldShowWarning: bool

