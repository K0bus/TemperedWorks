---
title: Ref API - C_Sound
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Sound` (namespace `C_Sound`) : 6 fonctions, 2 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Sound.GetSoundScaledVolume(soundHandle) -> scaledVolume`
- Statut : **verifie en jeu : present**
- Arguments : soundHandle: number
- Retours : scaledVolume: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Sound.IsPlaying(soundHandle) -> isPlaying`
- Statut : **verifie en jeu : present**
- Arguments : soundHandle: number
- Retours : isPlaying: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Sound.PlayItemSound(soundType, itemLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ProfessionsTemplates, ProfessionsCustomerOrders)
- Arguments : soundType: ItemSoundType; itemLocation: ItemLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Sound.PlaySound(soundKitID, uiSoundSubType, forceNoDuplicates, runFinishCallback, overridePriority, volumeOverride) -> success, soundHandle`
- Statut : **verifie en jeu : present**
- Arguments : soundKitID: number; uiSoundSubType: UISoundSubType = g_defaultSI3UISoundSubTypeForLua; forceNoDuplicates: bool = False; runFinishCallback: bool = False; overridePriority: number?; volumeOverride: number?
- Retours : success: bool; soundHandle: SoundHandle
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Sound.PlaySoundWithOptions(params) -> success, soundHandle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CombatAudioAlerts, CooldownViewer)
- Arguments : params: PlaySoundParams
- Retours : success: bool; soundHandle: SoundHandle
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Sound.PlayVocalErrorSound(vocalErrorSoundID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIErrorsFrame)
- Arguments : vocalErrorSoundID: Vocalerrorsounds
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SOUND_DEVICE_UPDATE`
- Arguments : aucun documente

### `SOUNDKIT_FINISHED`
- Arguments : soundHandle: number

## Types

### `PlaySoundParams` (Structure)
- Champs : soundKitID: number; uiSoundSubType: UISoundSubType = g_defaultSI3UISoundSubTypeForLua; forceNoDuplicates: bool = False; runFinishCallback: bool = False; overridePriority: number?; volumeOverride: number?

### `PlaySoundResult` (Structure)
- Champs : success: bool; soundHandle: SoundHandle

