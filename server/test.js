// node test.js : starts the server on a free port and checks the rules
const { spawn } = require('child_process'); const WebSocket = require('ws'); const assert = require('assert');
const P = 18777, U = `ws://127.0.0.1:${P}/room`; const srv = spawn('node', ['server.js'], { cwd: __dirname, env: { ...process.env, PORT: P } });
let log = ''; srv.stdout.on('data', d => log += d); const nap = t => new Promise(r => setTimeout(r, t));
const open = (first, ip) => new Promise((ok, no) => { const w = new WebSocket(U, { headers: { 'x-forwarded-for': ip } }); w.got = []; w.bin = []; w.on('message', (d, b) => b ? w.bin.push(d) : w.got.push(JSON.parse(d))); w.on('open', () => { w.send(JSON.stringify(first)); setTimeout(() => ok(w), 120); }); w.on('error', no); w.on('close', c => w.code = c); });
const me = n => ({ name: n, cls: 'mage', outfit: 'o_blue', hat: 'h_none', rate: 16000 });
(async () => {
  await nap(500);
  assert.equal((await fetch(`http://127.0.0.1:${P}/health`)).status, 200); assert.match(await (await fetch(`http://127.0.0.1:${P}/privacy`)).text(), /WHSTO/); assert.equal((await fetch(`http://127.0.0.1:${P}/../server.js`)).status, 404);
  const a = await open({ t: 'host', me: me('A'), adult: true }, '1.1.1.1'); const code = a.got[0].code; assert.match(code, /^[A-Z0-9]{6}$/);
  const b = await open({ t: 'join', code: code.toLowerCase(), me: me('B'), adult: true }, '1.1.1.2'), kid = await open({ t: 'join', code, me: me('C'), adult: false }, '1.1.1.3');
  assert.equal(kid.got[0].others.length, 2); assert.equal(a.got.filter(m => m.t === 'join').length, 2);
  a.send(Buffer.alloc(800, 7)); kid.send(Buffer.alloc(800, 9)); a.send(JSON.stringify({ t: 's', x: 300.4, f: 1, a: 'dance' })); a.send(JSON.stringify({ t: 'ask', to: 2, k: 'x_five' })); a.send('{bad'); a.send('null'); await nap(150);
  assert.equal(b.bin.length, 1); assert.equal(b.bin[0][0], 1); assert.equal(b.bin[0].length, 801); assert.equal(kid.bin.length, 0); assert.equal(a.bin.length, 0);
  assert(b.got.some(m => m.t === 's' && m.x === 300 && m.id === 1)); assert(b.got.some(m => m.t === 'ask')); assert(!kid.got.some(m => m.t === 'ask'));
  const w = await open({ t: 'join', code: 'ZZZZZZ', me: me('X') }, '2.2.2.2'); assert.equal(w.got[0].why, 'none');
  for (let i = 0; i < 10; i++) await open({ t: 'join', code: 'ZZZZZZ', me: me('X') }, '2.2.2.2'); assert.equal((await open({ t: 'join', code, me: me('X') }, '2.2.2.2')).got[0].why, 'wait');
  a.send(JSON.stringify({ t: 'report', to: 3, why: 'abuse' })); a.send(JSON.stringify({ t: 'report', to: 3, why: 'abuse' })); await nap(100); assert.equal(kid.code, undefined); b.send(JSON.stringify({ t: 'report', to: 3, why: 'abuse' })); await nap(150); assert.equal(kid.code, 4000);
  assert.equal((await open({ t: 'join', code, me: me('C') }, '1.1.1.3')).got[0].why, 'banned'); assert.equal((log.match(/"report"/g) || []).length, 2);
  for (let i = 0; i < 4; i++) await open({ t: 'join', code, me: me('F') }, '3.3.3.' + i); assert.equal((await open({ t: 'join', code, me: me('G') }, '3.3.3.9')).got[0].why, 'full');
  a.send(JSON.stringify({ t: 's', x: 'NaN', f: 1 })); b.send('{"t":"bye"}'); await nap(100); assert(a.got.some(m => m.t === 'gone' && m.id === 2));
  for (let i = 0; i < 200; i++) a.send('{}'); await nap(200); assert.equal(a.code, 4002);
  console.log('SERVER OK'); srv.kill(); process.exit(0);
})().catch(e => { console.error('SERVER FAIL', e, log); srv.kill(); process.exit(1); });
