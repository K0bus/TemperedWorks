"""Send what the in-game scanner saw (TemperedWorks SavedVariables) to the Data Hub as origin 'ingame' (confidence 4).

Usage: python3 -m hub.scan_import SAVEDVARIABLES.lua [--hub http://127.0.0.1:8000] [--token T] [--dry-run]
The file is WTF/Account/<ACCOUNT>/SavedVariables/TemperedWorks.lua (or a tester's copy). Only entries with an NPC / object id are
sent (older saved entries have just a name, in the client's language, which cannot be matched). Spec §14: an observation that matches
an existing source confirms it; a new one is added as confirmed.
"""
import json, os, re, sys, urllib.request

TOKEN = re.compile(r'\s*(?:--[^\n]*)?')   # whitespace and comments

def parse_lua(text):
    """{name: value} of the top-level `Name = value` assignments of a SavedVariables file (tables, strings, numbers, booleans, nil)."""
    pos = 0
    def skip():
        nonlocal pos
        while True:
            m = TOKEN.match(text, pos)
            if m.end() == pos: return
            pos = m.end()
    def value():
        nonlocal pos
        skip(); c = text[pos]
        if c == "{": return table()
        if c in "\"'":
            out, pos2 = [], pos + 1
            while text[pos2] != c:
                if text[pos2] == "\\":
                    pos2 += 1; esc = text[pos2]
                    if esc.isdigit():
                        d = re.match(r"\d{1,3}", text[pos2:]).group(); out.append(chr(int(d))); pos2 += len(d) - 1
                    else: out.append({"n": "\n", "t": "\t", "r": "\r"}.get(esc, esc))
                else: out.append(text[pos2])
                pos2 += 1
            pos = pos2 + 1; return "".join(out)
        m = re.compile(r"nil|true|false|-?\d+\.?\d*(?:[eE][+-]?\d+)?|-?inf|nan|0x[0-9a-fA-F]+").match(text, pos)
        if not m: raise ValueError("unexpected %r at %d" % (text[pos:pos + 20], pos))
        pos = m.end(); w = m.group()
        if w in ("nil", "true", "false"): return {"nil": None, "true": True, "false": False}[w]
        if w.startswith("0x"): return int(w, 16)
        if "inf" in w or w == "nan": return float(w)
        f = float(w); return int(f) if f == int(f) and "." not in w and "e" not in w.lower() else f
    def table():
        nonlocal pos
        pos += 1; keyed, arr = {}, []
        while True:
            skip()
            if text[pos] == "}": pos += 1; return keyed if keyed and not arr else (arr if not keyed else {**{i + 1: v for i, v in enumerate(arr)}, **keyed})
            if text[pos] == ",": pos += 1; continue
            if text[pos] == "[":
                pos += 1; k = value(); skip(); pos += 1       # ]
                skip(); pos += 1                              # =
                keyed[k] = value()
            else:
                m = re.compile(r"([A-Za-z_]\w*)\s*=(?!=)").match(text, pos)
                if m: pos = m.end(); keyed[m.group(1)] = value()
                else: arr.append(value())
    out = {}
    while True:
        skip()
        if pos >= len(text): return out
        m = re.compile(r"([A-Za-z_]\w*)\s*=").match(text, pos)
        if not m: raise ValueError("expected an assignment at %d" % pos)
        pos = m.end(); out[m.group(1)] = value()

def batches(db):
    """Group the scanner's entries by build: {build: [ingest item]}, plus the number skipped for lack of an id."""
    out, skipped = {}, 0
    src = (db or {}).get("sources") or {}
    for bucket, key_field in (("item", "item_id"), ("spell", "recipe_id")):
        for key, entries in (src.get(bucket) or {}).items():
            for e in (entries.values() if isinstance(entries, dict) else entries):
                if not isinstance(e, dict) or e.get("origin") != "ingame": continue
                npc, obj = e.get("id"), e.get("obj")
                if not (npc or obj) or e.get("kind") not in ("vendor", "drop", "trainer"): skipped += 1; continue
                item = {key_field: int(key), "type": "object" if obj else e["kind"], "details": {k: e[k] for k in ("npc", "map", "x", "y", "at") if k in e}}
                item["details"]["name"] = item["details"].pop("npc", None)
                item["object_id" if obj else "npc_id"] = obj or npc
                if e.get("cost"): item["cost_copper"] = int(e["cost"])
                out.setdefault(e.get("build"), []).append(item)
    return out, skipped

def post(url, token, body):
    req = urllib.request.Request(url.rstrip("/") + "/api/ingest/acquisitions", json.dumps(body).encode(),
                                 {"Content-Type": "application/json", "User-Agent": "tw-data-hub/0.1", **({"Authorization": "Bearer " + token} if token else {})})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)

if __name__ == "__main__":
    a = sys.argv[1:]
    def opt(flag, default=None):
        if flag not in a: return default
        i = a.index(flag); v = a[i + 1]; del a[i:i + 2]; return v
    hub, token, dry = opt("--hub", "http://127.0.0.1:8000"), opt("--token", os.environ.get("API_TOKEN", "")), "--dry-run" in a
    if dry: a.remove("--dry-run")
    saved = parse_lua(open(a[0], encoding="utf-8").read())
    groups, skipped = batches(saved.get("TemperedWorksDB") or saved.get("CraftwrightDB"))
    print("%d build(s), %d entries, %d skipped (no NPC / object id)" % (len(groups), sum(map(len, groups.values())), skipped))
    for build, items in groups.items():
        body = {"origin": "ingame", "origin_ref": "SavedVariables " + os.path.basename(a[0]), "build": build, "items": items}
        print(build, json.dumps(body)[:200] + "…" if dry else post(hub, token, body))
