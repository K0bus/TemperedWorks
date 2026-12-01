# Changelog

## 1.30.0 - Raid frames on secure group headers
- The raid frames are now made by the game: `SecureGroupHeaderTemplate` headers create, fill, sort and move the frames as the roster changes, **in combat too** (the old fixed 40 buttons could only be rearranged out of combat). One header per raid group, chained side by side (an empty group leaves no column; "One column per raid group"), or one header for everybody in columns of "frames per column"; one more for a party when "Use them in a party too" is on. "Anchor side" decides which edge the columns line up against.
- New `UI\RaidTemplate.xml` (the compact button template: click attributes, then `TemperedWorksRaid_OnLoad` draws it); the first XML of the addon.
- Unverified in game: the header attributes (`point`, `yOffset`, `groupFilter`, `initialConfigFunction`), the template loading, spacing sign of `yOffset`.

## 1.29.0 - Group rolls: columns, d20, style
- The players of a roll are shown in four columns: Need, Greed (with Transmog), Pass and "..." (not chosen yet), each with a count; class-coloured names, rolls that climb to their value, the winner in gold with a star, losers faded.
- A real **d20** (new art `die20`, an icosahedron seen from the front, tinted gold and grey by the animations) replaces the plain square; it spins while you roll and settles on your number.
- Options: roll window style (Modern / Minimal), scale, space between cards. `/tw rolls boss` shows four drops of a made-up boss kill, a moment apart.
- The d20 is on the card from the start ("?") and rolls once you choose; players who chose but have no roll yet show flickering numbers until their roll lands. A defeat no longer reddens the card: a red glow and ring around the die, a shaking, cracking die and a red banner.

## 1.28.1 - Cast bar text
- Unit frames: the spell name stays no longer on screen after the cast ends: the text frame above the bar is hidden and cleared with the bar.

## 1.28.0 - Group rolls: real data, end animation
- The roll card now reads this client's per-encounter loot history (`C_LootHistory.GetAllEncounterInfos` / `GetSortedDropsForEncounter`: `rollInfos` with name, class, state, roll; `winner`, `allPassed`) instead of the old item/player calls that no longer exist here, so the list of players, their choice, their roll and the winner fill in. Names are class-coloured, undecided players show "...", Transmog is a choice of its own.
- `CANCEL_LOOT_ROLL` (sent as soon as you choose) no longer removes the card: it stays for the result and the hold time.
- End-of-roll animation: victory (gold glow, ring, sparks, banner, pulsing die) or defeat (red shade, shaking and cracking die, banner falls in); none if you passed or everyone passed. Option "Dice animation" switches it off.
- Probes and demo: `/tw rolls demo` (a made-up boss drop), `/tw rolls debug`, `/tw rolls history`.
- Unverified in game: the history-to-roll matching by item, the look of the animation.

## 1.27.1 - Auras in instance combat, nameplate auras, mana colour, secret-safe flags
- Auras: the target frame moves the game's own aura container (`TargetFrame:GetAuraContainer()`) under our frame; nameplates move the game's `UnitFrame.AurasFrame` onto our plate (no hook or call into the game's code: that ran under our taint). Fallbacks: `AuraContainer` of our own, then drawn icons.
- Nameplates: buffs you can steal, debuffs mine or all, level, elite marker, absorb, cast icon, bar texture; PvP / role flags read inside pcall (secret booleans).
- Unit frames: mana colour option and a lighter default blue.
- Probes: `/tw uf auras`, `/tw uf container`, `/tw uf blizz`, `/tw plates`.
- Includes 1.27.0 (Tracker) committed together.

## 1.27.0 - Tracker
- New module **Tracker** (off until chosen): a movable row of icons for what you list in one text option: `Fireball` = spell cooldown, `b:name` = a buff on you (shown while it is up), `d:name` = your debuff on the target. Names or numbers, up to 12. Spiral and countdown come from the game's duration objects (`C_Spell.GetSpellCooldownDuration`, `C_UnitAuras.GetAuraDuration`) handed straight to the cooldown frame: nothing compared or calculated, every read in a pcall. Options: icon size, gap, vertical, anchor side left/right, stack count, dim while recharging.
- **Auras that survive instance combat**: in this client addon code cannot read auras of other units in combat/instances ("Auras cannot be accessed when secret while tainted"). Nameplates now move the game's own `UnitFrame.AurasFrame` onto our plate (re-anchored on its `UpdateAnchors`, put back on release, like other nameplate addons) and the target frame uses the game's `AuraContainer` (`CW.AuraGroup`); option "Use the game's aura frames", off = our drawn icons (kept as the fallback, frozen in instance fights, expired ones hide by themselves). Probes: `/tw uf auras`, `/tw uf container`, `/tw plates`.
- Unverified in game: the duration-object functions, `C_UnitAuras.GetUnitAuraBySpellID` / `GetAuraDataBySpellName`, and the dimming test (a cooldown longer than the 1.5 s global one).

## 1.26.0 - Raid frames, group roles, PvP state, range
- New module **Raid frames** (off until chosen): compact rectangles in the forge style (health bar, name, role capsule, raid marker, absorb, optional power and percent, range dimming) for raid1..raid40, and, with "Use them in a party too", for you and party1..4 in place of the large party frames. Every button is a secure unit button of a fixed unit; which set shows is decided by two visibility state drivers (`[group:raid]`, `[group:party]`), so a roster change in combat needs no addon work. **One column per raid group** (option, on): in a raid each group of five gets its own column, in group order, by giving each of 40 slots its raid member (`GetRaidRosterInfo` subgroup) and place; this and the layout only change out of combat (a roster change in a fight waits for its end). Off: roster order in columns of "frames per column". **Anchor side** left or right: frames line up against that edge of the block. The game's raid frames are moved out of sight (option).
- Unit frames: **group role** in a round capsule like the level badge (player and party), **PvP badge** on every frame, **dimming of party members out of range** of your main heal (or the game's group range), with options.
- **Bar texture** setting for the unit frames, raid frames and nameplates: flat, glossy, smooth, glass, striped or brushed, shown as a row of real swatches in the settings (new option type `texture`; four new 64x16 tiles in Art/, `Theme.BarTexture`).
- Nameplates (1.25): level coloured by difficulty, elite and rare marker, absorb bar, cast icon, non-interruptible grey cast bar.
- Unverified in game: the group conditionals of the state drivers, `CompactRaidFrameContainer` / `CompactRaidFrameManager` / `CompactPartyFrame` names, role and PvP textures, `UnitInRange`.

## 1.25.0 - Nameplates
- New module **Nameplates** (off until chosen; the Complete preset turns it on): our own health bar, name, optional health percent, cast bar, raid marker, target highlight (gold border), threat colour (yellow, orange, red) and up to five of your own debuffs with timers, over the game's nameplates of hostile and neutral units (friendly ones optional).
- The game's plate stays in place (it carries the click and the position); its art is made invisible (alpha 0, re-asserted when the game resets it), nothing is hidden or reparented. Options: size, name, percent, cast bar, threat, debuffs, friendly plates, hide the game's art.
- Everything read from the unit is secret-safe: health, name and threat only go to bars and texts or sit inside pcall. Unverified in game: `C_NamePlate`, `UnitThreatSituation`, the duration-object cast bar.

## 1.24.0 - Chat: richer links, tabs, search, saved layout
- **Richer links** (option, on): item and spell links carry their icon in the label, quest links `[[level] Title]` coloured by difficulty for you (the unit frames' vanilla colours).
- **`/tw chat tabs`** creates windows for guild, whispers and group chat with their channels (existing ones are left alone).
- **Copy window search**: a box filters the lines (plain text, case-insensitive).
- **Saved layout**: `/tw chat layout save` stores position and size of the shown chat windows in a module setting, so it travels with presets; `/tw chat layout` applies it, and it is applied at login (option). Unverified in game: `FCF_OpenNewWindow`, `ChatFrame_AddMessageGroup`, `GetChatWindowInfo`, `FCF_SavePositionAndDimensions`.

## 1.23.1 - Quest links in chat
- Shift-click on a quest in the custom tracker (and "Link in chat") now uses the game's own quest link (`C_QuestLog.GetQuestLink` / `GetQuestLink`) instead of a hand-made one without the level; the hand-made one stays as a fallback.
- `/tw chatraw` shows the last chat line with a link, as the filter got it and as the window got it, to diagnose stripped links.
- Includes 1.23.0 (party frames), committed together.

## 1.23.0 - Unit frames: party
- Four **party frames** (party1-4, 75 % width, class-coloured, portrait, health, power, absorb), shown by the game's unit watch while you are in a group, each movable in Edit Mode. Options "Party frames" and "Hide the game's party frames" (`PartyFrame`, only if it exists in this client). Refreshed on `GROUP_ROSTER_UPDATE`.
- Not yet: raid frames, party auras, dispel and role icons (they need a secure group header).

## 1.22.0 - Unit frames: focus, pet, target of target, cast bar
- New frames, same look as the player and target: **focus**, **pet** and a smaller **target of target** (75 % width), each with its own show option, movable in Edit Mode. The game's focus and pet frames are hidden with their own options (the target of target goes with the target frame).
- **Cast bar** under the player, target and focus frames while they cast or channel, driven by the game's duration objects (`UnitCastingDuration`, `UnitChannelDuration`, `SetTimerDuration`, all inside pcall: unverified in game), with the spell name. Option "Cast bar"; aura rows slide down below it.
- Target of target follows its health with a 0.25 s timer (no event exists for it).

## 1.21.1 - Unit frames: clicks, resting, stacking
- Option **Resting animation** (on by default): the zzz icon at the top left of your frame while you are resting, written one Z at a time, bobbing a little and fading out in a 2.4 s loop (`PLAYER_UPDATE_RESTING`, no new art).
- **Clicks with the game's mouse shortcuts**: the secure buttons now carry `*type1` = target and `*type2` = open the menu next to the plain `type1` / `type2`. The game's click bindings (spellbook > mouse shortcuts) take the plain left click for your spells and leave "target" and "open the context menu" to CTRL-left and CTRL-right; a modified click only looks under its own prefix or the `*` wildcard, so those two did nothing on our frames. They are also listed in `ClickCastFrames` for click-casting addons, and the mouse is enabled explicitly.
- **Lowest strata**: the unit frames sit in the `BACKGROUND` strata so every other interface draws over them.
- `/tw uf` reports each frame's state (shown, mouse, size, click attributes) and, 4 seconds later, which frames are under the mouse.

## 1.21.0 - Unit frames (player and target)
- **Unit frames module** (`Modules/UnitFrames.lua`, off by default, on in the Complete preset): your player and target frames as secure buttons (click = target, right-click = menu; the target frame follows `RegisterUnitWatch`). Health bar, thin power and absorb bars, name, level, health text (value, percent or both), elite / rare border, raid marker, dead and offline dimming. Both are widgets of the layout registry (drag them in Edit Mode, scale and reset in Settings > Layout).
- Built from what the unit-frame probe showed about this client: health, power, absorbs and the target's name and class are secret values, so they are only handed to bars and texts (`SetValue`, `SetText`, `SetFormattedText`, `AbbreviateNumbers`, `UnitHealthPercent`), never compared or calculated. Level, reaction, classification, dead, connected and maximum health are readable and drive the colours and borders (hostile / neutral / friendly, class colour for yourself).
- **Design**: an RPG look in the addon's own style instead of flat bars: a round portrait (`SetPortraitTexture`, masked to a circle) inside a bronze-gold ring that turns, for elites and bosses, into a gold winged crown with a glow, studs and a ruby, and for rares into a silver one with a sapphire (an 80 px canvas centred on the ring, drawn larger than the frame), a level badge on the ring, a dark plate (the Skin module's unit panel) holding the name above a groove-set glossy health bar and a thinner power bar, the absorb as a thin line over the health bar. The target is mirrored (portrait on the right), switchable. New art generated by `Tools/build_art.py`: `unit_bar`, `unit_mask`, `unit_ring`, `unit_ring_elite`, `unit_ring_rare`, `unit_level` (both themes). Default frame 230x56 (the ring is drawn at 56 px).
- The game's own player and target frames are hidden by default (moved under a hidden parent and made invisible, moved away again if the game puts them back on a target change or after combat; put back when the option or the module is off). Hiding the target frame also hides its buffs and debuffs until the next version brings auras. Migration 6 moves the first test build's saved size (220x44) to 230x56 and turns the target-frame hiding on. The portrait refreshes on `UNIT_PORTRAIT_UPDATE` / `UNIT_MODEL_CHANGED` (it stayed empty for the player at login).
- Option **Level colour by difficulty** (on by default): the target's level on the badge is coloured like the game's own (`GetQuestDifficultyColor`; the same rules as a fallback: red from 5 levels above you, orange from 3, yellow within 2 below, green above the grey level, grey below; skull-level units red).
- Option **Name on the health bar**: the bar takes the height of the name line as well and the name is written on it (health text at the bottom right).
- **Target auras**: two rows of icons under the target frame (buffs, then debuffs; size and number per row are options): spell icon, cooldown spiral (`C_UnitAuras.GetAuraDuration` + `Cooldown:SetCooldownFromDurationObject`, else the expiration time), stack count (`GetAuraApplicationDisplayCount`) and the aura's tooltip on hover. Aura fields may be secret values here: they are only handed to widgets inside `pcall`, never compared. The icons are created out of combat and only shown, hidden and filled in combat.
- Nothing secure is built, resized or re-anchored in combat: enabling, changing options or giving the game's frames back waits for the end of the fight.
- Not in this version: cast bar, focus, pet, target of target, party and raid frames.

## 1.20.1 - Unit frame probe
- `/tw selftest` gets a **Unit frames** section, to decide how custom unit frames (1.21) can be built on this client: which Blizzard unit and cast bar frames exist and whether they are protected; whether `SecureUnitButtonTemplate` and the secure handler templates can be created, take the click attributes and a state driver; the unit APIs and the StatusBar, Cooldown and Texture methods a custom frame would use; and how health values behave outside combat.
- **Combat sample**: once per session, 2 seconds into the first fight, TemperedWorks records whether health, power, name and aura fields are secret values, whether arithmetic, comparison, `format` and `StatusBar:SetValue` accept them, and shows the result in the selftest (`db.probeCombat`).

## 1.20.0 - Advisor
- **Advisor module** (`Modules/Advisor.lua`, off by default, on in the Leveling and Complete presets): a short list of suggestions in a movable widget (`/tw advice` prints it) and a few toasts. Each aid has its own switch.
  - *What to craft now*: a recipe you know and can make from your bags that still gives skill-ups (most likely skill-up first, then profit); one button crafts, or opens the profession window first.
  - *Profitable crafts*: a toast when a recipe you can make now reaches the ROI and profit you set (Auctionator); at most one every 5 minutes, a given recipe every 2 hours.
  - *What to sell*: at a vendor, the weapons and armour that are not upgrades (needs the Gear module) up to a chosen quality, sold in one click. Grey items stay with Comfort.
  - *Errands*: quests ready to turn in, repair (with a one-click repair at a vendor unless Comfort already does it), bags almost full, mail.
  - *Where to level*: a zone of the Guide that fits your level when you are elsewhere, and the dungeon with the most gear upgrades for you.
- **Advisor window** (`UI/AdvisorView.lua`, `/tw advice`, minimap menu; it opens even when the module is off and offers to turn it on): four tabs, with no cap on the list: *Suggestions* (all of them, with their buttons), *Crafts* (every recipe you can make now: skill-up chance, number possible, profit and ROI, Craft button), *Selling* (what a vendor would buy, Sell all) and *Leveling* (the zones of the Guide for your level with a Map button, the dungeons ranked by upgrades). The on-screen widget has its own switch (**Show the on-screen widget**): turned off, suggestions and notifications go on and the window shows them. `/tw advice list` prints them in the chat.
- The decisions are plain functions of plain data (`PickCraft`, `IsProfitable`, `PickSell`, `Chores`), tested offline.

## 1.19.1 - Edit Mode layouts in presets
- A preset can carry **one of your game Edit Mode layouts** (pick it in Settings > Presets > Game layout): its export text travels in the preset. Applying the preset adds it to the game's layouts as "TemperedWorks - <name>" (a second apply replaces it, your own layouts are never touched, the active layout is not changed) and you pick it in Edit Mode. If the client refuses (combat, API error), the text is kept: `/tw layout` shows it to import by hand.
- `/tw selftest` gets an **Edit Mode** section (which `C_EditMode` functions exist, the layouts, the export). The API reference is now fully verified in game (453 names).
- The result is remembered across the reload and checked at the next login (the chat message used to be lost): confirmed, not kept by the game, or failed; the text stays pending for `/tw layout` until the game is seen to hold the layout. Presets that carry a layout say so in the list and in the import preview; `/tw selftest` shows the last result.
- **The game forbids addons to reload the interface** (`ReloadUI` is protected: it was blocked and reported by BugGrabber): applying a preset, undoing one or finishing the assistant now writes the setup, then prints and shows a toast asking you to type `/reload`.

## 1.19.0 - Presets and first-run assistant
- **Presets** (`Presets.lua`, Settings > Presets, `/tw presets`): save the whole setup under a name (modules on/off, every module setting, widget positions, theme and display settings; never per-character data or what a module learns), apply it (the interface reloads), export it as one text and import one from a friend. An imported text is only parsed (never run), checked against the settings this addon declares, and brought up to date with the same migration steps as the saved variables; a newer one is refused. **Undo** restores the setup that was there before the last preset.
- **Shipped presets** (`Presets/Builtin.lua`): Minimal, Leveling, Complete. `Tools/make_preset.py` turns a preset exported in game into a shipped file.
- **First-run assistant** (`UI/Welcome.lua`, `/tw welcome`): language and theme, overlapping addons detected (ElvUI, bag addons, Details, Naowh professions…), a preset, a short tour, the commands to remember. Nothing changes until Finish, which applies the preset and theme and reloads once. Shown once after login until finished or skipped.
- Modules can declare `presetSkip = { key = true }` for settings that are really data (Flight's learned routes).

## 1.18.0 - Settings and layout
- **Settings search**: a box above every page searches the label, hint, section, page and module name of every setting (accents ignored); a click opens the page at the setting and flashes it.
- **Simple / Advanced** switch: Simple keeps only the key options of a page (`basic = true` in the module's option list; pages with none show everything), Advanced shows all. Nothing is removed. Key options are tagged for Quest tracker, Comfort, Chat, Skin, Tooltip, Loot, Information bar, Bags, Gear and Buff reminder: a first proposal, to review page by page.
- **Modified from default**: each page counts the settings that differ from their default; one click shows only those.
- **Reset**: "Reset this page" puts a page's settings back to their defaults (on a module's main page with sub-pages: the whole module). Two clicks to confirm; only declared options are touched, never the data a module keeps.
- **Layout registry** (`UI/HUD.lua`): `HUD.Attach` puts an existing window in the shared position store (the bag window and the roll history now use it; the bag window's saved position moves there, `Migrations.lua` step 5), `HUD.List`, `HUD.ResetAll`, `HUD.CanMove` (nothing is dragged in combat by default, a protected frame never is). New **Layout** page in Settings: lock in combat, reset every position, and per element its scale and reset.

## 1.17.0 - Diagnostics
- **Error log and safe mode** (`Errors.lua`): errors caught in modules are recorded per module (deduplicated, with count and stack); `/tw errors` shows them. A module that fails to start or raises 5 errors in 60 s is switched off with a toast and stays off until re-enabled (button in `/tw errors`, or its switch in Settings).
- **`/tw selftest`** (`SelfTest.lua`, `UI/ReportView.lua`): a copyable report of environment, game APIs present in this client, modules and views, data integrity, optional integrations and recent errors.
- **API manifest**: `Tools/gen_api_list.py` writes `Data/ApiList.lua` (every game API the addon reads); `tests/run.sh` fails when new code reads an API missing from `tests/fixtures/api_reference.txt`; `--import` merges the `api:` lines of a pasted selftest report.
- `CraftwrightDB` / `CraftwrightCharDB` are no longer declared in the `.toc`. Project under git, `ROADMAP.md` at the repository root.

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
