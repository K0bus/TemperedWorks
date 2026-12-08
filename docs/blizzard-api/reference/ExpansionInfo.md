---
title: Ref API - ExpansionInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ExpansionInfo` (fonctions globales) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClassicExpansionAtLeast(expansionLevel) -> isAtLeast`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 13 appels (AuctionHouseUI, CompactRaidFrames, UIPanels_Game)
- Arguments : expansionLevel: number
- Retours : isAtLeast: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClassicExpansionAtMost(expansionLevel) -> isAtMost`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI, StaticPopup_Game)
- Arguments : expansionLevel: number
- Retours : isAtMost: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetClassicExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (AuctionHouseUI, Collections, UIPanels_Game)
- Retours : expansionLevel: number

