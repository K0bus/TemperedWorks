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
- Boutons de la banniere : **Guide** et **Me rendre au donjon** (`J.GoToDungeon` -> `Sources.SetWaypoint` : SPF `API.Navigate`, puis TomTom, puis repere de carte). Entree : voir la section Parties ci-dessous (premiere de `ZoneDB:GetDungeonLocation` seulement pour une instance a une seule entree).

## Instances a plusieurs entrees : parties (non verifie en jeu)
Donnees et regles : [[modules/donjons-multi-entrees]] (`CW.Dungeons`). Cote journal (`Journal.lua`, `JournalBosses.lua`, `JournalLegacy.lua`, `DungeonGuide.lua`, `Data/Legacy.lua`), tous les parametres `partKey` sont optionnels en dernier ; `nil` = comportement d'avant (instance entiere).
- **Dedans / dehors** : plus aucune comparaison de coordonnees. `spawnOf` renvoie l'aire Questie du spawn ; `J.QuestPlace` / `J.Objectives` posent `place.inside` (spawn dans un donjon), `place.instId` (`J.AreaInstance` : aire ou aire parente = aire de l'instance, via `GetParentZoneId`) et `place.part`. Les sous-aires fictives de Hache-Tripes (10022-10027, entrees propres) et la Gauntlet de Stratholme (10001) sont donc "dedans". `JournalBosses.hereList` et `DungeonGuide:Start` testent `place.instId == inst.id` (et la partie).
- **Partie d'une aire** : `J.AreaPart(instId, area)` apprend le mapping aire -> partie depuis les spawns Questie des boss de chaque partie (`Dungeons.Parts(...).bosses[].npc/alt`) ; une aire ou des boss de deux parties apparaissent, ou l'aire de l'instance elle-meme, ne dit rien (nil). `J.PartOfUiMap(instId, uiMap)` inverse via `ZoneDB:GetUiMapIdByAreaId`. Ces mappings dependent des donnees Questie : non verifie qu'ils couvrent les ailes dans le vrai client.
- **Entrees** : `J.Entrances(instId)` = toutes celles de `GetDungeonLocation` ; `J.Entrance(instId, name, partKey)` choisit celle de Questie la plus proche (<= 10 %) des coordonnees de `Dungeons.Entrance(instId, partKey)` (Wowhead, non verifie), sinon la plus proche du joueur (`DG.Distance`), sinon la premiere. `J.GoToDungeon(inst, partKey)`.
- **Quetes** : `J.QuestPart(q [, instId])` = partie des creatures-objectifs (`PartOfNpc` ou aire), sinon du donneur, sinon du rendu ; nil = partagee. `J.QuestSet/Quests/FilteredQuests/Progress/OpenCount(..., partKey)` : les quetes de la partie PLUS les partagees (cle de cache `instId:partKey`).
- **Boss** : `J.PartBosses(inst, partKey)`, `J.BossRows(inst, partKey)`. `current()` renvoie `inst, part`; `J.CurrentPart()` -> `partKey, inst` (carte via `C_Map.GetBestMapForUnit` + `J.PartOfUiMap`, sinon partie du dernier boss tue : `cdb.kills[instId].part`, nil = tout). Widget / section du tracker : ligne "Partie : X", compteurs et hauteur de la partie.
- **Niveaux / sources** : `J.LevelRange(inst, partKey)` (ids LFG de la partie quand `Dungeons` en a, sinon la fourchette de l'instance) ; `J.SourcesOf` ajoute `part` / `partLabel` (infobulle "Drops from X (Dire Maul - East)").
- **Termine** : `J.db.cleared[instId]` et `["instId:PARTIE"]`. Une partie est terminee quand tous les boss de `part.final` (Dungeons.lua) sont morts (rares / invocations `optional` jamais : Tsu'zee, Hel'nurath, Stonespine, Valthalak). Une instance multi-parties est terminee quand toutes ses parties requises le sont (`J.IsCleared` ignore l'ancien drapeau d'instance pose par "dernier boss de la liste"). `J.CheckCleared(inst, boss)` renvoie vrai pour une nouvelle partie ou instance. Heritage : les entrees `wing` lisent le drapeau de la partie (`LG.WING_PART`) ; les criteres de hauts faits sont reconnus par libelles de partie (`part.label`, `short`, `words`, noms d'aile) en MOTS ENTIERS.
- **Guide de donjon** : `DG:Start(inst, partKey)` / `:Open(inst, partKey)` (entree de la partie, cle de place `dungeon<id>:<PARTIE>`, quetes de la partie, rang des boss dans la partie, `cdb.part`) ; `M:InDungeon()` exige la partie quand le guide en a une ET que `J.CurrentPart()` la connait. Le bouton Guide du journal (`JournalView.lua`) appelle encore `Open(inst)` : a brancher par l'agent UI.
- Tests : `tests/test_journal_parts.lua` (Questie factice avec sous-aires et entrees propres).
- `final` choisi sans verification en jeu : Ouest = Immol'thar + Tortheldrin, Cimetiere = Vishas + Thalnos, Bibliotheque = Loksey + Doan, Cathedrale = Fairbanks + Whitemane, Orange = Noxxion + Razorlash.

### Interface des parties (UI/JournalView.lua, JournalPages.lua) - non verifie en jeu
- `V.part` (cle de partie ou nil = toutes). `V:Select(id, partKey)` : une autre instance remet `nil`, rouvrir la meme instance garde la partie, une cle inconnue est ignoree (`V.ResolvePart`, pur).
- Instance multi-parties : rangee de pilules sous la banniere (Toutes les parties + libelles courts), `V:SetPart`. Les onglets du dessous descendent de `PART_H`. Boss, butin (`V.Scope` = vue de l'instance restreinte aux boss de la partie pour `J.LootList/LootTypes`), quetes (`J.FilteredQuests/Progress(..., part)`), "Boss %d/%d", portraits (`BANNER_MAX`, "+N"), niveau et nombre de boss du sous-titre suivent la partie.
- Boutons Guide et Aller au donjon passent `V.part` ; "Toutes les parties" = entree la plus proche (defaut backend).
- Liste : une ligne par instance (niveaux unis), sous-texte discret apres le nom : libelles courts des parties (vert une fois `J.IsPartCleared`, gris sinon) ou "N parties" si trop long (`V.PartsText`).
- `V:Show(instanceId, partKey)` : a l'entree en instance, ouvre sur `J.CurrentPart()` (calcule dans la vue ; `J:Open(instanceId)` ne transmet pas encore la partie).
- Accueil / Heritage : une ligne "reste a faire" avec `wing` ouvre l'instance sur la partie (`P.EntryTarget`, `LG.WING_PART`) ; le libelle de l'aile est deja dans le nom de la ligne.
- Tests : `tests/test_journal_ui_parts.lua` (helpers purs seulement ; le rendu n'est pas verifiable hors jeu).

## Taux de drop Questie (lu dans le code de Questie installe, pas deduit)
- `QuestieDB.GetItemDroprate(itemId, npcId)` -> `{ pourcentage (float), source }` ou `nil` (source = "wowhead", "cmangos"/"mangos3", "questie"). Donnees dans `Questie/Database/DropTables/dropDB.lua`, affichees par l'infobulle quand l'option « Afficher les taux d'obtention » est active.
- ATTENTION : l'instantane `data-hub/snapshots/questie` ne contient PAS ces tables (item.lua/npc.lua/quest.lua seulement) : la phrase « QuestieDB n'a pas de taux » (README Farm, `Modules/Farm.lua`, `data-hub/hub/export.py`) est fausse pour l'API vivante. A reprendre un jour pour le module Farm.
- Utilise par `J.DropRate` -> estimation de kills du guide de donjon. Non verifie en jeu.
- Compteur de kills : `LOOT_OPENED` + `GetLootSourceInfo` (le journal de combat ne peut pas etre ecoute : `ADDON_ACTION_FORBIDDEN`).
