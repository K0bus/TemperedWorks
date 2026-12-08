---
title: Ref API - LuaCurveObjectBaseAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaCurveObjectBaseAPI` (fonctions globales) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetType() -> curveType`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the configured type of the curve.
- Retours : curveType: LuaCurveType

### `HasSecretValues() -> hasSecretValues`
- Statut : **verifie en jeu : present**
- Role : Returns true if the curve has been configured with any secret values. Curves with secret values always produce secret results when evaluated.
- Retours : hasSecretValues: bool
- Restrictions : ReturnsNeverSecret

### `SetType(type)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Changes the evaluation type of the curve.
- Arguments : type: LuaCurveType
- Restrictions : SecretArguments=AllowedWhenUntainted

