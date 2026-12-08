#!/usr/bin/env python3
"""Generate docs/blizzard-api/reference/ (one note per API system) from Blizzard's generated API documentation.

  python3 -I Tools/gen_api_reference.py <wow-ui-source checkout> [--out docs/blizzard-api/reference]

The checkout is Gethe/wow-ui-source, branch `forever` (Interface/AddOns/Blizzard_APIDocumentationGenerated). The tables are
loaded by luajit through Tools/gen_api_reference_dump.lua. Each function is cross-checked against tests/fixtures/api_reference.txt
(present/absent/unverified in the real client, filled by /tw selftest) and Data/ApiList.lua (what the addon calls).
Do not edit the output by hand: rerun this script. shortcut: one note per system, table-only systems grouped by letter.
"""
import collections, json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ADDON = ROOT / "TemperedWorks"


def load(src):
    d = src / "Interface" / "AddOns" / "Blizzard_APIDocumentationGenerated"
    out = subprocess.run(["luajit", str(ADDON / "Tools" / "gen_api_reference_dump.lua"), str(d)], capture_output=True, check=True)
    return json.loads(out.stdout)


def status_map():
    ref = {}
    p = ROOT / "tests" / "fixtures" / "api_reference.txt"
    for line in p.read_text().splitlines():
        if line.strip():
            st, n = line.split(" ", 1)
            ref[n.strip()] = st
    used = set(re.findall(r'"([^"]+)"', (ADDON / "Data" / "ApiList.lua").read_text()))
    return ref, used


def usage_scan(src, names):
    """{name: (calls, [packages])}: how Blizzard's own UI calls each documented function (a hint of its role and context)."""
    pat = re.compile(r"(?<![\w.:])((?:C_\w+\.)?[A-Za-z_]\w*)\s*\(")
    counts, pkgs = collections.Counter(), collections.defaultdict(collections.Counter)
    for f in (src / "Interface" / "AddOns").rglob("*.lua"):
        parts = f.relative_to(src / "Interface" / "AddOns").parts
        if parts[0] == "Blizzard_APIDocumentationGenerated": continue
        for m in pat.finditer(f.read_text(errors="replace")):
            n = m.group(1)
            if n in names:
                counts[n] += 1
                pkgs[n][parts[0].replace("Blizzard_", "")] += 1
    return {n: (c, [p for p, _ in pkgs[n].most_common(3)]) for n, c in counts.items()}


def load_scan(path):
    """tests/fixtures/api_scan.json (Tools/import_apiscan.py) or None: what the real client exposes."""
    if not path.exists():
        return None
    d = json.loads(path.read_text())
    d["funcset"] = set(d["funcs"])
    d["methodset"] = {m for v in d["methods"].values() for m in v}
    return d


def typ(a):
    t = a.get("Type", "?")
    if a.get("InnerType"): t += "<%s>" % a["InnerType"]
    return t


def arg(a, withdefault=True):
    s = "%s: %s" % (a.get("Name", "?"), typ(a))
    if a.get("Nilable"): s += "?"
    if withdefault and a.get("Default") is not None: s += " = %s" % a["Default"]
    return s


FLAG_SKIP = {"Name", "Type", "Arguments", "Returns", "Documentation", "Payload", "LiteralName", "Namespace", "Environment"}


def flags(x):
    out = []
    for k, v in sorted(x.items()):
        if k in FLAG_SKIP: continue
        out.append(k if v is True or isinstance(v, (list, dict)) else "%s=%s" % (k, v))
    return out


def full(sysd, f):
    ns = sysd.get("Namespace")
    return "%s.%s" % (ns, f["Name"]) if ns else f["Name"]


def fn_md(sysd, f, ref, used, use, scan=None):
    name = full(sysd, f)
    sig = "%s(%s)" % (name, ", ".join(a.get("Name", "?") for a in f.get("Arguments", [])))
    rets = ", ".join(r.get("Name", "?") for r in f.get("Returns", []))
    s = "### `%s%s`\n" % (sig, (" -> " + rets) if rets else "")
    st = ref.get(name)
    if scan:  # the scan lists every function the client has: it beats the hand-filled reference
        st = "present" if (name in scan["funcset"] or name in scan["methodset"]) else "absent"
    mark = []
    if st == "present": mark.append("**verifie en jeu : present**")
    elif st == "absent": mark.append("**en jeu : ABSENT** (la doc le liste)")
    elif st == "unverified": mark.append("non verifie en jeu")
    if name in used: mark.append("utilise par TemperedWorks")
    if mark: s += "- Statut : " + " ; ".join(mark) + "\n"
    if f.get("Documentation"): s += "- Role : " + " ".join(f["Documentation"]) + "\n"
    if name in use: s += "- Usage dans l'UI Blizzard : %d appels (%s)\n" % (use[name][0], ", ".join(use[name][1]))
    if f.get("Arguments"): s += "- Arguments : " + "; ".join(arg(a) for a in f["Arguments"]) + "\n"
    if f.get("Returns"): s += "- Retours : " + "; ".join(arg(r, False) for r in f["Returns"]) + "\n"
    fl = flags(f)
    if fl: s += "- Restrictions : " + ", ".join(fl) + "\n"
    return s


def ev_md(e):
    s = "### `%s`\n" % e["LiteralName"]
    if e.get("Documentation"): s += "- Role : " + " ".join(e["Documentation"]) + "\n"
    if e.get("Payload"): s += "- Arguments : " + "; ".join(arg(p) for p in e["Payload"]) + "\n"
    else: s += "- Arguments : aucun documente\n"
    fl = [k for k in flags(e) if k not in ("SynchronousEvent",)]
    if fl: s += "- Restrictions : " + ", ".join(fl) + "\n"
    return s


def tb_md(t):
    s = "### `%s` (%s)\n" % (t["Name"], t["Type"])
    if t.get("Documentation"): s += "- Role : " + " ".join(t["Documentation"]) + "\n"
    fields = t.get("Fields", [])
    if t["Type"] == "Enumeration":
        s += "- Valeurs : " + ", ".join("%s=%s" % (f["Name"], f.get("EnumValue")) for f in fields) + "\n"
    elif t["Type"] == "Constants":
        s += "- Constantes : " + ", ".join("%s = %s (%s)" % (f["Name"], f.get("Value"), f.get("Type")) for f in fields) + "\n"
    elif fields:
        s += "- Champs : " + "; ".join(arg(f) for f in fields) + "\n"
    return s


def head(title, tags, intro):
    return "---\ntitle: %s\ntype: reference\ntags: [%s]\n---\n\n%s\n\n" % (title, ", ".join(tags), intro)


def write_scan_note(out, systems, scan, gen, documented):
    """scan-en-jeu.md: the real client against Blizzard's documentation (functions, widget methods, enums)."""
    b = scan.get("build") or {}
    widget_doc = {f["Name"] for sy in systems if not sy.get("Namespace") for f in sy.get("Functions", []) if re.search(r"(Simple|FrameAPI|FrameScript)", sy.get("Name", ""))}
    other_doc = {n for n in documented if "." in n and n.split(".")[0] not in ("math", "string", "table")}  # Lua standard tables are not scanned
    objectish = lambda sy: bool(sy.get("ObjectType")) or re.search(r"(API|Script)$|^(Simple|FrameAPI)", sy.get("Name", "")) is not None
    # documented as global functions but really methods of widget/userdata objects: only the scanned widget types can tell
    doc_globals = {f["Name"] for sy in systems if not sy.get("Namespace") and not objectish(sy) for f in sy.get("Functions", [])}
    absent = sorted(n for n in other_doc if n not in scan["funcset"])
    by_ns = collections.Counter(n.split(".")[0] for n in absent)
    absent_g = sorted(n for n in doc_globals if n not in scan["funcset"] and n not in scan["methodset"])
    extra = sorted(n for n in scan["funcset"] if n not in documented)
    extra_m = sorted(m for m in scan["methodset"] if m not in widget_doc and m not in documented)
    denums = {t["Name"]: {f["Name"]: f.get("EnumValue") for f in t.get("Fields", [])} for sy in systems for t in sy.get("Tables", []) if t["Type"] == "Enumeration"}
    miss_enum = sorted(n for n in denums if n not in scan["enums"])
    extra_enum = sorted(n for n in scan["enums"] if n not in denums)
    diff = []
    for n in sorted(set(denums) & set(scan["enums"])):
        for m, v in denums[n].items():
            if m not in scan["enums"][n]: diff.append("%s.%s absent (doc %s)" % (n, m, v))
            elif scan["enums"][n][m] != v: diff.append("%s.%s = %s en jeu, %s dans la doc" % (n, m, scan["enums"][n][m], v))
        for m in scan["enums"][n]:
            if m not in denums[n]: diff.append("%s.%s present en jeu, non documente" % (n, m))
    def lst(xs, cap=400):
        return ", ".join("`%s`" % x for x in xs[:cap]) + (" ... (+%d)" % (len(xs) - cap) if len(xs) > cap else "") if xs else "aucun"
    t = head("Ref API - scan en jeu contre la doc (client %s)" % b.get("build"), ["blizzard-api", "reference", "generated", "scan"],
             gen + "\n\nSource : `/tw apiscan` (client %s build %s, interface %s, locale %s) importe dans `tests/fixtures/api_scan.json`. Voir [[blizzard-api/methode-et-sondes]]." % (b.get("version"), b.get("build"), b.get("toc"), scan.get("locale")))
    t += "\n## Chiffres\n\n- fonctions listees en jeu : %d (membres `C_*` et globales Blizzard) ; types de widgets : %d ; enums : %d\n- documentees (namespace `C_*` etc.) mais absentes en jeu : %d ; globales documentees absentes : %d\n- presentes en jeu et non documentees : %d ; methodes de widget non documentees : %d\n- enums de la doc absentes en jeu : %d ; enums en jeu non documentes : %d ; ecarts de valeur ou de membre : %d\n" % (
        len(scan["funcs"]), len(scan["methods"]), len(scan["enums"]), len(absent), len(absent_g), len(extra), len(extra_m), len(miss_enum), len(extra_enum), len(diff))
    t += "\n## Documentees (`Namespace.Fonction`) mais ABSENTES en jeu\n\nPar namespace : " + ", ".join("`%s` (%d)" % (k, v) for k, v in by_ns.most_common()) + "\n\n" + lst(absent) + "\n"
    t += "\n## Fonctions globales documentees mais absentes en jeu\n\n(les methodes d'objets - widgets, courbes, durees... - sont exclues : le scan ne couvre que 16 types de widgets)\n\n" + lst(absent_g) + "\n"
    t += "\n## Presentes en jeu, NON documentees\n\nSignature inconnue : a sonder.\n\n" + lst(extra) + "\n"
    t += "\n## Methodes de widget non documentees\n\n" + lst(extra_m) + "\n"
    t += "\n## Methodes par type de widget\n\n" + "\n".join("- **%s** : %d methodes" % (k, len(v)) for k, v in sorted(scan["methods"].items())) + "\n"
    t += "\n## Enums\n\nAbsents en jeu : " + lst(miss_enum) + "\n\nNon documentes : " + lst(extra_enum) + "\n\nEcarts :\n\n" + "\n".join("- " + d for d in diff[:300]) + ("\n- ... (+%d)" % (len(diff) - 300) if len(diff) > 300 else "") + "\n"
    (out / "scan-en-jeu.md").write_text(t)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    out = ROOT / "docs" / "blizzard-api" / "reference"
    if "--out" in sys.argv: out = Path(sys.argv[sys.argv.index("--out") + 1])
    skip = {sys.argv[i + 1] for i, a in enumerate(sys.argv) if a in ("--out", "--scan")}
    args = [a for a in args if a not in skip]
    src = Path(args[0])
    build = (src / "version.txt").read_text().strip()
    systems = load(src)
    ref, used = status_map()
    names = {full(s, f) for s in systems for f in s.get("Functions", [])}
    use = usage_scan(src, names)
    scan = load_scan(Path(sys.argv[sys.argv.index("--scan") + 1]) if "--scan" in sys.argv else ROOT / "tests" / "fixtures" / "api_scan.json")
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.md"): old.unlink()
    gen = "> Genere par `TemperedWorks/Tools/gen_api_reference.py` d'apres la doc API de Blizzard (Gethe/wow-ui-source, branche forever, build %s). Ne pas editer a la main." % build
    rows, tables_only, documented = [], [], set()
    for s in sorted(systems, key=lambda x: (x.get("Namespace") or x.get("Name") or "").lower()):
        funcs, events, tables = s.get("Functions", []), s.get("Events", []), s.get("Tables", [])
        label = s.get("Namespace") or s.get("Name") or "?"
        for f in funcs: documented.add(full(s, f))
        if not funcs and not events:
            tables_only.extend(tables); continue
        body = head("Ref API - %s" % label, ["blizzard-api", "reference", "generated"],
                    "%s\n\nSysteme `%s`%s : %d fonctions, %d evenements, %d types. Environnement : %s. Voir [[blizzard-api/reference/index]]." % (
                        gen, s.get("Name", label), (" (namespace `%s`)" % s["Namespace"]) if s.get("Namespace") else " (fonctions globales)", len(funcs), len(events), len(tables), s.get("Environment", "?")))
        if s.get("Documentation"): body += " ".join(s["Documentation"]) + "\n\n"
        if funcs: body += "## Fonctions\n\n" + "\n".join(fn_md(s, f, ref, used, use, scan) for f in funcs) + "\n"
        if events: body += "## Evenements\n\n" + "\n".join(ev_md(e) for e in events) + "\n"
        if tables: body += "## Types\n\n" + "\n".join(tb_md(t) for t in tables) + "\n"
        fname = re.sub(r"[^A-Za-z0-9_]", "_", label)
        (out / (fname + ".md")).write_text(body)
        verified = sum(1 for f in funcs if (full(s, f) in scan["funcset"] or full(s, f) in scan["methodset"]) if scan) if scan else sum(1 for f in funcs if ref.get(full(s, f)) == "present")
        rows.append((label, fname, len(funcs), len(events), len(tables), verified))
    groups = collections.defaultdict(list)
    for t in tables_only: groups[t["Name"][0].upper()].append(t)
    letters = sorted(groups)
    chunks, cur, size = [], [], 0
    for l in letters:
        n = len(groups[l])
        if cur and size + n > 160: chunks.append(cur); cur, size = [], 0
        cur.append(l); size += n
    if cur: chunks.append(cur)
    for ch in chunks:
        title = "Types %s-%s" % (ch[0], ch[-1]) if len(ch) > 1 else "Types %s" % ch[0]
        body = head("Ref API - %s" % title, ["blizzard-api", "reference", "generated", "types"],
                    "%s\n\nEnumerations, structures et constantes sans fonction ni evenement propres. Voir [[blizzard-api/reference/index]]." % gen)
        for l in ch:
            body += "\n".join(tb_md(t) for t in sorted(groups[l], key=lambda t: t["Name"].lower())) + "\n"
        fname = "types_%s_%s" % (ch[0], ch[-1]) if len(ch) > 1 else "types_%s" % ch[0]
        (out / (fname + ".md")).write_text(body)
        rows.append((title, fname, 0, 0, sum(len(groups[l]) for l in ch), 0))
    # index
    nf = sum(r[2] for r in rows); ne = sum(r[3] for r in rows); nt = sum(r[4] for r in rows)
    idx = head("Ref API - index (Forever %s)" % build, ["blizzard-api", "reference", "generated", "index"],
               "%s\n\n**%d fonctions, %d evenements, %d types** documentes par Blizzard pour ce client. Le doc n'est **pas** une preuve que l'appel existe en jeu : le statut `verifie en jeu` vient de `/tw selftest` (voir [[blizzard-api/index]]). Les restrictions (`SecretArguments`, `SecretWhen...`, `HasRestrictions`, `MayReturnNothing`...) expliquent les valeurs secretes et les limites de combat : [[blizzard-api/auth-et-limites]]. Ecarts doc / jeu : [[blizzard-api/reference/ecarts-doc-vs-jeu]].\n\nSysteme (fonctions / evenements / types / verifies en jeu) :\n\n" % (gen, nf, ne, nt))
    for label, fname, a, b, c, v in rows:
        idx += "- [[blizzard-api/reference/%s|%s]] : %d / %d / %d / %d\n" % (fname, label, a, b, c, v)
    (out / "index.md").write_text(idx)
    # doc vs game
    present = sorted(n for n, st in ref.items() if st == "present")
    absent = sorted(n for n, st in ref.items() if st == "absent")
    ev = head("Ref API - ecarts entre la doc et le jeu", ["blizzard-api", "reference", "generated", "ecarts"], gen)
    ev += "Comparaison de `tests/fixtures/api_reference.txt` (resolu dans le vrai client par `/tw selftest`) avec la doc Blizzard.\n\n"
    ev += "## Doc liste l'appel mais il est ABSENT en jeu (%d)\n\n" % sum(1 for n in absent if n in documented)
    ev += ", ".join("`%s`" % n for n in absent if n in documented) + "\n\n"
    ev += "## Present en jeu mais **non documente** par Blizzard (%d)\n\nSignature inconnue : tester avec une sonde.\n\n" % len([n for n in present if n not in documented and not re.fullmatch(r"C_\w+", n)])
    und = [n for n in present if n not in documented and not re.fullmatch(r"C_\w+", n)]
    ev += ", ".join("`%s`" % n for n in und) + "\n\n"
    ev += "## Absent en jeu et absent de la doc (%d)\n\n" % sum(1 for n in absent if n not in documented)
    ev += ", ".join("`%s`" % n for n in absent if n not in documented) + "\n"
    (out / "ecarts-doc-vs-jeu.md").write_text(ev)
    flagged = collections.defaultdict(list)
    for sy in systems:
        for f in sy.get("Functions", []):
            for k, v in f.items():
                if k in FLAG_SKIP: continue
                flagged[k if v is True or isinstance(v, (list, dict)) else "%s=%s" % (k, v)].append(full(sy, f))
    rs = head("Ref API - restrictions des fonctions (index par drapeau)", ["blizzard-api", "reference", "generated", "restrictions"],
              gen + "\n\nChaque drapeau de la doc Blizzard, avec les fonctions qui le portent. Le **nom** est la seule information de la doc : le sens exact de chaque drapeau est **non-teste**, sauf : `HasRestrictions` est porte par `C_AuctionHouse.StartCommoditiesPurchase`, fonction **protegee** verifiee en jeu (CHANGELOG 1.95.4) - hypothese (1 cas) : il marque des restrictions de protection / evenement materiel ; `IsProtectedFunction` ne couvre que des methodes de widgets (frames, boutons, regions) et `C_TooltipComparison.CompareItem`, **pas** les fonctions `C_*` protegees. Voir [[blizzard-api/auth-et-limites]].\n")
    for k in sorted(flagged, key=lambda k: (-len(flagged[k]), k)):
        names = sorted(flagged[k])
        rs += "\n## %s (%d)\n\n" % (k, len(names)) + ", ".join("`%s`" % n for n in names[:120]) + (" ... (+%d)" % (len(names) - 120) if len(names) > 120 else "") + "\n"
    (out / "restrictions.md").write_text(rs)
    if scan: write_scan_note(out, systems, scan, gen, documented)
    assert nf > 1000 and (out / "index.md").exists(), "reference looks empty: wrong checkout?"
    print("wrote %d notes in %s: %d functions, %d events, %d types (build %s)" % (len(rows) + 2, out, nf, ne, nt, build))


main()
