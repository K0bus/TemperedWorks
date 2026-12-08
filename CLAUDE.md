# TemperedWorks — guide de travail

Addon WoW **Forever** (Interface 16001, client **français**), tout-en-un. Axes principaux : **customisation de
l'interface**, **QoL**, **Conseiller / Advisor** (guides et infos), **hôtel des ventes + données Auctionator**, **guides
rédigés basés sur Questie**. Les **métiers** (origine du projet, ex-Craftwright) sont un axe secondaire. Code dans
`TemperedWorks/` (symlinké dans le dossier AddOns du jeu). L'utilisateur parle français : réponds en français, code et
commentaires en anglais. Vue d'ensemble : `docs/index.md`.

## Mémoire du projet
La documentation vit dans `docs/` (Basic Memory, projet `temperedworks`) : `projet/` (vision, architecture, conventions,
intégrations, outils), `axes/` (un par axe), `modules/` (modules majeurs), `blizzard-api/` (API Lua en jeu).
- Chercher d'abord dans la mémoire avant de relire des fichiers.
- Après chaque décision ou découverte utile, écrire ou mettre à jour une note (une note par sujet, pas de doublon).
- API Lua en jeu : ne rien affirmer qui ne soit marqué "verifie" (vu dans le vrai client : `/tw selftest`, `Tools/gen_api_list.py --import`, sortie de sonde) ; sinon "non-teste". Avant d'appeler une API : chercher dans `docs/blizzard-api/reference/` (signature, restrictions, statut vérifié). Consigner chaque découverte dans `docs/blizzard-api/`.
- Les .md hors `docs/` sont voulus : `CLAUDE.md`, `.claude/skills/*/SKILL.md`, `TemperedWorks/{README,CHANGELOG,LICENSES-DATA}.md` (livrés avec l'addon), README de `data-hub/` et `extension/`.
- Jamais de secrets (clés, tokens) dans les notes.

## Boucle de travail
1. Modifier le code → `bash tests/run.sh` (syntaxe luajit de tous les .lua + tests API factice, enUS **et** frFR).
2. Je ne peux pas lancer le jeu : tout rendu visuel est **non vérifié** tant que l'utilisateur n'a pas fait
   `/reload` et envoyé une capture. Le dire explicitement dans le compte rendu, ne jamais affirmer « ça rend bien ».
3. Art modifié → `python3 -I TemperedWorks/Tools/build_art.py` puis regarder `TemperedWorks/Tools/art/preview.png`.
4. Fin de tâche : résumer ce qui change, ce qui n'est pas vérifié en jeu, demander les captures utiles.

Extension navigateur : `extension/` (lit les pages Wowhead Forever sur clic, produit le texte pour `/tw admin` > Importer ; `node test.js`). Tests : `tests/` (run.sh, check_loc.py). Skills du projet (`.claude/skills/`) : `tw-verify`, `tw-art`, `tw-ui`, `tw-localize`, `tw-release`.

## Architecture (ordre de chargement = `TemperedWorks.toc`)
- `Locales/` : `L["Texte anglais"]` (l'anglais est la clé), `frFR.lua` pour le français.
- `Calculator.lua`, `Data/` (Recipes.lua généré, Gathering.lua écrit à la main), `Craft/` (recettes, favoris,
  prix Auctionator, filtres, plan, `Takeover` = remplacement de la fenêtre Blizzard).
- `Modules.lua` (registre de modules optionnels + bus d'événements unique, réglages par module `mod.db`/`mod.cdb`),
  `Migrations.lua` (migrations versionnées de `TemperedWorksDB`, `db.dbVersion` ; ajouter une étape en fin de liste),
  `UI/HUD.lua` (widgets déplaçables, `/tw hud`), `UI/Toast.lua` (notifications empilées, `/tw toast`).
  Nouveau module = `CW.Modules.Register(nom, {...})` ; ne jamais enregistrer d'événements ailleurs que via `mod:On`.
- `RouteManager.lua`, `ShoppingList.lua` : état des routes et de la liste d'achats (SavedVariables
  `TemperedWorksDB` / `TemperedWorksCharDB`).
- `UI/Theme.lua` : **toute** l'apparence (deux thèmes `forge`/`steel` : `Theme.THEMES`, `Theme.SetTheme`, réglage `db.theme`, art dans `Art/<thème>/`, `Glyph`/`Tab`/`Icon` partagés) (palette, polices, widgets, 9-slice, bannières, icônes). Les vues
  (`HubView`, `ProfessionView`, `RouteView`, `GatherView`, `UI/Craft/*`, `Settings`, `Minimap`) n'utilisent que
  l'API Theme ; `MainFrame` assemble la fenêtre.
- `Core.lua` : événements, DEFAULTS de la DB, `/tw`.
- Namespace partagé : chaque fichier commence par `local ADDON_NAME, CW = ...`.

## Règles UI (Theme)
- Pas de couleur/texture en dur dans les vues : passer par `Theme.*` (`Theme.Surface`, `Theme.SkinButton`,
  `Theme.CreateIcon`, `Theme.SetBanner`…). Chemins d'art : `Theme.Art.*`, `Theme.IconPath`, `Theme.GlyphPath`.
- Une frame skinnée (9-slice) a `SetBackdrop(nil)` : ne jamais appeler `SetBackdropColor` directement, utiliser
  `Theme.SetFill` / `Theme.SetBorderColor`. `Theme.CanSlice()` faux → repli plat obligatoire (garder les deux chemins).
- Les ornements qui doivent passer au-dessus du contenu vivent dans une frame overlay au niveau supérieur.
- Les textures sont réduites **sans mipmaps** : livrer chaque texture à ~sa taille d'affichage, sinon pixelisation.
- Pas de texte long dans des zones étroites : tester le chevauchement en frFR (textes ~30 % plus longs).
- Le client est localisé : polices `STANDARD_TEXT_FONT` pour le texte ; les titres utilisent `Theme.CreateTitle`
  (police serif du jeu `Fonts\MORPHEUS.TTF` sur clients latins, repli `STANDARD_TEXT_FONT`). Jamais de police embarquée.
- Opacité de fenêtre : réglage `windowOpacity` ; les textures de fond passent par `Theme.ApplyWindow` (enregistrées pour `Theme.ApplyOpacity`).

## Art (`TemperedWorks/Art/`, généré — ne pas éditer les .tga à la main)
- Source unique : `Tools/build_art.py` (thème acier dérivé du Forge par `to_steel()` ; logo = monogramme TW) (Pillow + numpy, supersampling ×4, TGA 32 bits non compressé, ~2 Mo).
- Original uniquement, aucune ressource Blizzard copiée. Direction : « forge sombre + or ».
- Glyphes de métiers `Art/Glyph/<skillLine>.tga` ; clés : 164 Forge, 165 Travail du cuir, 171 Alchimie,
  185 Cuisine, 186 Minage, 197 Couture, 202 Ingénierie, 333 Enchantement, 129 Secourisme, 182 Herboristerie,
  393 Dépeçage, 356 Pêche.

## Contraintes API Forever / pièges connus
- Fenêtre Blizzard des métiers : **alpha 0, jamais Hide()** (cacher ferme le métier et perd les données recettes).
- `NaowhForever_Professions` couvre la même fenêtre → conflit, à désactiver.
- Prix = Auctionator ; sans lui tout marche sauf les coûts.
- Ancien nom Craftwright : `Migrations.lua` étape 4 adopte `CraftwrightDB`/`CraftwrightCharDB` (déclarées dans le `.toc` jusqu'en 1.1), `Tools/migrate_wtf.sh` copie les fichiers WTF.
- Données recettes : `Tools/build_recipes.py` (wago.tools, cache vide obligatoire, voir README). Ne pas éditer
  `Data/Recipes.lua` à la main.
- Tests : l'API WoW est simulée (`tests/`), les fausses frames avalent tout appel `Capitalisé` : un test vert
  ne prouve **pas** qu'un appel existe dans le vrai client. Le chemin art n'est exercé que dans `test_art.lua`
  (définit `Enum.UITextureSliceMode` et `Minimap`).

## Conventions
- Versions : bump `## Version` dans le `.toc` à chaque lot livré ; README à jour (Features / Commands / Artwork).
- Toute chaîne visible passe par `L[...]` + ligne `frFR.lua` (voir skill `tw-localize`).
- Pas de dépendance externe (pas de Ace3/LibDBIcon) ; garder l'addon autonome.
- Dossier non versionné (pas de git) : avant un gros refactor, `cp -r TemperedWorks /tmp/…` ou demander un commit.
- Données privées : ne rien envoyer à des services externes.
