// Personajes de "Mendoza Invadida" v2: Tomero, el poseído y el Ente.
// Se dibujan con un esqueleto (cadera, rodillas, hombros, codos) y poses por cuadro,
// así todas las animaciones salen del mismo cuerpo. Mira a la derecha; el juego lo espeja.
// Build: node <pxl>/bin/pxl.js build v2/arte/personajes.px.js

pal({
  k: "#0e0d12",                                      // contorno
  // Tomero
  h: "#c9a25e", H: "#8f6c38", y: "#e6c887",          // sombrero de paja
  s: "#d79a72", S: "#a86a4c",                        // piel
  j: "#6d6a43", J: "#4a4930", q: "#8a8656",          // campera de lona
  n: "#3d5577", N: "#2a3a55", m: "#56719a",          // jean
  b: "#4b3324", B: "#2f2017",                        // botas
  p: "#7b5634", P: "#55391f", o: "#9c7246",          // mochila
  r: "#a3333a", R: "#6e2228",                        // pañuelo
  e: "#262326", E: "#4a4650",                        // metal escopeta
  w: "#6b4426",                                      // madera culata
  f: "#ffe9a8", F: "#ff9a3c",                        // fogonazo
  // Poseído
  z: "#8d9a72", Z: "#5f6b4c",                        // piel enferma
  c: "#9b8f78", C: "#6b6252", x: "#b9ad92",          // camisa rota
  t: "#4b4237", T: "#2f2a24",                        // pantalón
  v: "#3f7a3a", V: "#2a5228", u: "#68b25a",          // parra que le crece
  g: "#7dff9a", G: "#2bd16b",                        // ojos / brillo verde
  // Mujer poseída y gordo poseído
  K: "#7a4f63", M: "#4f3242", O: "#9a6f82",          // vestido
  U: "#2a1e17", W: "#4a3527",                        // pelo
  Y: "#c9c3a8", X: "#8f8a70",                        // musculosa manchada
  // Ente
  a: "#3c6b5e", A: "#24443c", l: "#5f9c86", L: "#9ad8bc", // cuerpo
  i: "#e9fff2", I: "#0b1a14",                        // ojo
  d: "#1a2f29",                                      // sombra profunda
})

const D = Math.PI / 180
const P = (x, y, a, len) => [x + Math.sin(a) * len, y + Math.cos(a) * len]
const R = Math.round

// tubo con luz: color medio, borde oscuro abajo/atrás, brillo arriba/adelante
function tube(c, a, b, w, mid, dark, lite) {
  c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), dark, w)
  c.line(R(a[0]) - 0, R(a[1]) - 0, R(b[0]), R(b[1]), mid, Math.max(1, w - 1))
  if (lite && w >= 3) c.line(R(a[0]) + 1, R(a[1]), R(b[0]) + 1, R(b[1]), lite, 1)
}

// ---------------- TOMERO ----------------
// pose: { hy (alto de cadera), lean, legs:[[muslo,rodilla],[muslo,rodilla]], arms:[[hombro,codo],[hombro,codo]], gun, flash, head }
// apoya el pie más bajo en el piso (y = 46): el cuerpo sube y baja según las piernas
function groundHip(ps, base = 30) {
  if (!ps.ground) return base + (ps.hy || 0)
  const ank = ([th, kn]) => base + Math.cos(th) * 8 + Math.cos(th - kn) * 8
  return base + (46 - (ps.lift || 0) - Math.max(ank(ps.legs[0]), ank(ps.legs[1])))
}
// Escopeta apuntada: ángulo en radianes desde la horizontal hacia adelante (positivo = arriba).
// La culata apoya en el hombro; devuelve dónde van las manos y la boca del caño.
function aimGeom(sh, ang) {
  const d = [Math.cos(ang), -Math.sin(ang)], n = [-d[1], d[0]] // n: hacia abajo del caño
  const fx = 1 + 4 * Math.max(0, Math.sin(ang)) ** 2, at = (s, o = 0) => [sh[0] + fx + d[0] * s + n[0] * o, sh[1] + 1 + d[1] * s + n[1] * o]
  return { d, n, at, grip: at(3, 2), fore: at(10, 1.5), muzzle: at(19) }
}
function drawAimedGun(c, G, flash) {
  const L = (s0, s1, o, col, w) => { const a = G.at(s0, o), b = G.at(s1, o); c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), col, w) }
  L(-4, 1, 0.5, "w", 2); L(1, 5, 0, "E", 2); L(5, 18, 0, "e", 1); L(8, 12, 1.4, "w", 1)
  if (flash) { const m = G.at(20); c.rect(R(m[0]) - 1, R(m[1]) - 1, 3, 3, "f"); const m2 = G.at(23); c.px(R(m2[0]), R(m2[1]), "F"); const m3 = G.at(21, 2); c.px(R(m3[0]), R(m3[1]), "F"); const m4 = G.at(21, -2); c.px(R(m4[0]), R(m4[1]), "F") }
}
function tomero(c, ps) {
  const hip = [18 + (ps.hx || 0) + (ps.ox || 0), groundHip(ps) + (ps.oy || 0)]
  const lean = ps.lean || 0
  const neck = P(hip[0], hip[1], Math.PI - lean, 13)
  const sh = P(hip[0], hip[1], Math.PI - lean, 11)
  const leg = (th, kn, back) => {
    const knee = P(hip[0], hip[1], th, 8), ank = P(knee[0], knee[1], th - kn, 8)
    tube(c, hip, knee, 4, back ? "N" : "n", "N", back ? null : "m")
    tube(c, knee, ank, 4, back ? "N" : "n", "N", back ? null : "m")
    // bota
    const ax = R(ank[0]), ay = R(ank[1])
    c.rect(ax - 2, ay - 1, 5, 3, back ? "B" : "b"); c.rect(ax - 1, ay + 1, 6, 2, "B"); if (!back) c.px(ax + 3, ay + 1, "b")
  }
  const arm = (s, e, back) => {
    const el = P(sh[0], sh[1], s, 6), wr = P(el[0], el[1], s + e, 6)
    tube(c, sh, el, 4, back ? "J" : "q", "J", null)
    tube(c, el, wr, 3, back ? "J" : "q", "J", null)
    c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, back ? "S" : "s")
    return wr
  }
  // atrás
  const G = ps.aim !== undefined ? aimGeom(sh, ps.aim) : null
  const armTo = (t, back) => { // brazo que llega a un punto (IK de dos huesos, codo hacia abajo)
    const dx = t[0] - sh[0], dy = t[1] - sh[1], d = Math.min(11.6, Math.hypot(dx, dy)), a0 = Math.atan2(dy, dx), k = Math.acos(d / 12)
    const e1 = [sh[0] + Math.cos(a0 + k) * 6, sh[1] + Math.sin(a0 + k) * 6], e2 = [sh[0] + Math.cos(a0 - k) * 6, sh[1] + Math.sin(a0 - k) * 6]
    const el = e1[1] > e2[1] ? e1 : e2, wr = [el[0] + Math.cos(Math.atan2(t[1] - el[1], t[0] - el[0])) * 6, el[1] + Math.sin(Math.atan2(t[1] - el[1], t[0] - el[0])) * 6]
    tube(c, sh, el, 4, back ? "J" : "q", "J", null); tube(c, el, wr, 3, back ? "J" : "q", "J", null)
    c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, back ? "S" : "s")
  }
  if (G) armTo(G.grip, true)
  else if (!ps.crossFront) arm(ps.arms[1][0], ps.arms[1][1], true)
  leg(ps.legs[1][0], ps.legs[1][1], true)
  if (ps.prone) { // torso y mochila acostados: se dibujan a lo largo del cuerpo
    const ux = (sh[0] - hip[0]) / 11, uy = (sh[1] - hip[1]) / 11, bk = [uy, -ux]
    const Q = (p, a, b) => [R(p[0] + ux * a + bk[0] * b), R(p[1] + uy * a + bk[1] * b)]
    const q1 = Q(hip, -1, 4), q2 = Q(hip, 12, 4), q3 = Q(hip, 12, -3), q4 = Q(hip, -1, -3)
    c.poly([...q1, ...q2, ...q3, ...q4], "j"); c.line(...q1, ...q2, "J"); c.line(...q4, ...q3, "q")
    const m1 = Q(hip, 1, 4), m2 = Q(hip, 11, 4), m3 = Q(hip, 11, 9), m4 = Q(hip, 1, 9)
    c.poly([...m1, ...m2, ...m3, ...m4], "p"); c.line(...m4, ...m3, "o"); c.line(...m1, ...m4, "P")
    const r1 = Q(hip, -2, 4), r2 = Q(hip, -2, 7), r3 = Q(hip, 1, 7), r4 = Q(hip, 1, 4); c.poly([...r1, ...r2, ...r3, ...r4], "P")
    leg(ps.legs[0][0], ps.legs[0][1], false)
  } else {
  // mochila
  const bx = R(sh[0]) - 8, by = R(sh[1]) - 1
  c.rect(bx, by, 6, 11, "p"); c.rect(bx, by, 6, 1, "o"); c.vline(bx, by + 1, 10, "P"); c.rect(bx + 1, by + 4, 4, 1, "P"); c.px(bx + 3, by + 5, "o")
  c.rect(bx - 1, by + 9, 7, 3, "P"); c.hline(bx, by + 9, 5, "o") // bolsa de dormir
  // torso (campera)
  const t0 = [R(hip[0]), R(hip[1])], t1 = [R(sh[0]), R(sh[1])]
  c.poly([t1[0] - 4, t1[1] - 1, t1[0] + 4, t1[1] - 1, t0[0] + 4, t0[1] + 1, t0[0] - 4, t0[1] + 1], "j")
  c.line(t1[0] - 4, t1[1], t0[0] - 4, t0[1], "J")
  c.line(t1[0] + 3, t1[1], t0[0] + 3, t0[1], "q")
  c.line(t1[0] + 1, t1[1] + 1, t0[0] + 1, t0[1] - 1, "J")                 // cierre
  c.hline(t0[0] - 4, t0[1] - 1, 9, "B"); c.px(t0[0] + 1, t0[1] - 1, "h")   // cinturón
  c.px(t1[0] + 2, t1[1] + 4, "J"); c.px(t1[0] + 3, t1[1] + 4, "J")       // bolsillo
  c.line(t1[0] - 3, t1[1], t1[0] - 1, t1[1] + 7, "P")                      // correa mochila
  leg(ps.legs[0][0], ps.legs[0][1], false)
  }
  // cabeza
  const hx = R(neck[0]) + 1, hy = R(neck[1]) - 4 + (ps.head || 0)
  c.rect(hx - 1, hy + 2, 4, 3, "r"); c.px(hx - 2, hy + 4, "R")             // pañuelo
  c.rect(hx - 2, hy - 4, 6, 7, "s"); c.rect(hx - 2, hy - 4, 2, 7, "S"); c.px(hx + 4, hy - 1, "s") // cara y nariz
  c.px(hx + 2, hy - 2, "k"); c.px(hx + 1, hy - 3, "S"); c.hline(hx + 1, hy + 1, 3, "S"); c.px(hx - 1, hy - 1, "S"); c.px(hx - 1, hy, "s"); c.vline(hx - 2, hy - 3, 3, "B")               // ojo, barba
  c.px(hx + 1, hy + 2, "S"); c.px(hx + 3, hy + 2, "S")
  c.rect(hx - 6, hy - 5, 14, 2, "h"); c.hline(hx - 6, hy - 4, 14, "H")       // ala
  c.rect(hx - 3, hy - 9, 8, 4, "h"); c.hline(hx - 3, hy - 9, 8, "y"); c.hline(hx - 3, hy - 6, 8, "R") // copa y cinta
  c.px(hx - 3, hy - 8, "H"); c.px(hx - 3, hy - 7, "H")
  // adelante
  if (ps.crossFront) { const w2 = arm(ps.arms[1][0], ps.arms[1][1], true); if (ps.fist2) c.rect(R(w2[0]) - 1, R(w2[1]) - 2, 4, 4, "S") }
  if (G) { drawAimedGun(c, G, ps.flash); armTo(G.fore, false); return }
  const wr = arm(ps.arms[0][0], ps.arms[0][1], false)
  if (ps.gunHand) { const gx = R(wr[0]), gy = R(wr[1]) - 1; c.hline(gx - 7, gy, 5, "w"); c.hline(gx - 2, gy, 4, "E"); c.hline(gx + 2, gy, 9, "e"); c.hline(gx + 3, gy + 1, 4, "w") }
  if (ps.gun) { // escopeta apoyada en el hombro, apuntando adelante
    const gx = R(sh[0]) - 3, gy = R(sh[1]) + 3 + (ps.gunY || 0)
    c.rect(gx, gy, 5, 3, "w"); c.px(gx, gy + 3, "w")                         // culata
    c.rect(gx + 5, gy, 6, 2, "e"); c.hline(gx + 5, gy, 6, "E")               // cajón
    c.rect(gx + 11, gy, 9, 1, "e"); c.rect(gx + 11 - (ps.pump || 0), gy + 1, 5, 1, "w"); c.px(gx + 16, gy + 1, "e")        // caño y guardamano (corredera)
    if (ps.flash) { const fx = gx + 20, fy = gy; c.rect(fx, fy - 1, 3, 3, "f"); c.px(fx + 3, fy, "F"); c.px(fx + 4, fy, "F"); c.px(fx + 1, fy - 2, "F"); c.px(fx + 1, fy + 2, "F"); if (ps.flash > 1) { c.px(fx + 5, fy - 1, "F"); c.px(fx + 5, fy + 1, "F") } }
  }
  if (ps.fist) c.rect(R(wr[0]) - 1, R(wr[1]) - 2, 4, 4, "s")
}
const T = { w: 44, h: 50, outline: "k" }
// Ciclos de piernas: la rodilla se dobla cuando la pierna VUELVE hacia adelante (talón arriba),
// y queda casi estirada mientras pisa y empuja para atrás. Así el paso avanza y no "rema" hacia atrás.
// fase p: sin(p) = muslo adelante/atrás; cos(p) > 0 = la pierna va hacia adelante (en el aire).
const walkLeg = (p) => [0.05 + 0.42 * Math.sin(p), 0.12 + 0.95 * Math.pow(Math.max(0, Math.cos(p + 0.45)), 1.6)]
const runLeg = (p) => [0.05 + 0.78 * Math.sin(p), 0.22 + 2.1 * Math.pow(Math.max(0, Math.cos(p + 0.55)), 1.3)]
// Correr cuadro a cuadro, calcado del GIF de referencia (16 cuadros = 2 pasos).
// Cada fila: [ángulo del muslo (+ adelante), flexión de rodilla] de UNA pierna; la otra va 8 cuadros corrida.
const RUN16 = [
  [0.75, 0.15], [0.45, 0.45], [0.2, 0.5], [0.0, 0.45], [-0.3, 0.3], [-0.55, 0.25], [-0.7, 0.6], [-0.6, 1.3],
  [-0.45, 1.9], [-0.15, 2.3], [0.3, 2.3], [0.8, 2.0], [1.1, 1.3], [1.05, 0.6], [0.9, 0.25], [0.8, 0.15],
]
const RUN_LIFT = [0, 0, 0, 0, 0, 1, 2, 1, 0, 0, 0, 0, 0, 1, 2, 1] // vuelo: los dos pies en el aire
const armFor = (th, k) => { const n = Math.max(-1, Math.min(1, (th - 0.2) / 0.9)); return [0.1 - 1.35 * n * k, 1.3 + 0.2 * n] } // brazo contrario a la pierna
const runPose16 = (f) => {
  const a = RUN16[f % 16], b = RUN16[(f + 8) % 16]
  return { ground: true, lift: RUN_LIFT[f % 8 + (f >= 8 ? 8 : 0)], lean: 0.36, legs: [a, b], arms: [armFor(b[0], 1), armFor(a[0], 1)], head: 0 }
}
// Caminar: el mismo dibujo, con menos amplitud y sin vuelo.
const walkPose12 = (f) => {
  const g = (i) => { const r = RUN16[Math.round(i * 16 / 12) % 16]; return [0.06 + r[0] * 0.5, 0.1 + r[1] * 0.45] }
  const a = g(f), b = g((f + 6) % 12)
  const arm = (th) => [0.05 - (th - 0.06) * 0.9, 0.35]
  return { ground: true, lean: 0.08, legs: [a, b], arms: [arm(b[0]), arm(a[0])], head: 0 }
}
anim("tomero_quieto", { ...T, frames: 6, fps: 5 }, (c) => {
  const b = Math.sin(c.phase * Math.PI * 2)
  tomero(c, { hy: b > 0.3 ? 0 : 1, legs: [[0.1, 0.05], [-0.12, 0.05]], arms: [[0.12 + b * .03, 0.25], [-0.1, 0.2]], head: b > 0.3 ? 0 : 1 })
})
anim("tomero_camina", { ...T, frames: 12, fps: 14 }, (c) => tomero(c, walkPose12(c.frame)))
anim("tomero_corre", { ...T, frames: 16, fps: 20 }, (c) => tomero(c, runPose16(c.frame)))
// salto: 0 impulso, 1 despegue, 2 subida recogido, 3 cima, 4 caída, 5 aterrizaje
anim("tomero_salta", { ...T, frames: 6, fps: 10, loop: false }, (c) => {
  const P2 = [
    { hy: 5, lean: 0.3, legs: [[0.9, 1.6], [0.5, 1.4]], arms: [[-0.6, 0.6], [-0.9, 0.5]] },
    { hy: -2, lean: 0.15, legs: [[0.3, 0.2], [-0.4, 0.3]], arms: [[2.4, 0.3], [2.1, 0.4]] },
    { hy: -3, lean: 0.1, legs: [[1.3, 2.2], [0.8, 2.0]], arms: [[1.6, 0.9], [1.3, 1.0]] },
    { hy: -3, lean: 0.05, legs: [[1.0, 1.6], [0.3, 1.3]], arms: [[1.2, 0.6], [0.9, 0.7]] },
    { hy: -1, lean: 0.0, legs: [[0.4, 0.4], [-0.2, 0.6]], arms: [[1.9, 0.2], [2.2, 0.2]] },
    { hy: 6, lean: 0.35, legs: [[1.0, 1.8], [0.6, 1.5]], arms: [[0.7, 0.8], [0.4, 0.8]] },
  ][c.frame]
  tomero(c, P2)
})
// combo: jab (brazo de adelante), cruzado (brazo de atrás) y patada frontal
// Pelea a mano: guardia, anticipación, golpe, impacto sostenido y vuelta a la guardia.
const STANCE = [[0.42, 0.35], [-0.42, 0.12]], GUARD = [[0.5, 1.95], [0.75, 1.75]]
anim("tomero_guardia", { ...T, frames: 4, fps: 6 }, (c) => { const b = [0, 1, 1, 0][c.frame]
  tomero(c, { lean: 0.12, hy: 1 + b, legs: STANCE, arms: GUARD, head: b }) })
anim("tomero_jab", { ...T, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.1, 0.06, 0.2, 0.22, 0.12][f], hx: [0, -1, 2, 3, 1][f], hy: 1, legs: STANCE,
    arms: [[[0.5, 1.95], [0.35, 2.2], [1.4, 0.35], [1.55, 0.05], [0.9, 1.2]][f], GUARD[1]], fist: f === 2 || f === 3 }) })
anim("tomero_gancho", { ...T, frames: 6, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.3, 0.22, 0.02, -0.05, 0.1][f], hx: [0, 0, 2, 4, 4, 1][f], hy: [1, 4, 3, 0, 0, 1][f], legs: [[0.45, [0.35, 0.9, 0.7, 0.3, 0.3, 0.35][f]], [-0.45, [0.12, 0.6, 0.4, 0.1, 0.1, 0.12][f]]],
    arms: [[0.55, 1.9], [[0.75, 1.75], [0.15, 1.9], [0.7, 1.95], [1.7, 1.25], [2.0, 1.0], [0.9, 1.6]][f]], crossFront: f >= 2 && f <= 4, fist2: f === 3 || f === 4 }) })
anim("tomero_patada", { ...T, frames: 7, fps: 16, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.05, -0.12, -0.32, -0.34, -0.15, 0.08][f], hx: [0, 0, -1, -2, -2, -1, 0][f], hy: [1, 0, 0, 0, 0, 0, 1][f],
    legs: [[[0.45, 0.35], [1.25, 2.3], [1.45, 1.7], [1.68, 0.1], [1.7, 0.0], [1.3, 2.0], [0.45, 0.4]][f], [-0.2, 0.08]],
    arms: [[[0.5, 1.95], [0.6, 1.8], [0.2, 1.6], [-0.4, 1.3], [-0.45, 1.3], [0.2, 1.7], [0.5, 1.95]][f], [[0.75, 1.75], [0.9, 1.5], [1.2, 1.2], [1.4, 0.9], [1.4, 0.9], [1.0, 1.4], [0.75, 1.75]][f]] }) })
// escopeta: apunta, dispara, retroceso, corredera atrás, corredera adelante, firme
anim("tomero_escopeta", { ...T, frames: 6, fps: 12, loop: false }, (c) => {
  const f = c.frame
  tomero(c, { lean: [0.05, -0.08, -0.14, -0.04, 0.02, 0.05][f], hx: [0, -1, -2, -1, 0, 0][f], legs: [[0.3, 0.2], [-0.3, 0.1]],
    arms: [[[1.35, 0.25], [1.4, 0.2], [1.5, 0.1], [1.25, 0.55], [1.35, 0.25], [1.35, 0.25]][f], [1.1, 0.7]], gun: true, gunY: [0, -1, -2, -1, 0, 0][f], flash: [0, 2, 1, 0, 0, 0][f], pump: [0, 0, 0, 3, 0, 0][f], hy: 1 })
})
anim("tomero_golpeado", { ...T, frames: 3, fps: 10 }, (c) => {
  const f = c.frame
  tomero(c, { lean: [-0.2, -0.4, -0.3][f], hx: [-1, -3, -2][f], legs: [[0.4, 0.5], [-0.2, 0.3]], arms: [[-0.9, 0.4], [-1.2, 0.3]], hy: 2, head: 1 })
})
anim("tomero_agachado", { ...T, frames: 1 }, (c) => {
  tomero(c, { lean: 0.35, legs: [[1.4, 2.4], [0.9, 2.2]], arms: [[0.6, 0.8], [0.3, 0.9]], hy: 8 })
})
anim("tomero_cae", { ...T, frames: 5, fps: 8, loop: false }, (c) => {
  const f = c.frame
  tomero(c, { lean: [-0.4, -0.8, -1.2, -1.45, -1.5][f], hx: [-1, -3, -5, -6, -6][f], hy: [2, 6, 11, 15, 16][f], legs: [[0.6, 0.6], [0.3, 0.4]].map(([a, b]) => [a + f * 0.25, b]), arms: [[-1.4 - f * .3, 0.2], [-1.8 - f * .3, 0.2]], head: f > 2 ? 2 : 1 })
})

// ---------------- APUNTAR Y CUERPO A TIERRA ----------------
// Lienzo más grande (60x56) para que entre el caño apuntando arriba o adelante.
// La cadera queda en el mismo lugar relativo al centro que en los cuadros de 44x50.
const TW = { w: 60, h: 56, outline: "k" }, OX = 8, OY = 6
const AIM_STAND = [-0.45, -0.2, 0, 0.3, 0.6, 0.9, 1.2, 1.5]
const AIM_CROUCH = [-0.2, 0, 0.3, 0.6, 0.9, 1.2, 1.5]
const AIM_PRONE = [0, 0.18]
const standAim = (a) => ({ ox: OX, oy: OY, hy: 1, lean: 0.12 - 0.1 * a, legs: [[0.4, 0.3], [-0.4, 0.1]], aim: a, head: a > 0.8 ? -1 : 0 })
const crouchAim = (a) => ({ ox: OX, oy: OY, hy: 6, lean: 0.15 - 0.1 * a, legs: [[1.3, 1.3], [0.0, 1.57]], aim: a })
const proneP = (a, f = 0) => {
  const k = [0, 1, 2, 1, 0, -1][f % 6] // reptar: una rodilla sube y la otra baja
  return { ox: OX - 3, oy: OY, hy: 13, lean: 1.5, prone: true, hx: Math.abs(k) > 1 ? 1 : 0, legs: [[-1.5 + 0.12 * k, -0.25 * Math.max(0, k)], [-1.5 - 0.12 * k, -0.25 * Math.max(0, -k)]], aim: a, head: -1 }
}
AIM_STAND.forEach((a, i) => anim("tomero_apunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...standAim(a), flash: c.frame })))
AIM_CROUCH.forEach((a, i) => anim("tomero_agapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...crouchAim(a), flash: c.frame })))
AIM_PRONE.forEach((a, i) => anim("tomero_tierrapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...proneP(a), flash: c.frame })))
// reptar: codo y rodilla del mismo lado avanzan juntos, después el otro lado; el cuerpo se arrastra
anim("tomero_repta", { ...TW, frames: 8, fps: 9 }, (c) => {
  const f = c.frame, ph = f / 8 * Math.PI * 2, k = Math.sin(ph), k2 = Math.sin(ph + Math.PI)
  const thA = -1.55 + 0.55 * Math.max(0, k), thB = -1.55 + 0.55 * Math.max(0, k2) // la rodilla sube hacia adelante
  const arm = (q) => q > 0 ? [1.25 + 0.35 * q, 0.2 + 0.3 * (1 - q)] : [0.55 - 0.25 * q, 1.2 + 0.2 * q] // estira y apoya / tira para atrás
  tomero(c, { ox: OX - 3, oy: OY, hy: 13, lean: 1.5 - 0.04 * Math.abs(k), prone: true, hx: Math.round(-k * 0.8),
    legs: [[thA, thA + 1.72], [thB, thB + 1.72]], arms: [arm(k2), arm(k)], gunHand: true, head: -1 + (Math.abs(k) > .7 ? 1 : 0) })
})
anim("tomero_tierra", { ...TW, frames: 4, fps: 12, loop: false }, (c) => { // de parado a cuerpo a tierra
  const f = c.frame
  if (f === 3) return tomero(c, proneP(0.05))
  tomero(c, [
    { ox: OX, oy: OY, lean: 0.5, legs: [[1.4, 2.3], [0.6, 2.0]], arms: [[1.2, 0.5], [1.0, 0.6]], hy: 8 },
    { ox: OX, oy: OY, lean: 0.9, legs: [[0.5, 1.9], [-0.2, 1.6]], arms: [[1.9, 0.3], [1.7, 0.4]], hy: 9 },
    { ox: OX - 2, oy: OY, lean: 1.25, prone: true, legs: [[-0.7, 1.2], [-1.1, 0.6]], arms: [[2.3, 0.6], [2.1, 0.7]], hy: 12, head: -1 },
  ][f])
})
// boca del caño de cada cuadro de apuntar, en píxeles del cuadro (con el borde de 1 px): el juego tira la bala desde ahí
{
  const out = {}
  const geo = (ps) => { const hipX = 18 + (ps.hx || 0) + (ps.ox || 0), hipY = groundHip(ps) + (ps.oy || 0), lean = ps.lean || 0
    const sh = P(hipX, hipY, Math.PI - lean, 11); const m = aimGeom(sh, ps.aim).muzzle; return [Math.round(m[0]) + 1, Math.round(m[1]) + 1] }
  AIM_STAND.forEach((a, i) => out["tomero_apunta" + i] = geo(standAim(a)))
  AIM_CROUCH.forEach((a, i) => out["tomero_agapunta" + i] = geo(crouchAim(a)))
  AIM_PRONE.forEach((a, i) => out["tomero_tierrapunta" + i] = geo(proneP(a)))
  console.log("MUZZLE " + JSON.stringify(out))
}

// ---------------- POSEÍDOS: viñatero, mujer y gordo ----------------
// Un mismo esqueleto con tres cuerpos. Puede perder la cabeza o las piernas (disparos a la cabeza o a las piernas).
const TYPES = {
  poseido: { wB: 4, wF: 3, legW: 4, armW: 3, shirt: ["c", "C", "x"], pants: ["t", "T"], head: "boina", hole: true },
  mujer:   { wB: 3, wF: 3, legW: 3, armW: 2, shirt: ["K", "M", "O"], pants: ["z", "Z"], head: "pelo", skirt: true },
  gordo:   { wB: 5, wF: 6, legW: 5, armW: 4, shirt: ["Y", "X", "x"], pants: ["t", "T"], head: "pelado", belly: true },
}
function poseido(c, ps, K = TYPES.poseido) {
  const hip = [18 + (ps.hx || 0) + (ps.ox || 0), groundHip(ps)], lean = ps.lean ?? 0.35
  const sh = P(hip[0], hip[1], Math.PI - lean, 11), neck = P(hip[0], hip[1], Math.PI - lean, 12)
  const ux = (sh[0] - hip[0]) / 11, uy = (sh[1] - hip[1]) / 11, bk = [uy, -ux]
  const Q = (p, a, b) => [R(p[0] + ux * a + bk[0] * b), R(p[1] + uy * a + bk[1] * b)]
  const stump = (p) => { c.rect(R(p[0]) - 1, R(p[1]) - 1, 3, 3, "V"); c.px(R(p[0]), R(p[1]), "G") }
  const leg = (th, kn, back, gone) => {
    if (gone) { const k2 = P(hip[0], hip[1], th, 3); tube(c, hip, k2, K.legW, back ? K.pants[1] : K.pants[0], K.pants[1], null); stump(k2); return }
    const knee = P(hip[0], hip[1], th, 8), ank = P(knee[0], knee[1], th - kn, 8)
    tube(c, hip, knee, K.legW, back ? K.pants[1] : K.pants[0], K.pants[1], null); tube(c, knee, ank, Math.max(2, K.legW - 1), back ? "Z" : K.skirt ? "z" : K.pants[0], "Z", null)
    const ax = R(ank[0]), ay = R(ank[1]); c.rect(ax - 1, ay, 4, 2, back ? "Z" : "z"); c.px(ax + 3, ay + 1, "Z") // descalzo
  }
  const arm = (s, e, back) => {
    const el = P(sh[0], sh[1], s, 6), wr = P(el[0], el[1], s + e, 7)
    tube(c, sh, el, K.armW, back ? K.shirt[1] : K.shirt[0], K.shirt[1], null); tube(c, el, wr, Math.max(2, K.armW - 1), back ? "Z" : "z", "Z", back ? null : "x")
    c.px(R(wr[0]) + 1, R(wr[1]) + 1, "Z"); c.px(R(wr[0]) + 2, R(wr[1]) + 2, "Z")       // dedos largos
    if (!back) { c.line(R(el[0]), R(el[1]), R(el[0]) - 2, R(el[1]) + 4, "v"); c.px(R(el[0]) - 2, R(el[1]) + 5, "u") } // zarcillo de parra
  }
  if (K.head === "pelo" && !ps.noHead) { const hx = R(neck[0]) + 2, hy = R(neck[1]) - 3 + (ps.head || 0); c.rect(hx - 5, hy - 4, 5, 11, "U"); c.px(hx - 6, hy + 5, "U"); c.px(hx - 5, hy + 7, "U") } // pelo largo atrás
  arm(ps.arms[1][0], ps.arms[1][1], true); leg(ps.legs[1][0], ps.legs[1][1], true, ps.noLegB)
  // torso
  const q1 = Q(hip, -1, K.wB), q2 = Q(hip, 11, K.wB), q3 = Q(hip, 11, -K.wF + (K.belly ? 2 : 0)), q4 = Q(hip, -1, -K.wF)
  c.poly([...q1, ...q2, ...q3, ...q4], K.shirt[0]); c.line(...q1, ...q2, K.shirt[1]); c.line(...Q(hip, 0, -K.wF + 1), ...Q(hip, 10, -K.wF + 1 + (K.belly ? 2 : 0)), K.shirt[2])
  if (K.belly) { const bc = Q(hip, 4, -K.wF + 1); c.ellipse(bc[0], bc[1], 3, 3, K.shirt[0]); c.px(bc[0] + R(-bk[0] * 2), bc[1] + R(-bk[1] * 2), "z"); const b2 = Q(hip, 2, -K.wF - 1); c.px(b2[0], b2[1], "z") } // panza que asoma
  if (K.hole) { const hp = Q(hip, 5, 0); c.rect(hp[0] - 1, hp[1] - 1, 3, 3, "z"); c.px(hp[0], hp[1], "Z") }
  if (K.skirt) { const s1 = Q(hip, 1, K.wB + 1), s2 = Q(hip, 1, -K.wF - 1), s3 = Q(hip, -8, -K.wF - 3), s4 = Q(hip, -8, K.wB + 2); c.poly([...s1, ...s2, ...s3, ...s4], "K"); c.line(...s4, ...s3, "M"); c.line(...s1, ...s4, "M") }
  else c.line(...Q(hip, 0, K.wB), ...Q(hip, 0, -K.wF), "T")
  // parra creciendo de la espalda
  for (const [d, l] of [[2, 6], [5, 5], [8, 4]]) { const p0 = Q(sh, -d, K.wB), x1 = R(p0[0] + bk[0] * l + ux * l / 2), y1 = R(p0[1] + bk[1] * l + uy * l / 2); c.line(p0[0], p0[1], x1, y1, "V"); c.px(x1, y1 - 1, "v"); c.px(x1 + 1, y1 - 1, "u") }
  leg(ps.legs[0][0], ps.legs[0][1], false, ps.noLegF)
  if (ps.noHead) { // cuello cortado que chorrea savia verde
    stump(neck); for (const [dx, dy] of ps.spray || []) c.px(R(neck[0]) + dx, R(neck[1]) + dy, dy < -3 ? "g" : "G")
  } else {
    const hx = R(neck[0]) + 2, hy = R(neck[1]) - 3 + (ps.head || 0)
    const sk = K.head === "pelado" ? 1 : 0
    c.rect(hx - 2 - sk, hy - 4, 6 + sk, 7 + sk, "z"); c.rect(hx - 2 - sk, hy - 4, 2, 7 + sk, "Z"); c.px(hx + 4, hy - 1, "z")
    c.px(hx + 2, hy - 2, "g"); c.px(hx + 3, hy - 2, "G"); c.hline(hx + 1, hy + 1, 3, "k"); c.px(hx + 2, hy + 2, "k") // ojo verde, boca
    c.line(hx - 2, hy - 1, hx - 2, hy + 2, "v")                                           // vena de parra en la cara
    if (K.head === "boina") { c.rect(hx - 3, hy - 6, 7, 2, "T"); c.hline(hx - 3, hy - 4, 8, "T"); c.px(hx + 4, hy - 5, "T") }
    if (K.head === "pelo") { c.rect(hx - 3, hy - 6, 8, 3, "U"); c.hline(hx - 3, hy - 6, 6, "W"); c.px(hx + 4, hy - 4, "U") }
    if (K.head === "pelado") { c.hline(hx - 2, hy - 5, 6, "Z"); c.px(hx + 1, hy - 4, "V"); c.px(hx - 1, hy + 3, "Z"); c.px(hx, hy + 3, "Z") } // calva y papada
  }
  arm(ps.arms[0][0], ps.arms[0][1], false)
}
const Z = { w: 44, h: 50, outline: "k" }
const ZW = { w: 56, h: 50, outline: "k" }, ZO = 6 // cuadros anchos para caídas y reptar (misma cadera relativa al centro)
const lerp = (a, b, t) => a + (b - a) * t
for (const [pre, K] of Object.entries(TYPES)) {
  const sp = K.belly ? 0.8 : K.skirt ? 1.15 : 1   // la mujer se mueve más rápido, el gordo más pesado
  const draw = (c, ps) => poseido(c, ps, K)
  anim(pre + "_camina", { ...Z, frames: 8, fps: 8 }, (c) => {
    const ph = c.phase * Math.PI * 2, sn = Math.sin(ph)
    const leg = (p) => [0.05 + 0.33 * sp * Math.sin(p), 0.2 + 0.7 * Math.pow(Math.max(0, Math.cos(p + 0.45)), 1.6)]
    const lb = leg(ph + Math.PI); lb[1] *= 0.5; // arrastra una pierna
    draw(c, { ground: true, lean: (K.belly ? 0.25 : 0.4) + 0.08 * sn, legs: [leg(ph), lb], arms: [[1.1 + 0.18 * sn, 0.3], [0.9 - 0.18 * sn, 0.4]], head: sn > 0 ? 1 : 0, hx: K.belly ? R(sn) : 0 })
  })
  anim(pre + "_quieto", { ...Z, frames: 4, fps: 4 }, (c) => {
    const sn = Math.sin(c.phase * Math.PI * 2)
    draw(c, { lean: 0.45 + 0.05 * sn, legs: [[0.15, 0.2], [-0.15, 0.25]], arms: [[0.3 + 0.1 * sn, 0.2], [0.1, 0.2]], head: sn > 0 ? 1 : 0, hy: 1 })
  })
  anim(pre + "_ataca", { ...Z, frames: 5, fps: 10, loop: false }, (c) => {
    const f = c.frame
    draw(c, { lean: [0.1, 0.05, 0.55, 0.7, 0.45][f], hx: [0, -1, 3, 5, 2][f], legs: [[0.3, 0.3], [-0.45, 0.2]], arms: [[[2.4, 0.4], [2.7, 0.2], [1.5, -0.1], [1.3, 0.2], [1.2, 0.3]][f], [[2.2, 0.4], [2.5, 0.3], [1.4, 0.1], [1.2, 0.3], [1.1, 0.3]][f]], hy: [1, 0, 1, 2, 1][f], head: f === 3 ? 2 : 0 })
  })
  anim(pre + "_golpeado", { ...Z, frames: 2, fps: 8 }, (c) => {
    draw(c, { lean: [-0.1, -0.25][c.frame], hx: [-1, -3][c.frame], legs: [[0.4, 0.5], [-0.1, 0.3]], arms: [[-0.6, 0.3], [-0.9, 0.2]], hy: 1, head: 1 })
  })
  // muerte a golpes: cae de espaldas
  anim(pre + "_cae", { ...ZW, frames: 5, fps: 9, loop: false }, (c) => {
    const f = c.frame
    draw(c, { ox: ZO, lean: [-0.3, -0.7, -1.1, -1.4, -1.5][f], hx: [-1, -2, -3, -3, -3][f], hy: [2, 6, 11, 15, 16][f], legs: [[0.6 + f * .2, 0.5], [0.3 + f * .2, 0.4]], arms: [[-1.5 - f * .3, 0.3], [-1.9 - f * .3, 0.2]], head: 2 })
  })
  // tiro en el pecho: sale volando para atrás
  anim(pre + "_vuela", { ...ZW, frames: 6, fps: 12, loop: false }, (c) => {
    const f = c.frame
    draw(c, { ox: ZO, lean: [-0.45, -0.85, -1.2, -1.45, -1.55, -1.55][f], hy: [0, -3, 2, 10, 14, 16][f], hx: [0, 0, 0, 1, 1, 1][f],
      legs: ((L) => [L, [L[0] - 0.4, L[1] + 0.3]])([[0.7, 0.4], [1.0, 0.6], [1.3, 0.4], [1.5, 0.5], [1.65, 0.3], [1.6, 0.2]][f]),
      arms: [[1.7 - f * .5, 0.3], [1.4 - f * .5, 0.4]], head: 2 })
  })
  // tiro en la cabeza: la cabeza revienta, se tambalea y cae de boca
  anim(pre + "_sincabeza", { ...ZW, frames: 7, fps: 10, loop: false }, (c) => {
    const f = c.frame
    const spray = [[[0, -3], [1, -5], [-1, -6], [2, -8], [0, -9]], [[1, -3], [0, -5], [2, -6], [-1, -7]], [[1, -2], [2, -4]], [[1, -2]], [], [], []][f]
    draw(c, { ox: ZO, noHead: true, spray, lean: [0.2, -0.15, 0.1, 0.35, 0.8, 1.25, 1.5][f], hy: [0, 0, 3, 8, 12, 15, 16][f], hx: [0, -1, -1, 0, 1, 2, 2][f],
      legs: [[[0.3, 0.3], [-0.3, 0.2]], [[0.1, 0.2], [-0.4, 0.3]], [[0.5, 1.0], [-0.1, 0.9]], [[1.1, 2.1], [0.8, 2.0]], [[0.7, 1.6], [0.4, 1.4]], [[-0.4, 0.6], [-0.6, 0.4]], [[-1.2, 0.2], [-1.4, 0.1]]][f],
      arms: [[[2.4, 0.3], [2.1, 0.4]], [[2.8, 0.2], [2.5, 0.3]], [[1.2, 0.5], [0.9, 0.6]], [[0.6, 0.4], [0.3, 0.5]], [[1.3, 0.3], [1.0, 0.3]], [[1.6, 0.2], [1.4, 0.3]], [[1.7, 0.1], [1.5, 0.1]]][f] })
  })
  // sin una pierna: avanza a los saltos, inclinado
  const hopY = [0, -2, -3, -2, 0, 1, 2, 1]
  anim(pre + "_cojo_camina", { ...Z, frames: 8, fps: 8 }, (c) => {
    const f = c.frame, sn = Math.sin(c.phase * Math.PI * 2), lf = [0.15 + 0.15 * sn, 0.3 + 0.3 * Math.max(0, -sn)]
    draw(c, { ground: true, lift: -hopY[f] > 0 ? -hopY[f] : 0, noLegB: true, lean: 0.65 + 0.1 * sn, legs: [lf, lf], arms: [[1.3 + 0.3 * sn, 0.2], [0.6 - 0.3 * sn, 0.5]], head: f % 4 === 0 ? 1 : 0 })
  })
  anim(pre + "_cojo_ataca", { ...Z, frames: 4, fps: 10, loop: false }, (c) => {
    const f = c.frame
    draw(c, { noLegB: true, lean: [0.4, 0.3, 0.8, 0.6][f], hx: [0, -1, 4, 2][f], hy: [2, 1, 3, 2][f], legs: [[0.2, 0.3], [0.2, 0.3]], arms: [[[2.4, 0.3], [2.6, 0.2], [1.4, 0], [1.3, 0.2]][f], [[2.1, 0.4], [2.4, 0.3], [1.3, 0.1], [1.1, 0.3]][f]], head: f === 2 ? 2 : 0 })
  })
  // sin piernas: se arrastra con los brazos
  const crawl = (f, extra = {}) => { const k = Math.sin(f / 6 * Math.PI * 2), arm = (q) => q > 0 ? [1.5, 0.3 - 0.2 * q] : [0.7 - 0.3 * q, 1.1]
    return { ox: ZO, hx: -6 + R(k), hy: 13, lean: 1.42, noLegF: true, noLegB: true, legs: [[-1.5, 0], [-1.6, 0]], arms: [arm(k), arm(-k)], head: -1, ...extra } }
  anim(pre + "_repta", { ...ZW, frames: 6, fps: 7 }, (c) => draw(c, crawl(c.frame)))
  anim(pre + "_repta_ataca", { ...ZW, frames: 3, fps: 9, loop: false }, (c) => draw(c, crawl(0, { lean: [1.3, 1.1, 1.35][c.frame], hx: [-6, -3, -5][c.frame], arms: [[[2.0, 0.2], [2.2, 0.1]], [[1.6, 0], [1.7, 0]], [[1.2, 0.3], [1.3, 0.3]]][c.frame], head: -2 })))
  anim(pre + "_repta_cae", { ...ZW, frames: 3, fps: 8, loop: false }, (c) => draw(c, crawl(0, { lean: [1.45, 1.55, 1.57][c.frame], hy: [13, 14, 15][c.frame], arms: [[[0.9, 0.5], [0.6, 0.6]], [[1.4, 0.1], [1.2, 0.2]], [[1.55, 0], [1.5, 0]]][c.frame], head: [0, 1, 2][c.frame] })))
  // la pierna que vuela (4 giros)
  anim(pre + "_pierna", { w: 18, h: 18, frames: 4, fps: 12, outline: "k" }, (c) => {
    const a = c.frame * Math.PI / 2 + 0.4, p0 = [9 - Math.sin(a) * 7, 9 - Math.cos(a) * 7], p1 = [9, 9], p2 = [9 + Math.sin(a + 0.3) * 7, 9 + Math.cos(a + 0.3) * 7]
    tube(c, p0, p1, K.legW, K.pants[0], K.pants[1], null); tube(c, p1, p2, Math.max(2, K.legW - 1), K.skirt ? "z" : K.pants[0], "Z", null)
    c.rect(R(p2[0]) - 1, R(p2[1]) - 1, 3, 3, "z"); c.rect(R(p0[0]) - 1, R(p0[1]) - 1, 3, 3, "V"); c.px(R(p0[0]), R(p0[1]), "G")
  })
}

// ---------------- EL ENTE ----------------
// alto, flaco, cuerpo verde translúcido, un solo ojo enorme y tentáculos en vez de piernas.
function ente(c, ph, atk) {
  const cx = 32, by = 60, k = Math.sin(ph), k2 = Math.cos(ph)
  // tentáculos (piernas)
  for (let i = 0; i < 5; i++) {
    let x = cx - 8 + i * 4, y = 42
    for (let s = 0; s < 18; s++) {
      const nx = x + Math.sin(ph + i * 1.3 + s * .35) * .9 + (i - 2) * .35, ny = y + 1
      c.line(R(x), R(y), R(nx), R(ny), s > 12 ? "A" : i % 2 ? "a" : "A", s < 8 ? 3 : 2); x = nx; y = ny
    }
  }
  // torso: gota alargada
  const top = 8 + R(k)
  c.ellipse(cx, 30 + R(k * .5), 11, 15, "a")
  c.ellipse(cx + 2, 28 + R(k * .5), 7, 11, "l")
  c.ellipse(cx + 4, 24 + R(k * .5), 2, 4, "L")
  // costillas / venas
  for (let r = 0; r < 4; r++) c.line(cx - 8, 30 + r * 4, cx + 1, 28 + r * 4, "A")
  // brazos largos
  const arm = (side, back) => {
    const sx = cx + side * 9, sy = 22
    const a1 = atk ? (side > 0 ? -1.7 + atk * .4 : 2.6) : side * .25 + k * .1
    const el = P(sx, sy, a1 + (side > 0 ? .3 : -.3), 11), wr = P(el[0], el[1], a1 + (atk ? .6 : .15), 12)
    tube(c, [sx, sy], el, 3, back ? "A" : "a", "d", null); tube(c, el, wr, 2, back ? "A" : "l", "d", null)
    for (let f = -1; f <= 1; f++) c.line(R(wr[0]), R(wr[1]), R(wr[0] + f * 2 + (side > 0 ? 2 : -2)), R(wr[1]) + 4, back ? "A" : "L")
  }
  arm(-1, true)
  // cabeza = ojo
  const ex = cx + 2, ey = top + 6
  c.circ(ex, ey, 9, "a"); c.circ(ex, ey, 7, "i"); c.circ(ex + 2 + (atk ? 1 : 0), ey, 4, "g"); c.circ(ex + 2 + (atk ? 1 : 0), ey, 2, "I"); c.px(ex - 2, ey - 3, "i")
  c.ring(ex, ey, 7, "G")
  for (const [a0, l] of [[2.4, 4], [3.6, 3], [0.9, 3], [4.6, 4]]) c.line(R(ex + Math.cos(a0) * 7), R(ey + Math.sin(a0) * 7), R(ex + Math.cos(a0) * (7 - l)), R(ey + Math.sin(a0) * (7 - l) + 1), "r")
  const my = ey + 12; c.rect(ex - 3, my, 8, 4, "I"); for (let tx = ex - 3; tx < ex + 5; tx += 2) { c.px(tx, my, "i"); c.px(tx + 1, my + 3, "i") }
  for (let i = 0; i < 6; i++) { const an = -2.6 + i * .3; c.line(R(ex + Math.cos(an) * 9), R(ey + Math.sin(an) * 9), R(ex + Math.cos(an) * 13), R(ey + Math.sin(an) * 13 + k2), "A") } // púas
  if (atk === 2) { c.circ(ex + 12, ey, 3, "g"); c.circ(ex + 12, ey, 1, "i") }
  arm(1, false)
}
anim("ente_quieto", { w: 64, h: 64, frames: 6, fps: 6, outline: "k" }, (c) => ente(c, c.phase * Math.PI * 2, 0))
anim("ente_ataca", { w: 64, h: 64, frames: 3, fps: 6, loop: false, outline: "k" }, (c) => ente(c, c.frame, c.frame))

sheet("personajes", ["tomero_*", "poseido_*", "mujer_*", "gordo_*", "ente_*"], { pad: 1 })
