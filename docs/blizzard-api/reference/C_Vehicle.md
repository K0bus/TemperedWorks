---
title: Ref API - C_Vehicle
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Vehicle` (namespace `C_Vehicle`) : 0 fonctions, 10 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Evenements

### `PLAYER_GAINS_VEHICLE_DATA`
- Arguments : unitTarget: UnitTokenVariant; vehicleUIIndicatorID: number

### `PLAYER_LOSES_VEHICLE_DATA`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_ENTERED_VEHICLE`
- Arguments : unitTarget: UnitTokenVariant; showVehicleFrame: bool; isControlSeat: bool; vehicleUIIndicatorID: number; vehicleGUID: WOWGUID; mayChooseExit: bool; hasPitch: bool

### `UNIT_ENTERING_VEHICLE`
- Arguments : unitTarget: UnitTokenVariant; showVehicleFrame: bool; isControlSeat: bool; vehicleUIIndicatorID: number; vehicleGUID: WOWGUID; mayChooseExit: bool; hasPitch: bool

### `UNIT_EXITED_VEHICLE`
- Arguments : unitTarget: UnitTokenVariant

### `UNIT_EXITING_VEHICLE`
- Arguments : unitTarget: UnitTokenVariant

### `VEHICLE_ANGLE_SHOW`
- Arguments : shouldShow: number?

### `VEHICLE_PASSENGERS_CHANGED`
- Arguments : aucun documente

### `VEHICLE_POWER_SHOW`
- Arguments : shouldShow: number?

### `VEHICLE_UPDATE`
- Arguments : aucun documente

