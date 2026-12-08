---
title: Ref API - C_EventUtils
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EventUtils` (namespace `C_EventUtils`) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EventUtils.IsCallbackEvent(eventName) -> isCallbackEvent`
- Statut : **verifie en jeu : present**
- Arguments : eventName: stringView
- Retours : isCallbackEvent: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EventUtils.IsEventValid(eventName) -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXML, Console)
- Arguments : eventName: stringView
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

