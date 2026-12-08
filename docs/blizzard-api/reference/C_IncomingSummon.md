---
title: Ref API - C_IncomingSummon
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `IncomingSummon` (namespace `C_IncomingSummon`) : 2 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_IncomingSummon.HasIncomingSummon(unit) -> summon`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : summon: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_IncomingSummon.IncomingSummonStatus(unit) -> status`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitFrame)
- Arguments : unit: UnitToken
- Retours : status: SummonStatus
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `SummonStatus` (Enumeration)
- Valeurs : None=0, Pending=1, Accepted=2, Declined=3

