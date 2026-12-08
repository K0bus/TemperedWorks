---
title: Ref API - Expansion
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Expansion` (fonctions globales) : 24 fonctions, 3 evenements, 5 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CanUpgradeToCurrentExpansion() -> canUpgradeExpansion`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (GlueXML, ClassTrial)
- Retours : canUpgradeExpansion: bool

### `DoesCurrentLocaleSellExpansionLevels() -> regionSellsExpansions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : regionSellsExpansions: bool

### `GetAccountExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Retours : expansionLevel: number

### `GetClientDisplayExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (GlueParent, GlueXML, SharedXML)
- Retours : expansionLevel: number

### `GetCreditsDisplayInfo() -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : info: table<CreditsDisplayInfo>

### `GetCurrentRegionName() -> regionName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Communities, GlueXML, UnitPopupShared)
- Retours : regionName: cstring

### `GetExpansionDisplayInfo(expansionLevel, desiredReleaseType) -> info`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (GlueXML, GlueParent, ClassTrial)
- Arguments : expansionLevel: number; desiredReleaseType: ReleaseType?
- Retours : info: ExpansionDisplayInfo?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetExpansionForLevel(playerLevel) -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (EncounterJournal, GroupFinder)
- Arguments : playerLevel: number
- Retours : expansionLevel: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 10 appels (UIPanels_Game, SharedXML, ChallengesUI)
- Retours : expansionLevel: number

### `GetExpansionTrialInfo() -> isExpansionTrialAccount, expansionTrialRemainingSeconds`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SharedXML, ExpansionTrial, Game)
- Retours : isExpansionTrialAccount: bool; expansionTrialRemainingSeconds: time_t?

### `GetMaxLevelForExpansionLevel(expansionLevel) -> maxLevel`
- Statut : **verifie en jeu : present**
- Role : Maps an expansion level to a maximum character level for that expansion.
- Usage dans l'UI Blizzard : 3 appels (SharedXML, IslandsQueueUI, FrameXML)
- Arguments : expansionLevel: number
- Retours : maxLevel: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `GetMaxLevelForLatestExpansion() -> maxLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (PVPUI, SharedXML, MicroMenu)
- Retours : maxLevel: number

### `GetMaxLevelForPlayerExpansion() -> maxLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (SharedXML, MicroMenu, PVPUI)
- Retours : maxLevel: number

### `GetMaximumExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Retours : expansionLevel: number

### `GetMinimumExpansionLevel() -> expansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (GlueParent, GlueXML)
- Retours : expansionLevel: number

### `GetNumExpansions() -> numExpansions`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Collections)
- Retours : numExpansions: number

### `GetServerExpansionLevel() -> serverExpansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (UIPanels_Game, EncounterJournal)
- Retours : serverExpansionLevel: number

### `GetUpgradeExpansionLevel() -> upgradeExpansionLevel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : upgradeExpansionLevel: number

### `IsDemonHunterAvailable() -> available`
- Statut : **verifie en jeu : present**
- Retours : available: bool

### `IsExpansionTrial() -> isExpansionTrialAccount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (GlueXML)
- Retours : isExpansionTrialAccount: bool

### `IsTrialAccount() -> isTrialAccount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 19 appels (GlueXML, StoreUI, SharedXML)
- Retours : isTrialAccount: bool

### `IsVeteranTrialAccount() -> isVeteranTrialAccount`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 20 appels (GlueXML, StoreUI, CommunitiesSecure)
- Retours : isVeteranTrialAccount: bool

### `SendSubscriptionInterstitialResponse(response)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SubscriptionInterstitialUI)
- Arguments : response: SubscriptionInterstitialResponseType
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `ShouldShowExpansionUpgradeBanner() -> showUpgradeBanner`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GlueXML)
- Retours : showUpgradeBanner: bool

## Evenements

### `MAX_EXPANSION_LEVEL_UPDATED`
- Arguments : aucun documente

### `MIN_EXPANSION_LEVEL_UPDATED`
- Arguments : aucun documente

### `SHOW_SUBSCRIPTION_INTERSTITIAL`
- Arguments : type: SubscriptionInterstitialType

## Types

### `SubscriptionInterstitialResponseType` (Enumeration)
- Valeurs : Clicked=0, Closed=1, WebRedirect=2

### `SubscriptionInterstitialType` (Enumeration)
- Valeurs : Standard=0, LeftNpeArea=1, MaxLevel=2, SubscriptionPeriod=3

### `CreditsDisplayInfo` (Structure)
- Champs : isDefault: bool; creditsFileID: number; keyArt: string; background: string; name: string; logo: fileID; soundKit: number?

### `ExpansionDisplayInfo` (Structure)
- Champs : logo: fileID; banner: textureAtlas; features: table<ExpansionDisplayInfoFeature>; highResBackgroundID: fileID; lowResBackgroundID: fileID; textureKit: textureKit; glueAmbianceSoundKit: number?; glueMusicSoundKit: number?; glueCreditsSoundKit: number?

### `ExpansionDisplayInfoFeature` (Structure)
- Champs : icon: fileID; text: cstring

