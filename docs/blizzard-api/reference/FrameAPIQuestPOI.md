---
title: Ref API - FrameAPIQuestPOI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPIQuestPOI` (fonctions globales) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetNumTooltips() -> numObjectives`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : numObjectives: number

### `GetTooltipIndex(index) -> objectiveIndex`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : index: luaIndex
- Retours : objectiveIndex: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UpdateMouseOverTooltip(x, y) -> questID, numObjectives`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : x: number; y: number
- Retours : questID: number?; numObjectives: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

