// node render.js <out dir> <script.js[+more.js]> [name filter]
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
(async () => {
  const [out, file, only] = process.argv.slice(2); fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch(), p = await b.newPage();
  p.on('pageerror', e => { console.log('ERR', e.message); process.exitCode = 1; });
  for (const f of ['lib.js', ...file.split('+')]) await p.addScriptTag({ content: fs.readFileSync(path.join(__dirname, f), 'utf8') });
  const names = await p.evaluate(() => window.jobs.map(j => j[0]));
  for (const n of names) { if (only && !new RegExp(only).test(n)) continue; const d = await p.evaluate(n => window.jobs.find(j => j[0] == n)[1](), n); fs.writeFileSync(`${out}/${n}.png`, Buffer.from(d.split(',')[1], 'base64')); }
  await b.close(); console.log('done');
})();
