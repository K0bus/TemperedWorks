---
title: Ref API - PerformanceScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `PerformanceScript` (fonctions globales) : 9 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetAddOnCPUUsage(name) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Arguments : name: uiAddon
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetAddOnMemoryUsage(name) -> result`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (PerformanceBar, AddOnList)
- Arguments : name: uiAddon
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetEventCPUUsage() -> call_time, call_count`
- Statut : **verifie en jeu : present**
- Retours : call_time: number; call_count: number

### `GetFrameCPUUsage(frame, includeChildren) -> call_time, call_count`
- Statut : **verifie en jeu : present**
- Arguments : frame: SimpleFrame; includeChildren: bool = False
- Retours : call_time: number; call_count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetFunctionCPUUsage() -> call_time, call_count`
- Statut : **verifie en jeu : present**
- Retours : call_time: number; call_count: number

### `GetScriptCPUUsage() -> result`
- Statut : **verifie en jeu : present**
- Retours : result: number

### `ResetCPUUsage()`
- Statut : **verifie en jeu : present**

### `UpdateAddOnCPUUsage()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks

### `UpdateAddOnMemoryUsage()`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Usage dans l'UI Blizzard : 2 appels (PerformanceBar, AddOnList)

