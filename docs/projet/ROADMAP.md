---
title: TemperedWorks - feuille de route (historique)
type: note
tags:
- projet
- roadmap
permalink: temperedworks/projet/roadmap
---

> **Historique** : ecrit autour de la v1.16 quand l'axe principal etait les metiers. Les axes actuels sont dans [[projet/vision]]. Les lots listes ici (1.17 a 1.21) sont livres ; le suivi reel est dans `TemperedWorks/CHANGELOG.md`.

# TemperedWorks — feuille de route

Cap : un addon tout-en-un qui remplace les gros addons (ElvUI, Bagnon, Details, WeakAuras…), avec comme
différenciation la montée de niveau et de métiers pilotée par les données. Public : toi, puis des amis, puis CurseForge.
Règles : aucune option supprimée, autonome avec intégrations optionnelles en lecture seule, un lot = une version testée
en jeu avant le suivant, un commit par lot.

## État des lieux (v1.16.0, ~25 000 lignes, ~35 modules)

| Domaine | Fichiers | Remarques |
|---|---|---|
| Métiers (cœur) | `Calculator`, `RouteManager`, `ShoppingList`, `Craft/*`, `UI/*View`, `Modules/AuctionList` | Route, recettes, liste d'achats, AH, sources de recettes, spells, guide de farm. Mature. |
| Leveling / XP | `Pacing`, `Guide`, `Quest*`, `Dungeon`, `Flight` | Pacing et guide existent mais ne se parlent pas : base de l'aide à la décision (lot 1.20). |
| Équipement | `Gear` (1372 l.), `GearScore`, `GearView` | Plus gros module, à découper quand on le touche. Intégration Pawn en place. |
| Interface | `InfoBar` (1134), `Skin` (918), `Bags*` (~1300), `Chat` (748), `Visibility` (603), `Tooltip`, `Loot*`, `Meter`, `Comfort`, `BuffReminder`, `Tonic` | Tout habille ou remplace des cadres Blizzard. Les positions sont gérées à plusieurs endroits (HUD, Skin, InfoBar) : à unifier. |
| Infrastructure | `Modules.lua` (bus d'événements isolé), `Migrations.lua`, `UI/Theme` (2 thèmes), `UI/HUD`, `UI/Toast`, `UI/Settings` (523 l.) | Solide. Manques : journal d'erreurs, désactivation automatique, settings à plat, presets, onboarding. |
| Tests | `tests/` (luajit + fausse API, enUS/frFR, `check_loc.py`) | Un test vert ne prouve pas qu'une API existe dans le vrai client : comblé par le manifeste d'API (1.17). |
| Manquant pour remplacer les gros addons | — | Cadres d'unités, nameplates, cooldowns/auras, cadres de groupe/raid, barres d'action, barre de sorts. |

Dette connue : fichiers de plus de 900 lignes (Gear, InfoBar, Skin, Bags*), `Locales/frFR.lua` (1439 l.), positions éparpillées,
aucune vérification des appels API hors du jeu. À confirmer par audit au fil des lots (non audité en profondeur).

## Lots

### 1.17 — Outils de diagnostic (en cours)
- Journal d'erreurs : chaque erreur de module est enregistrée (module, message, pile, compteur, heure) ; `/tw errors`.
- Mode sans échec : erreur à l'initialisation ou 5 erreurs en 60 s → module désactivé, toast, bouton « Réactiver ».
- `/tw selftest` : fenêtre avec OK / WARN / FAIL, bouton Copier (en-tête fixe version / client / langue) ; 5 sections
  (API, chargement, données, intégrations, environnement) + erreurs récentes.
- Manifeste d'API : `Tools/gen_api_list.py` → `Data/ApiList.lua` ; `tests/run.sh` échoue si une API appelée n'est pas dans
  `tests/fixtures/api_reference.txt` (rempli à partir d'un rapport `/tw selftest` collé).
- Retrait de `CraftwrightDB` / `CraftwrightCharDB` du `.toc`, `git init`.
- **Fin du lot** : `/tw selftest` s'ouvre en jeu, le rapport se copie ; un module forcé en erreur se désactive ; tests verts.

### 1.18 — Settings et moteur de mise en page (livré, à valider en jeu)
- Recherche globale, interrupteur Simple / Avancé (100 % des options gardées), Réinitialiser par page, vue « modifié ».
- Registre unique d'éléments déplaçables (position, échelle, ancrage, snapping, verrou en combat) ; migration des modules
  existants sans perdre les positions sauvegardées.
- **Fin du lot** : toute option est trouvable par la recherche ; tout widget se déplace par le même mécanisme.

### 1.19 — Presets et onboarding (livré, à valider en jeu)
- Preset = modules, réglages, positions, thème, panneaux, règles de visibilité, blocs d'InfoBar ; pas de données de personnage.
- Sauvegarde en jeu, export / import (chaîne unique), presets livrés (`Presets/*.lua`, générés à partir d'une chaîne).
- Assistant de premier lancement : langue et thème, détection de conflits, preset, tour guidé du Hub, rappel des commandes.
- **Fin du lot** : un preset exporté sur un compte s'importe à l'identique sur un autre ; l'assistant se relance par `/tw welcome`.

### 1.20 — Aides à la décision (livré, à valider en jeu)
Route de leveling (Pacing + Gear + Guide), choix de recette, alerte de rentabilité, décision de loot, rappels d'actions banales.
Lot suivant : alts (état de chaque personnage, matériaux manquants).

### 1.21 et plus — Remplacer les gros addons (1.21 livré : cadres joueur et cible, à valider en jeu)
Cadres d'unités sécurisés (`SecureUnitButtonTemplate`) : joueur + cible, validation en jeu, puis focus, familier, cible de la
cible, groupe, raid. Puis nameplates, cooldowns/auras, barres d'action, barre de sorts. AH et carte restent en intégrations optionnelles.

### Avant CurseForge
Retirer le code de debug inutile, vérifier le support multi-clients, page de présentation, captures, `PUBLISHING.md`.
