# Data sources and licences

Not legal advice. The shipped data files (`Data/RecipeSources.lua`, `Data/ReagentSources.lua`, `Data/Recipes.lua`, `Data/Trainers.lua`)
are generated from the following sources:

| Source | Used for | Licence |
|---|---|---|
| World of Warcraft client tables (DB2) | recipes, reagents, thresholds, item prices | Game data (Blizzard Entertainment) |
| QuestieDB (https://github.com/Questie/QuestieDB, Forever data) | vendors, drops, quest rewards, NPC / object / quest names and ids | Questie's licence (see its LICENSE.md); includes contributions of many Questie contributors |
| CMaNGOS classic-db | Classic trainer data (`Data/Trainers.lua`) | GPL-3.0 |
| Wowhead pages read by the author's browser extension (manual, page by page) | recipe sources marked `origin = "wowhead_ext"` | Wowhead terms of use; no raw page data is redistributed |
| Seen in game by the players of this addon | entries marked `origin = "ingame"` | Own data |

Each source entry carries its `origin` and a `confirmed` flag. Attribution: QuestieDB contributors; CMaNGOS contributors.
