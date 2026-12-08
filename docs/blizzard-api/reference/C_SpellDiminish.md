---
title: Ref API - C_SpellDiminish
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SpellDiminishUI` (namespace `C_SpellDiminish`) : 4 fonctions, 1 evenements, 2 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SpellDiminish.GetAllSpellDiminishCategories(ruleset) -> categories`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SpellDiminishUI)
- Arguments : ruleset: SpellDiminishRuleset?
- Retours : categories: table<SpellDiminishCategoryInfo>
- Restrictions : RequiresSpellDiminishUI, SecretArguments=AllowedWhenUntainted

### `C_SpellDiminish.GetSpellDiminishCategoryInfo(category) -> categoryInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SpellDiminishUI)
- Arguments : category: SpellDiminishCategory
- Retours : categoryInfo: SpellDiminishCategoryInfo?
- Restrictions : RequiresSpellDiminishUI, SecretArguments=AllowedWhenUntainted

### `C_SpellDiminish.IsSystemSupported() -> isSystemSupported`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : isSystemSupported: bool

### `C_SpellDiminish.ShouldTrackSpellDiminishCategory(category, ruleset) -> isTracked`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SpellDiminishUI)
- Arguments : category: SpellDiminishCategory; ruleset: SpellDiminishRuleset
- Retours : isTracked: bool
- Restrictions : RequiresSpellDiminishUI, SecretArguments=AllowedWhenUntainted, SecretReturns

## Evenements

### `UNIT_SPELL_DIMINISH_CATEGORY_STATE_UPDATED`
- Arguments : unitTarget: UnitTokenVariant; trackerInfo: SpellDiminishTrackerInfo
- Restrictions : SecretPayloads

## Types

### `SpellDiminishCategoryInfo` (Structure)
- Champs : category: SpellDiminishCategory; name: cstring; icon: fileID?

### `SpellDiminishTrackerInfo` (Structure)
- Champs : category: SpellDiminishCategory; startTime: number; duration: number; showCountdown: bool; isImmune: bool

