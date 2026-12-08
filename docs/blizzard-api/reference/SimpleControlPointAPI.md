---
title: Ref API - SimpleControlPointAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleControlPointAPI` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetOffset() -> offsetX, offsetY`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : offsetX: uiUnit; offsetY: uiUnit

### `GetOrder() -> order`
- Statut : **verifie en jeu : present**
- Retours : order: number

### `SetOffset(offsetX, offsetY)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : offsetX: uiUnit; offsetY: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetOrder(order)`
- Statut : **verifie en jeu : present**
- Arguments : order: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetParent(parent, order)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Menu)
- Arguments : parent: SimplePathAnim; order: number?
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

