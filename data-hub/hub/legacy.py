"""Import the addon's current Data/Recipes.lua + Data/Trainers.lua into the DB (origin 'legacy', unconfirmed).

Recipe structure comes from wago.tools DB2 (build in the file header) so it is stored with that build;
trainer rows come from CMaNGOS classic-db (Vanilla) => confidence 1. Idempotent: legacy rows are replaced.
Usage: python3 -I -m hub.legacy ADDON_DATA_DIR DB_PATH   (run from data-hub/)
"""
import datetime, os, re, sqlite3, sys

SCHEMA = os.path.join(os.path.dirname(__file__), "schema.sql")
LINE_RE = re.compile(r"^    \[(\d+)\] = \{ -- (.+)$")
REC_RE = re.compile(r"^        \[(\d+)\] = \{(.*)\},?$")

def client_build(db):
    """Version of the last client import (the reference build of exports); builds seen only in game do not count."""
    r = db.execute("SELECT source_ref FROM import_run WHERE job='client' AND status='ok' ORDER BY id DESC LIMIT 1").fetchone()
    return r[0] if r else (db.execute("SELECT version FROM build ORDER BY id DESC LIMIT 1").fetchone() or ["?"])[0]

def connect(path):
    db = sqlite3.connect(path)
    db.executescript(open(SCHEMA).read())
    db.executescript("DROP TABLE IF EXISTS guide_step; DROP TABLE IF EXISTS guide_plan;")   # guides are computed by the addon, never by the hub
    if "faction" not in [r[1] for r in db.execute("PRAGMA table_info(entity)")]:   # added after the first release
        db.execute("ALTER TABLE entity ADD COLUMN faction TEXT")
    return db

def parse_recipes(text):
    """-> (build, [(line, name, spell, fields_str)]) from the generated Recipes.lua."""
    build = re.search(r"build ([\d.]+)", text).group(1)
    out, line = [], None
    for ln in text.splitlines():
        m = LINE_RE.match(ln)
        if m: line = (int(m.group(1)), m.group(2).strip()); continue
        if ln.startswith("    }"): line = None
        m = REC_RE.match(ln)
        if m and line: out.append((line[0], line[1], int(m.group(1)), m.group(2)))
    return build, out

def num(f, key):
    m = re.search(r"\b%s=(\d+)" % key, f); return int(m.group(1)) if m else None

def parse_trainers(text):
    body = text.split("spells = {", 1)[1].split("groups = {", 1)[0]
    return [tuple(map(int, m)) for m in re.findall(r"\[(\d+)\] = \{ (\d+), (\d+), (\d+) \}", body)]

def run(data_dir, db_path):
    now = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    rtxt = open(os.path.join(data_dir, "Recipes.lua"), encoding="utf-8").read()
    build, recs = parse_recipes(rtxt)
    trainers = parse_trainers(open(os.path.join(data_dir, "Trainers.lua"), encoding="utf-8").read())
    db = connect(db_path)
    with db:
        db.execute("INSERT OR IGNORE INTO build(version, detected_at) VALUES (?,?)", (build, now))
        bid = db.execute("SELECT id FROM build WHERE version=?", (build,)).fetchone()[0]
        db.execute("DELETE FROM acquisition WHERE origin='legacy'")
        for line, name, spell, f in recs:
            db.execute("INSERT OR IGNORE INTO profession(id, name_en) VALUES (?,?)", (line, name))
            db.execute("""INSERT INTO recipe(id, profession_id, skill_yellow, skill_gray, product_item_id, first_seen_build)
                VALUES (?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET skill_yellow=excluded.skill_yellow,
                skill_gray=excluded.skill_gray, product_item_id=excluded.product_item_id""",
                (spell, line, num(f, "low"), num(f, "high"), num(f, "out"), bid))
            db.execute("DELETE FROM recipe_reagent WHERE recipe_id=?", (spell,))
            for item, q in re.findall(r"\{(\d+),(\d+)\}", f.split("r=", 1)[-1] if "r=" in f else ""):
                db.execute("INSERT OR REPLACE INTO recipe_reagent VALUES (?,?,?)", (spell, int(item), int(q)))
            ri = re.search(r"ri=\{([\d,]*)\}", f)
            for item in (ri.group(1).split(",") if ri and ri.group(1) else []):
                db.execute("INSERT OR IGNORE INTO recipe_item VALUES (?,?)", (int(item), spell))
        known = {r[0] for r in db.execute("SELECT id FROM recipe")}
        n = 0
        for spell, req, fee, group in trainers:
            if spell in known:
                db.execute("""INSERT INTO acquisition(recipe_id,type,cost_copper,details_json,origin,origin_ref,build_id,status,confidence,fetched_at)
                    VALUES (?,?,?,?,?,?,?,?,?,?)""", (spell, "trainer", fee, '{"req":%d,"group":%d}' % (req, group),
                    "legacy", "Data/Trainers.lua", bid, "unconfirmed", 1, now)); n += 1
        db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,rows_in,rows_changed) VALUES ('legacy',?,?,?,?,?,?)",
                   (now, now, "ok", build, len(recs), n))
    return len(recs), n

if __name__ == "__main__":
    print("recipes=%d trainer_acquisitions=%d" % run(sys.argv[1], sys.argv[2]))
