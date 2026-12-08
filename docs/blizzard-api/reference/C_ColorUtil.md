---
title: Ref API - C_ColorUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ColorUtil` (namespace `C_ColorUtil`) : 7 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ColorUtil.ConvertHSLToHSV(hslH, hslS, hslL) -> hsvH, hsvS, hsvV`
- Statut : **verifie en jeu : present**
- Role : Converts an unpacked HSL color to HSV.
- Arguments : hslH: number; hslS: number; hslL: number
- Retours : hsvH: number; hsvS: number; hsvV: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorUtil.ConvertHSVToHSL(hsvH, hsvS, hsvV) -> hslH, hslS, hslL`
- Statut : **verifie en jeu : present**
- Role : Converts an unpacked HSV color to HSL.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : hsvH: number; hsvS: number; hsvV: number
- Retours : hslH: number; hslS: number; hslL: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorUtil.ConvertHSVToRGB(hsvH, hsvS, hsvV) -> rgbR, rgbG, rgbB`
- Statut : **verifie en jeu : present**
- Role : Converts an unpacked HSV color to RGB.
- Arguments : hsvH: number; hsvS: number; hsvV: number
- Retours : rgbR: number; rgbG: number; rgbB: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorUtil.ConvertRGBToHSV(rgbR, rgbG, rgbB) -> hsvH, hsvS, hsvV`
- Statut : **verifie en jeu : present**
- Role : Converts an unpacked RGB color to HSV. For achromatic inputs, the returned hue will be -1.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : rgbR: number; rgbG: number; rgbB: number
- Retours : hsvH: number; hsvS: number; hsvV: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ColorUtil.GenerateTextColorCode(color) -> textColorCode`
- Statut : **verifie en jeu : present**
- Role : Generates a hex color code suitable for use in text color code markup.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : color: colorRGB
- Retours : textColorCode: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ColorUtil.WrapTextInColor(text, color) -> coloredText`
- Statut : **verifie en jeu : present**
- Role : Wraps a given string with color code markup.
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase)
- Arguments : text: cstring; color: colorRGB
- Retours : coloredText: string
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ColorUtil.WrapTextInColorCode(text, textColorCode) -> coloredText`
- Statut : **verifie en jeu : present**
- Role : Wraps a given string with color code markup.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : text: cstring; textColorCode: cstring
- Retours : coloredText: string
- Restrictions : SecretArguments=AllowedWhenTainted

