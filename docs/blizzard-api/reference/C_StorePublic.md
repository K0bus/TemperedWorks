---
title: Ref API - C_StorePublic
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `StorePublic` (namespace `C_StorePublic`) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_StorePublic.DoesGroupHavePurchaseableProducts(groupID) -> hasPurchaseableProducts`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedXML, StoreUI, GlueParent)
- Arguments : groupID: number
- Retours : hasPurchaseableProducts: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StorePublic.EventStoreUISetShown(newShown, contextKey)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StoreUI, CatalogShop)
- Arguments : newShown: bool; contextKey: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_StorePublic.IsEnabled() -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (HousingEventHandler, HouseEditor, GameMenu)
- Retours : enabled: bool

