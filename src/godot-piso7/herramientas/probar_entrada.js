// Prueba que el piso 7 de Godot arranque siempre donde tiene que arrancar, cargue antes o después de que el juego lo pida:
// el Cap. 3 desde CAPÍTULOS sin tocar nada, salteando el título, y subiendo desde el 6 con Godot sin cargar.
//   python3 -m http.server 8123   y   node src/godot-piso7/herramientas/probar_entrada.js carpeta   (con Playwright)
const { chromium } = require('playwright');
const D = process.argv[2] || 'salida'; require('fs').mkdirSync(D, { recursive: true });
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=document-user-activation-required'] });
  let mal = 0;
  for (const caso of ['espera', 'saltea', 'sube']) {
    const c = await b.newContext({ viewport: { width: 900, height: 405 }, hasTouch: true, isMobile: true }), p = await c.newPage(), err = [];
    p.on('pageerror', e => err.push(e.message));
    await p.goto('http://localhost:8123/js.html'); await p.waitForFunction('typeof started!=="undefined"&&document.querySelector("#toca .ay").textContent!==""'); await p.waitForTimeout(1000);
    await p.touchscreen.tap(450, 200); await p.waitForTimeout(500);
    await p.evaluate(() => { const abre = piso7Abre; piso7Abre = () => { window.cargando = PISO7.estado === 'lista' && !!PISO7.cartel; abre(); }; });
    await p.evaluate(s => begin(s ? 4 : 3), caso === 'sube');
    if (caso === 'saltea') { await p.waitForTimeout(1600); await p.touchscreen.tap(450, 200); }
    if (caso === 'sube') await p.evaluate(() => { UI.mode = null; UI.cap = null; UI.dlg = null; piso7Carga(); c3LlegaPiso7(); });
    await p.waitForFunction('PISO7.ultimo', null, { timeout: 100000 }); await p.waitForTimeout(3000);
    await p.screenshot({ path: `${D}/${caso}.png` });
    const r = await p.evaluate(() => ({ esperaba: window.cargando, lugar: PISO7.ultimo.lugar, linterna: PISO7.ultimo.linterna }));
    const bien = !err.length && (caso === 'sube' ? r.lugar === 'piso' && r.linterna : r.lugar === 'pieza'); if (!bien) mal++;
    console.log(bien ? 'bien' : 'MAL', caso, JSON.stringify(r), err.join(' | ')); await c.close();
  }
  await b.close(); process.exit(mal ? 1 : 0);
})().catch(e => { console.log(e); process.exit(1); });
