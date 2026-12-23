// Ramírez en la pelea del piso 7 en Godot: más cuadros y un zarpazo que se ve venir. Va pegado atrás de mutado.px.js (tools/arte/pelea.sh).
const PM = { w: 84, h: 58, outline: "k" }, AX = 9, AY = 16 // más aire alrededor; el cuerpo queda centrado igual que en los de siempre
const tramo = (ks, f) => { let i = 0; while (i < ks.length - 2 && f >= ks[i + 1][0]) i++; const [f0, a] = ks[i], [f1, b, m] = ks[i + 1]; let t = Math.max(0, Math.min(1, (f - f0) / (f1 - f0)))
  t = m === "g" ? t * t : m === "s" ? 1 - (1 - t) ** 2 : t * t * (3 - 2 * t); return a.map((v, k) => v + (b[k] - v) * t) }
const clavadas = () => ({ dx: 0, up: 0 })
// el cuerpo se mueve y las patas quedan clavadas: cadera (px, py), pecho (cx, cy) y cabeza (hy)
const planta = (c, [px, py, cx, cy, hy, ang, open, hincha], o = {}) => cuatro(c, 0, 16, { ox: AX, oy: AY, pata: clavadas, cuerpo: () => ({ px, py, cx, cy, hy }), ang, open, hincha, mx: (px + cx) / 2, my: (py + cy) / 2, ...o }) // la masa va con el lomo
// el brazo del zarpazo: [hombro, codo] como ángulos (0 = adelante, negativo = arriba)
const zarpa = (a, b, estela) => (c, che) => { const sh = [che[0], che[1] + 1], el = [sh[0] + 9 * Math.cos(a), sh[1] + 9 * Math.sin(a)], hd = [el[0] + 13 * Math.cos(b), el[1] + 13 * Math.sin(b)]
  if (estela) for (const r of [18, 21, 24]) for (let q = b - 1.15 + (24 - r) * 0.05; q < b - 0.12; q += 0.04) c.px(R(sh[0] + r * Math.cos(q)), R(sh[1] + r * Math.sin(q)), q > b - 0.55 ? "t" : "S") // tres surcos en el aire
  limb(c, [sh, el, hd], 2, false); claws(c, hd, b + 0.3, false) }
// el zarpazo: se alza, junta el brazo atrás y aguanta un instante (ahí se esquiva), pega en el cuadro 9, se pasa de largo y vuelve
const ZARPAZO = [[0, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.6, 1.2]], [4, [-2, 2, -5, -9, -2, 0.05, 0.8, 1.06, -2.0, -1.5], "s"], [7, [-3, 3, -7, -11, -2, -0.05, 1, 1.12, -2.35, -1.9], "s"], [9, [3, 1, 6, 0, 1, 0.45, 1, 1, 0.1, 0.15], "g"],
  [11, [4, 2, 8, 4, 2, 0.6, 0.8, 0.98, 0.9, 1.3], "s"], [15, [0, 0, 0, 0, 0, 0.35, 0.3, 1, -0.3, 1.2]]]
anim("mutado_pataca", { ...PM, frames: 16, fps: 20, loop: false }, (c) => { const f = c.frame, q = tramo(ZARPAZO, f), j = f >= 5 && f <= 7 ? (f % 2 ? 0.6 : -0.6) : 0
  planta(c, [q[0] + j, ...q.slice(1, 8)], { brazo: zarpa(q[8], q[9], f >= 8 && f <= 10) }) })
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
sheet("pelea-mutado", ["mutado_pataca", "mutado_pgolpeado", "mutado_descoloca", "mutado_rendido"], { pad: 1 })
