---
title: Ref API - C_TTSSettings
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `TTSSettings` (namespace `C_TTSSettings`) : 19 fonctions, 0 evenements, 0 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_TTSSettings.GetChannelEnabled(channelInfo) -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame)
- Arguments : channelInfo: ChatChannelInfo
- Retours : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.GetCharacterSettingsSaved() -> settingsBeenSaved`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Retours : settingsBeenSaved: bool

### `C_TTSSettings.GetChatTypeEnabled(chatName) -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : chatName: cstring
- Retours : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.GetSetting(setting) -> enabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 14 appels (ChatFrame)
- Arguments : setting: TtsBoolSetting
- Retours : enabled: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.GetSpeechRate() -> rate`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame)
- Retours : rate: number

### `C_TTSSettings.GetSpeechVolume() -> volume`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame)
- Retours : volume: number

### `C_TTSSettings.GetVoiceOptionID(voiceType) -> voiceID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : voiceType: TtsVoiceType
- Retours : voiceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.GetVoiceOptionName(voiceType) -> voiceName`
- Statut : **verifie en jeu : present**
- Arguments : voiceType: TtsVoiceType
- Retours : voiceName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.MarkCharacterSettingsSaved()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)

### `C_TTSSettings.SetChannelEnabled(channelInfo, newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : channelInfo: ChatChannelInfo; newVal: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetChannelKeyEnabled(channelKey, newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : channelKey: string; newVal: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetChatTypeEnabled(chatName, newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : chatName: cstring; newVal: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetDefaultSettings()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)

### `C_TTSSettings.SetSetting(setting, newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 11 appels (ChatFrame)
- Arguments : setting: TtsBoolSetting; newVal: bool = False
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetSpeechRate(newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : newVal: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetSpeechVolume(newVal)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : newVal: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetVoiceOption(voiceType, voiceID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (ChatFrame)
- Arguments : voiceType: TtsVoiceType; voiceID: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.SetVoiceOptionName(voiceType, voiceName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : voiceType: TtsVoiceType; voiceName: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_TTSSettings.ShouldOverrideMessage(language, messageText) -> overrideMessage`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : language: number; messageText: string
- Retours : overrideMessage: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

