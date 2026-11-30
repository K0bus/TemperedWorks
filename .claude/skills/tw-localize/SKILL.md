---
name: tw-localize
description: Add or change user-visible strings in TemperedWorks with enUS/frFR localization. Use whenever text shown to the player is added or edited.
---

# Localisation

- L'anglais est la clé : `L["English text"]` dans le code (`local L = CW.L` en tête de fichier).
- Ajouter la ligne française dans `Locales/frFR.lua` : `["English text"] = "Texte français",`. Libellés courts (zones étroites) ; accents et apostrophes OK (UTF-8).
- Formats : garder les mêmes `%d`/`%s` dans le même ordre ; pas de concaténation de fragments traduits.
- Supprimer de `frFR.lua` les clés devenues inutilisées (`grep` la clé dans `TemperedWorks/` avant).
- Noms d'objets, sorts, zones : fournis par le client, ne pas les traduire à la main.
- Vérifier : `python3 -I tests/check_loc.py` (aussi lancé par `bash tests/run.sh`) liste les clés manquantes en frFR (échec) et les clés frFR inutilisées.
