---
title: Ref API - C_EndOfMatchUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EndOfMatchUI` (namespace `C_EndOfMatchUI`) : 1 fonctions, 1 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EndOfMatchUI.GetEndOfMatchDetails() -> matchDetails`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EndOfMatchUI)
- Retours : matchDetails: MatchDetails?

## Evenements

### `SHOW_END_OF_MATCH_UI`
- Arguments : aucun documente

## Types

### `EndOfMatchType` (Enumeration)
- Valeurs : None=0, Plunderstorm=1

### `MatchDetailType` (Enumeration)
- Valeurs : Placement=0, Kills=1, PlunderAcquired=2

### `MatchDetail` (Structure)
- Champs : type: MatchDetailType; value: number

### `MatchDetails` (Structure)
- Champs : matchType: EndOfMatchType; matchEnded: bool; detailsList: table<MatchDetail>

