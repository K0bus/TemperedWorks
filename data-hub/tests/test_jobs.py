import json, os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))
from hub import jobs
from hub.legacy import connect
import test_client

sent = []
jobs.send = lambda text: sent.append(text) or True

with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "t.db"); db = connect(p)
    jobs.SNAP = d
    base = {1000 + i: (10, 5) for i in range(20)}
    def export(out): test_client.snap(out, "1.0.1", base)
    assert jobs.job_check_build(db, "1.0.1", export) == ("ok", "1.0.1")
    kinds = [r[0] for r in db.execute("SELECT kind FROM alert_log ORDER BY id")]
    assert kinds == ["new_build", "gaps"], kinds
    assert jobs.job_check_build(db, "1.0.1", export)[0] == "skipped"           # same build: nothing to do
    assert jobs.alert(db, "gaps", {"A": 1}) and not jobs.alert(db, "gaps", {"A": 1}), "24 h dedupe"
    assert len(sent) == 3
    jobs.JOBS["boom"] = lambda db: 1 / 0                                         # failure alerts and is logged, never raises
    assert jobs.run_job("boom", p) == "failed"
    assert db.execute("SELECT COUNT(*) FROM alert_log WHERE kind='import_failed'").fetchone()[0] == 1
    assert jobs.due(db, "digest") and jobs.run_job("digest", p) == "ok" and not jobs.due(db, "digest")
print("ok test_jobs")
