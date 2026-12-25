// La pelea del piso 7 en Godot (pedido de Cris, 2026-12-23).
// Va pegado atrás de personajes.px.js, que tiene el esqueleto (tomero) y las paletas: lo arma tools/arte/pelea.sh.
// Cada animación son unas pocas poses clave con su cuadro; lo del medio se interpola. Todas apoyan el pie en el piso (ground).
const YA = LAMPREG.length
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
const MOVIDAS = {}, golpeJ = (n, frames, fps, fn) => { MOVIDAS[n] = [frames, fps, fn]; if (typeof PARA_TOMERO !== "undefined") return golpeT(n, frames, fps, fn); for (const [pre, bar] of [["josefal_", false], ["josefab_", true]]) {
  const full = pre + n, run = (c) => { SINMOCHILA = JOSEFA = LINT = true; BAR = bar; ANIM = { name: "tomero_" + n, full, c }; try { return tomero(c, conColeta(fn, c.frame, bar)) } finally { SINMOCHILA = JOSEFA = LINT = BAR = false } }
  anim(full, { ...TW, frames, fps, loop: false }, run); LAMPREG.push([full, frames, run]) } }
// el Tomero pelea con los mismos movimientos: con o sin la mochila, con la campera de lona o la de cuero (hoja aparte, pelea-tomero)
const DEL_TOMERO = []
const golpeT = (n, frames, fps, fn) => { for (const [pre, sin, cuero] of [["tomero_", false, false], ["tomerosin_", true, false], ["tomerocuero_", false, true], ["tomerocuerosin_", true, true]]) {
  const run = (c) => { SINMOCHILA = sin; CUERO = cuero; ANIM = { name: "tomero_" + n, full: pre + n, c }; try { return tomero(c, fn(c.frame, false)) } finally { SINMOCHILA = CUERO = false } }
  anim(pre + n, { ...TW, frames, fps, loop: false }, run); DEL_TOMERO.push(pre + n) } }
const conPistola = (n, frames, fps, fn) => typeof PARA_TOMERO !== "undefined" ? 0 : animJ("josefa_l" + n, { ...TW, frames, fps, loop: false }, (c) => tomero(c, { linterna: true, ...conColeta(fn, c.frame) }))

golpeJ("pguardia", 10, 10, (f) => { const p = f / 10 * Math.PI * 2, b = Math.sin(p)
  return pose({ lean: 0.14 + 0.025 * b, hx: 0.6 * Math.sin(p), legs: [[0.46 + 0.03 * b, 0.46 + 0.1 * b], [-0.46, 0.2 + 0.1 * b]], arms: [[0.45 + 0.04 * b, 1.25], [0.75 + 0.05 * b, 1.75 - 0.05 * b]] }) })
// Josefa no sabe pelear (Cris, 2026-12-23: menos juego de acción, más realista): pega con miedo, con lo que tiene en la mano, y le cuesta volver.
// el manotazo: estira el brazo de atrás sin girar el cuerpo, con la cabeza metida
golpeJ("pjab", 11, 26, (f, bar) => ({ ...CLAVES([[0, pose({})], [3, pose({ hx: -2, lean: 0.0, legs: [[0.42, 0.45], [-0.5, 0.4]], arms: [[0.5, 1.4], bar ? [-0.7, 0.9] : [0.2, 2.0]] }), "s"],
  [5, pose({ hx: 3, lean: 0.36, head: 1, legs: [[0.7, 0.7], [-0.6, 0.15]], arms: [[0.3, 1.5], [1.4, 0.15]] }), "g"], [7, pose({ hx: 4, lean: 0.42, head: 2, legs: [[0.75, 0.85], [-0.6, 0.2]], arms: [[0.4, 1.5], [1.2, 0.3]] })],
  [10, pose({ hx: 0, lean: 0.2 })]], f), crossFront: f >= 4 && f <= 8, fist2: f >= 4 && f <= 8, ...(bar ? { barA: [2.85, 1.6, 0.4, -0.6, 0.6, 1.5, 1.7, 1.9, 2.2, 2.6, 2.85][f] } : {}) }))
// el linternazo: levanta la mano de la linterna y la baja como un martillo; el envión la lleva puesta
golpeJ("pgancho", 13, 26, (f, bar) => ({ ...CLAVES([[0, pose({ hx: 1 })], [4, pose({ hx: -1, lean: -0.12, legs: [[0.45, 0.3], [-0.5, 0.3]], arms: [[2.5, 0.9], [0.6, 1.4]] }), "s"],
  [6, pose({ hx: 5, lean: 0.5, head: 1, legs: [[0.9, 1.0], [-0.65, 0.2]], arms: [[1.25, 0.25], [0.2, 1.3]] }), "g"], [8, pose({ hx: 6, lean: 0.62, head: 2, legs: [[0.95, 1.15], [-0.65, 0.25]], arms: [[0.7, 0.5], [-0.2, 1.0]] }), "s"],
  [12, pose({ hx: 1, lean: 0.2 })]], f), ...(bar ? { barA: [2.85, 2.9, 3, 3, 2.9, 2.6, 2.2, 2, 2.1, 2.3, 2.5, 2.7, 2.85][f] } : {}) }))
// la patada baja, con la planta, para sacárselo de adelante: casi pierde el equilibrio
golpeJ("ppatada", 15, 26, (f) => CLAVES([[0, pose({ hx: 1 })], [4, pose({ hx: 0, lean: 0.0, legs: [[1.25, 1.9], [-0.12, 0.2]], arms: [[0.8, 0.9], [-0.3, 1.0]] }), "s"],
  [6, pose({ hx: 3, lean: -0.2, legs: [[1.18, 0.12], [-0.3, 0.12]], arms: [[1.2, 0.4], [-0.9, 0.6]] }), "g"], [8, pose({ hx: 3, lean: -0.24, legs: [[1.12, 0.12], [-0.32, 0.12]], arms: [[1.3, 0.3], [-1.1, 0.5]] })],
  [11, pose({ hx: 4, lean: 0.36, head: 1, legs: [[0.85, 0.95], [-0.55, 0.45]], arms: [[0.4, 1.2], [-0.2, 1.2]] })], [14, pose({})]], f))
// le pegaron: la cabeza y el pecho se van para atrás, trastabilla y se recompone
golpeJ("pgolpeado", 9, 20, (f) => CLAVES([[0, pose({ lean: -0.15, hx: -1 })], [1, pose({ lean: -0.55, hx: -4, head: 1, legs: [[0.75, 0.35], [-0.1, 0.55]], arms: [[1.3, 0.3], [1.6, 0.3]] }), "s"],
  [3, pose({ lean: -0.45, hx: -6, head: 1, legs: [[0.55, 0.2], [-0.8, 0.5]], arms: [[0.8, 0.5], [-0.5, 0.6]] })], [6, pose({ lean: 0.5, hx: -5, head: 2, legs: [[0.75, 1.1], [-0.5, 0.7]], arms: [[0.6, 1.5], [0.9, 1.9]] })], [8, pose({ hx: -1 })]], f))
// el paso atrás: retrocede a los tropezones, con las manos adelante
golpeJ("atras", 12, 26, (f) => CLAVES([[0, pose({})], [2, pose({ hx: 0, lean: -0.1, legs: [[0.75, 0.5], [-0.3, 0.6]], arms: [[1.0, 0.8], [1.2, 0.8]] }), "s"],
  [5, pose({ hx: -3, lean: -0.24, head: 1, legs: [[0.5, 0.15], [-0.75, 0.35]], arms: [[1.3, 0.5], [1.5, 0.6]] })], [8, pose({ hx: -2, lean: 0.1, head: 1, legs: [[0.7, 0.9], [-0.35, 0.7]], arms: [[1.0, 0.8], [0.4, 1.0]] })], [11, pose({})]], f))
// el empujón: junta los brazos contra el pecho y lo saca con las dos manos y todo el peso
golpeJ("pempuja", 14, 26, (f) => ({ ...CLAVES([[0, pose({})], [3, pose({ hx: -2, lean: -0.04, legs: [[0.5, 0.6], [-0.5, 0.45]], arms: [[0.35, 2.2], [0.5, 2.2]] }), "s"],
  [5, pose({ hx: 4, lean: 0.46, head: 2, legs: [[0.8, 0.8], [-0.8, 0.08]], arms: [[1.4, 0.15], [1.6, 0.1]] }), "g"], [8, pose({ hx: 6, lean: 0.54, head: 2, legs: [[0.9, 0.95], [-0.85, 0.05]], arms: [[1.35, 0.1], [1.55, 0.05]] }), "s"],
  [13, pose({ hx: 1, lean: 0.22 })]], f), crossFront: f >= 4 && f <= 9, fist2: f >= 4 && f <= 9 }))

// ---- los agarres ----
// Tres hojas por agarre: 0 la va ganando el otro, 1 parejo, 2 se lo está por sacar. El juego elige según cuánto lleva del forcejeo.
// de frente: la tiene de los hombros y ella le frena la cabeza con las manos
const TIENE = [pose({ hx: -5, lean: -0.6, head: 1, legs: [[0.75, 0.55], [-0.35, 0.95]], arms: [[1.0, 1.35], [1.15, 1.45]] }), pose({ hx: -4, lean: -0.34, head: 1, legs: [[0.7, 0.5], [-0.55, 0.6]], arms: [[1.15, 0.85], [1.35, 0.85]] }),
  pose({ hx: -2, lean: -0.02, head: 2, legs: [[0.6, 0.45], [-0.75, 0.25]], arms: [[1.35, 0.35], [1.55, 0.3]] })]
// en el piso: de espaldas, con las rodillas arriba, y lo aguanta con los brazos
const ABAJO = { ox: OX, oy: OY, hx: 2, head: 0 }
const ENCIMA = [{ ...ABAJO, hy: 15, lean: -1.5, legs: [[1.75, 1.7], [1.35, 1.5]], arms: [[2.1, 1.3], [2.3, 1.2]] }, { ...ABAJO, hy: 15, lean: -1.42, legs: [[2.0, 1.9], [1.6, 1.7]], arms: [[2.25, 0.8], [2.45, 0.7]] },
  { ...ABAJO, hy: 14, lean: -1.3, legs: [[2.3, 2.0], [1.95, 1.9]], arms: [[2.3, 0.35], [2.5, 0.3]] }]
const tiembla = (p, f, k = 1) => { const a = [0, 1, 0.3, -0.7, -0.2, 0.6][f] * k; return { ...p, hx: p.hx + a, lean: p.lean + a * 0.05, arms: p.arms.map(([s, e], i) => [s + a * 0.05 * (i ? 1 : -1), e - a * 0.07]), legs: p.legs.map(([t, n], i) => [t + a * 0.05 * (i ? -1 : 1), n + a * 0.08]) } }
for (let i = 0; i < 3; i++) { golpeJ("ptiene" + i, 6, 10, (f) => tiembla(TIENE[i], f)); golpeJ("pabajo" + i, 6, 10, (f) => tiembla(ENCIMA[i], f)) }
// cae de espaldas con él encima
golpeJ("ptumba", 6, 20, (f) => CLAVES([[0, { ...pose({ hx: -3, lean: -0.5 }), ground: false, hy: 2 }], [3, { ...ENCIMA[0], hy: 11, lean: -1.2 }, "g"], [5, ENCIMA[0]]], f))
// se lo saca con los dos pies
golpeJ("ppatea", 10, 24, (f) => CLAVES([[0, ENCIMA[1]], [3, { ...ENCIMA[1], legs: [[2.5, 2.4], [2.2, 2.3]] }, "s"], [5, { ...ENCIMA[1], hy: 14, lean: -1.25, legs: [[2.15, 0.15], [1.9, 0.2]], arms: [[-0.6, 0.4], [-0.9, 0.3]] }, "g"], [9, { ...ENCIMA[1], legs: [[1.6, 0.9], [1.3, 1.0]], arms: [[-0.4, 0.6], [-0.7, 0.5]] }]], f))
// se levanta como puede: se sienta, apoya una mano, y arriba
golpeJ("plevanta", 15, 20, (f) => CLAVES([[0, { ...ENCIMA[1], legs: [[1.6, 0.9], [1.3, 1.0]], arms: [[-0.4, 0.6], [-0.7, 0.5]] }], [5, { ...ABAJO, hy: 14, lean: -0.45, legs: [[2.0, 1.9], [1.5, 1.4]], arms: [[0.9, 0.9], [-0.7, 0.2]] }],
  [10, { ...ABAJO, hx: 1, hy: 8, lean: 0.7, head: 1, legs: [[1.5, 1.9], [0.1, 1.6]], arms: [[0.9, 0.9], [0.4, 0.4]] }], [14, { ...ABAJO, hx: 0, hy: 1, lean: 0.24, legs: [[0.46, 0.5], [-0.46, 0.3]], arms: GU.arms }]], f))
// el remate a mano: se le acerca, levanta la pierna, aguanta, y le hunde el pie en la masa; después se cubre
const CUBRE = pose({ hx: -5, lean: -0.28, head: 1, legs: [[0.75, 0.45], [-0.5, 0.75]], arms: [[1.75, 1.75], [1.9, 1.5]] })
golpeJ("remate", 24, 20, (f) => CLAVES([[0, pose({ hx: -4 })], [3, pose({ hx: 0, lean: 0.2, legs: [[0.75, 0.5], [-0.6, 0.35]] })], [8, pose({ hx: 1, lean: -0.24, legs: [[1.6, 2.1], [-0.1, 0.12]], arms: [[0.9, 0.6], [-0.9, 0.6]] }), "s"],
  [11, pose({ hx: 0, lean: -0.2, legs: [[1.7, 2.0], [-0.12, 0.02]], arms: [[1.1, 0.5], [-1.2, 0.4]] })], [13, pose({ hx: 6, lean: 0.36, legs: [[1.12, 0.35], [-0.5, 0.2]], arms: [[-0.4, 0.8], [0.9, 0.8]] }), "g"],
  [17, pose({ hx: 7, lean: 0.44, legs: [[1.08, 0.42], [-0.55, 0.22]], arms: [[-0.5, 0.8], [0.8, 1.0]] }), "s"], [20, CUBRE], [23, { ...CUBRE, hx: -6 }]], f))

// con la pistola en la mano: el remate es un tiro de cerca
const PG = { ground: true, ox: OX, oy: OY, lift: 0, hx: 0, lean: 0.14, head: 1, legs: [[0.45, 0.45], [-0.35, 0.25]], pistol: 0, reach: 11.4 }, pp = (o) => ({ ...PG, ...o })
conPistola("remate", 22, 20, (f) => { const q = CLAVES([[0, pp({ hx: -4 })], [4, pp({ hx: 1, lean: 0.24, legs: [[0.8, 0.6], [-0.6, 0.3]], pistol: -0.35, reach: 10 })], [7, pp({ hx: 2, lean: 0.3, legs: [[0.85, 0.7], [-0.6, 0.3]], pistol: -0.42 }), "s"],
  [12, pp({ hx: 3, lean: 0.32, legs: [[0.85, 0.72], [-0.62, 0.3]], pistol: -0.42 })], [13, pp({ hx: 2, lean: 0.24, legs: [[0.8, 0.6], [-0.62, 0.3]], pistol: -0.4 })], [15, pp({ hx: -1, lean: 0.02, legs: [[0.7, 0.4], [-0.6, 0.4]], pistol: 0.45, reach: 9.5 }), "s"],
  [18, pp({ hx: -4, lean: -0.2, legs: [[0.75, 0.45], [-0.5, 0.75]], pistol: 0.3, reach: 7 })], [21, pp({ hx: -5, lean: -0.22, legs: [[0.75, 0.5], [-0.5, 0.8]], pistol: 0.2, reach: 7 })]], f); return { ...q, flash: f === 13 || f === 14 ? 1 : 0 } })
// ---- los tentáculos del Ente (solo el Tomero) ----
if (typeof PARA_TOMERO !== "undefined") {
  // lo arrastra de una pierna: boca abajo, clavando las uñas en la tierra; patalea con la otra
  golpeJ("parrastra", 8, 10, (f) => { const p = f / 8 * Math.PI * 2, s = Math.sin(p), u = Math.sin(p + 2)
    return { ox: OX, oy: OY, hx: -2 + s, hy: 14, lean: 1.42 + 0.05 * u, head: -2, prone: true, legs: [[-1.72 + 0.04 * s, 0.05], [-1.3 + 0.25 * u, 0.5 + 0.5 * s]], arms: [[1.5 + 0.3 * s, 0.2 - 0.35 * s], [1.5 - 0.3 * s, 0.2 + 0.35 * s]] } })
  // lo levanta de la cintura: hace fuerza con las dos manos contra el tentáculo y patalea en el aire
  golpeJ("palza", 8, 11, (f) => { const p = f / 8 * Math.PI * 2, s = Math.sin(p), u = Math.sin(p + 1.6)
    return { ox: OX, oy: OY, hx: 0, hy: 0, lean: 0.32 + 0.12 * s, head: 1, legs: [[0.35 + 0.55 * u, 0.7 + 0.45 * s], [0.05 - 0.5 * u, 0.8 - 0.4 * s]], arms: [[0.35 + 0.1 * s, 0.75], [0.15 - 0.1 * s, 0.9]] } })
}
const NUEVAS = LAMPREG.length - YA
if (typeof PARA_TOMERO === "undefined") { // dónde está la linterna en cada cuadro, como en personajes.px.js
  for (const k in LAMPS) delete LAMPS[k]
  const nop = () => {}
  for (const [name, n, run] of LAMPREG.slice(-NUEVAS)) for (let f = 0; f < n; f++) run(new Proxy({ frame: f, frames: n, phase: f / n }, { get: (t, k) => k in t ? t[k] : nop }))
  console.log("PELEA " + JSON.stringify(LAMPS))
}
if (typeof PARA_TOMERO !== "undefined") sheet("pelea-tomero", DEL_TOMERO.filter((n) => !/remate/.test(n)), { pad: 1 })
else sheet("pelea", LAMPREG.slice(-NUEVAS).map(([n]) => n), { pad: 1 })
