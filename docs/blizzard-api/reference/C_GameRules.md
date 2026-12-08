---
title: Ref API - C_GameRules
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `GameRules` (namespace `C_GameRules`) : 30 fonctions, 7 evenements, 3 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_GameRules.AccountHasSDEnabled() -> isSDEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared, BarbershopUI, CharacterCreate)
- Retours : isSDEnabled: bool

### `C_GameRules.AutoConnectToGameModeRealm(gameModeRecordID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameModeSelect)
- Arguments : gameModeRecordID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.DoesGameModeHavePromo(gameModeRecordID) -> hasPromo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameModeSelect)
- Arguments : gameModeRecordID: number
- Retours : hasPromo: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetActiveGameMode() -> gameMode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 47 appels (FriendsFrame, ChatFrameBase, SharedXML)
- Retours : gameMode: GameMode

### `C_GameRules.GetCurrentEventRealmQueues() -> eventRealmQueues`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (MatchmakingQueueDisplay, CharacterSelectNavBar, GroupFinder)
- Retours : eventRealmQueues: EventRealmQueues

### `C_GameRules.GetCurrentGameModeDisplayInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : info: GameModeDisplayInfo?

### `C_GameRules.GetCurrentGameModeRecordID() -> gameModeRecordID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (GameModeSelect)
- Retours : gameModeRecordID: number

### `C_GameRules.GetDisplayedGameModeRecordIDAtIndex(displayIndex) -> gameModeRecordID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameModeSelect)
- Arguments : displayIndex: luaIndex
- Retours : gameModeRecordID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetForeverExperiencePreset() -> preset`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared, SettingsDefinitions_Frame)
- Retours : preset: ForeverExperiencePreset?

### `C_GameRules.GetGameModeDisplayInfoByRecordID(gameModeRecordID) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameModeSelect)
- Arguments : gameModeRecordID: number
- Retours : info: GameModeDisplayInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetGameModeGlueScreenName() -> screenName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (CharacterCreate, GlueParent, GlueXML)
- Retours : screenName: cstring

### `C_GameRules.GetGameModePromoGlobalString(gameModeRecordID) -> promoGlobalString`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GameModeSelect)
- Arguments : gameModeRecordID: number
- Retours : promoGlobalString: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetGameRuleAsFloat(gameRule, decimalPlaces) -> value`
- Statut : **verifie en jeu : present**
- Role : Returns the numeric value specified in the Game Rule, multiplied by 0.1 for every decimal place requested
- Usage dans l'UI Blizzard : 7 appels (CharacterCreate, SharedXML, AchievementUI)
- Arguments : gameRule: GameRule; decimalPlaces: number = 0
- Retours : value: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetGameRuleAsFrameStrata(gameRule) -> frameStrata`
- Statut : **verifie en jeu : present**
- Role : Returns the value specified in the Game Rule converted to a frame strata
- Usage dans l'UI Blizzard : 1 appels (WorldMap)
- Arguments : gameRule: GameRule
- Retours : frameStrata: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.GetNumDisplayedGameModes() -> numDisplayedGameModes`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameModeSelect)
- Retours : numDisplayedGameModes: number

### `C_GameRules.IsCharacterlessLoginActive() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameModeSelect, FriendsFrame)
- Retours : active: bool

### `C_GameRules.IsClassAllowedForGameMode(classID) -> valid`
- Statut : **verifie en jeu : present**
- Arguments : classID: number
- Retours : valid: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.IsGameModeEnabled(gameModeRecordID) -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GameModeSelect)
- Arguments : gameModeRecordID: number
- Retours : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.IsGameRuleActive(gameRule) -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 136 appels (CharacterCreate, WorldMap, SharedXML)
- Arguments : gameRule: GameRule
- Retours : isActive: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.IsHardcoreActive() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 18 appels (Game, CharacterCreate, HardcoreUI)
- Retours : active: bool

### `C_GameRules.IsMultiActionBarVisibilityForced() -> valid`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Frame)
- Retours : valid: bool

### `C_GameRules.IsPersonalResourceDisplayEnabled() -> isPersonalResourceDisplayEnabled`
- Statut : **verifie en jeu : present**
- Role : Checks the game rule as well as nameplateShowSelf
- Usage dans l'UI Blizzard : 1 appels (PersonalResourceDisplay)
- Retours : isPersonalResourceDisplayEnabled: bool

### `C_GameRules.IsPlunderstorm() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 16 appels (SettingsDefinitions_Frame, CharacterCreate)
- Retours : active: bool

### `C_GameRules.IsSDHDToggleEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SettingsDefinitions_Shared, BarbershopUI, CharacterCreate)
- Retours : isEnabled: bool

### `C_GameRules.IsSelfFoundAllowed() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (CharacterCreate)
- Retours : active: bool

### `C_GameRules.IsStandard() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXML, SettingsDefinitions_Frame)
- Retours : active: bool

### `C_GameRules.IsWoWHack() -> active`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (MicroMenu)
- Retours : active: bool

### `C_GameRules.SetForeverExperiencePresetPostLogin(preset)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared)
- Arguments : preset: ForeverExperiencePreset
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.SetForeverExperiencePresetPreLogin(preset)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Arguments : preset: ForeverExperiencePreset
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_GameRules.SetSDHDToggleValue(setToSD, usageLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared, BarbershopUI, CharacterCreate)
- Arguments : setToSD: bool; usageLocation: SdToggleUsageLocationUI
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ACTIVE_GAME_MODE_UPDATED`
- Arguments : gameMode: GameMode

### `AVAILABLE_GAME_MODES_UPDATED`
- Arguments : aucun documente

### `EVENT_REALM_QUEUES_UPDATED`
- Arguments : eventRealmQueues: EventRealmQueues

### `GAME_MODE_DISPLAY_INFO_UPDATED`
- Arguments : aucun documente

### `GAME_MODE_DISPLAY_MODE_TOGGLE_DISABLED`
- Arguments : gameModeRecordID: number; disabled: bool

### `GAME_RULES_CHANGED`
- Arguments : aucun documente

### `SETTINGS_HEADER_TEXT_UPDATE`
- Arguments : aucun documente

## Types

### `ForeverExperiencePreset` (Enumeration)
- Valeurs : Classic=0, Enhanced=1

### `SdToggleUsageLocationUI` (Enumeration)
- Valeurs : BeforeLogin=0, CharacterCreation=1, BarberShop=2, OptionsMenu=3

### `GameModeDisplayInfo` (Structure)
- Champs : logo: fileID; logoHeight: number; logoVerticalOffset: number; logoShrunkenHeight: number; logoUsesDarkBackdrop: bool; characterCreateExtraHeight: number; characterCreateOuterBorder: fileID

