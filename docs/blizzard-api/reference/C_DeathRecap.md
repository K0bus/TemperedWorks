---
title: Ref API - C_DeathRecap
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DeathRecap` (namespace `C_DeathRecap`) : 4 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DeathRecap.GetRecapEvents(recapID) -> events`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PTRFeedback, DeathRecap)
- Arguments : recapID: number?
- Retours : events: table<DeathRecapEventInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathRecap.GetRecapLink(recapID) -> link`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatLogProcessor)
- Arguments : recapID: number?
- Retours : link: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathRecap.GetRecapMaxHealth(recapID) -> maxHealth`
- Statut : **verifie en jeu : present**
- Role : Returns the max health for the unit that died in the provided death recap.
- Usage dans l'UI Blizzard : 1 appels (DeathRecap)
- Arguments : recapID: number?
- Retours : maxHealth: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_DeathRecap.HasRecapEvents(recapID) -> hasEvents`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)
- Arguments : recapID: number?
- Retours : hasEvents: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `DeathRecapEventInfo` (Structure)

