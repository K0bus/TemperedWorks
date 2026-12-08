---
title: Integrations externes
type: note
tags:
- projet
- integrations
permalink: temperedworks/projet/integrations
---

# Integrations (toutes optionnelles, lecture seule)

| Addon | Usage | Sans lui |
|---|---|---|
| **Auctionator** | prix, bus d'evenements de scan, estimations | tout marche sauf couts/prix HV |
| **Questie** (`LibQuestieDB`) | quetes par zone, sources de recettes, PNJ et positions, XP de quete | pas de compteurs de quetes |
| **TomTom** | points de depart de Navigation, skin de fleche | waypoint natif (`C_Map.SetUserWaypoint`) |
| **Pawn** | comparaison d'equipement (Gear) | score de stats interne (`GearScore`) |
| **GatherMate2** | recoupement des zones de collecte (donnees, pas en execution) | - |
| **Bagnon** | reference d'audit des sacs (pas une dependance) | - |

Conflits : desactiver `NaowhForever_Professions`. Pas de dependance externe (Ace3, LibDBIcon...). Voir [[axes/hotel-des-ventes]], [[axes/guides-questie]], [[modules/navigation]].
