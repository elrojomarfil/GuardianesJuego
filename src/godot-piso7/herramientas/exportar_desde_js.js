// Saca del juego en JavaScript todo lo que usa la prueba en Godot: la malla y el atlas del piso 7, los datos de los
// sprites (linterna y boca del caño por cuadro), la letra de píxeles y, con --fotos, capturas para comparar.
// Uso, desde la raíz del repo:  python3 -m http.server 8123 &  y  node prototypes/godot-piso7/herramientas/exportar_desde_js.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const D = path.join(__dirname, '..'), fotos = process.argv.includes('--fotos') ? process.argv[process.argv.indexOf('--fotos') + 1] : null;
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1152, height: 648 } });
  p.on('pageerror', e => console.log('error', e.message));
  await p.goto('http://localhost:8123/index.html'); await p.waitForFunction(() => typeof D25 !== 'undefined' && Object.keys(FR).length > 0 && Object.keys(FRM).length > 0, null, { timeout: 60000 });
  await p.evaluate(() => { window.requestAnimationFrame = () => 0; });
  const r = await p.evaluate(() => {
    const M = d25Modelador(2048); D25M = M; M.cuarto({}); D25.mundos.p7.modela(M); M.cuarto(null); M.cierra(); const V = new Uint8Array(new Float32Array(M.V).buffer); let s = ''; for (let i = 0; i < V.length; i += 32768) s += String.fromCharCode(...V.subarray(i, i + 32768));
    const fr = {}, mu = {}, lamp = {}, muz = {};
    for (const k in FR) if (/^josefa[lb]?_/.test(k)) { fr[k] = [FR[k].x, FR[k].y, FR[k].w, FR[k].h]; if (LAMP[k]) lamp[k] = LAMP[k]; }
    for (const k in FRM) mu[k] = [FRM[k].x, FRM[k].y, FRM[k].w, FRM[k].h];
    for (const k in MUZZLE) if (/^josefa_/.test(k)) muz[k] = MUZZLE[k];
    return { malla: btoa(s), atlas: M.atC.toDataURL(), alto: M.alto(), ancho: M.ANCHO, grupos: M.grupos.map(g => ({ i: g.i, n: g.n, hx: g.hx, hz: g.hz, vel: g.vel || 5, ang: g.ang ? g.ang.toString() : null, ver: g.ver ? g.ver.toString() : null })), fr, mu, lamp, muz, font: FONT, lines: Object.fromEntries(Object.entries(LINES).filter(([k]) => k.startsWith('c3'))) }; });
  fs.writeFileSync(D + '/datos/crudo.json', JSON.stringify(r)); console.log(r.grupos, r.alto, Object.keys(r.fr).length, Object.keys(r.lamp).length);
  if (fotos) {
    await p.evaluate(() => { document.querySelectorAll('body *:not(#gl):not(script):not(style)').forEach(e => { if (!e.contains(document.getElementById('gl'))) e.style.display = 'none'; }); begin(3); UI.mode = null; UI.room = null; UI.fade = 0; Object.assign(C3, { apagado: true, t0: 0, apT: 1 }); Object.assign(INV, { linterna: true, pistola: true, mochila: false }); P.gun = true; P.ammo = 15; });
    const saca = async (n, f) => { await p.evaluate(f); await p.evaluate(() => { for (let i = 0; i < 90; i++) { UI.mode = null; UI.dlg = null; msg = null; const x = P.x; step(1 / 30); P.x = x; } frame(); }); await p.screenshot({ path: `${fotos}/js-${n}.png` }); };
    await saca('7b', () => { P.x = C3X() + 120; P.face = 1; });
    await saca('pasillo', () => { C3.door7B = true; C3.hecho.llaves = true; P.x = C3X() + 690; P.face = 1; });
    await saca('7a', () => { C3.door7A = true; C3.zona = '7A'; C3.guard = 'x'; P.x = C3X() + 1180; P.face = 1; });
  }
  await b.close();
})();
