---
title: Ref API - C_ChromieTime
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ChromieTimeInfo` (namespace `C_ChromieTime`) : 4 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ChromieTime.CloseUI()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChromieTimeUI)

### `C_ChromieTime.GetChromieTimeExpansionOption(expansionRecID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXMLUtil)
- Arguments : expansionRecID: number
- Retours : info: ChromieTimeExpansionInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ChromieTime.GetChromieTimeExpansionOptions() -> expansionOptions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PTRFeedback, ChromieTimeUI)
- Retours : expansionOptions: table<ChromieTimeExpansionInfo>

### `C_ChromieTime.SelectChromieTimeOption(chromieTimeExpansionInfoId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChromieTimeUI)
- Arguments : chromieTimeExpansionInfoId: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `ChromieTimeExpansionInfo` (Structure)
- Champs : id: number; name: cstring; description: cstring; mapAtlas: textureAtlas; previewAtlas: textureAtlas; completed: bool; alreadyOn: bool; recommended: bool; sortPriority: number

