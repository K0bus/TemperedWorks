---
title: TemperedWorks - conventions et boucle de travail
type: note
tags:
- projet
- conventions
permalink: temperedworks/projet/conventions
---

# Conventions

- Langue : l'utilisateur parle francais ; reponses en francais, code et commentaires en anglais. Client **francais** (textes ~30 % plus longs : tester le chevauchement en frFR).
- **Boucle** : modifier -> `bash tests/run.sh` (syntaxe luajit de tous les .lua + tests API factice enUS **et** frFR). Rien de visuel n'est verifie tant que l'utilisateur n'a pas fait `/reload` et envoye une capture. Fin de tache : dire ce qui change, ce qui n'est pas verifie en jeu.
- **Versions** : bump `## Version` du `.toc` par lot livre ; `TemperedWorks/CHANGELOG.md` (texte complet) + `UI/ChangelogData.lua` (entrees affichees en jeu, lignes frFR) ; README a jour (Features / Commands / Artwork). Skill `tw-release`.
- **Localisation** : toute chaine visible = `L["..."]` + ligne `Locales/frFR.lua` (skill `tw-localize`, `tests/check_loc.py`).
- **UI** : pas de couleur/texture en dur, tout passe par `Theme.*` ; frame skinnee = `SetBackdrop(nil)`, utiliser `Theme.SetFill` / `Theme.SetBorderColor` ; garder le repli plat (`Theme.CanSlice()` faux) ; textures livrees a ~leur taille d'affichage (pas de mipmaps) ; polices du jeu uniquement (skill `tw-ui`).
- **9-slice (rework design)** : les cadres viennent des planches decoupees dans `assets/frames/` (racine du depot, hors addon) ; le choix cadre par slot est `FRAME_SLOTS` dans `Tools/build_art.py`. Les marges restent celles de `Theme.lua`.
- **Art** : source unique `Tools/build_art.py` (Pillow + numpy), original uniquement, direction "forge sombre + or", theme acier derive par `to_steel()` (skill `tw-art`).
- **Pieges client** : fenetre Blizzard des metiers en alpha 0, jamais `Hide()` ; `NaowhForever_Professions` en conflit ; un test vert ne prouve pas qu'une API existe en jeu -> [[blizzard-api/index]].
- Pas de dependance externe (pas d'Ace3/LibDBIcon) ; donnees privees : rien envoye a des services externes ; pas de secrets dans les notes.
- Un lot = une version testee en jeu avant le suivant, un commit par lot (ROADMAP).
