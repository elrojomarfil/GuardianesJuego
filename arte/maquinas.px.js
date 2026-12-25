// Las máquinas del Cap. 7 (El encuentro): los drones que levantan los cuerpos y el mecatrónico, con lo que lleva adentro.
// Hueso, tubos y órganos, como la nave (herramientas/tormenta.py). Van en su hoja aparte: ver tools/arte/cap7.sh. Miran a la derecha.
pal({ k: "#0b0c12" })
const R = Math.round, H = ["#a89a7c", "#6b604c", "#d6caa8", "#40382e"], F = ["#39424c", "#20262e", "#5c6a76"], C = ["#8a4650", "#552a34", "#b46a70"], T = ["#2f625e", "#1b3c3e", "#4e8e84"], L = ["#5cf0a0", "#d8ffe6", "#1f8a5c"]
const P = (p, a, l) => [p[0] + Math.sin(a) * l, p[1] + Math.cos(a) * l], M = (a, b, t) => a + (b - a) * t, S = (a, b, t) => { t = Math.max(0, Math.min(1, (t - a) / (b - a))); return t * t * (3 - 2 * t) }
const lin = (c, a, b, k, w = 1) => c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), k, w), pol = (c, q, k) => c.poly(q.flat().map(R), k)
const hueso = (c, a, b, w, k = H) => { lin(c, a, b, k[1], w); lin(c, [a[0] + 0.5, a[1] - 0.5], [b[0] + 0.5, b[1] - 0.5], k[0], Math.max(1, w - 2)); if (w > 4) lin(c, [a[0] + 1.5, a[1] - 1], [b[0] + 1.5, b[1] - 1], k[2], 1) }
const dobla = (a, b, l1, l2, lado) => { const dx = b[0] - a[0], dy = b[1] - a[1], d = Math.max(0.5, Math.min(l1 + l2 - 0.05, Math.hypot(dx, dy))), u = Math.atan2(dy, dx), q = Math.acos(Math.max(-1, Math.min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)))); return [a[0] + Math.cos(u - lado * q) * l1, a[1] + Math.sin(u - lado * q) * l1] }
const cable = (c, a, largo, onda, k, w = 1, tira = 0) => { let p = a; for (let i = 0; i < largo; i++) { const q = [a[0] + Math.sin(i * 0.42 + onda) * (0.4 + i * 0.13) + tira * i, a[1] + i]; lin(c, p, q, i % 4 === 3 ? k[1] : k[0], w); p = q } return p }

// ---------------- el dron: un cráneo de hueso con aletas que vibran y tres tentáculos que terminan en garra ----------------
const D = { w: 50, h: 46, outline: "k" }
// ala: hacia dónde va la vibración; ojo: 0 busca, 1 fija, -1 apagado; garra: 0 cuelgan, 1 se abren para adelante; a: inclinación
function dron(c, ps) {
  const x = 24 + (ps.x || 0), y = 17 + (ps.y || 0), a = ps.a || 0, g = ps.garra || 0, on = ps.onda || 0, U = (u, v) => [x + Math.cos(a) * u - Math.sin(a) * v, y + Math.sin(a) * u + Math.cos(a) * v]
  for (const s of [-1, 1]) for (let i = 0; i < 3; i++) { const b = U(-3 + i * 3, -5), e = U(-8 + i * 5 + s * 2, -13 + i - (ps.ala || 0) * s * 1.6); lin(c, b, e, s < 0 ? F[1] : T[0], 1) } // las aletas
  if (ps.roto !== 1) for (let i = 0; i < 3; i++) { const b = U(-5 + i * 5, 6), n = 13 - i
    if (g > 0.3) { const e = U(8 + i * 5, 14 + i * 2 - g * 5), m = [(b[0] + e[0]) / 2 - 3, (b[1] + e[1]) / 2 + 5]; lin(c, b, m, C[0], 2); lin(c, m, e, C[0], 1); for (const q of [-0.6, 0.5]) lin(c, e, U(8 + i * 5 + Math.cos(q) * 4, 14 + i * 2 - g * 5 + Math.sin(q) * 4), H[2], 1) }
    else { const e = cable(c, b, n, on + i * 1.8, C, 1, -(ps.vx || 0) * 0.18); lin(c, e, [e[0] - 1.6, e[1] + 3], H[0], 1); lin(c, e, [e[0] + 1.6, e[1] + 3], H[2], 1) } }
  pol(c, [U(-13, 1), U(-9, -6), U(0, -8), U(9, -6), U(14, 0), U(10, 5), U(1, 7), U(-9, 5)], H[1]); pol(c, [U(-12, 0), U(-8, -6), U(0, -8), U(9, -6), U(13, -1), U(8, 1), U(0, 2), U(-9, 2)], H[0]) // la coraza
  for (let i = 0; i < 4; i++) lin(c, U(-9 + i * 4, -6), U(-10 + i * 4, 2), H[1], 1)
  lin(c, U(-6, -7), U(7, -6), H[2], 1); lin(c, U(-11, 3), U(-3, 6), F[0], 2); lin(c, U(-7, 4), U(0, 6), F[2], 1)
  const o = U(8, 1); c.circ(R(o[0]), R(o[1]), 4, F[1]); c.circ(R(o[0]), R(o[1]), 3, F[0]) // el ojo
  if (ps.ojo >= 0) { c.circ(R(o[0]), R(o[1]), ps.ojo > 0 ? 3 : 2, ps.ojo > 0 ? L[0] : L[2]); c.rect(R(o[0]) - (ps.ojo > 0 ? 1 : 0), R(o[1]) - 1, ps.ojo > 0 ? 3 : 2, 2, ps.ojo > 0 ? L[1] : L[0]) } else c.rect(R(o[0]) - 1, R(o[1]) - 1, 2, 2, "#15191c")
  if (ps.roto) { lin(c, U(-2, -8), U(2, 0), "k", 1); lin(c, U(2, 0), U(-1, 5), "k", 1); lin(c, U(-1, -3), U(3, -2), C[2], 1); lin(c, U(3, 1), U(1, 3), C[0], 2) }
}
const NM = [], m7 = (n, o, fn) => { NM.push(n); anim(n, o, fn) }
m7("dron_vuela", { ...D, frames: 8, fps: 14 }, (c) => { const p = c.phase * Math.PI * 2; dron(c, { ala: c.frame % 2 ? 1 : -1, y: R(Math.sin(p)), onda: p, ojo: 0 }) })
m7("dron_carga", { ...D, frames: 6, fps: 14 }, (c) => { const p = c.phase * Math.PI * 2; dron(c, { ala: c.frame % 2 ? 1 : -1, onda: p * 2, ojo: 1, y: c.frame % 2 }) })
m7("dron_fija", { ...D, frames: 6, fps: 16 }, (c) => dron(c, { ala: c.frame % 2 ? 1 : -1, x: [0, 1, 0, -1, 0, 0][c.frame], a: -0.16, garra: 0.3 + c.frame * 0.12, ojo: c.frame % 3 ? 1 : 0 }))
m7("dron_baja", { ...D, frames: 4, fps: 14 }, (c) => dron(c, { ala: c.frame % 2 ? 1 : -1, a: 0.42, garra: 1, ojo: 1 }))
m7("dron_golpeado", { ...D, frames: 4, fps: 14 }, (c) => dron(c, { ala: 0, a: [-0.5, 0.4, -0.3, 0.2][c.frame], x: [-2, 1, -1, 0][c.frame], onda: c.frame * 2, ojo: c.frame % 2 ? 0 : -1, vx: 2 }))
m7("dron_cae", { ...D, frames: 6, fps: 12 }, (c) => dron(c, { ala: 0, a: c.frame * 0.35 - 0.3, onda: c.frame * 2, ojo: c.frame % 2 ? -1 : 0, roto: 2 }))
m7("dron_roto", { ...D, frames: 1 }, (c) => { dron(c, { a: 0.5, y: 20, ojo: -1, roto: 1 }); for (let i = 0; i < 3; i++) { const x = 8 + i * 5; lin(c, [x + 8, 40], [x - 2, 43 - (i % 2)], C[1], 2); lin(c, [x - 2, 43 - (i % 2)], [x - 6, 43], C[0], 1) } })

// ---------------- el mecatrónico ----------------
// Dos patas de hueso con pistones, el tórax como una coraza que se abre en dos, el cráneo largo de la nave y un brazo que es una garra.
const B = { w: 164, h: 142, outline: "k" }, SU = 139
const CELE = ["#9fbcc0", "#6c888e", "#c2d8d8"], PIEL = ["#b99a86", "#7f6458", "#d2b6a0"]
// pies: [[x, y] cerca, [x, y] lejos], cad [x, y], lean, garra [x, y], garra2 [x, y] (respecto del hombro), abre 0..1, cab, luz 0..1, tose: cuánto humea, agarra: garra cerrada 0..1, manoh: el de adentro mueve la mano
function mec(c, ps) {
  const h = [66 + (ps.cad?.[0] || 0), 84 + (ps.cad?.[1] || 0)], ln = ps.lean ?? 0.28, ab = ps.abre || 0, luz = ps.luz ?? 1, on = ps.onda || 0
  const U = (u, v) => [h[0] + Math.cos(ln) * u + Math.sin(ln) * v, h[1] + Math.sin(ln) * u - Math.cos(ln) * v] // u hacia adelante, v hacia arriba, desde la cadera
  const pata = (pie, lejos) => { const f = [pie[0], pie[1]], tob = [f[0] - 9, f[1] - 17], ca = [h[0] + (lejos ? 5 : -2), h[1] + 2], ro = dobla(ca, tob, 27, 26, 1), K = lejos ? [H[1], H[3], H[1]] : H
    hueso(c, ca, ro, lejos ? 7 : 9, K); lin(c, [ca[0] - 5, ca[1] + 6], [ro[0] - 6, ro[1] + 4], lejos ? F[1] : F[0], 2); if (!lejos) lin(c, [ca[0] - 5, ca[1] + 6], [ro[0] - 6, ro[1] + 4], F[2], 1)
    hueso(c, ro, tob, lejos ? 5 : 6, lejos ? [F[1], "#14181e", F[1]] : F); c.circ(R(ro[0]), R(ro[1]), lejos ? 3 : 4, K[1]); if (!lejos) { c.circ(R(ro[0]), R(ro[1]), 2, F[2]) }
    hueso(c, tob, f, lejos ? 4 : 5, K); for (const [dx, k] of [[-6, K[1]], [7, K[0]], [13, K[0]]]) { lin(c, [f[0], f[1] - 2], [f[0] + dx, f[1]], k, 3); if (!lejos && dx > 0) lin(c, [f[0] + 2, f[1] - 3], [f[0] + dx - 1, f[1] - 1], K[2], 1) } }
  const brazo = (g, lejos, cierra) => { const s = U(lejos ? 13 : -3, 38), m = [s[0] + g[0], s[1] + g[1]], co = dobla(s, m, 25, 27, -1), K = lejos ? [H[1], H[3], H[1]] : H
    hueso(c, s, co, lejos ? 5 : 7, lejos ? [F[1], "#14181e", F[1]] : F); hueso(c, co, m, lejos ? 5 : 7, K); c.circ(R(co[0]), R(co[1]), lejos ? 2 : 4, K[1]); if (!lejos) { c.circ(R(co[0]), R(co[1]), 2, F[2]); c.circ(R(s[0]), R(s[1]), 6, H[1]); c.circ(R(s[0]), R(s[1]), 5, H[0]); c.circ(R(s[0]), R(s[1]), 2, F[0]) }
    const u = Math.atan2(m[1] - co[1], m[0] - co[0]); for (const q of [-0.75, -0.1, 0.6]) { const w = q * (1.25 - cierra), a = [m[0] + Math.cos(u + w) * 9, m[1] + Math.sin(u + w) * 9], b = [a[0] + Math.cos(u + w * (0.1 - cierra)) * 8, a[1] + Math.sin(u + w * (0.1 - cierra)) * 8]; lin(c, m, a, K[1], lejos ? 2 : 3); lin(c, a, b, K[lejos ? 0 : 2], lejos ? 1 : 2) } c.circ(R(m[0]), R(m[1]), lejos ? 2 : 3, F[lejos ? 1 : 0]) }
  brazo(ps.garra2 || [22, 30], true, 0.3); pata(ps.pies[1], true)
  for (let i = 0; i < 5; i++) { const b = U(-19 + i * 2.4, 14 + i * 9), e = U(-33 + i * 3.2 - (i === 2 ? 4 : 0), 24 + i * 11); lin(c, b, e, H[1], 3); lin(c, b, e, H[0], 1) } // las espinas del lomo
  for (let i = 0; i < 4; i++) cable(c, U(-9 + i * 6, 1), 11 + (i * 5) % 7, on + i * 1.7, C, i % 2 ? 1 : 2) // lo que le cuelga
  // el tórax: atrás los tubos y las costillas, adelante la coraza
  pol(c, [U(-13, -3), U(-21, 13), U(-20, 33), U(-10, 48), U(6, 52), U(16, 44), U(20, 26), U(15, 6), U(6, -4)], F[1]); pol(c, [U(-12, 0), U(-18, 14), U(-17, 32), U(-8, 45), U(3, 47), U(2, 4)], F[0])
  for (let i = 0; i < 6; i++) { const v = 3 + i * 8; lin(c, U(-18 + Math.abs(i - 2.6), v + 3), U(-8, v + 1), H[1], 4); lin(c, U(-18 + Math.abs(i - 2.6), v + 4), U(-8, v + 2), H[0], 2); lin(c, U(-8, v + 1), U(1, v - 2), H[1], 3); lin(c, U(-8, v + 2), U(1, v - 1), H[0], 1) }
  { let p = U(-15, 6); for (let i = 1; i < 15; i++) { const q = U(-15 + Math.sin(i * 0.5) * 3.5 + i * 0.6, 6 + i * 3.3); lin(c, p, q, T[1], 4); lin(c, p, q, i % 3 ? T[0] : T[2], 2); p = q } }
  // el hueco, y lo que hay adentro
  if (ab > 0.05) { pol(c, [U(1, 3), U(0, 24), U(3, 43), U(15, 43), U(23, 27), U(18, 5)], "#1a0c12"); pol(c, [U(3, 6), U(2, 24), U(5, 39), U(13, 39), U(19, 26), U(15, 8)], C[1]); for (let i = 0; i < 4; i++) lin(c, U(3, 10 + i * 8), U(13, 9 + i * 8), C[0], 1)
    const hb = U(14, 33), ch = U(11, 22), cd = U(10, 9); lin(c, ch, cd, CELE[1], 8); lin(c, [ch[0] + 1, ch[1]], [cd[0] + 1, cd[1]], CELE[0], 6); lin(c, [ch[0] + 2, ch[1]], [cd[0] + 2, cd[1]], CELE[2], 1) // el camisón del hospital
    c.circ(R(hb[0]), R(hb[1]), 4, PIEL[1]); c.circ(R(hb[0]) + 1, R(hb[1]), 3, PIEL[0]); c.rect(R(hb[0]) - 3, R(hb[1]) - 5, 6, 3, "#2c2420"); c.rect(R(hb[0]) - 4, R(hb[1]) - 4, 2, 6, "#2c2420"); c.px(R(hb[0]) + 3, R(hb[1]), "#4a3630"); c.px(R(hb[0]) + 2, R(hb[1]), "#4a3630") // la cabeza caída, los ojos cerrados
    lin(c, hb, U(2, 40), T[0], 2); lin(c, [hb[0] - 1, hb[1] + 2], U(1, 28), T[2], 1); lin(c, cd, U(1, 8), T[0], 2)
    if (ab > 0.6) { const co = [ch[0] + 7, ch[1] + 5 + (ps.manoh || 0)], mu = [co[0] + 2, co[1] + 9]; lin(c, ch, co, CELE[1], 4); lin(c, ch, co, CELE[0], 2); lin(c, co, mu, PIEL[1], 3); lin(c, co, mu, PIEL[0], 2); c.rect(R(mu[0]) - 2, R(mu[1]) - 3, 4, 2, "#f2f0ea"); c.px(R(mu[0]), R(mu[1]) - 3, "#d2443c"); c.rect(R(mu[0]) - 1, R(mu[1]) - 1, 3, 4, PIEL[0]); c.px(R(mu[0]) + 1, R(mu[1]) + 3, PIEL[1]) } }
  // la coraza: dos placas que giran sobre sus bisagras, una para arriba y la otra para abajo
  const placa = (eje, q, g, k) => { const co = Math.cos(g), se = Math.sin(g), G = ([u, v]) => { const a = u - eje[0], b = v - eje[1]; return U(eje[0] + a * co - b * se, eje[1] + a * se + b * co) }; pol(c, q.map(G), k[1]); const m = q.reduce((a, b) => [a[0] + b[0] / q.length, a[1] + b[1] / q.length], [0, 0]); pol(c, q.map(([u, v]) => G([M(m[0], u, 0.8) + 0.4, M(m[1], v, 0.8) + 0.8])), k[0]); lin(c, G(q[1]), G(q[2]), k[2], 1); return G }
  const G1 = placa([4, 48], [[2, 25], [1, 40], [6, 51], [15, 48], [22, 36], [22, 25]], ab * 1.5, H), G2 = placa([6, 0], [[6, -3], [2, 8], [2, 24], [22, 24], [20, 11], [14, 0]], -ab * 1.35, H)
  for (let i = 0; i < 3; i++) { lin(c, G1([5 + i * 5, 28]), G1([7 + i * 4.4, 45 - i * 2]), H[1], 1); lin(c, G2([5 + i * 5, 21]), G2([7 + i * 4, 4 + i]), H[1], 1) }
  if (ab < 0.05) { lin(c, U(3, 24.5), U(21, 24.5), "k", 1); if (luz) { lin(c, U(9, 24.5), U(18, 24.5), L[2], 1); c.px(...U(14, 24.5).map(R), L[0]) } }
  if (ps.raja) for (let i = 0; i < ps.raja; i++) { const q = [[8, 40], [15, 14], [18, 32]][i]; lin(c, U(q[0], q[1]), U(q[0] + 4, q[1] - 4), "k", 1); lin(c, U(q[0] + 4, q[1] - 4), U(q[0] + 2, q[1] - 8), "k", 1) }
  pata(ps.pies[0], false)
  // el cráneo: largo, liso, sin ojos; una ranura de luz y las mandíbulas abajo
  { const cb = ps.cab || 0, n = U(8, 52), o = [n[0] + 6, n[1] - 5], a = ln * 0.45 + cb, W = (u, v) => [o[0] + Math.cos(a) * u + Math.sin(a) * v, o[1] + Math.sin(a) * u - Math.cos(a) * v]
    lin(c, U(0, 46), W(-6, 0), F[1], 9); lin(c, U(0, 47), W(-6, 1), F[0], 5); for (let i = 0; i < 3; i++) lin(c, [U(0, 46)[0] + i * 3, U(0, 46)[1] - 5 + i * 2], [W(-7, 5)[0] + i * 3, W(-7, 5)[1] + i], C[i % 2], 2)
    for (let i = 0; i < 3; i++) { const q = 1 + (ps.boca || 0) * 0.5; lin(c, W(4 + i * 5, -4), W(9 + i * 5, -4 - (6 - i) * q), H[1], 2); lin(c, W(5 + i * 5, -4), W(10 + i * 5, -4 - (6 - i) * q), H[2], 1) }
    pol(c, [W(-19, 6), W(-10, 11), W(4, 11), W(18, 6), W(29, -1), W(20, -5), W(3, -6), W(-9, -4)], H[1]); pol(c, [W(-18, 6), W(-9, 10), W(4, 10), W(17, 5), W(27, -1), W(12, 0), W(-6, 1)], H[0]); lin(c, W(-9, 9), W(5, 9), H[2], 2); lin(c, W(5, 9), W(18, 4), H[2], 1)
    for (let i = 0; i < 5; i++) lin(c, W(-13 + i * 4, 9), W(-11 + i * 4, 2), H[1], 1)
    lin(c, W(3, -2), W(22, -2.5), "#0f1518", 3); if (luz) { lin(c, W(5, -2), W(21, -2.5), luz > 1 ? L[0] : L[2], luz > 1 ? 2 : 1); lin(c, W(12, -2), W(19, -2.4), luz > 1 ? L[1] : L[0], 1) } }
  brazo(ps.garra || [26, 34], false, ps.agarra || 0)
}
const Q0 = { pies: [[56, SU], [80, SU - 1]] }, mix = (a, b, t) => { const o = {}; for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) { const x = a[k], y = b[k]; o[k] = Array.isArray(x) && Array.isArray(y) ? x.map((v, i) => Array.isArray(v) ? v.map((w, j) => M(w, y[i][j], t)) : M(v, y[i], t)) : typeof x === "number" && typeof y === "number" ? M(x, y, t) : y ?? x } return o }
const BASE = { ...Q0, cad: [0, 0], lean: 0.28, garra: [26, 34], garra2: [22, 30], cab: 0, luz: 1, abre: 0, boca: 0, agarra: 0 }
const por = (l, t) => { let i = 0; while (i < l.length - 2 && t > l[i + 1][0]) i++; return mix(l[i][1], l[i + 1][1], S(l[i][0], l[i + 1][0], t)) }
m7("mec_quieto", { ...B, frames: 8, fps: 6 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p); mec(c, { ...BASE, cad: [0, 1 + s], lean: 0.28 + 0.02 * s, garra: [26 + s, 34 + 2 * s], garra2: [22, 30 - s], cab: 0.04 * Math.sin(p + 1), onda: p }) })
m7("mec_camina", { ...B, frames: 12, fps: 9 }, (c) => { const p = c.phase, pie = (q, x) => { q = (q + 1) % 1; const A = 17; if (q < 0.62) return [x + A - 2 * A * q / 0.62, SU]; const u = (q - 0.62) / 0.38; return [x - A + 2 * A * u, SU - 15 * Math.sin(Math.PI * u)] }, b = Math.abs(Math.sin(p * Math.PI * 2 + 0.5)), s = Math.sin(p * Math.PI * 2)
  mec(c, { ...BASE, pies: [pie(p, 64), pie(p + 0.5, 74).map((v, i) => i ? v - 1 : v)], cad: [0, 3 - 4 * b], lean: 0.32 + 0.03 * s, garra: [24 - 7 * s, 34], garra2: [22 + 6 * s, 30], cab: -0.05 * b, onda: p * 6.28 }) })
// avisa y clava la garra adelante: el cuerpo se echa para atrás y después se tira entero
const GOLPE = [[0, BASE], [0.45, { ...BASE, cad: [-10, 3], lean: 0.02, garra: [2, -36], garra2: [10, 34], cab: -0.3, luz: 2, boca: 1 }], [0.55, { ...BASE, cad: [-11, 4], lean: 0, garra: [0, -38], garra2: [10, 34], cab: -0.32, luz: 2, boca: 1 }], [0.68, { ...BASE, cad: [8, 9], lean: 0.6, garra: [33, 38], garra2: [20, 26], cab: 0.1, luz: 2, boca: 1 }], [0.84, { ...BASE, cad: [8, 10], lean: 0.62, garra: [33, 38], garra2: [20, 26], cab: 0.12, luz: 1 }], [1, BASE]]
m7("mec_clava", { ...B, frames: 16, fps: 12, loop: false }, (c) => mec(c, { ...por(GOLPE, c.frame / 15), onda: c.frame }))
// levanta una pata y pisa: hace temblar la calle
const PISA = [[0, BASE], [0.4, { ...BASE, pies: [[62, SU - 26], [78, SU - 1]], cad: [-4, -4], lean: 0.1, garra: [22, 24], cab: -0.15, luz: 2 }], [0.52, { ...BASE, pies: [[66, SU - 30], [78, SU - 1]], cad: [-3, -5], lean: 0.1, garra: [22, 22], cab: -0.18, luz: 2, boca: 1 }], [0.64, { ...BASE, pies: [[74, SU], [78, SU - 1]], cad: [6, 9], lean: 0.44, garra: [26, 38], cab: 0.12, luz: 2, boca: 1 }], [0.8, { ...BASE, pies: [[74, SU], [78, SU - 1]], cad: [5, 9], lean: 0.42, garra: [26, 38], cab: 0.1 }], [1, BASE]]
m7("mec_pisa", { ...B, frames: 14, fps: 12, loop: false }, (c) => mec(c, { ...por(PISA, c.frame / 13), onda: c.frame }))
const ABIERTO = { ...BASE, cad: [-4, 6], lean: 0.12, garra: [-24, 34], garra2: [22, 36], cab: -0.12, luz: 0, abre: 1 }
m7("mec_golpeado", { ...B, frames: 4, fps: 14, loop: false }, (c) => mec(c, { ...mix(BASE, { ...BASE, cad: [-5, 3], lean: 0.12, cab: -0.2, garra: [18, 30] }, [0.7, 1, 0.6, 0.25][c.frame]), luz: c.frame % 2 ? 1 : 2, raja: 2 }))
m7("mec_abre", { ...B, frames: 8, fps: 14, loop: false }, (c) => { const t = c.frame / 7; mec(c, { ...mix(BASE, ABIERTO, S(0, 1, t)), luz: c.frame % 2 ? 1 : 0, raja: 3 }) })
m7("mec_abierto", { ...B, frames: 8, fps: 8 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p); mec(c, { ...ABIERTO, cad: [-4, 6 + s], abre: 1 + 0.03 * s, manoh: s > 0.5 ? 1 : 0, luz: c.frame === 5 ? 1 : 0, garra: [-24 + s, 34], raja: 3, onda: p }) })
m7("mec_adentro", { ...B, frames: 4, fps: 14, loop: false }, (c) => mec(c, { ...ABIERTO, cad: [[-8, -6, -5, -4][c.frame], 7], lean: [-0.02, 0.03, 0.08, 0.12][c.frame], cab: [-0.45, -0.3, -0.2, -0.12][c.frame], luz: c.frame % 2 ? 2 : 0, raja: 3 }))
const CAIDO = { ...ABIERTO, pies: [[50, SU], [92, SU]], cad: [-8, 36], lean: 0.36, garra: [-27, 26], garra2: [32, 26], cab: 0.5, abre: 0.95 }
const MUERE = [[0, ABIERTO], [0.2, { ...ABIERTO, cad: [-9, 4], lean: -0.1, garra: [-20, -20], cab: -0.5 }], [0.45, { ...ABIERTO, cad: [-6, 14], lean: 0.2, garra: [-10, 40], cab: 0 }], [0.75, { ...CAIDO, cad: [-8, 38], lean: 0.6 }], [1, CAIDO]]
m7("mec_muere", { ...B, frames: 18, fps: 10, loop: false }, (c) => mec(c, { ...por(MUERE, c.frame / 17), luz: c.frame < 9 && c.frame % 2 ? 1 : 0, raja: 3, onda: c.frame }))
m7("mec_yace", { ...B, frames: 1 }, (c) => mec(c, { ...CAIDO, raja: 3 }))
// cómo llega: lo sueltan de la nave, encogido, y se planta
m7("mec_cae", { ...B, frames: 1 }, (c) => mec(c, { ...BASE, pies: [[66, SU - 12], [82, SU - 16]], cad: [0, 6], lean: 0.5, garra: [14, 26], garra2: [16, 22], cab: 0.3 }))
m7("mec_planta", { ...B, frames: 10, fps: 11, loop: false }, (c) => mec(c, { ...por([[0, { ...BASE, pies: [[48, SU], [90, SU - 1]], cad: [0, 26], lean: 0.6, garra: [30, 26], cab: 0.4, luz: 0 }], [0.35, { ...BASE, pies: [[48, SU], [90, SU - 1]], cad: [0, 28], lean: 0.6, garra: [30, 26], cab: 0.4, luz: 0 }], [0.8, { ...BASE, cad: [-3, -2], lean: 0.12, cab: -0.25, luz: 2, boca: 1 }], [1, BASE]], c.frame / 9), onda: c.frame }))
sheet("maquinas", NM, { pad: 1 })
