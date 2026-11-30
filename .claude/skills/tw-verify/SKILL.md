---
name: tw-verify
description: Run the TemperedWorks offline checks (luajit syntax + fake WoW API tests in enUS and frFR) after any change to the addon. Use before reporting a task done.
---

# Vérifier TemperedWorks hors-jeu

1. `bash tests/run.sh` depuis `/home/k0bus/dev/wow/professionmaster` (syntaxe, tests enUS/frFR, et `tests/check_loc.py` qui liste les clés `L[...]` sans traduction frFR). Toute ligne `FAIL`/`SYNTAX FAIL`/`MISSING` est à corriger avant de conclure.
2. Les tests chargent les fichiers depuis le `.toc` : un nouveau fichier Lua doit y être (ordre de chargement !), rien d'autre à déclarer.
3. Si tu utilises une nouvelle API WoW : l'ajouter aux stubs en tête de `tests/test_v3.lua` **et** `tests/test_art.lua` (les deux doivent rester synchronisés ; `test_art` = `test_v3` + `Enum.UITextureSliceMode` + `Minimap`).
4. Rappel : les fausses frames acceptent tout appel `Capitalisé`. Un test vert ne valide ni l'existence d'une méthode dans Forever ni le rendu. Le dire dans le compte rendu et demander `/reload` + capture à l'utilisateur pour tout changement visuel.
