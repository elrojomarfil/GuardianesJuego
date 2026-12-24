// Saca del juego en JavaScript el paisaje de los dos vuelos del Cap. 2 (dos5d/vuelo.js): el pedazo de valle de 1800 px que se repite, la
// huella del sur y Tunuyán (el estadio y la Ciudad, no: los hace modelar_estadio.py). Lo escribe en el formato de los pisos, con los rincones oscuros ya puestos en cada vértice.
// Uso, desde la raíz del repo:  python3 -m http.server 8123 &  y  node src/godot-piso7/herramientas/exportar_vuelo.js ; después, armar_malla.gd -- vuelo
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const D = path.join(__dirname, '..'), LADO = 2048, SUELO = 200;
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1152, height: 648 } }); p.on('pageerror', e => console.log('error', e.message));
  await p.goto('http://localhost:8123/js.html'); await p.waitForFunction(() => typeof D25 !== 'undefined' && Object.keys(FR).length > 0 && LAYERS.length > 2, null, { timeout: 60000 });
  const r = await p.evaluate(LADO => { window.requestAnimationFrame = () => 0; const texto = V => { let s = ''; for (let i = 0; i < V.length; i += 32768) s += String.fromCharCode(...V.subarray(i, i + 32768)); return btoa(s); };
    FL.dest = 'N'; FL.cam0 = 0; FL.L = CFG.cap2.vuelo.largoN; stadInit(); const M = d25Modelador(LADO); D25.mundos.vuelo.modela(M); M.cierra();
    return { alto: M.alto(), ancho: M.ANCHO, lineas: Object.fromEntries(Object.entries(LINES).filter(([k]) => k.startsWith('vuelo_'))), malla: texto(new Uint8Array(new Float32Array(M.V).buffer)), atlas: M.atC.toDataURL().split(',')[1], w: STAD.w, grupos: M.grupos.map(g => ({ i: g.i, n: g.n, rep: g.rep || 0, x0: g.x0, x1: g.x1, dx: (g.dx || '').toString() })) }; }, LADO);
  const v = Buffer.from(r.malla, 'base64'), A = r.ancho, f = new Float32Array(v.buffer, v.byteOffset, v.length / 4), sale = []; let total = 0, k = 0; const grupos = [], sueltos = ['estadio', 'huella', 'pueblo']; // en el orden de vuelo.js
  const pone = q => { const h = SUELO - q[1], pared = Math.abs(q[6]) < .7, ao = pared ? Math.min(1, .42 + h * .085) : h > 1 ? 1 : .9; sale.push(...q.slice(0, 12), 0, 0, 1, 0, .5, ao * .995); total++; };
  for (const g of r.grupos) { const i0 = total; if (!g.n) continue;
    const tipo = g.rep ? (g.x1 - g.x0 > 1000 ? 'suelo' : 'tramo') : sueltos.shift(); if (tipo === 'estadio') continue;
    if (tipo === 'suelo') { // en pedazos de 300, como los tramos: se corta donde empieza la Ciudad, que tiene su propio suelo y un canal hondo
      for (let x0 = 0; x0 < 1800; x0 += 300) { const j0 = total; for (let i = g.i; i < g.i + g.n; i += 6) { const v = k => Array.from(f.subarray((i + k) * A, (i + k + 1) * A)), a = v(0), b = v(1), c = v(2), d = v(4), en = x => Math.max(0, Math.min(1, (x - a[0]) / (b[0] - a[0]))), t0 = en(x0), t1 = en(x0 + 300), mez = (p, q, t) => p.map((n, k) => n + (q[k] - n) * t); if (t1 - t0 < 1e-5) continue;
          const A2 = mez(a, b, t0), B2 = mez(a, b, t1), C2 = mez(c, d, t0), D2 = mez(c, d, t1); [A2, B2, C2, B2, D2, C2].forEach(pone); }
        grupos.push({ i: j0, n: total - j0, hx: 0, hz: 0, hy: 0, vel: 5, tipo, pieza: String(x0) }); } continue; }
    for (let i = g.i; i < g.i + g.n; i++) pone(f.subarray(i * A, (i + 1) * A));
    grupos.push({ i: i0, n: total - i0, hx: 0, hz: 0, hy: 0, vel: 5, tipo, pieza: g.rep ? String(g.x0) : '' }); k++; }
  fs.writeFileSync(D + '/datos/vuelo.malla.bin', Buffer.from(new Float32Array(sale).buffer)); fs.writeFileSync(D + '/datos/vuelo.grupos.json', JSON.stringify({ ancho: 18, luz: [1, 1], grupos })); fs.writeFileSync('/tmp/atlas-vuelo.png', Buffer.from(r.atlas, 'base64'));
  const recorta = `from PIL import Image; import sys; i = Image.open('/tmp/atlas-vuelo.png').convert('RGBA'); i.crop((0, 0, i.width, min(i.height, ${Math.ceil((r.alto + 4) / 4) * 4}))).save(sys.argv[1])`; require('child_process').execFileSync('python3', ['-c', recorta, D + '/arte/atlas-vuelo.png']);
  console.log('atlas', r.alto, 'triángulos', total / 3, 'estadio', r.w, grupos.map(g => g.tipo + g.pieza).join(' '), Object.keys(r.lineas).join(' ')); await b.close();
})();
