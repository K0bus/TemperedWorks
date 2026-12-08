---
title: Ref API - C_AddOnProfiler
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AddOnProfiler` (namespace `C_AddOnProfiler`) : 10 fonctions, 0 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AddOnProfiler.AddMeasuredCallEvent(name)`
- Statut : **verifie en jeu : present**
- Role : Adds a measured event to any ongoing measured calls. If no such calls are currently taking place, this function does nothing.
- Arguments : name: stringView
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.AddPerformanceMessageShown(msg)`
- Statut : **verifie en jeu : present**
- Role : Internal API for telemetry.
- Usage dans l'UI Blizzard : 1 appels (AddOnPerformance)
- Arguments : msg: AddOnPerformanceMessage
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.CheckForPerformanceMessage() -> msg`
- Statut : **verifie en jeu : present**
- Role : Optimized check for determining if AddOns are severely impacting UI performance.
- Usage dans l'UI Blizzard : 1 appels (AddOnPerformance)
- Retours : msg: AddOnPerformanceMessage
- Restrictions : MayReturnNothing

### `C_AddOnProfiler.GetAddOnMetric(name, metric) -> result`
- Statut : **verifie en jeu : present**
- Role : Gets an AddOn profiler value - all times returned are in milliseconds.
- Usage dans l'UI Blizzard : 1 appels (AddOnList)
- Arguments : name: cstring; metric: AddOnProfilerMetric
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.GetApplicationMetric(metric) -> result`
- Statut : **verifie en jeu : present**
- Role : Overall profiling data for the entire application (not just the UI)
- Usage dans l'UI Blizzard : 2 appels (AddOnList)
- Arguments : metric: AddOnProfilerMetric
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.GetOverallMetric(metric) -> result`
- Statut : **verifie en jeu : present**
- Role : Overall profiling data for all addons
- Usage dans l'UI Blizzard : 2 appels (AddOnList)
- Arguments : metric: AddOnProfilerMetric
- Retours : result: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.GetTicksPerSecond() -> frequency`
- Statut : **verifie en jeu : present**
- Role : Returns the number of profiling clock ticks that occur within a single real-time second.
- Retours : frequency: BigInteger

### `C_AddOnProfiler.GetTopKAddOnsForMetric(metric, k) -> results`
- Statut : **verifie en jeu : present**
- Role : Gets top K AddOns for a given metric.
- Usage dans l'UI Blizzard : 1 appels (PerformanceBar)
- Arguments : metric: AddOnProfilerMetric; k: number
- Retours : results: table<AddOnProfilerResult>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AddOnProfiler.IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Role : AddOn profiler will be enabled for all users, but this will return false if it ever isn't
- Usage dans l'UI Blizzard : 3 appels (AddOnList, PerformanceBar)
- Retours : enabled: bool

### `C_AddOnProfiler.MeasureCall(func, arguments) -> results, returns`
- Statut : **verifie en jeu : present**
- Role : Performs a profiled measurement of a single function call with any supplied arguments.
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : func: LuaValueVariant; arguments: LuaValueVariant
- Retours : results: AddOnProfilerCallResults; returns: LuaValueVariant
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `AddOnPerformanceMessage` (Structure)
- Champs : type: AddOnPerformanceMessageType; metric: AddOnProfilerMetric; addOnName: string?; metricValue: number; thresholdValue: number

### `AddOnProfilerCallEvent` (Structure)
- Champs : name: string; allocatedBytes: BigUInteger; deallocatedBytes: BigUInteger; elapsedMilliseconds: number; elapsedTicks: BigInteger

### `AddOnProfilerCallResults` (Structure)
- Champs : elapsedMilliseconds: number; elapsedTicks: BigInteger; allocatedBytes: BigUInteger; deallocatedBytes: BigUInteger; events: table<AddOnProfilerCallEvent>

### `AddOnProfilerResult` (Structure)
- Champs : addOnName: cstring; metricValue: number

