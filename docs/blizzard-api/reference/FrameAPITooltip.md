---
title: Ref API - FrameAPITooltip
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPITooltip` (fonctions globales) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddFontStrings(leftFontString, rightFontString)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : leftFontString: SimpleFontString; rightFontString: SimpleFontString
- Restrictions : CheckAllowChangeParent, ChecksForbiddenAspects, SecretArguments=AllowedWhenUntainted

### `ClearPadding()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Set all padding values to 0.0 and remove the Padding SecretAspect.

### `GetLeftLine(line) -> leftFontString`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : line: luaIndex
- Retours : leftFontString: SimpleFontString
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetMinimumWidth() -> width, forced`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 1 appels (Menu)
- Retours : width: number; forced: bool
- Restrictions : SecretReturnsForAspect

### `GetPadding() -> right, bottom, left, top`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 6 appels (SharedXML, Menu)
- Retours : right: number; bottom: number; left: number; top: number
- Restrictions : SecretReturnsForAspect

### `GetRightLine(line) -> rightFontString`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : line: luaIndex
- Retours : rightFontString: SimpleFontString
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMinimumWidth(width, force)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : width: number; force: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetPadding(right, bottom, left, top)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : right: number; bottom: number; left: number?; top: number?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretArgumentsAddAspect

### `SetText(text, colorR, colorG, colorB, alpha, wrap)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UIWidgets)
- Arguments : text: cstring; colorR: number; colorG: number; colorB: number; alpha: number = 1; wrap: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted, SecretArgumentsAddAspect

