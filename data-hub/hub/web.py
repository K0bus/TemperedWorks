"""REST API (spec §11) + server-rendered web UI. Run: .venv/bin/python -m hub.web  (127.0.0.1:8000)

Env: DB_PATH (hub.db), API_TOKEN (empty = no auth, local use only), HOST, PORT.
API: Authorization: Bearer TOKEN. Browser: sign in once on /login (cookie).
"""
import datetime, hmac, json, os
from typing import Optional
from fastapi import BackgroundTasks, Depends, FastAPI, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, JSONResponse, PlainTextResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from pydantic import BaseModel, Field
from . import export as export_mod, gaps as gaps_mod, jobs
from .legacy import connect

TPL = Jinja2Templates(directory=os.path.join(os.path.dirname(__file__), "templates"))
app = FastAPI(title="TemperedWorks Data Hub")
DB = lambda: os.environ.get("DB_PATH", "hub.db")
WOWHEAD = "https://www.wowhead.com/forever/"
ORIGIN_CONF = {"wowhead_ext": 2, "wiki": 0, "ingame": 4, "legacy": 0, "questie": 2}   # confidence by origin (spec §8)
FORCE_UNCONFIRMED = {"wowhead_ext", "wiki"}
TYPES = ("trainer", "vendor", "drop", "quest", "object", "reputation", "blueprint", "other")

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")

def get_db():
    db = connect(DB()); db.row_factory = __import__("sqlite3").Row
    try: yield db
    finally: db.close()

def authed(request: Request):
    tok = os.environ.get("API_TOKEN", "")
    if not tok: return
    given = (request.headers.get("authorization", "")[7:] if request.headers.get("authorization", "").startswith("Bearer ")
             else request.cookies.get("tw_token", ""))
    if not hmac.compare_digest(given, tok):
        if request.url.path.startswith("/api"): raise HTTPException(401, "invalid token")
        raise HTTPException(307, headers={"Location": "/login"})

# ---------- API ----------
api_deps = [Depends(authed)]

@app.get("/api/health", dependencies=api_deps)
def health(db=Depends(get_db)):
    last = {r["job"]: dict(r) for r in db.execute("SELECT job, MAX(started_at) started_at, status FROM import_run GROUP BY job")}
    b = db.execute("SELECT version FROM build ORDER BY id DESC LIMIT 1").fetchone()
    return {"status": "ok", "last_build": b and b["version"], "last_import": last}

HAS_DATA = "EXISTS (SELECT 1 FROM acquisition WHERE recipe_id=r.id AND origin='wowhead_ext')"
HAS_VISIT = "EXISTS (SELECT 1 FROM visit WHERE recipe_id=r.id)"
STATE_SQL = "CASE WHEN %s THEN 'data' WHEN %s THEN 'empty' ELSE 'none' END" % (HAS_DATA, HAS_VISIT)   # Wowhead collection state
VISIT_FILTER = {"none": "NOT (%s) AND NOT (%s)" % (HAS_DATA, HAS_VISIT), "empty": "NOT (%s) AND %s" % (HAS_DATA, HAS_VISIT), "data": HAS_DATA}

def recipe_where(profession, q, kind, new_only, visit=None):
    w, a = ["r.removed_in_build IS NULL"], []
    if profession: w.append("r.profession_id=?"); a.append(profession)
    if q: w.append("(r.name_en LIKE ? OR CAST(r.id AS TEXT)=?)"); a += ["%" + q + "%", q]
    if kind in gaps_mod.QUERIES: w.append("r.id IN (%s)" % gaps_mod.QUERIES[kind])
    if new_only: w.append("r.is_new_in_forever=1")
    if visit in VISIT_FILTER: w.append(VISIT_FILTER[visit])
    return " AND ".join(w), a

def recipe_rows(db, profession=None, q=None, kind=None, new_only=False, limit=50, offset=0, visit=None):
    w, a = recipe_where(profession, q, kind, new_only, visit)
    total = db.execute("SELECT COUNT(*) FROM recipe r WHERE " + w, a).fetchone()[0]
    rows = db.execute("""SELECT r.id, r.name_en, r.profession_id, p.name_en profession, r.skill_yellow,
        (SELECT COUNT(*) FROM acquisition WHERE recipe_id=r.id) acq,
        (SELECT MAX(confidence) FROM acquisition WHERE recipe_id=r.id AND status!='rejected') best, %s state
        FROM recipe r JOIN profession p ON p.id=r.profession_id WHERE %s ORDER BY p.name_en, r.skill_yellow, r.id LIMIT ? OFFSET ?""" % (STATE_SQL, w),
        a + [limit, offset]).fetchall()
    return total, [dict(r) for r in rows]

def collect_progress(db):
    """Wowhead collection progress over the recipes that still need a source (gap A or B): per profession todo / empty / data."""
    out = {}
    for r in db.execute("""SELECT p.name_en profession, %s state, COUNT(*) n FROM recipe r JOIN profession p ON p.id=r.profession_id
            WHERE r.removed_in_build IS NULL AND (r.id IN (%s) OR r.id IN (%s)) GROUP BY 1, 2""" % (STATE_SQL, gaps_mod.QUERIES["A"], gaps_mod.QUERIES["B"])):
        out.setdefault(r["profession"], {"none": 0, "empty": 0, "data": 0})[r["state"]] = r["n"]
    return out

@app.get("/api/recipes", dependencies=api_deps)
def api_recipes(profession: Optional[int] = None, q: Optional[str] = None, gap: Optional[str] = None, new: bool = False,
                visit: Optional[str] = None, limit: int = 50, offset: int = 0, db=Depends(get_db)):
    total, rows = recipe_rows(db, profession, q, gap, new, min(limit, 500), offset, visit)
    return {"total": total, "items": rows}

def recipe_detail(db, rid):
    r = db.execute("SELECT r.*, p.name_en profession FROM recipe r JOIN profession p ON p.id=r.profession_id WHERE r.id=?", (rid,)).fetchone()
    if not r: raise HTTPException(404, "recipe not found")
    return dict(r), [dict(x) for x in db.execute("SELECT * FROM recipe_reagent WHERE recipe_id=?", (rid,))], \
        [x[0] for x in db.execute("SELECT item_id FROM recipe_item WHERE recipe_id=?", (rid,))], \
        [dict(x) for x in db.execute("SELECT a.*, b.version build FROM acquisition a LEFT JOIN build b ON b.id=a.build_id WHERE recipe_id=? "
                                     "ORDER BY confidence DESC, type, id", (rid,))]

@app.get("/api/recipes/{rid}", dependencies=api_deps)
def api_recipe(rid: int, db=Depends(get_db)):
    r, reagents, items, acq = recipe_detail(db, rid)
    return {**r, "reagents": reagents, "recipe_items": items, "acquisitions": acq}

@app.get("/api/gaps", dependencies=api_deps)
def api_gaps(kind: str = "A", profession: Optional[int] = None, visit: Optional[str] = None, limit: int = 100, offset: int = 0, db=Depends(get_db)):
    if kind not in gaps_mod.QUERIES: raise HTTPException(422, "kind must be A, B, C or D")
    total, rows = recipe_rows(db, profession, None, kind, False, min(limit, 500), offset, visit)
    return {"kind": kind, "total": total, "items": rows}

@app.get("/api/gaps/next", dependencies=api_deps)
def api_gaps_next(after: int = 0, db=Depends(get_db)):
    for kind in "ABD":
        r = db.execute("SELECT r.id, r.name_en FROM recipe r WHERE r.id>? AND r.removed_in_build IS NULL AND r.id IN (%s) AND %s ORDER BY r.id LIMIT 1"
                       % (gaps_mod.QUERIES[kind], VISIT_FILTER["none"]), (after,)).fetchone()
        if r:
            items = [x[0] for x in db.execute("SELECT item_id FROM recipe_item WHERE recipe_id=?", (r["id"],))]
            return {"kind": kind, "recipe_id": r["id"], "name": r["name_en"], "url": "%sspell=%d" % (WOWHEAD, r["id"]),
                    "item_urls": ["%sitem=%d" % (WOWHEAD, i) for i in items]}
    return {"kind": None, "recipe_id": None}

class Item(BaseModel):
    recipe_id: Optional[int] = None    # either the recipe spell, or the recipe item that teaches it
    item_id: Optional[int] = None
    type: str
    npc_id: Optional[int] = None
    object_id: Optional[int] = None
    quest_id: Optional[int] = None
    zone: Optional[str] = None
    cost_copper: Optional[int] = Field(None, ge=0)
    drop_rate: Optional[float] = Field(None, ge=0, le=1)
    details: dict = {}

class Visit(BaseModel):
    page_type: str                      # spell | item
    ref_id: int                         # the spell id or item id of the page
    found: int = Field(ge=0)            # sources the page carried (0 = nothing on that page)

class RecipeItem(BaseModel):
    item_id: int
    recipe_id: int

class Batch(BaseModel):
    visits: list[Visit] = []
    recipe_items: list[RecipeItem] = []   # "this item teaches that recipe", seen on a spell page; lets item pages be attributed
    origin: str
    origin_ref: Optional[str] = None
    build: Optional[str] = None
    items: list[Item] = Field(max_length=2000)

@app.post("/api/ingest/acquisitions", dependencies=api_deps)
def ingest(b: Batch, db=Depends(get_db)):
    if b.origin not in ORIGIN_CONF or b.origin in ("legacy", "questie"): raise HTTPException(422, "origin not accepted here")
    bad = [i for i in b.items if i.type not in TYPES]
    if bad: raise HTTPException(422, "unknown type %r" % bad[0].type)
    if any(i.recipe_id is None and i.item_id is None for i in b.items): raise HTTPException(422, "recipe_id or item_id required")
    known = {r[0] for r in db.execute("SELECT id FROM recipe")}
    status = "unconfirmed" if b.origin in FORCE_UNCONFIRMED else "confirmed" if b.origin == "ingame" else "unconfirmed"
    saved = dup = unknown = 0
    with db:
        bid = None
        if b.build:
            db.execute("INSERT OR IGNORE INTO build(version, detected_at) VALUES (?,?)", (b.build, now()))
            bid = db.execute("SELECT id FROM build WHERE version=?", (b.build,)).fetchone()[0]
        for ri in b.recipe_items:
            if ri.recipe_id in known: db.execute("INSERT OR IGNORE INTO recipe_item VALUES (?,?)", (ri.item_id, ri.recipe_id))
        expanded = []   # an item id stands for every recipe it teaches
        for i in b.items:
            ids = [i.recipe_id] if i.recipe_id is not None else [r[0] for r in db.execute("SELECT recipe_id FROM recipe_item WHERE item_id=?", (i.item_id,))]
            expanded += [i.model_copy(update={"recipe_id": r}) for r in ids]
            if i.item_id is not None and i.recipe_id is None:   # a container item page: its sources belong to the recipes whose item comes out of it
                boxed = [r[0] for r in db.execute("SELECT DISTINCT recipe_id FROM acquisition WHERE type='other' AND json_extract(details_json,'$.container_item_id')=?", (i.item_id,))]
                expanded += [i.model_copy(update={"recipe_id": r, "details": {**i.details, "via_container": i.item_id}}) for r in boxed]
                ids += boxed
            if not ids: unknown += 1
        confirmed = 0
        for i in expanded:
            if i.recipe_id not in known: unknown += 1; continue
            if b.origin == "ingame":   # seen in game: an existing source of any origin becomes confirmed at level 4 (spec §8 rule 4)
                n = db.execute("UPDATE acquisition SET status='confirmed', confidence=MAX(confidence, 4) WHERE recipe_id=? AND type=? AND IFNULL(npc_id,0)=? "
                               "AND IFNULL(object_id,0)=? AND IFNULL(quest_id,0)=? AND origin!='ingame' AND status!='rejected'",
                               (i.recipe_id, i.type, i.npc_id or 0, i.object_id or 0, i.quest_id or 0)).rowcount
                if n: confirmed += n; continue
            if db.execute("SELECT 1 FROM acquisition WHERE recipe_id=? AND type=? AND origin=? AND IFNULL(npc_id,0)=? AND IFNULL(object_id,0)=? AND IFNULL(quest_id,0)=? AND (type!='other' OR details_json=?)",
                          (i.recipe_id, i.type, b.origin, i.npc_id or 0, i.object_id or 0, i.quest_id or 0, json.dumps(i.details))).fetchone(): dup += 1; continue
            db.execute("""INSERT INTO acquisition(recipe_id,type,npc_id,object_id,quest_id,zone,cost_copper,drop_rate,details_json,origin,origin_ref,build_id,status,confidence,fetched_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""", (i.recipe_id, i.type, i.npc_id, i.object_id, i.quest_id, i.zone, i.cost_copper, i.drop_rate,
                json.dumps(i.details), b.origin, b.origin_ref, bid, status, ORIGIN_CONF[b.origin], now())); saved += 1
        for v in b.visits:   # a visited page is recorded even when it had nothing: the queue skips it afterwards
            if v.page_type not in ("spell", "item"): raise HTTPException(422, "bad page_type")
            rids = [v.ref_id] if v.page_type == "spell" else [r[0] for r in db.execute("SELECT recipe_id FROM recipe_item WHERE item_id=?", (v.ref_id,))]
            for rid in [r for r in rids if r in known]:
                db.execute("INSERT INTO visit VALUES (?,?,?,?,?,?,?) ON CONFLICT(recipe_id,page_type,origin) DO UPDATE SET found=excluded.found, "
                           "visited_at=excluded.visited_at, url=excluded.url, ref_id=excluded.ref_id", (rid, v.page_type, v.ref_id, b.origin, b.origin_ref, v.found, now()))
    return {"saved": saved, "duplicates": dup, "unknown_recipe": unknown, **({"confirmed_existing": confirmed} if b.origin == "ingame" else {})}

class StatusIn(BaseModel):
    status: str

@app.post("/api/acquisitions/{aid}/status", dependencies=api_deps)
def set_status(aid: int, s: StatusIn, db=Depends(get_db)):
    if s.status not in ("confirmed", "rejected", "conflicting", "unconfirmed"): raise HTTPException(422, "bad status")
    with db:
        if not db.execute("UPDATE acquisition SET status=? WHERE id=?", (s.status, aid)).rowcount: raise HTTPException(404, "not found")
    return {"id": aid, "status": s.status}

@app.get("/api/version", dependencies=api_deps)
def api_version():
    """Changes whenever the database is written (any commit touches the file): the pages poll it to refresh themselves."""
    return {"v": sum(os.stat(f).st_mtime_ns for f in (DB(), DB() + "-wal") if os.path.exists(f))}

@app.get("/api/progress", dependencies=api_deps)
def api_progress(db=Depends(get_db)):
    return collect_progress(db)

@app.get("/api/export/lua", dependencies=api_deps)
def api_export(max_drops: int = export_mod.MAX_DROPS, db=Depends(get_db)):
    text, _ = export_mod.build(db, max_drops)
    return PlainTextResponse(text, headers={"Content-Disposition": 'attachment; filename="RecipeSources.lua"'})

@app.get("/api/export/reagents", dependencies=api_deps)
def api_export_reagents(db=Depends(get_db)):
    text, _ = export_mod.build_reagents(db)
    return PlainTextResponse(text, headers={"Content-Disposition": 'attachment; filename="ReagentSources.lua"'})

@app.get("/api/imports", dependencies=api_deps)
def api_imports(limit: int = 50, db=Depends(get_db)):
    return [dict(r) for r in db.execute("SELECT * FROM import_run ORDER BY id DESC LIMIT ?", (min(limit, 500),))]

@app.post("/api/jobs/{name}/run", dependencies=api_deps)
def run_job(name: str, bg: BackgroundTasks):
    if name not in jobs.JOBS: raise HTTPException(404, "unknown job")
    bg.add_task(jobs.run_job, name, DB())
    return {"started": name}

# ---------- Web UI ----------
def page(request, name, **ctx):
    return TPL.TemplateResponse(request, name, {"wowhead": WOWHEAD, **ctx})

@app.get("/login", response_class=HTMLResponse)
def login_form(request: Request):
    return page(request, "login.html", error=None)

@app.post("/login")
def login(request: Request, token: str = Form("")):
    if not hmac.compare_digest(token, os.environ.get("API_TOKEN", "")): return page(request, "login.html", error="Jeton invalide")
    r = RedirectResponse("/", 303); r.set_cookie("tw_token", token, httponly=True, samesite="strict"); return r

@app.get("/", response_class=HTMLResponse, dependencies=api_deps)
def dashboard(request: Request, db=Depends(get_db)):
    h = health(db)
    alerts = [dict(r) for r in db.execute("SELECT * FROM alert_log ORDER BY id DESC LIMIT 8")]
    return page(request, "dashboard.html", progress=sorted(collect_progress(db).items()), h=h, per=sorted(gaps_mod.report(db).items()), alerts=alerts, nav="home",
                total=db.execute("SELECT COUNT(*) FROM acquisition").fetchone()[0])

@app.get("/recipes", response_class=HTMLResponse, dependencies=api_deps)
def recipes_page(request: Request, profession: str = "", q: str = "", gap: str = "", new: bool = False, visit: str = "", page_no: int = 1, db=Depends(get_db)):
    size = 50
    profession = int(profession) if profession.isdigit() else None   # the filter form sends "" for "Tous"
    total, rows = recipe_rows(db, profession, q or None, gap or None, new, size, (page_no - 1) * size, visit or None)
    profs = [dict(r) for r in db.execute("SELECT id, name_en FROM profession ORDER BY name_en")]
    return page(request, "recipes.html", rows=rows, total=total, profs=profs, nav="gaps" if gap else "recipes", pages=(total + size - 1) // size,
                f=dict(profession=profession, q=q, gap=gap, new=new, visit=visit, page_no=page_no))

@app.get("/recipes/{rid}", response_class=HTMLResponse, dependencies=api_deps)
def recipe_page(request: Request, rid: int, all: bool = False, db=Depends(get_db)):
    r, reagents, items, acq = recipe_detail(db, rid)
    shown = acq if all else [a for a in acq if a["type"] not in ("drop", "object")] + [a for a in acq if a["type"] in ("drop", "object")][:20]
    visits = [dict(v) for v in db.execute("SELECT * FROM visit WHERE recipe_id=? ORDER BY visited_at DESC", (rid,))]
    return page(request, "recipe.html", visits=visits, r=r, reagents=reagents, items=items, acq=shown, hidden=len(acq) - len(shown), nav="recipes")

@app.post("/acquisitions/{aid}/status", dependencies=api_deps)
def ui_status(aid: int, status: str = Form(...), back: str = Form("/"), db=Depends(get_db)):
    set_status(aid, StatusIn(status=status), db); return RedirectResponse(back if back.startswith("/") else "/", 303)

@app.get("/imports", response_class=HTMLResponse, dependencies=api_deps)
def imports_page(request: Request, started: str = "", db=Depends(get_db)):
    return page(request, "imports.html", runs=api_imports(100, db), jobs=sorted(jobs.JOBS), started=started, nav="imports")

@app.post("/jobs/{name}/run", dependencies=api_deps)
def ui_run(name: str, bg: BackgroundTasks):
    run_job(name, bg); return RedirectResponse("/imports?started=" + name, 303)

@app.get("/export", response_class=HTMLResponse, dependencies=api_deps)
def export_page(request: Request, max_drops: int = export_mod.MAX_DROPS, db=Depends(get_db)):
    text, stats = export_mod.build(db, max_drops)
    return page(request, "export.html", stats=stats, preview="\n".join(text.splitlines()[:60]), size=len(text.encode()), max_drops=max_drops, nav="export")

@app.get("/diff", response_class=HTMLResponse, dependencies=api_deps)
def diff_page(request: Request, build: str = "", db=Depends(get_db)):
    builds = [r["version"] for r in db.execute("SELECT version FROM build ORDER BY id DESC")]
    cur = build or (builds[0] if builds else "")
    q = lambda col: [dict(r) for r in db.execute("SELECT r.id, r.name_en, p.name_en profession FROM recipe r JOIN profession p ON p.id=r.profession_id "
                     "WHERE r.%s=(SELECT id FROM build WHERE version=?) ORDER BY p.name_en, r.id" % col, (cur,))]
    return page(request, "diff.html", builds=builds, cur=cur, added=q("first_seen_build"), changed=q("last_changed_build"), removed=q("removed_in_build"), nav="diff")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host=os.environ.get("HOST", "127.0.0.1"), port=int(os.environ.get("PORT", "8000")))
