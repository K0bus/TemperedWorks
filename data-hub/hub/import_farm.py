"""Import farm data from the QuestieDB snapshot (see import_questie): creatures (levels, rank, spawn areas), world objects and the
creature / object drops of the recipe reagents. Reads snapshots/questie (run import_questie first). Idempotent (tables are replaced).
Usage: python3 -m hub.import_farm DB_PATH [--dir DIR]
"""
import os, sys
from .import_questie import ITEM_KEYS, get, rows
from .legacy import connect

NPC = dict(name=0, min=3, max=4, rank=5, spawns=6)
OBJ = dict(name=0, spawns=3)

def centres(spawns):
    """{area: [[x, y], ...]} -> [(area, n, x, y)] with the centre of each area's points."""
    out = []
    for area, pts in (spawns or {}).items():
        pts = [p for p in pts if isinstance(p, list) and len(p) >= 2 and p[0] is not None and p[0] >= 0]
        if pts: out.append((area, len(pts), round(sum(p[0] for p in pts) / len(pts), 1), round(sum(p[1] for p in pts) / len(pts), 1)))
    return out

def run(d, db_path):
    db = connect(db_path)
    reagents = {r[0] for r in db.execute("SELECT DISTINCT item_id FROM recipe_reagent")}
    items = {i: r for i, r in rows(os.path.join(d, "item.lua")) if i in reagents}
    want_npc = {n for r in items.values() for n in get(r, ITEM_KEYS["npcDrops"]) or []}
    want_obj = {o for r in items.values() for o in get(r, ITEM_KEYS["objectDrops"]) or []}
    cre, spawn, obj = [], [], []
    for i, r in rows(os.path.join(d, "npc.lua")):
        if i in want_npc or get(r, NPC["spawns"]):
            lo, hi = get(r, NPC["min"]), get(r, NPC["max"])
            if not isinstance(get(r, 0), str) or not isinstance(lo, int) or lo < 1: continue
            sp = centres(get(r, NPC["spawns"]))
            if not sp: continue
            cre.append((i, r[0], lo, hi if isinstance(hi, int) else lo, get(r, NPC["rank"]) or 0))
            spawn += [("npc", i, a, n, x, y) for a, n, x, y in sp]
    for i, r in rows(os.path.join(d, "object.lua")):
        if i in want_obj and isinstance(get(r, 0), str):
            sp = centres(get(r, OBJ["spawns"]))
            if sp: obj.append((i, r[0])); spawn += [("object", i, a, n, x, y) for a, n, x, y in sp]
    known_npc, known_obj = {c[0] for c in cre}, {o[0] for o in obj}
    drops = [(item, "npc", n) for item, r in items.items() for n in get(r, ITEM_KEYS["npcDrops"]) or [] if n in known_npc] \
          + [(item, "object", o) for item, r in items.items() for o in get(r, ITEM_KEYS["objectDrops"]) or [] if o in known_obj]
    with db:
        for t in ("farm_creature", "farm_spawn", "farm_object", "farm_drop"): db.execute("DELETE FROM " + t)
        db.executemany("INSERT INTO farm_creature VALUES (?,?,?,?,?)", cre)
        db.executemany("INSERT INTO farm_spawn VALUES (?,?,?,?,?,?)", spawn)
        db.executemany("INSERT INTO farm_object VALUES (?,?)", obj)
        db.executemany("INSERT OR IGNORE INTO farm_drop VALUES (?,?,?)", drops)
    return len(cre), len(obj), len(drops)

if __name__ == "__main__":
    a = sys.argv[1:]
    d = a[a.index("--dir") + 1] if "--dir" in a else os.path.join(os.path.dirname(__file__), "..", "snapshots", "questie")
    print("creatures=%d objects=%d drops=%d" % run(d, a[0]))
