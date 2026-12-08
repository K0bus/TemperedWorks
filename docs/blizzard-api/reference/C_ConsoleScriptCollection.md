---
title: Ref API - C_ConsoleScriptCollection
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ConsoleScriptCollection` (namespace `C_ConsoleScriptCollection`) : 4 fonctions, 0 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ConsoleScriptCollection.GetCollectionDataByID(collectionID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : collectionID: number
- Retours : data: ConsoleScriptCollectionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ConsoleScriptCollection.GetCollectionDataByTag(collectionTag) -> data`
- Statut : **verifie en jeu : present**
- Arguments : collectionTag: string
- Retours : data: ConsoleScriptCollectionData?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ConsoleScriptCollection.GetElements(collectionID) -> elementIDs`
- Statut : **verifie en jeu : present**
- Arguments : collectionID: number
- Retours : elementIDs: table<ConsoleScriptCollectionElementData>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ConsoleScriptCollection.GetScriptData(consoleScriptID) -> data`
- Statut : **verifie en jeu : present**
- Arguments : consoleScriptID: number
- Retours : data: ConsoleScriptData
- Restrictions : SecretArguments=AllowedWhenUntainted

## Types

### `ConsoleScriptCollectionData` (Structure)
- Champs : ID: number; name: cstring

### `ConsoleScriptCollectionElementData` (Structure)
- Champs : collectionID: number?; consoleScriptID: number?

### `ConsoleScriptData` (Structure)
- Champs : ID: number; name: cstring; help: cstring; script: cstring; params: cstring; isLuaScript: bool

### `ConsoleScriptParameter` (Structure)
- Champs : name: string; description: string

