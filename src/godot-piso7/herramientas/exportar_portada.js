// Saca del juego en JavaScript lo que se ve en la portada (dos5d/portada.js): la torre del edificio Gómez, la Ciudad y la ventana de Josefa.
// El cielo, las nubes, la cordillera y la lluvia los dibuja Godot. Después va herramientas/modelar_portada.py, que suma piezas y hornea la luz.
// Uso, desde la raíz del repo:  python3 -m http.server 8123 &  y  node src/godot-piso7/herramientas/exportar_portada.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const D = path.join(__dirname, '..'), LADO = 2560;
const cambia = (s, de, a) => { if (!s.includes(de)) throw Error('portada.js cambió, no encuentro: ' + de.slice(0, 60)); return s.replace(de, a); };
(async () => {
  const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1152, height: 648 } }); p.on('pageerror', e => console.log('error', e.message));
  await p.route('**/dos5d/portada.js*', async r => { let s = fs.readFileSync(path.join(D, '../../dos5d/portada.js'), 'utf8');
    s = cambia(s, s.match(/ {4}const TI = SIERRAS\.map.*\n/)[0], '\n'); s = cambia(s, s.match(/ {4}\{ const R = srnd\(1 \+ \(Math\.random.*\n.*\n/)[0], '\n');
    await r.fulfill({ body: s, contentType: 'text/javascript' }); });
  await p.goto('http://localhost:8123/index.html'); await p.waitForFunction(() => typeof D25 !== 'undefined' && D25.mundos.portada && Object.keys(FR).length > 0 && LAYERS.length > 2, null, { timeout: 60000 });
  const r = await p.evaluate(LADO => { window.requestAnimationFrame = () => 0; const texto = V => { let s = ''; for (let i = 0; i < V.length; i += 32768) s += String.fromCharCode(...V.subarray(i, i + 32768)); return btoa(s); };
    const M = d25Modelador(LADO); D25.mundos.portada.modela(M); M.cierra();
    return { alto: M.alto(), ancho: M.ANCHO, malla: texto(new Uint8Array(new Float32Array(M.V).buffer)), atlas: M.atC.toDataURL().split(',')[1], grupos: M.grupos.map(g => ({ i: g.i, n: g.n, hx: g.hx, hz: g.hz, f: (g.ver || '').toString() })) }; }, LADO);
  const v = Buffer.from(r.malla, 'base64'), A = r.ancho, f = new Float32Array(v.buffer, v.byteOffset, v.length / 4), sale = [], ig = (a, b) => [0, 1, 2].every(k => f[a * A + k] === f[b * A + k]); let total = 0; const cu = {};
  const grupos = r.grupos.filter(g => g.n).map(g => { let i = g.i; const fin = g.i + g.n, i0 = total; while (i < fin) { const c = i + 6 <= fin && ig(i + 1, i + 3) && ig(i + 2, i + 5); for (const k of c ? [0, 1, 2, 3, 4, 5] : [0, 1, 2, 1, 2, 2]) sale.push(...f.subarray((i + k) * A, (i + k + 1) * A)); i += c ? 6 : 3; total += 6; }
    const t = !g.f ? 'ciudad' : g.f.includes('!enTorre') ? 'ventana' : g.f.includes('2.4 - f') ? 'baliza' : g.f.includes('parpadeo') ? 'luces' : g.f.includes('1.9') ? 'radio' : 'torre'; cu[t] = (cu[t] || 0) + 1; return { i: i0, n: total - i0, hx: 0, hz: 0, hy: 0, vel: 5, tipo: t + (['baliza', 'luces', 'radio'].includes(t) ? cu[t] - 1 : '') }; });
  fs.writeFileSync(D + '/modelos/baseportada.malla.bin', Buffer.from(new Float32Array(sale).buffer)); fs.writeFileSync(D + '/modelos/baseportada.atlas.png', Buffer.from(r.atlas, 'base64')); fs.writeFileSync(D + '/modelos/baseportada.grupos.json', JSON.stringify({ ancho: A, grupos }));
  console.log('atlas', r.alto, 'triángulos', total / 3, grupos.map(g => g.tipo + ':' + g.n / 3).join(' ')); await b.close();
})();
