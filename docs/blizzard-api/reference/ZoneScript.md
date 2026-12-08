---
title: Ref API - ZoneScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ZoneScript` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAreaText() -> text`
- Statut : **verifie en jeu : present**
- Retours : text: cstring

### `GetMinimapZoneText() -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (BoostTutorial, Minimap)
- Retours : text: cstring

### `GetRealZoneText(mapID) -> text`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 6 appels (ObjectiveTracker, QueueStatusFrame, Communities)
- Arguments : mapID: number?
- Retours : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetSubZoneText() -> text`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 3 appels (FrameXML, Minimap)
- Retours : text: cstring

### `GetZoneText() -> text`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (ObjectiveTracker, FrameXML, Minimap)
- Retours : text: cstring

