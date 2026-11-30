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
const dir = path.join(__dirname, "..", "tests", "fixtures");
fs.mkdirSync(dir, { recursive: true });
fs.writeFileSync(path.join(dir, "extension_export.lua"), text);
console.log("extension ok");
