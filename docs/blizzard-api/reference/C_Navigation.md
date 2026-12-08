---
title: Ref API - C_Navigation
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `InGameNavigation` (namespace `C_Navigation`) : 7 fonctions, 3 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Navigation.GetDistance() -> distance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : distance: number
- Restrictions : RequiresPlayerPositionAccess

### `C_Navigation.GetFrame() -> frame`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : frame: ScriptRegion?

### `C_Navigation.GetNearestPartyMemberToken() -> unitToken`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : unitToken: cstring
- Restrictions : HasRestrictions

### `C_Navigation.GetNextWaypointForMap(uiMapID) -> x, y, waypointDescription`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : x: number; y: number; waypointDescription: string
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_Navigation.GetTargetState() -> state`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : state: NavigationState

### `C_Navigation.HasValidScreenPosition() -> hasValidScreenPosition`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : hasValidScreenPosition: bool

### `C_Navigation.WasClampedToScreen() -> wasClamped`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (QuestNavigation)
- Retours : wasClamped: bool

## Evenements

### `NAVIGATION_DESTINATION_REACHED`
- Arguments : isWaypoint: bool

### `NAVIGATION_FRAME_CREATED`
- Arguments : region: ScriptRegion

### `NAVIGATION_FRAME_DESTROYED`
- Arguments : aucun documente

## Types

### `NavigationState` (Enumeration)
- Valeurs : Invalid=0, Occluded=1, InRange=2, Disabled=3

