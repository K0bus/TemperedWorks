---
name: tw-release
description: Wrap up a TemperedWorks batch — version bump, README, tests, art regeneration check — before handing it to the user for in-game testing.
---

# Livrer un lot

1. `bash tests/run.sh` doit être entièrement vert.
2. Art touché ? `python3 -I TemperedWorks/Tools/build_art.py` rejoué, `Art/` à jour, poids total raisonnable (`du -sh TemperedWorks/Art`).
3. Bump `## Version` dans `TemperedWorks/TemperedWorks.toc` (mineur pour une fonctionnalité/refonte, patch pour un correctif). Nouveau fichier Lua → présent dans le `.toc`.
4. README : Features / Commands / Artwork / Notes à jour.
4b. Nouveautés en jeu (`/tw changelog`) : entrée en tête de `TemperedWorks/UI/ChangelogData.lua` (version, "date heure", titre et puces courtes côté joueur via `L[...]`) + lignes `frFR.lua`. `test_modules` échoue si la première entrée n'est pas la version du `.toc`. `CHANGELOG.md` garde le texte complet.
5. `TemperedWorks/Tools/__pycache__` supprimé ; aucun fichier de test ou de cache dans `TemperedWorks/` (tests dans `tests/` à la racine).
6. Compte rendu en français : ce qui change, ce qui est **non vérifié en jeu**, quoi tester (`/reload`, `/tw`, onglets concernés, frFR) et quelles captures envoyer.
