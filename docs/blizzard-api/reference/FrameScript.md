---
title: Ref API - FrameScript
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `FrameScript` (fonctions globales) : 38 fonctions, 0 evenements, 6 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `AddSourceLocationExclude(fileName)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 2 appels (SharedXMLBase)
- Arguments : fileName: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `canaccessallvalues(values) -> canAccessAllValues`
- Statut : **verifie en jeu : present**
- Role : Returns true if the immediate calling function has appropriate permissions to access and operate on all supplied values.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLGame)
- Arguments : values: LuaValueReference
- Retours : canAccessAllValues: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `canaccesssecrets() -> canAccessSecrets`
- Statut : **verifie en jeu : present**
- Role : Returns true if the immediate calling function has appropriate permissions to access or operate on secret values.
- Retours : canAccessSecrets: bool
- Restrictions : SecureHooksAllowed=False

### `canaccesstable(table) -> canAccessTable`
- Statut : **verifie en jeu : present**
- Role : Returns true if the immediate calling function has appropriate permissions to index secret tables. This will return false if the caller cannot access the table value itself, or if access to the table contents is disallowed by taint.
- Usage dans l'UI Blizzard : 4 appels (SharedXML)
- Arguments : table: LuaValueReference
- Retours : canAccessTable: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `canaccessvalue(value) -> canAccessValue`
- Statut : **verifie en jeu : present**
- Role : Returns true if the immediate calling function has appropriate permissions to access and operate on a specific value.
- Usage dans l'UI Blizzard : 7 appels (SharedXML, ChatFrameBase, ScriptErrors)
- Arguments : value: LuaValueReference
- Retours : canAccessValue: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `CreateFrameWithOptions(options) -> frame`
- Statut : **verifie en jeu : present**
- Arguments : options: CreateFrameOptions
- Retours : frame: SimpleFrame
- Restrictions : SecretArguments=AllowedWhenUntainted

### `CreateFromMixins(mixins) -> object`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1699 appels (UnitPopupShared, SharedXML, SharedMapDataProviders)
- Arguments : mixins: LuaValueVariant
- Retours : object: LuaValueVariant
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `CreateSecureDelegate(luaFunction, options) -> secureDelegateFunction`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Creates a secure delegate closure for a Lua function. The delegate invokes the original function in a protected call context with secure execution taint, and supports passing and returning values directly.
- Usage dans l'UI Blizzard : 21 appels (UnitFrame, FrameXMLUtil, AuraContainer)
- Arguments : luaFunction: LuaValueReference; options: SecureDelegateOptions?
- Retours : secureDelegateFunction: LuaValueReference
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `CreateWindow(popupStyle, topMost) -> window`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : popupStyle: bool = True; topMost: bool = False
- Retours : window: SimpleWindow?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `dropsecretaccess()`
- Statut : **verifie en jeu : present**
- Role : Removes the ability for the immediate calling function to access secret values.
- Restrictions : SecureHooksAllowed=False

### `dumpobject(value) -> result`
- Statut : **verifie en jeu : present**
- Role : Invokes the '__dump' metamethod on any value (if present), returning its result.
- Usage dans l'UI Blizzard : 1 appels (SharedXML)
- Arguments : value: LuaValueReference?
- Retours : result: LuaValueReference?
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `GetCallstackHeight() -> height`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 3 appels (SharedXMLBase, ScriptErrors)
- Retours : height: number

### `GetCurrentEventID() -> eventID`
- Statut : **verifie en jeu : present**
- Retours : eventID: number?

### `GetErrorCallstackHeight() -> height`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ScriptErrors)
- Retours : height: number?

### `GetEventTime(eventProfileIndex) -> totalElapsedTime, numExecutedHandlers, slowestHandlerName, slowestHandlerTime`
- Statut : **verifie en jeu : present**
- Arguments : eventProfileIndex: number
- Retours : totalElapsedTime: number; numExecutedHandlers: number; slowestHandlerName: cstring; slowestHandlerTime: number
- Restrictions : MayReturnNothing, SecretArguments=AllowedWhenUntainted

### `GetForbiddenObjectTable(object) -> forbiddenTable`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Usage dans l'UI Blizzard : 5 appels (AuraContainer)
- Arguments : object: FrameScriptObject
- Retours : forbiddenTable: FrameScriptObject
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `GetScriptBucketThrottleLimits() -> limits`
- Statut : **verifie en jeu : present**
- Retours : limits: ScriptBucketThrottleLimits

### `GetSourceLocation() -> location`
- Statut : **verifie en jeu : present**
- Retours : location: string
- Restrictions : MayReturnNothing

### `hasanysecretvalues(values) -> isAnyValueSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a supplied value is a secret value.
- Arguments : values: LuaValueReference
- Retours : isAnyValueSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `issecrettable(table) -> isSecretOrContentsSecret`
- Statut : **verifie en jeu : present**
- Role : Returns true if a supplied value is a secret table. This function will return true if the table value itself is secret, or if flags on the table are set such that accesses of the table would produce secrets.
- Arguments : table: LuaValueReference
- Retours : isSecretOrContentsSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `issecretvalue(value) -> isSecret`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns true if a supplied value is a secret value.
- Usage dans l'UI Blizzard : 28 appels (SharedXMLBase, GamepadSmartNavigation, RestrictedAddOnEnvironment)
- Arguments : value: LuaValueReference
- Retours : isSecret: bool
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `mapvalues(func, values) -> mapped`
- Statut : **verifie en jeu : present**
- Role : Applies a given function over all supplied values individually, replacing the value with the result of the call.
- Usage dans l'UI Blizzard : 4 appels (RestrictedAddOnEnvironment, AuraContainer, SharedXMLGame)
- Arguments : func: LuaValueReference; values: LuaValueReference
- Retours : mapped: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `Mixin(object, mixins) -> outObject`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 117 appels (Settings_Shared, GlueXML, SettingsDefinitions_Shared)
- Arguments : object: LuaValueVariant; mixins: LuaValueVariant
- Retours : outObject: LuaValueVariant
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `RegisterEventCallback(eventName, callback)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 6 appels (ChatFrame, SharedXMLBase, SharedXMLGame)
- Arguments : eventName: cstring; callback: EventCallbackType
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `RegisterUnitEventCallback(eventName, callback, unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : eventName: cstring; callback: EventCallbackType; unit: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `RunScript(text)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (ChatFrameBase)
- Arguments : text: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `scrubsecretvalues(values) -> scrubbed`
- Statut : **verifie en jeu : present**
- Role : Returns a transformed list of values with inputs that are secret values replaced by nil values.
- Arguments : values: LuaValueReference
- Retours : scrubbed: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `scrub(values) -> scrubbed`
- Statut : **verifie en jeu : present**
- Role : Returns a transformed list of values with inputs that are either secret or are not string, number, or boolean type replaced by nil values.
- Usage dans l'UI Blizzard : 42 appels (RestrictedAddOnEnvironment, FrameXML)
- Arguments : values: LuaValueReference
- Retours : scrubbed: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `secretunwrap(values) -> unwrapped`
- Statut : **en jeu : ABSENT** (la doc le liste)
- Role : Unwraps all supplied secrets, converting them back to regular values.
- Usage dans l'UI Blizzard : 5 appels (CooldownViewer, AuraContainer, PrivateAurasUI)
- Arguments : values: LuaValueReference
- Retours : unwrapped: LuaValueReference
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `secretwrap(values) -> wrapped`
- Statut : **verifie en jeu : present**
- Role : Converts all supplied values to secret values, preventing most operations on them from occurring on tainted code paths.
- Usage dans l'UI Blizzard : 17 appels (AuraContainer, UnitFrame, UIPanels_Game)
- Arguments : values: LuaValueReference
- Retours : wrapped: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `securecallmethod(object, method, arguments) -> results`
- Statut : **verifie en jeu : present**
- Role : Invokes a named method on an object with a secure call barrier that prevents errors or taint from function lookup and execution from propagating to the caller.
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : object: LuaValueReference; method: cstring; arguments: LuaValueReference
- Retours : results: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `securecopy(value, options) -> copy`
- Statut : **verifie en jeu : present**
- Role : Securely copies a Lua value. Tables are deep-copied with recursive and shared references preserved. Copied values receive the current execution taint.
- Usage dans l'UI Blizzard : 32 appels (AuraContainer, PingUI)
- Arguments : value: LuaValueReference?; options: SecureCopyOptions?
- Retours : copy: LuaValueReference
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `SetErrorCallstackHeight(height)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (SharedXMLBase)
- Arguments : height: number?
- Restrictions : SecretArguments=AllowedWhenUntainted

### `settablesecurity(table, option)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (CooldownViewer, AuraContainer)
- Arguments : table: LuaValueVariant; option: TableSecurityOption
- Restrictions : HasRestrictions, SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `UnregisterEventCallback(eventName, callback)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : eventName: cstring; callback: EventCallbackType
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `UnregisterUnitEventCallback(eventName, callback, unit)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (SharedXMLBase)
- Arguments : eventName: cstring; callback: EventCallbackType; unit: UnitToken
- Restrictions : SecretArguments=AllowedWhenUntainted, SecureHooksAllowed=False

### `debugprofilestart()`
- Statut : **verifie en jeu : present**
- Role : Starts a timer for profiling. The final time can be obtained by calling debugprofilestop.

### `debugprofilestop() -> elapsedMilliseconds`
- Statut : **verifie en jeu : present** ; utilise par TemperedWorks
- Role : Returns the time in milliseconds since the last debugprofilestart call.
- Retours : elapsedMilliseconds: number

## Types

### `TableSecurityOption` (Enumeration)
- Valeurs : DisallowTaintedAccess=0, DisallowSecretKeys=1, SecretWrapContents=2

### `CreateFrameOptions` (Structure)
- Champs : frameType: cstring; name: cstring?; parent: SimpleFrame?; inherits: table<cstring>?; id: number?; forbidden: bool = False; hidden: bool = False

### `ScriptBucketThrottleLimits` (Structure)
- Champs : luaScriptBucketThrottleMaxMsPerSecondNormal: number; luaScriptBucketThrottleMaxMsPerSecondRestricted: number; luaScriptBucketThrottleMaxMsBurstNormal: number; luaScriptBucketThrottleMaxMsBurstRestricted: number

### `SecureCopyOptions` (Structure)
- Champs : maxTraversalDepth: number = 100; wrapUntrustedFunctions: bool = True; permitScriptObjects: bool = False

### `SecureDelegateOptions` (Structure)
- Champs : wrapUntrustedFunctions: bool = True

### `EventCallbackType` (CallbackType)

