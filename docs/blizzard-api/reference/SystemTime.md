---
title: Ref API - SystemTime
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SystemTime` (fonctions globales) : 7 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetGameTime() -> hour, minute`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (FrameXMLUtil, TimeManager)
- Retours : hour: number; minute: number

### `GetLocalGameTime() -> hour, minute`
- Statut : **verifie en jeu : present**
- Retours : hour: number; minute: number

### `GetServerTime() -> time`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 17 appels (RecentAllies, Communities, EncounterJournal)
- Retours : time: number

### `GetSessionTime() -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BNet)
- Retours : time: number

### `GetTickTime() -> time`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXMLBase, SharedXML, MapCanvas)
- Retours : time: number

### `GetTime() -> time`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 250 appels (SharedXML, CooldownViewer, FrameXML)
- Retours : time: number

### `IsUsingFixedTimeStep() -> isUsingFixedTimeStep`
- Statut : **verifie en jeu : present**
- Retours : isUsingFixedTimeStep: bool

