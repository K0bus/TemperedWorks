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
}
""")
    open(d + "/npc.lua", "w").write("return {\n[21] = {'Vendor',1,1,1,1,0,nil,nil,1519},\n}\n")
    open(d + "/sha.txt", "w").write("abc")
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (171,'Alchemy')")
        db.execute("INSERT INTO recipe(id,profession_id) VALUES (1,171)")
        db.execute("INSERT INTO recipe_item VALUES (500,1)")
    assert q.run(d, d + "/t.db") == ("ok", 2, 5)     # 1 vendor + 2 drops + 1 object + 1 quest
    assert q.run(d, d + "/t.db")[0] == "skipped"
    assert q.run(d, d + "/t.db", force=True) == ("ok", 2, 5), "idempotent"
    t = {r[0]: r[1:] for r in db.execute("SELECT type, npc_id, zone, confidence, status FROM acquisition WHERE type='vendor'")}
    assert t["vendor"] == (21, "1519", 2, "unconfirmed")
    open(d + "/item.lua", "w").write("return {\n}\n"); open(d + "/sha.txt", "w").write("def")
    assert q.run(d, d + "/t.db")[0] == "blocked"
print("ok test_questie")
