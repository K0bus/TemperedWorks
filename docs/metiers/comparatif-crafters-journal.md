---
title: Metiers - comparatif Crafter's Journal et plan de progression
type: note
tags:
- metiers
- comparatif
- roadmap
permalink: temperedworks/metiers/comparatif-crafters-journal
---

# Crafter's Journal (CJ) vs TemperedWorks (TW) : analyse et plan

Source : lecture du code de `_forever_/Interface/AddOns/CraftersJournal` (v0.77.0, auteur Bruno, ~30 000 lignes de code + ~25 000 de donnees/traductions, commentaires en espagnol, 4 langues dont frFR). **Tout ce qui est dit sur CJ vient de la lecture du code, rien n'a ete lance en jeu.** Les faits d'API tires de CJ sont "non-teste" cote TW tant que `/tw selftest` ou une sonde ne les a pas confirmes.

**Regle** : on s'inspire des idees et des formules, on ne copie aucun code ni aucune donnee de CJ (licence inconnue, `NOTICE-FishLog.txt` montre qu'il integre du code tiers). Nos donnees restent generees depuis wago.tools / QuestieDB / CMaNGOS comme aujourd'hui.

## 1. Ce que CJ fait (carte fonctionnelle)

Positionnement : "la facon la moins chere de monter chaque metier et de completer sa collection de recettes". Dependances optionnelles : Auctionator, QuestieDB, TomTom, Shortest Path Forever, TSM (demande). Libs : LibStub, CallbackHandler, LDB, LibDBIcon (TW s'interdit les libs externes).

| Onglet / module | Fichiers | Contenu |
|---|---|---|
| **Subir profesiones** (portail + route) | `HomeUI`, `ProfessionUI` (6469 l.), `Planner` (4494 l.) | une carte par metier avec le cout 'niveau actuel -> max' ; vues Route / Profit / Materiaux / Recettes ; route la moins chere pas a pas |
| **Lista de compra** | `Shopping`, `ShoppingUI`, `AuctionUI`, `VendorUI` | listes par source (route / lot / calculatrice), achat a la AH par clic (le clic Blizzard reste au joueur), fenetre vendeur avec "Comprar todo" |
| **Ganar dinero** | `Earn` (1293 l.), `EarnUI`, `Market`, `History` | quoi fabriquer aujourd'hui avec les recettes CONNUES ; lot du jour ; vente sure au vendeur ; alertes marche ; recharges (cooldowns) ; filtres de profit minimum |
| **Inventario** | `InventoryUI`, `AuctionSellUI`, `Disenchant` | quoi vendre des sacs, ou (vendeur/AH), net apres commission, protection de l'equipement, valeur de desenchantement |
| **Inversiones** | `Invest`, `InvestUI`, `PriceHistory` | portefeuille achat/vente a prix moyen, historique de prix par jour (Auctionator) |
| **Merchant's Favor** | `Favor`, `FavorUI`, `Data/Crates` | caisses Waylaid : remplir au moindre cout (achat AH/vendeur ou fabrication) |
| **Calculadora** | `Calculator`, `CalculatorUI` | feuille de calcul d'une recette, prix editables, plusieurs calculs sauves |
| **Coleccion de recetas** | `Collection`, `CollectionUI`, `PatternsUI` | toutes les recettes du jeu, possedees/manquantes, d'ou vient chacune, quel alt la connait, alerte AH si un parchemin manquant apparait |
| **Farmeo** (en dev) | `Farm`, `FarmData`, `FarmUI` | enregistre des sessions de farm (butin par activite et par zone), or/heure, formats lus par une appli Windows |
| **Asistente** | `Assistant` | banniere flottante : etape courante de la route (acheter, banque, fabriquer, annoncer), fleche GPS, mode lot |
| **Transverse** | `Scanner`, `Keys`, `CommunityPrices`, `Export`, `WhatsNew`, `Options` (8 categories), `Waypoints` | scan AH propre, cles de sauvegarde par jeu/ruleset, prix communautaires (appli externe), export de route vers un site, ecran Nouveautes, instructeur/vendeur le plus proche |

## 2. Le coeur : le planificateur (`Planner.lua`)

C'est la que CJ est vraiment "une reference". Principes releves :

1. **Cout reel et non forfaitaire** : pour chaque point de skill, la recette de moindre cout *attendu* = materiaux pour `1/p` crafts moins ce que rapporte la revente. Les materiaux sont pris dans cet ordre : sacs (et banque) > recolte > fabrique aux etapes precedentes (si moins cher que vendre puis racheter) > vendeur > AH > fabrication.
2. **Echelle de prix de la AH** : on parcourt les encheres de la moins chere a la plus chere en decomptant ce qui est deja achete ; au-dela de l'offre, on paie la mediane (`ignoreSupply`). TW prend un seul prix unitaire.
3. **Vendeur vs AH** : un article vendeur n'est achete en AH que s'il est au moins 10 % moins cher (`VENDOR_EDGE = 0.9`).
4. **Intermediaires** (Light Leather, barres, rouleaux de tissu) : tout fabriquer ou tout acheter, jamais un melange ; la version la moins chere gagne (`INTERMEDIATE_CRAFT_COST`), jusqu'a 3 niveaux de profondeur.
5. **Probabilite de skill-up** : `p = (gris - skill) / (gris - jaune)` (x bonus), 1 sous le jaune, 0 au gris. Les points verts sont comptes avec de la malchance (`GREEN_RISK = 0.5` ecart-type) pour preferer une receta sure ; option "sans recettes vertes".
6. **Cout d'acquisition d'une recette** : frais d'instructeur reels (lus en jeu), parchemin (prix AH ou vendeur), seuil de rang (Apprenti/Compagnon/Expert/Artisan : 75/150/225/300), reputation, quetes de deblocage, bateau Merchant's Favor, faction/classe, liaison a la prise (BoP -> pas de revente AH).
7. **Autres details** : outils requis (Arclight Spanner), cooldowns partages (deux recettes au meme delai ne sont jamais proposees ensemble), temps de fabrication de la route, lissage anti zigzag (A, B 3 points, A), conversion des restes ("gaste ce qui reste"), commission + depot de la AH (5 %/2 h du prix vendeur, 15 %/25 % en AH neutre).
8. **Performance** : calculs en coroutines reparties par frame (`Jobs.lua`, budget 8 ms, 3 ms en arriere-plan, jamais en combat) ; plan rejoue a chaque changement de sacs/recettes apprises.

## 3. Comparaison point par point

Legende : **TW+** on fait mieux ou autre chose, **=** equivalent, **CJ+** CJ avance, **-** absent chez TW.

| Domaine | TW aujourd'hui | CJ | Verdict |
|---|---|---|---|
| Route 1-300 | `Craft/AutoRoute.lua` (193 l.) : DP sur cout forfaitaire par craft, `STEP_PENALTY`, 2 jeux de recettes (instructeur / +butin) | `Planner` + GPS : echelle de prix, revente, intermediaires, acquisition, risque vert, lissage | **CJ+** (le gros ecart) |
| Prix | un prix unitaire Auctionator (`ShoppingList.GetBuyPrice`) | prix par echelle + historique de scans + prix communautaires | **CJ+** |
| Probabilite de skill-up | `Calculator.lua` : zone verte interpolee, plancher 5 %, `SAFE_MULTIPLIER 1.18` | lineaire jaune->gris, bonus ajustable | a valider en jeu (voir 5) |
| Recettes/donnees | `Recipes.lua` (low/high/r/out/qty/ri), `Trainers`, `RecipeSources`, `ReagentSources`, hors-jeu `data-hub` | par metier : seuils, `fee`, `train`, parchemin + qualite, rep, unlock, bop, favor, faction, classe, basic ; `Sources` par objet ; `MatVendors` ; noms en 4 langues | **CJ+** sur la richesse des champs ; **TW+** sur la chaine de generation/validation (data-hub, extension) |
| Fenetre de metier | remplacement complet de la fenetre Blizzard (`Takeover`, recherche, filtres, favoris, barre de difficulte) | fenetre propre + petite fenetre "Ganar dinero" a cote de la fenetre du metier | **TW+** (integration fenetre), **CJ+** (suggestions a cote) |
| Liste d'achats | `Plan` + `ShoppingList` + onglet AH, achat via `AuctionList` | listes multiples sources, achat AH + vendeur, modes sac/caisse (par etape / route entiere), lot | **CJ+** |
| Rentabilite du jour | `ProfitTab` : cout/vente/profit/ROI statiques | `Earn` : lot du jour, alertes marche (stagnation, prix cloue, offre en hausse), profit minimum, demande TSM, cooldowns | **CJ+** (le 2e gros ecart) |
| Historique de prix | aucun | `History` (7 j, instantanes + "encore en vente"), `PriceHistory` (Auctionator par jour) | **CJ+** |
| Scan AH | lit Auctionator ; badge de progression (`AuctionScan`) | scan propre (`ReplicateItems`), budget par frame, decompte de la limite serveur de 15 min | **CJ+**, mais notre dependance a Auctionator est un choix assume |
| Guide pas a pas | `Craft/ProfGuide` + `Modules/ProfGuide` (HUD, waypoint Questie, validation auto) | `Assistant` (banniere, fleche GPS, lot, mode d'achat) | **=** (TW lie bien a Advisor/HUD) |
| Collection de recettes | `RecipesTab` + `Sources` + `/tw admin` | `Collection` : possedees/manquantes par metier, alts, alerte parchemin en AH | **CJ+** |
| Cooldowns | `CraftCooldowns` (widget HUD + alerte, vus en jeu) | integres aux routes et au lot | **TW+** (alerte), **CJ+** (planification) |
| Guides de collecte / farm | `GatherView`, `Farm` (zones, jamais de taux de drop) | `Farm` sessions enregistrees + `FarmData` | **CJ+** pour le suivi reel, **TW+** pour les guides |
| Inventaire/vente/desenchant | `AuctionSellList`, `PriceTip`, `LootProfit` | `Inventory`, `Disenchant`, protection de l'equipement | **=** / **CJ+** (desenchant) |
| Investissement, Calculatrice, Caisses | pas de portefeuille ; `SupplyCrates*` (Advisor) | onglets dedies | **-** (a juger : hors axe ?) |
| Plus-value TW | Hub metiers, themes, qualite de l'interface, Advisor, Navigation, Bags | - | **TW+** |
| Localisation | enUS/frFR | enUS/esES/deDE/frFR/ruRU (+ noms d'objets pour 4 langues) | = pour notre cible |
| Nouveautes / options | CHANGELOG, `Settings` unique | `WhatsNew` (ecran a la mise a jour), options par categorie | **CJ+** (WhatsNew) |

## 4. Plan de progression pour TemperedWorks (par priorite)

Priorites pensees pour *l'axe secondaire metiers* : on vise la qualite de la route et la liste d'achats, pas de cloner 10 onglets.

### P1 - fiabilite des routes (retour le plus eleve)
**Etat (1.140.0)** : fait = risque vert + option "sans vert" (point 4), lissage anti zigzag (5, partiel : pas de temps de fabrication), pont Shortest Path Forever (trajets vers les instructeurs, PNJ le plus rapide, route guidee), tests (6, partiel). **1.144.0** : recettes par quete et cooldowns generes depuis le client (qualite des parchemins, faction/classe et deblocage d'instructeur : rien d'exploitable dans les donnees). **1.143.0** : revente par quantite et intermediaires dans l'echelle (depot non modelise). **1.142.0** : outils (donnees generees) et echelle de prix modelisee (heuristique). **1.141.0** : barriere de reputation (items) et cooldowns vus en jeu memorises au niveau du compte. **Reste** : echelle de prix (1), revente/depot/intermediaires dans la DP, cooldowns lus des donnees, outils (2), cout d'acquisition complet (3). Tout est non verifie en jeu.

1. **Echelle de prix** : lire plusieurs prix par objet quand c'est possible (Auctionator ne donne que l'estimation, voir 6) ; sinon ajouter un modele de prix croissant avec la quantite (`+X %` par palier) pour que 400 minerais ne coutent pas `400 x prix unitaire`. Remplacer `MISSING_COST 20000` par une table de prix vendeur issue de `ReagentSources`.
2. **Cout reel dans `AutoRoute.Solve`** : revente nette (commission + depot), reutilisation des restes, **intermediaires fabriques** (`SelfCraft` existe : le brancher dans la DP avec "tout fabriquer / tout acheter"), outils requis, **cooldowns partages** pris dans la donnee plutot que `AR.COOLDOWN` en dur.
3. **Cout d'acquisition complet** : frais d'instructeur reels, parchemin AH/vendeur, rang requis (`RANK_BOOKS`), faction/classe/BoP. Remplacer l'estimation `trainerFrom(th, lead)` par des champs generes (`fee`, `train`, `unlock`, `rep`, `bop`).
4. **Risque vert** : ajouter un penalite d'ecart-type pour preferer une receta sure + option "sans recettes vertes".
5. **Lissage anti zigzag** et temps de fabrication de la route (`Spell cast time`, non-teste).
6. Tests : etendre `tests/test_autoroute.lua` avec ces cas (intermediaire, cooldown partage, outil, revente, zigzag).

### P2 - "Gagner de l'argent" au quotidien
1. **Historique de scans** (7 j) : instantane par objet (`min`, nb d'encheres, mediane, unites) pour les objets de metiers ; on le fait **alimenter** depuis l'estimation Auctionator a chaque ouverture de la AH, sans scan propre.
2. **Signaux de marche** (`Market`) : stagnation, prix cloue, offre en hausse -> etiquette bien/ojo/evitar dans `ProfitTab` ; aucune estimation de ventes (le jeu n'en donne pas).
3. **Lot du jour** : recettes connues, quantite plafonnee a 30 % de l'offre, profit minimum configurable, cooldowns prets ; envoi vers la liste d'achats.
4. Petite fenetre "a fabriquer" a cote de la fenetre du metier (module avec option, comme `AuctionSell`).

### P3 - donnees et collection
1. Etendre `Tools/build_recipes.py` / data-hub pour sortir `fee`, `train`, parchemin + qualite, `rep`, `unlock` (quete), `bop`, `class`, `faction`, `basic`, `cooldown group`, `tools`, intermediaires/conversions. Verifier chaque champ contre wago.tools (pas de copie de CJ).
2. **Collection** : par metier, possedees/manquantes + "connue par un alt" (`charDB`/compte), alerte quand un parchemin manquant apparait sur la AH (via l'estimation Auctionator).
3. Noms d'objets en `frFR` : nos listes passent deja par le client ; verifier que les routes ne dependent pas du nom anglais (CJ a eu le bug des transmutations en autres langues : reconnaitre par ID de sort).

### P4 - ergonomie
1. **Nouveautes** : un ecran/toast a la mise a jour (`Toast`/`Notices` existent) qui lit `CHANGELOG`.
2. Banniere/HUD : modes d'achat "par etape" / "route entiere", mode lot (voir P2).
3. Options par categorie dans `Settings` pour ce qui est metiers.

### P5 - a ne pas faire (ou a re-decider)
- Pas de scan AH propre, d'export vers site, de prix communautaires via appli Windows : contraire a "pas de dependance externe / donnees privees" et au statut d'axe secondaire.
- Investissements, calculatrice, caisses Favor : hors perimetre sauf demande (les caisses existent deja cote Advisor).
- Farmeo avec formats d'appli externe : un enregistreur de sessions interne n'a de sens que couple a `LootProfit`.

## 5. Points a verifier en jeu avant de decider

- **Formule de skill-up** : TW (plancher 5 % dans le vert + interpolation) et CJ (lineaire jaune->gris) different. Tester sur une receta orange/jaune/verte sur 50 crafts et comparer. A mesurer, pas a supposer.
- **`ReplicateItems`** existe dans `docs/blizzard-api/reference/C_AuctionHouse.md`, mais ni sa limite de 15 min ni son format de retour ne sont verifies chez nous.
- **Achat repete** : CJ espace ses achats vendeur de `BUY_GAP` (le serveur Forever ignore les achats trop rapproches). A confirmer sur `AuctionList`/futur "Comprar todo".
- **Depot AH** : 5 % du prix vendeur par tranche de 2 h (2/8/24 h = 5/20/60 %), 15 %/25 % en AH neutre (dit par CJ, non verifie).
- **Cles de sauvegarde** : CJ ecrit que depuis le patch client Forever du 21/11/2026, `GetRealmName()` renvoie une chaine vide et `GetRealmID()` 0 ; il passe a `gm<mode>-<faction>` avec `C_GameRules.GetCurrentGameModeRecordID` (14 PvP, 15 Normal) et a `<nom>-<GUID>` pour les personnages. **Non verifie chez nous.** TW utilise `GetRealmName` dans `Modules/Bags.lua:337` : si la valeur est vide, la cle devient `?-<nom>`, ce qui peut fusionner deux personnages de meme nom sur des serveurs differents et orpheliner les anciens caches de banque. A tester avec une sonde.

## 6. Contraintes a garder en tete
- Auctionator n'expose que l'estimation courante (`GetAuctionPriceByItemID`) ; CJ lit en plus `Auctionator.Database:GetPriceHistory` (interne, sous `pcall`) pour l'historique : fragile, a n'utiliser qu'avec garde-fous.
- Fenetre Blizzard des metiers : alpha 0, jamais `Hide()` (voir `docs/metiers/index.md`).
- Chaque ajout passe par `Theme.*`, `L[...]` + `frFR.lua`, bump de version, `bash tests/run.sh` ; rendu visuel non verifie tant qu'aucune capture n'est fournie.

Voir [[metiers/index]], [[metiers/routes-et-calcul]], [[metiers/recettes-et-prix]], [[axes/hotel-des-ventes]], [[axes/metiers]].
