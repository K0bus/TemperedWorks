import os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from hub import export
from hub.legacy import connect

with tempfile.TemporaryDirectory() as d:
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (171,'Alchemy')")
        db.executemany("INSERT INTO recipe(id,profession_id) VALUES (?,171)", [(1,), (2,), (3,)])
        db.execute("INSERT INTO recipe_item VALUES (500,1)")
        db.executemany("INSERT INTO entity VALUES (?,?,?,NULL)", [("npc", 7, 'Vend "or"'), ("npc", 8, "Boss"), ("quest", 9, "A Quest")])
        ins = lambda r, t, **k: db.execute("""INSERT INTO acquisition(recipe_id,type,npc_id,quest_id,zone,cost_copper,details_json,origin,status,confidence,fetched_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,'t')""", (r, t, k.get("npc"), k.get("quest"), k.get("zone"), k.get("cost"), k.get("det", "{}"), k.get("origin", "questie"), k.get("status", "unconfirmed"), k.get("conf", 2)))
        ins(1, "vendor", npc=7, cost=500); ins(1, "quest", quest=9)
        ins(1, "vendor", npc=7, origin="wowhead_ext", status="confirmed", conf=2, zone="Duskwood")   # same NPC: the confirmed one wins
        ins(1, "drop", npc=8, status="rejected")                                                    # rejected: never exported
        ins(2, "trainer", npc=8, origin="legacy", conf=1)                                           # legacy trainers already ship in the addon
        ins(2, "vendor", npc=99)                                                                    # unknown name: ignored and counted
        ins(2, "other", det='{"name": "Small Package"}', origin="wowhead_ext")                      # container -> drop, named by the extension
        for n in range(11): ins(3, "drop", npc=1000 + n)                                            # random-drop table: skipped
    a, st = export.build(db); b, _ = export.build(db)
    assert a == b, "deterministic"
    assert 'kind = "vendor", npc = "Vend \\"or\\"", id = 7, zone = "Duskwood", confirmed = true, origin = "wowhead_ext"' in a, a
    assert 'cost = 500' not in a and '"A Quest"' in a and "Boss" not in a
    assert 'kind = "drop", npc = "Small Package"' in a
    assert st["no_name"] >= 1 and st["skipped_random_drops"] == 11 and st["entries"] == 3, st
    assert "[500] = {" in a and "        [2] = {" in a.split("spell = {")[1]   # item-taught recipe -> item bucket, the other -> spell bucket
    import subprocess
    open(d + "/x.lua", "w").write(a)
    if subprocess.run(["which", "luajit"], capture_output=True).returncode == 0:
        assert subprocess.run(["luajit", "-bl", d + "/x.lua"], capture_output=True).returncode == 0, "valid Lua"
print("ok test_export")
