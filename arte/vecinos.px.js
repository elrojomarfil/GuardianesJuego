// Los vecinos del edificio Gómez que escapan por la escalera (Cap. 4, la bajada del 5 a planta baja).
// Pedido de Cris: una cinemática en la escalera; en cada piso se abre la puerta y salen vecinos corriendo.
//  - 4º piso: una familia con un bebé (el padre con el celular alumbrando y la madre con el bebé en brazos).
//  - 3º piso: un hombre de unos 40 que sale corriendo (después aparece muerto en el lobby: "cuarenton_muerto").
//  - 2º piso: una chica rubia que sale con el celular; un poseído (de la hoja de personajes) la agarra y se la lleva al pasillo.
// Mismo esqueleto y tamaño que Josefa (44x50, pisa en y = 46). Miran a la derecha; el juego los espeja.
// Tiene paleta propia y va en su hoja aparte: node pxl.js build arte/vecinos.px.js y copiar arte/out/vecinos.png/.json a arte/.
// El build imprime VECINOS_CEL (dónde está la luz del celular en cada cuadro).
pal({ k: "#0e0d12" })
const R = Math.round
const P = (x, y, a, len) => [x + Math.sin(a) * len, y + Math.cos(a) * len]

function tube(c, a, b, w, mid, dark, lite) {
  c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), dark, w)
  c.line(R(a[0]), R(a[1]), R(b[0]), R(b[1]), mid, Math.max(1, w - 1))
  if (lite && w >= 3) c.line(R(a[0]) + 1, R(a[1]), R(b[0]) + 1, R(b[1]), lite, 1)
}
function groundHip(ps, base = 30) {
  if (!ps.ground) return base + (ps.hy || 0)
  const ank = ([th, kn]) => base + Math.cos(th) * 8 + Math.cos(th - kn) * 8
  return base + (46 - (ps.lift || 0) - Math.max(ank(ps.legs[0]), ank(ps.legs[1])))
}

// ---------------- quiénes son ----------------
// piel [media, sombra, luz], ropa de arriba [media, sombra, luz], de abajo [media, sombra, luz], calzado [media, sombra],
// pelo [medio, sombra, luz]. corta: remera de manga corta (el antebrazo es piel); musculosa: sin mangas; short: la pierna se ve.
const K = {
  // Gustavo, el padre (4º): ~35, buzo gris con capucha, jean, zapatillas blancas, pelo oscuro corto y barba de días.
  // Lleva la mochila con lo que pudo agarrar y el celular con la linterna prendida para ver los escalones.
  padre: { piel: ["#c98d68", "#9a6448", "#e0aa84"], top: ["#5f6772", "#40464f", "#7d8692"], bot: ["#3d5577", "#2a3a55", "#56719a"], pie: ["#e8e4dc", "#a8a49c"],
    pelo: ["#2e2420", "#1a1412", "#4a3a32"], wB: 4, wF: 4, legW: 4, armW: 3, capucha: true, mochila: ["#8a2e2a", "#5a1c1a", "#b04a40"], barba: true },
  // Romina, la madre (4º): ~32, pelo negro largo suelto, buzo bordó grande, calza negra, zapatillas grises.
  // Corre con el bebé envuelto en una mantita amarilla, apretado contra el pecho con los dos brazos.
  madre: { piel: ["#d9a07a", "#a8714f", "#ecbc98"], top: ["#7a2a3a", "#521a28", "#9c4256"], bot: ["#24222a", "#141218", "#3a3842"], pie: ["#9a9ca4", "#686a72"],
    pelo: ["#1c1618", "#0c0a0c", "#3a3034"], wB: 3, wF: 3, legW: 3, armW: 3, largo: 15, bebe: true, mujer: true },
  // Claudio, el del 3º: ~40, grandote con panza, entradas y canas a los costados, barba de tres días, musculosa
  // blanca gastada, bermuda a cuadros y ojotas. Salió como estaba.
  cuarenton: { piel: ["#d29b78", "#a06c50", "#e8b896"], top: ["#d8d4c8", "#a8a498", "#f0ece2"], bot: ["#4e5a44", "#343c2e", "#6c7a5e"], pie: ["#2c2a30", "#18171a"],
    pelo: ["#5a4c44", "#3a302a", "#8a7e76"], wB: 5, wF: 6, legW: 5, armW: 4, musculosa: true, short: true, ojotas: true, panza: true, entradas: true, barba: true, cuadros: "#2a3224" },
  // Micaela, la del 2º: ~20, rubia de pelo largo lacio y suelto, remera negra grande de una banda (de pijama),
  // short celeste, medias largas blancas. Sale con el celular en la mano.
  rubia: { piel: ["#e6b896", "#b8866a", "#f6d2b4"], top: ["#26242c", "#121116", "#3e3c46"], bot: ["#8ab4d4", "#5e88aa", "#b0d2ea"], pie: ["#eeeae2", "#b8b4ac"],
    pelo: ["#e2c06a", "#b08c3e", "#f6e09a"], wB: 3, wF: 3, legW: 3, armW: 3, largo: 17, short: true, medias: true, corta: true, mujer: true, banda: "#c8423a" },
}

// dónde quedó la luz del celular y la muñeca de atrás en cada cuadro (el juego los usa)
const CEL = {}, MANO = {}
let ANIM = null

// pelo largo suelto: cae por la espalda y se va para atrás con el movimiento (a: ángulo; 0 = cuelga, + = hacia atrás)
function peloLargo(c, hx, hy, ps, k) {
  const a = ps.pelo ?? 0.2, len = k.largo, ph = ps.onda || 0
  for (let i = 0; i <= len; i++) { const t = i / len, ang = a * (0.35 + 0.9 * t) + Math.sin(t * 4 - ph) * 0.18 * t * (ps.latigo ?? 1)
    const x = hx - 3 - Math.sin(ang) * i * 0.95, y = hy - 5 + Math.cos(ang) * i * 0.95, w = R(5.5 - t * 3)
    c.hline(R(x) - w + 2, R(y), w, t > 0.7 ? k.pelo[1] : k.pelo[0]); c.px(R(x) - w + 2, R(y), k.pelo[1])
    if (i % 3 === 1 && t < 0.85) c.px(R(x), R(y), k.pelo[2]) }
}
// la cara de perfil y el pelo de arriba. boca: 0 cerrada, 1 abierta (miedo), 2 gritando. ojos: 0 apretados
function cabeza(c, hx, hy, ps, k) {
  const S = k.piel
  c.rect(hx - 2, hy - 4, 6, 7, S[0]); c.rect(hx - 2, hy - 4, 2, 7, S[1]); c.px(hx + 4, hy - 1, S[0]); c.px(hx + 4, hy, S[1]) // cara y nariz
  if (k.mujer) { c.px(hx + 3, hy + 2, "_"); c.px(hx + 2, hy + 2, S[1]) } else c.hline(hx - 1, hy + 3, 4, S[1]) // mentón: chico o con mandíbula
  c.px(hx + 2, hy - 3, S[2]); c.px(hx + 1, hy, S[2]) // luz en la frente y el pómulo
  if (ps.ojos === 0) c.hline(hx + 1, hy - 2, 3, "#2a1a16"); else { c.px(hx + 2, hy - 2, "#f2eee6"); c.px(hx + 3, hy - 2, "#1a1214") } // ojo (blanco y pupila: mira adelante)
  c.hline(hx + 1, hy - 3 - (ps.boca ? 1 : 0), 3, k.pelo[1]) // ceja (se levanta del susto)
  if (ps.boca === 2) { c.rect(hx + 2, hy, 2, 3, "#3a1216"); c.px(hx + 3, hy, "#e8e0d0"); c.px(hx + 4, hy + 1, S[1]) } // grita
  else if (ps.boca === 1) { c.rect(hx + 2, hy + 1, 2, 2, "#3a1216") }
  else c.px(hx + 3, hy + 1, k.mujer ? "#b05a5a" : S[1])
  c.px(hx - 1, hy - 1, S[1]); c.px(hx - 1, hy, S[0]) // oreja
  const H = k.pelo
  if (k.entradas) { // pelado arriba con entradas, canas a los costados y en la nuca
    c.hline(hx - 2, hy - 5, 5, S[0]); c.px(hx - 1, hy - 5, S[2]); c.rect(hx - 3, hy - 4, 2, 5, H[0]); c.px(hx - 3, hy - 4, H[2]); c.px(hx - 2, hy - 2, H[2]); c.px(hx, hy - 4, H[1])
  } else if (k.largo) { // pelo largo: casco con raya y flequillo de costado
    c.rect(hx - 3, hy - 7, 7, 3, H[0]); c.hline(hx - 2, hy - 8, 5, H[0]); c.rect(hx - 4, hy - 6, 2, 8, H[0]); c.rect(hx - 3, hy - 4, 2, 6, H[0])
    c.hline(hx - 1, hy - 7, 3, H[2]); c.px(hx + 2, hy - 8, H[2]); c.px(hx + 3, hy - 5, H[0]); c.px(hx + 4, hy - 5, H[0]); c.px(hx + 3, hy - 4, H[0]); c.px(hx - 3, hy - 1, H[2])
  } else { // corto
    c.rect(hx - 3, hy - 7, 7, 3, H[0]); c.hline(hx - 2, hy - 8, 5, H[0]); c.rect(hx - 3, hy - 4, 2, 3, H[0]); c.hline(hx - 1, hy - 7, 3, H[2]); c.px(hx + 3, hy - 5, H[0]); c.px(hx + 4, hy - 6, H[1])
  }
  if (k.barba) { c.hline(hx, hy + 2, 3, H[1]); c.px(hx + 3, hy + 1, H[1]); c.px(hx - 1, hy + 1, H[1]); c.px(hx + 1, hy + 2, k.entradas ? H[2] : H[0]); if (ps.boca) c.px(hx + 4, hy + 2, H[1]) }
}

// ---------------- el cuerpo ----------------
// pose: { hy, hx, lean, legs:[[muslo,rodilla]x2], arms:[[hombro,codo]x2], head, boca, ojos, pelo, onda, cel (el brazo de adelante
//         lleva el celular alumbrando), tirado (el brazo de atrás va estirado hacia atrás, agarrado) }
function persona(c, ps, k) {
  const hip = [18 + (ps.hx || 0) + (ps.ox || 0), groundHip(ps) + (ps.oy || 0)], lean = ps.lean || 0
  const sh = P(hip[0], hip[1], Math.PI - lean, 11), neck = P(hip[0], hip[1], Math.PI - lean, 13)
  const ux = (sh[0] - hip[0]) / 11, uy = (sh[1] - hip[1]) / 11, bk = [uy, -ux]
  const Q = (p, a, b) => [R(p[0] + ux * a + bk[0] * b), R(p[1] + uy * a + bk[1] * b)]
  const hx = R(neck[0]) + 1, hy = R(neck[1]) - 4 + (ps.head || 0)
  const leg = (th, kn, back) => {
    const knee = P(hip[0], hip[1], th, 8), ank = P(knee[0], knee[1], th - kn, 8), B = k.bot, S = k.piel
    if (k.short) { const m = P(hip[0], hip[1], th, 5); tube(c, hip, m, k.legW, back ? B[1] : B[0], B[1], back ? null : B[2]); tube(c, m, knee, k.legW - 1, back ? S[1] : S[0], S[1], null) }
    else tube(c, hip, knee, k.legW, back ? B[1] : B[0], B[1], back ? null : B[2])
    if (k.medias) { const m = P(knee[0], knee[1], th - kn, 2); tube(c, knee, m, 3, back ? S[1] : S[0], S[1], null); tube(c, m, ank, 3, back ? k.pie[1] : k.pie[0], k.pie[1], null) }
    else tube(c, knee, ank, Math.max(2, k.legW - 1), k.short ? (back ? S[1] : S[0]) : back ? B[1] : B[0], k.short ? S[1] : B[1], null)
    if (k.cuadros && !back) { const m = P(hip[0], hip[1], th, 3); c.px(R(m[0]), R(m[1]), k.cuadros); c.px(R(m[0]) + 1, R(m[1]) + 2, k.cuadros) } // la bermuda a cuadros
    const ax = R(ank[0]), ay = R(ank[1])
    if (k.ojotas) { c.hline(ax - 2, ay + 1, 6, back ? k.pie[1] : k.pie[0]); c.px(ax + 1, ay, back ? k.pie[1] : k.pie[0]); c.rect(ax - 1, ay - 1, 4, 2, back ? S[1] : S[0]); return } // ojotas: el pie se ve
    if (k.medias) { c.rect(ax - 2, ay, 5, 2, back ? k.pie[1] : k.pie[0]); c.px(ax + 3, ay + 1, k.pie[1]); return } // en medias
    c.rect(ax - 2, ay - 1, 5, 2, back ? k.pie[1] : k.pie[0]); c.hline(ax - 2, ay + 1, 7, back ? k.pie[1] : k.pie[0]); c.hline(ax - 1, ay + 2, 6, k.pie[1])
  }
  const arm = (s, e, back) => {
    const el = P(sh[0], sh[1], s, 6), wr = P(el[0], el[1], s + e, 6), T = k.top, S = k.piel
    if (k.musculosa) tube(c, sh, el, k.armW, back ? S[1] : S[0], S[1], back ? null : S[2])
    else if (k.corta) { const m = P(sh[0], sh[1], s, 3); tube(c, sh, m, k.armW + 1, back ? T[1] : T[0], T[1], null); tube(c, m, el, k.armW - 1, back ? S[1] : S[0], S[1], null) }
    else tube(c, sh, el, k.armW, back ? T[1] : T[0], T[1], null)
    tube(c, el, wr, Math.max(2, k.armW - 1), k.musculosa || k.corta ? (back ? S[1] : S[0]) : back ? T[1] : T[0], k.musculosa || k.corta ? S[1] : T[1], null)
    c.rect(R(wr[0]) - 1, R(wr[1]) - 1, 3, 3, back ? S[1] : S[0])
    return wr
  }
  if (k.largo) peloLargo(c, hx, hy, ps, k) // el pelo largo va detrás de todo
  // atrás: el brazo (o tirado hacia atrás por la mano) y la pierna
  const wb = arm(ps.arms[1][0], ps.arms[1][1], true)
  if (ANIM && ANIM.mano) MANO[ANIM.key] = [R(wb[0]) + 1, R(wb[1]) + 1]
  leg(ps.legs[1][0], ps.legs[1][1], true)
  // la mochila del padre, colgada de un hombro
  if (k.mochila) { const M = k.mochila, m1 = Q(sh, -1, k.wB), m2 = Q(sh, -1, k.wB + 5), m3 = Q(sh, -10, k.wB + 5), m4 = Q(sh, -10, k.wB)
    c.poly([...m1, ...m2, ...m3, ...m4], M[0]); c.line(...m2, ...m3, M[1]); c.line(...m1, ...m2, M[2]); const b = Q(sh, -6, k.wB + 3); c.hline(b[0] - 1, b[1], 3, M[1]) }
  // el torso
  const T = k.top, q1 = Q(hip, -1, k.wB), q2 = Q(hip, 11, k.wB), q3 = Q(hip, 11, -k.wF + (k.panza ? 2 : 0)), q4 = Q(hip, -1, -k.wF)
  c.poly([...q1, ...q2, ...q3, ...q4], T[0]); c.line(...q1, ...q2, T[1]); c.line(...Q(hip, 0, -k.wF + 1), ...Q(hip, 10, -k.wF + 1 + (k.panza ? 2 : 0)), T[2])
  if (k.panza) { const bc = Q(hip, 4, -k.wF + 1); c.ellipse(bc[0], bc[1], 3, 3, T[0]); c.px(bc[0] + R(-bk[0] * 2), bc[1] + R(-bk[1] * 2), T[2]); const m = Q(hip, 2, -k.wF - 1); c.px(m[0], m[1], T[1]) } // panza
  if (k.musculosa) { const a = Q(hip, 11, k.wB - 1), b = Q(hip, 7, k.wB - 2); c.line(...a, ...b, k.piel[1]); const d = Q(hip, 8, -k.wF + 2); c.px(d[0], d[1], "#b8a070"); const d2 = Q(hip, 5, -1); c.px(d2[0], d2[1], "#b8a070") } // sisa y manchas
  if (k.capucha) { const a = Q(sh, 0, k.wB - 1), b = Q(sh, -3, k.wB + 1); c.rect(Math.min(a[0], b[0]), Math.min(a[1], b[1]), 3, 3, T[1]); const z1 = Q(hip, 10, -k.wF + 2), z2 = Q(hip, 0, -k.wF + 2); c.line(...z1, ...z2, T[1]); const bo = Q(hip, 2, -k.wF + 2); c.hline(bo[0] - 1, bo[1], 3, T[1]) } // capucha, cierre y bolsillo
  if (k.banda) { const b = Q(hip, 7, -1); c.rect(b[0] - 1, b[1] - 1, 3, 2, k.banda); c.px(b[0], b[1] + 1, "#e8e0d0") } // el estampado de la remera
  if (k.encima) k.encima(c, { hip, sh, Q, ps }) // lo que lleva sobre la ropa (arte/cap5.px.js): pechera, vendas
  // la cintura
  if (!k.musculosa || k.short) c.line(...Q(hip, 0, k.wB), ...Q(hip, 0, -k.wF), k.bot[1])
  leg(ps.legs[0][0], ps.legs[0][1], false)
  if (k.falda) k.falda(c, { hip, sh, Q, ps, P }) // guardapolvo o camisón, por encima de las piernas
  // el bebé: un bollito en una mantita amarilla contra el pecho, la cabecita asoma y llora
  if (k.bebe) { const b = Q(hip, 7, -k.wF - 2)
    c.ellipse(b[0], b[1], 4, 3, "#e8d48a"); c.hline(b[0] - 3, b[1] + 2, 6, "#b8a462"); c.px(b[0] - 2, b[1] - 1, "#f6ecb8"); c.px(b[0] + 1, b[1] + 1, "#b8a462") // la manta
    c.rect(b[0] + 1, b[1] - 4, 3, 3, "#ecbc98"); c.px(b[0] + 1, b[1] - 4, "#e8d48a"); c.px(b[0] + 3, b[1] - 3, ps.boca ? "#7a2a2a" : "#a8714f"); c.px(b[0] + 2, b[1] - 2, "#e8a0a0") } // la carita
  cabeza(c, hx, hy, ps, k)
  if (k.cara) k.cara(c, hx, hy, ps) // gorra, barbijo, rodete
  // adelante: el brazo; con el celular, alumbrando hacia adelante y abajo
  const wf = arm(ps.arms[0][0], ps.arms[0][1], false)
  if (ps.cel) { const x = R(wf[0]), y = R(wf[1]); c.rect(x - 1, y - 3, 2, 4, "#1c1c22"); c.px(x, y - 3, "#2a2a32"); c.px(x + 1, y - 2, "#fffbe8"); c.rect(x - 1, y - 1, 3, 2, k.piel[0])
    if (ANIM) CEL[ANIM.key] = [x + 2, y - 1] }
  if (ps.mano) ps.mano(c, wf, wb)
}

// ---------------- animaciones ----------------
const V = { w: 44, h: 50, outline: "k" }
const RUN16 = [
  [0.75, 0.15], [0.45, 0.45], [0.2, 0.5], [0.0, 0.45], [-0.3, 0.3], [-0.55, 0.25], [-0.7, 0.6], [-0.6, 1.3],
  [-0.45, 1.9], [-0.15, 2.3], [0.3, 2.3], [0.8, 2.0], [1.1, 1.3], [1.05, 0.6], [0.9, 0.25], [0.8, 0.15],
]
const RUN_LIFT = [0, 0, 0, 0, 0, 1, 2, 1, 0, 0, 0, 0, 0, 1, 2, 1]
const armFor = (th, k) => { const n = Math.max(-1, Math.min(1, (th - 0.2) / 0.9)); return [0.1 - 1.35 * n * k, 1.3 + 0.2 * n] }
// corre: desesperado, inclinado, los brazos van y vienen (el que lleva algo lo deja quieto)
function corre(f, k, o = {}) {
  const a = RUN16[f % 16], b = RUN16[(f + 8) % 16], sw = o.amp ?? 1
  const legs = [[a[0] * sw, a[1] * (0.6 + 0.4 * sw)], [b[0] * sw, b[1] * (0.6 + 0.4 * sw)]]
  return { ground: true, lift: R(RUN_LIFT[f % 16] * sw), lean: o.lean ?? 0.34, legs, arms: [armFor(b[0], 1), armFor(a[0], 1)], head: f % 8 < 4 ? 0 : 1, pelo: 0.95 + 0.15 * Math.sin(f / 16 * Math.PI * 4), onda: f / 16 * Math.PI * 4 }
}
// baja corriendo la escalera (escalones de 8 de pisada y 5 de alto): como Josefa en la escalera, pero salteando apurado
function ikLeg(fx, fy) { const d = Math.min(15.8, Math.hypot(fx, fy)), phi = Math.atan2(fx, fy), b = Math.acos(d / 16); return [phi + b, 2 * b] }
function baja(f) {
  const ease = (v) => v * v * (3 - 2 * v)
  const foot = (u) => { if (u < 1) return [4 - 8 * u, 15 - 5 * u]; const v = u - 1; return [-4 + 8 * ease(v), 10 + 5 * v * v - 3.5 * Math.sin(Math.PI * v)] }
  const u = f / 4, a = foot(u % 2), b = foot((u + 1) % 2), sw = Math.sin(u * Math.PI)
  return { hy: R(Math.abs(sw) * 1.5), lean: 0.12, legs: [ikLeg(...a), ikLeg(...b)], arms: [[0.3 - 0.9 * sw, 1.3], [0.3 + 0.9 * sw, 1.3]], head: 1, pelo: 0.7 + 0.2 * Math.abs(sw), onda: u * Math.PI }
}
const reg = (name, o, fn) => { const { mano, ...op } = o; anim(name, op, (c) => { ANIM = { key: name + "_" + (c.frame || 0), mano }; try { fn(c) } finally { ANIM = null } }) }

// el padre: el celular adelante alumbrando los escalones (el brazo casi quieto), la mochila a la espalda
const CELARM = [1.25, 0.55]
reg("padre_corre", { ...V, frames: 16, fps: 20 }, (c) => { const p = corre(c.frame, K.padre); persona(c, { ...p, arms: [[CELARM[0] + 0.05 * Math.sin(c.frame), CELARM[1]], p.arms[1]], cel: true, boca: 1 }, K.padre) })
reg("padre_baja", { ...V, frames: 8, fps: 12 }, (c) => { const p = baja(c.frame); persona(c, { ...p, arms: [[CELARM[0] - 0.15, CELARM[1] + 0.2], p.arms[1]], cel: true, boca: 1 }, K.padre) })
// la madre: los dos brazos abrazan al bebé contra el pecho; el pelo vuela
const ABRAZA = [[0.55, 2.0], [0.35, 2.2]]
reg("madre_corre", { ...V, frames: 16, fps: 20 }, (c) => { const p = corre(c.frame, K.madre, { lean: 0.26, amp: 0.85 }); persona(c, { ...p, arms: ABRAZA, boca: c.frame % 8 < 4 ? 1 : 2 }, K.madre) })
reg("madre_baja", { ...V, frames: 8, fps: 12 }, (c) => { const p = baja(c.frame); persona(c, { ...p, lean: 0.06, arms: ABRAZA, boca: c.frame % 4 < 2 ? 1 : 2 }, K.madre) })
// el del 3º: corre como puede, pesado, con la boca abierta
reg("cuarenton_corre", { ...V, frames: 16, fps: 18 }, (c) => { const p = corre(c.frame, K.cuarenton, { lean: 0.3, amp: 0.9 }); persona(c, { ...p, boca: 1 }, K.cuarenton) })
reg("cuarenton_baja", { ...V, frames: 8, fps: 11 }, (c) => persona(c, { ...baja(c.frame), boca: 1 }, K.cuarenton))
// muerto en el lobby: boca abajo, un brazo estirado hacia la puerta de calle (le faltó poco), un charco debajo.
// Cuadro ancho (64x24) y pisa en y = 21.
reg("cuarenton_muerto", { w: 64, h: 24, outline: "k" }, (c) => {
  c.ellipse(30, 19, 20, 3, "#3a0a0e"); c.ellipse(28, 19, 14, 2, "#5a1016"); c.px(22, 18, "#8a2028"); c.px(36, 19, "#7a1a22") // el charco
  const k = K.cuarenton, S = k.piel, T = k.top, B = k.bot
  // las piernas, una doblada (de costado, hacia la izquierda; la cabeza a la derecha)
  c.line(8, 15, 20, 16, B[1], 5); c.line(8, 15, 20, 16, B[0], 4); c.px(12, 15, k.cuadros); c.px(16, 16, k.cuadros) // bermuda
  c.line(2, 17, 8, 15, S[1], 3); c.line(4, 12, 10, 14, S[0], 3); c.hline(0, 18, 4, k.pie[0]); c.px(2, 11, k.pie[0]); c.px(3, 11, k.pie[1]) // pantorrillas y ojotas
  // el torso boca abajo: la musculosa manchada, la espalda con un tarascón
  c.rect(20, 12, 18, 7, T[0]); c.hline(20, 12, 18, T[2]); c.hline(20, 18, 18, T[1]); c.rect(30, 13, 4, 3, "#8a2028"); c.px(31, 12, "#5a1016"); c.px(26, 15, "#b8a070")
  c.ellipse(28, 19, 6, 1, T[1]) // la panza aplastada
  // el brazo de abajo, estirado hacia adelante (la mano abierta) y el otro doblado junto a la cabeza
  c.line(38, 17, 60, 17, S[1], 3); c.line(38, 16, 60, 16, S[0], 2); c.rect(60, 15, 3, 3, S[0]); c.px(62, 18, S[1])
  c.line(37, 13, 44, 11, S[0], 3); c.line(44, 11, 46, 14, S[1], 2)
  // la cabeza de costado, la cara contra el piso; las entradas y las canas
  c.rect(39, 13, 7, 6, S[0]); c.rect(39, 13, 7, 2, S[1]); c.rect(39, 15, 2, 4, k.pelo[0]); c.px(40, 16, k.pelo[2]); c.hline(44, 18, 3, k.pelo[1]); c.px(45, 16, "#2a1a16")
  c.px(42, 19, "#5a1016"); c.px(47, 19, "#8a2028") // sangre de la boca
})
// la rubia: sale corriendo con el celular en la mano (y alumbra)
reg("rubia_corre", { ...V, frames: 16, fps: 20 }, (c) => { const p = corre(c.frame, K.rubia, { lean: 0.3 }); persona(c, { ...p, arms: [[1.1 + 0.15 * Math.sin(c.frame / 16 * Math.PI * 2), 0.7], p.arms[1]], cel: true, boca: 1 }, K.rubia) })
// la agarran: el poseído la toma del brazo de atrás y tira. Cabeza para atrás, el brazo de atrás estirado, el de adelante
// se va hacia adelante (suelta el celular en el cuadro 1), grita, los pies frenan. 6 cuadros, queda en el último.
reg("rubia_agarrada", { ...V, frames: 6, fps: 12, loop: false, mano: true }, (c) => { const f = c.frame
  const lean = [0.3, -0.05, -0.25, -0.35, -0.4, -0.42][f], hx = [0, 2, 4, 5, 6, 6][f]
  persona(c, { lean, hx, hy: [0, 1, 1, 1, 2, 2][f], legs: [[[0.8, 0.2], [0.7, 0.3], [0.6, 0.2], [0.55, 0.15], [0.6, 0.1], [0.65, 0.1]][f], [[-0.6, 1.2], [-0.4, 0.6], [-0.3, 0.3], [-0.35, 0.25], [-0.3, 0.2], [-0.3, 0.2]][f]],
    arms: [[[1.1, 0.7], [1.9, 0.3], [1.8, 0.2], [1.7, 0.15], [1.75, 0.1], [1.7, 0.1]][f], [[-0.5, 1.2], [-1.4, 0.3], [-1.6, 0.1], [-1.65, 0.05], [-1.7, 0.05], [-1.7, 0.05]][f]],
    cel: f === 0, boca: f === 0 ? 1 : 2, ojos: f >= 3 && f % 2 ? 0 : 1, head: [0, -1, -1, 0, 0, 0][f], pelo: [0.95, -0.2, -0.5, -0.3, -0.45, -0.35][f], onda: f * 1.6, latigo: 1.6 }, K.rubia) })
// se la llevan: arrastrada para atrás, los talones resbalan, el brazo de adelante estirado pidiendo ayuda. 6 cuadros en loop.
reg("rubia_arrastrada", { ...V, frames: 6, fps: 10, mano: true }, (c) => { const f = c.frame, j = Math.sin(c.phase * Math.PI * 2)
  persona(c, { lean: -0.5 - 0.06 * j, hx: 6, hy: 3 + R(j), legs: [[0.9 + 0.15 * j, 0.5], [0.7 - 0.15 * j, 0.6]], arms: [[1.75 + 0.15 * j, 0.15 - 0.1 * j], [-1.75, 0.05]],
    boca: 2, ojos: f % 3 ? 1 : 0, head: -1, pelo: -0.55 + 0.25 * j, onda: c.phase * 12, latigo: 1.4 }, K.rubia) })
// si Josefa les tira a tiempo (Cap. 4): se suelta y escapa escaleras abajo, sin el celular (se le cayó), con el pelo suelto
reg("rubia_huye", { ...V, frames: 16, fps: 20 }, (c) => { const p = corre(c.frame, K.rubia, { lean: 0.34, amp: 0.95 }); persona(c, { ...p, boca: c.frame % 8 < 4 ? 1 : 2 }, K.rubia) })
reg("rubia_baja", { ...V, frames: 8, fps: 13 }, (c) => persona(c, { ...baja(c.frame), lean: 0.1, boca: 1 }, K.rubia))
// Cap. 4, el forcejeo (pedido de Cris): dos poseídos la tienen del brazo de atrás y del pelo, y Josefa la agarra de la muñeca
// de adelante. Ella se estira hacia Josefa con todo el cuerpo, los pies resbalan, grita; los tirones la sacuden para los dos
// lados y el pelo latiguea. 12 cuadros en loop. Las muñecas: MANO (la de atrás) y FRENTE (la de adelante, la que agarra Josefa).
const FORCEJEA = (f) => { const p = f / 12 * Math.PI * 2, j = Math.sin(p), k = Math.max(0, Math.sin(p * 2 + 0.4)), q = Math.sin(p * 3)
  return { lean: 0.42 + 0.12 * j - 0.1 * k, hx: R(-1 - 1.5 * j + k), hy: 2 + R(0.6 * k), legs: [[0.75 + 0.12 * j, 0.2 + 0.15 * k], [-0.45 + 0.1 * q, 0.7 + 0.25 * j]],
    arms: [[1.72 - 0.08 * j, 0.06 + 0.05 * k], [-1.55 - 0.1 * j, 0.12 + 0.08 * q]], boca: f % 6 < 4 ? 2 : 1, ojos: f % 4 === 3 ? 0 : 1, head: R(0.5 - 0.6 * j),
    pelo: -0.55 - 0.25 * j + 0.2 * k, onda: p * 2.5, latigo: 1.8 } }
reg("rubia_forcejea", { ...V, frames: 12, fps: 12, mano: true }, (c) => persona(c, FORCEJEA(c.frame), K.rubia))
// la suelta: Josefa la arranca de un tirón; sale lanzada hacia adelante, trastabilla, cae de rodillas y se tapa la cabeza
// mientras Josefa les tira. 12 cuadros, queda en el último (temblando: rubia_tapa).
const KNEEL = [[0.42, 2.05], [0.12, 1.75]]
const SUELTA = [
  { lean: 0.62, hx: 2, hy: 1, legs: [[1.0, 0.3], [-0.8, 0.9]], arms: [[1.9, 0.15], [-1.1, 0.5]], boca: 2, head: 0, pelo: -0.9 },
  { lean: 0.75, hx: 4, hy: 0, legs: [[0.35, 1.5], [-0.55, 0.3]], arms: [[1.6, 0.4], [-0.4, 0.9]], boca: 2, head: 0, pelo: -0.6 },
  { lean: 0.82, hx: 5, hy: 1, legs: [[0.95, 0.45], [-0.7, 1.4]], arms: [[1.3, 0.6], [0.3, 0.9]], boca: 1, head: 1, pelo: -0.2 },
  { lean: 0.95, hx: 6, hy: 3, legs: [[0.6, 1.3], [-0.2, 1.0]], arms: [[1.15, 0.5], [0.8, 0.6]], boca: 1, head: 1, pelo: 0.3 },
  { lean: 0.85, hx: 6, hy: 6, legs: [[0.7, 1.9], [0.3, 1.6]], arms: [[0.75, 0.25], [0.55, 0.3]], boca: 2, head: 1, pelo: 0.7 },
  { lean: 0.7, hx: 6, hy: 9, legs: KNEEL, arms: [[0.45, 0.2], [0.3, 0.25]], boca: 2, head: 1, pelo: 0.9 },
  { lean: 0.6, hx: 6, hy: 9, legs: KNEEL, arms: [[1.2, 1.2], [1.0, 1.3]], boca: 1, ojos: 0, head: 1, pelo: 0.75 },
  { lean: 0.62, hx: 6, hy: 9, legs: KNEEL, arms: [[2.2, 1.6], [2.0, 1.7]], boca: 1, ojos: 0, head: 2, pelo: 0.6 },
  { lean: 0.68, hx: 6, hy: 9, legs: KNEEL, arms: [[2.6, 1.75], [2.4, 1.8]], boca: 0, ojos: 0, head: 2, pelo: 0.55 },
  { lean: 0.7, hx: 6, hy: 9, legs: KNEEL, arms: [[2.7, 1.8], [2.5, 1.85]], boca: 0, ojos: 0, head: 2, pelo: 0.5 },
  { lean: 0.72, hx: 6, hy: 10, legs: KNEEL, arms: [[2.75, 1.8], [2.55, 1.85]], boca: 0, ojos: 0, head: 3, pelo: 0.5 },
  { lean: 0.72, hx: 6, hy: 10, legs: KNEEL, arms: [[2.75, 1.82], [2.55, 1.86]], boca: 0, ojos: 0, head: 3, pelo: 0.5 }]
reg("rubia_suelta", { ...V, frames: 12, fps: 14, loop: false }, (c) => persona(c, { ...SUELTA[c.frame], onda: c.frame * 1.3, latigo: 1.4 }, K.rubia))
// tapada, temblando con cada tiro (4 cuadros en loop)
reg("rubia_tapa", { ...V, frames: 4, fps: 12 }, (c) => { const j = [0, 1, 0, -1][c.frame]
  persona(c, { ...SUELTA[11], hx: 6 + (j > 0 ? 1 : 0), hy: 10 + (j < 0 ? 1 : 0), arms: [[2.75 + 0.05 * j, 1.82], [2.55 - 0.05 * j, 1.86]], onda: c.frame, latigo: 0.6 }, K.rubia) })
// se levanta y arranca a correr (6 cuadros): de rodillas a la primera zancada de rubia_huye
reg("rubia_levanta", { ...V, frames: 6, fps: 14, loop: false }, (c) => { const f = c.frame, t = f / 5, e = t * t * (3 - 2 * t), r0 = corre(0, K.rubia, { lean: 0.34, amp: 0.95 })
  const mix = (a, b) => a + (b - a) * e
  persona(c, { lean: mix(0.72, 0.5), hx: R(mix(6, 0)), hy: R(mix(10, 0)), legs: [[mix(KNEEL[0][0], r0.legs[0][0]), mix(KNEEL[0][1], r0.legs[0][1])], [mix(KNEEL[1][0], r0.legs[1][0]), mix(KNEEL[1][1], r0.legs[1][1])]],
    arms: [[mix(2.75, r0.arms[0][0]), mix(1.82, r0.arms[0][1])], [mix(2.55, r0.arms[1][0]), mix(1.86, r0.arms[1][1])]], boca: f > 2 ? 1 : 0, ojos: f > 1 ? 1 : 0, head: R(mix(3, 0)), pelo: mix(0.5, 0.9), onda: f }, K.rubia) })
sheet("vecinos", ["padre_*", "madre_*", "cuarenton_*", "rubia_*"], { pad: 1 })

// pxl dibuja recién después de leer el archivo: acá se recorren las poses con un lienzo que no pinta, para sacar
// dónde está la luz del celular y la muñeca de la rubia en cada cuadro (con el borde de 1 px del contorno).
{
  const nada = { rect() { }, px() { }, line() { }, hline() { }, vline() { }, poly() { }, ellipse() { }, circ() { } }
  const corridas = [["padre_corre", 16, (f) => persona(nada, { ...corre(f, K.padre), arms: [[CELARM[0] + 0.05 * Math.sin(f), CELARM[1]], corre(f, K.padre).arms[1]], cel: true }, K.padre)],
    ["padre_baja", 8, (f) => persona(nada, { ...baja(f), arms: [[CELARM[0] - 0.15, CELARM[1] + 0.2], baja(f).arms[1]], cel: true }, K.padre)],
    ["rubia_corre", 16, (f) => persona(nada, { ...corre(f, K.rubia, { lean: 0.3 }), arms: [[1.1 + 0.15 * Math.sin(f / 16 * Math.PI * 2), 0.7], corre(f, K.rubia, { lean: 0.3 }).arms[1]], cel: true }, K.rubia)]]
  for (const [n, fr, fn] of corridas) for (let f = 0; f < fr; f++) { ANIM = { key: n + "_" + f }; fn(f); ANIM = null }
  const agarr = (f) => { const lean = [0.3, -0.05, -0.25, -0.35, -0.4, -0.42][f]
    return { lean, hx: [0, 2, 4, 5, 6, 6][f], hy: [0, 1, 1, 1, 2, 2][f], legs: [[[0.8, 0.2], [0.7, 0.3], [0.6, 0.2], [0.55, 0.15], [0.6, 0.1], [0.65, 0.1]][f], [[-0.6, 1.2], [-0.4, 0.6], [-0.3, 0.3], [-0.35, 0.25], [-0.3, 0.2], [-0.3, 0.2]][f]],
      arms: [[[1.1, 0.7], [1.9, 0.3], [1.8, 0.2], [1.7, 0.15], [1.75, 0.1], [1.7, 0.1]][f], [[-0.5, 1.2], [-1.4, 0.3], [-1.6, 0.1], [-1.65, 0.05], [-1.7, 0.05], [-1.7, 0.05]][f]] } }
  for (let f = 0; f < 6; f++) { ANIM = { key: "rubia_agarrada_" + f, mano: true }; persona(nada, agarr(f), K.rubia); ANIM = null }
  for (let f = 0; f < 6; f++) { const j = Math.sin(f / 6 * Math.PI * 2); ANIM = { key: "rubia_arrastrada_" + f, mano: true }
    persona(nada, { lean: -0.5 - 0.06 * j, hx: 6, hy: 3 + R(j), legs: [[0.9 + 0.15 * j, 0.5], [0.7 - 0.15 * j, 0.6]], arms: [[1.75 + 0.15 * j, 0.15 - 0.1 * j], [-1.75, 0.05]] }, K.rubia); ANIM = null }
  const mas1 = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, [v[0] + 1, v[1] + 1]]))
  console.log("VECINOS_CEL " + JSON.stringify(mas1(CEL)))
}
