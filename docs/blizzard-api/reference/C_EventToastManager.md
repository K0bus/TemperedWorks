---
title: Ref API - C_EventToastManager
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UIEventToastManagerInfo` (namespace `C_EventToastManager`) : 3 fonctions, 2 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EventToastManager.GetLevelUpDisplayToastsFromLevel(level) -> toastInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : level: number
- Retours : toastInfo: table<EventToastInfo>
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_EventToastManager.GetNextToastToDisplay() -> toastInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Retours : toastInfo: EventToastInfo
- Restrictions : MayReturnNothing

### `C_EventToastManager.RemoveCurrentToast()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)

## Evenements

### `DISPLAY_EVENT_TOAST_LINK`
- Arguments : link: string

### `DISPLAY_EVENT_TOASTS`
- Arguments : aucun documente

## Types

### `EventToastInfo` (Structure)
- Champs : eventToastID: number; title: string; subtitle: string; instructionText: string; iconFileID: fileID; subIcon: textureAtlas?; link: string; qualityString: string?; quality: number?; eventType: EventToastEventType; displayType: EventToastDisplayType; uiTextureKit: textureKit; sortOrder: number; time: number?; uiWidgetSetID: number?; extraUiWidgetSetID: number?; titleTooltip: string?; subtitleTooltip: string?; titleTooltipUiWidgetSetID: number?; subtitleTooltipUiWidgetSetID: number?; showSoundKitID: number?; hideSoundKitID: number?; colorTint: colorRGB?; flags: number

