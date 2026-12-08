---
title: Ref API - C_UserFeedback
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UserFeedback` (namespace `C_UserFeedback`) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_UserFeedback.SubmitBug(bugInfo, suppressNotification) -> success`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PTRFeedback)
- Arguments : bugInfo: cstring; suppressNotification: bool = False
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UserFeedback.SubmitSuggestion(suggestion) -> success`
- Statut : **verifie en jeu : present**
- Arguments : suggestion: cstring
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

