// Abre la versión web en una pantalla de celu acostado, la empieza con un toque y saca fotos.  node herramientas/web.js carpeta
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
const raiz = path.join(__dirname, '../salida/web'), T = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' };
const srv = http.createServer((q, r) => { const f = path.join(raiz, q.url === '/' ? 'index.html' : q.url.split('?')[0]); fs.readFile(f, (e, d) => { r.writeHead(e ? 404 : 200, { 'content-type': T[path.extname(f)] || 'application/octet-stream' }); r.end(d); }); });
srv.listen(0, async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const p = await (await b.newContext({ viewport: { width: 915, height: 412 }, deviceScaleFactor: 1, hasTouch: true, isMobile: true })).newPage(); const log = [];
  p.on('console', m => log.push(m.type() + ': ' + m.text())); p.on('pageerror', e => log.push('ERROR ' + e.message));
  const t = Date.now(); await p.goto(`http://localhost:${srv.address().port}/`); await p.waitForFunction(() => { const s = document.getElementById('status'); return !s || getComputedStyle(s).visibility === 'hidden' || getComputedStyle(s).display === 'none' }, null, { timeout: 60000 });
  console.log('arranca a los', (Date.now() - t) / 1000, 's'); await p.waitForTimeout(3000); const d = process.argv[2]; await p.screenshot({ path: d + '/web-titulo.png' });
  await p.touchscreen.tap(400, 200); await p.waitForTimeout(7000); await p.screenshot({ path: d + '/web-7b.png' });
  console.log([...new Set(log)].slice(0, 20).join('\n')); await b.close(); srv.close(); });
