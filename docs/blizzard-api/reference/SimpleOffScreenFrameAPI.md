---
title: Ref API - SimpleOffScreenFrameAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleOffScreenFrameAPI` (fonctions globales) : 8 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ApplySnapshot(texture, snapshotID) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : texture: SimpleTexture; snapshotID: number
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `Flush()`
- Statut : **en jeu : ABSENT** (la doc le liste)

### `GetMaxSnapshots() -> maxSnapshots`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : maxSnapshots: number

### `IsSnapshotValid(snapshotID) -> isValid`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : snapshotID: number
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetMaxSnapshots(maxSnapshots)`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Arguments : maxSnapshots: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `TakeSnapshot() -> snapshotID`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : snapshotID: number?

### `TestPrintToFile(snapshotID, filename) -> success`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Unavailable in public builds
- Arguments : snapshotID: number; filename: cstring
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `UsesNPOT() -> usesNPOT`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : usesNPOT: bool?

