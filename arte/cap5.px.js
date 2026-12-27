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
// Tomero durmiendo en el catre libre, con el sombrero en la cara
g5("tomero_duerme", { ...CT, frames: 6, fps: 2 }, (c) => { const y = 12 - RESPIRA(c.frame); catre(c); acostado(c, y, ["#6b6a5c", "#48473e", "#8a8976"], ["#d79a72", "#a86a4c", "#ecb890"], "#6a4a30")
  c.rect(47, y - 6, 6, 4, "#c9a25e"); c.hline(47, y - 6, 6, "#e6c887"); c.hline(47, y - 3, 6, "#8a2a24"); c.rect(44, y - 2, 12, 2, "#c9a25e"); c.hline(44, y - 1, 12, "#8f6c38") })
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

// ---------------- los que se sumaron: la enfermera, los militares, los vecinos y el de seguridad ----------------
const VERDE = ["#5c6642", "#3c452c", "#78825a"]
const casco = (c, hx, hy) => { c.rect(hx - 4, hy - 8, 9, 4, "#56603c"); c.hline(hx - 3, hy - 9, 7, "#6e784e"); c.hline(hx - 4, hy - 5, 10, "#363e26"); c.px(hx - 1, hy - 7, "#3e472c"); c.px(hx + 2, hy - 8, "#3e472c"); c.vline(hx, hy - 3, 5, "#2c3020") } // con el barbijo
const camuflado = (c, { hip, Q }) => { for (const [a, b, k] of [[2, 1, 1], [4, -1, 2], [6, 2, 1], [8, 0, 1], [9, -2, 2]]) { const q = Q(hip, a, b); c.rect(q[0], q[1], 2, 1, VERDE[k]) }
  const q = [[1, 3], [9, 3], [9, -3], [1, -3]].map(([a, b]) => Q(hip, a, b)); c.line(...q[0], ...q[3], "#2e3322", 2); c.line(...Q(hip, 10, 2), ...Q(hip, 2, -2), "#2e3322"); const b = Q(hip, 2, -2); c.rect(b[0] - 1, b[1] - 1, 3, 3, "#454c34") }
Object.assign(G5, {
  enfermera: { piel: ["#b87f5c", "#85563c", "#d49c78"], top: ["#dfe5e6", "#9aa8ae", "#f6f8f6"], bot: ["#c9d4d8", "#8a9aa2", "#e6ecec"], pie: ["#e8e8e2", "#a4a49e"], pelo: ["#1e1614", "#100a0a", "#3e302a"], wB: 3, wF: 3, legW: 3, armW: 3, mujer: true,
    encima: (c, { hip, Q }) => { const q = Q(hip, 8, -1); c.hline(q[0] - 1, q[1], 3, "#b8322e"); c.vline(q[0], q[1] - 1, 3, "#b8322e"); c.line(...Q(hip, 3, 2), ...Q(hip, 3, -3), "#8a9aa2") } },
  soldado: { piel: ["#b98660", "#875a40", "#d6a47e"], top: VERDE, bot: ["#525b3c", "#363e28", "#6a7350"], pie: ["#211e1c", "#121010"], pelo: ["#2a2320", "#181210", "#443a34"], wB: 4, wF: 3, legW: 4, armW: 3, encima: camuflado, cara: casco },
  cabo: { piel: ["#8f5f42", "#643f2a", "#ab7856"], top: VERDE, bot: ["#525b3c", "#363e28", "#6a7350"], pie: ["#211e1c", "#121010"], pelo: ["#1c1614", "#0e0a0a", "#382e2a"], wB: 4, wF: 4, legW: 4, armW: 4, barba: true, encima: camuflado, cara: casco },
  vecino: { piel: ["#c8906a", "#94644a", "#e0ac86"], top: ["#3e6a86", "#284a60", "#5a88a4"], bot: ["#5a5044", "#3c342c", "#76695a"], pie: ["#403026", "#281c16"], pelo: ["#5a5450", "#3c3836", "#827a74"], wB: 4, wF: 5, legW: 4, armW: 4, panza: true, entradas: true },
  vecina: { piel: ["#dcaa86", "#a87858", "#f0c6a4"], top: ["#a4823a", "#705824", "#c4a256"], bot: ["#38405a", "#242a3e", "#505a78"], pie: ["#7a3a34", "#4e2420"], pelo: ["#4a2c1c", "#2e1a10", "#6e4630"], wB: 3, wF: 3, legW: 3, armW: 3, largo: 11, mujer: true },
  guardia: { piel: ["#a8734e", "#764c32", "#c48e68"], top: ["#2c3240", "#1a1e2a", "#464e60"], bot: ["#24262e", "#15161c", "#3a3d48"], pie: ["#1c1a1a", "#0e0d0d"], pelo: ["#201a18", "#120e0c", "#3a302c"], wB: 4, wF: 4, legW: 4, armW: 4, encima: (c, { hip, Q }) => { const q = Q(hip, 8, -2); c.rect(q[0], q[1], 2, 2, "#d8b84a"); c.line(...Q(hip, 1, 3), ...Q(hip, 1, -4), "#0e0e12") }, cara: gorra(["#20242e", "#12141c", "#3a4150"]) },
})
G5.enfermera.cara = (c, hx, hy, ps) => { colita(G5.enfermera.pelo)(c, hx, hy, ps); if (!ps.baja) { c.rect(hx + 1, hy, 4, 3, "#9cc8cc"); c.px(hx, hy, "#9cc8cc") } } // con el barbijo puesto

for (const n of ["enfermera", "vecino", "vecina", "guardia"]) {
  const k = G5[n]
  g5(n + "_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6), k))
  g5(n + "_habla", { frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, parado(c.frame, 6, { arms: [[0.6 + 0.25 * s, 1.2 + 0.25 * s], [0.25 - 0.1 * s, 0.9]], boca: c.frame % 3 === 1 ? 1 : 0, baja: true }), k) })
  g5(n + "_corre", { frames: 16, fps: 20 }, (c) => persona(c, { ...corre(c.frame, k), boca: 1 }, k))
  g5(n + "_camina", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame), k))
}
// ---- con el fusil
// (x, y): dónde va la mano de atrás; a: hacia dónde apunta (0 derecho, + arriba); flash: el fogonazo
const fusil = (c, x, y, a, flash) => { const F = (u, v) => [R(x + Math.cos(a) * u + Math.sin(a) * v), R(y - Math.sin(a) * u + Math.cos(a) * v)], L = (u0, v0, u1, v1, k, w = 1) => c.line(...F(u0, v0), ...F(u1, v1), k, w)
  L(-9, 0, -3, -1, "#6b4426", 3); L(-9, 1, -8, 1, "#46301c", 1); L(-3, -1, 6, -1, "#262326", 3); L(-2, -2, 5, -2, "#4a4650"); L(3, 1, 3, 4, "#262326", 2); L(6, -1, 12, -1, "#6b4426", 2); L(12, -1, 19, -1, "#262326"); L(17, -2, 17, -2, "#262326")
  if (flash) { const q = F(21, -1); c.ellipse(q[0] + 1, q[1], 4, 2, "#ffcf6a"); c.ellipse(q[0], q[1], 2, 1, "#fff6d8"); const e = F(28, -1); c.line(q[0], q[1], e[0], e[1], "#ffe49a"); const u = F(24, -5), d = F(24, 3); c.px(u[0], u[1], "#ffb648"); c.px(d[0], d[1], "#ffb648") } }
const AN = { w: 92, h: 56 }, an = (p) => ({ ...p, ox: 24, oy: 6 }) // el cuadro ancho, con el cuerpo en el mismo lugar respecto del medio
const cruzado = (a, dx = 0) => (c, wf, wb) => { const x = R((wf[0] + wb[0]) / 2) + dx, y = R((wf[1] + wb[1]) / 2); fusil(c, x, y, a); c.rect(R(wf[0]) - 1, R(wf[1]) - 1, 3, 3, "#4a3a2c") }
const PORTA = [[0.42, 1.25], [0.2, 1.1]]
for (const n of ["soldado", "cabo"]) {
  const k = G5[n]
  g5(n + "_quieto", { ...AN, frames: 6, fps: 4 }, (c) => persona(c, an(parado(c.frame, 6, { arms: PORTA, mano: cruzado(-0.55) })), k))
  g5(n + "_habla", { ...AN, frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, an(parado(c.frame, 6, { arms: [[0.9 + 0.2 * s, 0.9], [0.2, 1.1]], boca: c.frame % 3 === 1 ? 1 : 0, mano: (c, a, b) => fusil(c, b[0], b[1], -0.9) })), k) })
  g5(n + "_camina", { ...AN, frames: 12, fps: 12 }, (c) => persona(c, an(camina(c.frame, { arms: PORTA, mano: cruzado(-0.45 + 0.05 * Math.sin(c.phase * 12.56)) })), k))
  g5(n + "_corre", { ...AN, frames: 16, fps: 20 }, (c) => persona(c, an({ ...corre(c.frame, k), arms: [[0.75, 1.0], [0.35, 1.3]], mano: cruzado(0.35 + 0.08 * Math.sin(c.phase * 12.56)) }), k))
  const tira = (o = {}) => an({ lean: 0.12, hy: 2, legs: [[0.42, 0.3], [-0.42, 0.18]], arms: [[1.42, 0.2], [0.95, 1.05]], head: 1, mano: (c, a, b) => fusil(c, b[0] + 2, b[1] - 3, o.a ?? 0, o.flash), ...o })
  g5(n + "_apunta", { ...AN, frames: 4, fps: 4 }, (c) => persona(c, tira({ hy: 2 + (c.frame > 2 ? 1 : 0) }), k))
  g5(n + "_dispara", { ...AN, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame; persona(c, tira({ flash: f === 0, hx: [-1, -2, -1, 0, 0][f], a: [0, 0.1, 0.06, 0.02, 0][f], lean: [0.1, 0.02, 0.06, 0.1, 0.12][f] }), k) })
}
g5("soldado_da", { ...AN, frames: 6, fps: 5 }, (c) => persona(c, an(parado(c.frame, 6, { arms: [[1.05, 0.5], [0.8, 0.6]], mano: (c, a, b) => fusil(c, b[0] + 1, b[1] - 1, 0.08) })), G5.soldado))
g5("cabo_radio", { ...AN, frames: 6, fps: 5 }, (c) => persona(c, an(parado(c.frame, 6, { arms: [[1.7, 1.55], [0.1, 0.9]], boca: c.frame % 3 === 1 ? 1 : 0, mano: (c, a, b) => { c.rect(R(a[0]) - 1, R(a[1]) - 4, 3, 6, "#1c1e1a"); c.vline(R(a[0]), R(a[1]) - 10, 6, "#1c1e1a"); fusil(c, b[0], b[1], -1.25) } })), G5.cabo))

// ---- los que pelean con lo que encontraron: el arma sigue la línea del brazo
const ARMAS = {
  pibe: (c, L) => { L(-2, 17, "#8a8e94", 2); L(1, 15, "#b8bcc2", 1) }, // un caño
  chofer: (c, L) => { L(-5, 16, "#7a5632", 2); L(15, 22, "#6c7278", 5); L(16, 21, "#969ca2", 2) }, // la pala
  vecino: (c, L) => { L(-2, 9, "#7a5632", 2); L(9, 18, "#8c6438", 3) }, // un palo
  voluntaria: (c, L) => { L(-3, 15, "#8a6a40", 2); L(14, 16, "#5a5e64", 5) }, // la maza de las estacas
  guardia: (c, L) => { L(-3, 14, "#17171c", 2); L(0, 12, "#3a3c46", 1) }, // la tonfa
}
const arma = (n, ang) => (c, a) => { const L = (d0, d1, k, w) => { const p = P(a[0], a[1], ang, d0), q = P(a[0], a[1], ang, d1); c.line(R(p[0]), R(p[1]), R(q[0]), R(q[1]), k, w) }; ARMAS[n](c, L); c.rect(R(a[0]) - 1, R(a[1]) - 1, 3, 3, G5[n].piel[0]) }
const GOLPE = [[1.5, 1.1, 2.6, -0.05], [2.2, 1.0, 3.3, -0.12], [2.7, 0.9, 3.9, -0.2], [2.75, 0.9, 4.1, -0.22], [1.75, 0.3, 1.8, 0.3], [1.1, 0.15, 1.0, 0.42], [0.95, 0.2, 0.8, 0.4], [1.15, 0.8, 1.9, 0.15]] // hombro, codo, hacia dónde va el arma, cuerpo. Pega en el 4
for (const n of Object.keys(ARMAS)) {
  const k = G5[n]
  g5(n + "_pega", { ...AN, h: 66, frames: 8, fps: 15, loop: false }, (c) => { const [s, e, w, l] = GOLPE[c.frame], q = c.frame > 3 && c.frame < 7; persona(c, { ...an({ lean: l, hx: q ? 3 : -1, hy: 2, legs: q ? [[0.75, 0.5], [-0.6, 0.2]] : [[0.35, 0.3], [-0.45, 0.35]], arms: [[s, e], [s - 0.2, e + 0.1]], boca: q ? 2 : 1, pelo: q ? 0.9 : -0.2, mano: arma(n, w) }), oy: 16 }, k) })
  g5(n + "_alerta", { ...AN, h: 66, frames: 6, fps: 7 }, (c) => { const s = Math.sin(c.phase * 6.283); persona(c, { ...an({ lean: 0.16, hy: 2, legs: [[0.45, 0.45], [-0.4, 0.3]], arms: [[1.25 + 0.06 * s, 1.15], [0.95, 1.3]], head: s > 0 ? 1 : 0, pelo: 0.15, mano: arma(n, 2.75 + 0.08 * s) }), oy: 16 }, k) })
  g5(n + "_avanza", { ...AN, h: 66, frames: 12, fps: 13 }, (c) => persona(c, { ...an(camina(c.frame, { lean: 0.18, arms: [[1.15, 1.2], [0.85, 1.35]], mano: arma(n, 2.7 + 0.08 * Math.sin(c.phase * 12.56)) })), oy: 16 }, k))
}
for (const n of ["pibe", "chofer", "vecino", "voluntaria", "guardia", "soldado", "cabo"]) g5(n + "_forcejea", { frames: 8, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, j = Math.sin(p), q = Math.sin(p * 2)
  persona(c, { lean: -0.1 + 0.16 * j, hx: R(-1 + j), hy: 2, legs: [[0.5 + 0.12 * q, 0.4], [-0.55, 0.3 + 0.15 * j]], arms: [[1.5 + 0.16 * j, 0.35], [1.35 - 0.2 * q, 0.5]], boca: c.frame % 4 < 3 ? 2 : 1, ojos: c.frame % 4 === 3 ? 0 : 1, pelo: -0.2 + 0.3 * j, onda: p * 2 }, G5[n]) })

// ---- lo que hacen en el campamento
const caja5 = (k, cruz) => (c, a, b) => { const x = R(Math.max(a[0], b[0])) - 3, y = R(a[1]) - 8; c.rect(x, y, 13, 10, k[0]); c.hline(x, y, 13, k[2]); c.hline(x, y + 9, 13, k[1]); c.vline(x + 12, y, 10, k[1]); if (cruz) { c.hline(x + 4, y + 4, 5, "#b8322e"); c.vline(x + 6, y + 2, 5, "#b8322e") } else c.hline(x + 1, y + 4, 11, k[1]) }
g5("pibe_caja", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { lean: -0.05, arms: [[0.95, 0.75], [0.85, 0.8]], mano: caja5(["#a87c4c", "#74522e", "#c69a66"]) }), G5.pibe))
g5("enfermera_caja", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { lean: -0.05, arms: [[0.95, 0.75], [0.85, 0.8]], mano: caja5(["#d8dad4", "#9a9e9a", "#f2f2ec"], true) }), G5.enfermera))
g5("enfermera_atiende", { frames: 6, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, { lean: 0.55, hy: 2, legs: [[0.35, 0.5], [-0.25, 0.3]], arms: [[1.0 + 0.14 * s, 0.4], [0.8 - 0.16 * s, 0.6]], head: 1 }, G5.enfermera) })
g5("enfermera_anota", { frames: 6, fps: 5 }, (c) => { const s = c.frame % 2; persona(c, parado(c.frame, 6, { arms: [[0.55 + 0.05 * s, 1.5], [0.6, 1.2]], head: 1, mano: (c, a, b) => { c.rect(R(b[0]) - 1, R(b[1]) - 4, 6, 7, "#8c6438"); c.rect(R(b[0]), R(b[1]) - 3, 5, 5, "#ece8da"); c.px(R(a[0]), R(a[1]) - 2, "#2a3a6a") } }), G5.enfermera) })
g5("pibe_llevaat", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { arms: [[0.72, 0.1], [0.6, 0.12]] }), G5.pibe)) // la otra punta de la camilla
g5("vecino_lleva", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { lean: 0.16, arms: [[-0.62, 0.12], [-0.5, 0.12]] }), G5.vecino))
g5("chofer_caja", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame, { lean: -0.05, arms: [[0.95, 0.75], [0.85, 0.8]], mano: caja5(["#7c8a94", "#56626c", "#a0aeb8"]) }), G5.chofer))
g5("vecino_mazo", { ...AN, h: 66, frames: 12, fps: 9 }, (c) => { const i = [0, 0, 1, 2, 3, 3, 4, 5, 6, 6, 7, 7][c.frame], [s, e, w, l] = GOLPE[i]; persona(c, { ...an({ lean: l + 0.12, hy: 2, legs: [[0.5, 0.45], [-0.5, 0.35]], arms: [[s, e], [s - 0.2, e + 0.1]], head: 1, mano: (c, a) => { const L = (d0, d1, k, wi) => { const p = P(a[0], a[1], w, d0), q = P(a[0], a[1], w, d1); c.line(R(p[0]), R(p[1]), R(q[0]), R(q[1]), k, wi) }; ARMAS.voluntaria(c, L) } }), oy: 16 }, G5.vecino) }) // clava estacas
const cajon = (c) => { c.rect(10, 36, 15, 11, "#7a5a38"); c.hline(10, 36, 15, "#9a7850"); c.hline(10, 41, 15, "#573e24"); c.vline(14, 36, 11, "#573e24"); c.vline(21, 36, 11, "#573e24") }
g5("vecina_sentada", { frames: 8, fps: 4 }, (c) => { const s = Math.sin(c.phase * 6.283); cajon(c); persona(c, { lean: 0.28 + 0.05 * s, hy: 5, legs: [[1.35, 1.35], [1.2, 1.3]], arms: [[0.75, 1.5 + 0.1 * s], [0.6, 1.6]], ojos: c.frame === 5 ? 0 : 1, head: s > 0 ? 1 : 0, pelo: 0.1 }, { ...G5.vecina, top: ["#7a4038", "#542a26", "#98584c"], wB: 5, wF: 4 }) }) // con una frazada en los hombros
g5("vecino_sentado", { frames: 8, fps: 4 }, (c) => { const s = Math.sin(c.phase * 6.283); cajon(c); persona(c, { lean: 0.5, hy: 5, legs: [[1.35, 1.35], [1.2, 1.3]], arms: [[0.9, 1.75 + 0.05 * s], [0.8, 1.8]], ojos: s > 0.6 ? 0 : 1, head: 2 }, G5.vecino) })

// ---------------- el perro ----------------
// Como lo pidió Cris: color chocolate, callejero y de pelo largo; del tamaño de un perro grande al lado de una persona:
// el lomo le llega al muslo y la cabeza a la cadera.
// 50x34, pisa en y = 29. Las patas se resuelven desde dónde apoya cada una: la que está en el piso retrocede pareja y la otra vuelve por el aire,
// así no patina. El juego elige el cuadro por lo que avanzó (perro.gd, ZANCADA), no por el tiempo.
const DOG = { m: "#74462a", s: "#4a2b1a", l: "#98623c", n: "#573420", N: "#6a3f27", f: "#a8714a" } // n y N: el lomo, las orejas y la cola, más oscuros
// dos huesos de a a b; lado: para dónde se dobla (1 adelante, -1 atrás)
const dobla = (a, b, l1, l2, lado) => { const dx = b[0] - a[0], dy = b[1] - a[1], d = Math.max(0.5, Math.min(l1 + l2 - 0.05, Math.hypot(dx, dy))), u = Math.atan2(dy, dx), q = Math.acos(Math.max(-1, Math.min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)))); return [a[0] + Math.cos(u - lado * q) * l1, a[1] + Math.sin(u - lado * q) * l1] }
const CHICO = 0.84 // las poses se pensaron para uno más grande: así quedan del tamaño que va
// ps: ca y ch [dx, dy] corren la cadera y el pecho; pies: [adelante cerca, adelante lejos, atrás cerca, atrás lejos], cada uno [dx desde su lugar, cuánto lo levanta, cuánto dobla el garrón];
// cab, nariz, cola, riza, boca, lengua, dientes, orejas, erizo; sentado; largo: menos de 1 es visto medio de frente, cuando dobla
function perro(c, ps) {
  const D = DOG, K = CHICO, L = ps.largo ?? 1, aL = (x) => 23 + (x - 23) * L, [cx, cy] = [aL(17.5 + (ps.ca?.[0] || 0) * K), 18.2 + (ps.ca?.[1] || 0) * K], [px, py] = [aL(28.5 + (ps.ch?.[0] || 0) * K), 17.4 + (ps.ch?.[1] || 0) * K], on = ps.onda || 0, X = ps.x || 0
  const seg = (a, b, k, w) => c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), k, w)
  const delante = ([dx, up, q = 0], lejos) => { const a = [px - 0.5 + (lejos ? 1 : 0), py + 2.5], e = [aL(28.5 + X + dx * K) + (lejos ? 1.5 : 0), 28 - up * K], mu = [e[0] - 0.5 - q * 1.7, e[1] - 2 + q * 0.7], co = dobla(a, mu, 3.4, 3.8, -1), M = lejos ? D.s : D.m
    seg(a, co, M, 3); seg(co, mu, M, 2); seg(mu, e, M, 2); if (!lejos) { seg([co[0] + 1, co[1]], [mu[0] + 1, mu[1]], D.l, 1); c.px(R(co[0]) - 2, R(co[1]) + 1, D.s); c.px(R(co[0]) - 1, R(co[1]) + 2, D.s) } // el fleco del codo
    c.rect(R(e[0]) - 1, R(e[1]), 3, 2, lejos ? D.s : D.f); c.px(R(e[0]) + 2, R(e[1]) + 1, lejos ? D.s : D.N) }
  const detras = ([dx, up, q = 0], lejos) => { const a = [cx + (lejos ? 1 : 0), cy + 1], e = [aL(16.2 + X + dx * K) + (lejos ? 1.5 : 0), 28 - up * K], g = [e[0] - 1.4 - q * 1.9, e[1] - 3.7 + q * 1.5], ro = dobla(a, g, 4, 3.7, 1), M = lejos ? D.s : D.m
    seg(a, ro, M, 4); seg(ro, g, M, 2); seg(g, e, M, 2); if (!lejos) { seg([ro[0] + 1, ro[1] - 2], [ro[0] + 1, ro[1]], D.l, 1); c.px(R(g[0]) - 1, R(g[1]) - 1, D.s); c.px(R(ro[0]) - 3, R(ro[1]) + 1, D.s); c.px(R(ro[0]) - 4, R(ro[1]), D.n) }
    c.rect(R(e[0]) - 1, R(e[1]), 3, 2, lejos ? D.s : D.f); c.px(R(e[0]) + 2, R(e[1]) + 1, lejos ? D.s : D.N) }
  const pi = ps.pies || [[-0.5, 0], [1.5, 0], [-1.5, 0], [1, 0]]
  if (!ps.sentado) detras(pi[3], true); delante(pi[1], true)
  // la cola: un plumero largo
  { let a = ps.cola ?? 0.4, x = cx - 3, y = cy - 2; for (let i = 0; i < 9; i++) { const w = i < 2 ? 2 : i < 7 ? 3 : 2; c.rect(R(x) - (w >> 1), R(y), w, 2, i % 4 === 2 ? D.N : D.n); y = Math.min(y, 27); if (i > 1 && i < 8 && y < 25) c.vline(R(x), R(y) + 2, 1 + (i + (Math.sin(on + i) > 0.3 ? 1 : 0)) % 3, i % 2 ? D.s : D.n); x -= Math.cos(a) * L; y -= Math.sin(a); a += (ps.riza ?? 0.08) } }
  if (ps.sentado) { c.ellipse(R(cx), R(cy) + 1, 4, 4, D.m); c.ellipse(R(cx) + 2, R(cy) + 2, 3, 3, D.m); c.hline(R(cx) + 1, 27, 6, D.s); c.rect(R(cx) + 2, 28, 7, 2, D.f); c.px(R(cx) + 5, R(cy), D.l); c.px(R(cx) + 6, R(cy) + 1, D.l) }
  // el cuerpo: pecho hondo, panza recogida, el lomo más oscuro
  c.ellipse(R(cx), R(cy), 3, 3, D.m); c.ellipse(R(px), R(py) + 1, 3, 3, D.m)
  c.poly([R(cx), R(cy) - 3, R(px), R(py) - 3, R(px) + 1, R(py) + 4, R((cx + px) / 2) - 1, R((cy + py) / 2) + 2, R(cx), R(cy) + 2], D.m)
  c.poly([R(cx) - 3, R(cy) - 1, R(cx) - 1, R(cy) - 3, R(px) + 1, R(py) - 3, R(px) + 3, R(py) - 1, R(px) - 2, R(py) - 1, R(cx) + 1, R(cy) - 1], D.n)
  for (let i = 0; i < 6; i++) { const t = i / 5, x = R(cx - 1 + (px - cx + 3) * t), y = cy + (py - cy) * t, m = Math.sin(on + i * 1.3) > 0 ? 1 : 0; c.line(x, R(y) - 1, x - 1, R(y) + 1 + i % 2, i % 2 ? D.N : D.n); c.px(x + 1, R(y) + 2, D.l); c.vline(x, R(y + 2 + t * 2), 2 + (i + m) % 2, i % 2 ? D.s : D.m) } // mechones del lomo y la panza
  if (ps.erizo) for (let i = 0; i < 9; i++) c.vline(R(cx + 2 + (px - cx) * i / 8), R(cy - 4 + (py - cy) * i / 8) - (i % 3 ? 0 : 1), 2, D.n) // el pelo del lomo, parado
  if (!ps.sentado) detras(pi[2], false); else c.line(R(px) - 2, R(py) + 4, R(px) - 3, 27, D.s); delante(pi[0], false)
  // cuello con melena y cabeza
  const [dx, dy] = ps.cab || [8, -7], h = [px + dx * K * (0.35 + 0.65 * L), py + dy * K], na = ps.nariz || 0, v = [Math.cos(na), Math.sin(na)], F = (a, b) => [R(h[0] + (v[0] * a - v[1] * b) * (0.3 + 0.7 * L)), R(h[1] + v[1] * a + v[0] * b)]
  seg([px + 1, py - 1], [h[0] - 1, h[1] + 1], D.n, 5); seg([px + 2, py + 2], [h[0], h[1] + 2], D.m, 3); for (let i = 0; i < 3; i++) c.vline(R(px) + 2 + i, R(py) + 3 + i % 2, 3 - (i >> 1), i % 2 ? D.l : D.f)
  c.ellipse(R(h[0]), R(h[1]), 2, 2, D.m); c.px(R(h[0]) - 2, R(h[1]) + 2, D.m); { const a = F(-2, -2), b = F(2, -2); seg(a, b, D.n, 2) }
  { seg(F(2, 1), F(5, 1), D.n, 2); const n = F(6, 0); c.rect(n[0], n[1], 1, 2, "#0a0808"); const q = F(4, 0); c.px(q[0], q[1], D.N)
    if (ps.boca) { seg(F(3, 2), F(5, 2 + ps.boca), D.s, 1); const l = F(5, 3); if (ps.lengua) c.rect(l[0], l[1], 1, 2, "#b85a5e"); else { const u = F(5, 2); c.px(u[0], u[1], "#e8e0cc") } }
    if (ps.dientes) for (const i of [3, 5]) { const p = F(i, 2); c.px(p[0], p[1], "#ece4d0") } }
  { const e = F(1, -1); c.px(e[0], e[1], "#d89a3a") } // el ojo
  { const o = ps.orejas ?? 0, a = F(-1, -2), b = F(-1 - o * 4, 3 - o * 4); seg(a, b, D.n, 2); const q = F(-1 - o * 2, 1 - o * 2); c.px(q[0], q[1], D.N) }
}
const DV = { w: 50, h: 34, outline: "k" }
// dónde está una pata: u, por dónde va su vuelta; d, qué parte pasa en el piso; A, cuánto recorre para cada lado; sube, cuánto la levanta
const pata = (u, d, A, sube) => { u = ((u % 1) + 1) % 1; if (u < d) return [A - 2 * A * u / d, 0, 0]; const v = (u - d) / (1 - d), e = v * v * (3 - 2 * v); return [-A + 2 * A * e, sube * Math.sin(Math.PI * Math.min(1, v * 1.15)), Math.max(0, Math.sin(Math.PI * v)) * (1 - v * 0.6)] }
const mezcla = (f, n, fases, d, A, sube) => fases.map((q, i) => pata(f / n + q, d, A, i < 2 ? sube : sube * 0.85))
g5("perro_quieto", { ...DV, frames: 8, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); perro(c, { cab: [7, -7 + (s > 0.4 ? 1 : 0)], cola: 0.35 + 0.35 * Math.sin(c.phase * Math.PI * 4), boca: 1, lengua: true, onda: c.phase * 6.28 }) })
// al paso, los cuatro tiempos: atrás, adelante del mismo lado, y después los otros dos. 12 píxeles por vuelta
g5("perro_camina", { ...DV, frames: 12, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2; perro(c, { pies: mezcla(c.frame, 12, [0.75, 0.25, 0, 0.5], 0.62, 4.4, 2.2), ch: [0, 0.4 * Math.sin(p * 2)], ca: [0, -0.4 * Math.sin(p * 2)], cab: [8, -5 + (Math.sin(p * 2 + 0.8) > 0.2 ? 1 : 0)], cola: 0.1 + 0.12 * Math.sin(p), riza: 0.05, onda: p }) })
// al trote, las patas en diagonal de a dos y el cuerpo que rebota. 18 píxeles por vuelta
g5("perro_trota", { ...DV, frames: 12, fps: 24 }, (c) => { const p = c.phase * Math.PI * 2, y = -0.9 * Math.abs(Math.sin(p)); perro(c, { pies: mezcla(c.frame, 12, [0, 0.5, 0.5, 0], 0.5, 5.4, 3), ch: [0, y], ca: [0, y], cab: [8, -6 + (Math.abs(Math.sin(p)) > 0.6 ? 0 : 1)], cola: 0.2 + 0.1 * Math.sin(p * 2), riza: 0.05, boca: 1, lengua: true, onda: p * 2 }) })
// al galope: empujan las de atrás, se estira en el aire, caen las de adelante y se junta. 46 píxeles por vuelta
g5("perro_corre", { ...DV, frames: 12, fps: 32 }, (c) => { const u = c.phase, p = u * Math.PI * 2, e = Math.cos(p - 0.25 * 6.283), vuela = Math.max(0, Math.cos(p - 0.36 * 6.283)) + 0.7 * Math.max(0, Math.cos(p - 0.9 * 6.283)) ** 2
  perro(c, { x: 0, pies: [pata(u - 0.48, 0.27, 7.4, 4), pata(u - 0.58, 0.27, 7.4, 4), pata(u, 0.27, 7.4, 3.6), pata(u - 0.1, 0.27, 7.4, 3.6)], ca: [-0.8 * e, -1.3 * vuela + 0.9 * Math.sin(p)], ch: [1 * e, -1.3 * vuela - 1.1 * Math.sin(p)], cab: [8.5 + 0.5 * e, -4 + 0.7 * Math.sin(p)], nariz: 0.05, cola: 0.02 + 0.16 * Math.sin(p), riza: 0.015, boca: 1, lengua: true, orejas: 0.55 + 0.3 * e, onda: p * 2 }) })
const TENSO = [[2, 0], [3.5, 0], [-2.5, 0], [0, 0]]
g5("perro_grune", { ...DV, frames: 4, fps: 12 }, (c) => { const j = c.frame % 2; perro(c, { ch: [0.5, 2], ca: [-0.5, 0.5], pies: TENSO, cab: [9, -2 + j * 0.6], nariz: 0.06, cola: 0, riza: 0.02, dientes: true, orejas: 0.8, erizo: true, onda: c.frame }) })
g5("perro_ladra", { ...DV, frames: 6, fps: 12 }, (c) => { const k = [0, 1, 1, 0.4, 0, 0][c.frame]; perro(c, { ch: [k, 1 - 1.6 * k], ca: [-0.5, 0.5], pies: [[2, k > 0.9 ? 1 : 0], [3.5, k > 0.9 ? 1 : 0], [-2.5, 0], [0, 0]], cab: [8 + k * 0.6, -5 - 1.6 * k], nariz: -0.1 - 0.28 * k, cola: 0.4, boca: k > 0 ? 2 : 0, dientes: k === 0, orejas: 0.5 + 0.3 * k, erizo: true, onda: c.frame }) })
g5("perro_miedo", { ...DV, frames: 4, fps: 9 }, (c) => { const j = c.frame % 2; perro(c, { ch: [0, 4], ca: [0, 3.5], pies: [[2, 0], [3.5, 0], [0, 0], [2, 0]], cab: [8.5, 0 + j], nariz: 0.3, cola: -1.2, riza: -0.2, orejas: 0.9, onda: c.frame }) })
g5("perro_sentado", { ...DV, frames: 8, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); perro(c, { sentado: true, ca: [3, 6], ch: [-2.5, -0.5], pies: [[-2, 0], [-0.5, 0]], cab: [6, -7 + (s > 0.4 ? 1 : 0)], cola: -0.75 + 0.16 * Math.sin(c.phase * Math.PI * 4), riza: 0.11, boca: 1, lengua: true }) })
g5("perro_huele", { ...DV, frames: 6, fps: 8 }, (c) => { const j = c.frame % 2; perro(c, { ch: [0, 1.5], cab: [8, 4 + j], nariz: 0.8, cola: 0.25, onda: c.frame }) })
// ---- el perro pelea (pedido de Cris): agarra de la pierna o del brazo, tironea y gruñe. Lo que le pasa al otro está en fal.px.js (*_perropierna y *_perrobrazo)
// corre al galope y se tira: junta las patas, sale estirado y llega con la boca abierta
const SALTA = [
  { ca: [-1, 3], ch: [-2, 3], cab: [8, -3], pies: [[0, 0], [1.5, 0], [2.5, 0], [4, 0]], nariz: 0, cola: -0.1 },
  { ca: [-1.5, 1.5], ch: [1, -3], cab: [8.5, -5], pies: [[5, 6, 1], [6, 7, 1], [-3, 0], [-1, 0]], nariz: -0.2, cola: 0.1 },
  { ca: [-1, -3], ch: [2, -5], cab: [9.5, -4], pies: [[8, 8], [9, 9], [-7, 3], [-5, 4]], nariz: -0.1, cola: 0.2 }]
g5("perro_salta", { ...DV, frames: 3, fps: 14 }, (c) => perro(c, { ...SALTA[c.frame], boca: 2, dientes: true, orejas: 0.9, erizo: true, riza: 0.03, onda: c.frame }))
// de la pierna: las cuatro patas clavadas, la cola del cuerpo para atrás y abajo, y sacude la cabeza sin abrir la boca
g5("perro_muerde", { ...DV, frames: 8, fps: 13 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p * 2), k = Math.max(0, Math.sin(p)) // k: el tirón
  perro(c, { ca: [-3 - 1.6 * k, 2.6 + 1.2 * k], ch: [-2.4 - 1.6 * k, 1.2 + 0.8 * k], pies: [[4.6, 0], [7, 0], [1.5, 0], [-2.5, 0]], cab: [9.5 + 0.6 * k, 0.4 + 1.3 * s], nariz: 0.02 + 0.2 * s, cola: 0.05 + 0.1 * s, riza: 0.03, dientes: true, orejas: 0.75 + 0.35 * s, erizo: true, onda: p * 2 }) })
// del brazo: parado en las patas de atrás, colgado con todo el peso
const MASALTO = 16, corrido = (c, d) => ({ frame: c.frame, phase: c.phase, line: (a, b, e, f, ...r) => c.line(a, b + d, e, f + d, ...r), px: (x, y, k) => c.px(x, y + d, k), rect: (x, y, ...r) => c.rect(x, y + d, ...r), hline: (x, y, ...r) => c.hline(x, y + d, ...r),
  vline: (x, y, ...r) => c.vline(x, y + d, ...r), ellipse: (x, y, ...r) => c.ellipse(x, y + d, ...r), poly: (q, k) => c.poly(q.map((v, i) => i % 2 ? v + d : v), k) })
g5("perro_cuelga", { ...DV, h: 34 + MASALTO, frames: 8, fps: 13 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p * 2), k = Math.max(0, Math.sin(p))
  perro(corrido(c, MASALTO), { ca: [2.5 - k, 0.5 + 1.4 * k], ch: [-3.5 - 0.6 * k, -10 + 1.6 * k], pies: [[2.5 + s, 17 + 1.5 * s], [5 - s, 15 - 1.5 * s], [2.5, 0], [6, 0]], cab: [8.2, -5 + 0.9 * s], nariz: -0.2 + 0.18 * s, cola: -0.9 + 0.2 * s, riza: 0.12, dientes: true, orejas: 0.5 - 0.3 * s, erizo: true, onda: p * 2 }) })
// ---- cosas de perro (pedido de Cris): da vueltas alrededor de Tomero, frena, dobla, se sacude, invita a jugar, rastrea y se echa
// medio de costado, doblando: "tf" viene hacia la cámara, "tb" se va para el fondo. Van al trote, con el cuadro según lo que caminó
const DOBLA = (p, y, f) => ({ largo: 0.62, pies: mezcla(f, 8, [0, 0.5, 0.5, 0], 0.5, 5, 3), ch: [0, y], ca: [0, y], onda: p * 2 })
g5("perro_tf", { ...DV, frames: 8, fps: 16 }, (c) => { const p = c.phase * Math.PI * 2, y = -0.9 * Math.abs(Math.sin(p)); perro(c, { ...DOBLA(p, y + 0.4, c.frame), cab: [7.5, -4.6], cola: 0.75 + 0.3 * Math.sin(p * 2), boca: 1, lengua: true, orejas: 0.2 }) })
g5("perro_tb", { ...DV, frames: 8, fps: 16 }, (c) => { const p = c.phase * Math.PI * 2, y = -0.9 * Math.abs(Math.sin(p)); perro(c, { ...DOBLA(p, y, c.frame), cab: [6.5, -7], cola: 0.3 + 0.3 * Math.sin(p * 2), riza: 0.13, orejas: 0.1 }) })
// de frente y de atrás: el cuerpo tapa lo que tiene detrás; las patas van en diagonal
function defrente(c, atras) {
  const D = DOG, p = c.phase * Math.PI * 2, s = Math.sin(p), y = R(-0.9 * Math.abs(s)), w = Math.sin(p * 2), X = 25
  const pat = (x, sube, lejos) => { const u = R(Math.max(0, sube) * 3); c.vline(x, 21 + y, 7 - u - y, lejos ? D.s : D.m); c.vline(x + 1, 21 + y, 7 - u - y, lejos ? D.s : D.l); c.rect(x, 28 - u, 2, 2, lejos ? D.s : D.f) }
  const plumero = (y0, alto, k) => { for (let i = 0; i < alto; i++) { const g = i < 2 || i > alto - 3 ? 2 : 3; c.rect(R(X + w * i * 0.6) - 1, y0 - i, g, 1, i % 3 === 1 ? D.N : k) } }
  if (!atras) plumero(14 + y, 9, D.n)
  pat(X - 4, -s, true); pat(X + 3, s, true)
  if (atras) { // la cabeza, del otro lado del lomo
    c.rect(X - 2, 9 + y, 5, 5, D.n); c.vline(X - 3, 10 + y, 4, D.s); c.vline(X + 3, 10 + y, 4, D.s) }
  c.ellipse(X, 18 + y, 3, 4, D.m); c.rect(X - 4, 17 + y, 9, 4, D.m); c.hline(X - 2, 14 + y, 5, D.n); c.hline(X - 3, 15 + y, 7, D.n); c.vline(X - 4, 18 + y, 4, D.s); c.vline(X + 4, 18 + y, 4, D.s)
  pat(X - 3, s, false); pat(X + 2, -s, false)
  if (atras) { c.hline(X - 2, 16 + y, 5, D.N); c.vline(X, 20 + y, 4, D.s); c.vline(X - 2, 19 + y, 3, D.l); c.vline(X + 2, 19 + y, 3, D.l)
    for (let i = 0; i < 10; i++) c.rect(R(X + w * i * 0.5) - 2, 18 + y - i, 5, 1, D.s) // la sombra del plumero, así se despega del lomo
    plumero(18 + y, 11, D.l); return }
  for (let i = 0; i < 3; i++) c.vline(X - 2 + i * 2, 18 + y, 3 + i % 2, i % 2 ? D.f : D.l) // la pechera
  const h = 11 + y + (s > 0.3 ? 1 : 0); c.hline(X - 3, h + 4, 7, D.s); c.hline(X - 2, h + 5, 5, D.s) // la sombra de la cabeza en el cuello
  c.rect(X - 2, h - 3, 5, 6, D.m); c.hline(X - 2, h - 3, 5, D.n); c.vline(X, h - 2, 2, D.l); c.rect(X - 1, h, 3, 4, D.f)
  c.rect(X - 4, h - 2, 2, 5, D.n); c.rect(X + 3, h - 2, 2, 5, D.n); c.px(X - 4, h + 2, D.s); c.px(X + 4, h + 2, D.s)
  c.px(X - 2, h - 1, "#e8a83e"); c.px(X + 2, h - 1, "#e8a83e"); c.hline(X - 1, h + 1, 3, "#0a0808"); c.px(X, h + 2, "#0a0808"); c.rect(X, h + 3, 1, 3, "#b85a5e") }
g5("perro_f", { ...DV, frames: 8, fps: 16 }, (c) => defrente(c, false))
g5("perro_b", { ...DV, frames: 8, fps: 16 }, (c) => defrente(c, true))
// frena de golpe: clava las de adelante, la cola del cuerpo baja y las orejas se le van para adelante
g5("perro_frena", { ...DV, frames: 3, fps: 16 }, (c) => { const k = [0.6, 1, 0.8][c.frame]; perro(c, { ca: [-0.5 - k, 4 * k], ch: [-1.5 * k, 1.2 * k], pies: [[4.6 * k, 0], [6.4 * k, 0], [3.4 * k, 0], [5.4 * k, 0]], cab: [7, -7.2], nariz: -0.12, cola: 0.7 * k, riza: 0.1, orejas: -0.3, boca: 1, onda: c.frame * 2 }) })
// se sacude: el temblor empieza en la cabeza y termina en la cola
g5("perro_sacude", { ...DV, frames: 10, fps: 20 }, (c) => { const p = c.frame * 2.2, a = Math.sin(p), b = Math.sin(p - 1), d = Math.sin(p - 2); perro(c, { ch: [0.7 * a, 0.8], ca: [0.6 * b, 0.9], pies: [[1.2, 0], [3.2, 0], [-2.6, 0], [0.6, 0]], cab: [7.6, -4.6 + 1.5 * a], nariz: 0.25 + 0.3 * a, cola: 0.25 + 0.75 * d, riza: 0.04, orejas: a > 0 ? 1.1 : -0.35, erizo: c.frame % 2 === 0, onda: p * 2 }) })
// invita a jugar: el pecho al piso, la cola del cuerpo arriba y el plumero que no para
g5("perro_juega", { ...DV, frames: 8, fps: 14 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p * 2), k = Math.max(0, Math.sin(p)); perro(c, { ca: [0.4 * s, -0.8 - 0.6 * k], ch: [-0.5, 5.6 - 0.8 * k], pies: [[6.2, 0], [8, 0], [-0.5, 0], [1.8, 0]], cab: [7.6, -4.6 - 0.8 * k], nariz: -0.18, cola: 1.05 + 0.55 * s, riza: 0.06, boca: 1, lengua: true, orejas: 0.3 * k, onda: p }) })
// rastrea: al paso, con la nariz pegada al piso
g5("perro_rastrea", { ...DV, frames: 12, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2; perro(c, { pies: mezcla(c.frame, 12, [0.75, 0.25, 0, 0.5], 0.62, 4.4, 2), ch: [0, 1.4 + 0.3 * Math.sin(p * 2)], ca: [0, -0.3 * Math.sin(p * 2)], cab: [8 + 0.7 * Math.sin(p), 4.4 + (Math.sin(p * 3) > 0 ? 0.8 : 0)], nariz: 0.75, cola: 0.35 + 0.25 * Math.sin(p * 2), riza: 0.07, onda: p }) })
// alerta: quieto como una estatua, una mano en el aire, la cola dura y las orejas paradas
g5("perro_alerta", { ...DV, frames: 6, fps: 5 }, (c) => perro(c, { ch: [0.8, -0.5], ca: [0, 0], pies: [[5.4, 5.6, 1], [0.4, 0], [-2.6, 0], [0, 0]], cab: [8.6, -7.4], nariz: c.frame > 3 ? 0.03 : -0.06, cola: 0.12, riza: 0.02, orejas: -0.35, onda: c.frame > 3 ? 1 : 0 }))
// echado: la panza en el piso, la cabeza levantada, jadea
g5("perro_echado", { ...DV, frames: 8, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); perro(c, { ca: [0, 7.6], ch: [0, 6.2 - (s > 0.3 ? 0.6 : 0)], pies: [[6, 0], [7.5, 0], [2.5, 0], [4.5, 0]], cab: [6.6, -6.6 + (s > 0.4 ? 1 : 0)], cola: -0.15 + 0.12 * Math.sin(c.phase * Math.PI * 4), riza: 0.02, boca: 1, lengua: true, onda: c.phase * 3 }) })
// ---- lo que hace un compañero (pedido de Cris): escarba para mostrar algo, lo voltean, renguea y se deja acariciar
g5("perro_escarba", { ...DV, frames: 8, fps: 16 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p); perro(c, { ca: [0, -0.6], ch: [0.4, 3.2 + 0.5 * Math.abs(s)], pies: [[4.4 + 2.8 * s, Math.max(0, Math.cos(p)) * 2.6], [5 - 2.8 * s, Math.max(0, -Math.cos(p)) * 2.6], [-2.4, 0], [0.4, 0]], cab: [8.4, 1.6 + 0.6 * s], nariz: 0.6, cola: 0.7 + 0.35 * s, riza: 0.06, orejas: 0.15, onda: p })
  for (let i = 0; i < 4; i++) { const u = (c.phase * 2 + i / 4) % 1; c.px(R(22 - u * 12 - i), R(27 - 26 * u * (1 - u) * (0.7 + 0.15 * i)), i % 2 ? "#4a4640" : "#6a6458") } }) // lo que tira para atrás
// se lo sacan de encima: sale despedido, cae de costado, y se para
const VUELA = [
  { ca: [1, -3.4], ch: [-1, -6], cab: [7, -5], pies: [[6, 9], [8, 8], [3, 3], [5, 4]], nariz: -0.5, cola: -0.4, orejas: -0.4, boca: 2 },
  { ca: [0, 2], ch: [0, -2], cab: [7.4, -3], pies: [[6, 6], [7, 5], [6, 4], [7, 5]], nariz: -0.2, cola: -0.7, orejas: 0.8, boca: 2 },
  { ca: [0, 7.4], ch: [0, 7.2], cab: [8, 0.6], pies: [[6, 1], [7.5, 2], [5, 1], [6.5, 2]], nariz: 0.2, cola: -0.1, orejas: 0.7, boca: 1 },
  { ca: [0, 7], ch: [0, 5.4], cab: [7.6, -2.4], pies: [[4, 0], [6, 0], [3, 0], [5, 0]], nariz: 0.15, cola: -0.4, orejas: 0.7 },
  { ca: [0, 3.4], ch: [0, 3], cab: [7.8, -2.6], pies: [[2, 0], [3.5, 0], [0, 0], [2, 0]], nariz: 0.2, cola: -1.0, riza: -0.1, orejas: 0.8 }]
g5("perro_cae", { ...DV, frames: 5, fps: 9 }, (c) => perro(c, { ...VUELA[c.frame], onda: c.frame }))
// rengo: la mano de adelante no la apoya, y la cabeza sube en cada paso
g5("perro_renguea", { ...DV, frames: 12, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, k = Math.max(0, Math.sin(p)), m = mezcla(c.frame, 12, [0.75, 0.25, 0, 0.5], 0.62, 4, 2); m[0] = [2.6 + 0.6 * Math.sin(p), 3.6 + 0.8 * k, 1]; perro(c, { pies: m, ch: [0, 1.6 - 1.4 * k], ca: [0, 0.8], cab: [8, -2.6 - 1.4 * k], nariz: 0.2, cola: -0.75 + 0.06 * Math.sin(p), riza: -0.05, orejas: 0.6, onda: p }) })
// lo acarician: sentado, apoya la cabeza para arriba, cierra la boca y barre el piso con la cola
g5("perro_mimo", { ...DV, frames: 8, fps: 9 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p); perro(c, { sentado: true, ca: [3, 6], ch: [-2 + 0.3 * s, -0.8], pies: [[-2, 0], [-0.5, 0]], cab: [5.6, -7 + 0.5 * s], nariz: -0.2 + 0.08 * s, cola: 0.1 + 0.42 * Math.sin(p * 2), riza: 0.05, orejas: 0.75, boca: 1, lengua: c.frame > 3, onda: p }) })
sheet("cap5", N5, { pad: 1 })
