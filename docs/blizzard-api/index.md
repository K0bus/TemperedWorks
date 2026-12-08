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

- [[endpoints-verifies]] - APIs presentes verifiees (389), statuts, comment re-verifier
- [[impossible-ou-non-expose]] - APIs absentes (76) et leurs remplacements
- [[auth-et-limites]] - secret values, fonctions protegees, combat, debit
- [[pieges]] - comportements surprenants

## Outils deja en place
- `/tw selftest` (en jeu) + `TemperedWorks/Tools/gen_api_list.py` (`--check`, `--accept`, `--import`) + `tests/fixtures/api_reference.txt` : detection des changements d'API.
- MCP `wow_api_search flavor=forever` : existence et signature d'apres les donnees du client, sans test de comportement.

## A faire a chaque decouverte
Ajouter une ligne dans la note du sujet (statut, date, version, source = "teste par nous" + version CHANGELOG ou sortie de sonde).
