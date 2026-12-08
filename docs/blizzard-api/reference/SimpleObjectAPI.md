---
title: Ref API - SimpleObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleObjectAPI` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearParentKey()`
- Statut : **verifie en jeu : present**

### `GetDebugName(preferParentKey) -> debugName`
- Statut : **verifie en jeu : present**
- Arguments : preferParentKey: bool = False
- Retours : debugName: string
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetParent() -> parent`
- Statut : **verifie en jeu : present**
- Retours : parent: CScriptObject
- Restrictions : SecretReturnsForAspect

### `GetParentKey() -> parentKey`
- Statut : **verifie en jeu : present**
- Retours : parentKey: cstring

### `SetParentKey(parentKey, clearOtherKeys)`
- Statut : **verifie en jeu : present**
- Arguments : parentKey: cstring; clearOtherKeys: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

