---
title: Ref API - Os
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Os` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CopyToClipboard(text, removeMarkup) -> length`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 19 appels (HousingBlueprint, SharedXMLGame, EventTrace)
- Arguments : text: cstring; removeMarkup: bool = False
- Retours : length: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `GetTimePreciseSec() -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Console)
- Retours : time: number

