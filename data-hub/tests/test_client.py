import json, os, sqlite3, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from hub import import_client as ic

def snap(d, build, recipes):
    """recipes: {spell: (yellow, reagent_item)}; every recipe is an Alchemy (171) ability creating item spell+1."""
    os.makedirs(d, exist_ok=True)
    t = {
        "SkillLine": [{"ID": 171, "DisplayName_lang": "Alchemy"}],
        "SkillLineAbility": [{"SkillLine": 171, "Spell": s, "MinSkillLineRank": 1, "TrivialSkillLineRankLow": y,
                              "TrivialSkillLineRankHigh": y + 30} for s, (y, _) in recipes.items()],
        "SpellName": [{"ID": s, "Name_lang": "R%d" % s} for s in recipes],
        "SpellReagents": [{"SpellID": s, "Reagent": [i, 0], "ReagentCount": [1, 0]} for s, (_, i) in recipes.items()],
        "SpellEffect": [{"SpellID": s, "Effect": 24, "EffectItemType": s + 1, "DifficultyID": 0} for s in recipes],
        "ItemEffect": [{"ID": 1, "TriggerType": 6, "SpellID": 1000}], "ItemXItemEffect": [{"ItemEffectID": 1, "ItemID": 77}],
        "ItemSparse": [],
    }
    for k, v in t.items(): json.dump(v, open(os.path.join(d, k + ".json"), "w"))
    open(os.path.join(d, "build.txt"), "w").write(build)

with tempfile.TemporaryDirectory() as d:
    db_path = os.path.join(d, "t.db")
    base = {1000 + i: (10, 5) for i in range(20)}
    snap(d + "/a", "1.0.1", base)
    assert ic.run(d + "/a", db_path) == ("ok", 20, 20)
    assert ic.run(d + "/a", db_path) == ("ok", 20, 0), "idempotent"
    db = sqlite3.connect(db_path)
    assert db.execute("SELECT COUNT(*) FROM recipe_item WHERE item_id=77 AND recipe_id=1000").fetchone()[0] == 1
    new = dict(base); new[1000] = (15, 5); del new[1001]; new[2000] = (1, 5)       # changed, removed, added
    snap(d + "/b", "1.0.2", new)
    assert ic.run(d + "/b", db_path) == ("ok", 20, 3)
    q = lambda s: db.execute(s).fetchone()[0]
    assert q("SELECT removed_in_build IS NOT NULL FROM recipe WHERE id=1001") == 1
    assert q("SELECT last_changed_build IS NOT NULL FROM recipe WHERE id=1000") == 1
    assert q("SELECT last_changed_build IS NULL FROM recipe WHERE id=2000") == 1   # new, not "changed"
    snap(d + "/c", "1.0.3", {1000 + i: (10, 5) for i in range(5)})
    assert ic.run(d + "/c", db_path)[0] == "blocked", "anomaly"
    assert q("SELECT COUNT(*) FROM recipe WHERE removed_in_build IS NULL") == 20
print("ok test_client")
