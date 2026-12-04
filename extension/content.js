// TemperedWorks - Wowhead sources.
// Runs only on the Wowhead Forever page you are looking at and only reads what is already in that page:
// no request is made by the extension. Click "Capture" on a spell page (trainers), an item page (vendors,
// drops) and, to add the position, on the NPC / object page. "Copy" puts the text to paste in the addon
// (/tw admin > Import) on the clipboard.
"use strict";

// ---------------------------------------------------------------- parsing (pure, testable)
/** The JSON value (array/object) starting at text[start] (a "[" or "{"), string-aware. */
function sliceJson(text, start) {
  const open = text[start], close = open === "[" ? "]" : "}";
  let depth = 0, inStr = false, esc = false;
  for (let i = start; i < text.length; i++) {
    const c = text[i];
    if (inStr) { if (esc) esc = false; else if (c === "\\") esc = true; else if (c === '"') inStr = false; continue; }
    if (c === '"') inStr = true;
    else if (c === open) depth++;
    else if (c === close && --depth === 0) return text.slice(start, i + 1);
  }
  return null;
}

/** data array of the Listview `id` found in the page scripts, or []. */
function listviewData(scripts, id) {
  for (const s of scripts) {
    const at = s.indexOf("id: '" + id + "'");
    if (at < 0) continue;
    const d = s.indexOf("data:", at);
    if (d < 0) continue;
    const from = s.indexOf("[", d);
    const json = from >= 0 && from - d < 12 ? sliceJson(s, from) : null;
    if (json) { try { return JSON.parse(json); } catch (e) { /* next script */ } }
  }
  return [];
}

/** zone name per entity id from the rendered rows of a listview (the data only has zone ids). */
function zoneNamesFromDom(doc, id) {
  const out = {};
  const root = doc.getElementById("tab-" + id);
  if (!root) return out;
  for (const tr of root.querySelectorAll("tr")) {
    const link = tr.querySelector('a[href*="/npc="], a[href*="/object="], a[href*="/quest="]');
    const zone = tr.querySelector('a[href*="/zone="]');
    const m = link && link.getAttribute("href").match(/\/(npc|object|quest)=(\d+)/);
    if (m && zone) out[m[1] + ":" + m[2]] = zone.textContent.trim();
  }
  return out;
}

const KIND_OF_LISTVIEW = {
  "taught-by-npc": ["trainer", "npc"],
  "sold-by": ["vendor", "npc"],
  "dropped-by": ["drop", "npc"],
  "pick-pocketed-from": ["drop", "npc"],
  "contained-in-object": ["drop", "object"],
  "gathered-from-object": ["drop", "object"],
  "reward-from-q": ["quest", "quest"],           // "Reward from" tab (the id seen in page URLs: #reward-from-q): quests that give the item or recipe
  "reward-from-quest": ["quest", "quest"],
  "contained-in-item": ["container", "item"],   // the recipe item comes out of another item (a package, a bag...)
};

/** Sources on a spell / item page: [{ key, kind, id, ref, name, zone?, cost? }] */
function parseSources(doc, pageType, pageId) {
  const scripts = [...doc.scripts].map(s => s.textContent);
  const out = [];
  // the exact id of the quest tab is not guaranteed: accept any "reward-from*" listview of quests
  const lists = Object.entries(KIND_OF_LISTVIEW);
  if (!listviewData(scripts, "reward-from-q").length && !listviewData(scripts, "reward-from-quest").length)
    for (const sc of scripts) { const m = /template:\s*'quest',\s*id:\s*'(reward-from[\w-]*)'/.exec(sc); if (m) { lists.push([m[1], ["quest", "quest"]]); break; } }
  for (const [lv, [kind, ent]] of lists) {
    if (pageType === "spell" && kind !== "trainer" && kind !== "quest") continue;   // a quest can teach the recipe spell directly
    if (pageType === "item" && kind === "trainer") continue;
    const rows = listviewData(scripts, lv);
    if (!rows.length) continue;
    const zones = zoneNamesFromDom(doc, lv);
    for (const r of rows) {
      if (typeof r.id !== "number") continue;
      const cost = Array.isArray(r.cost) && Array.isArray(r.cost[0]) && typeof r.cost[0][0] === "number" ? r.cost[0][0] : undefined;
      out.push({
        bucket: pageType, ref: pageId, kind, entity: ent + ":" + r.id, entityId: r.id,
        npc: r.name || r.displayName || ("#" + r.id), zone: zones[ent + ":" + r.id], cost,
        ...(typeof r.percent === "number" ? { rate: r.percent } : {}),   // Wowhead's drop chance in %
        ...(kind === "quest" ? { quest: { level: r.level, req: r.reqlevel, side: r.side } } : {}),   // side: 1 Alliance, 2 Horde
      });
    }
  }
  return out;
}

/** Recipe items listed on a spell page ("Taught by" tab with items, e.g. a dropped "Recipe: ..."): [{ id, name }].
 *  Their vendors / drops are on the item page, so a spell page with only these is not empty. */
function parseTaughtByItems(doc) {
  const scripts = [...doc.scripts].map(s => s.textContent);
  let rows = listviewData(scripts, "taught-by-item");
  if (!rows.length) {
    for (const s of scripts) {
      const m = /template:\s*'item',\s*id:\s*'(taught-by[\w-]*)'/.exec(s);
      if (m && (rows = listviewData(scripts, m[1])).length) break;
    }
  }
  return rows.filter(r => typeof r.id === "number").map(r => ({ id: r.id, name: r.name || ("#" + r.id) }));
}

/** Position of an NPC / object page: { map, zone, x, y } from the page's mapper data. */
function parsePosition(doc) {
  for (const s of [...doc.scripts].map(x => x.textContent)) {
    const at = s.search(/g_mapperData\s*=/);
    if (at < 0) continue;
    const from = s.indexOf("{", at);
    const json = from >= 0 ? sliceJson(s, from) : null;
    if (!json) continue;
    let data;
    try { data = JSON.parse(json); } catch (e) { continue; }
    let best = null;
    for (const list of Object.values(data)) {
      for (const m of list) {
        if (!m.coords || !m.coords.length || !m.uiMapId) continue;
        if (!best || (m.count || 0) > (best.count || 0)) best = m;
      }
    }
    if (best) return { map: best.uiMapId, zone: best.uiMapName, x: best.coords[0][0], y: best.coords[0][1] };
  }
  return null;
}

/** Loot of a zone page (dungeon / raid): the items of its "drops" list that a creature drops, with the creatures.
 *  { zone, name, items: [{ id, q (quality), c (item class), s (subclass), sl (inventory slot), npcs: [{ id, name }] }] }
 *  No drop rate: the zone page does not carry one (only the boss pages do). */
function parseZoneLoot(doc, zoneId, zoneName) {
  const scripts = [...doc.scripts].map(s => s.textContent);
  const items = [];
  for (const r of listviewData(scripts, "drops")) {
    if (typeof r.id !== "number" || !Array.isArray(r.sourcemore)) continue;
    const npcs = [], seen = new Set();
    for (const m of r.sourcemore) {
      if (m.t !== 1 || typeof m.ti !== "number" || seen.has(m.ti)) continue; // t 1 = a creature
      seen.add(m.ti);
      npcs.push({ id: m.ti, name: m.n || ("#" + m.ti) });
    }
    if (npcs.length) items.push({ id: r.id, q: r.quality || 1, c: r.classs || 0, s: r.subclass || 0, sl: r.slot || 0, npcs });
  }
  return { zone: zoneId, name: zoneName, items };
}

// ---------------------------------------------------------------- export (same text as the addon's Export)
const luaStr = s => '"' + String(s).replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, " ") + '"';

function entryText(e, pos) {
  const p = pos || {};
  const parts = [`kind = ${luaStr(e.kind)}`, `npc = ${luaStr(e.npc)}`];
  const zone = p.zone || e.zone;
  if (zone) parts.push(`zone = ${luaStr(zone)}`);
  if (p.map) parts.push(`map = ${p.map}`);
  if (p.x != null) parts.push(`x = ${p.x}`, `y = ${p.y}`);
  if (e.cost) parts.push(`cost = ${e.cost}`);
  return "{ " + parts.join(", ") + " }";
}

function exportLua(store) {
  const out = ["-- Recipe sources captured with the TemperedWorks Wowhead extension.", "local ADDON_NAME, CW = ...", "",
    "CW.RecipeSourcesSeed = {"];
  for (const bucket of ["item", "spell"]) {
    out.push(`    ${bucket} = {`);
    const refs = Object.keys(store[bucket] || {}).map(Number).sort((a, b) => a - b);
    for (const ref of refs) {
      out.push(`        [${ref}] = {`);
      for (const e of store[bucket][ref]) out.push("            " + entryText(e, (store.pos || {})[e.entity]) + ",");
      out.push("        },");
    }
    out.push("    },");
  }
  out.push("}");
  return out.join("\n") + "\n";
}

function addSources(store, list) {
  let added = 0;
  store.item = store.item || {}; store.spell = store.spell || {};
  for (const s of list) {
    const arr = (store[s.bucket][s.ref] = store[s.bucket][s.ref] || []);
    const found = arr.find(x => x.kind === s.kind && x.entity === s.entity);
    if (found) { Object.assign(found, { npc: s.npc, zone: s.zone || found.zone, cost: s.cost || found.cost }); continue; }
    arr.push({ kind: s.kind, entity: s.entity, npc: s.npc, zone: s.zone, cost: s.cost });
    added++;
  }
  return added;
}

function countEntries(store) {
  let n = 0;
  for (const b of ["item", "spell"]) for (const k of Object.keys(store[b] || {})) n += store[b][k].length;
  return n;
}

/** The text for Tools/build_journal.py --loot: every captured zone, as JSON. */
function exportLoot(store) {
  return JSON.stringify({ zones: Object.values(store.loot || {}).sort((a, b) => a.zone - b.zone) }, null, 1) + "\n";
}

/** Hub payload (POST /api/ingest/acquisitions) from parseSources results. Item pages are keyed by the recipe item
 *  (the hub maps it to the recipe(s) it teaches); spell pages by the recipe spell itself. */
function buildBatch(found, url, pageType, pageId, taught = []) {
  const viaItem = !found.length && taught.length;   // learned through an item: the item page still has to be captured, so not "empty"
  return {
    origin: "wowhead_ext", origin_ref: url,
    visits: pageType && !viaItem ? [{ page_type: pageType, ref_id: pageId, found: found.length }] : [],   // recorded even when the page had nothing
    recipe_items: pageType === "spell" ? taught.map(t => ({ item_id: t.id, recipe_id: pageId })) : [],
    items: found.map(f => {
      const isObj = f.entity.startsWith("object:"), isBox = f.kind === "container", isQuest = f.kind === "quest";
      const o = { type: isObj ? "object" : isBox ? "other" : f.kind };
      o[f.bucket === "item" ? "item_id" : "recipe_id"] = f.ref;
      if (isBox) o.details = { container_item_id: f.entityId, name: f.npc };   // opened later: its own page says where it comes from
      else if (isQuest) { o.quest_id = f.entityId; o.details = { name: f.npc, ...Object.fromEntries(Object.entries(f.quest || {}).filter(([, v]) => typeof v === "number")) }; }
      else { o[isObj ? "object_id" : "npc_id"] = f.entityId; o.details = { name: f.npc }; }   // the name is what the addon shows
      if (f.rate != null) o.drop_rate = Math.min(1, f.rate / 100);
      if (f.zone) o.zone = f.zone;
      if (f.cost) o.cost_copper = f.cost;
      return o;
    }),
  };
}

if (typeof module !== "undefined") module.exports = { parseTaughtByItems, buildBatch,  sliceJson, listviewData, parseSources, parsePosition, parseZoneLoot, exportLoot, exportLua, addSources, countEntries };

// ---------------------------------------------------------------- page UI (browser only)
if (typeof document !== "undefined" && typeof chrome !== "undefined" && chrome.storage) {
  const m = location.pathname.match(/\/forever\/(spell|item|npc|object|zone)=(\d+)/);
  if (m) {
    const [, type, idStr] = m, id = Number(idStr);
    const host = document.createElement("div");
    host.style.cssText = "position:fixed;right:16px;bottom:16px;z-index:2147483647";
    const root = host.attachShadow({ mode: "open" });
    root.innerHTML = `
      <style>
        .box{font:13px/1.4 system-ui,sans-serif;background:#14161c;color:#e8e6df;border:1px solid #c9a227;border-radius:8px;padding:10px 12px;width:250px;box-shadow:0 4px 18px #000a}
        h4{margin:0 0 6px;font-size:13px;color:#e6c35c;letter-spacing:.04em}
        button{font:inherit;background:#232733;color:#e8e6df;border:1px solid #5b523c;border-radius:5px;padding:5px 9px;cursor:pointer;margin:2px 4px 2px 0}
        button.p{background:#c9a227;color:#1a1408;border-color:#e6c35c}
        button:hover{border-color:#e6c35c}
        #msg{color:#a8a6a0;min-height:18px;margin:4px 0}
      </style>
      <div class="box"><h4>TEMPEREDWORKS</h4><div id="msg"></div>
        <button class="p" id="cap"></button><button id="copy">Copier</button><button id="clr">Vider</button>
        <div id="hubrow" style="display:none;margin-top:6px;border-top:1px solid #5b523c;padding-top:6px">
          <button class="p" id="send">Envoyer au hub</button><button id="next">Recette suivante →</button></div>
        <div id="open" style="margin-top:6px"></div></div>`;
    document.documentElement.appendChild(host);
    const $ = s => root.getElementById(s);
    const load = () => new Promise(r => chrome.storage.local.get("cw", v => r(v.cw || { item: {}, spell: {}, pos: {} })));
    const save = s => new Promise(r => chrome.storage.local.set({ cw: s }, r));
    const refresh = async msg => { const s = await load(); $("msg").textContent = msg || (type === "zone" ? `${Object.keys(s.loot || {}).length} zone(s) en mémoire` : `${countEntries(s)} source(s) en mémoire`); };
    $("cap").textContent = type === "npc" || type === "object" ? "Capturer la position" : type === "zone" ? "Capturer le butin" : "Capturer cette page";
    $("copy").textContent = type === "zone" ? "Copier (JSON)" : "Copier";
    $("cap").onclick = async () => {
      const s = await load();
      s.pos = s.pos || {};
      if (type === "zone") {
        const zone = parseZoneLoot(document, id, document.title.replace(/\s+-\s+Zone.*$/, ""));
        if (!zone.items.length) return refresh("Aucun butin sur cette page (donjon ou raid ?).");
        s.loot = s.loot || {};
        s.loot[id] = zone;
        await save(s);
        return refresh(`${zone.name} : ${zone.items.length} objets (${Object.keys(s.loot).length} zone(s) en mémoire)`);
      }
      if (type === "npc" || type === "object") {
        const pos = parsePosition(document);
        if (!pos) return refresh("Aucune position trouvée sur cette page.");
        s.pos[type + ":" + id] = pos;
        await save(s);
        return refresh(`Position : ${pos.zone} (${pos.x}, ${pos.y})`);
      }
      const found = parseSources(document, type, id);
      const added = addSources(s, found);
      await save(s);
      const taught = type === "spell" && !found.length ? parseTaughtByItems(document) : [];
      if (taught.length) offerItems(taught);
      refresh(found.length ? `${found.length} PNJ/objets trouvés, ${added} nouveaux` : taught.length ? "Recette apprise via un objet : capture sa page." : "Aucune source sur cette page.");
    };
    $("copy").onclick = async () => {
      const st = await load();
      const text = type === "zone" ? exportLoot(st) : exportLua(st);
      try { await navigator.clipboard.writeText(text); refresh("Copié : colle-le dans /tw admin > Importer"); }
      catch (e) { refresh("Copie impossible (autorise le presse-papiers)."); }
    };
    $("clr").onclick = async () => { await save({ item: {}, spell: {}, pos: {}, loot: {} }); refresh("Mémoire vidée."); };
    // ---- Data Hub: send what this page shows, and jump to the next recipe that lacks a source
    const hub = msg => new Promise(r => chrome.runtime.sendMessage({ type: "hub", ...msg }, r));
    const hasHub = !(type === "npc" || type === "object" || type === "zone");
    chrome.storage.local.get("hub", v => { if (v.hub && v.hub.url && hasHub) root.getElementById("hubrow").style.display = "block"; });
    // recipe taught by an item: offer to open the item page instead of calling the spell page empty
    const offerItems = taught => {
      const box = $("open"); box.textContent = "";
      for (const t of taught) {
        const b = document.createElement("button");
        b.textContent = "Ouvrir : " + t.name; b.className = "p";
        b.onclick = () => { location.href = "/forever/item=" + t.id; };
        box.appendChild(b);
      }
    };
    const boxes = found => found.filter(f => f.kind === "container").map(f => ({ id: f.entityId, name: f.npc }));
    $("send").onclick = async () => {
      const found = parseSources(document, type, id);
      const taught = type === "spell" ? parseTaughtByItems(document) : [];
      refresh("Envoi…");
      const r = await hub({ path: "/api/ingest/acquisitions", method: "POST", body: buildBatch(found, location.href.split("#")[0], type, id, taught) });
      if (r && r.ok && boxes(found).length) { offerItems(boxes(found)); refresh("Contenu dans un objet : ouvre-le pour trouver d'où il vient."); return; }
      if (r && r.ok && !found.length && taught.length) { offerItems(taught); return refresh("Recette apprise via un objet : capture sa page (bouton ci-dessous)."); }
      refresh(r && r.ok ? (found.length ? `Hub : ${r.data.saved} enregistrée(s), ${r.data.duplicates} doublon(s)` : "Hub : page notée « rien sur Wowhead »")
                          + (r.data.unknown_recipe ? `, ${r.data.unknown_recipe} recette inconnue` : "")
                        : "Hub : " + ((r && r.error) || "échec"));
    };
    $("next").onclick = async () => {
      const { hubAfter = 0 } = await new Promise(r => chrome.storage.local.get("hubAfter", r));
      const r = await hub({ path: "/api/gaps/next?after=" + hubAfter });
      if (!r || !r.ok) return refresh("Hub : " + ((r && r.error) || "échec"));
      if (!r.data.recipe_id) return refresh("Plus aucune recette à collecter.");
      await new Promise(res => chrome.storage.local.set({ hubAfter: r.data.recipe_id }, res));
      location.href = (r.data.item_urls && r.data.item_urls[0]) || r.data.url;
    };
    refresh();
  }
}
