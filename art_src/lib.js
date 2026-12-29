// Shared canvas helpers. Runs inside a browser page.
let seed = 1;
const rnd = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
const rr = (a, b) => a + (b - a) * rnd();
const INK = '#17122e';
const hex = c => { c = c.replace('#', ''); return [0, 2, 4].map(i => parseInt(c.substr(i, 2), 16)); };
const mix = (a, b, t) => { const x = hex(a), y = hex(b); return '#' + x.map((v, i) => Math.round(v + (y[i] - v) * t).toString(16).padStart(2, '0')).join(''); };
const lite = (c, t = .25) => mix(c, '#ffffff', t), dark = (c, t = .3) => mix(c, '#120a2a', t);
const rgba = (c, a) => { const x = hex(c); return `rgba(${x[0]},${x[1]},${x[2]},${a})`; };
const cv = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; const g = c.getContext('2d'); g.lineJoin = g.lineCap = 'round'; return [c, g]; };
const lin = (g, x0, y0, x1, y1, cs) => { const l = g.createLinearGradient(x0, y0, x1, y1); cs.forEach((c, i) => l.addColorStop(i / (cs.length - 1), c)); return l; };
const rad = (g, x, y, r, cs, r0 = 0) => { const l = g.createRadialGradient(x, y, r0, x, y, r); cs.forEach((c, i) => l.addColorStop(i / (cs.length - 1), c)); return l; };
const poly = (g, p) => { g.beginPath(); p.forEach((q, i) => i ? g.lineTo(q[0], q[1]) : g.moveTo(q[0], q[1])); g.closePath(); };
// smooth closed path through points
const blob = (g, p) => { g.beginPath(); const n = p.length; for (let i = 0; i < n; i++) { const a = p[i], b = p[(i + 1) % n], m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]; if (!i) { const z = p[n - 1]; g.moveTo((z[0] + a[0]) / 2, (z[1] + a[1]) / 2); } g.quadraticCurveTo(a[0], a[1], m[0], m[1]); } g.closePath(); };
const ink = (g, fill, w = 5) => { if (w) { g.strokeStyle = INK; g.lineWidth = w * 2; g.stroke(); } g.fillStyle = fill; g.fill(); };
const shade = (g, f) => { g.save(); g.clip(); f(); g.restore(); };
const ell = (g, x, y, a, b, r = 0) => { g.beginPath(); g.ellipse(x, y, Math.abs(a), Math.abs(b), r, 0, 7); };
