---
title: Ref API - FrameAPINamePlate
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameAPINamePlate` (fonctions globales) : 6 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanChangeHitTestPoints() -> canChangeHitTestPoints`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns true if this nameplate permits changes to its hit-test points. Updates are normally blocked for tainted code during combat, except on the tick a unit is first assigned or when untainted code updates hit-test points on the same tick.
- Retours : canChangeHitTestPoints: bool

### `ClearAllHitTestPoints()`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Clears the anchor points that determine where the mouse interacts with the nameplate.
- Restrictions : RequiresCanChangeHitTestPoints

### `GetHitTestPoints() -> anchors`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Returns the anchor points that determine where the mouse interacts with the nameplate.
- Retours : anchors: table<AnchorBinding>

### `SetAllHitTestPoints(relativeTo)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the anchor points that determine where the mouse interacts with the nameplate to fully encompass the target region.
- Arguments : relativeTo: ScriptRegion
- Restrictions : RequiresCanChangeHitTestPoints, SecretArguments=AllowedWhenUntainted

### `SetHitTestPoints(anchors)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Sets the anchor points that determine where the mouse interacts with the nameplate.
- Arguments : anchors: table<AnchorBinding>
- Restrictions : RequiresCanChangeHitTestPoints, SecretArguments=AllowedWhenUntainted

### `SetStackingBoundsFrame(frame)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : frame: SimpleFrame
- Restrictions : SecretArguments=AllowedWhenUntainted

