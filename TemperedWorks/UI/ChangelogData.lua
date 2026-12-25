local ADDON_NAME, CW = ...
local L = CW.L

-- Release list shown by /tw changelog, newest first: { version, "date time", title, { bullets } }.
-- Dates before 1.105.0 are the time of the commit that shipped the version (several versions can share one).
-- Add the newest entry at the top and its frFR lines; CHANGELOG.md keeps the full text of every release.
CW.ChangelogData = {
    { "1.188.7", "2026-12-26 14:00", L["Dispel tracker: left and right clicks"], {
        L["Left click casts your first dispel, right click your second one, on every cell, in combat too. No automatic choice by debuff type."],
    } },
    { "1.188.5", "2026-12-26 12:00", L["Dispel tracker: act on release"], {
        L["Clicks on the dispel cells now act when the mouse button is released, whatever the game's cast-on-key-down option says."],
    } },
    { "1.188.4", "2026-12-26 11:00", L["Dispel tracker: trace"], {
        L["/tw dispel trace prints each click, cast and game error of the dispel cells."],
    } },
    { "1.188.3", "2026-12-26 10:00", L["Dispel tracker: clicks target the cell"], {
        L["The dispel macro now names the member of the cell it was clicked on, so the click no longer depends on the mouseover."],
    } },
    { "1.188.2", "2026-12-26 09:00", L["Dispel tracker: click layer"], {
        L["Dispel cells now take their clicks on their own layer, so your mouse shortcut heal no longer replaces the dispel."],
    } },
    { "1.188.1", "2026-12-26 08:00", L["Dispel tracker: one click"], {
        L["A click on a cell, left or right, now casts the dispel that fits the debuff (every dispel of your class is tried), and the click actions no longer yield to the game's click bindings."],
    } },
    { "1.188.0", "2026-12-26 06:00", L["Multi-entrance dungeons: parts"], {
        L["Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery and Maraudon are split in parts (gates and wings) in the Journal, the dungeon guide, the gear loot and the Advisor, with a part selector in the Journal."],
    } },
    { "1.187.2", "2026-12-26 04:00", L["Class guide: multi-entrance dungeons"], {
        L["The farm route now tells apart the runs of Stratholme, Blackrock Spire, Dire Maul, Scarlet Monastery and Maraudon, and groups a piece by its boss."],
    } },
    { "1.187.1", "2026-12-26 03:00", L["Class guide: data fixes"], {
        L["Fixed the place of Urok Doomhowl, Dathrohan (Balnazzar) and the Sunken Temple in the class guide."],
    } },
    { "1.187.0", "2026-12-26 02:00", L["Class guide: talents"], {
        L["New Talents page: the Method talent builds of every spec, point by point from level 10, with the next point to spend highlighted on your own spec."],
    } },
    { "1.186.3", "2026-12-26 00:30", L["Class guide: polish"], {
        L["Spell ids no longer show in the enchant lines, and a source that repeats its kind is shown once."],
    } },
    { "1.186.2", "2026-12-26 00:00", L["Class guide: Gear sub-menu"], {
        L["The Gear page has a sub-menu: pieces, farm route, other sources, Tier 0 set, trinkets, enchants and consumables."],
    } },
    { "1.186.1", "2026-12-25 23:00", L["Class guide: French texts, Tier 0 switch, farm route on top"], {
        L["The guide texts are translated into French on a French client (English elsewhere), spec and Tier 0 bonuses included."],
        L["The Tier 0 checkbox now swaps the Tier 0.5 piece for the Tier 0 one, in the list, the counter and the farm route."],
        L["The farm route sits at the top of the Gear page."],
    } },
    { "1.186.0", "2026-12-25 22:00", L["Advisor: class guides (Method)"], {
        L["New Class guide tab: stat priority, gear sets, rotations and tips of every class and spec, from the Method guides. Your own spec opens first, the others are one click away."],
        L["On your spec, each gear slot shows worn, in bags or missing, and a Farm route lists the missing pieces by dungeon and boss."],
        L["Every Tier 0.5 piece shows its Tier 0 alternative, and the Farm route can use the Tier 0 dungeons instead of the questline."],
    } },
    { "1.185.3", "2026-12-25 20:00", L["Raid frames: group type decides the size, one place per mode"], {
        L["The large size of a small group now follows the group type: a party gets it, a raid keeps the raid size even with five members or fewer."],
        L["The party frames and the raid frames have their own place: move each one in the layout editor without touching the other."],
    } },
    { "1.185.0", "2026-12-25 18:00", L["Quest tracker: Shortest Path journey"], {
        L["The own quest tracker has a Journey section: the destination, time left and next steps of the Shortest Path Forever guidance."],
        L["Click pauses or resumes the guidance, right click skips a step, shift-click stops it."],
    } },
    { "1.184.0", "2026-12-25 12:00", L["Quest tracker: tracked quests only"], {
        L["The quest tracker lists only tracked quests; the untracked ones of your zone sit in a folded grey line."],
        L["Shift-click untracks a quest when no chat box is open; right click can set a Shortest Path waypoint."],
    } },
    { "1.183.0", "2026-12-19 18:00", L["Dispel tracker and dispel outline"], {
        L["New Dispel tracker module: a grid of your group that lights up in the colour of a debuff you can dispel; a click dispels the member, in combat too."],
        L["Unit, party and raid frames get an outline in the colour of a dispellable debuff (Unit frames > Indicators)."],
    } },
    { "1.182.0", "2026-12-19 15:00", L["Raid frames: auras that keep up, totems in a pile"], {
        L["The buff and debuff icons of the raid frames no longer freeze after a roster change or a member coming back from far away."],
        L["Shaman totems and group auras (Devotion Aura, Trueshot Aura...) can be piled into one small stack or hidden: Raid frames > Raid auras."],
    } },
    { "1.181.6", "2026-12-19 12:30", L["Dungeon tracker: dying no longer restarts the run"], {
        L["Running back in after a death keeps the run and its killed bosses; a reset dungeon is recognised by its creatures and starts a new run."],
    } },
    { "1.181.5", "2026-12-19 12:00", L["Advisor: quests ready, once"], {
        L["The \"Quest ready to turn in\" notification no longer fires again for every complete quest after a login or a /reload; a new Advisor option turns it off."],
    } },
    { "1.181.4", "2026-12-14 12:00", L["Fishing: no lure at 100 %"], {
        L["When you already catch 100 % in the zone without a lure, the fishing key, the lure buttons and the lure alert leave lures alone."],
    } },
    { "1.181.3", "2026-12-14 11:30", L["Fishing: the pole really equips"], {
        L["Equipping the pole and putting your weapons back did nothing: the game function used does not exist on Forever. Fixed."],
    } },
    { "1.181.2", "2026-12-14 11:00", L["Fishing: any pole, the best one"], {
        L["Every fishing pole is recognised; entering fishing mode or pressing the key takes the one with the biggest bonus from your bags, and your weapons come back afterwards."],
    } },
    { "1.181.1", "2026-12-14 10:30", L["Fishing: weapons back"], {
        L["Your weapons come back as you leave fishing mode, also after taking the pole by hand, and after a fight that started first."],
    } },
    { "1.181.0", "2026-12-14 10:00", L["Fishing: milestone cards"], {
        L["The angler's journal has 76 milestones in nine families, shown as cards with progress and the date they were reached; each new one pops a notification."],
        L["When you gain a fishing point, the panel's bar fills smoothly, glows and shows \"+1\"."],
    } },
    { "1.180.2", "2026-12-14 09:00", L["Fishing: skill points counted"], {
        L["The fishing session counts the skill points you gain again (the time to the next point follows)."],
    } },
    { "1.180.1", "2026-12-14 08:30", L["Fishing chat: cleaner"], {
        L["Fishing chat without a box: a thin bar in the channel colour, the name in class colour, the message in plain text; the input line stays hidden until Enter."],
    } },
    { "1.180.0", "2026-12-14 08:00", L["Fishing: simple chat"], {
        L["In fishing mode the game's chat fades out and a few clean lines show whispers, group, guild and say; Enter still answers."],
    } },
    { "1.179.3", "2026-12-14 07:00", L["Fishing: sound page, clearer session"], {
        L["Fishing sound has its own page: master, effects, music, ambience and voices volumes, sound turned on, error voices silenced, from the first cast or in fishing mode only."],
        L["Session stats: catches per hour, gold per hour with coin icons and skill points; hover a number to read what it means."],
    } },
    { "1.179.2", "2026-12-14 06:00", L["Fishing: catches counted, cast bar"], {
        L["Catches are read as soon as the loot is ready, and from the loot chat line when auto-loot was faster; each catch shows above the panel."],
        L["A thin cast bar under the fishing panel shows the time left on the bobber."],
    } },
    { "1.179.1", "2026-12-14 05:00", L["Fishing: one key, no double click"], {
        L["The double right-click is gone: fishing is on the key bound in Key Bindings > AddOns > TemperedWorks; the panel shows it, or where to bind it."],
    } },
    { "1.179.0", "2026-12-14 04:00", L["Angler's journal and lures"], {
        L["Angler's journal: every fish you caught, how many times, mastery, first and best zone, records, zones and milestones."],
        L["Fishing panel: the lure on your pole with its time left, your lures in one click, and a warning before it ends."],
    } },
    { "1.178.0", "2026-12-14 02:30", L["Fishing module"], {
        L["New Fishing module: the zone's threshold, your real catch chance and the fish of the place, learned from your own casts."],
        L["Fishing mode: on the first cast the interface fades out, the splash gets louder and a clean panel shows zone, clock, skill, fish and session."],
        L["One-button fishing: a key casts, hooks, equips the pole and applies lures."],
    } },
    { "1.177.0", "2026-12-14 01:30", L["Raid frames: role sort, no doubled frames"], {
        L["Raid frames: the party block no longer shows in a raid on top of your group's column."],
        L["New option: sort the raid frames by role, tanks first, then healers, then damage (on by default)."],
        L["Cyrillic and Asian player names no longer show as boxes on the raid frames, unit frames and nameplates."],
    } },
    { "1.176.3", "2026-12-14 00:45", L["Class resource only when useful"], {
        L["The Maelstrom Weapon row shows only while the buff is up; timer bars only while they run, in a fight, and only those your spec needs."],
        L["Cooldown bar: a recharging spell keeps its icon, with the countdown in the middle."],
    } },
    { "1.176.2", "2026-12-13 22:00", L["Raid frames tooltip placement"], {
        L["Raid frames: the member's tooltip now appears at the usual tooltip place; an option puts it back beside the frame, shows it only out of combat or hides it."],
    } },
    { "1.176.1", "2026-12-13 21:30", L["Guide widget fix"], {
        L["Hovering the guide card just after stopping a guide no longer raises an error."],
    } },
    { "1.176.0", "2026-12-13 21:00", L["Class kit: cooldowns, procs and animations for every class"], {
        L["New Class kit: cooldown bar, big proc icons, your debuffs on the target, timers, resource, forms, totems and reminders, made for each class."],
        L["Proc alerts: your class art on both sides of the screen while a big proc is up."],
        L["Clean animations everywhere (gallery: /tw anim); place the widgets with /tw class demo."],
    } },
    { "1.175.0", "2026-12-13 20:02", L["Damage meter rebuilt"], {
        L["As many meter windows as you want, each with its metric, its fights (current, overall, this instance, history) and its modes (solo, group, raid)."],
        L["Every look setting per window, resizable, scrolling, details on hover and a right-click menu."],
        L["A full combat recap: every fight, every metric, spells and deaths per player (/tw meter recap)."],
    } },
    { "1.174.0", "2026-12-14 00:15", L["Party and raid frames: auras, mouse shortcuts, small group"], {
        L["Party frames show buff and debuff icons beside them (Unit frames > Auras)."],
        L["Raid frames: right, middle and side clicks now cast your mouse shortcuts."],
        L["Raid frames get larger, thicker bars in a small group (5 members by default)."],
        L["Raid frames dim members in another zone, like the party frames."],
    } },
    { "1.173.3", "2026-12-13 23:45", L["Water Shield recognised"], {
        L["Forever's Water Shield (a rune spell) is now known to the buff reminder."],
    } },
    { "1.173.2", "2026-12-13 23:30", L["Water Shield found in the spell book"], {
        L["Its spell id differs on Forever: when no known id matches, the buff reminder looks it up by name in your spell book."],
    } },
    { "1.173.1", "2026-12-13 23:00", L["Shaman shield follows your spec"], {
        L["The buff reminder asks for Water Shield with a healer spec and Lightning Shield otherwise; each talent group can choose its own."],
    } },
    { "1.173.0", "2026-12-13 22:30", L["Each talent group, its own setup"], {
        L["Each talent group can have an equipment set and a layout preset, offered when you switch to it."],
        L["Talent route and shaman imbues follow the active group."],
        L["Visibility: conditions on your spec (healer, tank, damage) and on the active talent group."],
    } },
    { "1.172.1", "2026-12-13 21:30", L["Store your other spec's gear from the bag window"], {
        L["At the banker, a blue arrow button in the bag window's footer stores it; hover it for the list."],
    } },
    { "1.172.0", "2026-12-13 21:00", L["Your other spec, everywhere"], {
        L["Bag pieces your other talent group would wear get a blue arrow."],
        L["Item tooltips, quest rewards and loot rolls also show the gain for your other spec, against what it would wear."],
        L["At the bank, the Advisor offers to store your other spec's gear."],
    } },
    { "1.171.3", "2026-12-13 20:00", L["See what the vendor suggestion sells"], {
        L["Hovering the Sell suggestion lists the pieces it sells and those kept for your other spec."],
    } },
    { "1.171.2", "2026-12-13 19:30", L["Spec detection checked in game"], {
        L["Talent groups set to the old account focus go back to Automatic, so the detected spec is used."],
    } },
    { "1.171.1", "2026-12-13 19:00", L["Spec detection from the talent trees"], {
        L["Each talent group's spec is the tree where it has the most points."],
        L["Battlegrounds and arenas now switch gear judgement to PvP."],
    } },
    { "1.171.0", "2026-12-13 18:00", L["Dual spec: gear per talent group"], {
        L["New Specializations module: a name, a focus and Pawn scales for each talent group, with a main scale for PvE and one for PvP."],
        L["Gear is judged for the spec you play, in PvE or PvP (battlegrounds, arenas, War Mode)."],
        L["The vendor no longer offers the gear of your other spec, nor pieces of an equipment set."],
        L["/tw spec shows what the game says about each talent group."],
    } },
    { "1.170.0", "2026-12-12 12:00", L["Quest heat map on the map"], {
        L["Quest heat map on the world map, without any guide"],
        L["Option to outline each quest on its own, and the hover now follows the outline instead of the glow."],
        L["Option to outline the heat map areas on the world map, like the game's quest areas."],
        L["The heat map also shows on the minimap, and hovering the glow on the world map lists the quests of the area."],
        L["New button on the world map: left click for the heat map, right click to hide the game's blue quest areas. The heat map is more visible."],
    } },
    { "1.168.3", "2026-12-11 18:00", L["Bar tips and nameplate health text"], {
        L["Health, power and progress bars no longer show a white speck near their right end."],
        L["Empty status bars (absorb, cast) draw nothing."],
        L["The nameplate health text follows the bar without lag."],
    } },
    { "1.168.2", "2026-12-11 16:00", L["Quest progress: animation and reveal"], {
        L["The progress bars animate like the info messages, only when a count really goes up."],
        L["Lines appear one after the other, fading in while they slide down."],
        L["The background opacity of the progress window also covers its border."],
        L["The progress window stays up while you target a creature the quest asks for, and lingers a little after the target is lost or dies."],
    } },
    { "1.168.1", "2026-12-11 12:00", L["Current zone from map positions"], {
        L["A quest with a point on the map you are on now counts as the current zone, whatever header the quest log files it under (option in Quest tracker > Zone quests)."],
    } },
    { "1.168.0", "2026-12-11 11:00", L["Quest progress in the quest list"], {
        L["The progress bars can be drawn as a section of the quest tracker, below the dungeon section and above the quests, instead of a floating window."],
    } },
    { "1.167.1", "2026-12-11 02:00", L["Frames, buttons and bars refined"], {
        L["Windows and cards are see-through in the middle again: their dark fill is removed whatever its colour."],
        L["Buttons use the new brown button; the primary one is brighter."],
        L["Health and progress bars no longer show a mark at their ends."],
    } },
    { "1.167.0", "2026-12-10 19:55", L["Design rework: new frames, icons and fields"], {
        L["Windows, panels, buttons and fields have new textures. Buttons, fields and dropdowns are cut in three parts so their shape holds at any width."],
        L["Settings pages, modules and profession hubs use a new set of solid icons."],
        L["With an accent colour set, fields and buttons take that colour too."],
    } },
    { "1.166.1", "2026-12-10 19:11", L["Maelstrom Weapon in combat"], {
        L["The Maelstrom Weapon charges on your frame now follow in combat: the game itself fills the points."],
    } },
    { "1.166.0", "2026-12-10 18:55", L["Combo points on your frame"], {
        L["Rogues and druids in cat form get a row of combo points above or below their frame; shamans can show their Maelstrom Weapon charges there instead."],
        L["The druid mana bar sits at the left under the power bar, with settings for its alignment, width and thickness."],
    } },
    { "1.165.2", "2026-12-10 18:51", L["Raid frames: icons from the corner"], {
        L["Buff and debuff icons placed in a right corner now fill from the right edge, and those at the bottom grow upwards."],
    } },
    { "1.165.1", "2026-12-10 18:46", L["Unit frames editors follow your settings"], {
        L["The previews of the Editor and Raid frames pages now change as soon as you change a setting."],
    } },
    { "1.165.0", "2026-12-10 18:45", L["Raid frames join the unit frames"], {
        L["Raid frames are now part of Unit frames: switch them on under the frames list, and set them on the new Raid frames page. Your settings carry over."],
        L["The Raid frames page shows simulated members (5, 10 or 20) that follow your size, layout, content and aura settings as you change them."],
    } },
    { "1.164.0", "2026-12-10 18:35", L["Unit frames: editor and new settings pages"], {
        L["The unit frames settings are split into pages: Editor, Indicators, Auras, Party range and Game frames."],
        L["The Editor page shows a simulated player and target frame that change as you set size, portrait, bars and texts; buttons try a lower health, an elite or rare target, cat form and a cast."],
    } },
    { "1.163.0", "2026-12-10 18:30", L["Raid frames: buffs and debuffs"], {
        L["Each raid frame shows buff and debuff icons, kept up to date by the game in combat and in instances."],
        L["Raid frames > Auras: choose which buffs (yours, for the raid, all) and debuffs (the ones you can dispel, all), where each row sits, how many and how big."],
    } },
    { "1.162.1", "2026-12-10 18:20", L["Druid mana inside the player frame"], {
        L["In bear or cat form, the druid mana bar now sits inside your frame, right under the rage or energy bar."],
    } },
    { "1.162.0", "2026-12-10 00:50", L["Zone guide"], {
        L["Advisor > Leveling > Zones or Quests: unfold a zone and start its guide. Every quest of the zone in one route, in the Guides widget."],
        L["The lowest levels first, unless another quest is on the way; the plan follows your level as you hand quests in."],
        L["Quests not worth their trip (XP for the distance) are left out, unless they open a quest that is."],
    } },
    { "1.161.1", "2026-12-10 00:40", L["What's new is up to date"], {
        L["This window lists again every release since 1.135.0 (it had stopped at 1.134.0)."],
    } },
    { "1.161.0", "2026-12-10 00:07", L["Talent routes: take the next point"], {
        L["A Take the next point button under the routes panel stages the next point of the route, like a click on the talent; Shift + click takes every point you can spend now. Apply changes still learns them."],
    } },
    { "1.160.1", "2026-12-10 00:07", L["Talent routes: readable panel"], {
        L["The list of the routes panel no longer hides under its status line in French, and the upcoming talents get a steady gold outline."],
    } },
    { "1.160.0", "2026-12-09 23:52", L["Talent routes"], {
        L["New module: profiles of talent points in order. The next points to spend glow on the game's talent tree with their number, points off the route are tinted red."],
        L["A panel beside the talent window creates the routes (empty or from your current talents), edits them by clicking the talents, and shares them as a text to export and import."],
    } },
    { "1.159.0", "2026-12-09 22:39", L["Unit frames: druid mana in forms"], {
        L["Druids: in bear or cat form a thin mana bar shows under the player frame (option, on by default)."],
    } },
    { "1.158.0", "2026-12-09 22:30", L["Boss list: quests inside the instance"], {
        L["Under the bosses in the quest tracker: the quests to take and to hand in inside the instance, ticked off during the run (needs Questie)."],
    } },
    { "1.157.3", "2026-12-09 22:21", L["Settings: Pawn scales"], {
        L["A scale imported in Pawn during the session now shows in the Pawn scales page without a reload."],
    } },
    { "1.157.2", "2026-12-09 21:34", L["Boss list: the dungeon's quests"], {
        L["The dungeon's quests stay in the tracker even when the quest log files them under another header."],
    } },
    { "1.157.1", "2026-12-09 20:55", L["Bags: compact keyring"], {
        L["The Keys section shows only the keys you hold and one free slot."],
    } },
    { "1.157.0", "2026-12-09 20:55", L["Bags: the keyring"], {
        L["A key button in the bag window adds a Keys section with the keyring, in every layout."],
        L["The bank no longer reads the keyring as its own slots."],
    } },
    { "1.156.1", "2026-12-09 20:48", L["Unit frames: members far away"], {
        L["A party member in another zone is shown out of range straight away."],
    } },
    { "1.156.0", "2026-12-09 20:46", L["Dungeon guide: recap and target marker"], {
        L["Walking into the dungeon, a toast lists what to do there, trash first then boss by boss; the same list on the way out."],
        L["The creature the current step asks for gets a bigger green marker on its nameplate."],
    } },
    { "1.155.0", "2026-12-09 20:46", L["Dungeon guide: inside the dungeon"], {
        L["One step per objective inside the dungeon, in boss order, with the kill counter and the target button."],
        L["Loot reminders: a quest item left in the loot, or a boss not looted that drops an item you need."],
    } },
    { "1.154.2", "2026-12-09 20:46", L["Dungeon guide: quests first"], {
        L["The guide picks up every quest it can before sending you to any objective."],
    } },
    { "1.154.1", "2026-12-09 01:49", L["One Guides module"], {
        L["The profession and dungeon guides are one Guides module and share one widget; a button switches between them when both run."],
    } },
    { "1.154.0", "2026-12-09 01:04", L["Journal: dungeon guide"], {
        L["New Guide button on a dungeon: a step-by-step order for its quests (take, objectives, the dungeon, hand-ins) with waypoints, progress and a target button."],
        L["The Quests tab follows prerequisite chains, and a button leads you to the dungeon's entrance."],
    } },
    { "1.153.0", "2026-12-08 23:56", L["Automatic route: real cast times"], {
        L["The route counts each recipe's own cast time instead of a flat guess."],
    } },
    { "1.152.3", "2026-12-08 23:56", L["Guide: craft step icon"], {
        L["A craft step shows the icon of the item it makes."],
    } },
    { "1.152.2", "2026-12-08 23:56", L["Guide: learning a recipe item"], {
        L["Learning a recipe from its item no longer triggers a blocked action; the bank step lists what to take out."],
    } },
    { "1.152.1", "2026-12-08 23:56", L["Guide: card click"], {
        L["The guide card's click also works with the key-down option of the game."],
    } },
    { "1.152.0", "2026-12-08 23:56", L["Guide: craft from the card"], {
        L["On a craft step, the card opens the profession out of sight and crafts the number asked."],
    } },
    { "1.151.1", "2026-12-08 23:56", L["Guide: purchases at the auction house"], {
        L["The purchase click opens the Shopping list tab of the auction house."],
    } },
    { "1.151.0", "2026-12-08 23:56", L["Automatic route: crafting time"], {
        L["Crafting time now has a value (setting): no more routes asking for a hundred crafts to save a few coppers."],
    } },
    { "1.150.0", "2026-12-08 23:56", L["Guide: bank step and step list"], {
        L["A step reminds you to take your materials out of the bank."],
        L["A new button lists every step of the guide; click one to jump to it."],
    } },
    { "1.149.0", "2026-12-08 23:56", L["Guide: buying modes and mail"], {
        L["Buying mode option: buy per recipe, per stage or for the whole route at once."],
        L["A Collect your mail step after auction purchases, with the nearest mailbox on the map."],
    } },
    { "1.148.0", "2026-12-08 23:56", L["Guide: nearest vendors"], {
        L["The guide reads every vendor of an item from Questie and picks the nearest one."],
        L["Auction purchases on their way by mail already count for the guide."],
    } },
    { "1.147.0", "2026-12-08 23:56", L["Guide: auction house and clickable card"], {
        L["Reagents no vendor sells are bought at the auction house; a vendor is used only when it is cheaper."],
        L["The guide card is a button: it crafts, buys, learns or targets the NPC depending on the step."],
    } },
    { "1.146.1", "2026-12-08 23:56", L["Pattern row wording"], {
        L["Pattern rows no longer repeat the word Pattern."],
    } },
    { "1.146.0", "2026-12-08 23:56", L["Route window: what to learn"], {
        L["The route lists the ranks, trainer recipes, patterns and quest recipes to learn, and their price joins the cost."],
    } },
    { "1.145.0", "2026-12-08 23:56", L["Routes: better skill-up estimate"], {
        L["Skill-up chances follow the usual model: fewer crafts per route."],
        L["Resale counts only what a vendor pays, and the guide adds a step to train the next rank."],
    } },
    { "1.144.0", "2026-12-08 23:56", L["Automatic route: quests and cooldowns"], {
        L["Recipes taught by a quest and recipe cooldowns now come from the game's data."],
    } },
    { "1.143.0", "2026-12-08 23:56", L["Automatic route: resale"], {
        L["Resale value drops with the quantity, and materials the route makes itself are priced from their own reagents."],
    } },
    { "1.142.0", "2026-12-08 23:56", L["Automatic route: tools and quantity prices"], {
        L["The tools a recipe needs are priced once, free when you already have them."],
        L["Prices rise with the quantity the route needs (option)."],
    } },
    { "1.141.0", "2026-12-08 23:56", L["Automatic route: reputation"], {
        L["Recipes needing more reputation than you have are left out; cooldowns seen in game are remembered."],
    } },
    { "1.140.0", "2026-12-08 23:56", L["Automatic route: green recipes and trips"], {
        L["Option to avoid green recipes; short switches between two recipes are folded together."],
        L["With Shortest Path Forever, trips to trainers are measured and the guide picks the quickest NPC to reach."],
    } },
    { "1.139.0", "2026-12-08 19:20", L["Performance"], {
        L["Lighter visibility, buttons and auras updates: about a third less CPU for the whole addon."],
    } },
    { "1.138.1", "2026-12-08 19:01", L["API scan"], {
        L["/tw apiscan also checks every name the addon uses."],
    } },
    { "1.138.0", "2026-12-08 19:01", L["API scan"], {
        L["New developer command /tw apiscan: lists what this client exposes to addons."],
    } },
    { "1.137.2", "2026-12-08 02:47", L["Back to the original textures"], {
        L["The test art of 1.137.1 is removed; the Hub keeps its split Heritage layout."],
    } },
    { "1.137.1", "2026-12-08 02:34", L["Hub: Heritage layout"], {
        L["Crafting profession cards are split: general XP on the left, Heritage points on the right."],
    } },
    { "1.137.0", "2026-12-08 01:31", L["Heritage points in the Hub"], {
        L["Crafting professions show three stars (skill 150, 225, 300) lit as you pass each one."],
    } },
    { "1.136.2", "2026-12-08 01:31", L["Raid opening time"], {
        L["Raids not out yet show their opening date and time in your time zone."],
    } },
    { "1.136.1", "2026-12-08 01:31", L["Banner gradients"], {
        L["The dungeon picture fades into the window under the title and the portraits."],
    } },
    { "1.136.0", "2026-12-08 01:31", L["Dungeon pictures in the Journal"], {
        L["The banner of a dungeon in the Journal shows its picture."],
    } },
    { "1.135.1", "2026-12-08 01:31", L["Home: to-do list on hover"], {
        L["Hovering a Spelunker panel lists every dungeon still to do."],
    } },
    { "1.135.0", "2026-12-08 01:31", L["Journal home redesign"], {
        L["Home: Heritage progress, a road of milestones, one panel per challenge and achievements as badges."],
    } },
    { "1.134.0", "2026-12-08 12:00", L["Journal home page and Onyxia guide"], {
        L["The Journal opens on a Home page: Heritage points, the Spelunker challenges, dungeon and quest statistics and 16 achievements."],
        L["Raids lists only the raids that are out: Onyxia's Lair, Hyjal Summit and Barrow Deeps."],
        L["New Guides page with the Onyxia's Lair attunement and the state of every quest."],
    } },
    { "1.131.1", "2026-12-08 01:00", L["Sidebar names"], {
        L["The two cooldown modules get shorter French names that are no longer cut in the sidebar."],
    } },
    { "1.131.0", "2026-12-08 00:00", L["Settings: four more modules merged"], {
        L["Tooltips now includes the price lines and the farm hints, Class trainer the spell book tab and skin, Navigation the flight timer: one page each, a switch per part, your choices carried over."],
        L["Shorter sidebar names, the Advisor first in its group, and distinct names for the two cooldown modules."],
    } },
    { "1.130.0", "2026-12-07 23:00", L["Settings: clearer groups, one auction house module"], {
        L["Settings: a new Advisor and guides group, Interface renamed Appearance, and Simple mode by default on a new account."],
        L["The three auction house modules are now one, Auction house, with a switch for each tab or panel; your choices carry over."],
    } },
    { "1.129.0", "2026-12-07 22:00", L["Journal: grouped lists, lighter tabs"], {
        L["Journal tab: instances grouped by level band with a quest progress bar and your current instance pinned on top, quests grouped by status with their XP and a foldable Done group, and lighter sub-tabs."],
    } },
    { "1.128.0", "2026-12-07 21:00", L["Journal: banner, boss cards, upgrades"], {
        L["Journal tab: an instance banner (bosses killed, quests done, upgrades, a portrait per boss), boss cards with their four best pieces, and the gain shown on loot that beats what you wear. The Advisor tabs no longer touch."],
    } },
    { "1.127.0", "2026-12-07 20:00", L["Advisor: Journal tab"], {
        L["The dungeon and raid journal is now a tab of the Advisor window: instances, bosses, loot and quests as before, opened by /tw journal, /tj and the key binding."],
    } },
    { "1.126.1", "2026-12-07 19:00", L["Leveling recap: quests in progress, XP left, next zone"], {
        L["Leveling Recap: only your quests in progress here with their XP and their share of the level, the XP left to earn in the zone (every quest, taken or not), and the next zone to quest in (two when their levels are close)."],
    } },
    { "1.126.0", "2026-12-07 18:00", L["Leveling: recap"], {
        L["Leveling tab: Now becomes Recap: your portrait in a round XP gauge, your level, the zone you are in with its quests (in log, available, next) and the zones and dungeons to go to."],
    } },
    { "1.125.0", "2026-12-07 17:00", L["Cleanup after the Advisor integration"], {
        L["The old Guide window is gone: the guide opens the Quests sub-tab of the Advisor. The gear lists lost their unused compare panel, and a dozen unused functions were removed."],
    } },
    { "1.124.1", "2026-12-07 16:00", L["Leveling quests: zones outside your level"], {
        L["Quests tab: a tick shows every zone of the world (by level) instead of only those of your level, to follow your progress everywhere. Also in the Guide settings."],
    } },
    { "1.124.0", "2026-12-07 15:00", L["Leveling: quests by zone"], {
        L["Leveling tab: a Quests sub-tab with the zones of your level and, for each, the quests available, next, upcoming, in your log and done (from Questie, as in the old Guide). Click a zone to unfold its quests."],
    } },
    { "1.123.0", "2026-12-07 14:00", L["Advisor: Recap page"], {
        L["Equipment tab: a menu on the left (Recap, Upgrade > Quests / Dungeons, Guide > Set 0.5) and a real Recap page: your character in 3D with every worn piece, what to upgrade, quest rewards and the Tier 0.5 progress."],
    } },
    { "1.122.0", "2026-12-07 13:00", L["Advisor: gear in the Equipment tab"], {
        L["The Gear window is gone: its views (recap, quest and dungeon upgrades) are now in the Advisor's Equipment tab, with the Tier 0.5 guide under Guide."],
    } },
    { "1.121.1", "2026-12-07 12:00", L["Equipment: hoverable items"], {
        L["Equipment rewards: hovering a piece name shows the item tooltip."],
    } },
    { "1.121.0", "2026-12-07 11:00", L["Advisor: Equipment tab"], {
        L["Advisor window: an Equipment tab with the Tier 0.5 questline: quest chain with your progress, materials with your bag counts, rewards by class and spec, tips."],
    } },
    { "1.120.1", "2026-12-07 10:00", L["Engineering guide route complete"], {
        L["The Engineering guide route now goes up to skill 300."],
    } },
    { "1.120.0", "2026-12-07 09:00", L["Guide routes in the profession window"], {
        L["Profession window: a fixed Guide route for each crafting profession, always first in the route list, that cannot be edited or deleted."],
    } },
    { "1.119.1", "2026-12-07 08:00", L["Guides: items from the game"], {
        L["Professions and Leveling guides: item names come from the game (localized, quality colour) via the item id, with tooltips on the route cards."],
    } },
    { "1.119.0", "2026-12-07 07:00", L["Advisor: professions guide"], {
        L["Advisor window: a Professions tab with a guide for each of the twelve professions: overview, route by skill bracket with materials, tips and FAQ."],
    } },
    { "1.118.1", "2026-12-07 06:00", L["Home: layout fixes"], {
        L["Home tab: a shorter zone list in Where to go, and the crates button back inside its card."],
    } },
    { "1.118.0", "2026-12-07 05:00", L["Advisor: home tab"], {
        L["Advisor window: a Home tab replaces Suggestions: your character in 3D, where to go, your progress, the crates in your bags and the top suggestions."],
    } },
    { "1.117.1", "2026-12-07 04:00", L["Advisor: fewer tabs"], {
        L["Advisor window: the Crafts and Selling tabs are removed; Suggestions, Leveling and Crates remain."],
    } },
    { "1.117.0", "2026-12-07 03:00", L["Advisor: leveling guide"], {
        L["Advisor window, Leveling tab: five sub-tabs (now, zones, dungeons, experience, tips) with the route by level, the quest XP of every dungeon from 13 to 60, the bonuses and a FAQ."],
    } },
    { "1.116.1", "2026-12-07 02:00", L["Crates: learned recipes"], {
        L["Crates, Rewards tab: the recipes you already know are checked and dimmed, and each profession counts them."],
    } },
    { "1.116.0", "2026-12-07 01:00", L["Advisor: waylaid crates"], {
        L["Advisor window: a Crates tab with the cheapest lot to fill each waylaid crate and the cost per favor, plus a Performance Bonus setting."],
    } },
    { "1.112.0", "2026-12-07 00:00", L["Info messages: custom sounds"], {
        L["Info messages: more game sounds, and a custom sound per message type (a SoundKit id, a file id or a path to your own sound file) with a listen button."],
    } },
    { "1.111.0", "2026-12-06 23:30", L["Info messages: animation per type"], {
        L["Info messages: new appearance animations (slide from either side, drop, rise, pop) that each type of message can set on its own."],
    } },
    { "1.110.0", "2026-12-06 23:00", L["Info messages: font per type"], {
        L["Info messages: each type of message can have its own font, text size and outline."],
    } },
    { "1.109.1", "2026-12-06 22:00", L["Info messages: ignored errors"], {
        L["Info messages: a list of common errors to ignore (ticked by default) and custom words, in a modal; no flash behind error rows."],
    } },
    { "1.109.0", "2026-12-06 21:00", L["Info messages: red errors"], {
        L["Info messages: the game's red error lines can be shown here too, with a repeat counter, a filter, colour and sound."],
    } },
    { "1.108.1", "2026-12-06 20:30", L["Info messages: sound picker"], {
        L["Info messages: a sound picker that lets you listen before choosing."],
    } },
    { "1.108.0", "2026-12-06 20:00", L["Info messages: sounds per type"], {
        L["Info messages: pick a game sound for each type of message and for a completed objective."],
    } },
    { "1.107.0", "2026-12-06 19:00", L["Info messages: colours per type"], {
        L["Info messages: choose a colour for each type of message and for a completed objective."],
    } },
    { "1.106.1", "2026-12-06 18:00", L["Info messages: look and bar animation"], {
        L["Info messages: background opacity, width, font, text size and outline settings."],
        L["Quest bars ease to their value with sparks at the tip, and turn from gold to green when the objective is done."],
    } },
    { "1.106.0", "2026-12-06 17:00", L["Info messages: yellow text in rows"], {
        L["Info messages: the game's yellow text (quest progress, skill-ups, spells learned...) becomes rows with icons, progress bars and animations in a movable widget (off by default)."],
    } },
    { "1.105.0", "2026-12-06 15:39", L["In-game changelog"], {
        L["/tw changelog opens this window; a notification offers it once after each update."],
    } },
    { "1.104.0", "2026-12-06", L["Action bars: faded sweep"], {
        L["Buttons: the recharge sweep takes the shape of the faded icon edge (option \"Sweep follows the edge\", on by default)."],
    } },
    { "1.103.1", "2026-12-06 15:08", L["Action bars: faded icon edges, states, cooldown look, design presets"], {
        L["Buttons: \"Icon edge\" fades the spell texture itself; each bar can override the global choice."],
        L["Buttons: a faint slot shows on every button while the cursor holds a spell, item or macro."],
        L["Buttons: coloured glow for the proc, equipped and active states."],
        L["Cooldowns: font, text colour per tier, anchor, sweep and bright edge settings."],
        L["Design presets: five built-in looks and your own, for Buttons and Cooldowns."],
    } },
    { "1.98.3", "2026-12-06 12:35", L["Bags: right-click"], {
        L["Item slots handle left and right clicks themselves (right-click: use, equip, sell at a vendor)."],
    } },
    { "1.98.2", "2026-12-06 12:24", L["Bags: extra button filter"], {
        L["The extra button only offers items of a quest in the log; finished quests hide their item."],
        L["Quest starters only while usable; new options: starters, tracked quests only, hide what the tracker shows."],
    } },
    { "1.98.1", "2026-12-06 11:55", L["Bags: first toggle after a reload"], {
        L["The first press of the bag key after a reload no longer does nothing."],
    } },
    { "1.98.0", "2026-12-06 11:50", L["Bags: audit against Bagnon"], {
        L["Item slots use the game's own template: a spell waiting for a target can now be cast on a bag item."],
        L["Fewer rebuilds, slots created before combat, the game's item tooltip, new-item glow and junk icon."],
        L["Bank: live at the banker, and the bags of every character are remembered."],
        L["Sort merges partial stacks first; search also matches item type and subtype."],
    } },
    { "1.97.1", "2026-12-06 03:48", L["Chat: Up/Down recall in Lua"], {} },
    { "1.97.0", "2026-12-06 03:46", L["Navigation: route on the world map and the minimap"], {} },
    { "1.95.4", "2026-12-06 03:46", L["Purchase dialog: protected call fix"], {} },
    { "1.95.3", "2026-12-06 03:46", L["Purchase dialog stuck on Searching"], {} },
    { "1.96.2", "2026-12-06 02:59", L["Journal: quest start on the map and in TomTom"], {} },
    { "1.96.1", "2026-12-06 01:23", L["Unit frame plate: no ghost behind the portrait"], {} },
    { "1.96.0", "2026-12-06 01:14", L["Painted dragon on unit frames"], {} },
    { "1.95.2", "2026-12-05 23:27", L["Price scan: profitable items only"], {} },
    { "1.95.1", "2026-12-05 23:27", L["Faster price scan"], {} },
    { "1.95.0", "2026-12-05 23:27", L["Sell list: price scan"], {} },
    { "1.94.1", "2026-12-05 23:27", L["Auction tabs stand out"], {} },
    { "1.94.0", "2026-12-05 23:27", L["Shopping list: purchase dialog"], {} },
    { "1.93.0", "2026-12-05 23:27", L["Sell list: alphabetical, sale dialog"], {} },
    { "1.92.4", "2026-12-05 23:27", L["Sell list: Check fix"], {} },
    { "1.92.3", "2026-12-05 23:27", L["Sell list loader"], {} },
    { "1.92.2", "2026-12-05 23:27", L["Sell list lag"], {} },
    { "1.92.1", "2026-12-05 23:27", L["Sell list: every item, bag categories"], {} },
    { "1.89.0", "2026-12-05 18:19", L["Auction house sell list"], {} },
    { "1.88.0", "2026-12-05 18:18", L["Auction house free search"], {} },
    { "1.87.0", "2026-12-05 18:16", L["Price tooltips, sale panel vs usual price"], {} },
    { "1.86.0", "2026-12-05 18:15", L["Auction house quick sale"], {} },
    { "1.85.3", "2026-12-05 17:28", L["Cast bars: the game's bar on interrupts"], {} },
    { "1.85.2", "2026-12-05 17:22", L["Cast bars: movable"], {} },
    { "1.85.1", "2026-12-05 17:02", L["Cast bars: colour and the game's bar"], {} },
    { "1.85.0", "2026-12-05 16:16", L["Cast bars"], {} },
    { "1.84.1", "2026-12-05 16:13", L["Cooldowns: secret values"], {} },
    { "1.84.0", "2026-12-05 16:12", L["Action buttons look"], {} },
    { "1.83.0", "2026-12-05 16:08", L["Cooldown numbers on action buttons"], {} },
    { "1.82.0", "2026-12-05 16:07", L["Duplicate addon detector"], {} },
    { "1.81.0", "2026-12-05 16:04", L["Farm pins on the world map"], {} },
    { "1.80.0", "2026-12-05 16:00", L["Farm tooltips"], {} },
    { "1.79.0", "2026-12-05 15:53", L["Advisor: a better zone for your level"], {} },
    { "1.78.0", "2026-12-05 15:05", L["Advisor: where to turn quests in"], {} },
    { "1.76.0", "2026-12-05 02:05", L["Nameplate aura style"], {} },
    { "1.75.1", "2026-12-05 01:50", L["Nameplate auras"], {} },
    { "1.75.0", "2026-12-05 01:11", L["Class trainer"], {} },
    { "1.73.0", "2026-12-04 23:20", L["Food and drink: two fixed slots"], {} },
    { "1.72.0", "2026-12-04 23:20", L["Gathering guide as cards, loot tab for crafting professions"], {} },
    { "1.71.4", "2026-12-04 22:21", L["Escape closes the profession window again"], {} },
    { "1.71.3", "2026-12-04 22:14", L["Profession window: the keyboard goes back to the game"], {} },
    { "1.71.2", "2026-12-04 22:06", L["Guide widget: buttons on both sides, chapter-style navigation"], {} },
    { "1.71.0", "2026-12-04 22:04", L["Guide widget: free dragging, icons"], {} },
    { "1.70.2", "2026-12-04 22:04", L["Guide button in the route view"], {} },
    { "1.70.1", "2026-12-04 21:57", L["Materials list makes what is cheaper to make; resale never counts what you use"], {} },
    { "1.70.0", "2026-12-04 21:57", L["Routes and guides use materials the profession makes itself"], {} },
    { "1.69.2", "2026-12-04 21:57", L["Hub banner colours"], {} },
    { "1.69.2", "2026-12-04 21:57", L["Auto route dialog: no overlapping texts"], {} },
    { "1.69.1", "2026-12-04 21:31", L["Route view: no overlapping texts"], {} },
    { "1.69.1", "2026-12-04 21:31", L["Abandon a profession from the hub"], {} },
    { "1.69.0", "2026-12-04 21:31", L["Profession guide"], {} },
    { "1.68.3", "2026-12-04 21:13", L["One line per NPC in \"Where to get it\""], {} },
    { "1.68.2", "2026-12-04 21:11", L["Fix: vendors were never recorded"], {} },
    { "1.68.1", "2026-12-04 21:11", L["Vendor scan diagnostic"], {} },
    { "1.68.0", "2026-12-04 20:53", L["In-game scanner feeds the Data Hub"], {} },
    { "1.67.0", "2026-12-04 20:43", L["Verified / not confirmed sources"], {} },
    { "1.66.2", "2026-12-04 20:40", L["Shipped sources carry the NPC id"], {} },
    { "1.66.1", "2026-12-04 20:40", L["Sources diagnostic"], {} },
    { "1.66.0", "2026-12-04 20:26", L["Recipe sources from the Data Hub"], {} },
    { "1.64.0", "2026-12-04 18:48", L["Mage portals menu rework"], {} },
    { "1.63.0", "2026-12-04 03:06", L["Craft cooldowns widget: fade and glow"], {} },
    { "1.62.1", "2026-12-04 03:06", L["Craft cooldowns: the \"shortest tracked\" setting now applies to what is already saved"], {} },
    { "1.62.0", "2026-12-04 03:06", L["Profitability tab"], {} },
    { "1.61.0", "2026-12-04 03:06", L["Craft cooldowns widget"], {} },
    { "1.60.0", "2026-12-04 01:43", L["Auction house shopping list: a cheaper vendor refuses the purchase"], {} },
    { "1.59.0", "2026-12-04 01:43", L["Auto route: lowest real cost by default"], {} },
    { "1.58.0", "2026-12-04 01:43", L["Trainers: shipped base + live aggregation"], {} },
    { "1.57.0", "2026-12-04 01:43", L["Recipe sources from QuestieDB"], {} },
    { "1.56.0", "2026-12-04 01:43", L["Several routes per profession, auto route"], {} },
    { "1.55.0", "2026-12-04 01:43", L["One-click profession opening, frame dump"], {} },
    { "1.54.2", "2026-12-03 23:19", L["Visibility: Lua error in combat"], {} },
    { "1.54.1", "2026-12-03 23:19", L["Power bar \"only with a resource\" fix"], {} },
    { "1.54.0", "2026-12-03 23:19", L["Tapped monsters on nameplates"], {} },
    { "1.53.1", "2026-12-03 23:19", L["Nameplate power bar visibility"], {} },
    { "1.53.0", "2026-12-03 23:19", L["Quest marker on nameplates"], {} },
    { "1.52.0", "2026-12-03 23:19", L["HUD editor inspector"], {} },
    { "1.51.0", "2026-12-03 23:19", L["Nameplates rewrite and simulated editor"], {} },
    { "1.50.0", "2026-12-03 22:39", L["Cooldown Manager in Skin panels"], {} },
    { "1.49.0", "2026-12-03 22:30", L["Game's dragon on unit frames"], {} },
    { "1.48.0", "2026-12-03 22:24", L["Mana text on unit frames"], {} },
    { "1.47.0", "2026-12-03 22:22", L["Quests to turn in"], {} },
    { "1.46.1", "2026-12-03 22:22", L["Minimap hearthstone button fixes"], {} },
    { "1.46.0", "2026-12-03 01:11", L["Accent colour"], {} },
    { "1.45.0", "2026-12-03 01:11", L["Visibility rules: tokens, gallery, frame picker"], {} },
    { "1.44.0", "2026-12-03 00:13", L["Visibility rules as cards"], {} },
    { "1.43.0", "2026-12-03 01:11", L["Skin panels by drag and drop"], {} },
    { "1.42.0", "2026-12-03 01:11", L["Information bar blocks by drag and drop"], {} },
    { "1.41.1", "2026-12-03 01:11", L["Settings sidebar groups"], {} },
    { "1.44.0", "2026-12-03 00:13", L["Minimap module, with the clock as a sub-module"], {} },
    { "1.39.0", "2026-12-02 23:32", L["TomTom arrow skin"], {} },
    { "1.38.0", "2026-12-02 23:32", L["Gear reads our own journal"], {} },
    { "1.37.10", "2026-12-02 21:05", L["Journal: no jump when an instance is picked"], {} },
    { "1.37.9", "2026-12-02 21:05", L["Journal: mark on future content"], {} },
    { "1.37.8", "2026-12-02 21:05", L["Journal: the \"without data\" box under the search field"], {} },
    { "1.37.7", "2026-12-02 21:05", L["Journal: future content hidden by default"], {} },
    { "1.37.6", "2026-12-02 21:05", L["Journal: the eight max-level instances without a level"], {} },
    { "1.37.5", "2026-12-02 21:05", L["Journal: the Group Finder's level ranges (C_LFGList)"], {} },
    { "1.37.4", "2026-12-02 21:05", L["Journal: Group Finder range, not a single level"], {} },
    { "1.37.3", "2026-12-02 21:05", L["Journal: instance levels from the Group Finder"], {} },
    { "1.37.2", "2026-12-02 21:05", L["Journal: estimated levels, Forget button"], {} },
    { "1.37.1", "2026-12-02 21:05", L["Journal: loot of 34 instances"], {} },
    { "1.37.0", "2026-12-02 21:05", L["Journal: boss levels and portraits"], {} },
    { "1.36.0", "2026-12-02 21:05", L["Journal: import loot in game"], {} },
    { "1.35.0", "2026-12-02 21:05", L["Journal, batch 3: loot"], {} },
    { "1.34.2", "2026-12-02 21:05", L["Journal opens on an instance"], {} },
    { "1.34.1", "2026-12-02 21:05", L["Journal: quest progress bar, layout fixes"], {} },
    { "1.34.0", "2026-12-02 21:05", L["Journal, batch 2: quests from Questie"], {} },
    { "1.33.0", "2026-12-02 21:05", L["Journal, batch 1: instances and bosses"], {} },
    { "1.32.3", "2026-12-02 21:05", L["Two more small allocators"], {} },
    { "1.32.2", "2026-12-02 21:05", L["Less garbage at rest"], {} },
    { "1.32.1", "2026-12-02 21:05", L["Profiler counts allocations"], {} },
    { "1.32.0", "2026-12-02 21:05", L["Memory audit"], {} },
    { "1.31.0", "2026-12-02 21:05", L["Group rolls: finishing touches"], {} },
    { "1.30.0", "2026-12-02 00:01", L["Raid frames on secure group headers"], {} },
    { "1.29.0", "2026-12-01 23:57", L["Group rolls: columns, d20, style"], {} },
    { "1.28.1", "2026-12-01 23:48", L["Cast bar text"], {} },
    { "1.28.0", "2026-12-01 23:46", L["Group rolls: real data, end animation"], {} },
    { "1.27.1", "2026-12-01 22:58", L["Auras in instance combat, nameplate auras, mana colour, secret-safe flags"], {} },
    { "1.27.0", "2026-12-01 22:58", L["Tracker"], {} },
    { "1.26.0", "2026-12-01 22:25", L["Raid frames, group roles, PvP state, range"], {} },
    { "1.25.0", "2026-12-01 22:25", L["Nameplates"], {} },
    { "1.24.0", "2026-12-01 22:08", L["Chat: richer links, tabs, search, saved layout"], {} },
    { "1.23.1", "2026-12-01 22:03", L["Quest links in chat"], {} },
    { "1.23.0", "2026-12-01 22:03", L["Unit frames: party"], {} },
    { "1.22.0", "2026-12-01 21:37", L["Unit frames: focus, pet, target of target, cast bar"], {} },
    { "1.21.1", "2026-12-01 02:50", L["Unit frames: clicks, resting, stacking"], {} },
    { "1.21.0", "2026-12-01 02:39", L["Unit frames (player and target)"], {} },
    { "1.20.1", "2026-12-01 02:05", L["Unit frame probe"], {} },
    { "1.20.0", "2026-12-01 01:54", L["Advisor"], {} },
    { "1.19.1", "2026-12-01 01:24", L["Edit Mode layouts in presets"], {} },
    { "1.19.0", "2026-12-01 00:49", L["Presets and first-run assistant"], {} },
    { "1.18.0", "2026-12-01 00:39", L["Settings and layout"], {} },
    { "1.17.0", "2026-12-01 00:27", L["Diagnostics"], {} },
    { "1.15.0", "2026-12-01 00:21", L["Dungeon tracker"], {} },
    { "1.14.0", "2026-12-01 00:21", L["Comfort"], {} },
    { "1.13.0", "2026-12-01 00:21", L["Meters"], {} },
    { "1.12.0", "2026-12-01 00:21", L["Buff reminder"], {} },
    { "1.11.0", "2026-12-01 00:21", L["Chat"], {} },
    { "1.1.0", "2026-12-01 00:21", L["Bags"], {} },
    { "1.0.0", "2026-12-01 00:21", L["Craftwright becomes TemperedWorks"], {} },
}
