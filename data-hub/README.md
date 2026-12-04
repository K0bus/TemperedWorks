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
