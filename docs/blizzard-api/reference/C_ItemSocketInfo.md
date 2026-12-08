---
title: Ref API - C_ItemSocketInfo
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ItemSocketInfo` (namespace `C_ItemSocketInfo`) : 16 fonctions, 8 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ItemSocketInfo.AcceptSockets()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, ItemSocketingUI)

### `C_ItemSocketInfo.ClickSocketButton(index)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.CloseSocketInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)

### `C_ItemSocketInfo.CompleteSocketing()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)

### `C_ItemSocketInfo.GetCurrUIType() -> uiType`
- Statut : **verifie en jeu : present**
- Retours : uiType: ItemSocketInfoUIType

### `C_ItemSocketInfo.GetExistingSocketInfo(index) -> name, icon, gemMatchesSocket`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Retours : name: string?; icon: fileID?; gemMatchesSocket: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.GetExistingSocketLink(index) -> existingSocketLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Retours : existingSocketLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.GetNewSocketInfo(index) -> name, icon, gemMatchesSocket`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Retours : name: string?; icon: fileID?; gemMatchesSocket: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.GetNewSocketLink(index) -> newSocketLink`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Retours : newSocketLink: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.GetNumSockets() -> numSockets`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Retours : numSockets: number

### `C_ItemSocketInfo.GetSocketItemBoundTradeable() -> socketItemTradeable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Retours : socketItemTradeable: bool

### `C_ItemSocketInfo.GetSocketItemInfo() -> name, icon, quality`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Retours : name: string?; icon: fileID?; quality: ItemQuality

### `C_ItemSocketInfo.GetSocketItemRefundable() -> socketItemRefundable`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Retours : socketItemRefundable: bool

### `C_ItemSocketInfo.GetSocketTypes(index) -> socketType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Arguments : index: luaIndex
- Retours : socketType: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ItemSocketInfo.HasBoundGemProposed() -> hasBoundGemProposed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ItemSocketingUI)
- Retours : hasBoundGemProposed: bool

### `C_ItemSocketInfo.IsArtifactRelicItem(info) -> isArtifactRelicItem`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ArtifactUI, ItemButton, UIPanels_Game)
- Arguments : info: ItemInfo
- Retours : isArtifactRelicItem: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `SOCKET_INFO_ACCEPT`
- Arguments : aucun documente

### `SOCKET_INFO_BIND_CONFIRM`
- Arguments : aucun documente

### `SOCKET_INFO_CLOSE`
- Arguments : aucun documente

### `SOCKET_INFO_FAILURE`
- Arguments : aucun documente

### `SOCKET_INFO_REFUNDABLE_CONFIRM`
- Arguments : aucun documente

### `SOCKET_INFO_SUCCESS`
- Arguments : aucun documente

### `SOCKET_INFO_UI_EVENT_REGISTRATION_UPDATE`
- Arguments : uiType: ItemSocketInfoUIType

### `SOCKET_INFO_UPDATE`
- Arguments : aucun documente

## Types

### `ItemSocketInfoUIType` (Enumeration)
- Valeurs : Default=0

### `SocketInfo` (Structure)
- Champs : name: string?; icon: fileID?; gemMatchesSocket: bool

### `SocketItemInfo` (Structure)
- Champs : name: string?; icon: fileID?; quality: ItemQuality

