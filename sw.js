const CACHE_NAME = "emin-express-admin-v1";
self.addEventListener("install", event => { self.skipWaiting(); });
self.addEventListener("activate", event => { event.waitUntil(self.clients.claim()); });
self.addEventListener("push", event => {
  let data = {};
  try { data = event.data ? event.data.json() : {}; } catch (_) { data = { body: event.data ? event.data.text() : "" }; }
  const title = data.title || "Emin Express - Yeni Sipariş";
  const options = {
    body: data.body || "Yeni bir sipariş alındı.",
    icon: "./icon.svg",
    badge: "./icon.svg",
    data: { url: data.url || "./admin.html" },
    tag: data.tag || "emin-express-new-order",
    renotify: true
  };
  event.waitUntil(self.registration.showNotification(title, options));
});
self.addEventListener("notificationclick", event => {
  event.notification.close();
  const target = new URL(event.notification.data && event.notification.data.url || "./admin.html", self.registration.scope).href;
  event.waitUntil(self.clients.matchAll({ type: "window", includeUncontrolled: true }).then(list => {
    for (const client of list) if ("focus" in client) { client.navigate(target); return client.focus(); }
    return self.clients.openWindow(target);
  }));
});