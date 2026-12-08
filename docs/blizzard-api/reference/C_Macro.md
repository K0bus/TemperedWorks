---
title: Ref API - C_Macro
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UIMacros` (namespace `C_Macro`) : 4 fonctions, 1 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Macro.GetMacroName(macroId) -> name`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (MacroUI)
- Arguments : macroId: luaIndex
- Retours : name: cstring?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Macro.GetSelectedMacroIcon(macroId) -> textureNum`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MacroUI)
- Arguments : macroId: luaIndex
- Retours : textureNum: fileID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_Macro.RunMacroText(text, button)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : text: cstring; button: cstring
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_Macro.SetMacroExecuteLineCallback(cb)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : cb: MacroExecuteLineCallback
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `UPDATE_MACROS`
- Arguments : aucun documente

## Types

### `MacroExecuteLineCallback` (CallbackType)

