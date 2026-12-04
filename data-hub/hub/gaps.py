"""Gap lists A/B/C/D (spec §8) and the per-profession report. Usage: python3 -I -m hub.gaps DB_PATH"""
import sqlite3, sys

QUERIES = {
    "A": "SELECT id FROM recipe WHERE removed_in_build IS NULL AND id NOT IN (SELECT recipe_id FROM acquisition WHERE status!='rejected')",
    "B": """SELECT r.id FROM recipe r WHERE r.removed_in_build IS NULL AND EXISTS (SELECT 1 FROM acquisition WHERE recipe_id=r.id)
            AND NOT EXISTS (SELECT 1 FROM acquisition WHERE recipe_id=r.id AND (status='confirmed' OR confidence>=2) AND status!='rejected')""",
    "C": "SELECT id FROM recipe WHERE last_changed_build = (SELECT MAX(id) FROM build)",
    "D": "SELECT DISTINCT recipe_id FROM acquisition WHERE status='conflicting'",
}

def gaps(db):
    return {k: {r[0] for r in db.execute(q)} for k, q in QUERIES.items()}

def report(db):
    g = gaps(db)
    rows = db.execute("SELECT r.id, p.name_en, p.id FROM recipe r JOIN profession p ON p.id=r.profession_id WHERE r.removed_in_build IS NULL").fetchall()
    per = {}
    for rid, prof, pid in rows:
        d = per.setdefault(prof, dict(id=pid, total=0, A=0, B=0, C=0, D=0)); d["total"] += 1
        for k in "ABCD": d[k] += rid in g[k]
    return per

if __name__ == "__main__":
    print("%-20s %6s %6s %6s %6s %6s" % ("profession", "total", "A", "B", "C", "D"))
    for p, d in sorted(report(sqlite3.connect(sys.argv[1])).items()):
        print("%-20s %6d %6d %6d %6d %6d" % (p, d["total"], d["A"], d["B"], d["C"], d["D"]))
