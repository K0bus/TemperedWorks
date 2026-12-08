---
title: Ref API - C_BehavioralMessaging
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `BehavioralMessaging` (namespace `C_BehavioralMessaging`) : 1 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_BehavioralMessaging.SendNotificationReceipt(dbId, openTimeSeconds, readTimeSeconds)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (BehavioralMessaging)
- Arguments : dbId: NotificationDbId; openTimeSeconds: number; readTimeSeconds: number
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `BEHAVIORAL_NOTIFICATION`
- Arguments : notificationType: string; dbId: NotificationDbId

