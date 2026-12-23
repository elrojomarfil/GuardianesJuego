// Saca del juego en JavaScript el valle de los Caps. 1 y 2: la malla de dos5d/valle.js sin lo que ahora se modela en Blender (la acequia,
// que pasa a ser de tierra, y la arena del Ente), y el cielo por capas (cordillera, precordillera, cortinas y nubes).
// Uso, desde la raíz del repo:  python3 -m http.server 8123 &  y  node src/godot-piso7/herramientas/exportar_valle.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const D = path.join(__dirname, '..'), LADO = 2560;
const cambia = (s, de, a) => { if (!s.includes(de)) throw Error('valle.js cambió, no encuentro: ' + de.slice(0, 60)); return s.replace(de, a); };
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1152, height: 648 } }); p.on('pageerror', e => console.log('error', e.message));
  await p.route('**/dos5d/valle.js*', async r => { let s = fs.readFileSync(path.join(D, '../../dos5d/valle.js'), 'utf8');
    // la tierra de la acequia: barro oscuro en el fondo, terrones, piedritas y raíces en los bordes
    s = cambia(s, s.match(/ {4}T\.canto = .*\n/)[0], '');
    s = cambia(s, s.match(/ {4}T\.lecho = .*\n/)[0], `    T.tierra = M.tex(512, 88, r => { for (let y = 0; y < 88; y++) { const h = Math.abs(y - 44) / 44, k = [70 + 46 * h, 56 + 38 * h, 44 + 28 * h]; r(0, y, 512, 1, k); }
      for (let i = 0; i < 2600; i++) { const y = R() * 88, h = Math.abs(y - 44) / 44, k = [70 + 46 * h, 56 + 38 * h, 44 + 28 * h]; r(R() * 512, y, 2 + R() * 6, 1 + (R() < .2), O(k, .74 + R() * .46)); }
      for (let i = 0; i < 260; i++) { const x = R() * 512, y = R() < .5 ? R() * 26 : 62 + R() * 26; r(x, y, 2, 2, [92, 74, 56]); r(x, y, 2, 1, [140, 116, 88]); r(x, y + 2, 2, 1, [52, 42, 34]); }
      for (let i = 0; i < 90; i++) { let x = R() * 512, y = R() < .5 ? 6 + R() * 14 : 68 + R() * 14; for (let j = 0; j < 9; j++) { r(x, y, 2, 1, [58, 42, 30]); x += 1 + R() * 2; y += R() * 2 - .6; } }
      for (let i = 0; i < 180; i++) r(R() * 512, R() < .5 ? R() * 9 : 79 + R() * 9, 1 + R() * 3, 1, [[78, 90, 50], [62, 74, 42], [110, 104, 62]][R() * 3 | 0]); });
    T.barro = M.tex(256, 120, r => { const K = [84, 72, 58]; r(0, 0, 256, 120, K); for (let i = 0; i < 1500; i++) r(R() * 256, R() * 120, 2 + R() * 7, 1 + (R() < .3), O(K, .66 + R() * .6)); for (let i = 0; i < 60; i++) { let x = R() * 256, y = R() * 120; for (let j = 0; j < 14; j++) { r(x, y, 2, 1, [38, 32, 28]); x += R() * 4 - 1; y += R() * 3 - 1; } } for (let i = 0; i < 120; i++) r(R() * 256, R() * 120, 3, 2, [66, 98, 66]); });
    T.raiz = M.tex(128, 64, r => { const K = [70, 92, 66]; r(0, 0, 128, 64, K); for (let i = 0; i < 900; i++) r(R() * 128, R() * 64, 3 + R() * 9, 1, O(K, .6 + R() * .7)); for (let i = 0; i < 60; i++) { const x = R() * 128, y = R() * 64; r(x, y, 3, 2, [108, 132, 92]); r(x, y + 2, 3, 1, [40, 54, 42]); } });
    T.corteza = M.tex(64, 64, r => { const K = [92, 70, 50]; r(0, 0, 64, 64, K); for (let i = 0; i < 420; i++) r(R() * 64, R() * 64, 1, 3 + R() * 8, O(K, .6 + R() * .8)); });\n`);
    s = cambia(s, "suelo(M, X0, X1, AG1, AG0, T.lecho, null, F + HONDO); tira(M, X0, X1, T.canto, null, (x, w, s) => M.panel([x, F, AG0], [w, 0, 0], [0, HONDO, 0], [0, 0, -1], T.canto, null, s)); suelo(M, X0, X1, -200, AG1, T.pasto, null, F + 7);",
      "suelo(M, X0, X1, -200, -110, T.pasto, null, F + 7); ['tierra', 'barro', 'raiz', 'corteza', 'yuyo'].forEach((n, i) => { const t = [].concat(T[n])[0]; M.panel([-9000, i * 200, 0], [t.w, 0, 0], [0, t.h, 0], [0, 0, -1], t); }); window.K25T = T;");
    s = cambia(s, s.match(/ {4}for \(const \[z, s\] of \[\[AG0, 1\], \[AG1, -1\]\]\).*\n/)[0], '\n');
    s = cambia(s, 'suelo(M, X0, X1, -54, 24, T.camino, { relieve: 1 })', 'suelo(M, X0, X1, -46, 24, T.camino, { relieve: 1 })');
    s = cambia(s, 'arena(M, 2004, 2170);', '');
    // la pista llega hasta el fondo: la avioneta espera en z = 110, con las huellas de sus ruedas en 88 y 132
    s = cambia(s, s.match(/\{ const t = M\.tex\(256, 70,.*\n/)[0], `{ const K = [158, 128, 92], t = M.tex(512, 214, r => { r(0, 0, 512, 214, K); for (let i = 0; i < 5200; i++) r(R() * 512, R() * 214, 3 + R() * 14, 1, O(K, .86 + R() * .22)); for (const y of [32, 76]) { r(0, y, 512, 8, [128, 102, 74]); for (let i = 0; i < 160; i++) r(R() * 512, y + R() * 8, 4 + R() * 12, 1, O([120, 94, 68], .8 + R() * .3)); r(0, y, 512, 1, [100, 78, 54]); } r(0, 57, 512, 2, [138, 110, 80]); for (let i = 0; i < 260; i++) r(R() * 512, R() < .6 ? R() * 7 : R() * 214, 2 + R() * 5, 1, [[96, 104, 58], [118, 116, 70]][i & 1]); });
      tira(M, PISTA[0] - 20, PISTA[1], t, null, (x, w, s) => M.panel([x, F - .35, 168], [w, 0, 0], [0, 0, -214], [0, -1, 0], t, null, s));\n`);
    s = cambia(s, 'M.prisma(x, 30, F - 5, F, 3, 3.6', 'M.prisma(x, 174, F - 5, F, 3, 3.6'); s = cambia(s, 'M.prisma(x, 30, F - 8, F - 5, 2, 3', 'M.prisma(x, 174, F - 8, F - 5, 2, 3'); s = cambia(s, '[2990, 230]', '[3030, 262]'); await r.fulfill({ body: s, contentType: 'text/javascript' }); });
  await p.goto('http://localhost:8123/index.html'); await p.waitForFunction(() => typeof D25 !== 'undefined' && Object.keys(FR).length > 0 && LAYERS.length > 2, null, { timeout: 60000 });
  const r = await p.evaluate(LADO => { window.requestAnimationFrame = () => 0;
    const texto = V => { let s = ''; for (let i = 0; i < V.length; i += 32768) s += String.fromCharCode(...V.subarray(i, i + 32768)); return btoa(s); }, png = c => c.toDataURL().split(',')[1];
    const M = d25Modelador(LADO); D25M = M; D25.mundos.valle.modela(M); M.cierra(); nubesNocheInit();
    return { alto: M.alto(), ancho: M.ANCHO, malla: texto(new Uint8Array(new Float32Array(M.V).buffer)), atlas: png(M.atC), grupos: M.grupos.map(g => ({ i: g.i, n: g.n, hx: g.hx, hz: g.hz, hy: g.hy, f: (g.az || g.dy || '').toString() })),
      capas: LAYERS.slice(0, 3).map(L => ({ f: L.f, c: png(L.cc), e: png(L.ec), w: L.cc.width })), hojas: ['hilera', 'copa', 'mata', 'alamo', 'cortina', 'yuyo', 'paja'].flatMap(n => [].concat(K25T[n])).map(t => [t.x, t.y, t.w, t.h]), nubes: NUBES.map(N => ({ f: N.f, vel: N.vel, w: N.w, c: png(N.cv) })), gates, lanterns: lanterns.map(l => l.x ?? l), fires: fires.map(f => f.x), houses,
      luces: LIGHTS.map(l => ({ x: l.x, r: l.r, tipo: l.fire ? 'fuego' : l.lantern ? 'farol' : 'ventana' })) }; }, LADO);
  // la malla, por cuadriláteros (los triángulos sueltos se completan con uno sin superficie)
  const v = Buffer.from(r.malla, 'base64'), A = r.ancho, f = new Float32Array(v.buffer, v.byteOffset, v.length / 4), sale = [], ig = (a, b) => [0, 1, 2].every(k => f[a * A + k] === f[b * A + k]); let total = 0, comp = 0, colg = 0, mol = 0;
  const grupos = r.grupos.map(g => { let i = g.i; const fin = g.i + g.n, i0 = total; while (i < fin) { const c = i + 6 <= fin && ig(i + 1, i + 3) && ig(i + 2, i + 5); for (const k of c ? [0, 1, 2, 3, 4, 5] : [0, 1, 2, 1, 2, 2]) sale.push(...f.subarray((i + k) * A, (i + k + 1) * A)); i += c ? 6 : 3; total += 6; }
    const tipo = !g.f ? 'fijo' : g.f.includes('sube') || g.f.includes('WATER') ? 'compuerta' + comp++ : /time \* \.7/.test(g.f) ? 'molino' + mol++ : 'colgante' + colg++; return { i: i0, n: total - i0, hx: g.hx, hz: g.hz, hy: g.hy || 0, vel: 5, tipo }; });
  fs.writeFileSync(D + '/modelos/basevalle.malla.bin', Buffer.from(new Float32Array(sale).buffer)); fs.writeFileSync(D + '/modelos/basevalle.atlas.png', Buffer.from(r.atlas, 'base64'));
  fs.writeFileSync(D + '/modelos/basevalle.grupos.json', JSON.stringify({ ancho: A, hojas: r.hojas, grupos })); fs.writeFileSync(D + '/datos/valle.json', JSON.stringify({ gates: r.gates, lanterns: r.lanterns, fires: r.fires, houses: r.houses, luces: r.luces, capas: r.capas.map(q => ({ f: q.f, w: q.w })), nubes: r.nubes.map(q => ({ f: q.f, vel: q.vel, w: q.w })) }));
  r.capas.forEach((q, i) => { fs.writeFileSync(`${D}/modelos/cielo/capa${i}.png`, Buffer.from(q.c, 'base64')); fs.writeFileSync(`${D}/modelos/cielo/capa${i}-e.png`, Buffer.from(q.e, 'base64')); }); r.nubes.forEach((q, i) => fs.writeFileSync(`${D}/modelos/cielo/nubes${i}.png`, Buffer.from(q.c, 'base64')));
  console.log('atlas', r.alto, 'triángulos', total / 3, grupos.map(g => g.tipo).join(' '), r.luces.length); await b.close();
})();
