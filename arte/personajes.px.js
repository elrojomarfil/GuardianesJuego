// Personajes de "Mendoza Invadida" v2: Tomero, el poseído y el Ente.
// Se dibujan con un esqueleto (cadera, rodillas, hombros, codos) y poses por cuadro,
// así todas las animaciones salen del mismo cuerpo. Mira a la derecha; el juego lo espeja.
// Build: node <pxl>/bin/pxl.js build arte/personajes.px.js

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
  // Ente: carne húmeda gris violácea, ojo enfermo, venas verdes que brillan por dentro
  a: "#2c2733", A: "#16131a", l: "#564c60", L: "#8a7d94", d: "#1f1a24",
  i: "#d8d0b0", I: "#050805", D: "#a89f84",
  Q: "#a01c1c",                                      // sangre (mordida)
  // Cap. 2: campera de cuero (5 medio, 6 sombra, 7 brillo, 8 cierre de metal)
  "5": "#3a2a25", "6": "#1c1412", "7": "#6b4e43", "8": "#b4aca0",
  // Josefa (segunda protagonista)
  "(": "#8a5a3b", ")": "#5e3a25", "[": "#a97752",       // piel marrón
  "]": "#24160f", "9": "#4a2e1f", "~": "#140c09",       // afro: medio, rulo con luz, hueco oscuro
  "$": "#7d2a3f", "%": "#521b2a", "&": "#a2455a",       // remera borravino
  "*": "#8c7a55", "+": "#5f5136", "=": "#ab976c",       // pantalón cargo
  "?": "#dcd5c6", "^": "#8d8679", "!": "#b5452f",       // zapatillas
  ":": "#e2aa3c", ";": "#a8761f",                       // vincha y aros mostaza
  "@": "#3b4f6b", "<": "#27364b", ">": "#5a7294",       // camisa de jean atada a la cintura
  // Cap. 3: el vecino del 7 A, vigilador de seguridad privada (uniforme azul noche, gorra y borceguíes)
  "{": "#2e3a58", "}": "#1b2338", "|": "#46557c", "-": "#18181e", "'": "#0b0b0f", "`": "#c9a43a",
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
// Pistola a dos manos (Josefa), postura Weaver: brazos casi rectos, la pistola a la altura de los ojos.
// ang: hacia dónde apunta el caño (como aimGeom). reach: largo del brazo hasta la empuñadura (11,4 = estirado, 7 = guardia baja).
// Los brazos suben un poco más que el caño (lift) para que la mira quede frente al ojo.
function pistolGeom(sh, ang, reach = 11.4, lift = 0.28) {
  const d = [Math.cos(ang), -Math.sin(ang)], n = [-d[1], d[0]]
  const ad = Math.min(1.3, ang + lift), grip = [sh[0] + 0.5 + Math.cos(ad) * reach, sh[1] + 0.5 - Math.sin(ad) * reach]
  const at = (s, o = 0) => [grip[0] + d[0] * s + n[0] * o, grip[1] + d[1] * s + n[1] * o]
  return { d, n, grip, at, muzzle: at(6, -1), support: at(-0.5, 1.3) }
}
function drawPistol(c, G, flash) {
  const L = (s0, s1, o, col, w) => { const a = G.at(s0, o), b = G.at(s1, o); c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), col, w) }
  if (REV) { // Cap. 4: el revólver .38 de don Rubén. Caño largo, tambor abultado, martillo atrás y cachas de madera
    L(2.5, 8.5, -1.4, "e", 1); L(4, 8, -0.6, "E", 1); c.px(R(G.at(8.4, -2.2)[0]), R(G.at(8.4, -2.2)[1]), "e") // caño con la mira en la punta
    L(0.2, 3, -1.2, "E", 3); L(0.6, 2.6, -2.6, "e", 1); L(0.6, 2.6, 0.4, "e", 1); { const q = G.at(1.6, -1.6); c.px(R(q[0]), R(q[1]), "w") } // tambor abultado, con un brillo
    c.px(R(G.at(-0.8, -2.4)[0]), R(G.at(-0.8, -2.4)[1]), "e") // martillo
    L(-0.6, 0.4, 0.6, "w", 2); L(-1, -0.2, 2.2, "w", 1) // cachas de madera
    if (flash) { const m = G.at(10.5, -1.4); c.rect(R(m[0]) - 1, R(m[1]) - 1, 3, 3, "f"); const m2 = G.at(13.5, -1.4); c.px(R(m2[0]), R(m2[1]), "F"); const m3 = G.at(11, -4); c.px(R(m3[0]), R(m3[1]), "F"); const m4 = G.at(11, 1.2); c.px(R(m4[0]), R(m4[1]), "F"); const m5 = G.at(3, -3.4); c.px(R(m5[0]), R(m5[1]), "F") } // fogonazo más grande y la luz que escapa del tambor
    return
  }
  L(-1, 5, -1, "e", 1); L(-1, 4, -2, "E", 1); L(0, 1.5, 0.5, "e", 2); L(0, 0, 2, "e", 1) // corredera, cuerpo y culata
  if (flash) { const m = G.at(8, -1); c.rect(R(m[0]) - 1, R(m[1]) - 1, 3, 3, "f"); const m2 = G.at(10.5, -1); c.px(R(m2[0]), R(m2[1]), "F"); const m3 = G.at(8.5, -3); c.px(R(m3[0]), R(m3[1]), "F"); const m4 = G.at(8.5, 1); c.px(R(m4[0]), R(m4[1]), "F") }
}
// Linterna en la mano de apoyo, técnica Harries: la muñeca de la linterna cruza por debajo de la de la pistola
// (dorso contra dorso) y la linterna alumbra hacia donde apunta el caño.
function linternaGeom(G) { return { hand: G.at(-1.5, 3), a: G.at(-2, 3.2), b: G.at(3.5, 3.2) } }
function drawLinterna(c, G, L) {
  c.line(R(L.a[0]), R(L.a[1]), R(L.b[0]), R(L.b[1]), "E", 2); c.line(R(L.a[0]), R(L.a[1]), R(L.b[0]), R(L.b[1]), "e", 1)
  const t = G.at(4.5, 3.2); c.px(R(t[0]), R(t[1]), "f"); const t2 = G.at(4.5, 2.4); c.px(R(t2[0]), R(t2[1]), "f")
}
function drawAimedGun(c, G, flash) {
  const L = (s0, s1, o, col, w) => { const a = G.at(s0, o), b = G.at(s1, o); c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), col, w) }
  L(-4, 1, 0.5, "w", 2); L(1, 5, 0, "E", 2); L(5, 18, 0, "e", 1); L(8, 12, 1.4, "w", 1)
  if (flash) { const m = G.at(20); c.rect(R(m[0]) - 1, R(m[1]) - 1, 3, 3, "f"); const m2 = G.at(23); c.px(R(m2[0]), R(m2[1]), "F"); const m3 = G.at(21, 2); c.px(R(m3[0]), R(m3[1]), "F"); const m4 = G.at(21, -2); c.px(R(m4[0]), R(m4[1]), "F") }
}
// Tomero arranca sin mochila (la agarra en su casa): cada animación sale dos veces,
// "tomero_*" con mochila y "tomerosin_*" sin ella. El juego elige según INV.mochila.
// Cap. 2: con la campera de cuero del piloto puesta salen "tomerocuero_*" y "tomerocuerosin_*".
// Josefa usa el mismo esqueleto y las mismas poses: cada animación sale también como "josefa_*".
// Cap. 3: Josefa con la linterna en la mano (sin arma) sale como "josefal_*": la mano de adelante alumbra.
let REV = false, BAR = false, SINMOCHILA = false, CUERO = false, JOSEFA = false, LINT = false, ANIM = { name: "", full: "", c: { frame: 0, phase: 0 } }
const SOLO_TOMERO = /volante|escopeta|carry|carga|apunta|_tierra$|_repta$/ // cosas que Josefa no hace (o hace con la pistola)
const LAMPREG = [] // animaciones con linterna: se recorren al final para sacar dónde está la linterna en cada cuadro
// Sel-out (prueba en el Tomero, pedido de Cris 2026-12-19): el contorno deja de ser negro parejo.
// Del lado de la luz (arriba y adelante) el borde toma casi el tono oscuro del material que toca;
// del lado de la sombra (atrás y abajo) y en el metal sigue negro. Se dibuja el cuerpo corrido 1 px
// (en lugar del outline de pxl, que suma 1 px por lado) para que el cuadro mida lo mismo que antes.
const SELOUT = {
  h: "#7a5a2c", H: "#7a5a2c", y: "#7a5a2c",          // sombrero de paja
  s: "#8a5038", S: "#8a5038",                        // piel
  j: "#3e3d27", J: "#3e3d27", q: "#3e3d27",          // campera de lona
  n: "#243250", N: "#243250", m: "#243250",          // jean
  p: "#4a3019", P: "#4a3019", o: "#4a3019",          // mochila
  r: "#5e1c22", R: "#5e1c22",                        // pañuelo
  "5": "#140d0b", "7": "#140d0b", "8": "#140d0b",    // campera de cuero
}
function selOut(c) {
  const paint = []
  for (let y = 0; y < c.h; y++) for (let x = 0; x < c.w; x++) {
    if (!c.is(x, y, ".")) continue
    const at = (dx, dy) => { const X = x + dx, Y = y + dy; return X >= 0 && Y >= 0 && X < c.w && Y < c.h && !c.is(X, Y, ".") ? c.key(X, Y) : null }
    const lit = at(-1, 0) ?? at(0, 1)                  // toca el cuerpo por la izquierda o por abajo: es borde de adelante o de arriba
    const any = lit ?? at(1, 0) ?? at(0, -1)
    if (!any) continue
    paint.push([x, y, (lit && SELOUT[lit]) || "k"])
  }
  for (const [x, y, col] of paint) c.px(x, y, col)
}
const animSel = (full, o, run) => /^tomero/.test(full) && o.outline === "k"
  ? anim(full, { ...o, outline: undefined, w: o.w + 2, h: o.h + 2 }, layer("cuerpo", { x: 1, y: 1 }, run), selOut)
  : anim(full, o, run)
const animT = (name, o, fn) => {
  for (const [pre, sin, cuero, jo, li] of [["tomero_", false, false, false, false], ["tomerosin_", true, false, false, false], ["tomerocuero_", false, true, false, false], ["tomerocuerosin_", true, true, false, false], ["josefa_", true, false, true, false], ["josefal_", true, false, true, true]]) {
    if (jo && SOLO_TOMERO.test(name)) continue
    const full = name.replace("tomero_", pre)
    const run = (c) => { SINMOCHILA = sin; CUERO = cuero; JOSEFA = jo; LINT = li; ANIM = { name, full, c }; try { return fn(c) } finally { SINMOCHILA = false; CUERO = false; JOSEFA = false; LINT = false } }
    animSel(full, o, run); if (li) LAMPREG.push([full, o.frames || 1, run])
  }
}
// Pelo de Josefa: largo y ondulado, atado en una coleta alta que se mueve con el cuerpo.
// La coleta es una cadena de mechones; su ángulo (0 = cuelga derecho, + = hacia atrás) sale de la animación:
// caminando se hamaca a cada paso, corriendo flota para atrás, saltando sube o baja según el vuelo.
function coletaAng(ps) { // a: ángulo medio, m: cuánto latiguea, k: ciclos de latigazo por vuelta de la animación
  const n = ANIM.name, f = ANIM.c.frame || 0
  if (ps.prone) return { a: 1.7, m: /repta/.test(n) ? 0.35 : 0.1, k: 2 }
  if (/corre/.test(n)) return { a: 1.15, m: 0.75, k: 2 }
  if (/camina|carry$|baja|sube/.test(n)) return { a: 0.45, m: 0.6, k: 2 }
  if (/salta/.test(n)) return { a: [0.2, -0.2, 0.7, 1.6, 2.3, 1.2][f], m: 0.45, k: 1 }
  if (/cae/.test(n)) return { a: 0.4 + f * 0.35, m: 0.4, k: 1 }
  if (/golpeado/.test(n)) return { a: [0.9, 1.6, 1.1][f], m: 0.4, k: 1 }
  if (/patada|gancho|jab|empuja|escopeta/.test(n)) return { a: 0.3 + 0.5 * Math.sin(f * 1.1), m: 0.5, k: 1 }
  if (/agarrado|volante/.test(n)) return { a: 0.3, m: 0.45, k: 1 }
  return { a: 0.15, m: 0.25, k: 1 }
}
function josefaColeta(c, hx, hy, ps) {
  const { a, m, k } = coletaAng(ps), ph = (ANIM.c.phase || 0) * Math.PI * 2 * k
  let x = hx - 4, y = hy - 6
  const pts = [[x, y]]
  for (let i = 0; i < 5; i++) { // coleta corta: 5 mechones; la onda viaja de la gomita a la punta (latigazo)
    const ang = a * (0.45 + 0.14 * i) + m * (0.3 + 0.25 * i) * Math.sin(ph - i * 0.95)
    x -= Math.sin(ang) * 2.1; y += Math.cos(ang) * 2.1; pts.push([x, y])
  }
  for (let i = 0; i < pts.length - 1; i++) {
    const wd = i < 2 ? 4 : i < 4 ? 3 : 2
    c.line(R(pts[i][0]), R(pts[i][1]), R(pts[i + 1][0]), R(pts[i + 1][1]), "]", wd)
  }
  const tip = pts[pts.length - 1], pre = pts[pts.length - 2] // puntita abierta en dos mechones
  c.px(R(tip[0] + (tip[0] - pre[0]) * 0.6), R(tip[1] + (tip[1] - pre[1]) * 0.6), "]")
  c.px(R(pts[1][0]) + 1, R(pts[1][1]) - 1, "9"); c.px(R(pts[3][0]) + 1, R(pts[3][1]) - 1, "9") // ondas con luz
  c.px(R(pts[2][0]) - 1, R(pts[2][1]) + 1, "~"); c.px(R(pts[4][0]) - 1, R(pts[4][1]) + 1, "~")
  c.rect(hx - 5, hy - 7, 3, 3, ":"); c.px(hx - 5, hy - 5, ";") // gomita mostaza
}
function josefaCara(c, hx, hy) {
  // cara de perfil con rasgos suaves: frente redonda, ojo con pestaña, nariz chica, labios y mentón chico
  c.rect(hx - 1, hy - 4, 5, 6, "("); c.px(hx + 4, hy - 1, "(")              // cara y nariz chica
  c.hline(hx, hy + 2, 2, "("); c.px(hx + 2, hy + 1, "(")                     // mentón chico y redondo
  c.px(hx + 2, hy - 2, "k"); c.px(hx + 3, hy - 2, ")") // ojo y pestaña suave (marrón, no negra)
  c.px(hx + 3, hy + 1, "_")                                                  // el mentón se recoge (sin mandíbula cuadrada)
  c.px(hx + 3, hy, "&"); c.px(hx + 2, hy, "["); c.px(hx + 1, hy - 1, "[")   // labios y luz en el pómulo
  c.px(hx + 1, hy + 2, ")"); c.vline(hx - 1, hy - 1, 3, ")")                 // sombra de la mandíbula
  // pelo tirado para atrás: casco de pelo hasta la nuca
  c.rect(hx - 3, hy - 7, 7, 3, "]"); c.hline(hx - 2, hy - 8, 5, "]"); c.rect(hx - 4, hy - 6, 2, 6, "]"); c.rect(hx - 3, hy - 4, 2, 5, "]")
  c.hline(hx - 1, hy - 7, 3, "9"); c.px(hx + 2, hy - 8, "9"); c.px(hx - 3, hy - 2, "9"); c.px(hx - 4, hy, "~")
  // flequillo de lado: tapa la frente de atrás y termina en punta sobre el ojo
  c.hline(hx - 1, hy - 4, 4, "]"); c.px(hx + 3, hy - 4, "]"); c.px(hx + 4, hy - 5, "]"); c.px(hx, hy - 3, "]"); c.px(hx + 1, hy - 4, "9")
  c.px(hx - 1, hy - 1, ")"); c.px(hx - 1, hy + 1, ":"); c.px(hx - 1, hy + 2, ":")     // oreja y aro colgante
  c.vline(hx - 2, hy - 3, 4, "]")                                            // mechón suelto delante de la oreja
}
// Linterna sola (Cap. 3): el brazo de adelante la lleva levantada, alumbrando un poco hacia abajo y adelante.
// Cada animación dice cómo va ese brazo [hombro, codo]; el resto (golpes, caídas) la lleva donde quede la mano.
const LAMP_ARM = {
  quieto: (c) => [0.5 + 0.03 * Math.sin(c.phase * Math.PI * 2), 0.8],
  camina: (c) => [0.55 + 0.06 * Math.sin(c.phase * Math.PI * 4), 0.82],
  corre: (c) => [0.7 + 0.14 * Math.sin(c.phase * Math.PI * 4), 0.85],
  salta: (c) => [[0.4, 0.9, 1.0, 0.95, 0.8, 0.5][c.frame], [0.8, 0.6, 0.6, 0.6, 0.7, 0.8][c.frame]],
  agachado: () => [0.75, 0.65],
  guardia: (c) => [0.45, 1.25 + 0.05 * Math.sin(c.phase * Math.PI * 2)],
  baja: (c) => [0.3 + 0.05 * Math.sin(c.phase * Math.PI * 4), 0.6], // alumbra los escalones de abajo
  sube: (c) => [1.0 + 0.05 * Math.sin(c.phase * Math.PI * 4), 0.75],
}
// La barreta de Hernán (Cap. 3): de hierro, la mano de atrás la agarra cerca del extremo recto y en la otra punta
// va la uña curva. b = hacia dónde apunta desde la mano (0 = abajo, π/2 = adelante, π = arriba). estela = de dónde viene el golpe.
function barreta(c, wr, b, estela) {
  const d = [Math.sin(b), Math.cos(b)], n = [-d[1], d[0]], at = (s, o = 0) => [wr[0] + d[0] * s + n[0] * o, wr[1] + d[1] * s + n[1] * o]
  const L = (p, q, col, w = 1) => c.line(R(p[0]), R(p[1]), R(q[0]), R(q[1]), col, w)
  if (estela !== undefined) for (let k = 1; k <= 3; k++) { const bb = b + (estela - b) * k / 3.5, dd = [Math.sin(bb), Math.cos(bb)]; const q = [wr[0] + dd[0] * 16, wr[1] + dd[1] * 16]; c.px(R(q[0]), R(q[1]), "E") } // la estela del golpe
  L(at(-3), at(16), "e", 2); L(at(-3, -0.6), at(15, -0.6), "E")   // la barra, con el brillo de un lado
  L(at(16), at(17.5, 2.2), "e"); L(at(17.5, 2.2), at(16.5, 3.5), "e") // la uña, curva
  L(at(-3), at(-4, -1.5), "e")                                     // la otra punta, achatada
  c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, JOSEFA ? ")" : "S")     // la mano encima
}
const LAMPS = {}
function lampRec(p, d) { if (!ANIM.full) return; LAMPS[ANIM.full + "_" + (ANIM.c.frame || 0)] = [R(p[0]) + 1, R(p[1]) + 1, Math.round(Math.atan2(-d[1], d[0]) * 100) / 100] }
// la linterna en la mano: cuerpo de metal a lo largo del antebrazo, el aro y el vidrio prendido; la mano la envuelve
function linternaMano(c, a0, wr) {
  const sh = 0, ang = a0[0] + a0[1], d = [Math.sin(ang), Math.cos(ang)], n = [-d[1], d[0]]
  const at = (s, o = 0) => [wr[0] + d[0] * s + n[0] * o, wr[1] + d[1] * s + n[1] * o]
  const L = (s0, s1, col, w = 1) => { const a = at(s0), b = at(s1); c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), col, w) }
  L(-2, 3, "E", 2); L(-2, 3, "e", 1)                       // cuerpo
  const h1 = at(3.5, -1.5), h2 = at(3.5, 1.5); c.line(R(h1[0]), R(h1[1]), R(h2[0]), R(h2[1]), "E", 1) // aro
  const g = at(4.5); c.px(R(g[0]), R(g[1]), "f"); const g2 = at(4.5, 1); c.px(R(g2[0]), R(g2[1]), "f") // vidrio
  c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, JOSEFA ? "(" : "s") // la mano encima
  lampRec(at(5), d)
}
function tomero(c, ps) {
  const JK = JOSEFA ? { j: "$", J: "%", q: "&" } : CUERO ? { j: "5", J: "6", q: "7" } : { j: "j", J: "J", q: "q" } // remera, lona o cuero
  const PN = JOSEFA ? ["*", "+", "="] : ["n", "N", "m"], SK = JOSEFA ? ["(", ")"] : ["s", "S"] // pantalón y piel
  const hip = [18 + (ps.hx || 0) + (ps.ox || 0), groundHip(ps) + (ps.oy || 0)]
  const lean = ps.lean || 0
  const neck = P(hip[0], hip[1], Math.PI - lean, 13)
  const sh = P(hip[0], hip[1], Math.PI - lean, 11)
  const leg = (th, kn, back) => {
    const knee = P(hip[0], hip[1], th, 8), ank = P(knee[0], knee[1], th - kn, 8)
    tube(c, hip, knee, 4, back ? PN[1] : PN[0], PN[1], back ? null : PN[2])
    tube(c, knee, ank, JOSEFA ? 3 : 4, back ? PN[1] : PN[0], PN[1], back || JOSEFA ? null : PN[2])
    const ax = R(ank[0]), ay = R(ank[1])
    if (JOSEFA) { // zapatilla y bolsillo cargo
      if (!back) { const m = P(hip[0], hip[1], th, 5); c.rect(R(m[0]) - 1, R(m[1]), 2, 2, "+") }
      c.rect(ax - 2, ay - 1, 5, 2, back ? "^" : "?"); c.hline(ax - 2, ay + 1, 7, back ? "^" : "?"); c.hline(ax - 1, ay + 2, 6, "^")
      if (!back) { c.px(ax + 1, ay - 1, "!"); c.px(ax + 2, ay, "!") }
      return
    }
    // bota
    c.rect(ax - 2, ay - 1, 5, 3, back ? "B" : "b"); c.rect(ax - 1, ay + 1, 6, 2, "B"); if (!back) c.px(ax + 3, ay + 1, "b")
  }
  const arm = (s, e, back) => {
    const el = P(sh[0], sh[1], s, 6), wr = P(el[0], el[1], s + e, 6)
    tube(c, sh, el, JOSEFA ? 3 : 4, back ? JK.J : JK.q, JK.J, null)
    if (JOSEFA) tube(c, el, wr, 2, back ? SK[1] : SK[0], SK[1], null); else tube(c, el, wr, 3, back ? JK.J : JK.q, JK.J, null)
    c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, back ? SK[1] : SK[0])
    return wr
  }
  if (JOSEFA) josefaColeta(c, R(neck[0]) + 1, R(neck[1]) - 4 + (ps.head || 0), ps) // la coleta va detrás de todo
  // atrás
  const G = ps.aim !== undefined ? aimGeom(sh, ps.aim) : null
  const armTo = (t, back) => { // brazo que llega a un punto (IK de dos huesos, codo hacia abajo)
    const dx = t[0] - sh[0], dy = t[1] - sh[1], d = Math.min(11.6, Math.hypot(dx, dy)), a0 = Math.atan2(dy, dx), k = Math.acos(d / 12)
    const e1 = [sh[0] + Math.cos(a0 + k) * 6, sh[1] + Math.sin(a0 + k) * 6], e2 = [sh[0] + Math.cos(a0 - k) * 6, sh[1] + Math.sin(a0 - k) * 6]
    const el = e1[1] > e2[1] ? e1 : e2, wr = [el[0] + Math.cos(Math.atan2(t[1] - el[1], t[0] - el[0])) * 6, el[1] + Math.sin(Math.atan2(t[1] - el[1], t[0] - el[0])) * 6]
    tube(c, sh, el, JOSEFA ? 3 : 4, back ? JK.J : JK.q, JK.J, null)
    if (JOSEFA) tube(c, el, wr, 2, back ? SK[1] : SK[0], SK[1], null); else tube(c, el, wr, 3, back ? JK.J : JK.q, JK.J, null)
    c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, back ? SK[1] : SK[0])
  }
  const PG = ps.pistol !== undefined ? pistolGeom(sh, ps.pistol, ps.reach, ps.lift) : null
  if (PG) armTo(PG.grip, true)
  else if (G) armTo(G.grip, true)
  else if (ps.grip && ps.grip[1]) armTo(ps.grip[1], true)
  else if (!ps.crossFront) { const wb = arm(ps.arms[1][0], ps.arms[1][1], true); if (BAR) barreta(c, wb, ps.barA ?? ps.arms[1][0] + ps.arms[1][1] + 0.35) }
  leg(ps.legs[1][0], ps.legs[1][1], true)
  if (ps.prone) { // torso y mochila acostados: se dibujan a lo largo del cuerpo
    const ux = (sh[0] - hip[0]) / 11, uy = (sh[1] - hip[1]) / 11, bk = [uy, -ux]
    const Q = (p, a, b) => [R(p[0] + ux * a + bk[0] * b), R(p[1] + uy * a + bk[1] * b)]
    const q1 = Q(hip, -1, 4), q2 = Q(hip, 12, 4), q3 = Q(hip, 12, -3), q4 = Q(hip, -1, -3)
    c.poly([...q1, ...q2, ...q3, ...q4], JK.j); c.line(...q1, ...q2, JK.J); c.line(...q4, ...q3, JK.q)
    if (!SINMOCHILA) {
    const m1 = Q(hip, 1, 4), m2 = Q(hip, 11, 4), m3 = Q(hip, 11, 9), m4 = Q(hip, 1, 9)
    c.poly([...m1, ...m2, ...m3, ...m4], "p"); c.line(...m4, ...m3, "o"); c.line(...m1, ...m4, "P")
    const r1 = Q(hip, -2, 4), r2 = Q(hip, -2, 7), r3 = Q(hip, 1, 7), r4 = Q(hip, 1, 4); c.poly([...r1, ...r2, ...r3, ...r4], "P")
    }
    leg(ps.legs[0][0], ps.legs[0][1], false)
  } else {
  // mochila (con un bulto a la espalda queda tapada)
  if (!SINMOCHILA && !ps.back) {
  const bx = R(sh[0]) - 8, by = R(sh[1]) - 1
  c.rect(bx, by, 6, 11, "p"); c.rect(bx, by, 6, 1, "o"); c.vline(bx, by + 1, 10, "P"); c.rect(bx + 1, by + 4, 4, 1, "P"); c.px(bx + 3, by + 5, "o")
  c.rect(bx - 1, by + 9, 7, 3, "P"); c.hline(bx, by + 9, 5, "o") // bolsa de dormir
  }
  // torso (campera)
  const t0 = [R(hip[0]), R(hip[1])], t1 = [R(sh[0]), R(sh[1])]
  if (JOSEFA) { // remera ajustada, camisa de jean atada a la cintura y bandolera
  c.poly([t1[0] - 3, t1[1] - 1, t1[0] + 3, t1[1] - 1, t0[0] + 3, t0[1] + 1, t0[0] - 3, t0[1] + 1], "$")
  c.line(t1[0] - 3, t1[1], t0[0] - 3, t0[1], "%"); c.line(t1[0] + 2, t1[1], t0[0] + 2, t0[1], "&")
  c.px(t1[0] + 3, t1[1] + 2, "&"); c.px(t1[0] + 3, t1[1] + 3, "&"); c.px(t1[0] + 1, t1[1] - 1, "("); c.px(t1[0] + 2, t1[1] - 1, "(")
  c.hline(t0[0] - 4, t0[1] - 1, 9, "@"); c.hline(t0[0] - 4, t0[1], 9, "<"); c.rect(t0[0] + 2, t0[1] - 1, 2, 2, ">")
  const bk = [Math.cos(lean), -Math.sin(lean)] // las mangas atadas cuelgan hacia atrás y abajo
  c.line(t0[0] - 4, t0[1], R(t0[0] - 4 - 2 * bk[0]), R(t0[1] + 6), "@"); c.line(t0[0] - 3, t0[1], R(t0[0] - 3 - bk[0]), R(t0[1] + 7), "<")
  c.line(t1[0] + 2, t1[1], t0[0] - 3, t0[1] - 2, "P")
  } else {
  c.poly([t1[0] - 4, t1[1] - 1, t1[0] + 4, t1[1] - 1, t0[0] + 4, t0[1] + 1, t0[0] - 4, t0[1] + 1], JK.j)
  c.line(t1[0] - 4, t1[1], t0[0] - 4, t0[1], JK.J)
  c.line(t1[0] + 3, t1[1], t0[0] + 3, t0[1], JK.q)
  // sombreado por bloques (prueba): sombra de atrás de 2 px y el hombro de adelante con un 4º tono, sin trama
  c.line(t1[0] - 3, t1[1] + 1, t0[0] - 3, t0[1] - 1, JK.J)
  c.rect(t1[0] + 2, t1[1] - 1, 2, 3, CUERO ? "#87665a" : "#aaa56f"); c.px(t1[0] + 1, t1[1] - 1, JK.q)
  c.line(t1[0] + 1, t1[1] + 1, t0[0] + 1, t0[1] - 1, CUERO ? "8" : JK.J)  // cierre (de metal en la de cuero)
  if (CUERO) { c.px(t1[0] + 2, t1[1] - 1, "7"); c.px(t1[0] + 3, t1[1], "7"); c.px(t1[0] - 2, t1[1] - 1, "6"); c.px(t1[0] + 2, t1[1] + 6, "8") } // solapa y botón
  c.hline(t0[0] - 4, t0[1] - 1, 9, "B"); c.px(t0[0] + 1, t0[1] - 1, "h")   // cinturón
  c.px(t1[0] + 2, t1[1] + 4, JK.J); c.px(t1[0] + 3, t1[1] + 4, JK.J)       // bolsillo
  if (!SINMOCHILA) c.line(t1[0] - 3, t1[1], t1[0] - 1, t1[1] + 7, "P")     // correa mochila
  }
  leg(ps.legs[0][0], ps.legs[0][1], false)
  if (ps.back) ps.back(c, hip, sh, lean) // lo que carga sobre la espalda (entre el cuerpo y el brazo de adelante)
  }
  // cabeza
  const hx = R(neck[0]) + 1, hy = R(neck[1]) - 4 + (ps.head || 0)
  if (JOSEFA) josefaCara(c, hx, hy); else {
  c.rect(hx - 1, hy + 2, 4, 3, "r"); c.px(hx - 2, hy + 4, "R")             // pañuelo
  c.rect(hx - 2, hy - 4, 6, 7, "s"); c.rect(hx - 2, hy - 4, 2, 7, "S"); c.px(hx + 4, hy - 1, "s") // cara y nariz
  c.px(hx + 2, hy - 2, "k"); c.px(hx + 1, hy - 3, "S"); c.hline(hx + 1, hy + 1, 3, "S"); c.px(hx - 1, hy - 1, "S"); c.px(hx - 1, hy, "s"); c.vline(hx - 2, hy - 3, 3, "B")               // ojo, barba
  c.px(hx + 1, hy + 2, "S"); c.px(hx + 3, hy + 2, "S")
  c.rect(hx - 6, hy - 5, 14, 2, "h"); c.hline(hx - 6, hy - 4, 14, "H")       // ala
  c.rect(hx - 3, hy - 9, 8, 4, "h"); c.hline(hx - 3, hy - 9, 8, "y"); c.hline(hx - 3, hy - 6, 8, "R") // copa y cinta
  c.px(hx - 3, hy - 8, "H"); c.px(hx - 3, hy - 7, "H")
  }
  // adelante
  if (ps.crossFront) { const w2 = arm(ps.arms[1][0], ps.arms[1][1], true); if (BAR) barreta(c, w2, ps.barA ?? ps.arms[1][0] + ps.arms[1][1], ps.estela); if (ps.fist2 && !BAR) c.rect(R(w2[0]) - 1, R(w2[1]) - 2, 4, 4, SK[1]) }
  if (PG) {
    drawPistol(c, PG, ps.flash)
    if (ps.linterna) { const LG = linternaGeom(PG); armTo(LG.hand, false); drawLinterna(c, PG, LG); const t = PG.at(4.5, 3.2); lampRec(t, PG.d); return }
    armTo(PG.support, false) // la otra mano envuelve la mano de la pistola
    const g = PG.grip; c.rect(R(g[0]) - 1, R(g[1]), 3, 2, SK[0]); c.px(R(g[0]) - 1, R(g[1]) + 1, SK[1])
    return
  }
  if (G) { drawAimedGun(c, G, ps.flash); armTo(G.fore, false); return }
  if (ps.grip && ps.grip[0]) { armTo(ps.grip[0], false); return }
  if (ps.lamp !== undefined) { // Cap. 3: el brazo estirado alumbra hacia donde apunta la palanca (0 = adelante, + = arriba)
    const la = [Math.PI / 2 + ps.lamp - 0.15, 0.15]; linternaMano(c, la, arm(la[0], la[1], false)); return }
  let a0 = ps.arms[0]
  if (LINT && !ps.prone && LAMP_ARM[ANIM.name.replace("tomero_", "")]) a0 = LAMP_ARM[ANIM.name.replace("tomero_", "")](ANIM.c, a0)
  const wr = arm(a0[0], a0[1], false)
  if (LINT) { linternaMano(c, a0, wr); return }
  if (ps.gunHand) { const gx = R(wr[0]), gy = R(wr[1]) - 1; c.hline(gx - 7, gy, 5, "w"); c.hline(gx - 2, gy, 4, "E"); c.hline(gx + 2, gy, 9, "e"); c.hline(gx + 3, gy + 1, 4, "w") }
  if (ps.gun) { // escopeta apoyada en el hombro, apuntando adelante
    const gx = R(sh[0]) - 3, gy = R(sh[1]) + 3 + (ps.gunY || 0)
    c.rect(gx, gy, 5, 3, "w"); c.px(gx, gy + 3, "w")                         // culata
    c.rect(gx + 5, gy, 6, 2, "e"); c.hline(gx + 5, gy, 6, "E")               // cajón
    c.rect(gx + 11, gy, 9, 1, "e"); c.rect(gx + 11 - (ps.pump || 0), gy + 1, 5, 1, "w"); c.px(gx + 16, gy + 1, "e")        // caño y guardamano (corredera)
    if (ps.flash) { const fx = gx + 20, fy = gy; c.rect(fx, fy - 1, 3, 3, "f"); c.px(fx + 3, fy, "F"); c.px(fx + 4, fy, "F"); c.px(fx + 1, fy - 2, "F"); c.px(fx + 1, fy + 2, "F"); if (ps.flash > 1) { c.px(fx + 5, fy - 1, "F"); c.px(fx + 5, fy + 1, "F") } }
  }
  if (ps.fist) c.rect(R(wr[0]) - 1, R(wr[1]) - 2, 4, 4, SK[0])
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
animT("tomero_quieto", { ...T, frames: 6, fps: 5 }, (c) => {
  const b = Math.sin(c.phase * Math.PI * 2)
  tomero(c, { hy: b > 0.3 ? 0 : 1, legs: [[0.1, 0.05], [-0.12, 0.05]], arms: [[0.12 + b * .03, 0.25], [-0.1, 0.2]], head: b > 0.3 ? 0 : 1 })
})
animT("tomero_camina", { ...T, frames: 12, fps: 14 }, (c) => tomero(c, walkPose12(c.frame)))
// Cap. 3: Josefa baja y sube la escalera del edificio (escalones de 8 de pisada y 5 de alto). El cuerpo queda quieto
// en el cuadro y el juego lo corre en diagonal; los pies se calculan con IK: el que apoya queda clavado en su
// escalón (en el cuadro va para atrás y para arriba al bajar) y el otro pasa por encima del borde y busca el siguiente.
function ikLeg(fx, fy) { const d = Math.min(15.8, Math.hypot(fx, fy)), phi = Math.atan2(fx, fy), b = Math.acos(d / 16); return [phi + b, 2 * b] }
function stairPose(f, down) {
  const ease = (v) => v * v * (3 - 2 * v)
  const foot = (u) => { // u en [0, 2): apoya en [0, 1), pasa en [1, 2)
    if (u < 1) return down ? [4 - 8 * u, 15 - 5 * u] : [4 - 8 * u, 10 + 5 * u]
    const v = u - 1
    return down ? [-4 + 8 * ease(v), 10 + 5 * v * v - 2.5 * Math.sin(Math.PI * v)] : [-4 + 8 * ease(v), 15 - 5 * v - 4 * Math.sin(Math.PI * v)]
  }
  const u = f / 4, a = foot(u % 2), b = foot((u + 1) % 2), sw = Math.sin(u * Math.PI)
  const arm = (k) => [0.05 + 0.25 * k, 0.4]
  return { hy: R(down ? Math.abs(sw) * 1 : -Math.abs(sw) * 1), lean: down ? -0.02 : 0.22, legs: [ikLeg(...a), ikLeg(...b)], arms: [arm(-sw), arm(sw)], head: down ? 1 : 0 }
}
// solo Josefa con la linterna (la cutscene de la escalera)
const animL = (name, o, fn) => { const full = name.replace("tomero_", "josefal_"), run = (c) => { SINMOCHILA = true; JOSEFA = true; LINT = true; ANIM = { name, full, c }; try { return fn(c) } finally { SINMOCHILA = false; JOSEFA = false; LINT = false } }
  anim(full, o, run); LAMPREG.push([full, o.frames || 1, run]) }
animL("tomero_baja", { ...T, frames: 8, fps: 8 }, (c) => tomero(c, stairPose(c.frame, true)))
animL("tomero_sube", { ...T, frames: 8, fps: 8 }, (c) => tomero(c, stairPose(c.frame, false)))
// Cap. 4, la bajada (pedido de Cris): en el 2º dos poseídos agarran a la rubia y Josefa la agarra de la muñeca y tira.
// La mano de atrás (la lejana) agarra la muñeca, la de adelante alumbra con la linterna hacia el forcejeo. Se echa para atrás
// con las rodillas flojas y los talones clavados; en cada tirón el cuerpo se va un poco más para atrás. 8 cuadros en loop.
// TIRA_MANO: dónde queda la mano que agarra (píxeles del cuadro sin el borde): el juego pone ahí la muñeca de la rubia.
const tiraPose = (lean, hx, hy, legs, mano, lamp, head) => {
  const hip = [18 + hx, 30 + hy], sh = [hip[0] + Math.sin(lean) * 11, hip[1] - Math.cos(lean) * 11]
  return { lean, hx, hy, legs, grip: [null, [sh[0] + mano[0], sh[1] + mano[1]]], lamp, head, arms: [[0, 0], [0, 0]] } }
const TIRA = (f) => { const p = f / 8 * Math.PI * 2, j = Math.sin(p), k = Math.max(0, Math.sin(p * 2 + 0.6)) // el tirón: dos sacudones por vuelta
  return tiraPose(-0.2 - 0.1 * j - 0.06 * k, R(-1 - 1.2 * j), 2 + R(0.6 + 0.6 * j), [[0.62 + 0.05 * j, 0.12], [-0.42 - 0.06 * j, 0.62 + 0.1 * j]], [11.2 - 0.8 * j - k, 2 + 0.5 * j], -0.32 - 0.05 * j, R(0.5 + 0.6 * j)) }
animL("tomero_tira", { ...T, frames: 8, fps: 10 }, (c) => tomero(c, TIRA(c.frame)))
// la arranca: un tirón fuerte, el brazo pasa la muñeca de la rubia por delante del cuerpo hacia atrás, la suelta y Josefa
// se afirma para tirar. 7 cuadros, queda en el último.
const ARRANCA = [
  [-0.32, -2, 3, [[0.65, 0.1], [-0.45, 0.7]], [10.5, 2], -0.3, 1], [-0.5, -3, 4, [[0.7, 0.05], [-0.55, 0.9]], [8, 4], -0.2, 1],
  [-0.55, -4, 4, [[0.55, 0.15], [-0.6, 1.0]], [3, 6], -0.1, 0], [-0.4, -4, 3, [[0.4, 0.25], [-0.5, 0.8]], [-3, 7], 0, 0],
  [-0.15, -3, 3, [[0.35, 0.3], [-0.4, 0.6]], [-4, 9], -0.1, 1], [0.05, -2, 2, [[0.4, 0.35], [-0.35, 0.4]], [1, 10], -0.2, 1], [0.12, -2, 2, [[0.45, 0.4], [-0.35, 0.3]], [3, 10], -0.25, 1]]
animL("tomero_arranca", { ...T, frames: 7, fps: 14, loop: false }, (c) => tomero(c, tiraPose(...ARRANCA[c.frame])))
animT("tomero_corre", { ...T, frames: 16, fps: 20 }, (c) => tomero(c, runPose16(c.frame)))
// salto: 0 impulso, 1 despegue, 2 subida recogido, 3 cima, 4 caída, 5 aterrizaje
animT("tomero_salta", { ...T, frames: 6, fps: 10, loop: false }, (c) => {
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
animT("tomero_guardia", { ...T, frames: 4, fps: 6 }, (c) => { const b = [0, 1, 1, 0][c.frame]
  tomero(c, { lean: 0.12, hy: 1 + b, legs: STANCE, arms: GUARD, head: b }) })
animT("tomero_jab", { ...T, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.1, 0.06, 0.2, 0.22, 0.12][f], hx: [0, -1, 2, 3, 1][f], hy: 1, legs: STANCE,
    arms: [[[0.5, 1.95], [0.35, 2.2], [1.4, 0.35], [1.55, 0.05], [0.9, 1.2]][f], GUARD[1]], fist: f === 2 || f === 3 }) })
animT("tomero_gancho", { ...T, frames: 6, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.3, 0.22, 0.02, -0.05, 0.1][f], hx: [0, 0, 2, 4, 4, 1][f], hy: [1, 4, 3, 0, 0, 1][f], legs: [[0.45, [0.35, 0.9, 0.7, 0.3, 0.3, 0.35][f]], [-0.45, [0.12, 0.6, 0.4, 0.1, 0.1, 0.12][f]]],
    arms: [[0.55, 1.9], [[0.75, 1.75], [0.15, 1.9], [0.7, 1.95], [1.7, 1.25], [2.0, 1.0], [0.9, 1.6]][f]], crossFront: f >= 2 && f <= 4, fist2: f === 3 || f === 4 }) })
animT("tomero_patada", { ...T, frames: 7, fps: 16, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.05, -0.12, -0.32, -0.34, -0.15, 0.08][f], hx: [0, 0, -1, -2, -2, -1, 0][f], hy: [1, 0, 0, 0, 0, 0, 1][f],
    legs: [[[0.45, 0.35], [1.25, 2.3], [1.45, 1.7], [1.68, 0.1], [1.7, 0.0], [1.3, 2.0], [0.45, 0.4]][f], [-0.2, 0.08]],
    arms: [[[0.5, 1.95], [0.6, 1.8], [0.2, 1.6], [-0.4, 1.3], [-0.45, 1.3], [0.2, 1.7], [0.5, 1.95]][f], [[0.75, 1.75], [0.9, 1.5], [1.2, 1.2], [1.4, 0.9], [1.4, 0.9], [1.0, 1.4], [0.75, 1.75]][f]] }) })
// escopeta: apunta, dispara, retroceso, corredera atrás, corredera adelante, firme
animT("tomero_escopeta", { ...T, frames: 6, fps: 12, loop: false }, (c) => {
  const f = c.frame
  tomero(c, { lean: [0.05, -0.08, -0.14, -0.04, 0.02, 0.05][f], hx: [0, -1, -2, -1, 0, 0][f], legs: [[0.3, 0.2], [-0.3, 0.1]],
    arms: [[[1.35, 0.25], [1.4, 0.2], [1.5, 0.1], [1.25, 0.55], [1.35, 0.25], [1.35, 0.25]][f], [1.1, 0.7]], gun: true, gunY: [0, -1, -2, -1, 0, 0][f], flash: [0, 2, 1, 0, 0, 0][f], pump: [0, 0, 0, 3, 0, 0][f], hy: 1 })
})
animT("tomero_golpeado", { ...T, frames: 3, fps: 10 }, (c) => {
  const f = c.frame
  tomero(c, { lean: [-0.2, -0.4, -0.3][f], hx: [-1, -3, -2][f], legs: [[0.4, 0.5], [-0.2, 0.3]], arms: [[-0.9, 0.4], [-1.2, 0.3]], hy: 2, head: 1 })
})
// lo agarra un poseído: se echa para atrás, lo sostiene del pecho con los dos brazos y forcejea
animT("tomero_agarrado", { ...T, frames: 6, fps: 9 }, (c) => { const f = c.frame
  tomero(c, { lean: [-0.25, -0.32, -0.4, -0.36, -0.28, -0.24][f], hx: [-1, -2, -3, -2, -1, -1][f], hy: 2, legs: [[0.5, 0.45], [-0.55, 0.2]],
    arms: [[[1.35, 0.7], [1.3, 0.8], [1.2, 0.95], [1.25, 0.9], [1.35, 0.7], [1.4, 0.6]][f], [[1.6, 0.6], [1.55, 0.7], [1.45, 0.85], [1.5, 0.8], [1.6, 0.6], [1.65, 0.5]][f]],
    head: [0, 1, 2, 1, 0, 0][f], fist: true }) })
// el empujón: junta fuerza, estira los brazos de golpe y vuelve a la guardia
animT("tomero_empuja", { ...T, frames: 6, fps: 14, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [-0.2, 0.05, 0.38, 0.42, 0.25, 0.12][f], hx: [-2, -1, 3, 4, 2, 0][f], hy: [3, 3, 1, 1, 1, 1][f],
    legs: [[[0.5, 0.6], [0.55, 0.7], [0.75, 0.5], [0.8, 0.45], [0.6, 0.4], [0.45, 0.35]][f], [[-0.5, 0.3], [-0.5, 0.25], [-0.7, 0.05], [-0.7, 0.05], [-0.55, 0.1], [-0.42, 0.12]][f]],
    arms: [[[1.0, 1.5], [0.8, 1.8], [1.55, 0.1], [1.6, 0.0], [1.2, 0.8], [0.5, 1.95]][f], [[1.2, 1.4], [1.0, 1.7], [1.7, 0.1], [1.75, 0.0], [1.3, 0.8], [0.75, 1.75]][f]], crossFront: f >= 2 && f <= 3, fist: true, fist2: f >= 2 && f <= 3 }) })
// ---------------- EL VOLANTE DE LA COMPUERTA ----------------
// Lo que hace un tomero: se para al lado de la compuerta, se inclina sobre el volante y lo gira
// con las dos manos, empujando con el cuerpo, una media vuelta por vez. El volante lo dibuja el juego
// (está en la acequia, delante de Tomero); acá van las manos sobre su aro.
// Volante en el cuadro de Tomero: centro (32, 31), radio 6 de ancho y 2,5 de alto (visto un poco desde arriba).
const VOL = { x: 32, y: 31, rx: 6, ry: 2.5, paso: Math.PI * 0.8 }
const rim = (a, up = 0) => [VOL.x + VOL.rx * Math.cos(a), VOL.y + VOL.ry * Math.sin(a) - up]
const lerp2 = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]
const A0 = Math.PI * 0.9 // mano de adelante: arranca a la izquierda del aro, del lado de la cámara
const volBody = { lean: 0.72, hx: 3, hy: 3, legs: [[0.55, 0.75], [-0.5, 0.2]], head: 1 }
// agarrar el volante: se acerca, se inclina y apoya las manos
animT("tomero_volante_toma", { ...T, frames: 4, fps: 12, loop: false }, (c) => { const f = c.frame, t = [0, .35, .75, 1][f]
  const rest0 = [22, 40], rest1 = [19, 40]
  tomero(c, { lean: 0.1 + (volBody.lean - 0.1) * t, hx: Math.round(volBody.hx * t), hy: Math.round(volBody.hy * t), head: f > 1 ? 1 : 0,
    legs: [[0.1 + 0.45 * t, 0.05 + 0.7 * t], [-0.12 - 0.38 * t, 0.05 + 0.15 * t]],
    grip: [lerp2(rest0, rim(A0, f === 2 ? 1 : 0), t), lerp2(rest1, rim(A0 + Math.PI, f === 2 ? 1 : 0), t)], arms: [[0.1, 0.3], [-0.1, 0.2]] }) })
// una media vuelta (cada toque de ACCIÓN): empuja con el cuerpo (cuadros 0-5) y vuelve a agarrar (6-7)
animT("tomero_volante", { ...T, frames: 8, fps: 16, loop: false }, (c) => { const f = c.frame
  const ph = f <= 5 ? f / 5 : 1 - (f - 5) / 3 // avance de las manos sobre el aro; en 6-7 vuelven
  const a = A0 - VOL.paso * ph, up = f >= 6 ? 2 : 0
  const push = Math.sin(Math.min(1, f / 5) * Math.PI) // el peso va adelante a mitad de la vuelta
  tomero(c, { ...volBody, lean: volBody.lean + 0.1 * push, hx: volBody.hx + Math.round(push * 2), hy: volBody.hy + (f === 2 || f === 3 ? 1 : 0),
    legs: [[0.55 + 0.1 * push, 0.75 + 0.15 * push], [-0.5 - 0.12 * push, 0.2 - 0.1 * push]], head: f >= 2 && f <= 4 ? 2 : 1,
    grip: [rim(a, up), rim(a + Math.PI, up)], arms: [[0, 0], [0, 0]] }) })
// soltar: se endereza, se acomoda el sombrero y mira cómo corre el agua
animT("tomero_volante_suelta", { ...T, frames: 6, fps: 9, loop: false }, (c) => { const f = c.frame, t = [0, .4, .8, 1, 1, 1][f]
  const lean = volBody.lean * (1 - t) + 0.05 * t, hx = Math.round(volBody.hx * (1 - t)), hy = Math.round(volBody.hy * (1 - t))
  const hip = [18 + hx, 30 + hy], neck = P(hip[0], hip[1], Math.PI - lean, 13), hat = [Math.round(neck[0]) + 4, Math.round(neck[1]) - 9]
  const front = f < 2 ? lerp2(rim(A0 - VOL.paso), [24, 34], t) : f < 5 ? [hat[0] + (f === 3 ? 1 : 0), hat[1] + (f === 4 ? 1 : 0)] : [23, 40]
  tomero(c, { lean, hx, hy, head: f >= 3 ? 0 : 1, legs: [[0.55 * (1 - t) + 0.1 * t, 0.75 * (1 - t) + 0.05 * t], [-0.5 * (1 - t) - 0.12 * t, 0.2 * (1 - t) + 0.05 * t]],
    grip: [front, f < 2 ? lerp2(rim(A0 - VOL.paso + Math.PI), [19, 40], t) : null], arms: [[0.1, 0.3], [-0.1, 0.2]] }) })
// el volante de hierro, visto un poco desde arriba: aro, 4 rayos, cubo y una manija. 16 cuadros = una vuelta.
pal({ "1": "#3a3d44", "2": "#6a6f78", "3": "#9aa0a8", "4": "#7a4a2a" })
anim("volante", { w: 16, h: 9, frames: 16, fps: 12 }, (c) => {
  const cx = 7.5, cy = 4, rx = 6.5, ry = 3, a0 = -c.frame / 16 * Math.PI * 2
  const pt2 = (a, r = 1) => [Math.round(cx + rx * r * Math.cos(a)), Math.round(cy + ry * r * Math.sin(a))]
  for (let i = 0; i < 48; i++) { const a = i / 48 * Math.PI * 2, [x, y] = pt2(a); c.px(x, y + 1, "1") } // sombra del aro
  for (let k = 0; k < 4; k++) { const a = a0 + k * Math.PI / 2, [x, y] = pt2(a, .95); c.line(Math.round(cx), Math.round(cy), x, y, Math.sin(a) > 0 ? "2" : "1") }
  for (let i = 0; i < 48; i++) { const a = i / 48 * Math.PI * 2, [x, y] = pt2(a); c.px(x, y, Math.sin(a) > 0.2 ? "3" : Math.sin(a) < -0.4 ? "1" : "2") }
  c.rect(Math.round(cx) - 1, Math.round(cy) - 1, 2, 2, "1"); c.px(Math.round(cx), Math.round(cy) - 1, "3")
  const [hx, hy] = pt2(a0 + Math.PI / 4); c.vline(hx, hy - 2, 2, "4"); c.px(hx, hy - 3, "4")              // manija de madera
  const [rx1, ry1] = pt2(a0 + 2.6); c.px(rx1, ry1, "4")                                                 // óxido
})
animT("tomero_agachado", { ...T, frames: 1 }, (c) => {
  tomero(c, { lean: 0.35, legs: [[1.4, 2.4], [0.9, 2.2]], arms: [[0.6, 0.8], [0.3, 0.9]], hy: 8 })
})
animT("tomero_cae", { ...T, frames: 5, fps: 8, loop: false }, (c) => {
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
AIM_STAND.forEach((a, i) => animT("tomero_apunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...standAim(a), flash: c.frame })))
AIM_CROUCH.forEach((a, i) => animT("tomero_agapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...crouchAim(a), flash: c.frame })))
AIM_PRONE.forEach((a, i) => animT("tomero_tierrapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...proneP(a), flash: c.frame })))
// reptar: codo y rodilla del mismo lado avanzan juntos, después el otro lado; el cuerpo se arrastra
animT("tomero_repta", { ...TW, frames: 8, fps: 9 }, (c) => {
  const f = c.frame, ph = f / 8 * Math.PI * 2, k = Math.sin(ph), k2 = Math.sin(ph + Math.PI)
  const thA = -1.55 + 0.55 * Math.max(0, k), thB = -1.55 + 0.55 * Math.max(0, k2) // la rodilla sube hacia adelante
  const arm = (q) => q > 0 ? [1.25 + 0.35 * q, 0.2 + 0.3 * (1 - q)] : [0.55 - 0.25 * q, 1.2 + 0.2 * q] // estira y apoya / tira para atrás
  tomero(c, { ox: OX - 3, oy: OY, hy: 13, lean: 1.5 - 0.04 * Math.abs(k), prone: true, hx: Math.round(-k * 0.8),
    legs: [[thA, thA + 1.72], [thB, thB + 1.72]], arms: [arm(k2), arm(k)], gunHand: true, head: -1 + (Math.abs(k) > .7 ? 1 : 0) })
})
// Cuerpo a tierra SIN arma (con los puños): mismo cuerpo, sin escopeta; se apoya en los antebrazos.
const proneSin = (f = 0) => { const { aim, ...p } = proneP(0, f); return { ...p, arms: [[1.15, 0.9], [0.95, 1.0]] } }
animT("tomero_pecho", { ...TW, frames: 1 }, (c) => tomero(c, proneSin()))
animT("tomero_reptasin", { ...TW, frames: 8, fps: 9 }, (c) => {
  const f = c.frame, ph = f / 8 * Math.PI * 2, k = Math.sin(ph), k2 = Math.sin(ph + Math.PI)
  const thA = -1.55 + 0.55 * Math.max(0, k), thB = -1.55 + 0.55 * Math.max(0, k2)
  const arm = (q) => q > 0 ? [1.25 + 0.35 * q, 0.2 + 0.3 * (1 - q)] : [0.55 - 0.25 * q, 1.2 + 0.2 * q]
  tomero(c, { ox: OX - 3, oy: OY, hy: 13, lean: 1.5 - 0.04 * Math.abs(k), prone: true, hx: Math.round(-k * 0.8),
    legs: [[thA, thA + 1.72], [thB, thB + 1.72]], arms: [arm(k2), arm(k)], head: -1 + (Math.abs(k) > .7 ? 1 : 0) })
})
animT("tomero_tierrasin", { ...TW, frames: 4, fps: 12, loop: false }, (c) => {
  const f = c.frame
  if (f === 3) return tomero(c, proneSin())
  tomero(c, [
    { ox: OX, oy: OY, lean: 0.5, legs: [[1.4, 2.3], [0.6, 2.0]], arms: [[1.2, 0.5], [1.0, 0.6]], hy: 8 },
    { ox: OX, oy: OY, lean: 0.9, legs: [[0.5, 1.9], [-0.2, 1.6]], arms: [[1.9, 0.3], [1.7, 0.4]], hy: 9 },
    { ox: OX - 2, oy: OY, lean: 1.25, prone: true, legs: [[-0.7, 1.2], [-1.1, 0.6]], arms: [[2.3, 0.6], [2.1, 0.7]], hy: 12, head: -1 },
  ][f])
})
animT("tomero_tierra", { ...TW, frames: 4, fps: 12, loop: false }, (c) => { // de parado a cuerpo a tierra
  const f = c.frame
  if (f === 3) return tomero(c, proneP(0.05))
  tomero(c, [
    { ox: OX, oy: OY, lean: 0.5, legs: [[1.4, 2.3], [0.6, 2.0]], arms: [[1.2, 0.5], [1.0, 0.6]], hy: 8 },
    { ox: OX, oy: OY, lean: 0.9, legs: [[0.5, 1.9], [-0.2, 1.6]], arms: [[1.9, 0.3], [1.7, 0.4]], hy: 9 },
    { ox: OX - 2, oy: OY, lean: 1.25, prone: true, legs: [[-0.7, 1.2], [-1.1, 0.6]], arms: [[2.3, 0.6], [2.1, 0.7]], hy: 12, head: -1 },
  ][f])
})
// ---------------- JOSEFA CON PISTOLA ----------------
// Animaciones solo de ella: guardia con la pistola baja, disparo con retroceso, apuntar parada (8 ángulos),
// agachada (7) y cuerpo a tierra (2), y reptar con la pistola en la mano.
const animJ = (name, o, fn) => { const run = (c) => { SINMOCHILA = true; JOSEFA = true; ANIM = { name, full: name, c }; try { return fn(c) } finally { SINMOCHILA = false; JOSEFA = false } }
  anim(name, o, run); if (/josefa_l/.test(name)) LAMPREG.push([name, o.frames || 1, run])
  // Cap. 4: lo que se hace con la pistola sale otra vez con el revólver .38 ("josefar_*"); la linterna queda en el mismo lugar
  if (/^josefa_(linterna$|lcamina$|lapunta|lagapunta|ptierrapunta|lpcamina)/.test(name)) anim(name.replace("josefa_", "josefar_"), o, (c) => { REV = true; try { return run(c) } finally { REV = false } }) }
animJ("josefa_pistola", { ...TW, frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2)
  tomero(c, { ox: OX, oy: OY, hy: b > 0.3 ? 0 : 1, lean: 0.05, legs: [[0.3, 0.15], [-0.3, 0.1]], pistol: -0.75, reach: 7.5, head: b > 0.3 ? 0 : 1 }) })
animJ("josefa_pistola_tiro", { ...TW, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { ox: OX, oy: OY, hy: 1, lean: [0.1, 0.02, 0.04, 0.08, 0.1][f], hx: [0, -1, -1, 0, 0][f], legs: [[0.4, 0.3], [-0.4, 0.1]],
    pistol: [0, 0.35, 0.2, 0.07, 0][f], reach: [11.4, 10, 10.5, 11, 11.4][f], flash: f === 1 ? 1 : 0, head: f === 1 ? 1 : 0 }) })
const PSTAND = (a) => ({ ox: OX, oy: OY, hy: 2, lean: 0.16 - 0.1 * a, legs: [[0.45, 0.45], [-0.35, 0.25]], pistol: a, head: a > 0.8 ? -1 : 1 }) // Weaver: rodillas flojas, el cuerpo hacia el arma
const PCROUCH = (a) => ({ ox: OX, oy: OY, hy: 6, lean: 0.15 - 0.1 * a, legs: [[1.3, 1.3], [0.0, 1.57]], pistol: a })
const PPRONE = (a) => { const { aim, ...p } = proneP(0); return { ...p, pistol: a, reach: 10, lift: 0 } }
AIM_STAND.forEach((a, i) => animJ("josefa_papunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...PSTAND(a), flash: c.frame })))
AIM_CROUCH.forEach((a, i) => animJ("josefa_pagapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...PCROUCH(a), flash: c.frame })))
AIM_PRONE.forEach((a, i) => animJ("josefa_ptierrapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...PPRONE(a), flash: c.frame })))
animJ("josefa_pcamina", { ...TW, frames: 12, fps: 12 }, (c) => { const w = walkPose12(c.frame) // camina apuntando
  tomero(c, { ...w, ox: OX, oy: OY, lean: 0.12, pistol: 0.03 * Math.sin(c.phase * Math.PI * 4), head: 1 }) })
// Con linterna (técnica Harries): las mismas posturas, la mano de apoyo lleva la linterna prendida.
animJ("josefa_linterna", { ...TW, frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2)
  tomero(c, { ox: OX, oy: OY, hy: b > 0.3 ? 1 : 2, lean: 0.14, legs: [[0.45, 0.45], [-0.35, 0.25]], pistol: 0.02 * b, linterna: true, head: 1 }) })
animJ("josefa_linterna_tiro", { ...TW, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { ox: OX, oy: OY, hy: 2, lean: [0.14, 0.06, 0.08, 0.12, 0.14][f], hx: [0, -1, -1, 0, 0][f], legs: [[0.45, 0.45], [-0.35, 0.25]], linterna: true,
    pistol: [0, 0.35, 0.2, 0.07, 0][f], reach: [11.4, 10, 10.5, 11, 11.4][f], flash: f === 1 ? 1 : 0, head: 1 }) })
AIM_STAND.forEach((a, i) => animJ("josefa_lapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...PSTAND(a), linterna: true, flash: c.frame })))
AIM_CROUCH.forEach((a, i) => animJ("josefa_lagapunta" + i, { ...TW, frames: 2, fps: 1 }, (c) => tomero(c, { ...PCROUCH(a), linterna: true, flash: c.frame })))
animJ("josefa_lcamina", { ...TW, frames: 12, fps: 12 }, (c) => { const w = walkPose12(c.frame)
  tomero(c, { ...w, ox: OX, oy: OY, lean: 0.12, pistol: 0.03 * Math.sin(c.phase * Math.PI * 4), linterna: true, head: 1 }) })
// Cap. 3: apuntar con la palanca. Con la linterna sola (parada y caminando) y con la pistola caminando, en los 8 ángulos de AIM_STAND.
const LMIRA = (a, b) => ({ ox: OX, oy: OY, hy: b > 0.3 ? 0 : 1, lean: 0.06 - 0.04 * a, legs: [[0.1, 0.05], [-0.12, 0.05]], arms: [[0, 0], [-0.1, 0.2]], lamp: a, head: a > 0.8 ? -1 : 1 })
AIM_STAND.forEach((a, i) => animJ("josefa_lmira" + i, { ...TW, frames: 6, fps: 5 }, (c) => tomero(c, LMIRA(a, Math.sin(c.phase * Math.PI * 2)))))
AIM_STAND.forEach((a, i) => animJ("josefa_lmcamina" + i, { ...TW, frames: 12, fps: 14 }, (c) => { const w = walkPose12(c.frame)
  tomero(c, { ...w, ox: OX, oy: OY, lamp: a + 0.03 * Math.sin(c.phase * Math.PI * 4), head: a > 0.8 ? -1 : 1 }) }))
AIM_STAND.forEach((a, i) => animJ("josefa_lpcamina" + i, { ...TW, frames: 12, fps: 12 }, (c) => { const w = walkPose12(c.frame)
  tomero(c, { ...w, ox: OX, oy: OY, lean: 0.12 - 0.06 * a, pistol: a + 0.03 * Math.sin(c.phase * Math.PI * 4), linterna: true, head: a > 0.8 ? -1 : 1 }) }))
// boca del caño de cada cuadro de apuntar, en píxeles del cuadro (con el borde de 1 px): el juego tira la bala desde ahí
{
  const out = {}
  const geo = (ps) => { const hipX = 18 + (ps.hx || 0) + (ps.ox || 0), hipY = groundHip(ps) + (ps.oy || 0), lean = ps.lean || 0
    const sh = P(hipX, hipY, Math.PI - lean, 11); const m = aimGeom(sh, ps.aim).muzzle; return [Math.round(m[0]) + 1, Math.round(m[1]) + 1] }
  AIM_STAND.forEach((a, i) => out["tomero_apunta" + i] = geo(standAim(a)))
  AIM_CROUCH.forEach((a, i) => out["tomero_agapunta" + i] = geo(crouchAim(a)))
  AIM_PRONE.forEach((a, i) => out["tomero_tierrapunta" + i] = geo(proneP(a)))
  // pistola de Josefa (con y sin linterna: la boca del caño queda en el mismo lugar)
  const geoP = (ps) => { const hipX = 18 + (ps.hx || 0) + (ps.ox || 0), hipY = groundHip(ps) + (ps.oy || 0), lean = ps.lean || 0
    const sh = P(hipX, hipY, Math.PI - lean, 11); const m = pistolGeom(sh, ps.pistol, ps.reach, ps.lift).muzzle; return [Math.round(m[0]) + 1, Math.round(m[1]) + 1] }
  AIM_STAND.forEach((a, i) => out["josefa_papunta" + i] = out["josefa_lapunta" + i] = geoP(PSTAND(a)))
  AIM_CROUCH.forEach((a, i) => out["josefa_pagapunta" + i] = out["josefa_lagapunta" + i] = geoP(PCROUCH(a)))
  AIM_PRONE.forEach((a, i) => out["josefa_ptierrapunta" + i] = geoP(PPRONE(a)))
  // revólver: el caño es más largo
  const geoR = (ps) => { const hipX = 18 + (ps.hx || 0) + (ps.ox || 0), hipY = groundHip(ps) + (ps.oy || 0), lean = ps.lean || 0
    const sh = P(hipX, hipY, Math.PI - lean, 11); const m = pistolGeom(sh, ps.pistol, ps.reach, ps.lift).at(9, -1.4); return [Math.round(m[0]) + 1, Math.round(m[1]) + 1] }
  AIM_STAND.forEach((a, i) => out["josefar_lapunta" + i] = geoR(PSTAND(a)))
  AIM_CROUCH.forEach((a, i) => out["josefar_lagapunta" + i] = geoR(PCROUCH(a)))
  AIM_PRONE.forEach((a, i) => out["josefar_ptierrapunta" + i] = geoR(PPRONE(a)))
  console.log("MUZZLE " + JSON.stringify(out))
}

// ---------------- POSEÍDOS: viñatero, mujer y gordo ----------------
// Un mismo esqueleto con tres cuerpos. Puede perder la cabeza o las piernas (disparos a la cabeza o a las piernas).
const TYPES = {
  poseido: { wB: 4, wF: 3, legW: 4, armW: 3, shirt: ["c", "C", "x"], pants: ["t", "T"], head: "boina", hole: true },
  mujer:   { wB: 3, wF: 3, legW: 3, armW: 2, shirt: ["K", "M", "O"], pants: ["z", "Z"], head: "pelo", skirt: true },
  gordo:   { wB: 5, wF: 6, legW: 5, armW: 4, shirt: ["Y", "X", "x"], pants: ["t", "T"], head: "pelado", belly: true },
  vigilador: { wB: 4, wF: 4, legW: 4, armW: 3, shirt: ["{", "}", "|"], pants: ["-", "'"], head: "gorra", boots: true, badge: true },
  // Cap. 3, piso 6: la vecina del 6 A, una viejita. Encorvada, rodete blanco, saquito de lana lila sobre la bata
  // floreada, medias color piel caídas y pantuflas rosas. Flaquita: brazos y piernas finitos.
  viejita: { wB: 3, wF: 3, legW: 3, armW: 2, shirt: ["#6e5a80", "#4a3a5a", "#8f7aa2"], pants: ["#b9a088", "#8c7562"], head: "rodete", skirt: true,
    skirtC: ["#7a8a9c", "#55606e"], flores: ["#d8c25a", "#d98aa0"], pantuflas: ["#d98aa0", "#a8607a"], encorvada: 0.3 },
  // Cap. 4, piso 5: don Rubén, el encargado del edificio. Grandote (todo 1,2 veces más grande), mameluco azul con
  // el parche del nombre, borceguíes, pelado con bigote y la llave inglesa en la mano. Es el jefe del piso.
  encargado: { wB: 5, wF: 6, legW: 5, armW: 4, shirt: ["#4a5a72", "#323e52", "#6a7c96"], pants: ["#3e4c62", "#262f3f"], head: "pelado", belly: true, boots: true,
    bigote: "#3a2e26", parche: "#e8e4d8", llave: ["#a4aab2", "#5c6068", "#2a2c30"], big: 1.2 },
  // Cap. 4, el nuevo 5 B (pedido de Cris): una pareja joven. Ella ya está convertida y se lo está comiendo a él en el piso.
  // Ella: camisón largo rosa viejo manchado de sangre, pelo castaño largo y desordenado, descalza, la boca y el mentón con sangre.
  esposa: { wB: 3, wF: 3, legW: 3, armW: 2, shirt: ["#b98a8a", "#8a5e62", "#d8aaa6"], pants: ["#b98a8a", "#8a5e62"], head: "melena", skirt: true,
    skirtC: ["#a87a7c", "#7a5256"], peloC: ["#5a3a28", "#38241a", "#7a543a"], sangre: true, manchas: true },
  // Él: todavía vivo cuando Josefa entra (mordido en el cuello y el hombro), piyama a rayas celeste, descalzo, pelo corto
  // negro. La piel pálida (se está convirtiendo): sus cuadros salen con la piel cambiada (swap).
  marido: { wB: 4, wF: 4, legW: 4, armW: 3, shirt: ["#7c9cb8", "#56718a", "#a2bed6"], pants: ["#6a88a2", "#4a6278"], head: "corto", rayas: "#e2e8ee",
    peloC: ["#24201e", "#141210", "#3a3430"], herida: true, swap: { z: "#b8a898", Z: "#857565", x: "#a2bed6" } },
}
function poseido(c, ps, K = TYPES.poseido) {
  const hip = [18 + (ps.hx || 0) + (ps.ox || 0), groundHip(ps)], lean = (ps.lean ?? 0.35) + (K.encorvada && (ps.lean ?? .35) > 0 ? K.encorvada : 0)
  const sh = P(hip[0], hip[1], Math.PI - lean, 11), neck = P(hip[0], hip[1], Math.PI - lean, 12)
  const ux = (sh[0] - hip[0]) / 11, uy = (sh[1] - hip[1]) / 11, bk = [uy, -ux]
  const Q = (p, a, b) => [R(p[0] + ux * a + bk[0] * b), R(p[1] + uy * a + bk[1] * b)]
  const stump = (p) => { c.rect(R(p[0]) - 1, R(p[1]) - 1, 3, 3, "V"); c.px(R(p[0]), R(p[1]), "G") }
  const leg = (th, kn, back, gone) => {
    if (gone) { const k2 = P(hip[0], hip[1], th, 3); tube(c, hip, k2, K.legW, back ? K.pants[1] : K.pants[0], K.pants[1], null); stump(k2); return }
    const knee = P(hip[0], hip[1], th, 8), ank = P(knee[0], knee[1], th - kn, 8)
    tube(c, hip, knee, K.legW, back ? K.pants[1] : K.pants[0], K.pants[1], null); tube(c, knee, ank, Math.max(2, K.legW - 1), back ? (K.boots ? K.pants[1] : "Z") : K.skirt ? "z" : K.pants[0], K.boots ? K.pants[1] : "Z", null)
    const ax = R(ank[0]), ay = R(ank[1])
    if (K.boots) { c.rect(ax - 2, ay - 1, 5, 3, "'"); c.hline(ax - 1, ay + 1, 5, "-"); return } // borceguíes
    if (K.pantuflas) { c.rect(ax - 1, ay, 5, 2, back ? K.pantuflas[1] : K.pantuflas[0]); c.px(ax + 3, ay, K.pantuflas[1]); return } // pantuflas
    c.rect(ax - 1, ay, 4, 2, back ? "Z" : "z"); c.px(ax + 3, ay + 1, "Z") // descalzo
  }
  const arm = (s, e, back) => {
    const el = P(sh[0], sh[1], s, 6), wr = P(el[0], el[1], s + e, 7)
    tube(c, sh, el, K.armW, back ? K.shirt[1] : K.shirt[0], K.shirt[1], null); tube(c, el, wr, Math.max(2, K.armW - 1), back ? "Z" : "z", "Z", back ? null : "x")
    c.px(R(wr[0]) + 1, R(wr[1]) + 1, "Z"); c.px(R(wr[0]) + 2, R(wr[1]) + 2, "Z")       // dedos largos
    if (!back) { c.line(R(el[0]), R(el[1]), R(el[0]) - 2, R(el[1]) + 4, "v"); c.px(R(el[0]) - 2, R(el[1]) + 5, "u") } // zarcillo de parra
    if (!back && K.llave) { const a = s + e + 0.9, t = P(wr[0], wr[1], a, 9), m = P(wr[0], wr[1], a, 5) // la llave inglesa: mango y la boca
      c.line(R(wr[0]), R(wr[1]), R(t[0]), R(t[1]), K.llave[1], 2); c.line(R(wr[0]), R(wr[1]), R(m[0]), R(m[1]), K.llave[0], 1)
      c.rect(R(t[0]) - 2, R(t[1]) - 2, 5, 4, K.llave[1]); c.rect(R(t[0]) - 1, R(t[1]) - 2, 3, 2, K.llave[0]); c.px(R(t[0]), R(t[1]) + 1, K.llave[2]) }
  }
  if (K.head === "melena" && !ps.noHead) { const hx = R(neck[0]) + 2, hy = R(neck[1]) - 3 + (ps.head || 0), H = K.peloC, cae = Math.max(0, lean - 0.5) // pelo largo revuelto: cae por la espalda; agachada, cae hacia adelante
    c.rect(hx - 5, hy - 4, 5, 12 - R(cae * 4), H[0]); c.px(hx - 6, hy + 4, H[1]); c.px(hx - 5, hy + 8 - R(cae * 4), H[1]); c.px(hx - 3, hy + 9 - R(cae * 4), H[0]); c.px(hx - 4, hy - 1, H[2]); c.px(hx - 6, hy, H[0])
    if (cae > 0) { c.line(hx + 1, hy + 1, hx + 2, hy + 4 + R(cae * 5), H[0]); c.line(hx + 3, hy, hx + 4, hy + 3 + R(cae * 4), H[1]) } } // mechones que le cuelgan sobre la cara
  if (K.head === "pelo" && !ps.noHead) { const hx = R(neck[0]) + 2, hy = R(neck[1]) - 3 + (ps.head || 0); c.rect(hx - 5, hy - 4, 5, 11, "U"); c.px(hx - 6, hy + 5, "U"); c.px(hx - 5, hy + 7, "U") } // pelo largo atrás
  arm(ps.arms[1][0], ps.arms[1][1], true); leg(ps.legs[1][0], ps.legs[1][1], true, ps.noLegB)
  // torso
  const q1 = Q(hip, -1, K.wB), q2 = Q(hip, 11, K.wB), q3 = Q(hip, 11, -K.wF + (K.belly ? 2 : 0)), q4 = Q(hip, -1, -K.wF)
  c.poly([...q1, ...q2, ...q3, ...q4], K.shirt[0]); c.line(...q1, ...q2, K.shirt[1]); c.line(...Q(hip, 0, -K.wF + 1), ...Q(hip, 10, -K.wF + 1 + (K.belly ? 2 : 0)), K.shirt[2])
  if (K.belly) { const bc = Q(hip, 4, -K.wF + 1); c.ellipse(bc[0], bc[1], 3, 3, K.shirt[0]); c.px(bc[0] + R(-bk[0] * 2), bc[1] + R(-bk[1] * 2), "z"); const b2 = Q(hip, 2, -K.wF - 1); c.px(b2[0], b2[1], "z") } // panza que asoma
  if (K.badge) { const b = Q(hip, 8, -K.wF + 2); c.rect(b[0], b[1], 2, 2, "`"); const b2 = Q(hip, 0, 0); c.line(...Q(hip, 0, K.wB), ...Q(hip, 0, -K.wF), "'"); c.px(b2[0], b2[1], "`"); const r = Q(hip, 9, K.wB - 1); c.px(r[0], r[1], "'") } // escudo, cinturón y el handy en el hombro
  if (K.parche) { const b = Q(hip, 8, -K.wF + 3); c.rect(b[0], b[1], 3, 2, K.parche); const z1 = Q(hip, 10, -K.wF + 1), z2 = Q(hip, 0, -K.wF + 1); c.line(...z1, ...z2, K.shirt[1]) } // el parche con el nombre y el cierre del mameluco
  if (K.rayas) for (let a = 1; a < 11; a += 3) c.line(...Q(hip, a, K.wB - 1), ...Q(hip, a, -K.wF + 1), K.rayas) // piyama a rayas
  if (K.herida) { const h = Q(hip, 10, -1); c.rect(h[0] - 1, h[1] - 1, 4, 3, "Q"); c.px(h[0] + 1, h[1], "#5a1016"); const h2 = Q(hip, 7, -K.wF + 1); c.px(h2[0], h2[1], "Q"); c.px(h2[0], h2[1] + 1, "Q"); const h3 = Q(hip, 4, 1); c.px(h3[0], h3[1], "Q") } // el mordiscón en el cuello y la sangre que baja
  if (K.manchas) for (const [a, b] of [[8, -2], [6, -1], [3, 1], [9, 1]]) { const m = Q(hip, a, b); c.px(m[0], m[1], "Q") } // el camisón salpicado
  if (K.hole) { const hp = Q(hip, 5, 0); c.rect(hp[0] - 1, hp[1] - 1, 3, 3, "z"); c.px(hp[0], hp[1], "Z") }
  if (K.skirt && ps.kneel) { const SC = K.skirtC, L0 = ps.legs[0], kn = P(hip[0], hip[1], L0[0], 8), an = P(kn[0], kn[1], L0[0] - L0[1], 8) // de rodillas: el camisón cae sobre los muslos hasta el piso
    c.poly([R(hip[0]) - 4, R(hip[1]) - 2, R(hip[0]) + 3, R(hip[1]) - 2, R(kn[0]) + 2, R(kn[1]) + 1, R(an[0]) - 3, R(an[1]) + 1], SC[0]); c.line(R(an[0]) - 3, R(an[1]) + 1, R(kn[0]) + 2, R(kn[1]) + 1, SC[1]); c.line(R(hip[0]) - 4, R(hip[1]) - 2, R(an[0]) - 3, R(an[1]) + 1, SC[1])
    for (const [a, b] of [[0.3, 0.4], [0.6, 0.7]]) c.px(R(hip[0] + (kn[0] - hip[0]) * a), R(hip[1] + (an[1] - hip[1]) * b), "Q") }
  else if (K.skirt) { const SC = K.skirtC || ["K", "M"], s1 = Q(hip, 1, K.wB + 1), s2 = Q(hip, 1, -K.wF - 1), s3 = Q(hip, -8, -K.wF - 3), s4 = Q(hip, -8, K.wB + 2); c.poly([...s1, ...s2, ...s3, ...s4], SC[0]); c.line(...s4, ...s3, SC[1]); c.line(...s1, ...s4, SC[1])
    if (K.flores) for (const [a, b, i] of [[-2, 1, 0], [-5, -2, 1], [-3, -4, 0], [-6, 2, 1], [0, -1, 1]]) { const fp = Q(hip, a, b); c.px(fp[0], fp[1], K.flores[i]) } } // bata floreada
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
    if (ps.bite) { c.rect(hx + 1, hy, 4, 3 + (ps.bite > 1 ? 1 : 0), "k"); c.px(hx + 2, hy, "i"); c.px(hx + 4, hy, "i"); c.px(hx + 3, hy + 2 + (ps.bite > 1 ? 1 : 0), "i"); if (ps.blood) { c.px(hx + 2, hy + 3, "Q"); c.px(hx + 3, hy + 4, "Q"); c.px(hx + 4, hy + 1, "Q") } } // boca abierta, dientes
    c.line(hx - 2, hy - 1, hx - 2, hy + 2, "v")                                           // vena de parra en la cara
    if (K.head === "boina") { c.rect(hx - 3, hy - 6, 7, 2, "T"); c.hline(hx - 3, hy - 4, 8, "T"); c.px(hx + 4, hy - 5, "T") }
    if (K.head === "pelo") { c.rect(hx - 3, hy - 6, 8, 3, "U"); c.hline(hx - 3, hy - 6, 6, "W"); c.px(hx + 4, hy - 4, "U") }
    if (K.head === "gorra") { c.rect(hx - 3, hy - 7, 7, 3, "}"); c.hline(hx - 2, hy - 7, 5, "{"); c.hline(hx - 1, hy - 4, 7, "'"); c.px(hx + 1, hy - 6, "`") } // gorra con visera y escudito
    if (K.head === "rodete") { c.rect(hx - 3, hy - 6, 7, 3, "#d6d2c8"); c.hline(hx - 2, hy - 6, 5, "#eeeae0"); c.rect(hx - 6, hy - 7, 4, 4, "#d6d2c8"); c.px(hx - 5, hy - 6, "#eeeae0"); c.px(hx - 3, hy - 3, "#b4b0a6"); c.px(hx + 4, hy - 4, "#d6d2c8") // pelo blanco tirante con rodete atrás
      c.px(hx - 6, hy - 4, "#a8a49a"); c.px(hx + 1, hy + 3, "Z"); c.px(hx - 1, hy + 2, "Z") } // pelitos sueltos y arrugas
    if (K.head === "pelado") { c.hline(hx - 2, hy - 5, 6, "Z"); c.px(hx + 1, hy - 4, "V"); c.px(hx - 1, hy + 3, "Z"); c.px(hx, hy + 3, "Z") } // calva y papada
    if (K.head === "melena") { const H = K.peloC; c.rect(hx - 3, hy - 6, 8, 3, H[0]); c.hline(hx - 2, hy - 7, 5, H[0]); c.px(hx - 1, hy - 7, H[2]); c.px(hx + 2, hy - 6, H[2]); c.px(hx + 4, hy - 4, H[0]); c.px(hx + 5, hy - 5, H[1]); c.px(hx - 4, hy - 5, H[1]) }
    if (K.head === "corto") { const H = K.peloC; c.rect(hx - 3, hy - 6, 7, 3, H[0]); c.hline(hx - 2, hy - 7, 5, H[0]); c.px(hx, hy - 6, H[2]); c.rect(hx - 3, hy - 3, 2, 3, H[0]); c.px(hx + 4, hy - 5, H[1]); c.hline(hx, hy + 2, 3, "Z") } // corto, barba de un día
    if (K.sangre) { c.px(hx + 3, hy + 1, "Q"); c.px(hx + 2, hy + 2, "Q"); c.px(hx + 3, hy + 3, "Q"); c.px(hx + 1, hy + 3, "Q"); if (ps.chorrea) { c.vline(hx + 3, hy + 3, ps.chorrea, "Q"); c.px(hx + 2, hy + 3 + ps.chorrea, "Q") } } // la boca y el mentón con sangre
    if (K.bigote) { c.hline(hx + 1, hy, 4, K.bigote); c.px(hx + 4, hy + 1, K.bigote) } // bigote de encargado
  }
  arm(ps.arms[0][0], ps.arms[0][1], false)
}
const Z0 = { w: 44, h: 50, outline: "k" }
const ZW0 = { w: 56, h: 50, outline: "k" }, ZO = 6 // cuadros anchos para caídas y reptar (misma cadera relativa al centro)
const lerp = (a, b, t) => a + (b - a) * t
for (const [pre, K] of Object.entries(TYPES)) {
  const sp = K.belly ? 0.8 : K.skirt ? 1.15 : 1   // la mujer se mueve más rápido, el gordo más pesado
  const draw = K.big ? (c, ps) => poseido(scaled(c, K.big), ps, K) : (c, ps) => poseido(c, ps, K)
  const SW = K.swap ? { swap: K.swap } : {}, Z = { ...(K.big ? { w: 54, h: 60, outline: "k" } : Z0), ...SW }, ZW = { ...(K.big ? { w: 68, h: 60, outline: "k" } : ZW0), ...SW }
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
  // agarre: te alcanza, te toma de los hombros y tira tarascones al cuello
  anim(pre + "_muerde", { ...Z, frames: 6, fps: 9 }, (c) => {
    const f = c.frame
    draw(c, { lean: [0.42, 0.5, 0.62, 0.58, 0.46, 0.42][f], hx: [2, 3, 5, 4, 2, 2][f], hy: [0, 0, 1, 1, 0, 0][f], legs: [[0.45, 0.35], [-0.4, 0.15]],
      arms: [[[1.6, 0.45], [1.55, 0.5], [1.45, 0.6], [1.5, 0.55], [1.6, 0.45], [1.65, 0.4]][f], [[1.8, 0.35], [1.75, 0.4], [1.65, 0.5], [1.7, 0.45], [1.8, 0.35], [1.85, 0.3]][f]],
      head: [0, 1, 2, 2, 1, 0][f], bite: [1, 2, 2, 1, 0, 1][f], blood: f === 2 || f === 3 })
  })
  // lo empujan: sale despedido para atrás, trastabilla
  anim(pre + "_empujado", { ...Z, frames: 4, fps: 10, loop: false }, (c) => {
    const f = c.frame
    draw(c, { lean: [-0.25, -0.45, -0.3, 0.1][f], hx: [-2, -4, -3, -1][f], hy: [1, 2, 1, 1][f], legs: [[0.55, 0.6], [-0.2, 0.3]], arms: [[[0.4, 0.3], [-0.5, 0.4], [-0.3, 0.6], [0.6, 0.4]][f], [[0.2, 0.3], [-0.8, 0.3], [-0.6, 0.5], [0.4, 0.4]][f]], head: [1, 2, 1, 0][f] })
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

// Cap. 4, la bajada: los dos poseídos que tienen a la rubia tiran para atrás (pedido de Cris: forcejean con Josefa).
// Los brazos estirados adelante agarrándola, el cuerpo echado para atrás, los pies que patinan; de a ratos tira un tarascón.
for (const pre of ["poseido", "mujer"]) { const K = TYPES[pre]
  anim(pre + "_tira", { ...Z0, frames: 8, fps: 11 }, (c) => { const p = c.phase * Math.PI * 2, j = Math.sin(p), k = Math.max(0, Math.sin(p * 2 + 1.1)), m = c.frame === 2 || c.frame === 3 ? 2 : c.frame === 6 ? 1 : 0
    poseido(c, { lean: -0.12 - 0.12 * j + (m ? 0.25 : 0), hx: R(-1 - 1.3 * j), hy: 1 + R(0.6 * k), legs: [[0.58 + 0.06 * j, 0.15 + 0.1 * k], [-0.48 - 0.06 * j, 0.55 + 0.1 * j]],
      arms: [[1.6 + 0.12 * j - (m ? 0.2 : 0), 0.12 + 0.1 * k], [1.48 - 0.1 * j, 0.24]], head: m ? 2 : R(0.5 + 0.5 * j), bite: m, blood: m === 2 }, K) }) }

// ---------------- LA PAREJA DEL 5 B ----------------
// Pedido de Cris: al entrar, ella (ya convertida) está agachada comiéndose al marido, que está tirado boca arriba y todavía
// vive. Se le puede disparar mientras come. Si Josefa se acerca, él se levanta (ya convertido) y ella también.
// Mucho movimiento, que se vea real. Ella mira a la derecha, él tiene la cabeza a la izquierda (hacia ella).
{
  const KE = TYPES.esposa, KM = TYPES.marido, dE = (c, ps) => poseido(c, ps, KE), dM = (c, ps) => poseido(c, ps, KM)
  const ARR = { ox: ZO } // cuadros anchos (56x50)
  // ella come: de rodillas, encorvada sobre él. Muerde, tira para atrás con la cabeza (arranca), mastica, vuelve a bajar.
  // Los hombros suben y bajan, las manos lo tienen agarrado contra el piso. 16 cuadros.
  const COME = [ // [inclinación, cabeza, mordida, cadera x, brazo de adelante [hombro, codo], chorrea]
    [1.15, 2, 2, 2, [0.25, 0.55], 0], [1.2, 3, 2, 3, [0.2, 0.6], 0], [1.22, 3, 1, 3, [0.18, 0.62], 0], [1.1, 2, 2, 2, [0.3, 0.5], 1],
    [0.9, 0, 2, 1, [0.5, 0.4], 2], [0.72, -1, 1, 0, [0.7, 0.35], 3], [0.7, -1, 2, 0, [0.72, 0.3], 3], [0.76, 0, 1, 0, [0.65, 0.35], 2],
    [0.78, 0, 2, 0, [0.6, 0.4], 2], [0.75, 0, 1, 0, [0.62, 0.38], 3], [0.82, 1, 2, 1, [0.5, 0.45], 2], [0.95, 1, 1, 1, [0.4, 0.5], 1],
    [1.08, 2, 2, 2, [0.3, 0.55], 0], [1.18, 3, 2, 3, [0.22, 0.6], 0], [1.22, 3, 1, 3, [0.2, 0.6], 0], [1.18, 2, 2, 2, [0.24, 0.58], 0]]
  const KNEEL = [[1.0, 2.6], [0.85, 2.45]] // de rodillas: los muslos bajan hacia adelante, las canillas quedan acostadas en el piso
  anim("esposa_come", { ...ZW0, frames: 16, fps: 10 }, (c) => { const [ln, hd, bt, hx, af, ch] = COME[c.frame]
    dE(c, { ...ARR, lean: ln + 0.18, hy: 11, hx: hx - 4, kneel: true, legs: KNEEL, arms: [af, [af[0] - 0.15, af[1] + 0.1]], head: hd, bite: bt, blood: true, chorrea: ch })
    if (ch > 1) { const mx = 34 + hx, my = 34 + hd; c.line(mx, my, mx + 3, 46, "Q"); c.px(mx + 2, 44, "#5a1016") } }) // una tira de carne que se estira de la boca
  // se da cuenta y se levanta: levanta la cabeza de golpe, se para y queda encorvada hacia Josefa (7 cuadros, queda en el último)
  anim("esposa_levanta", { ...ZW0, frames: 7, fps: 12, loop: false }, (c) => { const f = c.frame, k = [0, 0.05, 0.2, 0.45, 0.7, 0.9, 1][f]
    const L = (a, b) => a + (b - a) * k
    dE(c, { ...ARR, kneel: f < 3, lean: [1.3, 0.6, 0.6, 0.7, 0.6, 0.5, 0.45][f], hy: R(L(11, 1)), hx: R(L(-4, 0)), legs: [[L(1.0, 0.3), L(2.6, 0.3)], [L(0.85, -0.45), L(2.45, 0.2)]],
      arms: [[L(0.3, 1.5), L(0.5, 0.3)], [L(0.2, 1.3), L(0.6, 0.4)]], head: [2, -2, -1, 0, 0, 1, 0][f], bite: f >= 1 && f <= 3 ? 2 : 1, blood: true, chorrea: f < 4 ? 2 : 1 }) })
  // él, tirado boca arriba y todavía vivo: el pecho sube y baja rápido, tiembla, levanta un brazo como pidiendo ayuda
  // y lo deja caer, gira la cabeza, patalea. Los ojos todavía no brillan (swap). 20 cuadros.
  const vivo = { ...ZW0, ...{ swap: { ...KM.swap, g: "#2a1a16", G: "#2a1a16" } } }
  anim("marido_tirado", { ...vivo, frames: 20, fps: 9 }, (c) => { const f = c.frame, p = c.phase * Math.PI * 2, resp = Math.sin(p * 5) // respira agitado
    const brazo = f < 10 ? [-0.2 - 0.9 * Math.sin(f / 10 * Math.PI), 0.4 + 0.5 * Math.sin(f / 10 * Math.PI)] : [-1.6 + 0.08 * Math.sin(f * 3), 0.25] // levanta el brazo y lo deja caer
    const pat = Math.sin(p * 2), tiem = f % 2 ? 1 : 0
    dM(c, { ...ARR, lean: -1.48 + 0.03 * resp, hx: -2 + tiem * (f > 12 ? 1 : 0), hy: 15 + (resp > 0.3 ? 0 : 1), legs: [[1.4 + 0.15 * pat, 0.5 + 0.3 * Math.max(0, pat)], [1.15 - 0.1 * pat, 0.4]],
      arms: [brazo, [-1.9, 0.2]], head: f % 7 < 3 ? 2 : 1, bite: f % 5 === 0 ? 1 : 0 }) })
  // se levanta (ya convertido): se sienta de golpe, se da vuelta, apoya una mano, se para torcido y queda encorvado. 12 cuadros.
  const LEV = [[-1.48, 15, [-1.6, 0.25], [-1.9, 0.2], [1.4, 0.5], [1.15, 0.4], 2], [-1.2, 14, [-0.6, 0.4], [-1.9, 0.2], [1.5, 0.4], [1.2, 0.4], 2],
    [-0.7, 13, [0.1, 0.5], [-0.8, 0.3], [1.6, 0.3], [1.3, 0.3], 1], [-0.2, 12, [0.6, 0.6], [0.3, 0.5], [1.65, 0.4], [1.4, 0.5], 1],
    [0.3, 12, [1.0, 0.5], [0.8, 0.6], [1.6, 1.2], [1.2, 1.6], 1], [0.7, 11, [1.2, 0.3], [1.0, 0.5], [1.5, 2.2], [1.0, 2.6], 2],
    [1.0, 9, [1.3, 0.2], [1.1, 0.3], [1.3, 2.4], [0.6, 2.2], 2], [1.05, 7, [1.3, 0.2], [0.9, 0.4], [1.0, 2.0], [0.3, 1.5], 1],
    [0.95, 5, [1.2, 0.3], [0.8, 0.4], [0.7, 1.4], [0.0, 1.0], 1], [0.8, 3, [1.2, 0.3], [0.9, 0.4], [0.5, 0.9], [-0.2, 0.6], 0],
    [0.6, 1, [1.2, 0.3], [1.0, 0.4], [0.4, 0.5], [-0.3, 0.3], 0], [0.45, 1, [1.1, 0.3], [0.9, 0.4], [0.3, 0.3], [-0.3, 0.2], 0]]
  anim("marido_levanta", { ...ZW0, ...{ swap: KM.swap }, frames: 12, fps: 10, loop: false }, (c) => { const [ln, hy, a0, a1, l0, l1, hd] = LEV[c.frame]
    dM(c, { ...ARR, lean: ln, hy, hx: c.frame < 3 ? -2 : 0, legs: [l0, l1], arms: [a0, a1], head: hd, bite: c.frame > 6 ? 2 : 0 }) })
}

// ---------------- ESPE ----------------
// Cap. 4: la nena del 5 A (7-8 años). Vestidito verde musgo con cuellito, pelo castaño claro largo, vincha roja,
// medias blancas y guillerminas. El mismo esqueleto que los grandes pero de chica: piernas de 6+6, torso de 8 y la
// cabeza grande. Mira a la derecha y pisa en y = 32 (cuadro de 24x34); el pelo largo se mueve con cada animación.
const LUP = { d: "#5f6b3a", D: "#3f4826", l: "#7f8c50", c: "#e8e0cc", s: "#e3b48c", S: "#b8865f", h: "#b07f4f", H: "#7d5632", y: "#d2a273",
  v: "#cc302b", V: "#86201c", m: "#f0ebde", M: "#bdb5a6", z: "#7a2b26", Z: "#4c1a17", o: "#2a1a14", p: "#e58c80" }
const LU = { w: 24, h: 34, outline: "k" }
function nena(c, ps) {
  const lean = ps.lean ?? 0.04, ank = ([th, kn]) => Math.cos(th) * 6 + Math.cos(th - kn) * 6
  const hip = [11 + (ps.hx || 0), 31 - (ps.lift || 0) - Math.max(ank(ps.legs[0]), ank(ps.legs[1])) + (ps.hy || 0)]
  const up = [Math.sin(lean), -Math.cos(lean)], bk = [-Math.cos(lean), -Math.sin(lean)] // hacia arriba del torso y hacia atrás
  const Q = (a, b) => [R(hip[0] + up[0] * a + bk[0] * b), R(hip[1] + up[1] * a + bk[1] * b)]
  const sh = [hip[0] + up[0] * 8, hip[1] + up[1] * 8], neck = [hip[0] + up[0] * 9, hip[1] + up[1] * 9]
  const hx = R(neck[0] + up[0] * 4 + (ps.hdx || 0)) + 1, hy = R(neck[1] + up[1] * 4 + (ps.head || 0)) // centro de la cara
  const leg = ([th, kn], back) => {
    const knee = P(hip[0], hip[1], th, 6), a = P(knee[0], knee[1], th - kn, 6)
    c.line(R(hip[0]), R(hip[1]), R(knee[0]), R(knee[1]), back ? LUP.S : LUP.s, 2)
    const mid = [(knee[0] + a[0]) / 2, (knee[1] + a[1]) / 2]
    c.line(R(knee[0]), R(knee[1]), R(mid[0]), R(mid[1]), back ? LUP.S : LUP.s, 2); c.line(R(mid[0]), R(mid[1]), R(a[0]), R(a[1]), back ? LUP.M : LUP.m, 2) // medias blancas
    const ax = R(a[0]), ay = R(a[1]); c.rect(ax - 1, ay, 4, 2, back ? LUP.Z : LUP.z); c.px(ax + 2, ay - 1, back ? LUP.Z : LUP.z) // guillerminas
  }
  const arm = ([s, e], back) => {
    const el = P(sh[0], sh[1], s, 4), wr = P(el[0], el[1], s + e, 4), sl = P(sh[0], sh[1], s, 2)
    c.line(R(sh[0]), R(sh[1]), R(el[0]), R(el[1]), back ? LUP.S : LUP.s, 2); c.line(R(el[0]), R(el[1]), R(wr[0]), R(wr[1]), back ? LUP.S : LUP.s, 2)
    c.line(R(sh[0]), R(sh[1]), R(sl[0]), R(sl[1]), back ? LUP.D : LUP.d, 2) // manguita
    c.px(R(wr[0]), R(wr[1]), back ? LUP.S : LUP.s)
  }
  // el pelo largo cae por la espalda: un mechón ancho que se hamaca (pelo: ángulo hacia atrás; 0 = derecho abajo)
  const hairBack = () => {
    const a = ps.pelo ?? 0.15, b0 = [hx - 2, hy - 4], len = ps.peloLen ?? 14, w = ps.peloW ?? 0
    for (let i = 0; i <= len; i++) { const k = i / len, ang = a * (0.4 + 0.9 * k) + Math.sin(k * 3 + (ps.onda || 0)) * 0.12 * k
      const x = b0[0] - Math.sin(ang) * i * 0.95 - (i > 2 ? 0 : 0), y = b0[1] + Math.cos(ang) * i * 0.95, wd = R(6 - k * 2.8 + w)
      c.hline(R(x) - wd + 2, R(y), wd, k > .75 ? LUP.H : LUP.h); c.px(R(x) - wd + 2, R(y), LUP.H); if (i % 3 === 1 && k < .8) c.px(R(x), R(y), LUP.y) }
  }
  hairBack()
  arm(ps.arms[1], true); leg(ps.legs[1], true)
  // el vestidito: torso y pollera acampanada (vuelo: cuánto se abre al correr o al agacharse)
  const fl = ps.vuelo ?? 1, s1 = Q(8, 2.5), s2 = Q(8, -2.5), w1 = Q(1, -3), w2 = Q(1, 3)
  c.poly([...s1, ...s2, ...w1, ...w2], LUP.d)
  const k1 = Q(-5, -3 - fl), k2 = Q(-5, 3 + fl * 1.3)
  c.poly([...w2, ...w1, ...k1, ...k2], LUP.d); c.line(...k2, ...k1, LUP.D); c.line(...w2, ...k2, LUP.D); c.line(...s1, ...w2, LUP.D)
  c.line(...Q(7, -2), ...Q(-4, -2 - fl * .7), LUP.l) // la luz del frente
  const cu = Q(8, 0); c.hline(cu[0] - 1, cu[1], 3, LUP.c) // el cuellito blanco
  leg(ps.legs[0], false)
  // la cabeza: grande, cara de nena
  c.rect(hx - 3, hy - 4, 7, 7, LUP.s); c.rect(hx - 3, hy - 4, 2, 7, LUP.S); c.px(hx + 4, hy - 1, LUP.s) // nariz chiquita
  if (ps.ojos === 0) c.hline(hx + 1, hy - 1, 2, LUP.o); else { c.px(hx + 2, hy - 1, LUP.o); c.px(hx + 2, hy - 2, LUP.o) } // ojos (cerrados con fuerza si tiene miedo)
  c.px(hx + 3, hy + 1, LUP.p); if (ps.boca) c.rect(hx + 2, hy + 2, 2, 1, LUP.o) // cachete y boca
  // pelo de arriba, flequillo y la vincha roja
  c.rect(hx - 4, hy - 6, 8, 3, LUP.h); c.hline(hx - 3, hy - 7, 6, LUP.h); c.px(hx - 1, hy - 7, LUP.y); c.px(hx + 1, hy - 6, LUP.y)
  c.rect(hx - 5, hy - 4, 3, 7, LUP.h); c.px(hx - 5, hy - 4, LUP.H); c.px(hx + 3, hy - 3, LUP.h); c.px(hx + 4, hy - 4, LUP.h) // costado y flequillo
  c.hline(hx - 3, hy - 5, 6, LUP.v); c.px(hx - 4, hy - 4, LUP.V); c.px(hx + 3, hy - 4, LUP.v); c.hline(hx - 2, hy - 5, 2, LUP.V) // vincha
  arm(ps.arms[0], false)
}
const kidWalk = (f, n, amp = 1) => { const p = f / n * Math.PI * 2, L = (q) => [0.04 + 0.42 * amp * Math.sin(q), 0.1 + 1.0 * amp * Math.pow(Math.max(0, Math.cos(q + 0.45)), 1.5)]
  return { a: L(p), b: L(p + Math.PI), sn: Math.sin(p), s2: Math.sin(p * 2) } }
// quieta: respira, se toma las manos adelante y el pelo apenas se mueve
anim("espe_quieto", { ...LU, frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2)
  nena(c, { legs: [[0.08, 0.04], [-0.08, 0.04]], arms: [[0.3, 0.75 + b * .05], [0.2, 0.85]], hy: b > 0.4 ? 1 : 0, head: b > 0.4 ? 1 : 0, pelo: 0.12 + b * .05, onda: c.phase * 6 }) })
// camina: pasitos cortos
anim("espe_camina", { ...LU, frames: 12, fps: 14 }, (c) => { const w = kidWalk(c.frame, 12, 1)
  nena(c, { legs: [w.a, w.b], arms: [[0.05 - w.sn * 0.45, 0.35], [0.05 + w.sn * 0.45, 0.35]], lean: 0.08, pelo: 0.3 + w.s2 * .08, onda: c.phase * 12, vuelo: 1 + Math.abs(w.sn) * .5 }) })
// corre: se inclina, los brazos van y vienen y el pelo vuela para atrás
anim("espe_corre", { ...LU, frames: 12, fps: 18 }, (c) => { const p = c.phase * Math.PI * 2, L = (q) => [0.05 + 0.78 * Math.sin(q), 0.25 + 1.9 * Math.pow(Math.max(0, Math.cos(q + 0.55)), 1.3)]
  const sn = Math.sin(p), lift = [0, 0, 1, 2, 1, 0, 0, 0, 1, 2, 1, 0][c.frame]
  nena(c, { legs: [L(p), L(p + Math.PI)], arms: [[-sn * 1.1 + 0.2, 1.5], [sn * 1.1 + 0.2, 1.5]], lean: 0.26, lift, pelo: 0.95 + Math.sin(p * 2) * .15, peloLen: 13, peloW: 1, onda: c.phase * 18, vuelo: 2, head: 0 }) })
// se agacha (de parada a cuclillas): 4 cuadros, queda en el último
const KID_SQ = (k) => ({ legs: [[0.15 + 1.15 * k, 0.15 + 2.35 * k], [0.05 + 1.05 * k, 0.1 + 2.45 * k]], lean: 0.05 + 0.45 * k })
anim("espe_agacha", { ...LU, frames: 4, fps: 14, loop: false }, (c) => { const k = c.frame / 3
  nena(c, { ...KID_SQ(k), arms: [[0.3 + 0.9 * k, 1.0 + 0.6 * k], [0.2 + 0.8 * k, 1.1 + 0.5 * k]], pelo: 0.1, vuelo: 1 + 2 * k }) })
// escondida: hecha un bollito, abrazada a las rodillas, la cara escondida y los ojos cerrados; tiembla
anim("espe_esconde", { ...LU, frames: 6, fps: 12 }, (c) => { const f = c.frame, j = [0, 1, 0, -1, 0, 1][f]
  nena(c, { ...KID_SQ(1), lean: 0.75, hx: j > 0 ? 1 : 0, hy: f % 3 === 0 ? 1 : 0, arms: [[1.05 + j * .05, 0.9], [0.95, 1.0]], ojos: 0, head: 2, hdx: 1, pelo: 0.05, peloLen: 10, vuelo: 3 }) })
// asustada de pie: las manos a la boca, los hombros arriba
anim("espe_asustada", { ...LU, frames: 4, fps: 10 }, (c) => { const j = [0, 1, 0, 1][c.frame]
  nena(c, { legs: [[0.12, 0.2], [-0.04, 0.25]], arms: [[1.9, 2.4], [1.7, 2.5]], lean: -0.05, hx: j ? -1 : 0, pelo: 0.1, boca: 1 }) })
// forcejea: un poseído la agarró de adelante. Tira el cuerpo para atrás, lo empuja con los dos brazos estirados,
// los pies clavados (uno adelante, otro atrás), los ojos apretados, la boca abierta gritando y el pelo que latiguea
anim("espe_forcejea", { ...LU, frames: 6, fps: 12 }, (c) => { const f = c.frame, j = [0, 1, 2, 1, 0, -1][f], p = c.phase * Math.PI * 2
  nena(c, { legs: [[0.5, 0.35], [-0.45, 0.15]], arms: [[1.35 + j * .06, 0.12 - j * .04], [1.2 - j * .05, 0.25]], lean: -0.28 - j * .03, hx: -1 - (j > 0 ? 1 : 0), hdx: -1,
    ojos: 0, boca: 1, pelo: 0.3 + Math.abs(Math.sin(p)) * .42, onda: c.phase * 20, peloLen: 13, vuelo: 1.3 }) })

// ---------------- EL ENTE ----------------
// Monstruo de un solo ojo: un saco de carne con púas en el lomo, un ojo enorme con párpados,
// una boca vertical llena de dientes y tentáculos que se dibujan aparte (el juego los puede cortar).
// Mira a la derecha. Cuerpo 84x92; patas y brazos en anims propias, enganchadas en puntos fijos.
const BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
function enteBody(c, o) {
  const b = o.breathe || 0, sag = o.sag || 0, hx = o.hx || 0
  const cx = 38 + hx, cy = 50 + b + sag * 20, RX = 31 * (1 + .12 * sag), RY = 36 * (1 - .5 * sag)
  const shape = (x, y) => { // carne con bultos, inclinada hacia adelante; devuelve [adentro, sombreado]
    const xl = x - cx - (cy - y) * 0.18, yl = y - cy, th = Math.atan2(yl, xl)
    let r = 1 + 0.09 * Math.sin(3 * th + 1) + 0.05 * Math.sin(7 * th + 2) + 0.04 * Math.sin(11 * th)
    r += 0.16 * Math.exp(-((th + 2.2) ** 2) * 3)       // joroba del lomo
    if (yl > 0) r -= 0.12 * (yl / RY)                    // se afina abajo
    const q = Math.hypot(xl / RX, yl / RY) / r
    if (q > 1) return null
    const nx = xl / RX, ny = yl / RY
    let v = 0.5 + 0.35 * nx - 0.45 * ny - 0.55 * q ** 4 + 0.13 * Math.sin(x * .45 + y * .2) * Math.sin(y * .38 - x * .1)
    return v
  }
  // apéndices óseos y tendones del lomo
  if (sag < 0.8) for (const [an, L, cu] of [[-2.0, 10, -.3], [-2.35, 13, -.4], [-2.7, 9, -.2], [-1.65, 7, -.2], [-3.0, 6, .1]]) {
    const r0 = [cx + Math.cos(an) * RX * 1.05 - 3, cy + Math.sin(an) * RY * 1.0 + 4]; let px = r0[0], py = r0[1], a2 = an
    for (let k = 0; k < L; k++) { a2 += cu * .12; const nx2 = px + Math.cos(a2), ny2 = py + Math.sin(a2); c.line(R(px), R(py), R(nx2), R(ny2), k < L - 3 ? "A" : "d", k < L * .4 ? 3 : k < L * .75 ? 2 : 1); px = nx2; py = ny2 }
    c.px(R(px), R(py), "D")
  }
  // cuerpo sombreado con trama
  const LV = ["A", "d", "a", "l", "L"]
  for (let y = 0; y < 92; y++) for (let x = 0; x < 84; x++) { const v = shape(x, y); if (v === null) continue
    const t = Math.max(0, Math.min(.999, v)) * 4 + (BAYER[y & 3][x & 3] / 16 - .5) * .9; c.px(x, y, LV[Math.max(0, Math.min(4, Math.floor(t)))]) }
  // costillas bajo la piel, del lado de atrás
  if (sag < 0.7) for (let k = 0; k < 4; k++) { const y0 = R(cy - 4 + k * 6), x0 = R(cx - 22 + k), x1 = R(cx - 8 + k * 2); c.line(x0, y0, x1, y0 + 4, "A"); c.line(x0 + 1, y0 - 1, x1, y0 + 3, "l") }
  // pústulas, algunas con brillo verde adentro
  for (const [dx, dy, r, gl] of [[-14, -16, 2, 0], [-18, 12, 3, 1], [-6, 22, 2, 0], [14, 14, 2, 1], [-22, -2, 2, 0], [4, -26, 2, 0]]) { const px = R(cx + dx), py = R(cy + dy * (1 - sag * .5)); if (shape(px, py) === null) continue; c.circ(px, py, r, "l"); c.px(px - 1, py - 1, "L"); if (gl) c.px(px, py, "G") }
  // venas verdes que laten
  for (const pts of [[[-12, 4], [-8, 10], [-10, 18], [-4, 24]], [[-20, -6], [-16, 0], [-20, 6]], [[10, 20], [6, 26], [9, 31]]]) for (let k = 0; k < pts.length - 1; k++) { const p0 = pts[k], p1 = pts[k + 1]; c.line(R(cx + p0[0]), R(cy + p0[1] * (1 - sag * .5)), R(cx + p1[0]), R(cy + p1[1] * (1 - sag * .5)), (o.glow || 0) > .5 || k === 1 ? "g" : "G") }
  // ojo hundido bajo una ceja de hueso
  const ex = R(cx + 14 + (o.ehx || 0)), ey = R(cy - 17 * (1 - sag) + sag * 4), open = o.open ?? 1
  if (o.burst) {
    c.ellipse(ex, ey, 14, 12, "A"); c.ellipse(ex, ey, 10, 8, "I"); c.ellipse(ex + 1, ey + 2, 6, 4, "G"); for (let k = 0; k < 7; k++) c.line(ex, ey, ex + R(Math.cos(k * .9) * 10), ey + R(Math.sin(k * .9) * 9), k % 2 ? "R" : "r"); c.px(ex - 3, ey - 2, "g"); c.vline(ex - 1, ey + 8, 6, "g"); c.vline(ex + 3, ey + 7, 4, "G")
  } else {
    c.ellipse(ex, ey + 1, 16, 14, "A")                                // cuenca
    c.circ(ex, ey, 12, "i"); c.ellipse(ex - 1, ey + 6, 10, 5, "D"); c.ellipse(ex - 5, ey + 3, 4, 7, "D") // esclerótica amarillenta, sombra
    for (const [a0, l] of [[0.3, 6], [1.0, 4], [1.7, 7], [2.5, 5], [3.2, 6], [3.9, 4], [4.6, 5], [5.4, 6], [5.9, 3]]) c.line(R(ex + Math.cos(a0) * 12), R(ey + Math.sin(a0) * 12), R(ex + Math.cos(a0 + .25) * (12 - l)), R(ey + Math.sin(a0 + .25) * (12 - l)), "r") // venas rojas
    const ix = ex + 2 + (o.look || 0), gl = o.glow || 0
    c.circ(ix, ey, 7, gl > .6 ? "g" : "G"); c.ring(ix, ey, 7, "V"); c.circ(ix, ey, 4, gl > .3 ? "g" : "G"); for (let k = 0; k < 8; k++) c.px(R(ix + Math.cos(k * .8) * 5), R(ey + Math.sin(k * .8) * 5), "V")
    if (gl > .8) c.circ(ix, ey, 2, "i"); else { c.vline(ix, ey - 6, 13, "I"); c.vline(ix + 1, ey - 4, 9, "I") } // pupila de rendija
    c.px(ix - 3, ey - 4, "i"); c.px(ix - 4, ey - 3, "i"); c.px(ex - 8, ey - 6, "i") // brillo húmedo
    const cover = R((1 - open) * 13)
    for (let y = ey - 14; y < ey - 13 + cover; y++) { const w = R(Math.sqrt(Math.max(0, 169 - (y - ey) ** 2)) + 2); c.hline(ex - w, y, w * 2 + 1, "a") }
    for (let y = ey + 14; y > ey + 13 - cover; y--) { const w = R(Math.sqrt(Math.max(0, 169 - (y - ey) ** 2)) + 2); c.hline(ex - w, y, w * 2 + 1, "d") }
    const ly = ey - 13 + cover, w1 = R(Math.sqrt(Math.max(0, 169 - (ly - ey) ** 2)) + 2); c.hline(ex - w1, ly, w1 * 2 + 1, "A"); c.hline(ex - w1 + 2, ly + 1, w1 * 2 - 3, "R")
  }
  // ceja de hueso encima del ojo
  for (let k = -16; k <= 14; k++) { const y = R(ey - 14 - 3 * Math.cos(k / 16 * 1.4) + (k < -8 ? (-8 - k) * .4 : 0)); c.px(ex + k, y, "A"); c.px(ex + k, y - 1, "l"); if (k % 5 === 0) c.px(ex + k, y - 2, "L") }
  // boca vertical, labios abiertos para atrás
  const m = o.maw || 0, mx = R(cx + 16), my0 = R(ey + 16), my1 = R(cy + 30 * (1 - sag * .5)), mw = R(1.5 + m * 6), mid = R((my0 + my1) / 2)
  c.poly([mx, my0 - 2, mx + mw + 3, mid, mx, my1 + 2, mx - mw - 3, mid], "R")
  c.poly([mx, my0, mx + mw + 1, mid, mx, my1, mx - mw - 1, mid], "r")
  c.poly([mx, my0 + 2, mx + mw - 1, mid, mx, my1 - 2, mx - mw + 1, mid], m > .5 && o.throat ? "G" : "I")
  if (m > .5 && o.throat) { c.ellipse(mx, mid, R(mw * .45), 5, "g"); c.px(mx, mid, "i") }
  for (let y = my0 + 2; y < my1 - 1; y += 2) { const t = 1 - Math.abs((y - mid) / ((my1 - my0) / 2)), ww = R((mw - 1) * t); c.px(mx - ww, y, "x"); c.px(mx - ww + 1, y, "x"); c.px(mx + ww, y + 1, "x"); c.px(mx + ww - 1, y + 1, "x") } // colmillos
  if (m > .3) for (const [dx, l] of [[-2, 5], [1, 8], [3, 4]]) { c.vline(mx + dx, my1 + 1, R(l * m), "g"); c.px(mx + dx, my1 + 1 + R(l * m), "G") } // baba ácida
  if (o.spit) { c.circ(mx + mw + 4, mid, 3, "g"); c.px(mx + mw + 4, mid, "i") }
}
const EB = { w: 84, h: 92, outline: "k" }
anim("ente_quieto", { ...EB, frames: 8, fps: 6 }, (c) => { const k = Math.sin(c.phase * Math.PI * 2)
  enteBody(c, { breathe: R(k * 1.2), look: [0, 0, 1, 1, 0, -1, -1, 0][c.frame], open: c.frame === 6 ? 0.4 : 0.95, maw: 0.15 + 0.1 * k, glow: 0.2 }) })
anim("ente_escupe", { ...EB, frames: 7, fps: 10, loop: false }, (c) => { const f = c.frame
  enteBody(c, { hx: [-1, -2, -2, 2, 1, 0, 0][f], breathe: [0, -1, -1, 1, 0, 0, 0][f], maw: [0.2, 0.5, 0.9, 1, 0.8, 0.4, 0.15][f], throat: f >= 1 && f <= 4, spit: f === 3, open: [0.9, 0.7, 0.6, 1, 1, 0.95, 0.95][f], glow: 0.3 }) })
anim("ente_rayo", { ...EB, frames: 8, fps: 8, loop: false }, (c) => { const f = c.frame
  enteBody(c, { open: [0.9, 1, 1, 1, 1, 1, 1, 1][f], glow: [0.2, 0.35, 0.55, 0.75, 0.9, 1, 1, 1][f], look: 1, ehx: f >= 5 ? 1 : 0, hx: f >= 5 ? -1 : 0, maw: 0.3 }) })
anim("ente_herido", { ...EB, frames: 3, fps: 10, loop: false }, (c) => { const f = c.frame
  enteBody(c, { hx: [-2, -3, -1][f], open: [0.25, 0.1, 0.5][f], maw: [0.6, 0.9, 0.4][f], glow: 0.2, breathe: 1 }) })
anim("ente_muere", { ...EB, frames: 10, fps: 8, loop: false }, (c) => { const f = c.frame
  enteBody(c, { hx: [2, -2, 2, 0, 0, 0, 0, 0, 0, 0][f], open: 1, look: [1, -1, 0, 0][f] || 0, maw: [1, 1, 1, .8, .6, .5, .4, .3, .3, .2][f], throat: f < 3, burst: f >= 3, sag: Math.max(0, (f - 3) / 6), glow: f < 3 ? 1 : 0 }) })

// tentáculos: cadena de segmentos que se afinan, con ventosas claras abajo
function tentacle(c, x, y, ang, segs, len, w0, curl, cols) {
  let px = x, py = y, a = ang, pts = []
  for (let k = 0; k < segs; k++) { const t = k / segs; a += curl(t); const nx = px + Math.sin(a) * len, ny = py + Math.cos(a) * len; pts.push([px, py, nx, ny, Math.max(1.5, w0 * (1 - t * 0.8)), a]); px = nx; py = ny }
  for (const [x0, y0, x1, y1, w] of pts) c.line(R(x0), R(y0), R(x1), R(y1), cols[0], R(w + 1))
  for (const [x0, y0, x1, y1, w] of pts) c.line(R(x0), R(y0), R(x1), R(y1), cols[1], R(Math.max(1, w - 1)))
  pts.forEach(([x0, y0, x1, y1, w, a], k) => { if (k % 2 || w < 2.5) return; const sx = R((x0 + x1) / 2 + Math.cos(a) * w * .45), sy = R((y0 + y1) / 2 - Math.sin(a) * w * .45); c.px(sx, sy, cols[2]) }) // ventosas
  pts.forEach(([x0, y0, x1, y1, w, a], k) => { if (k % 3 !== 1 || w < 3) return; c.px(R((x0 + x1) / 2 - Math.cos(a) * w * .3), R((y0 + y1) / 2 + Math.sin(a) * w * .3), cols[3]) }) // brillo húmedo
  return [px, py]
}
// patas: cuelgan desde abajo del cuerpo y se apoyan enroscadas en el piso
for (const [nm, cols] of [["ente_pata", ["A", "a", "L", "l"]], ["ente_pata_atras", ["A", "d", "a", "a"]]]) {
  anim(nm, { w: 30, h: 36, frames: 8, fps: 7, outline: "k" }, (c) => { const k = Math.sin(c.phase * Math.PI * 2)
    tentacle(c, 14, 2, 0.15 * k, 11, 3.1, 8, (t) => t > 0.6 ? 0.42 : -0.05 + 0.04 * k, cols) })
}
// patas caminando: apoyo (la pata queda clavada y el cuerpo pasa por encima, se inclina hacia atrás)
// y vuelo (se enrosca, se levanta y vuelve a estirarse hacia adelante). 8 cuadros = un paso de cada pata.
for (const [nm, cols] of [["ente_pata_paso", ["A", "a", "L", "l"]], ["ente_pata_atras_paso", ["A", "d", "a", "a"]]]) {
  anim(nm, { w: 30, h: 36, frames: 8, fps: 8, outline: "k" }, (c) => { const p = c.frame / 8
    const st = p < .6, u = st ? p / .6 : (p - .6) / .4, lift = st ? 0 : Math.sin(u * Math.PI)
    const ang = st ? 0.38 - 0.7 * u : -0.32 + 0.7 * (u * u * (3 - 2 * u))
    tentacle(c, 14, 2, ang, 11, 3.1 - lift * .35, 8, (t) => t > 0.55 ? 0.42 + 0.3 * lift : -0.05 + 0.1 * lift, cols) })
}
// brazo: tentáculo largo del hombro, quieto ondulando y latigazo al piso
const ARM_COLS = ["A", "a", "L", "l"]
anim("ente_brazo", { w: 66, h: 62, frames: 8, fps: 7, outline: "k" }, (c) => { const k = Math.sin(c.phase * Math.PI * 2)
  tentacle(c, 8, 8, 0.45 + 0.1 * k, 16, 3.3, 9, (t) => (t < .45 ? 0.03 : 0.24) + 0.05 * Math.sin(t * 7 + c.phase * 6.28), ARM_COLS) })
anim("ente_brazo_golpe", { w: 66, h: 62, frames: 6, fps: 10, loop: false }, (c) => { const f = c.frame
  const ang = [2.4, 3.0, 3.3, 1.6, 1.15, 1.25][f], cu = [0.06, 0.09, 0.1, -0.01, -0.02, 0.02][f]
  tentacle(c, 8, 8, ang, 16, f === 4 ? 3.6 : 3.3, 9, (t) => cu + (f === 4 ? (t > .75 ? -0.12 : 0) : 0), ARM_COLS) })
anim("ente_munon", { w: 14, h: 12, frames: 2, fps: 4, outline: "k" }, (c) => {
  c.ellipse(7, 4, 5, 4, "a"); c.ellipse(7, 6, 4, 3, "d"); c.ellipse(7, 7, 2, 2, "G"); c.vline(6, 8, 2 + c.frame, "g"); c.px(8, 9, "g") })
anim("ente_trozo", { w: 32, h: 32, frames: 4, fps: 10, outline: "k" }, (c) => { const a0 = c.frame * Math.PI / 2
  const e = tentacle(c, 16 - Math.sin(a0) * 9, 16 - Math.cos(a0) * 9, a0, 7, 3.2, 6, () => 0.32, ARM_COLS); c.circ(R(16 - Math.sin(a0) * 9), R(16 - Math.cos(a0) * 9), 2, "G") })

// ---------------- CAP. 2 · EL VIAJE ----------------
// Bidón de 20 litros de nafta de aviación (rojo, de chapa, con la X estampada al costado)
const BID = { m: "#46623a", d: "#2a3e24", l: "#6c8a54", t: "#2e3a28", s: "#8a8e80" } // bidón militar de chapa verde de 20 L (referencia de Cris)
function jerry(c, x, y, ang = 0) { // bidón rotado alrededor de su centro (x, y)
  const pt = (u, v) => [R(x + u * Math.cos(ang) - v * Math.sin(ang)), R(y + u * Math.sin(ang) + v * Math.cos(ang))]
  const quad = (u0, v0, u1, v1, col) => c.poly([...pt(u0, v0), ...pt(u1, v0), ...pt(u1, v1), ...pt(u0, v1)], col)
  quad(-5, -5, 5, 7, BID.m); quad(-5, 5, 5, 7, BID.d); quad(-5, -5, -3, 7, BID.d); quad(3, -5, 5, 7, BID.l)
  c.line(...pt(-3, -3), ...pt(3, 5), BID.d); c.line(...pt(3, -3), ...pt(-3, 5), BID.d) // la X estampada
  quad(-4, -8, 1, -5, BID.t); c.px(...pt(-2, -7), BID.m)                             // manija con el agujero
  quad(2, -8, 5, -5, BID.s); c.px(...pt(4, -9), BID.s)                               // pico de carga
}
sprite("bidon", { w: 14, h: 18, outline: "k" }, (c) => jerry(c, 7, 9))
// Caminar cargando el bidón en la espalda (referencia de Cris, "hombre lleva caja"): doblado hacia adelante,
// rodillas flojas, pasos cortos, el bidón acostado sobre la espalda y las dos manos atrás sosteniéndolo de abajo.
const CARRY_LEAN = 0.72
function carryPose(f, n, walk) {
  const g = (i) => { const r = RUN16[Math.round(i * 16 / n) % 16]; return walk ? [0.1 + r[0] * 0.32, 0.38 + r[1] * 0.3] : [0.12, 0.4] }
  const a = g(f), b = g((f + n / 2) % n), sway = walk ? Math.sin(f / n * Math.PI * 4) * 0.03 : 0
  let bid = null
  const ps = { ground: true, lean: CARRY_LEAN + sway, legs: walk ? [a, b] : [[0.22, 0.45], [-0.02, 0.35]], head: walk && f % (n / 2) < 2 ? 1 : 0, arms: [[0, 0], [0, 0]],
    back: (c, hip, sh, lean) => { // bidón acostado sobre la espalda, la manija hacia la nuca
      const ux = Math.sin(lean), uy = -Math.cos(lean), nx = -Math.cos(lean), ny = -Math.sin(lean)
      const cx = hip[0] + ux * 7.5 + nx * 6.5, cy = hip[1] + uy * 7.5 + ny * 6.5
      jerry(c, cx, cy, lean); bid = [cx, cy]
      c.line(R(sh[0] - 1), R(sh[1] + 1), R(cx - ux * 3 + nx * 4), R(cy - uy * 3 + ny * 4), "B") // correa
    } }
  // manos: una toma el bidón de abajo, la otra lo empuja contra la espalda
  const ux = Math.sin(ps.lean), uy = -Math.cos(ps.lean), nx = -Math.cos(ps.lean), ny = -Math.sin(ps.lean)
  const hip = [18, groundHip(ps)]
  ps.grip = [[R(hip[0] + ux * 1.5 + nx * 3), R(hip[1] + uy * 1.5 + ny * 3)], [R(hip[0] + ux * 3 + nx * 5), R(hip[1] + uy * 3 + ny * 5)]]
  return ps
}
animT("tomero_carry", { ...T, frames: 12, fps: 11 }, (c) => tomero(c, carryPose(c.frame, 12, true)))
animT("tomero_carryq", { ...T, frames: 4, fps: 3 }, (c) => tomero(c, carryPose(c.frame, 4, false)))
// cargar combustible: levanta el bidón y lo vuelca en la boca de carga del ala (0-1 levanta, 2-5 vuelca)
animT("tomero_carga", { ...T, frames: 6, fps: 6 }, (c) => { const f = c.frame, t = Math.min(1, f / 2), bob = f >= 2 ? (f % 2) : 0
  const ang = t * 1.15 + bob * 0.08, bx = 27 + t * 4, by = 36 - t * 12 + bob
  tomero(c, { lean: 0.05 + 0.1 * t, hy: 0, head: f >= 2 ? 1 : 0, legs: [[0.25, 0.1], [-0.2, 0.08]],
    grip: [[R(bx + 4 * Math.cos(ang) - 3), R(by - 4)], [R(bx - 4), R(by - 6 + t * 2)]], arms: [[0.1, 0.3], [-0.1, 0.2]] })
  jerry(c, bx, by, ang)
  if (f >= 2) { const sx = R(bx + 8 * Math.cos(ang) + 6 * Math.sin(ang)), sy = R(by + 8 * Math.sin(ang) - 4); c.vline(sx + 1, sy, 4 + bob, "#8fb8e0"); c.px(sx + 1, sy + 5 + bob, "#cfe6ff") } // chorrito
})

// Avioneta fumigadora (ala baja, rueda de cola), vista de costado mirando a la derecha.
// Se dibuja recta y se inclina con un corte (cola abajo, nariz arriba) como todo avión de rueda de cola parado.
// Cuadro 0: quieta con la hélice parada; 1: sin hélice (el juego le pone "avioneta_helice" girando encima).
const AV = { Y: "#d6a21f", D: "#9a7012", L: "#f0cc58", w: "#dcd6c6", W: "#a29c8c", g: "#2e3a46", G: "#7c9ab4", m: "#5a5e66", M: "#35373c", l: "#9298a2", t: "#222226", r: "#b0322a", o: "#6e4a2a" }
function tilted(c, k = 0.13, x0 = 86) { // misma interfaz que c, pero con la cola bajada
  const T2 = (x, y) => [x, R(y + Math.max(0, x0 - x) * k)]
  return {
    poly: (a, col) => { const o = []; for (let i = 0; i < a.length; i += 2) o.push(...T2(a[i], a[i + 1])); c.poly(o, col) },
    line: (x0_, y0, x1, y1, col, w) => c.line(...T2(x0_, y0), ...T2(x1, y1), col, w),
    px: (x, y, col) => c.px(...T2(x, y), col),
    rect: (x, y, w, h, col) => c.poly([...T2(x, y), ...T2(x + w, y), ...T2(x + w, y + h), ...T2(x, y + h)], col),
    hline: (x, y, n, col) => c.line(...T2(x, y), ...T2(x + n - 1, y), col),
    vline: (x, y, n, col) => { const [a, b] = T2(x, y); c.vline(a, b, n, col) },
    circ: (x, y, r, col) => c.circ(...T2(x, y), r, col), ellipse: (x, y, rx, ry, col) => c.ellipse(...T2(x, y), rx, ry, col),
  }
}
// la misma avioneta vista más de lejos (en vuelo): el mismo dibujo con todas las medidas escaladas, en vuelo recto
function scaled(c, s) { const S = (v) => R(v * s)
  return { frame: c.frame,
    poly: (a, col) => c.poly(a.map(S), col), line: (x0, y0, x1, y1, col, w) => c.line(S(x0), S(y0), S(x1), S(y1), col, w && w > 1 ? Math.max(1, R(w * s)) : w),
    px: (x, y, col) => c.px(S(x), S(y), col), rect: (x, y, w, h, col) => c.rect(S(x), S(y), Math.max(1, S(w)), Math.max(1, S(h)), col),
    hline: (x, y, n, col) => c.hline(S(x), S(y), Math.max(1, S(n)), col), vline: (x, y, n, col) => c.vline(S(x), S(y), Math.max(1, S(n)), col),
    circ: (x, y, r, col) => c.circ(S(x), S(y), Math.max(1, S(r)), col), ellipse: (x, y, rx, ry, col) => c.ellipse(S(x), S(y), Math.max(1, S(rx)), Math.max(1, S(ry)), col),
    ring: (x, y, r, col) => c.ring(S(x), S(y), Math.max(1, S(r)), col) } }
anim("avioneta_lejos", { w: 84, h: 39, frames: 1, fps: 1, outline: "k" }, (c1) => { const c0 = scaled(c1, .67); avBody(c0, tilted(c0, 0), 1) })
sprite("avioneta_lejos_piloto", { w: 8, h: 8 }, (c) => { c.rect(3, 3, 3, 4, "s"); c.px(5, 4, "k"); c.rect(1, 2, 7, 2, "h"); c.rect(2, 0, 5, 2, "h"); c.hline(2, 0, 5, "y"); c.hline(2, 1, 5, "R") })
anim("avioneta", { w: 124, h: 56, frames: 2, fps: 1, outline: "k" }, (c0) => avBody(c0, tilted(c0), c0.frame))
function avBody(c0, c, f) {
  // estabilizador horizontal y deriva
  c.poly([2, 27, 26, 26, 26, 29, 2, 30], AV.D); c.hline(2, 27, 24, AV.Y)
  c.poly([6, 28, 10, 10, 17, 8, 23, 12, 30, 26], AV.Y); c.line(10, 11, 8, 27, AV.D); c.line(11, 10, 16, 9, AV.L)
  c.rect(10, 12, 5, 3, AV.r); c.rect(9, 15, 4, 2, AV.w)
  // fuselaje
  c.poly([8, 27, 40, 24, 62, 20, 88, 18, 96, 17, 112, 18, 115, 21, 115, 31, 112, 34, 96, 37, 60, 38, 30, 34, 8, 32], AV.Y)
  c.poly([8, 30, 30, 32, 60, 35, 96, 34, 112, 32, 112, 34, 96, 37, 60, 38, 30, 34, 8, 32], AV.D)
  c.line(9, 27, 40, 24, AV.L); c.line(40, 24, 62, 20, AV.L); c.line(88, 18, 112, 18, AV.L)
  c.line(10, 29, 96, 27, AV.w); c.line(10, 30, 96, 28, AV.W)                                     // franja blanca
  for (let x = 20; x < 58; x += 7) c.px(x, 31 - Math.round((x - 20) * .05), AV.M)                  // remaches
  for (const [x, w] of [[36, 2], [39, 2], [42, 1], [44, 2], [47, 2]]) c.rect(x, 31, w, 2, AV.M)  // matrícula gastada
  // tolva del producto delante de la cabina, con su tapa
  c.rect(84, 15, 10, 3, AV.m); c.hline(84, 15, 10, AV.l); c.rect(87, 13, 4, 2, AV.M)
  // cabina con arco antivuelco y vidrio
  c.poly([62, 20, 65, 8, 80, 8, 88, 18], AV.M); c.poly([64, 19, 66, 10, 79, 10, 86, 18], AV.g)
  c.line(67, 17, 71, 11, AV.G); c.line(69, 17, 73, 11, AV.G); c.line(81, 11, 84, 16, AV.G); c.vline(75, 10, 9, AV.M)
  // capó: paneles, toma de aire, escape y el hollín en la panza
  c.rect(98, 19, 14, 14, AV.Y); c.vline(98, 18, 17, AV.D); c.vline(105, 18, 17, AV.D); c.rect(108, 30, 5, 3, AV.M)
  c.line(100, 35, 90, 39, AV.m); c.px(89, 39, AV.M); c.line(88, 37, 66, 38, AV.o)
  c.rect(112, 19, 3, 3, AV.r); c.rect(112, 28, 3, 3, AV.r)
  // ala baja con la barra de fumigar y sus picos
  c.poly([54, 35, 99, 33, 101, 37, 54, 39], AV.Y); c.hline(55, 35, 44, AV.L); c.hline(54, 38, 46, AV.D); c.vline(60, 35, 4, AV.D)
  c.rect(95, 33, 6, 2, AV.r); c.px(70, 34, AV.l); c.px(71, 34, AV.M)                               // puntera y boca de carga
  c.hline(54, 41, 46, AV.m); for (let x = 56; x < 100; x += 6) c.px(x, 42, AV.l)
  // tren principal y rueda de cola (cortita, la cola ya está baja)
  c.line(86, 37, 84, 46, AV.M, 2); c0.circ(84, 49, 5, AV.t); c0.circ(84, 49, 2, AV.m); c0.px(83, 48, AV.l)
  c.line(12, 31, 11, 37, AV.M); c.circ(11, 40, 2, AV.t); c.px(11, 40, AV.l)
  // cubo de la hélice y, quieta, las dos palas con las puntas rojas
  c.ellipse(117, 26, 3, 4, AV.m); c.px(118, 24, AV.l); c.px(116, 28, AV.M)
  if (f === 0) { c.line(119, 6, 119, 46, AV.M, 2); c.vline(119, 22, 8, AV.m); c.rect(118, 5, 2, 3, AV.r); c.rect(118, 45, 2, 3, AV.r) }
}
// La avioneta girando en la pista (de costado a de atrás, doblando hacia la cordillera): un modelo 3D chico
// hecho de puntos (fuselaje, ala baja con diedro, cola, cabina, tren) que se proyecta en cada ángulo y se
// pinta con la paleta de la avioneta en 3 tonos por material, con contorno. Así los cuadros intermedios son
// consistentes entre sí (tres cuartos, casi de atrás...).
const AV3 = (() => {
  const pts = [] // [x, y, z, nx, ny, nz, mat]  x: nariz, y: ala izquierda, z: arriba
  const add = (x, y, z, nx, ny, nz, m) => pts.push([x, y, z, nx, ny, nz, m])
  // fuselaje: secciones elípticas a lo largo de x
  const sec = (x) => { // [semiancho, semialto, centro z]
    if (x > 44) return [7.5, 8, 1]                                // capó del motor
    if (x > 22) return [7.5 - (44 - x) * .02, 8.5, 1.5]             // tolva
    if (x > 0) return [7, 8.5, 1.5]                                 // cabina
    const t = -x / 55; return [7 - 5.3 * t, 8.5 - 5.5 * t, 1.5 + 2.5 * t] // cono de cola
  }
  for (let x = -55; x <= 55; x += .45) { const [w, h, zc] = sec(x)
    for (let a = 0; a < Math.PI * 2; a += .45 / Math.max(w, h)) { const cy = Math.cos(a), cz = Math.sin(a)
      const stripe = Math.abs(cz - .05) < .09 && x < 40, red = x > 52
      add(x, cy * w, zc + cz * h, 0, cy / w, cz / h, red ? 'r' : stripe ? 'w' : 'Y') }
    if (x > 54.5) for (let r = 0; r < 7; r += .5) for (let a = 0; a < 6.3; a += .5 / Math.max(1, r)) add(55.5, Math.cos(a) * r, 1 + Math.sin(a) * r, 1, 0, 0, r < 3 ? 'm' : 'Y') // trompa
  }
  // cabina con vidrio y arco
  for (let x = 0; x <= 22; x += .45) { const top = 21 - Math.abs(x - 11) * .35
    for (let y = -5.5; y <= 5.5; y += .45) { const z = 9 + (top - 9) * Math.sqrt(Math.max(0, 1 - (y / 5.6) ** 2)); add(x, y, z, 0, y / 6, 1, Math.abs(x - 11) < .5 ? 'M' : 'g') }
    for (const sg of [-1, 1]) for (let z = 9; z < top; z += .45) add(x, sg * 5.6, z, 0, sg, .2, x > 20.5 || x < .5 ? 'M' : 'g') }
  // ala baja con diedro, punteras rojas y la barra de fumigar
  for (let y = -60; y <= 60; y += .45) { const z0 = -6 + Math.abs(y) * .06, tip = Math.abs(y) > 56
    for (let x = -6; x <= 20; x += .45) { const m = tip ? 'r' : 'Y'; add(x, y, z0 + 1.5, 0, 0, 1, x > 17 ? 'L' : m); add(x, y, z0 - 1.5, 0, 0, -1, 'D') }
    for (let z = -1.5; z <= 1.5; z += .45) { add(20, y, z0 + z, 1, 0, 0, 'L'); add(-6, y, z0 + z, -1, 0, 0, 'D') }
    if (Math.abs(y) > 9) add(-4, y, z0 - 3.5, 0, 0, -1, 'm') }
  // estabilizador horizontal y deriva (con las franjas rojas y blancas)
  for (let y = -22; y <= 22; y += .45) for (let x = -56; x <= -45; x += .45) { add(x, y, 3.5, 0, 0, 1, 'Y'); add(x, y, 2.5, 0, 0, -1, 'D') }
  for (let z = 3; z <= 27; z += .45) { const x0 = -56, x1 = -44 - (z - 3) * .32
    for (let x = x0; x <= x1; x += .45) { const m = z > 18 && z < 23 ? 'r' : z > 15 && z < 18 ? 'w' : 'Y'; add(x, 1, z, 0, 1, 0, m); add(x, -1, z, 0, -1, 0, m) } }
  // tren principal y rueda de cola
  for (const sg of [-1, 1]) { for (let t = 0; t <= 1; t += .05) add(12 - t * 2, sg * (8 + t * 9), -6 - t * 10, 0, sg, 0, 'M')
    for (let r = 0; r <= 5; r += .45) for (let a = 0; a < 6.3; a += .4 / Math.max(1, r)) for (const dy of [-1.5, 1.5]) add(10 + Math.cos(a) * r, sg * 17 + dy, -19 + Math.sin(a) * r, 0, Math.sign(dy), 0, r < 2 ? 'm' : 't') }
  for (let a = 0; a < 6.3; a += .3) for (let r = 0; r <= 2; r += .45) add(-52 + Math.cos(a) * r, 0, -8 + Math.sin(a) * r, 0, 1, 0, 't')
  return pts
})()
const AV3R = { Y: ["#8c6510", "#d6a21f", "#f0cc58"], D: ["#6a4c0c", "#9a7012", "#c08e1c"], L: ["#b8902a", "#f0cc58", "#fae28c"], w: ["#8c8676", "#cfc9b9", "#ebe6d8"], r: ["#6e1c18", "#b0322a", "#d65a44"],
  g: ["#1e2830", "#2e3a46", "#7c9ab4"], M: ["#222326", "#35373c", "#5a5e66"], m: ["#35373c", "#5a5e66", "#9298a2"], t: ["#141416", "#222226", "#3a3a40"] }
function renderAV3(c, yaw, W2, H2) { // yaw 0: de costado mirando a la derecha; π/2: de atrás (la nariz hacia el fondo)
  const pitch = .1, el = .14, cy = Math.cos(yaw), sy = Math.sin(yaw), cp = Math.cos(pitch), sp = Math.sin(pitch), ce = Math.cos(el), se = Math.sin(el)
  const zb = new Float32Array(W2 * H2).fill(-1e9), col = new Array(W2 * H2)
  const Lx = -.45, Ly = .55, Lz = .7 // luz: arriba, de la izquierda y desde el lado del que mira
  for (const [x0, y0, z0, nx0, ny0, nz0, m] of AV3) {
    // cola baja (rueda de cola): rotar en pitch alrededor de y
    let x = x0 * cp - z0 * sp, z = x0 * sp + z0 * cp, nx = nx0 * cp - nz0 * sp, nz = nx0 * sp + nz0 * cp, y = y0, ny = ny0
    // yaw: la nariz va de +X (pantalla derecha) hacia +Y (hacia el fondo)
    const X = x * cy - y * sy, Y = x * sy + y * cy, NX = nx * cy - ny * sy, NY = nx * sy + ny * cy
    // cámara apenas desde arriba: profundidad = Y, alto en pantalla = z
    const depth = Y * ce - z * se, up = z * ce + Y * se, nl = Math.hypot(NX, NY, nz) || 1
    if ((-NY * ce - nz * se) / nl > .35 && m !== 'g') continue // cara de espaldas: no se dibuja (el z-buffer hace el resto)
    const px = Math.round(W2 / 2 + X), py = Math.round(H2 - 26 - up); if (px < 0 || py < 0 || px >= W2 || py >= H2) continue
    const i = py * W2 + px; if (-depth <= zb[i]) continue; zb[i] = -depth
    const lam = (NX * Lx + nz * Lz - NY * Ly) / nl, k = lam > .45 ? 2 : lam > -.05 ? 1 : 0
    col[i] = AV3R[m][k]
  }
  for (let i = 0; i < col.length; i++) if (col[i]) c.px(i % W2, (i / W2) | 0, col[i])
}
anim("avioneta_giro", { w: 132, h: 62, frames: 12, fps: 8, outline: "k" }, (c) => renderAV3(c, c.frame / 11 * Math.PI / 2, 132, 62))
// la misma avioneta vista desde atrás (cuando dobla hacia la cordillera para despegar):
// ala baja con diedro y la barra de fumigar, deriva y estabilizador, cabina con Tomero de espaldas
sprite("avioneta_atras", { w: 124, h: 58, outline: "k" }, (c) => {
  // ala: borde de fuga, con diedro (las puntas más altas)
  c.poly([2, 30, 46, 36, 78, 36, 122, 30, 122, 34, 78, 40, 46, 40, 2, 34], AV.Y)
  c.line(2, 30, 46, 36, AV.L); c.line(78, 36, 122, 30, AV.L); c.line(2, 34, 46, 40, AV.D); c.line(78, 40, 122, 34, AV.D)
  c.line(14, 32, 40, 36, AV.D); c.line(84, 36, 110, 32, AV.D)                                         // flaps
  c.rect(2, 30, 3, 3, AV.r); c.rect(119, 30, 3, 3, AV.r)                                               // punteras
  c.line(6, 37, 46, 43, AV.m); c.line(78, 43, 118, 37, AV.m); for (let i = 0; i < 7; i++) { c.px(9 + i * 6, 38 + Math.round(i * .9), AV.l); c.px(114 - i * 6, 38 + Math.round(i * .9), AV.l) } // barra de fumigar
  // tren principal (ruedas de canto) y rueda de cola
  for (const x of [44, 79]) { c.line(x, 39, x + (x < 60 ? -2 : 2), 48, AV.M, 2); c.ellipse(x + (x < 60 ? -2 : 2), 51, 2, 5, AV.t); c.px(x + (x < 60 ? -2 : 2), 50, AV.m) }
  c.vline(61, 44, 6, AV.M); c.ellipse(61, 52, 1, 3, AV.t)
  // fuselaje (sección que se angosta hacia la cola, que es lo más cercano)
  c.ellipse(61, 30, 12, 11, AV.Y); c.ellipse(61, 33, 11, 8, AV.D); c.ellipse(61, 29, 10, 8, AV.Y); c.line(52, 24, 58, 20, AV.L)
  c.hline(51, 31, 21, AV.w); c.hline(51, 32, 21, AV.W)                                               // la franja blanca, vista de atrás
  // cabina con arco antivuelco: Tomero de espaldas, con el sombrero
  c.poly([51, 22, 54, 8, 68, 8, 71, 22], AV.M); c.poly([53, 21, 55, 10, 67, 10, 69, 21], AV.g)
  c.rect(58, 13, 6, 6, "#6a4a30"); c.rect(56, 12, 10, 2, "#4a3626"); c.rect(58, 9, 6, 3, "#4a3626"); c.hline(58, 11, 6, "#8a2a24") // pelo, ala y copa del sombrero, cinta
  c.line(55, 20, 57, 11, AV.G); c.vline(61, 8, 2, AV.M)
  // estabilizador horizontal y deriva (lo más cercano)
  c.poly([36, 33, 86, 33, 86, 36, 36, 36], AV.Y); c.hline(36, 33, 50, AV.L); c.hline(36, 36, 50, AV.D)
  c.poly([59, 36, 59, 6, 61, 3, 63, 6, 63, 36], AV.Y); c.vline(59, 6, 30, AV.D); c.vline(62, 5, 31, AV.L)
  c.rect(59, 9, 5, 4, AV.r); c.rect(59, 13, 5, 2, AV.w)                                               // las franjas de la cola
  c.px(61, 2, AV.r)                                                                                   // baliza
})
// hélice girando: un disco claro casi transparente con una pala que se adivina (sin contorno)
anim("avioneta_helice", { w: 5, h: 44, frames: 3, fps: 30 }, (c) => { const f = c.frame
  for (let y = 0; y < 44; y++) { const e = Math.abs(y - 21.5) / 22, x = e > .92 ? 2 : e > .75 ? 1 : 0
    if ((y + f * 5) % 7 < 3) c.px(x, y, "#b8bcc4"); if ((y + f * 5) % 7 === 0) c.px(4 - x, y, "#8a8e96") }
  const b = [6, 21, 34][f]; c.rect(1, b, 3, 4, "#5a5e66"); c.px(2, b, "#c0443a")
})
// cabeza de Tomero con el sombrero, para verlo en la cabina
sprite("avioneta_piloto", { w: 12, h: 12 }, (c) => {
  c.rect(4, 5, 5, 6, "s"); c.rect(4, 5, 2, 6, "S"); c.px(7, 7, "k"); c.rect(1, 4, 11, 2, "h"); c.hline(1, 5, 11, "H"); c.rect(3, 0, 7, 4, "h"); c.hline(3, 0, 7, "y"); c.hline(3, 3, 7, "R") })
// torcaza en vuelo, de costado mirando a la derecha: silueta negra (el ala de acá un poco más clara para que
// se lea el aleteo). 8 cuadros de aleteo con el ala en dos partes (brazo y mano, la mano atrasada) y 1 planeando.
// El ala de costado se ve más larga cuanto más arriba o abajo está (horizontal queda escorzada).
function torcaza(c, up, lag, plan) {
  const K = "#121216", A = "#2a2a32", N = "#1e1e26", sy = 10
  const wing = (a1, a2, col, dx) => { // a: ángulo del ala (+ arriba, - abajo); el largo visible es el seno (de costado)
    const L1 = 4.2, L2 = 5.6, ex = 9.5 + dx, ey = sy - L1 * Math.sin(a1), tx = ex - 2.5 - (1 - Math.abs(Math.sin(a2))) * 1.5, ty = ey - L2 * Math.sin(a2), s = Math.sign(Math.sin(a1)) || 1
    c.poly([R(12 + dx), sy, R(ex + 1.2), R(ey), R(tx), R(ty), R(ex - 2.2), R(ey + s * 1.2), R(8 + dx), R(sy + .5)], col) }
  wing(up * .85 + .2, lag * .85 + .25, A, 1.5)                                                                // ala de allá
  c.poly([17, 10, 15, 8, 13, 8, 11, 8, 7, 9, 4, 9, 1, 8, 0, 9, 1, 12, 4, 11, 7, 12, 11, 12, 14, 11, 16, 11], K) // cuerpo y cola en abanico
  c.circ(14, 9, 2, K); c.px(17, 9, K); c.px(18, 10, "#3a3a42")                                                // cabeza y pico
  wing(up, lag, plan ? K : N, 0)                                                                              // ala de acá
}
anim("torcaza", { w: 20, h: 21, frames: 8, fps: 14 }, (c) => { const p = c.frame / 8 * Math.PI * 2
  torcaza(c, 1.2 * Math.cos(p) + .15, 1.35 * Math.cos(p - .9) + .15, false) })
sprite("torcaza_planea", { w: 20, h: 21 }, (c) => torcaza(c, .25, .12, true))

// manga de viento al costado de la pista (4 cuadros: se infla y aletea)
anim("manga", { w: 34, h: 48, frames: 4, fps: 6, outline: "k" }, (c) => { const f = c.frame
  c.vline(4, 6, 42, "#5a5e66"); c.vline(5, 6, 42, "#8a8f98"); c.rect(3, 46, 4, 2, "#35373c"); c.ring(6, 8, 2, "#8a8f98")
  for (let i = 0; i < 5; i++) { const x0 = 8 + i * 5, dy = Math.round(Math.sin(f * 1.6 + i * .9) * (i * .45)), h = 6 - i * .7
    c.rect(x0, 8 - Math.round(h / 2) + dy + Math.round(i * .9), 5, Math.max(2, Math.round(h)), i % 2 ? "#e8e2d4" : "#d0442e")
    c.hline(x0, 8 + Math.round(h / 2) + dy + Math.round(i * .9) - 1, 5, i % 2 ? "#a8a294" : "#8a2a1e") }
})
// campera de cuero colgada en su percha (ícono de la mochila)
sprite("campera", { w: 22, h: 24, outline: "k" }, (c) => {
  c.ring(11, 2, 1, "#8a8f98"); c.line(4, 6, 11, 3, "#8a8f98"); c.line(18, 6, 11, 3, "#8a8f98")
  c.poly([4, 6, 18, 6, 21, 20, 18, 21, 17, 11, 16, 23, 6, 23, 5, 11, 4, 21, 1, 20], "5")
  c.poly([1, 20, 4, 21, 5, 11, 4, 7], "6"); c.poly([21, 20, 18, 21, 17, 11, 18, 7], "6")       // mangas
  c.poly([8, 6, 11, 11, 14, 6], "7"); c.line(8, 6, 10, 11, "6"); c.line(14, 6, 12, 11, "6")        // solapas
  c.vline(11, 11, 12, "8"); c.px(7, 15, "7"); c.px(15, 15, "7"); c.hline(6, 22, 10, "6"); c.line(6, 8, 6, 20, "7")
})
// galpón parabólico del fumigador: chapa acanalada con óxido, portón corredizo entreabierto, cartel y lámpara
const GP = { l: "#9aa0a6", m: "#7a8086", d: "#5a5f66", k: "#3e4248", r: "#8a4e2c", R: "#6a3a22", v: "#55705a", V: "#3c5242", n: "#101214" }
sprite("galpon", { w: 200, h: 100 }, (c) => {
  const top = (x) => 44 - 38 * (1 - ((x - 100) / 92) ** 2)
  for (let x = 8; x <= 192; x++) { const t0 = Math.round(top(x)), k = x % 4
    c.vline(x, t0, 100 - t0, k === 0 ? GP.l : k === 3 ? GP.k : GP.m)
    if ((x * 7) % 23 === 0) c.vline(x, t0 + 1, 6 + (x % 11), GP.r)                                  // óxido que chorrea del arco
    if ((x * 5) % 31 === 0) c.vline(x, t0 + 3, 14 + (x % 7), GP.R) }
  for (let x = 8; x <= 192; x++) { const t0 = Math.round(top(x)); c.px(x, t0, "#c0c6cc"); c.px(x, t0 + 1, GP.d) } // borde del arco
  for (let x = 8; x <= 192; x++) { const h = 8 + Math.round(2 * Math.sin(x * .3) + 2 * Math.sin(x * .07)); c.vline(x, 100 - h, h, x % 4 === 0 ? GP.d : GP.k); c.vline(x, 97, 3, "#4a3a2c") } // barro que salpica la lluvia
  c.hline(8, 62, 185, GP.d); c.hline(8, 63, 185, GP.l)                                              // junta de las chapas
  // portón corredizo: riel, una hoja cerrada (pintada de verde) y el hueco oscuro
  c.rect(56, 40, 92, 3, GP.k); c.hline(56, 40, 92, GP.l)
  c.rect(100, 44, 34, 56, GP.n); c.rect(102, 70, 14, 30, "#1a1d20"); c.circ(122, 88, 9, "#1c1f22"); c.circ(122, 88, 4, GP.n) // adentro: un tractor que apenas se ve
  for (let x = 66; x < 100; x++) c.vline(x, 44, 56, x % 4 === 0 ? GP.v : x % 4 === 3 ? GP.V : "#4a6450")
  c.vline(99, 44, 56, GP.k); c.rect(92, 70, 4, 2, GP.k); for (let y = 50; y < 96; y += 9) c.hline(67, y, 32, GP.V)
  c.rect(134, 44, 2, 56, GP.k)
  // cartel pintado sobre el portón
  c.rect(62, 26, 76, 11, "#c8c0aa"); c.rect(62, 36, 76, 1, "#8a8270"); c.text(100, 29, "AEROAPLICACIONES", "#9a2a22", { align: "c" })
  // lámpara de galpón sobre el portón
  c.line(100, 38, 104, 40, GP.k); c.rect(102, 40, 6, 2, GP.k); c.rect(103, 42, 4, 1, "#ffe2a0")
  // ventanitas con el vidrio roto
  for (const wx of [24, 156]) { c.rect(wx, 52, 18, 12, GP.k); c.rect(wx + 1, 53, 16, 10, "#16191c"); c.line(wx + 2, 54, wx + 8, 60, "#6e8296"); c.line(wx + 12, 53, wx + 16, 58, "#6e8296"); c.vline(wx + 9, 53, 10, GP.k) }
})

// Nave nodriza (Cap. 2), con influencia de Moebius: casco largo de marfil con costillas pastel,
// velas dorsales finas, góndolas colgantes con ojos de buey verdes y tentáculos que sueltan medusas. Mira a la izquierda.
anim("nodriza", { w: 168, h: 76, frames: 6, fps: 5, outline: "k" }, (c) => {
  const ph = c.phase * Math.PI * 2, cy = 28, x0 = 6, x1 = 160
  const CR = ["#f6ecd4", "#e4d0a6", "#c8ad80", "#94795a", "#5e4a3a"], RIB = ["#e48a6a", "#b85e48"], TEAL = ["#7cc4bc", "#4f9890", "#2f6a66"]
  const half = (x) => { const u = (x - x0) / (x1 - x0); return u <= 0 || u >= 1 ? 0 : 15 * Math.pow(Math.sin(Math.PI * Math.pow(u, .8)), .55) * (1.12 - .45 * u) }
  // velas dorsales: membranas finas, translúcidas, con varillas
  for (const [bx, hh, lean] of [[40, 16, -.5], [70, 20, -.45], [102, 15, -.4], [128, 10, -.35]]) {
    const top = cy - half(bx)
    for (let k = 0; k < hh; k++) { const t = k / hh, w = Math.round((1 - t) * 14 + 2), x = Math.round(bx + lean * k * 1.6 + Math.sin(ph + bx) * t * 1.5)
      for (let i = 0; i < w; i++) c.px(x + i, Math.round(top - k + 1), (i === 0 || (i % 5 === 0)) ? TEAL[2] : (k + i) % 2 ? TEAL[0] : TEAL[1]) }
  }
  // casco
  for (let x = x0; x <= x1; x++) { const h = half(x); if (h < .6) continue
    for (let y = Math.round(cy - h); y <= Math.round(cy + h); y++) { const ny = (y - cy) / h, u = (x - x0) / (x1 - x0)
      let t = (ny + .55) * 2.1 + (u < .12 ? (0.12 - u) * 8 : 0); t = Math.max(0, Math.min(4, Math.round(t + ((x + y) % 2) * .35)))
      let col = CR[t]
      const rib = (x - 18) % 19; if (x > 24 && x < x1 - 8 && rib < 2) col = RIB[t > 2 ? 1 : 0]            // costillas
      if (x > 24 && x < x1 - 8 && rib === 2 && t < 3) col = CR[Math.min(4, t + 1)]
      if (Math.abs(ny - .1) < .09 && x > 30 && x < x1 - 14) col = t > 2 ? TEAL[2] : TEAL[1]               // franja turquesa
      c.px(x, y, col) } }
  // ojos de buey ámbar a lo largo del casco (parpadean)
  for (let i = 0; i < 9; i++) { const x = 34 + i * 13, y = Math.round(cy - 4 + Math.sin(i) * .5), on = (i + c.frame) % 4 !== 0
    c.rect(x, y, 3, 2, on ? "#ffd27a" : "#8f6a3a"); if (on) c.px(x + 1, y, "#fff4c8") }
  // proa: un lente verde rodeado de anillos (el "ojo" de la nave)
  c.circ(14, cy, 6, "#d8c49c"); c.circ(14, cy, 4, "#2f6a66"); c.circ(14, cy, 3, "#2bd16b"); c.circ(13, cy - 1, 1, "#7dff9a"); c.px(12, cy - 2, "#e8fff0")
  // góndolas colgantes con portillos verdes
  for (const [gx, gr] of [[52, 7], [86, 9], [118, 6]]) { const gy = Math.round(cy + half(gx) + gr - 3)
    c.ellipse(gx, gy, gr + 2, gr, "#c8ad80"); c.ellipse(gx, gy - 1, gr + 1, gr - 2, "#e4d0a6"); c.hline(gx - gr, gy + gr - 1, gr * 2, "#94795a")
    for (let k = -1; k <= 1; k++) { c.px(gx + k * 3, gy + 1, "#2bd16b"); c.px(gx + k * 3, gy, "#7dff9a") }
    // tentáculos que cuelgan y se mecen, con una gota de luz en la punta
    for (let k = 0; k < 3; k++) { const tx0 = gx - 4 + k * 4, L = 10 + ((gx + k * 7) % 9)
      let px0 = tx0, py0 = gy + gr - 1
      for (let j = 1; j <= L; j++) { const x = Math.round(tx0 + Math.sin(ph + j * .35 + k + gx) * j * .18), y = gy + gr - 1 + j
        c.px(x, y, j % 3 ? "#b9a6d6" : "#8a76a8"); px0 = x; py0 = y }
      c.px(px0, py0 + 1, "#7dff9a"); c.px(px0, py0 + 2, "#2bd16b") } }
  // cola: aletas finas en abanico
  for (let k = 0; k < 5; k++) { const a = -.5 + k * .25; for (let j = 0; j < 9; j++) c.px(Math.round(x1 - 2 + Math.cos(a) * j), Math.round(cy + Math.sin(a) * j * 1.4), j > 6 ? RIB[0] : CR[2]) }
})
// Medusa del portal (Cap. 2, el vuelo): la que eligió Cris del set de bichos con influencia de Moebius.
// Campana de durazno con volados turquesa, cintas que flotan y un ojo colgando debajo. Dos tamaños.
function medusa(c, k) {
  const ph = c.phase * Math.PI * 2, pu = Math.sin(ph), X = (v) => R(v * k), cx = 30
  const ry = 11 + R(pu * 2), rx = 21 - R(pu * 2)
  const half = (fn) => { fn(1); fn(-1) } // simétrica
  for (let i = 0; i < 4; i++) for (const sd of [1, -1]) { const x0 = cx + sd * (2 + i * 6), col = i % 2 ? "#76549a" : "#9ad6cf" // cintas
    for (let y = 0; y < 40 - i * 4; y++) c.rect(X(x0 + Math.sin(ph + y * .18 + i + (sd > 0 ? 1.3 : 0)) * (2 + y * .08)), X(26 + y), Math.max(1, X(y < 10 ? 2 : 1)), Math.max(1, X(1)), col) }
  const top = 24 - ry - 8
  for (let y = top; y <= 24; y++) { const t = (24 - y) / (24 - top), hw = rx * Math.sqrt(1 - t * t); c.rect(X(cx - hw), X(y), Math.max(1, X(hw * 2)), Math.max(1, X(1)), "#f3c7a6") }
  for (let y = top + 3; y <= 23; y++) { const t = (24 - y) / (24 - top), hw = rx * Math.sqrt(1 - t * t); c.rect(X(cx - hw), X(y), Math.max(1, X(2)), 1, "#d98c74"); c.rect(X(cx + hw) - 1, X(y), 1, 1, "#d98c74") }
  c.ellipse(X(cx), X(24), X(rx), Math.max(1, X(3)), "#9ad6cf")
  for (let x = cx - rx; x < cx + rx; x += 3) c.rect(X(x), X(25 + ((x / 3 | 0) % 2)), Math.max(1, X(2)), Math.max(1, X(2)), "#4f9c9f") // volados
  for (let i = 1; i < 4; i++) half((sd) => c.line(X(cx - sd * i * 5), X(26 - ry - 6 + i * 2), X(cx - sd * i * 6), X(22), "#d98c74")) // franjas
  c.ellipse(X(23), X(24 - ry - 3), Math.max(1, X(4)), Math.max(1, X(2)), "#f6e8bb")
  c.ellipse(X(cx), X(31), X(5), X(4), "#f6e8bb"); c.ellipse(X(cx), X(31), Math.max(1, X(3)), Math.max(1, X(3)), "#3f2b5e"); c.rect(X(cx - 1), X(30), Math.max(1, X(2)), Math.max(1, X(2)), "g"); c.px(X(cx - 1), X(30), "G")
}
anim("medusa", { w: 38, h: 46, frames: 10, fps: 8, outline: "k" }, (c) => medusa(c, .62))
anim("medusa_g", { w: 60, h: 72, frames: 10, fps: 7, outline: "k" }, (c) => medusa(c, 1))
// Josefa con linterna y barreta: "josefab_*". La barreta va en la mano de atrás; los golpes del combo son barretazos:
// de arriba hacia abajo, de abajo hacia arriba y la patada con la barreta en la mano.
const animB = (name, o, fn) => { const full = name.replace("tomero_", "josefab_"), run = (c) => { BAR = true; SINMOCHILA = true; JOSEFA = true; LINT = true; ANIM = { name, full, c }; try { return fn(c) } finally { BAR = false; SINMOCHILA = false; JOSEFA = false; LINT = false } }
  anim(full, o, run); LAMPREG.push([full, o.frames || 1, run]) }
animB("tomero_quieto", { ...T, frames: 6, fps: 5 }, (c) => { const b = Math.sin(c.phase * Math.PI * 2)
  tomero(c, { hy: b > 0.3 ? 0 : 1, legs: [[0.1, 0.05], [-0.12, 0.05]], arms: [[0.12, 0.25], [0.55, 1.95 + b * .03]], barA: 3.75 + b * .02, head: b > 0.3 ? 0 : 1 }) })
animB("tomero_camina", { ...T, frames: 12, fps: 14 }, (c) => { const p = walkPose12(c.frame); tomero(c, { ...p, barA: -0.45 + p.arms[1][0] * 0.6 }) })
animB("tomero_corre", { ...T, frames: 16, fps: 20 }, (c) => { const p = runPose16(c.frame); tomero(c, { ...p, barA: p.arms[1][0] + p.arms[1][1] + 0.2 }) })
animB("tomero_guardia", { ...T, frames: 4, fps: 6 }, (c) => { const b = [0, 1, 1, 0][c.frame]
  tomero(c, { lean: 0.12, hy: 1 + b, legs: STANCE, arms: [GUARD[0], [0.9, 1.5]], barA: 2.55 - b * .05, head: b }) }) // la barreta levantada, lista
animB("tomero_golpeado", { ...T, frames: 3, fps: 10 }, (c) => { const f = c.frame
  tomero(c, { lean: [-0.2, -0.4, -0.3][f], hx: [-1, -3, -2][f], legs: [[0.4, 0.5], [-0.2, 0.3]], arms: [[-0.9, 0.4], [-1.2, 0.3]], barA: -0.6, hy: 2, head: 1 }) })
// 1º barretazo (en lugar del jab): la levanta por encima del hombro y la baja en diagonal hacia adelante
animB("tomero_jab", { ...T, frames: 5, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.02, -0.06, 0.24, 0.3, 0.14][f], hx: [-1, -2, 2, 3, 1][f], hy: [1, 1, 2, 3, 1][f], legs: STANCE,
    arms: [[0.5, 1.2], [[2.5, 0.5], [2.9, 0.3], [1.9, 0.1], [1.2, 0.2], [0.8, 0.9]][f]],
    barA: [3.4, 3.8, 1.9, 1.0, 1.2][f], estela: [undefined, undefined, 3.4, 2.4, undefined][f], crossFront: f >= 1 }) })
// 2º (en lugar del gancho): de abajo hacia arriba, un revés que levanta
animB("tomero_gancho", { ...T, frames: 6, fps: 18, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.3, 0.22, 0.02, -0.05, 0.1][f], hx: [0, 0, 2, 4, 4, 1][f], hy: [1, 4, 3, 0, 0, 1][f], legs: [[0.45, [0.35, 0.9, 0.7, 0.3, 0.3, 0.35][f]], [-0.45, [0.12, 0.6, 0.4, 0.1, 0.1, 0.12][f]]],
    arms: [[0.5, 1.2], [[0.6, 1.2], [-0.3, 0.4], [0.9, 0.3], [1.9, 0.2], [2.4, 0.2], [1.2, 1.0]][f]],
    barA: [1.4, -0.4, 1.0, 2.3, 2.9, 2.2][f], estela: [undefined, undefined, -0.4, 1.0, 2.3, undefined][f], crossFront: f >= 2 && f <= 4 }) })
// 3º: la patada, con la barreta en la mano de atrás
animB("tomero_patada", { ...T, frames: 7, fps: 16, loop: false }, (c) => { const f = c.frame
  tomero(c, { lean: [0.12, 0.05, -0.12, -0.32, -0.34, -0.15, 0.08][f], hx: [0, 0, -1, -2, -2, -1, 0][f], hy: [1, 0, 0, 0, 0, 0, 1][f],
    legs: [[[0.45, 0.35], [1.25, 2.3], [1.45, 1.7], [1.68, 0.1], [1.7, 0.0], [1.3, 2.0], [0.45, 0.4]][f], [-0.2, 0.08]],
    arms: [[0.6, 1.1], [[0.75, 1.75], [0.9, 1.5], [1.2, 1.2], [1.4, 0.9], [1.4, 0.9], [1.0, 1.4], [0.75, 1.75]][f]], barA: [2.4, 2.4, 2.5, 2.6, 2.6, 2.5, 2.4][f] }) })
sheet("personajes", ["tomero_*", "tomerosin_*", "tomerocuero_*", "tomerocuerosin_*", "josefa_*", "josefal_*", "josefab_*", "josefar_*", "poseido_*", "mujer_*", "gordo_*", "vigilador_*", "viejita_*", "encargado_*", "esposa_*", "marido_*", "espe_*", "ente_*", "volante", "bidon", "avioneta", "avioneta_lejos", "avioneta_lejos_piloto", "avioneta_giro", "avioneta_atras", "avioneta_helice", "avioneta_piloto", "manga", "campera", "galpon", "nodriza", "medusa", "medusa_g", "torcaza", "torcaza_planea"], { pad: 1 })

// Dónde está la linterna en cada cuadro (píxeles del cuadro con el borde, y hacia dónde alumbra: + = arriba).
// pxl dibuja recién después de leer el archivo, así que acá se recorren las poses con un lienzo que no pinta.
{
  const nop = () => {}
  for (const [name, n, run] of LAMPREG) for (let f = 0; f < n; f++)
    run(new Proxy({ frame: f, frames: n, phase: f / n }, { get: (t, k) => k in t ? t[k] : nop }))
  console.log("LAMP " + JSON.stringify(LAMPS))
}
