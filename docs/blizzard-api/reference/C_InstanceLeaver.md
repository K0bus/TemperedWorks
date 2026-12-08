---
title: Ref API - C_InstanceLeaver
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `InstanceLeaverInfo` (namespace `C_InstanceLeaver`) : 1 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_InstanceLeaver.IsPlayerLeaver() -> isLeaver`
- Statut : **verifie en jeu : present**
- Role : Returns whether the player is considered a leaver for repeatedly abandoning mythic+ groups.
- Usage dans l'UI Blizzard : 2 appels (GroupFinder)
- Retours : isLeaver: bool

## Evenements

### `INSTANCE_LEAVER_STATUS_CHANGED`
- Arguments : isLeaver: bool

