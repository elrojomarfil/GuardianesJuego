// Saca del juego en JavaScript todo lo que usa la prueba en Godot: la malla y el atlas de cada piso (7, 6, 5, 1 y la planta baja) y de la escalera, los datos de los
// sprites (linterna y boca del caño por cuadro), la letra de píxeles y, con --fotos, capturas para comparar.
// Uso, desde la raíz del repo:  python3 -m http.server 8123 &  y  node src/godot-piso7/herramientas/exportar_desde_js.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const D = path.join(__dirname, '..'), fotos = process.argv.includes('--fotos') ? process.argv[process.argv.indexOf('--fotos') + 1] : null;
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1152, height: 648 } });
  p.on('pageerror', e => console.log('error', e.message));
  await p.goto('http://localhost:8123/index.html'); await p.waitForFunction(() => typeof D25 !== 'undefined' && Object.keys(FR).length > 0 && Object.keys(FRM).length > 0 && Object.keys(FRV).length > 0 && Object.keys(FRA).length > 0, null, { timeout: 60000 });
  await p.evaluate(() => { window.requestAnimationFrame = () => 0; });
  const r = await p.evaluate(() => {
    const pisos = {}, texto = V => { let s = ''; for (let i = 0; i < V.length; i += 32768) s += String.fromCharCode(...V.subarray(i, i + 32768)); return btoa(s); };
    for (const [n, mundo] of [[7, 'p7'], [6, 'p6'], [5, 'p5'], [1, 'p1'], [0, 'pb'], ['esc1', 'esc1'], ['esc5', 'esc5']]) { const M = d25Modelador(2048); D25M = M; M.cuarto({}); D25.mundos[mundo].modela(M); M.cuarto(null); M.cierra();
      pisos[n] = { malla: texto(new Uint8Array(new Float32Array(M.V).buffer)), atlas: M.atC.toDataURL(), alto: M.alto(), ancho: M.ANCHO, grupos: M.grupos.map(g => ({ i: g.i, n: g.n, hx: g.hx, hz: g.hz, vel: g.vel || 5, ang: g.ang ? g.ang.toString() : null, ver: g.ver ? g.ver.toString() : null, az: g.az ? g.az.toString() : null })) }; }
    const fr = {}, mu = {}, lamp = {}, muz = {};
    for (const k in FR) if (/^josefa[lbr]?_/.test(k) && !FR[k].hoja) { fr[k] = [FR[k].x, FR[k].y, FR[k].w, FR[k].h]; if (LAMP[k]) lamp[k] = LAMP[k]; }
    const zo = {}, zd = {}, zt = {}, zto = {}, zta = {}, anims = {}; // los poseídos, y sus dibujos y los de ella cuando la agarran: esos están en otra hoja (arte/agarres)
    for (const k in FR) if (/^(poseido|mujer|viejita|gordo|esposa|marido|encargado)_/.test(k)) (FR[k].hoja ? zd : zo)[k] = [FR[k].x, FR[k].y, FR[k].w, FR[k].h]; else if (/^tomero(sin)?(cuero)?(sin)?_/.test(k)) (FR[k].hoja ? zta : zto)[k] = [FR[k].x, FR[k].y, FR[k].w, FR[k].h]; else if (/^josefal_(colgado|muneca|abrazado|sacude|zafa)_/.test(k)) { zt[k] = [FR[k].x, FR[k].y, FR[k].w, FR[k].h]; if (LAMP[k]) lamp[k] = LAMP[k]; }
    for (const k in ANIM) if (/^(poseido|mujer|viejita|gordo|esposa|marido|encargado|espe)_/.test(k)) anims[k] = [ANIM[k].n, ANIM[k].fps];
    const ze = {}, zv = {}, za = {}, caja = f => [f.x, f.y, f.w, f.h]; // Espe, los vecinos de la bajada y lo que vive en el ascensor
    for (const k in FR) if (/^espe_/.test(k)) ze[k] = caja(FR[k]);
    for (const k in FRV) zv[k] = caja(FRV[k]); for (const k in FRA) za[k] = caja(FRA[k]);
    for (const k in FRM) mu[k] = [FRM[k].x, FRM[k].y, FRM[k].w, FRM[k].h];
    for (const k in MUZZLE) if (/^(josefar?|tomero)_/.test(k)) muz[k] = MUZZLE[k];
    return { pisos, zo, zd, zt, zto, zta, ze, zv, za, vecinos: typeof VECINOS_CEL !== 'undefined' ? VECINOS_CEL : null, anims, fr, mu, lamp, muz, font: FONT, lines: Object.fromEntries(Object.entries(LINES).filter(([k]) => k !== 'vuelo_salida')) }; });
  fs.writeFileSync(D + '/datos/crudo.json', JSON.stringify(r)); console.log(Object.entries(r.pisos).map(([n, q]) => [n, q.alto, q.grupos.length]), Object.keys(r.zo).length, Object.keys(r.zd).length, Object.keys(r.zt).length, Object.keys(r.fr).length, Object.keys(r.lamp).length);
  // los dibujos que se usan tal cual: la pizarra de Hernán (de lejos y de cerca) y la tapa de su carpeta
  const dib = await p.evaluate(() => { const L = {}, hace = (n, w, h, f) => { const c = document.createElement('canvas'); c.width = w; c.height = h; f(c.getContext('2d')); L[n] = c.toDataURL().split(',')[1]; };
    hace('pizarra-lejos', 134, 82, c => pizarraArte(c, 2, 2, 130, 78, false)); hace('pizarra', 368, 196, c => pizarraArte(c, 2, 2, 364, 192, true));
    hace('carpeta', 116, 30, c => { c.fillStyle = 'rgb(226,222,206)'; c.fillRect(0, 0, 116, 30); pt(c, 'Cálculos', 4, 4, 'rgb(40,50,110)'); pt(c, 'Conjetura de Maldacena', 4, 16, 'rgb(40,50,110)'); }); return L; });
  for (const n in dib) fs.writeFileSync(`${D}/${n === 'pizarra' ? 'arte' : 'modelos/dibujos'}/${n}.png`, Buffer.from(dib[n], 'base64'));
  if (fotos) {
    await p.evaluate(() => { document.querySelectorAll('body *:not(#gl):not(script):not(style)').forEach(e => { if (!e.contains(document.getElementById('gl'))) e.style.display = 'none'; }); begin(3); UI.mode = null; UI.room = null; UI.fade = 0; Object.assign(C3, { apagado: true, t0: 0, apT: 1 }); Object.assign(INV, { linterna: true, pistola: true, mochila: false }); P.gun = true; P.ammo = 15; });
    const saca = async (n, f) => { await p.evaluate(f); await p.evaluate(() => { for (let i = 0; i < 90; i++) { UI.mode = null; UI.dlg = null; msg = null; const x = P.x; step(1 / 30); P.x = x; } frame(); }); await p.screenshot({ path: `${fotos}/js-${n}.png` }); };
    await saca('7b', () => { P.x = C3X() + 120; P.face = 1; });
    await saca('pasillo', () => { C3.door7B = true; C3.hecho.llaves = true; P.x = C3X() + 690; P.face = 1; });
    await saca('7a', () => { C3.door7A = true; C3.zona = '7A'; C3.guard = 'x'; P.x = C3X() + 1180; P.face = 1; });
  }
  await b.close();
})();
