---
title: Metiers - liste d'achats
type: note
tags:
- metiers
- achats
permalink: temperedworks/metiers/liste-d-achats
---

# Liste d'achats

- **`Craft/Plan.lua`** (85 l.) : plan d'achats = recettes mises en file ("Add to list"). Reactifs **photographies a l'ajout** (schemas lisibles seulement fenetre du metier ouverte).
- **`ShoppingList.lua`** (292 l.) : aides reactifs/prix partagees par l'editeur de route, la fenetre de craft et le plan.
- **`UI/Craft/ShoppingTab.lua`** (98 l.) : onglet "Liste d'achats" : recettes en file (nombre de crafts editable) + panneau total materiaux/cout.
- **Envoi d'une route** : un clic dans le pied de la route met ses crafts restants en file (renvoyer remplace).
- **Hotel des ventes** : l'onglet "Shopping list" (`Modules/AuctionList.lua`, partie du module AuctionHouse) liste les materiaux manquants avec Chercher / Acheter / Confirmer ; si un marchand vend moins cher l'achat est refuse et le marchand est montre ([[modules/auction-house]]).

Voir [[metiers/index]].
