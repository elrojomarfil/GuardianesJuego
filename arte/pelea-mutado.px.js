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
sheet("pelea-mutado", ["mutado_pataca", "mutado_pgolpeado", "mutado_descoloca", "mutado_rendido", "mutado_pagarra", "mutado_ptiene0", "mutado_ptiene1", "mutado_ptiene2", "mutado_pencima0", "mutado_pencima1", "mutado_pencima2", "mutado_pempujado"], { pad: 1 })
