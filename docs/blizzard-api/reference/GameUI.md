---
title: Ref API - GameUI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GameUI` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `SetInWorldUIVisibility(visible)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Commentator)
- Arguments : visible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetUIVisibility(visible)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FrameXML, Game, UIParentPanelManager)
- Arguments : visible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

