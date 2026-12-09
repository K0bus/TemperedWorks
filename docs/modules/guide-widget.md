---
title: Composant - GuideWidget (widget de guide partage)
type: note
tags:
- composant
- ui
- guide
permalink: temperedworks/modules/guide-widget
---

# GuideWidget (`UI/GuideWidget.lua`)

Widget HUD commun a tous les guides pas a pas : guide de metier (`Modules/ProfGuide.lua`), guide de donjon (`Modules/DungeonGuide.lua`), guide de zone (`Modules/ZoneGuide.lua`, [[modules/zone-guide]]).

- **Il possede** : l'apparence (titre, icone d'etape, texte, ligne d'indice), les boutons (precedent, suivant, liste, repere carte, stop, boutons en plus), la liste d'etapes en popup (clic = saut), le deplacement, le fond transparent (`mod.db.background`), la regle de combat (un widget qui contient un bouton securise est protege : rien n'est affiche/masque/redimensionne en combat, refait a la fin du combat).
- **Il ne connait pas** les quetes ni les metiers : un guide lui passe des callbacks via `CW.GuideWidget.Create(mod, o)` (`steps`, `index`, `title`, `describe`, `hint`, `icon`, `listIcon`, `canMap`, `onMove/onJump/onMap/onStop`, `onTextClick`, `card` (carte securisee), `extra` (boutons en plus, dont un bouton securise), `after`). Voir l'en-tete du fichier.
- **Chaque guide garde son moteur** : etapes, progression, calcul (`PG.Build`, `DG.Plan`...), persistance (`mod.cdb`), repere (`mod:Waypoint`).
- Pour un nouveau guide : enregistrer un module, avoir `cdb.steps` / `cdb.i`, creer le widget dans `OnEnable`, appeler `W:Refresh()` quand l'etat change, `mod:ApplyLook()` dans `OnOption`.
- Piege : les options `lock` et `background` sont lues sur `mod.db` ; si le module n'a pas l'option `background`, le fond reste actif.
- Non verifie en jeu (refactor des deux guides) : rendu identique, carte securisee du guide de metier, bouton cible du guide de donjon.

## Module unique "Guides" (1.154.1)
- `Modules/Guides.lua` : un seul module dans les reglages (`CW.Guides`), un seul widget (`CW.HUD` id `guide`). `ProfGuide` et `DungeonGuide` sont des modules **enfants** (`def.parent = "Guides"` dans `Modules.lua` : suivent l'etat du parent, pas de page de reglages propre) ; leurs options vivent sur la page de Guides (sous-pages "Profession guide" / "Dungeon guide"), `self.db` des enfants = `Guides.db` (via `OnInit`), leur progression reste dans leur `cdb`.
- Un guide s'enregistre avec `CW.Guides.Register(mod, o)` (les callbacks du widget + `hideExtra()` et `onWidget(w)`), appelle `CW.Guides:Activate(mod)` quand il demarre et `mod:Refresh()` quand son etat change. `Guides.Active()` : le dernier demarre qui tourne encore ; bouton "changer de guide" quand deux tournent.
- Apparence = celle du guide de donjon (icone nue 32 px, texte cliquable, fond optionnel). Le guide de metier garde sa carte securisee (le clic fait l'action de l'etape), les autres marquent l'etape sur la carte.
- Migration 8 : options de `ProfGuide` / `DungeonGuide` copiees vers `Guides`. Position du widget : nouvelle (`guide`).
