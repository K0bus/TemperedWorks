---
title: Ref API - LuaCurveObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaCurveObjectAPI` (fonctions globales) : 10 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddPoint(pointX, pointY)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Adds a single point to the curve.
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, LegacySystem)
- Arguments : pointX: number; pointY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClearPoints()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Removes all points from the curve. Evaluating an empty curve always yields a zero value.

### `Copy() -> curve`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a new copy of this curve.
- Retours : curve: LuaCurveObject
- Restrictions : ReturnsNeverSecret

### `Evaluate(x) -> y`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a calculated 'y' value from the configured curve points.
- Arguments : x: number
- Retours : y: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetPoint(index) -> point`
- Statut : **verifie en jeu : present**
- Role : Returns the vector for an individual point index on the curve.
- Arguments : index: luaIndex
- Retours : point: vector2?
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetPointCount() -> count`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the total number of points on the curve.
- Retours : count: size

### `GetPoints() -> point`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the vectors for all points on the curve.
- Retours : point: table<vector2>

### `RemovePoint(index)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Removes a single point from the curve. Raises an error if the supplied point index is out of range.
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, LegacySystem)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPoints(point)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Replaces all points on the curve.
- Arguments : point: table<vector2>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetToDefaults()`
- Statut : **verifie en jeu : present**
- Role : Resets all state on the curve, and clears the secret values flag.
- Usage dans l'UI Blizzard : 7 appels (Menu)

