---
title: Ref API - C_SeasonInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SeasonInfo` (namespace `C_SeasonInfo`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SeasonInfo.GetCurrentDisplaySeasonExpansion() -> expansionID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Retours : expansionID: number?

### `C_SeasonInfo.GetCurrentDisplaySeasonID() -> seasonID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal)
- Retours : seasonID: number

### `C_SeasonInfo.GetTimeUntilCurrentPVPSeasonEnd() -> timeInSeconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : timeInSeconds: number

