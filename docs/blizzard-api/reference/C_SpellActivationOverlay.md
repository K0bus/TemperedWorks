---
title: Ref API - C_SpellActivationOverlay
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SpellActivationOverlay` (namespace `C_SpellActivationOverlay`) : 1 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SpellActivationOverlay.IsSpellOverlayed(spellID) -> isSpellOverlayed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CooldownViewer, ActionBar)
- Arguments : spellID: number
- Retours : isSpellOverlayed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SPELL_ACTIVATION_OVERLAY_GLOW_HIDE`
- Arguments : spellID: number

### `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW`
- Arguments : spellID: number

### `SPELL_ACTIVATION_OVERLAY_HIDE`
- Arguments : spellID: number?

### `SPELL_ACTIVATION_OVERLAY_SHOW`
- Arguments : spellID: number; overlayFileDataID: number; locationType: ScreenLocationType; scale: number; r: number; g: number; b: number

