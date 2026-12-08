---
title: Ref API - SimpleCheckboxAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleCheckboxAPI` (fonctions globales) : 6 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetChecked() -> checked`
- Statut : **verifie en jeu : present**
- Retours : checked: bool

### `GetCheckedTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `GetDisabledCheckedTexture() -> texture`
- Statut : **verifie en jeu : present**
- Retours : texture: SimpleTexture

### `SetChecked(checked)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 30 appels (Communities, CompactRaidFrames, Collections)
- Arguments : checked: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCheckedTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

### `SetDisabledCheckedTexture(asset)`
- Statut : **verifie en jeu : present**
- Arguments : asset: TextureAsset
- Restrictions : CheckAllowChangeParent, SecretArguments=AllowedWhenUntainted

