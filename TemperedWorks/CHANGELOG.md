# Changelog

## 1.15.0 - Dungeon tracker
- **Dungeon tracker module** (`Modules/Dungeon.lua`): from the first combat in a 5-player dungeon, counts XP gained, gold looted and item value with hourly rates, in a movable widget (`/tw hud`); toast summary when you leave; survives a /reload; `/tw dungeon [reset]`. Looted items are valued at auction price (vendor price when unpriced).

## 1.14.0 - Comfort
- **Comfort module** (`Modules/Comfort.lua`, off by default): quality-of-life options inspired by Leatrix Plus, in five groups (Automation, Social, Text, Frames, System). CVar changes remember the original value and are restored when an option or the module is switched off; frames are only faded by alpha.

## 1.13.0 - Meters
- **Meters module** (`Modules/Meter.lua`): damage done, healing done (effective) and damage taken from the game's own damage meter (C_DamageMeter), in up to 3 movable windows (click the header to change its type, right-click to reset). Personal view (DPS / HPS / DTPS) chosen automatically outside dungeons and raids; `/tw meter [reset]`.

## 1.12.0 - Buff reminder
- **Buff reminder module** (`Modules/BuffReminder.lua`, `BuffData.lua`): icons for missing class buffs and weapon enchants, and for group buffs (Intellect, Mark of the Wild, Fortitude, Battle Shout, blessings) missing on members, tracked only when the buffing class is present; ratio on the icon, tooltip with the names, "to cast" banner for the buffing class. Movable via `/tw hud`.

## 1.11.0 - Chat
- **Chat module** (off by default): hidden Blizzard chat buttons, tabs and background that fade in on hover, flat edit box with no sticky channel, short channel tags, class-coloured names, timestamps, clickable web links with a copy pop-up, chat copy window (`/tw chat copy`), spam filter (Lua patterns) and keyword alerts, and the last 200 lines per window (plus input history) restored, greyed, after a reload or login.
- Timestamps now read `HH:MM:SS | message` (seconds optional, 24 h or 12 h) and the game's own timestamps are switched off while they are on, so lines are no longer stamped twice. Tabs get a style (text, flat boxes, underline), size and three colours; the chat window gets width, height, text size, background colour and unlocking; menu and scroll buttons can be shown again, and the chat can close up to the screen edge when the scroll buttons are hidden; the copy window keeps the chat colours.
- Settings: new free-text option type (used by the chat lists).

## 1.1.0 - Bags
- **Bags module** (off by default): replacement bag window with merged / per bag / by category layouts, search, sort, bag-slot row to replace bags, and a per-character bank cache browsable from anywhere (`/tw bags`, `/tw bank [text]`).

## 1.0.0 - Craftwright becomes TemperedWorks
- **Renamed**: addon folder, saved variables (`TemperedWorksDB`, `TemperedWorksCharDB`), frames and slash command (`/tw`, `/temperedworks`). `/crw` is gone, no alias.
- **Migration**: `Tools/migrate_wtf.sh` copies the old saved-variables files; the first login adopts them (see README).
- **Themes**: Forge (gold) and Tempered steel (blue), in Settings > Interface and `/tw theme`; `/reload` applies it.
- **New logo**: TW monogram, new wordmark and minimap icon.
- Descriptions rewritten: the addon is an all-in-one interface, not only a profession planner.
