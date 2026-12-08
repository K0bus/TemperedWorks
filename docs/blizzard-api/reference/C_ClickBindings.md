---
title: Ref API - C_ClickBindings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `ClickBindings` (namespace `C_ClickBindings`) : 9 fonctions, 1 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_ClickBindings.CanSpellBeClickBound(spellID) -> canBeBound`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ClickBindingUI, PlayerSpells)
- Arguments : spellID: SpellIdentifier
- Retours : canBeBound: bool
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_ClickBindings.ExecuteBinding(targetToken, button, modifiers)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : targetToken: cstring; button: cstring; modifiers: number
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClickBindings.GetBindingType(button, modifiers) -> type`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : button: cstring; modifiers: number
- Retours : type: ClickBindingType
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClickBindings.GetEffectiveInteractionButton(button, modifiers) -> effectiveButton`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (FrameXML)
- Arguments : button: cstring; modifiers: number
- Retours : effectiveButton: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_ClickBindings.GetProfileInfo() -> infoVec`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ClickBindingUI)
- Retours : infoVec: table<ClickBindingInfo>

### `C_ClickBindings.GetTutorialShown() -> tutorialShown`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ClickBindingUI)
- Retours : tutorialShown: bool

### `C_ClickBindings.ResetCurrentProfile()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ClickBindingUI)
- Restrictions : HasRestrictions

### `C_ClickBindings.SetProfileByInfo(infoVec)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ClickBindingUI)
- Arguments : infoVec: table<ClickBindingInfo>
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted

### `C_ClickBindings.SetTutorialShown()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ClickBindingUI)

## Evenements

### `CLICKBINDINGS_SET_HIGHLIGHTS_SHOWN`
- Arguments : showHighlights: bool

