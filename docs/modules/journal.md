---
title: Module - Journal (donjons et raids)
type: note
tags:
- module
- journal
- advisor
permalink: temperedworks/modules/journal
---

# Module Journal

`Modules/Journal.lua` (919 l.), `JournalBosses.lua`, `JournalLegacy.lua`, `UI/JournalView.lua`, `UI/JournalPages.lua`. Commandes : `/tw journal`, `/tj`.

- Onglet **Journal** de la fenetre Advisor : instances (Donjons/Raids, recherche), boss, butin, quetes. Noms francais sur client francais.
- Donnees dans l'addon **load-on-demand `TemperedWorks_Journal`** (genere par `Tools/build_journal.py` a partir de wago.tools `DungeonEncounter` et `Map`, + `--loot` JSON de l'extension ; aucune memoire tant que la fenetre n'est pas ouverte). Le client n'a pas de tables de journal : le butin vient de l'extension navigateur.
- Boss de raid marques tues d'apres les verrous sauvegardes (les donjons n'en ont pas). Bannieres des donjons (`Tools/build_banners.py`, 23 donjons, les plus recents sans image, raids sans).
- `JournalLegacy` : pages Accueil et Guides (defi Heritage "Spelunker", donjons/raids termines, attunement Onyxia). Le lecteur Heritage est "une supposition de l'API des hauts faits" - non verifie en jeu (CHANGELOG 1.134.0).
- Voir [[axes/advisor]], [[axes/guides-questie]].

## Quetes: prerequis et guide de donjon (non verifie en jeu)
- `J.Quests` suit les prerequis (`preQuestSingle` = un au choix, `preQuestGroup` = tous) de chaque quete du donjon, meme hors donjon (`pre = true`), et garde les quetes bloquees par un prerequis (statut `locked`, groupe "Prerequis a faire"). Champs Questie `preQuest*` : non-teste dans le vrai client.
- `Modules/DungeonGuide.lua` : `DG.Plan` (pur, teste) ordonne par priorite puis par distance (plus proche d'abord, distances Navigation) : 1) prendre toutes les quetes, 2) objectifs/rendus qui debloquent une quete encore a prendre (prerequis), 3) objectifs exterieurs des quetes du donjon ; puis un seul passage au donjon, rendus. Decision 1.154.2 (demande utilisateur) : tout prendre avant de faire quoi que ce soit, meme si le trajet est un peu plus long. Dans le donjon (1.155.0) : etape DUNGEON = y entrer (cochee des que `GetInstanceInfo()` 8e valeur == `cdb.inst`), puis une etape DO `inside` par objectif interieur, triees par `env.rank` (0 = trash, n = n-ieme boss qui est la cible ou lache l'objet, via `inst.bosses[].npc` + `J.DropNpcs`), quetes sans objectif connu en dernier. Rappels : objet de quete encore dans le butin a `LOOT_CLOSED` (slots suivis par `LOOT_SLOT_CLEARED`, toast 0,5 s apres) ; boss tombe (`BOSS_KILL`/`ENCOUNTER_END`, sinon cible morte a `PLAYER_REGEN_ENABLED`) qui lache un objet manquant et dont le corps n'a pas ete ouvert 20 s apres (hors combat) ; bilan a la sortie (`PLAYER_ENTERING_WORLD`/`ZONE_CHANGED_NEW_AREA`). Pas de journal de combat (interdit aux addons). Non teste en jeu. 1.156.0 : recap a l'entree (`DG.InsideRecap`, par boss), marqueur vert plus gros sur la barre de nom de la cible de l'etape courante (`Nameplates N.GuideKind` -> `M:StepKind(DG.NpcOf(UnitGUID(unit)))`, guid secret = marqueur ordinaire ; redessin via `N.RefreshQuestMarks` quand la cible change). Ecarte : point sur la carte du donjon pour les objets a utiliser (spawns Questie en donjon et cartes de donjon du client non verifies : sonder d'abord). Widget HUD comme ProfGuide ; etapes cochees via le journal de quetes. Limite : les objectifs des quetes de prerequis hors donjon sont supposes faits sans cout (leurs lieux sont inconnus).
- Boutons de la banniere : **Guide** et **Me rendre au donjon** (`J.GoToDungeon` -> `Sources.SetWaypoint` : SPF `API.Navigate`, puis TomTom, puis repere de carte). Entree = premiere de `ZoneDB:GetDungeonLocation`.

## Taux de drop Questie (lu dans le code de Questie installe, pas deduit)
- `QuestieDB.GetItemDroprate(itemId, npcId)` -> `{ pourcentage (float), source }` ou `nil` (source = "wowhead", "cmangos"/"mangos3", "questie"). Donnees dans `Questie/Database/DropTables/dropDB.lua`, affichees par l'infobulle quand l'option « Afficher les taux d'obtention » est active.
- ATTENTION : l'instantane `data-hub/snapshots/questie` ne contient PAS ces tables (item.lua/npc.lua/quest.lua seulement) : la phrase « QuestieDB n'a pas de taux » (README Farm, `Modules/Farm.lua`, `data-hub/hub/export.py`) est fausse pour l'API vivante. A reprendre un jour pour le module Farm.
- Utilise par `J.DropRate` -> estimation de kills du guide de donjon. Non verifie en jeu.
- Compteur de kills : `LOOT_OPENED` + `GetLootSourceInfo` (le journal de combat ne peut pas etre ecoute : `ADDON_ACTION_FORBIDDEN`).
