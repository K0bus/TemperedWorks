"""Import recipe acquisition sources from QuestieDB's Forever data (data/Forever/foreverItemDB.lua + foreverNpcDB.lua).

For every recipe item (recipe_item) found in the item DB: vendors -> 'vendor', npcDrops -> 'drop', objectDrops -> 'object',
questRewards -> 'quest'. origin 'questie', confidence 2, unconfirmed. Idempotent (questie rows are replaced). The job is skipped
when the upstream commit equals the last successful run, blocked when the item count drops > ANOMALY.
Usage: python3 -m hub.import_questie DB_PATH [--dir DIR]   (downloads into DIR, default snapshots/questie)
"""
import datetime, json, os, re, sys, urllib.request
from .legacy import connect

REPO, BRANCH = "Questie/QuestieDB", "master"
FILES = {"item": "data/Forever/foreverItemDB.lua", "npc": "data/Forever/foreverNpcDB.lua",
         "object": "data/Forever/foreverObjectDB.lua", "quest": "data/Forever/foreverQuestDB.lua"}
ANOMALY = float(os.environ.get("ANOMALY_THRESHOLD", "0.10"))
ITEM_KEYS = dict(name=0, npcDrops=1, objectDrops=2, startQuest=4, questRewards=5, vendors=13)
NPC_KEYS = dict(name=0, zoneID=8)
ZONE_IDX = {"npc": 8, "object": 4}   # quests have no single zone
ROW = re.compile(r"^\[(\d+)\] = (\{.*\}),?$")

def http(url):
    req = urllib.request.Request(url, headers={"User-Agent": "tw-data-hub/0.1"})
    with urllib.request.urlopen(req, timeout=120) as r:
        return r.read()

def fetch(d):
    """Download both files at the current branch head into d; returns the commit sha."""
    sha = json.loads(http("https://api.github.com/repos/%s/commits/%s" % (REPO, BRANCH)))["sha"]
    os.makedirs(d, exist_ok=True)
    for k, p in FILES.items():
        open(os.path.join(d, k + ".lua"), "wb").write(http("https://raw.githubusercontent.com/%s/%s/%s" % (REPO, sha, p)))
    open(os.path.join(d, "sha.txt"), "w").write(sha)
    return sha

def lua_value(s, i=0):
    """Parse one Lua literal (nil, number, 'str', "str", { ... }) at s[i]; returns (value, next index)."""
    while s[i] in " \t": i += 1
    c = s[i]
    if c == "{":
        out, keyed, i = [], {}, i + 1
        while True:
            while s[i] in " \t,": i += 1
            if s[i] == "}": return (keyed or out), i + 1
            if s[i] == "[":  # [key]=value (spawn tables)
                j = s.index("]", i); k = int(s[i + 1:j]); v, i = lua_value(s, j + 2); keyed[k] = v
            else:
                v, i = lua_value(s, i); out.append(v)
    if c in "'\"":
        out, i = [], i + 1
        while s[i] != c:
            if s[i] == "\\": i += 1
            out.append(s[i]); i += 1
        return "".join(out), i + 1
    m = re.compile(r"nil|-?\d+(\.\d+)?").match(s, i)
    return (None if m.group() == "nil" else float(m.group()) if m.group(1) else int(m.group())), m.end()

def rows(path):
    for ln in open(path, encoding="utf-8"):
        m = ROW.match(ln.strip())
        if m: yield int(m.group(1)), lua_value(m.group(2))[0]

def get(row, idx):
    return row[idx] if idx < len(row) else None

def run(d, db_path, force=False):
    now = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    sha = open(os.path.join(d, "sha.txt")).read().strip()
    db = connect(db_path)
    last = db.execute("SELECT source_ref, rows_in FROM import_run WHERE job='questie' AND status='ok' ORDER BY id DESC LIMIT 1").fetchone()
    if last and last[0] == sha and not force:
        with db:
            db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref) VALUES ('questie',?,?,'skipped',?)", (now, now, sha))
        return "skipped", 0, 0
    wanted = {}
    for item, recipe in db.execute("SELECT item_id, recipe_id FROM recipe_item"):
        wanted.setdefault(item, []).append(recipe)
    items = {i: r for i, r in rows(os.path.join(d, "item.lua"))}
    if last and len(items) < last[1] * (1 - ANOMALY):
        with db:
            db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,rows_in,error) VALUES ('questie',?,?,'blocked',?,?,?)",
                       (now, now, sha, len(items), "item count dropped from %d to %d" % (last[1], len(items))))
        return "blocked", len(items), 0
    zones = {i: get(r, NPC_KEYS["zoneID"]) for i, r in rows(os.path.join(d, "npc.lua"))}
    names = []   # (kind, id, name, zone) for the export
    for kind in ("npc", "object", "quest"):
        path = os.path.join(d, kind + ".lua")
        if os.path.exists(path):
            names += [(kind, i, get(r, 0), get(r, ZONE_IDX.get(kind, 99)), get(r, 12) if kind == "npc" else None)   # 12: friendlyToFaction "A"/"H"/"AH"
                      for i, r in rows(path) if isinstance(get(r, 0), str)]
    build = db.execute("SELECT MAX(id) FROM build").fetchone()[0]
    n = 0
    with db:
        db.execute("DELETE FROM acquisition WHERE origin='questie'")
        db.executemany("INSERT INTO entity(kind,id,name,zone,faction) VALUES (?,?,?,?,?) ON CONFLICT(kind,id) DO UPDATE SET name=excluded.name, "
                       "zone=excluded.zone, faction=excluded.faction", names)
        # where reagents come from (guide planner): vendors, world objects (herbs, ore...), and a few creatures that drop them
        db.execute("DELETE FROM item_source WHERE origin='questie'")
        for (item,) in db.execute("SELECT DISTINCT item_id FROM recipe_reagent").fetchall():
            row = items.get(item)
            if not row: continue
            price = (db.execute("SELECT buy_price FROM item_info WHERE item_id=?", (item,)).fetchone() or [None])[0]
            src = [("vendor", npc, None, price) for npc in get(row, ITEM_KEYS["vendors"]) or []] \
                + [("gather", None, obj, None) for obj in get(row, ITEM_KEYS["objectDrops"]) or []] \
                + [("drop", npc, None, None) for npc in (get(row, ITEM_KEYS["npcDrops"]) or [])[:3]]
            db.executemany("""INSERT INTO item_source(item_id,type,npc_id,object_id,price_copper,origin,status,confidence,build_id,fetched_at)
                VALUES (?,?,?,?,?,?,?,?,?,?)""", [(item, t_, n_, o_, p_, "questie", "unconfirmed", 2, build, now) for t_, n_, o_, p_ in src])
        def add(recipe, typ, **kw):
            nonlocal n
            zone = zones.get(kw.get("npc_id")); zone = str(zone) if zone else None
            db.execute("""INSERT INTO acquisition(recipe_id,type,npc_id,object_id,quest_id,zone,origin,origin_ref,build_id,status,confidence,fetched_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?)""", (recipe, typ, kw.get("npc_id"), kw.get("object_id"), kw.get("quest_id"), zone,
                "questie", sha, build, "unconfirmed", 2, now)); n += 1
        for item, recipes in wanted.items():
            row = items.get(item)
            if not row: continue
            for recipe in recipes:
                for npc in get(row, ITEM_KEYS["vendors"]) or []: add(recipe, "vendor", npc_id=npc)
                for npc in get(row, ITEM_KEYS["npcDrops"]) or []: add(recipe, "drop", npc_id=npc)
                for obj in get(row, ITEM_KEYS["objectDrops"]) or []: add(recipe, "object", object_id=obj)
                for q in get(row, ITEM_KEYS["questRewards"]) or []: add(recipe, "quest", quest_id=q)
        db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,rows_in,rows_changed) VALUES ('questie',?,?,'ok',?,?,?)",
                   (now, now, sha, len(items), n))
    return "ok", len(items), n

if __name__ == "__main__":
    a = sys.argv[1:]
    d = a[a.index("--dir") + 1] if "--dir" in a else os.path.join(os.path.dirname(__file__), "..", "snapshots", "questie")
    if "--no-fetch" not in a: print("commit", fetch(d))
    print("%s items=%d acquisitions=%d" % run(d, a[0], force="--force" in a))
