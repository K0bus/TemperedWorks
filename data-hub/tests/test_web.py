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
    bad = {**body, "items": [{"recipe_id": 1, "type": "nope"}]}
    assert c.post("/api/ingest/acquisitions", json=bad, headers=h).status_code == 422
    r = c.get("/api/recipes/1", headers=h).json()
    a = r["acquisitions"][0]; assert a["status"] == "unconfirmed" and a["confidence"] == 2 and r["reagents"][0]["quantity"] == 2
    assert c.get("/api/gaps?kind=A", headers=h).json()["total"] == 1                 # recipe 1 now has a source
    assert c.post("/api/acquisitions/%d/status" % a["id"], json={"status": "confirmed"}, headers=h).status_code == 200
    # UI: sign in with the cookie, every page renders
    assert c.post("/login", data={"token": "bad"}).status_code == 200
    ok = c.post("/login", data={"token": "s3cret"}); assert ok.status_code == 303
    for url in ["/", "/recipes", "/recipes?gap=A&profession=171&q=Elixir", "/recipes/1", "/imports", "/diff"]:
        resp = c.get(url); assert resp.status_code == 200, (url, resp.status_code); assert "TEMPEREDWORKS" in resp.text
    assert c.post("/acquisitions/%d/status" % a["id"], data={"status": "rejected", "back": "/recipes/1"}).status_code == 303
    assert c.get("/api/recipes/999", headers=h).status_code == 404
print("ok test_web")
