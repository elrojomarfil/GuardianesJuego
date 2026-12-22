// Las piezas en primera persona en 2.5D (la casa de Tomero, los vecinos, el galpón, la cabina y las del edificio).
// Cada cosa ya estaba pintada por capas según su distancia (VOLDEPTH), con su volumen aparte. Acá se arma el cuarto como una
// caja de verdad y cada mueble se para en el piso a la distancia que le toca, con espesor: al mirar para los costados, lo de
// adelante se corre más que lo del fondo. La luz de las velas, el velador, la linterna y la luna se calcula en 3D.
'use strict';
{
  const VY = BOX.vy, D = CFG.d25.cam.dist, PZ25 = window.PZ25 = { sig: '', Z: null };
  /** Manchas sueltas de una capa: [{x, y, w, h, n, px}] por contacto de sus píxeles. */
  function pedazos(id) { const d = id.data, w = id.width, h = id.height, L = new Int32Array(w * h), S = [], out = []; for (let i = 0; i < w * h; i++) { if (L[i] || d[i * 4 + 3] < 9) continue; const q = { n: out.length + 1, x0: w, y0: h, x1: 0, y1: 0, a: 0 }; L[i] = q.n; S.push(i); while (S.length) { const k = S.pop(), x = k % w, y = k / w | 0; q.a++; if (x < q.x0) q.x0 = x; if (x > q.x1) q.x1 = x; if (y < q.y0) q.y0 = y; if (y > q.y1) q.y1 = y; for (let b = -1; b <= 1; b++) for (let a = -1; a <= 1; a++) { const X = x + a, Y = y + b; if (X < 0 || Y < 0 || X >= w || Y >= h) continue; const j = Y * w + X; if (!L[j] && d[j * 4 + 3] > 8) { L[j] = q.n; S.push(j); } } } out.push(q); } return { L, out }; }
  function modela(M) {
    const R = ROOMDEF[UI.room], cx = W / 2, icx = W / 2 | 0, s = cx / BOX.hw, zw = D * (s - 1), piso = VY + (BOX.y1 - VY) * s, techo = VY - (VY - BOX.y0) * s, capas = new Map(), [lc, l] = mk(W, H), [ec, e] = mk(W, H);
    const [nC, nX] = mk(M.atC.width, M.atC.height); M.nmC = nC; M.cuarto(null);
    const L = d => { if (!capas.has(d)) capas.set(d, mk(W, H)); return capas.get(d)[1]; }, S = R.draw(L, e, icx), cerca = UI.room === 'piezaEspe' && espeCerca(), caja = capas.has(VOLDEPTH.pared) && S && !cerca;
    const enPiso = y => D * ((piso - VY) / (y - VY) - 1), Z0 = caja ? { .5: zw, .56: zw - 5, .64: zw - 12, .68: zw - 32, .74: zw - 40, .84: 0 } : { .56: 40, .74: 150, .84: 0 }, GR = { .56: 3, .64: 4, .68: 18, .74: 6, .84: 12 };
    const zd = d => Z0[Object.keys(Z0).reduce((a, b) => Math.abs(b - d) < Math.abs(a - d) ? b : a)];
    // hasta dónde puede ir algo sin meterse en la pared de costado, el techo o el piso
    const tope = (x0, y0, x1, y1) => { if (!caja) return 1e9; let k = BOX.hw / cx; k = Math.max(k, (cx - x0) / cx, (x1 - cx) / cx); if (y0 < BOX.y0) k = Math.max(k, (VY - y0) / (VY - techo)); return D / Math.min(1.4, k) - D - 5; };
    PZ25.cosas = []; PZ25.tope = tope;
    /** Un pedazo de pantalla (x, y, w, h) puesto a la distancia z: desde el centro se ve igual que en el dibujo. */
    const pone = (T, x, y, w, h, z, m) => { const k = (D + z) / D; M.panel([cx + (x - cx) * k, VY + (y - VY) * k, z], [w * k, 0, 0], [0, h * k, 0], [0, 0, -1], T, m); };
    const guarda = (src, nm, x, y, w, h) => { const T = M.tex(w, h, (r, c) => c.drawImage(src, -x, -y)); if (nm) { nX.save(); nX.beginPath(); nX.rect(T.x, T.y, w, h); nX.clip(); nX.drawImage(nm, T.x - x, T.y - y); nX.restore(); } return T; };
    if (!cerca) for (const d of [...capas.keys()].sort((a, b) => a - b)) { const [c, ctx] = capas.get(d), id = ctx.getImageData(0, 0, W, H), sh = d === VOLDEPTH.pared, [tc, t] = mk(W, H); t.putImageData(normalMap(id, W, H, d, sh ? { detail: .7, base: S && S.base } : { dome: 1.1, r: 2, detail: .55 }), 0, 0);
      if (sh) { const T = guarda(c, tc, 0, 0, W, H), k0 = BOX.hw / cx, N = 26, V = M.V, m = [0, 0, 1, 0], pt3 = (x, y, z, n, q) => { const k = D / (D + z), u = Math.max(.5, Math.min(W - .5, cx + (x - cx) * k)), v = Math.max(.5, Math.min(H - .5, VY + (y - VY) * k)); V.push(x, y, z, T.x + u, T.y + v, ...n, 0, q, 1, 0); };
        const tira = (A, B, n, q) => { const [a, b] = A, [c2, d2] = B; for (const p of [a, b, c2, b, d2, c2]) pt3(...p, n, q); }; // un tramo de pared: dos puntos lejos (a, b) y dos cerca
        pone(T, BOX.hw * 0 + cx - BOX.hw, BOX.y0, BOX.hw * 2, BOX.y1 - BOX.y0, zw, { relieve: 0 }); // (la pared del fondo se pinta abajo con su recorte)
        V.length -= 72; { const x0 = cx - BOX.hw * s, x1 = cx + BOX.hw * s; const Q = [[x0, techo], [x1, techo], [x0, piso], [x1, techo], [x1, piso], [x0, piso]]; for (const [x, y] of Q) pt3(x, y, zw, [0, 0, -1], 0); }
        for (let i = 0; i < N; i++) { const ka = k0 + (1.18 - k0) * i / N, kb = k0 + (1.18 - k0) * (i + 1) / N, za = D / ka - D, zb = D / kb - D, ha = cx / Math.max(1, ka), hb = cx / Math.max(1, kb);
          tira([[cx - ha, piso, za], [cx + ha, piso, za]], [[cx - hb, piso, zb], [cx + hb, piso, zb]], [0, -1, 0], .3); tira([[cx - ha, techo, za], [cx + ha, techo, za]], [[cx - hb, techo, zb], [cx + hb, techo, zb]], [0, 1, 0], 0);
          tira([[0, techo, za], [0, techo, zb]], [[0, piso, za], [0, piso, zb]], [1, 0, 0], 0); tira([[W, techo, za], [W, techo, zb]], [[W, piso, za], [W, piso, zb]], [-1, 0, 0], 0); }
        continue; }
      const { L: Lb, out } = pedazos(id), zs = {}, base = zd(d), suelo = caja && d >= .68; // los que tocan el piso, a la distancia de su pie; lo de arriba va con lo que tiene debajo
      for (const q of out) if (suelo && q.y1 > BOX.y1 && d !== .74) zs[q.n] = Math.max(-150, Math.min(zw - 24, enPiso(Math.max(q.y1 - 1, BOX.y1 + 1))));
      for (const q of out) if (zs[q.n] === undefined) { let mj = null; if (suelo && d === .84) for (const o of out) if (zs[o.n] !== undefined && o.x0 <= q.x1 && o.x1 >= q.x0 && o.y1 > q.y1 && (!mj || o.y0 < mj.y0)) mj = o; zs[q.n] = mj ? zs[mj.n] - 1 : base; }
      if (d === VOLDEPTH.arriba) for (const q of out) { const o = PZ25.cosas.find(o => o[1] <= q.x1 && o[3] >= q.x0 && Math.abs(o[2] - q.y1) < 13); if (o) zs[q.n] = o[0] - 9; } // apoyado sobre un mueble: va con él
      for (const q of out) { zs[q.n] = Math.min(zs[q.n], tope(q.x0, q.y0, q.x1 + 1, q.y1 + 1)); PZ25.cosas.push([zs[q.n], q.x0, q.y0, q.x1, q.y1]); }
      const grupos = new Map(); for (const q of out) { const z = Math.round(zs[q.n]); if (!grupos.has(z)) grupos.set(z, []); grupos.get(z).push(q); }
      for (const [z, qs] of grupos) { const x0 = Math.min(...qs.map(q => q.x0)), y0 = Math.min(...qs.map(q => q.y0)), x1 = Math.max(...qs.map(q => q.x1)) + 1, y1 = Math.max(...qs.map(q => q.y1)) + 1; let src = c, nm = tc;
        if (grupos.size > 1) { const si = new Set(qs.map(q => q.n)), corta = im => { const [a, b] = mk(W, H), g = new ImageData(new Uint8ClampedArray(im.data), W, H); for (let i = 0; i < W * H; i++) if (!si.has(Lb[i])) g.data[i * 4 + 3] = 0; b.putImageData(g, 0, 0); return a; }; src = corta(id); nm = corta(t.getImageData(0, 0, W, H)); }
        const T = guarda(src, nm, x0, y0, x1 - x0, y1 - y0), g = GR[d] || 8; for (let i = Math.ceil(g / 2.5); i >= 0; i--) { const zz = z + i * 2.5, k = (D + z) / D; M.panel([cx + (x0 - cx) * k, VY + (y0 - VY) * k, zz], [(x1 - x0) * k, 0, 0], [0, (y1 - y0) * k, 0], [0, 0, -1], T, { relieve: 0 }); } } } // el espesor: el mismo contorno repetido hacia atrás
    // lo que tiene luz propia: la ventana, la llama, el dial
    const rec = R.lit(l, e, icx); { const id = l.getImageData(0, 0, W, H), { out } = pedazos(id); if (cerca) pone(guarda(lc, null, 0, 0, W, H), 0, 0, W, H, -40, { emi: 1.15 }); else for (const q of out) { if (caja && q.y0 > BOX.y1 + 16) { // manchas en el piso: van acostadas
        const T = guarda(lc, null, q.x0, q.y0, q.x1 - q.x0 + 1, q.y1 - q.y0 + 1), n = 4, h = T.h / n, P = (u, v) => { const z = enPiso(q.y0 + v), k = (D + z) / D; M.V.push(cx + (q.x0 + u - cx) * k, piso - .6, z, T.x + u, T.y + v, 0, -1, 0, 1.15, 0, 1, 0); }; for (let i = 0; i < n; i++) { const a = i * h, b = a + h; P(0, a); P(T.w, a); P(0, b); P(T.w, a); P(T.w, b); P(0, b); } continue; } const x = q.x0, y = q.y0, w = q.x1 - x + 1, h = q.y1 - y + 1, z = !caja ? -2 : q.y1 > BOX.y1 + 8 ? Math.max(-100, enPiso((q.y0 + q.y1) / 2)) - 3 : q.a > 400 ? zw - 3 : Z0['.74'] - 6; let zz = z; if (caja && q.a < 400 && q.y1 <= BOX.y1 + 8 && (x < icx - BOX.hw || x > icx + BOX.hw || q.y1 > 132 && y > 120)) zz = Math.min(zz, D / Math.max(BOX.hw / cx, Math.abs(x + w / 2 - cx) / cx) - D - 12); { const s2 = PZ25.cosas.filter(o => o[1] <= x + w && o[3] >= x && o[2] <= y + h && o[4] >= y && q.a < 400).map(o => o[0] - 2); zz = s2.length ? Math.min(...s2) : zz; } zz = Math.min(zz, tope(x, y, x + w, y + h)); pone(guarda(lc, null, x, y, w, h), x, y, w, h, zz, { emi: 1.15 }); } }
    PZ25.ec = ec; PZ25.zw = zw; PZ25.zd = zd; PZ25.caja = caja; PZ25.cerca = cerca;
    const v = R.objs.find(o => /ventana/i.test(o.id)), mo = R.moon, r = v ? [v.dx + 4, v.y + 4, v.w - 8, v.h - 8] : mo.y > 44 ? [mo.x - 25, mo.y - 24, 50, 48] : null; PZ25.ven = caja && r && Math.abs(r[0] + r[2] / 2) < BOX.hw ? [[cx + r[0] * s, VY + (r[1] - VY) * s, r[2] * s, r[3] * s]] : [];
    Object.assign(PZ25.Z, { x0: caja ? 0 : -1e4, x1: caja ? W : 1e4, feet: caja ? piso : 9999, techo: caja ? techo : -9999, ventanas: PZ25.ven, fondoCorre: caja ? zw / (D + zw) : .8 });
  }
  D25.mundos.pieza = { modela };
  const base = VOLDEPTH; PZ25.Z = { mundo: 'pieza', base: () => 0, ojo: VY, x0: 0, x1: 480,
    foco: () => { const o = roomObjs()[UI.sel] || {}; return UI.mode === 'room' && !o.exit ? (o.dx + o.w / 2) * .16 : 0; },
    luces: () => { const R = ROOMDEF[UI.room], cx = W / 2; if (PZ25.cerca) return []; return R.vlights(W / 2 | 0).slice(0, 8).map(L => { if (L.d === .9) { const b = PZ25.cosas.filter(o => o[1] <= L.x && o[3] >= L.x && o[2] - 4 <= L.y && o[4] + 4 >= L.y).map(o => o[0]), zs = Math.min(PZ25.zw || 60, PZ25.tope ? PZ25.tope(L.x - 4, L.y, L.x + 4, L.y) : 60, ...b), k0 = (D + zs) / D, z = zs - (L.r < 100 ? 34 : 70) * k0, k = (D + z) / D, g = R.gain * (L.r < 100 ? .75 : 1.3); // la linterna: el círculo cae sobre lo que se mira
        return [cx + (L.x - cx) * k, VY + (L.y - VY) * k, z, L.r * k0 * 1.15, L.c[0] * g, L.c[1] * g, L.c[2] * g, 0]; }
      const q = PZ25.cosas.filter(o => o[1] - 2 <= L.x && o[3] + 2 >= L.x && o[2] - 14 <= L.y && o[4] >= L.y - 2).map(o => o[0]), z = Math.max(-140, (q.length ? Math.min(PZ25.zd(L.d), ...q) : PZ25.zd(L.d)) - L.z * (q.length ? 1 : 1.5)), k = (D + z) / D, g = R.gain * .62; return [cx + (L.x - cx) * k, VY + (L.y - VY) * k, z, L.r * (.4 + k * .75), L.c[0] * g, L.c[1] * g, L.c[2] * g, 0]; }); } };
  /** Dibuja la pieza de UI.room en 2.5D. Devuelve false si no se pudo (queda la 2D). */
  window.d25Pieza = function () { const R = ROOMDEF[UI.room], cx = W / 2 | 0, Z = PZ25.Z; if (UI.mode === 'pizarra') return false;
    if (PZ25.bake !== UI.bake) { PZ25.bake = UI.bake; d25Suelta(D25.mundos.pieza); }
    const m = R.moon, amb = R.amb, k = PZ25.cerca ? 0 : .8; Z.aj = { ambiente: amb.map(v => v / 255 * k), cielo: amb.map(v => v / 255 * .2), lunaDir: [m.x < 0 ? 40 : -40, 80, -150], lunaColor: [.5, .66, 1.1], brillos: 2.4, lunaVol: .0011 };
    if (!d25Abre(Z, 0)) return false; D25.Z.aj.fondo = PZ25.caja ? PZ25.zw : 900; d25Cierra(false);
    if (R.under) { R.under(cx); const [fc, f] = PZ25.fondo && PZ25.fondo[0].width === W ? PZ25.fondo : (PZ25.fondo = mk(W, H)); f.fillStyle = '#000'; f.fillRect(0, 0, W, H); f.drawImage(colC, 0, 0); D25.fondoC = fc; col.clearRect(0, 0, W, H); emi.globalCompositeOperation = 'destination-out'; emi.drawImage(UI.bake.cc, 0, 0); emi.globalCompositeOperation = 'source-over'; }
    const c = PZ25.caja ? .42 : .05, dx = D25.x0 * c, dy = D25.ey * c; col.save(); emi.save(); col.translate(dx, dy); emi.translate(dx, dy); emi.globalCompositeOperation = 'lighter'; emi.drawImage(PZ25.ec, 0, 0); emi.globalCompositeOperation = 'source-over'; R.live(cx); col.restore(); emi.restore(); return true; };
}
