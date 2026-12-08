---
title: Ref API - SimpleMessageFrameAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleMessageFrameAPI` (fonctions globales) : 33 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddMessage(text, colorR, colorG, colorB, a, messageID)`
- Statut : **verifie en jeu : present**
- Arguments : text: cstring; colorR: number; colorG: number; colorB: number; a: SingleColorValue?; messageID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Clear()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)

### `GetFadeDuration() -> fadeDurationSeconds`
- Statut : **verifie en jeu : present**
- Retours : fadeDurationSeconds: number

### `GetFadePower() -> fadePower`
- Statut : **verifie en jeu : present**
- Retours : fadePower: number

### `GetFading() -> isFading`
- Statut : **verifie en jeu : present**
- Retours : isFading: bool

### `GetFont() -> fontFile, height, flags`
- Statut : **verifie en jeu : present**
- Retours : fontFile: cstring; height: uiFontHeight; flags: TBFFlags

### `GetFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetFontStringByID(messageID) -> fontString`
- Statut : **verifie en jeu : present**
- Arguments : messageID: number
- Retours : fontString: SimpleFontString
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetIndentedWordWrap() -> wordWrap`
- Statut : **verifie en jeu : present**
- Retours : wordWrap: bool

### `GetInsertMode() -> mode`
- Statut : **verifie en jeu : present**
- Retours : mode: InsertMode

### `GetJustifyH() -> justifyH`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIWidgets)
- Retours : justifyH: JustifyHorizontal

### `GetJustifyV() -> justifyV`
- Statut : **verifie en jeu : present**
- Retours : justifyV: JustifyVertical

### `GetShadowColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetShadowOffset() -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : offsetX: number; offsetY: number

### `GetSpacing() -> spacing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : spacing: uiUnit

### `GetTextColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetTimeVisible() -> timeVisibleSeconds`
- Statut : **verifie en jeu : present**
- Retours : timeVisibleSeconds: number

### `HasMessageByID(messageID) -> hasMessage`
- Statut : **verifie en jeu : present**
- Arguments : messageID: number
- Retours : hasMessage: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ResetMessageFadeByID(messageID)`
- Statut : **verifie en jeu : present**
- Arguments : messageID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFadeDuration(fadeDurationSeconds)`
- Statut : **verifie en jeu : present**
- Arguments : fadeDurationSeconds: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFadePower(fadePower)`
- Statut : **verifie en jeu : present**
- Arguments : fadePower: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFading(fading)`
- Statut : **verifie en jeu : present**
- Arguments : fading: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFont(fontFile, height, flags)`
- Statut : **verifie en jeu : present**
- Arguments : fontFile: cstring; height: uiFontHeight; flags: TBFFlags
- Restrictions : RequiresValidFontAsset, RequiresValidFontHeight, SecretArguments=AllowedWhenUntainted

### `SetFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIndentedWordWrap(wordWrap)`
- Statut : **verifie en jeu : present**
- Arguments : wordWrap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetInsertMode(mode)`
- Statut : **verifie en jeu : present**
- Arguments : mode: InsertMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyH(justifyH)`
- Statut : **verifie en jeu : present**
- Arguments : justifyH: JustifyHorizontal
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyV(justifyV)`
- Statut : **verifie en jeu : present**
- Arguments : justifyV: JustifyVertical
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowOffset(offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : offsetX: number; offsetY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpacing(spacing)`
- Statut : **verifie en jeu : present**
- Arguments : spacing: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTimeVisible(timeVisibleSeconds)`
- Statut : **verifie en jeu : present**
- Arguments : timeVisibleSeconds: number
- Restrictions : SecretArguments=AllowedWhenUntainted

