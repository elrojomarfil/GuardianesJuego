// Cap. 6: Josefa empuja un banco contra una entrada, tira de la soga de la campana y le da la mano a Espe; y Espe pregunta por su mamá y señala.
// Se pega atrás de personajes.px.js (ver tools/arte/cap6.sh). Salen como "josefa6_*" y "espe6_*".
const N7 = [], j6 = (n, o, fn) => { N7.push("josefa6_" + n); anim("josefa6_" + n, { ...T, ...o }, (c) => { SINMOCHILA = true; JOSEFA = true; ANIM = { name: "josefa6_" + n, full: null, c }; try { return fn(c) } finally { SINMOCHILA = false; JOSEFA = false } }) }
const e6 = (n, o, fn) => { N7.push("espe6_" + n); anim("espe6_" + n, { ...LU, ...o }, fn) }
// el banco pesa: el cuerpo bien echado adelante, los pies empujan de a uno y el envión va y viene
j6("banco", { frames: 12, fps: 12 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p), e = Math.max(0, Math.sin(p * 2)); tomero(c, { hy: 3, hx: Math.round(e), lean: 0.62 + 0.07 * e, legs: [[0.3 + 0.42 * s, 0.75 - 0.35 * s], [-0.3 - 0.42 * s, 0.55 + 0.35 * s]], arms: [[1.12 - 0.1 * e, 0.3], [0.98 - 0.1 * e, 0.38]], head: s > 0 ? 1 : 0 }) })
// la soga: sube las manos, se cuelga con todo el peso y la acompaña abajo
j6("soga", { frames: 10, fps: 11 }, (c) => { const k = [0, 0.05, 0.35, 0.75, 1, 1, 0.8, 0.5, 0.2, 0][c.frame], m = (a, b) => a + (b - a) * k; tomero(c, { hy: Math.round(m(-0, 6)), hx: Math.round(m(0, -2)), lean: m(0.02, -0.16), legs: [[m(0.12, 1.0), m(0.05, 1.35)], [m(-0.12, -0.05), m(0.05, 1.0)]], arms: [[m(2.85, 1.75), m(0.05, 0.75)], [m(2.7, 1.6), m(0.1, 0.85)]], head: Math.round(m(-1, 1)) }) })
j6("mano", { frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2) > 0.3 ? 0 : 1; tomero(c, { hy: b, lean: 0.02, legs: [[0.1, 0.05], [-0.12, 0.05]], arms: [[0.06, 0.2], [-0.52, 0.12]], head: b }) })
j6("manocamina", { frames: 12, fps: 10 }, (c) => { const w = walkPose12(c.frame); tomero(c, { ...w, arms: [w.arms[0], [-0.5, 0.12]] }) })
e6("mano", { frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2); nena(c, { legs: [[0.08, 0.04], [-0.08, 0.04]], arms: [[0.2, 0.3], [2.1, 0.1]], hy: b > 0.4 ? 1 : 0, head: -1, pelo: 0.12 + b * .05, onda: c.phase * 6 }) })
e6("manocamina", { frames: 12, fps: 14 }, (c) => { const w = kidWalk(c.frame, 12, 1); nena(c, { legs: [w.a, w.b], arms: [[0.05 - w.sn * 0.45, 0.35], [2.0, 0.1]], lean: 0.08, pelo: 0.3 + w.s2 * .08, onda: c.phase * 12, vuelo: 1 + Math.abs(w.sn) * .5 }) })
e6("pregunta", { frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); nena(c, { legs: [[0.08, 0.04], [-0.08, 0.04]], arms: [[1.5 + 0.12 * s, 0.7 + 0.15 * s], [0.2, 0.5]], head: -1, boca: c.frame % 3 === 1 ? 1 : 0, pelo: 0.16, onda: c.phase * 6 }) })
e6("senala", { frames: 4, fps: 4 }, (c) => nena(c, { legs: [[0.1, 0.05], [-0.1, 0.05]], arms: [[1.75, 0.05], [0.1, 0.3]], head: c.frame > 1 ? 0 : -1, pelo: 0.14, onda: c.frame }))
// de espaldas contra la puerta, con los pies trabados: la sostiene
e6("sostiene", { frames: 8, fps: 10 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2), q = c.frame % 4 === 1 ? 1 : 0; nena(c, { legs: [[0.75 + 0.05 * s, 0.1], [0.42 - 0.06 * s, 0.25]], arms: [[-0.7, 0.35], [-0.95, 0.3]], lean: -0.3 + 0.05 * q, hx: q, hy: 3, head: q, boca: c.frame % 4 < 2 ? 1 : 0, pelo: 0.1 + 0.08 * q, onda: c.phase * 12 }) })
// le da la pistola al fraile: el brazo estirado, con la culata para él
j6("da", { frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2) > 0.3 ? 1 : 0; tomero(c, { hy: b, lean: 0.1, legs: [[0.3, 0.1], [-0.25, 0.1]], arms: [[1.45, 0.1], [-0.15, 0.4]], head: 0 })
  const x = 33, y = 17 + b; c.rect(x, y, 8, 2, "#3a3c46"); c.hline(x, y, 8, "#6a6e7a"); c.rect(x + 6, y + 2, 2, 4, "#26262e") })
sheet("josefa6", N7, { pad: 1 })
