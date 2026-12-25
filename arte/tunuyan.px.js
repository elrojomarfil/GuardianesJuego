// Tunuyán: los vecinos de la finca de al lado, que se fueron para el sur: él, ella y el nene.
// Se pega atrás de vecinos.px.js y cap5.px.js (el mismo esqueleto y tamaño): ver tools/arte/tunuyan.sh. Miran a la derecha; el juego los espeja.
const N8 = [], g8 = (n, o, fn) => { N8.push(n); reg(n, { ...V, ...o }, fn) }, SEN = (c) => Math.sin(c.phase * Math.PI * 2)
const boina = (k) => (c, hx, hy) => { c.rect(hx - 4, hy - 8, 8, 3, k[0]); c.hline(hx - 3, hy - 9, 6, k[2]); c.hline(hx + 2, hy - 6, 3, k[1]); c.hline(hx - 4, hy - 6, 6, k[1]) }
const delantal = (c, { hip, Q }) => { const a = Q(hip, 6, -3), b = Q(hip, 0, -4); c.line(...a, ...b, "#d8cfb8", 3); c.rect(b[0] - 3, b[1], 6, 8, "#d8cfb8"); c.vline(b[0] - 3, b[1], 8, "#a89c84"); c.hline(b[0] - 3, b[1] + 4, 5, "#b8584a") }
const T8 = {
  vecino: { piel: ["#b8784e", "#885434", "#d49a70"], top: ["#8a9068", "#5e6446", "#a8ae86"], bot: ["#4c4438", "#322c24", "#665c4c"], pie: ["#2c2824", "#181614"], pelo: ["#4a4038", "#2e2824", "#786c60"], wB: 4, wF: 4, legW: 5, armW: 4, barba: true, cara: boina(["#26242a", "#141218", "#403c46"]) },
  vecina: { piel: ["#c98d68", "#9a6448", "#e0aa84"], top: ["#4a6a82", "#30485c", "#688aa4"], bot: ["#5a3c34", "#3c2822", "#785448"], pie: ["#8a6a48", "#5c4630"], pelo: ["#3a261c", "#22160f", "#5c4030"], wB: 4, wF: 3, legW: 3, armW: 3, largo: 7, mujer: true, encima: delantal },
}
const sentado = (f, n, o = {}) => { const s = Math.sin(f / n * Math.PI * 2); return { lean: 0.1 + 0.03 * s, hy: 5, legs: [[1.4, 1.4], [1.25, 1.35]], arms: [[0.75, 0.7], [0.6, 0.85]], head: s > 0.4 ? 1 : 0, pelo: 0.1, latigo: 0.3, ...o } }
const come = (f, n, o = {}) => { const k = [0, 0.4, 0.9, 1, 0.6, 0.1, 0, 0, 0, 0][f % 10]; return sentado(f, n, { lean: 0.12, arms: [[0.7 + 0.25 * k, 0.9 + 1.15 * k], [0.7, 0.95]], head: k > 0.5 ? 0 : 1, ...o }) }
for (const n in T8) { const k = T8[n]
  g8("tu" + n + "_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6), k))
  g8("tu" + n + "_habla", { frames: 6, fps: 5 }, (c) => { const s = SEN(c); persona(c, parado(c.frame, 6, { arms: [[0.6 + 0.2 * s, 1.2 + 0.25 * s], [0.2 - 0.08 * s, 0.7]], boca: c.frame % 3 === 1 ? 1 : 0 }), k) })
  g8("tu" + n + "_camina", { frames: 12, fps: 12 }, (c) => persona(c, camina(c.frame), k))
  g8("tu" + n + "_corre", { frames: 16, fps: 20 }, (c) => persona(c, { ...corre(c.frame, k), boca: 1 }, k))
  g8("tu" + n + "_come", { frames: 10, fps: 5 }, (c) => persona(c, come(c.frame + (n === "vecina" ? 5 : 0), 10), k))
  g8("tu" + n + "_martilla", { frames: 8, fps: 12 }, (c) => { const q = [0, 0.35, 0.8, 1, 0.55, 0, 0, 0][c.frame]; persona(c, { hy: 1, lean: 0.12 - 0.1 * q, legs: [[0.35, 0.2], [-0.35, 0.1]], arms: [[1.5 + 0.9 * q, 0.45 + 1.0 * q], [1.6, 0.15]], pelo: 0.12, mano: (c, a) => { const g = 3.0 - 1.4 * (1 - q), e = P(a[0], a[1], g, 7); c.line(R(a[0]), R(a[1]), R(e[0]), R(e[1]), "#8a6840", 2); c.rect(R(e[0]) - 2, R(e[1]) - 1, 5, 3, "#7d8692") } }, k) })
  g8("tu" + n + "_mira", { frames: 6, fps: 4 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.1, arms: [[1.5, 1.9], [0.1, 0.3]], head: 0 }), k)) // la mano de visera
}
g8("tuvecina_tapa", { frames: 4, fps: 9 }, (c) => { const j = [0, 1, 0, -1][c.frame]; persona(c, { hinca: true, lean: 0.62, hx: j > 0 ? 1 : 0, hy: 8, legs: [[0.25, 1.8], [0.1, 1.7]], arms: [[1.2 + 0.05 * j, 0.7], [1.0, 0.8]], ojos: 0, head: 2, pelo: 0.2 }, T8.vecina) }) // encima del nene
g8("tuvecina_da", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { arms: [[1.15, 0.35], [1.0, 0.4]], mano: (c, a) => { const x = R(a[0]), y = R(a[1]); c.rect(x - 1, y - 5, 8, 5, "#a87c4c"); c.hline(x - 1, y - 5, 8, "#c69a66"); c.hline(x, y - 3, 5, "#b83a30") } }), T8.vecina))
g8("tuvecino_senala", { frames: 4, fps: 5 }, (c) => persona(c, parado(c.frame, 4, { arms: [[1.6, 0.04 + 0.04 * (c.frame % 2)], [0.1, 0.5]], boca: c.frame % 2 }), T8.vecino))
// él pelea con la pala
ARMAS.vecinotu = (c, L) => { L(-6, 15, "#8a6840", 2); L(15, 21, "#7d8692", 5); L(16, 20, "#a8b0ba", 2) }; G5.vecinotu = T8.vecino
{ const k = T8.vecino, n = "vecinotu"
  g8("tuvecino_pega", { ...AN, h: 66, frames: 8, fps: 15, loop: false }, (c) => { const [s, e, w, l] = GOLPE[c.frame], q = c.frame > 3 && c.frame < 7; persona(c, { ...an({ lean: l, hx: q ? 3 : -1, hy: 2, legs: q ? [[0.75, 0.5], [-0.6, 0.2]] : [[0.35, 0.3], [-0.45, 0.35]], arms: [[s, e], [s - 0.2, e + 0.1]], boca: q ? 2 : 1, mano: arma(n, w) }), oy: 16 }, k) })
  g8("tuvecino_alerta", { ...AN, h: 66, frames: 6, fps: 7 }, (c) => { const s = SEN(c); persona(c, { ...an({ lean: 0.16, hy: 2, legs: [[0.45, 0.45], [-0.4, 0.3]], arms: [[1.25 + 0.06 * s, 1.15], [0.95, 1.3]], head: s > 0 ? 1 : 0, mano: arma(n, 2.75 + 0.08 * s) }), oy: 16 }, k) })
  g8("tuvecino_avanza", { ...AN, h: 66, frames: 12, fps: 13 }, (c) => persona(c, { ...an(camina(c.frame, { lean: 0.18, arms: [[1.15, 1.2], [0.85, 1.35]], mano: arma(n, 2.7 + 0.08 * Math.sin(c.phase * 12.56)) })), oy: 16 }, k))
  g8("tuvecino_forcejea", { frames: 8, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, j = Math.sin(p), q = Math.sin(p * 2); persona(c, { lean: -0.1 + 0.16 * j, hx: R(-1 + j), hy: 2, legs: [[0.5 + 0.12 * q, 0.4], [-0.55, 0.3 + 0.15 * j]], arms: [[1.5 + 0.16 * j, 0.35], [1.35 - 0.2 * q, 0.5]], boca: c.frame % 4 < 3 ? 2 : 1, ojos: c.frame % 4 === 3 ? 0 : 1 }, k) }) }

// el puestero, arriba del techo: chambergo, pañuelo y bombacha. Hace señas, habla y mira lejos
{ const ala = (c, hx, hy) => { c.hline(hx - 6, hy - 5, 13, "#3a3028"); c.hline(hx - 5, hy - 4, 11, "#241d18"); c.rect(hx - 3, hy - 9, 7, 4, "#4a3e34"); c.hline(hx - 2, hy - 10, 5, "#5e5044"); c.hline(hx - 3, hy - 6, 7, "#8a3a2c"); c.rect(hx - 2, hy + 3, 5, 2, "#b03a30") }
  const k = { piel: ["#a86a48", "#7c4a30", "#c68a62"], top: ["#c8bea4", "#978c74", "#e2dac4"], bot: ["#5a5248", "#3e382f", "#746a5c"], pie: ["#3a2a20", "#241a14"], pelo: ["#8a847a", "#5e5850", "#b0a89c"], wB: 4, wF: 4, legW: 6, armW: 4, barba: true, cara: ala }
  g8("tupuestero_quieto", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6), k))
  g8("tupuestero_habla", { frames: 6, fps: 5 }, (c) => { const s = SEN(c); persona(c, parado(c.frame, 6, { arms: [[0.6 + 0.2 * s, 1.2 + 0.25 * s], [0.2 - 0.08 * s, 0.7]], boca: c.frame % 3 === 1 ? 1 : 0 }), k) })
  g8("tupuestero_agita", { frames: 8, fps: 10 }, (c) => { const s = SEN(c); persona(c, parado(c.frame, 8, { arms: [[2.7 + 0.35 * s, 0.3], [2.6 - 0.35 * s, 0.3]], boca: c.frame % 4 < 2 ? 2 : 1 }), k) })
  g8("tupuestero_mira", { frames: 6, fps: 4 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.1, arms: [[1.5, 1.9], [0.1, 0.3]], head: 0 }), k)) }

// ---------------- el nene: seis años, remera a rayas y pantalón corto ----------------
const PN = ["#d49a74", "#a46c4c", "#ecbc98"], RN = ["#c8443a", "#8a2a26", "#e8e0cc"]
function nene(c, ps) {
  const [a, b] = ps.legs, base = 46 - (ps.hy || 0), hy0 = 5.5, ank = ([t, k]) => Math.cos(t) * hy0 + Math.cos(t - k) * hy0
  const hip = [20 + (ps.hx || 0), ps.fijo ? base - ps.fijo : base - Math.max(ank(a), ank(b))], lean = ps.lean || 0, sh = P(...hip, Math.PI - lean, 8), nk = P(...hip, Math.PI - lean, 9.5), x = R(nk[0]) + 1, y = R(nk[1]) - 3 + (ps.head || 0)
  const pierna = ([t, k], l) => { const r = P(...hip, t, hy0), q = P(...r, t - k, hy0); tube(c, hip, P(...hip, t, 4), 4, l ? "#2e4260" : "#46608a", "#2e4260"); tube(c, P(...hip, t, 4), q, 2, l ? PN[1] : PN[0], PN[1]); c.hline(R(q[0]) - 1, R(q[1]) + 1, 5, l ? "#8a8478" : "#d8d2c4"); c.hline(R(q[0]) - 1, R(q[1]), 3, l ? "#8a8478" : "#d8d2c4") }
  const brazo = ([s, e], l) => { const r = P(...sh, s, 4.5), q = P(...r, s + e, 4.5); tube(c, sh, r, 3, l ? RN[1] : RN[0], RN[1]); tube(c, r, q, 2, l ? PN[1] : PN[0], PN[1]); c.rect(R(q[0]) - 1, R(q[1]) - 1, 2, 2, l ? PN[1] : PN[2]); return q }
  brazo(ps.arms[1], true); pierna(b, true); pierna(a, false)
  const cin = P(...hip, Math.PI - lean, 3.5); c.line(R(cin[0]), R(cin[1]), R(sh[0]), R(sh[1]), RN[1], 6); c.line(R(cin[0]), R(cin[1]), R(sh[0]), R(sh[1]), RN[0], 5); for (const d of [4, 7]) { const q = P(...hip, Math.PI - lean, d); c.hline(R(q[0]) - 2, R(q[1]), 5, RN[2]) }
  c.rect(x - 3, y - 4, 6, 6, PN[0]); c.rect(x - 3, y - 4, 2, 6, PN[1]); c.px(x + 3, y - 1, PN[0]); if (ps.ojos === 0) c.hline(x + 1, y - 2, 2, "#2a1a16"); else { c.px(x + 1, y - 2, "#f2eee6"); c.px(x + 2, y - 2, "#1a1214") }
  c.px(x + 2, y + 1, ps.boca ? "#3a1216" : PN[1]); c.rect(x - 4, y - 7, 7, 3, "#2a1c16"); c.hline(x - 3, y - 8, 5, "#2a1c16"); c.rect(x - 4, y - 5, 2, 4, "#2a1c16"); c.hline(x - 2, y - 7, 3, "#4c3428"); c.px(x + 3, y - 5, "#2a1c16"); c.px(x - 1, y - 9, "#2a1c16")
  const m = brazo(ps.arms[0], false); if (ps.mano) ps.mano(c, m)
}
const caballito = (c, a) => { const x = R(a[0]) - 2, y = R(a[1]); c.rect(x, y - 3, 6, 3, "#b08050"); c.rect(x + 4, y - 6, 3, 4, "#c89a68"); c.px(x + 1, y, "#7c5834"); c.px(x + 5, y, "#7c5834"); c.px(x + 4, y - 7, "#7c5834") }
const nq = (c, o = {}) => { const s = SEN(c); nene(c, { legs: [[0.1, 0.05], [-0.1, 0.05]], arms: [[0.15, 0.4], [-0.1, 0.3]], head: s > 0.4 ? 1 : 0, ...o }) }, zanco = (f, n, k) => { const s = Math.sin(f / n * Math.PI * 2), q = Math.cos(f / n * Math.PI * 2); return { legs: [[k * s, k * 1.2 * Math.max(0, q) + 0.08], [-k * s, k * 1.2 * Math.max(0, -q) + 0.08]], arms: [[-k * s, 0.6], [k * s, 0.6]] } }
g8("tunene_quieto", { frames: 6, fps: 5 }, (c) => nq(c))
g8("tunene_habla", { frames: 6, fps: 6 }, (c) => nq(c, { boca: c.frame % 2, arms: [[0.7 + 0.2 * SEN(c), 0.9], [0.1, 0.3]] }))
g8("tunene_caballito", { frames: 6, fps: 5 }, (c) => nq(c, { arms: [[0.8, 0.9], [0.6, 1.0]], mano: caballito, head: 1 }))
g8("tunene_camina", { frames: 8, fps: 11 }, (c) => nene(c, { lean: 0.05, ...zanco(c.frame, 8, 0.45) }))
g8("tunene_corre", { frames: 8, fps: 16 }, (c) => nene(c, { lean: 0.25, boca: 1, ...zanco(c.frame, 8, 0.85) }))
const NS = { fijo: 14, legs: [[1.4, 1.3], [1.25, 1.2]] }
g8("tunene_come", { frames: 10, fps: 6 }, (c) => { const k = [0, 0.5, 1, 1, 0.5, 0, 0, 0, 0, 0][(c.frame + 3) % 10]; nene(c, { ...NS, lean: 0.12, arms: [[0.9 + 0.2 * k, 0.8 + 1.1 * k], [0.8, 0.9]], head: k > 0.5 ? 0 : 1 }) })
g8("tunene_duerme", { frames: 8, fps: 3 }, (c) => { const s = SEN(c) > 0.2 ? 1 : 0; nene(c, { ...NS, lean: 0.95, ojos: 0, arms: [[1.75, 0.5], [1.6, 0.7]], head: 2 + s }) })
g8("tunene_tapa", { frames: 4, fps: 9 }, (c) => { const j = [0, 1, 0, -1][c.frame]; nene(c, { fijo: 6, lean: 0.55, hx: j > 0 ? 1 : 0, legs: [[1.7, 2.2], [1.5, 2.1]], arms: [[2.6, 1.7], [2.4, 1.7]], ojos: 0, head: 2 }) })
sheet("tunuyan", N8, { pad: 1 })
