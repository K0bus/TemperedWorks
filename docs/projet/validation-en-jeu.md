---
title: Validation en jeu - versions 1.140 a 1.147
type: note
tags:
- projet
- validation
permalink: temperedworks/projet/validation-en-jeu
---

# A valider en jeu (rien de 1.140.0 a 1.147.0 n'a ete lance dans le client, sauf l'affichage de la route vu sur capture en 1.146.0)

Preparation : `/reload`, `/tw errors` (vide), `/tw selftest` (copier le rapport), un scan complet de l'HV avec Auctionator.

## Route automatique (Couture, Alchimie, Forge)
- Pas d'erreur Lua, pas de blocage "Calcul... 99 %", temps de calcul acceptable (jusqu'a 3 passes de recherche).
- Rouleau de lin 1-50 : environ 120 crafts (modele lineaire de 1.145.0).
- Options (Reglages > Routes) : "Faire monter les prix avec la quantite", "Eviter les recettes vertes", "Valeur du temps". Comparer les routes avec/sans.
- "Soustraire ce que le marchand paie" (coche par defaut) : le coup net reste plausible.
- Lignes de la boite : trajets (Shortest Path Forever), outils a acheter, quetes, reputation, prix par quantite, revente.
- Routes de reference de Crafter's Journal (capture Couture 1-150) : la route reste differente (Sac en lin au lieu de gilet) : decision attendue.

## Fenetre de route
- Lignes d'apprentissage (rang, instructeur, patron "Obtenir Patron : ...", quete) et ligne "Apprentissages" dans le cout net : vu OK en 1.146.0.

## Guide de metier (1.147.0)
- Plus de pas de recolte : achats "a l'hotel des ventes" ; marchand seulement s'il est moins cher.
- Vendeur le plus proche correct depuis une capitale (Hurlevent : un vendeur de Hurlevent, pas Comte-de-l'Or) avec et sans Shortest Path Forever.
- Carte : icone de la cible, glyphe du type de pas, hauteur de la carte, deplacement par glisser sur la carte.
- Clics : fabriquer (fenetre du metier ouverte / fermee), achat HV (HV ouverte), achat marchand (une pile par clic), apprendre chez l'instructeur, utiliser l'objet de recette, cibler le PNJ proche, tooltip. Verifier chaque message.
- Etape de rang "Apprendre le rang suivant" : apparait au bon moment, validee quand le plafond monte.

## Donnees
- Cooldowns : widget de recharges inchange ; transmutations non proposees dans les routes.
- Recettes par quete (Alchimie "instructeur + butin") : potion de retablissement avec la mention de quete.

## Guide, achats et PNJ (1.148.0)
- Depuis plusieurs villes (Hurlevent, Forgefer, Auberdine) : le vendeur propose pour un fil/un patron est bien le plus proche (carte, route Shortest Path Forever). Avec Questie seulement, puis sans Questie (liste livree).
- Un achat a l'HV : l'etape se termine tout de suite ; la fabrication sans les objets (encore au courrier) dit de recuperer le courrier ; une fois le courrier pris le guide continue.
- Pas de ralentissement quand l'etape est un achat chez un marchand (jusqu'a 300 PNJ examines, memorises 5 s).

## Mode d'achat et courrier (1.149.0)
- Reglages > Guide de metier > Mode d'achat : "chaque tranche" par defaut ; passer a "chaque etape" puis "toute la route" reconstruit le guide ; le nombre d'etapes change.
- Un achat fusionne ("Acheter 438 x ...") : l'achat HV marche pour la quantite, l'etape se valide quand on a assez.
- Apres des achats HV : etape "Recuperez votre courrier : ..." avec l'icone de l'objet ; le bouton carte marque la boite aux lettres la plus proche (Hurlevent, Orgrimmar...) ; l'etape passe quand les objets sont dans les sacs ; avec la boite ouverte, le clic rappelle de prendre les pieces jointes.

## Banque, liste des etapes, apercu (1.150.0)
- Matériaux en banque : apres les achats, l'etape "Sortez de la banque : ..." apparait seulement s'il manque dans les sacs ; avec la banque ouverte le clic AFFICHE seulement quoi sortir en clic droit (1.152.2 : UseContainerItem est protege, plus de retrait automatique) ; sans stock en banque l'etape passe seule.
- "Recuperez votre courrier" : passe quand rien n'est en route, meme si des objets sont en banque.
- Bouton liste de la carte : ouvre la liste (etape courante en or, coches sur les etapes faites), clic sur une ligne = saut, ESC ferme, la liste suit l'etape courante ; l'infobulle du bouton montre les 3 etapes suivantes.

## 1.151.1 - 1.152.0
- Guide, étape d'achat HV : le clic sur la carte ouvre bien l'onglet « Liste d'achats » puis le popup (avec et sans Auctionator).
- Guide, étape fabriquer, métier fermé : un clic ouvre le métier sans fenêtre visible et lance le nombre de fabrications demandé. Si rien ne part (CraftRecipe refusé hors clic), le message « Cliquez de nouveau » doit apparaître et le second clic fabrique.
- Route : plus de longues séries de fabrications pour un gain minime ; rouleaux de tissu toujours fabriqués en amont ; temps de fabrication dans le dialogue d'analyse.

## 1.152.1 - 1.153.0
- Carte du guide : un clic ouvre bien le metier (bouton securise enregistre a l'appui et au relachement, 1.152.1). Si rien ne s'ouvre, relever le texte au survol de la carte.
- Apprendre un patron depuis l'objet (gilet bleu) : le clic lance `/use item:<id>` sans erreur ADDON_ACTION_FORBIDDEN ; avec la fenetre du marchand ouverte la carte demande de la fermer et le patron n'est PAS vendu (1.152.2).
- Etape banque : le message « Clic droit dans votre banque : N x ... » s'affiche, aucune erreur Lua.
- Icone d'une etape fabriquer = l'objet fabrique (le gilet), plus l'icone generique du metier (1.152.3).
- Route : le temps de fabrication du dialogue d'analyse suit les temps de lancement par recette (~3 s rouleau de lin, 5 s sac, 12,5 s gilet) ; reglage « Valeur du temps de fabrication » (10 or/h par defaut) ; verifier que la route n'a ni longue serie de fabrications pour un maigre gain ni perte des rouleaux fabriques en amont (1.153.0).
- Fabrication automatique metier ferme (1.152.0) : toujours a verifier, voir plus haut.
