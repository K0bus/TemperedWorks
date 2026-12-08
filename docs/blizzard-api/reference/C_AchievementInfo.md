---
title: Ref API - C_AchievementInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AchievementInfo` (namespace `C_AchievementInfo`) : 6 fonctions, 11 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AchievementInfo.AreGuildAchievementsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (FrameXML, Communities)
- Retours : enabled: bool

### `C_AchievementInfo.GetRewardItemID(achievementID) -> rewardItemID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PVPUI)
- Arguments : achievementID: number
- Retours : rewardItemID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AchievementInfo.GetSupercedingAchievements(achievementID) -> supercedingAchievements`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PVPUI)
- Arguments : achievementID: number
- Retours : supercedingAchievements: table<number>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AchievementInfo.IsGuildAchievement(achievementId) -> isGuild`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AchievementUI)
- Arguments : achievementId: number
- Retours : isGuild: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AchievementInfo.IsValidAchievement(achievementId) -> isValidAchievement`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (LegacySystem, AchievementUI)
- Arguments : achievementId: number
- Retours : isValidAchievement: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AchievementInfo.SetPortraitTexture(textureObject)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (AchievementUI)
- Arguments : textureObject: SimpleTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACHIEVEMENT_EARNED`
- Arguments : achievementID: number; alreadyEarned: bool?

### `ACHIEVEMENT_PLAYER_NAME`
- Arguments : achievementID: number

### `ACHIEVEMENT_SEARCH_UPDATED`
- Arguments : aucun documente

### `CRITERIA_COMPLETE`
- Arguments : criteriaID: number

### `CRITERIA_EARNED`
- Arguments : achievementID: number; description: cstring; achievementAlreadyEarnedOnAccount: bool

### `CRITERIA_UPDATE`
- Arguments : aucun documente

### `INSPECT_ACHIEVEMENT_READY`
- Arguments : guid: WOWGUID

### `RECEIVED_ACHIEVEMENT_LIST`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `RECEIVED_ACHIEVEMENT_MEMBER_LIST`
- Arguments : achievementID: number

### `TRACKED_ACHIEVEMENT_LIST_CHANGED`
- Arguments : achievementID: number?; added: bool?

### `TRACKED_ACHIEVEMENT_UPDATE`
- Arguments : achievementID: number; criteriaID: number?; elapsed: time_t?; duration: number?

