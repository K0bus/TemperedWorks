---
title: Ref API - SimpleScriptRegionResizingAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleScriptRegionResizingAPI` (fonctions globales) : 13 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AdjustPointsOffset(x, y)`
- Statut : **verifie en jeu : present**
- Arguments : x: uiUnit; y: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `ClearAllPoints()`
- Statut : **verifie en jeu : present**
- Role : Clears all points and immediately invalidates the rect. (Prior to 11.2.0, this would only invalidate rect immediately for AnchoringRestricted regions.)
- Restrictions : IsProtectedFunction

### `ClearPoint(point)`
- Statut : **verifie en jeu : present**
- Arguments : point: FramePoint
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `ClearPointsOffset()`
- Statut : **verifie en jeu : present**
- Restrictions : IsProtectedFunction

### `GetNumPoints() -> numPoints`
- Statut : **verifie en jeu : present**
- Retours : numPoints: number

### `GetPoint(anchorIndex, resolveCollapsed) -> point, relativeTo, relativePoint, offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Arguments : anchorIndex: luaIndex = 0; resolveCollapsed: bool = False
- Retours : point: FramePoint; relativeTo: ScriptRegion; relativePoint: FramePoint; offsetX: uiUnit; offsetY: uiUnit
- Restrictions : ConstSecretAccessor, MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `GetPointByName(point, resolveCollapsed) -> point, relativeTo, relativePoint, offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Arguments : point: FramePoint; resolveCollapsed: bool = False
- Retours : point: FramePoint; relativeTo: ScriptRegion; relativePoint: FramePoint; offsetX: uiUnit; offsetY: uiUnit
- Restrictions : ConstSecretAccessor, MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `SetAllPoints(relativeTo, doResize)`
- Statut : **verifie en jeu : present**
- Arguments : relativeTo: ScriptRegion; doResize: bool = True
- Restrictions : CheckAllowInheritForbiddenLayoutAspects, IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetHeight(height)`
- Statut : **verifie en jeu : present**
- Arguments : height: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetPoint(point, relativeTo, relativePoint, offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Menu, LegacySystem)
- Arguments : point: FramePoint; relativeTo: ScriptRegion; relativePoint: FramePoint; offsetX: uiUnit; offsetY: uiUnit
- Restrictions : CheckAllowInheritForbiddenLayoutAspects, IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetPointsOffset(x, y)`
- Statut : **verifie en jeu : present**
- Arguments : x: uiUnit; y: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetSize(x, y)`
- Statut : **verifie en jeu : present**
- Arguments : x: uiUnit; y: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetWidth(width)`
- Statut : **verifie en jeu : present**
- Arguments : width: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted

