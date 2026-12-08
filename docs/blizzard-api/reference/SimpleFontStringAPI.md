---
title: Ref API - SimpleFontStringAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleFontStringAPI` (fonctions globales) : 57 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CalculateScreenAreaFromCharacterSpan(leftIndex, rightIndex) -> areas`
- Statut : **verifie en jeu : present**
- Arguments : leftIndex: luaIndex; rightIndex: luaIndex
- Retours : areas: table<uiBoundsRect>?
- Restrictions : RequiresFontStringTextAccess, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect, SecretWhenAnchoringSecret

### `CanNonSpaceWrap() -> wrap`
- Statut : **verifie en jeu : present**
- Retours : wrap: bool

### `CanWordWrap() -> wrap`
- Statut : **verifie en jeu : present**
- Retours : wrap: bool

### `ClearAlphaGradient()`
- Statut : **verifie en jeu : present**

### `ClearText()`
- Statut : **verifie en jeu : present**
- Role : Sets text to an empty string and removes the Text secret aspect.
- Usage dans l'UI Blizzard : 2 appels (PlayerSpells, UIPanels_Game)
- Restrictions : ChecksForbiddenAspects

### `FindCharacterIndexAtCoordinate(x, y) -> characterIndex, inside`
- Statut : **verifie en jeu : present**
- Arguments : x: uiUnit; y: uiUnit
- Retours : characterIndex: luaIndex; inside: bool
- Restrictions : MayReturnNothing, RequiresFontStringTextAccess, SecretArguments=AllowedWhenUntainted, SecretReturnsForAspect, SecretWhenAnchoringSecret

### `GetAlphaGradient() -> start, length`
- Statut : **verifie en jeu : present**
- Retours : start: number; length: number

### `GetFieldSize() -> fieldSize`
- Statut : **verifie en jeu : present**
- Retours : fieldSize: number

### `GetFont() -> fontFile, fontHeight, flags`
- Statut : **verifie en jeu : present**
- Retours : fontFile: FontAsset?; fontHeight: uiUnit; flags: TBFFlags

### `GetFontHeight(calculated) -> height`
- Statut : **verifie en jeu : present**
- Arguments : calculated: bool = True
- Retours : height: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetIndentedWordWrap() -> wrap`
- Statut : **verifie en jeu : present**
- Retours : wrap: bool

### `GetJustifyH() -> justifyH`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIWidgets)
- Retours : justifyH: JustifyHorizontal

### `GetJustifyV() -> justifyV`
- Statut : **verifie en jeu : present**
- Retours : justifyV: JustifyVertical

### `GetLineHeight() -> lineHeight`
- Statut : **verifie en jeu : present**
- Retours : lineHeight: uiUnit

### `GetMaxLines() -> maxLines`
- Statut : **verifie en jeu : present**
- Retours : maxLines: number

### `GetNumLines() -> numLines`
- Statut : **verifie en jeu : present**
- Retours : numLines: number
- Restrictions : SecretWhenAnchoringSecret

### `GetRotation() -> radians`
- Statut : **verifie en jeu : present**
- Retours : radians: number

### `GetScaleAnimationMode() -> scaleAnimationMode`
- Statut : **verifie en jeu : present**
- Retours : scaleAnimationMode: FontStringScaleAnimationMode

### `GetShadowColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number

### `GetShadowOffset() -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Retours : offsetX: number; offsetY: number

### `GetSmoothScaling() -> smoothScaling`
- Statut : **verifie en jeu : present**
- Retours : smoothScaling: bool

### `GetSpacing() -> spacing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : spacing: uiUnit

### `GetStringHeight() -> height`
- Statut : **verifie en jeu : present**
- Retours : height: uiUnit
- Restrictions : SecretWhenAnchoringSecret

### `GetStringWidth() -> width`
- Statut : **verifie en jeu : present**
- Retours : width: uiUnit
- Restrictions : SecretWhenAnchoringSecret

### `GetText() -> text`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 24 appels (GroupFinder, Communities, UIPanels_Game)
- Retours : text: cstring
- Restrictions : SecretReturnsForAspect

### `GetTextColor() -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Retours : colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : MayReturnNothing, SecretReturnsForAspect

### `GetTextScale() -> textScale`
- Statut : **verifie en jeu : present**
- Retours : textScale: number

### `GetUnboundedStringWidth() -> width`
- Statut : **verifie en jeu : present**
- Retours : width: uiUnit
- Restrictions : SecretWhenAnchoringSecret

### `GetUnboundedStringWidthForText(text) -> width`
- Statut : **verifie en jeu : present**
- Arguments : text: cstring
- Retours : width: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretWhenAnchoringSecret

### `GetWrappedWidth() -> width`
- Statut : **verifie en jeu : present**
- Retours : width: uiUnit
- Restrictions : SecretWhenAnchoringSecret

### `IsTruncated() -> isTruncated`
- Statut : **verifie en jeu : present**
- Retours : isTruncated: bool
- Restrictions : SecretWhenAnchoringSecret

### `OnColorsUpdated()`
- Statut : **verifie en jeu : present**

### `SetAlphaGradient(start, length) -> isWithinText`
- Statut : **verifie en jeu : present**
- Arguments : start: number; length: number
- Retours : isWithinText: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetDesaturateEmbeddedTextures(desaturate)`
- Statut : **verifie en jeu : present**
- Arguments : desaturate: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFixedColor(fixedColor)`
- Statut : **verifie en jeu : present**
- Arguments : fixedColor: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFont(fontFile, fontHeight, flags) -> success`
- Statut : **verifie en jeu : present**
- Arguments : fontFile: FontAsset; fontHeight: uiFontHeight; flags: TBFFlags?
- Retours : success: bool
- Restrictions : RequiresValidFontAsset, RequiresValidFontHeight, SecretArguments=AllowedWhenUntainted

### `SetFontHeight(height)`
- Statut : **verifie en jeu : present**
- Arguments : height: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFormattedText(text)`
- Statut : **verifie en jeu : present**
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetIndentedWordWrap(wrap)`
- Statut : **verifie en jeu : present**
- Arguments : wrap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyH(justifyH)`
- Statut : **verifie en jeu : present**
- Arguments : justifyH: JustifyHorizontal
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyV(justifyV)`
- Statut : **verifie en jeu : present**
- Arguments : justifyV: JustifyVertical
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxLines(maxLines)`
- Statut : **verifie en jeu : present**
- Arguments : maxLines: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetNonSpaceWrap(wrap)`
- Statut : **verifie en jeu : present**
- Arguments : wrap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetRotation(radians)`
- Statut : **verifie en jeu : present**
- Arguments : radians: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetScaleAnimationMode(scaleAnimationMode)`
- Statut : **verifie en jeu : present**
- Arguments : scaleAnimationMode: FontStringScaleAnimationMode
- Restrictions : SecretArguments=NotAllowed

### `SetShadowColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowOffset(offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : offsetX: number; offsetY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSmoothScaling(smoothScaling)`
- Statut : **verifie en jeu : present**
- Arguments : smoothScaling: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpacing(spacing)`
- Statut : **verifie en jeu : present**
- Arguments : spacing: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetText(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : text: cstring = 
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetTextColor(colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetTextHeight(height)`
- Statut : **verifie en jeu : present**
- Arguments : height: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextScale(textScale)`
- Statut : **verifie en jeu : present**
- Arguments : textScale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetTextToFit(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (ProfessionsTemplates)
- Arguments : text: cstring = 
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

### `SetWordWrap(wrap)`
- Statut : **verifie en jeu : present**
- Arguments : wrap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

