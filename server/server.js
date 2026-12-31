// Private online rooms. A room is reached only with its 6 character code; there is no public list.
// Nothing is stored: moves and voice pass straight through. Voice goes between adults only.
const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { WebSocketServer } = require('ws');

const MAX = 6, ROOMS = 200, PER_IP = 8, ABC = 'ACDEFGHJKLMNPQRTUVWXY34679';
const rooms = new Map();        // code -> Map(id -> socket)
const conns = new Map();        // ip -> open sockets
const tries = new Map();        // ip -> wrong codes this minute
const banned = new Map();       // ip -> until
const page = fs.readFileSync(path.join(__dirname, 'privacy.html'));

const server = http.createServer((q, r) => {
  const p = q.url.split('?')[0];
  if (p === '/health') { r.writeHead(200, { 'content-type': 'application/json' }); return r.end('{"ok":true}'); }
  if (p === '/' || p === '/privacy') {
    r.writeHead(200, { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=3600', 'x-content-type-options': 'nosniff' });
    return r.end(page);
  }
  r.writeHead(404); r.end();
});
const wss = new WebSocketServer({ server, path: '/room', maxPayload: 4100, perMessageDeflate: false });

const ipOf = q => String(q.headers['cf-connecting-ip'] || (q.headers['x-forwarded-for'] || '').split(',')[0].trim() || q.socket.remoteAddress);
const str = (v, n) => (typeof v === 'string' ? v : '').replace(/[\u0000-\u001f\u200e\u200f\u202a-\u202e\u2066-\u2069]/g, ' ').slice(0, n);
const look = m => ({ name: str(m && m.name, 14), cls: str(m && m.cls, 12), outfit: str(m && m.outfit, 24), hat: str(m && m.hat, 24), rate: Math.min(24000, Math.max(8000, Number(m && m.rate) | 0)) });
const send = (s, m) => { if (s.readyState === 1 && s.bufferedAmount < 200000) s.send(typeof m === 'string' ? m : JSON.stringify(m)); };
const others = s => s.room ? [...s.room.values()].filter(o => o !== s) : [];

function leave(s) {
  if (!s.room) return;
  s.room.delete(s.id);
  for (const o of s.room.values()) send(o, { t: 'gone', id: s.id });
  if (!s.room.size) rooms.delete(s.code);
  s.room = null;
}
function enter(s, code, m) {
  const room = rooms.get(code);
  let id = 1; while (room.has(id)) id++;
  Object.assign(s, { room, code, id, look: look(m.me), adult: m.adult === true, by: new Set() });
  send(s, { t: 'in', id, code, others: [...room.values()].map(o => ({ id: o.id, me: o.look, adult: o.adult })) });
  for (const o of room.values()) send(o, { t: 'join', id, me: s.look, adult: s.adult });
  room.set(id, s);
}
function refuse(s, why) { send(s, { t: 'err', why }); s.close(4000, why); }

wss.on('connection', (s, q) => {
  const ip = s.ip = ipOf(q);
  s.alive = true; s.n = s.bytes = 0;
  conns.set(ip, (conns.get(ip) || 0) + 1);
  s.on('close', () => { leave(s); const n = conns.get(ip) - 1; if (n > 0) conns.set(ip, n); else conns.delete(ip); });
  s.on('error', () => {});
  s.on('pong', () => { s.alive = true; });
  if ((banned.get(ip) || 0) > Date.now()) return refuse(s, 'banned');
  if (conns.get(ip) > PER_IP) return refuse(s, 'busy');
  s.wait = setTimeout(() => { if (!s.room) s.close(4001, 'idle'); }, 15000);
  s.on('message', (d, bin) => {
    s.n++; s.bytes += d.length;
    if (s.n > 120 || s.bytes > 90000) return s.close(4002, 'too fast');   // per second
    if (bin) {                                                              // live voice: first byte becomes the speaker
      if (!s.room || !s.adult || !d.length || d.length > 4000) return;
      const b = Buffer.concat([Buffer.from([s.id]), d]);
      for (const o of others(s)) if (o.adult && o.readyState === 1 && o.bufferedAmount < 60000) o.send(b);
      return;
    }
    let m; try { m = JSON.parse(d); } catch { return; }
    if (!m || typeof m !== 'object') return;
    if (!s.room) {
      if (m.t === 'host') {
        if (rooms.size >= ROOMS) return refuse(s, 'busy');
        let c; do c = Array.from({ length: 6 }, () => ABC[crypto.randomInt(ABC.length)]).join(''); while (rooms.has(c));
        rooms.set(c, new Map()); enter(s, c, m);
      } else if (m.t === 'join') {
        if ((tries.get(ip) || 0) >= 10) return refuse(s, 'wait');
        const c = str(m.code, 6).toUpperCase(), room = rooms.get(c);
        if (!room) { tries.set(ip, (tries.get(ip) || 0) + 1); return refuse(s, 'none'); }
        if (room.size >= MAX) return refuse(s, 'full');
        enter(s, c, m);
      }
      return;
    }
    const to = s.room.get(m.to);
    switch (m.t) {
      case 'bye': leave(s); s.close(); break;      // the proxy in front reports a closed socket seconds late
      case 's': { const x = Number(m.x); if (Number.isFinite(x)) { const t = JSON.stringify({ t: 's', id: s.id, x: Math.round(x), f: m.f > 0 ? 1 : -1, a: str(m.a, 24) }); for (const o of others(s)) send(o, t); } break; }
      case 'ask': if (to && to !== s) send(to, { t: 'ask', id: s.id, k: str(m.k, 24) }); break;
      case 'ans': if (to && to !== s) send(to, { t: 'ans', id: s.id, k: str(m.k, 24), y: m.y === true }); break;
      case 'report': if (to && to !== s && !to.by.has(s.ip)) {
        to.by.add(s.ip);
        console.log(JSON.stringify({ report: str(m.why, 16), room: s.code, about: to.look.name, by: s.look.name, at: new Date().toISOString() }));
        if (to.by.size >= 2) { banned.set(to.ip, Date.now() + 864e5); refuse(to, 'banned'); }     // two different people
      }
    }
  });
});
setInterval(() => { for (const s of wss.clients) s.n = s.bytes = 0; }, 1000).unref();
setInterval(() => { tries.clear(); for (const [k, t] of banned) if (t < Date.now()) banned.delete(k); }, 60000).unref();
setInterval(() => { for (const s of wss.clients) { if (!s.alive) { s.terminate(); continue; } s.alive = false; s.ping(); } }, 25000).unref();
process.on('SIGTERM', () => { for (const s of wss.clients) s.close(1012, 'restart'); server.close(() => process.exit(0)); setTimeout(() => process.exit(0), 3000); });
server.listen(process.env.PORT || 10000, () => console.log('listening on', server.address().port));
