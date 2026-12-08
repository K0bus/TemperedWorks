---
title: Ref API - C_PlayerMentorship
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PlayerMentorship` (namespace `C_PlayerMentorship`) : 5 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_PlayerMentorship.GetMentorLevelRequirement() -> level`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NewPlayerExperienceGuide)
- Retours : level: number?

### `C_PlayerMentorship.GetMentorRequirements() -> achievementIDs, optionalAchievementIDs, optionalCompleteAtLeastCount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NewPlayerExperienceGuide)
- Retours : achievementIDs: table<number>; optionalAchievementIDs: table<number>; optionalCompleteAtLeastCount: number

### `C_PlayerMentorship.GetMentorshipStatus(playerLocation) -> status`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (ChatFrameBase, NewPlayerExperienceGuide)
- Arguments : playerLocation: PlayerLocation
- Retours : status: PlayerMentorshipStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_PlayerMentorship.IsActivePlayerConsideredNewcomer() -> isConsideredNewcomer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrameBase)
- Retours : isConsideredNewcomer: bool

### `C_PlayerMentorship.IsMentorRestricted() -> isRestricted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NewPlayerExperienceGuide)
- Retours : isRestricted: bool

## Evenements

### `MENTORSHIP_STATUS_CHANGED`
- Arguments : aucun documente

### `NEWCOMER_GRADUATION`
- Arguments : aucun documente

