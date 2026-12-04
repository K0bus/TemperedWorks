# TemperedWorks - Wowhead sources (extension Brave / Chrome)

Extension locale (Manifest V3) pour les pages **Wowhead Forever** que tu consultes toi-même. Elle ne fait **aucune
requête** : elle lit uniquement ce que la page affichée contient déjà, quand tu cliques sur son bouton.

## Installation (Brave)
1. `brave://extensions` → activer **Mode développeur**.
2. **Charger l'extension non empaquetée** → choisir ce dossier `extension/`.

## Utilisation
Un petit panneau « TEMPEREDWORKS » apparaît en bas à droite des pages `wowhead.com/forever/spell=…`, `item=…`,
`npc=…`, `object=…`.
1. Page du **sort** de la recette (ex. `spell=7934`) → **Capturer cette page** : enregistre les entraîneurs.
2. Page de l'**objet de recette** (ex. `item=16112`) → **Capturer cette page** : enregistre vendeurs et butins (prix inclus).
3. Pour les coordonnées et la carte du jeu : page d'un **PNJ** ou d'un **objet** (clic sur son nom) →
   **Capturer la position**.
4. **Copier** : met le texte complet dans le presse-papiers (la mémoire de l'extension s'accumule d'une page à l'autre,
   **Vider** la remet à zéro).
5. En jeu : `/tw admin` → **Importer** → coller → **Importer**. Les sources s'affichent dans « Où l'obtenir » et le bouton
   « Marquer sur la carte » fonctionne pour les PNJ dont tu as capturé la position.

Pour rendre les sources permanentes : **Exporter** dans `/tw admin` et coller le texte dans `TemperedWorks/Data/RecipeSources.lua`.

## Envoi direct au Data Hub (v1.2)
1. Lance le hub (`data-hub/`, `DB_PATH=hub.db .venv/bin/python -m hub.web`).
2. Recharge l'extension (`chrome://extensions` ou `brave://extensions`), puis **Détails > Options de l'extension** : adresse du hub
   (`http://127.0.0.1:8000`) et jeton si le hub a un `API_TOKEN` → **Enregistrer et tester**. Un hub hors localhost demande une
   permission, à accepter dans la fenêtre du navigateur.
3. Sur une page `spell=` ou `item=` : **Envoyer au hub** (les sources vues sur la page, enregistrées en « non confirmé »,
   doublons ignorés). **Recette suivante →** ouvre la prochaine recette sans source (page de son objet-recette s'il y en a un,
   sinon son sort). Rien n'est envoyé sans ton clic. Une page sans source est aussi envoyée (« visitée, vide ») : le hub ne te la proposera plus. Les positions PNJ ne sont pas envoyées au hub (pas encore de table).
Si la page du sort est « apprise par un objet » (onglet *Taught by* avec un « Recipe: … »), elle n'est pas notée vide : l'extension
   envoie le lien objet → recette et propose **Ouvrir : <objet>** pour capturer la page de l'objet.
Le copier/coller vers `/tw admin` continue de marcher comme avant.

## Butin du journal (pages de zone)
Sur la page d'un **donjon ou d'un raid** (`wowhead.com/forever/zone=…`, ex. `zone=1581` pour les Mortemines) :
**Capturer le butin** (liste « Butin » de la zone avec les PNJ qui lâchent chaque objet), puis, après avoir capturé
autant de zones que voulu, **Copier (JSON)** et enregistrer le texte dans `TemperedWorks/Tools/loot/journal_loot.json`.
`python3 -I TemperedWorks/Tools/build_journal.py --cache DIR --loot TemperedWorks/Tools/loot/journal_loot.json`
fusionne le tout dans `TemperedWorks_Journal/Data.lua`. Les pages de zone ne donnent pas de taux de drop.

## Développement
`node test.js` vérifie les lecteurs de page sur des fixtures et régénère `tests/fixtures/extension_export.lua`
(importé par les tests de l'addon). Les lecteurs ont aussi été vérifiés sur de vraies pages Forever (listes
`sold-by`, `taught-by-npc`, données de carte `g_mapperData`).
