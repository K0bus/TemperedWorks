---
title: Ref API - SimpleRegionAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleRegionAPI` (fonctions globales) : 16 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAlpha() -> alpha`
- Statut : **verifie en jeu : present**
- Retours : alpha: SingleColorValue
- Restrictions : SecretReturnsForAspect

### `GetDrawLayer() -> layer, sublayer`
- Statut : **verifie en jeu : present**
- Retours : layer: DrawLayer; sublayer: number

### `GetEffectiveScale() -> effectiveScale`
- Statut : **verifie en jeu : present**
- Retours : effectiveScale: number
- Restrictions : SecretReturnsForAspect

### `GetScale() -> scale`
- Statut : **verifie en jeu : present**
- Retours : scale: number
- Restrictions : SecretReturnsForAspect

### `GetVertexColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : MayReturnNothing, SecretReturnsForAspect

### `IsIgnoringParentAlpha() -> isIgnoring`
- Statut : **verifie en jeu : present**
- Retours : isIgnoring: bool

### `IsIgnoringParentScale() -> isIgnoring`
- Statut : **verifie en jeu : present**
- Retours : isIgnoring: bool

### `IsObjectLoaded() -> isLoaded`
- Statut : **verifie en jeu : present**
- Retours : isLoaded: bool

### `SetAlpha(alpha)`
- Statut : **verifie en jeu : present**
- Arguments : alpha: SingleColorValue
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetAlphaFromBoolean(value, alphaIfTrue, alphaIfFalse)`
- Statut : **verifie en jeu : present**
- Arguments : value: bool; alphaIfTrue: SingleColorValue = 255; alphaIfFalse: SingleColorValue = 0
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetDrawLayer(layer, sublevel)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer; sublevel: number = 0
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIgnoreParentAlpha(ignore)`
- Statut : **verifie en jeu : present**
- Arguments : ignore: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIgnoreParentScale(ignore)`
- Statut : **verifie en jeu : present**
- Arguments : ignore: bool
- Restrictions : IsProtectedFunction, SecretArguments=NotAllowed

### `SetScale(scale)`
- Statut : **verifie en jeu : present**
- Arguments : scale: number
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetVertexColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetVertexColorFromBoolean(value, colorIfTrue, colorIfFalse)`
- Statut : **verifie en jeu : present**
- Arguments : value: bool; colorIfTrue: colorRGBA; colorIfFalse: colorRGBA
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

