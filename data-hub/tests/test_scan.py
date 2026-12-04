import os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
try:
    from fastapi.testclient import TestClient
except ImportError:
    print("skip test_scan (run with .venv/bin/python)"); sys.exit(0)
from hub import scan_import as si, web
from hub.legacy import connect

SV = '''TemperedWorksDB = {
	["theme"] = "forge",
	["sources"] = {
		["item"] = {
			[250992] = {
				{
					["kind"] = "drop", -- a comment
					["npc"] = "Sorcier-docteur \\"Vilebranch\\"",
					["id"] = 2640,
					["map"] = 26,
					["x"] = 65.9,
					["y"] = 68.6,
					["confirmed"] = true,
					["origin"] = "ingame",
					["build"] = "1.60.1.71091",
					["at"] = 1796413484,
				}, -- [1]
				{ ["kind"] = "drop", ["npc"] = "Old, no id", ["origin"] = "ingame", ["build"] = "1.60.1.71091" }, -- [2]
				{ ["kind"] = "vendor", ["npc"] = "Algernon", ["id"] = 99, ["cost"] = 9529, ["origin"] = "ingame", ["build"] = "1.60.1.71091" }, -- [3]
			},
		},
		["spell"] = { [7934] = { { ["kind"] = "trainer", ["npc"] = "Arnok", ["id"] = 3373, ["origin"] = "ingame", ["build"] = "1.60.1.71091" } } },
	},
}
OtherVar = true
'''
parsed = si.parse_lua(SV)
assert parsed["OtherVar"] is True and parsed["TemperedWorksDB"]["sources"]["item"][250992][0]["npc"] == 'Sorcier-docteur "Vilebranch"'
groups, skipped = si.batches(parsed["TemperedWorksDB"])
assert skipped == 1 and list(groups) == ["1.60.1.71091"] and len(groups["1.60.1.71091"]) == 3
assert groups["1.60.1.71091"][0] == {"item_id": 250992, "type": "drop", "npc_id": 2640, "details": {"map": 26, "x": 65.9, "y": 68.6, "at": 1796413484, "name": 'Sorcier-docteur "Vilebranch"'}}

with tempfile.TemporaryDirectory() as d:
    os.environ["DB_PATH"] = d + "/t.db"; os.environ["API_TOKEN"] = ""
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (171,'Alchemy')")
        db.execute("INSERT INTO recipe(id,profession_id) VALUES (1251745,171),(7934,171)")
        db.execute("INSERT INTO recipe_item VALUES (250992,1251745)")
        db.execute("""INSERT INTO acquisition(recipe_id,type,npc_id,origin,status,confidence,fetched_at)
                      VALUES (1251745,'drop',2640,'questie','unconfirmed',2,'t')""")
    c = TestClient(web.app)
    body = {"origin": "ingame", "origin_ref": "SavedVariables", "build": "1.60.1.71091", "items": groups["1.60.1.71091"]}
    r = c.post("/api/ingest/acquisitions", json=body).json()
    assert r == {"saved": 2, "duplicates": 0, "unknown_recipe": 0, "confirmed_existing": 1}, r   # drop confirms the Questie row; vendor + trainer are new
    rows = {(a["type"], a["npc_id"]): a for a in c.get("/api/recipes/1251745").json()["acquisitions"]}
    assert rows[("drop", 2640)]["status"] == "confirmed" and rows[("drop", 2640)]["confidence"] == 4 and rows[("drop", 2640)]["origin"] == "questie"
    assert rows[("vendor", 99)]["status"] == "confirmed" and rows[("vendor", 99)]["cost_copper"] == 9529
    again = c.post("/api/ingest/acquisitions", json=body).json()
    assert again["saved"] == 0 and again["duplicates"] == 2, again   # re-sending the same file is harmless
print("ok test_scan")
