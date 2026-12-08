---
title: Ref API - C_FrameManager
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UIFrameManager` (namespace `C_FrameManager`) : 1 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_FrameManager.GetFrameVisibilityState(frameType) -> shouldShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIFrameManager)
- Arguments : frameType: UIFrameType
- Retours : shouldShow: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `FRAME_MANAGER_UPDATE_ALL`
- Arguments : aucun documente

### `FRAME_MANAGER_UPDATE_FRAME`
- Arguments : type: UIFrameType; show: bool

## Types

### `UIFrameType` (Enumeration)
- Valeurs : JailersTowerBuffs=0, InterruptTutorial=1

