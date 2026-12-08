---
title: Ref API - C_System
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SystemInfo` (namespace `C_System`) : 1 fonctions, 31 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_System.GetFrameStack() -> objects`
- Statut : **verifie en jeu : present**
- Retours : objects: table<ScriptRegion>

## Evenements

### `CAPTUREFRAMES_FAILED`
- Arguments : aucun documente

### `CAPTUREFRAMES_SUCCEEDED`
- Arguments : aucun documente

### `DISABLE_TAXI_BENCHMARK`
- Arguments : aucun documente

### `ENABLE_TAXI_BENCHMARK`
- Arguments : aucun documente

### `FIRST_FRAME_RENDERED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `GENERIC_ERROR`
- Arguments : errorMessage: cstring

### `GLOBAL_MOUSE_DOWN`
- Arguments : button: cstring

### `GLOBAL_MOUSE_UP`
- Arguments : button: cstring

### `GLOBAL_REGION_MOUSE_DOWN`
- Arguments : region: ScriptRegion; button: cstring

### `GLOBAL_REGION_MOUSE_UP`
- Arguments : region: ScriptRegion; button: cstring

### `INITIAL_HOTFIXES_APPLIED`
- Arguments : aucun documente

### `LOC_RESULT`
- Arguments : result: cstring

### `LOGOUT_CANCEL`
- Arguments : aucun documente

### `PLAYER_CAMPING`
- Arguments : aucun documente

### `PLAYER_ENTERING_WORLD`
- Arguments : isInitialLogin: bool; isReloadingUi: bool

### `PLAYER_LEAVING_WORLD`
- Arguments : aucun documente

### `PLAYER_LOGIN`
- Arguments : aucun documente

### `PLAYER_LOGOUT`
- Arguments : aucun documente

### `PLAYER_QUITING`
- Arguments : aucun documente

### `SEARCH_DB_LOADED`
- Arguments : aucun documente

### `SHARD_TRANSFER`
- Arguments : aucun documente

### `SHARD_TRANSFER_CANCELLED`
- Arguments : aucun documente

### `SHARD_TRANSFER_IMMINENT`
- Arguments : aucun documente

### `STREAMING_ICON`
- Arguments : streamingStatus: number

### `SYSMSG`
- Arguments : string: cstring; r: number; g: number; b: number

### `TIME_PLAYED_MSG`
- Arguments : totalTimePlayed: number; timePlayedThisLevel: number

### `UI_ERROR_MESSAGE`
- Arguments : errorType: luaIndex; message: string
- Restrictions : UniqueEvent

### `UI_ERROR_POPUP`
- Arguments : errorType: luaIndex; message: string
- Restrictions : UniqueEvent

### `UI_INFO_MESSAGE`
- Arguments : errorType: luaIndex; message: string
- Restrictions : UniqueEvent

### `VARIABLES_LOADED`
- Arguments : aucun documente

### `WOW_MOUSE_NOT_FOUND`
- Arguments : aucun documente

