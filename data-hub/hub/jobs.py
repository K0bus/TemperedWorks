"""Scheduled jobs, alerts and the scheduler loop (spec §9, §10). Stdlib only: no APScheduler, the schedule is 3 lines.

    python3 -m hub.jobs run NAME [DB]     # check_build | questie | gaps | digest
    python3 -m hub.jobs serve [DB]        # run due jobs forever (checks every minute)

Env: ALERT_CHANNEL (discord|ntfy, empty = log only), ALERT_WEBHOOK_URL, STALE_DAYS (default 14), CASC_PRODUCT.
"""
import datetime, json, os, subprocess, sys, time, urllib.request
from . import gaps as gaps_mod, import_client, import_questie
from .legacy import connect

HERE = os.path.dirname(os.path.abspath(__file__))
SNAP = os.path.join(HERE, "..", "snapshots")
PRODUCT = os.environ.get("CASC_PRODUCT", "wow_classic_beta")
DAY, WEEK = 86400, 7 * 86400
SCHEDULE = {"check_build": DAY, "questie": WEEK, "digest": WEEK}   # seconds between runs

def now():
    return datetime.datetime.now(datetime.timezone.utc)

def send(text):
    """Deliver to the configured channel; returns True when sent. Overridable in tests."""
    url, ch = os.environ.get("ALERT_WEBHOOK_URL"), os.environ.get("ALERT_CHANNEL", "")
    if not url or not ch: return False
    body = json.dumps({"content": text}).encode() if ch == "discord" else text.encode()
    hdr = {"User-Agent": "tw-data-hub/0.1", "Content-Type": "application/json" if ch == "discord" else "text/plain"}
    urllib.request.urlopen(urllib.request.Request(url, body, hdr), timeout=30).close()
    return True

def alert(db, kind, payload):
    """Log + send an alert, unless the same one was logged in the last 24 h."""
    p = json.dumps(payload, sort_keys=True)
    since = (now() - datetime.timedelta(hours=24)).isoformat(timespec="seconds")
    if db.execute("SELECT 1 FROM alert_log WHERE kind=? AND payload_json=? AND created_at>?", (kind, p, since)).fetchone():
        return False
    try: ok = send("[TemperedWorks hub] %s %s" % (kind, p))
    except OSError: ok = False
    with db:
        db.execute("INSERT INTO alert_log(created_at,kind,payload_json,sent) VALUES (?,?,?,?)", (now().isoformat(timespec="seconds"), kind, p, int(ok)))
    return True

def gap_counts(db):
    return {k: len(v) for k, v in gaps_mod.gaps(db).items()}

def job_gaps(db):
    c = gap_counts(db); alert(db, "gaps", c); return "ok", c

def latest_build(product=PRODUCT):
    req = urllib.request.Request("https://us.version.battle.net/v2/products/%s/versions" % product, headers={"User-Agent": "tw-data-hub/0.1"})
    rows = urllib.request.urlopen(req, timeout=30).read().decode().splitlines()
    return rows[2].split("|")[5]    # first region line, VersionsName column

def job_check_build(db, latest=None, export=None):
    """New build -> casc export + import_client + gaps. `latest`/`export` are injectable for tests."""
    latest = latest or latest_build()
    last = db.execute("SELECT source_ref FROM import_run WHERE job='client' AND status='ok' ORDER BY id DESC LIMIT 1").fetchone()
    if last and last[0] == latest: return "skipped", latest
    out = os.path.join(SNAP, "client_" + latest)
    (export or (lambda o: subprocess.run(["node", os.path.join(HERE, "..", "casc", "export.mjs"), o, PRODUCT], check=True)))(out)
    status, rows, changed = import_client.run(out, db.execute("PRAGMA database_list").fetchone()[2])
    if status == "blocked": alert(db, "import_blocked", {"job": "client", "build": latest, "rows": rows})
    else: alert(db, "new_build", {"build": latest, "recipes": rows, "changed_or_removed": changed}); job_gaps(db)
    return status, latest

def job_questie(db):
    path = db.execute("PRAGMA database_list").fetchone()[2]
    d = os.path.join(SNAP, "questie")
    import_questie.fetch(d)
    status, items, n = import_questie.run(d, path)
    if status == "blocked": alert(db, "import_blocked", {"job": "questie", "items": items})
    elif status == "ok": job_gaps(db)
    else:
        ok = db.execute("SELECT MAX(started_at) FROM import_run WHERE job='questie' AND status='ok'").fetchone()[0]
        stale = int(os.environ.get("STALE_DAYS", "14"))
        if ok and (now() - datetime.datetime.fromisoformat(ok)).days >= stale: alert(db, "source_stale", {"job": "questie", "since": ok[:10]})
    return status, n

def job_digest(db):
    per = gaps_mod.report(db)
    alert(db, "digest", {"gaps": gap_counts(db), "recipes": sum(d["total"] for d in per.values()), "week": now().strftime("%G-W%V")})
    return "ok", None

JOBS = {"check_build": job_check_build, "questie": job_questie, "gaps": job_gaps, "digest": job_digest}
LOGS_ITSELF = {"questie"}   # these write their own import_run rows

def run_job(name, db_path):
    db = connect(db_path); t = now().isoformat(timespec="seconds")
    try:
        status, info = JOBS[name](db)
        err = None
    except Exception as e:  # a failed job must alert, never kill the scheduler
        status, info, err = "failed", None, "%s: %s" % (type(e).__name__, e)
        alert(db, "import_failed", {"job": name, "error": err})
    if name not in LOGS_ITSELF:
        with db:
            db.execute("INSERT INTO import_run(job,started_at,finished_at,status,source_ref,error) VALUES (?,?,?,?,?,?)",
                       (name, t, now().isoformat(timespec="seconds"), status, info if isinstance(info, str) else None, err))
    return status

def due(db, name, t=None):
    last = db.execute("SELECT MAX(started_at) FROM import_run WHERE job=?", (name,)).fetchone()[0]
    return not last or (t or now()) - datetime.datetime.fromisoformat(last) >= datetime.timedelta(seconds=SCHEDULE[name])

def serve(db_path, tick=60):
    while True:
        db = connect(db_path)
        for name in SCHEDULE:
            if due(db, name): print(now().isoformat(timespec="seconds"), name, run_job(name, db_path), flush=True)
        db.close(); time.sleep(tick)

if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "run": print(run_job(a[1], a[2] if len(a) > 2 else "hub.db"))
    elif a[0] == "serve": serve(a[1] if len(a) > 1 else "hub.db")
