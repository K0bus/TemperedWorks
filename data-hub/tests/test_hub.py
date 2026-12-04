import os, sqlite3, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from hub import legacy, gaps

DATA = os.path.join(os.path.dirname(__file__), "..", "..", "TemperedWorks", "Data")
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "t.db")
    a = legacy.run(DATA, p); b = legacy.run(DATA, p)  # idempotent
    assert a == b and a[0] > 1000 and a[1] > 100, (a, b)
    db = sqlite3.connect(p)
    assert db.execute("SELECT COUNT(*) FROM recipe").fetchone()[0] == a[0] - 1  # spell 461692 is listed under two professions (first wins)
    assert db.execute("SELECT COUNT(*) FROM acquisition").fetchone()[0] == a[1]
    g = gaps.gaps(db)
    assert g["A"] and g["B"] and not (g["A"] & g["B"]), "A/B must be disjoint"
    assert sum(d["total"] for d in gaps.report(db).values()) == a[0] - 1
print("ok test_hub")
