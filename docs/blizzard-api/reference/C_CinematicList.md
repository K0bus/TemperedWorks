---
title: Ref API - C_CinematicList
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CinematicList` (namespace `C_CinematicList`) : 1 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CinematicList.GetUICinematicList() -> cinematics`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : cinematics: table<UICinematic>

## Types

### `UICinematic` (Structure)
- Champs : expansion: number; movieIDs: table<number>; buttonUpAtlas: textureAtlas; buttonDownAtlas: textureAtlas; title: string?; disableAutoPlay: bool; orderID: number

