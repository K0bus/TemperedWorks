-- Subset of the spec (§7) needed for phase 1. Later phases add tables with ALTER/CREATE.
CREATE TABLE IF NOT EXISTS build (id INTEGER PRIMARY KEY, version TEXT UNIQUE NOT NULL, detected_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS profession (id INTEGER PRIMARY KEY, key TEXT UNIQUE, name_fr TEXT, name_en TEXT);
CREATE TABLE IF NOT EXISTS recipe (
  id INTEGER PRIMARY KEY, profession_id INTEGER NOT NULL REFERENCES profession(id),
  name_en TEXT, name_fr TEXT, skill_required INTEGER, product_item_id INTEGER,
  skill_yellow INTEGER, skill_gray INTEGER,
  is_new_in_forever INTEGER DEFAULT 0,
  first_seen_build INTEGER REFERENCES build(id), last_changed_build INTEGER REFERENCES build(id),
  removed_in_build INTEGER REFERENCES build(id));
CREATE TABLE IF NOT EXISTS recipe_reagent (
  recipe_id INTEGER REFERENCES recipe(id), item_id INTEGER, quantity INTEGER, PRIMARY KEY (recipe_id, item_id));
CREATE TABLE IF NOT EXISTS recipe_item (item_id INTEGER, recipe_id INTEGER REFERENCES recipe(id), PRIMARY KEY (item_id, recipe_id));
CREATE TABLE IF NOT EXISTS acquisition (
  id INTEGER PRIMARY KEY, recipe_id INTEGER NOT NULL REFERENCES recipe(id),
  type TEXT NOT NULL CHECK (type IN ('trainer','vendor','drop','quest','object','reputation','blueprint','other')),
  npc_id INTEGER, object_id INTEGER, quest_id INTEGER, zone TEXT, cost_copper INTEGER, drop_rate REAL, details_json TEXT,
  origin TEXT NOT NULL, origin_ref TEXT, build_id INTEGER REFERENCES build(id),
  status TEXT NOT NULL CHECK (status IN ('confirmed','unconfirmed','conflicting','rejected')),
  confidence INTEGER NOT NULL CHECK (confidence BETWEEN 0 AND 4), fetched_at TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS idx_acq_recipe ON acquisition(recipe_id);
CREATE TABLE IF NOT EXISTS import_run (
  id INTEGER PRIMARY KEY, job TEXT NOT NULL, started_at TEXT, finished_at TEXT, status TEXT,
  source_ref TEXT, rows_in INTEGER, rows_changed INTEGER, error TEXT, snapshot_path TEXT);
CREATE TABLE IF NOT EXISTS alert_log (id INTEGER PRIMARY KEY, created_at TEXT, kind TEXT, payload_json TEXT, sent INTEGER DEFAULT 0);
-- Wowhead (or other) pages already looked at, including those that carried nothing: lets the queue skip them.
CREATE TABLE IF NOT EXISTS visit (
  recipe_id INTEGER NOT NULL REFERENCES recipe(id), page_type TEXT NOT NULL, ref_id INTEGER NOT NULL,
  origin TEXT NOT NULL, url TEXT, found INTEGER NOT NULL, visited_at TEXT NOT NULL,
  PRIMARY KEY (recipe_id, page_type, origin));
-- Names of NPCs / world objects / quests (from QuestieDB): the addon shows names, the hub stores ids.
CREATE TABLE IF NOT EXISTS entity (kind TEXT NOT NULL, id INTEGER NOT NULL, name TEXT, zone INTEGER, faction TEXT, PRIMARY KEY (kind, id));
-- Facts about items from the client (ItemSparse): what a recipe item / reagent costs and requires.
CREATE TABLE IF NOT EXISTS item_info (item_id INTEGER PRIMARY KEY, name TEXT, buy_price INTEGER, required_skill INTEGER, required_level INTEGER, bind_type INTEGER);
-- Where a reagent comes from (spec §7): vendor (price) / gather (world object) / drop (creatures, counted only).
CREATE TABLE IF NOT EXISTS item_source (
  id INTEGER PRIMARY KEY, item_id INTEGER NOT NULL, type TEXT NOT NULL CHECK (type IN ('vendor','drop','gather','other')),
  npc_id INTEGER, object_id INTEGER, zone TEXT, price_copper INTEGER, drop_rate REAL,
  origin TEXT NOT NULL, status TEXT NOT NULL, confidence INTEGER NOT NULL, build_id INTEGER REFERENCES build(id), fetched_at TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS idx_isrc_item ON item_source(item_id);
-- Farm data (from QuestieDB's creature / object / item tables): creatures with levels and where they spawn, world objects (nodes), and what drops what.
-- Questie has no drop rates: rankings use spawn density (n = spawn points in the area, x/y = their centre) and level fit only.
CREATE TABLE IF NOT EXISTS farm_creature (npc_id INTEGER PRIMARY KEY, name TEXT, min_level INTEGER, max_level INTEGER, rank INTEGER);
CREATE TABLE IF NOT EXISTS farm_spawn (kind TEXT NOT NULL, id INTEGER NOT NULL, area INTEGER NOT NULL, n INTEGER NOT NULL, x REAL, y REAL, PRIMARY KEY (kind, id, area));
CREATE TABLE IF NOT EXISTS farm_object (object_id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE IF NOT EXISTS farm_drop (item_id INTEGER NOT NULL, kind TEXT NOT NULL, ref_id INTEGER NOT NULL, PRIMARY KEY (item_id, kind, ref_id));
