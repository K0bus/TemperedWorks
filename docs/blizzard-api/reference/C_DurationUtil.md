---
title: Ref API - C_DurationUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `DurationUtil` (namespace `C_DurationUtil`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_DurationUtil.CreateDuration() -> duration`
- Statut : **verifie en jeu : present**
- Role : Creates a zero duration container that can represent a time span.
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Retours : duration: LuaDurationObject

### `C_DurationUtil.CreateDurationTextBinding() -> binding`
- Statut : **verifie en jeu : present**
- Role : Creates a duration text binding, which automatically updates a font string with formatted text derived from a duration object.
- Usage dans l'UI Blizzard : 1 appels (AuraContainer)
- Retours : binding: DurationTextBinding

### `C_DurationUtil.CreateManualClock() -> clock`
- Statut : **verifie en jeu : present**
- Role : Creates a manually driven time source for use with duration objects.
- Retours : clock: LuaDurationManualClock

