// Lo que vive en el ascensor (Cap. 4, planta baja). Pedido de Cris: un monstruo metido en la cabina del ascensor,
// que se vea adentro, con tentáculos que salen al lobby; uno agarra a Espe y la tiene en el aire. Muchos cuadros.
// Tiene paleta propia y va en su hoja aparte: node pxl.js build arte/ascensor.px.js y copiar arte/out/ascensor.png/.json a arte/.
// Partes:
//  - asc_cuerpo / asc_grita / asc_herido / asc_muere: la masa de carne apretada en la cabina (46x72, la cabina mide 44x69).
//  - asc_seg: el cuerpo del tentáculo, un disco por grosor (cuadro n = radio n+1). El juego los apila a lo largo de una curva.
//  - asc_vent: una ventosa. asc_punta<d> y asc_amaga<d>: la punta en 16 direcciones (d·22,5°, 0 = derecha, sentido horario),
//    origen en el centro del cuadro (donde se une al cuerpo del tentáculo).
//  - espe_atrapada / espe_atrapa: Espe con el tentáculo enroscado en la cintura; la cola del tentáculo sale por la izquierda
//    a la altura de ANCLA (el build lo imprime) para que el juego la una con el resto del tentáculo.
pal({ k: "#0d0a10" })
const R = Math.round
const P = (x, y, a, len) => [x + Math.sin(a) * len, y + Math.cos(a) * len]
const C = {
  k: "#0d0a10", f1: "#22091a", f2: "#46142a", f3: "#72233e", f4: "#a2425a", f5: "#d67c84",
  t1: "#1c1022", t2: "#38203e", t3: "#5c3660", t4: "#88567c", t5: "#c28aa2", v: "#e6bcb2", V: "#9a6a72",
  e: "#d8e8b0", g: "#9dffb8", G: "#2fbf68", o: "#0e3a1e", b: "#120408", m: "#5a0e1a", d: "#e8e0c8", D: "#a89c84",
  a: "#ff9a6a", A: "#ff5a3a", s: "#7dffa6", S: "#3a9a5e",
}

// ---------------- el cuerpo ----------------
// Bultos de carne apilados que llenan la cabina, cada uno con su sombra, cuerpo, luz y brillo; venas que laten,
// siete ojos verdes que parpadean por turnos, una boca vertical con dientes y las raíces de los tentáculos abajo.
const LUMPS = (() => { let s = 7; const rnd = () => (s = (s * 16807) % 2147483647) / 2147483647, L = []
  for (let i = 0; i < 34; i++) L.push([4 + rnd() * 38, 4 + rnd() * 62, 4 + rnd() * 6, rnd() * 6.28]); L.sort((a, b) => a[2] - b[2] || a[1] - b[1]); return L })()
const OJOS = [[10, 12, 3], [33, 9, 2], [26, 20, 2], [8, 31, 2], [37, 34, 3], [12, 50, 2], [35, 55, 2]]
function cuerpo(c, o = {}) {
  const ph = o.ph ?? 0, br = o.br ?? 0.05, boca = o.boca ?? 0.2, des = o.des ?? 0, cerrados = o.cerrados ?? [], rev = o.rev ?? []
  c.rect(1, 1, 44, 70, C.f1)
  for (const [x, y, r, q] of LUMPS) { const rr = Math.max(1, r * (1 + br * Math.sin(ph + q)) * (1 - des * 0.45)), yy = y + des * (y * 0.35)
    c.circ(R(x + 1), R(yy + 1.4), R(rr), C.f1); c.circ(R(x), R(yy), R(rr), C.f2); c.circ(R(x - rr * 0.18), R(yy - rr * 0.2), R(rr * 0.72), C.f3)
    if (rr > 3) { c.circ(R(x - rr * 0.35), R(yy - rr * 0.4), R(rr * 0.32), C.f4); c.px(R(x - rr * 0.45), R(yy - rr * 0.55), C.f5) } }
  // venas: ramitas oscuras que se hinchan al latir
  const lat = 0.5 + 0.5 * Math.sin(ph * 2)
  for (const [x0, y0, a] of [[6, 18, 0.5], [40, 22, 2.4], [20, 44, 1.2], [30, 62, 2.0], [14, 64, 0.9]]) { let x = x0, y = y0
    for (let i = 0; i < 9; i++) { c.px(R(x), R(y), lat > 0.6 ? C.f4 : C.m); x += Math.cos(a + Math.sin(i * 1.3) * 0.6) * 1.2; y += Math.sin(a + Math.sin(i * 1.3) * 0.6) * 1.2 } }
  // la boca: una raja vertical en el medio, con dientes de los dos lados
  const bw = 1 + boca * 9, by0 = 26, by1 = 52 + boca * 4
  c.ellipse(23, R((by0 + by1) / 2), R(bw / 2 + 1), R((by1 - by0) / 2 + 1), C.f1); c.ellipse(23, R((by0 + by1) / 2), R(bw / 2), R((by1 - by0) / 2), C.b)
  if (boca > 0.3) c.ellipse(23, R((by0 + by1) / 2 + 2), R(bw / 4), R((by1 - by0) / 4), C.m) // la garganta
  for (let y = by0 + 2; y < by1 - 1; y += 3) { const k = Math.sin(((y - by0) / (by1 - by0)) * Math.PI), xw = bw / 2 * k
    c.px(R(23 - xw), y, C.d); c.px(R(23 - xw) + 1, y, C.D); c.px(R(23 + xw) - 1, y + 1, C.d); c.px(R(23 + xw), y + 1, C.d) }
  if (boca > 0.5) for (let i = 0; i < 3; i++) c.line(23, R(by0 + 6 + i * 7), 23 + R(Math.sin(ph * 3 + i) * 2), R(by0 + 9 + i * 7), C.m) // babas
  // los ojos: blanco amarillento, iris verde, pupila; cerrados = un párpado; reventados = un agujero que chorrea verde
  OJOS.forEach(([x, y, r], i) => { const yy = R(y + des * (y * 0.35))
    if (rev.includes(i)) { c.circ(x, yy, r, C.b); c.line(x, yy + r, x, yy + r + 4 + i % 3, C.S); c.px(x, yy, C.s); return }
    c.circ(x, yy, r + 1, C.f1)
    if (cerrados.includes(i)) { c.circ(x, yy, r, C.f3); c.hline(x - r, yy, r * 2 + 1, C.f1); return }
    c.circ(x, yy, r, C.e); c.circ(x + (o.mira ?? 0), yy, Math.max(1, r - 1), C.g); c.px(x + (o.mira ?? 0), yy, C.o); c.px(x - 1, yy - 1, "#ffffff") })
  // las raíces de los tentáculos: tres troncos gruesos que salen hacia adelante abajo
  for (const [x, y] of [[16, 60], [30, 58], [23, 66]]) { c.circ(x, y + des * 8, 5, C.t2); c.circ(x - 1, y - 1 + des * 8, 3, C.t3); c.px(x - 2, y - 3 + R(des * 8), C.t5) }
  // babas verdes que gotean hasta el piso de la cabina
  for (const [x, l] of [[7, 4], [19, 7], [36, 5], [42, 3]]) { const ll = R(l + 2 * Math.sin(ph + x)); c.vline(x, 70 - ll, ll, C.S); c.px(x, 70, C.s) }
}
const CU = { w: 46, h: 72, outline: "k" }
// respira: 24 cuadros (los bultos se inflan desfasados, las venas laten, los ojos parpadean de a uno y miran)
anim("asc_cuerpo", { ...CU, frames: 24, fps: 10 }, (c) => { const ph = c.phase * Math.PI * 2, f = c.frame
  cuerpo(c, { ph, br: 0.07, boca: 0.3 + 0.15 * (0.5 + 0.5 * Math.sin(ph)), cerrados: [[0], [], [3], [], [5, 1], [], [2], [6], [], [4]][f % 10], mira: f % 12 < 6 ? 1 : 0 }) })
// grita: abre la boca de golpe, todos los ojos bien abiertos, los bultos se tensan
anim("asc_grita", { ...CU, frames: 12, fps: 14, loop: false }, (c) => { const k = Math.sin(Math.min(1, c.frame / 4) * Math.PI / 2) * (c.frame > 8 ? 1 - (c.frame - 8) / 4 : 1)
  cuerpo(c, { ph: c.frame * 0.9, br: 0.12 * k + 0.05, boca: 0.2 + 0.8 * k, mira: c.frame % 2 }) })
// le pegan: se encoge, cierra los ojos, la boca se tuerce
anim("asc_herido", { ...CU, frames: 6, fps: 16, loop: false }, (c) => { const k = [1, 0.8, 0.6, 0.4, 0.2, 0][c.frame]
  cuerpo(c, { ph: 1 + c.frame, br: -0.1 * k, boca: 0.5 * k + 0.2, cerrados: k > 0.3 ? [0, 1, 2, 3, 4, 5, 6] : [1, 4] }) })
// se muere: convulsiona, revientan los ojos uno por uno, grita, y se desinfla escurriéndose hacia el piso
anim("asc_muere", { ...CU, frames: 28, fps: 12, loop: false }, (c) => { const f = c.frame, des = Math.max(0, (f - 12) / 15)
  cuerpo(c, { ph: f * 1.7, br: f < 12 ? 0.15 * Math.sin(f * 2.3) : 0.02, boca: f < 14 ? 0.5 + 0.5 * Math.abs(Math.sin(f * 0.9)) : 1 - des * 0.5, des,
    rev: [0, 1, 2, 3, 4, 5, 6].filter(i => f > 3 + i * 2), cerrados: [] })
  if (f > 3 && f < 20) for (let i = 0; i < 6; i++) { const a = i * 1.1 + f, r = (f % 4) * 3 + i; c.px(R(23 + Math.cos(a) * r), R(36 + Math.sin(a) * r), C.s) } }) // chorros

// ---------------- el tentáculo ----------------
// un disco del tubo: sombra abajo, carne, una franja de luz arriba y un brillo; con radio chico, casi sin detalle
anim("asc_seg", { w: 20, h: 20, frames: 9, fps: 1 }, (c) => { const r = c.frame + 1, x = 10, y = 10
  c.circ(x, y, r, C.t1); if (r > 1) c.circ(x, y - (r > 3 ? 1 : 0), Math.max(1, r - 1), C.t3); if (r > 2) c.circ(x, y + R(r * 0.45), R(r * 0.5), C.t2)
  if (r > 2) c.hline(x - R(r * 0.5), y - r + 1, R(r), C.t4); if (r > 4) { c.hline(x - R(r * 0.3), y - r + 2, R(r * 0.5), C.t5); c.px(x - 2, y - r + 1, C.v) } })
// una ventosa: anillito rosado con el centro oscuro
anim("asc_vent", { w: 6, h: 5, frames: 3, fps: 1 }, (c) => { const r = [1, 1, 2][c.frame]; c.circ(3, 2, r, C.v); c.px(3, 2, C.V); if (r > 1) { c.px(2, 2, C.V); c.px(3, 1, C.V) } })
// la punta: un gancho que se enrosca y desenrosca (6 cuadros), en 16 direcciones; amaga: se abre en tres púas con la
// garganta encendida (aviso del golpe), 6 cuadros
function punta(c, ang, f, n, abre) {
  const cx = 16, cy = 16, w0 = 4.5, L = 14, cur = Math.sin((f / n) * Math.PI * 2) * 0.09 + (abre ? 0 : 0.05)
  let x = cx, y = cy, a = ang; const pts = []
  for (let i = 0; i <= L; i++) { pts.push([x, y, Math.max(0.6, w0 * (1 - i / L))]); a += cur * (1 + i / 5); x += Math.cos(a); y += Math.sin(a) }
  for (const [px, py, w] of pts) c.circ(R(px), R(py + 0.6), R(w), C.t1)
  for (const [px, py, w] of pts) { c.circ(R(px), R(py), Math.max(0, R(w - 0.4)), C.t3); if (w > 1.5) c.px(R(px - Math.sin(ang) * 0 ), R(py - w + 1), C.t4) }
  for (let i = 2; i < L - 2; i += 3) { const [px, py, w] = pts[i], nx = -Math.sin(a), ny = Math.cos(a); c.px(R(px + Math.sin(ang) * w * 0.8 * (Math.cos(ang) > 0 ? -1 : 1)), R(py + w * 0.7), C.v) } // ventosas abajo
  const [tx, ty] = pts[pts.length - 1]
  if (abre) { const o = 0.35 + 0.35 * abre // tres púas abiertas, la boquita encendida
    for (const d of [-o, 0, o]) { const ex = tx + Math.cos(a + d) * (4 + abre * 2), ey = ty + Math.sin(a + d) * (4 + abre * 2); c.line(R(tx), R(ty), R(ex), R(ey), C.t4); c.px(R(ex), R(ey), C.d) }
    c.circ(R(tx), R(ty), 1, abre > 0.5 ? C.A : C.a); c.px(R(tx), R(ty), C.d)
  } else { const ex = tx + Math.cos(a + 1.2) * 3, ey = ty + Math.sin(a + 1.2) * 3; c.line(R(tx), R(ty), R(ex), R(ey), C.t4); c.px(R(ex), R(ey), C.d) } // el gancho con su uña
}
for (let d = 0; d < 16; d++) {
  const ang = d * Math.PI / 8
  anim("asc_punta" + d, { w: 32, h: 32, frames: 8, fps: 10 }, (c) => punta(c, ang, c.frame, 8, 0))
  anim("asc_amaga" + d, { w: 32, h: 32, frames: 6, fps: 14 }, (c) => punta(c, ang, c.frame, 6, 0.2 + 0.8 * Math.min(1, c.frame / 3) + (c.frame > 3 ? 0.1 * Math.sin(c.frame * 3) : 0)))
}

// ---------------- Espe atrapada ----------------
// (copia de nena() de personajes.px.js, para poder dibujarla con los colores del tentáculo en esta hoja)
// corrida(): el mismo lienzo, con todo movido ox, oy
function corrida(c, ox, oy) { const m = (a) => a.map((v, i) => v + (i % 2 ? oy : ox))
  return { px: (x, y, k) => c.px(x + ox, y + oy, k), rect: (x, y, w, h, k) => c.rect(x + ox, y + oy, w, h, k), hline: (x, y, l, k) => c.hline(x + ox, y + oy, l, k),
    line: (x0, y0, x1, y1, k, w) => c.line(x0 + ox, y0 + oy, x1 + ox, y1 + oy, k, w), poly: (p, k) => c.poly(m(p), k), circ: (x, y, r, k) => c.circ(x + ox, y + oy, r, k) } }
const LUP = { d: "#5f6b3a", D: "#3f4826", l: "#7f8c50", c: "#e8e0cc", s: "#e3b48c", S: "#b8865f", h: "#b07f4f", H: "#7d5632", y: "#d2a273",
  v: "#cc302b", V: "#86201c", m: "#f0ebde", M: "#bdb5a6", z: "#7a2b26", Z: "#4c1a17", o: "#2a1a14", p: "#e58c80" }
function nena(c0, ps, ox = 0, oy = 0) {
  const c = corrida(c0, ox, oy)
  const lean = ps.lean ?? 0.04, ank = ([th, kn]) => Math.cos(th) * 6 + Math.cos(th - kn) * 6
  const hip = [11 + (ps.hx || 0), 31 - (ps.lift || 0) - Math.max(ank(ps.legs[0]), ank(ps.legs[1])) + (ps.hy || 0)]
  const up = [Math.sin(lean), -Math.cos(lean)], bk = [-Math.cos(lean), -Math.sin(lean)] // hacia arriba del torso y hacia atrás
  const Q = (a, b) => [R(hip[0] + up[0] * a + bk[0] * b), R(hip[1] + up[1] * a + bk[1] * b)]
  const sh = [hip[0] + up[0] * 8, hip[1] + up[1] * 8], neck = [hip[0] + up[0] * 9, hip[1] + up[1] * 9]
  const hx = R(neck[0] + up[0] * 4 + (ps.hdx || 0)) + 1, hy = R(neck[1] + up[1] * 4 + (ps.head || 0)) // centro de la cara
  const leg = ([th, kn], back) => {
    const knee = P(hip[0], hip[1], th, 6), a = P(knee[0], knee[1], th - kn, 6)
    c.line(R(hip[0]), R(hip[1]), R(knee[0]), R(knee[1]), back ? LUP.S : LUP.s, 2)
    const mid = [(knee[0] + a[0]) / 2, (knee[1] + a[1]) / 2]
    c.line(R(knee[0]), R(knee[1]), R(mid[0]), R(mid[1]), back ? LUP.S : LUP.s, 2); c.line(R(mid[0]), R(mid[1]), R(a[0]), R(a[1]), back ? LUP.M : LUP.m, 2) // medias blancas
    const ax = R(a[0]), ay = R(a[1]); c.rect(ax - 1, ay, 4, 2, back ? LUP.Z : LUP.z); c.px(ax + 2, ay - 1, back ? LUP.Z : LUP.z) // guillerminas
  }
  const arm = ([s, e], back) => {
    const el = P(sh[0], sh[1], s, 4), wr = P(el[0], el[1], s + e, 4), sl = P(sh[0], sh[1], s, 2)
    c.line(R(sh[0]), R(sh[1]), R(el[0]), R(el[1]), back ? LUP.S : LUP.s, 2); c.line(R(el[0]), R(el[1]), R(wr[0]), R(wr[1]), back ? LUP.S : LUP.s, 2)
    c.line(R(sh[0]), R(sh[1]), R(sl[0]), R(sl[1]), back ? LUP.D : LUP.d, 2) // manguita
    c.px(R(wr[0]), R(wr[1]), back ? LUP.S : LUP.s)
  }
  // el pelo largo cae por la espalda: un mechón ancho que se hamaca (pelo: ángulo hacia atrás; 0 = derecho abajo)
  const hairBack = () => {
    const a = ps.pelo ?? 0.15, b0 = [hx - 2, hy - 4], len = ps.peloLen ?? 14, w = ps.peloW ?? 0
    for (let i = 0; i <= len; i++) { const k = i / len, ang = a * (0.4 + 0.9 * k) + Math.sin(k * 3 + (ps.onda || 0)) * 0.12 * k
      const x = b0[0] - Math.sin(ang) * i * 0.95 - (i > 2 ? 0 : 0), y = b0[1] + Math.cos(ang) * i * 0.95, wd = R(6 - k * 2.8 + w)
      c.hline(R(x) - wd + 2, R(y), wd, k > .75 ? LUP.H : LUP.h); c.px(R(x) - wd + 2, R(y), LUP.H); if (i % 3 === 1 && k < .8) c.px(R(x), R(y), LUP.y) }
  }
  hairBack()
  arm(ps.arms[1], true); leg(ps.legs[1], true)
  // el vestidito: torso y pollera acampanada (vuelo: cuánto se abre al correr o al agacharse)
  const fl = ps.vuelo ?? 1, s1 = Q(8, 2.5), s2 = Q(8, -2.5), w1 = Q(1, -3), w2 = Q(1, 3)
  c.poly([...s1, ...s2, ...w1, ...w2], LUP.d)
  const k1 = Q(-5, -3 - fl), k2 = Q(-5, 3 + fl * 1.3)
  c.poly([...w2, ...w1, ...k1, ...k2], LUP.d); c.line(...k2, ...k1, LUP.D); c.line(...w2, ...k2, LUP.D); c.line(...s1, ...w2, LUP.D)
  c.line(...Q(7, -2), ...Q(-4, -2 - fl * .7), LUP.l) // la luz del frente
  const cu = Q(8, 0); c.hline(cu[0] - 1, cu[1], 3, LUP.c) // el cuellito blanco
  leg(ps.legs[0], false)
  // la cabeza: grande, cara de nena
  c.rect(hx - 3, hy - 4, 7, 7, LUP.s); c.rect(hx - 3, hy - 4, 2, 7, LUP.S); c.px(hx + 4, hy - 1, LUP.s) // nariz chiquita
  if (ps.ojos === 0) c.hline(hx + 1, hy - 1, 2, LUP.o); else { c.px(hx + 2, hy - 1, LUP.o); c.px(hx + 2, hy - 2, LUP.o) } // ojos (cerrados con fuerza si tiene miedo)
  c.px(hx + 3, hy + 1, LUP.p); if (ps.boca) c.rect(hx + 2, hy + 2, 2, 1, LUP.o) // cachete y boca
  // pelo de arriba, flequillo y la vincha roja
  c.rect(hx - 4, hy - 6, 8, 3, LUP.h); c.hline(hx - 3, hy - 7, 6, LUP.h); c.px(hx - 1, hy - 7, LUP.y); c.px(hx + 1, hy - 6, LUP.y)
  c.rect(hx - 5, hy - 4, 3, 7, LUP.h); c.px(hx - 5, hy - 4, LUP.H); c.px(hx + 3, hy - 3, LUP.h); c.px(hx + 4, hy - 4, LUP.h) // costado y flequillo
  c.hline(hx - 3, hy - 5, 6, LUP.v); c.px(hx - 4, hy - 4, LUP.V); c.px(hx + 3, hy - 4, LUP.v); c.hline(hx - 2, hy - 5, 2, LUP.V) // vincha
  arm(ps.arms[0], false)
}
const kidWalk = (f, n, amp = 1) => { const p = f / n * Math.PI * 2, L = (q) => [0.04 + 0.42 * amp * Math.sin(q), 0.1 + 1.0 * amp * Math.pow(Math.max(0, Math.cos(q + 0.45)), 1.5)]
  return { a: L(p), b: L(p + Math.PI), sn: Math.sin(p), s2: Math.sin(p * 2) } }

// el tentáculo enroscado: vueltas alrededor de la cintura (la parte de atrás va debajo de ella, la de adelante encima)
// y la cola que sale para la izquierda hasta el borde del cuadro (ANCLA)
const EA = { w: 40, h: 46, outline: "k" }, HIP = [25, 26]
function tubo(c, pts, w0, w1) { pts.forEach(([x, y], i) => { const w = w0 + (w1 - w0) * i / (pts.length - 1); c.circ(R(x), R(y + 0.6), R(w), C.t1) })
  pts.forEach(([x, y], i) => { const w = w0 + (w1 - w0) * i / (pts.length - 1); c.circ(R(x), R(y), Math.max(0, R(w - 0.5)), C.t3); if (w > 1.6) c.px(R(x), R(y - w + 1), C.t4); if (i % 4 === 2 && w > 1.5) c.px(R(x), R(y + w - 1), C.v) }) }
function enrosca(c, k, ph, frente) { // k: 0..1 cuánto se cerró la vuelta
  const [hx, hy] = HIP, vueltas = 1.7 * k, apr = Math.sin(ph) * 0.5
  const P0 = []; for (let t = 0; t <= vueltas; t += 0.03) { const a = t * Math.PI * 2 + Math.PI, y = hy - 6 + t * 4.2 + Math.sin(a) * 1.2 + apr * 0.3
    const x = hx + Math.cos(a) * (5.4 - apr * 0.3), z = Math.sin(a); P0.push([x, y, z]) }
  const seg = P0.filter(p => frente ? p[2] > 0 : p[2] <= 0)
  for (const [x, y] of seg) { c.rect(R(x) - 1, R(y) - 1, 2, 3, C.t1) } for (const [x, y] of seg) { c.px(R(x), R(y), frente ? C.t3 : C.t2); c.px(R(x) - 1, R(y), frente ? C.t3 : C.t2); if (frente) c.px(R(x), R(y) - 1, C.t5) }
  if (!frente) { const cola = []; for (let i = 0; i <= 14; i++) { const t = i / 14; cola.push([hx - 6 - t * (hx - 6), hy - 4 + Math.sin(t * 3 + ph) * 1.5 * t]) } tubo(c, cola, 1.4, 2.6) }
}
// pataleando en el aire: las piernas patean alternadas, los brazos empujan el tentáculo, la cabeza para atrás, el pelo latiguea
function atrapada(c, f, n, k) { const p = f / n * Math.PI * 2, ank = ([th, kn]) => Math.cos(th) * 6 + Math.cos(th - kn) * 6
  const legs = [[0.35 + 0.55 * Math.sin(p), 0.2 + 0.9 * Math.max(0, Math.sin(p + 0.8))], [-0.2 + 0.55 * Math.sin(p + Math.PI), 0.2 + 0.9 * Math.max(0, Math.sin(p + Math.PI + 0.8))]]
  const lift = 31 - Math.max(ank(legs[0]), ank(legs[1])) - 18
  enrosca(c, k, p, false)
  nena(c, { legs, lift, lean: -0.12 + 0.08 * Math.sin(p * 2), arms: [[0.55 + 0.25 * Math.sin(p * 2), 1.1], [0.35 + 0.25 * Math.sin(p * 2 + 1), 1.2]], hx: 0, hdx: -1 + (f % 4 < 2 ? 0 : 1),
    ojos: f % 6 < 4 ? 0 : 1, boca: 1, pelo: 0.4 + 0.5 * Math.abs(Math.sin(p * 1.5)), onda: f * 1.3, peloLen: 13, vuelo: 2 + Math.sin(p) }, 14, 8)
  enrosca(c, k, p, true)
}
anim("espe_atrapada", { ...EA, frames: 16, fps: 12 }, (c) => atrapada(c, c.frame, 16, 1))
// el momento en que la agarra: la vuelta se cierra (de nada a dos vueltas) mientras ella patalea
anim("espe_atrapa", { ...EA, frames: 8, fps: 14, loop: false }, (c) => atrapada(c, c.frame, 8, Math.min(1, (c.frame + 1) / 7)))
// el ancla: dónde termina la cola del tentáculo (borde izquierdo), en coordenadas del cuadro con contorno
console.log("ANCLA " + JSON.stringify([1, HIP[1] - 4 + 1]))

sheet("ascensor", ["asc_*", "espe_atrapada", "espe_atrapa"], { pad: 1 })
