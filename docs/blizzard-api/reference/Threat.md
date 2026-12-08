---
title: Ref API - Threat
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Threat` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetThreatStatusColor(gameErrorIndex) -> colorR, colorG, colorB`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UnitFrame, SharedXMLGame)
- Arguments : gameErrorIndex: number
- Retours : colorR: number; colorG: number; colorB: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsThreatWarningEnabled() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitFrame)
- Retours : result: bool

