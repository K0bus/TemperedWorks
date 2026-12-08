---
title: Ref API - SimpleLineAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleLineAPI` (fonctions globales) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearAllPoints()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `GetEndPoint() -> relativePoint, relativeTo, offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : relativePoint: FramePoint; relativeTo: ScriptRegion; offsetX: uiUnit; offsetY: uiUnit

### `GetHitRectThickness() -> thickness`
- Statut : **verifie en jeu : present**
- Retours : thickness: uiUnit

### `GetStartPoint() -> relativePoint, relativeTo, offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : relativePoint: FramePoint; relativeTo: ScriptRegion; offsetX: uiUnit; offsetY: uiUnit

### `GetThickness() -> thickness`
- Statut : **verifie en jeu : present**
- Retours : thickness: uiUnit

### `SetEndPoint(relativePoint, relativeTo, offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : relativePoint: FramePoint; relativeTo: ScriptRegion; offsetX: uiUnit = 0; offsetY: uiUnit = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHitRectThickness(thickness)`
- Statut : **verifie en jeu : present**
- Arguments : thickness: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetStartPoint(relativePoint, relativeTo, offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : relativePoint: FramePoint; relativeTo: ScriptRegion; offsetX: uiUnit = 0; offsetY: uiUnit = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetThickness(thickness)`
- Statut : **verifie en jeu : present**
- Arguments : thickness: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

