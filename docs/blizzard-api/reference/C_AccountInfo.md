---
title: Ref API - C_AccountInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `AccountInfo` (namespace `C_AccountInfo`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_AccountInfo.GetIDFromBattleNetAccountGUID(battleNetAccountGUID) -> battleNetAccountID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (UnitPopup)
- Arguments : battleNetAccountGUID: WOWGUID
- Retours : battleNetAccountID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountInfo.IsGUIDBattleNetAccountType(guid) -> isBNet`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ObjectAPI, UnitPopup)
- Arguments : guid: WOWGUID
- Retours : isBNet: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_AccountInfo.IsGUIDRelatedToLocalAccount(guid) -> isLocalUser`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels, UnitPopupShared)
- Arguments : guid: WOWGUID
- Retours : isLocalUser: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

