---
title: Advisor - vue d'ensemble
type: note
tags:
- advisor
- index
permalink: temperedworks/advisor/index
---

# Advisor / Conseiller : vue d'ensemble

Deux choses distinctes :
1. le **module Advisor** (`Modules/Advisor.lua`) : decisions + widget a l'ecran + toasts (optionnel) ;
2. la **fenetre Advisor** (`UI/AdvisorView.lua`, 62 l. ; `/tw advice`, menu de la minimap) : sept onglets (dont Class guide, [[advisor/guides-de-classe]]), chacun sa vue. Le widget est optionnel, la fenetre non.

| Onglet | Vue | Sous-module / donnees | Note |
|---|---|---|---|
| Home | `UI/HomeView.lua` | Advisor, Guide, caisses | [[advisor/accueil]] |
| Leveling | `UI/LevelingView.lua` | `Modules/Guide.lua`, `Data/Leveling*.lua`, Questie | [[advisor/leveling]] |
| Professions | `UI/ProfsView.lua` | `Data/ProfRoutes.lua`, `ProfGuides.lua` | [[advisor/professions]] |
| Equipment | `UI/EquipmentView.lua` (+ `RecapView`, `GearView`) | `Modules/Gear.lua`, `GearScore.lua`, `Data/Equipment*.lua` | [[advisor/equipement]] |
| Journal | `UI/JournalView.lua` (+ `JournalPages`) | `Modules/Journal*.lua`, `TemperedWorks_Journal` | [[advisor/journal]] |
| Crates | `UI/CratesView.lua` | `Data/SupplyCrates*.lua`, `A.CrateEval` | [[advisor/caisses]] |
| Class guide | `UI/ClassGuideView.lua`, `Modules/ClassGuide.lua` | `Data/ClassGuides/*.lua` (Method), `Tier0.lua` | [[advisor/guides-de-classe]] |

Autres sous-modules rattaches (categorie `advisor` de la barre laterale) : **Advisor**, **Journal**, **Guide**, **Profession guide**, **Class trainer** ([[advisor/instructeur-de-classe]]). Decisions : [[advisor/module-advisor]].

Conventions communes : les **faits** sont ecrits a la main d'apres les guides Forever (`Data/*.lua`, "not read from the game", fichiers editables) ; les **textes** sont dans des fichiers a part (`Data/LevelingGuide.lua`, `EquipmentText.lua`, `ProfGuides.lua`, `SupplyCratesGuide.lua`) avec l'anglais comme cle et le francais dans `Locales/frFR.lua`. Les noms de zones, donjons, objets viennent du jeu (localises).

Axe : [[axes/advisor]]. Guides bases sur Questie : [[axes/guides-questie]].
