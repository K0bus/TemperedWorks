"""Checks of Tools/build_journal.py on synthetic tables: instance / boss building and the loot merge."""
import importlib.util, pathlib
spec = importlib.util.spec_from_file_location("bj", pathlib.Path(__file__).resolve().parent.parent / "TemperedWorks" / "Tools" / "build_journal.py")
bj = importlib.util.module_from_spec(spec); spec.loader.exec_module(bj)

enc = [{"ID": "1", "MapID": "36", "DifficultyID": "0", "OrderIndex": "0", "Name_lang": "Rhahk'Zor"},
       {"ID": "2", "MapID": "36", "DifficultyID": "0", "OrderIndex": "1000", "Name_lang": "Edwin VanCleef"},
       {"ID": "3", "MapID": "36", "DifficultyID": "201", "OrderIndex": "1000", "Name_lang": "Edwin VanCleef"},  # same boss, other difficulty
       {"ID": "9", "MapID": "13", "DifficultyID": "0", "OrderIndex": "0", "Name_lang": "Test"}]               # test instance
encfr = [{"ID": "1", "Name_lang": "Rhahk'Zor"}, {"ID": "2", "Name_lang": "Edwin VanCleef"}]
maps = [{"ID": "36", "MapName_lang": "Deadmines", "InstanceType": "1"}, {"ID": "13", "MapName_lang": "Test Dungeon", "InstanceType": "1"}]
mapsfr = [{"ID": "36", "MapName_lang": "Mortemines"}]
inst = bj.build_data(enc, encfr, maps, mapsfr)
assert len(inst) == 1 and inst[0]["fr"] == "Mortemines" and [b["id"] for b in inst[0]["bosses"]] == [1, 2], inst
assert inst[0]["min"] == 18 and not inst[0]["raid"]

loot = {"zones": [{"zone": 1581, "name": "The Deadmines", "items": [
    {"id": 872, "q": 3, "c": 2, "s": 1, "sl": 17, "npcs": [{"id": 644, "name": "Rhahk'Zor"}]},
    {"id": 872, "q": 3, "c": 2, "s": 1, "sl": 17, "npcs": [{"id": 644, "name": "Rhahk'Zor"}]},        # twice: once
    {"id": 5191, "q": 3, "c": 2, "s": 7, "sl": 13, "npcs": [{"id": 639, "name": "Edwin VanCleef"}]},
    {"id": 1934, "q": 3, "c": 4, "s": 2, "sl": 7, "npcs": [{"id": 636, "name": "Defias Blackguard"}]}]},  # trash: left out
    {"zone": 5, "name": "Somewhere", "items": []}]}
report = bj.merge_loot(inst, loot)
b1, b2 = inst[0]["bosses"]
assert b1["npc"] == 644 and b1["loot"] == [[872, 3, 2, 1, 17]] and b2["loot"] == [[5191, 3, 2, 7, 13]], inst
assert any("Defias Blackguard" in l for l in report) and any("Somewhere" in l and "no instance matched" in l for l in report)
bj.check(inst)
text = bj.render(inst, "1.0")
assert "loot={ {872,3,2,1,17} }" in text and "npc=644" in text and text.count("{ id=") == 3, text
print("build_journal ok")
