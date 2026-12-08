---
title: Ref API - SimpleAnimPathAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleAnimPathAPI` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CreateControlPoint(name, templateName, order) -> point`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : name: cstring?; templateName: cstring?; order: number?
- Retours : point: SimpleControlPoint
- Restrictions : SecretArguments=NotAllowed

### `GetControlPoints() -> points`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : points: SimpleControlPoint

### `GetCurveType() -> curveType`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : curveType: CurveType

### `GetMaxControlPointOrder() -> maxOrder`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : maxOrder: number

### `SetCurveType(curveType)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : curveType: CurveType
- Restrictions : SecretArguments=AllowedWhenUntainted

