---
title: Ref API - SimpleScrollFrameAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleScrollFrameAPI` (fonctions globales) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetHorizontalScroll() -> offset`
- Statut : **verifie en jeu : present**
- Retours : offset: uiUnit
- Restrictions : SecretReturnsForAspect

### `GetHorizontalScrollRange() -> range`
- Statut : **verifie en jeu : present**
- Retours : range: uiUnit
- Restrictions : SecretReturnsForAspect

### `GetScrollChild() -> scrollChild`
- Statut : **verifie en jeu : present**
- Retours : scrollChild: SimpleFrame

### `GetVerticalScroll() -> offset`
- Statut : **verifie en jeu : present**
- Retours : offset: uiUnit
- Restrictions : SecretReturnsForAspect

### `GetVerticalScrollRange() -> range`
- Statut : **verifie en jeu : present**
- Retours : range: uiUnit
- Restrictions : SecretReturnsForAspect

### `SetHorizontalScroll(offset)`
- Statut : **verifie en jeu : present**
- Arguments : offset: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetScrollChild(scrollChild)`
- Statut : **verifie en jeu : present**
- Arguments : scrollChild: SimpleFrame
- Restrictions : CheckAllowChangeParent, IsProtectedFunction, SecretArguments=AllowedWhenUntainted

### `SetVerticalScroll(offset)`
- Statut : **verifie en jeu : present**
- Arguments : offset: uiUnit
- Restrictions : IsProtectedFunction, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `UpdateScrollChildRect()`
- Statut : **verifie en jeu : present**

