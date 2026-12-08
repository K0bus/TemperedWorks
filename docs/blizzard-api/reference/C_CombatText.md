---
title: Ref API - C_CombatText
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CombatText` (namespace `C_CombatText`) : 3 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CombatText.GetActiveUnit() -> unitTarget`
- Statut : **verifie en jeu : present**
- Retours : unitTarget: string
- Restrictions : MayReturnNothing

### `C_CombatText.GetCurrentEventInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CombatText)
- Restrictions : SecretReturns

### `C_CombatText.SetActiveUnit(unitToken)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (CombatText)
- Arguments : unitToken: UnitToken
- Restrictions : RequiresDeclassifiedUnitIdentity, SecretArguments=AllowedWhenUntainted

## Evenements

### `COMBAT_TEXT_UPDATE`
- Arguments : combatTextType: cstring

