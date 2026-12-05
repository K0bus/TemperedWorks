# TemperedWorks Data Hub (phase 1, socle)

Outil interne, stdlib Python uniquement pour l'instant. Spec complète : fiche projet (§1-20).

    python3 -I tests/test_hub.py                                   # tests
    python3 -m hub.legacy ../TemperedWorks/Data hub.db          # import legacy (origin=legacy)
    python3 -m hub.gaps hub.db                                  # rapport des trous A/B/C/D par métier

Fait : schéma (§7, sous-ensemble), import des données actuelles de l'addon, calcul des trous.
Pas encore fait : import_client (CASC), jobs GitHub, API, UI, alertes, export Lua (phases 1b-4).
Écart connu : le sort 461692 est listé sous deux métiers (cuir + couture) ; `recipe.id` = sort => premier gagne.
Limite du rapport : seuls les formateurs sont importés ; `RecipeSources.lua` est vide et les recettes à objet
(`ri`) s'obtiennent chez un vendeur/drop => la liste A est surestimée tant que Questie/Drop Tables ne sont pas importés.

## Import client (CASC)
    cd casc && npm i && node export.mjs ../snapshots/classic_beta     # DB2 -> JSON (compte ~10 min la 1re fois)
    cd .. && python3 -m hub.import_client snapshots/classic_beta hub.db

`export.mjs` lit CASC directement (pas wago.tools). Produit : `wow_classic_beta` = build 1.60.1.71091
(`wowf` = 1.60.1.71139 existe aussi) ; **à confirmer que c'est bien le produit Forever** (point ouvert §19.1).
Node < 26 : la lib exige `Temporal` et `Map.getOrInsert`, polyfillés dans le script.
Vérifié : même jeu de 1959 recettes que `Recipes.lua` (build 71037), 0 changement entre 71037 et 71091.
Les `-I` ne marchent pas avec `-m hub.*` (isole le dossier courant) : lancer sans.

## Import QuestieDB
    python3 -m hub.import_questie hub.db            # télécharge data/Forever/ (item + npc), importe
    python3 -m hub.import_questie hub.db --no-fetch # réutilise snapshots/questie

Pour chaque objet-recette : vendeurs (`vendor`), PNJ (`drop`), objets du monde (`object`), récompenses de quête (`quest`),
origine `questie`, confiance 2, `unconfirmed`. Sauté si le commit amont n'a pas changé, bloqué si le nombre d'objets chute.
Résultat au commit 52c3eea : 14889 objets lus, 78780 acquisitions pour ~500 recettes (liste A : ~1050 sur 1959 recettes).
Limites : les `drop` listent tous les PNJ de la table (≈255 par recette, beaucoup de drops aléatoires, sans taux) ;
`zone` = id de zone brut du PNJ ; pas de prix (ItemSparse non exporté) ; les recettes sans objet-recette ne sont couvertes que
par les formateurs `legacy`.

## Jobs et planificateur
    python3 -m hub.jobs run check_build|questie|gaps|digest [hub.db]
    python3 -m hub.jobs serve [hub.db]     # check_build quotidien, questie + digest hebdo

Env : `ALERT_CHANNEL` (`discord` ou `ntfy`, vide = journal seul), `ALERT_WEBHOOK_URL`, `STALE_DAYS` (14), `CASC_PRODUCT`,
`ANOMALY_THRESHOLD`. Alertes : nouveau build, trous (A-D), import bloqué/échoué, source figée, digest ; dédoublonnées sur 24 h,
toutes écrites dans `alert_log`. Un job qui plante alerte et n'arrête pas le planificateur.
Mesure réelle : A = 993, B = 411 recettes (sur 1959) après Questie. Planificateur maison (boucle d'une minute) au lieu d'APScheduler.
Pas fait : autres dépôts GitHub (Drop Tables, pfQuest, classic-db, VMaNGOS : formats non vérifiés), rotation des snapshots,
Dockerfile, envoi webhook non testé en réel (testé avec un faux `send`).

## API et interface web
    python3 -m venv .venv && .venv/bin/pip install -r requirements.txt     # une fois
    DB_PATH=hub.db .venv/bin/python -m hub.web                              # puis ouvrir http://127.0.0.1:8000

Pages : tableau de bord, file des manques (A-D, filtres), recettes, détail d'une recette (confirmer / rejeter / conflit),
diff par build, imports (lancer les jobs). L'API est documentée sur `/docs` (spec §11 sauf `export/lua`, phase 4).
`API_TOKEN` : si défini, jeton obligatoire (en-tête `Authorization: Bearer` pour l'API, page `/login` pour le navigateur) ;
vide = pas d'authentification, à réserver à un usage local (écoute sur 127.0.0.1 par défaut, `HOST`/`PORT` pour changer).
`fastapi` est épinglé à 0.115.12 : la 0.165 plante avec opentelemetry-api 1.46. Tests : `.venv/bin/python -I tests/test_web.py`.

## Export Lua
    python3 -m hub.export hub.db [--out FILE] [--max-drops 10]     # écrit export/RecipeSources.lua (rien n'est installé)
ou page **Export Lua** du hub (aperçu, statistiques, téléchargement ; API `GET /api/export/lua`). Copier le fichier dans
`TemperedWorks/Data/RecipeSources.lua`, puis `/reload` en jeu. Format = celui que lit `Craft/Sources.lua` (`CW.RecipeSourcesSeed`),
plus les champs `confirmed` et `origin`. Déterministe. Ignorés : sources rejetées, formateurs `legacy` (déjà dans `Trainers.lua`),
entrées sans nom, drops Questie des recettes qui en ont plus de `--max-drops` (tables de drops aléatoires ; l'addon lit Questie lui-même).
Les noms viennent de la table `entity` (remplie par `hub.import_questie`, relancer avec `--force` après mise à jour) ou de l'extension.
Pas de coordonnées : l'addon les retrouve par le nom via Questie. L'affichage « vérifié / non confirmé » dans l'addon n'est pas fait.

## Scanner en jeu (phase 5)
L'addon note déjà ce que tu vois (fenêtre de vendeur, d'entraîneur, butin) ; depuis la 1.68 il garde aussi l'id du PNJ ou de l'objet du
monde, le build et l'heure. Après une session de jeu, `/reload` (ou déconnexion) pour écrire les SavedVariables, puis :

    python3 -m hub.scan_import ".../WTF/Account/<COMPTE>/SavedVariables/TemperedWorks.lua" --dry-run   # voir ce qui partirait
    python3 -m hub.scan_import ".../SavedVariables/TemperedWorks.lua"                                   # envoyer au hub (127.0.0.1:8000)

Option `--hub URL`, `--token` (ou `API_TOKEN`). Origine `ingame`, confiance 4, statut `confirmed` : une source déjà connue (Questie,
Wowhead…) pour la même recette et le même PNJ devient confirmée, une nouvelle est ajoutée. Renvoyer le même fichier ne duplique rien.
Les anciennes entrées sans id (nom seulement, dans la langue du client) sont ignorées et comptées. Testers : même commande sur leur fichier.

## Données pour les guides de métier
Les guides sont **calculés par l'addon**, jamais par le hub : le hub ne fournit que des données. `hub.import_client` remplit `item_info`
(prix d'achat, compétence requise) et `hub.import_questie` remplit `item_source` (vendeurs, objets du monde, quelques créatures) et la
faction des PNJ. `python3 -m hub.export` écrit aussi `export/ReagentSources.lua` (où acheter / récolter chaque composant), à copier dans
`TemperedWorks/Data/ReagentSources.lua`.

## Données de farm (issue #3)
    python3 -m hub.import_farm hub.db                                  # lit snapshots/questie (après import_questie), remplit farm_*
    python3 -m hub.export hub.db --farm-out export/Farm.lua            # écrit Farm.lua (--guide pour un autre Guide.lua)
`Farm.lua` (`CW.Farm`, ~160 Ko, rien n'est installé) : `C` créatures (nom, niveaux, rang), `Z` par zone du Guide les créatures non élites de
la tranche de niveau (±3), les plus denses d'abord, `E` élites et rares à part (pour les pins de la carte), `I` par composant de métier les
créatures et objets du monde qui le lâchent, `O` noms des objets. **Questie n'a aucun taux de drop** : le classement n'utilise que la densité
(`n` points d'apparition, centre `x`/`y`) et le niveau ; ne jamais afficher de pourcentage. Noms en anglais (comme Questie) : à localiser côté addon.
