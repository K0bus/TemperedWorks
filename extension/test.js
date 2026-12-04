// node test.js : parsers on fixtures shaped like the real Wowhead Forever pages, then writes the export fixture
// that the addon's test imports (tests/fixtures/extension_export.lua).
const assert = require("assert"), fs = require("fs"), path = require("path");
const X = require("./content.js");

const fakeDoc = (scripts, rows = {}) => ({
  scripts: scripts.map(t => ({ textContent: t })),
  getElementById: id => rows[id] ? { querySelectorAll: () => rows[id].map(r => ({
    querySelector: sel => sel.includes("/npc=") ? { getAttribute: () => `https://x/forever/npc=${r.id}/n` }
      : { textContent: r.zone } })) } : null,
});

const itemScript = `new Listview({template: 'npc', id: 'sold-by', name: 'Sold by', parent: 'x', data: [{"id":2805,"location":[45],"name":"Deneb Walker","stock":-1,"cost":[[2444]]},{"id":99,"name":"Tricky \\"Name\\" [x]","cost":[[0,[[1,2]]]]}]});
new Listview({template: 'npc', id: 'dropped-by', data: [{"id":7,"name":"Boar","percent":1.2}]});`;
const doc = fakeDoc([itemScript], { "tab-sold-by": [{ id: 2805, zone: "Arathi Highlands" }] });
const src = X.parseSources(doc, "item", 16112);
assert.strictEqual(src.length, 3);
assert.deepStrictEqual(src[0], { bucket: "item", ref: 16112, kind: "vendor", entity: "npc:2805", entityId: 2805, npc: "Deneb Walker", zone: "Arathi Highlands", cost: 2444 });
assert.strictEqual(src[1].npc, 'Tricky "Name" [x]');
assert.strictEqual(src[2].kind, "drop");

const spellScript = `new Listview({template: 'npc', id: 'taught-by-npc', name: 'x', data: [{"id":3373,"name":"Arnok","tag":"First Aid Trainer"}]});`;
const sp = X.parseSources(fakeDoc([spellScript]), "spell", 7934);
assert.strictEqual(sp.length, 1);
assert.strictEqual(sp[0].kind, "trainer");
assert.strictEqual(X.parseSources(fakeDoc([spellScript]), "item", 1).length, 0); // trainers only on spell pages

const pos = X.parsePosition(fakeDoc([`var g_mapperData = {"1637":[{"count":1,"coords":[[34,84.4]],"uiMapId":1454,"uiMapName":"Orgrimmar"}]};`]));
assert.deepStrictEqual(pos, { map: 1454, zone: "Orgrimmar", x: 34, y: 84.4 });
assert.strictEqual(X.parsePosition(fakeDoc(["nothing"])), null);

const store = { item: {}, spell: {}, pos: {} };
assert.strictEqual(X.addSources(store, src.concat(sp)), 4);
assert.strictEqual(X.addSources(store, src), 0);                 // no duplicates
store.pos["npc:3373"] = pos;
store.pos["npc:2805"] = { map: 1417, zone: "Arathi Highlands", x: 27, y: 58.8 };
assert.strictEqual(X.countEntries(store), 4);
const text = X.exportLua(store);
assert.ok(text.includes("CW.RecipeSourcesSeed") && text.includes("map = 1454") && text.includes('npc = "Tricky \\"Name\\" [x]"'));
// zone page: items dropped by creatures, with them; objects / quest rewards (no creature source) are left out
const zoneScript = `new Listview({template: 'item', id: 'drops', name: 'x', data: [{"id":872,"name":"Rockslicer","quality":3,"classs":2,"subclass":1,"slot":17,"sourcemore":[{"dd":-1,"n":"Rhahk'Zor","t":1,"ti":644,"z":1581}]},{"id":5197,"quality":3,"classs":2,"subclass":4,"slot":13,"sourcemore":[{"n":"Cookie","t":1,"ti":645},{"n":"Cookie","t":1,"ti":645}]},{"id":1,"sourcemore":[{"n":"A chest","t":2,"ti":7}]},{"id":2}]});`;
const zl = X.parseZoneLoot(fakeDoc([zoneScript]), 1581, "The Deadmines");
assert.strictEqual(zl.items.length, 2);
assert.deepStrictEqual(zl.items[0], { id: 872, q: 3, c: 2, s: 1, sl: 17, npcs: [{ id: 644, name: "Rhahk'Zor" }] });
assert.strictEqual(zl.items[1].npcs.length, 1); // the same creature twice counts once
assert.strictEqual(X.parseZoneLoot(fakeDoc(["nothing"]), 1, "x").items.length, 0);
const lootJson = JSON.parse(X.exportLoot({ loot: { 1581: zl } }));
assert.strictEqual(lootJson.zones[0].name, "The Deadmines");
const dirLoot = path.join(__dirname, "..", "tests", "fixtures");
fs.mkdirSync(dirLoot, { recursive: true });
fs.writeFileSync(path.join(dirLoot, "extension_loot.json"), X.exportLoot({ loot: { 1581: zl } }));
const dir = path.join(__dirname, "..", "tests", "fixtures");
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(path.join(dir, "extension_export.lua"), text);
// spell page whose "Taught by" tab lists an item (not a trainer): not empty, the item page has to be captured
const tbi = X.parseTaughtByItems(fakeDoc([`new Listview({template: 'item', id: 'taught-by-item', name: 'x', data: [{"id":16109,"name":"Recipe: Minor Spellblasting Potion","source":[2]}]});`]));
assert.deepStrictEqual(tbi, [{ id: 16109, name: "Recipe: Minor Spellblasting Potion" }]);
assert.strictEqual(X.parseTaughtByItems(fakeDoc([`new Listview({template: 'item', id: 'taught-by-recipe', data: [{"id":5}]});`])).length, 1); // other taught-by-* id
assert.strictEqual(X.parseTaughtByItems(fakeDoc(["nothing"])).length, 0);
const viaItem = X.buildBatch([], "u", "spell", 1250, tbi);
assert.deepStrictEqual(viaItem.visits, []);                                    // no "empty" visit
assert.deepStrictEqual(viaItem.recipe_items, [{ item_id: 16109, recipe_id: 1250 }]);
// a recipe item "Contained in" another item: kept as an 'other' source naming the container, not "empty"
const box = X.parseSources(fakeDoc([`new Listview({template: 'item', id: 'contained-in-item', name: 'x', data: [{"id":11111,"name":"Small Brown-wrapped Package","percent":2}]});`]), "item", 16109);
assert.strictEqual(box.length, 1); assert.strictEqual(box[0].kind, "container"); assert.strictEqual(box[0].rate, 2);
assert.deepStrictEqual(X.buildBatch(box, "u", "item", 16109).items[0], { type: "other", item_id: 16109, details: { container_item_id: 11111, name: "Small Brown-wrapped Package" }, drop_rate: 0.02 });
// "Reward from" tab: quests that give the item
const rq = X.parseSources(fakeDoc([`new Listview({template: 'quest', id: 'reward-from-quest', name: 'x', data: [{"id":4506,"name":"Dadanga is Hungry!","level":55,"reqlevel":47,"side":2}]});`]), "item", 11111);
assert.strictEqual(rq.length, 1); assert.strictEqual(rq[0].kind, "quest");
assert.deepStrictEqual(X.buildBatch(rq, "u", "item", 11111).items[0], { type: "quest", item_id: 11111, quest_id: 4506, details: { name: "Dadanga is Hungry!", level: 55, req: 47, side: 2 } });
assert.strictEqual(X.parseSources(fakeDoc([`new Listview({template: 'quest', id: 'reward-from-q2', data: [{"id":9,"name":"Q"}]});`]), "item", 1).length, 1); // other id spelling
// spell page whose recipe is a quest reward (tab #reward-from-q), e.g. Mooncloth Boots
const sq = X.parseSources(fakeDoc([`new Listview({template: 'quest', id: 'reward-from-q', data: [{"id":5001,"name":"Some Quest","level":50}]});`]), "spell", 19435);
assert.strictEqual(sq.length, 1);
assert.deepStrictEqual(X.buildBatch(sq, "u", "spell", 19435).items[0], { type: "quest", recipe_id: 19435, quest_id: 5001, details: { name: "Some Quest", level: 50 } });
assert.strictEqual(X.parseSources(fakeDoc([`new Listview({template: 'quest', id: 'reward-from-q', data: [{"id":5001}]});`]), "spell", 1).length, 1);
// Data Hub payload: item pages -> item_id, spell pages -> recipe_id, world objects -> object_id
const batch = X.buildBatch(src.concat(sp).concat([{ bucket: "item", ref: 16112, kind: "drop", entity: "object:55", entityId: 55, npc: "Chest" }]), "https://www.wowhead.com/forever/item=16112", "item", 16112);
assert.deepStrictEqual(batch.items[0], { type: "vendor", item_id: 16112, npc_id: 2805, details: { name: "Deneb Walker" }, zone: "Arathi Highlands", cost_copper: 2444 });
assert.deepStrictEqual(batch.items[3], { type: "trainer", recipe_id: 7934, npc_id: 3373, details: { name: "Arnok" } });
assert.deepStrictEqual(batch.items[4], { type: "object", item_id: 16112, object_id: 55, details: { name: "Chest" } });
assert.strictEqual(batch.origin, "wowhead_ext");
assert.deepStrictEqual(batch.visits, [{ page_type: "item", ref_id: 16112, found: 5 }]);
assert.deepStrictEqual(X.buildBatch([], "u", "spell", 9), { origin: "wowhead_ext", origin_ref: "u", visits: [{ page_type: "spell", ref_id: 9, found: 0 }], recipe_items: [], items: [] });
fs.writeFileSync(path.join(dir, "extension_batch.json"), JSON.stringify(batch));   // the hub's tests post this file
console.log("extension ok");
