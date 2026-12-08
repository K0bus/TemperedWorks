---
title: Ref API - SimpleMapSceneAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleMapSceneAPI` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetMaxCharacterSlotCount() -> maxCharacterSlotCount`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : maxCharacterSlotCount: number

### `GetModelDrawLayer() -> layer, sublayer`
- Statut : **verifie en jeu : present**
- Retours : layer: DrawLayer; sublayer: number

### `GetViewInsets() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit

### `SetModelDrawLayer(layer)`
- Statut : **verifie en jeu : present**
- Arguments : layer: DrawLayer
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetViewInsets(left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Arguments : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

