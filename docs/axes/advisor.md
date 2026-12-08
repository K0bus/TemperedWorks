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

## Onglets / contenus (fichiers)
- **Accueil** (`UI/HomeView.lua`) : cartes "Ou aller", etc. - voir [[axes/guides-questie]]
- **Leveling** (`UI/LevelingView.lua`, `Data/Leveling*.lua`) : guide par zone, recap de niveau (quetes en cours + XP restante) - [[axes/guides-questie]]
- **Equipement** (`UI/EquipmentView.lua`, `Data/Equipment*.lua`, `Modules/Gear.lua`) : arbre de menu (Recap, Ameliorations, Guide set 0.5)
- **Journal** (`UI/JournalView.lua`) : donjons/raids, boss, butin, quetes - [[modules/journal]]
- **Caisses** (`UI/CratesView.lua`, `Data/SupplyCrates*.lua`) : caisses de ravitaillement, cout par faveur (donnees ecrites a la main d'apres Wowhead Forever)
- **Guides** (guide de metier `Modules/ProfGuide.lua`, instructeur de classe `Modules/ClassTrainer.lua`)

Groupe de la barre laterale des reglages : "Advisor and guides" (Advisor, Journal, Guide, Profession guide, Class trainer).

A venir (valide 2026-12-08) : **etat des alts** (etat de chaque personnage, materiaux manquants), annonce "lot suivant" dans [[projet/ROADMAP]].
