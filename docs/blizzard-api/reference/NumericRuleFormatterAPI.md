---
title: Ref API - NumericRuleFormatterAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `NumericRuleFormatterAPI` (fonctions globales) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddBreakpoint(breakpoint)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Adds a new breakpoint to the formatter.
- Arguments : breakpoint: NumericRuleFormatBreakpoint
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ClearBreakpoints()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Removes all configured breakpoints from the formatter.

### `Copy() -> copy`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a new copy of this formatter.
- Retours : copy: NumericRuleFormatter
- Restrictions : ReturnsNeverSecret

### `GetBreakpoints() -> breakpoints`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns a list of all configured breakpoints on this formatter.
- Retours : breakpoints: table<NumericRuleFormatBreakpoint>

### `SetBreakpoints(breakpoints)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Replaces all breakpoints on the formatter.
- Arguments : breakpoints: table<NumericRuleFormatBreakpoint>
- Restrictions : SecretArguments=AllowedWhenUntainted

