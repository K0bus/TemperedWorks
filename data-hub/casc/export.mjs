// Dump DB2 tables of a Forever build to OUT_DIR/<Table>.json (+ build.txt).
// Usage: node export.mjs OUT_DIR [product]   product default: wow_classic_beta (1.60.x; see README for the open question)
import { Temporal } from "@js-temporal/polyfill";
import fs from "node:fs";
import { CASCClient, WDCReader, DBDParser } from "@rhyster/wow-casc-dbc";
// the library needs Temporal and Map.getOrInsert*, which Node < 26 lacks
globalThis.Temporal ??= Temporal;
Map.prototype.getOrInsert ??= function (k, v) { if (!this.has(k)) this.set(k, v); return this.get(k); };
Map.prototype.getOrInsertComputed ??= function (k, f) { if (!this.has(k)) this.set(k, f(k)); return this.get(k); };

const TABLES = process.env.TABLES ? process.env.TABLES.split(",") : ["SkillLine", "SkillLineAbility", "SpellName", "SpellReagents", "SpellEffect", "ItemEffect", "ItemXItemEffect", "ItemSparse", "SpellTotems"];
// TABLES=SpellTotems node export.mjs OUT: only the named tables (the others stay as they are)
const [out, product = "wow_classic_beta"] = process.argv.slice(2);
if (!out) { console.error("usage: node export.mjs OUT_DIR [product]"); process.exit(2); }
fs.mkdirSync(out, { recursive: true });

const version = await CASCClient.getProductVersion("us", product);
const c = new CASCClient("us", product, version);
await c.init(); await c.loadRemoteTACTKeys(); await c.loadRemoteListFile();
for (const t of TABLES) {
  const id = c.getFileDataIDByName(`dbfilesclient/${t.toLowerCase()}.db2`);
  const key = c.getContentKeysByFileDataID(id)?.find((d) => d.localeFlags & CASCClient.LocaleFlags.enUS);
  if (!key) throw new Error(`${t}: not found in ${product}`);
  const { buffer, blocks } = await c.getFileByContentKey(key.cKey, true); // partial decrypt: skip encrypted blocks
  const p = await DBDParser.parse(new WDCReader(buffer, blocks));
  const rows = p.getAllIDs().map((i) => p.getRowData(i));
  fs.writeFileSync(`${out}/${t}.json`, JSON.stringify(rows));
  console.log(t, rows.length);
}
fs.writeFileSync(`${out}/build.txt`, version.VersionsName);
