---
title: Ref API - Font
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Font` (fonctions globales) : 3 fonctions, 0 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CreateFontFamily(name, members) -> fontFamily`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring; members: table<CreateFontFamilyMemberInfo>
- Retours : fontFamily: SimpleFont
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFontInfo(fontObject) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (FriendsFrame, AccessibilityTemplates)
- Arguments : fontObject: SimpleFont
- Retours : info: FontScriptInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFonts() -> fontNames`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (AccessibilityTemplates)
- Retours : fontNames: table<cstring>

## Types

### `CreateFontFamilyMemberInfo` (Structure)
- Champs : alphabet: FontAlphabet; file: cstring; height: uiFontHeight; flags: TBFFlags

### `FontScriptInfo` (Structure)
- Champs : color: colorRGBA; height: number; outline: string; shadow: FontScriptShadowInfo?; fontObject: SimpleFont; canBeUserScaled: bool

### `FontScriptShadowInfo` (Structure)
- Champs : color: colorRGBA; x: number; y: number

