// El atropello del Cap. 5 (Godot, scripts/asalto.gd): el cuadrúpedo cruza la calle, la camioneta lo agarra de frente, rueda por el capó y el
// techo, y cae atrás. La caída está calculada: huesos con peso, codos que se doblan, el piso y la forma de la camioneta que le pasa por abajo.
// Se pega atrás de mutado.px.js, que tiene el esqueleto (tools/arte/atropello.sh). Acá mira a la derecha y la camioneta viene de la derecha; el juego lo da vuelta.
// Alturas hacia arriba, en píxeles; x = 0 es donde lo toca el paragolpes. Al final imprime dónde va el centro de cada cuadro: CAIDA [[x, y], …].
const FPS = 24, CUADROS = 66, VEL = 158, FRENA = 1.45, GRAV = 430
// el contorno de la camioneta (PERFIL de herramientas/camioneta.py), de la trompa a la cola
const TROMPA = [[0, 36], [2, 38], [36, 41], [48, 56], [106, 57], [113, 55], [120, 41]]
const techo = (a) => { for (let i = 1; i < TROMPA.length; i++) if (a <= TROMPA[i][0]) { const [p, q] = [TROMPA[i - 1], TROMPA[i]]; return p[1] + (q[1] - p[1]) * (a - p[0]) / (q[0] - p[0]) } return 0 }
const auto = (t) => -VEL * Math.min(t, FRENA) // la trompa

function cae() {
  // [x, alto, radio, peso]
  const P = { pel: [-29, 26, 3.5, 3], che: [-9, 28, 3.5, 3], cue: [-2, 26, 2, 1], cab: [6, 23, 3, 1.4], lomo: [-20, 34, 7, 2],
    c1: [-5, 37, 1.5, .7], m1: [4, 9, 1, .5], c2: [-11, 38, 1.5, .7], m2: [-14, 12, 1, .5], r1: [-34, 37, 1.5, .8], p1: [-43, 8, 1, .5], r2: [-28, 39, 1.5, .8], p2: [-24, 13, 1, .5] }
  const N = Object.keys(P), q = {}, a = {}
  for (const n of N) { q[n] = [P[n][0], P[n][1]]; a[n] = [...q[n]] }
  const largo = (m, n) => Math.hypot(P[m][0] - P[n][0], P[m][1] - P[n][1])
  const HUESOS = [["pel", "che"], ["che", "cue"], ["cue", "cab"], ["pel", "lomo"], ["che", "lomo"], ["che", "c1"], ["c1", "m1"], ["che", "c2"], ["c2", "m2"], ["pel", "r1"], ["r1", "p1"], ["pel", "r2"], ["r2", "p2"]].map(([m, n]) => [m, n, largo(m, n), 1, 0])
  // lo que no se puede doblar del todo: [a, b, lo mínimo, lo máximo]
  const TOPES = [["che", "m1", 11, 34], ["che", "m2", 11, 34], ["pel", "p1", 11, 34], ["pel", "p2", 11, 34], ["pel", "cue", 19, 28], ["pel", "cab", 20, 38], ["lomo", "cab", 14, 40], ["c1", "pel", 13, 40], ["c2", "pel", 13, 40], ["r1", "che", 13, 40], ["r2", "che", 13, 40]]
  const dt = 1 / 960, sale = []
  const mueve = (n, vx, vy) => { a[n][0] = q[n][0] - vx * dt; a[n][1] = q[n][1] - vy * dt }
  // el golpe: la cabeza y el pecho se frenan contra la trompa, la cadera sigue de largo y se levanta
  const cx = -14, cy = 27, W = 7.6
  for (const n of N) { const [x, y] = q[n]; mueve(n, 40 + (y - cy) * W, 205 - (x - cx) * W) }
  for (let i = 0; ; i++) {
    const t = i * dt
    if (i % (960 / FPS) === 0) { const c = [(q.pel[0] + q.che[0]) / 2, (q.pel[1] + q.che[1]) / 2]; sale.push({ c, q: Object.fromEntries(N.map((n) => [n, [...q[n]]])) }); if (sale.length === CUADROS) break }
    for (const n of N) { const [x, y] = q[n], roce = 0.99985; q[n] = [x + (x - a[n][0]) * roce, y + (y - a[n][1]) * roce - GRAV * dt * dt]; a[n] = [x, y] }
    if (t > 1.45) for (const n of ['m1', 'c1', 'm2', 'p1', 'p2']) if (q[n][1] > P[n][2] + 2) q[n][0] += 190 * dt * dt // en el piso, ningún brazo queda parado solo
    const X = auto(t), vx = t < FRENA ? -VEL * dt : 0
    for (let k = 0; k < 10; k++) {
      for (const [m, n, l] of HUESOS) une(m, n, l, 1)
      for (const [m, n, lo, hi] of TOPES) { const d = Math.hypot(q[m][0] - q[n][0], q[m][1] - q[n][1]); if (d < lo) une(m, n, lo, .25); else if (d > hi) une(m, n, hi, .5) }
    }
    for (const n of N) {
      const r = P[n][2], al = q[n][0] - X, ux = q[n][0] - a[n][0], uy = q[n][1] - a[n][1]
      if (al > 0 && al < 120 && q[n][1] - r < techo(al)) { // la camioneta: la chapa lo levanta y lo arrastra un poco
        const h = techo(al) + r
        if (al < 5 && q[n][1] < 34) { q[n][0] = X; a[n][0] = X - vx }
        else { q[n][1] += Math.min(h - q[n][1], .25); a[n][1] = q[n][1] - Math.max(uy, Math.min(26 * dt, -uy * .25)); a[n][0] = q[n][0] - (ux + (vx - ux) * .0012) }
      }
      if (q[n][1] < r) { q[n][1] = r; a[n][1] = r - Math.max(0, -uy * .28); a[n][0] = q[n][0] - ux * (1 - .011) } // el piso
    }
  }
  function une(m, n, l, f) {
    const dx = q[n][0] - q[m][0], dy = q[n][1] - q[m][1], d = Math.hypot(dx, dy) || 1e-6, wm = 1 / P[m][3], wn = 1 / P[n][3], e = (d - l) / d / (wm + wn) * f
    q[m][0] += dx * e * wm; q[m][1] += dy * e * wm; q[n][0] -= dx * e * wn; q[n][1] -= dy * e * wn
  }
  return sale
}
const CAIDA = cae()

// la masa de la espalda, girada con el cuerpo
function masaGirada(c, centro, ang, k, seed) {
  const rng = c.rng(seed), L = [], co = Math.cos(ang), se = Math.sin(ang), G = (x, y) => [centro[0] + x * co - y * se, centro[1] + x * se + y * co]
  for (let i = 0; i < 26; i++) { const a = Math.PI * (0.9 + rng() * 1.2), d = Math.sqrt(rng()) * 0.95; L.push([...G(Math.cos(a) * 11 * k * d, Math.sin(a) * 7 * k * d + 2), 1.5 + rng() * (i < 4 ? 2.4 : 1.6), i]) }
  for (const [x, y, r] of L) c.circ(R(x + 0.8), R(y + 0.8), R(r), "N")
  for (const [x, y, r] of L) { c.circ(R(x), R(y), R(r), "M"); c.circ(R(x - 0.5), R(y - 0.6), R(Math.max(1, r - 1)), "m"); c.px(R(x - r * 0.45), R(y - r * 0.55), "n") }
  for (const [x, y, , i] of L) { if (i % 8 === 2) { c.rect(R(x) - 1, R(y), 3, 2, "N"); c.px(R(x), R(y), "g"); c.px(R(x) + 1, R(y), "G") } if (i % 7 === 4) c.px(R(x) + 1, R(y) - 1, "g") }
}
const LADO_ = 96
anim("mutado_vuela", { w: LADO_, h: LADO_, frames: CUADROS, fps: FPS, loop: false, outline: "k" }, (c) => {
  const { c: ce, q } = CAIDA[c.frame], v = (n, dx = 0, dy = 0) => [q[n][0] - ce[0] + LADO_ / 2 + dx, LADO_ / 2 - (q[n][1] - ce[1]) + dy]
  const pel = v("pel"), che = v("che"), cue = v("cue"), cab = v("cab"), ang = Math.atan2(che[1] - pel[1], che[0] - pel[0]), t = c.frame / FPS
  const mano = (p, codo, far) => claws(c, p, Math.atan2(p[1] - codo[1], p[0] - codo[0]) - .3, far)
  limb(c, [che, v("c2"), v("m2")], 1, true); mano(v("m2"), v("c2"), true); limb(c, [pel, v("r2"), v("p2")], 1, true)
  torso(c, pel, che, 5)
  const m = lerp(pel, che, .45), l = v("lomo"); masaGirada(c, lerp(m, l, .75), ang, 1 + .1 * Math.exp(-t * 3) * Math.sin(t * 40), 3)
  limb(c, [pel, v("r1"), v("p1")], 2, false)
  c.line(R(che[0]), R(che[1]), R(cue[0]), R(cue[1]), "S", 3)
  cabeza(c, cue[0], cue[1], Math.atan2(cab[1] - cue[1], cab[0] - cue[0]), t < 1.4 ? .95 : .7)
  limb(c, [che, v("c1"), v("m1")], 2, false); mano(v("m1"), v("c1"), false)
})
// cruzando en diagonal, de atrás para acá: la misma carrera, más larga de paso y vista de tres cuartos (el cuerpo se acorta)
anim("mutado_cruza", { ...MW, frames: 16, fps: 22 }, (c) => {
  const F = .74, x = (v) => 34 + (v - 34) * F, g = {
    line: (a, b, d, e, ...r) => c.line(R(x(a)), b, R(x(d)), e, ...r), circ: (a, ...r) => c.circ(R(x(a)), ...r), px: (a, ...r) => c.px(R(x(a)), ...r), rect: (a, b, w, h, k) => c.rect(R(x(a)), b, Math.max(1, R(w * F)), h, k), rng: (s) => c.rng(s) }
  cuatro(g, c.frame, 16, { paso: 9, ang: .2, open: .55 + .2 * Math.sin(c.phase * Math.PI * 4) })
})
sheet("atropello", ["mutado_vuela", "mutado_cruza"], { pad: 1 })
console.log("CAIDA " + JSON.stringify(CAIDA.map((f) => f.c.map((v) => +v.toFixed(1)))))
