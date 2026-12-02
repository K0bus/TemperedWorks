#!/usr/bin/env python3
"""Generate TemperedWorks_Journal/Data.lua (instances and bosses) from the public game tables (wago.tools DB2 CSV).

Usage:  python3 -I TemperedWorks/Tools/build_journal.py --cache DIR [--build 1.60.1.71037] [--loot Tools/loot/journal_loot.json]
                                                        [--out TemperedWorks_Journal/Data.lua]

DIR must be an empty or dedicated directory: the downloaded CSVs are untrusted data and are only parsed.
Tables used (enUS and frFR exports of the first two):
  DungeonEncounter  boss name, instance (MapID), order in the instance, difficulty
  Map               instance name, InstanceType (1 = dungeon, 2 = raid)
The client has no Journal* tables, so the loot comes from the browser extension (extension/: "Capturer le butin" on a Wowhead
Forever zone page, then "Copier (JSON)"): --loot merges it. A zone is matched to an instance by name (or by a "map" field you
add to the zone in the JSON), a creature to a boss by name (or ALIASES below); what could not be matched is listed on stderr.
Quests / abilities come from elsewhere (Questie / later batches).
"""
import argparse, csv, json, os, re, sys, urllib.request

# Placeholder bosses and test instances shipped in the client tables.
SKIP_ENCOUNTERS = {3025, 3061}
SKIP_MAPS = {0, 13, 3002}
# shortcut: level bands typed by hand (the client tables carry none), Forever's own instances have no band yet;
# fill them in here when known.
LEVELS = {389: (13, 18), 43: (15, 25), 36: (18, 23), 33: (22, 30), 48: (24, 32), 34: (24, 32), 90: (29, 38),
          47: (30, 40), 189: (34, 45), 129: (37, 46), 70: (41, 51), 209: (44, 54), 349: (46, 55), 109: (50, 60),
          230: (52, 60), 229: (55, 60), 429: (55, 60), 289: (58, 60), 329: (58, 60),
          309: (60, 60), 249: (60, 60), 409: (60, 60), 469: (60, 60), 509: (60, 60), 531: (60, 60), 533: (60, 60),
          # Forever's max-level instances (no Group Finder activity, and no level on Wowhead or in Questie for them): from the
          # Season of Discovery content they come from; the Group Finder range wins in game when there is one
          2784: (60, 60), 2789: (60, 60), 2791: (60, 60), 2804: (60, 60), 2832: (60, 60), 2856: (60, 60), 2875: (60, 60), 2921: (60, 60)}


# Wowhead creature id -> encounter id, for the bosses whose Wowhead name differs from the encounter name
# (councils, twin bosses...). The merge lists the unmatched ones.
ALIASES = {}

# Instances nobody has any data for (no level, no loot, no Group Finder entry): future content, hidden by default in the journal
# until it gets loot or a Group Finder range (the window has a check box to show them). `soon=true` in the data.
FUTURE = {2784, 2789, 2791, 2804, 2832, 2856, 2875, 2921}

# Instance (map) id -> the Group Finder dungeon ids (LFGDungeons.ID of the client tables; GetLFGDungeonInfo takes them): the journal
# reads the level range the Group Finder asks for at runtime. Dire Maul and Blackrock Spire have one entry per wing / half.
LFG_IDS = {33: [7], 34: [11], 36: [5], 43: [1], 47: [15], 48: [9], 70: [21], 90: [13], 109: [27], 129: [19], 189: [17], 209: [23],
           229: [31, 43], 230: [29], 249: [45], 289: [2], 309: [41], 329: [39], 349: [25], 389: [3], 409: [47], 429: [33, 35, 37],
           469: [49], 2959: [3271], 2970: [3270], 2974: [3268], 2994: [3269], 2998: [3274], 2999: [3272], 3001: [3267],
           3039: [3275], 3065: [3273]}

# Wowhead Forever zone id -> instance (map) id, so a captured page needs no name match. Zones 1583 / 1584 / 1477 are the
# Classic ones; 17804 / 17803 / 16560 are Forever's second page of the same instance (merged into it).
ZONES = {1581: 36, 209: 33, 717: 34, 718: 43, 491: 47, 719: 48, 1337: 70, 721: 90, 1477: 109, 1417: 109, 722: 129, 796: 189,
         1176: 209, 1583: 229, 17804: 229, 1584: 230, 17803: 230, 2159: 249, 2057: 289, 1977: 309, 2017: 329, 2100: 349,
         2437: 389, 2717: 409, 2557: 429, 2677: 469, 3429: 509, 3428: 531, 3456: 533, 15475: 2784, 15531: 2789, 15532: 2791,
         15825: 2804, 16236: 2856, 16074: 2875, 16394: 2921, 16544: 2959, 16560: 2959, 16550: 2970, 16554: 2974, 16620: 2994,
         16732: 2998, 16611: 2999, 16667: 3001, 16842: 3039, 16919: 3065}


# Wowhead creature name -> encounter (English) name, when they differ. Keep in step with NAME_ALIASES in Modules/Journal.lua.
NAME_ALIASES = {"Ras Frostwhisper": "Ras Frostwhisperer", "Kirtonos the Herald": "Kirtonos", "Grand Crusader Dathrohan": "Balnazzar",
                "Emperor Vek'nilash": "Twin Emperors", "Emperor Vek'lor": "Twin Emperors", "War Handler Ashka": "Handler Ashka",
                "Overlord Mugg": "Overseer Mugg", "Deathless Marrow": "Deathless Guardians"}


def norm(name):
    """Name key: lowercase letters and digits only, without a leading "the "."""
    return re.sub(r"[^a-z0-9]", "", re.sub(r"^the ", "", name.lower()))


def merge_loot(instances, loot):
    """Add `npc` and `loot` ([id, quality, item class, subclass, slot]) to the bosses; returns report lines."""
    report = []
    by_name = {}
    for i in instances:
        by_name.setdefault(norm(i["en"]), []).append(i)
    for z in loot.get("zones", []):
        inst = None
        target = z.get("map", ZONES.get(z["zone"]))
        if target is not None:
            inst = next((i for i in instances if i["id"] == target), None)
        elif len(by_name.get(norm(z["name"]), [])) == 1:
            inst = by_name[norm(z["name"])][0]
        if not inst:
            report.append('zone "%s" (%s): no instance matched; add "map": <instance id> to it in the JSON' % (z["name"], z["zone"]))
            continue
        boss_of = {}
        for b in inst["bosses"]:
            boss_of[norm(b["en"])] = b
        for alias, boss_name in NAME_ALIASES.items():
            if norm(boss_name) in boss_of:
                boss_of.setdefault(norm(alias), boss_of[norm(boss_name)])
        for npc, enc in ALIASES.items():
            b = next((x for x in inst["bosses"] if x["id"] == enc), None)
            if b:
                boss_of["#%d" % npc] = b
        taken, lost = {}, {}
        for it in z["items"]:
            hit = False
            for n in it["npcs"]:
                b = boss_of.get("#%d" % n["id"]) or boss_of.get(norm(n["name"]))
                if b:
                    b.setdefault("npc", n["id"])
                    row = [it["id"], it["q"], it["c"], it["s"], it["sl"]]
                    if row not in b.setdefault("loot", []):
                        b["loot"].append(row)
                    hit = True
            if not hit:
                for n in it["npcs"]:
                    lost[n["name"]] = lost.get(n["name"], 0) + 1
        for b in inst["bosses"]:
            b["loot"] = sorted(b.get("loot", []))
        report.append("%s: %d boss(es) with loot, %d without" % (inst["en"], sum(1 for b in inst["bosses"] if b["loot"]),
                                                                  sum(1 for b in inst["bosses"] if not b["loot"])))
        if lost:
            report.append("  dropped by non-bosses (left out): " + ", ".join("%s x%d" % kv for kv in sorted(lost.items())))
        for b in inst["bosses"]:
            if not b["loot"]:
                report.append("  boss without loot: %s (add its creature id to ALIASES if the names differ)" % b["en"])
    return report


def fetch(table, build, cache, locale):
    path = os.path.join(cache, f"{table}.{locale}.csv")
    if not os.path.exists(path):
        url = f"https://wago.tools/db2/{table}/csv?build={build}&locale={locale}"
        print("downloading", url, file=sys.stderr)
        req = urllib.request.Request(url, headers={"User-Agent": "curl/8"})  # the default urllib agent gets a 403
        with urllib.request.urlopen(req, timeout=60) as r, open(path, "wb") as f:
            f.write(r.read())
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def names(en, fr):
    """en = "...", fr = "..." (fr left out when identical, the client falls back to en)."""
    return "en=%s%s" % (lua_str(en), "" if fr == en else ", fr=" + lua_str(fr))


def build_data(enc_en, enc_fr, map_en, map_fr):
    fr_by_id = {int(r["ID"]): r["Name_lang"] for r in enc_fr}
    maps_en = {int(r["ID"]): r for r in map_en}
    maps_fr = {int(r["ID"]): r["MapName_lang"] for r in map_fr}
    per = {}
    for r in enc_en:
        eid, mid = int(r["ID"]), int(r["MapID"])
        if eid in SKIP_ENCOUNTERS or mid in SKIP_MAPS or mid not in maps_en:
            continue
        # the same boss repeats per difficulty: keep one per name, the base difficulty first
        key = r["Name_lang"]
        cur = per.setdefault(mid, {}).get(key)
        rank = (int(r["DifficultyID"]) != 0, int(r["DifficultyID"]), int(r["OrderIndex"]), eid)
        if cur is None or rank < cur[0]:
            per[mid][key] = (rank, eid, int(r["OrderIndex"]), r["Name_lang"], fr_by_id.get(eid, r["Name_lang"]))
    out = []
    for mid in sorted(per):
        m = maps_en[mid]
        bosses = sorted(per[mid].values(), key=lambda b: (b[2], b[1]))
        lv = LEVELS.get(mid)
        out.append({"id": mid, "raid": m["InstanceType"] == "2", "min": lv and lv[0], "max": lv and lv[1],
                    "en": m["MapName_lang"], "fr": maps_fr.get(mid, m["MapName_lang"]),
                    "lfg": LFG_IDS.get(mid, []), "soon": mid in FUTURE,
                    "bosses": [{"id": b[1], "en": b[3], "fr": b[4]} for b in bosses]})
    return out


def check(instances):
    """Raise on a malformed result: the shipped file must never carry a hole."""
    seen = set()
    for i in instances:
        assert isinstance(i["id"], int) and i["en"] and i["bosses"], i
        assert i["id"] not in seen, ("duplicate instance", i["id"])
        seen.add(i["id"])
        ids = [b["id"] for b in i["bosses"]]
        assert len(ids) == len(set(ids)) and all(isinstance(x, int) and x > 0 for x in ids), ("boss ids", i["en"])
        assert all(b["en"] for b in i["bosses"]), ("boss name", i["en"])
        for b in i["bosses"]:
            for r in b.get("loot", []):
                assert len(r) == 5 and all(isinstance(x, int) for x in r) and r[0] > 0, ("loot row", i["en"], b["en"], r)


def render(instances, build):
    out = ["-- Generated by Tools/build_journal.py from wago.tools DB2 exports (build %s). Do not edit by hand." % build,
           "-- Instances with their bosses in encounter order. fr is left out when it equals en.",
           "-- loot = { item id, quality, item class, subclass, inventory slot } (Wowhead's numbers); npc = the creature id.",
           "TemperedWorksJournalData = { build = %s, instances = {" % lua_str(build)]
    for i in instances:
        lv = "" if i["min"] is None else ", min=%d, max=%d" % (i["min"], i["max"])
        lfg = ", lfg={%s}" % ",".join(str(x) for x in i["lfg"]) if i.get("lfg") else ""
        soon = ", soon=true" if i.get("soon") else ""
        out.append("    { id=%d, raid=%s%s%s%s, %s, bosses={" % (i["id"], "true" if i["raid"] else "false", lv, lfg, soon, names(i["en"], i["fr"])))
        for b in i["bosses"]:
            npc = ", npc=%d" % b["npc"] if b.get("npc") else ""
            loot = ", loot={ %s }" % ", ".join("{%d,%d,%d,%d,%d}" % tuple(r) for r in b["loot"]) if b.get("loot") else ""
            out.append("        { id=%d%s, %s%s }," % (b["id"], npc, names(b["en"], b["fr"]), loot))
        out.append("    } },")
    out.append("} }")
    return "\n".join(out) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", required=True)
    ap.add_argument("--build", default="1.60.1.71037")
    ap.add_argument("--loot", action="append", help="JSON from the extension (Copier (JSON) on zone pages); repeat for several files")
    ap.add_argument("--out", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "TemperedWorks_Journal", "Data.lua"))
    a = ap.parse_args()
    os.makedirs(a.cache, exist_ok=True)
    f = lambda t, loc: fetch(t, a.build, a.cache, loc)
    instances = build_data(f("DungeonEncounter", "enUS"), f("DungeonEncounter", "frFR"), f("Map", "enUS"), f("Map", "frFR"))
    for path in a.loot or []:
        with open(path, encoding="utf-8") as fh:
            for line in merge_loot(instances, json.load(fh)):
                print(line, file=sys.stderr)
    check(instances)
    with open(a.out, "w", encoding="utf-8") as fh:
        fh.write(render(instances, a.build))
    print("wrote %d instances, %d bosses to %s" % (len(instances), sum(len(i["bosses"]) for i in instances), a.out), file=sys.stderr)


if __name__ == "__main__":
    main()
