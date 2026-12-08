---
title: Ref API - Streaming
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Streaming` (fonctions globales) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAvailableBandwidth() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerformanceBar)
- Retours : result: number

### `GetBackgroundLoadingStatus() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Gamepad, MicroMenu)
- Retours : result: number

### `GetDownloadedPercentage() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PerformanceBar)
- Retours : result: number

### `GetFileStreamingStatus() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, Gamepad, MicroMenu)
- Retours : result: number

