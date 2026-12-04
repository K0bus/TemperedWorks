"""Import recipes from a casc/export.mjs snapshot dir (DB2 tables as JSON) into the DB. Client data wins (confidence 3).

Same selection rules as TemperedWorks/Tools/build_recipes.py (professions, skill <= 300, reagents or created item).
Fills recipe / recipe_reagent / recipe_item, tracks first_seen / last_changed / removed per build, and blocks the
import when the row count drops more than ANOMALY (spec §9).
Usage: python3 -I -m hub.import_client SNAPSHOT_DIR DB_PATH
"""
import datetime, json, os, sys
from .legacy import connect

LINES = {129, 164, 165, 171, 185, 186, 197, 202, 333}
MAX_SKILL = 300
ANOMALY = float(os.environ.get("ANOMALY_THRESHOLD", "0.10"))

def load(d, t):
    with open(os.path.join(d, t + ".json"), encoding="utf-8") as f:
        return json.load(f)

def read_client(d):
    abil = {}
    for r in load(d, "SkillLineAbility"):
        if r["SkillLine"] in LINES and 1 <= r["MinSkillLineRank"] <= MAX_SKILL and r["TrivialSkillLineRankHigh"] > 0 \
                and r["TrivialSkillLineRankLow"] <= MAX_SKILL:
            abil.setdefault(r["Spell"], r)   # the spell id is the recipe key; first profession wins
    spells = set(abil)
    reag = {r["SpellID"]: [(i, c) for i, c in zip(r["Reagent"], r["ReagentCount"]) if i > 0 and c > 0]
            for r in load(d, "SpellReagents") if r["SpellID"] in spells}
    out = {}
    for r in load(d, "SpellEffect"):
        s = r["SpellID"] if "SpellID" in r else None
        if s in spells and r["Effect"] == 24 and r["EffectItemType"] > 0 and r["DifficultyID"] == 0:
            out.setdefault(s, r["EffectItemType"])
    eff = {r["ID"]: r["SpellID"] for r in load(d, "ItemEffect") if r["TriggerType"] == 6 and r["SpellID"] in spells}
    ritems = {}
    for r in load(d, "ItemXItemEffect"):
        if r["ItemEffectID"] in eff:
            ritems.setdefault(eff[r["ItemEffectID"]], set()).add(r["ItemID"])
    names = {r["ID"]: r["Name_lang"] for r in load(d, "SpellName") if r["ID"] in spells}
    lines = {r["ID"]: r["DisplayName_lang"] for r in load(d, "SkillLine") if r["ID"] in LINES}
    recipes = {}
    for s, a in abil.items():
        if s in reag or s in out:
            recipes[s] = dict(line=a["SkillLine"], name=names.get(s), yellow=a["TrivialSkillLineRankLow"],
                              gray=a["TrivialSkillLineRankHigh"], product=out.get(s), reagents=sorted(reag.get(s, [])),
                              items=sorted(ritems.get(s, ())))
    wanted = {i for r in recipes.values() for i, _ in r["reagents"]} | {i for r in recipes.values() for i in r["items"]} \
        | {r["product"] for r in recipes.values() if r["product"]}
    info = {r["ID"]: (r.get("Display_lang") or None, r.get("BuyPrice", 0), r.get("RequiredSkillRank", 0) if r.get("RequiredSkill", 0) else 0,
                      r.get("RequiredLevel", 0), r.get("Bonding", 0)) for r in load(d, "ItemSparse") if r["ID"] in wanted}
    return recipes, lines, info

def run(snap, db_path):
    now = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    build = open(os.path.join(snap, "build.txt")).read().strip()
    recipes, lines, info = read_client(snap)
    db = connect(db_path)
    prev = db.execute("SELECT rows_in FROM import_run WHERE job='client' AND status='ok' ORDER BY id DESC LIMIT 1").fetchone()
    if prev and len(recipes) < prev[0] * (1 - ANOMALY):
        with db:
            db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,rows_in,error) VALUES ('client',?,?,'blocked',?,?,?)",
                       (now, now, build, len(recipes), "row count dropped from %d to %d" % (prev[0], len(recipes))))
        return "blocked", len(recipes), 0
    changed = 0
    with db:
        db.execute("INSERT OR IGNORE INTO build(version, detected_at) VALUES (?,?)", (build, now))
        bid = db.execute("SELECT id FROM build WHERE version=?", (build,)).fetchone()[0]
        for pid, n in lines.items():
            db.execute("INSERT INTO profession(id, name_en) VALUES (?,?) ON CONFLICT(id) DO UPDATE SET name_en=excluded.name_en", (pid, n))
        for s, r in recipes.items():
            old = db.execute("SELECT skill_yellow, skill_gray, product_item_id FROM recipe WHERE id=?", (s,)).fetchone()
            old_r = sorted(db.execute("SELECT item_id, quantity FROM recipe_reagent WHERE recipe_id=?", (s,)))
            if old is None:
                db.execute("INSERT INTO recipe(id, profession_id, first_seen_build) VALUES (?,?,?)", (s, r["line"], bid))
            if old != (r["yellow"], r["gray"], r["product"]) or old_r != r["reagents"]:
                changed += 1
                if old is not None:
                    db.execute("UPDATE recipe SET last_changed_build=? WHERE id=?", (bid, s))
            db.execute("UPDATE recipe SET name_en=?, skill_yellow=?, skill_gray=?, product_item_id=?, removed_in_build=NULL WHERE id=?",
                       (r["name"], r["yellow"], r["gray"], r["product"], s))
            db.execute("DELETE FROM recipe_reagent WHERE recipe_id=?", (s,))
            db.executemany("INSERT INTO recipe_reagent VALUES (?,?,?)", [(s, i, q) for i, q in r["reagents"]])
            db.execute("DELETE FROM recipe_item WHERE recipe_id=?", (s,))
            db.executemany("INSERT INTO recipe_item VALUES (?,?)", [(i, s) for i in r["items"]])
        db.executemany("INSERT INTO item_info VALUES (?,?,?,?,?,?) ON CONFLICT(item_id) DO UPDATE SET name=excluded.name, buy_price=excluded.buy_price, "
                       "required_skill=excluded.required_skill, required_level=excluded.required_level, bind_type=excluded.bind_type",
                       [(i,) + v for i, v in info.items()])
        gone = [x[0] for x in db.execute("SELECT id FROM recipe WHERE removed_in_build IS NULL") if x[0] not in recipes]
        db.executemany("UPDATE recipe SET removed_in_build=? WHERE id=?", [(bid, g) for g in gone])
        db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,rows_in,rows_changed) VALUES ('client',?,?,'ok',?,?,?)",
                   (now, now, build, len(recipes), changed + len(gone)))
    return "ok", len(recipes), changed + len(gone)

if __name__ == "__main__":
    print("%s recipes=%d changed=%d" % run(sys.argv[1], sys.argv[2]))
