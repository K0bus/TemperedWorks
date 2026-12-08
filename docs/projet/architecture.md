---
title: TemperedWorks - architecture
type: note
tags:
- projet
- architecture
permalink: temperedworks/projet/architecture
---

# Architecture et organisation du depot

## Depot (`/home/k0bus/dev/wow/temperedworks`)
- `TemperedWorks/` : l'addon (symlink dans AddOns du jeu). `TemperedWorks_Journal/` : addon **load-on-demand** (donnees des instances + bannieres, ~6 Mo, charge a l'ouverture du Journal).
- `tests/` : luajit + fausse API WoW (enUS et frFR), `check_loc.py`, fixtures (dont `api_reference.txt`).
- `data-hub/` : outil hors jeu (SQLite, export CASC, import client/Questie/farm) - [[projet/outils-hors-jeu]].
- `extension/` : extension navigateur (lit Wowhead Forever, produit un texte a importer via `/tw admin`).
- `docs/` : cette memoire (Basic Memory, projet `temperedworks`). `.claude/skills/` : skills du projet (`tw-verify`, `tw-art`, `tw-ui`, `tw-localize`, `tw-release`). `CLAUDE.md` : guide de travail.

## Addon : ordre de chargement (= `TemperedWorks.toc`)
- `Locales/` (`L["Texte anglais"]` = cle ; `frFR.lua` ~4 100 lignes), `Calculator.lua`, `Data/`, `Craft/` (metiers), puis `Modules.lua`, `Migrations.lua`, `UI/`, `Modules/`.
- Namespace partage : chaque fichier commence par `local ADDON_NAME, CW = ...`.
- **`Modules.lua`** : registre `CW.Modules.Register(nom, {...})`, bus d'evenements unique (jamais d'evenement hors `mod:On`), reglages par module (`mod.db` / `mod.cdb`), **parties** (`mod:Part(key)`, interrupteur propre). Champs : `category` (economy, world, combat, items, interface, advisor), `order`, `title`, `desc`, `icon`, options groupees.
- **`UI/Theme.lua`** : toute l'apparence (deux themes `forge` / `steel`, palette, polices, widgets, 9-slice, bannieres, icones, `ApplyWindow`/opacite). Les vues n'utilisent que l'API Theme. `UI/MainFrame.lua` assemble la fenetre.
- **`UI/HUD.lua`** : registre unique des widgets deplacables (Edit Mode, snapping, echelle, verrou en combat). **`UI/Toast.lua`** : notifications empilees. **`UI/Settings.lua`** : recherche globale, mode Simple/Avance, compteur "modifie", reinitialisation par page.
- **`Core.lua`** : evenements, `DEFAULTS` de la base, commande `/tw`. **`Migrations.lua`** : migrations versionnees de `TemperedWorksDB` (`db.dbVersion`, ajouter une etape en fin de liste ; l'etape 4 adopte les donnees `CraftwrightDB`).
- Donnees sauvegardees : `TemperedWorksDB` (compte), `TemperedWorksCharDB` (personnage).
- Diagnostic : `Errors.lua`, `SelfTest.lua`, `MemAudit.lua`, `Data/ApiList.lua` (genere).

## Repartition (voir les notes d'axes pour le detail)
| Dossier | Contenu |
|---|---|
| `Modules/` | un fichier = un module, une partie ou une aide ; les gros : Gear (1371 l.), InfoBar (1361), UnitFrames (1293), Visibility (1082), Nameplates (954), Chat (950), Journal (919), Minimap (919), LootRoll (938), BagsView (743) |
| `UI/` | vues du Hub, de l'Advisor (`AdvisorView`, `HomeView`, `LevelingView`, `EquipmentView`, `CratesView`, `JournalView`...), `UI/Craft/*` (onglets metiers) |
| `Craft/` | metiers : recettes, favoris, prix (Auctionator), filtres, plan, `Takeover` (remplacement de la fenetre Blizzard), AutoRoute, Sources |
| `Data/` | donnees : `Recipes.lua` (genere), `Gathering.lua` (manuel), guides, caisses, leveling, equipement, vol, farm, `NavTravel` |
| `Nav/` | `Graph.lua` (graphe de navigation) |
| `Presets/` | `Builtin.lua` (presets livres) |
| `Art/` | textures generees par `Tools/build_art.py` (forge, steel, glyphes) - ne jamais editer les .tga |
| `Tools/` | generateurs (art, recettes, journal, trainers, bannieres, liste d'API, migration WTF) |

Voir [[projet/conventions]] pour les regles UI/art/localisation.
