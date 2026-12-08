---
title: Ref API - C_Trainer
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Trainer` (namespace `C_Trainer`) : 3 fonctions, 5 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Trainer.GetCategorizeTrainerUI() -> value`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (TrainerUI)
- Retours : value: bool

### `C_Trainer.GetTrainerType() -> trainerType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (TrainerUI)
- Retours : trainerType: TrainerType

### `C_Trainer.SetCategorizeTrainerUI(value)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (TrainerUI)
- Arguments : value: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `TRAINER_CLOSED`
- Arguments : aucun documente

### `TRAINER_DESCRIPTION_UPDATE`
- Arguments : aucun documente

### `TRAINER_SERVICE_INFO_NAME_UPDATE`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `TRAINER_SHOW`
- Arguments : aucun documente

### `TRAINER_UPDATE`
- Arguments : aucun documente

