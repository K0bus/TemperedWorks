---
title: Ref API - C_HousingInspectMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingInspectModeUI` (namespace `C_HousingInspectMode`) : 5 fonctions, 2 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingInspectMode.EnterInspectMode()`
- Statut : **verifie en jeu : present**
- Role : Enters inspect mode, enabling decor inspection
- Usage dans l'UI Blizzard : 1 appels (HousingControls)

### `C_HousingInspectMode.ExitInspectMode()`
- Statut : **verifie en jeu : present**
- Role : Exits inspect mode, disabling decor inspection
- Usage dans l'UI Blizzard : 2 appels (HousingInspectModeUI, HousingControls)

### `C_HousingInspectMode.GetHoveredDecorGUID() -> decorGUID`
- Statut : **verifie en jeu : present**
- Role : Returns the GUID of the decor instance currently being hovered, if there is one
- Usage dans l'UI Blizzard : 1 appels (HousingInspectModeUI)
- Retours : decorGUID: WOWGUID

### `C_HousingInspectMode.IsHoveringDecor() -> isHoveringDecor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a decor instance is currently being hovered in inspect mode
- Usage dans l'UI Blizzard : 1 appels (HousingInspectModeUI)
- Retours : isHoveringDecor: bool

### `C_HousingInspectMode.IsInInspectMode() -> isInInspectMode`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player is currently in inspect mode
- Usage dans l'UI Blizzard : 2 appels (HousingInspectModeUI, HousingControls)
- Retours : isInInspectMode: bool

## Evenements

### `HOUSING_INSPECT_MODE_DECOR_HOVERED_CHANGED`
- Arguments : aucun documente

### `HOUSING_INSPECT_MODE_STATE_UPDATED`
- Arguments : aucun documente

