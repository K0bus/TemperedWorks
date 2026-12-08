---
title: Ref API - SimpleTextureAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleTextureAPI` (fonctions globales) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddMaskTexture(mask)`
- Statut : **verifie en jeu : present**
- Arguments : mask: SimpleMaskTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetMaskTexture(index) -> mask`
- Statut : **verifie en jeu : present**
- Arguments : index: luaIndex
- Retours : mask: SimpleMaskTexture
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect

### `GetNumMaskTextures() -> count`
- Statut : **verifie en jeu : present**
- Retours : count: size
- Restrictions : SecretReturnsForAspect

### `RemoveMaskTexture(mask)`
- Statut : **verifie en jeu : present**
- Arguments : mask: SimpleMaskTexture
- Restrictions : SecretArguments=AllowedWhenUntainted

