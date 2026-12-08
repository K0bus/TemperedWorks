---
title: Ref API - Console
type: reference
tags: [blizzard-api, reference, generated]
---

> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build 1.60.1.71309). Ne pas editer a la main.

Systeme `Console` (fonctions globales) : 10 fonctions, 7 evenements, 4 types. Environnement : All. Voir [[blizzard-api/reference/index]].

## Fonctions

### `CalculateStringEditDistance(firstString, secondString) -> distance`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (CommandLineUtil)
- Arguments : firstString: stringView; secondString: stringView
- Retours : distance: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ConsoleEcho(command, addToHistory, prefix) -> result`
- Statut : **verifie en jeu : present**
- Arguments : command: cstring; addToHistory: bool = False; prefix: cstring?
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ConsoleExec(command, addToHistory) -> result`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 5 appels (Console, ChatFrameBase, Kiosk)
- Arguments : command: cstring; addToHistory: bool = False
- Retours : result: bool
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ConsoleGetAllCommands() -> commands`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Console)
- Retours : commands: table<ConsoleCommandInfo>

### `ConsoleGetColorFromType(colorType) -> color`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 4 appels (Console)
- Arguments : colorType: ConsoleColorType
- Retours : color: colorRGB
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ConsoleGetFontHeight() -> fontHeightInPixels`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Console)
- Retours : fontHeightInPixels: number

### `ConsoleIsActive() -> consoleIsActive`
- Statut : **verifie en jeu : present**
- Retours : consoleIsActive: bool

### `ConsolePrintAllMatchingCommands(partialCommandText)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Console)
- Arguments : partialCommandText: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

### `ConsoleSetFontHeight(fontHeightInPixels)`
- Statut : **verifie en jeu : present**
- Usage dans l'UI Blizzard : 1 appels (Console)
- Arguments : fontHeightInPixels: number
- Restrictions : SecretArguments=AllowedWhenUntainted

### `SetConsoleKey(keystring)`
- Statut : **verifie en jeu : present**
- Arguments : keystring: cstring
- Restrictions : SecretArguments=AllowedWhenUntainted

## Evenements

### `CONSOLE_CLEAR`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `CONSOLE_COLORS_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `CONSOLE_FONT_SIZE_CHANGED`
- Arguments : aucun documente
- Restrictions : UniqueEvent

### `CONSOLE_LOG`
- Arguments : message: cstring

### `CONSOLE_MESSAGE`
- Arguments : message: cstring; colorType: number

### `CVAR_UPDATE`
- Arguments : eventName: cstring; value: cstring

### `TOGGLE_CONSOLE`
- Arguments : showConsole: bool?

## Types

### `ConsoleCategory` (Enumeration)
- Valeurs : Debug=0, Graphics=1, Console=2, Combat=3, Game=4, Default=5, Net=6, Sound=7, Gm=8, Reveal=9, None=10

### `ConsoleColorType` (Enumeration)
- Valeurs : DefaultColor=0, InputColor=1, EchoColor=2, ErrorColor=3, WarningColor=4, GlobalColor=5, AdminColor=6, HighlightColor=7, BackgroundColor=8, ClickbufferColor=9, PrivateColor=10, DefaultGreen=11

### `ConsoleCommandType` (Enumeration)
- Valeurs : Cvar=0, Command=1, Macro=2, Script=3

### `ConsoleCommandInfo` (Structure)
- Champs : command: cstring; help: cstring; category: ConsoleCategory; commandType: ConsoleCommandType; scriptContents: cstring; scriptParameters: cstring

