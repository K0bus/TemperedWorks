---
title: Advisor - onglet Journal
type: note
tags:
- advisor
- journal
permalink: temperedworks/advisor/journal
---

# Onglet Journal

Detail du module : [[modules/journal]] (`Modules/Journal.lua` 919 l., `JournalBosses.lua` 168 l., `JournalLegacy.lua` 385 l., `UI/JournalView.lua`, `UI/JournalPages.lua` 572 l.).
- `UI/JournalView.lua` possede la barre d'onglets de la fenetre ; `UI/JournalPages.lua` les **deux pages pleine largeur** : **Home** (defis Heritage de donjons, statistiques, hauts faits propres du journal) et **Guides** (chaines de quetes comme l'attunement d'Onyxia avec progression, frise verticale).
- `Modules/JournalBosses.lua` : widget liste des boss dans une instance (marque "tue").
- Donnees : `Data/Legacy.lua` (107 l., guides Wowhead Forever 2026-12 : defis Heritage, raids sortis, chaine d'Onyxia ; titres de quetes donnes par le client) et addon `TemperedWorks_Journal` (instances, boss, bannieres, butin).
- Non verifie en jeu (1.128.0) : toute la mise en page (banniere, cartes de boss, six onglets) et le gain d'equipement sur les objets de donjon.
- Lecteur Heritage = supposition d'API de hauts faits, **non verifie en jeu** ; `/tw journal legacy` sert a diagnostiquer.
Voir [[advisor/index]].
