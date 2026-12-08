---
title: Ref API - C_CombatAudioAlert
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CombatAudioAlert` (namespace `C_CombatAudioAlert`) : 16 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CombatAudioAlert.AddToKnownTargetingList(unit) -> added`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : added: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.GetCategoryVoice(category) -> voice`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatAudioAlerts)
- Arguments : category: CombatAudioAlertCategory
- Retours : voice: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.GetCategoryVolume(category) -> volume`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (SettingsDefinitions_Shared, CombatAudioAlerts)
- Arguments : category: CombatAudioAlertCategory
- Retours : volume: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.GetFormatSetting(unit, alertType) -> formatVal`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame)
- Arguments : unit: CombatAudioAlertUnit; alertType: CombatAudioAlertType
- Retours : formatVal: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.GetSpeakerSpeed() -> speed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared, CombatAudioAlerts)
- Retours : speed: number

### `C_CombatAudioAlert.GetSpecSetting(setting) -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame)
- Arguments : setting: CombatAudioAlertSpecSetting
- Retours : value: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.GetThrottle(throttleType) -> throttle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 17 appels (CombatAudioAlerts, SettingsDefinitions_Shared)
- Arguments : throttleType: CombatAudioAlertThrottle
- Retours : throttle: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.IsEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Retours : isEnabled: bool

### `C_CombatAudioAlert.RemoveFromKnownTargetingList(unit) -> removed`
- Statut : **verifie en jeu : present**
- Arguments : unit: UnitToken
- Retours : removed: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetCategoryVoice(category, newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatAudioAlerts)
- Arguments : category: CombatAudioAlertCategory; newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetCategoryVolume(category, newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 9 appels (SettingsDefinitions_Shared, CombatAudioAlerts)
- Arguments : category: CombatAudioAlertCategory; newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetFormatSetting(unit, alertType, newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (SettingsDefinitions_Shared, ChatFrame)
- Arguments : unit: CombatAudioAlertUnit; alertType: CombatAudioAlertType; newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetSpeakerSpeed(newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared, CombatAudioAlerts)
- Arguments : newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetSpecSetting(setting, newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 15 appels (SettingsDefinitions_Shared, ChatFrame)
- Arguments : setting: CombatAudioAlertSpecSetting; newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SetThrottle(throttleType, newVal) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (SettingsDefinitions_Shared, ChatFrame)
- Arguments : throttleType: CombatAudioAlertThrottle; newVal: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_CombatAudioAlert.SpeakText(text, category, allowOverlap) -> utteranceID`
- Statut : **verifie en jeu : present**
- Arguments : text: string; category: CombatAudioAlertCategory; allowOverlap: bool = True
- Retours : utteranceID: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

