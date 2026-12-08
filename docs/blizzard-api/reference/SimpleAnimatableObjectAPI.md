---
title: Ref API - SimpleAnimatableObjectAPI
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SimpleAnimatableObjectAPI` (fonctions globales) : 3 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CreateAnimationGroup(name, templateName) -> group`
- Statut : **verifie en jeu : present**
- Arguments : name: cstring?; templateName: cstring?
- Retours : group: SimpleAnimGroup
- Restrictions : SecretArguments=NotAllowed

### `GetAnimationGroups() -> groups`
- Statut : **verifie en jeu : present**
- Retours : groups: SimpleAnimGroup

### `StopAnimating()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)

