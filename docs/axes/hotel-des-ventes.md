---
title: Axe - Hotel des ventes et Auctionator
type: note
tags:
- axe
- hotel-des-ventes
- auctionator
permalink: temperedworks/axes/hotel-des-ventes
---

# Hotel des ventes (AH) et donnees Auctionator

Module unique `AuctionHouse` (`Modules/AuctionHouse.lua`, 40 l.) fait de **trois parties** a interrupteur propre, plus des modules lies. Detail : [[modules/auction-house]].

- **Shopping list** (`AuctionList.lua`) : onglet des materiaux manquants (Chercher / Acheter / Confirmer par objet) ; si un marchand vend moins cher, l'achat est refuse et le marchand indique (waypoint).
- **To sell** (`AuctionSellList.lua`) : onglet des objets vendables des sacs (commodites et equipement), comparaison HV (apres commission) vs marchand ; scan du vrai prix le plus bas, un objet a la fois, avec limitation de debit.
- **Quick sale** (`AuctionSell.lua`) : panneau a cote de l'onglet Vendre du jeu, previsualise la vente au prix actuel (sans jamais sous-couper).
- **Scan bar, barre de progression du scan** (`AuctionScan.lua`, activee par defaut) : jauge-loupe au-dessus de la fenetre qui suit les scans complets/rapides d'Auctionator (bus d'evenements d'Auctionator), temps estime d'apres les scans passes.
- **Price tooltips** (`PriceTip.lua`, partie du module Tooltip) : prix HV (estimation Auctionator), prix marchand, meilleur choix apres commission.

Donnees : prix via **Auctionator** (`Craft/Prices.lua`) ; Auctionator garde son historique pour lui, seule l'estimation courante est lisible. Sans Auctionator tout marche sauf les couts (le prix marchand reste). Achat : `StartCommoditiesPurchase` est protegee -> deux clics dans la meme fenetre ([[blizzard-api/auth-et-limites]]).
