---
title: Ref API - C_ArdenwealdGardening
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ArdenwealdGardening` (namespace `C_ArdenwealdGardening`) : 2 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ArdenwealdGardening.GetGardenData() -> data`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ArdenwealdGardening)
- Retours : data: ArdenwealdGardenData

### `C_ArdenwealdGardening.IsGardenAccessible() -> accessible`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GarrisonUI)
- Retours : accessible: bool

## Types

### `ArdenwealdGardenData` (Structure)
- Champs : active: number; ready: number; remainingSeconds: time_t

