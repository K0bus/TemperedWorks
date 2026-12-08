---
title: Ref API - C_Tutorial
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Tutorial` (namespace `C_Tutorial`) : 4 fonctions, 6 evenements, 1 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_Tutorial.AbandonTutorialArea()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Tutorial.GetCombatEventInfo()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (NewPlayerExperience)
- Restrictions : RequireNPERestricted

### `C_Tutorial.ReturnToTutorialArea()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_Tutorial.SendTutorialStartButtonTelem(skipTutorial)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (NewPlayerExperience)
- Arguments : skipTutorial: bool
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

## Evenements

### `LEAVING_TUTORIAL_AREA`
- Arguments : aucun documente

### `NPE_TUTORIAL_UPDATE`
- Arguments : aucun documente

### `TUTORIAL_COMBAT_EVENT`
- Arguments : aucun documente
- Restrictions : RequireNPERestricted

### `TUTORIAL_HIGHLIGHT_SPELL`
- Arguments : spellID: number; tutorialGlobalStringTag: cstring

### `TUTORIAL_TRIGGER`
- Arguments : tutorialIndex: number; forceShow: bool

### `TUTORIAL_UNHIGHLIGHT_SPELL`
- Arguments : aucun documente

## Types

### `FrameTutorialAccount` (Enumeration)
- Valeurs : HudRevampBagChanges=1, PerksProgramActivitiesIntro=2, EditModeManager=3, TransmogSetsTab=4, MountCollectionDragonriding=5, LFGList=6, HeirloomJournalLevel=7, TimerunnersAdvantage=8, AccountWideReputation=9, TransferableCurrencies=10, BindToAccountUntilEquip=11, CompletedQuestsFilter=12, CompletedQuestsFilterSeen=13, ConcentrationCurrency=14, MapLegendOpened=15, NpcCraftingOrders=16, NpcCraftingOrderCreateButton=17, NpcCraftingOrderTabNew=18, LocalStoriesFilterSeen=19, EventSchedulerTabSeen=20, AssistedCombatRotationDragSpell=21, AssistedCombatRotationActionButton=22, HousingDecorCleanup=23, HousingDecorPlace=24, HousingDecorClippingGrid=25, HousingDecorCustomization=26, HousingDecorLayout=27, HousingHouseFinderMap=28, HousingHouseFinderVisitHouse=29, HousingItemAcquisition=30, HousingNewPip=31, PerksProgramActivitiesOpen=32, EnconterJournalTutorialsTabSeen=33, HousingMarketTab=34, HousingTeleportButton=35, RPETalentStarterBuild=36, HousingInvalidCollision=37, HousingModesUnlocked=38, HousingExpertMode=39, HousingCleanupMode=40, TransmogOutfits=41, TransmogSets=42, TransmogCustomSets=43, TransmogSituations=44, TransmogWeaponOptions=45, TransmogTrialOfStyle=46, TransmogCustomSetsMigration=47, HousingEndeavorsTabSeen=48, RunesOfPower=49, HousingPetBeds=50, Reserved1=51

