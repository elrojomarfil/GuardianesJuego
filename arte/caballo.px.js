// Tunuyán: el caballo ensillado, solo y con el Tomero arriba; los animales secos; y lo que se lleva en brazos.
// Se pega atrás de personajes.px.js (el Tomero y sus colores): ver tools/arte/tunuyan.sh. Miran a la derecha; el juego los espeja.
const N8 = [], g8 = (n, o, fn) => { N8.push(n); anim(n, o, fn) }
const TC = { w: 104, h: 88, outline: "k" }, SUE = 84, TAU = Math.PI * 2
const BAYO = ["#a87e4c", "#74522e", "#c9a26a"], CRIN = ["#2c221c", "#17110e", "#4a3a30"]

// patas: [mano de allá, mano de acá, pata de allá, pata de acá], cada una [ángulo, cuánto se dobla]. inc: el cuerpo que se levanta de adelante.
function caballo(c, p) {
  const inc = p.inc || 0, ux = Math.cos(inc), uy = -Math.sin(inc), vx = Math.sin(inc), vy = Math.cos(inc)
  const mide = (by) => { const W = (a, b) => [47 + (p.x || 0) + ux * a + vx * b, by + uy * a + vy * b]
    const mano = ([a, k]) => { const o = W(14, 5), r = P(...o, a, 11), n = P(...r, a - k, 11), q = P(...n, a - k * 1.15 + 0.3, 4); return [o, r, n, q] }
    const pata = ([a, k]) => { const o = W(-15, 3), r = P(...o, 0.32 + a, 11), n = P(...r, -0.62 + a * 0.9 - k * 0.5, 11), q = P(...n, 0.08 + a + k * 0.45, 10), h = P(...q, 0.3 + a * 0.6 - k * 0.3, 3); return [o, r, n, q, h] }
    return { W, L: [mano(p.patas[0]), mano(p.patas[1]), pata(p.patas[2]), pata(p.patas[3])] } }
  let by = SUE - 34 - (p.alto || 0), m = mide(by)
  const baja = Math.max(...m.L.map((l) => l[l.length - 1][1])), piso = SUE - (p.alto || 0) // que ninguna atraviese el piso, y que en el envión no quede muy en el aire
  if (baja > piso) by -= baja - piso; else if (baja < piso - (p.vuela || 0)) by += piso - (p.vuela || 0) - baja
  m = mide(by); const { W, L } = m, [M, S, l] = BAYO
  const seg = (a, b, w, k) => c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), k, w)
  const pinta = (i, lejos) => { const q = L[i], A = lejos ? S : M, Z = lejos ? "#5c4024" : S, casco = lejos ? "#1c1814" : "#2e2822", media = lejos ? CRIN[1] : CRIN[0]
    if (i < 2) { seg(q[0], q[1], 6, Z); seg(q[0], q[1], 5, A); seg(q[1], q[2], 4, Z); seg(q[1], q[2], 3, media); seg(q[2], q[3], 4, casco) }
    else { seg(q[0], q[1], 11, Z); seg(q[0], q[1], 10, A); seg(q[1], q[2], 6, Z); seg(q[1], q[2], 5, A); seg(q[2], q[3], 4, Z); seg(q[2], q[3], 3, media); seg(q[3], q[4], 4, casco) } }
  // la cola
  const co = W(-23, -5), cu = p.cola || 0; for (let i = 0; i < 20; i++) { const t = i / 20, a = -0.55 * (1 - t) - cu * (0.5 + t * 0.6), q = [co[0] - 1 + Math.sin(a) * i, co[1] + Math.cos(a) * i]; c.hline(R(q[0]) - R(1 + 2 * Math.sin(t * 3)), R(q[1]), R(2 + 3 * Math.sin(t * 3)), i % 5 ? CRIN[0] : CRIN[2]) }
  pinta(0, true); pinta(2, true)
  // el cuerpo: anca, panza y pecho
  const f = (l) => l.flatMap(([a, b]) => W(a, b).map(R))
  c.poly(f([[-23, -4], [-20, -9], [-14, -10], [-6, -8], [6, -8], [12, -10], [18, -8], [23, -3], [22, 4], [17, 8], [8, 9], [-6, 8], [-13, 6], [-21, 5], [-24, 1]]), M)
  c.poly(f([[-20, 4], [-12, 5], [-5, 6], [8, 7], [17, 5], [21, 2], [20, 6], [16, 8], [8, 9], [-6, 8], [-13, 6]]), S)
  c.line(...f([[-19, -8], [-13, -9]]), l); c.line(...f([[-20, -6], [-12, -7]]), l); c.line(...f([[13, -6], [19, -3]]), l)
  for (const a of [0, 4, 8]) c.line(...f([[a, 1], [a - 1, 5]]), S) // las costillas, apenas
  pinta(1, false); pinta(3, false)
  // el cuello y la cabeza
  const cl = p.cuello ?? 0.82, cz = W(16, -4), poll = [cz[0] + Math.cos(cl + inc) * 19, cz[1] - Math.sin(cl + inc) * 19], n = [Math.sin(cl + inc), Math.cos(cl + inc)] // n: hacia la garganta
  const a = W(8, -9), b = W(22, 2); c.poly([a, [poll[0] - n[0] * 3, poll[1] - n[1] * 3], [poll[0] + n[0] * 5, poll[1] + n[1] * 5], b].flatMap((q) => q.map(R)), M)
  c.line(R(b[0]) - 1, R(b[1]), R(poll[0] + n[0] * 5), R(poll[1] + n[1] * 5), S, 2)
  c.line(R(a[0]) + 4, R(a[1]) + 2, R(poll[0]), R(poll[1]) + 1, l)
  const h = p.cabeza ?? 0.72, d = [Math.cos(h - inc * 0.4), Math.sin(h - inc * 0.4)], g = [-d[1], d[0]], H = (u, v) => [R(poll[0] + d[0] * u + g[0] * v), R(poll[1] + d[1] * u + g[1] * v)]
  c.poly([...H(-2, -3), ...H(6, -3), ...H(15, -1), ...H(16, 2), ...H(14, 4), ...H(8, 4), ...H(3, 7), ...H(-2, 5)], M); c.line(...H(3, 6), ...H(9, 4), S); c.line(...H(2, -2), ...H(12, -1), l)
  c.line(...H(13, 0), ...H(15, 3), "#4a3626", 3); c.px(...H(15, 0), "#0e0c0a"); c.px(...H(5, 0), "#0e0c0a"); c.px(...H(6, 0), p.ojo ? "#f4eee0" : "#0e0c0a") // el morro y el ojo: con miedo se le ve el blanco
  const o = p.oreja || 0; c.line(...H(-1, -3), ...H(-2 - 2 * o, -5 + 2 * o), M, 2); c.px(...H(-1 - 2 * o, -4 + 2 * o), S)
  for (let i = 0; i <= 16; i++) { const t = i / 16, x = a[0] + (poll[0] - n[0] * 3 - a[0]) * t, y = a[1] + (poll[1] - n[1] * 3 - a[1]) * t, w = 3 + (i * 7 % 3); c.hline(R(x - w * 0.6 - (p.viento || 0) * 3 * t), R(y), R(w), i % 4 === 1 ? CRIN[2] : CRIN[0]) }
  c.line(...H(0, -3), ...H(4, 0), CRIN[0], 2)
  // el cabezal y las riendas
  c.line(...H(9, -2), ...H(9, 4), "#3c2418"); c.line(...H(0, -3), ...H(9, 3), "#3c2418")
  const boca = H(11, 4)
  // el recado: el mandil, los bastos, el pellón y el estribo
  c.poly(f([[-9, -9], [6, -9], [7, 3], [-10, 3]]), "#7c2a26"); c.line(...f([[-10, 2], [7, 2]]), "#d8c49a"); c.line(...f([[-9, -4], [7, -4]]), "#9c3a34")
  c.poly(f([[-8, -12], [-5, -13], [3, -12], [6, -13], [6, -8], [-9, -8]]), "#d6cbb0"); c.line(...f([[-8, -9], [6, -9]]), "#a89c80"); c.line(...f([[-1, -8], [-1, 8]]), "#4a3020", 2)
  if (!p.jinete) { const e = W(1, 7); c.line(R(W(1, -8)[0]), R(W(1, -8)[1]), R(e[0]), R(e[1]), "#4a3020"); c.box(R(e[0]) - 1, R(e[1]), 4, 4, "#8c8478"); c.line(...boca, ...f([[8, -10]]), "#3c2418"); return }
  const s = W(-2, -11), q = p.jinete
  tomero(c, { ox: s[0] - 18, oy: s[1] - groundHip({ legs: [[0, 0], [0, 0]] }), legs: [[0.95, 0.95], [1.0, 1.0]], ...q })
  if (q.aim === undefined) { const x = q.arms[0], sh = P(s[0], s[1], Math.PI - (q.lean || 0), 11), el = P(...sh, x[0], 6), wr = P(...el, x[0] + x[1], 6); c.line(...boca, R(wr[0]), R(wr[1]), "#3c2418") }
}

// ---------------- los pasos ----------------
const paso8 = (t, amp, dob, fases) => fases.map((f, i) => { const q = (t + f) * TAU; return [amp * Math.sin(q) + (i < 2 ? 0 : -0.05), dob * Math.max(0, Math.cos(q)) * (i < 2 ? 1 : 0.8)] })
const ANDA = {
  quieto: [8, 5, (t) => { const s = Math.sin(t * TAU); return { patas: [[0.04, 0], [-0.05, 0], [0.1, 0], [-0.1, 0]], cuello: 0.8 + 0.03 * s, cabeza: 0.78 + 0.05 * s, cola: 0.25 * Math.sin(t * TAU * 2), oreja: t > 0.7 ? 0.5 : 0 } }],
  camina: [8, 9, (t) => ({ patas: paso8(t, 0.42, 0.75, [0.75, 0.25, 0.5, 0]), cuello: 0.74 + 0.06 * Math.sin(t * TAU * 2), cabeza: 0.8, cola: 0.15 + 0.1 * Math.sin(t * TAU) })],
  galopa: [8, 15, (t) => ({ patas: paso8(t, 0.92, 1.35, [0.5, 0.38, 0.08, 0]), inc: 0.1 * Math.sin(t * TAU + 0.6), vuela: 4, cuello: 0.55 - 0.1 * Math.sin(t * TAU + 0.6), cabeza: 0.5, cola: 1.0 + 0.15 * Math.sin(t * TAU), viento: 1, oreja: 0.6 })],
  encabrita: [6, 9, (t, f) => { const k = [0.3, 0.75, 1, 1, 0.8, 0.35][f], s = f % 2 ? 0.25 : 0; return { x: -5 * k, patas: [[1.0 * k + s, 1.7 * k], [1.35 * k - s, 1.9 * k], [-0.35 * k, 0.3 * k], [-0.2 * k, 0.35 * k]], inc: 0.62 * k, cuello: 0.75, cabeza: 0.5, cola: 0.5, ojo: true, oreja: 1, viento: 0.6 } }],
  salta: [6, 12, (t, f) => { const k = [0.3, 0.9, 0.5, 0, -0.5, -0.2][f], r = [0.5, 1.2, 1.5, 1.4, 0.4, 0.2][f]; return { patas: [[0.7, r * 1.2], [0.85, r * 1.2], [-0.7 + 0.35 * (f > 3 ? 1 : 0), f > 2 ? 1.0 : 0.1], [-0.55, f > 2 ? 1.0 : 0.15]], inc: 0.34 * k, vuela: 0, cuello: 0.6, cabeza: 0.45, cola: 1.0, viento: 1, oreja: 0.4 } }],
  come: [8, 4, (t) => ({ patas: [[0.16, 0], [-0.1, 0], [0.1, 0], [-0.12, 0]], cuello: -0.72 + 0.03 * Math.sin(t * TAU), cabeza: 1.25 + 0.06 * Math.sin(t * TAU * 2), cola: 0.3 * Math.sin(t * TAU) })],
}
for (const n in ANDA) { const [frames, fps, fn] = ANDA[n]; g8("caballo_" + n, { ...TC, frames, fps }, (c) => caballo(c, fn(c.frame / frames, c.frame))) }
const MONTADO = (pre, cuero, n, de, jinete) => { const [frames, fps, fn] = ANDA[de], full = pre + n
  g8(full, { ...TC, frames, fps }, (c) => { CUERO = cuero; ANIM = { name: "tomero_" + n, full, c }; try { return caballo(c, { ...fn(c.frame / frames, c.frame), jinete: jinete(c.frame / frames, c.frame) }) } finally { CUERO = false } }) }
const BRAZOS = [[0.75, 0.75], [0.6, 0.9]] // con algo pesado contra el pecho
const RIENDA = [[0.62, 1.0], [0.5, 1.05]]
for (const [pre, cuero] of [["tomero_", false], ["tomerocuero_", true]]) {
  MONTADO(pre, cuero, "mquieto", "quieto", (t) => ({ lean: 0.02, arms: RIENDA, head: t > 0.5 ? 1 : 0 }))
  MONTADO(pre, cuero, "mcamina", "camina", (t) => ({ lean: 0.06 + 0.03 * Math.sin(t * TAU * 2), arms: RIENDA, head: 0 }))
  MONTADO(pre, cuero, "mgalopa", "galopa", (t) => ({ lean: 0.42 + 0.07 * Math.sin(t * TAU), hy: 0, legs: [[1.15, 1.25], [1.2, 1.3]], arms: [[0.95 + 0.12 * Math.sin(t * TAU), 0.7], [0.85, 0.75]], head: 0 }))
  MONTADO(pre, cuero, "mencabrita", "encabrita", (t, f) => ({ lean: 0.1 + [0.1, 0.4, 0.6, 0.6, 0.4, 0.15][f], arms: [[1.1, 0.5], [1.0, 0.55]], head: 1 }))
  MONTADO(pre, cuero, "msalta", "salta", (t, f) => ({ lean: [0.4, 0.62, 0.5, 0.3, 0.05, 0.15][f], legs: [[1.15, 1.25], [1.2, 1.3]], arms: [[1.0, 0.55], [0.9, 0.6]], head: 0 }))
  MONTADO(pre, cuero, "mtira", "galopa", (t) => ({ lean: 0.2 + 0.05 * Math.sin(t * TAU), aim: -0.12, flash: 0, arms: RIENDA }))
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
