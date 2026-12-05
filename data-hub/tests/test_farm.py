import os, subprocess, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from hub import export, import_farm as f
from hub.legacy import connect

assert f.centres({10: [[10.0, 20.0], [30.0, 40.0]], 11: [[-1, -1]]}) == [(10, 2, 20.0, 30.0)], "centre per area, off-map points dropped"

with tempfile.TemporaryDirectory() as d:
    open(d + "/item.lua", "w").write("return {\n[600] = {'Peacebloom',{31,32,33,34},{900},nil,nil,nil},\n[601] = {'Not a reagent',{31},nil},\n}\n")
    open(d + "/npc.lua", "w").write("return {\n"
        "[31] = {'Wolf',1,1,2,3,0,{[12]={{10,10},{20,30}}},nil,12},\n"            # normal, Elwynn band
        "[32] = {'Wolf Pup',1,1,2,3,0,{[12]={{50,50}}},nil,12},\n"
        "[33] = {'Elite Boss',1,1,4,4,1,{[12]={{5,5}}},nil,12},\n"                 # elite: kept apart
        "[34] = {'Far Mob',1,1,40,41,0,{[12]={{5,5}}},nil,12},\n"                  # level outside the band
        "[35] = {'Other Zone',1,1,2,3,0,{[99]={{5,5}}},nil,99},\n}\n")
    open(d + "/object.lua", "w").write("return {\n[900] = {'Peacebloom',nil,nil,{[12]={{1,1},{3,3}}},12},\n}\n")
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (182,'Herbalism')"); db.execute("INSERT INTO recipe(id,profession_id) VALUES (1,182)")
        db.execute("INSERT INTO recipe_reagent VALUES (1,600,1)")
    assert f.run(d, d + "/t.db") == (5, 1, 5), "5 creatures, 1 node, drops of the reagent only"
    assert f.run(d, d + "/t.db") == (5, 1, 5), "idempotent"
    open(d + "/guide.lua", "w").write('z("Elwynn Forest", 1429, 12, 1, 10, "A"), z("Unknown", 1, 77, nil, nil)')
    zones = export.guide_zones(d + "/guide.lua")
    assert zones == {12: ("Elwynn Forest", 1, 10)}, zones
    a, st = export.build_farm(db, zones); b, _ = export.build_farm(db, zones)
    assert a == b, "deterministic"
    assert st == dict(creatures=4, areas=1, node_areas=1, items=1), st
    assert "{ 31, 2, 15.0, 20.0 }, { 32, 1, 50.0, 50.0 }" in a.split("Z = {")[1].split("E = {")[0], "densest first, band only"
    assert "{ 33, 1, 5.0, 5.0 }" in a.split("E = {")[1].split("I = {")[0] and "Other Zone" not in a and "{ 34," not in a.split("E = {")[0], "out-of-band creature: not in the grind list"
    assert '[31] = { "Wolf", 2, 3, 0, 12 }' in a, a
    assert "N = {\n        [12] = { { 900, 2, 2.0, 2.0 } }," in a, a
    assert "[600] = { c = { 31, 32, 34 }, o = { 900 } }" in a and '[900] = { "Peacebloom" }' in a and "Elite Boss" in a
    open(d + "/x.lua", "w").write(a)
    if subprocess.run(["which", "luajit"], capture_output=True).returncode == 0:
        open(d + "/chk.lua", "w").write("local CW = {} assert(loadfile(arg[1]))('x', CW) assert(CW.Farm.Z[12][1][1] == 31)")
        r = subprocess.run(["luajit", d + "/chk.lua", d + "/x.lua"], capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
print("ok test_farm")
