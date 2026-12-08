---
title: Ref API - C_EventScheduler
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EventSchedulerUI` (namespace `C_EventScheduler`) : 11 fonctions, 1 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EventScheduler.CanShowEvents() -> canShow`
- Statut : **verifie en jeu : present**
- Role : Returns true if there are any events eligible to show for the player.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : canShow: bool

### `C_EventScheduler.ClearReminder(eventKey)`
- Statut : **verifie en jeu : present**
- Role : Clears reminder on a scheduled event. Must use endTime to identify which specific instance in the case of repeating ones.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : eventKey: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EventScheduler.GetActiveContinentName() -> name`
- Statut : **verifie en jeu : present**
- Role : Returns the name of the continent with current events
- Retours : name: string
- Restrictions : MayReturnNothing

### `C_EventScheduler.GetEventUiMapID(areaPoiID) -> uiMapID`
- Statut : **verifie en jeu : present**
- Role : Will try to figure out a UiMap for an areaPOI.
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : areaPoiID: number
- Retours : uiMapID: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EventScheduler.GetEventZoneName(areaPoiID) -> name`
- Statut : **verifie en jeu : present**
- Role : Will try to figure out a map zone name for an areaPOI
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Arguments : areaPoiID: number
- Retours : name: string?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EventScheduler.GetOngoingEvents() -> events`
- Statut : **verifie en jeu : present**
- Role : Will request data from the server on a throttle
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : events: table<OngoingEventInfo>
- Restrictions : MayReturnNothing

### `C_EventScheduler.GetScheduledEvents() -> events`
- Statut : **verifie en jeu : present**
- Role : Will request data from the server on a throttle
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)
- Retours : events: table<ScheduledEventInfo>
- Restrictions : MayReturnNothing

### `C_EventScheduler.HasData() -> hasData`
- Statut : **verifie en jeu : present**
- Role : True if the server sent a list, even if the list had 0 events.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : hasData: bool

### `C_EventScheduler.HasSavedReminders() -> hasSavedReminders`
- Statut : **verifie en jeu : present**
- Role : Returns whether there are any event reminders saved. Can include reminders that have expired since set and haven't gotten removed yet. Has to be called after cvars are loaded.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Retours : hasSavedReminders: bool

### `C_EventScheduler.RequestEvents()`
- Statut : **verifie en jeu : present**
- Role : Requests events from the server, subject to throttle
- Usage dans l'UI Blizzard : 2 appels (UIPanels_Game)

### `C_EventScheduler.SetReminder(eventKey)`
- Statut : **verifie en jeu : present**
- Role : Sets reminder on a scheduled event. Must use endTime to identify which specific instance in the case of repeating ones.
- Usage dans l'UI Blizzard : 1 appels (UIPanels_Game)
- Arguments : eventKey: string
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `EVENT_SCHEDULER_UPDATE`
- Arguments : aucun documente

## Types

### `EventDisplayInfo` (Structure)
- Champs : hideTimeLeft: bool = False; hideDescription: bool = False; overrideAtlas: textureAtlas?; overrideTooltipWidgetSetID: number?

### `OngoingEventInfo` (Structure)
- Champs : areaPoiID: number; rewardsClaimed: bool = False; displayInfo: EventDisplayInfo

### `ScheduledEventInfo` (Structure)
- Champs : eventKey: string; eventID: number; areaPoiID: number; startTime: time_t; endTime: time_t; duration: time_t; hasReminder: bool = False; rewardsClaimed: bool = False; displayInfo: EventDisplayInfo

