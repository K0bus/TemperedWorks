---
title: Ref API - C_LevelLink
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LevelLink` (namespace `C_LevelLink`) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LevelLink.IsActionLocked(actionID) -> isLocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : actionID: luaIndex
- Retours : isLocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_LevelLink.IsSpellLocked(spellID) -> isLocked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GamepadActionBars, PlayerSpells)
- Arguments : spellID: number
- Retours : isLocked: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

