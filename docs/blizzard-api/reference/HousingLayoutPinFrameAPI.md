---
title: Ref API - HousingLayoutPinFrameAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingLayoutPinFrameAPI` (fonctions globales) : 17 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanMove() -> moveRestriction`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : moveRestriction: HousingLayoutRestriction

### `CanRemove() -> removalRestriction`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : removalRestriction: HousingLayoutRestriction

### `CanRotate() -> rotateRestriction`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : rotateRestriction: HousingLayoutRestriction

### `Drag(isAccessible)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : isAccessible: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetDoorConnectionInfo() -> connectionInfo`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : connectionInfo: DoorConnectionInfo?

### `GetPinType() -> type`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : type: HousingLayoutPinType

### `GetRoomGUID() -> roomGUID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : roomGUID: WOWGUID

### `GetRoomName() -> name`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : name: cstring?

### `IsAnyPartOfRoomSelected() -> isSelected`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if this pin's associated room, or anything attached to it, is selected. Ex: If pin is for a door, returns true if its room, or any other doors on that room, are selected
- Retours : isSelected: bool

### `IsConnectedToDraggingRoom() -> isConnectedToDraggingRoom`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isConnectedToDraggingRoom: bool

### `IsOccupiedDoor() -> isOccupied`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Will be nil if pin is not a Door
- Retours : isOccupied: bool?

### `IsPartOfDraggingRoom() -> isPartOfDraggingRoom`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isPartOfDraggingRoom: bool

### `IsSelected() -> isSelected`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if this pin's object is itself selected; See IsAnyPartOfRoomSelected for a broader Selected check
- Usage dans l'UI Blizzard : 163 appels (UIPanels_Game, HouseEditor, Calendar)
- Retours : isSelected: bool

### `IsValid() -> isValid`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isValid: bool

### `IsValidForSelectedFloorplan() -> isValid`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : isValid: bool

### `Select()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 3 appels (LegacySystem, PlayerSpells)

### `SetUpdateCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : cb: PinUpdatedCallback
- Restrictions : SecretArguments=AllowedWhenUntainted

