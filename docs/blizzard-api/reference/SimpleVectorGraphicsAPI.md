---
title: Ref API - SimpleVectorGraphicsAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleVectorGraphicsAPI` (fonctions globales) : 4 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `ClearSVG()`
- Statut : **verifie en jeu : present**

### `GetSVGFileID() -> svgFile`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : svgFile: fileID

### `HasSVG() -> hasSVG`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Retours : hasSVG: bool

### `SetSVG(svgAsset) -> success`
- Statut : **verifie en jeu : present**
- Arguments : svgAsset: FileAsset
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

