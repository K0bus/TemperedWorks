---
title: Ref API - string
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `LuaStringExtensions` (namespace `string`) : 6 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `string.ltrim(str, characters) -> trimmed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a string with all bytes in the specified character set removed from the start.
- Arguments : str: stringView; characters: stringView =  \r\n\t
- Retours : trimmed: stringView
- Restrictions : SecretArguments=AllowedWhenUntainted

### `string.rtrim(str, characters) -> trimmed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a string with all bytes in the specified character set removed from the end.
- Arguments : str: stringView; characters: stringView =  \r\n\t
- Retours : trimmed: stringView
- Restrictions : SecretArguments=AllowedWhenUntainted

### `string.contains(str, substring) -> contains`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if a string contains the specified literal substring.
- Arguments : str: stringView; substring: stringView
- Retours : contains: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `string.endswith(str, suffix) -> endsWith`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if a string ends with the specified suffix.
- Arguments : str: stringView; suffix: stringView
- Retours : endsWith: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `string.startswith(str, prefix) -> startsWith`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if a string starts with the specified prefix.
- Arguments : str: stringView; prefix: stringView
- Retours : startsWith: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `string.trim(str, characters) -> trimmed`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a string with all bytes in the specified character set removed from both ends.
- Arguments : str: stringView; characters: stringView =  \r\n\t
- Retours : trimmed: stringView
- Restrictions : SecretArguments=AllowedWhenUntainted

