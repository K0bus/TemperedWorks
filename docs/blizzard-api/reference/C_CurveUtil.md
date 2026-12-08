---
title: Ref API - C_CurveUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `CurveUtil` (namespace `C_CurveUtil`) : 5 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_CurveUtil.CreateColorCurve() -> curve`
- Statut : **verifie en jeu : present**
- Role : Returns a new color curve object with no assigned points.
- Retours : curve: LuaColorCurveObject

### `C_CurveUtil.CreateCurve() -> curve`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns a new curve object with no assigned points.
- Usage dans l'UI Blizzard : 8 appels (SharedXMLBase, EncounterTimeline, AuraContainer)
- Retours : curve: LuaCurveObject

### `C_CurveUtil.EvaluateColorFromBoolean(boolean, valueIfTrue, valueIfFalse) -> value`
- Statut : **verifie en jeu : present**
- Role : Evaluates a potentially-secret boolean value and returns a color.
- Arguments : boolean: bool; valueIfTrue: colorRGBA; valueIfFalse: colorRGBA
- Retours : value: colorRGBA
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_CurveUtil.EvaluateColorValueFromBoolean(boolean, valueIfTrue, valueIfFalse) -> value`
- Statut : **verifie en jeu : present**
- Role : Evaluates a potentially-secret boolean value and returns a single color component (eg. alpha).
- Arguments : boolean: bool; valueIfTrue: SingleColorValue; valueIfFalse: SingleColorValue
- Retours : value: SingleColorValue
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_CurveUtil.EvaluateGameCurve(curveID, x) -> y`
- Statut : **verifie en jeu : present**
- Arguments : curveID: number; x: number
- Retours : y: number
- Restrictions : SecretArguments=AllowedWhenUntainted

