---
title: Ref API - C_AssistedCombat
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AssistedCombat` (namespace `C_AssistedCombat`) : 4 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AssistedCombat.GetActionSpell() -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (RestrictedAddOnEnvironment, ActionBar)
- Retours : spellID: number?

### `C_AssistedCombat.GetNextCastSpell(checkForVisibleButton) -> spellID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ActionBar)
- Arguments : checkForVisibleButton: bool = False
- Retours : spellID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AssistedCombat.GetRotationSpells() -> spellIDs`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ActionBar, PlayerSpells)
- Retours : spellIDs: table<number>

### `C_AssistedCombat.IsAvailable() -> isAvailable, failureReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Settings_Shared, SettingsDefinitions_Frame)
- Retours : isAvailable: bool; failureReason: string

## Evenements

### `ASSISTED_COMBAT_ACTION_SPELL_CAST`
- Arguments : aucun documente

