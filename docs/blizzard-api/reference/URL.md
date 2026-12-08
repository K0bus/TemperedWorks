---
title: Ref API - URL
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `URL` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `LaunchURL(url)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (GlueXML, StaticPopup_Glue, AccountSaveUI)
- Arguments : url: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `LoadURLIndex(index, param)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (StaticPopup_Game, StoreUI, SharedXML)
- Arguments : index: number; param: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

