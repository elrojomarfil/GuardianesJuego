// La portada y el menú en 2.5D (pedido de Cris, 2026-12-23): el edificio Gómez de sus fotos, modelado, sobre la Ciudad nevada
// de noche y la cordillera. Al elegir un capítulo la cámara viaja a su lugar: la finca de Tomero y la pista (el mundo del
// valle), la ventana de Josefa en el 7 (modelada acá) y el hall con el ascensor (la planta baja del edificio).
// Medidas: la torre está en x = 0, z = 0 y ahí un píxel del arte es un píxel de la pantalla (4,7 px por metro).
// El menú (las letras) sigue siendo el HTML de siempre: ver portAct() en index.html.
'use strict';

/** Lo que se ajusta de la portada. */
CFG.d25.portada = {
  torre: 88,                       // a cuántos px del borde derecho queda la torre
  vaiven: 62, puntero: 46,         // cuánto se mueve sola la cámara y cuánto sigue al mouse (corre el punto de fuga)
  viaje: 1.7, entrada: 2.9,        // segundos que dura un viaje entre escenas y el de NUEVA PARTIDA al valle
  nieve: 1400, viento: 16,         // copos y velocidad del viento (px por segundo)
  parpadeo: 26,                    // cada cuántos segundos cambia una tanda de ventanas de la Ciudad
};

{
  const { O } = K25, C = CFG.d25.portada, OJO = 128, SUELO = OJO + 235, SX = 0; // SUELO: la calle, 50 m más abajo
  const CON = [186, 178, 168], VID = [44, 54, 70];
  const mez = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
  const balizas = []; let enTorre = true, fC = null, fX = null, cums = null;

  // ---------- geometría suelta: triángulos y cuadriláteros en cualquier dirección ----------
  /** Un triángulo con textura T; uv en píxeles de T. La normal sale del orden de los puntos salvo que se pase. */
  function tri(M, P, uv, n, T, m) { const q = [(m && m.emi) || 0, (m && m.brillo) || 0, m && m.liso ? 0 : 1, (m && m.relieve) ?? 1]; P.forEach((p, i) => M.V.push(p[0], p[1], p[2], T.x + uv[i][0], T.y + uv[i][1], ...n, ...q)); }
  const quad = (M, a, b, c, d, n, T, m, uv = [[0, 0], [T.w, 0], [0, T.h], [T.w, T.h]]) => { tri(M, [a, b, c], [uv[0], uv[1], uv[2]], n, T, m); tri(M, [b, d, c], [uv[1], uv[3], uv[2]], n, T, m); }; // a b arriba, c d abajo
  const norm = (a, b, c) => { const u = b.map((v, i) => v - a[i]), w = c.map((v, i) => v - a[i]), n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]], l = Math.hypot(...n) || 1; return n.map(v => v / l); };
  /** Un cable de a a b. */
  const cable = (M, a, b, k = [44, 42, 50], g = .8) => { const dx = b[0] - a[0], dy = b[1] - a[1], v = Math.abs(dy) > Math.abs(dx) ? [g, 0, 0] : [0, g, 0]; M.plano(a, [dx, dy, b[2] - a[2]], v, [0, 0, -1], k, { relieve: 0 }); };

  // ---------- la cordillera: cerros con aristas y quebradas que bajan de cada cumbre, con su color y sus normales ----------
  /** o.picos: [x, alto (0 a 1), pendiente] de atrás para adelante. De cada cumbre bajan espolones en abanico; la luna da del lado derecho. */
  function sierra(M, w, h, o) {
    const F = FastNoiseLite, N = new F(o.s); N.SetNoiseType(F.NoiseType.OpenSimplex2); N.SetFractalType(F.FractalType.FBm); N.SetFractalOctaves(3); const n = (a, b) => N.GetNoise(a, b), im = new ImageData(w, h), nm = new ImageData(w, h);
    const tr = v => Math.abs(((v % 2) + 2) % 2 - 1) * 2 - 1; // onda triangular, -1 a 1
    o.picos.forEach(([px, alt, pen], q) => { const top = h - alt * h;
      for (let x = 0; x < w; x++) { const dx = Math.abs(x - px), y0 = Math.round(top + dx * pen * (1 + n(x * .7, q * 90) * .7) + (n(x * 3.4, q * 50 + 9) * 7 + n(x * 11, q * 20) * 2.4) * Math.min(1, dx / 9)); if (y0 >= h) continue;
        for (let y = Math.max(0, y0); y < h; y++) { const dy = y - top + 5, xr = px + n(q * 77, y * 3.5) * dy * .45, u = (x - xr) / (dy * .75 + 7), wob = n(x * 1.9 + q * 300, y * 1.4), a = u * 2.6 + wob * .8 + q, b = u * 6.5 + n(x * 4, y * 3 + q * 80) * 1.1;
          const da = tr(a + .12) - tr(a - .12), db = tr(b + .16) - tr(b - .16), baja = Math.min(1, dy / (h * .5)); let nx = (u > 0 ? .34 : -.38) + Math.sign(da) * -.42 * (.45 + baja * .55) + Math.sign(db) * -.2 * baja; nx = Math.max(-.85, Math.min(.85, nx));
          const g = n(x * 9, y * 11), cota = (h - y) / h, l = nx * .5 + .5 + g * .16, roca = cota < o.nieve + g * .16 + (nx < 0 ? .16 : 0) && g > -.12; // abajo y a la sombra asoma la piedra
          const k = roca ? (l > .5 ? [122, 116, 126] : l > .3 ? [88, 84, 98] : [64, 62, 78]) : l > .74 ? [240, 242, 250] : l > .52 ? [206, 212, 230] : l > .32 ? [142, 150, 180] : [104, 112, 146], i = (y * w + x) * 4;
          im.data.set([...k, 255], i); nm.data.set([(nx * .5 + .5) * 255 | 0, 60, 0, 255], i); } } });
    const a = mk(w, h), T = M.tex(w, h, (r, c) => { a[1].putImageData(im, 0, 0); c.drawImage(a[0], 0, 0); }); M.nmX.putImageData(nm, T.x, T.y); return T; }
  /** Pone un panel lejano del ancho entero, con su base en baseY de pantalla, a distancia z. */
  const lejano = (M, T, cx, z, baseY, m) => { const s = 400 / (400 + z), w = T.w / s, h = T.h / s; M.panel([cx - w / 2, OJO + (baseY - OJO) / s - h, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, m); };

  // ---------- la torre del edificio Gómez ----------
  function torre(M) {
    const a = 35 * Math.PI / 180, s = Math.sin(a), c = Math.cos(a), nR = [s, -c], nL = [-c, -s], v45 = (p, q) => [(p[0] + q[0]) / Math.SQRT2, (p[1] + q[1]) / Math.SQRT2], neg = v => [-v[0], -v[1]], cen = [2, 6];
    /** Un plano parado de normal n a distancia ap del eje: punto(u, y, d) con u a lo largo y d hacia afuera. */
    const cara = (n, ap) => { const t = [-n[1], n[0]]; const f = (u, y, d = 0) => [cen[0] + n[0] * (ap + d) + t[0] * u, y, cen[1] + n[1] * (ap + d) + t[1] * u]; f.n = n; f.t = t; return f; };
    const horm = (w, h, k, n) => M.tex(w, h, r => { const R = srnd(n); r(0, 0, w, h, k); for (let i = 0; i < w * h / 16; i++) r(R() * w, R() * h, 1, 1 + R() * 3, O(k, .88 + R() * .2)); for (let i = 0; i < w / 5; i++) r(R() * w, 0, 1, h * (.2 + R() * .6), O(k, .84)); }); // hormigón con chorreaduras
    const T1 = horm(16, 128, CON, 3), T2 = horm(64, 64, CON, 8), T3 = horm(64, 64, O(CON, .72), 5), n3 = (n, y = 0) => [n[0], y, n[1]];
    const pan = (f, u0, u1, y0, y1, d, T, m, uv) => quad(M, f(u0, y0, d), f(u1, y0, d), f(u0, y1, d), f(u1, y1, d), n3(f.n), T, m, uv);
    const nieve = M.liso([226, 232, 244]);
    /** Una costilla: sale p de la pared y arriba se achaflana, como en la foto. */
    const costilla = (f, u, g, p, y0, y1, ch) => { const T = T1, h = Math.min(128, y1 - y0), A = f(u - g / 2, 0), B = f(u + g / 2, 0), nl = [-f.t[0], 0, -f.t[1]], nr = [f.t[0], 0, f.t[1]], q = .7071;
      pan(f, u - g / 2, u + g / 2, y0 + ch, y1, p, T, null, [[2, 0], [2 + g, 0], [2, h], [2 + g, h]]);
      quad(M, f(u - g / 2, y0, 0), f(u + g / 2, y0, 0), f(u - g / 2, y0 + ch, p), f(u + g / 2, y0 + ch, p), [f.n[0] * q, -q, f.n[1] * q], nieve, { relieve: 0 }, [[0, 0], [g, 0], [0, ch], [g, ch]]);
      for (const [e, n] of [[-g / 2, nl], [g / 2, nr]]) { const u2 = u + e; quad(M, f(u2, y0 + ch, 0), f(u2, y0 + ch, p), f(u2, y1, 0), f(u2, y1, p), n, T, null, [[0, 0], [p, 0], [0, h], [p, h]]); tri(M, [f(u2, y0, 0), f(u2, y0 + ch, p), f(u2, y0 + ch, 0)], [[0, 0], [p, ch], [0, ch]], n, T); } };
    /** Ventanal en arco: marco con el hueco recortado, vidrio hundido y el canto del arco. */
    const arco = (f, w, y0, y1, a2, top, m, prendidos, n) => { const h = y1 - y0, hw = a2 / 2, cx = w / 2; const dentro = (x, y) => Math.abs(x + .5 - cx) < hw && y >= top && (y >= top + hw * 1.25 || Math.hypot((x + .5 - cx) / hw, (y - top - hw * 1.25) / (hw * 1.25)) < 1);
      pan(f, -w / 2, w / 2, y0, y1, 0, M.tex(w, h, (r, c2) => { const R = srnd(n); for (let x = 0; x < w; x++) for (let y = 0; y < h; y++) if (!dentro(x, y)) r(x, y, 1, 1, O(CON, (x % 7 === 0 && y > 20 ? .93 : 1) * (.94 + R() * .1))); }));
      pan(f, -hw - 1, hw + 1, y0 + top, y1, -3.4, M.tex(a2 + 2, h - top, r => { const R = srnd(n + 1); for (let y = 0; y < h - top; y += 11) for (let x = 0; x < a2 + 2; x += 6) { const luz = R() < prendidos; r(x, y, 6, 11, luz ? [250, 196, 116] : O([70, 86, 112], .7 + R() * .5)); if (!luz) r(x + 1, y + 2, 1, 4, [120, 138, 166]); } for (let x = 0; x < a2 + 2; x += 6) r(x, 0, 1, h, [26, 28, 36]); for (let y = 0; y < h; y += 11) r(0, y, a2 + 2, 1, [26, 28, 36]); r((a2 + 2) / 2 - 1, 0, 2, h, [22, 24, 32]); }), { emi: m, relieve: 0 });
      for (const e of [-1, 1]) { const ys = y0 + top + hw * 1.25; quad(M, f(e * hw, ys, 0), f(e * hw, ys, -3.4), f(e * hw, y1, 0), f(e * hw, y1, -3.4), [-e * f.t[0], 0, -e * f.t[1]], T3, null, [[0, 0], [4, 0], [0, 60], [4, 60]]); }
      for (let i = 0; i < 8; i++) { const g0 = Math.PI * i / 8, g1 = Math.PI * (i + 1) / 8, P = g => [Math.cos(g) * hw, y0 + top + hw * 1.25 - Math.sin(g) * hw * 1.25], [ua, ya] = P(g0), [ub, yb] = P(g1); quad(M, f(ua, ya, 0), f(ub, yb, 0), f(ua, ya, -3.4), f(ub, yb, -3.4), [-(f.t[0]) * Math.cos((g0 + g1) / 2), .7, -(f.t[1]) * Math.cos((g0 + g1) / 2)], T3, null, [[0, 0], [5, 0], [0, 4], [5, 4]]); } };

    // el cuerpo: cuadrado con las esquinas cortadas; en cada corte un ventanal en arco, en las caras las costillas
    const L = 18, ch = 25, k = ch / Math.SQRT2, A = L + k, Ac = (A + L) / Math.SQRT2, Y0 = 134, Y1 = 262, R = cara(nR, A), I = cara(nL, A), E = cara(v45(nR, nL), Ac), ED = cara(v45(nR, neg(nL)), Ac), EI = cara(v45(nL, neg(nR)), Ac);
    for (const f of [R, I]) { pan(f, -L, L, Y0 + 6, Y1, 0, T3);  for (const u of [-15.6, -7.8, 0, 7.8, 15.6]) { costilla(f, u, 3.6, 7, Y0 + 4, Y1, 9); } for (const u of [-11.7, -3.9, 3.9, 11.7]) pan(f, u - 2.1, u + 2.1, Y0 + 14, Y1, .3, M.tex(4, 122, r => { r(0, 0, 4, 122, [34, 40, 54]); for (let y = 0; y < 122; y += 9) { r(0, y, 4, 1, [92, 92, 96]); r(1, y + 2, 1, 4, [66, 78, 102]); } })); }
    arco(E, ch, Y0 + 2, Y1, 19, 8, .16, .1, 21); arco(ED, ch, Y0 + 2, Y1, 19, 8, .1, .06, 33); arco(EI, ch, Y0 + 2, Y1, 19, 8, .1, .06, 44);
    for (const f of [E, ED, EI]) for (const u of [-ch / 2 + .4, ch / 2 - .4]) costilla(f, u, 3.4, 4.5, Y0 + 2, Y1, 7);
    // la terraza del cuerpo, con nieve, y la baranda baja
    const P8 = [], oct = ap => [R(-L, 0, ap), R(L, 0, ap), ED(ch / 2, 0, ap), EI(-ch / 2, 0, ap), I(-L, 0, ap), I(L, 0, ap)]; { const q = [cen[0], Y0 + 4, cen[1]], p = oct(.5); for (let i = 0; i < p.length; i++) { const u = p[i], v = p[(i + 1) % p.length]; tri(M, [[u[0], Y0 + 4, u[2]], [v[0], Y0 + 4, v[2]], q], [[0, 0], [15, 0], [8, 15]], [0, -1, 0], nieve, { relieve: 0 }); } }
    for (const [f, l] of [[R, L], [I, L], [E, ch / 2], [ED, ch / 2], [EI, ch / 2]]) { pan(f, -l, l, Y0, Y0 + 5, .8, T2, null, [[0, 0], [l * 2, 0], [0, 5], [l * 2, 5]]); quad(M, f(-l, Y0, -1), f(l, Y0, -1), f(-l, Y0, .8), f(l, Y0, .8), [0, -1, 0], nieve); }
    // la planta alta: un cuerpo vidriado rodeado de pórticos achaflanados
    const S = 14.6, U0 = 92, FR2 = [cara(nR, S), cara(nL, S)], T4 = M.tex(30, 42, r => { const q = srnd(6); for (let y = 0; y < 42; y += 14) for (let x = 0; x < 30; x += 10) { r(x, y, 10, 14, q() < .3 ? [214, 164, 96] : O([84, 100, 124], .8 + q() * .4)); r(x + 2, y + 2, 1, 6, [140, 156, 180]); } for (let x = 0; x <= 30; x += 10) r(Math.min(29, x), 0, 1, 42, [30, 32, 40]); for (let y = 0; y < 42; y += 14) r(0, y, 30, 1, [30, 32, 40]); });
    for (const f of FR2) { pan(f, -S, S, U0 + 5, Y0 + 5, 0, T4, { emi: .34, relieve: 0 }); pan(f, -S - .5, S + .5, U0 - 1, U0 + 7, .6, T2, null, [[0, 0], [30, 0], [0, 8], [30, 8]]); for (const u of [-S + 1.6, S - 1.6]) costilla(f, u, 5, 8, U0 - 1, Y0 + 4, 8); }
    for (const [n, e] of [[neg(nL), 1], [neg(nR), -1]]) { const f = cara(n, S); for (const u of [-S + 1.6, S - 1.6]) costilla(f, u, 5, 8, U0 - 1, Y0 + 4, 8); pan(f, -S, S, U0 - 1, Y0 + 4, 0, T3); }
    // la linterna: el piso vidriado que se ve prendido desde toda la Ciudad
    const Q = 15.4, G0 = 79, TL = M.tex(32, 14, r => { r(0, 0, 32, 14, [255, 206, 124]); r(0, 0, 32, 4, [255, 226, 160]); for (let x = 0; x < 32; x += 8) { r(x, 0, 1, 14, [70, 48, 30]); for (let i = 0; i < 7; i++) { r(x + 1 + i, i * 2, 1, 1, [206, 146, 76]); r(x + 7 - i, i * 2, 1, 1, [206, 146, 76]); } } r(0, 0, 32, 1, [60, 42, 28]); r(0, 7, 32, 1, [90, 62, 36]); r(0, 13, 32, 1, [60, 42, 28]); r(31, 0, 1, 14, [60, 42, 28]); });
    for (const n of [nR, nL, neg(nR), neg(nL)]) { const f = cara(n, Q); pan(f, -Q, Q, G0, U0, 0, TL, { emi: 1.25, relieve: 0 }); pan(f, -Q - .6, Q + .6, U0 - 1.6, U0, .6, T2, null, [[0, 0], [30, 0], [0, 2], [30, 2]]); }
    // el techo de chapas escamadas, las aristas, la caja de persianas y la tapa de cobre
    const TT = M.tex(32, 34, r => { const q = srnd(12), K = [82, 92, 88]; for (let y = 0; y < 34; y += 3) for (let x = -(y / 3 % 2) * 2; x < 32; x += 4) { const g = O(K, .8 + q() * .4); r(x, y, 4, 3, g); r(x, y + 2, 4, 1, O(g, .66)); r(x + 3, y, 1, 3, O(g, .76)); } for (let i = 0; i < 26; i++) r(q() * 32, 14 + q() * 20, 1, 2 + q() * 5, [112, 146, 128]); for (let i = 0; i < 70; i++) r(q() * 32, 26 + q() * 8, 2, 1, [196, 206, 220]); }), TP = M.tex(18, 6, r => { for (let y = 0; y < 6; y++) r(0, y, 18, 1, y % 2 ? [54, 46, 44] : [96, 82, 74]); }), COB = M.tex(16, 8, r => { const q = srnd(4); r(0, 0, 16, 8, [178, 112, 62]); for (let i = 0; i < 40; i++) r(q() * 16, q() * 8, 2, 1, O([178, 112, 62], .8 + q() * .4)); });
    const tronco = (a0, y0, a1, y1, T) => { for (const n of [nR, nL, neg(nR), neg(nL)]) { const f = cara(n, 0), i = (y1 - y0), g = Math.hypot(i, a1 - a0), ny = -(a1 - a0) / g, nh = i / g, N8 = 6; for (let j = 0; j < N8; j++) { const t0 = j / N8, t1 = (j + 1) / N8, r0 = a0 + (a1 - a0) * t0, r1 = a0 + (a1 - a0) * t1, Y = t => y0 + i * t; quad(M, f(-r0, Y(t0), r0), f(r0, Y(t0), r0), f(-r1, Y(t1), r1), f(r1, Y(t1), r1), [n[0] * nh, ny, n[1] * nh], T, null, [[T.w / 2 * (1 - r0 / a1), T.h * t0], [T.w / 2 * (1 + r0 / a1), T.h * t0], [T.w / 2 * (1 - r1 / a1), T.h * t1], [T.w / 2 * (1 + r1 / a1), T.h * t1]]); } } };
    tronco(7.4, 48, 16.6, G0 + .5, TT); for (const n of [nR, nL]) pan(cara(n, 7.2), -7.2, 7.2, 43, 49, 0, TP); tronco(2.6, 37, 8.6, 43.5, COB);
    for (const n of [nR, nL]) { const f = cara(n, 0); for (const e of [-1, 1]) cable(M, f(e * 7.4, 48, 7.5), f(e * 16.6, G0, 16.7), [52, 58, 58], 1); }
    // el mástil reticulado, rojo y blanco, con caras de verdad (se ve el lado de atrás a través)
    const TM = M.tex(12, 48, (r, c2) => { for (let y = 0; y < 48; y++) { const k2 = y < 24 ? [196, 40, 34] : [226, 222, 216]; r(0, y, 2, 1, k2); r(10, y, 2, 1, k2); const q = (y % 12) / 12 * 9 | 0; r(1 + q, y, 1, 1, k2); r(10 - q, y, 1, 1, k2); if (y % 12 === 0) r(0, y, 12, 1, k2); } });
    for (let y = 39; y > -330; y -= 24) { const w = 5.2 - (39 - y) / 369 * 2.4; for (const n of [nR, nL, neg(nR), neg(nL)]) { const f = cara(n, w * .9), j = ((39 - y) / 24 | 0) % 2; pan(f, -w * .9, w * .9, y - 24, y, 0, TM, { relieve: 0 }, [[0, j * 24], [12, j * 24], [0, j * 24 + 24], [12, j * 24 + 24]]); } }
    for (const [x, y] of [[-8, 26], [-8, 33], [8, 12]]) M.prisma(cen[0] + x, cen[1] - 4, y - 2, y + 2, 1, 2.4, [214, 216, 220], null, 8);
    // el travesaño y las riendas
    const TB = [96, 92, 104]; M.caja(cen[0] - 36, 46, 78, 1.6, cen[1] - 1, cen[1] + 1, { k: TB, sinSombra: 1, abajo: 1 }); const bi = cen[0] - 36, bd = cen[0] + 42;
    cable(M, [cen[0] - 3, -120, cen[1]], [bi, 46, cen[1]], TB); cable(M, [cen[0] + 3, -120, cen[1]], [bd, 46, cen[1]], TB); cable(M, [cen[0] - 4, -40, cen[1]], [bi + 13, 46, cen[1]], TB, .6); cable(M, [cen[0] + 4, -40, cen[1]], [bd - 13, 46, cen[1]], TB, .6);
    { const p = I(-L, Y0, 4), q = R(L, Y0, 4), e = E(-8, U0 + 4, 6); cable(M, [bi, 46, cen[1]], [e[0] - 14, Y0, e[2]], TB); cable(M, [bd, 46, cen[1]], [q[0] - 10, Y0, q[2]], TB); cable(M, [bi, 46, cen[1]], [p[0] + 6, Y0, p[2]], TB, .6); }
    // los pararrayos: varillas que suben desde las costillas, con sus grampas
    for (const [f, us] of [[R, [-7.8, 0, 7.8, 15.6]], [I, [-15.6, -7.8, 0, 7.8]], [E, [-12, 12]]]) for (const u of us) { const p = f(u, 0, f === E ? 5.4 : 8); M.prisma(p[0], p[2], 112, 172, .55, .55, [40, 40, 48], null, 5); for (const y of [112, 116, 146, 151, 168]) M.caja(p[0] - 1.1, y, 2.2, 1, p[2] - 1.1, p[2] + 1.1, { k: [58, 56, 62], sinSombra: 1 }); }
    // antenas parabólicas en la terraza
    for (const [f, u, d, r] of [[R, 4, 4, 3], [E, -4, 2, 2.4], [I, 2, 3, 2.6]]) { const p = f(u, Y0 + 1, d - 4); M.prisma(p[0], p[2], Y0 - 5, Y0 + 3, .5, .5, [120, 120, 126], null, 4); M.recorte(p[0] - r, Y0 - 5 - r * 2, r * 2, r * 2, p[2] - 1, (rr, c2) => { c2.fillStyle = '#dfe3ea'; c2.beginPath(); c2.ellipse(r, r, r * .85, r, 0, 0, 7); c2.fill(); rr(r - .5, r - .5, 1, 1, [90, 90, 98]); }, { relieve: 0 }, .4); }
    // las azoteas de hormigón de adelante (segunda foto) y el resto del edificio, piso por piso hasta la calle
    const bl = (x, y, w, z0, z1, k2, n, vent) => M.caja(x, y, w, SUELO - y, z0, z1, { k: k2, tapa: 1, t: [222, 228, 240], sinSombra: 1, f: r => { const q = srnd(n), h = SUELO - y; r(x, y, w, h, k2); for (let i = 0; i < w * h / 26; i++) r(x + q() * w, y + q() * h, 1 + q() * 2, 1 + q() * 3, O(k2, .86 + q() * .22)); r(x, y, w, 1, O(k2, 1.25)); for (let j = 0, y2 = y + 6; y2 < SUELO - 14; y2 += 14, j++) { if (vent) for (let x2 = x + 4; x2 < x + w - 6; x2 += 9) { r(x2, y2, 5, 7, [34, 38, 50]); r(x2, y2 + 7, 5, 1, O(k2, 1.2)); r(x2 + 1, y2 + 1, 1, 4, [70, 80, 104]); } r(x, y2 + 11, w, 1, O(k2, .74)); } } });
    bl(-52, 262, 108, -44, 66, O(CON, .8), 31, 1); bl(-22, 216, 26, -62, -44, [150, 128, 116], 32, 0); bl(4, 204, 13, -56, -44, [160, 140, 126], 33, 0); bl(17, 208, 40, -66, -40, [146, 126, 114], 34, 0);
    M.caja(2, 192, 7, 14, -54, -47, { k: [158, 138, 124], t: [222, 228, 240], tapa: 1, sinSombra: 1 }); for (const x of [-30, -26]) M.prisma(x, -50, 198, 262, 1, 1, [196, 200, 206], null, 6); M.prisma(-30, -50, 195, 198, 2, 2.4, [214, 218, 224], null, 8);
    for (const x of [22, 36]) M.caja(x, 220, 7, 4, -67, -66, { k: [40, 42, 52], sinSombra: 1 });
    // luces de baliza: arriba del mástil y en las puntas del travesaño
    const bal = (x, y, z, f) => balizas.push(() => M.grupo(0, 0, { ver: () => enTorre && Math.sin(time * 2.4 - f) > .2 }, () => M.prisma(x, z, y - 1.6, y + 1.2, 1.2, 1.4, [255, 66, 46], { emi: 3, liso: 1 }, 6))); bal(cen[0], 8, cen[1] - 6, 0); bal(bi, 45, cen[1], 1); bal(bd, 45, cen[1], 2);
  }

  // ---------- la Ciudad: manzanas, casas bajas, plátanos pelados y algún edificio ----------
  function ciudad(M) {
    const R = srnd(77), NI = [214, 220, 234], Bx = 330, Bz = 286, calle = 40, Z0 = 520;
    const manz = [0, 1, 2].map(n => M.tex(146, 124, r => { const q = srnd(n + 50); r(0, 0, 146, 124, [150, 152, 164]); for (let i = 0; i < 900; i++) r(q() * 146, q() * 124, 1 + q() * 5, 1 + q() * 2, q() < .62 ? O(NI, .8 + q() * .2) : [96, 88, 82]); }));
    const cal = M.tex(256, 20, r => { const q = srnd(9); r(0, 0, 256, 20, [112, 112, 124]); for (let i = 0; i < 260; i++) r(q() * 256, q() * 20, 3 + q() * 9, 1, O(NI, .6 + q() * .3)); r(0, 6, 256, 2, [66, 64, 74]); r(0, 12, 256, 2, [66, 64, 74]); for (let x = 16; x < 256; x += 32) for (let y = 0; y < 20; y++) for (let a = -13; a <= 13; a++) { const d = Math.hypot(a, (y - 3) * 1.3) / 13; if (d < 1 && (d < .5 || (a + y) % 2 === 0)) r(x + a, y, 1, 1, mez([255, 178, 96], [176, 130, 108], d)); } }), calV = M.tex(20, 256, r => { const q = srnd(19); r(0, 0, 20, 256, [112, 112, 124]); for (let i = 0; i < 260; i++) r(q() * 20, q() * 256, 1, 3 + q() * 9, O(NI, .6 + q() * .3)); r(6, 0, 2, 256, [66, 64, 74]); r(12, 0, 2, 256, [66, 64, 74]); });
    const fach = Array.from({ length: 8 }, (_, n) => M.tex(34, 16, r => { const q = srnd(n * 5 + 2), k = [[196, 182, 160], [170, 142, 118], [206, 200, 188], [150, 158, 164], [188, 160, 130]][n % 5]; r(0, 0, 34, 16, k); for (let i = 0; i < 30; i++) r(q() * 34, q() * 16, 2, 1, O(k, .88 + q() * .2)); r(0, 0, 34, 1, O(k, 1.2)); for (const x of [4, 22]) { r(x, 4, 7, 6, [40, 44, 58]); r(x, 10, 7, 1, O(k, 1.25)); r(x + 3, 4, 1, 6, O(k, .7)); } r(14, 5, 5, 11, [78, 56, 44]); }));
    const lado = M.tex(16, 16, r => { r(0, 0, 16, 16, [150, 138, 124]); r(5, 4, 5, 5, [44, 48, 60]); }), techo = [[NI, [180, 186, 202]], [[206, 212, 226], [150, 96, 78]]].map(([a, b], n) => M.tex(34, 20, r => { const q = srnd(n + 3); r(0, 0, 34, 20, a); for (let i = 0; i < 60; i++) r(q() * 34, q() * 20, 1 + q() * 5, 1, b); }));
    const arb = Array.from({ length: 4 }, (_, n) => M.tex(26, 30, (r, c) => { const q = srnd(n * 9 + 1), rama = (x, y, a, l, g) => { if (l < 2) return; const x2 = x + Math.cos(a) * l, y2 = y + Math.sin(a) * l; for (let i = 0; i <= l; i++) { const X = x + (x2 - x) * i / l, Y = y + (y2 - y) * i / l; r(X | 0, Y | 0, g, 1, [92, 78, 72]); if (q() < .4) r(X | 0, (Y | 0) - 1, 1, 1, [206, 212, 226]); } for (let i = 0; i < 3; i++) rama(x2, y2, a + (q() - .5) * 1.7, l * (.55 + q() * .22), 1); }; rama(13, 30, -1.57, 10, 2); }));
    const pino = M.tex(14, 30, r => { const q = srnd(4); for (let y = 0; y < 27; y++) { const w = 1 + (y % 7) * .5 + y * .17; for (let x = -w; x <= w; x++) r(7 + x | 0, y, 1, 1, q() < .3 && y % 7 < 3 ? [200, 208, 222] : O([46, 66, 58], .7 + q() * .6)); } r(6, 27, 2, 3, [60, 48, 42]); });
    const luzT = M.liso([255, 188, 108]), luzB = M.liso([255, 214, 150]), luzF = M.liso([170, 200, 255]), ven = [[], [], [], [], [], []];
    const casa = (x, z, w, h, d) => { const T = fach[R() * 8 | 0], y = SUELO - h; M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, null); for (const [X, n, u] of [[x, -1, [0, 0, -d]], [x + w, 1, [0, 0, d]]]) M.panel([X, y, n < 0 ? z + d : z], u, [0, h, 0], [n, 0, 0], lado); const t = techo[R() * 2 | 0]; if (R() < .45) { const c = 7 + R() * 4; M.panel([x - 2, y, z - 2], [w + 4, 0, 0], [0, -c, d / 2 + 2], [0, -.9, -.44], t); M.panel([x - 2, y - c, z + d / 2], [w + 4, 0, 0], [0, c, d / 2 + 2], [0, -.9, .44], t); } else M.panel([x, y, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], t);
      const fz = (400 + z) / 400; for (const a of [.12, .65]) if (R() < .34) ven[R() * 6 | 0].push([x + w * a, y + h * .25, Math.max(w * .2, fz * 1.1), Math.max(h * .38, fz * 1.1), z - 1, R() < .82 ? luzB : luzF]); };
    const edificio = (x, z, w, h, d, k, n) => { const y = SUELO - h, q = srnd(n), T = M.tex(w, h, r => { r(0, 0, w, h, k); for (let i = 0; i < w * h / 30; i++) r(q() * w, q() * h, 2, 1, O(k, .9 + q() * .16)); r(0, 0, w, 2, O(k, 1.2)); for (let y2 = 8; y2 < h - 8; y2 += 14) { r(0, y2 + 9, w, 2, O(k, 1.16)); r(0, y2 + 11, w, 1, O(k, .6)); for (let x2 = 5; x2 < w - 8; x2 += 13) { r(x2, y2, 8, 9, [40, 46, 60]); r(x2 + 4, y2, 1, 9, O(k, .8)); r(x2 + 1, y2 + 1, 1, 6, [80, 92, 116]); } } });
      M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T); for (const [X, s, u] of [[x, -1, [0, 0, -d]], [x + w, 1, [0, 0, d]]]) M.panel([X, y, s < 0 ? z + d : z], u, [0, h, 0], [s, 0, 0], T, null, [0, 0, Math.min(w, d), h]); M.panel([x, y, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], techo[0]); M.caja(x + w * .3, y - 12, 18, 12, z + 8, z + 24, { k: O(k, .86), t: NI, tapa: 1, sinSombra: 1 }); M.prisma(x + w * .75, z + 14, y - 11, y, 6, 6, [120, 128, 140], null, 8); M.prisma(x + w * .2, z + 10, y - 22, y, .8, .8, [90, 90, 100], null, 4);
      for (let y2 = 8; y2 < h - 8; y2 += 14) for (let x2 = 5; x2 < w - 8; x2 += 13) if (q() < .24) ven[q() * 6 | 0].push([x + x2, y + y2, 8, 9, z - 1, q() < .8 ? luzB : luzF]); };
    const planta = (T, x, z, w, h) => M.panel([x - w / 2, SUELO - h, z], [w, 0, 0], [0, h, 0], [.2, -.5, -.84], T, { relieve: 0 });
    M.plano([-7000, SUELO + 1, 9000], [14000, 0, 0], [0, 0, -9600], [0, -1, 0], [150, 152, 166]);
    const altos = { '-2,0': 1, '1,0': 1, '-4,1': 1, '0,1': 1 };
    for (let j = 0; j < 9; j++) { const z = Z0 + j * Bz, mitad = 420 + (400 + z) * .92, i0 = Math.floor(-mitad * 1.15 / Bx), i1 = Math.ceil(mitad * .7 / Bx); for (let x = i0 * Bx; x < i1 * Bx; x += 512) M.panel([x, SUELO, z + Bz], [512, 0, 0], [0, 0, -calle], [0, -1, 0], cal, { relieve: 0 });
      for (let i = i0; i < i1; i++) { const x = i * Bx, w = Bx - calle, d = Bz - calle; M.panel([x, SUELO - .5, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], manz[(i * 7 + j * 3 & 255) % 3], { relieve: 0 }); M.panel([x + w, SUELO, z + d], [calle, 0, 0], [0, 0, -d], [0, -1, 0], calV, { relieve: 0 });
        const alto = altos[i + ',' + j]; if (alto) { const n = 2; for (let q = 0; q < n; q++) { const w2 = 84 + R() * 46 | 0; edificio(x + 8 + q * 146, z + 6 + R() * 30, w2, (j ? 84 : 58) + R() * 64 | 0, 70, [[190, 178, 160], [168, 164, 160], [196, 186, 170], [158, 140, 124]][R() * 4 | 0], i * 31 + j * 7 + q + 900); } }
        else if (R() < .06) { for (let q = 0; q < 26; q++) planta(R() < .4 ? pino : arb[R() * 4 | 0], x + R() * w, z + R() * d, 26 + R() * 12, 30 + R() * 16); }
        else for (const [zz, n] of [[z + 4, 7], [z + d - 40, 7], [z + d * .45, 5]]) for (let q = 0; q < n; q++) { if (R() < .12) continue; const cw = w / n; casa(x + q * cw + R() * 5, zz + R() * 8, cw - 7 - R() * 7, 14 + R() * 7 + (R() < .12 ? 13 : 0), 30 + R() * 8); }
        for (let q = 0; q < 8; q++) planta(R() < .1 ? pino : arb[R() * 4 | 0], x + 10 + q * w / 8 + R() * 8, z - 5, 28 + R() * 8, 30 + R() * 10); for (let q = 0; q < 5; q++) planta(R() < .25 ? pino : arb[R() * 4 | 0], x + R() * w, z + 60 + R() * 90, 24 + R() * 10, 26 + R() * 14);
        const fz = (400 + z) / 400, l = Math.max(2.4, fz * 1.15); for (let q = 0; q < 5; q++) if (R() > .12) { const X = x + 32 + q * 64; M.panel([X, SUELO - 24, z + Bz - 30], [l, 0, 0], [0, l, 0], [0, 0, -1], luzT, { emi: 1.5, liso: 1 }, [0, 0, 2, 2]); } for (let q = 0; q < 4; q++) M.panel([x + w + 8, SUELO - 24, z + 30 + q * 64], [l * .9, 0, 0], [0, l * .9, 0], [0, 0, -1], luzT, { emi: 1.3, liso: 1 }, [0, 0, 2, 2]); } }
    // más allá, hileras de techos y arboledas hasta el pie de los cerros
    for (let j = 0; j < 9; j++) { const z = Z0 + 9 * Bz + j * j * 40 + j * 190, s = 400 / (400 + z), h = 12, T = M.tex(900, h, r => { const q = srnd(j + 300); let x = 0; while (x < 900) { const t = q(); if (t < .5) { const w = 2 + q() * 5 | 0, b = 2 + q() * 3 | 0; r(x, h - b, w, b, O([120, 108, 100], .7 + q() * .5)); r(x, h - b - 1, w, 1, [196, 202, 218]); x += w; } else { const w = 2 + q() * 6 | 0; for (let a = 0; a < w; a++) { const b = 3 + q() * 6; r(x + a, h - b, 1, b, O([70, 64, 68], .7 + q() * .6)); } x += w; } } }); M.panel([-460 / s, SUELO - (h - 1) / s, z], [900 / s, 0, 0], [0, h / s, 0], [0, -.4, -.9], T, { relieve: 0 });
      for (let q = 0; q < 26; q++) M.panel([(-440 + R() * 860) / s, SUELO - (2 + R() * 4) / s, z - 6], [1.1 / s, 0, 0], [0, 1.1 / s, 0], [0, 0, -1], R() < .8 ? luzT : luzF, { emi: 1.1, liso: 1 }, [0, 0, 2, 2]); }
    ven.forEach((L, n) => M.grupo(0, 0, { ver: () => Math.sin(time * 6.283 / C.parpadeo + n * 2.1) + Math.sin(time * .083 + n * 4) * .6 > -.75 }, () => { for (const [x, y, w, h, z, T] of L) M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, { emi: 1.05, liso: 1 }, [0, 0, 4, 4]); }));
    // las torres de radio de la foto
    for (const [x, z, h] of [[-560, 1500, 330], [-505, 1540, 290], [560, 1300, 300]]) { for (let y = 0; y < h; y += 40) M.panel([x, SUELO - y - 40, z], [13, 0, 0], [0, 40, 0], [0, 0, -1], M.torreT ||= M.tex(10, 40, r => { for (let a = 0; a < 40; a++) { const k = a < 20 ? [190, 60, 48] : [214, 212, 208]; r(0, a, 2, 1, k); r(8, a, 2, 1, k); r(1 + (a % 10) * .8 | 0, a, 1, 1, k); r(8 - (a % 10) * .8 | 0, a, 1, 1, k); } }), { relieve: 0 }); M.grupo(0, 0, { ver: () => Math.sin(time * 1.9 + x) > .1 }, () => M.panel([x + 2, SUELO - h - 6, z], [8, 0, 0], [0, 8, 0], [0, 0, -1], M.liso([255, 60, 40]), { emi: 2.2, liso: 1 }, [0, 0, 3, 3])); }
  }

  // ---------- la ventana de Josefa en el 7 (a la escala del juego: 28 px por metro) ----------
  const VX = SX, VZ = 40, VP = 187; // la ventana prendida empieza en VX; VZ: la pared; VP: el piso de adentro
  function ventana(M) {
    const x0 = VX - 150, x1 = VX + 330, y0 = -260, y1 = 420, P = 122, k = O(CON, .86), hu = []; // un paño cada P px y una ventana en cada uno
    const HP = [-98, 84, 266], paneles = [-1, 0, 1, 2];
    const T = M.tex(P, 182, (r, c) => { const q = srnd(61); r(0, 0, P, 182, k); for (let i = 0; i < 1300; i++) r(q() * P, q() * 182, 1 + q() * 2, 1 + q() * 3, O(k, .9 + q() * .16)); for (let i = 0; i < 26; i++) r(q() * P, 0, 1, 30 + q() * 120, O(k, .86)); for (let y = 0; y < 182; y += 26) r(0, y, P, 1, O(k, .8)); r(18, 118, 86, 5, O(k, .74)); });
    for (const i of paneles) for (const y of HP) { const X = VX - 34 + i * P, wx = 34, wy = 14, ww = 54, wh = 92; for (const [a, b, w, h] of [[0, 0, P, wy], [0, wy, wx, wh], [wx + ww, wy, P - wx - ww, wh], [0, wy + wh, P, 182 - wy - wh]]) M.panel([X + a, y + b, VZ], [w, 0, 0], [0, h, 0], [0, 0, -1], T, { relieve: .7 }, [a, b, w, h]);
      const wX = X + wx, wY = y + wy, luz = i === 0 && y === 84, k2 = [92, 84, 80]; M.plano([wX, wY, VZ], [0, 0, 9], [0, wh, 0], [1, 0, 0], O(k, .8)); M.plano([wX + ww, wY, VZ + 9], [0, 0, -9], [0, wh, 0], [-1, 0, 0], O(k, .8)); M.plano([wX, wY, VZ], [ww, 0, 0], [0, 0, 9], [0, 1, 0], O(k, .7));
      M.caja(wX - 4, wY + wh, ww + 8, 4, VZ - 7, VZ + 9, { k: O(k, 1.06), t: [224, 230, 242], tapa: 1, sinSombra: 1 }); for (const a of [0, ww / 2 - 1.5, ww - 3]) M.caja(wX + a, wY, 3, wh, VZ + 7, VZ + 10, { k: k2, sinSombra: 1 }); for (const b of [0, 30, wh - 3]) M.caja(wX, wY + b, ww, 3, VZ + 7, VZ + 10, { k: k2, sinSombra: 1, tapa: 1 });
      if (!luz) M.panel([wX, wY, VZ + 11], [ww, 0, 0], [0, wh, 0], [0, 0, -1], M.tex(ww, wh, r => { const q = srnd(i * 7 + y); r(0, 0, ww, wh, [24, 30, 46]); const p = q() * wh * .7 | 0; for (let a = 0; a < p; a += 4) { r(0, a, ww, 3, [96, 92, 90]); r(0, a + 3, ww, 1, [52, 50, 54]); } for (let a = 0; a < 22; a++) r(8 + a, p + 24 - a * .6, 2, 1, [70, 86, 120]); }), { relieve: 0, emi: .1 }); }
    // pilastras, cornisas por piso, un equipo de aire con nieve y cables
    for (const i of [-1, 0, 1, 2, 3]) { const X = VX - 34 + i * P; for (const a of [-9, -2.5, 4]) M.caja(X + a, y0, 5, y1 - y0, VZ - (a === -2.5 ? 12 : 8), VZ, { k: O(CON, .92), sinSombra: 1 }); }
    for (const y of [84 + 128, 84 - 54, 84 - 236]) { M.caja(x0 - 14, y, x1 - x0 + 60, 5, VZ - 16, VZ, { k: O(CON, .9), t: [224, 230, 242], tapa: 1, abajo: 1, sinSombra: 1 }); M.caja(x0 - 14, y + 5, x1 - x0 + 60, 3, VZ - 11, VZ, { k: O(CON, .74), abajo: 1, sinSombra: 1 }); }
    { const X = VX + P + 2, Y = 84 + 106; M.caja(X, Y, 30, 20, VZ - 15, VZ, { k: [186, 188, 190], t: [226, 232, 244], tapa: 1, sinSombra: 1, f: (r, c) => { r(X, Y, 30, 20, [186, 188, 190]); c.fillStyle = 'rgb(60,62,70)'; c.beginPath(); c.arc(X + 11, Y + 10, 8, 0, 7); c.fill(); for (let a = 0; a < 16; a += 3) r(X + 3, Y + 2 + a, 16, 1, [150, 152, 156]); r(X + 22, Y + 4, 6, 1, [120, 122, 126]); } }); M.prisma(X - 4, VZ - 3, Y + 10, y1, 1, 1, [60, 60, 66], null, 5); }
    M.lateral(x0 - 6, y0, y1, VZ, VZ + 300, -1, O(CON, .7));
    // la pieza prendida: pared empapelada, ropero, estante, velador y la cortina
    { const X = VX - 30, w = 118, z = VZ + 92, Y = 84; M.panel([X, Y, z], [w, 0, 0], [0, 106, 0], [0, 0, -1], M.tex(w, 106, (r, c) => { const q = srnd(4), kP = [176, 128, 104]; r(0, 0, w, 106, kP); for (let y = 0; y < 106; y += 9) for (let x = (y / 9 % 2) * 6; x < w; x += 12) { r(x, y, 2, 3, [204, 152, 122]); r(x - 1, y + 1, 4, 1, [204, 152, 122]); } r(0, 100, w, 6, [92, 58, 38]); r(8, 26, 30, 80, [104, 66, 42]); r(22, 26, 1, 68, [60, 38, 26]); r(8, 26, 30, 2, [138, 92, 60]); r(76, 30, 24, 18, [70, 46, 34]); r(78, 32, 20, 14, [120, 150, 170]); r(78, 40, 20, 6, [84, 104, 80]); r(66, 62, 40, 3, [116, 78, 50]); for (let x = 68; x < 102; x += 4) r(x, 52 + q() * 3, 3, 10, [[150, 60, 56], [70, 96, 140], [200, 176, 110], [80, 120, 84]][q() * 4 | 0]); }), { emi: .3 });
      M.lateral(X, Y, Y + 106, VZ + 9, z, 1, [150, 106, 88], { emi: .16 }); M.lateral(X + w, Y, Y + 106, VZ + 9, z, -1, [150, 106, 88], { emi: .16 }); M.plano([X, 190, z], [w, 0, 0], [0, 0, VZ + 9 - z], [0, -1, 0], [142, 96, 62], { emi: .2 }); M.plano([X, Y, VZ + 9], [w, 0, 0], [0, 0, z - VZ - 9], [0, 1, 0], [196, 170, 146], { emi: .2 });
      M.prisma(VX + 45, VZ + 40, 146, 190, .8, .8, [110, 84, 52], null, 5); M.prisma(VX + 45, VZ + 40, 132, 146, 4, 8, [255, 214, 140], { emi: 1.5, liso: 1 }, 10);
      for (const [a, g] of [[1, 1], [46, 1]]) for (let i = 0; i < 4; i++) M.panel([VX + a + i * 2, 98, VZ + 13 + (i % 2) * 2], [2, 0, (i % 2 ? -1 : 1) * 2], [0, 92, 0], [i % 2 ? .5 : -.5, 0, -.86], M.liso(O([170, 60, 58], i % 2 ? 1 : .74)), { emi: .16 }, [0, 0, 2, 16]); }
  }

  D25.mundos.portada = { modela(M) {
    const [nC, nX] = mk(M.atC.width, M.atC.height); M.nmC = nC; M.nmX = nX; M.cuarto(null);
    const LEJ = { s: 11, nieve: .1, picos: [[60, .7, .5], [980, .66, .46], [210, .82, .55], [820, .7, .5], [470, .84, .6], [345, .74, .52], [700, .86, .62], [560, .98, .6], [1080, .6, .5], [630, .8, .7]] };
    const MED = { s: 29, nieve: .34, picos: [[20, .74, .4], [1060, .7, .4], [300, .84, .42], [880, .8, .4], [150, .66, .38], [430, .72, .4], [740, .76, .42], [560, .6, .36], [660, .66, .4]] }, PIE = { s: 47, nieve: .75, picos: [[100, .8, .16], [900, .84, .15], [350, .7, .14], [650, .8, .15], [500, .64, .13], [1050, .7, .14]] };
    const T1 = sierra(M, 1100, 100, LEJ), T2 = sierra(M, 1100, 62, MED), T3 = sierra(M, 1100, 26, PIE);
    lejano(M, T1, -150, 8400, 141, { relieve: 0 }); lejano(M, T2, -150, 6600, 143, { relieve: 0 }); lejano(M, T3, -150, 5400, 145, { relieve: 0 });
    M.grupo(0, 0, { ver: () => enTorre }, () => torre(M)); balizas.splice(0).forEach(f => f()); ciudad(M); M.grupo(0, 0, { ver: () => !enTorre }, () => ventana(M)); M.nmX = null;
  } };

  // ---------- el cielo ----------
  const luna = () => [enTorre ? Math.round(Math.max(W * .5, W - C.torre - 76)) : 46, 30];
  function cielo() {
    if (!fC || fC.width !== W) [fC, fX] = mk(W, H); const c = fX, [mx, my] = luna();
    const g = c.createLinearGradient(0, 0, 0, 150); g.addColorStop(0, rgb(6, 8, 20)); g.addColorStop(.55, rgb(17, 23, 46)); g.addColorStop(1, rgb(44, 54, 86)); c.fillStyle = g; c.fillRect(0, 0, W, H);
    for (let i = 0; i < 80; i++) { const x = (i * 137.5) % W | 0, y = (i * 53) % 84, a = (.3 + .7 * Math.abs(Math.sin(time * (.6 + i % 4 * .3) + i))) * .7; c.fillStyle = rgb(196, 210, 250, a); c.fillRect(x, y, 1, 1); }
    const h = c.createRadialGradient(mx, my, 4, mx, my, 74); h.addColorStop(0, rgb(120, 146, 206, .55)); h.addColorStop(1, rgb(60, 80, 140, 0)); c.fillStyle = h; c.fillRect(mx - 80, 0, 160, 120);
    c.fillStyle = '#eef2fc'; for (let r = 0; r < 9; r++) { const w = Math.round(Math.sqrt(81 - r * r)); c.fillRect(mx - w, my - r, w * 2, 1); c.fillRect(mx - w, my + r, w * 2, 1); } c.fillStyle = '#c6cfe6'; c.fillRect(mx - 3, my - 2, 3, 2); c.fillRect(mx + 2, my + 3, 2, 2); c.fillRect(mx - 5, my + 4, 2, 1);
    emi.fillStyle = 'rgba(190,210,255,.85)'; emi.beginPath(); emi.arc(mx, my, 9, 0, 7); emi.fill();
    if (!cums) { const R = srnd(1 + (Math.random() * 1e6 | 0)); cums = Array.from({ length: 11 }, (_, i) => { const w = 70 + R() * 130 | 0; return { cv: cumulo(w, 13 + R() * 17 | 0, R), x: R() * 1100, y: 6 + R() * 50 | 0, v: 2 + R() * 2.4 }; }).sort((a, b) => a.v - b.v); } // las nubes del valle, otras cada vez
    for (const q of cums) { const x = Math.round((q.x + time * q.v + D25.x0 * -.05 * q.v) % (W + 460)) - 220; c.drawImage(q.cv, x, q.y); emi.globalCompositeOperation = 'destination-out'; emi.drawImage(q.cv, x, q.y); emi.globalCompositeOperation = 'source-over'; }
    D25.fondoC = fC; }

  // ---------- las dos zonas de este mundo ----------
  const autos = Array.from({ length: 7 }, (_, i) => { const R = srnd(i + 70); R(); return { j: 1 + i % 5, x: R() * 2600, v: (i % 2 ? 1 : -1) * (46 + R() * 40) }; }), mira = () => Math.sin(time * .13) * C.vaiven + Math.sin(time * .047 + 1) * C.vaiven * .5 + PORT.mx * C.puntero;
  const base = { mundo: 'portada', x0: -1e6, x1: 1e6, exterior: 1, ojo: OJO, techo: -900, feet: SUELO, foco: mira, suave: 1.1 };
  const temblor = () => .86 + .14 * Math.sin(time * 2.3) * Math.sin(time * 5.1);
  D25.zonas.portada = { ...base, base: () => 0,
    get aj() { return { ambiente: [.125, .15, .25], cielo: [.05, .07, .13], fondo: 9000, niebla: [.0001, 700, 120, .00016], nieblaLejos: 3600, nieblaColor: [.085, .115, .205], lunaDir: [-60, 48, 40], lunaColor: [.62, .72, 1], exposicion: 1.75, brillos: 1.5, nieve: C.nieve, viento: time * C.viento + Math.sin(time * .23) * 40 }; },
    luces: () => { const f = temblor(), p = Math.sin(time * 2.4) > .2 ? 1 : 0; return [[2, 85, -16, 120, 2.3 * f, 1.45 * f, .62 * f, .9], [-46, 240, -70, 130, 1.25, .82, .46, .5], [52, 240, -84, 130, 1.25, .82, .46, .5], [2, 8, -6, 56, 2 * p, .3 * p, .2 * p, .9], [-250, SUELO - 40, 690, 330, 2.1, 1.15, .45, .7], [-560, SUELO - 40, 900, 420, 2.1, 1.15, .45, .7], [230, SUELO - 40, 760, 360, 2.1, 1.15, .45, .7], [-120, SUELO - 40, 1160, 430, 1.9, 1.05, .42, .7]]; },
    manchas(q) { for (const a of autos) { const z = 520 + a.j * 286 - 20 + (a.v > 0 ? 8 : -8), l = Math.max(2, (400 + z) / 400 * 1.1), x = ((a.x + time * a.v) % 2600 + 2600) % 2600 - 1700, s = Math.sign(a.v); q([x, SUELO - 6, z], [l * 1.4, 0, 0], [0, l, 0], [0, 0, -1], [255, 240, 208], 2.4, 0); q([x + s * l * 2, SUELO - .6, z + 4], [s * 60, 0, 0], [0, 0, -8], [0, -1, 0], [255, 226, 176], .5, 0); q([x - s * 22, SUELO - 6, z], [l, 0, 0], [0, l, 0], [0, 0, -1], [255, 44, 30], 1.8, 0); } } };
  D25.zonas.ventana = { ...base, base: () => 0,
    get aj() { return { ...D25.zonas.portada.aj, ambiente: [.13, .165, .3], lunaColor: [.4, .52, .86], lunaDir: [-60, 60, 60] }; },
    luces: () => { const f = .94 + .06 * Math.sin(time * 7) * Math.sin(time * 3.1); return [[VX + 45, 138, VZ + 34, 120, 2.6 * f, 1.6 * f, .8 * f, .3], [VX + 27, 140, VZ - 12, 96, 1.1 * f, .66 * f, .34 * f, .5], [-560, SUELO - 40, 900, 420, 2.1, 1.15, .45, .7], [-820, SUELO - 40, 1160, 430, 1.9, 1.05, .42, .7]]; } };

  // ---------- la cámara: escenas y viajes ----------
  const ENT = u => u * u * u, SAL = u => 1 - Math.pow(1 - u, 3), IO = u => u < .5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2;
  const V = { en: 'torre', a: null, t: 0, dur: 1, fin: null, quiere: null, negro: 0 }, DE = { 1: 'finca', 2: 'pista', 3: 'ventana', 4: 'hall' };
  const camValle = { finca: () => 0, pista: () => Math.min(WORLD - W, CFG.cap2.avioneta + 63 - W * .68) };
  /** Dibuja una escena. e: cuánto falta para llegar (o cuánto se fue), 0 a 1; otra: de dónde viene o a dónde va. */
  function escena(n, e, otra) { D25.fijo = n === 'finca' ? () => (P.x + 22 - W / 2) * .22 : mira;
    if (n === 'finca' || n === 'pista') return valle(n, camValle[n]() + (n === 'finca' ? 760 : 420) * e);
    if (n === 'hall') return hall(e);
    const Z = D25.zonas[n === 'torre' ? 'portada' : 'ventana']; if (!d25Abre(Z, 0)) return false;
    enTorre = n === 'torre'; if (enTorre) { D25.ox = -(W - C.torre); if (otra === 'ventana' || otra === 'hall') { D25.ox += (W * .5 - C.torre) * e; D25.oy = 150 * e; D25.oz = 130 * e; } else if (otra) { D25.ox -= 260 * e; D25.oy = -26 * e; D25.oz = 1500 * e; } }
    else { D25.ox = VX + 27 - W * .7; D25.oy = -10 + (otra === 'hall' ? 190 : -190) * e; D25.oz = -60 * e; }
    cielo(); if (n === 'ventana') { // Josefa mira la Ciudad: su sprite, parado en la pieza
      const z = VZ + 26 - D25.oz, f = 'josefa_quieto_' + (Math.floor(time * 5) % 6), q = FR[f]; d25Atras(z, m => { drawLit(col, f, Math.round(VX - 9 - D25.ox + m + Math.sin(time * .4) * 1.5), Math.round(VP - D25.oy - q.h), true, 0, { noEmi: true }); }); }
    d25Cierra(false); return true; }
  function valle(n, cam) { D25.fijo = n === 'finca' ? () => (P.x + 22 - W / 2) * .22 : mira; const c0 = camX, on = C2.on, hid = P.hidden; camX = cam; C2.on = n === 'pista'; if (n === 'pista') P.hidden = true; let ok = false;
    try { const Z = D25.zonas.valle; if (d25Abre(Z, cam)) { Z.cielo(cam); if (n === 'pista') drawPlane(); else { OCC.on = true; OCC.t = time; drawChars(); OCC.on = false; } drawLightsDynamic(); drawParts(); d25Cierra(false); ok = true; } } finally { camX = c0; C2.on = on; P.hidden = hid; } return ok; }
  function hall(e) { const Z = zHall ||= Object.assign(Object.create(D25.zonas.PB), { luces: () => { const f = Math.sin(time * 13) * Math.sin(time * 2.9) > .55 ? .25 : 1, v = .85 + .15 * Math.sin(time * 1.3); return [[580, 140, K25.ZF - 14, 170, .3 * v, 1.5 * v, .7 * v, .8], [580, 92, K25.ZF - 30, 190, 1.5 * f, 1.25 * f, .8 * f, .7], [330, 120, K25.ZF - 20, 210, .5, .62, 1, .3], [86, 110, K25.ZF + 22, 120, .5, .6, 1, .3]]; } }), g = { zona: C3.zona, on: C3.on, mon: MON.on, st: MON.st, cx: camX }; C3.zona = 'PB'; C3.on = true; MON.on = true; MON.st = 'espera'; const cam = Z.base() + 580 - W * .7; camX = cam; let ok = false;
    try { if (d25Abre(Z, cam)) { D25.oz = -150 * e; d25Atras(ZF4 - D25.oz, m => { for (const [x, y] of OJOS) { const X = Math.round(558 + 4880 + x - D25.ox - 4880 + m), a = Math.sin(time * .9 + x) > -.93 ? 1 : 0; col.fillStyle = rgb(150, 255, 180, a); col.fillRect(X, 112 + y, 2, 2); glowDot(emi, X, 112 + y, 5, [80, 255, 140], .3 * a); } }); d25Cierra(false); ok = true; } } finally { C3.zona = g.zona; C3.on = g.on; MON.on = g.mon; MON.st = g.st; camX = g.cx; } return ok; }
  const OJOS = [[10, 12], [33, 9], [26, 20], [8, 31], [37, 34], [12, 50]], ZF4 = K25.ZF + 4; let zHall = null;
  /** La ráfaga de nieve que tapa el cambio de escena. */
function rafaga(a, dir) { if (a <= 0) return; const R = srnd(3), g = col.createLinearGradient(0, 0, 0, H), k = Math.min(1, a * 1.4); g.addColorStop(0, rgb(20, 27, 50, k)); g.addColorStop(.6, rgb(46, 58, 92, k)); g.addColorStop(1, rgb(70, 82, 116, k)); col.fillStyle = g; col.fillRect(0, 0, W, H);
    for (let i = 0; i < 420; i++) { const cerca = i > 380, l = (cerca ? 26 : 4) + R() * (cerca ? 40 : 22), v = (cerca ? 900 : 320) + R() * 420, m = 80, x = ((R() * 3000 + time * v * dir[0]) % (W + m * 2) + W + m * 2) % (W + m * 2) - m, y = ((R() * 3000 + time * v * dir[1]) % (H + m * 2) + H + m * 2) % (H + m * 2) - m, b = a * (.2 + R() * .6); col.fillStyle = rgb(188, 202, 232, b); const h = Math.abs(dir[1]) > .5; col.fillRect(x | 0, y | 0, h ? (cerca ? 2 : 1) : l | 0, h ? l | 0 : cerca ? 2 : 1); } }
  const DIR = (a, b) => [a, b].some(q => q === 'finca' || q === 'pista') ? [.98, .1] : [.06, -1];

  /** Manda la cámara a una escena. fin: qué hacer al llegar (arrancar el capítulo). */
  function ir(a, fin, dur) { if (V.a) { if (fin) { V.fin = fin; if (V.a !== a) V.quiere = a; } else V.quiere = a === V.a ? null : a; return; } if (V.en === a) { if (fin) { V.fin = fin; llega(); } return; } Object.assign(V, { a, t: 0, dur: dur || C.viaje, fin: fin || null }); sfx('whoosh'); }
  function llega() { if (V.fin && !V.negro) V.negro = .001; }
  const real = () => performance.now() / 1000; let ult = real(); const antes = ['pb', 'valle']; let cuadros = 0;
  /** Un cuadro del menú en 2.5D. Devuelve false si hay que dibujar la portada plana. */
  window.d25Portada = () => { if (!D25.on) return false; const t = real(), dt = Math.min(.05, t - ult); ult = t; let ok, u = 0;
    if (TOCA.on && ++cuadros > 2 && antes.length) d25Mundo(antes.pop()); // atrás de la pantalla negra del principio se arman los otros lugares, así el viaje no se traba
    if (V.a) { V.t += dt; u = Math.min(1, V.t / V.dur); const v2 = [V.en, V.a].every(q => q in camValle);
      if (v2) { const p = camValle[V.en](), q = camValle[V.a](); ok = valle(u < .5 ? V.en : V.a, p + (q - p) * IO(u)); } // la finca y la pista están en el mismo valle: se va derecho
      else { const m = V.a === 'finca' && V.dur > C.viaje ? .62 : .5; ok = u < m ? escena(V.en, ENT(u / m), V.a) : escena(V.a, 1 - SAL((u - m) / (1 - m)), V.en); if (ok) rafaga(Math.max(0, 1 - Math.abs(u - m) / .16), DIR(V.en, V.a)); }
      if (u >= 1) { V.en = V.a; V.a = null; if (V.quiere && V.quiere !== V.en) { const q = V.quiere, f = V.fin; V.quiere = null; V.fin = null; ir(q, f); } else { V.quiere = null; llega(); } } }
    else ok = escena(V.en, 0, null);
    if (V.negro) { if (V.en !== 'finca') { V.negro += dt * 2.4; col.fillStyle = rgb(0, 0, 0, Math.min(1, V.negro)); col.fillRect(0, 0, W, H); emi.fillStyle = rgb(0, 0, 0, Math.min(1, V.negro)); emi.fillRect(0, 0, W, H); } else V.negro = 1; if (V.negro >= 1) { const f = V.fin; V.fin = null; V.negro = 0; if (f) setTimeout(() => { D25.fijo = null; f(); }, 0); } }
    return ok; };
  /** Muestra el lugar de lo que está elegido en el menú (null: vuelve a la torre). */
  window.d25Muestra = n => { if (D25.on && !V.fin) ir(n ? DE[n] : 'torre'); };
  /** Viaja y arranca un capítulo. nueva: el viaje largo por encima de la Ciudad. Devuelve false si no hay 2.5D. */
  window.d25Viaja = (n, fn, nueva) => { if (!D25.on || V.fin) return D25.on; V.quiere = null; ir(DE[n], fn, nueva && V.en === 'torre' ? C.entrada : 0); return true; };
  /** Corta el viaje y arranca ya (otro toque mientras la cámara va). */
  window.d25Salta = () => { if (!V.fin) return false; const f = V.fin; V.fin = null; V.a = null; V.quiere = null; V.negro = 0; D25.fijo = null; f(); return true; };
  D25.menu = V;
}
