// La pelea del piso 7 en Godot (pedido de Cris, 2026-12-23: referencia Replaced, más cuadros y que cada golpe pese).
// Va pegado atrás de personajes.px.js, que tiene el esqueleto (tomero) y las paletas: lo arma tools/arte/pelea.sh.
// Cada animación son unas pocas poses clave con su cuadro; lo del medio se interpola. Todas apoyan el pie en el piso (ground).
const MEZCLA = (a, b, t) => typeof a === "number" ? a + ((b ?? a) - a) * t : Array.isArray(a) ? a.map((v, i) => MEZCLA(v, b[i], t)) : t < 1 ? a : b
/** ks: [[cuadro, pose, cómo llega]]. "g" llega de golpe (acelera), "s" llega frenando, si no, parejo. */
const CLAVES = (ks, f) => { let i = 0; while (i < ks.length - 2 && f >= ks[i + 1][0]) i++
  const [f0, a] = ks[i], [f1, b, m] = ks[Math.min(i + 1, ks.length - 1)]; if (f <= f0 || f1 === f0) return { ...a }; if (f >= f1) return { ...b }
  let t = (f - f0) / (f1 - f0); t = m === "g" ? t * t : m === "s" ? 1 - (1 - t) ** 2 : t * t * (3 - 2 * t)
  const o = {}; for (const k of Object.keys({ ...a, ...b })) o[k] = a[k] === undefined ? b[k] : b[k] === undefined ? a[k] : MEZCLA(a[k], b[k], t); return o }
const GU = { ground: true, ox: OX, oy: OY, lift: 0, hx: 0, lean: 0.14, head: 0, legs: [[0.46, 0.42], [-0.46, 0.18]], arms: [[0.45, 1.25], [0.75, 1.75]] }
const pose = (o) => ({ ...GU, ...o })
// sale con la linterna en la mano ("josefal_*") y con la barreta de Hernán ("josefab_*")
// la coleta sale para el lado contrario del que se mueve el cuerpo, un cuadro más tarde
const conColeta = (fn, f, ...r) => { const p = fn(f, ...r), q = fn(Math.max(0, f - 2), ...r), v = (p.hx - q.hx) * 0.22 + (p.lean - q.lean) * 0.9; return { ...p, coleta: { a: Math.max(-0.7, Math.min(2, 0.2 + v + p.lean * 0.45)), m: 0.3, k: 1 } } }
const golpeJ = (n, frames, fps, fn) => { for (const [pre, bar] of [["josefal_", false], ["josefab_", true]]) {
  const full = pre + n, run = (c) => { SINMOCHILA = JOSEFA = LINT = true; BAR = bar; ANIM = { name: "tomero_" + n, full, c }; try { return tomero(c, conColeta(fn, c.frame, bar)) } finally { SINMOCHILA = JOSEFA = LINT = BAR = false } }
  anim(full, { ...TW, frames, fps, loop: false }, run); LAMPREG.push([full, frames, run]) } }
const conPistola = (n, frames, fps, fn) => animJ("josefa_l" + n, { ...TW, frames, fps, loop: false }, (c) => tomero(c, { linterna: true, ...conColeta(fn, c.frame) }))

golpeJ("pguardia", 10, 10, (f) => { const p = f / 10 * Math.PI * 2, b = Math.sin(p)
  return pose({ lean: 0.14 + 0.025 * b, hx: 0.6 * Math.sin(p), legs: [[0.46 + 0.03 * b, 0.46 + 0.1 * b], [-0.46, 0.2 + 0.1 * b]], arms: [[0.45 + 0.04 * b, 1.25], [0.75 + 0.05 * b, 1.75 - 0.05 * b]] }) })
// el directo: se echa atrás, sale con todo el cuerpo y el pie de atrás empuja
golpeJ("pjab", 9, 30, (f, bar) => ({ ...CLAVES([[0, pose({})], [2, pose({ hx: -2, lean: 0.02, legs: [[0.4, 0.5], [-0.5, 0.45]], arms: [[0.6, 1.2], bar ? [-0.7, 0.9] : [0.1, 2.1]] }), "s"],
  [4, pose({ hx: 5, lean: 0.34, legs: [[0.85, 0.75], [-0.75, 0.05]], arms: [[-0.3, 1.2], [1.58, 0.05]] }), "g"], [5, pose({ hx: 6, lean: 0.36, legs: [[0.85, 0.8], [-0.78, 0.03]], arms: [[-0.4, 1.2], [1.6, 0]] })],
  [8, pose({ hx: 1 })]], f), crossFront: f >= 3 && f <= 6, fist2: f >= 3 && f <= 6, ...(bar ? { barA: [2.85, 0.6, -1.3, -0.2, 1.5, 1.6, 1.9, 2.5, 2.85][f] } : {}), ...(bar && f >= 3 && f <= 5 ? { estela: 0.2 } : {}) }))
// el gancho: baja a buscarlo y sube con las piernas
golpeJ("pgancho", 11, 30, (f, bar) => ({ ...CLAVES([[0, pose({ hx: 1 })], [3, pose({ hx: 0, lean: 0.42, legs: [[0.9, 1.35], [-0.35, 0.95]], arms: [[0.7, 1.4], [-0.35, 1.3]] }), "s"],
  [5, pose({ hx: 5, lean: 0.12, legs: [[0.6, 0.45], [-0.6, 0.1]], arms: [[-0.1, 1.5], [1.7, 0.95]] }), "g"], [7, pose({ hx: 6, lean: -0.12, lift: 1, legs: [[0.45, 0.2], [-0.55, 0.02]], arms: [[-0.4, 1.3], [2.5, 0.6]] }), "s"],
  [10, pose({ hx: 1 })]], f), crossFront: f >= 4 && f <= 8, fist2: f >= 4 && f <= 8, ...(bar && f >= 4 && f <= 6 ? { estela: 0.4 } : {}) }))
// la patada de frente: rodilla al pecho, estira, aguanta y recoge
golpeJ("ppatada", 14, 30, (f) => CLAVES([[0, pose({ hx: 1 })], [3, pose({ hx: 1, lean: 0.06, legs: [[1.55, 2.35], [-0.12, 0.2]], arms: [[0.7, 1.3], [0.2, 1.6]] }), "s"],
  [5, pose({ hx: 4, lean: -0.36, legs: [[1.7, 0.03], [-0.34, 0.02]], arms: [[0.9, 0.5], [-0.8, 0.7]] }), "g"], [8, pose({ hx: 5, lean: -0.42, legs: [[1.72, 0], [-0.38, 0.02]], arms: [[1.0, 0.4], [-0.9, 0.6]] }), "s"],
  [10, pose({ hx: 2, lean: -0.1, legs: [[1.35, 1.9], [-0.2, 0.2]], arms: [[0.6, 1.1], [0.3, 1.4]] })], [13, pose({})]], f))
// le pegaron: la cabeza y el pecho se van para atrás, trastabilla y se recompone
golpeJ("pgolpeado", 9, 20, (f) => CLAVES([[0, pose({ lean: -0.15, hx: -1 })], [1, pose({ lean: -0.55, hx: -4, head: 1, legs: [[0.75, 0.35], [-0.1, 0.55]], arms: [[1.3, 0.3], [1.6, 0.3]] }), "s"],
  [3, pose({ lean: -0.45, hx: -6, head: 1, legs: [[0.55, 0.2], [-0.8, 0.5]], arms: [[0.8, 0.5], [-0.5, 0.6]] })], [6, pose({ lean: 0.5, hx: -5, head: 2, legs: [[0.75, 1.1], [-0.5, 0.7]], arms: [[0.6, 1.5], [0.9, 1.9]] })], [8, pose({ hx: -1 })]], f))
// el esquive: se tira por abajo del zarpazo, casi al ras del piso, con la mano de atrás rozando
const BAJA = pose({ hx: 3, lean: 1.12, head: 2, legs: [[1.5, 1.5], [-1.2, 0.12]], arms: [[1.35, 0.35], [-0.35, 0.25]] })
golpeJ("esquiva", 13, 30, (f) => CLAVES([[0, pose({})], [2, pose({ hx: -1, lean: 0.55, legs: [[0.95, 1.5], [-0.3, 1.1]], arms: [[0.6, 1.0], [-0.5, 0.8]] }), "s"], [4, BAJA, "g"],
  [8, { ...BAJA, hx: 5, lean: 1.2, legs: [[1.42, 1.42], [-1.28, 0.1]], arms: [[1.3, 0.4], [-0.9, 0.2]] }], [10, pose({ hx: 3, lean: 0.7, legs: [[1.15, 1.5], [-0.5, 1.0]], arms: [[0.8, 0.9], [0.1, 1.0]] })], [12, pose({ lean: 0.24, legs: [[0.6, 0.75], [-0.46, 0.4]] })]], f))
// el paso atrás: empuja con la de adelante, los dos pies en el aire, cae flexionada
golpeJ("atras", 12, 30, (f) => CLAVES([[0, pose({})], [2, pose({ hx: 2, lean: 0.3, legs: [[0.8, 1.2], [-0.4, 0.8]], arms: [[0.7, 1.2], [0.4, 1.4]] }), "s"],
  [4, pose({ hx: -2, lean: 0.02, lift: 3, legs: [[0.95, 0.25], [-0.25, 0.75]], arms: [[1.1, 0.7], [1.3, 0.7]] }), "g"], [6, pose({ hx: -3, lean: 0.1, lift: 4, legs: [[0.75, 0.55], [-0.55, 0.85]], arms: [[1.0, 0.8], [1.1, 0.9]] })],
  [8, pose({ hx: -2, lean: 0.46, legs: [[0.8, 1.25], [-0.7, 0.85]], arms: [[0.7, 1.2], [0.5, 1.5]] }), "g"], [11, pose({})]], f))
// el contragolpe: sale de abajo girando y le entra con todo
golpeJ("contra", 14, 28, (f, bar) => ({ ...CLAVES([[0, pose({ hx: -2, lean: 0.7, legs: [[1.1, 1.6], [-0.5, 1.1]], arms: [[0.8, 1.0], [-0.6, 0.8]] })], [3, pose({ hx: -3, lean: 0.62, legs: [[1.0, 1.65], [-0.35, 1.25]], arms: [[0.9, 1.0], [-1.1, 0.7]] }), "s"],
  [5, pose({ hx: 7, lean: 0.2, legs: [[0.8, 0.5], [-0.85, 0.03]], arms: [[-0.7, 0.9], [1.75, 0.2]] }), "g"], [7, pose({ hx: 9, lean: -0.05, lift: 1, legs: [[0.7, 0.35], [-0.9, 0.02]], arms: [[-0.9, 0.8], [2.35, 0.15]] }), "s"],
  [9, pose({ hx: 8, lean: -0.05, legs: [[0.7, 0.45], [-0.8, 0.05]], arms: [[-0.7, 0.9], [2.45, 0.3]] })], [13, pose({ hx: 2 })]], f), crossFront: f >= 4 && f <= 10, fist2: f >= 4 && f <= 10, ...(bar ? { barA: [-1.2, -1.4, -1.6, -1.6, -0.2, 1.7, 2.3, 2.5, 2.55, 2.6, 2.65, 2.7, 2.8, 2.85][f] } : {}), ...(bar && f >= 4 && f <= 7 ? { estela: 0.2 } : {}) }))
// el remate a mano: se le acerca, levanta la pierna, aguanta, y le hunde el pie en la masa; después se cubre
const CUBRE = pose({ hx: -5, lean: -0.28, head: 1, legs: [[0.75, 0.45], [-0.5, 0.75]], arms: [[1.75, 1.75], [1.9, 1.5]] })
golpeJ("remate", 24, 20, (f) => CLAVES([[0, pose({ hx: -4 })], [3, pose({ hx: 0, lean: 0.2, legs: [[0.75, 0.5], [-0.6, 0.35]] })], [8, pose({ hx: 1, lean: -0.24, legs: [[2.0, 2.3], [-0.1, 0.12]], arms: [[0.9, 0.6], [-0.9, 0.6]] }), "s"],
  [11, pose({ hx: 0, lean: -0.32, lift: 1, legs: [[2.15, 2.1], [-0.12, 0.02]], arms: [[1.1, 0.5], [-1.2, 0.4]] })], [13, pose({ hx: 6, lean: 0.36, legs: [[1.12, 0.35], [-0.5, 0.2]], arms: [[-0.4, 0.8], [0.9, 0.8]] }), "g"],
  [17, pose({ hx: 7, lean: 0.44, legs: [[1.08, 0.42], [-0.55, 0.22]], arms: [[-0.5, 0.8], [0.8, 1.0]] }), "s"], [20, CUBRE], [23, { ...CUBRE, hx: -6 }]], f))

// con la pistola en la mano: el contragolpe es un tiro a quemarropa saliendo de abajo, y el remate, la pistola apoyada en la masa
const PG = { ground: true, ox: OX, oy: OY, lift: 0, hx: 0, lean: 0.14, head: 1, legs: [[0.45, 0.45], [-0.35, 0.25]], pistol: 0, reach: 11.4 }, pp = (o) => ({ ...PG, ...o })
conPistola("contra", 13, 28, (f) => ({ ...CLAVES([[0, pp({ hx: -2, lean: 0.6, legs: [[1.1, 1.6], [-0.5, 1.1]], pistol: -0.5, reach: 6 })], [3, pp({ hx: -2, lean: 0.4, legs: [[1.0, 1.4], [-0.5, 0.9]], pistol: -0.1, reach: 7 })],
  [5, pp({ hx: 4, lean: 0.24, legs: [[0.8, 0.7], [-0.7, 0.15]], pistol: 0.1 }), "g"], [7, pp({ hx: 1, lean: 0.0, legs: [[0.7, 0.4], [-0.6, 0.3]], pistol: 0.62, reach: 9.5 }), "s"], [12, pp({})]], f), flash: f === 5 || f === 6 ? 1 : 0 }))
conPistola("remate", 22, 20, (f) => { const q = CLAVES([[0, pp({ hx: -4 })], [4, pp({ hx: 1, lean: 0.24, legs: [[0.8, 0.6], [-0.6, 0.3]], pistol: -0.35, reach: 10 })], [7, pp({ hx: 2, lean: 0.3, legs: [[0.85, 0.7], [-0.6, 0.3]], pistol: -0.42 }), "s"],
  [12, pp({ hx: 3, lean: 0.32, legs: [[0.85, 0.72], [-0.62, 0.3]], pistol: -0.42 })], [13, pp({ hx: 2, lean: 0.24, legs: [[0.8, 0.6], [-0.62, 0.3]], pistol: -0.4 })], [15, pp({ hx: -1, lean: 0.02, legs: [[0.7, 0.4], [-0.6, 0.4]], pistol: 0.45, reach: 9.5 }), "s"],
  [18, pp({ hx: -4, lean: -0.2, legs: [[0.75, 0.45], [-0.5, 0.75]], pistol: 0.3, reach: 7 })], [21, pp({ hx: -5, lean: -0.22, legs: [[0.75, 0.5], [-0.5, 0.8]], pistol: 0.2, reach: 7 })]], f); return { ...q, flash: f === 13 || f === 14 ? 1 : 0 } })
{ // dónde está la linterna en cada cuadro, como en personajes.px.js
  for (const k in LAMPS) delete LAMPS[k]
  const nop = () => {}
  for (const [name, n, run] of LAMPREG.slice(-20)) for (let f = 0; f < n; f++) run(new Proxy({ frame: f, frames: n, phase: f / n }, { get: (t, k) => k in t ? t[k] : nop }))
  console.log("PELEA " + JSON.stringify(LAMPS))
}
sheet("pelea", ["josefal_pguardia", "josefal_pjab", "josefal_pgancho", "josefal_ppatada", "josefal_pgolpeado", "josefal_esquiva", "josefal_atras", "josefal_contra", "josefal_remate",
  "josefab_pguardia", "josefab_pjab", "josefab_pgancho", "josefab_ppatada", "josefab_pgolpeado", "josefab_esquiva", "josefab_atras", "josefab_contra", "josefab_remate", "josefa_lcontra", "josefa_lremate"], { pad: 1 })
