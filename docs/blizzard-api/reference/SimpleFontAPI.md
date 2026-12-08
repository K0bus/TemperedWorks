---
title: Ref API - SimpleFontAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleFontAPI` (fonctions globales) : 24 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CopyFontObject(sourceFont)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : sourceFont: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAlpha() -> alpha`
- Statut : **verifie en jeu : present**
- Retours : alpha: SingleColorValue

### `GetFont() -> fontFile, height, flags`
- Statut : **verifie en jeu : present**
- Retours : fontFile: cstring; height: uiFontHeight; flags: TBFFlags

### `GetFontHeight() -> height`
- Statut : **verifie en jeu : present**
- Role : Return is either in uiUnits or internal height due to fixedHeight.
- Retours : height: number

### `GetFontObject() -> font`
- Statut : **verifie en jeu : present**
- Retours : font: SimpleFont

### `GetFontObjectForAlphabet(alphabet) -> font`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : alphabet: FontAlphabet
- Retours : font: SimpleFont
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetIndentedWordWrap() -> wordWrap`
- Statut : **verifie en jeu : present**
- Retours : wordWrap: bool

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

### `SetAlpha(alpha)`
- Statut : **verifie en jeu : present**
- Arguments : alpha: SingleColorValue
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFont(fontFile, height, flags)`
- Statut : **verifie en jeu : present**
- Arguments : fontFile: cstring; height: uiFontHeight; flags: TBFFlags
- Restrictions : RequiresValidFontAsset, RequiresValidFontHeight, SecretArguments=AllowedWhenUntainted

### `SetFontHeight(height)`
- Statut : **verifie en jeu : present**
- Role : Preserves all flags, does correct height conversion due to fixedHeight.
- Arguments : height: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetFontObject(font)`
- Statut : **verifie en jeu : present**
- Arguments : font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIndentedWordWrap(wordWrap)`
- Statut : **verifie en jeu : present**
- Arguments : wordWrap: bool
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

