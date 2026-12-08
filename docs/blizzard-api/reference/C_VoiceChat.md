---
title: Ref API - C_VoiceChat
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `VoiceChat` (namespace `C_VoiceChat`) : 82 fonctions, 51 evenements, 10 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `C_VoiceChat.ActivateChannel(channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Channels, SettingsDefinitions_Shared, ChatFrame)
- Arguments : channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.ActivateChannelTranscription(channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrame)
- Arguments : channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.BeginLocalCapture(listenToLocalUser)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : listenToLocalUser: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.CanAccessSettings() -> canAccess`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : canAccess: bool

### `C_VoiceChat.CanPlayerUseVoiceChat() -> canUseVoiceChat`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (UnitPopupShared, ChatFrame)
- Retours : canUseVoiceChat: bool

### `C_VoiceChat.CreateChannel(channelDisplayName) -> status`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : channelDisplayName: cstring
- Retours : status: VoiceChatStatusCode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.DeactivateChannel(channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame, ChatFrameBase)
- Arguments : channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.DeactivateChannelTranscription(channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.EndLocalCapture()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)

### `C_VoiceChat.GetActiveChannelID() -> channelID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (ChatFrameBase, ChatFrame, SettingsDefinitions_Shared)
- Retours : channelID: VoiceChatID?

### `C_VoiceChat.GetActiveChannelType() -> channelType`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Channels, ChatFrame, ChatFrameBase)
- Retours : channelType: ChatChannelType?

### `C_VoiceChat.GetActiveVoiceProviderID() -> activeVoiceProviderID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 12 appels (Channels, ChatFrame, SettingsDefinitions_Shared)
- Retours : activeVoiceProviderID: VoiceProviderID

### `C_VoiceChat.GetAvailableInputDevices() -> inputDevices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared)
- Retours : inputDevices: table<VoiceAudioDevice>?

### `C_VoiceChat.GetAvailableOutputDevices() -> outputDevices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SettingsDefinitions_Shared)
- Retours : outputDevices: table<VoiceAudioDevice>?

### `C_VoiceChat.GetChannel(channelID) -> channel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 23 appels (Channels, ChatFrame)
- Arguments : channelID: VoiceChatID
- Retours : channel: VoiceChatChannel
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetChannelForChannelType(channelType) -> channel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Channels, ChatFrame)
- Arguments : channelType: ChatChannelType
- Retours : channel: VoiceChatChannel
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetChannelForCommunityStream(clubId, streamId) -> channel`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Channels, Communities, ChatFrame)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Retours : channel: VoiceChatChannel
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetCommunicationMode() -> communicationMode`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Channels)
- Retours : communicationMode: CommunicationMode?

### `C_VoiceChat.GetCurrentVoiceChatConnectionStatusCode() -> statusCode`
- Statut : **verifie en jeu : present**
- Retours : statusCode: VoiceChatStatusCode?

### `C_VoiceChat.GetInputVolume() -> volume`
- Statut : **verifie en jeu : present**
- Retours : volume: number?

### `C_VoiceChat.GetJoinClubVoiceChannelError(clubId) -> errorReason`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : clubId: ClubId
- Retours : errorReason: VoiceChannelErrorReason?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.GetLocalPlayerActiveChannelMemberInfo() -> memberInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Retours : memberInfo: VoiceChatMember?

### `C_VoiceChat.GetLocalPlayerMemberID(channelID) -> memberID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : channelID: VoiceChatID
- Retours : memberID: VoiceChatID?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.GetMasterVolumeScale() -> scale`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Settings_Shared, SettingsDefinitions_Shared)
- Retours : scale: number

### `C_VoiceChat.GetMemberGUID(memberID, channelID) -> memberGUID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (Channels)
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : memberGUID: WOWGUID
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetMemberID(channelID, memberGUID) -> memberID`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 7 appels (Channels, Communities)
- Arguments : channelID: VoiceChatID; memberGUID: WOWGUID
- Retours : memberID: VoiceChatID?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetMemberInfo(memberID, channelID) -> memberInfo`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Channels, Communities)
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : memberInfo: VoiceChatMember?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetMemberName(memberID, channelID) -> memberName`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Channels)
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : memberName: string?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.GetMemberVolume(playerLocation) -> volume`
- Statut : **verifie en jeu : present**
- Arguments : playerLocation: PlayerLocation
- Retours : volume: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.GetOutputVolume() -> volume`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : volume: number?

### `C_VoiceChat.GetPTTButtonPressedState() -> isPressed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Retours : isPressed: bool?

### `C_VoiceChat.GetProcesses() -> processes`
- Statut : **verifie en jeu : present**
- Retours : processes: table<VoiceChatProcess>
- Restrictions : MayReturnNothing

### `C_VoiceChat.GetPushToTalkBinding() -> keys`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Retours : keys: table<string>?

### `C_VoiceChat.GetRemoteTtsVoices() -> ttsVoices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SettingsDefinitions_Shared)
- Retours : ttsVoices: table<VoiceTtsVoiceType>

### `C_VoiceChat.GetTtsVoices() -> ttsVoices`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ChatFrame, SettingsDefinitions_Shared)
- Retours : ttsVoices: table<VoiceTtsVoiceType>

### `C_VoiceChat.GetVADSensitivity() -> sensitivity`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : sensitivity: number?

### `C_VoiceChat.IsChannelJoinPending(channelType, clubId, streamId) -> isPending`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Arguments : channelType: ChatChannelType; clubId: ClubId?; streamId: ClubStreamId?
- Retours : isPending: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.IsDeafened() -> isDeafened`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (VoiceToggleButton)
- Retours : isDeafened: bool?

### `C_VoiceChat.IsEnabled() -> isEnabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SettingsDefinitions_Shared, Channels, ChatFrame)
- Retours : isEnabled: bool

### `C_VoiceChat.IsLoggedIn() -> isLoggedIn`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels, VoiceToggleButton)
- Retours : isLoggedIn: bool

### `C_VoiceChat.IsMemberLocalPlayer(memberID, channelID) -> isLocalPlayer`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (Channels)
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : isLocalPlayer: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.IsMemberMuted(playerLocation) -> mutedForMe`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (VoiceToggleButton, UnitPopup)
- Arguments : playerLocation: PlayerLocation
- Retours : mutedForMe: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.IsMemberMutedForAll(memberID, channelID) -> mutedForAll`
- Statut : **verifie en jeu : present**
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : mutedForAll: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.IsMemberSilenced(memberID, channelID) -> silenced`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (VoiceToggleButton, UnitPopup)
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Retours : silenced: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecretInChatMessagingLockdown

### `C_VoiceChat.IsMuted() -> isMuted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (VoiceToggleButton, ChatFrame)
- Retours : isMuted: bool?

### `C_VoiceChat.IsParentalDisabled() -> isParentalDisabled`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels, ChatFrame)
- Retours : isParentalDisabled: bool

### `C_VoiceChat.IsParentalMuted() -> isParentalMuted`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (VoiceToggleButton)
- Retours : isParentalMuted: bool

### `C_VoiceChat.IsPlayerUsingVoice(playerLocation) -> isUsingVoice`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (UnitPopupShared)
- Arguments : playerLocation: PlayerLocation
- Retours : isUsingVoice: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.IsSilenced() -> isSilenced`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (VoiceToggleButton)
- Retours : isSilenced: bool?

### `C_VoiceChat.IsSpeakForMeActive() -> isActive`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 8 appels (ChatFrame, Channels, SettingsDefinitions_Shared)
- Retours : isActive: bool

### `C_VoiceChat.IsSpeakForMeAllowed() -> isAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : isAllowed: bool

### `C_VoiceChat.IsTranscribing() -> isTranscribing`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame, ChatFrameBase)
- Retours : isTranscribing: bool

### `C_VoiceChat.IsTranscriptionAllowed() -> isAllowed`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (ChatFrame)
- Retours : isAllowed: bool

### `C_VoiceChat.IsVoiceChatConnected() -> connected`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Retours : connected: bool

### `C_VoiceChat.LeaveChannel(channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Channels)
- Arguments : channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.Login(channelType) -> status`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : channelType: ChatChannelType?
- Retours : status: VoiceChatStatusCode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.Logout() -> status`
- Statut : **verifie en jeu : present**
- Retours : status: VoiceChatStatusCode

### `C_VoiceChat.MarkChannelsDiscovered()`
- Statut : **verifie en jeu : present**
- Role : Once the UI has enumerated all channels, use this to reset the channel discovery state, it will be updated again if appropriate
- Usage dans l'UI Blizzard : 2 appels (Channels)

### `C_VoiceChat.RequestJoinAndActivateCommunityStreamChannel(clubId, streamId)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : clubId: ClubId; streamId: ClubStreamId
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.RequestJoinChannelByChannelType(channelType, autoActivate)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (Channels)
- Arguments : channelType: ChatChannelType; autoActivate: bool?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.RestoreActiveVoiceProvider() -> changed`
- Statut : **verifie en jeu : present**
- Role : Changes the active voice provider to the party voice provider, or to the preferred voice provider when the party has none.
- Usage dans l'UI Blizzard : 1 appels (Channels)
- Retours : changed: bool

### `C_VoiceChat.SetActiveVoiceProvider(voiceProviderID) -> success`
- Statut : **verifie en jeu : present**
- Role : Changes the active voice provider without changing the preferred voice provider.
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : voiceProviderID: VoiceProviderID
- Retours : success: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetCommunicationMode(communicationMode)`
- Statut : **verifie en jeu : present**
- Arguments : communicationMode: CommunicationMode
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetDeafened(isDeafened)`
- Statut : **verifie en jeu : present**
- Arguments : isDeafened: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetInputDevice(deviceID)`
- Statut : **verifie en jeu : present**
- Arguments : deviceID: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetInputVolume(volume)`
- Statut : **verifie en jeu : present**
- Arguments : volume: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetMasterVolumeScale(scale)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Settings_Shared, SettingsDefinitions_Shared)
- Arguments : scale: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetMemberMuted(playerLocation, muted)`
- Statut : **verifie en jeu : present**
- Arguments : playerLocation: PlayerLocation; muted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetMemberVolume(playerLocation, volume)`
- Statut : **verifie en jeu : present**
- Role : Adjusts member volume across all channels
- Arguments : playerLocation: PlayerLocation; volume: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetMuted(isMuted)`
- Statut : **verifie en jeu : present**
- Arguments : isMuted: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetOutputDevice(deviceID)`
- Statut : **verifie en jeu : present**
- Arguments : deviceID: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetOutputVolume(volume)`
- Statut : **verifie en jeu : present**
- Arguments : volume: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetPortraitTexture(textureObject, memberID, channelID)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Arguments : textureObject: SimpleTexture; memberID: VoiceChatID; channelID: VoiceChatID
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetPushToTalkBinding(keys)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Settings_Shared)
- Arguments : keys: table<string>
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SetVADSensitivity(sensitivity)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : sensitivity: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.ShouldDiscoverChannels() -> shouldDiscoverChannels`
- Statut : **verifie en jeu : present**
- Role : Use this while loading to determine if the UI should attempt to rediscover the previously joined/active voice channels
- Usage dans l'UI Blizzard : 2 appels (Channels)
- Retours : shouldDiscoverChannels: bool

### `C_VoiceChat.SpeakRemoteTextSample(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SettingsDefinitions_Shared)
- Arguments : text: string
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.SpeakText(voiceID, text, rate, volume, overlap)`
- Statut : **verifie en jeu : present**
- Role : SpeakText also supports XML TTS tags on Windows including bookmarks - see SAPI XML TTS Tutorial in Microsoft's online documentation for more information.
- Usage dans l'UI Blizzard : 2 appels (Narration, ChatFrame)
- Arguments : voiceID: number; text: cstring; rate: number; volume: number; overlap: bool = False
- Restrictions : SecretArguments=AllowedWhenTainted

### `C_VoiceChat.StopSpeakingText()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Narration, ChatFrame)

### `C_VoiceChat.ToggleDeafened()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (VoiceToggleButton)

### `C_VoiceChat.ToggleMemberMuted(playerLocation)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (VoiceToggleButton, UnitPopup)
- Arguments : playerLocation: PlayerLocation
- Restrictions : SecretArguments=AllowedWhenUntainted

### `C_VoiceChat.ToggleMuted()`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (VoiceToggleButton)

## Evenements

### `VOICE_CHAT_ACTIVE_INPUT_DEVICE_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_ACTIVE_OUTPUT_DEVICE_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_ACTIVE_VOICE_PROVIDER_CHANGED`
- Arguments : voiceProviderID: VoiceProviderID

### `VOICE_CHAT_AUDIO_CAPTURE_ENERGY`
- Arguments : isSpeaking: bool; energy: number

### `VOICE_CHAT_AUDIO_CAPTURE_STARTED`
- Arguments : aucun documente

### `VOICE_CHAT_AUDIO_CAPTURE_STOPPED`
- Arguments : aucun documente

### `VOICE_CHAT_CHANNEL_ACTIVATED`
- Arguments : channelID: VoiceChatID

### `VOICE_CHAT_CHANNEL_DEACTIVATED`
- Arguments : channelID: VoiceChatID

### `VOICE_CHAT_CHANNEL_DISPLAY_NAME_CHANGED`
- Arguments : channelID: VoiceChatID; channelDisplayName: cstring
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_JOINED`
- Arguments : status: VoiceChatStatusCode; channelID: VoiceChatID; channelType: ChatChannelType; clubId: ClubId?; streamId: ClubStreamId?

### `VOICE_CHAT_CHANNEL_MEMBER_ACTIVE_STATE_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; isActive: bool
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_ADDED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_ENERGY_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; speakingEnergy: number
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_GUID_UPDATED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_MUTE_FOR_ALL_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; isMutedForAll: bool
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_MUTE_FOR_ME_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; isMutedForMe: bool

### `VOICE_CHAT_CHANNEL_MEMBER_REMOVED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_SILENCED_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; isSilenced: bool
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_SPEAKING_STATE_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; isSpeaking: bool
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_STT_MESSAGE`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; message: string; language: string
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MEMBER_VOLUME_CHANGED`
- Arguments : memberID: VoiceChatID; channelID: VoiceChatID; volume: number
- Restrictions : SecretInChatMessagingLockdown

### `VOICE_CHAT_CHANNEL_MUTE_STATE_CHANGED`
- Arguments : channelID: VoiceChatID; isMuted: bool

### `VOICE_CHAT_CHANNEL_PTT_CHANGED`
- Arguments : channelID: VoiceChatID; pushToTalkSetting: cstring

### `VOICE_CHAT_CHANNEL_REMOVED`
- Arguments : channelID: VoiceChatID

### `VOICE_CHAT_CHANNEL_TRANSCRIBING_CHANGED`
- Arguments : channelID: VoiceChatID; isTranscribing: bool

### `VOICE_CHAT_CHANNEL_TRANSMIT_CHANGED`
- Arguments : channelID: VoiceChatID; isTransmitting: bool

### `VOICE_CHAT_CHANNEL_VOLUME_CHANGED`
- Arguments : channelID: VoiceChatID; volume: number

### `VOICE_CHAT_COMMUNICATION_MODE_CHANGED`
- Arguments : communicationMode: CommunicationMode

### `VOICE_CHAT_CONNECTION_SUCCESS`
- Arguments : aucun documente

### `VOICE_CHAT_DEAFENED_CHANGED`
- Arguments : isDeafened: bool

### `VOICE_CHAT_DISCORD_SETTINGS_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_ERROR`
- Arguments : platformCode: number; statusCode: VoiceChatStatusCode

### `VOICE_CHAT_INPUT_DEVICES_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_LOGIN`
- Arguments : status: VoiceChatStatusCode

### `VOICE_CHAT_LOGOUT`
- Arguments : status: VoiceChatStatusCode

### `VOICE_CHAT_MUTED_CHANGED`
- Arguments : isMuted: bool

### `VOICE_CHAT_OUTPUT_DEVICES_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_PENDING_CHANNEL_JOIN_STATE`
- Arguments : channelType: ChatChannelType; clubId: ClubId?; streamId: ClubStreamId?; pendingJoin: bool

### `VOICE_CHAT_PTT_BUTTON_PRESSED_STATE_CHANGED`
- Arguments : isPressed: bool

### `VOICE_CHAT_SILENCED_CHANGED`
- Arguments : isSilenced: bool

### `VOICE_CHAT_SPEAK_FOR_ME_ACTIVE_STATUS_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_SPEAK_FOR_ME_FEATURE_STATUS_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_TTS_PLAYBACK_BOOKMARK`
- Arguments : utteranceID: number; bookmarkName: cstring

### `VOICE_CHAT_TTS_PLAYBACK_FAILED`
- Arguments : utteranceID: number; status: VoiceTtsStatusCode

### `VOICE_CHAT_TTS_PLAYBACK_FINISHED`
- Arguments : utteranceID: number

### `VOICE_CHAT_TTS_PLAYBACK_STARTED`
- Arguments : utteranceID: number

### `VOICE_CHAT_TTS_SPEAK_TEXT_UPDATE`
- Arguments : status: VoiceTtsStatusCode; utteranceID: number

### `VOICE_CHAT_TTS_VOICES_UPDATE`
- Arguments : aucun documente

### `VOICE_CHAT_VAD_SETTINGS_UPDATED`
- Arguments : aucun documente

### `VOICE_CHAT_VOICE_PROVIDER_CHANGED`
- Arguments : voiceProviderID: VoiceProviderID

### `VOICE_CHAT_VOICE_PROVIDERS_AVAILABLE_CHANGED`
- Arguments : aucun documente

## Types

### `CommunicationMode` (Enumeration)
- Valeurs : PushToTalk=0, OpenMic=1

### `VoiceChannelErrorReason` (Enumeration)
- Valeurs : Unknown=0, IsBattleNetChannel=1

### `VoiceChatStatusCode` (Enumeration)
- Valeurs : Success=0, OperationPending=1, TooManyRequests=2, LoginProhibited=3, ClientNotInitialized=4, ClientNotLoggedIn=5, ClientAlreadyLoggedIn=6, ChannelNameTooShort=7, ChannelNameTooLong=8, ChannelAlreadyExists=9, AlreadyInChannel=10, TargetNotFound=11, Failure=12, ServiceLost=13, UnableToLaunchProxy=14, ProxyConnectionTimeOut=15, ProxyConnectionUnableToConnect=16, ProxyConnectionUnexpectedDisconnect=17, Disabled=18, UnsupportedChatChannelType=19, InvalidCommunityStream=20, PlayerSilenced=21, PlayerVoiceChatParentalDisabled=22, InvalidInputDevice=23, InvalidOutputDevice=24, PlayerVoiceChatAgeVerificationRestricted=25

### `VoiceProviderID` (Enumeration)
- Valeurs : Legacy=0, Discord=1

### `VoiceTtsStatusCode` (Enumeration)
- Valeurs : Success=0, InvalidEngineType=1, EngineAllocationFailed=2, NotSupported=3, MaxCharactersExceeded=4, UtteranceBelowMinimumDuration=5, InputTextEnqueued=6, SdkNotInitialized=7, DestinationQueueFull=8, EnqueueNotNecessary=9, UtteranceNotFound=10, ManagerNotFound=11, InvalidArgument=12, InternalError=13

### `VoiceAudioDevice` (Structure)
- Champs : deviceID: string; displayName: string; isActive: bool; isSystemDefault: bool; isCommsDefault: bool

### `VoiceChatChannel` (Structure)
- Champs : name: string; channelID: VoiceChatID; channelType: ChatChannelType; clubId: ClubId; streamId: ClubStreamId; volume: number; isActive: bool; isMuted: bool; isTransmitting: bool; isTranscribing: bool; members: table<VoiceChatMember>

### `VoiceChatMember` (Structure)
- Champs : energy: number; memberID: VoiceChatID; isActive: bool; isSpeaking: bool; isMutedForAll: bool; isSilenced: bool

### `VoiceChatProcess` (Structure)
- Champs : name: string; channels: table<VoiceChatChannel>

### `VoiceTtsVoiceType` (Structure)
- Champs : voiceID: number; name: string

