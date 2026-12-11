---
title: TemperedWorks - direction artistique (brief des icones)
type: note
tags:
- projet
- art
- icones
---

# Direction artistique : brief des icones

Brief utilise pour generer les planches d'icones (`assets/`, decoupees par `Tools/build_art.py` et le decoupeur de planches). Il definit le style commun ; chaque planche doit le respecter a la lettre.

## Objectif

Un jeu complet et coherent d'icones d'interface de jeu. Chaque icone doit partager le meme style, la meme epaisseur de trait, la meme taille et la meme palette pour pouvoir etre utilisee ensemble et decoupee automatiquement.

## Style global (a appliquer a chaque icone)

- Style : icone 2D plate minimaliste pour interface de jeu, formes vectorielles nettes
- Contour : trait dore fin, une seule ligne, couleur #c9a227
- Remplissage : bleu marine profond, couleur #1b2a3a
- Accent : parchemin #e8d9b5, en touches discretes, un seul petit detail au plus par icone
- Coins : angles arrondis simples quand la forme le permet
- Symetrie : composition symetrique ou centree
- Taille : encombrement visuel identique pour chaque icone, centree dans sa cellule
- Fond : entierement transparent
- Interdit : texte, lettres, chiffres, caracteres, scenes, ombres portees, degrades, filigranes, sculptures ornees, photorealisme, rendu 3D

## Format de sortie

- Une image par lot, contenant 12 icones en grille de 4 x 3
- Espacement genereux et egal entre les icones
- Chaque icone dans sa propre cellule carree de taille egale
- Fond transparent pour toute la planche
- Pas de legende, pas d'etiquette, pas de lignes de grille dessinees sur l'image

## Lots

### Lot 1 : navigation et actions
Menu hamburger, engrenage, fermer (X), fleche retour, fleche avant, chevron haut, chevron bas, plus, moins, recherche (loupe), actualiser (fleches circulaires), accueil.

### Lot 2 : etat et information
Coche, avertissement (triangle au point d'exclamation), erreur (cercle avec X), information (cercle avec i), aide (point d'interrogation dans un cercle), cloche, cadenas ferme, cadenas ouvert, etoile, coeur, oeil, oeil barre.

### Lot 3 : contenu et objets
Profil utilisateur, sac ou inventaire, livre, carte, bulle de chat, calendrier, horloge, filtre (entonnoir), tri (fleches haut et bas), telechargement, envoi, lien externe.

### Lot 4 : edition et systeme
Editer (crayon), corbeille, copier, enregistrer (disquette), bouton marche/arret, deconnexion (porte avec fleche), livre d'aide, reglages (curseurs), tableau de bord (grille de carres), cadre d'image, lien (chaine), partager.

## Regles de coherence

- Reprendre exactement la meme description de style pour les quatre lots.
- Garder l'epaisseur de trait et le rayon des coins identiques d'un lot a l'autre.
- Ne pas ajouter d'element decoratif qui ne fait pas partie du sens de l'icone.
- Si une icone est ambigue, preferer le symbole le plus courant et universellement reconnu.

## Checklist de qualite (a verifier pour chaque lot avant acceptation)

- [ ] Les 12 icones sont presentes et clairement separees
- [ ] Meme epaisseur de trait et meme taille sur toute la planche
- [ ] Fond entierement transparent
- [ ] Aucun texte ni trace parasite
- [ ] Palette limitee au bleu marine, au dore et au parchemin
- [ ] Chaque icone lisible a 32 px

## Livrable

Quatre planches PNG transparentes, une par lot, nommees :
- `batch1_navigation.png`
- `batch2_status.png`
- `batch3_content.png`
- `batch4_system.png`

## Lien avec les fichiers

- Planches decoupees : `assets/<famille>/{navy,white,solid}` (voir [[projet/conventions]]).
- Les planches d'icones pleines (sheets 21 a 26) suivent ce brief en variante pleine ; les planches de cadres et de controles (30, 31) sont la source des frames et des champs.
