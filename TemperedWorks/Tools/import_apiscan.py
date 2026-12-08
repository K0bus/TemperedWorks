#!/usr/bin/env python3
"""Turn the /tw apiscan data of a SavedVariables file into tests/fixtures/api_scan.json.

  python3 -I Tools/import_apiscan.py <WTF/Account/.../SavedVariables/TemperedWorks.lua> [--out tests/fixtures/api_scan.json]

Then `python3 -I Tools/gen_api_reference.py <wow-ui-source checkout>` compares the scan with Blizzard's API documentation.
"""
import json, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = Path(__file__).resolve().parent


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    out = Path(sys.argv[sys.argv.index("--out") + 1]) if "--out" in sys.argv else ROOT / "tests" / "fixtures" / "api_scan.json"
    if "--out" in sys.argv: args.remove(str(out))
    raw = subprocess.run(["luajit", str(TOOLS / "apiscan_extract.lua"), args[0]], capture_output=True)
    if raw.returncode:
        sys.exit(raw.stderr.decode().strip() or "luajit failed")
    d = json.loads(raw.stdout)
    enums = {}
    for name, items in d.get("enums", {}).items():
        enums[name] = {k: int(v) if float(v).is_integer() else float(v) for k, v in (i.split("=", 1) for i in items.split(",") if i)}
    scan = {
        "build": d.get("build"), "locale": d.get("locale"), "time": d.get("t"), "counts": d.get("counts"),
        "funcs": [n for n in d.get("funcs", "").split("\n") if n],
        "methods": {k: [n for n in v.split("\n") if n] for k, v in sorted(d.get("methods", {}).items())},
        "enums": dict(sorted(enums.items())),
        "insecure": [n for n in d.get("insecure", "").split("\n") if n],
        "resolved": dict(l.split("=", 1) for l in d.get("resolved", "").split("\n") if "=" in l),  # name -> Lua type() in the client
    }
    assert scan["funcs"], "scan has no function names: wrong file?"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(scan, indent=0, separators=(",", ":")) + "\n")
    print("wrote %s: build %s, %d functions, %d widget types, %d enums" % (out, (scan["build"] or {}).get("build"), len(scan["funcs"]), len(scan["methods"]), len(scan["enums"])))


main()
