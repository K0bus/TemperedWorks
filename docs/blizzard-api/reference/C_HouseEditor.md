---
title: Ref API - C_HouseEditor
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `HouseEditorUI` (namespace `C_HouseEditor`) : 10 fonctions, 3 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_HouseEditor.ActivateHouseEditorMode(editMode) -> result`
- Statut : **verifie en jeu : present**
- Role : Attempts switch the House Editor to a specific House Editor mode
- Usage dans l'UI Blizzard : 6 appels (HousingEventHandler, HousingTemplates, HouseEditor)
- Arguments : editMode: HouseEditorMode
- Retours : result: HousingResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseEditor.EnterHouseEditor() -> result`
- Statut : **verifie en jeu : present**
- Role : Attempts to open the House Editor to the default House Editor mode
- Usage dans l'UI Blizzard : 2 appels (HousingEventHandler, HousingControls)
- Retours : result: HousingResult

### `C_HouseEditor.GetActiveHouseEditorMode() -> editMode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (HouseEditor, PTRFeedback, HousingTutorials)
- Retours : editMode: HouseEditorMode

### `C_HouseEditor.GetHouseEditorAvailability() -> result`
- Statut : **verifie en jeu : present**
- Role : Returns the availability state of the House Editor overall
- Usage dans l'UI Blizzard : 1 appels (HousingControls)
- Retours : result: HousingResult

### `C_HouseEditor.GetHouseEditorModeAvailability(editMode) -> result`
- Statut : **verifie en jeu : present**
- Role : Returns the availability of a specific House Editor mode
- Usage dans l'UI Blizzard : 3 appels (HousingEventHandler, HouseEditor)
- Arguments : editMode: HouseEditorMode
- Retours : result: HousingResult
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseEditor.GetHouseEditorPlayerType() -> playerType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (HousingControls)
- Retours : playerType: HouseEditorPlayerType

### `C_HouseEditor.IsHouseEditorActive() -> isEditorActive`
- Statut : **verifie en jeu : present**
- Role : Returns whether the House Editor is active, in any mode
- Usage dans l'UI Blizzard : 13 appels (HousingTemplates, HousingControls, HousingEventHandler)
- Retours : isEditorActive: bool

### `C_HouseEditor.IsHouseEditorModeActive(editMode) -> isModeActive`
- Statut : **verifie en jeu : present**
- Role : Returns whether the specific House Editor mode is active
- Usage dans l'UI Blizzard : 7 appels (HousingTemplates, HousingEventHandler, HouseEditor)
- Arguments : editMode: HouseEditorMode
- Retours : isModeActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_HouseEditor.IsHouseEditorStatusAvailable() -> editorStatusAvailable`
- Statut : **verifie en jeu : present**
- Role : Returns true if the HouseEditor currently able process mode availability and switching; May be false if not in a house or plot, or while waiting to get house settings back from the server
- Retours : editorStatusAvailable: bool

### `C_HouseEditor.LeaveHouseEditor()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (HousingEventHandler, HousingBlueprint, Kiosk)

## Evenements

### `HOUSE_EDITOR_AVAILABILITY_CHANGED`
- Arguments : aucun documente

### `HOUSE_EDITOR_MODE_CHANGE_FAILURE`
- Arguments : result: HousingResult

### `HOUSE_EDITOR_MODE_CHANGED`
- Arguments : currentEditMode: HouseEditorMode

## Types

### `HouseEditorPlayerType` (Enumeration)
- Valeurs : None=0, Owner=1, Visitor=2

