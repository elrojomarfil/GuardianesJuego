// La portada y el menú en 2.5D (pedido de Cris, 2026-12-23): el edificio Gómez de sus fotos, modelado, sobre la Ciudad de
// noche con lluvia y la cordillera. Al elegir un capítulo la cámara viaja a su lugar: la finca de Tomero y la pista (el mundo del
// valle), la ventana de Josefa en el 7 (modelada acá) y el hall con el ascensor (la planta baja del edificio).
// Medidas: la torre está en x = 0, z = 0 y ahí un píxel del arte es un píxel de la pantalla (CFG.d25.portada.escala, en px por metro).
// El menú (las letras) sigue siendo el HTML de siempre: ver portAct() en index.html.
'use strict';

/** Lo que se ajusta de la portada. */
CFG.d25.portada = {
  pisos: 60, alto: 80,             // metros de la torre hasta el remate y hasta la punta de la antena (datos de Cris)
  escala: 4.6, cielo: 30,          // px por metro de la torre y de la Ciudad, y cuánto baja el horizonte para que la antena entre entera
  torre: 88,                       // a cuántos px del borde derecho queda la torre
  vaiven: 62, puntero: 46,         // cuánto se mueve sola la cámara y cuánto sigue al mouse (corre el punto de fuga)
  viaje: 1.7, entrada: 2.9,        // segundos que dura un viaje entre escenas y el de NUEVA PARTIDA al valle
  lluvia: 460, viento: .16,        // gotas y cuánto las ladea el viento
  nubes: 13, nubeLuz: .5, sierra: .72, sierraX: 5700, // cuántas nubes, cuánto brillan ellas y los cerros, y qué parte de la cordillera se ve
  parpadeo: 26,                    // cada cuántos segundos cambia una tanda de ventanas de la Ciudad
};

{
  const { O } = K25, C = CFG.d25.portada, OJO = 128, KT = C.escala / 8, REMATE = 31, PIE = REMATE + C.pisos * 8, PUNTA = REMATE - (C.alto - C.pisos) * 8, SUELO = Math.round(OJO + (PIE - OJO) * KT), SX = 0;
  // La torre se dibuja a 8 px por metro (medida sobre la foto): REMATE, PIE y PUNTA son sus alturas ahí. KT la lleva a la escala de la Ciudad; SUELO es la calle.
  const chica = (M, i) => { for (; i < M.V.length; i += 12) { M.V[i] *= KT; M.V[i + 1] = OJO + (M.V[i + 1] - OJO) * KT; M.V[i + 2] *= KT; } }, enT = y => OJO + (y - OJO) * KT;
  const CON = [190, 176, 158], VID = [44, 54, 70];
  const mez = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
  const balizas = []; let enTorre = true, fC = null, fX = null, nubes = [];

  // ---------- geometría suelta: triángulos y cuadriláteros en cualquier dirección ----------
  /** Un triángulo con textura T; uv en píxeles de T. La normal sale del orden de los puntos salvo que se pase. */
  function tri(M, P, uv, n, T, m) { const q = [(m && m.emi) || 0, (m && m.brillo) || 0, m && m.liso ? 0 : 1, (m && m.relieve) ?? 1]; P.forEach((p, i) => M.V.push(p[0], p[1], p[2], T.x + uv[i][0], T.y + uv[i][1], ...n, ...q)); }
  const quad = (M, a, b, c, d, n, T, m, uv = [[0, 0], [T.w, 0], [0, T.h], [T.w, T.h]]) => { tri(M, [a, b, c], [uv[0], uv[1], uv[2]], n, T, m); tri(M, [b, d, c], [uv[1], uv[3], uv[2]], n, T, m); }; // a b arriba, c d abajo
  const norm = (a, b, c) => { const u = b.map((v, i) => v - a[i]), w = c.map((v, i) => v - a[i]), n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]], l = Math.hypot(...n) || 1; return n.map(v => v / l); };
  /** Un cable de a a b. */
  const cable = (M, a, b, k = [44, 42, 50], g = .8) => { const dx = b[0] - a[0], dy = b[1] - a[1], v = Math.abs(dy) > Math.abs(dx) ? [g, 0, 0] : [0, g, 0]; M.plano(a, [dx, dy, b[2] - a[2]], v, [0, 0, -1], k, { relieve: 0 }); };

  // ---------- la cordillera: dibujos de tools/arte/cordillera.py (un terreno gastado por el agua, visto de frente) ----------
  const SIERRAS = ['lejos', 'cerca'].map(n => { const i = new Image(); if (V25) i.src = 'arte/25/sierra-' + n + '.png'; return i; });
  const sierra = (M, im) => im.naturalWidth ? M.tex(im.naturalWidth, im.naturalHeight, (r, c) => c.drawImage(im, 0, 0)) : null;
  /** Pone un panel lejano del ancho entero, con su base en baseY de pantalla, a distancia z. */
  const lejano = (M, T, cx, z, baseY, m) => { const s = 400 / (400 + z), w = T.w / s, h = T.h / s; M.panel([cx - w / 2, OJO + (baseY - OJO) / s - h, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, m); };

  // ---------- la torre del edificio Gómez, medida sobre la foto de Cris (9,4 px de la foto ampliada = 1 px de acá) ----------
  function torre(M) {
    const desde = M.V.length;
    const a = (35.4 - 20.8) * Math.PI / 180, /* en la foto la esquina se ve girada 35,4°; acá la torre está a la derecha de la cámara y la perspectiva ya la gira 20,8° */ s = Math.sin(a), c = Math.cos(a), nR = [s, -c], nL = [-c, -s], v45 = (p, q) => [(p[0] + q[0]) / Math.SQRT2, (p[1] + q[1]) / Math.SQRT2], neg = v => [-v[0], -v[1]], cen = [0, 0], CARAS = [nR, nL, neg(nR), neg(nL)];
    /** Un plano parado de normal n a distancia ap del eje: punto(u, y, d) con u a lo largo y d hacia afuera. */
    const cara = (n, ap) => { const t = [-n[1], n[0]]; const f = (u, y, d = 0) => [cen[0] + n[0] * (ap + d) + t[0] * u, y, cen[1] + n[1] * (ap + d) + t[1] * u]; f.n = n; f.t = t; return f; };
    const horm = (w, h, k, n) => M.tex(w, h, r => { const R = srnd(n); r(0, 0, w, h, k); for (let i = 0; i < w * h / 22; i++) r(R() * w, R() * h, 1, 1 + R() * 3, O(k, .9 + R() * .16)); for (let i = 0; i < w / 6; i++) r(R() * w, 0, 1, h * (.15 + R() * .5), O(k, .84)); }); // hormigón con chorreaduras
    const T2 = horm(64, 222, CON, 8), TS = horm(16, 222, O(CON, 1.1), 3), T3 = horm(64, 64, O(CON, .62), 5), n3 = (n, y = 0) => [n[0], y, n[1]], canto = M.liso(O(CON, 1.22)), osc = M.liso(O(CON, .5)), NEG = [34, 32, 36];
    const pan = (f, u0, u1, y0, y1, d, T, m, uv) => quad(M, f(u0, y0, d), f(u1, y0, d), f(u0, y1, d), f(u1, y1, d), n3(f.n), T, m, uv);
    const faja = (f, l, y0, y1, d, T = T2) => pan(f, -l, l, y0, y1, d, T, null, [[0, 0], [l * 2, 0], [0, y1 - y0], [l * 2, y1 - y0]]);
    /** Un contrafuerte: una placa que sale p de la pared, con la punta biselada (baja en rampa hasta afuera) y un arco calado contra el vidrio; queda un pilar de ancho pil. */
    const aleta = (f, u, g, p, y0, y1, baja, franja, alto, pil) => { const hue = p - pil, ya = y0 + franja + alto, N = 7, nl = [-f.t[0], 0, -f.t[1]], nr = [f.t[0], 0, f.t[1]], sup = d => y0 + baja * d / p, inf = d => ya - alto * Math.sqrt(Math.max(0, 1 - (d / hue) ** 2)), uv = (d, y) => [4 + d, Math.min(221, y - y0)];
      for (const [e, n] of [[-g / 2, nl], [g / 2, nr]]) { const U = u + e, tr = (d0, a0, b0, d1, a1, b1) => quad(M, f(U, a0, d0), f(U, a1, d1), f(U, b0, d0), f(U, b1, d1), n, T2, null, [uv(d0, a0), uv(d1, a1), uv(d0, b0), uv(d1, b1)]);
        for (let i = 0; i < N; i++) { const d0 = hue * Math.sin(i / N * Math.PI / 2), d1 = hue * Math.sin((i + 1) / N * Math.PI / 2); tr(d0, sup(d0), inf(d0), d1, sup(d1), inf(d1)); } tr(hue, sup(hue), y1, p, sup(p), y1); }
      const L = u - g / 2, R = u + g / 2, q = Math.hypot(p, baja); quad(M, f(L, y0, 0), f(R, y0, 0), f(L, y0 + baja, p), f(R, y0 + baja, p), [f.n[0] * baja / q, -p / q, f.n[1] * baja / q], canto, { relieve: 0 }, [[0, 0], [g, 0], [0, 14], [g, 14]]);
      quad(M, f(L, y0 + baja, p), f(R, y0 + baja, p), f(L, y1, p), f(R, y1, p), n3(f.n), TS, null, [[2, 0], [2 + g, 0], [2, y1 - y0 - baja], [2 + g, y1 - y0 - baja]]);
      for (let i = 0; i < N; i++) { const d0 = hue * Math.sin(i / N * Math.PI / 2), d1 = hue * Math.sin((i + 1) / N * Math.PI / 2); quad(M, f(L, inf(d0), d0), f(R, inf(d0), d0), f(L, inf(d1), d1), f(R, inf(d1), d1), [-f.n[0] * .7, .7, -f.n[1] * .7], osc, { relieve: 0 }, [[0, 0], [g, 0], [0, 2], [g, 2]]); }
      quad(M, f(L, ya, hue), f(R, ya, hue), f(L, y1, hue), f(R, y1, hue), [-f.n[0], 0, -f.n[1]], osc, { relieve: 0 }, [[0, 0], [g, 0], [0, 14], [g, 14]]); };
    /** Ventanal de paños: vidrio esmerilado verdoso, marcos negros y alguno prendido. gr: columnas con el marco grueso. */
    const vidrio = (w, h, cw, rh, n, luz, gr = []) => M.tex(w, h, r => { const q = srnd(n); for (let y = 0; y < h; y += rh) for (let x = 0; x < w; x += cw) { const on = q() < luz, k = on ? mez([232, 176, 100], [250, 206, 132], q()) : mez([54, 70, 80], [104, 120, 122], q() * q()); r(x, y, cw, rh, k); if (!on) { r(x, y + rh * .55, cw, rh * .45, O(k, .82)); r(x + cw - 2, y + 1, 1, rh * .6, O(k, 1.2)); } else r(x, y + rh * .7, cw, rh * .3, O(k, .8)); } for (let x = 0; x <= w; x += cw) r(Math.min(w - 1, x), 0, 1, h, NEG); for (let y = 0; y < h; y += rh) r(0, y, w, 1, NEG); for (const x of gr) r(x, 0, 2, h, [22, 21, 26]); });
    const VI = { emi: .2, relieve: 0 };

    // el cuerpo ancho: esquinas cortadas con el ventanal en arco y cuatro contrafuertes por cara
    const Y0 = 132, Y1 = 352, L = 15.5, ch = 14.6, A = L + ch / Math.SQRT2, Ac = (A + L) / Math.SQRT2, ESQ = CARAS.map((n, i) => v45(n, CARAS[(i + 1) % 4])), TV = vidrio(42, 212, 7, 9, 21, .07, [13, 27]), TB = vidrio(31, 212, 5, 9, 34, .04);
    for (const n of CARAS) { const f = cara(n, A); faja(f, L, Y0, Y0 + 9, 0); pan(f, -L, L, Y0 + 9, Y1, -.6, TB, VI); for (const u of [-L, -L / 3, L / 3, L]) aleta(f, u, 2.6, 17.8, Y0, Y1, 11.2, 8.5, 14, 8); }
    for (const n of ESQ) { const f = cara(n, Ac); faja(f, ch / 2 + .6, Y0, Y0 + 8.5, .4); pan(f, -21, 21, Y0 + 8.5, Y1, -.4, TV, VI); }
    const octo = (y, g) => { const p = []; CARAS.forEach((n, i) => { const f = cara(n, A), e = cara(ESQ[i], Ac); p.push(f(-L, y, g), f(L, y, g)); }); p.sort((a, b) => Math.atan2(a[2], a[0]) - Math.atan2(b[2], b[0])); for (let i = 0; i < 8; i++) tri(M, [p[i], p[(i + 1) % 8], [0, y, 0]], [[0, 0], [15, 0], [8, 15]], [0, -1, 0], M.liso(O(CON, .8)), { relieve: 0 }); };
    octo(Y0 - 1.6, 1); for (const [ns, ap, l] of [[CARAS, A, L], [ESQ, Ac, ch / 2]]) for (const n of ns) faja(cara(n, ap), l + .8, Y0 - 1.6, Y0 + .8, 1.2, TS);
    // el cuerpo de arriba: caja vidriada con dos contrafuertes calados por cara; en las esquinas quedan en V, con el caño negro en el medio
    const S = 15.4, U0 = 87, TA = vidrio(31, 29, 8, 10, 47, .22, [15]);
    for (const n of CARAS) { const f = cara(n, S); faja(f, S, U0, U0 + 8, .3); pan(f, -S, S, U0 + 8, 123.5, 0, TA, { emi: .3, relieve: 0 }); faja(f, S, 123.5, Y0 - 1.6, .4); for (const u of [-S + 1.1, S - 1.1]) aleta(f, u, 2.3, 12.5, U0, Y0 - 1.6, 11.2, 7.5, 14, 6.4); }
    for (const n of ESQ) { const f = cara(n, S * Math.SQRT2), p = f(0, 0, .8); M.prisma(p[0], p[2], 90, 126, .7, .7, NEG, null, 5); cable(M, f(0, 92, .8), f(-5, 89, 4), NEG, .7); cable(M, f(0, 92, .8), f(5, 89, 4), NEG, .7); }
    // la linterna: la franja de vidrio baja, con las cruces de la estructura adentro
    const G0 = 72, TL = M.tex(31, 15, r => { r(0, 0, 31, 15, [250, 200, 122]); r(0, 0, 31, 5, [255, 220, 152]); for (let x = 0; x < 31; x += 10) for (let i = 0; i < 10; i++) { r(x + i, 1 + i * 1.3, 1, 2, [204, 150, 84]); r(x + 9 - i, 1 + i * 1.3, 1, 2, [204, 150, 84]); } for (const x of [0, 10, 20, 30]) r(x, 0, 1, 15, [46, 34, 28]); for (const y of [0, 5, 10, 14]) r(0, y, 31, 1, [46, 34, 28]); });
    for (const n of CARAS) { const f = cara(n, S); pan(f, -S, S, G0, U0, 0, TL, { emi: 1.05, relieve: 0 }); pan(f, -S - .6, S + .6, G0 - 1.4, G0 + .8, .6, M.liso([70, 60, 56]), { relieve: 0 }, [[0, 0], [14, 0], [0, 2], [14, 2]]); quad(M, f(-S - .6, G0 - 1.4, -3), f(S + .6, G0 - 1.4, -3), f(-S - .6, G0 - 1.4, .6), f(S + .6, G0 - 1.4, .6), [0, -1, 0], M.liso([96, 92, 88]), { relieve: 0 }, [[0, 0], [14, 0], [0, 3], [14, 3]]); }
    // el remate: pirámide trunca de tejuelas oscuras en rombo, con verdín; la caja de persianas y la tapa rojiza
    const TT = M.tex(30, 30, r => { const q = srnd(12), K = [92, 84, 76]; for (let y = 0; y < 30; y++) for (let x = 0; x < 30; x++) { const a = (x + y) % 5 === 0 || (x - y + 60) % 5 === 0; r(x, y, 1, 1, O(K, a ? .62 : .92 + ((x * 7 + y * 3) % 5) * .05)); } for (let i = 0; i < 16; i++) { const x = q() * 30, y = q() * 16; for (let j = 0; j < 5 + q() * 9; j++) if (q() < .75) r(x + j * .12, y + j, 1, 1, [86, 122, 104]); } }), TP = M.tex(16, 6, r => { for (let y = 0; y < 6; y++) r(0, y, 16, 1, y % 2 ? [44, 34, 32] : [92, 66, 56]); }), COB = M.tex(16, 8, r => { const q = srnd(4), k = [186, 84, 48]; r(0, 0, 16, 8, k); for (let i = 0; i < 40; i++) r(q() * 16, q() * 8, 2, 1, O(k, .78 + q() * .44)); });
    const tronco = (a0, y0, a1, y1, T) => { for (const n of CARAS) { const f = cara(n, 0), i = (y1 - y0), g = Math.hypot(i, a1 - a0), ny = -(a1 - a0) / g, nh = i / g, N8 = 6; for (let j = 0; j < N8; j++) { const t0 = j / N8, t1 = (j + 1) / N8, r0 = a0 + (a1 - a0) * t0, r1 = a0 + (a1 - a0) * t1, Y = t => y0 + i * t; quad(M, f(-r0, Y(t0), r0), f(r0, Y(t0), r0), f(-r1, Y(t1), r1), f(r1, Y(t1), r1), [n[0] * nh, ny, n[1] * nh], T, null, [[T.w / 2 * (1 - r0 / a1), T.h * t0], [T.w / 2 * (1 + r0 / a1), T.h * t0], [T.w / 2 * (1 - r1 / a1), T.h * t1], [T.w / 2 * (1 + r1 / a1), T.h * t1]]); } } };
    tronco(7.2, 45, 14, G0 - 1.2, TT); for (const n of CARAS) pan(cara(n, 7.4), -7.4, 7.4, 38.6, 45.2, 0, TP); tronco(.6, 31.5, 8.3, 39, COB);
    for (const n of ESQ) { const f = cara(n, 0), q = Math.SQRT2; cable(M, f(0, 45, 7.3 * q), f(0, G0 - 1.2, 14.1 * q), [58, 62, 58], .8); }
    // el mástil reticulado: rojo abajo y blanco arriba, con caras de verdad (se ve el lado de atrás a través)
    const TM = M.tex(6, 56, r => { for (let y = 0; y < 56; y++) { const k = y < 28 ? [206, 204, 206] : [186, 34, 40], q = y % 7; r(0, y, 1, 1, k); r(5, y, 1, 1, O(k, .7)); if (q < 6) { r(q, y, 1, 1, k); r(5 - q, y, 1, 1, O(k, .8)); } } });
    const TOPE = PUNTA + 9, N = Math.max(1, Math.round((33 - TOPE) / 48)), tr = (33 - TOPE) / N; // tramos de color; los últimos 9 px (1,1 m) son el pararrayos
    for (let i = 0; i < N; i++) { const y = 33 - i * tr, w = 4.2 - i * tr / (33 - TOPE) * 1.8, j = i % 2; for (const n of CARAS) pan(cara(n, w), -w, w, y - tr, y, 0, TM, { relieve: 0 }, [[0, 28 - j * 28], [6, 28 - j * 28], [0, 56 - j * 28], [6, 56 - j * 28]]); }
    cable(M, [-6.4, -40, 0], [-6.4, 33, 0], NEG, 1); for (const [x, y] of [[-8, 18], [-8, 25]]) M.prisma(x, -4, y - 2, y + 2, 1, 2.4, [204, 206, 212], null, 8); M.caja(-3, 4, 2, 13, -6, -4, { k: [196, 198, 204], sinSombra: 1 });
    // la barra al pie de la antena y los tensores
    const TB2 = [74, 60, 70], bi = -41, bd = 41, BY = 40.4; M.caja(bi, BY - .8, 82, 1.6, -1, 1, { k: TB2, sinSombra: 1, abajo: 1 });
    for (const [x, y2, x2] of [[bi, -53, -4], [bi, -10, -4.5], [bi + 14, 6, -5], [bd, -53, 4], [bd, -10, 4.5], [bd - 14, 6, 5]]) cable(M, [x2, y2, 0], [x, BY, 0], TB2, .75);
    { const f = cara(nL, S), g = cara(nR, S), p = f(S - 1.1, U0 + 3.6, 4.5), q = g(S - 1.1, U0 + 3.6, 4.5), pi = f(-S + 1.1, U0 + 4, 5); cable(M, [bi, BY, 0], [pi[0] < p[0] ? pi[0] : p[0], U0 + 4, pi[0] < p[0] ? pi[2] : p[2]], TB2, .8); cable(M, [bd, BY, 0], q, TB2, .8); }
    // los mástiles finos, uno por contrafuerte, agarrados con grampas
    for (const n of CARAS) { const f = cara(n, A); for (const u of [-L, -L / 3, L / 3, L]) { const p = f(u, 0, 18.8); M.prisma(p[0], p[2], Y0 - 23.5, Y0 + 39, .5, .5, [38, 32, 36], null, 5); for (const [y, g] of [[-24, 1], [-22, .9], [13, 1.6], [16.5, 1.6], [20, 1.6], [38.6, 1.6]]) M.caja(p[0] - g, Y0 + y, g * 2, .9, p[2] - 1, p[2] + 1.6, { k: [44, 36, 40], sinSombra: 1 }); } }
    // los volúmenes de hormigón manchado de adelante, en los lugares de la foto. X, Y: lugar en pantalla; z: qué tan adelante
    const bl = (X0, X1, Y, z, k2, n, ven) => { const e = 400 / (400 + z), wx = X => (152 + X) / e - 152, x = wx(X0), w = wx(X1) - x, y = OJO + (Y - OJO) / e, hh = 260; M.caja(x, y, w, hh, z, z + 14, { k: k2, tapa: 1, t: O(k2, 1.12), sinSombra: 1, f: r => { const q = srnd(n); r(x, y, w, hh, k2); for (let i = 0; i < w * hh / 18; i++) r(x + q() * w, y + q() * hh, 1 + q() * 3, 1 + q() * 2, O(k2, .88 + q() * .2)); for (let i = 0; i < w / 3; i++) r(x + q() * w, y, 1, 4 + q() * 34, O(k2, .74 + q() * .12)); r(x, y, w, 1, O(k2, 1.3)); r(x, y + 1, w, 1, O(k2, .8)); for (let b = 26; b < hh; b += 26) r(x, y + b, w, 1, O(k2, .8)); for (const [a, b] of ven || []) { r(x + w * a - 1, y + b - 1, 11, 7, O(k2, 1.15)); r(x + w * a, y + b, 9, 5, [24, 26, 34]); r(x + w * a + 4, y + b, 1, 5, [70, 66, 66]); } } }); };
    bl(-34, 21, 211, -62, [122, 96, 88], 31, [[.52, 8], [.8, 8]]); bl(20.6, 82, 202, -58, [126, 108, 98], 33); bl(22, 42, 184, -54, [130, 112, 102], 34); bl(14, 21.4, 181.5, -56, [140, 122, 110], 35); bl(5.8, 14.5, 184, -48, [84, 78, 80], 36); bl(-3.5, 5.6, 175.5, -52, [142, 122, 110], 37); bl(-8, 14, 204, -57, [128, 110, 102], 38); bl(-62, -46, 206, -30, [112, 100, 94], 39);
    M.prisma(-24, -70, 190, 262, .9, .9, [186, 192, 200], null, 6); M.prisma(-24, -70, 187.5, 190.5, 1.4, 2.3, [214, 220, 228], null, 8); M.prisma(-33, -70, 191, 262, 1, 1, [170, 174, 182], null, 6); M.caja(4, 175.4, 4, 1.8, -53, -48, { k: [150, 74, 46], sinSombra: 1 });
    for (const [x, y, r2] of [[57, 189, 2.4], [63, 190, 2], [-52, 196, 2.4]]) { M.prisma(x, -50, y + 1, y + 14, .4, .4, [120, 120, 126], null, 4); M.recorte(x - r2, y - r2, r2 * 2, r2 * 2, -51, (rr, c2) => { c2.fillStyle = '#c3c7d0'; c2.beginPath(); c2.ellipse(r2, r2, r2 * .85, r2, 0, 0, 7); c2.fill(); rr(r2 - .5, r2 - .5, 1, 1, [90, 90, 98]); }, { relieve: 0 }, .4); }
    // luces de baliza: arriba del mástil y en las puntas de la barra
    const bal = (x, y, z, f) => balizas.push(() => M.grupo(0, 0, { ver: () => enTorre && Math.sin(time * 2.4 - f) > .2 }, () => M.prisma(x * KT, z * KT, enT(y) - 1.4, enT(y) + 1, 1, 1.2, [255, 66, 46], { emi: 3, liso: 1 }, 6))); bal(0, TOPE - 1, 0, 0); bal(bi, BY - 1, 0, 1); bal(bd, BY - 1, 0, 2);
    M.prisma(0, 0, PUNTA, TOPE, .7, .7, [196, 198, 204], null, 4); chica(M, desde);
  }

  // ---------- la Ciudad: manzanas, casas bajas, plátanos pelados y algún edificio ----------
  function ciudad(M) {
    const R = srnd(77), Bx = 330, Bz = 286, calle = 40, Z0 = 520, FILAS = 5; // la Ciudad se termina en la fila 5; de ahí al pie de los cerros, arboleda y llanura
    const manz = [0, 1, 2].map(n => M.tex(146, 124, r => { const q = srnd(n + 50); r(0, 0, 146, 124, [66, 64, 58]); for (let i = 0; i < 900; i++) r(q() * 146, q() * 124, 1 + q() * 5, 1 + q() * 2, q() < .5 ? [58, 66, 50] : O([84, 78, 70], .8 + q() * .4)); }));
    const charco = (r, x, y) => r(x, y, 1, 1, mez([255, 178, 96], [120, 92, 80], .35)), K = [58, 60, 72]; // asfalto mojado
    const cal = M.tex(256, 20, r => { const q = srnd(9); r(0, 0, 256, 20, K); for (let i = 0; i < 200; i++) r(q() * 256, q() * 20, 3 + q() * 9, 1, O(K, .8 + q() * .5)); r(0, 6, 256, 1, [86, 88, 100]); r(0, 13, 256, 1, [86, 88, 100]); for (let x = 16; x < 256; x += 32) for (let y = 0; y < 20; y++) for (let a = -13; a <= 13; a++) { const d = Math.hypot(a, (y - 3) * 1.3) / 13; if (d < 1 && (d < .45 || (a + y) % 2 === 0)) r(x + a, y, 1, 1, mez([255, 178, 96], [110, 88, 84], d)); } });
    const calV = M.tex(20, 256, r => { const q = srnd(19); r(0, 0, 20, 256, K); for (let i = 0; i < 200; i++) r(q() * 20, q() * 256, 1, 3 + q() * 9, O(K, .8 + q() * .5)); for (let y = 0; y < 256; y++) if (q() < .5) charco(r, 13 + q() * 3, y); });
    const fach = Array.from({ length: 10 }, (_, n) => M.tex(34, 16, r => { const q = srnd(n * 5 + 2), k = [[172, 156, 134], [146, 118, 96], [184, 176, 162], [124, 130, 136], [164, 132, 104]][n % 5]; r(0, 0, 34, 16, k); for (let i = 0; i < 30; i++) r(q() * 34, q() * 16, 2, 1, O(k, .88 + q() * .2)); r(0, 0, 34, 1, O(k, 1.2)); r(0, 13, 34, 3, O(k, .72)); if (n < 5) { for (const x of [4, 22]) { r(x, 4, 7, 6, [36, 40, 52]); r(x, 10, 7, 1, O(k, 1.25)); r(x + 3, 4, 1, 6, O(k, .7)); } r(14, 5, 5, 11, [70, 50, 40]); } else { r(3, 5, 5, 11, [70, 50, 40]); r(12, 4, 9, 6, [36, 40, 52]); r(12, 6, 9, 1, O(k, .6)); r(24, 4, 8, 12, [92, 88, 86]); for (let y = 5; y < 16; y += 2) r(24, y, 8, 1, [70, 66, 66]); } }));
    const lado = M.tex(16, 16, r => { r(0, 0, 16, 16, [128, 116, 104]); r(5, 4, 5, 5, [40, 44, 54]); }), techo = [[134, 78, 58], [108, 62, 50], [112, 114, 122], [92, 90, 92], [126, 120, 112]].map((k, n) => M.tex(34, 20, r => { const q = srnd(n + 3); r(0, 0, 34, 20, k); if (n < 2) for (let y = 0; y < 20; y += 3) for (let x = (y / 3 % 2) * 2; x < 34; x += 4) { r(x, y, 1, 3, O(k, .72)); r(x, y + 2, 4, 1, O(k, .8)); } else if (n === 2) for (let x = 0; x < 34; x += 3) r(x, 0, 1, 20, O(k, .8)); for (let i = 0; i < 40; i++) r(q() * 34, q() * 20, 1 + q() * 4, 1, O(k, .84 + q() * .34)); }));
    /** Un árbol con copa: racimos de hojas en tres tonos, más claros arriba, sobre el tronco. */
    const copa = (n, w, h, k, alto) => M.tex(w, h, r => { const q = srnd(n * 13 + 5); r(w / 2 - 1, h * .6, 2, h * .4, [58, 46, 40]); const B = Array.from({ length: 13 }, () => { const t = q(), a = q() * 2 - 1, y = h * (.14 + t * .56); return [w / 2 + a * w * (alto ? .2 : .32) * Math.sin(.5 + t * 2), y, w * (alto ? .15 : .17) + q() * w * .07]; }).sort((a, b) => b[1] - a[1]); for (const [x, y, d] of B) for (let j = -d; j <= d; j++) for (let i = -d; i <= d; i++) { const e = Math.hypot(i, j) / d; if (e > 1 || e > .75 && q() < .45) continue; const l = -j / d * .5 - i / d * .2 + (q() - .5) * .5; r(x + i, y + j, 1, 1, O(k, l > .32 ? 1.45 : l > -.1 ? 1 : .66)); } });
    const arb = [...[[62, 78, 52], [74, 82, 50], [52, 70, 54], [86, 78, 50]].map((k, n) => copa(n, 28, 28, k)), ...[[46, 62, 48], [52, 66, 46]].map((k, n) => copa(n + 7, 22, 38, k, 1))]; // carolinos, moreras y eucaliptos
    const pelado = [0, 1, 2].map(n => M.tex(26, 30, r => { const q = srnd(n * 9 + 1), rama = (x, y, a, l, g) => { if (l < 2) return; const x2 = x + Math.cos(a) * l, y2 = y + Math.sin(a) * l; for (let i = 0; i <= l; i++) r(x + (x2 - x) * i / l | 0, y + (y2 - y) * i / l | 0, g, 1, i % 3 ? [104, 82, 72] : [128, 104, 90]); for (let i = 0; i < 3; i++) rama(x2, y2, a + (q() - .5) * 1.7, l * (.55 + q() * .22), 1); }; rama(13, 30, -1.57, 10, 2); })); // plátanos en invierno
    const luzT = M.liso([255, 188, 108]), luzB = M.liso([255, 214, 150]), luzF = M.liso([170, 200, 255]), ven = [[], [], [], [], [], []];
    const planta = (x, z, g = 1) => { const T = R() < .24 ? pelado[R() * 3 | 0] : arb[R() * 6 | 0], w = T.w * 1.25 * g, h = T.h * 1.25 * g; M.panel([x - w / 2, SUELO - h, z], [w, 0, 0], [0, h, 0], [-.3, -.5, -.8], T, { relieve: 0 }); };
    const casa = (x, z, w, h, d) => { const T = fach[R() * 10 | 0], y = SUELO - h; M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, null); for (const [X, n, u] of [[x, -1, [0, 0, -d]], [x + w, 1, [0, 0, d]]]) M.panel([X, y, n < 0 ? z + d : z], u, [0, h, 0], [n, 0, 0], lado); if (R() < .5) { const c = 6 + R() * 4, t = techo[R() * 3 | 0]; M.panel([x - 2, y, z - 2], [w + 4, 0, 0], [0, -c, d / 2 + 2], [0, -.9, -.44], t); M.panel([x - 2, y - c, z + d / 2], [w + 4, 0, 0], [0, c, d / 2 + 2], [0, -.9, .44], t); } else { M.panel([x, y, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], techo[2 + R() * 3 | 0]); if (R() < .4) M.caja(x + w * .6, y - 6, 6, 6, z + 8, z + 14, { k: [120, 124, 130], tapa: 1, sinSombra: 1 }); }
      const fz = (400 + z) / 400; for (const a of [.12, .65]) if (R() < .5) ven[R() * 6 | 0].push([x + w * a, y + h * .25, Math.max(w * .2, fz * 1.1), Math.max(h * .38, fz * 1.1), z - 1, R() < .82 ? luzB : luzF]); };
    /** Un edificio de departamentos con balcones corridos, como los de adelante en la foto. */
    const edificio = (x, z, w, h, d, k, n) => { const y = SUELO - h, q = srnd(n), T = M.tex(w, h, r => { r(0, 0, w, h, k); for (let i = 0; i < w * h / 30; i++) r(q() * w, q() * h, 2, 1, O(k, .9 + q() * .16)); for (let i = 0; i < w / 5; i++) r(q() * w, 0, 1, 6 + q() * 30, O(k, .84)); for (let y2 = 8; y2 < h - 8; y2 += 14) { r(0, y2 + 9, w, 2, O(k, 1.16)); r(0, y2 + 11, w, 1, O(k, .55)); for (let x2 = 5; x2 < w - 8; x2 += 13) { r(x2, y2, 8, 9, [36, 42, 54]); r(x2 + 4, y2, 1, 9, O(k, .8)); r(x2 + 1, y2 + 1, 1, 6, [70, 80, 100]); } } });
      M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T); for (const [X, s, u] of [[x, -1, [0, 0, -d]], [x + w, 1, [0, 0, d]]]) M.panel([X, y, s < 0 ? z + d : z], u, [0, h, 0], [s, 0, 0], T, null, [0, 0, Math.min(w, d), h]); M.panel([x, y, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], techo[3]);
      for (let y2 = 8; y2 < h - 8; y2 += 14) M.caja(x + w * .3, y + y2 + 5, w * .66, 5, z - 7, z, { k: O(k, 1.12), t: O(k, .7), tapa: 1, sinSombra: 1 }); // los balcones
      M.caja(x + w * .3, y - 12, 18, 12, z + 8, z + 24, { k: O(k, .86), t: O(k, .7), tapa: 1, sinSombra: 1 }); M.prisma(x + w * .75, z + 14, y - 11, y, 6, 6, [120, 128, 140], null, 8); M.prisma(x + w * .2, z + 10, y - 22, y, .8, .8, [90, 90, 100], null, 4);
      for (let y2 = 8; y2 < h - 8; y2 += 14) for (let x2 = 5; x2 < w - 8; x2 += 13) if (q() < .34) ven[q() * 6 | 0].push([x + x2, y + y2, 8, 5, z - 1, q() < .8 ? luzB : luzF]); };
    // el suelo de la llanura: jarilla, tierra y potreros, cada vez más apagados hacia los cerros
    const llano = M.tex(200, 120, r => { const q = srnd(88); r(0, 0, 200, 120, [62, 62, 54]); for (let i = 0; i < 46; i++) r(q() * 200, q() * 120, 16 + q() * 50, 2 + q() * 7, [[54, 60, 48], [72, 68, 58], [58, 54, 50], [48, 58, 46]][q() * 4 | 0]); for (let i = 0; i < 1300; i++) r(q() * 200, q() * 120, 1 + q() * 3, 1, q() < .6 ? [44, 52, 42] : [80, 76, 66]); });
    for (let x = -7000; x < 7000; x += 2000) for (let z = -600; z < 9000; z += 1200) M.panel([x, SUELO + 1, z + 1200], [2000, 0, 0], [0, 0, -1200], [0, -1, 0], llano, { relieve: 0 });
    const altos = { '-2,0': 1, '1,0': 1, '-3,1': 1, '0,1': 1 };
    for (let j = 0; j < FILAS; j++) { const z = Z0 + j * Bz, mitad = 420 + (400 + z) * .92, i0 = Math.floor(-mitad * 1.15 / Bx), i1 = Math.ceil(mitad * .7 / Bx), densa = [.95, .85, .7, .5, .3][j]; for (let x = i0 * Bx; x < i1 * Bx; x += 512) M.panel([x, SUELO, z + Bz], [512, 0, 0], [0, 0, -calle], [0, -1, 0], cal, { relieve: 0 });
      for (let i = i0; i < i1; i++) { const x = i * Bx, w = Bx - calle, d = Bz - calle; M.panel([x, SUELO - .5, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], manz[(i * 7 + j * 3 & 255) % 3], { relieve: 0 }); M.panel([x + w, SUELO, z + d], [calle, 0, 0], [0, 0, -d], [0, -1, 0], calV, { relieve: 0 });
        const alto = altos[i + ',' + j]; if (alto) for (let q = 0; q < 2; q++) { const w2 = 84 + R() * 46 | 0; edificio(x + 8 + q * 146, z + 6 + R() * 30, w2, (j ? 74 : 54) + R() * 50 | 0, 70, [[166, 154, 138], [146, 142, 138], [172, 160, 146], [138, 122, 108]][R() * 4 | 0], i * 31 + j * 7 + q + 900); }
        else if (R() < densa) for (const [zz, n] of [[z + 4, 7], [z + d - 40, 7], [z + d * .45, 4]]) for (let q = 0; q < n; q++) { if (R() > densa) continue; const cw = w / n; casa(x + q * cw + R() * 5, zz + R() * 8, cw - 8 - R() * 8, 13 + R() * 6 + (R() < .1 ? 12 : 0), 28 + R() * 8); }
        for (let q = 0; q < 10; q++) planta(x + 6 + q * w / 10 + R() * 12, z - 6 - R() * 8, .8 + R() * .5); for (let q = 0; q < 16 + j * 9; q++) planta(x + R() * w, z + 34 + R() * (d - 40), .8 + R() * .6);
        const fz = (400 + z) / 400, l = Math.max(2.4, fz * 1.15); for (let q = 0; q < 5; q++) if (R() > .2 + j * .1) M.panel([x + 32 + q * 64, SUELO - 26, z + Bz - 30], [l, 0, 0], [0, l, 0], [0, 0, -1], luzT, { emi: 1.5, liso: 1 }, [0, 0, 2, 2]); for (let q = 0; q < 4; q++) M.panel([x + w + 8, SUELO - 26, z + 30 + q * 64], [l * .9, 0, 0], [0, l * .9, 0], [0, 0, -1], luzT, { emi: 1.3, liso: 1 }, [0, 0, 2, 2]); } }
    // la arboleda ancha que cierra la Ciudad y, más allá, la llanura: matas bajas y alguna casa suelta
    for (let j = 0; j < 13; j++) { const bosque = j < 7, z = Z0 + FILAS * Bz + (bosque ? j * 130 : 780 + (j - 6) * 420), s = 400 / (400 + z), h = 12, T = M.tex(900, h, r => { const q = srnd(j + 300); let x = 0; while (x < 900) { const t = q(); if (t < (bosque ? .05 : .03)) { const w = 3 + q() * 4 | 0; r(x, h - 3, w, 3, [128, 114, 100]); r(x, h - 4, w, 1, [116, 76, 62]); x += w; } else if (!bosque && t < .7) { r(x, h - 1 - (q() < .4), 2 + q() * 6, 2, O([46, 50, 44], .8 + q() * .5)); x += 3 + q() * 8 | 0; } else { const w = 3 + q() * (bosque ? 6 : 4) | 0, b = (bosque ? 5 : 2) + q() * (bosque ? 5 : 2), k = O([[50, 62, 48], [40, 54, 46], [66, 62, 50], [44, 58, 42]][q() * 4 | 0], .8 + q() * .4); for (let a = 0; a < w; a++) { const c = b * (.55 + .45 * Math.sin((a + .5) / w * Math.PI)); r(x + a, h - c, 1, c, O(k, .72)); r(x + a, h - c, 1, Math.max(1, c * .4), k); if (q() < .4) r(x + a, h - c, 1, 1, O(k, 1.4)); } x += Math.max(1, w - 1); } } }); M.panel([-460 / s, SUELO - (h - 1) / s, z], [900 / s, 0, 0], [0, h / s, 0], [0, -.4, -.9], T, { relieve: 0 });
      for (let q = 0; q < (bosque ? 26 : 12); q++) M.panel([(-440 + R() * 860) / s, SUELO - (2 + R() * 3) / s, z - 6], [1.1 / s, 0, 0], [0, 1.1 / s, 0], [0, 0, -1], R() < .8 ? luzT : luzF, { emi: 1.1, liso: 1 }, [0, 0, 2, 2]); }
    ven.forEach((L, n) => M.grupo(0, 0, { ver: () => Math.sin(time * 6.283 / C.parpadeo + n * 2.1) + Math.sin(time * .083 + n * 4) * .6 > -.75 }, () => { for (const [x, y, w, h, z, T] of L) M.panel([x, y, z], [w, 0, 0], [0, h, 0], [0, 0, -1], T, { emi: 1.05, liso: 1 }, [0, 0, 4, 4]); }));
    // las torres de radio de la foto
    for (const [x, z, h] of [[-560, 1500, 330], [-505, 1540, 290], [860, 1300, 300]]) { for (let y = 0; y < h; y += 40) M.panel([x, SUELO - y - 40, z], [13, 0, 0], [0, 40, 0], [0, 0, -1], M.torreT ||= M.tex(10, 40, r => { for (let a = 0; a < 40; a++) { const k = a < 20 ? [190, 60, 48] : [214, 212, 208]; r(0, a, 2, 1, k); r(8, a, 2, 1, k); r(1 + (a % 10) * .8 | 0, a, 1, 1, k); r(8 - (a % 10) * .8 | 0, a, 1, 1, k); } }), { relieve: 0 }); M.grupo(0, 0, { ver: () => Math.sin(time * 1.9 + x) > .1 }, () => M.panel([x + 2, SUELO - h - 6, z], [8, 0, 0], [0, 8, 0], [0, 0, -1], M.liso([255, 60, 40]), { emi: 2.2, liso: 1 }, [0, 0, 3, 3])); }
  }

  // ---------- la ventana de Josefa en el 7 (a la escala del juego: 28 px por metro) ----------
  const VX = SX, VZ = 40, VP = 187; // la ventana prendida empieza en VX; VZ: la pared; VP: el piso de adentro
  function ventana(M) {
    const x0 = VX - 150, x1 = VX + 330, y0 = -260, y1 = 420, P = 122, k = O(CON, .86), hu = []; // un paño cada P px y una ventana en cada uno
    const HP = [-98, 84, 266], paneles = [-1, 0, 1, 2];
    const T = M.tex(P, 182, (r, c) => { const q = srnd(61); r(0, 0, P, 182, k); for (let i = 0; i < 1300; i++) r(q() * P, q() * 182, 1 + q() * 2, 1 + q() * 3, O(k, .9 + q() * .16)); for (let i = 0; i < 26; i++) r(q() * P, 0, 1, 30 + q() * 120, O(k, .86)); for (let y = 0; y < 182; y += 26) r(0, y, P, 1, O(k, .8)); r(18, 118, 86, 5, O(k, .74)); });
    for (const i of paneles) for (const y of HP) { const X = VX - 34 + i * P, wx = 34, wy = 14, ww = 54, wh = 92; for (const [a, b, w, h] of [[0, 0, P, wy], [0, wy, wx, wh], [wx + ww, wy, P - wx - ww, wh], [0, wy + wh, P, 182 - wy - wh]]) M.panel([X + a, y + b, VZ], [w, 0, 0], [0, h, 0], [0, 0, -1], T, { relieve: .7 }, [a, b, w, h]);
      const wX = X + wx, wY = y + wy, luz = i === 0 && y === 84, k2 = [92, 84, 80]; M.plano([wX, wY, VZ], [0, 0, 9], [0, wh, 0], [1, 0, 0], O(k, .8)); M.plano([wX + ww, wY, VZ + 9], [0, 0, -9], [0, wh, 0], [-1, 0, 0], O(k, .8)); M.plano([wX, wY, VZ], [ww, 0, 0], [0, 0, 9], [0, 1, 0], O(k, .7));
      M.caja(wX - 4, wY + wh, ww + 8, 4, VZ - 7, VZ + 9, { k: O(k, 1.06), t: O(CON, 1.05), tapa: 1, sinSombra: 1 }); for (const a of [0, ww / 2 - 1.5, ww - 3]) M.caja(wX + a, wY, 3, wh, VZ + 7, VZ + 10, { k: k2, sinSombra: 1 }); for (const b of [0, 30, wh - 3]) M.caja(wX, wY + b, ww, 3, VZ + 7, VZ + 10, { k: k2, sinSombra: 1, tapa: 1 });
      if (!luz) M.panel([wX, wY, VZ + 11], [ww, 0, 0], [0, wh, 0], [0, 0, -1], M.tex(ww, wh, r => { const q = srnd(i * 7 + y); r(0, 0, ww, wh, [24, 30, 46]); const p = q() * wh * .7 | 0; for (let a = 0; a < p; a += 4) { r(0, a, ww, 3, [96, 92, 90]); r(0, a + 3, ww, 1, [52, 50, 54]); } for (let a = 0; a < 22; a++) r(8 + a, p + 24 - a * .6, 2, 1, [70, 86, 120]); }), { relieve: 0, emi: .1 }); }
    // pilastras, cornisas por piso, un equipo de aire y cables
    for (const i of [-1, 0, 1, 2, 3]) { const X = VX - 34 + i * P; for (const a of [-9, -2.5, 4]) M.caja(X + a, y0, 5, y1 - y0, VZ - (a === -2.5 ? 12 : 8), VZ, { k: O(CON, .92), sinSombra: 1 }); }
    for (const y of [84 + 128, 84 - 54, 84 - 236]) { M.caja(x0 - 14, y, x1 - x0 + 60, 5, VZ - 16, VZ, { k: O(CON, .9), t: O(CON, 1.05), tapa: 1, abajo: 1, sinSombra: 1 }); M.caja(x0 - 14, y + 5, x1 - x0 + 60, 3, VZ - 11, VZ, { k: O(CON, .74), abajo: 1, sinSombra: 1 }); }
    { const X = VX + P + 2, Y = 84 + 106; M.caja(X, Y, 30, 20, VZ - 15, VZ, { k: [186, 188, 190], t: [150, 152, 156], tapa: 1, sinSombra: 1, f: (r, c) => { r(X, Y, 30, 20, [186, 188, 190]); c.fillStyle = 'rgb(60,62,70)'; c.beginPath(); c.arc(X + 11, Y + 10, 8, 0, 7); c.fill(); for (let a = 0; a < 16; a += 3) r(X + 3, Y + 2 + a, 16, 1, [150, 152, 156]); r(X + 22, Y + 4, 6, 1, [120, 122, 126]); } }); M.prisma(X - 4, VZ - 3, Y + 10, y1, 1, 1, [60, 60, 66], null, 5); }
    M.lateral(x0 - 6, y0, y1, VZ, VZ + 300, -1, O(CON, .7));
    // la pieza prendida: pared empapelada, ropero, estante, velador y la cortina
    { const X = VX - 30, w = 118, z = VZ + 92, Y = 84; M.panel([X, Y, z], [w, 0, 0], [0, 106, 0], [0, 0, -1], M.tex(w, 106, (r, c) => { const q = srnd(4), kP = [176, 128, 104]; r(0, 0, w, 106, kP); for (let y = 0; y < 106; y += 9) for (let x = (y / 9 % 2) * 6; x < w; x += 12) { r(x, y, 2, 3, [204, 152, 122]); r(x - 1, y + 1, 4, 1, [204, 152, 122]); } r(0, 100, w, 6, [92, 58, 38]); r(8, 26, 30, 80, [104, 66, 42]); r(22, 26, 1, 68, [60, 38, 26]); r(8, 26, 30, 2, [138, 92, 60]); r(76, 30, 24, 18, [70, 46, 34]); r(78, 32, 20, 14, [120, 150, 170]); r(78, 40, 20, 6, [84, 104, 80]); r(66, 62, 40, 3, [116, 78, 50]); for (let x = 68; x < 102; x += 4) r(x, 52 + q() * 3, 3, 10, [[150, 60, 56], [70, 96, 140], [200, 176, 110], [80, 120, 84]][q() * 4 | 0]); }), { emi: .3 });
      M.lateral(X, Y, Y + 106, VZ + 9, z, 1, [150, 106, 88], { emi: .16 }); M.lateral(X + w, Y, Y + 106, VZ + 9, z, -1, [150, 106, 88], { emi: .16 }); M.plano([X, 190, z], [w, 0, 0], [0, 0, VZ + 9 - z], [0, -1, 0], [142, 96, 62], { emi: .2 }); M.plano([X, Y, VZ + 9], [w, 0, 0], [0, 0, z - VZ - 9], [0, 1, 0], [196, 170, 146], { emi: .2 });
      M.prisma(VX + 45, VZ + 40, 146, 190, .8, .8, [110, 84, 52], null, 5); M.prisma(VX + 45, VZ + 40, 132, 146, 4, 8, [255, 214, 140], { emi: 1.5, liso: 1 }, 10);
      for (const [a, g] of [[1, 1], [46, 1]]) for (let i = 0; i < 4; i++) M.panel([VX + a + i * 2, 98, VZ + 13 + (i % 2) * 2], [2, 0, (i % 2 ? -1 : 1) * 2], [0, 92, 0], [i % 2 ? .5 : -.5, 0, -.86], M.liso(O([170, 60, 58], i % 2 ? 1 : .74)), { emi: .16 }, [0, 0, 2, 16]); }
  }

  D25.mundos.portada = { modela(M) {
    M.cuarto(null);
    const TI = SIERRAS.map(i => sierra(M, i)), NB = { liso: 1, emi: C.sierra }; if (TI[0]) lejano(M, TI[0], C.sierraX, 8400, 143, NB); if (TI[1]) lejano(M, TI[1], C.sierraX * .5, 6600, 145, { liso: 1, emi: C.sierra * .9 });
    // las nubes: cúmulos armados con ruido, distintos cada vez. Son paneles, así que se corren de a fracciones de píxel y no a saltos
    { const R = srnd(1 + (Math.random() * 1e6 | 0)), Zn = 8800, e = 400 / (400 + Zn); nubes = Array.from({ length: C.nubes }, (_, i) => { const w = 80 + R() * 150 | 0, cv = cumulo(w, 13 + R() * 17 | 0, R), T = M.tex(cv.width, cv.height, (r, c) => c.drawImage(cv, 0, 0)), q = { cv, x: (i + R() * .7) * 1000 / C.nubes, y: 2 + R() * 46, v: 3.4 + R() * 3.2, z: Zn - i * 9, en: 0 };
      M.grupo(0, 0, { dx: () => (q.en = ((q.x + time * q.v) % 1000) - 640) / e }, () => M.panel([0, OJO + (q.y - OJO) / e, q.z], [cv.width / e, 0, 0], [0, cv.height / e, 0], [0, 0, -1], T, { liso: 1, emi: C.nubeLuz })); return q; }); }
    M.grupo(0, 0, { ver: () => enTorre }, () => torre(M)); balizas.splice(0).forEach(f => f()); ciudad(M); M.grupo(0, 0, { ver: () => !enTorre }, () => ventana(M));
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
    // la nube que pasa delante de la luna también le tapa el resplandor
    const cx = W / 2 + D25.x0, e = 400 / 9200; emi.globalCompositeOperation = 'destination-out'; for (const q of nubes) emi.drawImage(q.cv, Math.round(cx + q.en - (D25.ox + cx) * e), q.y); emi.globalCompositeOperation = 'source-over';
    D25.fondoC = fC; }

  // ---------- las dos zonas de este mundo ----------
  const autos = Array.from({ length: 7 }, (_, i) => { const R = srnd(i + 70); R(); return { j: 1 + i % 5, x: R() * 2600, v: (i % 2 ? 1 : -1) * (46 + R() * 40) }; }), mira = () => Math.sin(time * .13) * C.vaiven + Math.sin(time * .047 + 1) * C.vaiven * .5 + PORT.mx * C.puntero;
  const base = { mundo: 'portada', x0: -1e6, x1: 1e6, exterior: 1, ojo: OJO, techo: -900, feet: SUELO, foco: mira, suave: 1.1 };
  const temblor = () => .86 + .14 * Math.sin(time * 2.3) * Math.sin(time * 5.1);
  D25.zonas.portada = { ...base, base: () => 0,
    get aj() { return { ambiente: [.125, .15, .25], cielo: [.05, .07, .13], fondo: 9000, niebla: [.0001, 700, 120, .00016], nieblaLejos: 3600, nieblaColor: [.085, .115, .205], lunaDir: [-60, 48, 40], lunaColor: [.62, .72, 1], exposicion: 1.75, brillos: 1.5, lluvia: C.lluvia, viento: C.viento }; },
    luces: () => { const f = temblor(), p = Math.sin(time * 2.4) > .2 ? 1 : 0; return [[1, enT(85), -10, 78, 2.3 * f, 1.45 * f, .62 * f, .9], [-27, enT(240), -44, 90, 1.25, .82, .46, .5], [31, enT(240), -52, 90, 1.25, .82, .46, .5], [0, enT(PUNTA), -4, 40, 2 * p, .3 * p, .2 * p, .9], [-250, SUELO - 40, 690, 330, 2.1, 1.15, .45, .7], [-560, SUELO - 40, 900, 420, 2.1, 1.15, .45, .7], [230, SUELO - 40, 760, 360, 2.1, 1.15, .45, .7], [-120, SUELO - 40, 1160, 430, 1.9, 1.05, .42, .7]]; },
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
    enTorre = n === 'torre'; if (enTorre) { D25.ox = -(W - C.torre); D25.oy = -C.cielo; if (otra === 'ventana' || otra === 'hall') { D25.ox += (W * .5 - C.torre) * e; D25.oy += 150 * e; D25.oz = 130 * e; } else if (otra) { D25.ox -= 260 * e; D25.oy -= 26 * e; D25.oz = 1500 * e; } }
    else { D25.ox = VX + 27 - W * .7; D25.oy = -10 + (otra === 'hall' ? 190 : -190) * e; D25.oz = -60 * e; }
    cielo(); if (n === 'ventana') { // Josefa mira la Ciudad: su sprite, parado en la pieza
      const z = VZ + 26 - D25.oz, f = 'josefa_quieto_' + (Math.floor(time * 5) % 6), q = FR[f]; d25Atras(z, m => { drawLit(col, f, Math.round(VX - 9 - D25.ox + m + Math.sin(time * .4) * 1.5), Math.round(VP - D25.oy - q.h), true, 0, { noEmi: true }); }); }
    d25Cierra(false); return true; }
  function valle(n, cam) { D25.fijo = n === 'finca' ? () => (P.x + 22 - W / 2) * .22 : mira; const c0 = camX, on = C2.on, hid = P.hidden; camX = cam; C2.on = n === 'pista'; if (n === 'pista') P.hidden = true; let ok = false;
    try { const Z = D25.zonas.valle; if (d25Abre(Z, cam)) { Z.cielo(cam); if (n === 'pista') drawPlane(); else { OCC.on = true; OCC.t = time; drawChars(); OCC.on = false; } drawLightsDynamic(); drawParts(); d25Cierra(false); ok = true; } } finally { camX = c0; C2.on = on; P.hidden = hid; } return ok; }
  function hall(e) { const Z = zHall ||= Object.assign(Object.create(D25.zonas.PB), { luces: () => { const f = Math.sin(time * 13) * Math.sin(time * 2.9) > .55 ? .25 : 1, v = .85 + .15 * Math.sin(time * 1.3); return [[580, 140, K25.ZF - 14, 170, .3 * v, 1.5 * v, .7 * v, .8], [580, 92, K25.ZF - 30, 190, 1.5 * f, 1.25 * f, .8 * f, .7], [330, 120, K25.ZF - 20, 210, .5, .62, 1, .3], [86, 110, K25.ZF + 22, 120, .5, .6, 1, .3]]; } }), g = { zona: C3.zona, on: C3.on, mon: MON.on, st: MON.st, cx: camX }; C3.zona = 'PB'; C3.on = true; MON.on = true; MON.st = 'espera'; const cam = Z.base() + 580 - W * .7; camX = cam; let ok = false;
    try { if (d25Abre(Z, cam)) { D25.oz = -150 * e; d25Atras(ZF4 - D25.oz, m => { for (const [x, y] of OJOS) { const X = Math.round(558 + 4880 + x - D25.ox - 4880 + m), a = Math.sin(time * .9 + x) > -.93 ? 1 : 0; col.fillStyle = rgb(150, 255, 180, a); col.fillRect(X, 112 + y, 2, 2); glowDot(emi, X, 112 + y, 5, [80, 255, 140], .3 * a); } }); d25Cierra(false); ok = true; } } finally { C3.zona = g.zona; C3.on = g.on; MON.on = g.mon; MON.st = g.st; camX = g.cx; } return ok; }
  const OJOS = [[10, 12], [33, 9], [26, 20], [8, 31], [37, 34], [12, 50]], ZF4 = K25.ZF + 4; let zHall = null;
  /** La ráfaga de lluvia y nube que tapa el cambio de escena. */
function rafaga(a, dir) { if (a <= 0) return; const R = srnd(3), g = col.createLinearGradient(0, 0, 0, H), k = Math.min(1, a * 1.4); g.addColorStop(0, rgb(20, 27, 50, k)); g.addColorStop(.6, rgb(46, 58, 92, k)); g.addColorStop(1, rgb(70, 82, 116, k)); col.fillStyle = g; col.fillRect(0, 0, W, H);
    for (let i = 0; i < 420; i++) { const cerca = i > 380, l = (cerca ? 26 : 4) + R() * (cerca ? 40 : 22), v = (cerca ? 900 : 320) + R() * 420, m = 80, x = ((R() * 3000 + time * v * dir[0]) % (W + m * 2) + W + m * 2) % (W + m * 2) - m, y = ((R() * 3000 + time * v * dir[1]) % (H + m * 2) + H + m * 2) % (H + m * 2) - m, b = a * (.2 + R() * .6); col.fillStyle = rgb(188, 202, 232, b); const h = Math.abs(dir[1]) > .5; col.fillRect(x | 0, y | 0, h ? (cerca ? 2 : 1) : l | 0, h ? l | 0 : cerca ? 2 : 1); } }
  const DIR = (a, b) => [a, b].some(q => q === 'finca' || q === 'pista') ? [.98, .1] : [.06, -1];

  /** Manda la cámara a una escena. fin: qué hacer al llegar (arrancar el capítulo). */
  function ir(a, fin, dur) { if (V.a) { if (fin) { V.fin = fin; if (V.a !== a) V.quiere = a; } else V.quiere = a === V.a ? null : a; return; } if (V.en === a) { if (fin) { V.fin = fin; llega(); } return; } Object.assign(V, { a, t: 0, dur: dur || C.viaje, fin: fin || null }); sfx('whoosh'); }
  function llega() { if (V.fin && !V.negro) V.negro = .001; }
  const real = () => performance.now() / 1000; let ult = real(); const antes = ['pb', 'valle']; let cuadros = 0;
  /** Un cuadro del menú en 2.5D. Devuelve false si hay que dibujar la portada plana. */
  window.d25Portada = () => { if (!D25.on || !SIERRAS.every(i => i.complete)) return false; const t = real(), dt = Math.min(.05, t - ult); ult = t; let ok, u = 0;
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
