---
name: tw-art
description: Add or change TemperedWorks artwork (logo, frames, buttons, banners, icons, glyphs) through Tools/build_art.py and regenerate the TGA files. Use for any visual asset change.
---

# Art TemperedWorks

Source unique : `TemperedWorks/Tools/build_art.py`. Ne jamais éditer les `.tga`.

1. Modifier le générateur (fonctions `make_*`, tables de sorties). Style : forge sombre + or, filets fins, pas de biseau épais ni de double bordure « old-school ».
2. `python3 -I TemperedWorks/Tools/build_art.py` (régénère `Art/` et `Tools/art/preview.png`).
3. Ouvrir `Tools/art/preview.png` (Read) et juger : netteté, bords, alpha, lisibilité du texte sur les bannières.
4. Règles de taille : **pas de mipmaps** → livrer à ~la taille d'affichage (logo_small 64 affiché à 40, wordmark 256×32 en 1:1, divider 1024 de large). Dimensions puissance de 2 pour les tuiles ; 9-slice : fixer la marge dans `Theme.Slice(...)` (frame 32/128, panel 10/64, card 16/64, button 64×32).
5. Nouveau fichier → le référencer dans `Theme.Art`/`IconPath`/`GlyphPath` (UI/Theme.lua), jamais de chemin en dur dans une vue.
6. Garder ~2 Mo d'art au total ; assets 100 % originaux.
7. Lancer `tw-verify`, puis demander une capture en jeu (les 9-slice et ornements ne sont pas vérifiables hors-jeu).
