// PROTOTYPE - NOT FOR PRODUCTION
// Ramírez mutado (Cap. 3): propuesta de diseño para aprobar. No entra al juego todavía.
// Otra mutación, distinta de los poseídos que caminan: el cuerpo se le estiró y le creció una masa de carne
// en la espalda (con ojitos verdes). Anda en cuatro patas con los codos y rodillas por arriba del cuerpo,
// como una araña, y trepa por las paredes y el techo. Quedan pedazos del uniforme azul y la chapa de SEGURIDAD.
// Ideas tomadas de las imágenes "inspiración zombie Ramírez" (carne rosada en bultos, miembros largos y flacos,
// ojos de más, boca abierta hacia abajo, el verde de los poseídos). El dibujo es original.
pal({
  k: "#0e0d12",
  s: "#a3ab94", S: "#6f7865", z: "#454c40",            // piel gris verdosa
  u: "#34456e", U: "#222c48",                          // uniforme
  b: "#d9b24c",                                        // chapa
  m: "#c8726c", M: "#8a3b46", n: "#eba79b", N: "#5e2431", // la masa de carne
  g: "#7dffa6", G: "#2fae5a",                          // ojos y pústulas que brillan
  v: "#3e6b3a",                                        // ramitas
  t: "#eae2cb", r: "#4a0f1c", c: "#dcd3bb",            // dientes, boca, garras
  w: "#2b2730", W: "#47424f", x: "#605a6b",            // pared y techo de prueba
})
ramps("kzSs", "kNMmn", "kUu", "kGg")
const R = Math.round
const lerp = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]

// un miembro: hueso por hueso, flaco y nudoso; luz arriba, sombra abajo, se afina hacia la punta
function limb(c, pts, w, far) {
  const hi = far ? "S" : "s", mid = far ? "z" : "S", lo = far ? "k" : "z"
  for (let i = 0; i < pts.length - 1; i++) {
    const [a, b] = [pts[i], pts[i + 1]], ww = Math.max(1, w - i)
    c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), lo, ww + 1)
    c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), mid, ww)
    c.line(R(a[0]), R(a[1] - (ww > 1 ? 1 : 0)), R(b[0]), R(b[1] - (ww > 1 ? 1 : 0)), hi, 1)
  }
  for (let i = 1; i < pts.length - 1; i++) { const [x, y] = [R(pts[i][0]), R(pts[i][1])]; c.circ(x, y, far ? 1 : 2, mid); c.px(x, y - 1, far ? "S" : "c"); c.px(x - 1, y - 1, hi) } // el nudo del codo/rodilla
}
// garras: tres dedos largos y curvos en la punta
function claws(c, p, dir, far) {
  const [x, y] = [R(p[0]), R(p[1])]
  for (const d of [-0.55, 0, 0.55]) { const a = dir + d, m = [x + Math.cos(a) * 3, y + Math.sin(a) * 3], e = [m[0] + Math.cos(a + 0.5) * 2, m[1] + Math.sin(a + 0.5) * 2]
    c.line(x, y, R(m[0]), R(m[1]), far ? "z" : "S"); c.line(R(m[0]), R(m[1]), R(e[0]), R(e[1]), far ? "S" : "c") }
}
// la masa de la espalda: bultos de carne amontonados (cada uno con sombra, cuerpo y brillo), grietas oscuras,
// venas, pústulas verdes y un par de ojos que miran para cualquier lado; reventó el uniforme
function masa(c, cx, cy, rx, ry, seed = 1) {
  const rng = c.rng(seed), L = []
  for (let i = 0; i < 26; i++) { const a = Math.PI * (0.9 + rng() * 1.2), d = Math.sqrt(rng()) * 0.95
    L.push([cx + Math.cos(a) * rx * d, cy + Math.sin(a) * ry * d + ry * 0.3, 1.5 + rng() * (i < 4 ? 2.4 : 1.6)]) }
  L.sort((p, q) => p[1] - q[1] || p[0] - q[0])
  for (const [x, y, r] of L) c.circ(R(x + 0.8), R(y + 0.8), R(r), "N")
  for (const [x, y, r] of L) { c.circ(R(x), R(y), R(r), "M"); c.circ(R(x - 0.5), R(y - 0.6), R(Math.max(1, r - 1)), "m"); c.px(R(x - r * 0.45), R(y - r * 0.55), "n"); if (r > 3) c.px(R(x - r * 0.45) + 1, R(y - r * 0.55), "n") }
  for (let i = 0; i < 6; i++) { const [x, y, r] = L[(rng() * L.length) | 0]; c.line(R(x + r * 0.2), R(y + r * 0.6), R(x + r * 0.9), R(y + r * 0.3), "N") } // grietas
  const eyes = L.filter((_, i) => i % 5 === 2).slice(0, 3)
  for (const [x, y] of eyes) { c.rect(R(x) - 1, R(y), 3, 2, "N"); c.px(R(x), R(y), "g"); c.px(R(x) + 1, R(y), "G") }
  for (const [x, y] of L.filter((_, i) => i % 7 === 4)) { c.px(R(x) + 1, R(y) - 1, "G"); c.px(R(x) + 1, R(y) - 2, "g") } // pústulas
  for (const [x0, k, len] of [[cx - rx * 0.45, -1, 5], [cx + rx * 0.1, 1, 6], [cx + rx * 0.55, 1, 3]]) { let x = x0, y = cy - ry * 0.55 // ramitas que se enroscan
    for (let i = 0; i < len; i++) { c.px(R(x), R(y), "v"); x += k * Math.sin(i * 0.9) * 0.9; y -= 1 } c.px(R(x), R(y), "G") }
}
// la cabeza: cráneo largo y pelado, la mandíbula partida cuelga abierta con los dientes, un ojo verde hundido
function cabeza(c, hx, hy, ang, open) {
  const d = [Math.cos(ang), Math.sin(ang)], n = [-d[1], d[0]]
  const P = (s, o) => [R(hx + d[0] * s + n[0] * o), R(hy + d[1] * s + n[1] * o)]
  const ja = open * 0.95, dj = [Math.cos(ang + ja), Math.sin(ang + ja)], J = (s, o) => [R(hx + dj[0] * s + n[0] * o), R(hy + dj[1] * s + n[1] * o)]
  // la boca por dentro (entre el cráneo y la mandíbula)
  for (let s = 0; s <= 7; s++) { const a = P(s, 1.5), b = J(s * 0.9, 2.5); c.line(a[0], a[1], b[0], b[1], "r") }
  // mandíbula de abajo: cuelga, flaca
  for (let s = -1; s <= 7; s++) { const [x, y] = J(s * 0.9, 3); c.px(x, y, "S"); const [x2, y2] = J(s * 0.9, 4); c.px(x2, y2, "z") }
  for (let s = 1; s <= 6; s += 2) { const [x, y] = J(s * 0.9, 2); c.px(x, y, "t") }
  // cráneo: alargado, con la frente que sobresale
  for (let s = -3; s <= 8; s++) for (let o = -4; o <= 1; o++) { const taper = s > 5 ? (s - 5) * 0.9 : s < -1 ? (-1 - s) * 0.8 : 0; if (o < -4 + taper || o > 1) continue
    const [x, y] = P(s, o); c.px(x, y, o <= -3 ? "s" : o >= 0 ? "z" : "S") }
  for (let s = 1; s <= 7; s += 2) { const [x, y] = P(s, 1); c.px(x, y, "t") }      // dientes de arriba
  const [ex, ey] = P(4, -2); c.px(ex, ey, "k"); c.px(ex + 1, ey, "k"); c.px(ex, ey, "g") // el ojo hundido
  const [vx, vy] = P(0, -3); c.px(vx, vy, "N"); const [hx2, hy2] = P(-3, -2); c.px(hx2, hy2, "z") // una vena, la oreja
}
// cuerpo: torso con lo que queda del uniforme, la chapa y la masa encima
function torso(c, pel, che, w) {
  c.line(R(pel[0]), R(pel[1]), R(che[0]), R(che[1]), "U", w + 2)
  c.line(R(pel[0]), R(pel[1] - 1), R(che[0]), R(che[1] - 1), "u", w)
  // jirones: la piel asoma por los agujeros del uniforme
  for (const t of [0.3, 0.55, 0.8]) { const p = lerp(pel, che, t); c.px(R(p[0]), R(p[1]) + 1, "s"); c.px(R(p[0]) + 1, R(p[1]) + 1, "S") }
  const bp = lerp(pel, che, 0.75); c.px(R(bp[0]), R(bp[1]) + 1, "b") // la chapa
  for (const t of [0.15, 0.45, 0.7, 0.95]) { const p = lerp(pel, che, t); c.px(R(p[0]), R(p[1]) - w / 2 - 1, "U"); c.px(R(p[0]) + 1, R(p[1]) - w / 2, "U") } // los bordes rotos donde reventó
}

// ---- en cuatro patas (de costado): la base de todo, mirando a la derecha ----
// codos y rodillas por arriba del lomo, como una araña; las manos pisan adelante
function cuatro(c, f, frames, opts = {}) {
  const ph = (f / frames) * Math.PI * 2, bob = Math.sin(ph * 2) * 1
  const G = 38, pel = [20, 21 + bob], che = [40, 19 + bob], cuello = [47, 21 + bob]
  const step = (k) => { const p = ph + k; return { dx: Math.cos(p) * 5, up: Math.max(0, Math.sin(p)) * 4 } }
  const a1 = step(0), a2 = step(Math.PI), l1 = step(Math.PI * 0.5), l2 = step(Math.PI * 1.5)
  // lejos
  limb(c, [[che[0] - 2, che[1]], [che[0] + 2, 9 + bob], [che[0] + 10 + a2.dx, G - a2.up]], 1, true); claws(c, [che[0] + 10 + a2.dx, G - a2.up], 0.3, true)
  limb(c, [[pel[0] + 1, pel[1]], [pel[0] - 6, 8 + bob], [pel[0] - 11 + l2.dx, G - l2.up]], 1, true)
  torso(c, pel, che, 5)
  masa(c, 29, 13 + bob, 11, 7, 3)
  // cerca
  limb(c, [[pel[0], pel[1] + 1], [pel[0] - 5, 10 + bob], [pel[0] - 9 + l1.dx, G - l1.up]], 2, false); c.line(R(pel[0] - 11 + l1.dx), G - R(l1.up), R(pel[0] - 7 + l1.dx), G - R(l1.up), "S")
  limb(c, [[che[0], che[1] + 1], [che[0] + 4, 8 + bob], [che[0] + 12 + a1.dx, G - a1.up]], 2, false); claws(c, [che[0] + 12 + a1.dx, G - a1.up], 0.2, false)
  c.line(R(che[0]), R(che[1]), R(cuello[0]), R(cuello[1]), "S", 3)
  cabeza(c, cuello[0] + 1, cuello[1] + 1, 0.35, opts.open ?? (0.25 + 0.1 * Math.sin(ph * 2)))
}
anim("ramirez_cuatro", { w: 66, h: 42, frames: 8, fps: 10, outline: "k" }, (c) => cuatro(c, c.frame, 8))
// en la pared, subiendo (la cabeza para arriba) y en el techo, colgado (panza arriba): la misma corrida girada
anim("ramirez_pared", { w: 66, h: 42, frames: 8, fps: 10, rot: 270, outline: "k" }, (c) => cuatro(c, c.frame, 8))
anim("ramirez_techo", { w: 66, h: 42, frames: 8, fps: 10, flip: "y", outline: "k" }, (c) => cuatro(c, c.frame, 8))

// ---- parado, acechando: muy alto y encorvado, los brazos le llegan a las rodillas ----
anim("ramirez_parado", { w: 46, h: 64, frames: 6, fps: 5, outline: "k" }, (c) => {
  const b = Math.sin(c.phase * Math.PI * 2), G = 62
  const pel = [20, 32], che = [27, 18 + b * 0.5], cue = [33, 19 + b * 0.5]
  limb(c, [[pel[0] - 1, pel[1]], [pel[0] + 4, 44], [pel[0] - 3, 52], [pel[0] - 1, G]], 1, true)       // pierna de atrás (doblada para atrás)
  limb(c, [[che[0] - 1, che[1] + 1], [che[0] + 5, 34], [che[0] + 9, 48 + b]], 1, true); claws(c, [che[0] + 9, 48 + b], 1.4, true)
  torso(c, pel, che, 6)
  masa(c, 22, 14 + b * 0.5, 9, 9, 5)
  limb(c, [[pel[0], pel[1] + 1], [pel[0] + 6, 45], [pel[0] + 1, 53], [pel[0] + 4, G]], 2, false); c.line(pel[0] + 3, G, pel[0] + 8, G, "S")
  limb(c, [[che[0] - 3, che[1] + 3], [che[0] - 1, 36], [che[0] + 5, 50 - b]], 2, false); claws(c, [che[0] + 5, 50 - b], 1.6, false)
  c.line(che[0], R(che[1]), cue[0], R(cue[1]), "S", 3)
  cabeza(c, cue[0] + 1, R(cue[1]) + 1, 0.5, 0.35 + 0.1 * b)
})

// ---- el salto: se tira con los brazos abiertos ----
sprite("ramirez_salto", { w: 70, h: 46, outline: "k" }, (c) => {
  const pel = [18, 26], che = [40, 18], cue = [47, 17]
  limb(c, [[pel[0], pel[1]], [pel[0] - 8, 30], [pel[0] - 16, 40]], 1, true)
  limb(c, [[che[0] - 1, che[1]], [che[0] + 6, 8], [che[0] + 16, 4]], 1, true); claws(c, [che[0] + 16, 4], -0.4, true)
  torso(c, pel, che, 5)
  masa(c, 28, 14, 11, 7, 9)
  limb(c, [[pel[0], pel[1] + 1], [pel[0] - 6, 34], [pel[0] - 14, 43]], 2, false)
  limb(c, [[che[0], che[1] + 1], [che[0] + 8, 26], [che[0] + 19, 24]], 2, false); claws(c, [che[0] + 19, 24], 0.1, false)
  c.line(che[0], che[1], cue[0], cue[1], "S", 3)
  cabeza(c, cue[0] + 1, cue[1] + 1, 0.1, 0.8)
})

// ---- hoja de diseño: las poses en su lugar (piso, pared y techo de un pasillo a oscuras) ----
scene("ramirez_diseno", { w: 330, h: 160, bg: "w" },
  layer("pasillo", rect(0, 0, 330, 12, "x"), rect(0, 12, 330, 2, "W"), rect(0, 148, 330, 12, "x"), rect(0, 146, 330, 2, "W"), rect(270, 14, 60, 132, "x"), rect(268, 14, 2, 132, "W")),
  layer("poses",
    stamp("ramirez_parado", 6, 81, { frame: 0 }),
    stamp("ramirez_cuatro", 58, 103, { frame: 2 }),
    stamp("ramirez_salto", 130, 92),
    stamp("ramirez_techo", 140, 14, { frame: 4 }),
    stamp("ramirez_pared", 224, 52, { frame: 1 })),
  layer("texto", text(4, 3, "RAMIREZ MUTADO", "g"), text(8, 152, "PARADO", "W"), text(70, 152, "EN 4 PATAS", "W"), text(150, 62, "EN EL TECHO", "W"), text(150, 152, "SALTO", "W"), text(278, 152, "PARED", "x"), text(222, 152, "TREPA", "W")),
  glow("g", { r: 4, strength: 0.6 }))
