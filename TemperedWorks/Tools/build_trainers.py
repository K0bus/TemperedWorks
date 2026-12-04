#!/usr/bin/env python3
"""Generate Data/Trainers.lua: which trainer teaches each profession recipe, at what skill and for how much.

Usage:  python3 -I Tools/build_trainers.py --cache DIR [--out Data/Trainers.lua]

DIR must be an empty or dedicated directory: the downloads are untrusted data and are only parsed, never executed.
Sources (both public):
  CMaNGOS classic-db (Full_DB dump)   npc_trainer: trainer NPC, taught spell, price (spellcost), required skill
                                      (reqskillvalue) and character level; creature_template: NPC name.
  wago.tools SpellEffect, Classic Era Effect 36 (learn spell): the spell a trainer teaches is a "learn" spell;
                                      its EffectTriggerSpell is the recipe spell used by Data/Recipes.lua.
These are Classic values: Forever lowered some skill thresholds, so the addon clamps the requirement to the recipe's
yellow start (a recipe is never harder than that). Recipes new in Forever are not in the dump: the addon estimates them.
Not shipped: NPC positions (Questie gives them in game, and the addon records the trainers you visit).
"""
import argparse, csv, gzip, os, re, sys, urllib.request

DB_URL = "https://github.com/cmangos/classic-db/raw/master/Full_DB/ClassicDB_1_12_1_z2815.sql.gz"
ERA_BUILD = "1.15.9.70576"
EFFECT_LEARN_SPELL = 36
HERE = os.path.dirname(os.path.abspath(__file__))


def fetch(url, path, agent="curl/8"):
    if not os.path.exists(path):
        print("downloading", url, file=sys.stderr)
        req = urllib.request.Request(url, headers={"User-Agent": agent})
        with urllib.request.urlopen(req, timeout=300) as r, open(path, "wb") as f:
            f.write(r.read())
    return path


def sql_rows(path, table):
    """Rows (dicts) of the INSERT statements of `table` in a mysqldump .sql.gz."""
    cols, in_create = None, False
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as f:
        for line in f:
            if line.startswith("CREATE TABLE `%s` (" % table):
                in_create, cols = True, []
                continue
            if in_create:
                m = re.match(r"\s+`(\w+)` ", line)
                if m:
                    cols.append(m.group(1))
                    continue
                in_create = False
            if cols and line.startswith("INSERT INTO `%s` VALUES" % table):
                body = line[line.index("VALUES") + 6:].rstrip().rstrip(";")
                i, n = 0, len(body)
                while i < n:
                    if body[i] != "(":
                        i += 1
                        continue
                    i += 1
                    vals = []
                    while True:
                        if body[i] == "'":
                            j, out = i + 1, []
                            while True:
                                c = body[j]
                                if c == "\\":
                                    out.append(body[j + 1]); j += 2; continue
                                if c == "'":
                                    if body[j + 1:j + 2] == "'":
                                        out.append("'"); j += 2; continue
                                    break
                                out.append(c); j += 1
                            vals.append("".join(out)); i = j + 1
                        else:
                            j = i
                            while body[j] not in ",)":
                                j += 1
                            t = body[i:j]
                            if t == "NULL":
                                vals.append(None)
                            elif re.fullmatch(r"-?\d+", t):
                                vals.append(int(t))
                            else:
                                try:
                                    vals.append(float(t))
                                except ValueError:
                                    vals.append(t)
                            i = j
                        if body[i] == ",":
                            i += 1
                            continue
                        i += 1  # ')'
                        break
                    yield dict(zip(cols, vals))


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", required=True)
    ap.add_argument("--out", default=os.path.join(HERE, "..", "Data", "Trainers.lua"))
    a = ap.parse_args()
    os.makedirs(a.cache, exist_ok=True)

    recipes_lua = open(os.path.join(HERE, "..", "Data", "Recipes.lua"), encoding="utf-8").read()
    ours, line_of, low_of = set(), {}, {}
    for m in re.finditer(r"\[(\d+)\] = \{ -- ", recipes_lua):
        pass  # (only used to find the sections below)
    section = None
    for ln in recipes_lua.splitlines():
        m = re.match(r"    \[(\d+)\] = \{ -- ", ln)
        if m:
            section = int(m.group(1))
            continue
        m = re.match(r"        \[(\d+)\] = \{ low=(\d+),", ln)
        if m and section:
            sid = int(m.group(1))
            ours.add(sid); line_of[sid] = section; low_of[sid] = int(m.group(2))
    prof_lua = open(os.path.join(HERE, "..", "Data", "ProfessionSpells.lua"), encoding="utf-8").read()
    rank_spell = {}  # learn effect target spell -> (skill line, rank index 2..4)
    for m in re.finditer(r"\[(\d+)\] = \{ main\(\{ ([\d, ]+) \}\)", prof_lua):
        ids = [int(x) for x in m.group(2).split(",")]
        for idx, sid in enumerate(ids[1:4], start=2):  # Journeyman, Expert, Artisan
            rank_spell[sid] = (int(m.group(1)), idx)

    learn = {}
    for r in csv.DictReader(open(fetch("https://wago.tools/db2/SpellEffect/csv?build=" + ERA_BUILD,
                                       os.path.join(a.cache, "SpellEffect_era.csv")), encoding="utf-8")):
        if int(r["Effect"]) == EFFECT_LEARN_SPELL and int(r["EffectTriggerSpell"]) > 0:
            learn.setdefault(int(r["SpellID"]), int(r["EffectTriggerSpell"]))

    dump = fetch(DB_URL, os.path.join(a.cache, "classic-db.sql.gz"))
    spells, ranks, trainer_ids = {}, {}, set()
    for r in sql_rows(dump, "npc_trainer"):
        target = learn.get(r["spell"])
        if target in ours:
            e = spells.setdefault(target, {"req": r["reqskillvalue"], "fee": r["spellcost"], "npcs": set()})
            e["npcs"].add(r["entry"])
            trainer_ids.add(r["entry"])
        elif target in rank_spell:
            line, idx = rank_spell[target]
            ranks.setdefault(line, {}).setdefault(idx, (r["spellcost"], r["reqskillvalue"], r["reqlevel"]))
            trainer_ids.add(r["entry"])
    names = {}
    for r in sql_rows(dump, "creature_template"):
        if r["Entry"] in trainer_ids:
            names[r["Entry"]] = (r["Name"], r["SubName"] or "")

    # trainers teaching exactly the same recipes share one group
    groups, group_of = [], {}
    for sid, e in spells.items():
        key = tuple(sorted(e["npcs"]))
        if key not in group_of:
            group_of[key] = len(groups) + 1
            groups.append(key)
        e["g"] = group_of[key]

    out = ["-- Generated by Tools/build_trainers.py (CMaNGOS classic-db + wago.tools Classic Era). Do not edit by hand.",
           "-- Classic values: req = skill needed at the trainer, fee = copper. See the tool's docstring.",
           "local ADDON_NAME, CW = ...", "", "CW.TrainerData = {",
           "    -- [recipe spell] = { req, fee, group of trainer NPCs }", "    spells = {"]
    for sid in sorted(spells):
        e = spells[sid]
        out.append("        [%d] = { %d, %d, %d }," % (sid, e["req"], e["fee"], e["g"]))
    out += ["    },", "    -- trainer NPC groups: npc ids that teach the same recipes", "    groups = {"]
    for i, g in enumerate(groups, start=1):
        out.append("        [%d] = { %s }," % (i, ", ".join(str(n) for n in g)))
    out += ["    },", "    -- [skill line] = { [rank 2 Journeyman / 3 Expert / 4 Artisan] = { fee, skill, character level } }",
            "    ranks = {"]
    for line in sorted(ranks):
        out.append("        [%d] = { %s }," % (line, ", ".join("[%d] = { %d, %d, %d }" % ((i,) + v) for i, v in sorted(ranks[line].items()))))
    out += ["    },", "    -- [npc id] = { name, subtitle }", "    npcs = {"]
    for nid in sorted(names):
        out.append("        [%d] = { %s, %s }," % (nid, lua_str(names[nid][0]), lua_str(names[nid][1])))
    out += ["    },", "}", ""]
    with open(a.out, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))
    by_line = {}
    for sid in spells:
        by_line[line_of[sid]] = by_line.get(line_of[sid], 0) + 1
    print("recipes with trainer data: %d of %d; groups %d; trainers %d; rank rows %d" % (
        len(spells), len(ours), len(groups), len(names), sum(len(v) for v in ranks.values())), file=sys.stderr)
    print("per line:", by_line, file=sys.stderr)


if __name__ == "__main__":
    main()
