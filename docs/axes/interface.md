---
title: Axe - Customisation de l'interface
type: note
tags:
- axe
- interface
permalink: temperedworks/axes/interface
---

# Customisation de l'interface

Principe : habiller ou remplacer les cadres Blizzard **sans les deplacer quand c'est possible**, deux themes (Forge dore / Acier), tout optionnel (modules desactives par defaut). Detail technique : [[projet/architecture]].

| Module (fichier) | Role |
|---|---|
| Theme (`UI/Theme.lua`) | deux themes `forge`/`steel`, couleur d'accent par classe (`/tw accent`), opacite de fenetre |
| Skin (`Modules/Skin.lua`) | panneaux derriere barres d'action, chat, cadres d'unite ; barres A/B/C partageant un fond |
| InfoBar (`InfoBar.lua`) | barre pleine largeur haut/bas : sacs, micro-menu en icones, argent, horloge... (clics = macros `/click` securisees) |
| Minimap (`Minimap.lua`, `MinimapClock.lua`) | anneau, sac a boutons d'addons, pistage, badge jour/nuit, horloge |
| Tooltip (`Tooltip.lua`) | infobulles restylees (bordure par qualite/classe) ; parties Prix et Farm |
| Chat (`Chat.lua`) | chat plus calme, historique Haut/Bas recode (le client ne le fait pas) |
| Buttons, BarStyles (`Buttons.lua`, `BarStyles.lua`) | noms de touches courts, bords fondus (6 formes), lueurs ; presets de style de barres |
| Auras (`Auras.lua`) | style des icones de buffs/debuffs du jeu (jamais deplacees) |
| Cooldowns (`Cooldowns.lua`) | nombres de recharge sur boutons (comme OmniCC) |
| Visibility (`Visibility.lua`) | fondu d'elements selon regles (combat, cible, repos...) |
| Notices (`Notices.lua`) | lignes jaunes du jeu -> lignes a icone et barre de progression |
| ZoneBanner (`ZoneBanner.lua`) | nom de zone en widget deplacable |
| UnitFrames, RaidFrames (`UnitFrames.lua`, `RaidFrames.lua`) | cadres joueur/cible securises, cadres de raid compacts - voir [[modules/unit-frames]] |
| Nameplates (`Nameplates.lua`) | plaques de nom propres (vie, puissance, cast, debuffs) |
| CastBar (`CastBar.lua`) | barres d'incantation joueur/cible/focus |
| Meter (`Meter.lua`) | compteurs degats/soins (lit `C_DamageMeter`) |
| Tracker (`Tracker.lua`) | rangee d'icones de sorts/auras choisis |
| ClassKit, ClassAlerts (`ClassKit.lua`, `ClassAlerts.lua`, `Data/ClassKits.lua`, `UI/Anim.lua`, `UI/SpellIcon.lua`) | kit par classe : recharges, procs, debuffs cible, minuteurs, ressource, formes, totems, rappels, alertes de bord d'ecran, animations - voir [[modules/class-kit]] |
| BuffReminder (`BuffReminder.lua`, `BuffData.lua`) | buffs manquants |
| QuestTracker, TomTomSkin | suivi de quetes restyle sur place ; fleche TomTom |
| HUD / Toast (`UI/HUD.lua`, `UI/Toast.lua`) | widgets deplacables (Edit Mode) et notifications |

Contraintes : valeurs secretes en combat (sante, puissance...) -> [[blizzard-api/auth-et-limites]]. Presets (export/import de toute la configuration) : [[projet/infrastructure]].
