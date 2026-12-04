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
        db.executemany("INSERT INTO entity(kind,id,name) VALUES (?,?,?)", [("npc", 7, 'Vend "or"'), ("npc", 8, "Boss"), ("quest", 9, "A Quest")])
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
    # reagent sources: vendors (a few per faction side) with the client price, world objects, drops
    with db:
        db.executemany("INSERT INTO entity(kind,id,name,faction) VALUES ('npc',?,?,?)", [(60 + n, "V%d" % n, "A" if n < 6 else "H") for n in range(12)])
        db.execute("INSERT INTO recipe_reagent VALUES (1,600,2)"); db.execute("INSERT INTO item_info(item_id,buy_price) VALUES (600,25)")
        for n in range(12): db.execute("INSERT INTO item_source(item_id,type,npc_id,price_copper,origin,status,confidence,fetched_at) VALUES (600,'vendor',?,25,'questie','unconfirmed',2,'t')", (60 + n,))
        db.execute("INSERT INTO item_source(item_id,type,object_id,origin,status,confidence,fetched_at) VALUES (600,'gather',9,'questie','unconfirmed',2,'t')")
        db.execute("INSERT INTO item_source(item_id,type,npc_id,origin,status,confidence,fetched_at) VALUES (600,'drop',5,'questie','unconfirmed',2,'t')")
        db.execute("INSERT INTO item_source(item_id,type,npc_id,origin,status,confidence,fetched_at) VALUES (601,'vendor',60,'questie','rejected',2,'t')")
        db.execute("INSERT INTO recipe_reagent VALUES (1,601,1)")
    rtext, rn = export.build_reagents(db)
    assert rn == 1 and "[600] = { p = 25, v = { 60, 61, 62, 63, 66, 67, 68, 69 }, g = { 9 }, d = true }," in rtext, rtext   # 4 per side, rejected source ignored
    open(d + "/r.lua", "w").write(rtext)
    if subprocess.run(["which", "luajit"], capture_output=True).returncode == 0:
        assert subprocess.run(["luajit", "-bl", d + "/r.lua"], capture_output=True).returncode == 0
print("ok test_export")
