#!/usr/bin/env python3
"""Generate Data/Recipes.lua from the public game tables (wago.tools DB2 CSV exports).

Usage:  python3 -I Tools/build_recipes.py --cache DIR [--build 1.60.1.71037] [--out Data/Recipes.lua]

DIR must be an empty or dedicated directory: the downloaded CSVs are untrusted data and are only parsed
(never executed). Tables used:
  SkillLineAbility  skill line, recipe spell, (MinSkillLineRank is always 1 here),
                    TrivialSkillLineRankLow (yellow start), TrivialSkillLineRankHigh (grey start);
                    green starts at the midpoint of Low and High.
  SpellReagents     up to 8 reagents + counts
  ItemEffect +      recipe items: an item whose "learn on use" effect (TriggerType 6) casts the recipe spell
  ItemXItemEffect   (ri = list of item ids). Recipes without one are learned from a profession trainer.
  ItemSparse        recipe items: required skill/rank, required level, reputation (MinFactionID + MinReputation), buy price, bonding
  SpellEffect       Effect 24 (create item): EffectItemType = crafted item, EffectBasePointsF = quantity (the table already stores the count, not count-1)
"""
import argparse, csv, os, sys, urllib.request

LINES = {129: "First Aid", 164: "Blacksmithing", 165: "Leatherworking", 171: "Alchemy", 185: "Cooking",
         186: "Mining (smelting)", 197: "Tailoring", 202: "Engineering", 333: "Enchanting"}
MAX_SKILL = 300  # keep recipes whose yellow threshold is within the 1-300 range
EFFECT_CREATE_ITEM = 24

def fetch(table, build, cache):
    path = os.path.join(cache, table + ".csv")
    if not os.path.exists(path):
        url = f"https://wago.tools/db2/{table}/csv?build={build}"
        print("downloading", url, file=sys.stderr)
        req = urllib.request.Request(url, headers={"User-Agent": "curl/8"})  # the default urllib agent gets a 403
        with urllib.request.urlopen(req, timeout=120) as r, open(path, "wb") as f:
            f.write(r.read())
    return path

def rows(path):
    with open(path, newline="", encoding="utf-8") as f:
        yield from csv.DictReader(f)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", required=True)
    ap.add_argument("--build", default="1.60.1.71037")
    ap.add_argument("--out", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Data", "Recipes.lua"))
    a = ap.parse_args()
    os.makedirs(a.cache, exist_ok=True)

    abilities = {}
    for r in rows(fetch("SkillLineAbility", a.build, a.cache)):
        line, spell, mn = int(r["SkillLine"]), int(r["Spell"]), int(r["MinSkillLineRank"])
        if line in LINES and 1 <= mn <= MAX_SKILL and 0 < int(r["TrivialSkillLineRankHigh"]) and int(r["TrivialSkillLineRankLow"]) <= MAX_SKILL:
            abilities.setdefault((line, spell), {
                "min": mn, "low": int(r["TrivialSkillLineRankLow"]), "high": int(r["TrivialSkillLineRankHigh"]),
                "cat": int(r["TradeSkillCategoryID"]),
            })

    spells = {s for (_, s) in abilities}
    reagents = {}
    for r in rows(fetch("SpellReagents", a.build, a.cache)):
        sid = int(r["SpellID"])
        if sid in spells:
            reagents[sid] = [(int(r[f"Reagent_{i}"]), int(r[f"ReagentCount_{i}"])) for i in range(8)
                             if int(r[f"Reagent_{i}"]) > 0 and int(r[f"ReagentCount_{i}"]) > 0]
    outputs = {}
    for r in rows(fetch("SpellEffect", a.build, a.cache)):
        sid = int(r["SpellID"])
        if sid in spells and int(r["Effect"]) == EFFECT_CREATE_ITEM and int(r["EffectItemType"]) > 0 \
                and int(r["DifficultyID"]) == 0 and sid not in outputs:
            outputs[sid] = (int(r["EffectItemType"]), max(1, int(round(float(r["EffectBasePointsF"])))))

    # Recipe items: learn-on-use effect whose spell is the recipe spell
    effects = {}
    for r in rows(fetch("ItemEffect", a.build, a.cache)):
        if int(r["TriggerType"]) == 6 and int(r["SpellID"]) in spells:
            effects[int(r["ID"])] = int(r["SpellID"])
    recipe_items = {}
    for r in rows(fetch("ItemXItemEffect", a.build, a.cache)):
        sid = effects.get(int(r["ItemEffectID"]))
        if sid is not None:
            recipe_items.setdefault(sid, set()).add(int(r["ItemID"]))

    # What it takes to use each recipe item (exported as CW.RecipeItems)
    wanted = {i for ids in recipe_items.values() for i in ids}
    item_info = {}
    for r in rows(fetch("ItemSparse", a.build, a.cache)):
        iid = int(r["ID"])
        if iid not in wanted:
            continue
        info = {}
        if int(r["RequiredSkill"]) > 0 and int(r["RequiredSkillRank"]) > 0:
            info["skill"] = int(r["RequiredSkillRank"])
        if int(r["RequiredLevel"]) > 0:
            info["lvl"] = int(r["RequiredLevel"])
        if int(r["MinFactionID"]) > 0:
            info["f"], info["rep"] = int(r["MinFactionID"]), int(r["MinReputation"])  # rep: 0-based standing (5 = Honored)
        if int(r["BuyPrice"]) > 0:
            info["buy"] = int(r["BuyPrice"])
        if int(r["Bonding"]) > 0:
            info["bind"] = int(r["Bonding"])
        item_info[iid] = info

    by_line = {}
    skipped = 0
    for (line, spell), ab in sorted(abilities.items()):
        if spell not in reagents and spell not in outputs:   # skill rank spells, passives...
            skipped += 1
            continue
        by_line.setdefault(line, []).append((spell, ab))

    out = ["-- Generated by Tools/build_recipes.py from wago.tools DB2 exports (build %s). Do not edit by hand." % a.build,
           "-- low = yellow start, high = grey start (green starts at the midpoint); orange is anything below low.",
           "local ADDON_NAME, CW = ...", "", "CW.RecipeData = {"]
    total = 0
    for line in sorted(by_line):
        out.append("    [%d] = { -- %s" % (line, LINES[line]))
        for spell, ab in by_line[line]:
            # MinSkillLineRank is 1 for every recipe on this client, so it is not exported.
            parts = ["low=%d" % ab["low"], "high=%d" % ab["high"]]
            if ab["cat"]:
                parts.append("cat=%d" % ab["cat"])
            if spell in outputs:
                parts.append("out=%d" % outputs[spell][0])
                if outputs[spell][1] != 1:
                    parts.append("qty=%d" % outputs[spell][1])
            if spell in recipe_items:
                parts.append("ri={%s}" % ",".join(str(i) for i in sorted(recipe_items[spell])))
            rg = reagents.get(spell, [])
            if rg:
                parts.append("r={%s}" % ",".join("{%d,%d}" % x for x in rg))
            out.append("        [%d] = { %s }," % (spell, ", ".join(parts)))
            total += 1
        out.append("    },")
    out.append("}")
    out += ["", "-- Recipe items: skill = required skill rank, lvl = required level, f/rep = faction id + standing (0-based, 5 = Honored),",
            "-- buy = vendor price in copper, bind = 1 on pickup, 2 on equip, 3 on use.", "CW.RecipeItems = {"]
    for iid in sorted(item_info):
        out.append("    [%d] = { %s }," % (iid, ", ".join("%s=%d" % kv for kv in item_info[iid].items())))
    out.append("}")
    with open(a.out, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("wrote %d recipes, %d recipe items (%d non-recipe abilities skipped) to %s" % (total, len(item_info), skipped, a.out), file=sys.stderr)

if __name__ == "__main__":
    main()
