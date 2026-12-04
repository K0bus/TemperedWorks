# Sources de données et licences

Pas un avis juridique. À vérifier avant toute redistribution dans le paquet de l'addon (spec §17.5, §19.4).

| Source | Utilisée par | Licence constatée |
|---|---|---|
| Tables du client Forever (DB2) | `hub.import_client` | Données du jeu (Blizzard) |
| QuestieDB (`Questie/QuestieDB`, `data/Forever/`) | `hub.import_questie` | `LICENSE.md` : contenu importé de Questie sous la licence de Questie (GPL, nombreux contributeurs) ; section « all rights reserved disclaimer » propre à QuestieDB, **non lue en entier**. Le dépôt n'a pas de fichier LICENSE reconnu par GitHub. |
| Données `legacy` (addon actuel) | `hub.legacy` | Trainers : CMaNGOS classic-db (GPL-3.0) ; recettes : DB2 via wago.tools |

Attribution : QuestieDB (https://github.com/Questie/QuestieDB), commit enregistré dans `import_run.source_ref`.
