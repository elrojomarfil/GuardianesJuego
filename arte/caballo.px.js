// Tunuyán: el caballo ensillado, solo y con el Tomero arriba; los animales secos; y lo que se lleva en brazos.
// Se pega atrás de personajes.px.js (el Tomero y sus colores): ver tools/arte/tunuyan.sh. Miran a la derecha; el juego los espeja.
const N8 = [], g8 = (n, o, fn) => { N8.push(n); anim(n, o, fn) }
const TC = { w: 122, h: 92, outline: "k" }, SUE = 88, MEDIO = 61, TAU = Math.PI * 2
const mezc = (a, b, k) => a + (b - a) * k, suave = (k) => k * k * (3 - 2 * k), topa = (x, a, b) => Math.max(a, Math.min(b, x))

// El caballo se arma con volúmenes (bolas a lo largo de los huesos) y cada píxel busca cuál tiene adelante: así la media vuelta es el mismo caballo
// visto de otro lado, y no otro dibujo. Los tonos salen de una paleta corta por material, de luz a sombra. Un metro son 25 píxeles, como la gente.
// Medidas del cuerpo desde el medio de la panza: x hacia la cabeza, y hacia arriba, z hacia quien mira (el lado de acá).
const PELO = {
  cuero: ["#ecc88c", "#d2a262", "#b07f46", "#855a30", "#5a3a20"], lejos: ["#8c6236", "#7a5230", "#684426", "#52341d", "#3c2616"], // las patas de allá, en sombra
  media: ["#f2e6cc", "#dccaa6", "#b8a07c", "#8a7456", "#5e4c38"], crin: ["#e2b478", "#b8763e", "#8a4a26", "#5e2e18", "#3e1e12"],
  vaso: ["#6a5c4c", "#54483c", "#40362e", "#2e2620", "#211b17"], morro: ["#a07858", "#7c5a44", "#5e4234", "#443028", "#30221c"],
  mandil: ["#b8483a", "#962f2a", "#7c2422", "#5e1a1a", "#441214"], suela: ["#e8b078", "#c8864e", "#a4643a", "#7a4628", "#54301c"], correa: ["#7a5236", "#5e3c28", "#4a2e1e", "#382216", "#281810"],
  fierro: ["#d8d4cc", "#b0aaa0", "#8a847c", "#68625c", "#4c4844"], hueso: ["#f4ead2", "#e4d6b6", "#c8b892", "#a08e6c", "#786a50"],
  lona: ["#a09c66", "#8a8656", "#6d6a43", "#4a4930", "#38371f"], campera: ["#8a6656", "#6b4e43", "#3a2a25", "#2a1e1a", "#1c1412"], jean: ["#6c88b2", "#56719a", "#3d5577", "#2a3a55", "#1e2a40"],
  piel: ["#e8b088", "#d79a72", "#c08660", "#a86a4c", "#7c4c36"], bota: ["#6a4a36", "#4b3324", "#3c281c", "#2f2017", "#201510"], mochila: ["#b8885a", "#9c7246", "#7b5634", "#55391f", "#3c2814"],
}
// Los de la tropilla: zainos, como el de la otra foto, y sin recado.
const ZAINO = { cuero: ["#9a6a48", "#744a30", "#52321f", "#382114", "#24140d"], lejos: ["#4a2e1e", "#3e2618", "#301c12", "#24140d", "#1a0e09"], media: ["#3a2a22", "#2e201a", "#241812", "#1a110d", "#120b08"], crin: ["#4a3a34", "#322622", "#241a18", "#181110", "#0e0a0a"], morro: ["#5a4238", "#46322a", "#34241e", "#261a16", "#1a110e"] }
let PELAJE = null // si no, el del bayo ensillado
const MANO = [10.6, 9.6], PATA = [9.6, 11, 9.4] // largo de los huesos: antebrazo y caña; muslo, pierna y caña

// La pata de atrás: la babilla y el garrón se doblan juntos, como en el animal. Devuelve los ángulos para llegar a esa distancia.
const garron = (d) => { let a = 0, b = 1.5; const m = (f) => { const p = [[0.42 + f * 0.75, PATA[0]], [-0.62 - f * 0.62, PATA[1]], [0.06 + f * 0.5, PATA[2]]]; return [p, p.reduce((s, [q, l]) => [s[0] + Math.sin(q) * l, s[1] - Math.cos(q) * l], [0, 0])] }
  for (let i = 0; i < 14; i++) { const f = (a + b) / 2; if (Math.hypot(...m(f)[1]) > d) a = f; else b = f } return m((a + b) / 2) }

// p: pie[4] = [x, y, cuánto cuelga el vaso] en el piso, o con r: true, medido desde el codo o la cadera; orden: mano de allá, mano de acá, pata de allá, pata de acá.
// inc: el cuerpo que se levanta de adelante. sube: cuánto sube o baja el lomo. gira: 0 = de costado, 1.57 = de frente, 3.14 = para el otro lado (negativo: por atrás).
function volumen(p) {
  const B = [], inc = p.inc || 0, ci = Math.cos(inc), si = Math.sin(inc), by = 29 + (p.sube || 0), bx = p.x || 0
  const W = (x, y) => [bx + x * ci - y * si, by + x * si + y * ci]
  const bola = (q, r, m, o) => B.push({ x: q[0], y: q[1], z: q[2] || 0, r, m, s: 1, g: 0, ...o })
  const tramo = (a, b, ra, rb, m, o) => { const n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1], (b[2] || 0) - (a[2] || 0)) / 0.8)); for (let i = 0; i <= n; i++) { const k = i / n; bola([mezc(a[0], b[0], k), mezc(a[1], b[1], k), mezc(a[2] || 0, b[2] || 0, k)], mezc(ra, rb, k), m, o) } }
  // las cuatro patas
  const pies = []
  p.pie.forEach((f, i) => { const mano = i < 2, z = (i % 2 ? 1 : -1) * (mano ? 3.6 : 4), m = (i % 2 ? 1 : -1) * Math.cos(p.gira || 0) > -0.3 ? "cuero" : "lejos", g = i + 1, o = { g, s: 0.9 }
    let pie = f.r ? null : [f[0] + bx, f[1]]
    const cu = f[2] || 0, J0 = mano ? W(9.5, -5.5) : W(-13, 1.2)
    if (f.r) pie = [J0[0] + f[0] * ci - f[1] * si, J0[1] + f[0] * si + f[1] * ci]
    const J = mano ? [J0[0] + topa((pie[0] - J0[0]) * 0.28, -3, 4), J0[1] + topa((pie[0] - J0[0]) * 0.04, 0, 1)] : J0
    const nudo = [pie[0] - 1.7 * Math.cos(cu) - 4 * Math.sin(cu), pie[1] + 4.2 * Math.cos(cu) - 1.7 * Math.sin(cu)] // el vaso cuelga hacia atrás de la ranilla
    if (cu > 0) { nudo[0] = pie[0] + 4 * Math.sin(cu) - 1.7 * Math.cos(cu); nudo[1] = pie[1] + 4.2 * Math.cos(cu) + 1.7 * Math.sin(cu) }
    let dx = nudo[0] - J[0], dy = nudo[1] - J[1], d = Math.hypot(dx, dy); const lim = mano ? MANO[0] + MANO[1] - 0.05 : 28.6
    if (d > lim) { const e = lim / d, ex = dx * (e - 1), ey = dy * (e - 1); nudo[0] += ex; nudo[1] += ey; pie = [pie[0] + ex, pie[1] + ey]; dx *= e; dy *= e; d = lim }
    const w = (q) => [q[0], q[1], z]
    const media = i === 1 || i === 2 ? "media" : m
    if (mano) { const a = Math.atan2(dy, dx), k = Math.acos(topa((MANO[0] ** 2 + d * d - MANO[1] ** 2) / (2 * MANO[0] * d), -1, 1)), ro = [J[0] + Math.cos(a + k) * MANO[0], J[1] + Math.sin(a + k) * MANO[0]]
      tramo(w([J0[0] + 2, J0[1] + 5]), w(J), 5, 3.6, m, o); tramo(w(J), w(ro), 3.5, 2, m, o); bola(w(ro), 2.25, m, o); tramo(w(ro), w(nudo), 1.65, 1.45, m, o); pies.push([ro, nudo, pie]) }
    else { const [seg, fin] = garron(d), a = Math.atan2(dy, dx) - Math.atan2(fin[1], fin[0]); let q = J; const pts = [J]
      for (const [an, l] of seg) { const x = Math.sin(an) * l, y = -Math.cos(an) * l; q = [q[0] + x * Math.cos(a) - y * Math.sin(a), q[1] + x * Math.sin(a) + y * Math.cos(a)]; pts.push(q) }
      tramo(w(J), w(pts[1]), 7, 4.6, m, { ...o, s: 0.62 }); tramo(w(pts[1]), w(pts[2]), 4.4, 2, m, o); bola(w(pts[2]), 2.3, m, o); tramo(w(pts[2]), w(pts[3]), 1.9, 1.6, m, o); pies.push([pts[2], nudo, pie]) }
    bola(w(nudo), 1.95, media, o); const co = [mezc(nudo[0], pie[0], 0.55), mezc(nudo[1], pie[1], 0.5)]
    tramo(w(nudo), w(co), 1.5, 1.6, media, o); const u = [Math.cos(cu), cu > 0 ? -Math.sin(cu) : Math.sin(-cu)]
    tramo(w([pie[0] - 0.4 * u[0], pie[1] + 1.5]), w([pie[0] + 0.9 * u[0], pie[1] + 1.3 + 0.9 * u[1]]), 1.8, 1.5, "vaso", o) })
  // el tronco: anca, lomo, panza que sube hacia el ijar, cruz, paleta y pecho
  const T = (a, b, ra, rb, m, o) => tramo([...W(a[0], a[1]), a[2] || 0], [...W(b[0], b[1]), b[2] || 0], ra, rb, m, { s: 0.8, l: [a[0], b[0]], ...o })
  T([-14.5, 2], [-6, 1.2], 8.2, 7.9, "cuero"); T([-16.5, -0.5], [-13, 1], 6.4, 7.6, "cuero"); T([-6, 1.2], [6.5, -0.6], 7.9, 8.8, "cuero"); T([6.5, -0.6], [12.5, 0.4], 8.8, 7.6, "cuero")
  T([6, 5], [11.5, 4], 4.5, 5.2, "cuero", { s: 0.55 }); T([12, 1], [15.8, 1.6], 7.2, 5.6, "cuero")
  // el cogote y la cabeza: ladea los lleva hacia un costado
  const cl = (p.cuello ?? 0.85) + inc, la = p.ladea || 0, F = (d, al, lad) => [Math.cos(al) * Math.cos(lad) * d, Math.sin(al) * d, Math.sin(lad) * Math.cos(al) * d]
  const suma = (a, b) => a.map((v, i) => v + b[i]), base = [...W(12.5, 3.4), 0], m1 = suma(base, F(9.6, cl - 0.12, la * 0.45)), nuca = suma(m1, F(10.4, cl + 0.12, la))
  tramo(base, m1, 7.2, 5, "cuero", { s: 0.55 }); tramo(m1, nuca, 5, 3.5, "cuero", { s: 0.6 })
  const ca = (p.cabeza ?? 0.85) - inc * 0.4, lc = la * 1.25, H = (u, v, z = 0) => suma(nuca, suma(suma(F(u, -ca, lc), [Math.sin(ca) * Math.cos(lc) * v, Math.cos(ca) * v, Math.sin(ca) * Math.sin(lc) * v]), [-Math.sin(lc) * z, 0, Math.cos(lc) * z])) // v: hacia la frente
  tramo(H(0, -0.4), H(4.5, -0.9), 3.3, 3.5, "cuero", { s: 0.62, h: 1 }); tramo(H(4, -0.2), H(12, 0), 2.9, 1.9, "cuero", { s: 0.72, h: 1 }); tramo(H(12, 0.1), H(14.4, -0.3), 2.1, 2, "morro", { s: 0.9, h: 1 }); if (p.boca) tramo(H(9, -2), H(13, -2.4 - p.boca), 1.1, 1, "morro", { s: 0.9, h: 1 })
  const or = p.oreja || 0; for (const z of [-1.5, 1.5]) tramo(H(-0.4, 2.4, z), H(-1.4 - 2.6 * or, 6 - 2.4 * or, z * 1.3), 1.15, 0.5, z * Math.cos(p.gira || 0) > -0.4 ? "cuero" : "lejos", { h: 1, o: 1 })
  // la crin, a mechones sobre el filo del cogote, y el flequillo
  const vi = p.viento || 0, nx = [-Math.sin(cl), Math.cos(cl)]
  for (let i = 0; i <= 13; i++) { const k = i / 13, q = k < 0.5 ? base.map((v, j) => mezc(v, m1[j], k * 2)) : m1.map((v, j) => mezc(v, nuca[j], k * 2 - 1)), r = mezc(6.4, 3.2, k), top = [q[0] + nx[0] * r, q[1] + nx[1] * r, q[2]], la_ = 2.6 + (i * 5 % 3) * 0.8, ond = Math.sin((p.t || 0) * TAU - i * 0.7) * vi
    tramo(top, [top[0] - 1.2 - vi * (2.6 + ond), top[1] - la_ * (1 - vi * 1.05) + ond * 1.2, top[2] + 1.6 * (1 - vi)], 1.35, 0.8, "crin", { g: 6 }) }
  tramo(H(-0.5, 3, 0), H(4.2, 2.6, 0.4), 1.2, 0.7, "crin", { g: 6 })
  // la cola: cada tramo sigue al de antes, con atraso
  const co = p.cola || 0, ab = p.abre || 0; let q = [...W(-21.6, 5.4), 0], an = -0.25 - co
  for (let i = 0; i < 24; i++) { const k = i / 24, a = mezc(-0.75 - co * 1.25, p.colap ?? -co * 0.75, suave(Math.min(1, k * 1.7))) + (p.onda || 0) * Math.sin((p.t || 0) * TAU - k * 3.2) * k; q = [q[0] + Math.sin(a) * 0.98, q[1] - Math.cos(a) * 0.98, q[2] + ab * 0.5 * k]
    bola(q, 1.2 + 1.7 * Math.sin(Math.min(1, k * 1.15) * 2.75), "crin", { g: 7, k, a }) }
  const S = (a, b, ra, rb, m, o) => T(a, b, ra, rb, m, { g: 8, s: 1, l: null, ...o })
  if (!PELAJE) {
  // el recado: bastos de suela con cabezada y arzón, y el estribo
  for (const z of [-3, 0, 3]) S([-6, 8.6 - Math.abs(z) * 0.25, z], [4.5, 8.8 - Math.abs(z) * 0.25, z], 1.6, 1.6, "suela")
  S([-6.6, 9.4], [-7.4, 11.6], 1.7, 1.3, "suela", { s: 2.4 }); S([4.6, 9.4], [5.6, 12.4], 1.6, 1.1, "suela", { s: 1.7 }); if (!p.jinete) S([5.4, 12.6], [6.2, 13], 1.2, 1.1, "suela")
  const es = p.estribo || 0; for (const z of [-7.6, 7.6]) { if (!p.jinete) { S([1, 5, z * 0.93], [1.5 + es, -7, z], 1.1, 0.9, "correa"); S([0.4 + es, -9.6, z], [2.8 + es, -9.6, z], 0.9, 0.9, "fierro"); S([0.2 + es, -9.2, z], [1.4 + es, -7, z], 0.5, 0.5, "fierro"); S([3 + es, -9.2, z], [1.9 + es, -7, z], 0.5, 0.5, "fierro") } }
  }
  return { B, W, H, nuca, boca: H(11.5, -1.4, 1.6), boca2: H(11.5, -1.4, -1.6), ojo: [H(4.6, 1.4, 2.3), H(4.6, 1.4, -2.3)], pies, T, S, tramo, bola, bx, by, ci, si }
}

// Mira el volumen desde un costado y lo pasa a píxeles: para cada uno, la bola que está más adelante, su material y cuánta luz le da.
function pintar(c, V, gira, alza) {
  const cg = Math.cos(gira), sg = Math.sin(gira), N = TC.w * TC.h, hon = new Float32Array(N).fill(-1e9), nor = new Float32Array(N * 3), cual = new Array(N)
  const ve = ([x, y, z]) => { const X = x - V.bx * 0, h = X * sg + (z || 0) * cg; return [MEDIO + X * cg - (z || 0) * sg, SUE - alza - y + h * 0.1 * Math.abs(sg), h] }
  for (const b of V.B) { const [X, Y, H] = ve([b.x, b.y, b.z]), r = b.r; b.X = X; b.Y = Y; const s = b.s, rz = r * s
    // un elipsoide redondo en su plano y angosto de costado (s), girado: el corte visto desde acá
    const A = cg * cg / (r * r) + sg * sg / (rz * rz), C = sg * sg / (r * r) + cg * cg / (rz * rz), E = cg * sg * (1 / (r * r) - 1 / (rz * rz)), an = Math.max(r, rz) + 1
    for (let y = Math.max(0, Math.floor(Y - r - 1)); y <= Math.min(TC.h - 1, Y + r + 1); y++) for (let x = Math.max(0, Math.floor(X - an)); x <= Math.min(TC.w - 1, X + an); x++) {
      const u = x + 0.5 - X, v = y + 0.5 - Y, k = 1 - v * v / (r * r) - u * u * A, dis = u * u * E * E + C * k; if (dis < 0) continue
      const h = (-u * E + Math.sqrt(dis)) / C, d = H + h, i = y * TC.w + x; if (d <= hon[i]) continue
      hon[i] = d; cual[i] = b; const nxx = u * A + h * E, nh = h * C + u * E, ny = v / (r * r), l = Math.hypot(nxx, nh, ny) || 1; nor[i * 3] = nxx / l; nor[i * 3 + 1] = ny / l; nor[i * 3 + 2] = nh / l } }
  const tono = new Int8Array(N).fill(-1), mat = new Array(N)
  for (let y = 0; y < TC.h; y++) for (let x = 0; x < TC.w; x++) { const i = y * TC.w + x, b = cual[i]; if (!b) continue
    let a = 0, e = 0, f = 0; for (let v = -2; v <= 2; v++) for (let u = -2; u <= 2; u++) { const X = x + u, Y = y + v; if (X < 0 || Y < 0 || X >= TC.w || Y >= TC.h) continue; const j = Y * TC.w + X, q = cual[j]; if (!q || q.g !== b.g || Math.abs(hon[j] - hon[i]) > 3) continue; a += nor[j * 3]; e += nor[j * 3 + 1]; f += nor[j * 3 + 2] }
    const l = Math.hypot(a, e, f) || 1, luz = (-e * 0.8 + f * 0.52 + a * 0.22) / l
    // dónde cae en el cuerpo, para el mandil, la cincha y la lista blanca de la frente
    const wx = (x + 0.5 - MEDIO), wy = SUE - alza - (y + 0.5) + hon[i] * 0.1 * Math.abs(sg), px = wx * cg + hon[i] * sg, pz = -wx * sg + hon[i] * cg, dx = px - V.bx, dy = wy - V.by, lx = dx * V.ci + dy * V.si, ly = -dx * V.si + dy * V.ci
    let m = b.m, t = luz > 0.9 ? 0 : luz > 0.62 ? 1 : luz > 0.24 ? 2 : luz > -0.2 ? 3 : 4
    const tr = b.g < 5 && !b.h && !PELAJE; if (tr && lx > -9.5 && lx < 6.6 && ly > -3.4 + (lx < -1 ? 0.6 : 0)) { m = "mandil"; const f = Math.floor(lx + 20) % 5, gg = Math.floor(ly + 20) % 6; if (ly < -2.2 || lx < -8.4 || lx > 5.6) m = "hueso"; else if (gg === 2 && f !== 1 || gg === 3 && f === 3) m = "hueso"; if (m === "hueso") t = Math.min(4, t + 1) }
    else if (tr && lx > 4.2 && lx < 6.4 && ly <= -3.4) m = "correa"
    if (tr && lx > -1.6 && lx < 3.8 && ly > -6.6 + Math.abs(lx - 1) * 0.6 && Math.abs(pz) > 2) { m = "suela"; t = Math.min(4, t + (lx < -0.8 || lx > 3 || ly < -5.4 ? 1 : 0)) }
    if (b.g === 7) { t = Math.min(4, t + (b.k > 0.45 ? 1 : 0) + ([0, 1, 0, 0, 1][Math.floor((x - b.X) * Math.cos(b.a) + (y - b.Y) * Math.sin(b.a) * -1 + 20) % 5])) }
    mat[i] = m; tono[i] = t }
  for (let y = 0; y < TC.h; y++) for (let x = 0; x < TC.w; x++) { const i = y * TC.w + x; if (tono[i] < 0) continue
    // el borde de lo que está adelante tapa: una línea oscura en lo que queda atrás
    let t = tono[i]; for (const j of [i - 1, i + 1, i - TC.w, i + TC.w]) if (cual[j] && cual[j].g !== cual[i].g && hon[j] - hon[i] > 2.2 && !(cual[i].g === 0 && hon[j] - hon[i] < 3)) { t = Math.min(4, t + 1); break }
    c.px(x, y, ((PELAJE && PELAJE[mat[i]]) || PELO[mat[i]])[t]) }
  return { ve, hon, tapa: (q) => { const [X, Y, H] = ve(q), i = Math.floor(Y) * TC.w + Math.floor(X); return hon[i] - H > 1.6 } }
}

const CARA = { // la cabeza del Tomero en la vuelta: el ala y la copa son redondas, cambia lo que se ve de la cara
  frente: (c, x, y) => { c.rect(x - 3, y - 4, 7, 7, "s"); c.vline(x - 3, y - 4, 6, "S"); c.vline(x + 3, y - 4, 6, "S"); c.px(x - 1, y - 2, "k"); c.px(x + 2, y - 2, "k"); c.px(x, y - 1, "S"); c.hline(x - 2, y + 1, 5, "S"); c.px(x + 1, y + 1, "B"); c.px(x, y + 1, "B"); c.rect(x - 2, y + 3, 5, 2, "r"); c.px(x, y + 5, "R") },
  tres: (c, x, y, d) => { const X = (a, n = 1) => d > 0 ? x + a : x - a - n + 1; c.rect(X(-3, 7), y - 4, 7, 7, "s"); c.vline(X(-3), y - 4, 6, "S"); c.vline(X(-2), y - 4, 3, "B"); c.px(X(1), y - 2, "k"); c.px(X(3), y - 2, "k"); c.px(X(4), y - 1, "s"); c.hline(X(0, 4), y + 1, 4, "S"); c.rect(X(-1, 5), y + 3, 5, 2, "r"); c.px(X(-2), y + 4, "R") },
  atras: (c, x, y, d) => { c.rect(x - 3, y - 4, 7, 6, "S"); c.rect(x - 3, y - 4, 7, 4, "B"); if (d) c.vline(d > 0 ? x + 3 : x - 3, y - 3, 5, "s"); c.rect(x - 2, y + 2, 5, 3, "r"); c.hline(x - 2, y + 4, 5, "R") },
}
const sombrero = (c, x, y) => { c.rect(x - 6, y - 5, 14, 2, "h"); c.hline(x - 6, y - 4, 14, "H"); c.rect(x - 3, y - 9, 8, 4, "h"); c.hline(x - 3, y - 9, 8, "y"); c.hline(x - 3, y - 6, 8, "R"); c.px(x - 3, y - 8, "H"); c.px(x - 3, y - 7, "H") }

function caballo(c, p) {
  const V = volumen(p), alza = p.alto || 0, g = p.gira || 0, q = p.jinete, de = Math.abs(g) > 0.3
  let cab = null
  if (q && de) { // en la vuelta el jinete también tiene volumen
    const ro = CUERO ? "campera" : "lona", s = V.W(-1, 12.4), le = q.lean || 0, o = { g: 9, s: 1 }, pt = (x, y, z) => [s[0] + x + Math.sin(le) * y, s[1] + y * Math.cos(le), z]
    V.tramo(pt(0, 0, 0), pt(0, 9.5, 0), 3.9, 4.1, ro, { ...o, s: 1.12 }); for (const z of [-4.6, 4.6]) { V.tramo(pt(0, 9.6, z), pt(1.5, 4.6, z * 1.25), 2, 1.8, ro, o); V.tramo(pt(1.5, 4.6, z * 1.25), pt(7, 4.4, z * 0.3), 1.8, 1.5, ro, o); V.bola(pt(8, 4.5, z * 0.28), 1.6, "piel", o)
      V.tramo(pt(0, 0, z * 0.6), pt(6.4, -3.6, z * 1.65), 2.8, 2.3, "jean", { ...o, g: 10 }); V.tramo(pt(6.4, -3.6, z * 1.65), pt(5.2, -12, z * 1.75), 2.1, 1.8, "jean", { ...o, g: 10 }); V.tramo(pt(5, -13, z * 1.75), pt(8, -13.4, z * 1.75), 1.8, 1.5, "bota", { ...o, g: 10 }) }
    if (!SINMOCHILA) { for (const z of [-1.6, 1.6]) V.tramo(pt(-5.6, 1.6, z), pt(-5.6, 9, z), 2.4, 2.4, "mochila", { g: 11 }); V.tramo(pt(-5.4, 0.2, -4), pt(-5.4, 0.2, 4), 1.7, 1.7, "mochila", { g: 12 }) }
    cab = pt(0.6, 17, 0)
  }
  const { ve, tapa } = pintar(c, V, g, alza), at = (a) => { const [x, y] = ve(a); return [Math.floor(x), Math.floor(y)] }
  const raya = (a, b, k) => { const n = Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1], b[2] - a[2])); for (let i = 0; i <= n; i++) { const r = a.map((v, j) => mezc(v, b[j], i / n)); if (!tapa(r)) c.px(...at(r), k) } }
  // el cabezal de soga, el ojo y la lista
  const { H } = V; for (const l of [1, -1]) { const z = l * 2.4, ojo = H(4.6, 1.5, z), o = at(ojo); if (!tapa(ojo) && Math.cos(g + (p.ladea || 0)) * l > -0.75) { c.px(...o, "#140e0a"); const b = at(H(5.4, 1.5, z)); if (p.ojo) c.px(...b, "#f4eee0"); else c.px(o[0], o[1] - 1, PELO.cuero[4]) }
    if (!PELAJE) { raya(H(9, 2.4, l * 1.5), H(9, -2.4, l * 1.5), "#6e3a20"); raya(H(0.4, 2.6, l * 2), H(9, -1.8, l * 1.9), "#6e3a20"); raya(H(1, -3.4, l * 2), H(1, 2.4, l * 2), "#6e3a20") } const na = H(14.4, 0.4, l * 1.6); if (!tapa(na)) c.px(...at(na), "#1c120e") }
  if (de) { for (let u = 5; u < 12; u++) { const f = H(u, 2.4 - u * 0.05, 0); if (!tapa(f)) c.px(...at(f), PELO.media[u < 7 ? 0 : 1]) } }
  if (PELAJE) return
  if (!q) { for (const [b, z] of [[V.boca, 1.6], [V.boca2, -1.6]]) raya(b, [...V.W(5.8, 11.4), z], "#4a2a1a"); return }
  if (de) { for (const [b, z] of [[V.boca, 1.2], [V.boca2, -1.2]]) { const s = V.W(-1, 12.4); raya(b, [s[0] + 8 + (q.lean || 0) * 4, s[1] + 4, z], "#4a2a1a") }
    const [hx, hy] = at(cab), a = Math.abs(g), fr = g > 0; if (fr) (a < 1.25 ? CARA.tres(c, hx, hy, 1) : a < 1.9 ? CARA.frente(c, hx, hy) : CARA.tres(c, hx, hy, -1)); else CARA.atras(c, hx, hy, a < 1.25 ? 1 : a < 1.9 ? 0 : -1)
    sombrero(c, hx - 1, hy); return }
  const s = at([...V.W(-2, 11.6), 0]), pr = q
  tomero(c, { ox: s[0] - 18, oy: s[1] - groundHip({ legs: [[0, 0], [0, 0]] }), legs: [[0.95, 0.95], [1.0, 1.0]], ...pr })
  if (q.aim === undefined) { const x = q.arms[0], sh = P(s[0], s[1], Math.PI - (q.lean || 0), 11), el = P(...sh, x[0], 6), wr = P(...el, x[0] + x[1], 6), b = at(V.boca); c.line(...b, R(wr[0]), R(wr[1]), "#4a2a1a"); c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, "s") }
}

// ---------------- los pasos ----------------
// Solo, el caballo usa diez; con jinete, todos (menos come); los de la tropilla, cinco.
// Cada pata pisa una parte de la vuelta (pisa) y va para atrás a la velocidad del suelo, sin patinar; el resto vuelve por el aire, doblada.
const marcha = (t, { fase, pisa, largo, alza, corre = [0, 0], cuelga = 1 }) => fase.map((f, i) => { const u = (t - f + 4) % 1, m = i < 2, x0 = (m ? 11 : -13.5) + corre[m ? 0 : 1], A = largo / 2
  if (u < pisa) { const k = u / pisa; return [x0 + A - largo * k, 0, k > 0.82 ? (k - 0.82) * 2.6 : 0] }
  const s = (u - pisa) / (1 - pisa), e = suave(topa(s * 1.06, 0, 1)); return [x0 - A + largo * e, alza[m ? 0 : 1] * Math.sin(Math.PI * Math.pow(s, 0.85)), cuelga * (m ? 1.5 : 1.0) * Math.sin(Math.PI * Math.pow(Math.min(1, s * 1.08), 0.62)) + 0.45 * (1 - s) ** 3] })
const PARADO = [[13, 0], [9.2, 0], [-10.5, 0], [-16, 0]], aire = (...a) => a.map((q) => Object.assign([...q], { r: true })), S1 = (t, k = 1, f = 0) => Math.sin((t * k + f) * TAU)
const PASO = { fase: [0.75, 0.25, 0.5, 0], pisa: 0.62, largo: 25, alza: [4.5, 3.5] }, TROTE = { fase: [0, 0.5, 0.5, 0], pisa: 0.44, largo: 25, alza: [9, 6.5] }, GALOPE = { fase: [0.36, 0.5, 0, 0.13], pisa: 0.23, largo: 29, alza: [11, 9], corre: [2.5, 2] }
const ANDA = {
  // parado: respira, descansa una pata, sacude la cola a los dos lados y mueve las orejas
  quieto: [12, 6, (t, f) => ({ t, pie: [PARADO[0], PARADO[1], [-17, 0], [-11.5, 0.8, 0.6]], sube: 0.7 + 0.25 * S1(t), cuello: 0.8 + 0.03 * S1(t), cabeza: 0.95 + 0.04 * S1(t, 1, 0.2), cola: [0, 0, 0.1, 0.5, 0.75, 0.45, 0, -0.18, -0.1, 0, 0, 0][f], onda: 0.35, oreja: [0, 0, 0, 0, 0, 0, 0.5, 0.6, 0.1, 0, 0, 0][f] })],
  // baja la cabeza, resopla contra el piso y la levanta
  agacha: [16, 7, (t, f) => { const k = [0, 0.15, 0.45, 0.75, 0.95, 1, 1, 0.94, 1, 1, 0.95, 0.75, 0.45, 0.2, 0.05, 0][f]; return { t, pie: [[13, 0], [9.5, 0], PARADO[2], PARADO[3]], inc: -0.05 * k, cuello: mezc(0.82, -0.5, k), cabeza: mezc(0.95, 1.18, k) + (f > 5 && f < 10 ? 0.07 * (f % 2) : 0), cola: 0.25 * S1(t, 2), onda: 0.3, oreja: 0.2 * k, boca: f > 6 && f < 10 ? 0.6 : 0 } }],
  // cabecea y sacude la crin
  cabecea: [10, 11, (t, f) => { const k = [0.1, 0.7, 1, 0.2, -0.5, 0.6, 0.9, 0, -0.35, -0.1][f]; return { t, pie: [PARADO[0], f > 2 && f < 7 ? [14, 3 + (f % 2) * 2, 0.9] : PARADO[1], PARADO[2], PARADO[3]], cuello: 0.85 + 0.16 * k, cabeza: 0.9 - 0.42 * k, cola: 0.35 * S1(t, 2), onda: 0.5, oreja: 0.4, viento: 0.35 + 0.3 * Math.abs(k) } }],
  mira: [12, 6, (t, f) => { const k = [0, 0.3, 0.7, 1, 1, 1, 1, 1, 0.9, 0.6, 0.25, 0][f]; return { t, pie: PARADO, sube: 0.7, cuello: 0.86 + 0.05 * k, cabeza: 0.9 - 0.1 * k, ladea: 0.95 * k, cola: [0, 0, 0, 0, 0.3, 0.6, 0.3, -0.1, 0, 0, 0, 0][f], onda: 0.3, oreja: f === 5 ? 0.5 : 0 } }],
  camina: [12, 11, (t) => ({ t, pie: marcha(t, PASO), sube: -0.7 + 0.35 * S1(t, 2, 0.1), cuello: 0.62 + 0.07 * S1(t, 2, 0.05), cabeza: 0.92 + 0.05 * S1(t, 2, 0.3), cola: 0.08 + 0.12 * S1(t), onda: 0.28 })],
  trota: [10, 14, (t) => ({ t, pie: marcha(t, TROTE), sube: -0.5 + 1.1 * S1(t, 2, 0.62), cuello: 0.85 + 0.02 * S1(t, 2), cabeza: 0.98, cola: 0.4 + 0.08 * S1(t, 2), onda: 0.3, viento: 0.4 })],
  galopa: [12, 18, (t) => ({ t, pie: marcha(t, GALOPE), inc: 0.085 * S1(t, 1, -0.42), sube: -1 + 1.6 * S1(t, 1, 0.42), cuello: 0.6 + 0.12 * S1(t, 1, -0.4), cabeza: 0.62 + 0.06 * S1(t, 1, -0.3), cola: 1.05 + 0.12 * S1(t, 1, 0.2), colap: -1.5, onda: 0.35, viento: 1, oreja: 0.55 })],
  // la frenada: se sienta atrás, clava las manos adelante y levanta la cabeza
  frena: [6, 14, (t, f) => ({ t, pie: [[17 + f % 2, 0], [20 - f % 2, 0], [-6 + f % 2, 0], [-2 - (f % 2), 0]], inc: 0.2, sube: -4.2 + 0.4 * (f % 2), cuello: 0.98 + 0.05 * S1(t, 2), cabeza: 0.62 + 0.06 * S1(t, 2, 0.2), cola: 0.55, colap: -0.9, onda: 0.5, viento: 0.5, oreja: 0.7, boca: 1 })],
  encabrita: [8, 10, (t, f) => { const k = [0.25, 0.65, 0.95, 1, 1, 0.85, 0.5, 0.15][f], s = f % 2 ? 2 : 0; return { t, x: -5 * k, pie: k < 0.3 ? [[13, 2, 0.3], [15, 4, 0.6], [-10, 0], [-13, 0]] : [Object.assign([8 + s, -9 + s, 1.3], { r: true }), Object.assign([12 - s, -6 - s, 1.2], { r: true }), [-11 - 1 * k, 0], [-14 - 1 * k, 0]], inc: 0.72 * k, sube: 3.5 * k, cuello: 0.72, cabeza: 0.75, cola: 0.35, onda: 0.4, ojo: true, oreja: 1, viento: 0.6, boca: 1 } }],
  // el salto, copiado del video: junta las patas, empuja con las de atrás, dobla las manos, se arquea, estira las manos y cae
  salta: [10, 12, (t, f) => { const inc = [0.2, 0.46, 0.44, 0.3, 0.14, 0, -0.14, -0.28, -0.32, -0.16][f]
    const m = [[[2, -13, 1.2], [6, -13, 1.3]], [[5, -9, 1.7], [8, -8, 1.8]], [[5, -6, 2.1], [8, -5, 2.2]], [[5, -6, 2.2], [8, -5, 2.3]], [[6, -6, 2.1], [9, -5.5, 2.1]], [[8, -9, 1.5], [11, -8, 1.4]], [[10, -15, 0.7], [13, -13, 0.7]], [[7, -19, 0.2], [11, -18, 0.2]], [[3, -21, 0], [8, -21, 0]], [[-3, -21, 0.3], [4, -21, 0]]][f]
    const a = [[[4, -26, 0], [1, -26, 0]], [[-6, -27, 0.3], [-9, -27, 0.4]], [[-14, -23, 0.9], [-17, -21, 1]], [[-14, -20, 1.2], [-17, -18, 1.3]], [[-10, -17, 1.4], [-13, -15, 1.5]], [[-6, -15, 1.4], [-9, -14, 1.5]], [[-5, -14, 1.3], [-9, -13, 1.4]], [[-8, -15, 1.3], [-12, -14, 1.4]], [[-7, -18, 1.1], [-11, -17, 1.2]], [[2, -22, 0.6], [-2, -22, 0.7]]][f]
    return { t, pie: aire(...m, ...a), inc, sube: [-1, 2, 2, 1, 0, 0, 0, 0, 0, -1][f], cuello: [0.72, 0.62, 0.5, 0.42, 0.4, 0.45, 0.55, 0.7, 0.8, 0.75][f], cabeza: [0.8, 0.78, 0.75, 0.75, 0.78, 0.8, 0.78, 0.72, 0.7, 0.75][f], cola: [0.5, 0.3, 0.25, 0.3, 0.5, 0.8, 1.1, 1.4, 1.5, 1.2][f], colap: [-0.3, -0.1, 0, -0.1, -0.4, -0.8, -1.3, -1.8, -1.9, -1.3][f], onda: 0.25, viento: [0.6, 0.5, 0.5, 0.8, 1, 1, 1, 0.8, 0.6, 0.7][f], oreja: 0.35 } }],
  come: [12, 5, (t, f) => ({ t, pie: [[15, 0], [8.5, 0], PARADO[2], PARADO[3]], inc: -0.07, cuello: -0.72 + 0.02 * S1(t), cabeza: 1.16 + 0.05 * S1(t, 3), cola: [0, 0.1, 0.5, 0.7, 0.3, -0.15, 0, 0, 0, 0, 0, 0][f], onda: 0.35, boca: f % 3 ? 0 : 0.7 })],
  // la media vuelta: gira sobre las patas de atrás, el cogote va primero. De frente a quien mira, y la otra mitad del círculo, de espaldas
  gira: [10, 16, (t, f) => vuelta(t, f, 1)],
  giratras: [10, 16, (t, f) => vuelta(t, f, -1)],
}
const vuelta = (t, f, l) => { const k = (f + 1) / 11, u = t * 2; return { t: u, gira: l * Math.PI * (k * 0.75 + 0.25 * suave(k)), ladea: l * 0.5 * Math.sin(Math.PI * Math.min(1, k * 1.05)), pie: marcha(u % 1, { ...PASO, largo: 11, alza: [8, 4], pisa: 0.55 }).map(([x, y, c], i) => [x + (i < 2 ? 1 : 3), y, c]), inc: 0.07 * Math.sin(Math.PI * k), sube: 0.4 * S1(u, 2), cuello: 0.88, cabeza: 1.0, cola: 0.25, onda: 0.45, viento: 0.35, oreja: 0.3 } }
for (const n of ["quieto", "agacha", "cabecea", "mira", "camina", "trota", "galopa", "encabrita", "come", "gira"]) { const [frames, fps, fn] = ANDA[n]; g8("caballo_" + n, { ...TC, frames, fps }, (c) => caballo(c, fn(c.frame / frames, c.frame))) }
for (const n of ["quieto", "come", "trota", "galopa", "gira"]) { const [frames, fps, fn] = ANDA[n]; g8("zaino_" + n, { ...TC, frames, fps }, (c) => { PELAJE = ZAINO; try { return caballo(c, fn(c.frame / frames, c.frame)) } finally { PELAJE = null } }) }
const MONTADO = (pre, cuero, n, de, jinete) => { const [frames, fps, fn] = ANDA[de], full = pre + n
  g8(full, { ...TC, frames, fps }, (c) => { CUERO = cuero; ANIM = { name: "tomero_" + n, full, c }; try { return caballo(c, { ...fn(c.frame / frames, c.frame), jinete: jinete(c.frame / frames, c.frame) }) } finally { CUERO = false } }) }
const BRAZOS = [[0.75, 0.75], [0.6, 0.9]] // con algo pesado contra el pecho
const RIENDA = [[0.62, 1.0], [0.5, 1.05]]
for (const [pre, cuero] of [["tomero_", false], ["tomerocuero_", true]]) {
  for (const [n, de] of [["mquieto", "quieto"], ["magacha", "agacha"], ["mcabecea", "cabecea"], ["mmira", "mira"]]) MONTADO(pre, cuero, n, de, (t) => ({ lean: n === "magacha" ? 0.1 * Math.sin(t * Math.PI) : 0.02, arms: RIENDA, head: t > 0.5 ? 1 : 0 }))
  MONTADO(pre, cuero, "mcamina", "camina", (t) => ({ lean: 0.05 + 0.03 * S1(t, 2), arms: RIENDA, head: 0 }))
  MONTADO(pre, cuero, "mtrota", "trota", (t) => ({ lean: 0.14 + 0.04 * S1(t, 2), hy: S1(t, 1) > 0 ? -2 : 0, arms: RIENDA, head: 0 })) // se levanta en los estribos, un tranco sí y uno no
  MONTADO(pre, cuero, "mgalopa", "galopa", (t) => ({ lean: 0.4 + 0.07 * S1(t), hy: -1, legs: [[1.15, 1.25], [1.2, 1.3]], arms: [[0.95 + 0.12 * S1(t), 0.7], [0.85, 0.75]], head: 0 }))
  MONTADO(pre, cuero, "mfrena", "frena", (t, f) => ({ lean: -0.22 + 0.03 * (f % 2), legs: [[1.2, 0.7], [1.25, 0.75]], arms: [[0.8, 0.95], [0.7, 1.0]], head: 1 }))
  MONTADO(pre, cuero, "mencabrita", "encabrita", (t, f) => ({ lean: 0.1 + [0.1, 0.35, 0.55, 0.6, 0.6, 0.5, 0.3, 0.12][f], arms: [[1.1, 0.5], [1.0, 0.55]], head: 1 }))
  MONTADO(pre, cuero, "msalta", "salta", (t, f) => ({ lean: [0.4, 0.6, 0.62, 0.55, 0.45, 0.35, 0.2, 0.05, 0, 0.15][f], hy: f > 1 && f < 6 ? -2 : 0, legs: [[1.15, 1.25], [1.2, 1.3]], arms: [[1.0, 0.55], [0.9, 0.6]], head: 0 }))
  MONTADO(pre, cuero, "mtira", "galopa", (t) => ({ lean: 0.2 + 0.05 * S1(t), aim: -0.12, flash: 0, arms: RIENDA }))
  MONTADO(pre, cuero, "mtiraq", "camina", () => ({ lean: 0.04, aim: -0.1, flash: 0, arms: RIENDA })) // tira al paso o parado
  MONTADO(pre, cuero, "mgira", "gira", () => ({ lean: 0.05, arms: RIENDA })); MONTADO(pre, cuero, "mgiratras", "giratras", () => ({ lean: 0.05, arms: RIENDA }))
  // a pie: clava una tabla, aguanta una entrada con el cuerpo y come sentado
  const pie = (n, o, fn) => { const full = pre + n; g8(full, { ...T, ...o }, (c) => { CUERO = cuero; ANIM = { name: "tomero_" + n, full, c }; try { return fn(c) } finally { CUERO = false } }) }
  pie("clava", { frames: 8, fps: 13 }, (c) => { const k = [0, 0.35, 0.8, 1, 0.55, 0, 0, 0][c.frame]; tomero(c, { hy: 1, lean: 0.12 - 0.12 * k, legs: [[0.35, 0.2], [-0.35, 0.1]], arms: [[1.5 + 0.9 * k, 0.45 + 1.0 * k], [1.62, 0.15]], head: 0 }) })
  pie("aguanta", { frames: 8, fps: 10 }, (c) => { const s = Math.sin(c.phase * TAU), e = c.frame === 3 ? 2 : 0; tomero(c, { hy: 3, hx: -e, lean: 0.52 + 0.04 * s, legs: [[0.35, 0.65], [-0.75, 0.15]], arms: [[1.25, 0.3 + 0.05 * s], [1.05, 0.35]], head: c.frame === 3 ? 1 : 0 }) })
  pie("trae", { frames: 12, fps: 12 }, (c) => tomero(c, { ...walkPose12(c.frame), lean: 0.02, arms: BRAZOS }))
  pie("traeq", { frames: 6, fps: 5 }, (c) => tomero(c, { lean: 0.02, hy: 1, legs: [[0.14, 0.08], [-0.14, 0.06]], arms: BRAZOS, head: c.frame > 2 ? 1 : 0 }))
  pie("cena", { frames: 12, fps: 5 }, (c) => { const f = c.frame, k = [0, 0, 0.4, 0.9, 1, 0.7, 0.2, 0, 0, 0, 0, 0][f]; tomero(c, { hy: 5, lean: 0.12 - 0.04 * k, legs: [[1.4, 1.4], [1.25, 1.35]], arms: [[0.7 + 0.25 * k, 0.9 + 1.15 * k], [0.7, 0.95]], head: k > 0.5 ? 0 : 1 }) })
}

// ---------------- los animales, secos: el cuero pegado a los huesos, sin una gota ----------------
const seca = (n, K, o) => g8(n, { w: o.w, h: o.h, outline: "k", frames: 1 }, (c) => { const s = o.s, Y = o.h - 3, X = (a) => R(a * s) + 4, Z = (b) => R(Y - b * s)
  c.poly([X(10), Z(0), X(8), Z(9), X(14), Z(15), X(26), Z(12), X(38), Z(15), X(47), Z(12), X(50), Z(4), X(48), Z(0)], K[0]) // el costillar
  c.poly([X(14), Z(4), X(26), Z(6), X(36), Z(4), X(34), Z(0), X(14), Z(0)], K[1])
  for (let i = 0; i < 6; i++) { const x = 27 + i * 3; c.line(X(x), Z(13), X(x + 2), Z(4), K[1]); c.line(X(x + 1), Z(13), X(x + 3), Z(5), K[2]) }
  c.line(X(12), Z(13), X(17), Z(14), K[2]); c.line(X(40), Z(14), X(46), Z(11), K[2])
  for (const [a, b, d, e, f, g] of [[12, 3, 2, 5, -2, 1], [14, 2, 6, 1, 1, 0], [44, 3, 54, 4, 61, 1], [46, 2, 55, 1, 62, 0]]) { c.line(X(a), Z(b), X(d), Z(e), K[0], 3); c.line(X(d), Z(e), X(f), Z(g), K[1], 2); c.px(X(f), Z(g), "#1c1814") } // las patas duras
  c.line(X(47), Z(9), X(57), Z(8), K[0], 5); c.line(X(48), Z(6), X(57), Z(6), K[1], 2) // el cogote
  c.poly([X(56), Z(12), X(62), Z(11), X(70), Z(5), X(69), Z(2), X(60), Z(3), X(55), Z(6)], K[3] || K[0]); c.px(X(61), Z(8), "#0a0808"); c.px(X(62), Z(8), "#0a0808"); c.line(X(66), Z(3), X(69), Z(3), "#d8cdb4") // la cuenca vacía y los dientes
  if (o.cuernos) { c.line(X(57), Z(12), X(55), Z(17), "#d8cdb4", 2); c.line(X(59), Z(12), X(61), Z(17), "#b8ac92", 2) }
  if (o.manchas) for (const [a, b, r] of [[18, 10, 4], [40, 9, 3], [31, 12, 2]]) c.ellipse(X(a), Z(b), R(r * s), R(r * s * 0.7), K[4])
})
seca("seco_vaca", ["#cfc3aa", "#8e8068", "#ece2ca", "#cfc3aa", "#4a3a30"], { w: 86, h: 26, s: 1.12, cuernos: true, manchas: true })
seca("seco_vaca2", ["#6e4a34", "#3e281c", "#94684a", "#d8cdb4"], { w: 86, h: 26, s: 1.08, cuernos: true })
seca("seco_oveja", ["#b8b0a0", "#7c7464", "#d6cebc", "#3a3230"], { w: 52, h: 18, s: 0.66 })
g8("seco_gallina", { w: 20, h: 11, outline: "k", frames: 1 }, (c) => { c.ellipse(8, 6, 6, 3, "#a8583a"); c.hline(4, 7, 8, "#6e3424"); c.line(3, 4, 1, 1, "#6e3424"); c.line(5, 4, 4, 1, "#a8583a"); c.line(13, 7, 17, 8, "#a8583a", 2); c.px(17, 7, "#c83a30"); c.px(18, 9, "#d8a850"); c.line(7, 8, 9, 10, "#d8a850") })

// ---------------- lo que se lleva en brazos ----------------
const cosa = (n, w, h, fn) => g8("cosa_" + n, { w, h, outline: "k", frames: 1 }, fn)
cosa("tablas", 40, 12, (c) => { for (const [x, y, w, k, s] of [[3, 2, 33, "#a07c50", "#c49c6a"], [1, 5, 36, "#8a6840", "#ac8456"], [4, 8, 33, "#785834", "#9a7448"]]) { c.rect(x, y, w, 3, k); c.hline(x, y, w, s); c.px(x + 2, y + 1, "#2e2620"); c.px(x + w - 3, y + 1, "#2e2620") } })
cosa("lena", 28, 15, (c) => { for (const [x, y] of [[2, 9], [4, 6], [3, 3], [1, 6]]) { c.line(x, y + 1, x + 22, y, "#6e4e34", 4); c.hline(x + 2, y - 1, 18, "#94704c"); c.rect(x + 21, y - 1, 3, 3, "#d0ac7c"); c.px(x + 22, y, "#8a6440") } })
cosa("agua", 16, 20, (c) => { c.rect(2, 5, 12, 13, "#5c9cc4"); c.rect(3, 6, 3, 11, "#9ccce4"); c.rect(11, 5, 3, 13, "#3a7098"); c.hline(2, 9, 12, "#3a7098"); c.hline(2, 13, 12, "#3a7098"); c.rect(5, 2, 6, 3, "#4a88b0"); c.rect(6, 1, 4, 2, "#e4e8e8") })
cosa("comida", 22, 16, (c) => { c.rect(4, 2, 5, 5, "#b83a30"); c.hline(4, 2, 5, "#d8d4c8"); c.rect(10, 1, 5, 6, "#d8b048"); c.hline(10, 1, 5, "#d8d4c8"); c.rect(16, 3, 3, 4, "#4a7a48"); c.rect(1, 6, 20, 9, "#9a7448"); c.hline(1, 6, 20, "#c49c6a"); c.hline(1, 10, 20, "#6e5030"); c.vline(5, 6, 9, "#6e5030"); c.vline(16, 6, 9, "#6e5030") })
cosa("nafta", 16, 19, (c) => { c.rect(2, 5, 12, 12, "#b23a2c"); c.rect(3, 6, 2, 10, "#d8604a"); c.rect(11, 5, 3, 12, "#7a2018"); c.line(5, 7, 11, 15, "#7a2018"); c.line(11, 7, 5, 15, "#7a2018"); c.rect(4, 2, 6, 2, "#7a2018"); c.rect(10, 1, 3, 4, "#2e2622") })
sheet("caballo", N8, { pad: 1 })
