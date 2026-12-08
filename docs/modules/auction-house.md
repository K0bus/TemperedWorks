---
title: Module - AuctionHouse
type: note
tags:
- module
- hotel-des-ventes
permalink: temperedworks/modules/auction-house
---

# Module AuctionHouse

`Modules/AuctionHouse.lua` (40 l.) ne contient que l'enregistrement : trois parties obtenues par `AH:Part(key)` (evenements, ticker et reglages comme un module, actives seulement si le module **et** l'interrupteur sont actifs).

| Partie | Fichier | Defaut |
|---|---|---|
| Shopping list tab | `AuctionList.lua` (388 l.) | activee |
| To sell tab | `AuctionSellList.lua` (365 l.) | desactivee |
| Quick sale panel | `AuctionSell.lua` (128 l.) | desactivee |
| Scan progress bar | `AuctionScan.lua` (231 l.) | activee |

- Historique : trois modules (`AuctionList`, `AuctionSellList`, `AuctionSell`) fusionnes en un (migration 8 de `Migrations.lua`, v1.130.0). Duree de vente et gain minimum sont partages.
- Achat de commodites : devis puis confirmation (2 clics) car `StartCommoditiesPurchase` est protegee.
- Scan "A vendre" : un objet a la fois, delai 2 s sans reponse, reprise des que le jeu dit "pret" ; lecture des sacs un conteneur par image derriere un loader (comme le tri des sacs).
- Faits API associes : [[blizzard-api/auth-et-limites]]. Axe : [[axes/hotel-des-ventes]].
- **Non verifie en jeu** (CHANGELOG) : `C_AuctionHouse.SendBrowseQuery`/`GetBrowseResults`, `PostCommodity`, `CalculateCommodityDeposit`, `PostItem`, `GetItemCommodityStatus` pour l'equipement sur ce client.
