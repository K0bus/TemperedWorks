---
title: Advisor - onglet Leveling et module Guide
type: note
tags:
- advisor
- leveling
- questie
permalink: temperedworks/advisor/leveling
---

# Leveling 1-60 (onglet Leveling + module Guide)

- **`UI/LevelingView.lua`** (749 l.) : cinq sous-onglets, chacun une page de cartes defilantes : **Now** (ou monter maintenant, zones et donjons vivants avec bouton carte), **Zones** (route par niveau de votre faction puis zones communes, ligne de votre niveau allumee), **Dungeons** (tous les donjons 13-60 : quand les faire, XP de quete de votre faction, verdict), **Experience** (courbe 1-60 avec votre niveau, sources d'XP, bonus cumulables), **Tips** (astuces, duree, FAQ depliable).
- **`Modules/Guide.lua`** (294 l., categorie advisor, `order = 3`) : "ou aller ensuite" ; partie 1 = leveling par zone (tranches de niveau, faction). Liste les zones pour votre niveau (votre tranche d'abord, puis les suivantes, puis celles juste derriere), marque la zone courante, clic = carte du monde. Avec **Questie** : par zone, quetes disponibles maintenant / bientot / dans le journal / faites (`G.QuestieState()` ready/loading/absent).
- **`Data/Leveling.lua`** (88 l.) : faits ecrits a la main des guides Forever : `zones[faction]` (lignes `{min, max, zones, dungeons}`), `dungeons` (`{id, name, min, max, b1, b2, new, a/h = {quests, xp, plus}}`, `plus` = XP de certaines quetes inconnue). **`Data/LevelingGuide.lua`** : textes (anglais = cle). Ordre des zones style Classic + zones ajoutees apres 30 ; donjons 60 % de l'XP de kill Classic Era mais quetes bien plus payantes.
- **Recap** (v1.126.1) : quetes **en cours** ici avec l'XP de chacune et sa part du niveau (%), leur total, XP restante dans la zone, prochaine zone ; XP de quete via Questie `QuestXP` (**non verifie en jeu**), marqueur XP interpole entre les repères (niveaux 30, 40, 48).
- **Guide de zone** (1.162.0) : sous-onglet Quetes, zone depliee -> carte "Start the zone guide" ([[modules/zone-guide]]).
- Compagnons : `Modules/Pacing.lua` (XP/heure, barre d'XP avec segments de quetes terminees), `Modules/Dungeon.lua`, `Modules/RepBar.lua` ([[axes/qol]]).

Voir [[advisor/index]], [[axes/guides-questie]].
