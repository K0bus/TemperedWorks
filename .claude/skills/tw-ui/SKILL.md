---
name: tw-ui
description: Add or modify a TemperedWorks view/widget (hub, profession tabs, route rows, panels, buttons) following the Theme conventions and the flat fallback. Use for any UI layout or styling work.
---

# UI TemperedWorks

1. Lire `UI/Theme.lua` avant de créer un widget : réutiliser `Theme.Surface`, `Theme.SkinButton`, `Theme.CreateButton`, `Theme.CreateIcon`, `Theme.CreateProgressBar`, `Theme.CreateStepper`, `Theme.SetBanner`. Ne pas dupliquer de couleurs/textures dans une vue.
2. Frames skinnées : `Theme.SetFill` / `Theme.SetBorderColor` (jamais `SetBackdropColor` direct). Garder le repli plat quand `Theme.CanSlice()` est faux.
3. Mise en page : zones qui ne se chevauchent pas, ancrages explicites (identité à gauche → objectif → résultat → actions à droite, comme `RouteView`). Pas de texte long en largeur fixe : `SetWordWrap(false)` + largeur bornée, et vérifier la longueur en frFR (+30 %).
4. Ornements au-dessus du contenu → frame overlay à niveau supérieur (fenêtre +30, header divider +25, tab-bar divider +20).
5. Texte sur fond doré : couleur `onGold`. Icônes : `Theme.CreateIcon(parent, name, size, colorKey)`, pas de symboles Unicode (★ ▸ ✓ ✗) qui dépendent de la police.
6. Nouvelle vue : l'ajouter au `.toc` avant `MainFrame.lua`, puis `tw-verify`.
7. Toujours conclure en demandant `/reload` + capture : le rendu réel n'est pas testable hors-jeu.
