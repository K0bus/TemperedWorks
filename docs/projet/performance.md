---
title: Performance - protocole de mesure
type: note
permalink: temperedworks/projet/performance
---

# Performance : protocole de mesure

Tout se mesure **en jeu** (les tests hors-jeu utilisent une API factice : aucun timing n'y est représentatif).

## Outils (verifie : code present, rendu non verifie en jeu)
- `/tw prof on` puis jouer ~1 min, puis `/tw prof` : coût par module (ms, appels, KB alloués), section **Startup** (OnEnable de chaque module, mesuré en continu), top callbacks et top allocateurs. `/tw prof reset` remet à zéro.
- `/tw mem start|mark <texte>|gc|stop` puis `/tw mem` : mémoire dans le temps (fuites : regarder le plancher après `gc`).
- Barre d'infos (module InfoBar) : CPU/mémoire par addon (CPU exige `scriptProfile` = 1).

## Couverture de `/tw prof`
Mesurés : handlers d'événements, `mod:Every`, et tout `OnUpdate` passé par `CW.Modules.Wrap(label, fn)`.
Enveloppés (1.138.x) : Toast, NavMap (overlay + minimap), AuctionScan, SpellBook, Navigation, TomTomSkin, Notices, Takeover (watch), Theme (sprites, défilement), Tooltips, Visibility, BagsExtra, UnitFrames, InfoBar.
**Non enveloppés** (volontairement) : drags (Minimap, Skin, InfoBar, Visibility, MinimapClock, HUD), animations de modèles (HomeView, RecapView), `Visibility` ligne ~1060 (page de réglages), BuffReminder (one-shot).
Règle : tout nouvel `OnUpdate` permanent passe par `CW.Modules.Wrap`.

## Protocole
1. `/reload`, `/tw prof on`, scénario fixe (ville 1 min, combat, ouvrir sacs/HV/carte), `/tw prof`, envoyer le rapport.
2. Comparer avec modules coupés un par un (`/tw modules`) si un module domine.

## Résultats (rapports /tw prof en jeu, ~100 s chacun)
Mesuré (verifie en jeu) :
- Visibility : 14,6 -> ~2 ms/s ; ticker 39 -> 5,6 Ko/appel (`animate` au repos 10x/s, cache des enfants dans `over`).
- Buttons : ticker sans allocation (plus de table par bouton) ; reste ~0,43 ms/appel, 5x/s (UpdateState sur ~100 boutons).
- Auras : ticker saute les boutons déjà stylés (compteur de génération) : 0,44 -> 0,115 ms.
- QuestZone : expiration de sécurité du cache `Log.Entries` 3 -> 15 s.
- Nameplates : `build` = 7 appels x 9 ms x 1,5 Mo (cadres réutilisés par le jeu, coût unique par plaque) ; un `attach` normal ~1,4 ms / 28 Ko.
Laissé tel quel : Bags extra button (scan des sacs toutes les 2 s, ~30 Ko/s), Loot (coût seulement pendant un jet de dés), Nameplates build (une fois par plaque).
Total addon : ~24 ms/s au départ -> ~17 ms/s (environ 1,7 % d'un coeur), sur un scénario plus chargé en plaques.
