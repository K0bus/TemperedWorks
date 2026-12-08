---
title: Ref API - C_EncounterTimeline
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `EncounterTimeline` (namespace `C_EncounterTimeline`) : 34 fonctions, 11 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_EncounterTimeline.AddEditModeEvents() -> loopTimerDuration`
- Statut : **verifie en jeu : present**
- Role : Adds a predefined set of events to the timeline for display in Edit Mode.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : loopTimerDuration: Seconds

### `C_EncounterTimeline.AddScriptEvent(eventInfo) -> eventID`
- Statut : **verifie en jeu : present**
- Role : Adds a custom event to the timeline.
- Arguments : eventInfo: EncounterTimelineScriptEventRequest
- Retours : eventID: EncounterTimelineEventID
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.CancelAllScriptEvents()`
- Statut : **verifie en jeu : present**
- Role : Cancels all custom timeline events, removing them from the timeline.

### `C_EncounterTimeline.CancelEditModeEvents()`
- Statut : **verifie en jeu : present**
- Role : Removes all Edit Mode events from the timeline.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)

### `C_EncounterTimeline.CancelScriptEvent(eventID)`
- Statut : **verifie en jeu : present**
- Role : Cancels a custom timeline event, removing it from the timeline.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.FinishScriptEvent(eventID)`
- Statut : **verifie en jeu : present**
- Role : Finishes a custom timeline event, removing it from the timeline.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.GetCurrentTime() -> currentTime`
- Statut : **verifie en jeu : present**
- Role : Returns the current timestamp used for rendering the timeline display.
- Usage dans l'UI Blizzard : 4 appels (EncounterTimeline)
- Retours : currentTime: Seconds

### `C_EncounterTimeline.GetEventColor(eventID, overrideTrigger) -> color`
- Statut : **verifie en jeu : present**
- Role : Returns the current color used to render timeline event.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID; overrideTrigger: EncounterEventColorTrigger?
- Retours : color: colorRGBA
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed, SecretWhenEncounterEvent

### `C_EncounterTimeline.GetEventCountBySource(source) -> count`
- Statut : **verifie en jeu : present**
- Role : Returns the number of present events in the timeline by their source type.
- Arguments : source: EncounterTimelineEventSource
- Retours : count: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_EncounterTimeline.GetEventHighlightTime() -> highlightTime`
- Statut : **verifie en jeu : present**
- Role : Returns the duration at which timeline events will be highlighted for imminency.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : highlightTime: Seconds

### `C_EncounterTimeline.GetEventInfo(eventID) -> info`
- Statut : **verifie en jeu : present**
- Role : Returns information about a timeline event. This data is generally expected to be static for the lifetime of an event.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID
- Retours : info: EncounterTimelineEventInfo
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed, SecretWhenEncounterEvent

### `C_EncounterTimeline.GetEventList() -> events`
- Statut : **verifie en jeu : present**
- Role : Returns an unsorted list of event IDs present in the timeline.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : events: table<EncounterTimelineEventID>

### `C_EncounterTimeline.GetEventState(eventID) -> state`
- Statut : **verifie en jeu : present**
- Role : Returns the current state of a timeline event.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID
- Retours : state: EncounterTimelineEventState
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.GetEventTimeElapsed(eventID) -> timeElapsed`
- Statut : **verifie en jeu : present**
- Role : Returns the elapsed duration of a timeline event.
- Arguments : eventID: EncounterTimelineEventID
- Retours : timeElapsed: Seconds
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.GetEventTimeRemaining(eventID) -> timeRemaining`
- Statut : **verifie en jeu : present**
- Role : Returns the remaining duration of a timeline event.
- Arguments : eventID: EncounterTimelineEventID
- Retours : timeRemaining: Seconds
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.GetEventTimer(eventID) -> duration`
- Statut : **verifie en jeu : present**
- Role : Returns a Duration object that tracks the elapsed duration of a timeline event. This object tracks the range [0, duration] of the event and automatically pauses its progression based on event state.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID
- Retours : duration: LuaDurationObject?
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.GetEventTrack(eventID) -> track, trackSortIndex`
- Statut : **verifie en jeu : present**
- Role : Returns information about the position of an event on the timeline.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID
- Retours : track: EncounterTimelineTrack; trackSortIndex: luaIndex?
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.GetSortedEventList(maxEventCount, maxEventDuration, excludeTerminalStates, excludeHiddenEvents) -> events`
- Statut : **verifie en jeu : present**
- Role : Returns a sorted list of event IDs present in the timeline from shortest to longest remaining durations, meeting the requirements of the specified filters.
- Arguments : maxEventCount: number?; maxEventDuration: Seconds?; excludeTerminalStates: bool = True; excludeHiddenEvents: bool = True
- Retours : events: table<EncounterTimelineEventID>
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.GetTrackInfo(track) -> trackInfo`
- Statut : **verifie en jeu : present**
- Role : Returns information for a single timeline track.
- Arguments : track: EncounterTimelineTrack
- Retours : trackInfo: EncounterTimelineTrackInfo
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.GetTrackList() -> tracks`
- Statut : **verifie en jeu : present**
- Role : Returns information about all timeline tracks.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : tracks: table<EncounterTimelineTrackInfo>

### `C_EncounterTimeline.GetTrackMaxEventDuration(track) -> maxEventDuration`
- Statut : **verifie en jeu : present**
- Role : Returns the maximum permitted event duration on a single timeline track.
- Arguments : track: EncounterTimelineTrack
- Retours : maxEventDuration: Seconds
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.GetTrackType(track) -> trackType`
- Statut : **verifie en jeu : present**
- Role : Returns the type of a single timeline track.
- Usage dans l'UI Blizzard : 3 appels (EncounterTimeline)
- Arguments : track: EncounterTimelineTrack
- Retours : trackType: EncounterTimelineTrackType
- Restrictions : SecretArguments=NotAllowed

### `C_EncounterTimeline.GetViewType() -> viewType`
- Statut : **verifie en jeu : present**
- Role : Returns the current view type of the timeline.
- Retours : viewType: EncounterTimelineViewType

### `C_EncounterTimeline.HasActiveEvents() -> hasActiveEvents`
- Statut : **verifie en jeu : present**
- Role : Returns true if the timeline contains any events in the active state.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : hasActiveEvents: bool

### `C_EncounterTimeline.HasAnyEvents() -> hasAnyEvents`
- Statut : **verifie en jeu : present**
- Role : Returns true if the timeline contains any events in any state.
- Retours : hasAnyEvents: bool

### `C_EncounterTimeline.HasPausedEvents() -> hasPausedEvents`
- Statut : **verifie en jeu : present**
- Role : Returns true if the timeline contains any events in the paused state.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : hasPausedEvents: bool

### `C_EncounterTimeline.HasVisibleEvents() -> hasVisibleEvents`
- Statut : **verifie en jeu : present**
- Role : Returns true if the timeline contains any events that are on visible tracks.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Retours : hasVisibleEvents: bool

### `C_EncounterTimeline.IsEventBlocked(eventID) -> blocked`
- Statut : **verifie en jeu : present**
- Role : Returns true if the event is in a 'blocked' state, where the cast for this event may not occur due to encounter conditions not being met.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID
- Retours : blocked: bool
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.IsFeatureAvailable() -> isAvailable`
- Statut : **verifie en jeu : present**
- Role : Returns true if the encounter timeline feature is available on this client.
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Frame)
- Retours : isAvailable: bool

### `C_EncounterTimeline.IsFeatureEnabled() -> isAvailableAndEnabled`
- Statut : **verifie en jeu : present**
- Role : Returns true if the encounter timeline feature has been enabled by the player. This function will always return false if the feature is not available.
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame, EncounterTimeline)
- Retours : isAvailableAndEnabled: bool

### `C_EncounterTimeline.PauseScriptEvent(eventID)`
- Statut : **verifie en jeu : present**
- Role : Pauses a custom timeline event, hiding it from the timeline. A paused event can later be resumed to show it again, or canceled.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.ResumeScriptEvent(eventID)`
- Statut : **verifie en jeu : present**
- Role : Resumes a custom timeline event, showing it on the timeline again if it is currently paused.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : RequiresValidTimelineEvent, SecretArguments=NotAllowed

### `C_EncounterTimeline.SetEventIconTextures(eventID, includeIcons, textures)`
- Statut : **verifie en jeu : present**
- Role : Updates a given vector of texture objects to reference art assets for icons associated with an event.
- Usage dans l'UI Blizzard : 2 appels (EncounterTimeline)
- Arguments : eventID: EncounterTimelineEventID; includeIcons: EncounterEventIconmask; textures: table<SimpleTexture>
- Restrictions : RequiresValidTimelineEvent, SecretArguments=AllowedWhenUntainted

### `C_EncounterTimeline.SetViewType(viewType)`
- Statut : **verifie en jeu : present**
- Role : Changes the view type for the timeline. This adjusts track layouts to be more appropriate for a specific mode and optimizes event processing.
- Usage dans l'UI Blizzard : 1 appels (EncounterTimeline)
- Arguments : viewType: EncounterTimelineViewType
- Restrictions : SecretArguments=NotAllowed

## Evenements

### `ENCOUNTER_TIMELINE_EVENT_ADDED`
- Role : Fired when an event has been added to the timeline.
- Arguments : eventInfo: EncounterTimelineEventInfo
- Restrictions : SecretWhenEncounterEvent

### `ENCOUNTER_TIMELINE_EVENT_BLOCK_STATE_CHANGED`
- Role : Fired when an event has transitioned into or out of a 'blocked' status.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_EVENT_COLOR_CHANGED`
- Role : Fired when an event has met a condition that should trigger a color change.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_EVENT_HIGHLIGHT`
- Role : Fired when an event has met a condition that should trigger its highlight glow animation.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_EVENT_REMOVED`
- Role : Fired when an event has been removed from the timeline. This is guaranteed to fire after an event has transitioned to a 'final' state such as Canceled or Finished, and will be delayed at least one game tick to allow for API queries to still access event data in OnUpdate scripts. This is fired post-removal of the event, and so queries using the supplied event ID will return nil.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED`
- Role : Fired when an event has changed state.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_EVENT_TRACK_CHANGED`
- Role : Fired when an event has changed track, or has been re-ordered within its existing track.
- Arguments : eventID: EncounterTimelineEventID
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_LAYOUT_UPDATED`
- Role : Fired when the layout of tracks on the timeline has been updated. This can include changes to the minimum or maximum durations of tracks.
- Arguments : aucun documente

### `ENCOUNTER_TIMELINE_STATE_UPDATED`
- Role : Signaled when conditions controlling the visibility of the encounter timeline are updated.
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `ENCOUNTER_TIMELINE_VIEW_ACTIVATED`
- Role : Fired when a new timeline view is being activated. This is fired after a full layout and timeline data update, allowing the UI to immediately query the API and get usable results.
- Arguments : viewType: EncounterTimelineViewType

### `ENCOUNTER_TIMELINE_VIEW_DEACTIVATED`
- Role : Fired when the current timeline view is being deactivated. The UI should clear all stored timeline event data and release all frames back to pools during this event.
- Arguments : viewType: EncounterTimelineViewType

## Types

### `EncounterTimelineEventFilter` (Structure)
- Champs : maxEventCount: number?; maxEventDuration: Seconds?; excludeTerminalStates: bool = True; excludeHiddenEvents: bool = True

### `EncounterTimelineEventInfo` (Structure)
- Champs : id: EncounterTimelineEventID; source: EncounterTimelineEventSource; spellName: string; spellID: number; iconFileID: fileID; duration: Seconds; maxQueueDuration: Seconds; icons: EncounterEventIconmask; severity: EncounterEventSeverity; isApproximate: bool

### `EncounterTimelineScriptEventRequest` (Structure)
- Champs : spellID: number; iconFileID: fileID; duration: Seconds; maxQueueDuration: Seconds = 0; overrideName: stringView = ; icons: EncounterEventIconmask?; severity: EncounterEventSeverity = Medium; paused: bool = False

### `EncounterTimelineTrackInfo` (Structure)
- Champs : id: EncounterTimelineTrack; type: EncounterTimelineTrackType; minimumDuration: Seconds?; maximumDuration: Seconds?; minimumEventIntroDuration: Seconds?; minimumEventGapDuration: Seconds?; maximumEventCount: number?; sortDirection: EncounterTimelineEventSortDirection?

