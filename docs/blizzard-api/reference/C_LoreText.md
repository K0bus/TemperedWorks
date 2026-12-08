---
title: Ref API - C_LoreText
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LoreText` (namespace `C_LoreText`) : 1 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_LoreText.RequestLoreTextForCampaignID(campaignID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game)
- Arguments : campaignID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `LORE_TEXT_UPDATED_CAMPAIGN`
- Arguments : campaignID: number; textEntries: table<LoreTextEntry>

## Types

### `LoreTextEntry` (Structure)
- Champs : text: string; isHeader: bool

