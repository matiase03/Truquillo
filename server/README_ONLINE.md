# Truco: Sin Patrón — Relay 1v1 Online (Cloudflare Worker opcional)

Si en vez de Supabase Realtime querés tu propio relay WebSocket gratis en Cloudflare Workers:
1. Creá un Worker nuevo en https://dash.cloudflare.com/
2. Pegá este código y dale **Deploy**.
3. En el juego (**1v1 ONLINE → Configurar servidor**), pegá `wss://tu-worker.workers.dev` y dejá el campo **Anon Key** vacío.

```js
// server/cloudflare-worker.js
const rooms = new Map();

export default {
  async fetch(request) {
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response("Truco Sin Patrón relay OK", { status: 200 });
    }
    const url = new URL(request.url);
    const room = (url.searchParams.get("room") || "DEFAULT").toUpperCase();
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    server.accept();

    if (!rooms.has(room)) rooms.set(room, new Set());
    const peers = rooms.get(room);
    peers.add(server);

    server.addEventListener("message", (evt) => {
      for (const peer of peers) {
        if (peer !== server && peer.readyState === 1) {
          peer.send(evt.data);
        }
      }
    });

    const cleanup = () => {
      peers.delete(server);
      if (peers.size === 0) rooms.delete(room);
    };
    server.addEventListener("close", cleanup);
    server.addEventListener("error", cleanup);

    return new Response(null, { status: 101, webSocket: client });
  }
};
```
