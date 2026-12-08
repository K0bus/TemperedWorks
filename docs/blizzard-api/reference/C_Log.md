---
title: Ref API - C_Log
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Log` (namespace `C_Log`) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Log.LogErrorMessage(message)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Kiosk, ChatFrameBase, ScriptErrors)
- Arguments : message: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Log.LogMessage(message)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (CharacterCreate, Kiosk, GlueParent)
- Arguments : message: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Log.LogMessageWithPriority(priority, message)`
- Statut : **verifie en jeu : present**
- Arguments : priority: LogPriority; message: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Log.LogWarningMessage(message)`
- Statut : **verifie en jeu : present**
- Arguments : message: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

