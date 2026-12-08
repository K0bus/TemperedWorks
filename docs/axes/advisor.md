---
title: Axe - Conseiller (Advisor)
type: note
tags:
- axe
- advisor
permalink: temperedworks/axes/advisor
---

# Conseiller / Advisor

Fenetre a onglets (`UI/AdvisorView.lua`, `/tw advice`) + widget et toasts du module `Advisor` (`Modules/Advisor.lua`, 520 l.). Les decisions sont des **fonctions pures sur des donnees simples** (testees hors jeu) ; des "gatherers" lisent le jeu.

## Decisions du module Advisor
craft (quoi fabriquer maintenant), profit (toast de rentabilite, Auctionator), sell (equipement a vendre chez un marchand, necessite Gear), chores (reparation, sacs pleins, courrier, quetes a rendre), leveling (zone adaptee, donjon avec ameliorations).

## Fenetre Advisor : six onglets
Home, Leveling, Professions, Equipment, Journal, Crates (`UI/AdvisorView.lua`). Detail de chaque onglet et sous-module : [[advisor/index]] ([[advisor/accueil]], [[advisor/leveling]], [[advisor/professions]], [[advisor/equipement]], [[advisor/journal]], [[advisor/caisses]]) ; decisions du module : [[advisor/module-advisor]] ; [[advisor/instructeur-de-classe]].

Groupe de la barre laterale des reglages : "Advisor and guides" (Advisor, Journal, Guide, Profession guide, Class trainer).

A venir (valide 2026-12-08) : **etat des alts** (etat de chaque personnage, materiaux manquants), annonce "lot suivant" dans [[projet/ROADMAP]].
