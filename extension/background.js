// Service worker: the only place that talks to the Data Hub (a content script on https://wowhead.com cannot call
// http://127.0.0.1 itself: CORS). Message: { path, method?, body? } -> { ok, status, data } | { ok:false, error }.
"use strict";
chrome.runtime.onMessage.addListener((msg, _sender, reply) => {
  if (!msg || msg.type !== "hub") return false;
  (async () => {
    const { hub } = await chrome.storage.local.get("hub");
    if (!hub || !hub.url) return reply({ ok: false, error: "Hub non configuré (options de l'extension)." });
    try {
      const r = await fetch(hub.url.replace(/\/+$/, "") + msg.path, {
        method: msg.method || "GET",
        headers: { "Content-Type": "application/json", ...(hub.token ? { Authorization: "Bearer " + hub.token } : {}) },
        body: msg.body ? JSON.stringify(msg.body) : undefined,
      });
      const data = await r.json().catch(() => null);
      reply({ ok: r.ok, status: r.status, data, error: r.ok ? null : (data && data.detail ? JSON.stringify(data.detail) : "HTTP " + r.status) });
    } catch (e) { reply({ ok: false, error: "Hub injoignable : " + e.message }); }
  })();
  return true; // async reply
});
