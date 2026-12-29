// Paints eyes on the class heads and trims cut-off hair. Run once: node faces.js <in dir> <out dir>
const fs = require('fs'), { chromium } = require('playwright');
const [, , IN, OUT] = process.argv;
const EYES = {   // [x, y, rx, ry, tilt] left, right; iris, lash, skin
  mage: [[[234, 172, 23, 25, -.05], [301, 199, 15, 23, .1]], ['#c07bff', '#5b1fd0'], '#1d1140', '#f79a9c'],
  archer: [[[301, 164, 23, 22, .25], [358, 190, 13, 20, .2]], ['#8df06a', '#1e8a3c'], '#2a1508', '#f59a5e'],
  rogue: [[[187, 177, 25, 20, .22], [254, 189, 16, 20, .1]], ['#ff8f7a', '#c01f38'], '#1c0f1e', '#dd8672'],
};
const CUT = {
  sara: [[-5, 120], [3, 170], [6, 222], [20, 268], [38, 248], [60, 288], [80, 262], [104, 286], [118, 250], [118, 305], [-5, 305]],
  reem: [[-5, 262], [14, 258], [40, 270], [52, 296], [52, 305], [-5, 305]],
};
const draw = async ([src, eyes, cut]) => {
  const im = new Image(); im.src = src; await im.decode();
  const c = document.createElement('canvas'); c.width = im.width; c.height = im.height;
  const g = c.getContext('2d'); g.drawImage(im, 0, 0); g.lineCap = 'round'; g.lineJoin = 'round';
  if (cut) {
    g.globalCompositeOperation = 'destination-out'; g.beginPath(); cut.forEach(p => g.lineTo(...p)); g.fill();
    g.globalCompositeOperation = 'source-atop'; g.strokeStyle = '#2a0f14'; g.lineWidth = 6; g.stroke();
  }
  if (eyes) for (const [x, y, rx, ry, a] of eyes[0]) {
    const E = (X, Y, A, B, f) => { g.beginPath(); g.ellipse(X, Y, A, B, 0, 0, 7); g.fillStyle = f; g.fill(); };
    g.save(); g.translate(x, y); g.rotate(a);
    const s = g.createRadialGradient(0, 0, rx * .8, 0, 0, rx * 1.45); s.addColorStop(0, eyes[3]); s.addColorStop(.6, eyes[3]); s.addColorStop(1, eyes[3] + '00');
    g.save(); g.scale(1, ry / rx); E(0, 0, rx * 1.45, rx * 1.45, s); g.restore();
    g.save(); g.beginPath(); g.moveTo(-rx, 2); g.quadraticCurveTo(-rx * .6, -ry * .95, rx * .15, -ry * .9); g.quadraticCurveTo(rx, -ry * .7, rx, 0); g.quadraticCurveTo(rx * .7, ry * .95, 0, ry * .95); g.quadraticCurveTo(-rx * .8, ry * .85, -rx, 2); g.clip();
    g.fillStyle = '#fffdfa'; g.fillRect(-60, -60, 120, 120);
    const w = Math.min(rx * .72, ry * .8), ir = g.createLinearGradient(0, -ry, 0, ry); ir.addColorStop(0, eyes[1][1]); ir.addColorStop(1, eyes[1][0]);
    E(2, 1, w, ry * .92, eyes[2]); E(2, 2, w - 2.5, ry * .84, ir); E(2, 0, w * .45, ry * .45, eyes[2]);
    g.fillStyle = 'rgba(40,10,50,.3)'; g.fillRect(-60, -ry, 120, ry * .42);
    E(2 - w * .35, -ry * .35, w * .34, ry * .25, '#fff'); E(2 + w * .4, ry * .42, w * .18, ry * .13, '#ffffffcc'); g.restore();
    g.strokeStyle = eyes[2]; g.lineWidth = 6; g.beginPath(); g.moveTo(-rx - 4, 3); g.quadraticCurveTo(-rx * .6, -ry * 1.05, rx * .15, -ry * .97); g.quadraticCurveTo(rx * .9, -ry * .85, rx + 1, -2); g.stroke();
    g.lineWidth = 2.4; g.beginPath(); g.moveTo(-rx * .6, ry * .82); g.quadraticCurveTo(0, ry * 1.12, rx * .7, ry * .72); g.stroke();
    g.lineWidth = 5; g.beginPath(); g.moveTo(-rx * 1.05, -ry * 1.35); g.quadraticCurveTo(0, -ry * 1.75, rx * 1.05, -ry * 1.3); g.stroke();
    g.restore();
  }
  return c.toDataURL();
};
(async () => {
  const b = await chromium.launch(), p = await b.newPage();
  for (const n of new Set([...Object.keys(EYES), ...Object.keys(CUT)])) {
    const u = 'data:image/png;base64,' + fs.readFileSync(`${IN}/${n}.png`, 'base64');
    fs.writeFileSync(`${OUT}/${n}.png`, Buffer.from((await p.evaluate(draw, [u, EYES[n], CUT[n]])).split(',')[1], 'base64'));
  }
  await b.close();
})();
