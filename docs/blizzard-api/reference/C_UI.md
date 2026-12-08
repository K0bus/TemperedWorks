---
title: Ref API - C_UI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UI` (namespace `C_UI`) : 7 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_UI.DoesAnyDisplayHaveNotch() -> notchPresent`
- Statut : **verifie en jeu : present**
- Role : True if any display attached has a notch. This does not mean the current view intersects the notch.
- Retours : notchPresent: bool

### `C_UI.GetTopLeftNotchSafeRegion() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Role : Region of screen left of screen notch. Zeros if no notch.
- Usage dans l'UI Blizzard : 2 appels (UIParentUtil, GlueParent)
- Retours : left: number; right: number; top: number; bottom: number

### `C_UI.GetTopRightNotchSafeRegion() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Role : Region of screen right of screen notch. Zeros if no notch.
- Retours : left: number; right: number; top: number; bottom: number

### `C_UI.GetUIParent() -> uiParent`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (PingUI, SharedXML)
- Retours : uiParent: SimpleFrame

### `C_UI.GetWorldFrame() -> worldFrame`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (PingUI)
- Retours : worldFrame: SimpleFrame

### `C_UI.Reload()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)

### `C_UI.ShouldUIParentAvoidNotch() -> willAvoidNotch`
- Statut : **verifie en jeu : present**
- Role : UIParent will shift down to avoid notch if true. This does not mean there is a notch.
- Usage dans l'UI Blizzard : 2 appels (UIParentUtil, GlueParent)
- Retours : willAvoidNotch: bool

## Evenements

### `NOTCHED_DISPLAY_MODE_CHANGED`
- Arguments : aucun documente

### `UI_SCALE_CHANGED`
- Arguments : aucun documente

