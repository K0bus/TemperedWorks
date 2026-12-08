---
title: API in-game Blizzard (Forever) - index
type: note
tags:
- blizzard-api
- in-game
- index
permalink: temperedworks/blizzard-api/index
---

# Memoire de l'API Lua en jeu (client Forever, Interface 16001)

Perimetre : l'API Lua de l'addon (pas l'API web Blizzard). Regle : n'ecrire "verifie" que pour ce qui a ete observe dans le vrai client ; sinon `non-teste`. Etat au 2026-12-08.

- [[endpoints-verifies]] - APIs presentes verifiees (499), statuts, comment re-verifier
- [[impossible-ou-non-expose]] - APIs absentes (96) et leurs remplacements
- [[auth-et-limites]] - secret values, fonctions protegees, combat, debit
- [[pieges]] - comportements surprenants
- [[methode-et-sondes]] - niveaux de preuve, regeneration de la reference, sondes envisagees
- [[blizzard-api/reference/index]] - reference complete generee (6624 fonctions, 1816 evenements, 1759 types)

## Reference complete generee (6624 fonctions, 1816 evenements, 1759 types)
[[blizzard-api/reference/index]] : une note par systeme d'API (`C_Item`, `C_Container`, `Unit`...) avec arguments, retours, drapeaux de restriction (secret values...), usage dans l'UI Blizzard, **statut verifie en jeu** et usage par TemperedWorks ; [[blizzard-api/reference/restrictions]] (index par drapeau) ; [[blizzard-api/reference/ecarts-doc-vs-jeu]] (la doc ne ment pas sur l'absent : 0 appel documente mais absent en jeu ; 223 appels presents sans signature). Source : doc API generee de Blizzard, branche `forever` de Gethe/wow-ui-source (build **1.60.1.71309**), lue par `TemperedWorks/Tools/gen_api_reference.py` (+ `gen_api_reference_dump.lua`, luajit) ; a relancer a chaque nouveau build : `python3 -I TemperedWorks/Tools/gen_api_reference.py <checkout wow-ui-source forever>`.

## Scan du client (2026-12-08)
[[blizzard-api/reference/scan-en-jeu]] : `/tw apiscan` sur le client **1.60.1.71309** (frFR) a liste **11015 fonctions** (4945 membres de 272 namespaces `C_*`, 6070 globales Blizzard, 373 fonctions globales non securisees a part), les methodes de 16 types de widgets et **1913 enums**. Contre la doc : 65 fonctions `C_*` documentees absentes (surtout `C_PingSecure`, `C_SecureTransfer`, `C_MacOptions`, `C_CombatLogSecure`), 10 globales (outils de debug), 13 enums absents ; 0 methode de widget non documentee. Les 588 noms de l'addon sont tous resolus (499 presents, 96 absents). Methode : [[blizzard-api/methode-et-sondes]].

## Outils deja en place
- `/tw selftest` (en jeu) + `TemperedWorks/Tools/gen_api_list.py` (`--check`, `--accept`, `--import`) + `tests/fixtures/api_reference.txt` : detection des changements d'API.
- MCP `wow_api_search flavor=forever` : existence et signature d'apres les donnees du client, sans test de comportement.

## A faire a chaque decouverte
Ajouter une ligne dans la note du sujet (statut, date, version, source = "teste par nous" + version CHANGELOG ou sortie de sonde).
