---
title: Ref API - C_EditMode
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EditModeManager` (namespace `C_EditMode`) : 12 fonctions, 1 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EditMode.ConvertLayoutInfoToString(layoutInfo) -> layoutInfoAsString`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 1 appels (EditMode)
- Arguments : layoutInfo: EditModeLayoutInfo
- Retours : layoutInfoAsString: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.ConvertStringToLayoutInfo(layoutInfoAsString) -> layoutInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EditMode)
- Arguments : layoutInfoAsString: string
- Retours : layoutInfo: EditModeLayoutInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EditMode.GetAccountSettings() -> accountSettings`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)
- Retours : accountSettings: table<EditModeSettingInfo>

### `C_EditMode.GetEditModeDefaultLayout() -> defaultLayout`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (EditMode)
- Retours : defaultLayout: number

### `C_EditMode.GetLayouts() -> layoutInfo`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 4 appels (EditMode)
- Retours : layoutInfo: EditModeLayouts

### `C_EditMode.IsValidLayoutName(name) -> isApproved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (EditMode, CooldownViewer)
- Arguments : name: cstring
- Retours : isApproved: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.OnEditModeExit()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)

### `C_EditMode.OnLayoutAdded(addedLayoutIndex, activateNewLayout, isLayoutImported)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)
- Arguments : addedLayoutIndex: luaIndex; activateNewLayout: bool; isLayoutImported: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.OnLayoutDeleted(deletedLayoutIndex)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)
- Arguments : deletedLayoutIndex: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.SaveLayouts(saveInfo)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EditMode)
- Arguments : saveInfo: EditModeLayouts
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.SetAccountSetting(setting, value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EditMode)
- Arguments : setting: EditModeAccountSetting; value: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EditMode.SetActiveLayout(activeLayout)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SpectateFrame, Gamepad, EditMode)
- Arguments : activeLayout: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `EDIT_MODE_LAYOUTS_UPDATED`
- Arguments : layoutInfo: EditModeLayouts; reconcileLayouts: bool

## Types

### `EditModeAnchorInfo` (Structure)
- Champs : point: FramePoint; relativeTo: string; relativePoint: FramePoint; offsetX: number; offsetY: number

### `EditModeLayoutInfo` (Structure)
- Champs : layoutName: string; layoutType: EditModeLayoutType; interfaceStyle: InputDeviceInterfaceType?; systems: table<EditModeSystemInfo>

### `EditModeLayouts` (Structure)
- Champs : layouts: table<EditModeLayoutInfo>; activeLayout: luaIndex

### `EditModeSettingInfo` (Structure)
- Champs : setting: number; value: number

### `EditModeSystemInfo` (Structure)
- Champs : system: EditModeSystem; systemIndex: luaIndex?; anchorInfo: EditModeAnchorInfo; anchorInfo2: EditModeAnchorInfo?; settings: table<EditModeSettingInfo>; isInDefaultPosition: bool

