---
title: Ref API - SimpleHTMLAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleHTMLAPI` (fonctions globales) : 23 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetContentHeight() -> height`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : height: uiUnit

### `GetFont(textType) -> fontFile, height, flags`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : fontFile: cstring; height: uiFontHeight; flags: TBFFlags
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetFontObject(textType) -> font`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : font: SimpleFont
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetHyperlinkFormat() -> format`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : format: cstring

### `GetIndentedWordWrap(textType) -> wordWrap`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : wordWrap: bool
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetJustifyH(textType) -> justifyH`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIWidgets)
- Arguments : textType: HTMLTextType
- Retours : justifyH: JustifyHorizontal
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetJustifyV(textType) -> justifyV`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : justifyV: JustifyVertical
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetShadowColor(textType) -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetShadowOffset(textType) -> offsetX, offsetY`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : offsetX: number; offsetY: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetSpacing(textType) -> spacing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : textType: HTMLTextType
- Retours : spacing: uiUnit
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetTextColor(textType) -> colorR, colorG, colorB, colorA`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType
- Retours : colorR: number; colorG: number; colorB: number; colorA: number
- Restrictions : ConstSecretAccessor, SecretArguments=AllowedWhenUntainted

### `GetTextData() -> content`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : content: table<HTMLContentNode>
- Restrictions : SecretReturnsForAspect

### `SetFont(textType, fontFile, height, flags)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; fontFile: cstring; height: uiFontHeight; flags: TBFFlags
- Restrictions : RequiresValidFontAsset, RequiresValidFontHeight, SecretArguments=AllowedWhenUntainted

### `SetFontObject(textType, font)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; font: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetHyperlinkFormat(format)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : format: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetIndentedWordWrap(textType, wordWrap)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; wordWrap: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyH(textType, justifyH)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; justifyH: JustifyHorizontal
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetJustifyV(textType, justifyV)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; justifyV: JustifyVertical
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowColor(textType, colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetShadowOffset(textType, offsetX, offsetY)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; offsetX: number; offsetY: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetSpacing(textType, spacing)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; spacing: uiUnit
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetText(text, ignoreMarkup)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : text: cstring; ignoreMarkup: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetTextColor(textType, colorR, colorG, colorB, a)`
- Statut : **verifie en jeu : present**
- Arguments : textType: HTMLTextType; colorR: number; colorG: number; colorB: number; a: SingleColorValue?
- Restrictions : SecretArguments=AllowedWhenUntainted

