// Cap. 5: el Tomero con el FAL y llevando la camilla. Se pega atrás de personajes.px.js y pelea.px.js (ver tools/arte/cap5.sh).
// Lo que hace con la escopeta sale otra vez con el fusil: "tomerofal_*", "tomerosinfal_*", "tomerocuerofal_*" y "tomerocuerosinfal_*".
const CON_FAL = [], CON = (n, o, fn) => {
  for (const [pre, sin, cuero] of [["tomero", false, false], ["tomerosin", true, false], ["tomerocuero", false, true], ["tomerocuerosin", true, true]]) {
    const full = pre + n; CON_FAL.push(full)
    anim(full, o, (c) => { SINMOCHILA = sin; CUERO = cuero; FAL = /^fal/.test(n); ANIM = { name: "tomero_" + n, full, c }; try { return fn(c) } finally { SINMOCHILA = CUERO = FAL = false } })
  }
}
// el caño es más largo que el de la escopeta: el cuadro lleva 8 píxeles más de cada lado
const TF = { w: 76, h: 62, outline: "k" }, M = (p) => ({ ...p, ox: p.ox + 8, oy: p.oy + 6 })
AIM_STAND.forEach((a, i) => CON("fal_apunta" + i, { ...TF, frames: 2, fps: 1 }, (c) => tomero(c, { ...M(standAim(a)), flash: c.frame })))
AIM_CROUCH.forEach((a, i) => CON("fal_agapunta" + i, { ...TF, frames: 2, fps: 1 }, (c) => tomero(c, { ...M(crouchAim(a)), flash: c.frame })))
AIM_PRONE.forEach((a, i) => CON("fal_tierrapunta" + i, { ...TF, frames: 2, fps: 1 }, (c) => tomero(c, { ...M(proneP(a)), flash: c.frame })))
CON("fal_guardia", { ...TF, frames: 4, fps: 6 }, (c) => tomero(c, { ...M(standAim(-0.45)), hy: 1 + [0, 1, 1, 0][c.frame], aim: -0.62 })) // el caño bajo, listo
CON("fal_repta", { ...TF, frames: 8, fps: 9 }, (c) => { const f = c.frame, ph = f / 8 * Math.PI * 2, k = Math.sin(ph), k2 = -k, thA = -1.55 + 0.55 * Math.max(0, k), thB = -1.55 + 0.55 * Math.max(0, k2), arm = (q) => q > 0 ? [1.25 + 0.35 * q, 0.2 + 0.3 * (1 - q)] : [0.55 - 0.25 * q, 1.2 + 0.2 * q]
  tomero(c, { ...M({ ox: OX - 3, oy: OY }), hy: 13, lean: 1.5 - 0.04 * Math.abs(k), prone: true, hx: Math.round(-k * 0.8), legs: [[thA, thA + 1.72], [thB, thB + 1.72]], arms: [arm(k2), arm(k)], gunHand: true, head: -1 + (Math.abs(k) > .7 ? 1 : 0) }) })
// de la otra punta: las manos adelante, abajo, agarrando los palos
const PALOS = [[0.72, 0.1], [0.6, 0.12]]
CON("_lleva", { ...T, frames: 12, fps: 12 }, (c) => tomero(c, { ...walkPose12(c.frame), lean: 0.06, arms: PALOS }))
CON("_llevaq", { ...T, frames: 6, fps: 5 }, (c) => tomero(c, { lean: 0.04, hy: 1, legs: [[0.14, 0.08], [-0.14, 0.06]], arms: PALOS, head: c.frame > 2 ? 1 : 0 }))
// se agacha y acaricia al perro: una rodilla al piso y la mano que va y viene por el lomo
CON("_acaricia", { ...T, frames: 8, fps: 9 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2); tomero(c, { hy: 6, lean: 0.34 + 0.03 * s, legs: [[1.3, 1.3], [0.0, 1.57]], arms: [[1.12 + 0.16 * s, 0.12 - 0.1 * s], [0.5, 0.9]], head: 1 }) })
{
  const out = {}, geo = (p) => { const ps = M(p), hx = 18 + (ps.hx || 0) + ps.ox, hy = groundHip(ps) + ps.oy, sh = P(hx, hy, Math.PI - (ps.lean || 0), 11), m = aimGeom(sh, ps.aim).at(23); return [Math.round(m[0]) + 1, Math.round(m[1]) + 1] }
  AIM_STAND.forEach((a, i) => out["fal_apunta" + i] = geo(standAim(a)))
  AIM_CROUCH.forEach((a, i) => out["fal_agapunta" + i] = geo(crouchAim(a)))
  AIM_PRONE.forEach((a, i) => out["fal_tierrapunta" + i] = geo(proneP(a)))
  console.log("FAL_BOCA " + JSON.stringify(out))
}
// con una barreta en la mano (la de la ferretería): las mismas poses que Josefa con la suya, de pelea.px.js
for (const n of ["pguardia", "pjab", "pgancho", "ppatada"]) {
  const [frames, fps, fn] = MOVIDAS[n]
  CON("_bar_" + n, { ...TW, frames, fps, loop: false }, (c) => { BAR = true; try { return tomero(c, { barA: 2.85, ...fn(c.frame, true) }) } finally { BAR = false } })
}
// los poseídos cuando el perro los agarra: de la pierna de adelante, estirada, con el cuerpo que se va; y del brazo, que se les va para abajo
const MORDIDOS = []
for (const pre of ["poseido", "mujer", "gordo", "marido"]) { const K = TYPES[pre], SW = K.swap ? { swap: K.swap } : {}, g = K.belly ? 0.7 : 1
  const ani = (n, fn) => { MORDIDOS.push(pre + n); anim(pre + n, { ...Z0, ...SW, frames: 8, fps: 13 }, (c) => { const p = c.phase * Math.PI * 2; poseido(c, fn(c.frame, Math.sin(p), Math.sin(p * 2), Math.max(0, Math.sin(p))), K) }) }
  ani("_perropierna", (f, s, s2, k) => ({ lean: 0.5 + 0.16 * g * s, hx: R(-1 + 1.6 * k), hy: 2 + R(k), legs: [[0.86 + 0.08 * k, 0.18 + 0.12 * s2], [-0.5 + 0.05 * s, 0.35 + 0.15 * k]], arms: [[1.0 + 0.35 * s2, 0.35], [1.7 + 0.5 * s, 0.4]], head: 2, bite: f % 4 === 1 ? 1 : 0 }))
  ani("_perrobrazo", (f, s, s2, k) => ({ lean: 0.42 + 0.14 * g * k, hx: R(1.4 * k), hy: 1 + R(k), legs: [[0.5, 0.42 + 0.12 * k], [-0.5 - 0.04 * s, 0.2 + 0.08 * k]], arms: [[1.12 - 0.14 * k + 0.07 * s2, 0.12], [-0.5 - 0.45 * s, 0.6]], head: 1 + R(k), bite: f % 4 === 2 ? 2 : 0 })) }
// ---- la pelea con cansancio y zombies que rodean (pedido de Cris, 2026-12-25; scripts/rodeo.gd y tomero.gd) ----
// sin aire: doblado, con las manos en las rodillas; la espalda sube y baja, y de a ratos levanta la cabeza para mirar
CON("_jadea", { ...TW, frames: 10, fps: 9 }, (c) => { const p = c.phase * Math.PI * 2, b = Math.sin(p * 2), m = c.frame > 6 ? 1 : 0
  return tomero(c, pose({ hx: -3, lean: 1.16 - 0.14 * b - 0.12 * m, head: m ? 0 : 2, legs: [[0.62 + 0.02 * b, 0.72 + 0.05 * b], [-0.34, 0.42 + 0.05 * b]], arms: [[0.5 - 0.06 * b, 0.12 + 0.1 * b], [0.12 - 0.05 * b, 0.2 + 0.08 * b]] })) })
// en guardia y agitado: los puños se le caen, los hombros le suben con cada bocanada
const AGITADO = (f) => { const p = f / 10 * Math.PI * 2, b = Math.sin(p), d = Math.sin(p - 0.9); return pose({ hx: R(-1 + 0.7 * b), lean: 0.4 - 0.1 * b, head: b > 0.3 ? 0 : 1, legs: [[0.5 + 0.03 * b, 0.62 + 0.08 * b], [-0.42, 0.36 + 0.06 * b]], arms: [[0.2 + 0.1 * d, 0.85 + 0.12 * d], [0.42 + 0.1 * d, 1.1 + 0.1 * d]] }) }
// el golpe cansado: revolea el brazo con el cuerpo, se va de largo atrás del golpe y le cuesta volver
const CANSADO = (f) => CLAVES([[0, AGITADO(0)], [5, pose({ hx: -3, lean: 0.12, head: 1, legs: [[0.45, 0.55], [-0.5, 0.5]], arms: [[0.3, 0.9], [-1.0, 0.7]] }), "s"], [8, pose({ hx: 5, lean: 0.62, head: 2, legs: [[0.9, 1.0], [-0.62, 0.25]], arms: [[-0.2, 0.7], [1.35, 0.35]] }), "g"],
  [11, pose({ hx: 7, lean: 0.88, head: 2, legs: [[1.0, 1.25], [-0.68, 0.32]], arms: [[-0.5, 0.6], [0.6, 0.5]] }), "s"], [15, AGITADO(0)]], f)
for (const [n, frames, fps, fn] of [["pagitado", 10, 11, AGITADO], ["pcansado", 16, 24, CANSADO]]) {
  CON("_" + n, { ...TW, frames, fps }, (c) => tomero(c, { ...fn(c.frame), crossFront: n === "pcansado" && c.frame > 6 && c.frame < 11 }))
  CON("_bar_" + n, { ...TW, frames, fps }, (c) => { BAR = true; try { return tomero(c, { ...fn(c.frame), barA: n === "pagitado" ? 2.2 + 0.1 * Math.sin(c.phase * 6.28) : [2.2, 2.4, 2.6, 2.8, 2.9, 3, 2.4, 1.4, 0.5, 0.1, 0, 0.3, 0.9, 1.5, 1.9, 2.2][c.frame] }) } finally { BAR = false } })
}
// lo tienen de atrás, con los brazos trabados: hace fuerza para los dos lados y patea para no caerse
CON("_sujeto", { ...TW, frames: 8, fps: 11 }, (c) => { const s = Math.sin(c.phase * Math.PI * 2), k = Math.max(0, Math.sin(c.phase * Math.PI * 4 + 0.6))
  return tomero(c, pose({ hx: R(2.2 * s), lean: -0.12 + 0.42 * s, head: [0, 1, 1, 0, 0, -1, -1, 0][c.frame], legs: [[0.6 + 0.3 * k, 0.5 + 0.55 * k], [-0.42 + 0.12 * s, 0.45 - 0.12 * s]], arms: [[-0.35 + 0.22 * s, 1.35 + 0.2 * k], [-0.6 - 0.2 * s, 1.15 + 0.2 * k]] })) })
{ const [frames, fps, fn] = MOVIDAS.remate; CON("_pisa", { ...TW, frames, fps, loop: false }, (c) => tomero(c, fn(c.frame))) } // el pisotón al que quedó en el piso
// los poseídos: agarran de atrás, y se levantan después de caerse de espaldas (el último cuadro de "_cae")
const DEL_GRUPO = []
for (const pre of ["poseido", "gordo", "marido", "mujer"]) { const K = TYPES[pre], SW = K.swap ? { swap: K.swap } : {}, g = K.belly ? 0.7 : 1
  const ani = (n, o, fn) => { DEL_GRUPO.push(pre + n); anim(pre + n, { ...o, ...SW }, (c) => poseido(c, fn(c.frame, Math.sin(c.phase * Math.PI * 2)), K)) }
  if (pre !== "mujer") ani("_sujeta", { w: 60, h: 50, outline: "k", frames: 8, fps: 11 }, (f, s) => ({ ox: 8, ground: true, lean: 0.16 + 0.22 * s * g, hx: R(1 + 2 * s * g), legs: [[0.5 + 0.08 * s, 0.4], [-0.55 + 0.08 * s, 0.25]], arms: [[1.32 + 0.12 * s, 0.75 - 0.1 * s], [1.5 - 0.1 * s, 0.6]], head: [0, 1, 2, 2, 1, 0, 0, 0][f], bite: [1, 2, 2, 1, 0, 0, 1, 1][f] }))
  // rueda sobre un brazo, junta las rodillas, se empuja con las manos y sube de a tirones, la cabeza a lo último
  ani("_para", { ...ZW0, frames: 14, fps: 11, loop: false }, (f) => ({ ox: ZO, ...CLAVES([[0, { lean: -1.5, hx: -3, hy: 16, legs: [[1.4, 0.5], [1.1, 0.4]], arms: [[-2.7, 0.3], [-3.1, 0.2]], head: 2 }],
    [3, { lean: -1.15, hx: -3, hy: 15, legs: [[1.75, 1.3], [1.3, 0.9]], arms: [[-0.5, 0.4], [-0.9, 0.1]], head: 2 }, "s"], [6, { lean: -0.35, hx: -2, hy: 13, legs: [[1.95, 2.0], [1.45, 1.7]], arms: [[0.6, 0.4], [-0.8, 0.1]], head: 3 }],
    [9, { lean: 0.95, hx: -1, hy: 9, legs: [[1.4, 1.9], [0.15, 1.5]], arms: [[0.35, 0.1], [0.1, 0.1]], head: 3 }], [11, { lean: 0.85, hx: 0, hy: 4, legs: [[0.9, 1.2], [-0.3, 0.6]], arms: [[0.5, 0.2], [0.1, 0.2]], head: 2 }], [13, { lean: 0.45, hx: 0, hy: 1, legs: [[0.25, 0.25], [-0.3, 0.25]], arms: [[0.4, 0.25], [0.15, 0.2]], head: 0 }]], f) })) }
sheet("fal", [...CON_FAL, ...MORDIDOS, ...DEL_GRUPO], { pad: 1 })
