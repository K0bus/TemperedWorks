import os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
try:
    from fastapi.testclient import TestClient
except ImportError:
    print("skip test_web (run with .venv/bin/python)"); sys.exit(0)
from hub import web
from hub.legacy import connect

with tempfile.TemporaryDirectory() as d:
    os.environ["DB_PATH"] = d + "/t.db"; os.environ["API_TOKEN"] = "s3cret"
    db = connect(d + "/t.db")
    with db:
        db.execute("INSERT INTO profession(id,name_en) VALUES (171,'Alchemy')")
        db.execute("INSERT INTO recipe(id,profession_id,name_en,skill_yellow) VALUES (1,171,'Elixir A',10),(2,171,'Elixir B',20)")
        db.execute("INSERT INTO recipe_reagent VALUES (1,100,2)")
    c = TestClient(web.app, follow_redirects=False)
    assert c.get("/api/health").status_code == 401 and c.get("/").status_code == 307
    h = {"Authorization": "Bearer s3cret"}
    assert c.get("/api/health", headers=h).json()["status"] == "ok"
    assert c.get("/api/gaps?kind=A", headers=h).json()["total"] == 2
    assert c.get("/api/gaps?kind=Z", headers=h).status_code == 422
    assert c.get("/api/gaps/next", headers=h).json()["recipe_id"] == 1
    body = {"origin": "wowhead_ext", "build": "1.0.1", "items": [{"recipe_id": 1, "type": "vendor", "npc_id": 7, "cost_copper": 500},
                                                                  {"recipe_id": 99, "type": "vendor", "npc_id": 7}]}
    assert c.post("/api/ingest/acquisitions", json=body, headers=h).json() == {"saved": 1, "duplicates": 0, "unknown_recipe": 1}
    assert c.post("/api/ingest/acquisitions", json=body, headers=h).json()["duplicates"] == 1
    assert c.post("/api/ingest/acquisitions", json={**body, "origin": "legacy"}, headers=h).status_code == 422
    db.execute("INSERT INTO recipe_item VALUES (500,2)"); db.commit()
    viaitem = {"origin": "wowhead_ext", "items": [{"item_id": 500, "type": "drop", "npc_id": 3}, {"item_id": 501, "type": "drop", "npc_id": 3}, {"type": "drop"}]}
    assert c.post("/api/ingest/acquisitions", json=viaitem, headers=h).status_code == 422          # neither recipe_id nor item_id
    viaitem["items"].pop()
    assert c.post("/api/ingest/acquisitions", json=viaitem, headers=h).json() == {"saved": 1, "duplicates": 0, "unknown_recipe": 1}
    assert c.get("/api/recipes/2", headers=h).json()["acquisitions"][0]["npc_id"] == 3
    assert c.get("/api/gaps/next", headers=h).json()["recipe_id"] is None                           # nothing left
    db.execute("INSERT INTO recipe(id,profession_id) VALUES (3,171)"); db.execute("INSERT INTO recipe_item VALUES (600,3)"); db.commit()
    assert c.get("/api/gaps/next", headers=h).json()["item_urls"] == [web.WOWHEAD + "item=600"]
    # the extension's real payload (written by extension/test.js) is accepted by the API
    import json
    fx = os.path.join(os.path.dirname(__file__), "..", "..", "tests", "fixtures", "extension_batch.json")
    if os.path.exists(fx):
        r = c.post("/api/ingest/acquisitions", json=json.load(open(fx)), headers=h)
        assert r.status_code == 200 and r.json()["saved"] + r.json()["unknown_recipe"] == 5, r.text
    bad = {**body, "items": [{"recipe_id": 1, "type": "nope"}]}
    assert c.post("/api/ingest/acquisitions", json=bad, headers=h).status_code == 422
    r = c.get("/api/recipes/1", headers=h).json()
    a = r["acquisitions"][0]; assert a["status"] == "unconfirmed" and a["confidence"] == 2 and r["reagents"][0]["quantity"] == 2
    assert c.get("/api/gaps?kind=A", headers=h).json()["total"] == 1                 # recipe 1 now has a source
    assert c.post("/api/acquisitions/%d/status" % a["id"], json={"status": "confirmed"}, headers=h).status_code == 200
    # UI: sign in with the cookie, every page renders
    assert c.post("/login", data={"token": "bad"}).status_code == 200
    ok = c.post("/login", data={"token": "s3cret"}); assert ok.status_code == 303
    for url in ["/", "/recipes", "/recipes?gap=A&profession=171&q=Elixir", "/recipes?visit=empty", "/recipes?gap=&profession=&q=&visit=", "/recipes/1", "/imports", "/diff"]:
        resp = c.get(url); assert resp.status_code == 200, (url, resp.status_code); assert "TEMPEREDWORKS" in resp.text
    assert c.post("/acquisitions/%d/status" % a["id"], data={"status": "rejected", "back": "/recipes/1"}).status_code == 303
    assert c.get("/api/recipes/999", headers=h).status_code == 404
    # visits: a page with nothing is remembered, shows up under "empty" and is skipped by gaps/next
    db.execute("INSERT INTO recipe(id,profession_id,name_en) VALUES (4,171,'Empty'),(5,171,'Fresh')"); db.commit()
    v = {"origin": "wowhead_ext", "origin_ref": "https://x", "items": [], "visits": [{"page_type": "spell", "ref_id": 4, "found": 0}]}
    assert c.post("/api/ingest/acquisitions", json=v, headers=h).status_code == 200
    assert c.get("/api/recipes?visit=empty", headers=h).json()["total"] == 1
    assert c.get("/api/recipes?visit=none&gap=A", headers=h).json()["total"] == 2      # recipes 3 and 5
    assert c.get("/api/gaps/next?after=3", headers=h).json()["recipe_id"] == 5          # 4 was visited: skipped
    assert c.get("/api/progress", headers=h).json()["Alchemy"]["empty"] == 1
    assert c.post("/api/ingest/acquisitions", json={**v, "visits": [{"page_type": "zzz", "ref_id": 4, "found": 0}]}, headers=h).status_code == 422
    v1 = c.get("/api/version", headers=h).json()["v"]
    db.execute("UPDATE recipe SET name_en='X' WHERE id=1"); db.commit()
    assert c.get("/api/version", headers=h).json()["v"] != v1, "version must change after a write"
    # a spell page taught by an unknown item: the link is stored, then the item page's sources reach the recipe
    link = {"origin": "wowhead_ext", "items": [], "visits": [], "recipe_items": [{"item_id": 9001, "recipe_id": 5}]}
    assert c.post("/api/ingest/acquisitions", json=link, headers=h).status_code == 200
    r = c.post("/api/ingest/acquisitions", json={"origin": "wowhead_ext", "items": [{"item_id": 9001, "type": "drop", "npc_id": 8}]}, headers=h)
    assert r.json()["saved"] == 1, r.text
    assert c.get("/api/recipes/5", headers=h).json()["recipe_items"] == [9001]
    # recipe item contained in a package: stored as 'other' with the container; the package page's sources land on the recipe
    box = {"origin": "wowhead_ext", "items": [{"recipe_id": 5, "type": "other", "details": {"container_item_id": 777, "name": "Pkg"}, "drop_rate": 0.02}]}
    assert c.post("/api/ingest/acquisitions", json=box, headers=h).json()["saved"] == 1
    assert c.post("/api/ingest/acquisitions", json=box, headers=h).json()["duplicates"] == 1
    r = c.post("/api/ingest/acquisitions", json={"origin": "wowhead_ext", "items": [{"item_id": 777, "type": "vendor", "npc_id": 4}]}, headers=h)
    assert r.json()["saved"] == 1, r.text
    assert any(a["npc_id"] == 4 and "via_container" in a["details_json"] for a in c.get("/api/recipes/5", headers=h).json()["acquisitions"])
print("ok test_web")
