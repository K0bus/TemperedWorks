"use strict";
const $ = id => document.getElementById(id);
chrome.storage.local.get("hub", ({ hub }) => { if (hub) { $("url").value = hub.url || ""; $("token").value = hub.token || ""; } });
$("save").onclick = async () => {
  const msg = (t, ok) => { $("msg").textContent = t; $("msg").className = ok ? "ok" : "bad"; };
  let url;
  try { url = new URL($("url").value.trim()); } catch (e) { return msg("Adresse invalide.", false); }
  const origin = url.origin + "/";
  // localhost is granted by the manifest; any other host needs the user's explicit permission (this click)
  if (!["127.0.0.1", "localhost"].includes(url.hostname) && !(await chrome.permissions.request({ origins: [origin] })))
    return msg("Permission refusée pour " + origin, false);
  await chrome.storage.local.set({ hub: { url: url.origin, token: $("token").value } });
  chrome.runtime.sendMessage({ type: "hub", path: "/api/health" }, r => {
    if (r && r.ok) msg("Connecté. Dernier build : " + (r.data.last_build || "—"), true);
    else msg((r && r.error) || "Échec.", false);
  });
};
