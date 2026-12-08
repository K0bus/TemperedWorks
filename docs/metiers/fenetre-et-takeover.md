---
title: Metiers - fenetre, Hub et onglets
type: note
tags:
- metiers
- ui
permalink: temperedworks/metiers/fenetre-et-takeover
---

# Fenetre des metiers, Hub et onglets

- **`Craft/Takeover.lua`** (236 l.) : remplace la fenetre Blizzard en la **couvrant** (`ProfessionsFrame` ouvert a alpha 0 ; le cacher declencherait OnHide -> `CloseTradeSkill`). Notre fenetre s'affiche a la place. `/tw replace on|off`.
- **`UI/HubView.lua`** (352 l.) : metiers principaux (deux grandes lignes) et secondaires (grille de 3 colonnes) ; chaque carte montre la progression et la prochaine etape de la route, ou "Creer une route". Clic = ouverture en un clic (la fenetre du jeu s'ouvre, la notre suit) ; bouton x pour abandonner (confirmation) ; couleurs de carte reglables ; Maj+clic = lien de chat.
- **`UI/ProfessionView.lua`** (180 l.) : barre d'onglets. Metiers de fabrication : Recettes | Route | Liste d'achats | Rentabilite ; metiers de collecte : Guide ; tout metier avec sort connu : Sorts.
- **`UI/SpellsTab.lua`** (133 l.) + **`Craft/Spells.lua`** (107 l.) + `Data/ProfessionSpells.lua` : sorts donnes par le metier (peche, cherche herbes, fonte...) ; glisser sur une barre, clic pour lancer ; lignes = boutons securises (mise en page jamais touchee en combat). Ids de sorts = ids Classic, verifies en jeu avec `/tw spells`.
- **`Craft/Favorites.lua`** (28 l.) : favoris par personnage (reference), ecrits aussi vers le drapeau favori de Blizzard.
- **`Craft/Filters.lua`** (60 l.) : filtres sauvegardes par metier + recherche (nom de recette OU de reactif).
- **`Craft/Links.lua`** (66 l.) : lien de metier pour le chat ; le jeu ne le construit que metier ouvert, donc capture a chaque lecture, gardee par personnage (`charDB.tradeLinks[skillLine]`).
- **`UI/Craft/OwnerPanel.lua`** (229 l.) : volet sur le bord droit quand on inspecte le metier d'un autre (lien ou membre de guilde) : proprietaire, niveau ; apercu 3D seulement si l'unite est visible (cible, groupe, raid).
- Commandes : `/tw frames` (sauve la structure de la fenetre du jeu), `/tw dump [recipeID]`, `/tw sources`, `/tw admin`.

Suite : [[metiers/recettes-et-prix]], [[metiers/index]].
