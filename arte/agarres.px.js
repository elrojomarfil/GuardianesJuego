// Los agarres de cada enemigo (pedido de Cris, 2026-12-23): la mujer se cuelga de la espalda, el gordo aprieta en un abrazo y
// la viejita del 6 A se prende de la muñeca de la linterna. El que muerde el cuello de frente ("_muerde") sigue en personajes.px.js.
// Va pegado atrás de personajes.px.js, que tiene los esqueletos (tomero, poseido) y las paletas: lo arma tools/arte/agarres.sh.
const YA = LAMPREG.length, NUEVAS = []
const ZG = { w: 60, h: 50, outline: "k" }, OXG = 8
const enemigo = (tipos, n, frames, fps, fn) => { for (const t of tipos) { const K = TYPES[t]; NUEVAS.push(t + n)
  anim(t + n, { ...ZG, frames, fps }, (c) => poseido(c, { ox: OXG, ...fn(c.frame, Math.sin(c.phase * Math.PI * 2)) }, K)) } }
const quien = (n, frames, fps, fn, loop = true) => { const antes = LAMPREG.length
  animT("tomero_" + n, { ...TW, frames, fps, loop }, (c) => tomero(c, { ox: OX, oy: OY, ...fn(c.frame, Math.sin(c.phase * Math.PI * 2)) }))
  for (const p of ["tomero_", "tomerosin_", "tomerocuero_", "tomerocuerosin_", "josefa_"]) NUEVAS.push(p + n)
  for (const [k] of LAMPREG.slice(antes)) NUEVAS.push(k) }

// ---- la mujer y la esposa: colgadas de la espalda, las piernas trabadas en la cintura y la boca buscando el hombro ----
enemigo(["mujer", "esposa"], "_cuelga", 8, 10, (f, s) => ({ lean: 0.3 + 0.1 * s, hx: 1 + R(s), hy: -7 + (f % 4 === 1 ? 1 : 0),
  legs: [[1.25 + 0.12 * s, 0.75], [0.75 - 0.1 * s, 1.3]], arms: [[1.35 + 0.1 * s, 0.35], [1.55 - 0.1 * s, 0.3]], head: [0, 1, 2, 2, 1, 0, 0, 0][f], bite: [1, 2, 2, 1, 0, 0, 1, 1][f], blood: f === 2 || f === 3 }))
// con alguien colgado: doblados por el peso, se hamacan para los dos lados y buscan con las manos por encima del hombro
quien("colgado", 8, 10, (f, s) => ({ ground: true, lean: 0.34 + 0.16 * s, hx: R(2 * s), head: [0, 0, 1, 2, 2, 1, 0, 0][f], legs: [[0.6 + 0.14 * s, 0.8 + 0.15 * s], [-0.45 + 0.14 * s, 0.5 - 0.15 * s]],
  arms: [[2.0 + 0.2 * s, 1.7], [1.75 - 0.25 * s, 1.95]], coleta: { a: 0.6 + 0.5 * s, m: 0.4, k: 1 } }))
// la descuelgan: se agachan de golpe tirando el hombro para adelante y se enderezan
quien("sacude", 6, 14, (f) => ({ ground: true, lean: [0.5, 0.85, 0.95, 0.7, 0.35, 0.14][f], hx: [1, 2, 3, 3, 2, 0][f], head: [1, 2, 2, 1, 1, 0][f],
  legs: [[[0.7, 1.0], [0.9, 1.4], [0.95, 1.45], [0.8, 1.1], [0.6, 0.7], [0.45, 0.4]][f], [[-0.5, 0.6], [-0.5, 0.8], [-0.55, 0.8], [-0.5, 0.5], [-0.45, 0.3], [-0.45, 0.2]][f]],
  arms: [[[1.7, 1.6], [1.2, 0.9], [0.9, 0.3], [0.7, 0.5], [0.6, 0.9], [0.45, 1.25]][f], [[1.6, 1.8], [1.0, 1.0], [0.4, 0.4], [0.2, 0.6], [0.5, 1.2], [0.75, 1.75]][f]], coleta: { a: [0.2, -0.4, -0.6, 0.3, 0.9, 0.5][f], m: 0.3, k: 1 } }), false)

// ---- el gordo: los dos brazos alrededor, levanta del piso y aprieta contra la panza ----
enemigo(["gordo"], "_abraza", 8, 8, (f, s) => ({ lean: [-0.02, -0.08, -0.14, -0.18, -0.16, -0.1, -0.04, 0][f], hx: [2, 1, 1, 0, 0, 1, 2, 2][f], hy: [1, 1, 0, 0, 0, 0, 1, 1][f],
  legs: [[0.42, 0.45], [-0.45, 0.2]], arms: [[[1.3, 1.35, 1.35, 1.4, 1.4, 1.35, 1.3, 1.3][f], [0.3, 0.4, 0.55, 0.65, 0.6, 0.45, 0.3, 0.3][f]], [1.65, 0.3]], head: [0, 0, 1, 1, 1, 0, 0, 0][f], bite: f >= 2 && f <= 4 ? 1 : 0 }))
// en el abrazo: los pies en el aire, pataleando, y las manos empujándole la cara
quien("abrazado", 8, 8, (f, s) => ({ lean: [-0.1, -0.16, -0.24, -0.3, -0.28, -0.2, -0.12, -0.08][f], hx: 0, hy: [-3, -4, -5, -5, -5, -4, -3, -3][f], head: [0, 0, -1, -1, -1, 0, 0, 0][f],
  legs: [[0.55 + 0.45 * s, 0.9 + 0.3 * s], [0.2 - 0.4 * s, 0.8 - 0.3 * s]], arms: [[1.9 + 0.15 * s, 0.25], [2.15 - 0.15 * s, 0.35]], coleta: { a: 0.4, m: 0.5, k: 1 } }))

// ---- la viejita: prendida con las dos manos de la muñeca, tira para atrás con todo el cuerpo y cada tanto muerde la mano ----
enemigo(["viejita"], "_tironea", 8, 9, (f) => ({ lean: [-0.3, -0.42, -0.5, -0.4, -0.05, 0.25, 0.2, -0.1][f], hx: [0, -1, -2, -1, 1, 3, 3, 1][f], hy: [1, 2, 3, 2, 1, 1, 1, 1][f],
  legs: [[0.75, 0.35], [-0.15, 0.55]], arms: [[1.45, 0.05], [1.6, 0.0]], head: [0, 0, 0, 0, 1, 3, 3, 1][f], bite: [1, 1, 0, 1, 2, 2, 1, 1][f], blood: f === 5 || f === 6 }))
// le tiran de la muñeca: el brazo de la linterna estirado, el cuerpo echado para atrás clavando los talones
quien("muneca", 8, 9, (f) => ({ ground: true, lean: [-0.12, 0.06, 0.16, 0.05, -0.12, -0.26, -0.24, -0.16][f], hx: [-1, 0, 1, 0, -1, -2, -2, -1][f], head: [0, 0, 1, 0, 0, 0, 0, 0][f],
  legs: [[0.75, 0.35], [-0.4, 0.55]], arms: [[1.45, [0.15, 0, -0.1, 0.05, 0.2, 0.35, 0.3, 0.2][f]], [-0.7, 1.3]], coleta: { a: [0.3, 0.1, 0, 0.2, 0.5, 0.7, 0.6, 0.4][f], m: 0.3, k: 1 } }))
// se la soltó de un tirón: trastabilla para atrás con el brazo contra el pecho
quien("zafa", 6, 13, (f) => ({ ground: true, lean: [-0.3, -0.5, -0.42, -0.2, 0.1, 0.14][f], hx: [-2, -4, -4, -3, -1, 0][f], head: [0, 1, 1, 0, 0, 0][f],
  legs: [[[0.8, 0.3], [0.9, 0.5], [0.5, 0.7], [0.4, 0.5], [0.5, 0.5], [0.46, 0.42]][f], [[-0.4, 0.6], [-0.5, 0.9], [-0.8, 0.5], [-0.6, 0.4], [-0.5, 0.3], [-0.46, 0.18]][f]],
  arms: [[[1.0, 1.0], [0.7, 1.7], [0.5, 1.9], [0.5, 1.7], [0.5, 1.4], [0.45, 1.25]][f], [[-1.0, 0.6], [-1.3, 0.4], [-0.8, 0.6], [0.0, 1.0], [0.5, 1.5], [0.75, 1.75]][f]] }), false)

{ // dónde está la linterna en cada cuadro, como en personajes.px.js: va en LAMP de index.html (AGARRES_LAMP)
  for (const k in LAMPS) delete LAMPS[k]
  const nop = () => {}
  for (const [name, n, run] of LAMPREG.slice(YA)) for (let f = 0; f < n; f++) run(new Proxy({ frame: f, frames: n, phase: f / n }, { get: (t, k) => k in t ? t[k] : nop }))
  console.log("AGARRES_LAMP " + JSON.stringify(LAMPS))
}
sheet("agarres", NUEVAS, { pad: 1 })
