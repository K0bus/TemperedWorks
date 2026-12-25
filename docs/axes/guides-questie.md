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
- Section "Trajet" du suivi maison (`Modules/QuestJourney.lua`, provider order 2) : `Travel.Journey` = `ShortestPathForever.API.Journey()` ({ owner, goal, legs[{mode,text,seconds,from,to}] des l'etape en cours, index, guided, secondsLeft }), mise a jour par `API.Subscribe` (+ rafraichissement 3 s pour les secondes). Controles (`Pause`/`Resume`/`SkipLeg`/`Cancel`) seulement si `owner` (SPF reserve ca a l'addon proprietaire). La section SPF native vit dans la colonne ForeverCore (pas le tracker Blizzard) : le suivi maison ne la cache pas, `J.Sync` met `ShortestPathForeverDB.journeyTracker=false` (option `hideSpfTracker`, `db.spfHidden` = on l'a coupee, restauree a la desactivation). Les lignes ont une icone (`MODE_ICON`, icones `walk`/`tram` ajoutees) ; l'etape en cours qui commence par `USE_ITEM`/`CAST_SPELL` recoit un bouton securise (`J.CastOf`, par nom : l'API ne donne pas d'id), pool `cast` de QuestList (hors combat). Tout lu dans le source SPF, **non-teste en jeu** ; `/tw quests probe` imprime les formes reelles.
- Clic droit > "Waypoint (Shortest Path)" : `Log.Guide` = `Log.QuestPlaces` (spawns Questie via `Journal.QuestSpawns`, sinon `C_QuestLog.GetQuestsOnMap`) -> `Travel.Pick` -> `Travel.Navigate`. `ShortestPathForever.API.Navigate` : lu dans le source de l'addon, **non-teste en jeu**. Quetes en echec (`e.failed` : `isComplete == -1` / `C_QuestLog.IsFailed`, non verifie) : titre rouge + "(Echec)", ligne d'aide cliquable, clic droit "Reprendre la quete" (`List.Retake` -> popup -> `Log.Retake` : abandon + `cdb.retake[id]` + guidage vers `Log.Giver` = `Journal.QuestRef` + `QuestPlace`), section "A reprendre" (provider), toast une fois par quete (`cdb.seenFailed`, option `failToast`). Donneur Questie : non verifie sur une vraie quete echouee. Rendu de la ligne grise : non verifie en jeu.
