// Ramírez mutado (Cap. 3): otra mutación, la que trepa. Diseño aprobado por Cris (prototypes/ramirez-mutado).
// Anda en cuatro patas con codos y rodillas por arriba del lomo, trepa por las paredes y camina por el techo.
// Le reventó el uniforme y le creció en la espalda una masa de carne con ojitos verdes; al morir le explota.
// Todo mira a la derecha; el juego da vuelta los cuadros. Tiene paleta propia, así que va en su hoja aparte:
// node pxl.js build arte/mutado.px.js y copiar arte/out/mutado.png/.json a arte/.
pal({
  k: "#0e0d12",
  s: "#a3ab94", S: "#6f7865", z: "#454c40",
  u: "#34456e", U: "#222c48", b: "#d9b24c",
  m: "#c8726c", M: "#8a3b46", n: "#eba79b", N: "#5e2431",
  g: "#7dffa6", G: "#2fae5a", v: "#3e6b3a",
  t: "#eae2cb", r: "#4a0f1c", c: "#dcd3bb",
  y: "#b0283a", Y: "#6e1020",
})
ramps("kzSs", "kNMmn", "kUu", "kGg", "kYy")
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


// ---- en cuatro patas, la base: lo usan el piso, la pared (girado) y el techo (dado vuelta) ----
// gait: cuatro patas con fases corridas (como una araña o un perro flaco); sw: estira el cuerpo en el impulso
function cuatro(c, f, frames, opts = {}) {
  const ph = (f / frames) * Math.PI * 2, bob = Math.sin(ph * 2) * 1.2, ox = opts.ox || 0, oy = opts.oy || 0
  const G = 38 + oy, cb = opts.cuerpo ? opts.cuerpo(ph) : null // trepando, la cadera y el pecho se mueven cada uno con sus patas
  const pel = cb ? [20 + ox + cb.px, 21 + oy + cb.py] : [20 + ox, 21 + bob + oy], che = cb ? [40 + ox + cb.cx, 19 + oy + cb.cy] : [40 + ox, 19 + bob + oy - (opts.alza || 0)]
  const cue = cb ? [che[0] + 7, che[1] + 2 + cb.hy] : [47 + ox, 21 + bob + oy - (opts.alza || 0)]
  const st = opts.pata ? (k) => opts.pata(ph + k) : (k) => { const p = ph + k; return { dx: Math.cos(p) * (opts.paso ?? 5), up: Math.max(0, Math.sin(p)) * 4 } }
  const a1 = st(0), a2 = st(Math.PI), l1 = st(Math.PI * 0.5), l2 = st(Math.PI * 1.5)
  if (!opts.sinLejos) limb(c, [[che[0] - 2, che[1]], [che[0] + 2, che[1] - 10], [che[0] + 10 + a2.dx, G - a2.up]], 1, true); if (!opts.sinLejos) claws(c, [che[0] + 10 + a2.dx, G - a2.up], 0.3, true)
  limb(c, [[pel[0] + 1, pel[1]], [pel[0] - 6, pel[1] - 13], [pel[0] - 11 + l2.dx, G - l2.up]], 1, true)
  torso(c, pel, che, 5)
  const k = opts.hincha || 1; masa(c, 29 + ox + (opts.mx || 0), 13 + bob + oy + (opts.my || 0) - (k - 1) * 4, 11 * k, 7 * k, opts.seed || 3)
  limb(c, [[pel[0], pel[1] + 1], [pel[0] - 5, pel[1] - 11], [pel[0] - 9 + l1.dx, G - l1.up]], 2, false); c.line(R(pel[0] - 11 + l1.dx), R(G - l1.up), R(pel[0] - 7 + l1.dx), R(G - l1.up), "S")
  if (opts.brazo) opts.brazo(c, che, G)
  else { limb(c, [[che[0], che[1] + 1], [che[0] + 4, che[1] - 11], [che[0] + 12 + a1.dx, G - a1.up]], 2, false); claws(c, [che[0] + 12 + a1.dx, G - a1.up], 0.2, false) }
  c.line(R(che[0]), R(che[1]), R(cue[0]), R(cue[1]), "S", 3)
  cabeza(c, cue[0] + 1, cue[1] + 1, opts.ang ?? 0.35, opts.open ?? (0.25 + 0.12 * Math.sin(ph * 2)))
}
const MW = { w: 66, h: 42, outline: "k" }
anim("mutado_corre", { ...MW, frames: 16, fps: 22 }, (c) => cuatro(c, c.frame, 16))
// trepando por la pared (2ª vuelta de Cris: muchos más cuadros). Marcha de araña: cada pata se queda clavada en la pared
// el 70 % del ciclo (va para atrás mientras el cuerpo avanza) y en el resto se despega, se recoge y se estira para clavarse
// más adelante. Orden: atrás izq., adelante izq., atrás der., adelante der. La cadera y el pecho suben y bajan cada uno con
// sus patas, el lomo se arquea al estirarse, la masa se sacude y la cabeza busca. 32 cuadros.
const TREPA = { paso: 13, duty: 0.7, alto: 6 }
const pataTrepa = (p) => { const u = ((p / (Math.PI * 2)) % 1 + 1) % 1, D = TREPA.duty, S = TREPA.paso
  if (u < D) return { dx: S / 2 - S * u / D, up: 0 }
  const v = (u - D) / (1 - D), e = v * v * (3 - 2 * v); return { dx: -S / 2 + S * e, up: Math.sin(Math.PI * v) * TREPA.alto + (v < .3 ? 1 : 0) } }
const cuerpoTrepa = (ph) => ({ px: Math.sin(ph * 2 + 1.2) * 1.3, py: Math.sin(ph * 2 + 0.4) * 1.4, cx: Math.sin(ph * 2 - 0.4) * 1.6, cy: Math.sin(ph * 2 - 1.2) * 1.5 - 0.5, hy: Math.sin(ph * 4) * 0.8 })
const trepa = (c, f, n) => cuatro(c, f, n, { pata: pataTrepa, cuerpo: cuerpoTrepa, hincha: 1 + 0.06 * Math.sin(f / n * Math.PI * 4 + 1), ang: 0.35 + 0.12 * Math.sin(f / n * Math.PI * 2), open: 0.25 + 0.2 * Math.max(0, Math.sin(f / n * Math.PI * 6)) })
anim("mutado_pared", { ...MW, frames: 32, fps: 26, rot: 270 }, (c) => trepa(c, c.frame, 32))
anim("mutado_techo", { ...MW, frames: 16, fps: 18, flip: "y" }, (c) => cuatro(c, c.frame, 16))
// quieto: agazapado, respira; la masa late y los ojitos se mueven
anim("mutado_quieto", { ...MW, frames: 10, fps: 8 }, (c) => cuatro(c, 0, 16, { paso: 0, hincha: 1 + 0.05 * Math.sin(c.phase * Math.PI * 2), oy: R(Math.sin(c.phase * Math.PI * 2)), open: 0.2 + 0.15 * Math.max(0, Math.sin(c.phase * Math.PI * 4)), seed: 3 }))
anim("mutado_techoquieto", { ...MW, frames: 10, fps: 8, flip: "y" }, (c) => cuatro(c, 0, 16, { paso: 0, hincha: 1 + 0.05 * Math.sin(c.phase * Math.PI * 2), open: 0.3 }))
// zarpazo: se para en las patas de atrás y tira el brazo con las garras
anim("mutado_ataca", { ...MW, w: 70, frames: 9, fps: 16, loop: false }, (c) => {
  const f = c.frame, alza = [0, 3, 6, 8, 6, 3, 1, 0, 0][f], sw = [0, -0.6, -1.2, -1.5, 0.4, 1.1, 0.9, 0.4, 0][f]
  cuatro(c, 4, 16, { paso: 0, alza, open: [0.3, 0.5, 0.8, 1, 1, 0.8, 0.6, 0.4, 0.3][f], ang: 0.35 - alza * 0.04, brazo: (c2, che, G) => {
    const sh = [che[0], che[1] + 1], el = [sh[0] + 6 * Math.cos(sw - 0.6), sh[1] + 6 * Math.sin(sw - 0.6) - 4], hd = [el[0] + 10 * Math.cos(sw), el[1] + 10 * Math.sin(sw)]
    limb(c2, [sh, el, hd], 2, false); claws(c2, hd, sw + 0.3, false)
    if (f === 4 || f === 5) for (let i = 0; i < 3; i++) c2.line(R(hd[0] + 2), R(hd[1] - 6 + i * 4), R(hd[0] + 8), R(hd[1] - 2 + i * 4), "t") } })
})
// el salto: se encoge, se tira con los brazos abiertos y aterriza
anim("mutado_salto", { w: 72, h: 46, frames: 6, fps: 12, loop: false, outline: "k" }, (c) => {
  const f = c.frame
  if (f === 0) return cuatro(c, 0, 16, { paso: 0, oy: 4, ox: 2, open: 0.5 })
  if (f === 5) return cuatro(c, 8, 16, { paso: 2, oy: 4, open: 0.4 })
  const st = [0, 0.6, 1, 0.9, 0.5][f], pel = [18, 26 - st * 4], che = [40, 18 - st * 6], cue = [47, 17 - st * 6]
  limb(c, [[pel[0], pel[1]], [pel[0] - 8, pel[1] + 4], [pel[0] - 16 + st * 2, 40 - st * 6]], 1, true)
  limb(c, [[che[0] - 1, che[1]], [che[0] + 6, che[1] - 10], [che[0] + 16, che[1] - 14 + f]], 1, true); claws(c, [che[0] + 16, che[1] - 14 + f], -0.4, true)
  torso(c, pel, che, 5); masa(c, 28, 14 - st * 5, 11, 7, 9)
  limb(c, [[pel[0], pel[1] + 1], [pel[0] - 6, pel[1] + 8], [pel[0] - 14 + st * 2, 43 - st * 6]], 2, false)
  limb(c, [[che[0], che[1] + 1], [che[0] + 8, che[1] + 8 - f], [che[0] + 19, che[1] + 6 - f]], 2, false); claws(c, [che[0] + 19, che[1] + 6 - f], 0.1, false)
  c.line(che[0], R(che[1]), cue[0], R(cue[1]), "S", 3); cabeza(c, cue[0] + 1, R(cue[1]) + 1, 0.1, 0.8)
})
// le pegaron: se encoge y la masa se sacude
anim("mutado_golpeado", { ...MW, frames: 3, fps: 12, loop: false }, (c) => cuatro(c, 2, 16, { paso: 1, ox: -[2, 3, 1][c.frame], oy: [1, 2, 1][c.frame], hincha: [1.12, 0.94, 1.04][c.frame], open: 0.9, ang: 0.6, seed: 4 + c.frame }))

// ---- la muerte: 20 cuadros. La masa se hincha, late, se raja con luz verde y revienta: pedazos de carne,
// baba verde y sangre para todos lados; el cuerpo se desploma y queda temblando en un charco. ----
anim("mutado_muere", { w: 120, h: 72, frames: 20, fps: 12, loop: false, outline: "k" }, (c) => {
  const f = c.frame, OX = 27, OY = 28, rng = c.rng(77)
  const chunks = Array.from({ length: 26 }, (_, i) => { const a = -Math.PI * (0.05 + rng() * 0.9), v = 28 + rng() * 40; return { a, v, r: 1 + rng() * 2.6, col: ["m", "M", "n", "y", "N", "g"][(rng() * 6) | 0], spin: rng() } })
  const G = 38 + OY
  if (f < 8) { // se hincha, convulsiona, se raja
    const k = 1 + f * 0.07 + (f % 2) * 0.04, sh = f % 2 ? 1 : -1
    cuatro(c, f * 2, 16, { paso: 1, ox: OX + sh * (f > 3 ? 1 : 0), oy: OY + (f > 4 ? 1 : 0), hincha: k, open: 0.6 + 0.4 * (f % 2), ang: 0.2 + 0.1 * sh, seed: 3 })
    if (f >= 5) { const cx = 29 + OX, cy = 13 + OY - (k - 1) * 4; for (let i = 0; i < f - 3; i++) { const a = -2.6 + i * 0.7; c.line(R(cx), R(cy), R(cx + Math.cos(a) * 9 * k), R(cy + Math.sin(a) * 6 * k), "g") } } // grietas con luz
    return
  }
  // el cuerpo, sin la masa: los primeros cuadros todavía en cuatro patas, después se desploma
  const caida = Math.min(1, (f - 8) / 6), pel = [20 + OX, 21 + OY + caida * 14], che = [40 + OX, 19 + OY + caida * 15], cue = [47 + OX, 21 + OY + caida * 15]
  const t = f - 8
  // el charco que crece
  if (t > 2) { const w = Math.min(46, 8 + t * 4); c.ellipse(R(34 + OX), G + 1, R(w / 2), 2, "Y"); c.ellipse(R(34 + OX), G + 1, R(w / 2.6), 1, "y"); c.px(R(34 + OX - w / 4), G, "G"); c.px(R(34 + OX + w / 5), G + 1, "g") }
  limb(c, [[pel[0] + 1, pel[1]], [pel[0] - 7, pel[1] - 10 + caida * 8], [pel[0] - 13, G]], 1, true)
  limb(c, [[che[0] - 2, che[1]], [che[0] + 3, che[1] - 9 + caida * 8], [che[0] + 11, G]], 1, true)
  torso(c, pel, che, 5)
  // el cráter de la espalda: un borde de carne rota, abierto
  const cx = 29 + OX, cy = 15 + OY + caida * 14
  c.ellipse(R(cx), R(cy), 9, 4, "Y"); c.ellipse(R(cx), R(cy) + 1, 6, 2, "r")
  for (let i = 0; i < 9; i++) { const a = Math.PI + i / 8 * Math.PI, x = cx + Math.cos(a) * 9, y = cy + Math.sin(a) * 4; c.px(R(x), R(y), i % 2 ? "M" : "m"); c.px(R(x), R(y) - 1, i % 3 ? "N" : "m") }
  if (t < 6) for (let i = 0; i < 3; i++) c.line(R(cx - 3 + i * 3), R(cy - 2), R(cx - 4 + i * 4), R(cy - 6 - t * 2 + i), i === 1 ? "g" : "y") // chorros
  limb(c, [[pel[0], pel[1] + 1], [pel[0] - 6, pel[1] - 8 + caida * 7], [pel[0] - 10, G]], 2, false)
  limb(c, [[che[0], che[1] + 1], [che[0] + 5, che[1] - 8 + caida * 7 + (t > 10 && t % 2 ? 1 : 0)], [che[0] + 13, G]], 2, false); claws(c, [che[0] + 13, G], 0.2, false)
  c.line(R(che[0]), R(che[1]), R(cue[0]), R(cue[1]), "S", 3); cabeza(c, cue[0] + 1, R(cue[1]) + 1, 0.35 + caida * 0.5, 1)
  // la explosión: pedazos que vuelan, caen y se pegan; salpicaduras
  if (t <= 9) {
    if (t <= 1) { for (let i = 0; i < 18; i++) { const a = -Math.PI * rng(), d = 6 + rng() * (t ? 22 : 12); c.px(R(cx + Math.cos(a) * d), R(cy + Math.sin(a) * d * 0.8), t ? (i % 3 ? "y" : "g") : "n") } c.circ(R(cx), R(cy), t ? 7 : 10, t ? "y" : "n") }
    for (const ch of chunks) { const tt = (t + 1) * 0.11, vx = Math.cos(ch.a) * ch.v * 2.2, vy = Math.sin(ch.a) * ch.v * 2.2 + 180 * tt
      const x = cx + vx * tt, y = cy + Math.sin(ch.a) * ch.v * tt * 2.2 + 90 * tt * tt
      if (y > G - 1) continue
      const sp = Math.hypot(vx, vy) || 1, ux = -vx / sp, uy = -vy / sp, r = ch.r
      // estela: gotas que quedan atrás del pedazo
      for (let i = 1; i <= 3; i++) c.px(R(x + ux * (r + i * 1.6)), R(y + uy * (r + i * 1.6)), ch.col === "g" ? "G" : i === 3 ? "Y" : "y")
      // el pedazo: un bulto irregular, no una bola
      c.rect(R(x - r / 2), R(y - r / 2), Math.max(1, R(r)), Math.max(1, R(r * 0.8)), ch.col)
      if (r > 1.8) { c.px(R(x + r / 2), R(y - r / 2 + 1), ch.col); c.px(R(x - r / 2), R(y + r / 2), ch.col === "g" ? "G" : "N"); c.px(R(x - r / 2 + 1), R(y - r / 2), "n") } }
  }
  // lo que quedó en el piso: pedazos y gotas
  if (t > 3) for (let i = 0; i < 14; i++) { const ch = chunks[i], x = cx + Math.cos(ch.a) * ch.v * 1.6; if (x < 2 || x > 117) continue; c.rect(R(x), G - 1, R(ch.r) + 1, 2, ch.col); c.px(R(x) + 1, G - 2, i % 4 ? "Y" : "G") }
})

// ---- se escapa por el ducto (pedido de Cris, Cap. 4): visto de espaldas, prendido de la pared del fondo debajo de la
// rejilla de ventilación. Llega de un salto, mira, mete las garras en la rejilla, tira hasta arrancarla y se mete agazapado:
// la cabeza primero, aprieta los hombros y la masa para pasar, patalea y por último se le ven las garras de atrás.
// El agujero del ducto está en DUCTO (sin el borde negro; en la hoja queda 1 px más adentro). La rejilla la dibuja el juego.
const DUCTO = { x: 20, y: 6, w: 24, h: 12 }
// la masa vista desde atrás: un montón de bultos en óvalo, con los ojitos y las pústulas
function masaEspalda(c, cx, cy, rx, ry, seed) {
  const rng = c.rng(seed), L = []
  for (let i = 0; i < 30; i++) { const a = rng() * Math.PI * 2, d = Math.sqrt(rng()) * 0.9; L.push([cx + Math.cos(a) * rx * d, cy + Math.sin(a) * ry * d, 1.4 + rng() * (i < 5 ? 2.4 : 1.5)]) }
  L.sort((p, q) => p[1] - q[1])
  for (const [x, y, r] of L) c.circ(R(x + 0.8), R(y + 0.8), R(r), "N")
  for (const [x, y, r] of L) { c.circ(R(x), R(y), R(r), "M"); c.circ(R(x - 0.5), R(y - 0.6), R(Math.max(1, r - 1)), "m"); c.px(R(x - r * 0.45), R(y - r * 0.55), "n") }
  for (let i = 0; i < 5; i++) { const [x, y, r] = L[(rng() * L.length) | 0]; c.line(R(x), R(y + r * 0.5), R(x + r), R(y), "N") }
  for (const [x, y] of L.filter((_, i) => i % 6 === 2).slice(0, 4)) { c.rect(R(x) - 1, R(y), 3, 2, "N"); c.px(R(x), R(y), "g"); c.px(R(x) + 1, R(y), "G") } // ojitos
  for (const [x, y] of L.filter((_, i) => i % 7 === 5)) { c.px(R(x) + 1, R(y) - 1, "G"); c.px(R(x) + 1, R(y) - 2, "g") }
}
// la nuca: el cráneo largo visto de atrás, las orejas, la mandíbula que asoma a los costados
function nuca(c, x, y, open) {
  c.ellipse(x, y, 3, 4, "S"); c.ellipse(x - 1, y - 1, 2, 3, "s"); c.px(x - 1, y - 3, "c")
  c.hline(x - 2, y + 4, 5, "z"); c.px(x - 4, y, "z"); c.px(x + 4, y, "z") // la base del cráneo y las orejas
  if (open > 0.4) { c.px(x - 4, y + 3, "t"); c.px(x + 4, y + 3, "t"); c.px(x - 3, y + 4, "r"); c.px(x + 3, y + 4, "r") } // los dientes asoman cuando abre la boca
  c.px(x + 1, y - 2, "N")
}
// el cuerpo de espaldas. cy: los hombros; len: largo del lomo; sq: cuánto se aprieta (0 a 1);
// manos y pies: dónde se agarra cada garra; cab: corrimiento de la cabeza; open: la boca
function espalda(c, o) {
  const { cx, cy } = o, len = o.len ?? 14, sq = o.sq ?? 0, hw = 6 - sq * 2.5, pw = 5 - sq * 2
  const sh = [[cx - hw, cy], [cx + hw, cy]], hip = [[cx - pw, cy + len], [cx + pw, cy + len]]
  for (let i = 0; i < 2; i++) { const s = i ? 1 : -1, F = o.pies[i], kn = [hip[i][0] + s * (9 - sq * 5), hip[i][1] - 5 + sq * 2] // las patas: rodillas arriba y afuera
    limb(c, [hip[i], kn, F], 2, false); claws(c, F, Math.PI / 2 + s * 0.4, false) }
  for (let i = 0; i < 2; i++) { const s = i ? 1 : -1, H = o.manos[i], el = [sh[i][0] + s * (8 - sq * 5), (sh[i][1] + H[1]) / 2 + 3] // los brazos: codos afuera
    limb(c, [sh[i], el, H], 2, false); claws(c, H, -Math.PI / 2 + s * 0.3, false) }
  c.line(cx, cy - 2, cx, cy + len, "U", R(hw * 1.6)); c.line(cx, cy - 2, cx, cy + len - 1, "u", R(hw * 1.2)) // lo que queda del uniforme
  for (const s of [-1, 1]) { c.px(R(cx + s * hw), cy + 1, "U"); c.px(R(cx + s * (hw - 1)), cy + 3, "s"); c.px(R(cx + s * pw), cy + len - 2, "s") } // jirones
  c.px(R(cx - hw + 2), cy + 2, "b") // la chapa, de costado
  const k = o.hincha || 1; masaEspalda(c, cx, cy + len * 0.45, (9 - sq * 2.5) * k, (len * 0.45 + 2) * k, o.seed || 5)
  c.line(cx, cy - 1, cx + (o.cab || 0), cy - 4, "S", 3) // el cogote
  nuca(c, cx + (o.cab || 0), cy - 8, o.open ?? 0.2)
}
anim("mutado_ducto", { w: 64, h: 66, frames: 34, fps: 12, loop: false, outline: "k" }, (c) => {
  const f = c.frame, D = DUCTO, bx = D.x + D.w / 2, lab = D.y + D.h // el borde de abajo del agujero
  const ancho = { manos: [[13, 26], [51, 26]], pies: [[12, 56], [52, 56]] }
  let o
  if (f < 3) o = { cx: bx, cy: 31 + [4, 2, 0][f], len: 14 - [3, 1, 0][f], hincha: [1.15, 1.05, 1][f], ...ancho, manos: ancho.manos.map(([x, y]) => [x - [2, 1, 0][f] * Math.sign(bx - x), y + [3, 1, 0][f]]), open: 0.6 } // llega de golpe: se aplasta contra la pared
  else if (f < 7) o = { cx: bx, cy: 31, len: 14, ...ancho, cab: [-2, -1, 2, 1][f - 3], hincha: 1 + 0.04 * (f % 2), open: 0.3 } // mira para los costados
  else if (f < 10) { const k = (f - 6) / 3; o = { cx: bx, cy: 31 - k, len: 14, ...ancho, manos: [[R(13 + (D.x + 3 - 13) * k), R(26 + (lab - 3 - 26) * k)], [R(51 + (D.x + D.w - 3 - 51) * k), R(26 + (lab - 3 - 26) * k)]], open: 0.2 } } // sube las manos y engancha las garras en la rejilla
  else if (f < 15) { const t = [1, 2, 4, 3, 7][f - 10]; o = { cx: bx, cy: 30 + t, len: 14 - (f === 13 ? 1 : 0), ...ancho, manos: [[D.x + 3, lab - 3 + t], [D.x + D.w - 3, lab - 3 + t]], hincha: f === 12 ? 1.08 : 1, open: f >= 12 ? 0.9 : 0.5, cab: f === 14 ? -1 : 0 } } // tira; en el 14 la arranca
  else if (f < 18) o = { cx: bx, cy: 31, len: 14, ...ancho, manos: [[D.x + 2, lab + 1], [D.x + D.w - 2, lab + 1]], cab: [2, -2, 0][f - 15], open: [1, 0.8, 0.5][f - 15], hincha: 1.05 } // sisea y se agarra del borde
  else if (f < 32) { const k = (f - 18) / 13, s = k * 46, sq = Math.min(1, (f - 18) / 5), pata = (f % 2) * 3 // se mete: sube, aprieta todo y patalea
    o = { cx: bx, cy: R(31 - s), len: R(14 - sq * 3), sq, open: 0.3, seed: 5,
      manos: [[D.x + 5, R(lab - 2 - s)], [D.x + D.w - 5, R(lab - 2 - s)]],
      pies: [[R(12 + (bx - 6 - 12) * Math.min(1, k * 1.6)), R(56 - s * 0.9 - pata)], [R(52 + (bx + 6 - 52) * Math.min(1, k * 1.6)), R(56 - s * 0.9 - (3 - pata))]] } }
  if (o) espalda(c, o)
  if (f >= 30 && f < 33) for (const s of [-1, 1]) claws(c, [bx + s * 5, lab - [0, 1, 2][f - 30] + (f === 32 ? 2 : 0)], Math.PI / 2, false) // las garras de atrás, lo último que se ve
  if (f >= 31) { c.px(bx - 1, lab, "G"); c.px(bx - 1, lab + 1, "g"); if (f === 33) c.px(bx - 1, lab + 3, "g") } // un hilo de baba
  // adentro del ducto: lo que pasó el borde se oscurece y lo que está más al fondo ya no se ve; lo que queda arriba del borde
  // pero fuera del agujero está detrás de la pared
  if (f >= 18) for (let y = 0; y < lab; y++) for (let x = 0; x < c.w; x++) {
    if (!c.key(x, y) || c.key(x, y) === ".") continue
    const dentro = x >= D.x && x < D.x + D.w && y >= D.y, hondo = lab - y
    if (!dentro || hondo > 7) c.px(x, y, "_"); else c.shade([x, y, 1, 1], hondo > 3 ? 3 : hondo > 1 ? 2 : 1)
  }
})
// ---- muerto en la escalera (pedido de Cris, Cap. 4): revienta en el tramo del 1º y queda tirado boca abajo, cabeza abajo,
// acomodado a los escalones, con el cráter de la espalda abierto. El brazo de adelante se resbala por el costado del tramo y
// queda colgando en el aire (se hamaca y se frena); la sangre y la baba chorrean escalón por escalón.
// Coordenadas del cuadro: la nariz del escalón j (0 arriba a la derecha, 8 abajo a la izquierda) está en (72 - 8j, ESC_Y + 5j),
// la pisada va de x = 72 - 8j a 80 - 8j. El juego lo pone sobre los escalones del tramo (ESCALERA_CUERPO en index.html).
const ESC_Y = 16, nariz = (x) => ESC_Y + 5 * (72 - x) / 8
const pisada = (x) => ESC_Y + 5 * Math.max(0, Math.floor((80 - x) / 8))
function tendido(c, f, n) {
  const k = f / (n - 1), am = Math.cos(k * Math.PI * 2.6) * Math.max(0, 1 - k) // el brazo: se resbala, se hamaca y se frena
  const pel = [60, nariz(60) - 4], che = [35, nariz(35) - 4], cue = [22, nariz(22) - 3]
  // lo que chorrea: un charco que baja escalón por escalón y cae por las contrahuellas
  const largo = Math.min(1, 0.35 + k)
  for (let j = 5; j <= 8; j++) { if ((j - 5) / 4 > largo) break; const x0 = 72 - 8 * j, y = pisada(x0 + 1), w = j === 5 ? 8 : 6 - (j - 6)
    c.hline(x0 + 8 - w, y - 1, w, "Y"); c.hline(x0 + 9 - w, y - 1, Math.max(1, w - 2), "y"); if (j % 2) c.px(x0 + 8 - w + 1, y - 1, "G")
    const caida = R(Math.min(5, 5 * largo + j % 2)); c.vline(x0 - 1 + 1, y - 1, caida, "Y"); if (caida > 2) c.px(x0, y - 2 + caida, "y") } // por la contrahuella
  // la pierna de atrás: doblada, la rodilla para arriba como cuando andaba
  limb(c, [[pel[0] - 1, pel[1]], [pel[0] + 5, pel[1] - 11], [pel[0] + 13, pisada(pel[0] + 13) - 1]], 1, true); claws(c, [pel[0] + 13, pisada(pel[0] + 13) - 1], 0.2, true)
  // el brazo de atrás: estirado hacia abajo, las garras sobre un escalón por debajo de la cabeza
  limb(c, [[che[0] + 1, che[1]], [che[0] - 10, che[1] - 3], [14, pisada(14) - 1]], 1, true); claws(c, [14, pisada(14) - 1], Math.PI - 0.3, true)
  torso(c, pel, che, 5)
  // el cráter de la espalda: lo que quedó de la masa, abierto para arriba; bultos de carne rota alrededor, costillas que
  // asoman, ojitos que quedaron sueltos y la baba verde que todavía brilla
  const A = [56, nariz(56) - 7], B = [39, nariz(39) - 7], rng = c.rng(41), bul = []
  for (let i = 0; i < 18; i++) { const t = rng(), p = lerp(A, B, t), lado = rng() < 0.6 ? -1 : 1; bul.push([p[0] + (rng() - 0.5) * 3, p[1] + lado * (2 + rng() * 2) - 1, 1 + rng() * 1.6]) }
  bul.sort((p, q) => p[1] - q[1])
  for (const [x, y, r] of bul) c.circ(R(x + 0.6), R(y + 0.6), R(r), "N")
  for (const [x, y, r] of bul) { c.circ(R(x), R(y), R(r), "M"); c.px(R(x - r * 0.4), R(y - r * 0.5), r > 1.6 ? "n" : "m") }
  for (let i = 0; i <= 8; i++) { const p = lerp(A, B, i / 8), r = 2 + (i % 3 === 1 ? 1 : 0) - (i === 0 || i === 8 ? 1 : 0); c.circ(R(p[0]), R(p[1]), r, "Y"); c.px(R(p[0]) + (i % 2), R(p[1]) + 1, "r") } // el hueco
  for (const t of [0.3, 0.5, 0.7]) { const p = lerp(A, B, t); c.line(R(p[0]) - 1, R(p[1]) - 1, R(p[0]) + 1, R(p[1]) + 1, "c"); c.px(R(p[0]) + 1, R(p[1]) + 1, "t") } // costillas
  for (const t of [0.15, 0.62, 0.9]) { const p = lerp(A, B, t); c.px(R(p[0]), R(p[1]), "G"); c.px(R(p[0]) - 1, R(p[1]), "g") } // baba verde
  for (const [x, y] of bul.filter((_, i) => i % 6 === 3).slice(0, 2)) { c.px(R(x), R(y), "g"); c.px(R(x) + 1, R(y), "k") } // un ojito suelto
  // la pierna de adelante: estirada escalones arriba, el pie enganchado en la nariz de un escalón
  limb(c, [[pel[0], pel[1] + 1], [pel[0] + 8, pel[1] - 2], [76, pisada(76) - 1]], 2, false); c.line(76, pisada(76) - 1, 79, pisada(76) - 1, "S")
  // el cogote y la cabeza: cuelgan por el borde de un escalón, la cara para abajo y la mandíbula abierta, colgando
  c.line(R(che[0]), R(che[1]), R(cue[0]), R(cue[1]), "S", 3)
  cabeza(c, cue[0], cue[1] + 1, 1.85, 1)
  // el brazo de adelante: se resbaló por el costado del tramo y cuelga en el aire; las garras para abajo, goteando
  const sh = [che[0] + 3, che[1] + 1], el = [sh[0] - 3 + am * 4, sh[1] + 14], ma = [el[0] - 1 + am * 7, el[1] + 15 - Math.abs(am) * 2]
  limb(c, [sh, el, ma], 2, false); claws(c, ma, Math.PI / 2 + am * 0.5, false)
  c.px(R(ma[0]), R(ma[1]) + 4, "Y"); if (f % 3 === 0) c.px(R(ma[0]), R(ma[1]) + 6, "y") // la gota que cuelga de la garra
}
anim("mutado_escalera", { w: 84, h: 80, frames: 14, fps: 10, loop: false, outline: "k" }, (c) => tendido(c, c.frame, 14))
sheet("mutado", ["mutado_*"], { pad: 1 })
