---
title: Publication CurseForge
type: note
tags:
- projet
- publication
permalink: temperedworks/projet/publishing
---

> Deplace depuis `TemperedWorks/PUBLISHING.md` (ne doit pas etre livre avec l'addon).

# Release page text (CurseForge / WoWInterface / GitHub)

Logo for the project page: `Tools/art/logo_400.png` (400x400) or `Tools/art/logo_1024.png` (1024x1024, rendered natively, not upscaled).
Not shipped in the zip (`Tools/` is excluded, this file too).

## Summary (CurseForge "Summary" field, 256 characters max)

**EN**
> Plan your profession leveling, craft from a better window, and dress your whole interface in two themes. Every extra module is optional.

**FR**
> Planifie ta montée de métiers, crée depuis une meilleure fenêtre et habille toute ton interface en deux thèmes. Chaque module en plus est optionnel.

---

## Description (paste into the CurseForge description, Markdown)

# TemperedWorks

**An all-in-one interface for WoW Forever.** A profession leveling planner and crafting window at its core, plus optional modules for your HUD, loot, bags, gear, tooltips and more, in two themes: **Forge** (dark and gold) and **Tempered steel** (dark and blue).

*Formerly Craftwright.*

## Why TemperedWorks

- **Level your professions with a plan.** Pick a recipe for each skill range and see how many crafts you need, the materials, and the net cost after resale.
- **A crafting window that replaces the game's.** Category tree, search by recipe or reagent, favorites, reagent counts in your bags and bank, Create / Create All.
- **Everything is a module.** Turn on only what you want; each module has its own page in Settings. Nothing is forced on you.
- **Safe by design.** A module that errors is switched off automatically and can be re-enabled in one click. `/tw selftest` checks the addon against your client.

## Professions

- **Hub**: every profession with its skill progress and the next step of your route.
- **Recipes tab**: filters (favorites, have materials, skill-up, profitable, unlearned), follow a recipe, buy / sell / profit / ROI with Auctionator.
- **Route tab**: live craft estimates from the game's real difficulty thresholds, a materials and cost panel, and a **Craft xN** button for the active step.
- **Shopping list**: queue recipes or a whole route; materials are merged, with prices. A matching tab in the auction house lists what you are missing.
- **Spells tab**: Fishing, Find Herbs / Minerals, Smelting, Disenchant and other profession spells, draggable to your action bars.
- **Where to get a recipe**: required skill and reputation, plus the vendors, trainers and drops you have seen while playing, with a *Mark on map* button.

## Interface modules (all optional)

| Module | What it does |
|---|---|
| **Information bar** | A full-width bar of blocks (bags, micro menu, gold, clock…) at the top or bottom of the screen. |
| **Interface skin** | Dresses the game's own frames without moving them. |
| **Bags** | A bag window that replaces the game's, with a bank cache searchable across characters. |
| **Loot** | Fast loot, a compact loot window, a loot feed, roll frame and loot profit. |
| **Gear** | Shows direct upgrades only (Pawn aware), never a wall of outdated pieces. |
| **Tooltips, Minimap, Quest tracker, Zone name** | Restyled to match the theme. |
| **Visibility** | Fade interface elements with rules built from foldable cards and tokens. |
| **Meters, Dungeon tracker, XP pacing** | Damage / healing meters, dungeon income per hour, XP per hour with time to next level. |
| **Buff reminder, Food and drink, Flight timer, Comfort** | Small quality-of-life helpers (auto sell junk and repair, one-click food, flight progress…). |
| **Guide, Journal, Advisor** | A leveling guide by zone, a dungeon and raid journal (`/tj`), and short "what should I do next" suggestions. |
| **Unit frames, Nameplates, Raid frames** | Optional replacements, off by default. |

## Make it yours

- Two themes, switchable with `/tw theme`.
- **Accent colour**: recolour the gold with any class colour or your own (`/tw accent`).
- Window opacity, Simple / Advanced settings with a search box.
- **Presets**: save, export and import your whole setup under a name.
- Widgets are movable while the game's Edit Mode is open.
- English and French, following your game client.

## Install

1. Download the zip and extract it into `World of Warcraft/_retail_/Interface/AddOns/` so that both `TemperedWorks` and `TemperedWorks_Journal` are there (the journal data loads only when needed).
2. Start the game. A short first-run assistant helps you pick a theme and modules.
3. Type `/tw` to open the main window, `/tw settings` for the options.

## Compatibility

- Built for **WoW Forever** (Interface 16001).
- **Auctionator** (optional): prices and profit. Without it everything works except costs.
- **Pawn** (optional): gear upgrade scales. **TomTom** (optional): arrow skin.
- **Conflict**: disable `NaowhForever_Professions`; it covers the same profession window.

## Upgrading from Craftwright

Remove the old `Craftwright` folder, install TemperedWorks, then run `Tools/migrate_wtf.sh` once on your game folder to copy your settings, routes and favorites (nothing is moved or overwritten). `/crw` is now `/tw`; update any macro that used it.

## Commands

`/tw` main window · `/tw settings` · `/tw theme` · `/tw accent` · `/tj` journal · `/tw presets` · `/tw selftest` · `/tw errors` · full list in the README.

## Feedback

Bug reports and ideas: [GitHub issues](https://github.com/K0bus/TemperedWorks/issues). Please paste the output of `/tw selftest` (Copy button) in bug reports.

---

## Description FR (version française)

# TemperedWorks

**Interface tout-en-un pour WoW Forever.** Un planificateur de montée de métiers et une fenêtre de création au cœur de l'addon, plus des modules optionnels (HUD, butin, sacs, équipement, infobulles…), en deux thèmes : **Forge** (sombre et or) et **Acier trempe** (sombre et bleu).

*Anciennement Craftwright.*

- **Métiers** : hub, onglet Recettes (remplace la fenêtre du jeu), route avec estimation des créations et coût net, liste d'achats avec onglet à l'hôtel des ventes, sorts de métier, origine des recettes non apprises.
- **Modules (tous optionnels)** : barre d'informations, skin d'interface, sacs, butin, équipement (compatible Pawn), infobulles, minimap, suivi de quêtes, règles de visibilité, compteurs, suivi de donjon, XP/heure, guide de leveling, journal, conseiller, cadres d'unités / nameplates / groupe.
- **Personnalisation** : deux thèmes, couleur d'accent (couleur de classe ou libre), opacité, réglages Simple / Avancé avec recherche, presets exportables, widgets déplaçables via le mode Édition.
- **Installation** : extraire `TemperedWorks` **et** `TemperedWorks_Journal` dans `Interface/AddOns/`, puis `/tw`.
- **Compatibilité** : Auctionator (prix, optionnel), Pawn (optionnel). Conflit : désactiver `NaowhForever_Professions`.
- **Depuis Craftwright** : supprimer l'ancien dossier, lancer `Tools/migrate_wtf.sh` une fois. `/crw` devient `/tw`.
