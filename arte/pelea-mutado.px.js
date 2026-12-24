// Ramírez en la pelea del piso 7 en Godot: más cuadros y un zarpazo que se ve venir. Va pegado atrás de mutado.px.js (tools/arte/pelea.sh).
const PM = { w: 84, h: 58, outline: "k" }, AX = 9, AY = 16 // más aire alrededor; el cuerpo queda centrado igual que en los de siempre
const tramo = (ks, f) => { let i = 0; while (i < ks.length - 2 && f >= ks[i + 1][0]) i++; const [f0, a] = ks[i], [f1, b, m] = ks[i + 1]; let t = Math.max(0, Math.min(1, (f - f0) / (f1 - f0)))
  t = m === "g" ? t * t : m === "s" ? 1 - (1 - t) ** 2 : t * t * (3 - 2 * t); return a.map((v, k) => v + (b[k] - v) * t) }
const clavadas = () => ({ dx: 0, up: 0 })
// el cuerpo se mueve y las patas quedan clavadas: cadera (px, py), pecho (cx, cy) y cabeza (hy)
const planta = (c, [px, py, cx, cy, hy, ang, open, hincha], o = {}) => cuatro(c, 0, 16, { ox: AX, oy: AY, pata: clavadas, cuerpo: () => ({ px, py, cx, cy, hy }), ang, open, hincha, mx: (px + cx) / 2, my: (py + cy) / 2, ...o }) // la masa va con el lomo
// el brazo del zarpazo: [hombro, codo] como ángulos (0 = adelante, negativo = arriba)
const zarpa = (a, b) => (c, che) => { const sh = [che[0], che[1] + 1], el = [sh[0] + 9 * Math.cos(a), sh[1] + 9 * Math.sin(a)], hd = [el[0] + 13 * Math.cos(b), el[1] + 13 * Math.sin(b)]
  limb(c, [sh, el, hd], 2, false); claws(c, hd, b + 0.3, false) }
// el zarpazo: se alza, junta el brazo atrás y aguanta un instante (ahí se esquiva), pega en el cuadro 9, se pasa de largo y vuelve
const ZARPAZO = [[0, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.6, 1.2]], [4, [-2, 2, -5, -9, -2, 0.05, 0.8, 1.06, -2.0, -1.5], "s"], [7, [-3, 3, -7, -11, -2, -0.05, 1, 1.12, -2.35, -1.9], "s"], [9, [3, 1, 6, 0, 1, 0.45, 1, 1, 0.1, 0.15], "g"],
  [11, [4, 2, 8, 4, 2, 0.6, 0.8, 0.98, 0.9, 1.3], "s"], [15, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.3, 1.2]]]
anim("mutado_pataca", { ...PM, frames: 16, fps: 20, loop: false }, (c) => { const f = c.frame, q = tramo(ZARPAZO, f), j = f >= 5 && f <= 7 ? (f % 2 ? 0.6 : -0.6) : 0
  planta(c, [q[0] + j, ...q.slice(1, 8)], { brazo: zarpa(q[8], q[9]) }) })
// le pegaron: el golpe le dobla el pecho y la masa llega después
anim("mutado_pgolpeado", { ...PM, frames: 8, fps: 20, loop: false }, (c) => { const f = c.frame
  planta(c, tramo([[0, [-2, 1, -5, 1, 1, 0.1, 0.9, 1.05]], [1, [-5, 3, -11, 3, 3, -0.3, 1, 0.92], "s"], [3, [-6, 4, -9, 6, 4, 0.9, 1, 1.14]], [5, [-3, 2, -4, 3, 1, 0.6, 0.7, 0.97]], [7, [0, 0, 0, 0, 0, 0.35, 0.4, 1]]], f), { seed: 3 }) })
// pasado de largo: le erró y quedó vendido, con la cara contra el piso; las patas buscan apoyo
anim("mutado_descoloca", { ...PM, frames: 12, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p)
  planta(c, [3 + s, 2, 8 + s * 1.5, 9 + Math.sin(p * 2), 4, 0.95 + 0.15 * s, 0.7 + 0.3 * Math.max(0, s), 1 + 0.05 * Math.sin(p * 2)], { pata: (k) => ({ dx: 2 * Math.sin(k + p), up: Math.max(0, Math.sin(k + p)) * 3 }) }) })
// vencido: no se levanta más. La panza en el piso, la masa late cada vez más hinchada y se le raja con luz verde
anim("mutado_rendido", { ...PM, frames: 16, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p * 2), k = 1.14 + 0.07 * s
  planta(c, [0, 10, -1, 12 + 0.6 * s, 3, 0.75 + 0.1 * Math.sin(p), 0.5 + 0.4 * Math.max(0, Math.sin(p)), k], {})
  const cx = 29 + AX, cy = 13 + AY + 11; for (let i = 0; i < 4; i++) { const a = -2.7 + i * 0.75, l = 6 + 2 * s; c.line(R(cx + Math.cos(a) * 2), R(cy + Math.sin(a) * 2), R(cx + Math.cos(a) * l), R(cy + Math.sin(a) * l * .7), i % 2 ? "G" : "g") } })
// ---- los agarres ---- [cadera x, y, pecho x, y, cabeza y, ángulo de la cabeza, boca, masa, hombro y codo de cada brazo]
const dosBrazos = (a, b, a2, b2) => (c, che) => { zarpa(a2, b2)(c, [che[0] - 3, che[1] - 1]); zarpa(a, b)(c, che) }
const agarra = (c, q, o) => planta(c, q.slice(0, 8), { ...o, sinLejos: true, brazo: dosBrazos(q[8], q[9], q[10], q[11]) })
// se le tira a agarrarla: se para en dos patas, abre los brazos, aguanta, y se le viene encima en el cuadro 10
const MANOTEA = [[0, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.6, 1.2, -0.4, 1.3]], [5, [-3, 0, -9, -15, -2, 0.1, 0.9, 1.08, -1.1, -1.7, -0.7, -1.2], "s"], [8, [-4, 1, -11, -17, -2, 0, 1, 1.12, -1.2, -1.9, -0.8, -1.4], "s"],
  [10, [3, -1, 4, -13, 0, 0.35, 1, 1, -0.15, 0.1, -0.35, 0]], [13, [4, 1, 7, 0, 2, 0.6, 0.7, 0.98, 0.5, 0.9, 0.3, 0.8], "s"], [16, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.3, 1.2, -0.1, 1.3]]]
anim("mutado_pagarra", { ...PM, frames: 17, fps: 20, loop: false }, (c) => agarra(c, tramo(MANOTEA, c.frame)))
// la tiene de frente. 0 le llega al cuello, 1 parejo, 2 le empuja la cabeza para arriba
const PRENDE = [[2, -1, 4, -13, 1, 0.35, 0.9, 1, -0.2, 0.15, -0.45, 0.1], [1, -1, 1, -14, 0, 0.05, 1, 1.04, -0.15, 0.05, -0.4, 0], [0, 0, -3, -15, -2, -0.45, 1, 1.08, -0.05, -0.05, -0.3, -0.1]]
// encima, en el piso: las manos a los costados de ella y la cabeza que baja
const MONTA = [[2, -3, 3, -6, 6, 1.15, 1, 1, -0.5, 1.45, -0.2, 1.4], [1, -4, 1, -9, 4, 0.85, 1, 1.04, -0.55, 1.4, -0.25, 1.35], [0, -4, -2, -13, 1, 0.4, 1, 1.08, -0.6, 1.3, -0.3, 1.25]]
for (let i = 0; i < 3; i++) for (const [n, Q] of [["mutado_ptiene", PRENDE], ["mutado_pencima", MONTA]]) anim(n + i, { ...PM, frames: 6, fps: 10 }, (c) => { const f = c.frame, a = [0, 1, 0.4, -0.6, -0.2, 0.5][f], q = Q[i].slice()
  q[2] += a; q[3] += a * 0.6; q[4] += f === 1 || f === 2 ? 1.5 : 0; q[5] += a * 0.12; q[6] = [0.9, 0.3, 0.15, 0.8, 1, 1][f]; q[7] += 0.03 * a; agarra(c, q) }) // los tarascones
// lo empujaron: el pecho se le va para atrás, patina y se frena con las garras
anim("mutado_pempujado", { ...PM, frames: 12, fps: 18, loop: false }, (c) => { const f = c.frame
  agarra(c, tramo([[0, [-1, 0, -4, -6, 0, 0, 1, 1, -0.6, -0.3, -0.4, -0.2]], [2, [-5, 3, -13, -9, -2, -0.6, 1, 0.92, -1.3, -0.9, -0.9, -0.6], "s"], [5, [-6, 6, -10, 3, 2, 0.5, 0.9, 1.12, 0.1, 1.2, 0.2, 1.3], "g"], [8, [-4, 5, -5, 5, 3, 0.8, 0.6, 0.98, -0.1, 1.2, 0, 1.3]], [11, [0, 1, 0, 1, 0, 0.4, 0.4, 1, -0.5, 1.2, -0.3, 1.3]]], f),
    { pata: (k) => ({ dx: f < 6 ? 2 * Math.sin(k + f) : 0, up: f < 6 ? Math.max(0, Math.sin(k + f * 1.3)) * 3 : 0 }) }) })
// ---- revienta en la escalera (Cap. 4) ---- Subía por el tramo del 1º con la cabeza para arriba. Los primeros 8 cuadros son los de mutado_muere, girados;
// acá sigue desde que revienta: se desploma sobre los escalones, resbala un par y el brazo de adelante cede. El último cuadro es
// el cuerpo que queda, así que mide lo mismo que vivo y no hay ningún cambio de dibujo. Coordenadas: x = 70 y y = 45 son la línea del hueco y el piso del palier.
const YX = 70, YY = 45, PEND = Math.atan2(5, 8), escalon = (x) => YY + 5 + 5 * Math.min(9, Math.max(0, Math.floor((32 - (x - YX)) / 8)))
anim("mutado_yace", { w: 112, h: 110, frames: 24, fps: 12, loop: false, outline: "k" }, (c) => {
  const t = c.frame, rng = c.rng(77), suave = (a, b) => { const k = Math.max(0, Math.min(1, (t - a) / (b - a))); return k * k * (3 - 2 * k) }
  const cae = Math.min(1, t / 5) ** 1.5, res = 1 - (1 - Math.max(0, Math.min(1, (t - 4) / 9))) ** 2, baja = 13 * res, hama = Math.cos((t - 8) * 0.75) * Math.max(0, 1 - Math.max(0, t - 8) / 14) * suave(6, 9)
  const ox = YX - 3 - baja, oy = YY + 5 + 5 * (28 - (ox - YX)) / 8, C = Math.cos(PEND), S = Math.sin(PEND)
  const P = (s, h) => [ox + s * C - h * S, oy - s * S - h * C], pisa = (x) => [x, escalon(x) - 1], va = (a, b, k) => lerp(a, b, k)
  const rebote = t === 6 ? 1.5 : 0, pel = P(-13, 17 - 11 * cae + rebote), che = P(7, 19 - 13 * cae), cue = P(14, 17 - 12 * cae)
  // lo que chorrea: baja escalón por escalón y cae por las contrahuellas
  if (t > 3) { const x1 = YX + 32 - 8 * Math.floor((32 - (P(-2, 0)[0] - YX)) / 8), n = Math.min(4, (t - 3) / 3.2)
    for (let j = 0; j < n; j++) { const x0 = x1 - 8 * (j + 1), y = escalon(x0 + 1), w = Math.min(8 - j, 3 + (n - j) * 5); if (x0 < YX - 40) break
      c.hline(x0 + 8 - w, y - 1, w, "Y"); c.hline(x0 + 9 - w, y - 1, Math.max(1, w - 3), "y"); if (j % 2) c.px(x0 + 6, y - 1, "G")
      if (n - j > 1) c.vline(x0, y - 1, Math.min(5, R((n - j) * 3)), "Y") } }
  // los de atrás: la pata queda con la rodilla para arriba y el brazo, estirado hacia donde iba, prendido de un escalón
  const pie = P(-25, 0)[0] + baja * 0.3; limb(c, [[pel[0] + 1, pel[1]], va(P(-19, 30), P(-20, 15), cae), pisa(pie)], 1, true); claws(c, pisa(pie), 2.8, true)
  const ma = P(24, 0)[0] + 1; limb(c, [[che[0] - 1, che[1]], va(P(9, 29), P(15, 13), cae), pisa(ma)], 1, true); claws(c, pisa(ma), -0.1, true)
  torso(c, pel, che, 5)
  // el cráter de la espalda, con la carne rota alrededor, costillas y la baba que todavía brilla
  const A = P(-10, 24 - 13 * cae), B = P(4, 25 - 14 * cae), bul = []
  for (let i = 0; i < 16; i++) { const p = lerp(A, B, rng()), arriba = rng() < 0.6 ? -1 : 1; bul.push([p[0] + (rng() - 0.5) * 3, p[1] + arriba * (1.5 + rng() * 2), 1 + rng() * 1.4]) }
  bul.sort((p, q) => p[1] - q[1])
  for (const [x, y, r] of bul) c.circ(R(x + 0.6), R(y + 0.6), R(r), "N")
  for (const [x, y, r] of bul) { c.circ(R(x), R(y), R(r), "M"); c.px(R(x - r * 0.4), R(y - r * 0.5), r > 1.6 ? "n" : "m") }
  for (let i = 0; i <= 6; i++) { const p = lerp(A, B, i / 6), r = i === 0 || i === 6 ? 1 : 2; c.circ(R(p[0]), R(p[1]), r, "Y"); c.px(R(p[0]) + (i % 2), R(p[1]) + 1, "r") }
  for (const k of [0.3, 0.55, 0.78]) { const p = lerp(A, B, k); c.line(R(p[0]) - 1, R(p[1]) - 1, R(p[0]), R(p[1]) + 1, "c") }
  for (const k of [0.15, 0.66]) { const p = lerp(A, B, k); c.px(R(p[0]), R(p[1]), "G"); c.px(R(p[0]) - 1, R(p[1]), "g") }
  if (t < 6) for (let i = 0; i < 3; i++) { const p = P(-6 + i * 3, 24 - 12 * cae), q = P(-7 + i * 5, 29 - 12 * cae + Math.max(0, 9 - t * 2)); c.line(R(p[0]), R(p[1]), R(q[0]), R(q[1]), i === 1 ? "g" : "y") } // chorros
  // las de adelante: la pata resbala estirada escalones abajo; el brazo se afloja y queda doblado
  const pie2 = P(-27, 0)[0]; limb(c, [[pel[0], pel[1] + 1], va(P(-18, 28), P(-20, 8), cae), pisa(pie2)], 2, false); c.line(R(pie2) - 2, pisa(pie2)[1], R(pie2) + 1, pisa(pie2)[1], "S")
  c.line(R(che[0]), R(che[1]), R(cue[0]), R(cue[1]), "S", 3); cabeza(c, cue[0] + 1, cue[1] + 1, 0.35 - PEND + 0.75 * cae + (t === 7 ? 0.12 : 0), 1 - 0.3 * suave(8, 16))
  const h = [che[0], che[1] + 1], suelta = suave(4, 8), codo = va(va(P(12, 30), P(14, 14), cae), [h[0] + 5 + hama, h[1] - 7], suelta), mano = pisa(va([P(20, 0)[0], 0], [h[0] + 11 + hama * 2, 0], suelta)[0])
  limb(c, [h, codo, mano], 2, false); claws(c, mano, 0.2, false)
  // la explosión
  const e = P(-4, 23); if (t <= 1) { for (let i = 0; i < 18; i++) { const a = -Math.PI * rng(), d = 6 + rng() * (t ? 22 : 12); c.px(R(e[0] + Math.cos(a) * d), R(e[1] + Math.sin(a) * d * 0.8), t ? (i % 3 ? "y" : "g") : "n") } c.circ(R(e[0]), R(e[1]), t ? 7 : 10, t ? "y" : "n") }
  if (t <= 10) for (let i = 0; i < 26; i++) { const a = -Math.PI * (0.05 + c.rng(100 + i)() * 0.9), g = c.rng(200 + i), v = 60 + g() * 90, r = 1 + g() * 2.4, col = ["m", "M", "n", "y", "N", "g"][(g() * 6) | 0], tt = (t + 1) * 0.1
    const vx = Math.cos(a) * v, vy = Math.sin(a) * v + 260 * tt, x = e[0] + vx * tt, y = e[1] + Math.sin(a) * v * tt + 130 * tt * tt; if (y > escalon(x) - 1 || x < 2 || x > 109 || y < 2) continue
    const q = Math.hypot(vx, vy) || 1; for (let k = 1; k <= 3; k++) c.px(R(x - vx / q * (r + k * 1.6)), R(y - vy / q * (r + k * 1.6)), col === "g" ? "G" : k === 3 ? "Y" : "y")
    c.rect(R(x - r / 2), R(y - r / 2), Math.max(1, R(r)), Math.max(1, R(r * 0.8)), col); if (r > 1.8) { c.px(R(x - r / 2), R(y + r / 2), col === "g" ? "G" : "N"); c.px(R(x - r / 2 + 1), R(y - r / 2), "n") } }
  // los pedazos que quedaron en los escalones
  if (t > 5) for (const [x, col] of [[-36, "M"], [-28, "N"], [14, "m"], [21, "N"], [-22, "y"]]) { const p = pisa(YX + x); c.rect(p[0], p[1] - 1, 2, 2, col); c.px(p[0] + 1, p[1] - 1, "Y") }
})
sheet("pelea-mutado", ["mutado_yace", "mutado_pataca", "mutado_pgolpeado", "mutado_descoloca", "mutado_rendido", "mutado_pagarra", "mutado_ptiene0", "mutado_ptiene1", "mutado_ptiene2", "mutado_pencima0", "mutado_pencima1", "mutado_pencima2", "mutado_pempujado"], { pad: 1 })
