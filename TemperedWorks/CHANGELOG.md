# Changelog

## 1.188.7 - Dispel tracker: left and right clicks
- Back to fixed clicks: left = first dispel (Cure Poison, Dispel Magic, Remove Curse...), right = second (Cure Disease, Abolish Disease, Abolish Poison...), the first again when the class has only one. The reading of the members' debuffs (1.188.6) is removed. The click layer, the per-cell unit in the macro and the release-time action stay.

## 1.188.6 - Dispel tracker: right spell on the left click
- The macro that tried every dispel in turn cast the first one whatever the debuff (no "nothing to dispel" error in this client). Now: left click = the dispel of the type the member carries (read from its harmful auras, on `UNIT_AURA`, out of combat only), right click = your other dispel; with nothing readable, left = first spell, right = second. In combat the click layer is protected, so a cell keeps its last choice until the fight ends. Needs `C_UnitAuras.GetAuraDataByIndex(...).dispelName` readable out of combat (not checked in game). Options "First/Second spell" fix the left / right spells with no smart choice.

## 1.188.5 - Dispel tracker: act on release
- The click layer sets `useOnKeyDown = false`: the trace showed clicks reaching the right unit but no cast sent and no error; a secure button registered for AnyUp can ignore clicks when the game casts on key down. Not checked in game.

## 1.188.4 - Dispel tracker: trace
- `/tw dispel trace` toggles chat lines for each click on a cell, each cast sent and each game error, to find out why a click does nothing.

## 1.188.3 - Dispel tracker: explicit unit in the macro
- The click macros name the cell's own unit (`/cast [@mouseover,help,nodead][@party1] Spell`) instead of relying on `@mouseover` alone, rewritten when the header gives a cell another unit (out of combat; in combat at the fight's end). `/tw dispel` prints the first cell's unit and macro. Not checked in game.

## 1.188.2 - Dispel tracker: click layer
- The clicks moved off the unit button (which the game's click bindings fill with your heal on left click) onto a plain secure action button covering each cell (`click` in `UI/DispelTemplate.xml`), with macros on `[@mouseover]`. Not checked in game.

## 1.188.1 - Dispel tracker: one click
- A click on a cell (left or right) runs a macro `/cast [@mouseover] <spell>` for each dispel of your class you know (or the two spells set in the options); the one that fits the debuff goes off. Click actions are also written under the `*` wildcard prefix so the game's click bindings (mouse shortcuts) no longer take the plain clicks. Shift / ctrl + left click still target. Options "Left/Right click spell" become "First/Second spell".
- Not checked in game: that `[@mouseover]` resolves on the cells, and that a dispel with nothing to dispel fails without consuming the click.

## 1.188.0 - Multi-entrance dungeons: parts
- New `CW.Dungeons` (`Data/Dungeons.lua`): Stratholme (main gate = living side, service gate = undead side), Blackrock Spire (lower / upper), Dire Maul (east / west / north), Scarlet Monastery (4 wings) and Maraudon (3 wings) are split in parts, with boss to part, entrances, final boss and localized labels. Entrance coordinates and some placements are unverified in game.
- Journal: a part selector under the banner; bosses, loot, quests, level, banner portraits and the guide / "Go to the dungeon" buttons follow the part. Opens on the part you are in. Item tooltips name the part.
- "Inside the dungeon" no longer compares entrance coordinates (it broke the Dire Maul wings and the Stratholme Gauntlet); a dungeon is cleared per part by its final boss (rares and summons never count; old "last boss" marks of multi-part dungeons are ignored); the dungeon guide runs per part.
- Gear and Advisor: one loot entry per part with its own totals and level range; part label on piece rows and in the equipment steps; recipe sources name the part when the boss is known.
- Not checked in game.

## 1.187.2 - Class guide: multi-entrance dungeons
- The farm route uses `CW.Dungeons`: Stratholme (living side / undead side), Blackrock Spire (lower / upper), Dire Maul, Scarlet Monastery and Maraudon are told apart, a bare place name ("Blackrock Spire", "Stratholme") is placed by its boss, and the place is shown with the part's own label. Not checked in game.

## 1.187.1 - Class guide: data fixes
- Urok Doomhowl is in Lower Blackrock Spire (was Upper or bare "Blackrock Spire"); "Grand Crusader Dathrohan" is Balnazzar (the same encounter, now one group in the Farm route); "Temple of Atal'Hakkar" is written Sunken Temple, as the Journal calls it.

## 1.187.0 - Class guide: talents
- New **Talents** page in the Class guide tab (between Gear and Rotation): the talent builds of the Method guides for the 28 specs (53 builds, `Data/ClassGuides/Talents_<CLASS>.lua`: one point per level from 10, in Method's order). A build selector when a spec has several; consecutive points on the same talent are merged into one row with icon, name (from the client), ranks, level range and spell tooltip. On your own spec the points you have reached get a green check, the next point to spend is highlighted ("Next point: level N") and the later ones are dimmed.
- Data read from Method's pages: the first tab of each spec is in the page, the others were decoded from Method's own `data-talent` strings with its script (checked against the displayed lists: identical). Balance Druid stops at level 53 (as Method does). One name is not confirmed on a Method page (Rogue "Preparation", id 14185). Build names are translated; talent names come from the client.
- No "use as talent route" button: the Talent routes module works with talent node ids, not spell ids. Not checked in game.

## 1.186.3 - Class guide: polish
- Bare spell ids in the guide texts ("spell 1248636" in enchant lines) are no longer shown. An item whose place equals its kind ("World drop - World drop") shows it once.

## 1.186.2 - Class guide: Gear sub-menu
- The Gear page of the Class guide tab now has a second-level menu under the set selector (the counter and the Tier 0 checkbox stay on top and apply to every entry): Pieces (list with ownership marks and Tier 0 alternatives), Farm route, Other sources (missing quest, crafted, vendor, currency, reputation, world and PvP pieces grouped by kind), Tier 0 set, Trinkets, Enchants & consumables. An entry with nothing to show for the spec is hidden; counts are shown where useful. It opens on the Farm route for your own spec when pieces are missing, else on Pieces, and remembers the last entry for the session.
- `Theme.CreateSubTabs` takes an optional `opts` and a `SetEntries(list)` method (tabs sized to their text, so long French labels fit). New pure functions `CG.OtherSources`, `CG.GearEntries`, `CG.DefaultGearEntry`. French labels "Route de farm" and "Set Tier 0" renamed from "Parcours de farm" / "Ensemble Tier 0". Not checked in game.

## 1.186.1 - Class guide: French texts, Tier 0 switch, farm route on top
- All guide texts now go through the localization at display time: on a French client the intros, stat notes, rotations, tips, set names, enchants, consumables, sources and Tier 0 bonuses read in French (`Locales/Guides_<CLASS>.lua`, keyed by the English data string, 1,900 lines; English stays the fallback on every other client). Spec names are localized too. Spell, item, instance and boss names come from the client or the Journal; a few Forever-only names have no known French name and stay English, and some French terms were written from memory and are not checked against the client.
- "Tier 0 instead of Tier 0.5" now does something: checked, the Tier 0 piece takes the row (the Tier 0.5 piece stays under it, small and grey) and the counter and the Farm route use it; unchecked, the Tier 0.5 piece is the row and the Tier 0 piece sits under it as the alternative. Works without the ClassGuide module's database.
- The Farm route is at the top of the Gear page (under the set selector), for the spec shown, with an explicit line when everything is owned or nothing can be farmed in dungeons.
- Instance names of the guides ("Upper Blackrock Spire", "The Barrow Deeps"...) are matched to the Journal by several variants (The, Upper/Lower, wing suffixes) so dungeon and boss names show localized. Not checked in game.

## 1.186.0 - Advisor: class guides (Method)
- New **Class guide** tab in the Advisor window (`UI/ClassGuideView.lua`, `Modules/ClassGuide.lua`): the stat priority, gear sets, rotations, enchants, consumables and tips of the 28 specs of the 9 classes, from the Method WoW Forever guides (`Data/ClassGuides/<CLASS>.lua`, hand-written data, English prose; item and spell names come from the client). Your class and current spec open first (spec detected from your talent trees, bear form counted for druids); a class dropdown and spec chips let you browse any other spec without changing anything.
- Sub-pages: Overview (intro, strengths and weaknesses, stat chain, races), Gear (sets such as pre-raid BIS and the cheaper alternative, tiers, trinkets, enchants, consumables) and Rotation (numbered steps with spell tooltips, playstyle, cooldowns, tips). Where Method has not published a section yet ("Work in progress": raid BIS, tier sets, trinkets) it is simply absent.
- On your own spec each slot shows worn / in bags / missing and a counter, and a **Farm route** lists the missing pieces by dungeon then boss (most pieces first, instances above your level dimmed as "later", names and levels from the Journal data, click opens the Journal); pieces from quests, crafting, vendors, reputation or currency go in "Other sources".
- **Tier 0 alternative**: every Tier 0.5 questline piece always shows the Tier 0 (Dungeon Set 1) piece of the same slot under it, with its dungeon and boss (`Data/ClassGuides/Tier0.lua`, from Wowhead Forever item sets); option "Use Tier 0 instead of Tier 0.5" (on) puts those dungeons in the Farm route instead of the questline. The Tier 0 set and its bonuses are shown on the Gear page.
- `Theme.CreateTabBar` takes an optional minimum tab width (the Advisor now has seven tabs). Tests: `tests/test_classguides.lua` (data schema, `STRICT=1` wants all 28 specs), `tests/test_classguide.lua` (logic) and a draw of every class, spec and page in `test_modules.lua`. Not checked in game (layout, spec detection, tab width in frFR).

## 1.185.0 - Quest tracker: Shortest Path journey
- New "Journey" section at the top of the own quest tracker (`Modules/QuestJourney.lua`): while Shortest Path Forever guides you, it lists the destination with the time left, then the steps from the one under way on (the next ones in grey), and "Guidance paused" when paused. SPF's own section lives in the game's tracker, which the own tracker makes invisible, so it was not seen before.
- Click on the section title pauses or resumes the guidance, right click skips the step, shift-click stops the journey. SPF only lets the addon that started a journey steer it: a journey started from the map has no controls. Tracker page: options "Show the Shortest Path journey" and "Journey steps shown".
- Journey section look: a pin and the destination in gold, then one line per step with an icon for its kind (walk, boat, flight, tram or lift, portal, teleport; new icons `walk` and `tram`), the step under way lit with the place it ends at in gold and its time quiet, the next ones grey, the time left on the title line. When the step under way is "Use <item>" or "Cast <spell>" (Hearthstone, teleports), a button with its icon closes the line and does it on click (secure button, set outside combat; the item or spell is found from SPF's own words, as its API gives no id).
- New option "Hide Shortest Path's own tracker" (on): while the Journey section is shown, SPF's `journeyTracker` setting is turned off (the arrow, pins and map line keep guiding) and turned back on when the section or the module is off. It writes `ShortestPathForeverDB.journeyTracker`.
- Visibility: new condition "Shortest Path journey under way" (Movement and rest), true while SPF guides a journey (`API.Active`, a paused one does not count), to show or fade elements only on a trip. Not checked in game.
- `/tw quests probe` prints what SPF answers (`Journey`, legs, owner), to settle the shapes.
- `ShortestPathForever.API.Journey / Subscribe / Pause / Resume / SkipLeg` are read in the addon source, not seen in game. Not checked in game.

## 1.184.0 - Quest tracker: tracked quests only
- The own quest tracker lists only the quests you track. In the zone you are in, a grey folded line "N quests not tracked" (per zone and per character) unfolds to list them in grey; shift-click or the right-click menu tracks one. Other zones show nothing.
- "Track the quests of the current zone" is now off by default (a migration turns it off for existing settings), so the tracker follows your own choices.
- Shift-click on a quest outside a chat box untracks it: a chat edit box that exists but is not open no longer takes the link. A quest untracked by hand is never put back by the zone rules.
- Right click on a quest: new entry "Waypoint (Shortest Path)" (only when Shortest Path Forever is loaded) starts guidance to the quickest of the quest's places (Questie objective spawns, else the quest's point on the current map). `ShortestPathForever.API.Navigate` is read in the addon source, not seen in game.
- Failed quests show in red with "(Failed)", and a red line under them says where to take them again. Right click > "Retake the quest" (also the click on that line or on the failure notification) abandons the quest after a confirmation, guides you to its giver with Shortest Path and keeps it in a "To take again" section of the tracker until you accept it again. New option "Failed quest notification" (Tracker page). The giver comes from Questie (`startedBy`), not yet seen on a real failed quest.
- Not checked in game.

## 1.183.0 - Dispel tracker and dispel outline
- New module **Dispel tracker** (Combat, off by default), in the spirit of Decursive: a grid with one cell per group member (secure group header, so it follows the roster in combat too). A cell fills and outlines itself in the colour of the debuff's dispel type (magic, curse, disease, poison) while the member carries one you can dispel (or any typed debuff), shows the debuff icon with its timer, and dims out of range of your dispel. Left click casts your class's first dispel (Cleanse / Purify, Dispel Magic, Cure Poison, Remove Curse, Remove Lesser Curse), right click the second (Abolish / Cure Disease, Abolish / Cure Poison), shift or ctrl + left click targets; both spells can be set by name or id. Shown in a group, in a group in combat, or always. `/tw dispel` diagnoses.
- Unit frames (player, target, focus, pet, party) and raid frames: an outline in the colour of the dispel type of a debuff you can dispel (or of any typed debuff, or never), thickness 1-5 px: Unit frames > Indicators > Dispel outline.
- Addon code cannot read other units' auras in combat on this client: the colours and icons are painted by the game's aura display (`AddDispelTypeTexture`, PreserveAsset style), so nothing knows who is afflicted: no sorted list and no sound, unlike Decursive.
- Not checked in game.

## 1.182.0 - Raid frames: auras that keep up, totems in a pile
- The buff and debuff icons of the raid frames could stop updating: the game's aura display only follows its unit token (raid5...), so when the raid was reshuffled and the token named someone else, or a member came back from far away, it kept an old list. The icons are now rebuilt on every roster change, when a frame gets its unit, when a member comes back in range or online, after a fight, and by a slow sweep (each frame about every 5 s).
- New options in Raid auras: "Shaman totems" and "Group auras" (paladin auras, Trueshot Aura, Leader of the Pack, Moonkin Aura, Blood Pact): shown, piled (default: out of the buff list, in one small overlapping stack with a gold frame after the buffs, so they no longer take the buff slots) or hidden. The editor shows a pile on some simulated members.
- The spell ids of these buffs come from memory: `/tw uf raidauras` lists the buffs of your friendly target (or yours) with their ids, out of combat, to add a missing one.
- Not checked in game.

## 1.181.6 - Dungeon tracker: dying no longer restarts the run
- Releasing at the graveyard after a death and running back in no longer ends the dungeon run: XP, gold, items and the killed bosses in the quest tracker carry on. Coming back to life outside the dungeon (spirit healer) still ends it.
- A reset dungeon is now told apart from the same copy: the creatures' identifiers carry the instance copy, and a creature from another copy ends the old run (the next combat starts the new one).
- Not checked in game.

## 1.181.5 - Advisor: quests ready, once
- The "Quest ready to turn in" notification no longer fires for every quest already complete after a login or a /reload: the quests already announced are kept per character, and nothing is counted while the quest log is still empty at login.
- New Advisor option "Quest ready notifications" to turn these notifications off while keeping the errand in the list.
- Not checked in game.

## 1.181.4 - Fishing: no lure at 100 %
- When your skill without a lure already catches 100 % in the zone (the zone's level, or the one learned from your own get-aways), no lure is put on: the fishing key casts straight away, the lure buttons are greyed with "no lure needed", the lure line says "100 % here: no lure needed" and the "lure ends" alert stays quiet. Without the zone's level, lures work as before.
- The bonus of the lure put on by the key or a lure button is remembered, so a lure still running is taken out of the count.
- Not checked in game.

## 1.181.3 - Fishing: the pole really equips
- Equipping the pole on entering fishing mode and putting the weapons back did nothing: `EquipItemByName` does not exist on Forever (seen with `/tw fish probe`); it now goes through `C_Item.EquipItemByName`.
- `/tw fish probe` checks `C_Item.EquipItemByName`, `C_Item.GetItemInfoInstant` and `C_TooltipInfo.GetBagItem` instead of the missing globals.
- Not checked in game.

## 1.181.2 - Fishing: any pole, the best one
- A pole was only recognised from a list of seven known poles, so another pole in hand was taken for a weapon: nothing was saved, nothing came back. Now any item of the "fishing pole" weapon type counts.
- The pole taken from the bags is the one with the biggest fishing bonus, read from its tooltip ("Increased Fishing +N"), the known list as a fallback.
- Entering fishing mode (key, button, /tw fish on) now puts that pole in hand, saving your weapons first (option "Pole in hand in fishing mode", out of combat only).
- `/tw fish probe` shows the main hand, the best pole of the bags with its bonus, and the saved weapons.
- Not checked in game.

## 1.181.1 - Fishing: weapons back
- Leaving fishing mode did not put the weapons back: they only came back after the idle pause, a mount or a fight, and only when the fishing key had equipped the pole. Now the weapons in hand are remembered as long as they are not a pole, so a pole taken by hand also saves them; they come back when fishing mode ends (any reason: Leave button, key, walking away, pause) and when you stop fishing without the mode.
- In a fight: the swap is tried as the fight starts; if the pole is still in hand a second later, it is tried again as soon as the fight ends. Weapons you changed yourself in the meantime are left alone. Moved from the one-button part to the module, so it works with the fishing key off too.
- Not checked in game.

## 1.181.0 - Fishing: milestone cards
- The angler's journal Milestones tab is a grid of cards (three per row): the goal's icon (the fish itself for fish goals), a title, what to do, the family, a progress bar with "have / goal" (money goals in coins), and once reached a gold border, a check and the date. Reached cards go after the others, the closest to done first; filters by family (left / right click) and by state (all, in progress, reached); the overall progress on top.
- 76 milestones in nine families: catches (1 to 10,000, and 50 that got away), collection (different fish, the whole journal, fish caught 100 / 500 times), remarkable fish (Nightfin, Sunscale, Summer Bass, Winter Squid, Deviate, Darkshore Grouper, Oily Blackmouth, Firefin, Stonescale Eel, Lightning Eel, Greater Sagefish, Darkclaw Lobster, Whitescale Salmon, Large Mightfish, Tastyfish, Nat Pagle's four), trophies, treasure (chests, clams, gold fished), zones, time, skill (75 / 150 / 225 / 300), sessions and records (catches in a session, per hour, gold per hour, points).
- A milestone reached while you fish pops a notification with a sound (option "Milestone notifications"); the ones already done before are marked silently at login, with that date.
- Not checked in game.

## 1.180.2 - Fishing: skill points counted
- Skill-up animation (option "Skill-up animation", on): the panel's skill bar fills from the old rank to the new one with an ease-out, a gold glow flashes over it, a light sweeps across to the new fill, and "+1" rises next to the rank.
- "Skill points" stayed at +0: a skill-up was compared with the cached rank, and that cache is cleared by the skill message itself, each cast and each gear change, so there was nothing to compare with. The session now keeps its own last known rank and compares the rank read from the game with it, on the skill events, again 0.3 s after the skill message, and every second while fishing. The time to the next point (tooltip) works from the first point.
- Not checked in game.

## 1.180.1 - Fishing chat: cleaner
- The fishing chat looked rough in game (a framed box, whole lines in the channel colour, the realm after the name). Now: no box, the lines sit on the world with a soft shadow; a 2 px bar in the channel's colour starts each line, then a muted tag (Guild, Party, "to" for your whispers, the channel number), the name in class colour without its realm, and the message in plain text.
- The game's input line is invisible in fishing mode until you press Enter (it comes back while you type, and as it was when the mode ends).
- Not checked in game.

## 1.180.0 - Fishing: simple chat
- In fishing mode the game's chat fades out with the rest of the interface (only its input line stayed). A clean chat block (`UI/FishingChat.lua`, HUD widget "Fishing chat", movable) now shows the messages that matter: whispers (yours too), group and raid, guild and officer, say / yell / emotes, and optionally the public channels; names in class colour, lines in the game's chat colours, at most 6 lines (option), fading after 60 s (option, 0 = they stay). Enter still opens the game's input line to answer. Not shown when "Keep the chat" is on. The last lines received before the mode are shown when it starts.
- Not checked in game (`Ambiguate`, `GetPlayerInfoByGUID` are new to the addon).

## 1.179.3 - Fishing: sound page, clearer session
- **Sound** has its own page in the Fishing settings (so the bobber's splash stands out): turn the game's sound and effects on if they are off, master volume (optional), effects, music, ambience and voices volumes, silence your character's error voices, sound in the background. When: from the first cast until you stop fishing (default, also without fishing mode), or in fishing mode only. Everything is saved before it changes and put back after the pause (or at the next login after a crash); changing an option while fishing applies at once.
- **Session stats**: Time, Catches, Catches / hour, Value, Gold / hour, Skill points (the label with the gold per hour was cut, and "Next point" read "-" until a point was gained). The time to the next point moved into the Skill points tooltip; every number explains itself on hover.
- Money in the fishing panel, toast and journal uses the game's coin icons (gold and silver, or silver and copper).
- Not checked in game.

## 1.179.2 - Fishing: catches counted, cast bar
- Catches were not counted in game (counters and journal stayed still). Likely cause: auto-loot (or the fast loot of the Loot module) emptied the loot slots before `LOOT_OPENED` read them. The catch is now read at `LOOT_READY` first, then `LOOT_OPENED`, and if both find the slots empty, from the "You receive loot" chat lines that follow within 6 s of the bobber (gathered for half a second, counted once). `/tw fish probe` shows the last loot seen (event, fishing loot, items, skipped or not).
- Each catch shows above the fishing panel (icon, name, count) for 4 s, or as a notification outside fishing mode. Option "Show each catch".
- Cast bar: a thin line under the fishing panel while the line is out, shrinking with the time left on the bobber (orange under 5 s), with the seconds. Option "Cast bar".
- Not checked in game.

## 1.179.1 - Fishing: one key, no double click
- The double right-click is removed (it did nothing in game, and stealing the right button fought the camera): fishing goes through the key bound in the game's Key Bindings > AddOns > TemperedWorks ("Fishing: cast, then hook"). Each press equips the pole, opens a clam, puts a lure on or casts, and hooks while the line is out; the first cast starts fishing mode.
- The panel's footer shows that key, or, in orange, where to bind it when none is. `/tw fish probe` reports the bound key.
- Not checked in game.

## 1.179.0 - Angler's journal and lures
- **Lures in the fishing panel**: the lure on your pole and its time left (orange under a minute, "No lure" when there is none), and the lures in your bags as buttons, the best one your skill can use first (underlined), the others greyed with the skill they need; a click puts it on the pole (secure macro, out of combat). A sound and a flash 30 s before the lure ends and when it is gone, with a reminder that the fishing key puts a new one on. Options "Lures in the panel" and "Lure running out".
- **Angler's journal** (`UI/FishingJournal.lua`; the panel's Journal button, `/tw fish journal` or a key binding; account-wide, filled at once from what you already fished):
  - Catches: every fish of the journal, caught or not, and anything else you fished; filter all / caught / missing, sort by count or name; mastery pips (10, 50, 100, 250, 500). Detail: count, first catch (date and zone), last, best zone, most in one session, auction value of all you caught, the zones where it lives, when it bites (night, day, season), cooking recipes.
  - Zones: each zone fished with casts, escapes, threshold (learned or not), catch share and collection.
  - Records: time fishing, casts, catches, escapes, different catches, value, sessions; longest session, most catches, best catches and gold per hour (10 min or more), most points; the last sessions of the character.
  - Milestones: first catch, 100 / 1,000 / 5,000 catches, a trophy, a Nightfin Snapper, Nat Pagle's four fish, 40 Tastyfish, the whole journal, a fish mastered, 24 hours, Fishing 300.
- Not checked in game: the lure buttons (secure macro `/use item` then `/use 16`), the journal window.

## 1.178.0 - Fishing module
- New module **Fishing** (Settings > World, on by default; `Data/Fishing.lua`, `Modules/Fishing*.lua`, `UI/FishingView.lua`):
  - **Catch chance**: your skill with its bonus (pole, lure, gear: the modifier `GetProfessionInfo` gives), the zone's no-get-away threshold (Classic table, minimum = threshold - 95) and the chance between them (linear estimate, shown as such). Your own casts correct it: a fish that got away proves the zone needs more, 20 clean casts at a skill prove it needs at most that; the panel then says "learned", and shows the observed catch share.
  - **The fish of the place**: what you caught here first (per zone and place, with its share and the session count), then the zone's typical catches (by skill bracket and fresh / sea water); a dot on fish you never caught, "Collected x/y"; Nightfin Snapper and Sunscale Salmon follow the server hour (four 6-hour blocks), Summer Bass and Winter Squid the season: out of their time they are dimmed with the time until they bite. Tooltip: the cooking recipes that use the fish and its auction price.
  - **Fishing mode**: on the first cast (option), `/tw fish on` or its key binding. The elements the Visibility module knows fade out (chat, minimap and group frames can stay; windows you open are never touched; only the opacity changes, restored exactly), effects louder and music / ambience lower, and a clean panel shows zone and place, clock (server or local) with sun / moon, skill bar, catch chance, fish and session (time, catches out of casts, per hour and gold per hour, value, points, time to the next point measured on your last points). Ends after a pause without casting, when you walk away, mount or a fight starts. The Visibility module pauses meanwhile and gets a new condition "Fishing".
  - **One button**: a key binding (Key Bindings > AddOns > TemperedWorks), an optional key active only in fishing mode, or a double right-click with a pole in hand (armed on the first click's release, not after a camera drag). Each press equips the best pole, opens a fished clam or crate, applies the best lure, or casts; while the line is out the same key interacts with the bobber (soft target interact on, during fishing only). Override bindings only, dropped as a fight starts; your weapons come back afterwards.
  - Sound, bobber and auto-loot CVars are saved before any change and put back, even after a crash (next login). Rare / first catches flash the panel; session summary toast and the last 20 sessions kept; the Stranglethorn contest countdown (Sunday 14-16 h server); zones where you would catch everything when this one is too hard; schools you fished from marked on the world map.
  - Small zone widget outside fishing mode (threshold and chance), with a pole in hand by default. `/tw fish [on|off|reset|probe]` (`probe` lists the APIs, CVars and item ids the module relies on, for the in-game check).
- New icon `fish` (`Tools/build_art.py`).
- Not checked in game: the double right-click, the bobber on the interact key, the escape message and every fishing API are untested on Forever.

## 1.177.0 - Raid frames: role sort, no doubled frames
- Raid frames: with **Use them in a party too** on, the party block also showed in a raid, stacked over your own group's column (names written twice, icons on top of each other). A secure visibility driver now hides the party block whenever you are in a raid, in combat too.
- New option **Sort by role: tanks, healers, damage** (Raid layout, on by default): in each column (or the whole block) tanks first, then healers, then damage, group order among equals (header `groupBy = ASSIGNEDROLE`). The settings preview follows it.
- Cyrillic (and Korean / Chinese) player names no longer show as boxes on the raid frames, unit frames and nameplates: the name's script is read from its letters and the string switches to the game's font for it (`Fonts\FRIZQT___CYR.TTF` for Cyrillic, `Fonts\ARKai_T.ttf` for Chinese; `Theme.SetName`). Korean stays in boxes: its font is not in the client. A name the game hides from addons (secret value) keeps the current font.
- Not checked in game.

## 1.176.3 - Class resource only when useful
- Shaman (and paladin): the Maelstrom Weapon / Holy Shield row only exists when the rune or talent is learned, and it is drawn only while the buff is up (its grooves live on the game's first aura slot).
- Timer bars stay hidden until they run, and run only in a fight (the five-second rule no longer fires on a buff cast out of combat).
- Bars follow the spec focus: swing for melee and tanks, five-second rule for healers and casters (every bar when no focus is known).
- Cooldown bar: a recharging icon keeps its own colours under a light veil, with the game's countdown number sized to the icon in its middle; "Grey while recharging" is now off (switched off once for existing settings), and the game's end-of-cooldown star is replaced by our own ready animation.
- Not checked in game.

## 1.176.2 - Raid frames tooltip placement
- Raid frames: the member's tooltip used to open right beside the frame (`ANCHOR_RIGHT`). New option **Unit tooltip** (Unit frames > Raid frames > Raid layout): *Usual place* (default: the game's default tooltip anchor, so the Tooltip module's anchor applies), *Beside the frame* (old behaviour), *Usual place, out of combat*, *Never*. Leaving a frame only hides the tooltip if the frame owns it.
- Not checked in game.

## 1.176.1 - Guide widget fix
- Guides: hovering or clicking the guide card while no guide was running (just after one was stopped) raised `Guides.lua:97: attempt to index local 'o'`. Every widget callback now does nothing when no guide is active.
- Not checked in game.

## 1.176.0 - Class kit: cooldowns, procs and animations for every class
- New module **Class kit** (Settings > Combat), on by default, for the nine classes (data in `Data/ClassKits.lua`). Movable widgets (Edit Mode or `/tw hud`):
  - **Cooldown bar**: the cooldowns of your class you know (spell book, every rank), spiral and countdown, a flash, a swell and a ring when ready, blue tint when you lack the resource, red when out of range, grey while recharging (out of combat). The game's own proc glow lights the matching icon.
  - **Procs**: big icons in the middle while a proc is up (Clearcasting, Shadow Trance, Enrage, Flurry, Quick Shots, Vengeance, Maelstrom...), with a breathing halo, an orbiting spark, red urgency in the last 3 seconds and a "consumed" animation when it goes. Above them, the reactive spells (Overpower, Revenge, Execute, Riposte, Mongoose Bite, Counterattack, Hammer of Wrath) appear only while usable.
  - **Your debuffs on the target** (Sunder Armor, Rend, judgements, stings, Rupture, Shadow Word: Pain, Flame Shock, Winter's Chill, curses and DoTs, Faerie Fire, Rake, Rip...), a faint icon where one is missing.
  - **Timers**: duration bars of your big buffs (Slice and Dice, Death Wish, Rapid Fire, Ice Barrier, Tiger's Fury...).
  - **Resource**: combo points, Maelstrom Weapon / Holy Shield charges, soul shards, with a glow when full; swing timer (estimated from auto-attack and weapon speed: the combat log is protected on this client), Auto Shot timer (red end = a cast would delay it), energy tick, five-second rule.
  - **Forms and states**: stances, forms and auras (active one lit), and the one-of buffs: seal, blessing, aspect, armor, shield, Battle Shout, Inner Fire, Thorns (a faint icon when none is up).
  - **Totems** (shaman): four slots with time left; a totem drops in with a ring.
  - **Reminders**: reagents of your spells (Flash Powder, Sacred Candle, Ankh, Arcane Powder, Soul Shards...), ammunition, pet missing, pet unhappy; shaken when a fight starts.
- Every aura is drawn by the game's own aura display (AuraContainer slots filtered by spell id), the recipe verified in 1.166.1 for Maelstrom Weapon: it keeps working in combat, where the client refuses addon code the player's auras. Cooldowns go through duration objects, usable / range tints through the game's colour curves: nothing secret is compared.
- New module **Proc alerts**: your class art on both sides of the screen while a big proc is up, optionally for every proc overlay the game lights (runes included); can fade out the game's own proc art; sound choice.
- Shared animations (`UI/Anim.lua`): pop-in, ready, halo + orbit, urgency, stack, full row, consumed, shake, totem drop, ring, slide, screen edge. Setting: off / calm / normal / lively. **Gallery**: `/tw anim`. Samples in every widget to place them: `/tw class demo`.
- Shared spell icon (`UI/SpellIcon.lua`); the **Tracker** uses it (flash when ready, pop when an aura appears: new option).
- `/tw classprobe`: what this client allows (spell ids and names, secrecy of the answers in and out of combat, forms, totems, auto-attack, aura slot hooks, the game's proc events seen); kept in `TemperedWorksDB.classProbe`.
- Art: `Art/Class/` (halo, orbit, flash, wave, full, spark, nine screen-edge motifs), white and tinted at runtime; preview `Tools/art/class_preview.png`.
- Visibility: the mouse-over test skipped no child; in combat the game's aura slots (Class kit widgets) answer `IsShown` with a secret value, which raised an error every tick. Unknown is now treated as hidden.
- Damage meter: numbers are rounded to whole numbers (DPS and HPS showed decimals); in combat a rate is rounded by the game and shown without abbreviation.
- Spell ids are from the 1.12 list, from memory: not checked in the Forever client. Nothing of this was checked in game.

## 1.175.0 - Damage meter rebuilt
- The two fixed meters are replaced by **any number of windows** (Settings > Damage meter > Configure, or right-click a meter > New window). The old settings are carried over (same metrics, sizes and opacity; a personal window where the old "auto" view used it).
- Each window picks its **metric** among everything the game's `C_DamageMeter` counts: damage, DPS, healing, HPS, absorbs, interrupts, dispels, damage taken, avoidable damage taken, deaths, enemy damage taken. Or a **personal summary** (your own lines only, any metrics).
- **Fights**: current fight, overall (since the last reset), **this instance** (every fight of the dungeon or raid, summed after each fight), or any fight of the game's history. New instance: ask (notification), reset automatically, or keep everything.
- **Modes**: each window says whether it shows solo, in a group, in a raid; and when (always, in combat only with a delay after, in instances only, hidden).
- **Customisation**: name, width, height, scale, lock, row height and spacing, rank, spec/class icon, amount, rate, percentage, your row pinned when out of view, short or full numbers, bar texture, colour by class / metric / custom, bar opacity, class-coloured names, font, size, outline, background colour and opacity, border, title bar, footer.
- **Resize** from the corner grip, **scroll** with the wheel (Shift = a page), **hover** for the top spells (or the last hits before a death), **click** for the recap, **right-click** for the window menu (metric, fights, display, modes, visibility, lock, report to chat, new / delete window).
- **Combat recap** window (`/tw meter recap`): fight list, one table with every metric per player (click a column to sort and pick it), detail of the selected player: spells with share and rate (hover for the targets) or the death recap.
- Limits of the client: in combat every amount is a secret value for addons. The windows keep Blizzard's order and show the numbers, but percentages, sorting by us, instance sums, chat reports and the recap wait for the end of the fight. No overhealing, threat, activity time or custom metrics: the combat log is closed to addons, only what `C_DamageMeter` counts can be shown.
- Not checked in game.

## 1.174.0 - Party and raid frames: auras, mouse shortcuts, small group
- Party frames: buff and debuff icons beside each frame, drawn by the game's aura display (they keep updating in combat and in instances). Unit frames > Auras > Party auras: which buffs (none / cast by you / for the raid / all), which debuffs (none / you can dispel / all), side (right or left), icon size, icons per row.
- Raid frames: every mouse button is registered on the compact frames, so the game's mouse shortcuts (click casting) on right, middle and side clicks work; only the left click did before.
- Raid frames: **Small group** size. With at most N members (5 by default, you included: your party, a small raid) the frames take their own width, height and icon size (150 x 48, 18 px icons by default). The switch waits for the end of a fight. The raid editor shows it with 5 simulated members.
- Raid frames: out-of-range dimming now follows the party frames' rule: a member in another zone or on another map is out of range. Your own frame is never dimmed. Party and raid share one range test (`U.OutOfRange`).
- Not checked in game.

## 1.173.3 - Water Shield recognised
- `/tw buffs` (2026-12-13): Forever's Water Shield is spell 408510 (a rune spell, as on Season of Discovery), named "Bouclier d’eau" with a typographic apostrophe on the French client. The id is in the data, and the spell-book lookup by name now ignores the apostrophe's form.

## 1.173.2 - Water Shield found in the spell book
- `/tw buffs` (2026-12-13): Water Shield unknown under the TBC/Wrath ids on Forever. A buff entry can now name its spell (`bookName`): when none of its ids is known, the spell of that localized name in the spell book (`C_SpellBook` skill lines) is adopted, looked up at most every 30 s.
- `/tw buffs` lists the shields and imbues of your spell book with their spell id (replaces the empty spellbook[1-8] line).
- Not checked in game.

## 1.173.1 - Shaman shield follows your spec
- The buff reminder always offered Lightning Shield (Water Shield only counted as "up"). It now asks for Water Shield with a healer spec and Lightning Shield otherwise, each satisfied only by its own aura; falls back to the other when the wanted one is not learned. Per talent group: "Elemental shield" on Settings > Specializations > Talent groups. `/tw buffs` lists both shields (known / up) and the one wanted.
- Water Shield spell ids (24398, 33736, 52127) not checked on Forever.

## 1.173.0 - Each talent group, its own setup
- Settings > Specializations > Talent groups, per group: an **equipment set** (the game's manager) and a **layout preset**. Switching to the group offers them, never forces: a click on the spec notification equips the set (after combat if you are fighting), a second notification applies the preset (then /reload). The set notification shows even with "Notify on spec change" off.
- **Talent route** per group: the talent window follows the route of the group you play (the route picked before stays the default of a group never set).
- Shaman: **main-hand and off-hand imbue** per group for the buff reminder (empty: the module's setting).
- Visibility: new conditions "Healer spec", "Tank spec", "Damage spec", "Talent group 1 active", "Talent group 2 active" (Character theme).
- Not checked in game.

## 1.172.1 - Store your other spec's gear from the bag window
- The bank suggestion only lived in the Advisor widget, easy to miss. At the banker the bag window's footer now has a blue arrow button: hover lists the pieces it stores, and the off-spec pieces of an equipment set that stay in the bags (greyed button when there are only those).
- Not checked in game.

## 1.172.0 - Your other spec, everywhere
- Bags: a blue arrow (new `upgrade_off` icon) marks the pieces your other tracked talent group would wear; an upgrade for the spec you play keeps its own arrow. Option "Arrow for your other spec" (Gear > Bags and detection).
- Item tooltips, quest rewards and group-loot rolls show "Resto: +12%" for the other spec, judged against what that spec would wear (the best loadout among your worn and bag pieces), not against your current gear. A quest whose rewards help only your other spec marks that reward as the best choice. The roll advice stays the one of the spec you play.
- Advisor: at the bank, "Store N off-spec pieces" moves them in (pieces of an equipment set stay); hover lists them.
- Not checked in game.

## 1.171.3 - See what the vendor suggestion sells
- Hovering the Advisor's "Sell N pieces of gear" suggestion (row or button) lists the pieces the click sells, then the bag pieces kept for another tracked spec, with that spec's name.
- Not checked in game.

## 1.171.2 - Spec detection checked in game
- Detection from the talent trees checked in game for both talent groups, the inactive one included (shaman: Enhancement, Restoration).
- The play focus copied from the old account setting in 1.171.0 hid that detection: removed, and a talent group still set to that copied focus goes back to Automatic (once).

## 1.171.1 - Spec detection from the talent trees
- Forever gives each class a single specialization ("Shaman", damage, intellect), the same for both talent groups (`/tw spec`, 2026-12-13): it said "caster" for an Enhancement shaman. A group's spec is now the talent tree with the most points in that group's own trait config (`GetCombatConfigIDForSpecGroup` > `C_Traits.GetConfigInfo` > `GetGroupDisplayInfoByTreeID`, points from `GetNodeInfo(...).groupIDs`), its focus from the tree's skill line; the game's specialization is only used for a class that has several.
- Fix: the automatic PvP context never saw battlegrounds or arenas (only the first value of `IsInInstance` was read).
- Spending talent points updates the judgement (`TRAIT_CONFIG_UPDATED`).
- `/tw spec` also lists the points of each tree per group.
- Not checked in game.

## 1.171.0 - Dual spec: gear judged per talent group
- New module **Specializations** (on by default): each talent group (primary / secondary) gets a name, a play focus and its own Pawn scales, with a main scale for PvE and one for PvP. The role of each group is read from the game (`C_SpecializationInfo.GetSpecialization` / `GetSpecializationInfo` for that group) and can be corrected (Settings > Specializations > Talent groups).
- Gear (bag arrows, bag widget, quest rewards, vendors, loot, Recap) is judged for the group you play and the context: PvE, or PvP in battlegrounds, arenas and with War Mode on (`/tw spec pve|pvp|auto` forces it). A toast names the spec and the scale after a change of group.
- Advisor, *what to sell*: never offers the pieces your other tracked spec would put on (its best piece per slot in your bags, two for rings and trinkets) nor a piece of an equipment set (game's equipment manager). With Pawn, no sale is offered before Pawn serves values.
- The play focus was one account setting: each character's active group starts from it once. The Gear focus option now only applies with the Specializations module off; the focus switch of the Gear window changes the focus of the group you play.
- `/tw spec`: what the game returns for each group (spec index, name, role, primary stat, combat config), the detected focus, linked scales and the context.
- Not checked in game: what Forever returns for the second group, the spec change events, the toast, the settings page layout (frFR).

## 1.170.0 - Quest heat map on the world map
- The glow drawn where a quest objective is found is no longer tied to a guide: Quest tracker > Zone quests > *Quest heat map* draws it for your tracked quests (or the whole log), additive so overlapping spawns glow brighter. Needs Questie.
- A TemperedWorks button stacks with the Questie and My Journey buttons on the world map (through Krowi_WorldMapButtons when present). Left click: heat map on/off. Right click: hides only the game's blue quest areas, the markers stay (alpha 0 on `QuestBlobPinTemplate` pins; unverified in game). Both are also options (Quest tracker > Zone quests).
- The heat map also shows on the minimap (option *Heat map on the minimap*), and hovering the glow on the world map lists the quests whose objectives are there, with each objective found there and its count (also on the minimap).
- The *hide the game's quest areas* setting (right click on the map button) also hides the blue areas on the minimap (`Minimap:SetQuestBlob*Alpha`, absent from the API scan: unverified in game, restore values guessed).
- New option *Outline each quest separately*: one outline per quest, each in its own colour. The hover on the map now tests the area inside the outline (the same field the outline is traced from) instead of the blobs, and lists the objectives of each quest inside that circle.
- New option *Outline the heat map areas*: a smooth line round the whole area on the world map (a field of the spawns traced with marching squares: neighbouring spawns melt into one rounded shape, no bubbles), with a short gradient of fainter lines going inwards. Worked out once per map; not on the minimap.
- The heat map is more visible: saturated orange, bigger, normal blending.
- Performance: the heat map and its outline live in a layer that a pan or zoom only moves and scales (they were re-placed one by one every frame, which made the map stutter); rebuilt when the data or map changes and shortly after a zoom stops. The hover tooltip is only rebuilt when its content changes.
- Performance, second pass: the outline is joined into loops and thinned (a fifth of the lines) and only visits the cells the spawns reach; spawns close together share one blob (same look, far less overdraw); the heat map is no longer rebuilt every time the quest log fires an event, only when the set of quests changes.
- Performance, third pass: the heat layer is now a child of the map canvas, so the game's own pan and zoom move it and nothing is placed again while the map moves (it had to be moved and scaled by us every frame). The outline's line width is set again shortly after a zoom stops. The minimap blobs follow the minimap every frame (they stepped at 20 a second). The hover is skipped while dragging the map and leaves the tooltip of a map pin alone; its tooltip is only rebuilt when the quest log changes (it was rebuilt every second, which blinked).
- The heat map layer now sits in the map canvas just above the terrain tiles, so the game's own pins and quest markers stay over it (it was above everything). If the tile level cannot be found it falls back to the previous layer above everything. The minimap's own blips cannot be put over it.
- An exact place (the only spawn of an objective that asks for one: a boss, a lone object; not "kill 8") gets a marker on the spot (map and minimap) instead of an area; the count comes from the quest log line. Finished objectives leave the heat map.
- The heat layer's level is set from the map's pins (under the lowest one) and the tiles; `/tw nav map` prints both.
- Hover tooltips (map and minimap) are owned by our own frames instead of UIParent, so the Tooltip module's *hide in combat* no longer hides them, and they no longer close a tooltip that belongs to someone else.
- New option *Quest areas from the heat map* (on by default): the quest tracker's area test (progress window, item buttons, `/tw quests probe` says "heat") uses the computed per-quest areas, margin included, and falls back on the game's own area when a quest has no spawn near you.
- Minimap outlines: the circles (and per-quest circles, same options) are drawn on the minimap too, traced in world yards from the spawns within 700 yards and again after 250 yards walked, cut at the minimap rim. The minimap hover tests the circle as well.
- The map button waits for Questie's button list before joining it (it was drawn over the game's pin button).
- Not checked in game (needs `/reload` and a capture of the map; the button is parented to the map the same way as the overlay, watch for taint errors).

## 1.169.2 - Tracker reveal fix, bag upgrade combat fix
- Fix: the dungeon *Time* line and the *Gains* lines of the quest tracker replayed their appearance animation every second. They now keep a stable key, so the reveal plays only once.
- Fix: the bag upgrade rows are no longer shown or hidden during combat (their secure button parents are protected).
- Not checked in game (needs `/reload`).

## 1.169.1 - Dungeon run reset, dungeon quest marks
- Fix: redoing the same dungeon (within an hour) kept the boss kills and kill times of the previous run in the quest tracker. A new run (first combat) and `/tw dungeon reset` now clear that dungeon's kills.
- Quest list: elite quests show `[24+]` and dungeon quests get a portal icon before the title (from the quest tag).
- Not checked in game (needs `/reload` and captures).

## 1.169.0 - Upgrade arrows in the bags
- The bag window marks with a green arrow (top right of the slot) every item that beats what you wear. The Gear module decides, so with Pawn installed it is your Pawn scales (the same pieces as the *Bag upgrades* widget, ignored ones excluded). New option *Upgrade arrows* (Bags > Window, on by default).
- New art `Art/Icon/upgrade.tga`: supplied gold arrow (`Tools/src/upgrade_arrow.webp`) recoloured to green by `make_upgrade_arrow` in `Tools/build_art.py`.
- The arrow has a light white outline (around the arrow's own shape); an upgrade judged on your preferred Pawn scale (Gear > Pawn scales) gets a fully gold arrow instead (`Art/Icon/upgrade_pref.tga`). Ignored pieces get no arrow.
- The *Bag upgrades* widget shows only the icon and the gain (no name, narrower). Left-clicking the item (icon or gain, highlighted on hover) equips it (secure button, set out of combat; Shift-click links it in the chat); right-click opens the gear window to compare. The hover tooltip shows the item.
- The *Bag upgrades* widget is bigger (title 15 pt, gain 16 pt, 32 px icons, 200 px wide); *Show the background* and *Background opacity* now sit in its own settings group, in the basic mode.
- New option *Preferred scale only* (Gear > Bag upgrades): the *Bag upgrades* widget (and its notifications) lists only the pieces that are upgrades on the preferred Pawn scale; the arrows in the bags are unchanged.
- The bag upgrade list now uses the same judgement as vendors and quest rewards (Pawn needs a second pass after waking up), and opening the bag wakes Pawn. New `/tw gear bagup` diagnostic.
- Not checked in game: all of the above (needs `/reload` and captures). Arrows cover the bags only, not the bank or other characters' cached bags.

## 1.168.3 - Bar tips and nameplate health text
- Fix: health, power and progress bars showed a small white speck near their right end. It came from the bar groove art (`bar_bg`), which kept blurred remains of the old rivets; `Tools/build_art.py` now flattens them and the art is regenerated (forge and steel).
- Status bars (absorb, cast, Tonic, unit frames) hide their fill texture while the value is zero, in case the client draws a 1 px sliver.
- Nameplates: the health text refreshes on a short tick, so the percentage no longer lags behind the bar.
- Not checked in game: all of the above (needs `/reload` and captures).

## 1.168.2 - Quest progress: bar animation and line reveal
- The progress bars use the animation of the info messages (ease to the value, halo and sparks at the tip, gold to green when done), in the window and in the quest list. New option *Sparkles on progress bars*.
- The bar animates only when a count really goes up: showing the window on a target, reopening it or redrawing the list shows the value at once (counts are remembered on every log update).
- Lines appear cleanly: opacity 0 to 100 while sliding down, each line a little after the one above (window rows and list sections, the dungeon section included).
- *Background opacity* of the progress window now also covers its border.
- The window stays up while you target (or point at) a creature the quest asks for, and lingers *Delay after losing the target* seconds (2 by default) once it is lost, changed or dead, instead of vanishing.
- Fix: the French translations were restored after an edit had removed about 950 lines of `frFR.lua` (uncommitted, never released).
- Not checked in game: all of the above (needs `/reload` and captures).

## 1.168.1 - Current zone from map positions
- New option *Use positions on the map* (Quest tracker > Zone quests, on by default): a quest with a point on the map you are on (`C_QuestLog.GetQuestsOnMap`) counts as the current zone, whatever header the quest log files it under. It moves the quest into the current zone's section of the own tracker and into the automatic zone tracking. Quests whose log header is the zone name still count (union, not replaced). Without map data from the client, the log header alone is used.
- Not checked in game: all of the above (needs `/reload` and captures; what `GetQuestsOnMap` returns on sub-zones and in cities is unknown).

## 1.168.0 - Quest progress inside the quest list
- New option *Show it in the quest list* (Quest tracker > Progress window): the progress bars are drawn as a section at the top of the own quest tracker instead of the floating window. The section sits below the dungeon section when there is one, and above the zone quests. Same triggers and display time as the window; needs the own tracker (otherwise the window is used). Section rows can now carry a progress bar (`row.bar`) and sections an `order`.
- Not checked in game: all of the above (needs `/reload` and captures).

## 1.167.1 - Frames, buttons and bars refined
- Windows and cards are see-through in the middle again: the hollow mask removes any dark fill (navy or brown), not only navy.
- Buttons use `assets/controls/button_simple.png` (brown); the primary button keeps `button_ornate`, brighter.
- Health and progress bar plate (`plate_thin`): the two cream rivets at its ends are repainted with the fill colour.
- Not checked in game: all of the above (needs `/reload` and captures).

## 1.167.0 - Design rework
- Frames, buttons and fields have new textures, cut from the sheets in `assets/` (`frames`, `controls`). Buttons, fields and dropdowns are cut in three parts (left cap, centre, right cap, `Theme.Slice3`): their height is fixed, only their width stretches. Frames stay nine-sliced.
- Solid icon set (`assets/<family>/solid`, 75 icons): module entries, the Settings pages and the profession hubs use it. Several modules share an icon where the set has no fitting one.
- Accent colour: fields and buttons are tinted too (grey copies in `Art/mono/Control`, `Theme.CtrlPath` / `Theme.TintCtrl`).
- `assets/` keeps every sheet split into single icons (navy, white, solid variants, grey copies in `assets/gray`) with `manifest.csv`.
- Not checked in game: all of the above (needs `/reload` and captures).

## 1.166.1 - Maelstrom Weapon charges in combat
- Fix: the Maelstrom Weapon row froze in combat (the client refuses `GetPlayerAuraBySpellID` and aura lists to addon code then; checked in game: `/tw uf combo` finds 408505 out of combat). The charges are now drawn by the game's aura display: one AuraContainer on the player, five aura slots filtered on the buff's ids (`candidateFilters.includeSpellIDs`, a map), each slot frame laid over its point and holding a bar bound with `SetApplicationBar(bar, { minApplications = i - 1, maxApplications = i })`, the way KstyleUI shows Lightning Shield charges on Forever. The addon never reads the count. Without the container, the old reading stays (out of combat only).
- `/tw uf combo` also says whether the game's display took.
- Checked in game: the points light in combat (one charge), `/tw uf combo` reports the display on.

## 1.166.0 - Unit frames: combo points, Maelstrom Weapon, druid mana bar settings
- **Combo points** on the player frame (Editor > Combo points): a row of 5 points above or below the frame (as wide as the bars; below, it sits under the druid mana bar and pushes the cast bar down), for rogues and druids in cat form. Each point is a small bar of range [i-1, i] handed the same count, so a secret count (`GetComboPoints("player", "target")`, else `UnitPower("player", 4)`) lights the right points without being compared.
- **Shamans**: option *Maelstrom Weapon for shamans* shows the buff's charges in the row instead (`C_UnitAuras.GetPlayerAuraBySpellID` with the Wrath, Season of Discovery and current ids, then the localized name). `/tw uf combo` says what the client answers.
- **Druid mana bar**: at the left under the power bar by default, with *alignment* (left / centre / right), *width* (% of the power bar, default 60) and *thickness* (3-14 px, default 8).
- The Editor preview shows the row (3 sample points, 4 charges for a shaman).
- Not checked in game: the combo count in combat, the Maelstrom Weapon id of this client, the layout.

## 1.165.2 - Raid frames: aura strips fill from their corner
- A buff or debuff strip in a right corner now starts at the frame's right edge and fills leftwards; a bottom strip grows upwards; the centre one starts at its left. Live frames: the container's flow layout (`SetFlowLayoutAnchorPoint`, `SetFlowLayoutGrowthDirection`, `SetFlowLayoutMaximumLineSize`, as oUF sets them, each in a pcall). The editor's sample icons follow the same rule (`R.StripFlow`).
- Checked in game (screenshot, 1.165.1): the editor drew right-corner icons from the strip's left. The fix is not checked in game.

## 1.165.1 - Unit frames: the editors follow the settings
- Fix: the simulated frames of the Editor and Raid frames pages were only painted when the page opened (and by their sample buttons). A setting changed in the page goes to the module's `Changed`, not to the settings refresh: `U:OnOption` now repaints both editors on every change, raid part on or off, also in combat.
- Not checked in game.

## 1.165.0 - Raid frames merged into Unit frames
- The Raid frames module is now a part of Unit frames (switch *Raid frames* on the main page, under the frames list). Its settings live on a new **Raid frames** sub-page, right after Editor: layout, bars and text, auras, range; *Hide the game's raid frames* moves to Game frames.
- Settings carry over (migration step 11): every raid setting moves to the unit frames as `raid` + its old name (`width` -> `raidWidth`), and the switch keeps its state. Raid frames on with Unit frames off: Unit frames come on with only the raid part (player, target, focus, pet, target of target and party frames off, the game's own frames kept). Presets: *Complete* turns the raid part on; a preset saved before this version no longer carries raid settings.
- **Raid editor**: simulated members (5, 10 or 20, button under the preview) drawn by the same code as the real frames, laid out like the game's group headers (columns per group or per count, left or right anchor), with sample roles, a raid marker, a dead member, one out of range, one in combat, absorbs, and buff / debuff icons where the options put them. Repainted on every change and scaled to fit.
- Settings: a module sub-page can now carry its own editor (`extra = function`), so one module can have several pinned previews.
- Not checked in game.

## 1.164.0 - Unit frames: editor and settings pages
- The settings of the unit frames are split into pages. The main page has the switch and the frames to show. Then come **Editor** (size, portrait, bars, texts), **Indicators** (role, PvP, resting), **Auras**, **Party range** and **Game frames**. The old *Content* group is spread over Editor and Indicators.
- **Editor**: a simulated player frame and target frame, pinned above the options, drawn by the same code as the live frames (build / layout / portrait ring), repainted on every change and scaled down to fit. Sample buttons: health (100 / 75 / 30 %), target (normal / elite / rare), cat form (energy + druid mana bar), cast bar. Sample values only, no unit followed; the simulated frames are not secure and are not in the live frame list.
- Not checked in game.

## 1.163.0 - Raid frames: buffs and debuffs
- Each raid frame shows buff and debuff icons, drawn by the game's own aura display (AuraContainer), so they keep updating in combat and in instances.
- New *Auras* options (Raid frames): buffs shown (none / cast by you / for the raid / all), debuffs shown (none / you can dispel / all), the position of each strip (four corners or centre), how many of each (1 to 6), icon size and timer numbers. Defaults: your buffs at the top right, all debuffs at the bottom left, 3 each, 14 px. The raid marker moves to the top centre when a strip takes the top right corner.
- Not checked in game: the icons, the *For the raid* (`HELPFUL|RAID`) and *You can dispel* (`HARMFUL|RAID`) filters on this client, and the strips following a member who changes slot in combat.

## 1.162.1 - Unit frames: druid mana inside the frame
- The druid mana bar now sits inside the player frame, right under the rage / energy bar, as thick and a little shorter; the frame's plate reaches down to hold it while it shows (the cast bar moves down with it).
- Checked in game (screenshot) before this change: the bar showed in cat form, under the frame. The new placement is not checked in game.

## 1.162.0 - Zone guide
- New child module of Guides, `Modules/ZoneGuide.lua`: every quest of a zone as one step-by-step route (needs Questie). Started from Advisor > Leveling > Quests (a zone unfolded: **Start the zone guide** / **Stop the zone guide**), from Leveling > Zones (a level row unfolds into one card per zone, with its quest counts; the New zones cards too) or `/tw zguide [stop]`.
- Pure plan `ZoneGuide.Plan`, two priorities: the lowest quest level first (in the zone before anything on another map), unless another action is on the way (within ~60 yards, or a detour of at most 35 % of the road to the lowest one): the nearest of those first. Everything within ~60 yards of the place reached is done there (hand-ins, then takes, then objectives). Exclusive quests: the first taken wins.
- Worth rule (`ZoneGuide.Worth`, Guides option **Minimum worth of a quest**, default 25 % of the zone's median, 0 = off): each quest's XP at your level over its own trip (start, objectives in their listed order, hand-in; legs under 60 yards free, 100 yards at least) plus 300 yards per objective (the time spent killing or gathering: without it a hand-in next to the giver drowned every quest with something to do; first try in Winterspring left out 7 quests including in-zone ones). The list of left-out quests shows a name shared by two quests once (x2); `/tw zguide why` prints the zone median, the threshold and every quest's XP, trip and rate, best first, with its longest leg (over 5000 yards: where to, on which map) and its legs of unknown distance. The worth uses `ZoneGuide.KnownDistance`: a map the game cannot place gives an unknown leg (not counted) instead of the 100 000 yards the route ordering uses for "far". A chain counts as one: a quest is worth its best rate alone or with the chain it opens, so a poor quest that unlocks a rich one stays (hint *opens a better quest*); a poor chain goes whole. Kept anyway: quests in your log, XP unknown. The start message lists what was left out; TAKE steps show the quest's XP.
- Expected level: quest XP (Questie's `QuestXP`, the game's for quests in the log) added along the plan with the Classic XP curve; a quest needing a level is taken once the plan reaches it. Quests still waiting on a level: the guide is built again on the level up that reaches it.
- Quests kept: in your log, takeable (up to *Upcoming quests: levels ahead* above you), or waiting only on quests of the same zone list. Left out: repeatable quests (Questie `IsRepeatable`, else `specialFlags` bit 1: reputation hand-ins such as Frostsaber Provisions, 110 XP in Winterspring), dungeon quests, group quests unless the new Guides option **Include group quests**, quests gated by a profession or reputation. Explore objectives (Questie `triggerEnd`) become a step at their spot.
- Objectives: `Journal.Objectives(id, map)` now prefers the spawns on the zone's map (a creature found in several zones is sought in this one); the objective area on the map too. An objective whose only known place is on another continent or on a map the game cannot place (`ZoneGuide.Away`) is kept without a place (its step says *Position unknown*; a click still shows Questie's icons). `Journal.QuestPlace(q, finish, map)`: a giver / receiver standing in several zones was taken in the first zone by id; the zone guide now gets its own zone when the NPC stands there (other callers unchanged). Checked in game on Winterspring: Troubled Spirits of Kel'Theril stays left out, its receiver is in Eastern Plaguelands (confirmed in game: a real hand-in on the other continent).
- Shared with the dungeon guide: steps and "done" rules, the target button, the objective area (now drawn only by the guide shown), the automatic take / hand-in (one handler for both guides; the option moves to the Guides group).
- Not checked in game: the whole guide (order on a real zone, Questie `triggerEnd` / `exclusiveTo` / `IsGroupQuest` / `IsDungeonQuest` fields, waypoints, the Advisor button, the rebuild on level up). Shortcuts: straight-line distances, kill XP not counted (the expected level lags behind).

## 1.161.1 - What's new caught up
- `/tw changelog` (*What's new*) had stopped at 1.134.0: `UI/ChangelogData.lua` gets the 45 releases 1.135.0-1.161.0, one short player-facing card each, in English and French.
- `tests/test_modules.lua` now fails when the newest entry of `ChangelogData` is not the `.toc` version; the release skill lists the step.
- Not checked in game: the window with the new cards (French titles fit on one line).

## 1.161.0 - Talent routes: take the next point
- Routes panel: a **Take the next point** button stages the next point of the route on the tree, like a click on the talent (a choice talent gets the route's choice); Shift + click takes every point you can spend now, in route order. The game's *Apply changes* button still learns them. Dimmed, with the reason in its tooltip, while editing, with no point to spend, once the route is done or while the starter build is active. A talent that cannot be taken yet (prerequisite) shows an error and stops there.
- Not checked in game.

## 1.160.1 - Talent routes: readable panel and upcoming points
- Fix: in French the status line of the routes panel takes two lines and covered the first point of the list; the list now starts under it.
- The upcoming talents (when you have no point to spend) get a steady gold outline and glow instead of a faint grey one, and the next point of the list is shown in a lighter colour.
- Checked in game (1.160.0): panel, route reading and numbered badges on the tree (frFR). Not checked: this fix.

## 1.160.0 - Talent routes
- New module **Talent routes** (Advisor and guides group): profiles of talent points in order, shown on the game's talent tree. A panel beside the talent window picks, creates (*New*, or *From tree* with the points spent now), edits, undoes, exports and imports the routes (share text).
- Editing: left click on a talent adds a point to the route, right click removes one, Shift + click on a choice talent picks the next choice; the badge on each talent lists its positions in the route. Nothing is spent while editing.
- Guide: the talents to spend now glow and pulse with their number in the route, the next ones (*Upcoming points shown*, 3 by default) are dimmed, points spent off the route are tinted red. The panel lists the next points with their rank. `/tw talents` prints them in the chat.
- Not checked in game (talent tree hooks, overlay placement on the buttons, panel position).

## 1.159.0 - Unit frames: druid mana in forms
- Player frame, druids: in bear or cat form (rage or energy on the power bar) a thin mana bar shows under the frame, in the mana colour; the cast bar moves down under it. Option *Druid mana in forms* (Unit frames > Content, on by default). Mana read with `UnitPower("player", 0)` / `UnitPowerMax`, handed to the bar only (secret values).
- Not checked in game.

## 1.158.0 - Boss list: quests to take and hand in inside
- In the instance section of the quest tracker, under the bosses: **To take here** (quests whose giver is inside and that you can take now) and **To hand in here** (quests of your log whose receiver is inside), each with a done / total count. A quest taken or handed in during the run stays listed, greyed; a quest whose objectives are done shows *ready* in green. Updated with the quest log.
- Option *Show the quests to take and hand in inside* (Boss list, on by default). Needs Questie for the places.
- Checked in game: the section shows in a dungeon (frFR).

## 1.157.3 - Settings: Pawn scales page follows Pawn
- Fix: a scale imported or ticked in Pawn after the *Pawn scales* settings page was first opened was missing from it until a /reload. The page is built again when Pawn's scale list has changed.
- Not checked in game.

## 1.157.2 - Boss list: the dungeon's quests in the tracker
- Fix: with *Only show the instance quests in instances*, a quest of the dungeon was hidden when the quest log filed it under another header than the zone's name (quest giver's zone, another name of the dungeon). The tracker now keeps every quest Questie places in the instance, under the zone's header.
- Checked in game: the Sunken Temple's quests show under the boss list, in frFR.

## 1.157.1 - Bags: compact keyring
- The *Keys* section shows only the keys you hold (in slot order) and one free slot to drop a new key on, instead of all 32 slots. Its header still reads keys / slots. A new or removed key redoes the layout (the keyring's key count is part of the bags' signature).
- Not checked in game.

## 1.157.0 - Bags: the keyring
- **Keys**: a key button in the bag window's footer (and the *Show the keyring* option) adds a *Keys* section at the bottom of the bags, in every layout. Its slots are the game's own (use, drag, links). It stays out of the sort and of the free-slot count. Shown only when the client has a keyring (`Enum.BagIndex.Keyring` / `KEYRING_CONTAINER`) and `HasKey()` says you have one.
- Keys are saved with each character's bags: `/tw bank <text>` and the holders' counts see them.
- Fix: on this client container -1 is the keyring (`Enum.BagIndex.Keyring = -1`, no `BANK_CONTAINER`), so the bank no longer reads it as its main slots.
- New icon `key`.
- Checked in game (screenshot): the key button and the *Keys* section (32 slots, 3 keys) in the merged layout, in frFR. Not checked: the slots' clicks and tooltip on the keyring.

## 1.156.1 - Unit frames: a member in another zone is out of range
- Party range: a member the client cannot see (another zone, or far away) or on another map than you is dimmed straight away, without asking the healing spell or `UnitInRange`.
- Not checked in game.

## 1.156.0 - Dungeon guide: recap on the way in, the current target on the nameplates
- **Walking into the dungeon**: a toast lists what to do there, grouped by where it is done ("Trash: ...", "<boss>: ...", in the steps' order). The summary on the way out uses the same lines.
- **Nameplates** (Quest marker option): the creature the current step asks for (to kill, or that drops the item) gets a bigger green marker, above the ordinary quest marker. Its creature id is read from `UnitGUID`; a secret guid (in combat, in an instance) keeps the ordinary marker. The markers are redrawn when the guide moves to another step.
- Not done: a point on the dungeon map for objects to use inside (Questie's dungeon spawns and this client's dungeon maps are unchecked; a probe first).
- Not checked in game: the recap toast, the green marker (and whether `UnitGUID` on a nameplate is secret in combat here).

## 1.155.0 - Dungeon guide: inside the dungeon
- The dungeon visit is no longer one step: **Go to the dungeon** (done as soon as you are inside), then one step per objective to do inside, the trash first then boss by boss in the encounter order (the boss that is the target or drops the item; its name in the hint line), and last the quests with no known objective ("Finish X in the dungeon"). Each step is ticked from the quest log, with the kill counter, the drop-chance estimate and the target button (skull) as outside.
- **Loot reminders**: a quest item of the guide still in the loot when the window closes ("Quest item left in the loot": bags full, closed too soon), and a boss that drops an item you still need, down and not looted 20 s later (after combat), gets a "Loot <boss>" toast. The boss kill is read from `BOSS_KILL` / `ENCOUNTER_END`, and failing that from a dead boss still targeted when the fight ends; a looted corpse is seen through `GetLootSourceInfo`. No combat log (forbidden to addons).
- **Leaving the dungeon** with objectives left: a toast and a chat line list them.
- No map point inside a dungeon. frFR strings of the Guides module that were missing are added.
- Not checked in game: everything above (the 8th value of `GetInstanceInfo` as the instance id, `LOOT_SLOT_CLEARED` / `LOOT_CLOSED` order, `GetLootSlotLink`, the reminders' timing). Rebuild the guide (stop it, **Guide** again in the Journal) to get the new steps.

## 1.154.2 - Dungeon guide: every quest taken before any is done
- The dungeon guide's plan picks up every quest it can before sending you to any quest objective: takes first, then the objectives and hand-ins that open another quest to take (prerequisite chains), and only then the dungeon quests' own objectives outside, the dungeon and the hand-ins. Before, the nearest step came next whatever it was, so an objective close by could come before a quest giver further away. The route can be a little longer.
- Not checked in game: a dungeon guide rebuilt with the new order (stop it and click **Guide** again in the Journal).

## 1.154.1 - One Guides module and one widget for every guide
- The profession guide and the dungeon guide are now children of a single **Guides** module (one entry in the settings, with a sub-page each for their options) and share one widget, drawn after the dungeon guide's look: a bare icon (no frame), a clickable step text, optional transparent background. The widget shows the guide last started; when two guides run, a switch button changes which one it shows. Stopping one falls back to the other.
- New `UI/GuideWidget.lua` (the widget component: step icon, text, hint, previous / skip / step list / pin / stop, the list popup, dragging, combat rule) and `Modules/Guides.lua` (the module and the registry of guides). A new guide registers its callbacks with `CW.Guides.Register`. New module field `def.parent`: a child follows its parent's on / off and has no settings page of its own.
- Migration 8 moves the guides' account-wide options (buying mode, lock, auto take / hand-in, ...) to the Guides module. The widget's saved position is new (it was one per guide); the guides' progress is kept.
- Not checked in game: the profession guide's secure card and the dungeon guide's target button in the shared widget, and the look.

## 1.154.0 - Journal: prerequisite quests and the dungeon guide
- **Quests tab**: the quests Questie says are blocked by a prerequisite are kept (group "Prerequisite needed"), and the prerequisite chain of every quest is followed, even outside the dungeon (marked "Prerequisite"). Level shown as `level (required)`.
- **Dungeon guide** (new module `Modules/DungeonGuide.lua`, **Guide** button on the instance banner): a step-by-step order for the instance's quests: pick up place by place (nearest next), objectives outside the dungeon, one visit inside, hand-ins. A HUD widget with previous / next / step list / map pin / stop, a clickable step text that sets the waypoint (also set by itself on each step), optional transparent background, quest markers (our own `quest_take` / `quest_turn` icons), automatic take and hand-in of the guide's quests only (off by default, yields to the Comfort quest option).
- **Objective steps** from Questie: "Kill / Use / Collect X" with the densest spawn cluster as the waypoint, the objective's progress from the quest log, the next step as soon as it is done, the objective area drawn on the world map in the accent colour (hover for what it is), kills counted from looted corpses, and the drop chance from `QuestieDB.GetItemDroprate` to estimate the kills needed ("Kills 12 / ~25"), with an "unlucky" remark once past it.
- **Go to the dungeon** button (banner): waypoint to the entrance through Shortest Path Forever, TomTom or the map pin.
- **Target button** on creature steps: a secure macro targets the first creature name found and puts the skull on it (`/tm`).
- World map: a pulsing glow behind the flight icon of the route.
- Fix: the profession guide widget no longer shows / hides / resizes in combat (ADDON_ACTION_BLOCKED).
- Unverified in game: everything above (Questie field names `preQuestSingle` / `preQuestGroup` / `objectives`, `GetLootSourceInfo`, `/tm` conditions, targeting by name, the zone's look).

## 1.153.0 - Automatic route: real cast time of each recipe
- The route prices each recipe's own cast time (plus 1 s of click and queue) instead of a flat 4 s: new `Data/RecipeCastTimes.lua` (1959 recipes, e.g. 3 s a bolt of linen, 5 s a bag, 12.5 s a vest), generated by `Tools/build_recipe_casttimes.py` from the client tables SpellMisc and SpellCastTimes (`TABLES=SpellMisc,SpellCastTimes node data-hub/casc/export.mjs`). The crafting time in the route dialog is the sum of them. Haste and queueing are not modelled.

## 1.152.3 - Guide: a craft step shows what it makes
- The icon of a craft step was the recipe spell's own icon (a generic profession square). It is now the icon of the item the recipe makes (the blue linen vest), the spell icon only as a fallback. Not checked in game.

## 1.152.2 - Guide: no protected item use from Lua
- Learning a recipe from its item (blue vest pattern) called `C_Container.UseContainerItem` from the click: protected, hence ADDON_ACTION_FORBIDDEN, and with a vendor window open it would also have sold the pattern. The card now runs a secure macro `/use item:<id>` instead, and with a vendor window open it only says to close it first.
- The bank step used the same call to move stacks: it now lists what to right-click in the bank (no automatic withdrawal). Plain-language note: this removes the 1.150.0 automatic bank withdrawal.
- Unverified in game: `/use item:<id>` on the recipe item, the vendor-open message.

## 1.152.1 - Guide: the card's secure click
- The card's secure button only registered the key-up click, while the game fires secure actions on key down when `ActionButtonUseKeyDown` is on (the profession openers of the hub and tabs register both). It now registers both and runs its Lua part once, on release. The open macro also falls back to the profession name. Hypothesis from the code, not confirmed in game.

## 1.152.0 - Guide: the craft step opens the profession invisibly and crafts
- On a craft step with the profession window closed, the click casts the profession (secure macro, as before) and arms the craft: when the game shows the window, the guide calls the craft for the number the step asks (capped by what the bags allow) and our window stays hidden (`Takeover.quiet`, only for the 8 s of that attempt). If the craft call is refused it says "Click the card again to craft." (the second click, with the window open, crafts as before).
- Unverified in game: `CraftRecipe` run from an event rather than a click (it may need a hardware event), whether the game window stays open (invisible at alpha 0 while the takeover is on) and its ESC behaviour, and whether a craft cast survives that window being closed.

## 1.151.1 - Guide: the purchase click opens the Shopping list tab
- With the auction house open, the card's click used to open the purchase dialog inside the Shopping list tab while that tab was hidden, so nothing showed. `AL.Buy` now brings the tab up first (LibAHTab `SetSelected`, or our own tab's click). Not checked in game.

## 1.151.0 - Automatic route: crafting time is priced
- Each craft now costs time (a flat 4 s guess: cast plus click) valued at a new setting, *Value of crafting time* (10 gold per hour by default, 0 = ignore). Without it the search could pick a recipe for a vendor profit of a few coppers and ask for 146 crafts of it. The result carries `craftSecs`; the displayed costs stay money only. `AR.CRAFT_SECS`, `opts.craftTimeValue`, `craftGoldPerHour`.
- Intermediates (bolts of cloth) carry no time penalty: you craft them anyway for the recipes that use them, so the route again levels on bolts to 50 and then crafts with them. Offline on a real Tailoring scan the route shifts away from long cheap grinds; the constants (4 s, 10 g/h) are uncalibrated. Not checked in game; the route dialog shows the total crafting time ("Crafting time: ~N min").

## 1.150.0 - Guide: bank step, step list and preview
- New step *Take from the bank*: after each run of material purchases the guide adds a step that is done when your bags hold everything the run asks for (it passes at once if they do). It says what the bank holds and has to come out ("Take from the bank: 20 x ..."), or, when bags and bank together fall short, "Get the items in your bags". With the bank window open, a click on the card takes the needed stacks out one right-click move at a time (`C_Container.UseContainerItem` on the bank stacks, 0.25 s apart: the client ignores moves that come too fast); with it closed the click reminds you to open the bank. Counts come from `Recipes.Counts` (bags, bank), so the guide reads the bank as the client remembers it. `PG.BankPlan`, `doBank`.
- The *Collect your mail* step is now done when nothing bought at the auction house is still on its way (it no longer waits for the items to be in the bags, which they may not be when they sit in the bank).
- Step list: a new button on the card (list icon) opens the list of every step, the current one lit, done ones ticked, an icon each; a click on a row jumps to that step (back or ahead). Its tooltip shows the next three steps, so you can peek without opening it. `M:Jump`, `M:ToggleList`, `UI/VirtualList`.
- Tests: the new run structure (MAIL then BANK after each purchase run, in the three buying modes), `PG.BankPlan` and the bank step's description and completion, the mail completion by credit, and in the module test the list, the jump (clamped) and the bank click with fake containers.
- Unverified in game: the list popup (layout, scrolling, ESC to close), the card with one more button, the bank withdrawal by right-click moves (and whether the reagent bank or a full bag stops it), and the bank counts when you are away from the bank. `NUM_BANKBAGSLOTS` falls back to 7 if the client has no such global.
- No waypoint to a banker (no banker positions in the data) and no bank step for items made along the way.

## 1.149.0 - Guide: buying modes and the mail step
- New option *Buying mode* (Settings > Profession guide, `buyMode`, "Each stage" by default): "Each recipe step" keeps the purchases where each craft step needs them (as before); "Each stage (between two ranks)" merges the purchases of the skills between two profession ranks into one step per item at the start of the stage; "The whole route" merges them all at the start. A merged step asks for what has to be held at once. Patterns, recipes and trainer steps keep their place. Changing the mode rebuilds the guide (what is already done is skipped as when it started). `PG.Group` in `Craft/ProfGuide.lua`.
- New step *Collect your mail* after each run of auction house purchases (they arrive by mail): it lists the items, is done when they are in your bags, shows the item icon and a mail glyph, and marks the nearest mailbox on the map (Shortest Path Forever route, else TomTom, else the game's waypoint). With the mailbox window open its click reminds you to take the items: this client has no `TakeInboxItem` or `AutoLootMailItem`, so an addon cannot take them for you.
- New `Data/Mailboxes.lua` (`Tools/build_mailboxes.py`, from Questie's object table and QuestieDB's area -> map tables already on the machine, nothing downloaded): 56 mailboxes on 38 maps, including the capitals. `Sources.Mailboxes()`.
- Tests: the three modes and the mail steps on one example (order, merged amounts, lowest confidence), MAIL done/description/icon/action, mailbox data (a map and a position in percent each, the four capitals present), and the option rebuilding the guide in the module test.
- Unverified in game: the option page entry, the guide with a merged step (a 438 x purchase in one go), the mail step's waypoint (positions come from Questie's mailbox objects, whose area -> map conversion was done offline), `MAIL_SHOW` / `MAIL_CLOSED`, and that the step is done when the items are in the bags.
- The mailbox list covers 38 maps only: a village with no known mailbox gives no waypoint for that step.

## 1.148.0 - Guide: the right list of vendors, purchases on their way by mail
- Cause of the NPCs too far away: the shipped vendor list keeps only 4 vendors per faction per item (`data-hub/hub/export.py`, `MAX_VENDORS_PER_SIDE`), chosen by id, and `S.QuestieItem` also cuts at 4 (trainers at 8 in the guide). The guide now asks Questie for every vendor of the item (`Sources.Vendors`, up to 300, other faction left out, located NPCs only) and uses the shipped list only without Questie. Trainers go up to 60.
- Nearest: distances in yards on the world map (`Sources.Distances`, the Navigation module's conversion) for the whole continent, then Shortest Path Forever on the five nearest, then percent of the map you stand on, then list order (`PG.Closest`, `Travel.Pick(places, pos, dist)`); the answer is kept 5 seconds.
- Auction house purchases arrive by mail: they now count for the guide as soon as they are bought, until they appear in your bags (a day at most), as in Crafter's Journal (`PG.OnWay`, `ProfGuide:OnPurchased`, called when a commodity purchase succeeds). Crafting with the materials still in the mail says "Your purchases are in the mail: collect them first".
- Audit of the whole module with limits and ideas ranked by value: `docs/metiers/guide-audit-et-idees.md`.
- Tests: full Questie vendor list (not 4), `PG.Closest`, `Travel.Pick` with yards, `PG.OnWay` (arrival, spending stock, expiry), and a pass over the card's click paths with fakes.
- Unverified in game: all of it, in particular that Questie's `Item.GetAll(item, {"vendors"})` returns the full list the way the code reads it, the world-yard distances, the `COMMODITY_PURCHASE_SUCCEEDED` hook, and that Forever really mails auction purchases (Crafter's Journal says so in its code).
- The shipped list is still 4 per faction until the data hub is run again with a higher cap.

## 1.147.0 - Guide: purchases at the auction house, nearest vendor fixed, icons and a clickable card
- No gathering in the guide: a reagent no vendor sells is a purchase "at the auction house" (new `BUY` step with `ah`, its own icon, no NPC to walk to, nothing "not confirmed" about it); a reagent a vendor sells is bought from the vendor unless the auction house is at least 10 % cheaper (`PG.VENDOR_EDGE`, Auctionator prices, vendor price from `Data/ReagentSources.lua`). A reagent with no known source is also an auction house purchase (it was a gathering step).
- Nearest vendor fixed (bug of 1.140.0): with Shortest Path Forever, the vendor was chosen among the first five of the list, not the five nearest, so standing in Stormwind could send you to Goldshire. `Travel.Pick(places, pos)` now measures the five nearest in a straight line (same map first); the map button and the step's NPC use it.
- The guide card shows the icon of what the step targets (the item, the recipe, or the profession for a rank), with the kind of step as a small glyph on its corner.
- The card is a button, as the banner of Crafter's Journal's assistant is (`PG.Action`, `M:Click` in `Modules/ProfGuide.lua`): a click crafts (the count the step asks, capped by your materials, with the profession window open; with it closed the click casts the profession spell to open it), opens the purchase dialog of the auction house when it is open (`AuctionList.Buy`), buys from the open vendor window the item the step asks (one stack per click; click again for more), learns the recipe from the open trainer window, uses the recipe item when it is in your bags, otherwise marks the way and, when the NPC is next to you, targets it (secure macro `/targetexact`, set out of combat). The tooltip says what the click will do.
- An addon cannot open an auction house or a vendor window (the client has no `InteractUnit`): the closest is targeting the NPC, then you interact yourself.
- Tests: `PG.Action` for each step kind and context, the `BUY ah` step and its icon and wording, `Travel.Pick` with a position, the recipe item on `LEARN` steps. `Data/ApiList.lua` lists `BuyMerchantItem`, `BuyTrainerService`, `GetMerchantItemMaxStack`, `GetNumTrainerServices`, `GetTrainerServiceInfo` (present in the client scan, behaviour not seen).
- Unverified in game: everything above (nothing was run in the client): the card layout with its bigger icon, the secure button over the card (drag, click, tooltip), each click action, the `NEAR` distance (2 % of the map) used to decide the NPC is next to you, the return values of `GetTrainerServiceInfo`, `BuyMerchantItem` with a quantity on Forever (which ignores purchases made too fast), and `UseContainerItem` for a recipe item. A validation list for all of 1.140-1.147 is in `docs/projet/validation-en-jeu.md`.

## 1.146.1 - Pattern row wording
- The pattern row read "Obtenir le patron : Patron : Gilet bleu en lin" (the item name already starts with "Patron :"): it is now "Obtenir Patron : Gilet bleu en lin". Seen in game on the 1.146.0 screenshot: the rows, the *Apprentissages* line and the net cost are displayed.

## 1.146.0 - Route window: learning rows and their price in the cost
- The route window now lists what you have to learn, as rows before the step that needs it (`Craft/Learning.lua`, `UI/RouteView.lua`): the next profession rank when a step goes past your skill cap ("Train the next rank: skill cap 150", with the skill and level it asks and its price), a recipe taught by a trainer (its fee), a recipe item to buy ("Get the pattern: ..." with the cheaper of the auction and vendor price) and a recipe taught by a quest (free, flagged). Each recipe appears once, at its first step; steps already done list nothing; a recipe known from the start lists nothing.
- The materials panel has a new line *Learning* with the total of all of them, and the net cost includes it. A pattern with no known price is counted in the "items without a known price" note. The panel grows by one line when the line is shown (the shopping tab, which has no learning, is unchanged).
- Tests: `tests/test_learning.lua` (ranks, trainer, pattern, quest, once per recipe, done steps, totals, unpriced).
- Unverified in game (nothing was seen on screen): the look and spacing of the new rows, the panel height with the extra line, and that fees and rank prices match what the trainers ask (rank prices come from `Data/Trainers.lua`, Classic values). Send a screenshot of the Tailoring route.
- Not done: the rows have no tooltip or map button, and intermediate recipes the route makes itself (bolts) are not listed unless they are steps.

## 1.145.0 - Routes closer to Crafter's Journal: skill-up model, vendor resale, rank step in the guide
- Found by running the route offline on your own Crafter's Journal scan (new `tests/sim_route.lua`, see below): my route needed 169 crafts for Bolt of Linen Cloth 1-50 where Crafter's Journal shows 120. The skill-up chance was the cause: the old model gave half the chance in the green band with a 5 % floor. It is now the usual linear line, 1 below the yellow start and (grey - skill) / (grey - yellow) after, which gives 120 for that bolt (`Calculator.lua`; "prudent" is still x1.18). Every route and estimate in the addon uses it, so crafts counts fall everywhere. Not measured on Forever.
- Resale in the route: *Subtract what a vendor pays for what is crafted* (on by default, it was off and counted auction value) subtracts only the sure part, the vendor sale price (`Prices.Craft.vendorSale`); the auction value stays shown as information.
- Materials the recipe makes itself (bolts for a vest) are crafted too and can give points: the search counts those points (a recipe needing 3 bolts levels faster), and a profit counts in full only up to 5 crafts per point, as Crafter's Journal does.
- Guide: new step *Train the next rank: skill cap N* (`RANK`), placed where a route step goes past your skill cap (75, 150, 225) and split where the skill asks for the rank (50 for the second), like Crafter's Journal's "Apprendre Compagnon". It is done when your profession cap reaches that value. There is no waypoint for it yet (no rank trainer positions in the data), and the route window does not list it.
- `tests/sim_route.lua`: developer tool, `SELLS=file luajit tests/sim_route.lua <CraftersJournal.lua SavedVariables> <skill line> [target] [trainer|items] [gross]` prints the automatic route of a profession computed offline from that scan (`SHOW=id,id` lists candidates, `NOGREEN=1`, `NOLADDER=1`). It reproduced the route you sent exactly (169 bolts) before the change.
- Still different from Crafter's Journal on Tailoring 1-150 (offline run): Crafter's Journal goes bolts 1-50, Blue Linen Vest 50-77, Red Linen Bag 77-92; this addon now goes bolts 1-30 then Linen Bag 30-65 (a recipe that earns money from the vendor: 2 s for a bag that costs about 1.6 s). Same recipe data, same thresholds: the difference is in how Crafter's Journal weighs cost, time and profit, which is not visible from here.
- Unverified in game: the linear model on Forever, the new route on your characters, the guide rank step (cap read from `GetProfessionInfo`'s max rank).

## 1.144.0 - Automatic route: recipes taught by quests, cooldowns from the client
- Quests: new `Data/RecipeQuests.lua` (`Tools/build_recipe_quests.py`, from CMaNGOS classic-db `quest_template` and the client's SpellEffect): 6 recipes of `Data/Recipes.lua` are taught by a quest (Restorative Potion, Mooncloth Bag, 9957, 9972, 9979, 9980). Those without a trainer or scroll were wrongly treated as trainer recipes: they now only appear in the "trainer + looted recipes" set, unpriced and flagged as a guess, and a recipe whose quest only the other faction can do is left out. The dialog says how many recipes come from quests. Recipes that also have a scroll keep the scroll path.
- Cooldowns: new `Data/RecipeCooldowns.lua` (`Tools/build_recipe_cooldowns.py`, from the client tables SpellCooldowns and SpellCategories): 13 recipes with a clock of an hour or more, with their shared group (the Transmute family, category 310). `AutoRoute.COOLDOWN` now reads it first, then the old static list and the cooldowns seen in game. It already includes recipe 1317279, a Forever recipe in the transmute group that the static list did not know. `AR.CooldownGroup(id)` exposes the groups.
- Checked and dropped: scroll quality (ItemSparse `OverallQualityID` is there but does not change what the route does), faction/class limits (the client data has none for recipes: Questie vendor sides already do that), and trainers that teach only after a quest (`npc_trainer.condition_id` is empty in the CMaNGOS dump: no such unlock exists in it).
- Downloaded with your agreement: the CMaNGOS dump (13 MB, `ClassicDB_1_12_1_z2815.sql.gz`) and two client tables through `data-hub/casc/export.mjs` (copied to `data-hub/snapshots/classic_beta/`, git-ignored). The dump is Classic 1.12 data: Forever may differ.
- Tests: quest side filtering, cooldown data and groups, integrity of both data files.
- Unverified in game: that the 4 quest-only recipes really are taught by those quests on Forever (the transmute clock of 1 h for 11479 and 11480 comes from the client table, not from the game), and the faction test with `UnitFactionGroup`. Open the Auto route of Alchemy ("trainer + looted recipes") and check Restorative Potion appears with the quest line; in the other set it must be gone.

## 1.143.0 - Automatic route: resale and intermediate materials in the search
- Resale: what the route crafts and sells on the auction house now loses value with the quantity (the mirror of buying a lot: price divided by the buy multiplier, never under 30 %). It applies to the resale shown in the dialog and, with *Subtract the resale value of what is crafted*, to the search itself. Products the route uses itself (bolts, bars...) are not counted as sold. The dialog says for how many items the resale price falls.
- Intermediates: the quantity prices now count the raw reagents of the materials the route makes itself (one level down: bolts made on the way ask for cloth, not for bolts), and the saving of a made material is priced with the quantity multipliers too (`Candidate.via`, `AR.LadderFactors(res, recs, candOf)` returns the buy and the sale multipliers).
- Deposit: not modelled. The game returns it when the auction sells, and the real formula on Forever is not verified here (another addon claims 5 % of the vendor price per 2 h, not checked). The route assumes what it lists sells.
- Tests: sale multipliers, used products left out, intermediate demand.
- Unverified in game: the same heuristic constants as 1.142.0 (they now also move resale), and the one-level expansion of made materials. Compare the "resale" figure of an Auto route with the option on and off.
- Still open in P1: scroll quality and unlock quests (data to generate), shared cooldown groups from data, tools made by an enchanter's own rod recipe, nested intermediates deeper than one level in the quantity prices.

## 1.142.0 - Automatic route: tools and quantity prices
- Tools: new `Data/RecipeTools.lua` (generated by `Tools/build_recipe_tools.py` from the client tables SpellTotems and ItemSparse, build 1.60.1.71091): 677 recipes need a tool (Blacksmith Hammer, Arclight Spanner, Gyromatic Micro-Adjustor, Philosopher's Stone, Runed Rods), 113 of them two. The auto route prices each tool once (0 when you carry one in bags or bank, else the cheapest of its items, a flagged 2 g guess when none has a price), plans with the tools already in the route as free, and the dialog shows "Tools to buy". `data-hub/casc/export.mjs` now exports SpellTotems and takes `TABLES=Name,Name` to export only some tables.
- Quantity prices (option *Raise prices with the quantity*, on by default): the search repeats up to three times, each time pricing every material for the total the route needs against the units listed at the last scan (`ShoppingList.GetSupply`, read from Auctionator's price history under `pcall`): price climbing linearly to +50 % over the listed units, then x2.25 beyond. Vendor items cheaper than the auction are left alone. Only direct reagents count, not what is made on the way. The dialog says for how many materials prices were raised.
- Tests: ladder maths, tool pricing and "one hammer for two recipes", data integrity of `RecipeTools.lua`.
- Unverified in game: the +50 % / x1.5 constants are heuristics, not measured; Auctionator's `Database:GetPriceHistory` row shape (`available`) is from its source; `C_Item.GetItemCount(item, true)` counting the bank; which items satisfy each tool category (from the client tables). Compare an Auto route with the option on and off, and with a tool in your bags and not.
- Still open in P1: resale with deposit and intermediates inside the search, scroll quality, unlock quests, shared cooldown groups, tools priced when an enchanter makes a rod itself.

## 1.141.0 - Automatic route: reputation gate, cooldowns seen in game
- Auto route, "trainer + looted recipes": a recipe item that needs more reputation than you have (standing known and too low) is no longer offered as buyable; the dialog says how many were left out. Unknown standing stays a guess, as before.
- Reputation is read with `C_Reputation.GetFactionDataByID` (`reaction`): `GetFactionInfoByID` does not exist in this client, so `Recipes.ReputationText` now takes the faction name from the same call.
- Cooldowns: any recipe seen with an hour or more on its clock (`Modules/CraftCooldowns`, any character) is remembered account-wide (`seenCooldowns`) and joins the static list in `AutoRoute.COOLDOWN`, so routes and guides no longer repeat it.
- Tests: reputation gate and seen cooldowns in `tests/test_autoroute.lua`.
- Unverified in game: `FactionData.reaction` is the 1-based standing (4 Neutral, 6 Honored) as documented, not yet read in game. Open the Auto route of a profession whose recipes need reputation (Argent Dawn, Cenarion Circle...) and check the "left out" line against your standings. `ClassTrainer.lua` still reads `GetFactionInfoByID` for the trainer discount and so probably always gets 0 (not changed here).
- Still open in P1: price ladder, resale/deposit and intermediates inside the search, required tools, scroll quality and unlock quests (data to generate first).

## 1.140.0 - Automatic route: green risk, zigzag folding, trips with Shortest Path Forever
- Auto route (`Craft/AutoRoute.lua`): the search now adds some bad luck to points crafted in the green band (the route shown keeps the expected cost), new option *Avoid green recipes* (Settings > Routes) makes it prefer orange or yellow recipes whenever there is one. A recipe used for 3 points or fewer between two stretches of another is folded into it when that costs under 50 copper or 2 % (`AR.Smooth`).
- Shortest Path Forever (optional, new `Craft/Travel.lua`, `## OptionalDeps`): the auto route dialog measures the trip to the trainers (a few per frame, as SPF asks), shows "Trips to trainers: ~N min" and can price them with *Value of your time (gold per hour)* (0 by default: shown, never priced). The profession guide picks the NPC that is quickest to reach instead of the closest in a straight line, and the map button starts SPF's route (then TomTom, then the game's waypoint).
- Tests: green risk, zigzag, trips, and a fake Shortest Path Forever in `tests/test_autoroute.lua`. `Data/ApiList.lua` regenerated; `ShortestPathForever` is listed as unverified.
- Unverified in game: the whole Shortest Path Forever bridge (API read from its source: `Estimate("player", nil, nil, map, x, y)`, `Navigate`, `Cancel`, version 2), the green-risk weight (0.5), and how the new routes compare with 1.139.0 ones. Compare the Auto route for one profession before and after and send a screenshot of the dialog.
- Not done yet (plan P1): price ladder / quantity-aware prices, shared cooldowns read from data, required tools, full acquisition cost (scroll quality, reputation, unlock quests). Notes: `docs/metiers/comparatif-crafters-journal.md`.

## 1.139.0 - Performance pass (measured with /tw prof)
- `/tw prof` now shows a total per module, the startup cost (`OnEnable`) of every module, and covers 14 more `OnUpdate` scripts (Toast, NavMap, AuctionScan, SpellBook, Navigation, TomTomSkin, Notices, Takeover, Theme animations) through `CW.Modules.Wrap`. Nameplate frame construction is timed on its own line.
- Visibility: the per-frame animation does only a 10 Hz check while nothing fades (about -75 % CPU); the hover test no longer builds a table per frame and caches each frame's children (rebuilt when the child count changes). Allocations -85 %.
- Buttons: the state ticker builds no temporary table per button and skips hidden buttons (allocations from 15 KB to 0 per tick).
- Auras: the 0.5 s ticker restyles only new buttons or changed debuff types (settings, enable and disable restyle everything once).
- Quest log cache: safety expiry 3 s -> 15 s (events still invalidate it).
- Measured in game over about 100 s: total addon cost about 24 -> 17 ms/s. Remaining known costs: Nameplates frame build (about 9 ms once per plate, frames are pooled by the game), the Bags extra button scan every 2 s.
- Unverified in game: the second-pass checks (Visibility hover cache, Auras skip, hidden Buttons skip) behave as before. Check that bars fade and come back, aura glows follow debuff types, and a bar shown again updates within 0.2 s.
- Notes: `docs/projet/performance.md`.

## 1.138.1 - /tw apiscan: resolves what the addon calls, lists insecure globals
- The scan also resolves every name the addon calls (`Data/ApiList.lua`: functions, frames, constants, other addons' globals) with `type()` in the client, and lists the insecure global functions (addon-defined, or Blizzard ones an addon replaced or tainted) apart. `Tools/gen_api_list.py --import-scan` then turns "unverified" names into present or absent.
- First scan (1.138.0, client 1.60.1.71309, frFR): 11009 function names (4945 `C_*` members in 272 namespaces, 6064 Blizzard globals), 16 widget types, 1913 enums; 83 of the 133 unverified names confirmed present.

## 1.138.0 - /tw apiscan: what this client really exposes
- New developer command `/tw apiscan` (`ApiScan.lua`): lists the `C_*` functions, Blizzard's global functions (`issecurevariable` tells them from addon globals), the methods of the main widget types (read from their metatables) and the `Enum` tables of this client, stamped with the build, in `TemperedWorksDB.apiscan`. `/reload` writes it to the SavedVariables file; `/tw apiscan clear` removes it (about half a megabyte).
- Offline: `Tools/import_apiscan.py <SavedVariables file>` (the file is run with an empty environment) writes `tests/fixtures/api_scan.json`; `Tools/gen_api_reference.py` then marks every documented function present or absent and writes `docs/blizzard-api/reference/scan-en-jeu.md` (documented but absent, present but undocumented, widget methods, enum differences).
- `Tools/gen_api_list.py` no longer reads `Tools/*.lua` (they run outside the game).
- Unverified in game: all of it. The scan is read-only and in one pass; if the game reports an error, send it. Things to check: `getmetatable(frame).__index` as a table of methods, `issecurevariable` existing, the size of the SavedVariables file.

## 1.137.2 - Back to the original textures
- The colour icons, the metal card frames and the diamond Heritage points are gone (1.137.1 art removed): banners keep their tinted silhouettes and gold frame, Heritage points are the original stars.
- Kept from 1.137.1: Hub crafting cards split in two (general XP left, Heritage points right with the stars in a tight staggered row), smaller profession icon moved away from the card edge.

## 1.137.1 - Colour profession icons, metal frames (test)
- Metal cards: smaller profession icon, moved away from the frame. Crafting primary professions are split in two: general XP on the left, Heritage points on the right (title with n/3, three diamonds in a staggered row, thresholds under each).
- Heritage points are grey compass diamonds (`Art/Icon/heritage.tga`, from `Tools/heritage_src.png`) tinted with the card colour when earned, dark grey otherwise.
- Hub cards are framed by an ornate grey metal 9-slice tinted with the profession colour (`Tools/import_card_metal.py`, `Tools/card_metal_src.png` -> `Art/card_metal.tga`). Delete the call to `Theme.ApplyMetalBanner` in `UI/HubView.lua` to go back.
- Profession banners show full-colour icons for all 12 professions, cut from an AI-generated sheet (`Tools/import_emblems.py`, `Tools/emblems_src.png`). Empty `Theme.Emblems` and delete `Art/Emblem` to go back to the silhouettes.
- Unverified in game: all of it.

## 1.137.0 - Heritage points in the Hub
- Crafting primary professions show three stars (skill 150, 225, 300) in the Hub card, lit as you pass each one; hover for the list. Gathering professions have none.
- Small cards: the skill sits under the name, no more overlap in narrow cards.
- Unverified in game: all of it. Not done: the AI mockup's artwork (round emblems, leaf decor).

## 1.136.2 - Raid opening time
- "Opens on" now shows the date and time in your time zone (the global release is 15:00 PST: midnight, 10/12, in France) instead of a bare date.
- The mark goes away by itself when the raid opens, even with the window open (redraw at the opening time).

## 1.136.1 - Banner gradients
- The dungeon picture fades into the window: dark on the left under the title, dark at the bottom under the portraits, a light veil over the rest.
- Unverified in game: gradient strength and colour.

## 1.136.0 - Dungeon pictures in the journal banner
- The banner of a dungeon in the Journal shows its picture (23 dungeons; the newest Forever ones have none yet, raids none), darkened under the text. `Tools/build_banners.py` fetches the pictures from Wowhead's Forever dungeon journal and writes 512x128 TGA files in `TemperedWorks_Journal/Banners/` (about 6 MB, loaded only when shown). Wings share one picture (Scarlet Monastery: Cathedral, Dire Maul: West, Upper Blackrock Spire, Stratholme: Live).
- Unverified in game: the banner look and text legibility, texture loading from the data addon folder.

## 1.135.1 - Home: full to-do list on hover
- Home: hovering a Spelunker panel (or a row of it) lists every dungeon still to do; the road nodes show their full challenge name (the third one wrongly read "Général") and a tooltip.
- Unverified in game: the tooltips, wrapped node labels.

## 1.135.0 - Journal home redesign
- Home: a hero with the percentage of Heritage points and a road of milestones (the three Spelunker challenges, then each raid that is out) lit in gold as you clear them; figures with progress bars; one panel per challenge with a block per dungeon (green once complete, "Complete!") and the dungeons still to do (click to open); achievements as compact badges with a progress bar and a tooltip.
- Unverified in game: all the layout (hero road spacing, panel heights, badge grid at 8 columns, frFR fit).

## 1.134.3 - Lists draw the cut row
- Every scrolling list now draws the row cut by its bottom edge (clipped) instead of dropping it, and scrolls to the exact end.
- Unverified in game: the cut row on every list, mouse clicks on a half-visible row.

## 1.134.2 - Scroll hints
- Every scrolling list (and the Journal home page) fades at the edge where content is out of sight: a fade and a chevron at the bottom while there is more below, a fade at the top once scrolled.
- Unverified in game: fade colour on both themes (fixed dark tone), look on every list.

## 1.134.1 - Guides as a timeline, Questie links
- Guides: the steps are a vertical timeline (line, marker, text) instead of cards; the line turns green behind finished steps.
- Click a step to show where to go on the map (Questie's icons; where the next quest starts, or where to hand it in once it is in your log), Shift-click for a waypoint. Objectives of quests in your log show under the step.
- Home: smaller hero and figures so the three Spelunker challenges fit the window without being cut at the bottom.
- Unverified in game: timeline look, map and waypoint from a step, Home fit.

## 1.134.0 - Journal home page, raids that are out, Onyxia guide
- The Journal tab opens on a **Home** page: Heritage points of dungeons and raids, the three Spelunker challenges with each dungeon ticked (click one to open it), dungeons cleared, dungeon quests done (Questie), dungeons at 100 %, raids cleared, and 16 own **achievements** (toast when one unlocks; kept once unlocked).
- Heritage state is read from the game's achievement list by name (`/tw journal legacy` shows what was found); without it, dungeons are counted from the clears TemperedWorks sees (last boss; raids: every boss).
- **Raids** now list only the raids that are out: Onyxia's Lair, Hyjal Summit (13 bosses) and Barrow Deeps (8), opening 2026-12-09. "Show content without data" shows the others. The two new raids are matched by name until their encounter ids are known.
- New **Guides** page with the Onyxia's Lair attunement (Alliance and Horde): intro, Drakefire Amulet and Seal of Ascension in your bags, and every quest step with its state (done, in your log, next).
- Unverified in game: all of it. The Heritage reader is a guess at the achievement API: send the `/tw journal legacy` output if the Spelunker ticks stay empty.

## 1.133.0 - Auctionator scan gauge
- New part **Scan progress bar** (Auction house module, on by default): a small magnifier gauge above the auction house window, whatever tab is open, following Auctionator's full and quick scans (eased progress, elapsed time, result then fade; red on failure).
- **Time left**: the duration of your last 10 scans of each kind is kept (account settings, `scanTimes`); the badge shows the elapsed time and "~N s left" (median of those, blended with the measured rate once a quarter in).
- **Options** (Auction house page, group Scan progress bar): background on/off, text on/off (gauge alone), size 60-200 %, corner of the window.
- Unverified in game: placement above the window (top of the screen), magnifier drift, look with both themes, frFR text fit, real Auctionator events.

## 1.132.0 - Design presets: export and import as text
- **Design presets** (Action buttons page): an **Export...** button on every row gives the look as one text to copy (built-ins too); **Import...** pastes one and saves it as one of your own (a taken name becomes "name (2)"). Only the keys Buttons and Cooldowns declare are kept, wrong types dropped; a full-setup preset string is refused with a pointer to Presets > Import.
- Unverified in game: the two buttons, the wider panel (520 px), frFR text fit. Closes #30 once checked.

## 1.131.1 - Sidebar names
- frFR: the two cooldown modules are now "Recharges" (action buttons) and "Délais métiers" (craft cooldowns), short enough not to be cut in the sidebar.

## 1.131.0 - Settings: four more modules merged, nicer sidebar names and order
- **Merged** (one sidebar entry each, a switch per part): **Tooltips** now holds the look (switch "Restyle the tooltips"), the price lines (was Price tooltips) and the farm hints (was Farm), on sub-pages Prices and Farm; **Class trainer** holds the spell book Trainer tab and reskin (was Spell book); **Navigation** holds the flight timer (was Flight timer, sub-page Flight timer). Migration 9 carries over each part's state and settings, learned flight times included, also for saved presets; shipped presets set the parts as before.
- `Modules.lua`: `mod:Part(key)` and `mod:Changed(key)` (see README); the Auction house module now uses them too.
- **Sidebar**: "Advisor and guides" lists the Advisor first (`order` in a module's definition); shorter French names that no longer get cut (Instructeur, Réputation, Incantation, Vivres, Messages, Barre d'info) and distinct ones for the two cooldown modules (Recharges boutons / Recharges métiers); Tracker is Suivi d'icônes.
- Edge cases of the merge: a spell book skin kept without the trainer starts with the trainer notifications off; a flight timer kept without Navigation now has Navigation on too (it only acts on TomTom points and /tw nav).
- Unverified in game: the merged pages, the part switches, the migration on a real account (tests use the fake API).

## 1.130.0 - Settings: clearer groups, Simple by default, one auction house module
- **New sidebar group "Advisor and guides"** (Advisor, Journal, Guide, Profession guide, Class trainer): they were scattered between Crafting and Quests. The group "Interface" is now **"Appearance"** (it no longer shares its name with the Interface section of General), and the Comfort sub-page "Interface" is **"Clutter"**.
- **New accounts open Settings in Simple mode.** An account that already ran a previous version keeps its mode (Core: only an account without a saved mode and with a `dbVersion` is set to Advanced).
- **Auction house: one module instead of three.** `AuctionList`, `AuctionSellList` and `AuctionSell` become `AuctionHouse` (`Modules/AuctionHouse.lua`) with a switch per part: Shopping list tab (on by default), To sell tab and Quick sale panel (off). The sale duration and minimum gain are shared. Migration 8 carries each part's old state and settings over, also for saved and imported presets; the shipped presets turn the parts on as before. A part is switched on or off at the next auction house visit (the tabs already built stay until /reload).
- Unverified in game: the Settings sidebar and the three auction house parts with the new switches (tests use the fake API).

## 1.129.0 - Journal tab: grouped lists, lighter tabs
- **Instance list**: grouped under a header per level band (10-19, 20-29... then the level cap), a thin quest progress bar under each name, and the instance you are standing in pinned on top under "You are here" (its name in gold).
- **Quests** are grouped under a header per status (In log, Available, Too high, Done). Each card has a status stripe, its level, the quest giver, the **XP** it gives (Guide module's number) and a chevron when its giver can be shown on the map. The Done group is folded: click its header to unfold it.
- **Lighter tabs**: Dungeons / Raids and Bosses / Loot / Quests use the small sub-tab style of the Equipment tab instead of two big tab bars.
- The quest progress row of the Quests tab is gone (the banner shows it), the item icons on boss cards have a softer edge, and a boss whose 3D model does not load (creature not cached) shows the skull instead of an empty ring.
- Unverified in game: all the layout, the quest XP (Questie QuestXP, see 1.126.1), the thin progress bars and the model-loaded check (`GetModelFileID`).

## 1.128.0 - Journal tab: banner, boss cards, upgrades
- **Instance banner**: the instance name and levels, bosses killed (raids), quests done (Questie), the number of upgrades among its loot (Gear module) and one round 3D portrait per boss (dimmed once killed, a click shows its loot).
- **Boss cards** show the level, the number of pieces and the **four best pieces** that drop (upgrades first, then rarest), as quality-edged icons with the item tooltip and a green mark on upgrades.
- **Loot rows** get a quality stripe on the left and, for an upgrade over what you wear, the gain (`+25% upgrade`).
- The Advisor tab bar sizes each tab to its label: six tabs no longer touch in French.
- Unverified in game: all of the layout (banner, portraits, drops, six-tab bar) and the Gear gain on dungeon items.

## 1.127.0 - Advisor: Journal tab
- The dungeon and raid journal is now the **Journal** tab of the Advisor window (the window of its own is gone). Same content: instances on the left (Dungeons / Raids, search), bosses, loot and quests on the right. The loot import buttons (Import / Export / Missing / Forget) and their setting are removed; the functions stay in the module.
- `/tw journal`, `/tj`, the key binding and the auto-open on entering an instance open the Advisor on that tab; the key binding closes the window when the tab is already in front.
- Unverified in game: the layout of the tab in the Advisor frame (two columns, six tab buttons).

## 1.126.1 - Recap: only what matters here
- One-page layout: the character card (portrait gauge, name, level, XP, zone) is a sidebar at the left, the details are at the right.
- The Leveling Recap no longer lists every quest of the zone nor the zones to come: it shows the quests **in progress** here with the XP each gives and its share of your level (%), their total, the **XP left to earn in the zone** (every quest not done, taken or not), and the **next zone to quest in** (two when their level bands start within 2 levels).
- `Guide.QuestXP(id, level)` (the game's number for a quest in your log, else Questie's QuestXP data scaled to your level), `Guide.ZoneXP(area, level)` and `Guide.ScaleXP`.
- Unverified in game: Questie's QuestXP module API (`GetQuestLogRewardXP(id, level)` or its `db[id] = { level, xp }` rows) and the XP scaling past the quest's level (20% per level beyond +5, 10% at the end).

## 1.126.0 - Leveling: the Now tab becomes Recap
- The Leveling tab's first sub-tab is now **Recap**: your portrait in a decorated round frame (`recap_ring` art) with an XP gauge around it covering 70% of the circle (70 segments, rested XP in blue), the level on a badge in the opening, your name, class and XP, and where you are: the zone, its quest counts and the quests of the zone (in log, available, next) with a link to the full list in the Quests sub-tab.
- Below, the zones and dungeons to go to (Advisor module) stay as they were.
- New art `recap_ring.tga` (forge, steel, mono), generated by `Tools/build_art.py`.

## 1.125.0 - Cleanup after the Advisor integration
- Removed the old Guide window (`UI/GuideView.lua`): `/tw guide` and the minimap entry open the Quests sub-tab of the Advisor's Leveling tab (the Guide module still feeds it); the tab refreshes on quest log changes as the window did.
- `UI/GearView.lua` (547 -> 392 lines): the slot cards and compare panel are gone (the Recap page replaces them), it only draws the Quests and Dungeons lists.
- The bag upgrades widget now selects the slot in the Recap page when clicked (it used to select it in the removed compare panel).
- Unused functions removed: `Area.HasBlob`, `Log.Pushable`, `RM:SelectStep`, `SL.GetUnitPrice`, `Theme.ColorObject`, `T:ShouldShow` (Tonic), `S.Waypointable`, `J.ImportedCount`, `A.CrateList`, two unused locals of Visibility; their tests went with them. Five unused French strings removed.

## 1.124.1 - Quests: zones outside your level
- Quests sub-tab: a tick "Show zones outside my level" lists every zone of your faction by level (with its counts and quests), to follow your progress in the rest of the world. Saved in the Guide module's settings (also an option there).

## 1.124.0 - Leveling: quests by zone
- New **Quests** sub-tab in the Advisor's Leveling tab: the zones of your level (the Guide module's list), each with its quest counts (available, next, upcoming, in your log, done). Click a zone to unfold it: quests grouped by status with level, who starts and ends them, prerequisites and conditions, a button to open the map, and the finished quests.
- Data comes from Questie, as in the old Guide window (which stays); without Questie the tab says so. `Guide.DoneQuests(area)` lists the finished quests of a zone on demand.

## 1.123.0 - Equipment: menu tree and a real Recap page
- The Equipment tab now has a menu tree on the left (Recap, Upgrade > Quests / Dungeons, Guide > Set 0.5) instead of stacked tab rows; the Set 0.5 sub-tabs stay on the page.
- New Recap page (`UI/RecapView.lua`): your character in 3D with every worn piece around it (a dot marks an upgrade in your bags, an outdated or an empty piece; hover for the item tooltip), and on the right the focus, upgrades in your bags, outdated or empty pieces, quest rewards that beat your gear and the Tier 0.5 progress. Click a piece to see what in your bags fits that slot.
- 1.121.1 (hoverable item names in the Set 0.5 rewards) and 1.122.0 (gear module inside the Equipment tab) ship in the same commit.

## 1.122.0 - Advisor: gear module inside the Equipment tab
- The separate Gear window is gone. The Advisor's **Equipment** tab is now a menu: Recap (your pieces against what you carry), Upgrade > Quests / Dungeons, Guide > Set 0.5 (the Tier 0.5 sub-tabs). `/tw gear`, the minimap menu and the bag widget open it.
- The Equipment tab works even with the Advisor module off; the gear views still need the Gear module (the tab offers to turn it on).
- `UI/GearView.lua` keeps its code but has no tab bar of its own and lives in `UI/EquipmentView.lua`.

## 1.121.1 - Equipment: hoverable items
- Rewards: each piece name in the class cards shows the game's item tooltip on hover (a hover zone over every name; a line that would wrap keeps plain text).

## 1.121.0 - Advisor: Equipment tab (Tier 0.5)
- New **Equipment** tab in the Advisor window, first section: the Tier 0.5 questline (Dungeon Set 2). Sub-tabs: Quest chain (29 steps in three parts, done / next lit from your quest log, with progress bar), Materials (16 items with the count in your bags), Rewards (the pieces of each class and spec, set bonuses), Tips (tips, unknowns, FAQ).
- Data in `Data/Equipment.lua` (quest ids, material and piece item ids), texts in `Data/EquipmentText.lua`; item names come from the game via the item id.
- Steps 17 and 29 accept two quest ids each (the source lists two numbers); the French quest names are not verified.

## 1.120.1 - Engineering guide route complete
- The Engineering guide route now reaches 300: Thorium Shells (spell 19800) was missing its recipe id.

## 1.120.0 - Fixed guide routes in the profession window
- Each crafting profession now has a **Guide route** (from `Data/ProfRoutes.lua`) in the route list of the profession window, always first. It is rebuilt from the data each session, cannot be deleted, edited or overwritten (the add, delete, reorder, split, stepper and start-skill controls are hidden and the route manager refuses those calls), and no other route can take its name. A profession with no current route offers a "Use the guide route" button.
- `Data/ProfRoutes.lua` steps carry the recipe (spell) id as 9th field. Steps without one, or that start inside the previous range, are folded into the previous step.
- Known gap: Engineering's last step (Thorium Shells, 285-300) has no recipe id in our data, so its guide route stops at 285. Enchanting rods and enchants are mapped from the guide's spell links.

## 1.119.1 - Guides: items from the game
- Professions and Leveling guides: items named in the texts, the route crafts, materials, shopping list and gathered materials are now the game's own item names (localized, in their quality colour) read from the item id, with a tooltip on route and material cards. Until the client has loaded an item, its English name shows. `Data/ProfRoutes.lua` now carries the item ids.
- Not covered: enchants and mining veins (no item id), and item names Haiku translated into French in the texts (only English names were matched).

## 1.119.0 - Advisor: professions guide
- Advisor window: new **Professions** tab (`UI/ProfsView.lua`): the twelve professions as chips, then **Overview** (your skill and rank, the ranks, the route in short, good to know), **Route** (bracket by bracket: the crafts with their materials or the zones to gather in, the step of your skill lit, the shopping list) and **Tips** (tips and an unfolding FAQ). Texts rewritten for the addon (`Data/ProfGuides.lua`, English and French).
- `Data/ProfRoutes.lua`: the craft routes of the eight crafting professions (steps, counts, materials, notes, shopping list, ranks) and the gathering tables, kept in structured form to join the profession window later. Recipe and material names are the game's English names: they still need mapping to recipe ids.
- Unverified in game: layout and card heights; French names of some zones, items and Legacy perks (Haiku kept some in English).

## 1.118.1 - Home: layout fixes
- Home tab: the Where to go card lists the zones of one level range only, and the crates Open button no longer overflows its card.

## 1.118.0 - Advisor: home tab
- Advisor window: the Suggestions tab becomes **Home** (`UI/HomeView.lua`): your character in 3D (drag to turn it) with name, class colour and XP bar (rested XP included); the zones and the dungeon the leveling guide sends you to at your level; your progress along the 1-60 road; the waylaid crates in your bags with the cheapest lot to fill each; the top suggestions with their buttons.
- Unverified in game: the 3D model framing, card heights, `C_Item.GetItemCount` for crates.

## 1.117.1 - Advisor: fewer tabs
- Advisor window: the Crafts and Selling tabs are gone (crafting lives in the profession window, the sell suggestions stay in Suggestions). Tabs now: Suggestions, Leveling, Crates.

## 1.117.0 - Advisor: leveling guide
- Advisor window, **Leveling** tab rebuilt (`UI/LevelingView.lua`) with five sub-tabs: **Now** (the live zones and dungeons with a map button, as before), **Zones** (the route 1-30 for your faction, 30-60 for both, the new zones; the row of your level is lit), **Dungeons** (all 26 from 13 to 60: best levels, quest XP for your faction with a bar, a one-line verdict, your level lit), **Experience** (1-60 bar with your level, XP sources, stacking bonuses, Legacy perks) and **Tips** (tips, time to 60, a FAQ that unfolds). Alliance / Horde switch in Zones and Dungeons, set to your faction.
- Facts in `Data/Leveling.lua`, texts (rewritten for the addon, English and French) in `Data/LevelingGuide.lua`.
- Unverified in game: the layout (card heights with long French texts), the French zone and dungeon names, and the XP marker (interpolated between the known marks at levels 30, 40, 48).

## 1.116.1 - Crates: learned recipes
- Rewards tab: the recipes you already know get a check mark and dimmed numbers, and each profession banner counts them ("81 recipes, 12 learned"). Read from the game's own "Already known" line of the recipe's tooltip, so no spell id is needed; the list is read again each time the Advisor window opens.
- Unverified in game: `C_TooltipInfo.GetItemByID` on this client and the "Already known" line (`ITEM_SPELL_KNOWN`) for these recipes; without them nothing is marked and the banner keeps its old text.

## 1.116.0 - Advisor: waylaid crates
- Advisor window: new **Crates** tab (`UI/CratesView.lua`) with three sub-tabs. **Overview**: one banner per category (plants, ore, textiles, curiosities, cloth and hides, bars, engineering parts; the cheapest cost per favor on the banner), one card per crate rank with every lot, its icon, its price (hover for the item tooltip), the cheapest lot highlighted and the cost per favor. **Table**: every lot of every crate on a thin line (category, rank, level, favor, item, quantity, unit price, lot price, cost per favor), click a header to sort. **Rewards**: the five reputation ranks with their cumulative reputation, what favor buys (certifications, receipt, quill, toy quest, pet, tabard, mount: price, rank, tooltip on hover) and one banner per profession with its recipe count, the vendor of your faction and the favor price per rank (`Data/SupplyCratesRewards.lua`). Click a banner to unfold its recipes (316 in all, read from the vendors' lists on Wowhead Forever, same for both factions: name, skill needed, rank, favor price, item tooltip on hover; `Data/SupplyCratesRecipes.lua`). **Guide**: eight cards (what the crates are, filling, turning in and what they pay, favor versus reputation, what favor buys, getting favor cheaply, the Performance Bonus talent, the two camps) in `Data/SupplyCratesGuide.lua`; the wording is our own, in English and French.
- Cost per favor = cheapest lot (+ empty crate price, optional) minus the money the crate pays back (50 copper per favor), over the favor it gives (5/10/15 raw, 10/20/30 processed; apprentice/journeyman/expert). Artisan crates show their lots but no cost per favor: their reward is not confirmed yet.
- Advisor settings: Performance Bonus rank (0/5/10/15 %, raises the favor only) and whether to count the empty crate's price.
- Data: `Data/SupplyCrates.lua` (hand-written from Wowhead Forever: 30 crate ids, every lot with item ids).
- Unverified in game: the whole Crates layout (cards, banners, table columns in frFR), the favor/refund figures (from guides, not read from the game) and item names showing in the lot line.

## 1.115.0 - Buff reminder: faded icon edge
- Buff reminder: the same icon edge picker as the action buttons (six faded shapes); the missing-buff icons lose their frame and castable ones keep the halo and star and gain a glow in their shape and colour (only the square ring goes).
- Unverified in game: the shaped icons and glow on the secure buff buttons.

## 1.114.0 - Cooldown text format
- Cooldowns: choose how the time left is written (the game's text, short `2m`, clock `1:30`, seconds `90`) and show tenths of a second under a chosen time. Other formats are drawn by us over the game's cooldown (same font, size, colours and place); the game's own number is hidden for them.
- In combat the game may hide the times from addons: the game's own number then comes back until the times are readable again.
- Unverified in game: our number over the cooldown, and that fallback.

## 1.113.0 - Auras
- New module "Auras" (off by default): the game's buff and debuff icons get the faded edge of the action buttons (shared shape picker), a glow in that shape by debuff type, and a restyled timer.
- Buttons are found as the anonymous children of BuffFrame and DebuffFrame AuraContainer (as on this client). Unverified in game: the Icon/Border/Duration fields on them and reading the debuff type.

## 1.112.0 - Info messages: custom sounds
- Four more game sounds (listed only when the client has them) and a "Custom" sound per message type: type a SoundKit id (`1234`), a file id (`file:567890`) or a path to your own sound file (`Interface\\AddOns\\MySounds\\ding.ogg`), listen to it with the play button in the picker, then "Use". The picker keeps its custom box only for options that declare `customKey`.
- Unverified in game: the new `SOUNDKIT` names, `PlaySoundFile` with a path or file id on this client, and the picker layout with the custom box.

## 1.111.0 - Info messages: animation per type
- New appearance animations: slide from the right or the left, drop from above, rise from below, pop (a small overshoot), fade, none. The global choice stays in Appearance; each message type can override it in its own "Animation" group.
- Unverified in game: how "pop" looks (the row is scaled from its widget corner) and the drop/rise distances.

## 1.110.0 - Info messages: font per type
- Each message type (quest, skill, learned, flight, other, error) can override the global font, text size and outline in its own settings group ("same as global" / 0 by default). Rows are as tall as the biggest text in use.
- Unverified in game: row layout when sizes differ between types.

## 1.109.1 - Info messages: ignored errors list
- No pulse flash behind a red error row.
- "Ignored errors" opens a modal (new settings control `type = "blacklist"`): ten common errors to tick (range, cooldown, not enough mana/rage/energy, facing, line of sight, no target, moving ticked by default; busy, dead target, inventory full not) matched on the game's own strings so they work in every language, plus a box for custom words. Option "Ignored errors are": shown by the game (default) or removed completely (its red line is cleared too).
- Option "Mute the character's error voice" (only with errors removed completely): turns the game's `Sound_EnableErrorSpeech` setting off while the module is on and restores the previous value afterwards.
- Unverified in game: the `Sound_EnableErrorSpeech` setting name on this client, the modal layout and whether each `ERR_`/`SPELL_FAILED_` string exists on this client (a missing one is skipped).

## 1.109.0 - Info messages: red errors
- Info messages can show the game's red error lines (`UI_ERROR_MESSAGE`), off by default: a red row with a cross, a repeat counter ("Out of range. x3") instead of stacking, an "Ignored errors" word list (those keep the game's own line), a colour and a sound. "Hide the game's text" now removes the red line too for errors shown here.
- Unverified in game: the `UI_ERROR_MESSAGE` argument order, the red colour test on the error frame, and the Comfort module's error silencing (it unregisters the frame's event, ours is separate).

## 1.108.1 - Info messages: sound picker
- New settings control `type = "sound"`: a button showing the chosen sound opens a modal list; each line has a play arrow to hear the sound first and a click on the line chooses it (`play = function(key)` in the option). Used by the Info messages sounds.
- Unverified in game: the modal layout and the play buttons.

## 1.108.0 - Info messages: sounds per type
- Info messages: a game sound per message type (none by default) and one for a completed objective (quest-complete sound by default), played with the green transition; sounds closer than 0.3 s apart are dropped.
- Unverified in game: the `SOUNDKIT` names on this client (`UI_LEVEL_UP`, `IG_QUEST_LIST_COMPLETE`, `MAP_PING`, `IG_MAINMENU_OPTION_CHECKBOX_ON`); a missing one plays nothing.

## 1.107.0 - Info messages: colours per type
- Info messages: "Custom colours" switch, then a colour per message type (quest, skill, learned, flight, other) and the colour a finished objective turns to; the bar, icon, sparks and pulse follow. Off by default: the theme's colours.
- Unverified in game: the colour pickers in the settings window and the result on rows.

## 1.106.1 - Info messages: look and bar animation
- Info messages: background opacity (0 removes it), width, font, text size and outline settings; rows grow with the text size.
- Quest bars ease to their new value, small sparks follow the end of the bar while it moves, and when the objective is done the bar, text and icon turn from gold to green with a burst of sparks (option "Sparkles on progress bars").
- Unverified in game: the sparks and halo textures, the row layout at other text sizes, the green transition feel.

## 1.106.0 - Info messages: yellow text in rows
- New module `Modules/Notices.lua` (off by default): the game's yellow info lines (quest objective counts with a progress bar, quests accepted/completed, skill-ups, spells and recipes learned, flight paths, anything else) appear as rows with icon and title in a movable widget (`/tw hud`). A repeated line updates its row in place and pulses. Slide / fade / none animation, display time, maximum lines, new lines on top or bottom, icons and bars on/off, one switch per message type, and an option to remove the game's own yellow line (yellow only, red errors stay). Zone discoveries are left to ZoneBanner.
- Unverified in game: the row rendering, the animation feel, `UI_INFO_MESSAGE` arguments, the yellow colour test and `UIErrorsFrame:Clear()` on this client.

## 1.105.0 - In-game changelog
- `/tw changelog` opens a window with the latest releases, one card per release (version, title, date and time, changes), localized (enUS, frFR); every release since 1.0.0 is listed, the oldest with their title only. A toast offers it once after an update. New entries go in `UI/ChangelogData.lua` with their frFR lines.
- Unverified in game: the window layout and scrolling.

## 1.104.0 - Action bars: faded sweep
- Buttons: the recharge sweep takes the shape of the faded icon edge (the mask is used as the Cooldown's swipe texture; option "Sweep follows the edge", on by default). A plain square texture restores the game's look.
- Unverified in game: the swipe texture call and how it lines up with the icon.

## 1.103.1 - Action bars: faded icon edges, states, cooldown look, design presets
- Buttons: "Icon edge" replaces the frame with a mask that fades the spell texture itself (soft vignette, soft square, ink edge, side fade, soft octagon, wide fade); a modal shows large previews, and each bar (1-8, stance, pet) can override the global choice. Masks are generated by `Tools/build_art.py` (`Art/<theme>/feather_*.tga`).
- Buttons: while the cursor holds a spell, item or macro, a faint slot of the same shape shows on every button so empty slots can be seen.
- Buttons: coloured glow for the proc, equipped and active states (the game's square state frames are dimmed on faded buttons); colours, size and strength are settings.
- Cooldowns: font, text colour per tier (urgent / medium / long, with thresholds), anchor and offsets, sweep on/off and darkness, bright edge. The countdown text is still the game's own.
- Design presets (`Modules/BarStyles.lua`): five built-in looks and the player's own (saved account-wide) for Buttons + Cooldowns; the modal marks the one in use, confirms an application and previews a style on hover.
- Unverified in game beyond what the author tested: mask rendering on the game's buttons, state fields (`Border`, `overlay`/`SpellActivationAlert`, `GetChecked`).

## 1.98.3 - Bags: right-click
- Item slots register left and right clicks themselves (right-click: use, equip, sell at a vendor).
- `/tw bags debug` also prints each click and mouse release on a slot.

## 1.98.2 - Bags: extra button filter
- Only items of a quest in the log (its special items) get a button, whatever their item class; a leftover quest item with a use effect no longer shows everywhere.
- Finished quests hide their item; items are listed once; ordered area first, zone next, quest starters last.
- Quest starters only while usable and their quest is not already done. New options: starters on/off, tracked quests only, hide what the tracker already shows.
- Unverified in game.

## 1.98.1 - Bags: first toggle after a reload
- The window's first Hide (when it is built, at the first open) closed the game's bags while ours opened: the second press of the bag key then did nothing. That Hide no longer syncs the game's bags.
- Unverified in game.

## 1.98.0 - Bags: audit against Bagnon
- Item slots use the game's `ContainerFrameItemButtonTemplate` (as Bagnon): left-click with a spell waiting for a target (Disenchant, Arcane Intellect...) now hands the item to the spell.
- Events: target, zone and quest events no longer rebuild the window; cooldowns, quests and new items repaint, a lock repaints one slot, bag changes repaint in place unless the bag sizes changed (or the category layout is on).
- Combat: slots are created before combat; the window moves and opens freely in combat unless `IsProtected()` says otherwise (old alpha path kept for that case).
- Tooltip: the game's own item tooltip (Shift compare, sell cursor); new-item glow (cleared on hover) and junk icon from the template; `hasItem`/`readable` filled for the template.
- Cached items (other characters, closed bank) get an overlay button for the tooltip and link clicks, as Bagnon's dummy.
- Bank: live at the banker (items can be moved); bags of every character cached too, used by `/tw bank <text>` and the holders' counts.
- The game's bag frames are hidden by reparenting (also in combat) instead of alpha/scale.
- Sort (own algorithm): merges partial stacks first, stops in combat or when dead. Search also matches item type and subtype.
- Fix: `/tw bags extra` skipped items after the first empty slot.
- Unverified in game: all of it.

## 1.97.1 - Chat: Up/Down recall in Lua
- The client does not recall sent lines on plain Up/Down: the edit box now browses its own list (sent lines, saved ones reloaded). Secure commands never enter it; Alt+Up/Down stays the game's recall.
- Unverified in game.

## 1.97.0 - Navigation: route on the world map and the minimap
- The route is drawn over the world map (overlay on `WorldMapFrame`, redrawn every frame so it follows zoom and pan) and, for the current walking step, on the minimap (option *Route on the minimap*).
- Chat: the edit box re-applies "Up/Down browse history without Alt" each time it opens.
- Walking steps are straight lines (no pathfinding).
- Unverified in game: the minimap route, the chat history fix, the lag after the per-frame redraw.

## 1.95.4 - Purchase dialog: protected call fix
- `StartCommoditiesPurchase` is a protected function (ADDON_ACTION_BLOCKED when called from the search event). The dialog now shows the quote with *Buy* (a click starts the purchase), then the final price with *Confirm*: two clicks, both in the same dialog, as the game requires.
- Unverified in game: the full flow.

## 1.95.3 - Purchase dialog stuck on Searching
- If the search results event does not arrive, the dialog reads the loaded listings after 2 s; the final-price step now has its own text ("Getting the price") and gives up with a message after 4 s instead of waiting forever.
- Unverified in game: which step was stuck (event never fired, or the final price never came). The dialog text now tells.

## 1.96.2 - Journal: quest start on the map and in TomTom
- Quests tab: clicking a quest opens the map on the zone of where it starts (dungeon entrance when it starts inside), with Questie's icon. Quests that start from an object or from a dropped item now show their name, and the click marks the object, or the (up to 5) creatures and objects the item drops from.
- Shift-click sends that place to TomTom (the built-in waypoint without it).
- Unverified in game: the whole flow.

## 1.96.1 - Unit frame plate: no ghost behind the portrait
- Unit frames: the plate behind the bars used to run under the middle of the portrait, so it showed through the picture when the Visibility module faded the frame. The plate now has a round hole (inverse mask `unit_mask_inv`, wrap mode CLAMP) behind the portrait, hidden under the ring's rim; with no portrait the plate stays whole. The flat fallback is unchanged.
- Unverified in game: that the mask leaves the rest of the plate visible, and the look of the join at full and at reduced opacity, portrait on the left and on the right.

## 1.96.0 - Painted dragon on unit frames
- Unit frames: the *Dragon for rare and elite* option now draws a painted dragon coiled around the portrait ring instead of the game's own art, gold for elites and bosses, silver for rares. Its inner edge is straightened (partial polar remap in `Tools/build_art.py`) so it hugs the ring. The art is one grayscale texture (`unit_dragon`, source in `Tools/src/unit_dragon.webp`) tinted at runtime by the `dragonElite` / `dragonRare` palette colours.
- The dragon sits under the name and health texts, so it never hides them; it is hidden when the portrait is off, and mirrored with the portrait.
- Option renamed (was *Game's dragon for rare and elite*, key unchanged so saved settings carry over).
- Unverified in game: the look of the gold and silver tints, left and right portraits, and how far the dragon overflows the frame.

## 1.95.2 - Price scan: profitable items only
- The price scan only covers items the Auctionator estimate says are worth auctioning (auction nets more than the vendor). Items that a vendor pays more for, or with no estimate, are not scanned; Sell still looks up their real price before you confirm.
- Unverified in game: the speed gain, and that no good item is skipped for lack of an Auctionator estimate.

## 1.95.1 - Faster price scan
- Scan: an item with no answer is dropped after 2 s (was 5 s), and a throttled search resumes as soon as the game says it is ready instead of polling every 0.5 s.
- Unverified in game: the real speed. If it is still slow the cost is one round trip per item; the next step would be scanning only items worth auctioning.

## 1.95.0 - Sell list: price scan
- *To sell*: the first time the tab opens after the auction house opens, it scans the real lowest price of every item (one search at a time, throttle-aware, 5 s timeout each) behind the goblin veil, instead of relying on Auctionator's history. A *Scan* button rescans on demand.
- Unverified in game: the pacing of the scan on a big inventory, the button position next to the summary, whether the veil blocks every click.

## 1.94.1 - Auction tabs stand out
- The *To sell* and *Shopping list* tabs get a gold label, a soft gold glow and a gold edge line so they are easy to spot among the game's tabs.
- Unverified in game: the look, and whether LibAHTab (Auctionator) hands back the tab frame (otherwise the accent is skipped).

## 1.94.0 - Shopping list: purchase dialog
- *Shopping list*: one *Buy* button per row opens a dialog (shared with *To sell*): it searches the cheapest listings, asks the game for the final price by itself, and *Confirm* waits for it. If a vendor is cheaper the dialog says so, with *Find the NPC* (waypoint) and *Buy anyway*. Closing it cancels a started purchase. Replaces Search -> Buy -> Confirm.
- Free-search results are now alphabetical too.
- Unverified in game: the whole purchase flow through the dialog (auto-start of the purchase after the quote, cancel on close), dialog layout.

## 1.93.0 - Sell list: alphabetical, sale dialog
- *To sell*: rows are alphabetical inside each category (they no longer jump while prices or item info arrive). The shopping list was already alphabetical; free-search results are still in the auction house's price order.
- *To sell*: one *Sell* button per row opens a dialog straight away: it looks up the real lowest listing, then shows quantity, total and deposit; *Confirm* stays disabled until the price is known, *Cancel* closes it. Replaces the Check -> Sell -> Confirm triple click.
- Unverified in game: the dialog layout and its veil over the panel.

## 1.92.4 - Sell list: Check fix
- Clicking Check no longer rescans the bags (no goblin loader, no reset): rows are only repriced from the last scan.
- A search with no listing now says so (toast) instead of silently going back to Check. Gear searches use the piece's own item key (item level).
- Unverified in game: `C_AuctionHouse.GetItemKeyFromItem`, the item search events for gear.

## 1.92.3 - Sell list loader
- The *To sell* tab reads your bags one container per frame behind the animated goblin (same loader as the bag sort), instead of freezing the game while it scans.
- Unverified in game: smoothness of the animation, goblin placement over the list.

## 1.92.2 - Sell list lag
- Item-info and bag events no longer rebuild the *To sell* list each time: bursts collapse into one rebuild every 0.4 s (with gear listed, item info arrived dozens of times on opening).
- Unverified in game: that this removes the lag; if it persists, the scan cost itself (one commodity-status call per bag slot) is next.

## 1.92.1 - Sell list: every item, bag categories
- The *To sell* tab now lists everything sellable in your bags: gear (one row per piece, posted by buyout), gems, and the reagent bag, not only commodities. Items sort into the same categories, in the same order, as the bag window.
- Unverified in game: `GetItemCommodityStatus` results for gear, `PostItem` / `CalculateItemDeposit` / `GetItemSearchResultInfo` on this client; the price of a gear piece is the cheapest listing of that item id (ignores item level).

## 1.89.0 - Auction house sell list
- New module **Auction house sell list** (off by default, in the Leveling preset): a *To sell* tab in the auction house listing the commodities in your bags on thin rows grouped by category (trade goods first). Each row compares what the auction nets after the cut with what a vendor pays (Auctionator's estimate, marked ~); *Check* looks up the real lowest listing, *Sell* shows the exact quantity, total and deposit, *Confirm* posts the whole stack at that price (matched, never undercut). Rows better at a vendor have no sell button. Options: duration, minimum gain over the vendor.
- The shopping list tab and this one chain their tabs (shared `CW.AuctionList.CreateTab`).
- Unverified in game: the tab chain when both tabs are on without LibAHTab, `C_AuctionHouse.GetItemCommodityStatus` on bag items, the row layout width, the commodity detection fallback by item class.

## 1.88.0 - Auction house free search
- The *Shopping list* tab has a search box and a quantity: Enter searches the auction house by name and lists the items with their cheapest price; each row then uses the same explicit Search / Buy / Confirm steps as the shopping list (commodities; other items point to the Buy tab). The *Shopping list* button returns to the list.
- Unverified in game: `C_AuctionHouse.SendBrowseQuery` with this table, `GetBrowseResults` and the browse events on this client, the layout of the two boxes.

## 1.87.0 - Price tooltips, sale panel vs usual price
- New module **Price tooltips** (off by default, in the Leveling preset): item tooltips show the auction price (Auctionator's estimate), the vendor price and the better way to sell after the auction house's cut. Auctionator has no public price-history API, so only the current estimate is shown.
- Quick sale panel: tells when the lowest listing is 10% or more under / over the usual price (Auctionator's estimate).
- Unverified in game: the tooltip lines next to other tooltip addons, `C_Item.GetItemInfo` sell price on this client.

## 1.86.0 - Auction house quick sale
- New module **Auction house quick sale** (off by default, in the Leveling preset): when a commodity is selected in the game's Sell tab, a panel beside the auction house shows the sale at the CURRENT lowest listing (matched, never undercut; Auctionator's estimate when nobody sells it): quantity, unit price, total, what you keep after the cut, deposit, duration; one **Confirm sale** click posts it. A warning when the price is under what a vendor pays. Commodities only. Option: duration (12 / 24 / 48 h).
- Unverified in game: `AuctionHouseFrame.CommoditiesSellFrame:GetItem()` and its `QuantityInput`, `C_AuctionHouse.PostCommodity` and `CalculateCommodityDeposit` on this client, the panel's position and look. The game's own Post button is untouched.

## 1.85.3 - Cast bars: the game's bar on interrupts
- The game's own cast bar came back when a cast was interrupted: that display fades with an animation that ignores alpha. The game's bars are now also hidden (`OnShow` hook) while ours replaces them; the game shows them again for the next cast and we hide them again.
- Unverified in game: that this closes the gap (if the bar still appears, send `/dump PlayerCastingBar:GetName()` and what it looks like).

## 1.85.2 - Cast bars: movable
- The cast bars could not be moved: they were hidden when nothing is being cast, and their drag overlay is part of them. While the game's Edit Mode (or `/tw hud`) is open, each enabled bar now shows a sample so it can be dragged.

## 1.85.1 - Cast bars: colour and the game's bar
- The cast bar was grey for every spell: this client returns the spell id where retail has the "cannot be interrupted" flag, and a number is always true. Only a real boolean greys the bar now (same fix for nameplate cast bars).
- The game's own player cast bar stayed visible: its other names (`PlayerCastingBarFrame`, `CastingBarFrame`) are covered and its alpha is put back to 0 whenever the game changes it.

## 1.85.0 - Cast bars
- New module **Cast bars** (off by default): cast and channel bars for you, your target and your focus, drawn by us as movable widgets (Edit Mode); the game's own bars are made transparent. Non-interruptible casts turn grey, an interrupted or failed cast flashes red. Options: which bars, hide the game's, icon, spell name, size.
- Fix (Advisor): a quest turned in or abandoned is now forgotten (the event handler read the wrong argument, so remembered quest givers piled up and the "ready" toast could repeat).
- Unverified in game: `UnitCastingDuration` / `UnitChannelDuration` driving a StatusBar with `SetTimerDuration`, the game's bars staying transparent (`PlayerCastingBar`, `TargetFrameSpellBar`, `FocusFrameSpellBar`), the default positions.

## 1.84.1 - Cooldowns: secret values
- Cooldowns no longer errors in combat: the game now hands addons cooldown times as secret values that cannot be compared (`attempt to compare local 'dur' (a secret number value...)`). Such a cooldown keeps its last colour; the number itself is still drawn by the game.

## 1.84.0 - Action buttons look
- New module **Action buttons** (off by default): short key names on the game's buttons (S1, C-F, M4, WU...), optional hidden key and macro texts, key text size, a thin themed border around each icon. The buttons are only restyled, never moved or replaced. (Cooldown numbers are the Cooldowns module.)
- Unverified in game: `btn.HotKey` / `btn.Name` / `btn.icon` on the game's buttons, the `UpdateHotkeys` hook, the substitutions from the client's key words (a word that does not match just stays long), the border in both themes.

## 1.83.0 - Cooldown numbers on action buttons
- New module **Cooldowns** (off by default): countdown numbers on the game's action, stance and pet buttons (what OmniCC did), red under a threshold (5 s), hidden under a minimum length (2 s: the global cooldown). The game's buttons are only configured, never moved or replaced. Options: size, red threshold, minimum, outline.
- Unverified in game: `Cooldown:GetCountdownFontString()` / `GetCooldownTimes()` on the game's buttons, the colouring in combat (times may be unreadable there; the number then keeps its last colour), the numbers disappearing only after a /reload when the module is switched off.

## 1.82.0 - Duplicate addon detector
- `/tw selftest` has a *Duplicates* section: other addons that do the job of an enabled TemperedWorks module (Bagnon, Bartender4, ElvUI, Plater, Details, Chatter... about 30 known names). At login a toast names them once (again only when the list changes); clicking opens the report.
- Unverified in game: addon folder names of the known list (a wrong name just never matches), the toast.

## 1.81.0 - Farm pins on the world map
- Farm module: the game's world map shows approximate farm areas for the guide's zones: creatures near your level (on by default), elites and rares, herb / ore nodes (off by default). Round areas at the centre of the spawns, not exact spots; tooltips give the name and levels. `Data/Farm.lua` gains `N` (nodes per area).
- Unverified in game: the pins' placement on the canvas (`WorldMapFrame:GetCanvas()`), the refresh when the map changes zone, the round mask. The skinned map of the Interface epic will reuse this.

## 1.80.0 - Farm tooltips
- New module **Farm** (off by default, in the Leveling preset): item tooltips of crafting materials list the creatures near your level that drop them (densest spawns first, with levels and zone) and the nodes they come from. Data from QuestieDB (`Data/Farm.lua`, made by the Data Hub): it has no drop rates, so nothing is ever shown as a chance. Names are English (Questie's).
- Unverified in game: the item tooltip post-call, the zone names, the tooltip layout in frFR.

## 1.79.0 - Advisor: a better zone for your level
- "Where to level" now compares the zone you are in with the guide: it says when you outgrew it, when it is still too hard, and, using the XP/h measured by XP pacing, when another zone of your band gave you at least 1.5x more this session. In a good zone with no better data it stays quiet.
- Unverified in game: the match between XP pacing's zone names and the guide's (by name; a mismatch just disables the rate comparison).

## 1.78.0 - Advisor: where to turn quests in
- Advisor errand "quests ready to turn in" now says where: the NPC that gave each quest (and the zone) is remembered when you accept it. One toast per quest when it becomes complete (quests already done at login do not toast).
- Unverified in game: `UnitName("npc")` on `QUEST_DETAIL`, the `QUEST_ACCEPTED` argument order. Quests accepted before this version show the generic text.

## 1.76.0 - Nameplate aura style
- Nameplates, new **Aura style** options: icon frame (by kind / theme / custom colour / none), font, outline, stack-count and timer sizes, show timers, show sweep. New placement options: debuffs per row, gap between icons, horizontal and vertical offset; icon size up to 40.
- Applied to the game's aura buttons (`CW.StyleAuraParts`, shared with our drawn icons) and to the editor's simulated plate.
- Settings: a page can pin its preview above the scrolling area (`pinned = true` on a sub-page); the nameplate editor does, and its sample options (unit, class, threat...) moved into a modal opened by a cog on the preview.
- Unverified in game: `Cooldown:GetCountdownFontString()` on the game's aura buttons, the offsets with the flow layout.

## 1.75.1 - Nameplate auras
- Nameplates: the debuff, crowd-control and dispellable rows now show (game `AuraContainer` enabled with `SetEnabled`/`SetAuraGroupEnabled`, buttons sized by us, as Platynator does), in the Tracker icon style (1 px frame, inset icon, themed stack count). The game's raw aura frame is only a fallback.
- `/tw plates` reports the state of our aura containers.

## 1.75.0 - Class trainer
- New module **Class trainer** (`/tw trainer [CLASS]`, minimap menu): all spells and ranks of a class with level, price and state, the trainers of your faction nearest first (map button), totals of what is left to learn and what is available now. Class dropdown for planning an alt; filter *To learn* (default) / *Available now* / *All*.
- `Data/ClassTrainers.lua` generated by `Tools/build_class_trainers.py` (CMaNGOS classic-db + wago.tools Classic Era): 1280 class spells, 244 trainers. Classic values; every trainer window you open replaces them with the client's own and records spells the base lacks plus the trainer's position.
- Optional level-up toast (off by default). The module is on in the Leveling and Complete presets.
- **Reputation discount**: prices include your best Friendly..Exalted discount (5-20%) among your faction's trainers; each trainer shows its own. Visits are stored undiscounted.
- **Lower ranks on the action bars**: a button on the window (and an optional toast when you learn a rank) replaces buttons holding a lower rank with the highest one you know. Out of combat only, spells only (macros already use the top rank).
- New module **Spell book**: a **Trainer tab** in the tab row of the game's spell book (PlayerSpellsFrame; this client's book is the retail-style one) that covers the pages with the trainer list, and an optional reskin of the frame border (off by default; the parchment pages are untouched). `/tw spellbook` lists the book's named parts.
- Unverified in game: the spell book part entirely (frame names, which art is hidden, button and pane position, the narrow layout), the action bar replacement (GetActionInfo / PlaceAction with spell ids on Forever), the reputation lookup (GetFactionInfoByID), the window layout and French text fit, the trainer window scan (`GetTrainerServiceInfo` return values, level and spell link on Forever), the nearest-trainer order, the window opening from `/tw trainer`. A separate window like Gear and Advisor, not a side tab of the profession window.

## 1.73.0 - Food and drink: two fixed slots
- The single "smart" button is gone: **food on the left, drink on the right**, each with its own icon, count, stock line (red when low) and a thin health / mana bar. A click uses the best item of that slot's kind; no more guessing, no right-click "other one", and the Priority option is removed.
- "When needed" now works per slot: food follows health, drink follows mana. A "well fed" dish takes the food slot when offered. No mana bar: only the food slot.
- `/click TemperedWorksTonicButton2` is now the drink slot (it used to be the second half of the same button).
- Unverified in game: layout and text fit (especially in French), the bars with hidden health / mana values, "when needed" per slot.

## 1.72.0 - Gathering guide as cards, loot tab for crafting professions
- Gathering guide: a "What you can gather" icon grid (skill needed under each icon, coloured by skill-up odds), then "Where to level" cards: range and status, the icons, one map button per zone, and a short hint.
- Crafting professions (Alchemy, Blacksmithing, Engineering, Leatherworking, Cooking) get a **Gathering** tab with the same grid for the herbs, ore, beasts or waters their materials come from.
- Unverified in game: layout, wrapping of the zone buttons, the new tab.

## 1.71.4 - Escape closes the profession window again
- Fix: since 1.71.3 Escape no longer closed the window. `/tw keys` showed the override binding on Escape was in place but its click did nothing, and it also kept Escape from the game. The binding is gone: the window captures no keyboard and binds nothing, so **Escape is the game's again**. With a profession open, Escape closes Blizzard's own (invisible) profession window and ours follows; for our other windows, the game menu opening while one is shown now closes that window and the menu (not in combat, where hiding the menu is forbidden).
- `/tw keys` also prints what Escape is bound to and whether the window is protected (it is: implicitly, which is why the game ignored "pass the keys on").
- Unverified in game: Escape closing the profession window and the other windows; the game menu must not flash.

## 1.71.3 - Profession window: the keyboard goes back to the game
- Fix: with the window open, movement and key bindings did nothing. `/tw keys` showed the window as capturing the keyboard and keeping every key (the game ignores "pass the keys on" on this client). The window no longer captures the keyboard at all: **Escape** closes it through an override binding on a hidden button, set while the window is shown (it is protected in combat: released as soon as the fight ends).
- An edit box left focused (the recipe search, a skill box, the hidden Blizzard profession window's own search) is released when the window opens or closes, and a click anywhere else in the window ends the typing.
- New `/tw keys`: shows which edit box has the keyboard and which visible frames capture keys, and whether they pass the keys on.
- Unverified in game: movement / bindings with the window open, and Escape closing it. If Escape does nothing, tell me (another addon may bind it).

## 1.71.2 - Guide widget: buttons on both sides, chapter-style navigation
- Previous / next are now two chevrons each (« and ») like a chapter skip, on the left; **Map** (only while a position is known) and **Stop** sit on the right.
- Unverified in game: the look of the double chevrons and the two button groups.

## 1.71.0 - Guide widget: free dragging, icons
- The guide widget can be **dragged freely**, also outside the layout edit mode (it keeps its place). New option **Lock the widget in place** (Settings > Profession guide) stops the dragging; the layout edit mode still moves it.
- The text buttons are now **icons** (previous step, skip, map, stop), with tooltips. The **map** button only shows while a position is known for the step (Questie needed to locate the NPC).
- Every step has an **icon** for what to do: learn (book), buy (bag), gather (satchel), make (cogwheel), craft (hammer), quest (the "!" icon, for a recipe learned by doing a quest). A sell icon is ready; the guide does not produce sell steps yet.
- The widget grows with its text (long French lines no longer overlap the buttons).
- Unverified in game: the widget look and size, dragging, the icons next to the step text.

## 1.70.2 - Guide button in the route view
- A **Guide** button next to Auto in the route view builds the step-by-step guide from the route shown and opens its widget (it switches the Profession guide module on when needed). Click it again after changing the route to rebuild the guide. Shown only when the route has steps.
- Unverified in game: the button's place on the route header (check it does not crowd the title, the route list and the Auto button, in French too).

## 1.70.1 - Materials list makes what is cheaper to make; resale never counts what you use
- **Route materials list**: it still listed every bolt of cloth as "to buy" even when the route levels on bolts or making them is cheaper. It now follows the route in order: what an earlier step crafts covers later needs first, and a material still missing is **made** (listed as "To make: N", with its cloth added to the materials) when making it costs less than buying it (auction / vendor price). Needs Auctionator for the comparison.
- **Resale value**: the products a route (or the shopping plan) goes on to use as materials are no longer counted as sold; only what is left over is. Auto route no longer credits the resale of such a product either (it credits the purchase it saves instead).
- Unverified in game: the materials list on a tailoring route (check the "To make" lines and the net cost).


## 1.70.0 - Routes and guides use materials the profession makes itself
- A profession can craft what another of its recipes needs (a tailor makes its own bolts of cloth). **Auto route** now counts each such material at the cheaper of buying and making it (up to two levels: a material made from a material), so a recipe that uses bolts costs what the cloth costs when that is less than the bolts on the auction house.
- A recipe whose product is such a material is treated as levelling you for (at most) free: its cost is lowered by the value of what it makes, never below zero. Not applied when "Deduct the resale value" is ticked (that already credits what is made).
- The **guide** keeps a stock of what your crafts produce and uses it before buying: bolts made while levelling are used by the next recipes; the missing ones get a new **Make N x item (recipe)** step, with the cloth to buy before it, and the recipe is learned first when needed. Without price data, a material no vendor sells is made when the profession can.
- Limits: only the profession's own recipes (not another profession's: bars from mining...), no check that the extra crafts fit your skill range beyond the recipe being available; the credit for intermediate crafts is not capped to what the rest of the route uses.
- Unverified in game: the routes this gives for tailoring / blacksmithing (prices and recipe data decide).


## 1.69.2 - Hub banner colours
- Profession glyphs are now one grey set tinted at runtime instead of baked per colour; the palette is more distinct (Tailoring pink vs Enchanting violet, Skinning crimson, Mining steel, Cooking yellow).
- New setting **Profession colours** (General > Interface): click a square to pick a colour, right-click to reset it. Stored in `db.bannerTints`.
- Unverified in game: how the grey glyphs and the new palette look on the cards, the colour squares row.

## 1.69.2 - Auto route dialog: no overlapping texts
- Fix: in the "Auto route" dialog the cost lines overlapped each option's title and description (the info block grew upward from the bottom of a fixed-height box). Each option is now stacked name / description / info and grows with its text, and the dialog is as tall as needed.
- Unverified in game: the dialog layout in French and English (check it fits in your window).

## 1.69.1 - Route view: no overlapping texts
- Fix: on a profession without a route, the "This route has no steps yet" text stayed on screen behind the "No leveling route yet" box (shown after an empty route of another profession). It is now hidden when there is no route.
- Unverified in game: the empty-route screen.

## 1.69.1 - Abandon a profession from the hub
- Each profession card has a × button (left of the chat link) that abandons the profession after a confirmation popup. Retail-style clients have no `AbandonSkill`: the button opens Blizzard's own UNLEARN_SKILL popup (verified in game); classic-style clients use our popup + `AbandonSkill`.

## 1.69.0 - Profession guide
- New module **Profession guide**: turns a profession route into a step-by-step guide shown in a widget. The guide is built **in the addon** from your route (or the cheapest one AutoRoute finds when you have none): learn a recipe, buy, gather, craft until a skill. The Data Hub only supplies data (`Data/ReagentSources.lua`: where each reagent is sold or gathered).
- A step ticks off by itself (recipe known, items in the bags, skill reached); a guide started late resumes at the right step.
- `/tw pguide <profession>` builds and starts it (name or skill line number), `/tw pguide stop | next | back | map`. Back / Skip / Map / Stop buttons on the widget. A waypoint marks the nearest NPC of the step when Questie knows its position.
- Steps built on data that is not confirmed say so ("Not confirmed yet" / "Source unknown"). Costs come from your route (auction prices); reagent vendors use the shipped vendor prices; no travel planning between towns.
- Unverified in game: the widget layout, the skill / bag / known-recipe detection on this client, the waypoints.

## 1.68.3 - One line per NPC in "Where to get it"
- The same NPC from the shipped data and from your own scan (or Questie) is now listed once, with the position and the verified check. Before, a seen vendor showed twice with coordinates a tenth apart.
- Same name on two different maps stays as two lines.

## 1.68.2 - Fix: vendors were never recorded
- `ScanMerchant` called `GetMerchantItemInfo`, which this client does not have, so it raised an error every time a vendor window opened and nothing was recorded. The price now comes from `C_MerchantFrame.GetItemInfo` (older clients keep the old call).

## 1.68.1 - Vendor scan diagnostic
- `/tw sources merchant` (with a vendor window open) reports the NPC and id found, how many items are on sale and how many are recipe items the addon knows, then runs the scan. For debugging why a vendor is not recorded.

## 1.68.0 - In-game scanner feeds the Data Hub
- What the addon records at vendors, trainers and loot now also keeps the **NPC id** (or the **world object id** for a container, from the loot source), the game build and the time. The Data Hub reads them from your SavedVariables to confirm sources.
- An entry saved before this version (no id) is upgraded the next time you see that vendor / trainer / drop again: it gets the id, the build and the time, and counts as verified.
- Fix: the build was never stored (`GetBuildInfo` value truncated).
- Unverified in game: the ids at a real vendor / corpse / container (`GetLootSourceInfo`, `UnitGUID`).

## 1.67.0 - Verified / not confirmed sources
- In "Where to get it", a source that was checked (seen in game, or confirmed in the Data Hub) shows a green check on the right. Hovering a source says **Verified source** or **Not confirmed yet** (shipped data, Questie, typed by hand).
- Sources you record in game are now marked verified; the `/tw admin` export keeps the verified / origin flags.
- Unverified in game: the look of the check and the tooltip lines.

## 1.66.2 - Shipped sources carry the NPC id
- Entries in `Data/RecipeSources.lua` now carry the NPC id: Questie places them by id and shows the name in the client's language, and an NPC is no longer listed twice (English shipped name + Questie's localized one).
- Unverified in game: the merged list and the positions on a few recipes.

## 1.66.1 - Sources diagnostic
- `/tw sources <recipe spell id>` also reports whether the shipped seed is loaded and what the addon finds for that recipe (debugging).

## 1.66.0 - Recipe sources from the Data Hub
- `Data/RecipeSources.lua` is now filled (about 4,900 entries: vendors, drops, quests, containers) from the Data Hub: Questie Forever data and pages read from Wowhead. Entries carry `confirmed` and `origin` (the addon does not show them yet).
- Recipes with a very long random-drop list get none of those drops (Questie is still read live when installed).
- Unverified in game: how the new sources show in "Where to get it", and the lookup of positions by NPC name.

## 1.64.0 - Mage portals menu rework
- The hearthstone button's right-click menu (mages) now opens a short list: **Teleport** and **Portal**, each with its rune count at the end of the line (x28). An entry with no known spell is left out.
- Each entry opens its own list of destinations (name only; the entry icons are a spark and a ring). Click the entry again to close it.
- `/tw portals` opens the menu with sample data (works on any class) to judge the look. Its spells do nothing when clicked.
- Destinations are ordered by faction (Alliance, Horde, both), then by popularity of the city; faction headings appear only when a list mixes factions.
- Each destination has its own emblem (18 shipped: cities, Dalaran, Tol Barad, Boralus, Oribos...), in the active theme.
- Unverified in game: the layout, the icons, and the rune item ids (17031 teleportation, 17032 portals).

## 1.63.0 - Craft cooldowns widget: fade and glow
- **Fade while only cooldowns remain**: the widget is drawn at a reduced opacity (40% by default, adjustable) while nothing is ready; hovering it, or editing the HUD, shows it fully.
- **Glow when a craft is ready**: the opacity goes back to full and a luminous halo surrounds the widget. Colour (gold, green, blue, white), intensity and pulsing are options. Only a craft you have already made and that came off cooldown lights it up, unless **Count crafts never made as ready** is ticked.
- Unverified in game: the look of the halo and the hover (the widget now takes the mouse).

## 1.62.1 - Craft cooldowns: the "shortest tracked" setting now applies to what is already saved
- Changing **Shortest cooldown tracked (hours)** only affected new readings: crafts saved earlier with a shorter cooldown stayed in the widget. They are now dropped when the module starts and when the setting changes (the known long cooldowns are never dropped). Each entry keeps the longest cooldown seen to be judged by; one saved by an older version is judged by the time it has left.

## 1.62.0 - Profitability tab
- New **Profitability** tab in the profession window: every recipe of the profession, learned or not (unlearned ones are fainter), with the skill where it turns yellow, what a craft costs (materials, cheaper of auction and vendor), what it sells for after the auction cut, the profit and the return on investment. Click a column to sort (ROI, highest first, by default); unpriced recipes always come last. Filters: **Learned only** and **Profitable only**. Hover a row for the recipe tooltip; click it to open it in the Recipes tab.
- Needs Auctionator for prices. Unverified in game: the layout (columns and money widths, in French), and the click that opens the recipe (it is selected only when the Recipes filters show it).

## 1.61.0 - Craft cooldowns widget
- New module **Craft cooldowns** (economy, on by default; a movable widget, `/tw hud`): lists the crafts with a long cooldown (Alchemy transmutes, Arcanite, Mooncloth, Elementium) with the time left, ready ones first, and **alerts** (toast, chat line, optional sound) when one can be made again, also for what finished while you were away.
- The game only gives a recipe's cooldown while its profession window is open: it is read when the window opens and a second after you craft one of them, and the ready time is saved per character. Any learned recipe seen with a cooldown of at least the chosen number of hours (1 by default) is tracked, not only the known list.
- Unverified in game: that the cooldown is readable through `GetRecipeCooldown` for these recipes on this client, and the widget layout.

## 1.60.0 - Auction house shopping list: a cheaper vendor refuses the purchase
- In the auction house "Shopping list" tab, after a search, the cheapest listings covering what you need are compared with the **vendor price** (Auctionator's). When a vendor sells the item for less per unit, the purchase is **refused**: the row turns red ("Cheaper at a vendor: X each instead of Y. Not bought here."), shows the vendor (QuestieDB: name, zone, coordinates) and the row gets two buttons: **Buy anyway** (overrides the check and goes on with the quote already loaded) and **Find the NPC** (sets a waypoint to the vendor). Hovering the row shows the prices and up to four vendors with their place. The same check runs on the exact price the game quotes before you confirm, and cancels the purchase if a vendor is now cheaper.
- A vendor price is only known when Auctionator has seen one; without it nothing is refused. Unverified in game: `C_AuctionHouse.CancelCommoditiesPurchase` on this client.

## 1.59.0 - Auto route: lowest real cost by default
- The auto route now minimises the **real cost** by default: materials at the cheaper of auction and vendor price, plus the recipes to obtain and the trainer prices, paid once. The resale value of what is crafted is no longer subtracted unless you tick **Subtract the resale value of what is crafted** in the dialog (it recomputes both sets); the plain cost mode shows that resale value on its own line.
- Unverified in game; the choice is stored in `autoNet`.

## 1.58.0 - Trainers: shipped base + live aggregation
- New `Data/Trainers.lua` (generated by `Tools/build_trainers.py` from the CMaNGOS classic-db dump and wago.tools Classic Era): for **416 recipes** (about 80% of the trainer-taught ones) which trainer NPCs teach it, the skill the trainer asks and the price; the profession rank prices and levels (Journeyman, Expert, Artisan); 251 trainer names. Classic values: Forever lowered some thresholds, so a requirement never goes above the recipe's yellow start.
- "Where to get it" lists the trainers (placed on the map with QuestieDB when installed, names only otherwise), with their price and "Trainer asks for skill N".
- **Live aggregation**: every trainer window you open stores the price and the required skill of each profession recipe (in this client's own numbers); they win over the shipped Classic values everywhere, including the auto route.
- Auto route: a trainer recipe is craftable from the skill its trainer asks, and its trainer price counts once; recipes with no trainer data and a yellow start of 50 or less are treated as known from the start; the profession rank prices are shown. Recipes new in Forever (not in the dump) keep the estimate.
- Fix: NPCs from QuestieDB had a zone name but no coordinates (the zone was looked up by name, and the client's map names did not match). The map now comes from Questie's own area table (a subzone falls back to its parent zone), the name only stays as a fallback.
- A source without a position (typed or imported with the browser extension, or a Forever NPC the shipped base does not know, like Master Mycologist Shurome) is now placed by QuestieDB through the NPC's name. The first lookup makes Questie index its NPC names (a short pause, once). `/tw questie [npcID|all]` shows how Questie places an NPC.
- **Forever's own trainers** (NPCs the Classic base does not know, e.g. Master Mycologist Shurome): found in QuestieDB (high NPC id, trainer flag, an English title such as "Master Alchemist" read from Questie's raw data, scanned a few thousand ids per frame in the background) and attached to the recipes the Classic trainers of the same profession and title teach; for a recipe new in Forever, to the trainers whose rank fits where it turns yellow. They are listed first. Unverified in game: the id cut-off (240000) and that Questie's raw subtitle is English.
- Unverified in game: `GetTrainerServiceSkillReq` on this client (the requirement is only stored when it answers), and that Classic spell ids match Forever's for the covered recipes.

## 1.57.0 - Recipe sources from QuestieDB
- "Where to get it" now also lists the vendors, drops and quest rewards of a recipe item, read from the **QuestieDB** addon's public API (Forever build; optional, nothing is copied into our data). The player's faction only, spawn nearest the centre of the NPC's spawns, vendor price from the item data; they come after what was seen in game and the waypoint button works on them. New "Quest reward" group.
- Auto route: a recipe item sold by a vendor is no longer flagged as a guess, and its price is the cheaper of auction and vendor.
- Trainers are not in QuestieDB (no trainer-to-recipe link, requirement or fee): they are still recorded in game. `/tw sources` shows whether QuestieDB was found.
- Unverified in game: the field names and zone lookup (area name -> map) against the installed QuestieDB; an NPC in a subzone gets its zone name but no coordinates.

## 1.56.0 - Several routes per profession, auto route
- Route view: a **route selector** (dropdown, "New route..." at its end) keeps several routes per profession; the trash button deletes the current one. Existing routes become "Main route".
- **Auto route** (button next to the selector): from the static recipe data and Auctionator prices, finds the cheapest chain of recipes from skill 1 to 300 (materials plus the cost of recipes to obtain, one-time). The dialog analyses two sets side by side: *trainer recipes only* and *trainer + looted recipes* (recipe items bought, dropped or from reputation; drops and reputation rewards are flagged as guesses), shows cost, crafts and steps, or where no recipe is available when it is not possible. Creating it writes a new route ("Auto: ..."), your other routes are untouched.
- Auto route works on the **net** cost (materials minus the sale value of what is crafted, after the auction cut, so a profitable craft counts as a gain; shown as "net cost" or "profit"). Recipes with a cooldown (transmutes, Arcanite, Mooncloth, Elementium) are left out, from a static list.
- Materials and recipe items use the cheaper of auction and vendor price.
- Recipes with an unpriced material are kept (charged a flat guess, flagged) instead of dropped; when no route exists with the usual estimate of trainer requirements, the estimate is widened step by step (flagged) before giving up.
- Unverified in game and approximate: trainer recipes have no requirement in the data, it is estimated from the skill-up thresholds (the first recipes of a profession are assumed available at skill 1); trainer costs are not counted; the selling value of crafted items is not subtracted. Needs Auctionator.

## 1.55.0 - One-click profession opening, frame dump
- Hub cards, profession side tabs and the info bar profession buttons are now secure buttons that cast the profession: one click opens the game's window and ours follows, no more "Open to craft" second click. Shift+click on a card still links it in chat. Gathering professions keep the old click. The overlay cannot change in combat.
- `/tw frames` writes the structure of the game's profession window to the saved variables (`framesDump`) to prepare a reskin.
- Unverified in game: cast on an already-open profession (may close it), hover/link button above the overlay.

## 1.54.2 - Visibility: Lua error in combat
- Visibility: fixed a Lua error ("boolean test on a secret boolean value") raised while a rule such as "in combat" was active: the game returns the mouse-over state as a secret value in combat, which can no longer be tested. It now counts as "not hovered", so **Reveal on mouseover** does nothing during combat (it works as before outside combat).
- Unverified in game: `issecretvalue` on this client (when missing, the old behaviour applies).

## 1.54.1 - Power bar "only with a resource" fix
- Nameplates: the maximum power is a secret value in this client (`/tw plates` shows it), so it cannot be compared to 0 and the bar was never hidden. When it cannot be read, the bar now loses its background and frame in the "only with a resource" mode: a unit with a maximum of 0 shows nothing. `/tw plates` prints a `power:` line for diagnosis.
- Unverified in game: that a bar with a secret maximum of 0 draws no fill; the 5 px gap under the health bar stays.

## 1.54.0 - Tapped monsters on nameplates
- Nameplates: new colour for a monster **tagged by another player** outside your group (options *Tapped by another player* and *Tapped colour*, grey by default). It wins over the class, custom and threat colours; the editor has a **Tapped** button. Read with `UnitIsTapDenied`.
- Unverified in game: `UnitIsTapDenied` on plates in this client (it may be secret), and that it beats the game's own grey.

## 1.53.1 - Nameplate power bar visibility
- Nameplates: new option **Power bar visible** (always, or only with a resource): in the second mode a unit whose maximum power is 0 gets no empty bar, and the cast bar moves up under the health bar. The editor has a **Resource** button to try both. A maximum power that cannot be read counts as a resource.
- Unverified in game: `UnitPowerMax` on plates in this client.

## 1.53.0 - Quest marker on nameplates
- Nameplates: new option **Quest marker** (on by default): a skull (kill) or a bag (loot a quest item) left of the name when the unit is part of one of your quests. The editor's simulated plate has a **Quest** button (none, kill, loot).
- Unverified in game: `C_QuestLog.UnitIsRelatedToActiveQuest` on this client, the kill/loot distinction (tooltip objective lines matched to the quest log objectives; without a match: attackable = kill, otherwise loot, so a mob dropping a quest item may show a skull), and that tooltip lines are readable (not secret) on a plate.

## 1.52.0 - HUD editor inspector
- While editing the layout (`/tw hud` or the game's Edit Mode), click an element to select it: a small panel shows its name and lets you type its **X / Y** position, set its **scale** (elements that can be resized), nudge it with **arrow keys or buttons** (Shift = 10 px) and **reset** it. The selected element's frame turns bright; the panel closes with the editing.
- Unverified in game: the panel layout, keyboard capture while it is open (other keys are passed on), X/Y against the scaled widgets, and the clicks on overlays (a drag still moves the element).
- Not done: simulated previews for other elements than nameplates.

## 1.51.0 - Nameplates rewrite and simulated editor
- Nameplates: new settings page **Editor** with a simulated plate on top that follows every option; try the unit (enemy, ally, pet, NPC), the class, the threat level, the health, target and cast. A second page **Units and auras** holds the rest.
- New options: units shown (**enemies, allied players, pets and guardians, friendly NPCs**; the old "Friendly plates too" becomes allies + NPCs), **bar colour** (game's, class, custom + colour), threat colour on the bar or only on the frame, **health text** (percent, value, both), **power bar**, **frame** (thin, thick, none), **smooth fill**, **font**, size and outline, and **crowd control** icons with timers on a row above your debuffs (damage over time).
- Unverified in game: the whole rewrite (nothing was run in the client); the aura filter `HARMFUL|CROWD_CONTROL` on this client; `UnitSelectionColor`, `UnitPlayerControlled` and `Enum.StatusBarInterpolation` for the smooth fill; class colour of other players (their class may be secret); the editor layout and the 1.5x simulated plate; fonts in French.
- Known limits: the power bar shows empty for units without a resource; threat colours do not swap for tanks.

## 1.50.0 - Cooldown Manager in Skin panels
- Skin: the game's three Cooldown Manager viewers (**Essential cooldowns**, **Utility cooldowns**, **Tracked buffs**) are now bars of the Panels page: drag each into a panel (A-Z) to give it a background that fits its icons, alone or shared with action bars.
- Unverified in game: that these viewers exist on this client under the names `EssentialCooldownViewer`, `UtilityCooldownViewer`, `BuffIconCooldownViewer` (without them the bar simply has no box).

## 1.49.0 - Game's dragon on unit frames
- Unit frames: new option **Game's dragon for rare and elite** (off by default): draws the game's own gold (elite, world boss) or silver (rare) dragon from the target frame art around the portrait, instead of the addon's crown.
- Unverified in game: the crop, size and placement of the dragon (guessed from the file layout; constants `DRAGON_UV` / `DRAGON_SCALE` in `Modules/UnitFrames.lua`), the flip on a left portrait, and that the texture files exist on this client.

## 1.48.0 - Mana text on unit frames
- Unit frames: new options **Mana text** (never, on hover, always) and **Mana text format** (percent, value, value and percent). The text is centred on the power bar and only shown for units that use mana; "on hover" refreshes the frame when the mouse enters or leaves it.
- Unverified in game: the readability of the text on the 8 px bar, and `UnitPowerPercent` on this client (without it the text falls back to the value).

## 1.47.0 - Quests to turn in
- Own quest tracker: finished quests leave their zone section. Under the zone line, one line sums them up, e.g. "6 quests to turn in (28% XP)": the percentage is the XP they give against your current level bar (left out at max level or when the client gives no quest XP). The module reads the XP with `C_QuestLog.GetQuestLogRewardXP` when it exists, else `GetQuestLogRewardXP`.
- Unverified in game: the layout of the new line, and which quest XP API this client has (check with `/tw selftest`); without one, the line has no percentage.

## 1.46.1 - Minimap hearthstone button fixes
- Mage menu (right-click): it had no anchor and never showed; it now opens toward the screen's centre (above a low button, below a high one, right of a left one) and says "No teleport known" when empty. Rows close on release, so the cast is no longer swallowed on key-up clients.
- Hearthstone: uses a `/use item:6948` macro and `C_Item.GetItemCount`/`GetItemInfo` when the game provides them.
- Unverified in game: the hearthstone click (cause not confirmed), the menu placement and the cast from its rows.

## 1.46.0 - Accent colour
- New setting **Accent colour** (Settings > Interface, or `/tw accent [off|<class>|custom RRGGBB]`): recolours the gold of borders, buttons, titles and ornaments with the colour of any class or your own. A drop-down lists the theme colours, the 13 classes and "Custom colour"; the square beside it opens the game's colour picker (RGB). Picking a class copies its colour into the picker. Needs `/reload`.
- The ornamental textures (frames, panels, buttons, side tabs, cards, dividers, logo, minimap ring and badges, unit-frame plate, ring, elite crown and level badge, skin bar/chat panels) have grey copies in `Art/mono/` (`to_mono()` in `Tools/build_art.py`, 700 KB) that are tinted at runtime with `SetVertexColor`, so one set of art serves every colour. Window fill, progress bars and the silver rare crown keep the theme's own files.
- New `Theme.CreateDropdown`; InfoBar profession ranks follow the theme gold.
- Unverified in game: the rendering of every tinted texture (dark classes such as Death Knight give a dark interface), the drop-down and colour picker, and that no gold element is left in the tinted windows.

## 1.45.0 - Visibility rules: tokens, gallery, frame picker
- Conditions are tokens (green "must", red "must not", live state dot), flipped by click, removed by right-click, added from a menu grouped by theme. "Add a rule" opens a gallery of ready-made rules. Other addons' frames are added by name or picked with the mouse.

## 1.44.0 - Visibility rules as cards
- Rule cards fold to a summary line, are reordered by dragging the priority badge, and hold draggable element chips (each element in one rule only); hovering outlines the real element.

## 1.43.0 - Skin panels by drag and drop
- Settings > Interface skin > Panels: up to 26 named panels with padding, action bars dragged into them. `HUD.Highlight` outlines the real element a setting talks about.

## 1.42.0 - Information bar blocks by drag and drop
- Settings > Information bar > Blocks: drag blocks between Left, Center, Right and Hidden.

## 1.41.1 - Settings sidebar groups
- Modules declare a `category`; the sidebar files them under foldable groups. Sub-pages for UnitFrames, Chat, Comfort, InfoBar and Loot; rebalanced Simple mode.

## 1.44.0 - Minimap module, with the clock as a sub-module
- The minimap is now a module of its own, **Minimap** (`Modules/Minimap.lua`), no longer part of Skin: ring (drawn from the Skin's current skin), moving the minimap, addon-button bag, tracking and hearthstone buttons, day/night badge, and the switches for the game's mail / add-ons / clock / zone / calendar. Skin keeps the bar and chat panels. Migration 7 moves the settings over and starts Minimap in the state Skin had. `/tw skin bag|cal` became `/tw minimap bag|cal`.
- **Clock** (`Modules/MinimapClock.lua`) is a sub-module of Minimap (its own Clock sub-page, off by default): themed plate with time and optional date; local or realm time, 24 h / 12 h, seconds, font, size, outline, plate, theme or custom colours, free position (offsets or shift-drag). While on it replaces the game's clock. The short-lived standalone MinimapClock module is folded in by the migration.
- Unverified in game (nothing could be run here): that everything the minimap did under Skin still does under Minimap (ring, bag, tracking, hearthstone, badge, details), the migration on a real saved profile, and the clock's layout.

## 1.39.0 - TomTom arrow skin
- New module **TomTom arrow** (`Modules/TomTomSkin.lua`, off by default, needs TomTom): TomTom's sprite-sheet arrow is hidden (alpha 0) and replaced by a TemperedWorks arrow rotated from the cell TomTom picks, with a themed panel behind the arrow and its texts. Settings: arrow size, colour (follow TomTom's red-to-green, theme gold or custom), reverse rotation, panel on/off and opacity, font, outline, sizes and colours of the title / distance / ETA, and a switch for each of the three texts. Turning the module off puts TomTom's fonts, colours and anchors back. `/tw tomtom` says whether the frame was found.
- New art: `navarrow` icon (`Art/Icon/navarrow.tga`).
- Unverified in game (nothing could be run here): the whole module, in particular that the arrow turns the right way (otherwise tick **Reverse the rotation**), that TomTom's texture-coordinate layout (9 x 12 cells) matches your TomTom version, and the panel / text layout. Place a waypoint with `/way 50 50`.

## 1.38.0 - Gear reads our own journal
- The **Gear** module's Dungeons tab (and the Advisor's "Where to level" dungeon pick) no longer reads the loot of Naowh Forever's Dungeon Journal or DungeonJournal: it uses TemperedWorks' own journal data (`TemperedWorks_Journal`), so no other journal addon is needed. Dungeons **and raids** are listed, by level (the Group Finder ranges of the journal), with the pieces that beat what you wear and the boss that drops them. Only weapons and armor count.
- The "no journal" message now asks for the `TemperedWorks_Journal` folder.
- Loot exists for 34 of the 43 instances (see 1.37.1): the others are simply absent from the Dungeons tab until captured.
- Unverified in game: the Dungeons tab with the new source (levels, sort, the per-dungeon totals), and that the Group Finder levels are known when the tab first opens (the list is refreshed within a minute otherwise).

## 1.37.10 - Journal: no jump when an instance is picked
- Clicking an instance used to rebuild the list and send it back to the top (then scroll it to the selection). The list now stays exactly where it is on a click, on a refresh (Questie, item info, filters) and when the "without data" box is ticked. It only goes back to the top for another tab (Dungeons / Raids) or a new search, and only scrolls to an instance when the journal is opened on it (auto-open on entering, the minimap menu...).

## 1.37.9 - Journal: mark on future content
- An instance flagged as future content (shown with the check box **Show content without data**) gets a small star mark in its row; hovering it says the content is not covered yet or not in the game yet (no level, no loot, no Group Finder entry).

## 1.37.8 - Journal: the "without data" box under the search field
- The check box **Show content without data** was not showing at the bottom of the list. It is now a row of its own right under the search field (the text toggles it too), the list below it.
- Unverified in game: why the bottom position did not show (not found offline); if this one is missing too, tell me.

## 1.37.7 - Journal: future content hidden by default
- The eight Forever instances nobody has any data for (Demon Fall Canyon, Tainted Scar, Storm Cliffs, Crystal Vale, Nightmare Grove, Scarlet Enclave, Karazhan Crypts, the Naxxramas dungeon) are treated as **future content**: level 60, and **hidden from the list by default**. A new check box under the list, **Show content without data**, brings them back (kept in your settings).
- An instance leaves that state by itself as soon as it gets loot (capture it with the extension) or a Group Finder range. They are flagged `soon=true` in the data (`FUTURE` in `Tools/build_journal.py`).

## 1.37.6 - Journal: the eight max-level instances without a level
- Confirmed in game: the Group Finder's activities give the right ranges (Deadmines 17-26, Hall of Thanes 13-20, Blackmaw Hold 55-60...). Thirteen instances have none: the raids of Classic (Onyxia, Zul'Gurub, Molten Core, Blackwing Lair, both Ahn'Qiraj, Naxxramas) and Ragefire Chasm keep their shipped band, and the eight Forever instances without any level anywhere (Demon Fall Canyon, Tainted Scar, Storm Cliffs, Crystal Vale, Nightmare Grove, Scarlet Enclave, Karazhan Crypts, the Naxxramas dungeon) are set to 60 by hand (they are the max-level Season of Discovery content: an assumption, fixed in `LEVELS` of `Tools/build_journal.py` if one is wrong).

## 1.37.5 - Journal: the Group Finder's level ranges (C_LFGList)
- Your `/tw journal levels raw` showed that `GetLFGDungeonInfo` gives one single level in Forever (minimum, maximum and recommended all alike). The range the Group Finder displays comes from its **group activities**: `C_LFGList.GetAvailableActivities` and `GetActivityInfoTable` (`mapID`, `minLevelSuggestion`, `maxLevelSuggestion`), found by reading how Forever's Group Finder addon builds its list. The journal now uses that range for every instance it has an activity for (the wings of Dire Maul and Blackrock Spire added up).
- Order: Group Finder activities, then the shipped band, then the single level of the Group Finder dungeon, then the range of the bosses' levels.
- `/tw journal levels` now prints the Group Finder activity range. Unverified in game: that the activities cover every instance (raids, Forever's own) and carry real ranges.

## 1.37.4 - Journal: Group Finder range, not a single level
- 1.37.3 showed only one level for the instances: the Group Finder range is now taken as a real range when the client gives one (recommended levels, else the entry levels) and a single level only when that is all it has.
- `/tw journal levels raw` also prints every value `GetLFGDungeonInfo` returns for each dungeon id, to see which fields hold the range the Group Finder shows.
- Unverified in game: which fields Forever's Group Finder fills; the raw output tells.

## 1.37.3 - Journal: instance levels from the Group Finder
- The level range of an instance is now the one the **Group Finder** asks for (`GetLFGDungeonInfo` on the instance's dungeon ids: recommended levels when it has them, else the entry levels; Blackrock Spire and Dire Maul add up their halves / wings). It comes first, then the band shipped in the data, then the range of the bosses' levels. The dungeon ids are shipped in `Data.lua` (`lfg={...}`, from the client's LFGDungeons table, by `Tools/build_journal.py`).
- New `/tw journal levels` prints, for every instance, the Group Finder range, the shipped band and the one shown, to check in game where a level comes from.
- Unverified in game: that the dungeon ids of the table are the ones `GetLFGDungeonInfo` takes, and the values it returns for Forever's own dungeons.

## 1.37.2 - Journal: estimated levels, Forget button
- Forever's own creatures have **no level anywhere** (checked: neither Questie's data nor Wowhead's zone and creature pages carry one), so those bosses showed nothing. A boss without a known level now gets an **estimate from its loot**: the highest required level of its best four pieces (from the client's item info, loaded in the background; the list refreshes as it arrives), shown as **~24**. An instance without a shipped band takes the range of its bosses (estimated ones included), once every item is known.
- Levels still come first from Questie (classic bosses) and are never estimated when known.
- The **Forget** button is now in the admin row of the journal window (it was only inside the Export box).
- Unverified in game: the estimates (item info arrives late, the first opening may show few levels), and that the list refreshes by itself.

## 1.37.1 - Journal: loot of 34 instances
- The loot imported in game (20 more zones: Zul'Gurub, Stratholme, Scholomance, Maraudon, Ragefire Chasm, Dire Maul, Blackwing Lair, Molten Core, both Ahn'Qiraj, Naxxramas and eight of Forever's own instances) is now part of `TemperedWorks_Journal/Data.lua` (`Tools/loot/extension_import.json`), 34 of the 43 instances in all.
- Creatures whose Wowhead name differs from the encounter name are matched through `NAME_ALIASES` (Ras Frostwhisper, Kirtonos the Herald, Grand Crusader Dathrohan for Balnazzar, the Twin Emperors, Ashka, Mugg, Deathless Marrow), in the build script and in the in-game import.
- Left without loot: bosses made of several creatures or not on the zone page (Molten Core's Gehennas and others, Zul'Gurub priests, the Lost Dwarves, Sunken Temple minibosses, Blackrock Depths events...). You can forget the imported loot now (it is shipped).

## 1.37.0 - Journal: boss levels and portraits
- The Bosses tab shows each boss in its own card, with more room between cards: a **round portrait** (the boss's 3D model, inside the ring of the unit frames, over a dark disc; a skull when the creature is not known) and its **level** on the right in the vanilla difficulty colour (red "??" for a skull level).
- Levels come from **Questie**'s creature data (needs the creature id of the boss, which the loot capture provides). Instances without a shipped level band (Forever's own) now show the **range of their bosses' levels**, used for the list, the colour, the sort and "Hide instances above my level". Without Questie nothing changes.
- Unverified in game: the 3D model in the small ring (`SetCreature` and the portrait zoom), the size of the model inside the ring, and that Questie returns the levels.

## 1.36.0 - Journal: import loot in game
- New module option **Show the loot import tools** (Settings > Journal): three buttons in the journal window. **Import** opens a box to paste the JSON copied by the browser extension (**Capturer le butin** on Wowhead zone pages, then **Copier (JSON)**); the zones are kept in your settings, merged over the shipped data at once and at every login (a creature is matched to a boss by its English name, a zone to an instance by its Wowhead id or name). **Export** gives the stored zones back as JSON to save in `Tools/loot/` and feed to `Tools/build_journal.py --loot`, which makes them part of the addon for good (then **Forget the imported loot**). **Missing** lists the instances still without loot with the Wowhead page to open for each.
- Loot captured so far, shipped: 14 instances (Zul'Farrak, Blackrock Spire and Blackrock Depths added).
- Unverified in game: the paste box with a large JSON, the three buttons, the report after an import.

## 1.35.0 - Journal, batch 3: loot
- The journal gets a **Loot** tab (between Bosses and Quests): every piece of loot of the instance with its icon, name in the quality colour, boss, slot or armor / weapon type and the Auctionator price. Hover for the item tooltip. A click on a boss opens its loot only (a line above the list shows the boss; click it to see all bosses again).
- Filters: **Slot** and **Type** (click to step through what the instance holds) and **Only my class** (the armor type you wear, from level 40 for warriors, paladins, hunters and shamans, and the weapons your class can use; class restrictions written in item tooltips are not read).
- Item tooltips get a line "Drops from <boss> (<instance>)" for items the journal knows (the first one loads the journal data; option in the module settings, like the Auctionator prices).
- Data: the browser extension (1.1.0) reads a Wowhead Forever **zone page** (button "Capturer le butin", then "Copier (JSON)"); `Tools/build_journal.py --loot` merges it into `TemperedWorks_Journal/Data.lua` (boss creature id and loot rows). Captured so far (11): Deadmines, Shadowfang Keep, Stockade, Wailing Caverns, Razorfen Kraul and Downs, Blackfathom Deeps, Uldaman, Gnomeregan, Sunken Temple (three of its thirteen bosses) and Scarlet Monastery; the other instances show "No loot data for this instance yet" until their zone pages are captured with the extension (Wowhead answered 403 after about a dozen pages read in a row, so the rest is left to the extension at a human pace). Bosses made of several creatures (Lost Dwarves, Mechanical Menagerie, the Sunken Temple minibosses, Geilhast) have no loot yet: they need an alias (`ALIASES` in `Tools/build_journal.py`). No drop rates (zone pages do not carry them), trash drops are left out.
- Unverified in game: the tab layout, item names loading late, the icons, the price column, the item tooltip line, the zone page capture in the extension.

## 1.34.2 - Journal opens on an instance
- The first time the journal opens with no instance chosen, it selects the first one of the list instead of an empty right pane.

## 1.34.1 - Journal: quest progress bar, layout fixes
- The Quests tab shows a progress bar and "N / M quests done" (all the instance's quests, whatever the filters).
- The instance list shows a check mark instead of the count when every quest of an instance is done.
- The level range of each instance is coloured by difficulty against your level (the game's own colours, from the average of its range); the count of quests left is red-ish, so it no longer looks like the green check mark.
- The two filter checkboxes no longer overflow the pane; the instance column is wider so long French names are no longer cut.
- Unverified in game: the bar's fill (sized from its width once laid out).

## 1.34.0 - Journal, batch 2: quests from Questie
- Fix 1.33: the journal opened with an error (`UnitLevel` needs the unit "player").
- The right pane of the journal has two tabs, **Bosses** and **Quests**. The Quests tab lists the quests of the instance read from Questie (nothing embedded, names follow your language): in your log, available, above your level, done; level and required level, quest giver, filters **Hide completed quests** (on by default) and **Only for my level**. A click marks the quest giver on the map with Questie's own icon. The instance list shows how many quests are left to do.
- A quest belongs to an instance when Questie groups it in that zone, or when its giver / receiver is inside, or when it asks to kill a creature inside (found by one scan of Questie's quests, spread over a few frames, the first time you pick an instance). Quests you cannot take (other faction, missing prerequisite) are left out; items dropped inside are not followed yet.
- Without Questie the tab says so; the rest of the journal works as before.
- Unverified in game: the Questie calls (`ZoneDB.instanceIdToAreaId`, `QuestPointers`, `QuestieMap:ShowNPC`), how many quests the scan finds, its duration, and the map marker.

## 1.33.0 - Journal, batch 1: instances and bosses
- New optional module **Journal** (`/tw journal`, `/tj`, minimap menu, key binding): a window with every dungeon and raid of the client and their bosses (Dungeons / Raids tabs, search by instance or boss, French names). Raid bosses show Killed from your saved lockouts. Options: hide instances above your level, open on the instance you enter.
- The data is a separate load-on-demand addon, `TemperedWorks_Journal` (link it into AddOns next to `TemperedWorks`), generated by `Tools/build_journal.py` from wago.tools (43 instances, 343 bosses). Nothing is read from other journal addons.
- Not in this batch: quests (Questie) and loot with filters, prices and the item tooltip line. The client has no journal tables, so the loot will come from the browser extension.
- Unverified in game: the window layout, French name truncation, that saved-instance names match the French names of the data, and the `/tj` and key binding registration.

## 1.32.3 - Two more small allocators
- Visibility re-reads its frame list every 10 s instead of 2 s (settings changes and loading screens still re-read it at once). Quest area: the "last place inside" table is reused instead of rebuilt every 0.5 s.
- After 1.32.2 the idle garbage measured about 370 KB/s (was 580-700); what is left is spread over many small sources.

## 1.32.2 - Less garbage at rest
- Measured with `/tw prof` (16 min idle): the quest tracker rebuilt the whole quest log table several times a second (about 130 KB each) and the extra bag button rescanned the bags every 0.7 s. Together about 90 % of the addon's garbage.
- `Log.Entries()` is cached (dropped on the quest events and when the watch list is changed by us, 3 s safety expiry). The 2 s safety restyle no longer rebuilds the own quest list (its 0.25 s ticker does when something changed). The extra bag button polls every 2 s instead of 0.7 s (bag events still refresh it at once).
- Unverified in game: that the tracker still updates as fast on quest progress, and that the extra button follows range changes well enough.

## 1.32.1 - Profiler counts allocations
- `/tw prof` now also reports the KB allocated per ticker / event / OnUpdate and ends with a "Top allocators" list, in a copyable window. The periodic OnUpdates (InfoBar monitor, Bags extra button, Visibility, Tooltips, target-of-target, zzz) are now measured too.

## 1.32.0 - Memory audit
- `/tw mem start [seconds]` samples the addon's memory on a timer (10 s by default); `/tw mem mark <text>` labels what you just did; `/tw mem gc` forces a full collection (what survives is real memory, the rest was garbage); `/tw mem stop`; `/tw mem` opens a copyable report (summary, KB/min, after-gc floor, enabled modules, sample table); `/tw mem reset`.
- Unverified in game: `UpdateAddOnMemoryUsage` / `GetAddOnMemoryUsage` on this client (falls back to global Lua memory if missing).

## 1.31.0 - Group rolls: finishing touches
- Options: **compare with equipped gear** (hovering a roll's item also shows the pieces worn in that slot), **confirm bind-on-pickup rolls** (answers the game's confirmation, `CONFIRM_LOOT_ROLL` / `ConfirmLootRoll`), **write the winner in the chat** (local line only, nothing sent to the group), **dice button** (a small movable d20: left-click the roll history, right-click the settings).
- `/tw rolls unlock` and `/tw rolls lock` open and close the widget Edit Mode, where the roll window is dragged.
- Unverified in game: the confirmation event and the comparison tooltip call.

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
