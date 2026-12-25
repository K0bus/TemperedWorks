---
title: Axe - Guides rediges bases sur Questie
type: note
tags:
- axe
- guides
- questie
permalink: temperedworks/axes/guides-questie
---

# Guides rediges + Questie

Idee : des textes de guide **ecrits pour TemperedWorks** (a partir des faits des guides de leveling Forever, maintenus a la main : `Data/LevelingGuide.lua`, anglais = cle, francais dans `Locales/frFR.lua`) combines aux **donnees vivantes de Questie** pour rester a jour sans tout recopier.

## Ou Questie est lu
- `Modules/Guide.lua` + `UI/LevelingView.lua` : par zone, nombre de quetes disponibles maintenant / bientot / dans le journal / faites (`G.QuestieState()` = `ready` / `loading` / absent ; message si Questie construit encore ses donnees).
- `Craft/Sources.lua` : `LibQuestieDB` (base du Questie Forever, lecture seule) -> vendeurs, drops, recompenses de quete d'un objet de recette ; PNJ et position (`/tw questie [npcID]` pour diagnostiquer).
- `Modules/Journal.lua`, `Modules/JournalLegacy.lua`, `UI/JournalPages.lua` : quetes des donjons, etape "attunement" Onyxia avec Questie.
- Hors jeu : `data-hub/hub/import_questie.py` importe la base Questie dans le hub ([[projet/outils-hors-jeu]]).

## Contenus
- Guide de leveling par zone, ordre style Classic avec zones ajoutees apres 30, recap de niveau (quetes en cours, XP restante dans la zone, prochaine zone). Courbe d'XP : 400 XP niveau 2 -> 209 800 niveau 60 (texte du guide).
- Guides (page Guides) dont la frise d'attunement d'Onyxia (ligne verticale qui verdit derriere les etapes finies), Journal (donjons/raids), guide de metier pas a pas (`Modules/ProfGuide.lua`), guide de collecte (`Data/Gathering.lua`, ecrit a la main, zones recoupees avec GatherMate2).
- Guide de zone : toutes les quetes d'une zone en parcours, plus bas niveau d'abord sauf detour court ([[modules/zone-guide]]).
- Sans Questie : message d'installation, pas de compteur ; le reste fonctionne.

Verification : tout ce qui touche l'XP de quete via Questie (`QuestXP`) est marque **non verifie en jeu** dans `TemperedWorks/CHANGELOG.md` (1.126.1).
Voir [[axes/advisor]], [[projet/integrations]].

## Suivi de quetes (QuestList, 1.184.0)
- Le tracker propre n'affiche que les quetes suivies (`Q.GroupByZone`, `onlyWatched`) ; les non suivies de la zone courante vont dans `g.untracked`, ligne grise repliee (`M.cdb.untrackedOpen[zone]`), clic = deplie, shift-clic = suit.
- `autoTrack` desactive par defaut (migration finale de `Migrations.lua`). Shift-clic hors chat = `Log.Unwatch` + `Log.Dismiss` (jamais re-ajoute par les regles de zone) ; `Log.LinkToChat` ignore une zone de saisie cachee ou sans focus.
- Clic droit > "Waypoint (Shortest Path)" : `Log.Guide` = `Log.QuestPlaces` (spawns Questie via `Journal.QuestSpawns`, sinon `C_QuestLog.GetQuestsOnMap`) -> `Travel.Pick` -> `Travel.Navigate`. `ShortestPathForever.API.Navigate` : lu dans le source de l'addon, **non-teste en jeu**. Rendu de la ligne grise : non verifie en jeu.
