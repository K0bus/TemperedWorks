---
title: Ref API - C_XMLUtil
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `XMLUtil` (namespace `C_XMLUtil`) : 2 fonctions, 0 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_XMLUtil.GetTemplateInfo(name) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 28 appels (SharedXML, UIPanels_Game, PagedContent)
- Arguments : name: cstring
- Retours : info: XMLTemplateInfo
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `C_XMLUtil.GetTemplates() -> templates`
- Statut : **verifie en jeu : present**
- Retours : templates: table<XMLTemplateListInfo>

## Types

### `XMLTemplateInfo` (Structure)
- Champs : type: cstring; width: number; height: number; keyValues: table<XMLTemplateKeyValue>; inherits: cstring?; sourceLocation: string

### `XMLTemplateKeyValue` (Structure)
- Champs : key: cstring; keyType: cstring; type: cstring; value: cstring

### `XMLTemplateListInfo` (Structure)
- Champs : name: cstring; type: cstring

