---
title: Ref API - C_AutoComplete
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AutoComplete` (namespace `C_AutoComplete`) : 4 fonctions, 0 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AutoComplete.GetAutoCompletePresenceID(name) -> presenceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, DeprecatedAutoComplete)
- Arguments : name: cstring
- Retours : presenceID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AutoComplete.GetAutoCompleteRealms() -> realms`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedAutoComplete, AutoComplete)
- Retours : realms: table<string>

### `C_AutoComplete.GetAutoCompleteResults(name, numResults, cursorPosition, allowFullMatch, includeFlags, excludeFlags) -> results`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrameBase, DeprecatedAutoComplete)
- Arguments : name: cstring; numResults: number; cursorPosition: number; allowFullMatch: bool; includeFlags: number; excludeFlags: number
- Retours : results: table<AutoCompleteResult>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AutoComplete.IsRecognizedName(name, includeFlags, excludeFlags) -> isRecognizedName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (DeprecatedAutoComplete, ChatFrameBase)
- Arguments : name: cstring; includeFlags: number; excludeFlags: number
- Retours : isRecognizedName: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `AutoCompleteResult` (Structure)
- Champs : name: string; priority: AutoCompletePriority; bnetID: number

