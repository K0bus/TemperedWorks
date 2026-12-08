---
title: Ref API - C_TaxiMap
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TaxiMap` (namespace `C_TaxiMap`) : 3 fonctions, 3 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TaxiMap.GetAllTaxiNodes(uiMapID) -> taxiNodes`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns information on taxi nodes at the current flight master.
- Usage dans l'UI Blizzard : 1 appels (FlightMap)
- Arguments : uiMapID: number
- Retours : taxiNodes: table<TaxiNodeInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TaxiMap.GetTaxiNodesForMap(uiMapID) -> mapTaxiNodes`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns information on taxi nodes for a given map, without considering the current flight master.
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : mapTaxiNodes: table<MapTaxiNodeInfo>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TaxiMap.ShouldMapShowTaxiNodes(uiMapID) -> shouldShowNodes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedMapDataProviders)
- Arguments : uiMapID: number
- Retours : shouldShowNodes: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `TAXI_NODE_STATUS_CHANGED`
- Arguments : aucun documente

### `TAXIMAP_CLOSED`
- Arguments : aucun documente

### `TAXIMAP_OPENED`
- Arguments : system: number

## Types

### `FlightPathFaction` (Enumeration)
- Valeurs : Neutral=0, Horde=1, Alliance=2

### `FlightPathState` (Enumeration)
- Valeurs : Current=0, Reachable=1, Unreachable=2

### `MapTaxiNodeInfo` (Structure)
- Champs : nodeID: number; position: vector2; name: cstring; atlasName: cstring; faction: FlightPathFaction; textureKit: textureKit; isUndiscovered: bool

### `TaxiNodeInfo` (Structure)
- Champs : nodeID: number; position: vector2; name: cstring; state: FlightPathState; slotIndex: luaIndex; textureKit: textureKit; useSpecialIcon: bool; specialIconCostString: string?; isMapLayerTransition: bool

