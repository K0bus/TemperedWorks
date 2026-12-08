---
title: Infrastructure, diagnostic et presets
type: note
tags:
- projet
- infrastructure
permalink: temperedworks/projet/infrastructure
---

# Infrastructure transverse

- **Modules** (`Modules.lua`) : registre, bus d'evenements unique, parties, categories de la barre laterale (economy, world, combat, items, interface, advisor).
- **Settings** (`UI/Settings.lua`) : recherche globale, Simple/Avance (aucune option jamais supprimee), compteur "modifie", reinitialisation par page.
- **Presets** (`Presets.lua`, `Presets/Builtin.lua`, `Tools/make_preset.py`) : configuration complete (modules, reglages, positions, theme) exportee comme texte `TW1:<checksum>:<base64>`, importee sans execution, migree si ancienne ; presets livres ; `/tw presets`, `/tw layout` (layout Edit Mode refuse par le jeu).
- **Premier lancement** (`UI/Welcome.lua`, `/tw welcome`) : langue et theme, detection de conflits, preset, tour du Hub.
- **Diagnostic** : `Errors.lua` (journal d'erreurs, `/tw errors`), mode sans echec (module desactive apres une erreur d'init ou 5 erreurs en 60 s, bouton Reactiver), `/tw selftest` (rapport copiable : environnement, API, modules, donnees, integrations, doublons, Edit Mode, cadres d'unite, erreurs), `MemAudit.lua`, manifeste d'API (`Tools/gen_api_list.py`, `Data/ApiList.lua`, `tests/fixtures/api_reference.txt`) - voir [[blizzard-api/index]].
- **Migrations** (`Migrations.lua`, `db.dbVersion`) : une etape en fin de liste par changement de donnees ; ex. migration 8 (1.130.0) fusionne les trois modules d'hotel des ventes.
- **Changelog en jeu** (`UI/Changelog.lua`, `UI/ChangelogData.lua`) ; texte complet dans `TemperedWorks/CHANGELOG.md` (reste dans le dossier de l'addon).
- **Tests** : `bash tests/run.sh` ; l'API est simulee -> un test vert ne prouve pas l'existence d'un appel.
