// Cap. 7: Espe se cuelga del cuello de su mamá, que está agachada (arte/cap7.px.js). Se pega atrás de personajes.px.js (ver tools/arte/cap7.sh).
const N7 = [], e7 = (n, o, fn) => { N7.push(n); anim(n, { ...LU, ...o }, fn) }
e7("espe7_abraza", { frames: 8, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); nena(c, { legs: [[-0.12, 0.05], [0.1, 0.1]], arms: [[1.75, 0.25 + 0.05 * s], [1.6, 0.35]], lean: 0.2 + 0.02 * s, hy: 0, ojos: 0, head: s > 0.3 ? 1 : 0, pelo: 0.16 + 0.05 * s, onda: c.phase * 6 }) })
e7("espe7_mira", { frames: 6, fps: 5 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); nena(c, { legs: [[0.08, 0.04], [-0.08, 0.04]], arms: [[0.9, 1.7 + 0.05 * s], [0.2, 0.4]], lean: -0.03, head: -1, pelo: 0.12 + 0.04 * s, onda: c.phase * 6 }) })
sheet("espe7", N7, { pad: 1 })
