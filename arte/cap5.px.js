// La gente del Cap. 5: los voluntarios del campamento del Gambarte, los médicos, los enfermos, Clara (la mamá de Espe) y el perro.
// Se pega atrás de vecinos.px.js (el mismo esqueleto y tamaño): ver tools/arte/cap5.sh. Miran a la derecha; el juego los espeja.
const BLANCO = ["#cfd2cc", "#969c9c", "#eceee8"], TELA = ["#c8c4b4", "#8e8b80", "#e6e2d2"]

// ---------------- qué lleva cada uno ----------------
// la pechera naranja de los voluntarios, con su franja que refleja
const pechera = (wB, wF) => (c, { hip, Q }) => {
  const q = [[1, wB], [11, wB - 1], [11, -wF + 1], [1, -wF]].map(([a, b]) => Q(hip, a, b))
  c.poly(q.flat(), "#cf6a26"); c.line(...q[0], ...q[1], "#8e4116"); c.line(...q[3], ...q[2], "#ea9040"); c.line(...Q(hip, 4, wB - 1), ...Q(hip, 4, -wF), "#dcdcc8")
}
const colita = (H) => (c, hx, hy, ps) => { const a = ps.pelo ?? 0.2; for (let i = 0; i < 7; i++) { const x = R(hx - 4 - Math.sin(a) * i), y = R(hy - 4 + Math.cos(a) * i * 0.9); c.hline(x - 1, y, 3 - (i > 4 ? 1 : 0), i % 3 === 1 ? H[2] : H[0]) } c.px(hx - 4, hy - 4, "#c8483c") }
const rodete = (H) => (c, hx, hy) => { c.ellipse(hx - 4, hy - 6, 2, 2, H[0]); c.px(hx - 4, hy - 7, H[2]); c.rect(hx + 1, hy + 1, 3, 2, "#8fc0c4"); c.px(hx - 1, hy + 1, "#8fc0c4") } // el rodete y el barbijo en el mentón
const gorra = (A) => (c, hx, hy) => { c.rect(hx - 3, hy - 8, 7, 4, A[0]); c.hline(hx - 2, hy - 8, 5, A[2]); c.hline(hx + 2, hy - 5, 6, A[1]) }
const guardapolvo = (k) => (c, { hip, Q, ps }) => { const s = Math.sin(ps.legs[0][0]) * 4, t = Math.sin(ps.legs[1][0]) * 4, y = hip[1] + 10
  const a = Q(hip, 1, 4), b = Q(hip, 1, -4); c.poly([a[0], a[1], b[0], b[1], R(hip[0] + 3 + Math.max(s, t)), R(y), R(hip[0] - 4 + Math.min(s, t)), R(y)], k[0])
  c.line(a[0], a[1], R(hip[0] - 4 + Math.min(s, t)), R(y - 1), k[1]); c.line(b[0], b[1], R(hip[0] + 2 + Math.max(s, t)), R(y - 1), k[2]) }

const G5 = {
  // la que lo hace trabajar apenas llega
  voluntaria: { piel: ["#c08a64", "#8c5e42", "#dca882"], top: ["#4a5e52", "#30403a", "#687e70"], bot: ["#40557a", "#2c3a56", "#5a719a"], pie: ["#6e4c34", "#4a3222"], pelo: ["#3a241a", "#22140e", "#5a3c2c"], wB: 3, wF: 3, legW: 3, armW: 3, mujer: true, encima: pechera(3, 3) },
  medica: { piel: ["#d8a480", "#a47456", "#ecc2a0"], top: ["#5f9aa0", "#40707a", "#84b8ba"], bot: ["#5f9aa0", "#40707a", "#84b8ba"], pie: ["#dcdcd4", "#a0a09a"], pelo: ["#6a4a34", "#46301f", "#8c6848"], wB: 3, wF: 3, legW: 3, armW: 3, mujer: true },
  // maneja el auto y le da el fusil
  chofer: { piel: ["#b98660", "#875a40", "#d6a47e"], top: ["#5e5348", "#3e362e", "#7c7062"], bot: ["#4a4a44", "#30302c", "#64645c"], pie: ["#3a2c22", "#241a14"], pelo: ["#4a4440", "#2e2a28", "#7a726c"], wB: 4, wF: 4, legW: 4, armW: 3, barba: true, encima: pechera(4, 4), cara: gorra(["#3c4c66", "#26324a", "#566a88"]) },
  pibe: { piel: ["#d09a74", "#9a6a4c", "#e8b996"], top: ["#8c3a3a", "#5e2426", "#ae5450"], bot: ["#34363e", "#202228", "#4c4e58"], pie: ["#d8d4c8", "#9a968c"], pelo: ["#241a16", "#120c0a", "#40302a"], wB: 3, wF: 3, legW: 3, armW: 3, encima: pechera(3, 3) },
  doctor: { piel: ["#c89470", "#966448", "#e2b28e"], top: BLANCO, bot: ["#4e5a68", "#343c48", "#6c7a8a"], pie: ["#2e2a2a", "#1a1818"], pelo: ["#8a8682", "#5e5a58", "#b0aca8"], wB: 4, wF: 3, legW: 3, armW: 3, entradas: true, barba: true, falda: guardapolvo(BLANCO) },
  // Clara: el pelo de Espe, el camisón del hospital con un saco de lana encima, la venda en la cintura y la pierna
  clara: { piel: ["#dcac8a", "#a87a5c", "#f0caa8"], top: ["#8a5a5e", "#5e3a40", "#a8767a"], bot: ["#d6a888", "#a4785a", "#ecc6a6"], pie: ["#b8b0a0", "#827c70"], pelo: ["#94683e", "#664426", "#be9060"], wB: 3, wF: 3, legW: 3, armW: 3, largo: 13, mujer: true, falda: guardapolvo(["#9fbcc0", "#6c888e", "#c2d8d8"]),
    encima: (c, { hip, Q }) => { c.line(...Q(hip, 2, 3), ...Q(hip, 3, -3), "#e6e0d0", 2); const m = Q(hip, 3, -2); c.px(m[0], m[1], "#a83232"); c.px(m[0], m[1] + 1, "#a83232"); c.px(m[0] - 1, m[1], "#c04a42") } },
}
G5.voluntaria.cara = colita(G5.voluntaria.pelo); G5.medica.cara = rodete(G5.medica.pelo); G5.medica.falda = guardapolvo(BLANCO)
G5.medica.encima = (c, { hip, Q }) => { c.line(...Q(hip, 1, 3), ...Q(hip, 11, 3), BLANCO[1]); c.line(...Q(hip, 1, 2), ...Q(hip, 11, 2), BLANCO[0]); c.line(...Q(hip, 1, -3), ...Q(hip, 11, -2), BLANCO[2]) } // el guardapolvo abierto

// ---------------- cómo se mueven ----------------
const camina = (f, o = {}) => { const g = (i) => { const r = RUN16[Math.round(i * 16 / 12) % 16]; return [0.06 + r[0] * 0.5, 0.1 + r[1] * 0.45] }, a = g(f), b = g((f + 6) % 12), arm = (th) => [0.05 - (th - 0.06) * 0.9, 0.35]
  return { ground: true, lean: 0.08, legs: [a, b], arms: [arm(b[0]), arm(a[0])], head: 0, pelo: 0.25, onda: f / 12 * Math.PI * 4, ...o } }
const parado = (f, n, o = {}) => { const b = Math.sin(f / n * Math.PI * 2) > 0.3 ? 0 : 1; return { lean: 0.04, hy: 1, legs: [[0.12, 0.06], [-0.14, 0.05]], arms: [[0.12, 0.35], [-0.08, 0.25]], head: b, pelo: 0.12, onda: f, latigo: 0.4, ...o } }
const N5 = [], g5 = (n, o, fn) => { N5.push(n); reg(n, { ...V, ...o }, fn) }
for (const n of ["voluntaria", "medica", "chofer", "pibe", "doctor"]) {
  const k = G5[n]
  g5(n + "_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6), k))
  g5(n + "_habla", { frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, parado(c.frame, 6, { arms: [[0.5 + 0.2 * s, 1.3 + 0.25 * s], [0.05, 0.4]], boca: c.frame % 3 === 1 ? 1 : 0 }), k) })
  if (n !== "doctor") g5(n + "_corre", { frames: 16, fps: 20 }, (c) => persona(c, { ...corre(c.frame, k), boca: 1 }, k))
  g5(n + "_camina", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame), k))
}
// la camilla se lleva entre dos: ella adelante, con las manos atrás; el Tomero atrás (arte/fal.px.js)
g5("voluntaria_lleva", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { lean: 0.16, arms: [[-0.62, 0.12], [-0.5, 0.12]] }), G5.voluntaria))
g5("voluntaria_llevaq", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.1, arms: [[-0.62, 0.12], [-0.5, 0.12]] }), G5.voluntaria))
g5("medica_atiende", { frames: 6, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, { lean: 0.62, hy: 2, legs: [[0.35, 0.5], [-0.25, 0.3]], arms: [[1.05 + 0.12 * s, 0.4], [0.9 - 0.15 * s, 0.55]], head: 1 }, G5.medica) })
// el chofer le muestra el fusil, con las dos manos
g5("chofer_da", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { arms: [[0.75, 0.75], [0.45, 0.95]], mano: (c, a, b) => { const x = R((a[0] + b[0]) / 2) - 11, y = R(a[1]) - 1
  c.rect(x, y, 6, 2, "#6b4426"); c.hline(x, y + 2, 3, "#6b4426"); c.rect(x + 6, y - 1, 7, 3, "#262326"); c.hline(x + 6, y - 1, 7, "#4a4650"); c.rect(x + 9, y + 2, 2, 3, "#262326"); c.rect(x + 13, y - 1, 6, 2, "#6b4426"); c.hline(x + 19, y, 7, "#262326"); c.px(x + 23, y - 1, "#262326") } }), G5.chofer))
// volante: sentado, manejando (se lo ve por la ventanilla)
g5("chofer_maneja", { frames: 4, fps: 6 }, (c) => persona(c, { lean: 0.02, hy: 8, legs: [[1.5, 0.6], [1.4, 0.7]], arms: [[1.15 + 0.04 * Math.sin(c.phase * 6.28), 0.3], [1.0, 0.4]], head: 0 }, G5.chofer))
g5("chofer_mira", { frames: 4, fps: 6 }, (c) => persona(c, { lean: -0.16, hy: 8, legs: [[1.5, 0.6], [1.4, 0.7]], arms: [[1.15, 0.3], [1.0, 0.4]], head: -2, boca: 1 }, G5.chofer))

// ---------------- Clara ----------------
const LADO = [0.3, 2.05] // la mano en la herida
const cojea = (f, n, amp, o = {}) => { // la pierna de adelante no la puede doblar: apoya corto y el cuerpo se le va
  const w = camina(f * 12 / n % 12 | 0), s = Math.sin(f / n * Math.PI * 2), malo = Math.max(0, s)
  return { ...w, legs: [[w.legs[0][0] * 0.62 * amp, 0.1], [w.legs[1][0] * amp, w.legs[1][1]]], lean: 0.14 + 0.13 * malo, head: malo > 0.4 ? 1 : 0, arms: [LADO, [0.1 + 0.45 * s, 0.5]], pelo: 0.25 + 0.15 * s, ...o } }
g5("clara_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.12, arms: [LADO, [0.05, 0.3]] }), G5.clara))
g5("clara_habla", { frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, parado(c.frame, 6, { lean: 0.14, arms: [[0.9 + 0.12 * s, 0.9], [0.5 - 0.1 * s, 1.1]], boca: c.frame % 3 === 1 ? 1 : 0 }), G5.clara) })
g5("clara_foto", { frames: 6, fps: 4 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.14, arms: [[1.15, 0.6], [0.2, 1.7]], mano: (c, a) => { c.rect(R(a[0]), R(a[1]) - 5, 5, 6, "#efe8d6"); c.rect(R(a[0]) + 1, R(a[1]) - 4, 3, 4, "#5c7a48"); c.px(R(a[0]) + 2, R(a[1]) - 4, "#d8a888"); c.hline(R(a[0]) + 1, R(a[1]) - 5, 3, "#b8402e") } }), G5.clara))
g5("clara_camina", { frames: 12, fps: 10 }, (c) => persona(c, cojea(c.frame, 12, 1), G5.clara))
g5("clara_corre", { frames: 12, fps: 16 }, (c) => persona(c, cojea(c.frame, 12, 1.45, { boca: 1, pelo: 0.7 }), G5.clara))
g5("clara_asustada", { frames: 4, fps: 8 }, (c) => { const j = [0, 1, 0, -1][c.frame]; persona(c, { lean: -0.12, hy: 2, legs: [[0.35, 0.35], [-0.4, 0.3]], arms: [[1.5, 1.6 + 0.05 * j], [1.3, 1.8]], boca: 1, head: j > 0 ? 1 : 0, pelo: 0.05 }, G5.clara) })
g5("clara_agacha", { frames: 4, fps: 12, loop: false }, (c) => { const t = [0.3, 0.7, 1, 1][c.frame]; persona(c, { lean: 0.12 + 0.35 * t, hy: R(8 * t), legs: [[1.35 * t, 2.2 * t], [0.75 * t, 2.0 * t]], arms: [LADO, [0.5, 1.2]], head: R(t), pelo: 0.4 }, G5.clara) })
g5("clara_esconde", { frames: 4, fps: 6 }, (c) => { const j = [0, 1, 0, 0][c.frame]; persona(c, { lean: 0.6, hy: 9, hx: 2, legs: [[1.4, 2.3], [0.9, 2.1]], arms: [[2.3, 1.75], [2.1, 1.8]], ojos: 0, head: 1 + j, pelo: 0.6 }, G5.clara) })
g5("clara_forcejea", { frames: 8, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, j = Math.sin(p), q = Math.sin(p * 2)
  persona(c, { lean: -0.22 + 0.14 * j, hx: R(-1 + j), hy: 2, legs: [[0.5 + 0.12 * q, 0.4], [-0.55, 0.3 + 0.15 * j]], arms: [[1.5 + 0.2 * j, 0.6], [1.3 - 0.3 * q, 0.8]], boca: c.frame % 4 < 3 ? 2 : 1, ojos: c.frame % 4 === 3 ? 0 : 1, pelo: -0.3 + 0.4 * j, onda: p * 2, latigo: 1.6 }, G5.clara) })

// ---------------- los enfermos y los tapados ----------------
// catre de campaña: lona verde sobre patas cruzadas. 60x30, pisa en y = 27
const catre = (c) => { c.line(6, 27, 14, 16, "#5c5f5a", 1); c.line(14, 27, 6, 16, "#484b46", 1); c.line(46, 27, 54, 16, "#5c5f5a", 1); c.line(54, 27, 46, 16, "#484b46", 1); c.rect(2, 14, 56, 3, "#4e5c42"); c.hline(2, 14, 56, "#6c7c5a"); c.hline(2, 16, 56, "#36402e") }
const CT = { w: 60, h: 30, outline: "k" }
const acostado = (c, y, M, S, H) => { // la cabeza a la derecha, tapado con una manta hasta el pecho
  c.poly([4, y + 1, 12, y - 3, 34, y - 4, 40, y - 3, 41, y + 2, 4, y + 2], M[0]); c.line(12, y - 3, 40, y - 4, M[2]); c.hline(5, y + 1, 36, M[1]); c.line(20, y - 3, 22, y + 1, M[1]); c.line(31, y - 4, 32, y + 1, M[1])
  c.rect(40, y - 2, 5, 4, S[1]); c.rect(45, y - 4, 7, 6, S[0]); c.hline(45, y - 4, 6, S[2]); c.px(49, y - 4, "#2a1a16"); c.rect(51, y - 4, 3, 6, H); c.rect(50, y + 1, 6, 2, "#c8ccc6") }
const RESPIRA = (f) => [0, 0, 1, 1, 1, 0][f % 6]
const ENF = [[["#5a6a86", "#3c4860", "#7a8caa"], ["#b8a48a", "#84745e", "#d0bea2"], "#3a2a20"], [["#7a4a42", "#54302c", "#98645a"], ["#c4ac96", "#8e7a68", "#dccab6"], "#8a8680"], [["#4e6a52", "#344a38", "#6c8a70"], ["#a8987e", "#786a56", "#c2b296"], "#1e1614"]]
ENF.forEach((e, i) => g5("enfermo" + i, { ...CT, frames: 6, fps: 3 }, (c) => { catre(c); acostado(c, 12 - RESPIRA(c.frame + i * 2), ...e) }))
g5("enfermo_tose", { ...CT, h: 34, frames: 8, fps: 8 }, (c) => { const f = c.frame, d = [0, 1, 3, 2, 3, 1, 0, 0][f]; c.clip([0, 4, 60, 30], (c) => 0); const y = 4 // sentado en el catre, doblado
  c.line(6, 31, 14, 20, "#5c5f5a", 1); c.line(14, 31, 6, 20, "#484b46", 1); c.line(46, 31, 54, 20, "#5c5f5a", 1); c.line(54, 31, 46, 20, "#484b46", 1); c.rect(2, 18, 56, 3, "#4e5c42"); c.hline(2, 18, 56, "#6c7c5a")
  c.rect(24, 14, 14, 4, "#5a6a86"); c.line(37, 16, 41, 24, "#5a6a86", 4); c.line(41, 24, 40, 30, "#b8a48a", 2); c.hline(39, 31, 5, "#84745e") // piernas
  c.line(28, 16, 31 + d, 6 + d, "#8a8678", 7); c.line(26, 15, 29 + d, 6 + d, "#5e5b50", 2); const x = 33 + d * 2, h = 1 + d; c.rect(x, h, 7, 6, "#b8a48a"); c.rect(x - 1, h - 1, 7, 3, "#3a2a20"); c.px(x + 5, h + 3, "#2a1a16"); c.line(33 + d, 8 + d, 39 + d, 9 + d, "#8a8678", 2); c.rect(x + 5, h + 4, 3, 3, "#c4ac96") })
g5("catre", { ...CT, frames: 1 }, (c) => { catre(c); c.rect(44, 11, 9, 3, "#c8ccc6"); c.hline(44, 13, 9, "#969a96"); c.rect(10, 12, 12, 2, "#5a6a86") })
// tapados con una sábana, en el piso. bulto(alza): cuánto se levanta el torso adentro de la tela
const sabana = (cc, a, j = 0) => { const e = (f) => (...q) => f(...q.map((v) => Array.isArray(v) ? v.map(R) : typeof v === "number" ? R(v) : v)), c = { poly: e((...q) => cc.poly(...q)), line: e((...q) => cc.line(...q)), hline: e((...q) => cc.hline(...q)), px: e((...q) => cc.px(...q)) } // a píxel entero
  const y = 25, k = a // a: 0 acostado, 1 sentado
  const hx = 44 - 14 * k + j, hy = 18 - 13 * k, W = TELA
  c.poly([4, y + 1, 5, y - 4, 12, y - 5, 24, y - 6 - 2 * k, 33 - 9 * k, hy + 3 + 6 * k, hx - 1, hy + 1 + 3 * k, hx, hy - 1, hx + 5, hy - 1, hx + 7, hy + 2 + 2 * k, hx + 9, hy + 3 + 5 * k, hx + 10, y + 1], W[0])
  c.line(12, y - 5, 28, y - 6 - 2 * k, W[2]); c.line(33 - 8 * k, hy + 3 + 6 * k, hx, hy + 3 * k, W[2]); c.line(hx + 7, hy, hx + 9 - 2 * k, y, W[1]); c.line(18, y - 4, 20, y, W[1]); c.line(hx, hy + 5, hx - 2, y, W[1]); c.line(8, y - 3, 7, y, W[1]); c.hline(4, y, 48 - 14 * k, W[1])
  if (k > 0.6) { c.px(hx + 6, hy + 4, "#6e6a60"); c.px(hx + 7, hy + 4, "#6e6a60") } }
g5("tapado", { ...CT, frames: 1 }, (c) => sabana(c, 0))
g5("tapado_mueve", { ...CT, frames: 8, fps: 8 }, (c) => sabana(c, [0, 0.04, 0.1, 0.05, 0, 0, 0.08, 0.03][c.frame], [0, 0, 1, 0, 0, 0, -1, 0][c.frame]))
g5("tapado_levanta", { ...CT, frames: 10, fps: 9, loop: false }, (c) => sabana(c, [0.05, 0.1, 0.25, 0.4, 0.55, 0.75, 0.9, 1, 1, 1][c.frame], [0, 1, 0, 1, 0, 1, 0, 1, -1, 1][c.frame]))
g5("sabana_sola", { w: 40, h: 8, outline: "k", frames: 1 }, (c) => { c.poly([1, 7, 4, 3, 12, 4, 18, 1, 26, 3, 33, 2, 38, 7], TELA[0]); c.line(4, 3, 18, 1, TELA[2]); c.line(12, 4, 14, 6, TELA[1]); c.line(26, 3, 28, 6, TELA[1]); c.hline(1, 6, 37, TELA[1]) })
// lo que se lleva entre dos: la lona enrollada y la camilla con un enfermo. Los palos sobresalen: ahí van las manos
g5("carga_lona", { w: 66, h: 14, outline: "k", frames: 1 }, (c) => { c.hline(0, 9, 66, "#6b4f32"); c.hline(0, 10, 66, "#46331f"); c.ellipse(33, 6, 22, 5, "#c8c4b4"); c.hline(14, 3, 38, "#e6e2d2"); c.hline(14, 9, 38, "#8e8b80"); for (const x of [20, 33, 46]) { c.vline(x, 1, 10, "#8c5a30") } })
g5("carga_camilla", { w: 66, h: 16, outline: "k", frames: 6, fps: 3 }, (c) => { c.hline(0, 11, 66, "#6b4f32"); c.hline(0, 12, 66, "#46331f"); c.rect(7, 11, 52, 3, "#4e5c42"); c.hline(7, 11, 52, "#6c7c5a"); acostado(c, 9 - RESPIRA(c.frame), ...ENF[1]) })

// ---------------- el perro ----------------
// Como lo pidió Cris: color chocolate, grande, callejero y de pelo largo. 54x40, pisa en y = 36.
const DOG = { m: "#74462a", s: "#4c2c1a", l: "#98623c", n: "#53301d", N: "#6a3f27", f: "#b07a4c" } // chocolate: n y N son el lomo, las orejas y la cola, un tono más oscuros
// ps: cx, cy (el medio del lomo), alza (cuánto más alto el pecho que la cadera), cab [dx, dy] de la cabeza, nariz (ángulo del hocico), cola, pat: [adelante cerca, adelante lejos, atrás cerca, atrás lejos] como [ángulo, rodilla], boca, orejas, erizo
function perro(c, ps) {
  const cx = 24 + (ps.x || 0), cy = 19 + (ps.y || 0), al = ps.alza || 0, D = DOG, on = ps.onda || 0
  const ch = [cx + 8, cy - al], ca = [cx - 8, cy + al * 0.6]
  const pata = (o, [a, k], atras, lejos) => { const L = atras ? [7, 8] : [7.5, 7.5], m = P(o[0], o[1], a, L[0]), e = P(m[0], m[1], a + k, L[1]), M = lejos ? D.s : D.m
    c.line(R(o[0]), R(o[1]), R(m[0]), R(m[1]), lejos ? D.s : D.m, atras ? 5 : 4); c.line(R(m[0]), R(m[1]), R(e[0]), R(e[1]), M, 3)
    if (!lejos) { c.line(R(m[0]) + 1, R(m[1]), R(e[0]) + 1, R(e[1]), D.l, 1); c.px(R(m[0]) - 2, R(m[1]) + 1, D.s); c.px(R(m[0]) - 2, R(m[1]) + 3, D.m) } // los flecos de atrás de la pata
    c.rect(R(e[0]) - 1, R(e[1]) - 1, 4, 2, lejos ? D.s : D.f); c.px(R(e[0]) + 2, R(e[1]), D.s) }
  pata([ca[0] - 1, ca[1] + 3], ps.pat[3], true, true); pata([ch[0], ch[1] + 4], ps.pat[1], false, true)
  // la cola: un plumero largo y negro
  { let a = ps.cola ?? 0.4; let x = ca[0] - 5, y = ca[1] - 2; for (let i = 0; i < 13; i++) { const w = i < 2 ? 3 : i < 10 ? 5 : 3; c.rect(R(x) - (w >> 1), R(y) - 1, w, 3, i % 4 === 2 ? D.N : D.n); if (i > 1 && i < 12) c.vline(R(x), R(y) + 2, 2 + i % 3, i % 2 ? D.s : D.n); x -= Math.cos(a); y -= Math.sin(a); a += (ps.riza ?? 0.09) } }
  // el cuerpo: pecho hondo, panza recogida y el lomo negro
  c.ellipse(R(ca[0]), R(ca[1]) + 1, 6, 6, D.m); c.ellipse(R(ch[0]), R(ch[1]) + 2, 6, 7, D.m)
  c.poly([R(ca[0]), R(ca[1]) - 5, R(ch[0]), R(ch[1]) - 5, R(ch[0]), R(ch[1]) + 8, R(ca[0]), R(ca[1]) + 6], D.m)
  c.poly([R(ca[0]) - 5, R(ca[1]) - 2, R(ca[0]) - 1, R(ca[1]) - 6, R(ch[0]) + 1, R(ch[1]) - 6, R(ch[0]) + 5, R(ch[1]) - 2, R(ch[0]) - 2, R(ch[1]) + 1, R(ca[0]) + 2, R(ca[1])], D.n) // la montura
  for (let i = 0; i < 8; i++) { const t = i / 7, x = R(ca[0] - 3 + (ch[0] - ca[0] + 7) * t), y = R(ca[1] + (ch[1] - ca[1]) * t); c.line(x, y - 1, x - 2, y + 2 + (i % 2), i % 2 ? D.N : D.n); c.px(x + 1, y + 4, D.l); c.vline(x, y + 7 + (t > 0.55 ? 1 : 0), 3 + ((i + (Math.sin(on + i) > 0 ? 1 : 0)) % 3), i % 2 ? D.s : D.m) } // mechones: del lomo y de la panza
  if (ps.erizo) for (let i = 0; i < 9; i++) { const t = i / 8; c.vline(R(ca[0] - 2 + (ch[0] - ca[0] + 6) * t), R(ca[1] - 8 + (ch[1] - ca[1]) * t) - (i % 2), 3, D.n) }
  pata([ca[0], ca[1] + 3], ps.pat[2], true, false); pata([ch[0] + 1, ch[1] + 4], ps.pat[0], false, false)
  // cuello con melena, y la cabeza
  const [dx, dy] = ps.cab || [9, -7], h = [ch[0] + dx, ch[1] + dy], na = ps.nariz || 0, v = [Math.cos(na), Math.sin(na)], F = (a, b) => [R(h[0] + v[0] * a - v[1] * b), R(h[1] + v[1] * a + v[0] * b)]
  c.line(R(ch[0]) + 2, R(ch[1]) - 1, R(h[0]) - 1, R(h[1]) + 1, D.n, 8); c.line(R(ch[0]) + 5, R(ch[1]) + 3, R(h[0]), R(h[1]) + 4, D.m, 4)
  for (let i = 0; i < 4; i++) c.vline(R(ch[0]) + 3 + i, R(ch[1]) + 4 + i % 2, 7 - i - (i >> 1), i % 2 ? D.l : D.f) // la pechera de pelo más claro
  c.ellipse(R(h[0]), R(h[1]), 4, 4, D.m); { const a = F(-2, -3), b = F(3, -3); c.line(a[0], a[1], b[0], b[1], D.n, 2) }
  { const a = F(3, 1), b = F(8, 1); c.line(a[0], a[1], b[0], b[1], D.n, 3); const n = F(9, 0); c.rect(n[0], n[1] - 1, 1, 2, "#0a0808"); const q = F(5, -1); c.px(q[0], q[1], D.N)
    if (ps.boca) { const p = F(4, 3), r = F(7, 3 + ps.boca); c.line(p[0], p[1], r[0], r[1], D.s, 2); const t = F(5, 2.6), u = F(8, 2.4); c.px(t[0], t[1], "#e8e0cc"); c.px(u[0], u[1], "#e8e0cc"); if (ps.lengua) { const l = F(7, 4); c.rect(l[0], l[1], 2, 3, "#b85a5e") } }
    if (ps.dientes) { for (const i of [4, 6, 8]) { const p = F(i, 2.4); c.px(p[0], p[1], "#ece4d0") } } }
  { const e = F(2, -1); c.px(e[0], e[1], "#d89a3a"); c.px(e[0], e[1] - 1, D.f) } // el ojo y la mancha fuego de la ceja
  { const a = F(-1, -3), o = ps.orejas ?? 0, b = F(-2 - o * 5, 4 - o * 6), m = F(1, 0), q = F(0, 3); if (!o) { c.line(m[0], m[1], q[0], q[1], D.l, 1) } c.line(a[0], a[1], b[0], b[1], D.n, 3); c.line(a[0], a[1], b[0], b[1], D.N, 1) } // la oreja caída
}
const DV = { w: 54, h: 40, outline: "k" }
const QP = [[-0.06, 0], [0.3, -0.12], [-0.42, 0.62], [-0.02, 0.42]] // parado
const paso4 = (p, amp) => [0, Math.PI, Math.PI * 1.5, Math.PI / 2].map((d, i) => { const s = Math.sin(p + d), sube = Math.max(0, Math.cos(p + d)); return i < 2 ? [0.42 * amp * s + 0.35 * sube * amp, -1.0 * sube * amp] : [-0.32 + 0.42 * amp * s, 0.55 + 0.75 * sube * amp] })
g5("perro_quieto", { ...DV, frames: 8, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); perro(c, { pat: QP, cab: [8, -8 + (s > 0.4 ? 1 : 0)], cola: 0.35 + 0.35 * Math.sin(c.phase * Math.PI * 4), boca: 2, lengua: true, onda: c.phase * 6.28 }) })
g5("perro_camina", { ...DV, frames: 8, fps: 10 }, (c) => { const p = c.phase * Math.PI * 2; perro(c, { y: Math.abs(Math.sin(p)) > 0.7 ? 0 : 1, pat: paso4(p, 1), cab: [9, -6 + (Math.sin(p * 2) > 0 ? 1 : 0)], cola: 0.25 + 0.2 * Math.sin(p), onda: p }) })
g5("perro_corre", { ...DV, frames: 8, fps: 16 }, (c) => { const p = c.phase * Math.PI * 2, e = Math.sin(p), r = Math.cos(p) // galope: se estira y se junta
  perro(c, { y: R(-1 - 2 * Math.max(0, r)), alza: 1.6 * r, x: 0, pat: [[0.15 + 0.85 * e, -0.9 * Math.max(0, -r)], [0.35 + 0.85 * e, -1.1 * Math.max(0, -r)], [-0.25 - 0.85 * e, 0.5 + 0.5 * Math.max(0, r)], [-0.05 - 0.85 * e, 0.5 + 0.6 * Math.max(0, r)]], cab: [11, -4], nariz: 0.05, cola: 0.05 + 0.15 * e, riza: 0.02, boca: 2, lengua: true, orejas: 0.6 + 0.3 * e, onda: p * 2 }) })
const TENSO = [[0.12, -0.1], [0.3, -0.2], [-0.55, 0.85], [-0.35, 0.8]]
g5("perro_grune", { ...DV, frames: 4, fps: 12 }, (c) => { const j = c.frame % 2; perro(c, { y: 2, alza: -1, x: 1 + j * 0, pat: TENSO, cab: [11, 0 + j * 0.6], nariz: 0.06, cola: -0.1, riza: 0.02, dientes: true, orejas: 0.8, erizo: true, onda: c.frame }) })
g5("perro_ladra", { ...DV, frames: 6, fps: 12 }, (c) => { const f = c.frame, k = [0, 1, 1, 0.4, 0, 0][f]; perro(c, { y: 1 - R(k), x: R(k * 2), alza: 1 + k, pat: TENSO, cab: [9 + k, -5 - 2 * k], nariz: -0.12 - 0.3 * k, cola: 0.35, boca: k > 0 ? 3 : 0, dientes: k === 0, orejas: 0.6 + 0.3 * k, erizo: true, onda: f }) })
g5("perro_miedo", { ...DV, frames: 4, fps: 9 }, (c) => { const j = [0, 1, 0, 1][c.frame]; perro(c, { y: 6, x: -2, alza: -1.5, pat: [[0.9, -1.6], [1.0, -1.6], [0.3, -0.1], [0.4, -0.1]].map(([a, k], i) => i < 2 ? [0.5, -1.35] : [-0.95, 1.95]), cab: [8, 1 + j], nariz: 0.3, cola: -1.2, riza: -0.16, orejas: 0.9, onda: c.frame }) })
g5("perro_sentado", { ...DV, frames: 8, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); perro(c, { y: 1, alza: 5, pat: [[0.05, 0], [0.18, -0.08], [1.0, -2.3 + 3.6], [0.9, 1.3]].map((q, i) => i < 2 ? q : [0.95, -1.9]), cab: [6, -9 + (s > 0.4 ? 1 : 0)], cola: -0.25 + 0.3 * Math.sin(c.phase * Math.PI * 4), riza: 0.05, boca: 2, lengua: true, onda: 0 }) })
g5("perro_huele", { ...DV, frames: 6, fps: 8 }, (c) => { const j = c.frame % 2; perro(c, { y: 1, alza: -1.5, pat: QP, cab: [10, 5 + j], nariz: 0.75, cola: 0.2, onda: c.frame }) })
sheet("cap5", N5, { pad: 1 })
