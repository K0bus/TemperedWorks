---
title: Ref API - C_UIFileAsset
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `UIFileAssetAPI` (namespace `C_UIFileAsset`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_UIFileAsset.GetFileID(asset) -> assetFileID`
- Statut : **verifie en jeu : present**
- Role : Returns the numeric file ID associated with a file asset.
- Arguments : asset: FileAsset
- Retours : assetFileID: fileID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UIFileAsset.IsKnownFile(asset) -> isValid`
- Statut : **verifie en jeu : present**
- Role : Determines whether a file asset is known to the client, either as a shipped asset or a locally existing loose file.
- Arguments : asset: FileAsset
- Retours : isValid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_UIFileAsset.IsLooseFile(asset) -> isLooseFile`
- Statut : **verifie en jeu : present**
- Role : Determines whether a file asset refers to a known loose (local) file.
- Arguments : asset: FileAsset
- Retours : isLooseFile: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

