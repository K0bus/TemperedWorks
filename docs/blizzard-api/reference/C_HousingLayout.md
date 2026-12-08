---
title: Ref API - C_HousingLayout
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HousingLayoutUI` (namespace `C_HousingLayout`) : 41 fonctions, 18 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HousingLayout.AnyRoomsOnFloor(floor) -> anyRooms`
- Statut : **verifie en jeu : present**
- Arguments : floor: number
- Retours : anyRooms: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.CanSetViewedFloor(floor) -> canSet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (HouseEditor, HousingEventHandler)
- Arguments : floor: number
- Retours : canSet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.CancelActiveLayoutEditing()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingLayout.ConfirmStairChoice(choice)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HousingEventHandler)
- Arguments : choice: HousingLayoutStairDirection?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.DeselectFloorplan()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)

### `C_HousingLayout.DeselectRoomOrDoor()`
- Statut : **verifie en jeu : present**

### `C_HousingLayout.GetBaseRoomFloor() -> floor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : floor: number

### `C_HousingLayout.GetHighestOccupiedFloorIndex() -> highestFloorIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HouseEditor, Deprecated)
- Retours : highestFloorIndex: number

### `C_HousingLayout.GetLowestOccupiedFloorIndex() -> lowestFloorIndex`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, Deprecated)
- Retours : lowestFloorIndex: number

### `C_HousingLayout.GetNumActiveRooms() -> numRooms`
- Statut : **verifie en jeu : present**
- Retours : numRooms: number

### `C_HousingLayout.GetRoomPlacementBudget() -> placementBudget`
- Statut : **verifie en jeu : present**
- Role : Returns the max room placement budget for the current owned house's interior; Can be increased via house level
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingTemplates)
- Retours : placementBudget: number?

### `C_HousingLayout.GetRoomPlayerIsIn() -> roomGUID`
- Statut : **verifie en jeu : present**
- Role : Returns the guid of the interior room the player is standing in, or nil if not currently standing in one
- Usage dans l'UI Blizzard : 2 appels (HousingBlueprint)
- Retours : roomGUID: WOWGUID
- Restrictions : MayReturnNothing

### `C_HousingLayout.GetSelectedBlueprintFloorplan() -> roomID, shareCode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Retours : roomID: number; shareCode: cstring
- Restrictions : MayReturnNothing

### `C_HousingLayout.GetSelectedDoor() -> selectedDoorComponentID, roomGUID`
- Statut : **verifie en jeu : present**
- Role : If a door is selected, returns its component id and the guid of the room it belongs to; Otherwise returns nothing
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Retours : selectedDoorComponentID: number; roomGUID: WOWGUID
- Restrictions : MayReturnNothing

### `C_HousingLayout.GetSelectedFloorplan() -> roomID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Retours : roomID: number?

### `C_HousingLayout.GetSelectedRoom() -> roomGUID`
- Statut : **verifie en jeu : present**
- Role : If a Room is selected, returns the room's guid; Otherwise returns nothing
- Retours : roomGUID: WOWGUID
- Restrictions : MayReturnNothing

### `C_HousingLayout.GetSelectedStairwellRoomCount() -> stairwellRoomCount`
- Statut : **verifie en jeu : present**
- Retours : stairwellRoomCount: number

### `C_HousingLayout.GetSpentPlacementBudget() -> spentPlacementBudget`
- Statut : **verifie en jeu : present**
- Role : Returns how much of the current owned house's room placement budget has been spent; Different kinds of rooms take up different budget amounts, so this value isn't an individual room count, see GetNumActiveRooms for that
- Usage dans l'UI Blizzard : 3 appels (HouseEditor, HousingTemplates)
- Retours : spentPlacementBudget: number?

### `C_HousingLayout.GetViewedFloor() -> floor`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (HouseEditor, HousingEventHandler)
- Retours : floor: number

### `C_HousingLayout.HasAnySelections() -> hasAnySelections`
- Statut : **verifie en jeu : present**
- Role : Returns true if any room, door, or floorplan is currently selected or being dragged
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : hasAnySelections: bool

### `C_HousingLayout.HasRoomPlacementBudget() -> hasBudget`
- Statut : **verifie en jeu : present**
- Role : Returns whether there's a max room placement budget available and active for the current player, in the current house's interior
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates, HouseEditor)
- Retours : hasBudget: bool

### `C_HousingLayout.HasSelectedBlueprintFloorplan() -> hasSelectedBlueprintFloorplan`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates, HouseEditor)
- Retours : hasSelectedBlueprintFloorplan: bool

### `C_HousingLayout.HasSelectedDoor() -> hasSelectedDoor`
- Statut : **verifie en jeu : present**
- Role : Returns true if a door component is currently selected
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : hasSelectedDoor: bool

### `C_HousingLayout.HasSelectedFloorplan() -> hasSelectedFloorplan`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)
- Retours : hasSelectedFloorplan: bool

### `C_HousingLayout.HasSelectedRoom() -> hasSelectedRoom`
- Statut : **verifie en jeu : present**
- Role : Returns true if a room is selected, will NOT return true if a door is selected
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Retours : hasSelectedRoom: bool

### `C_HousingLayout.HasStairs(roomRecordID) -> hasStairs`
- Statut : **verifie en jeu : present**
- Arguments : roomRecordID: number
- Retours : hasStairs: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.HasValidConnection(roomGUID, componentID, roomId) -> canPlace`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingTemplates)
- Arguments : roomGUID: WOWGUID; componentID: number; roomId: number
- Retours : canPlace: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.IsBaseRoom(roomGUID) -> isBaseRoom`
- Statut : **verifie en jeu : present**
- Arguments : roomGUID: WOWGUID
- Retours : isBaseRoom: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.IsDraggingRoom() -> isDragging, isAccessibleDrag`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (HouseEditor)
- Retours : isDragging: bool; isAccessibleDrag: bool

### `C_HousingLayout.MoveDraggedRoom(sourceDoorIndex, destRoom, destDoorIndex)`
- Statut : **verifie en jeu : present**
- Role : Attempt to move the room currently being dragged to a specific connection point on a specific other room
- Arguments : sourceDoorIndex: number; destRoom: WOWGUID; destDoorIndex: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.MoveLayoutCamera(direction, isPressed)`
- Statut : **verifie en jeu : present**
- Arguments : direction: HousingLayoutCameraDirection; isPressed: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.RemoveRoom(roomGUID)`
- Statut : **verifie en jeu : present**
- Role : Attempt to return a previously placed room to the House Chest
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.RoomHasStairs(roomGUID) -> hasStairs`
- Statut : **verifie en jeu : present**
- Role : Returns true of the provided roomGUID is a stairwell. Returns false if roomGUID is invalid
- Usage dans l'UI Blizzard : 1 appels (HousingBlueprint)
- Arguments : roomGUID: WOWGUID
- Retours : hasStairs: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.RotateFocusedRoom(isLeft)`
- Statut : **verifie en jeu : present**
- Role : Rotates either the currently dragged or currently selected room, if either exist
- Arguments : isLeft: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.RotateRoom(roomGUID, isLeft)`
- Statut : **verifie en jeu : present**
- Role : Attempt to rotate an already placed room
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)
- Arguments : roomGUID: WOWGUID; isLeft: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.SelectFloorplan(roomID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingTemplates)
- Arguments : roomID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.SetViewedFloor(floor)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (HouseEditor, HousingEventHandler)
- Arguments : floor: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HousingLayout.StartDrag()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingLayout.StopDrag()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HouseEditor)

### `C_HousingLayout.StopDraggingRoom()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HouseEditor)

### `C_HousingLayout.ZoomLayoutCamera(zoomIn) -> zoomChanged`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (HousingEventHandler)
- Arguments : zoomIn: bool
- Retours : zoomChanged: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `HOUSING_LAYOUT_DOOR_SELECTED`
- Role : Fired when one of the door nodes of an already placed room has been selected
- Arguments : roomGUID: WOWGUID; componentID: number

### `HOUSING_LAYOUT_DOOR_SELECTION_CHANGED`
- Role : Fired when one of the door nodes of an already placed room has been selected or deselected
- Arguments : hasSelection: bool

### `HOUSING_LAYOUT_DRAG_TARGET_CHANGED`
- Role : Fired when an already placed room has either started or stopped being dragged
- Arguments : isDraggingRoom: bool

### `HOUSING_LAYOUT_FLOORPLAN_SELECTION_CHANGED`
- Role : Fired when a room option in the House Chest has been selected or deselected
- Arguments : hasSelection: bool; roomID: number; blueprintShareCode: cstring?

### `HOUSING_LAYOUT_OCCUPIED_FLOOR_RANGE_CHANGED`
- Arguments : lowestFloor: number; highestFloor: number

### `HOUSING_LAYOUT_PIN_FRAME_ADDED`
- Arguments : pinFrame: HousingLayoutPinFrame

### `HOUSING_LAYOUT_PIN_FRAME_RELEASED`
- Arguments : pinFrame: HousingLayoutPinFrame

### `HOUSING_LAYOUT_PIN_FRAMES_RELEASED`
- Arguments : aucun documente

### `HOUSING_LAYOUT_ROOM_COMPONENT_THEME_SET_CHANGED`
- Arguments : roomGUID: WOWGUID; componentID: number; newThemeSet: number; result: HousingResult

### `HOUSING_LAYOUT_ROOM_MOVE_INVALID`
- Arguments : aucun documente

### `HOUSING_LAYOUT_ROOM_MOVED`
- Role : Fired when a previously placed room has been moved to a different position or rotation
- Arguments : aucun documente

### `HOUSING_LAYOUT_ROOM_RECEIVED`
- Role : Fired when info for a newly placed room has been recieved while in Layout Mode
- Arguments : playAddedSound: bool

### `HOUSING_LAYOUT_ROOM_REMOVED`
- Role : Fired when a previously placed room has been removed while in Layout Mode
- Arguments : aucun documente

### `HOUSING_LAYOUT_ROOM_RETURNED`
- Role : Fired when a room that was being dragged is let go of without being placed, and is returned to the House Chest
- Arguments : aucun documente

### `HOUSING_LAYOUT_ROOM_SELECTION_CHANGED`
- Role : Fired when an already placed room has been selected or deselected
- Arguments : hasSelection: bool

### `HOUSING_LAYOUT_ROOM_SNAPPED`
- Role : Fired when a room being dragged has been snapped to a particular door connection
- Arguments : aucun documente

### `HOUSING_LAYOUT_VIEWED_FLOOR_CHANGED`
- Arguments : floor: number

### `SHOW_STAIR_DIRECTION_CONFIRMATION`
- Arguments : aucun documente

