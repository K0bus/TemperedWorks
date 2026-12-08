---
title: Ref API - C_ClassColor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ClassColor` (namespace `C_ClassColor`) : 1 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ClassColor.GetClassColor(className, tintColor) -> classColor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXML, UIPanels_Game, GamepadActionBars)
- Arguments : className: string; tintColor: colorRGB?
- Retours : classColor: colorRGB
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenTainted

