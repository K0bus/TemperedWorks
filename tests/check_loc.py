"""List L["..."] keys used in the addon but missing from frFR.lua, and frFR keys no longer used."""
import re, sys, pathlib
root = pathlib.Path(__file__).resolve().parent.parent / "TemperedWorks"
used = {}
for p in root.rglob("*.lua"):
    if p.parts[-2] == "Locales" or p.name == "Recipes.lua" and p.parts[-2] == "Data":
        continue
    for m in re.finditer(r'\bL\[\s*"((?:[^"\\]|\\.)*)"\s*\]', p.read_text(encoding="utf-8")):
        used.setdefault(m.group(1), p.name)
fr = "\n".join(f.read_text(encoding="utf-8") for f in sorted((root / "Locales").glob("frFR*.lua")))  # frFR.lua + frFR_<topic>.lua
have = {m.group(1) for m in re.finditer(r'\[\s*"((?:[^"\\]|\\.)*)"\s*\]\s*=', fr)}
missing = sorted(k for k in used if k not in have)
unused = sorted(k for k in have if k not in used)
for k in missing: print(f'MISSING frFR: "{k}"  ({used[k]})')
for k in unused: print(f'unused frFR:  "{k}"')
sys.exit(1 if missing else 0)
