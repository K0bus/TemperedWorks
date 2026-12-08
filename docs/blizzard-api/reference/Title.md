---
title: Ref API - Title
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Title` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetCurrentTitle() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : result: number

### `GetNumTitles() -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game)
- Retours : result: number

### `GetTitleName(titleMaskID) -> titleString, playerTitle`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, FrameXMLUtil)
- Arguments : titleMaskID: number
- Retours : titleString: string; playerTitle: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `IsTitleKnown(titleMaskID) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UIPanels_Game)
- Arguments : titleMaskID: number
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCurrentTitle(titleMaskID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UIPanels_Game, ChatFrameBase)
- Arguments : titleMaskID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

