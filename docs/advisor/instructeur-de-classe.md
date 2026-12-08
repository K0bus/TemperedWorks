---
title: Advisor - Instructeur de classe
type: note
tags:
- advisor
- instructeur
permalink: temperedworks/advisor/instructeur-de-classe
---

# Class trainer (instructeur de classe)

- **`Modules/ClassTrainer.lua`** (296 l., categorie advisor) : chaque sort et rang vendu par un instructeur de classe (niveau, prix, quels instructeurs), pour votre classe ou une autre. Base livree `Data/ClassTrainers.lua` (1587 l., valeurs Classic, genere par `Tools/build_class_trainers.py`) ; **chaque fenetre d'instructeur ouverte la remplace** par les chiffres du client et memorise ou l'instructeur se tient (aussi pour les metiers : prix et skill requis stockes, prioritaires partout, y compris l'auto-route).
- **`UI/TrainerView.lua`** (219 l.) : `/tw trainer [CLASSE]`, menu minimap, bouton du Hub : sorts/rangs groupes par sort (clic = tous les rangs), etat appris / disponible / niveau trop bas, filtre A apprendre / Disponible / Tous, totaux, instructeurs de votre faction du plus proche, bouton carte.
- Non verifie en jeu : `GetTrainerServiceSkillReq` sur ce client (le pre-requis n'est stocke que si elle repond), et que les ids de sorts Classic = ceux de Forever pour les recettes couvertes.
- Test : `tests/test_classtrainer.lua`. Voir [[advisor/index]], [[metiers/sources-et-donnees]].
