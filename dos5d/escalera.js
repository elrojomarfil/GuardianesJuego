// La escalera de emergencia en 2.5D: el hueco con sus tramos de hormigón, palieres con puerta cortafuego, descansos con
// ventanita, baranda, caños y el cartel verde de cada piso. La recorren las mismas cinemáticas y la bajada del Cap. 4.
// Medidas: x desde el centro del hueco (−122 a 122); y = 72 + 100 · palier; el plano de los que bajan es z = 0.
'use strict';
{
  const { O, vario, marco, corte } = K25, TY = 72, X0 = -122, X1 = 122, ZW = 40, ZF0 = -26, DX = 77, DW = 26, DH = 48; // la puerta va corrida para que en pantalla caiga donde sale la gente
  const HO = [134, 132, 126], RV = [118, 122, 114], RB = [96, 104, 98], VE = [74, 104, 88], Ly = i => TY + 100 * i;
  const PISOS = ['7', '6', '5', '4', '3', '2', '1', 'PB'];
  const hormigon = (k, n) => (r) => { const R = srnd(n); r(0, 0, 400, 400, k); for (let i = 0; i < 260; i++) r(R() * 260, R() * 120, 1 + R() * 5, 1, O(k, .88 + R() * .22)); };
  /** Arma el hueco entero de n pisos. fijo: los números de cada palier; si no viene, van todos y se muestra el que toca. */
  function hueco(M, n, fijo) { const F0 = CFG.d25.fondo; CFG.d25.fondo = ZW; const y0 = TY - 62, y1 = Ly(n) + 12, hs = []; for (let i = 0; i <= n; i++) hs.push([DX, Ly(i) - DH, DW, DH]); for (let i = 0; i < n; i++) hs.push([-104, Ly(i) + 4, 26, 32]);
    M.cuarto(null); M.cuarto({});
    M.pared(X0, X1, y0, y1, hs, (r, c) => { const R = srnd(n * 7); r(X0, y0, 244, y1 - y0, RV);
      for (let i = 0; i < n * 60; i++) r(X0 + R() * 244, y0 + R() * (y1 - y0), 2 + R() * 9, 1, O(RV, .9 + R() * .14));
      for (let i = 0; i <= n; i++) { // zócalo pintado, que acompaña palieres, descansos y tramos
        const z = (xa, ya, xb, yb) => { const m = Math.max(1, Math.abs(xb - xa)); for (let q = 0; q <= m; q++) { const x = xa + (xb - xa) * q / m, y = ya + (yb - ya) * q / m; r(x, y - 26, 1, 27, RB); r(x, y - 27, 1, 2, VE); r(x, y - 3, 1, 3, O(RB, .7)); } };
        z(32, Ly(i), 122, Ly(i)); if (i < n) { z(-44, Ly(i) + 50, 32, Ly(i)); z(X0, Ly(i) + 50, -44, Ly(i) + 50); z(-36, Ly(i) + 50, 44, Ly(i) + 100); } }
      for (let i = 0; i < n * 3; i++) { let x = X0 + R() * 240, y = y0 + R() * (y1 - y0 - 40); for (let q = 0; q < 26; q++) { r(x, y, 1, 2, O(RV, .7)); y += 2; x += R() < .5 ? -1 : 1; } } // grietas
      for (let i = 0; i < n; i++) { const x = X0 + 8 + R() * 30, h = 20 + R() * 30; for (let q = 0; q < 26; q++) r(x + q, Ly(i) + 60, 1, h * (.4 + Math.sin(q / 26 * 3.1) * .6) + R() * 6, O(RV, .82)); } }, { relieve: .6 });
    const lado = (x, s) => M.lateral(x, y0, y1, ZF0, ZW, s, (r) => { const R = srnd(s + 5); r(0, y0, 80, y1 - y0, O(RV, .9)); for (let i = 0; i < n * 30; i++) r(R() * 66, y0 + R() * (y1 - y0), 2 + R() * 8, 1, O(RV, .8 + R() * .14)); for (let i = 0; i <= n; i++) { const y = s > 0 ? Ly(i) + 50 : Ly(i); r(0, y - 26, 80, 26, RB); r(0, y - 27, 80, 2, VE); } }); lado(X0, 1); lado(X1, -1);
    // el corte del edificio: columnas de hormigón a los costados, y las losas de los pisos que siguen hacia afuera
    for (const [x, a] of [[X0 - 14, 1], [X1, -1]]) for (let y = y0 - 14; y < y1 + 12; y += 100) { const h = Math.min(100, y1 + 12 - y); M.panel([x, y, ZF0], [14, 0, 0], [0, h, 0], [0, 0, -1], M.tex(14, h, r => corte(r, 0, 0, 14, h))); }
    M.panel([X0 - 14, y0 - 14, ZF0], [272, 0, 0], [0, 14, 0], [0, 0, -1], M.tex(272, 14, r => corte(r, 0, 0, 272, 14))); M.plano([X0, y0, ZW], [244, 0, 0], [0, 0, ZF0 - ZW], [0, 1, 0], O(HO, .8)); M.caja(X0 - 14, y1, 272, 12, ZF0, ZW, { k: O(HO, .7), f: r => corte(r, X0 - 14, y1, 272, 12), sinSombra: 1 });
    // los caños que bajan por todo el hueco y la manguera de incendio
    M.prisma(-116, 34, y0, y1, 2.4, 2.4, [130, 60, 50]); M.prisma(-110, 36, y0, y1, 1.6, 1.6, [110, 112, 116]); for (let y = y0 + 20; y < y1; y += 50) M.caja(-120, y, 14, 3, 32, ZW, { k: [70, 72, 76], sinSombra: 1, abajo: 1 });
    const losa = (xa, xb, y, q) => { M.caja(xa, y, xb - xa, 8, ZF0, ZW, { k: HO, sinSombra: 1, t: r => { hormigon(O(HO, 1.12), q + 3)(r); r(0, 63, 244, 3, O(HO, 1.3)); r(xa > 0 ? 0 : xb - xa - 3, 0, 3, 70, [196, 170, 70]); }, f: r => { r(xa, y, xb - xa, 8, HO); r(xa, y, xb - xa, 1, O(HO, 1.36)); r(xa, y + 7, xb - xa, 1, O(HO, .7)); }, abajo: 1 }); };
    const baranda = (xa, ya, xb, yb, z) => { const m = Math.round(Math.abs(xb - xa) / 8), s = Math.sign(xb - xa); for (let k = 0; k <= m; k++) { const x = xa + s * 8 * k, y = ya + (yb - ya) * k / m; M.caja(x, y - 17, 1, 17, z, z + 1, { k: [70, 74, 80], sinSombra: 1 }); if (k < m) { const dy = (yb - ya) / m; M.panel([Math.min(x, x + s * 8), s > 0 ? y - 19 : y + dy - 19, z - 1], [8.2, s * dy, 0], [0, 2.4, 0], [0, 0, -1], M.tex(8, 2, r => { r(0, 0, 8, 2, [156, 104, 62]); r(0, 0, 8, 1, [196, 140, 90]); })); M.panel([Math.min(x, x + s * 8), s > 0 ? y - 19 : y + dy - 19, z + 2], [8.2, s * dy, 0], [0, 0, -3], [0, -1, 0], M.tex(8, 3, r => r(0, 0, 8, 3, [176, 120, 74]))); } } };
    const tramo = (fx, fy, d, i) => { const Z0 = -22, Z1 = 26; for (let k = 1; k <= 9; k++) { const x = fx + d * 8 * k - 4, y = fy + 5 * k; M.caja(x, y, 8, 8, Z0, Z1, { k: HO, sinSombra: 1, abajo: 1, t: r => { const R = srnd(k + i * 9); r(0, 0, 8, 48, O(HO, 1.14)); r(d > 0 ? 6 : 0, 0, 2, 48, O(HO, 1.36)); for (let q = 0; q < 9; q++) r(R() * 7, R() * 46, 1 + R() * 2, 1 + R() * 2, O(HO, .9)); r(1, 18, 6, 12, O(HO, 1.02)); }, f: r => { r(x, y, 8, 8, O(HO, .94)); r(x, y, 8, 1, O(HO, 1.36)); r(d > 0 ? x : x + 7, y, 1, 5, O(HO, .7)); } });
        }
      const xa = Math.min(fx + d * 4, fx + d * 76), sub = d > 0 ? 1 : -1; M.panel([xa, sub > 0 ? fy + 12 : fy + 57, Z1], [72, sub * 45, 0], [0, 0, Z0 - Z1], [0, 1, 0], M.tex(72, 48, hormigon(O(HO, .7), i))); M.panel([xa, sub > 0 ? fy + 7 : fy + 52, Z0 + .5], [72, sub * 45, 0], [0, 6, 0], [0, 0, -1], M.tex(72, 6, r => r(0, 0, 72, 6, O(HO, .8))));
      baranda(fx + d * 2, fy + 2, fx + d * 82, fy + 52, 28); };
    for (let i = 0; i < n; i++) { losa(32, X1, Ly(i), i); losa(X0, -32, Ly(i) + 50, i + 20); tramo(36, Ly(i), -1, i * 2); tramo(-36, Ly(i) + 50, 1, i * 2 + 1);
      // la ventanita del descanso: marco, vidrio y la Ciudad apagada
      const wx = -104, wy = Ly(i) + 4; M.mocheta([wx, wy, 26, 32], 7, [130, 128, 120], true); M.panel([wx - 30, wy - 30, ZW + 60], [90, 0, 0], [0, 100, 0], [0, 0, -1], M.tex(90, 100, (r, c) => { const g = c.createLinearGradient(0, 0, 0, 100), R = srnd(i + 40); g.addColorStop(0, rgb(12, 16, 40)); g.addColorStop(1, rgb(40, 42, 76)); c.fillStyle = g; c.fillRect(0, 0, 90, 100); for (let q = 0; q < 26; q++) r(R() * 90, R() * 60, 1, 1, [190, 200, 235]); if (i % 3 === 0) { c.fillStyle = rgb(232, 236, 246); c.beginPath(); c.arc(52, 36, 5, 0, 7); c.fill(); } let x = 0; while (x < 90) { const w = 6 + R() * 10, h = 26 + R() * 26; r(x, 100 - h, w, h, [20, 20, 34]); r(x, 100 - h, w, 1, [44, 46, 70]); if (R() < .3) r(x + 2, 100 - h + 5, 1, 2, [230, 150, 70]); x += w; } }), { emi: .9 });
      for (const [a, b, w, h] of [[wx - 3, wy - 3, 32, 3], [wx - 3, wy, 3, 32], [wx + 26, wy, 3, 32], [wx - 4, wy + 32, 34, 3], [wx + 12, wy, 2, 32], [wx, wy + 15, 26, 1]]) M.caja(a, b, w, h, ZW - 2, ZW, { k: [84, 88, 94], abajo: 1, sinSombra: 1 }); }
    M.caja(32, Ly(n), 90, 12, ZF0, ZW, { k: HO, sinSombra: 1, t: hormigon(O(HO, 1.12), 77) }); M.plano([X0, Ly(n) + 8, ZW], [160, 0, 0], [0, 0, ZF0 - ZW], [0, -1, 0], O(HO, .8));
    { const R = srnd(3); M.caja(-60, Ly(n) - 8, 20, 16, 14, 34, { k: [150, 116, 76], tapa: 1, sinSombra: 1 }); M.prisma(-90, 20, Ly(n) - 6, Ly(n) + 8, 6, 5, [70, 90, 110], null, 10); for (let i = 0; i < 9; i++) M.caja(X0 + 10 + R() * 130, Ly(n) + 7, 5 + R() * 4, 1, -18 + R() * 50, -10 + R() * 50, { k: [176, 172, 160], sinSombra: 1, tapa: 1 }); }
    // los palieres: puerta cortafuego, cartel, número, matafuego y botón de luz
    for (let i = 0; i <= n; i++) { const y = Ly(i), K = [128, 132, 136]; M.mocheta([DX, y - DH, DW, DH], 30, [30, 30, 34], true); M.plano([DX - 6, y - DH - 6, ZW + 30], [DW + 12, 0, 0], [0, DH + 12, 0], [0, 0, -1], [6, 6, 8]);
      for (const [a, b, w, h] of [[DX - 3, y - DH - 3, DW + 6, 3], [DX - 3, y - DH, 3, DH], [DX + DW, y - DH, 3, DH]]) M.caja(a, b, w, h, ZW - 2, ZW, { k: [72, 74, 80], abajo: 1, sinSombra: 1 });
      M.grupo(DX + DW, ZW + 1, { ang: () => escAbierta(i) ? 1.95 : 0, vel: 9 }, () => { M.caja(DX, y - DH, DW, DH, ZW + 1, ZW + 3, { k: K, atras: 1, f: r => { r(DX, y - DH, DW, DH, K); r(DX, y - DH, 1, DH, O(K, 1.2)); r(DX + 4, y - DH + 7, 9, 14, [48, 58, 70]); for (let q = 0; q < 4; q++) r(DX + 4, y - DH + 9 + q * 3, 9, 1, [94, 106, 118]); r(DX, y - 3, DW, 3, O(K, .74)); }, sinSombra: 1 }); M.caja(DX + 3, y - 24, DW - 6, 2, ZW - 1, ZW + 1, { k: [196, 60, 48], sinSombra: 1 }); });
      M.caja(DX - 7, y - DH - 15, DW + 14, 10, ZW - 7, ZW - 1, { k: [200, 210, 200], f: (r, c) => { r(DX - 7, y - DH - 15, DW + 14, 10, [40, 190, 104]); r(DX - 7, y - DH - 15, DW + 14, 1, [190, 255, 214]); pt(c, 'SALIDA', DX + DW / 2 - textW('SALIDA') / 2, y - DH - 13, '#f2fff4'); }, mf: { emi: 1.5, liso: 1 }, abajo: 1, sinSombra: 1 });
      const num = t => M.recorte(38, y - 50, 34, 26, ZW - .4, (r, c) => { pt(c, 'PISO', 15 - textW('PISO') / 2, 0, rgb(176, 182, 170)); pt(c, t, 15 - textW(t, 3) / 2, 7, rgb(190, 196, 184), 3); }, { relieve: 0 }); if (fijo) num(fijo[i]); else for (const t of PISOS) M.grupo(0, 0, { ver: () => ESC.pisos[i] === t }, () => num(t));
      M.prisma(112, 34, y - 22, y - 6, 3, 3, [200, 46, 38], null, 8); M.prisma(112, 34, y - 25, y - 22, 1, 2, [40, 40, 44]); M.caja(110, y - 8, 5, 2, 31, ZW, { k: [60, 60, 64], sinSombra: 1 }); M.caja(68, y - 30, 4, 5, ZW - 1, ZW, { k: [216, 212, 200], sinSombra: 1 });
      M.prisma(80, 4, y + 8, y + 11, 6, 5, [196, 196, 184], null, 10); }
    CFG.d25.fondo = F0; }
  D25.mundos.esc1 = { modela(M) { hueco(M, 1); } };
  D25.mundos.esc5 = { modela(M) { hueco(M, 5, ['5', '4', '3', '2', '1', 'PB']); } };
  const Z = D25.zonas.escalera = { get mundo() { return ESC.n > 1 ? 'esc5' : 'esc1'; }, o: 0, base: () => 0, x0: X0, x1: X1, feet: 99999, techo: -99999, aj: { fondo: ZW, ambiente: [.12, .13, .2], cielo: [.05, .056, .095] },
    foco: () => { const p = escAt(ESC.pt).p; return (p.fx - (W / 2 | 0)) * .7; },
    ventanas: oy => Array.from({ length: ESC.n }, (_, i) => [-104, Ly(i) + 4, 26, 32]).filter(v => v[1] - oy > -60 && v[1] - oy < H + 20),
    luces: () => { const L = []; for (const [x, y, k] of Z.cel) L.push([x + D25.ox, y + D25.oy, -7, 84 * Math.min(1.4, k), .62 * k, .7 * k, .82 * k, k > 1 ? 0 : .2]); for (let i = 0; i <= ESC.n; i++) { const y = Ly(i) - 54; if (y - D25.oy > -60 && y - D25.oy < H + 50) L.push([DX + 11, y, ZW - 16, 92, .14, .78, .4, .4]); } return L; },
    /** Losas y tramos que cortan la luz: los más cercanos a la linterna primero. */
    losas: (ox, oy) => { const S = []; for (let i = 0; i <= ESC.n; i++) { const y = Ly(i); S.push([32, y + 5, X1, y + 5]); if (i < ESC.n) S.push([X0, y + 55, -32, y + 55], [32, y + 9, -40, y + 54], [-32, y + 59, 40, y + 104]); } const c = (D25.lamp ? D25.lamp[1] : H / 2) + oy; return S.sort((a, b) => Math.abs((a[1] + a[3]) / 2 - c) - Math.abs((b[1] + b[3]) / 2 - c)).slice(0, 10).map(s => [s[0] - ox, s[1] - oy, s[2] - ox, s[3] - oy]); },
    cel: [],
    dibuja() { const cx = W / 2 | 0; if (!ESC.segs) ESC.segs = escSegs(cx, TY); const p = escAt(ESC.pt).p, cam = ESC.cam = Math.max(0, Math.min(100 * (ESC.n - 1), p.fy - (TY + 50)));
      D25.cam = -cx; D25.ox = -cx; D25.oy = cam; OCC.on = true; OCC.t = time; const { luces, lamp } = escGente(cx, TY, cam); OCC.on = false; Z.cel = luces.slice(0, 4); C3.lamp = lamp || [-4000, -4000, 0];
      D25.lamp = lamp; D25.lampK = lamp ? 1 : 0; d25Cierra(false);
      if (ESC.largo) qteDibuja(lamp); else if (ESC.t > 1) { const s = QUAL.touch ? 'tocá para seguir' : 'Z para seguir'; pt(col, s, W - textW(s) - 8, H - 10, '#4a5868'); } } };
}
