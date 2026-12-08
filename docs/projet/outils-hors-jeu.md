---
title: Outils hors jeu
type: note
tags:
- projet
- outils
permalink: temperedworks/projet/outils-hors-jeu
---

# Outils hors jeu

- **`TemperedWorks/Tools/`** : `build_art.py` (textures), `build_recipes.py` (wago.tools), `build_journal.py` (donnees du Journal, `--loot` JSON de l'extension), `build_banners.py` (images de donjons depuis Wowhead Forever), `build_trainers.py`, `build_class_trainers.py`, `import_flight_routes.py`, `import_travel.lua` (NavTravel depuis Polestar, GPL-3.0, voir `LICENSES-DATA.md`), `make_preset.py`, `gen_api_list.py`, `migrate_wtf.sh`.
- **`data-hub/`** (README propre dans le dossier) : SQLite + FastAPI/Web ; import CASC (`casc/export.mjs`, produit par defaut `wow_classic_beta` - **ce n'est pas le produit du client Forever, qui est `wowf` (1.60.1.71309)** : voir [[projet/vision]]), import Questie, calcul des trous de donnees (A-D), jobs planifies (`check_build` quotidien) avec alertes, export `RecipeSources.lua`. Verifie : memes 1959 recettes que `Recipes.lua`. Voir `data-hub/README.md`.
- **`extension/`** (README propre) : extension Brave/Chrome MV3, lit les pages Wowhead Forever au clic, produit le texte pour `/tw admin` > Importer, option d'envoi direct au data-hub ; test : `node test.js`.
- **Reference API** : `Tools/gen_api_reference.py` (+ `gen_api_reference_dump.lua`, `lua_json.lua`) genere `docs/blizzard-api/reference/` ; `Tools/import_apiscan.py` (+ `apiscan_extract.lua`) importe `/tw apiscan` ; voir [[blizzard-api/methode-et-sondes]].
- Contrainte de confidentialite : aucune donnee privee envoyee a un service externe.
