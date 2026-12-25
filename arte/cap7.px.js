// Cap. 7 (El encuentro): Clara se agacha y abraza a Espe, y al final se tapa la pulsera del hospital; y los cuerpos que levantan los drones.
// Se pega atrás de vecinos.px.js y cap5.px.js (el mismo esqueleto y tamaño): ver tools/arte/cap7.sh. Miran a la derecha; el juego los espeja.
const N7 = [], g7 = (n, o, fn) => { N7.push(n); reg(n, { ...V, ...o }, fn) }
const PULSERA = (c, a, b) => { c.hline(R(b[0]) - 1, R(b[1]) - 2, 3, "#f2f0ea"); c.px(R(b[0]), R(b[1]) - 2, "#d2443c") }
const AG = (t) => ({ lean: 0.1 + 0.16 * t, hy: R(8 * t), legs: [[0.25 + 0.2 * t, 0.2 + 1.85 * t], [-0.1 + 0.2 * t, 0.1 + 1.65 * t]] })
g7("clara7_baja", { frames: 5, fps: 12, loop: false }, (c) => { const t = [0.15, 0.45, 0.75, 1, 1][c.frame]; persona(c, { ...AG(t), arms: [[0.4 + 1.1 * t, 0.3], [0.3 + 1.0 * t, 0.35]], boca: 1, pelo: 0.3 - 0.2 * t }, G5.clara) })
g7("clara7_abraza", { frames: 8, fps: 6 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); persona(c, { ...AG(1), lean: 0.3 + 0.03 * s, arms: [[1.35, 0.55 + 0.06 * s], [1.05, 0.6]], ojos: 0, head: 1, pelo: 0.12 + 0.05 * s, onda: c.phase * 6 }, G5.clara) })
// mira lo de adentro, ve la pulsera, y baja la manga sobre la suya
g7("clara7_mira", { frames: 6, fps: 5 }, (c) => persona(c, parado(c.frame, 6, { lean: 0.16, arms: [[0.3, 0.5], [0.45, 1.0]], mano: PULSERA, head: 1 }), G5.clara))
g7("clara7_tapa", { frames: 8, fps: 8, loop: false }, (c) => { const t = Math.min(1, c.frame / 5); persona(c, { lean: 0.16 + 0.04 * t, hy: 1, legs: [[0.12, 0.06], [-0.14, 0.05]], arms: [[0.3 + 0.25 * t, 0.5 + 0.75 * t], [0.45, 1.0]], mano: t < 0.8 ? PULSERA : (c, a, b) => c.rect(R(b[0]) - 2, R(b[1]) - 3, 4, 3, G5.clara.top[0]), head: t > 0.6 ? 2 : 1, pelo: 0.14 }, G5.clara) })
// los que levanta la luz: flojos, de espaldas, con los brazos y las piernas colgando
const FLOJO = { // gente del Centro: la ropa cambiada, para que no parezcan los del campamento
  joven: { ...G5.pibe, encima: undefined, cara: undefined, top: ["#4a5a78", "#303c54", "#667a9c"] }, chica: { ...G5.vecina, top: ["#7a3c4a", "#52262f", "#9c5664"] }, viejo: { ...G5.vecino, top: ["#8a826c", "#5e5848", "#a89f86"] } }
for (const n in FLOJO) {
  g7("c7" + n + "_flota", { w: 58, h: 50, outline: "k", frames: 8, fps: 5 }, (c) => { const p = c.phase * Math.PI * 2, s = Math.sin(p), q = Math.sin(p + 1.2); persona(c, { ox: 14, lean: -1.28 + 0.04 * s, hy: -6, legs: [[0.62 + 0.06 * s, 0.5], [0.42 + 0.07 * q, 0.62]], arms: [[-0.12 + 0.12 * s, 0.1], [0.12 + 0.12 * q, 0.16]], ojos: 0, head: 2, pelo: 0.05 + 0.06 * s, onda: p }, FLOJO[n]) })
  g7("c7" + n + "_tirado", { w: 58, h: 50, outline: "k", frames: 1 }, (c) => persona(c, { ox: 16, lean: -1.5, hy: 13, legs: [[1.5, 0.12], [1.42, 0.3]], arms: [[-1.5, 0.5], [1.2, 0.3]], ojos: 0, pelo: 1.3 }, FLOJO[n]))
}
sheet("cap7", N7, { pad: 1 })
