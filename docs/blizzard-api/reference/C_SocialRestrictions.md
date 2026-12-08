---
title: Ref API - C_SocialRestrictions
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `SocialRestrictions` (namespace `C_SocialRestrictions`) : 12 fonctions, 4 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_SocialRestrictions.AcknowledgeAgeVerificationRestriction()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game)

### `C_SocialRestrictions.AcknowledgeRegionalChatDisabled()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (StaticPopup_Game)

### `C_SocialRestrictions.CanReceiveChat() -> canReceiveChat`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player meets all conditions that allow them to receive chat messages.
- Usage dans l'UI Blizzard : 3 appels (Communities, ChatFrame, MicroMenu)
- Retours : canReceiveChat: bool

### `C_SocialRestrictions.CanSendChat() -> canSendChat`
- Statut : **verifie en jeu : present**
- Role : Returns true if the player meets all conditions that allow them to send chat messages.
- Retours : canSendChat: bool

### `C_SocialRestrictions.IsAgeVerificationRestricted() -> restricted`
- Statut : **verifie en jeu : present**
- Role : Returns true if the account is restricted by the Age Verification feature.
- Usage dans l'UI Blizzard : 9 appels (SettingsDefinitions_Frame, UnitPopupShared, ChatFrame)
- Retours : restricted: bool

### `C_SocialRestrictions.IsAgeVerificationRestrictedMinor() -> isMinor`
- Statut : **verifie en jeu : present**
- Role : Returns true if the Age Verification restriction is because the account belongs to a minor, as opposed to an adult who has not yet verified their age.
- Usage dans l'UI Blizzard : 5 appels (UnitPopupShared, SettingsDefinitions_Frame, ChatFrame)
- Retours : isMinor: bool
- Restrictions : HasRestrictions

### `C_SocialRestrictions.IsChatDisabled() -> disabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Frame, Communities)
- Retours : disabled: bool

### `C_SocialRestrictions.IsFriendsDisabled() -> disabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (SocialUIShared, RecruitAFriend, FriendsFrame)
- Retours : disabled: bool

### `C_SocialRestrictions.IsMuted() -> isMuted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (SettingsDefinitions_Frame, NewPlayerExperienceGuide)
- Retours : isMuted: bool

### `C_SocialRestrictions.IsSilenced() -> isSilenced`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : isSilenced: bool

### `C_SocialRestrictions.IsSquelched() -> isSquelched`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (GroupFinder)
- Retours : isSquelched: bool

### `C_SocialRestrictions.SetChatDisabled(disabled)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (StaticPopup_Game, SettingsDefinitions_Frame)
- Arguments : disabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `ALERT_AGE_VERIFICATION_RESTRICTED`
- Arguments : aucun documente

### `ALERT_REGIONAL_CHAT_DISABLED`
- Arguments : aucun documente

### `CHAT_DISABLED_CHANGE_FAILED`
- Arguments : disabled: bool

### `CHAT_DISABLED_CHANGED`
- Arguments : disabled: bool

