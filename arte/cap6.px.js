// La gente del Cap. 6 (Mateo 27:52): los vecinos del edificio Gómez ya en la vereda, el fraile de San Francisco y los refugiados en la basílica.
// Se pega atrás de vecinos.px.js y cap5.px.js (el mismo esqueleto y tamaño): ver tools/arte/cap6.sh. Miran a la derecha; el juego los espeja.
const N6 = [], g6 = (n, o, fn) => { N6.push(n); reg(n, { ...V, ...o }, fn) }, SEN = (c) => Math.sin(c.phase * Math.PI * 2)
const MOJADO = (k) => ({ ...k, pelo: [k.pelo[0], k.pelo[1], k.pelo[0]] }) // con la lluvia el pelo no brilla

// ---------------- qué lleva cada uno ----------------
// el hábito marrón: baja hasta los tobillos y se mueve con las piernas; el cordón blanco con sus nudos
const HAB = ["#6b4a32", "#46301f", "#8a6446"]
const habito = (c, { hip, Q, ps }) => { const s = Math.sin(ps.legs[0][0]) * 7, t = Math.sin(ps.legs[1][0]) * 7, baja = ps.hinca ? 6 : 13, y = Math.min(45, hip[1] + baja), a = Q(hip, 1, 5), b = Q(hip, 1, -4), x0 = R(hip[0] - 5 + Math.min(s, t) * 0.8), x1 = R(hip[0] + 4 + Math.max(s, t) * 0.8)
  c.poly([a[0], a[1], b[0], b[1], x1, R(y), x0, R(y)], HAB[0]); c.line(a[0], a[1], x0, R(y - 1), HAB[1]); c.line(b[0], b[1], x1, R(y - 1), HAB[2]); c.line(R(hip[0]), R(hip[1] + 3), R((x0 + x1) / 2), R(y), HAB[1]); c.hline(x0, R(y), x1 - x0 + 1, HAB[1])
  c.line(...Q(hip, 1, 4), ...Q(hip, 0, -4), "#e6dcc4"); const n = Q(hip, 0, -3); c.vline(n[0], n[1], 8, "#e6dcc4"); c.px(n[0] - 1, n[1] + 4, "#e6dcc4"); c.px(n[0] - 1, n[1] + 7, "#e6dcc4") }
const capucho = (c, hx, hy) => { c.rect(hx - 4, hy + 2, 6, 3, HAB[0]); c.hline(hx - 4, hy + 2, 5, HAB[2]); c.px(hx - 5, hy + 4, HAB[1]) }
const panuelo = (k) => (c, hx, hy) => { c.rect(hx - 4, hy - 7, 7, 4, k[0]); c.hline(hx - 3, hy - 8, 5, k[2]); c.rect(hx - 4, hy - 4, 3, 7, k[0]); c.vline(hx - 4, hy - 5, 8, k[1]); c.px(hx - 1, hy + 3, k[0]); c.px(hx, hy + 4, k[1]) }
const pollera = (k, largo = 11) => (c, { hip, Q, ps }) => { const s = Math.sin(ps.legs[0][0]) * 6, t = Math.sin(ps.legs[1][0]) * 6, y = hip[1] + largo, a = Q(hip, 1, 4), b = Q(hip, 1, -4), x0 = R(hip[0] - 4 + Math.min(s, t) * 0.7), x1 = R(hip[0] + 4 + Math.max(s, t) * 0.7)
  c.poly([a[0], a[1], b[0], b[1], x1, R(y), x0, R(y)], k[0]); c.line(a[0], a[1], x0, R(y - 1), k[1]); c.line(b[0], b[1], x1, R(y - 1), k[2]); c.hline(x0, R(y), x1 - x0 + 1, k[1]) }
const PO = ["#4a4656", "#302e3a", "#625e70"]

const G6 = {
  fraile: { piel: ["#c89470", "#966448", "#e2b28e"], top: HAB, bot: HAB, pie: ["#5a4230", "#3a2a1e"], pelo: ["#a8a29a", "#77716a", "#cbc6be"], wB: 5, wF: 4, legW: 4, armW: 4, entradas: true, barba: true, ojotas: true, falda: habito, cara: capucho },
  senora: { piel: ["#d4a484", "#a07458", "#eac2a4"], top: ["#5c4a5e", "#3c2f40", "#78647a"], bot: PO, pie: ["#2a2628", "#181618"], pelo: ["#c8c4be", "#969088", "#e4e0da"], wB: 4, wF: 4, legW: 3, armW: 3, mujer: true, falda: pollera(PO), cara: panuelo(["#8a8f9c", "#5e6370", "#adb2be"]) },
  muchacho: { piel: ["#c98d68", "#9a6448", "#e0aa84"], top: ["#2f5a52", "#1e3c38", "#467a70"], bot: ["#40454f", "#2a2e36", "#5a606c"], pie: ["#d8d4c8", "#9a968c"], pelo: ["#33241c", "#1e1410", "#52392c"], wB: 3, wF: 3, legW: 3, armW: 3, capucha: true, barba: true,
    cara: (c, hx, hy) => { c.px(hx + 1, hy - 2, "#1c1c22"); c.hline(hx + 2, hy - 1, 2, "#1c1c22"); c.px(hx + 4, hy - 2, "#1c1c22"); c.hline(hx - 1, hy - 2, 2, "#1c1c22") } }, // los anteojos
  padre: MOJADO(K.padre), madre: MOJADO(K.madre), rubia: MOJADO(K.rubia),
  // refugiados
  obrero: { piel: ["#a8734e", "#764c32", "#c48e68"], top: ["#3d5a80", "#283e5c", "#54769e"], bot: ["#4a463e", "#302d28", "#625d52"], pie: ["#4a3626", "#2e2016"], pelo: ["#2a201a", "#16100c", "#443428"], wB: 4, wF: 4, legW: 4, armW: 4, cara: gorra(["#8a3a32", "#5c2420", "#ac5448"]) },
  oficinista: { piel: ["#d8a882", "#a67a5a", "#eec6a2"], top: ["#d6d8d4", "#9ca2a4", "#eef0ec"], bot: ["#2e3240", "#1c1f2a", "#444a5c"], pie: ["#1c1a1a", "#0e0d0d"], pelo: ["#5a4030", "#3a281e", "#7c5a44"], wB: 4, wF: 4, legW: 3, armW: 3, encima: (c, { hip, Q }) => c.line(...Q(hip, 10, -3), ...Q(hip, 4, -3), "#7a2a30", 2) },
  joven: { piel: ["#b87f5c", "#85563c", "#d49c78"], top: ["#a4583a", "#743a26", "#c47654"], bot: ["#33506e", "#20364c", "#4a6c90"], pie: ["#c8ccd0", "#8c9094"], pelo: ["#241a1a", "#120c0c", "#40302e"], wB: 3, wF: 3, legW: 3, armW: 3, largo: 12, mujer: true },
  viejo: { piel: ["#cf9c7a", "#9c6e52", "#e6ba98"], top: ["#76705a", "#504c3c", "#948e74"], bot: ["#4c4c54", "#323238", "#66666e"], pie: ["#3a2c22", "#241a14"], pelo: ["#c0bcb4", "#8c8880", "#dedad2"], wB: 4, wF: 4, legW: 3, armW: 3, entradas: true },
}

// ---------------- cómo se mueven ----------------
const sentado = (f, n, o = {}) => { const s = Math.sin(f / n * Math.PI * 2); return { lean: 0.1 + 0.03 * s, hy: 5, legs: [[1.4, 1.4], [1.25, 1.35]], arms: [[0.75, 0.7], [0.6, 0.85]], head: s > 0.4 ? 1 : 0, pelo: 0.1, latigo: 0.3, ...o } }
const hincado = (s, o = {}) => ({ hinca: true, lean: 0.16 + 0.03 * s, hy: 8, legs: [[0.25, 1.8], [0.1, 1.7]], arms: [[1.0, 1.55], [0.9, 1.6]], ojos: 0, head: 1, pelo: 0.1, latigo: 0.3, ...o })
for (const n of Object.keys(G6)) {
  const k = G6[n], arms = n === "madre" ? { arms: ABRAZA } : {}, viejos = n === "senora" || n === "viejo", jor = viejos ? { lean: 0.2 } : {}
  g6("c6" + n + "_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { ...jor, ...arms }), k))
  g6("c6" + n + "_habla", { frames: 6, fps: 5 }, (c) => { const s = SEN(c); persona(c, parado(c.frame, 6, { ...jor, arms: [[0.6 + 0.22 * s, 1.2 + 0.25 * s], [0.2 - 0.08 * s, 0.7]], boca: c.frame % 3 === 1 ? 1 : 0, ...arms }), k) })
  g6("c6" + n + "_camina", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { ...jor, ...arms }), k))
  g6("c6" + n + "_corre", { frames: 16, fps: 20 }, (c) => { const p = corre(c.frame, k, viejos ? { amp: 0.6, lean: 0.3 } : {}); persona(c, { ...p, boca: 1, ...arms }, k) })
  if (n === "rubia" || n === "padre") continue
  if (n !== "madre") g6("c6" + n + "_reza", { frames: 6, fps: 3 }, (c) => persona(c, hincado(SEN(c)), k))
  if (n !== "fraile") g6("c6" + n + "_sentado", { frames: 8, fps: 4 }, (c) => persona(c, sentado(c.frame, 8, { ...(viejos ? { lean: 0.26, head: 1 } : {}), ...arms }), k))
  if (n !== "fraile") g6("c6" + n + "_tapa", { frames: 4, fps: 9 }, (c) => { const j = [0, 1, 0, -1][c.frame]; persona(c, { ...hincado(0), lean: 0.7, hx: j > 0 ? 1 : 0, head: 2, arms: n === "madre" ? ABRAZA : [[2.5 + 0.05 * j, 1.75], [2.3, 1.8]] }, k) }) // en el piso, con las manos en la cabeza
}
// los que descansan: la cabeza se le cae y se despierta
g6("c6viejo_duerme", { frames: 8, fps: 2 }, (c) => persona(c, sentado(c.frame, 8, { lean: 0.02, ojos: 0, head: [0, 0, 1, 1, 2, 2, 3, 1][c.frame], arms: [[0.5, 1.4], [0.4, 1.5]] }), G6.viejo))
// las frazadas de la sacristía, en el piso: tendidas, y con Josefa y Espe durmiendo
const FZ = { w: 74, h: 28, outline: "k" }, ROJA = ["#7c3038", "#54202a", "#9c4a4c"], AZUL = ["#4e6076", "#34425a", "#6e8298"], CRUDA = "#cdbf9c"
const colchon = (c, x, y, w) => { c.rect(x, y, w, 3, "#5a5448"); c.hline(x, y, w, "#7a7262"); c.rect(x + w - 11, y - 2, 11, 3, "#cfc8b4"); c.hline(x + w - 11, y, 11, "#a39c88") }
const tapada = (c, x, y, w, M, s) => { const a = x + w; c.poly([x, y + 2, x + 2, y - 3, x + 7, y - 4, x + w * 0.55, y - 5 - s, a - 6, y - 5 - s, a, y - 3 - s, a, y + 2].map(R), M[0]); c.line(x + 7, y - 4, R(a - 6), y - 5 - s, M[2]); c.hline(x, y + 2, w, M[1]); for (const q of [0.3, 0.62, 0.86]) { const u = R(x + w * q); c.line(u, y - 3 - s, u + 1, y + 1, CRUDA) } c.line(R(x + w * 0.45), y - 3, R(x + w * 0.5), y + 1, M[1]) }
const testa = (c, x, y, S, H, largo) => { c.rect(x + 1, y - 5, 7, 6, S[0]); c.hline(x + 1, y - 5, 6, S[2]); c.rect(x + 5, y - 6, 4, 7, H[0]); c.hline(x + 2, y - 6, 6, H[0]); c.vline(x + 8, y - 5, 6, H[1]); c.rect(x + 4, y, largo, 2, H[0]); c.hline(x + 4, y + 1, largo, H[1]); c.hline(x + 3, y - 3, 2, "#4a2c22") }
g6("c6frazadas", { ...FZ, frames: 1 }, (c) => { colchon(c, 6, 15, 60); c.poly([6, 16, 8, 12, 30, 11, 34, 16], ROJA[0]); c.hline(8, 12, 23, ROJA[2]); c.vline(15, 12, 4, CRUDA); c.vline(24, 12, 4, CRUDA); colchon(c, 14, 23, 46); c.poly([14, 24, 16, 20, 34, 20, 37, 24], AZUL[0]); c.hline(16, 20, 18, AZUL[2]); c.vline(22, 20, 4, CRUDA); c.vline(30, 20, 4, CRUDA) })
g6("c6duermen", { ...FZ, frames: 8, fps: 2 }, (c) => { const s = [0, 0, 1, 1, 1, 1, 0, 0][c.frame], e = [1, 0, 0, 0, 1, 1, 1, 1][c.frame]
  colchon(c, 6, 15, 60); testa(c, 54, 13, ["#d8a07c", "#a87054", "#eebc98"], ["#2a1c22", "#160e14"], 8); tapada(c, 8, 13, 47, ROJA, s)
  colchon(c, 14, 23, 46); testa(c, 49, 21, ["#dca884", "#ac785a", "#f0c4a2"], ["#54362a", "#38231c"], 6); tapada(c, 18, 21, 32, AZUL, e) })
// la señora pasa las cuentas del rosario
g6("c6senora_rosario", { frames: 8, fps: 4 }, (c) => persona(c, sentado(c.frame, 8, { lean: 0.24, head: 1, arms: [[0.8, 1.45 + 0.06 * (c.frame % 2)], [0.7, 1.5]], mano: (c, a) => { const y = R(a[1]); for (let i = 0; i < 6; i += 2) c.px(R(a[0]) + (i === 2 ? 1 : 0), y + 1 + i, "#d8b060"); c.px(R(a[0]), y + 7, "#8a8f9c") } }), G6.senora))
// el fraile: hace pasar, señala y empuja un banco
g6("c6fraile_senala", { frames: 4, fps: 5 }, (c) => persona(c, parado(c.frame, 4, { lean: 0.12, arms: [[1.6, 0.04 + 0.04 * (c.frame % 2)], [0.1, 0.5]], boca: c.frame % 2 }), G6.fraile))
g6("c6fraile_empuja", { frames: 8, fps: 9 }, (c) => { const s = SEN(c); persona(c, { lean: 0.55 + 0.05 * s, hy: 3, legs: [[0.5 + 0.12 * s, 0.7], [-0.75 + 0.1 * s, 0.2]], arms: [[1.0 - 0.06 * s, 0.35], [0.9 - 0.06 * s, 0.4]], head: 0 }, G6.fraile) })
g6("c6fraile_vela", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { arms: [[1.0, 0.75], [0.15, 0.4]], mano: (c, a) => { const x = R(a[0]), y = R(a[1]); c.rect(x, y - 6, 2, 6, "#efe6cc"); c.px(x, y - 8, "#fff2b8"); c.px(x + (c.frame % 2), y - 9, "#ffb648") } }), G6.fraile))
// el padre y la rubia dan algo
const dar = (cosa) => ({ arms: [[1.15, 0.35], [0.1, 0.4]], mano: cosa })
g6("c6padre_da", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, dar((c, a) => { const x = R(a[0]), y = R(a[1]); c.rect(x - 1, y - 6, 8, 6, "#d8dad4"); c.hline(x - 1, y - 1, 8, "#9a9e9a"); c.hline(x + 1, y - 4, 4, "#b8322e"); c.vline(x + 2, y - 5, 4, "#b8322e") })), G6.padre))
g6("c6rubia_da", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, dar((c, a) => { const x = R(a[0]), y = R(a[1]); c.rect(x - 1, y - 4, 6, 4, "#a87c4c"); c.hline(x - 1, y - 4, 6, "#c69a66"); c.px(x + 1, y - 5, "#d8b060"); c.px(x + 3, y - 5, "#d8b060") })), G6.rubia)) // una cajita de balas
// con paraguas, abajo de la lluvia
const paraguas = (k) => (c, a, b) => { const x = R(b[0]) + 1, y = R(b[1]); c.vline(x, y - 19, 19, "#3a3a40"); for (let i = 0; i < 6; i++) { const w = [3, 8, 11, 13, 14, 15][i]; c.hline(x - w + (w >> 1), y - 25 + i, w, i < 2 ? k[2] : k[0]) } c.hline(x - 7, y - 20, 15, k[1]); c.vline(x, y - 26, 2, "#3a3a40") }
g6("c6oficinista_paraguas", { ...V, h: 60, frames: 6, fps: 5 }, (c) => persona(c, { ...parado(c.frame, 6, { arms: [[0.15, 0.3], [0.9, 1.6]], mano: paraguas(["#2c3040", "#1a1c26", "#464c62"]) }), oy: 10 }, G6.oficinista))
g6("c6joven_paraguas", { ...V, h: 60, frames: 6, fps: 5 }, (c) => persona(c, { ...parado(c.frame, 6, { arms: [[0.15, 0.3], [0.9, 1.6]], mano: paraguas(["#8a2e3a", "#5c1c26", "#b04a58"]) }), oy: 10 }, G6.joven))
// el que pelea con un candelabro: el muchacho; el padre, con la barreta de la mochila
ARMAS.muchacho = (c, L) => { L(-4, 17, "#c8a04a", 2); L(-3, 15, "#ecca78", 1); L(16, 18, "#c8a04a", 5) }
ARMAS.padre = (c, L) => { L(-2, 16, "#5c636c", 2); L(14, 16, "#7d8692", 3) }
// el fraile, con un cirial de bronce
ARMAS.fraile = (c, L) => { L(-9, 18, "#a8843c", 2); L(-8, 16, "#d8b060", 1); L(15, 18, "#ecca78", 4); L(18, 22, "#efe6cc", 2) }
G5.muchacho = G6.muchacho; G5.padre = G6.padre; G5.fraile = G6.fraile
for (const n of ["muchacho", "padre", "fraile"]) { const k = G6[n]
  g6("c6" + n + "_pega", { ...AN, h: 66, frames: 8, fps: 15, loop: false }, (c) => { const [s, e, w, l] = GOLPE[c.frame], q = c.frame > 3 && c.frame < 7; persona(c, { ...an({ lean: l, hx: q ? 3 : -1, hy: 2, legs: q ? [[0.75, 0.5], [-0.6, 0.2]] : [[0.35, 0.3], [-0.45, 0.35]], arms: [[s, e], [s - 0.2, e + 0.1]], boca: q ? 2 : 1, mano: arma(n, w) }), oy: 16 }, k) })
  g6("c6" + n + "_alerta", { ...AN, h: 66, frames: 6, fps: 7 }, (c) => { const s = SEN(c); persona(c, { ...an({ lean: 0.16, hy: 2, legs: [[0.45, 0.45], [-0.4, 0.3]], arms: [[1.25 + 0.06 * s, 1.15], [0.95, 1.3]], head: s > 0 ? 1 : 0, mano: arma(n, 2.75 + 0.08 * s) }), oy: 16 }, k) })
  g6("c6" + n + "_avanza", { ...AN, h: 66, frames: 12, fps: 13 }, (c) => persona(c, { ...an(camina(c.frame, { lean: 0.18, arms: [[1.15, 1.2], [0.85, 1.35]], mano: arma(n, 2.7 + 0.08 * Math.sin(c.phase * 12.56)) })), oy: 16 }, k))
  g6("c6" + n + "_forcejea", { frames: 8, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, j = Math.sin(p), q = Math.sin(p * 2)
    persona(c, { lean: -0.1 + 0.16 * j, hx: R(-1 + j), hy: 2, legs: [[0.5 + 0.12 * q, 0.4], [-0.55, 0.3 + 0.15 * j]], arms: [[1.5 + 0.16 * j, 0.35], [1.35 - 0.2 * q, 0.5]], boca: c.frame % 4 < 3 ? 2 : 1, ojos: c.frame % 4 === 3 ? 0 : 1 }, k) }) }

// el fraile con el revólver que le da Josefa: a dos manos
const revolver = (flash, a = 0) => (c, m) => { const F = (u, v) => [R(m[0] + 1 + Math.cos(a) * u + Math.sin(a) * v), R(m[1] - 1 - Math.sin(a) * u + Math.cos(a) * v)], L = (u0, v0, u1, v1, k, w = 1) => c.line(...F(u0, v0), ...F(u1, v1), k, w)
  L(-1, 0, 0, 3, "#6b4426", 2); L(0, -1, 3, -1, "#3a3c46", 3); L(3, -2, 9, -2, "#565a66", 2); L(3, -2, 8, -2, "#7d8692"); if (flash) { const q = F(11, -2); c.ellipse(q[0] + 1, q[1], 4, 2, "#ffcf6a"); c.ellipse(q[0], q[1], 2, 1, "#fff6d8"); const u = F(14, -5), d = F(14, 1); c.px(u[0], u[1], "#ffb648"); c.px(d[0], d[1], "#ffb648") } }
const apunta = (o = {}) => ({ ...an({ lean: 0.06, hy: 2, legs: [[0.4, 0.3], [-0.42, 0.2]], arms: [[1.52, 0.04], [1.34, 0.3]], head: 0, mano: revolver(o.flash, o.a), ...o }), oy: 16 })
g6("c6fraile_apunta", { ...AN, h: 66, frames: 4, fps: 4 }, (c) => persona(c, apunta({ hy: 2 + (c.frame > 2 ? 1 : 0) }), G6.fraile))
g6("c6fraile_dispara", { ...AN, h: 66, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame; persona(c, apunta({ flash: f === 0, hx: [-1, -2, -1, 0, 0][f], a: [0, 0.5, 0.35, 0.15, 0][f], arms: [[[1.52, 1.75, 1.66, 1.58, 1.52][f], 0.1], [[1.34, 1.55, 1.48, 1.4, 1.34][f], 0.35]], boca: 1 }), G6.fraile) })
// los que se ven de espaldas, a lo lejos, entrando a la iglesia: arrastran los pies, con la cabeza caída y los bultos verdes en la espalda
for (const [n, piel, pelo, ropa, pant, largo] of [["a", "#6f8a72", "#2a2024", ["#7a7468", "#5c574e", "#918b7e"], ["#3c4252", "#2a2e3a"], 0], ["b", "#7b9680", "#3c2a22", ["#6a4a70", "#4e3654", "#83608a"], ["#6a4a70", "#4e3654"], 6], ["c", "#66806a", "#1c1a20", ["#48586c", "#344252", "#5e7086"], ["#4a4036", "#342c26"], 0]])
  g6("c6espalda_" + n, { w: 28, h: 50, outline: "k", frames: 10, fps: 8 }, (c) => { const s = SEN(c), b = Math.abs(s) > 0.6 ? 0 : 1, x = 14 + R(s), a = s > 0.2 ? 2 : 0, d = s < -0.2 ? 2 : 0, y = 13 + b
    c.rect(x - 5, 31, 4, 16 - a, pant[0]); c.rect(x + 1, 31, 4, 16 - d, pant[1]); c.hline(x - 5, 46 - a, 4, "#1c1a1c"); c.hline(x + 1, 46 - d, 4, "#1c1a1c")
    c.rect(x - 6, y, 12, 18, ropa[0]); c.vline(x - 6, y + 1, 17, ropa[2]); c.rect(x + 3, y + 1, 3, 17, ropa[1]); c.hline(x - 3, y + 9, 5, ropa[1]); if (largo) c.poly([x - 6, y + 17, x + 5, y + 17, x + 6, 38, x - 7, 38], ropa[0])
    c.rect(x - 9, y + 1, 3, 12, ropa[0]); c.rect(x - 9 + (a ? 1 : 0), y + 13, 3, 6, piel); c.rect(x + 6, y + 2, 3, 12, ropa[1]); c.rect(x + 6 - (d ? 1 : 0), y + 14, 3, 6, piel)
    for (const [u, v] of [[-3, 4], [0, 3], [-1, 7], [2, 6]]) { c.rect(x + u, y + v, 2, 2, "#5f9a4c"); c.px(x + u, y + v, "#a4d878") }
    const h = x + (n === "b" ? -2 : 2); c.rect(h - 1, y - 2, 3, 3, piel); c.rect(h - 4, y - 10, 8, 9, pelo); c.hline(h - 3, y - 11, 6, pelo); if (largo) c.rect(h - 4, y - 2, 8, 6, pelo) })

// ---------------- los heridos: acostados sobre un banco, tapados ----------------
const H6 = { w: 60, h: 18, outline: "k" }, tendido = (c, resp, e) => { c.clip([0, 0, 60, 18], () => 0); acostado(c, 14 - resp, ...e); c.line(46, 11 - resp, 50, 10 - resp, "#e6e0d0", 2); c.px(48, 10 - resp, "#a83232") }
g6("c6herido", { ...H6, frames: 6, fps: 3 }, (c) => tendido(c, RESPIRA(c.frame), ENF[0]))
g6("c6herida", { ...H6, frames: 6, fps: 3 }, (c) => tendido(c, RESPIRA(c.frame + 3), ENF[1]))
g6("c6herido_quieto", { ...H6, frames: 1 }, (c) => tendido(c, 0, ENF[0]))
// las velas del altar: se van acortando
for (const [n, l] of [["alta", 11], ["media", 7], ["baja", 3]]) g6("c6velas_" + n, { w: 34, h: 24, frames: 6, fps: 9 }, (c) => { for (let i = 0; i < 6; i++) { const h = l - [0, 1, 0, 1, 1, 0][i] - (i === 3 && l > 4 ? 2 : 0), x = 3 + i * 5, y = 22 - h, f = (c.frame * 5 + i * 7) % 6; c.rect(x, y, 2, h, "#efe6cc"); c.vline(x + 1, y, h, "#c8bc9a"); c.hline(x - 1, 22, 4, "#a8843c")
  c.px(x, y - 1, "#ff9a3c"); c.px(x + (f > 3 ? 1 : 0), y - 2, "#fff2b8"); c.px(x + (f > 3 ? 1 : 0), y - 3, "#ffcf6a"); if (f % 3 === 0) c.px(x + (f > 3 ? 1 : 0), y - 4, "#ffb648") } })
g6("c6velon", { w: 9, h: 40, frames: 6, fps: 9 }, (c) => { const f = c.frame; c.rect(3, 36, 4, 3, "#a8843c"); c.hline(1, 38, 8, "#7c5e28"); c.vline(4, 16, 21, "#c8a04a"); c.vline(5, 16, 21, "#8c6c2c"); c.hline(2, 15, 6, "#c8a04a"); c.rect(3, 7, 3, 8, "#efe6cc"); c.vline(5, 7, 8, "#c8bc9a"); c.px(4, 6, "#ff9a3c"); c.px(4 + (f > 3 ? 1 : 0), 5, "#fff2b8"); c.px(4 + (f % 2), 4, "#ffcf6a"); if (f % 3 === 0) c.px(4, 3, "#ffb648") })
// papeles de aliento: el celular de un refugiado que no tiene señal
g6("c6joven_celular", { frames: 6, fps: 4 }, (c) => persona(c, sentado(c.frame, 6, { head: 2, arms: [[0.85, 1.35], [0.75, 1.4]], mano: (c, a) => { c.rect(R(a[0]), R(a[1]) - 4, 3, 5, "#1c1c22"); c.vline(R(a[0]), R(a[1]) - 3, 3, "#bcd8f0") } }), G6.joven))
sheet("cap6", N6, { pad: 1 })
