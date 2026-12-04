import os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from hub import import_questie as q
from hub.legacy import connect

assert q.lua_value("{'Recruit\\'s, Shirt',nil,{1,2},{[10]={{25.06,38.2}}},\"x\",-3}")[0] == \
    ["Recruit's, Shirt", None, [1, 2], {10: [[25.06, 38.2]]}, "x", -3]

with tempfile.TemporaryDirectory() as d:
    open(d + "/item.lua", "w").write("""return {
[500] = {'Plans: Foo',{11,12},{900},nil,nil,{77},nil,nil,1,1,0,9,0,{21}},
[501] = {'Not a recipe item',nil,nil},
[600] = {'Peacebloom',{31,32,33,34},{900},nil,nil,nil,nil,nil,1,1,0,7,0,{21}},
}
""")
    open(d + "/npc.lua", "w").write("return {\n[21] = {'Vendor',1,1,1,1,0,nil,nil,1519,nil,nil,35,\"A\"},\n}\n")
    open(d + "/sha.txt", "w").write("abc")
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (171,'Alchemy')")
        db.execute("INSERT INTO recipe(id,profession_id) VALUES (1,171)")
        db.execute("INSERT INTO recipe_item VALUES (500,1)")
        db.execute("INSERT INTO recipe_reagent VALUES (1,600,2)"); db.execute("INSERT INTO item_info(item_id,buy_price) VALUES (600,25)")
    assert q.run(d, d + "/t.db") == ("ok", 3, 5)     # 1 vendor + 2 drops + 1 object + 1 quest (the reagent is not a recipe item)
    srcs = sorted(db.execute("SELECT type, npc_id, object_id, price_copper FROM item_source WHERE item_id=600"), key=str)
    assert srcs == [("drop", 31, None, None), ("drop", 32, None, None), ("drop", 33, None, None), ("gather", None, 900, None), ("vendor", 21, None, 25)], srcs
    assert db.execute("SELECT faction FROM entity WHERE kind='npc' AND id=21").fetchone()[0] == "A"
    assert q.run(d, d + "/t.db")[0] == "skipped"
    assert q.run(d, d + "/t.db", force=True) == ("ok", 3, 5), "idempotent"
    t = {r[0]: r[1:] for r in db.execute("SELECT type, npc_id, zone, confidence, status FROM acquisition WHERE type='vendor'")}
    assert t["vendor"] == (21, "1519", 2, "unconfirmed")
    open(d + "/item.lua", "w").write("return {\n}\n"); open(d + "/sha.txt", "w").write("def")
    assert q.run(d, d + "/t.db")[0] == "blocked"
print("ok test_questie")
