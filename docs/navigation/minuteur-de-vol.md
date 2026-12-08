---
title: Navigation - minuteur de vol (Flight)
type: note
tags:
- navigation
- flight
permalink: temperedworks/navigation/minuteur-de-vol
---

# Minuteur de vol (sous-module Flight)

`Modules/Flight.lua` (239 l.), partie "Flight timer" du module Navigation (sous-page de reglages ; option `flight` active par defaut, `width` 160-480). Widget HUD sans bordure pendant un vol : une marque ailee avance sur une barre vers la destination avec le temps restant.
- **Le client ne donne aucune duree de vol** : temps = longueur de route / vitesse. Longueurs = yards voles de chaque saut (`Data/FlightRoutes.lua`, table TaxiPath du jeu, la meme que les autres minuteurs Forever), additionnes sur les sauts de la route choisie (`F.RouteYards`). Vitesse **30,4 yd/s** (ajustee sur des vols mesures), corrigee par chaque vol termine (agregat interne, `F.Record`/`F.Speed`). Une route deja volee utilise **son propre temps mesure** (stocke sans le talent Frequent Flier, +20 % de vitesse : `speedMult`). `F.Estimate(db, key, yards, mult)`.
- Carte de vol : l'infobulle de chaque destination donne son temps ; une estimation non confirmee par un vrai vol s'affiche avec "~".
- Demande d'atterrissage : la route s'arrete au prochain arret (minuteur et nom suivent) et ce vol n'apprend rien (`F.Retarget`). Un `/reload` en vol ne montre que le temps ecoule (le client ne donne ni destination ni progression).
- Donnees apprises : `db.routes` (compte), `presetSkip = { routes = true }` (pas exportees dans un preset). Un minuteur garde sans Navigation active entraine l'activation de Navigation (fusion de modules, 1.131.0).
- Sert aussi la planification : `flightSecs` dans [[navigation/planification]].
- Prendre un vol ne s'automatise pas (`TakeTaxiNode` protege) : seul le bouton recommande peut etre mis en evidence (hook `TaxiNodeOnButtonEnter`) - plan, non verifie.
Voir [[navigation/index]].
