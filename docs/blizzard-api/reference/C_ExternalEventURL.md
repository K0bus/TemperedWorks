---
title: Ref API - C_ExternalEventURL
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ExternalEventURL` (namespace `C_ExternalEventURL`) : 4 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ExternalEventURL.CanShow() -> canShow`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Minimap)
- Retours : canShow: bool

### `C_ExternalEventURL.HasURL() -> hasURL`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (GameMenu, Minimap)
- Retours : hasURL: bool

### `C_ExternalEventURL.IsNew() -> isNew`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameMenu, Minimap)
- Retours : isNew: bool

### `C_ExternalEventURL.LaunchURL()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameMenu, Minimap)
- Restrictions : HasRestrictions

## Evenements

### `EXTERNAL_EVENT_LAUNCH_URL_RESULT`
- Arguments : result: bool

### `EXTERNAL_EVENT_URL_CHANGED`
- Arguments : aucun documente

