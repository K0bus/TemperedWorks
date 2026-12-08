---
title: API in-game - methode de connaissance et sondes
type: note
tags:
- blizzard-api
- methode
- sondes
permalink: temperedworks/blizzard-api/methode-et-sondes
---

# Comment on connait l'API Lua de Forever (et comment la completer)

## Trois niveaux de preuve
1. **Doc Blizzard generee** ([[blizzard-api/reference/index]]) : 6624 fonctions, 1816 evenements, 1759 types, build **1.60.1.71309** (branche `forever` de Gethe/wow-ui-source). Donne signature, nilabilite, drapeaux de restriction, et l'usage dans l'UI Blizzard. **Ne prouve pas** le comportement ni la presence reelle (constate : 0 appel documente mais absent en jeu, [[blizzard-api/reference/ecarts-doc-vs-jeu]]).
2. **Resolution en jeu** : `/tw selftest` -> lignes `api:+Nom` / `api:-Nom` -> `gen_api_list.py --import` -> `tests/fixtures/api_reference.txt` (= `verifie en jeu`).
3. **Sonde de comportement** (a creer au besoin) : appeler la fonction en jeu et noter retours, types, secret values, erreurs.

## Regenerer la reference
```bash
git clone --depth 1 --branch forever https://github.com/Gethe/wow-ui-source.git /chemin/vers/wowui
python3 -I TemperedWorks/Tools/gen_api_reference.py /chemin/vers/wowui
```
(un checkout du depot public ; ne pas le mettre dans le projet). Le script relance tout, ecrase `docs/blizzard-api/reference/`.

## Decouvertes methodologiques (2026-12-08)
- Le doc de Forever est le **doc retail "Midnight" (12.x)** : memes systemes `C_*`, memes drapeaux `Secret*` -> d'ou les secret values ([[blizzard-api/auth-et-limites]]).
- `SecretArguments` vaut `AllowedWhenUntainted` pour 3686 fonctions, `AllowedWhenTainted` 176, `NotAllowed` 92 ; 20 familles `SecretWhen...Restricted` (unit stats, aura, power, identite d'unite...) detaillees dans [[blizzard-api/reference/restrictions]].
- `HasRestrictions` (281 fonctions) est porte par `C_AuctionHouse.StartCommoditiesPurchase`, protegee en jeu : hypothese que ce drapeau marque les fonctions a protection (1 seul cas verifie). `IsProtectedFunction` ne vise que des methodes de widgets.
- L'UI Blizzard est un guide d'usage : la note de chaque fonction indique combien d'appels et dans quels paquets (ex. `C_Item.GetItemInfo` : 94 appels). Pour voir le code : outil MCP `wow_ui_grep` (flavor forever).

## Sondes en jeu
### `/tw apiscan` (1.138.0 ; 1.138.1 resout aussi les noms appeles par l'addon)
`TemperedWorks/ApiScan.lua` : liste ce que le client expose **vraiment**, sans liste embarquee : membres de tous les `C_*`, fonctions globales definies par Blizzard (`issecurevariable` les distingue des globales d'addons, simplement comptees), **methodes** des principaux types de widgets (via `getmetatable(obj).__index` : Frame, Button, CheckButton, EditBox, ScrollFrame, Slider, StatusBar, Cooldown, Model, MessageFrame, Texture, MaskTexture, FontString, Line, AnimationGroup, Animation) et les tables `Enum` (membre=valeur), le tout date et estampille avec la build (`GetBuildInfo`). Stocke dans `TemperedWorksDB.apiscan` (~0,5 Mo de SavedVariables) ; `/tw apiscan clear` l'efface.
Procedure :
1. En jeu : `/tw apiscan` (un message resume les comptes), puis `/reload`.
2. Fichier : `WTF/Account/<compte>/SavedVariables/TemperedWorks.lua` (aucune installation du jeu sur cette machine : fournir le fichier ou son chemin).
3. Hors jeu : `python3 -I TemperedWorks/Tools/import_apiscan.py <fichier>` -> `tests/fixtures/api_scan.json` (le fichier est execute avec un environnement vide, jamais en confiance).
4. `python3 -I TemperedWorks/Tools/gen_api_reference.py <checkout wow-ui-source forever>` : chaque fonction documentee devient `present` ou `absent` d'apres le scan, et `reference/scan-en-jeu.md` liste : documentees mais absentes, presentes mais non documentees (a sonder), methodes de widgets non documentees, ecarts d'enums (valeurs et membres).
5. `/tw apiscan clear` + `/reload` pour alleger les SavedVariables.
**Premier essai reussi (2026-12-08)** : `getmetatable(frame).__index` est bien une table de methodes (218 pour Frame, 260 Button, 297 EditBox...), `issecurevariable` existe (373 fonctions globales non securisees, a part). Fichier : `WTF/Account/<compte>/SavedVariables/TemperedWorks.lua` sous `Games/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_/` (Wine, Battle.net).
Resultats : [[blizzard-api/reference/scan-en-jeu]] et [[blizzard-api/index]]. Une fonction `C_*` documentee et absente est surtout interne/securisee/Mac ; toutes les methodes de widgets scannees sont documentees.
Piege : une fonction **Blizzard remplacee ou « tainted » par un addon** devient non securisee : elle est classee dans `insecure` (1.138.1), pas « absente » ; le scan 1.138.0 ne la distinguait pas de l'absent.

### Sondes envisagees (non implementees)
| Commande | But |
|---|---|
| `/tw apiprobe Nom [args]` | appeler une fonction **sans effet de bord** avec des arguments donnes et afficher nombre/types des retours, `issecretvalue`, erreur eventuelle (pcall) |
| `/tw eventlog Evenement [n]` | enregistrer les n prochaines occurrences d'un evenement avec leurs arguments reels (ordre, types, secrets) |
| `/tw apiflags Nom` | dire si une fonction est protegee (`issecurevariable`, `InCombatLockdown`, test hors combat/en combat) |
Regle : une sonde ne doit jamais appeler une fonction protegee, destructive (supprimer, acheter, envoyer) ou qui ouvre une fenetre ; liste blanche/noire a definir.

## Retrouver une fonction ou un evenement (Basic Memory)
- Le plus precis : `bm_search(query="LOOT_OPENED", lines=2, project="temperedworks")` renvoie les lignes exactes (signature, arguments) sans charger la note entiere (les notes `C_Container`, `Unit`... font 25-60 Ko).
- Ou : `bm_read(identifier="blizzard-api/reference/C_Loot.md", section="`LOOT_OPENED`")` pour une seule fonction/evenement (titre de section = nom entre accents graves).
- Restrictions d'un drapeau : `blizzard-api/reference/restrictions.md`, section du drapeau. Verifie 2026-12-08 sur `LOOT_OPENED` (autoLoot, isFromItem).
