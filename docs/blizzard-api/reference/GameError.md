---
title: Ref API - GameError
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GameError` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetGameMessageInfo(gameErrorIndex) -> errorName, soundKitID, voiceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels, UIErrorsFrame)
- Arguments : gameErrorIndex: luaIndex
- Retours : errorName: cstring; soundKitID: number?; voiceID: number?
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `NotWhileDeadError()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIParentPanelManager)

