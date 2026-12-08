---
title: Ref API - SimpleEditBoxAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleEditBoxAPI` (fonctions globales) : 79 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddHistoryLine(text)`
- Statut : **verifie en jeu : present**
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClearFocus()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (UnitPopupShared, ChatFrameBase, EditMode)
- Restrictions : ChecksForbiddenAspects

### `ClearHighlightText()`
- Statut : **verifie en jeu : present**

### `ClearHistory()`
- Statut : **verifie en jeu : present**

### `Disable()`
- Statut : **verifie en jeu : present**

### `Enable()`
- Statut : **verifie en jeu : present**

### `GetAltArrowKeyMode() -> altMode`
- Statut : **verifie en jeu : present**
- Retours : altMode: bool

### `GetBlinkSpeed() -> cursorBlinkSpeedSec`
- Statut : **verifie en jeu : present**
- Retours : cursorBlinkSpeedSec: number

### `GetCursorPosition() -> cursorPosition`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 59 appels (SharedXML, GarrisonUI, GlueXML)
- Retours : cursorPosition: number
- Restrictions : SecretReturnsForAspect

### `GetDisplayText() -> displayText`
- Statut : **verifie en jeu : present**
- Retours : displayText: string
- Restrictions : MayReturnNothing, SecretReturnsForAspect

### `GetFont() -> name, fontHeight, flags`
- Statut : **verifie en jeu : present**
- Retours : name: cstring; fontHeight: uiUnit; flags: TBFFlags

### `GetFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetHighlightColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetHistoryLines() -> numHistoryLines`
- Statut : **verifie en jeu : present**
- Retours : numHistoryLines: number

### `GetIndentedWordWrap() -> isIndented`
- Statut : **verifie en jeu : present**
- Retours : isIndented: bool

### `GetInputLanguage() -> language`
- Statut : **verifie en jeu : present**
- Retours : language: cstring

### `GetJustifyH() -> justifyH`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIWidgets)
- Retours : justifyH: JustifyHorizontal

### `GetJustifyV() -> justifyV`
- Statut : **verifie en jeu : present**
- Retours : justifyV: JustifyVertical

### `GetMaxBytes() -> maxBytes`
- Statut : **verifie en jeu : present**
- Retours : maxBytes: number

### `GetMaxLetters() -> maxLetters`
- Statut : **verifie en jeu : present**
- Retours : maxLetters: number

### `GetNumLetters() -> numLetters`
- Statut : **verifie en jeu : present**
- Retours : numLetters: number
- Restrictions : MayReturnNothing

### `GetNumLines() -> lines`
- Statut : **verifie en jeu : present**
- Retours : lines: number

### `GetNumber() -> number`
- Statut : **verifie en jeu : present**
- Retours : number: number?
- Restrictions : SecretReturnsForAspect

### `GetShadowColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetShadowOffset() -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : offsetX: number; offsetY: number

### `GetSpacing() -> fontHeight`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : fontHeight: uiUnit

### `GetText() -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (GroupFinder, Communities, UIPanels_Game)
- Retours : text: cstring
- Restrictions : SecretReturnsForAspect

### `GetTextColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetTextInsets() -> left, right, top, bottom`
- Statut : **verifie en jeu : present**
- Retours : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit

### `GetUTF8CursorPosition() -> cursorPosition`
- Statut : **verifie en jeu : present**
- Retours : cursorPosition: number
- Restrictions : SecretReturnsForAspect

### `GetVisibleTextByteLimit() -> maxVisibleBytes`
- Statut : **verifie en jeu : present**
- Retours : maxVisibleBytes: number

### `HasFocus() -> hasFocus`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : hasFocus: bool
- Restrictions : ChecksForbiddenAspects

### `HasText() -> hasText`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, UIPanels_Game)
- Retours : hasText: bool

### `HighlightText(start, stop)`
- Statut : **verifie en jeu : present**
- Arguments : start: number = 0; stop: number = -1
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Insert(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXML, SharedXMLBase, Menu)
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `IsAlphabeticOnly() -> enabled`
- Statut : **verifie en jeu : present**
- Retours : enabled: bool

### `IsAutoFocus() -> autoFocus`
- Statut : **verifie en jeu : present**
- Retours : autoFocus: bool

### `IsCountInvisibleLetters() -> countInvisibleLetters`
- Statut : **verifie en jeu : present**
- Retours : countInvisibleLetters: bool

### `IsEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Retours : isEnabled: bool

### `IsInIMECompositionMode() -> isInIMECompositionMode`
- Statut : **verifie en jeu : present**
- Retours : isInIMECompositionMode: bool

### `IsMultiLine() -> multiline`
- Statut : **verifie en jeu : present**
- Retours : multiline: bool

### `IsNumeric() -> isNumeric`
- Statut : **verifie en jeu : present**
- Retours : isNumeric: bool

### `IsNumericFullRange() -> isNumeric`
- Statut : **verifie en jeu : present**
- Retours : isNumeric: bool

### `IsPassword() -> isPassword`
- Statut : **verifie en jeu : present**
- Retours : isPassword: bool

### `IsSecureText() -> isSecure`
- Statut : **verifie en jeu : present**
- Retours : isSecure: bool
- Restrictions : SecretReturnsForAspect

### `ResetInputMode()`
- Statut : **verifie en jeu : present**

### `SetAlphabeticOnly(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAltArrowKeyMode(altMode)`
- Statut : **verifie en jeu : present**
- Arguments : altMode: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetAutoFocus(autoFocus)`
- Statut : **verifie en jeu : present**
- Arguments : autoFocus: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetBlinkSpeed(cursorBlinkSpeedSec)`
- Statut : **verifie en jeu : present**
- Arguments : cursorBlinkSpeedSec: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCountInvisibleLetters(countInvisibleLetters)`
- Statut : **verifie en jeu : present**
- Arguments : countInvisibleLetters: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetCursorPosition(cursorPosition)`
- Statut : **verifie en jeu : present**
- Arguments : cursorPosition: number
- Restrictions : ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetEnabled(enabled)`
- Statut : **verifie en jeu : present**
- Arguments : enabled: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFocus()`
- Statut : **verifie en jeu : present**
- Restrictions : ChecksForbiddenAspects

### `SetFont(fontFile, height, flags) -> success`
- Statut : **verifie en jeu : present**
- Arguments : fontFile: cstring; height: uiFontHeight; flags: TBFFlags
- Retours : success: bool
- Restrictions : RequiresValidFontAsset, RequiresValidFontHeight, SecretArguments=AllowedWhenUntainted

### `SetFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHighlightColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHistoryLines(numHistoryLines)`
- Statut : **verifie en jeu : present**
- Arguments : numHistoryLines: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIndentedWordWrap(isIndented)`
- Statut : **verifie en jeu : present**
- Arguments : isIndented: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyH(justifyH)`
- Statut : **verifie en jeu : present**
- Arguments : justifyH: JustifyHorizontal
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyV(justifyV)`
- Statut : **verifie en jeu : present**
- Arguments : justifyV: JustifyVertical
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxBytes(maxBytes)`
- Statut : **verifie en jeu : present**
- Arguments : maxBytes: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxLetters(maxLetters)`
- Statut : **verifie en jeu : present**
- Arguments : maxLetters: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMultiLine(multiline)`
- Statut : **verifie en jeu : present**
- Arguments : multiline: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNumber(number)`
- Statut : **verifie en jeu : present**
- Arguments : number: number
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetNumeric(isNumeric)`
- Statut : **verifie en jeu : present**
- Arguments : isNumeric: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNumericFullRange(isNumeric)`
- Statut : **verifie en jeu : present**
- Arguments : isNumeric: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetPassword(isPassword)`
- Statut : **verifie en jeu : present**
- Arguments : isPassword: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSecureText(isSecure)`
- Statut : **verifie en jeu : present**
- Arguments : isSecure: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetSecurityDisablePaste()`
- Statut : **verifie en jeu : present**

### `SetSecurityDisableSetText()`
- Statut : **verifie en jeu : present**

### `SetShadowColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowOffset(offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : offsetX: number; offsetY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpacing(fontHeight)`
- Statut : **verifie en jeu : present**
- Arguments : fontHeight: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetText(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetTextColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextInsets(left, right, top, bottom)`
- Statut : **verifie en jeu : present**
- Arguments : left: uiUnit; right: uiUnit; top: uiUnit; bottom: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetVisibleTextByteLimit(maxVisibleBytes)`
- Statut : **verifie en jeu : present**
- Arguments : maxVisibleBytes: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ToggleInputLanguage()`
- Statut : **verifie en jeu : present**

