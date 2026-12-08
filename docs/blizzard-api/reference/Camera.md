---
title: Ref API - Camera
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Camera` (fonctions globales) : 2 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `GetCameraFOVDefaults() -> fieldOfViewDegreesDefault, fieldOfViewDegreesPlayerMin, fieldOfViewDegreesPlayerMax`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : fieldOfViewDegreesDefault: number; fieldOfViewDegreesPlayerMin: number; fieldOfViewDegreesPlayerMax: number

### `GetUICameraInfo(uiCameraID) -> posX, posY, posZ, lookAtX, lookAtY, lookAtZ, animID, animVariation, animFrame, useModelCenter`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (RemixArtifactUI, Collections, SharedXML)
- Arguments : uiCameraID: number
- Retours : posX: number; posY: number; posZ: number; lookAtX: number; lookAtY: number; lookAtZ: number; animID: number; animVariation: number; animFrame: number; useModelCenter: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

