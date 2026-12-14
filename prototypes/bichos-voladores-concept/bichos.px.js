// PROTOTYPE - NOT FOR PRODUCTION
// Bichos voladores del portal: cuatro diseños originales para el vuelo del Cap. 2.
// Influencias de estilo (solo influencia, nada copiado): lo biomecánico, costillas y tubos (Giger);
// línea limpia, colores planos pastel y formas orgánicas raras (Moebius).
pal({
  k: "#0b0910", B: "#1d1a25", b: "#34303f", c: "#5e5970", w: "#b9b3c9",
  o: "#7d735f", O: "#c4b896", n: "#141318", N: "#2a2832", W: "#e6e1d6", r: "#b4463f",
  p: "#f3c7a6", P: "#d98c74", y: "#f6e8bb", q: "#9ad6cf", Q: "#4f9c9f", v: "#76549a", V: "#3f2b5e",
  d: "#2c1236", u: "#5a2a70", U: "#8c4ca6", m: "#c99ad8",
  g: "#3cff8c", G: "#d2ffe0",
})
ramps("kBbcw", "koOW", "VvPpy", "kQq", "dumU", "nNW")

const S = (c, k) => Math.sin(c.phase * Math.PI * 2 + k)

// 1 · CÓNDOR DEL PORTAL: un cóndor andino "poseído": collar de tubos en vez de plumón, costillas de hueso
// en el borde de las alas, cabeza pelada con un solo ojo. Visto de frente y desde abajo, como te llega.
anim("condor", { w: 80, h: 50, frames: 8, fps: 9, mx: true, outline: "k" }, (c) => {
  const f = S(c, 0), ty = Math.round(-f * 13), my = Math.round(-f * 5)
  // ala: borde de ataque y dedos de pluma en la punta
  c.poly([40, 21, 27, 18 + my, 14, 17 + Math.round(my * 1.6), 4, 19 + ty, 6, 25 + ty, 16, 27 + my, 28, 28, 40, 30], "N")
  for (let i = 0; i < 5; i++) c.line(4 + i * 2, 19 + ty + i, -1 + i * 2, 21 + ty + i * 2, "n")
  c.line(16, 26 + my, 38, 29, "b")                       // reflejo plateado del borde de fuga
  for (let i = 0; i < 6; i++) { const t = i / 6, x = Math.round(38 - t * 28), y = Math.round(21 + (18 + ty - 21) * t * .9 + (my - ty * .3) * t); c.px(x, y - 1, "O"); c.px(x, y, "o") } // costillas
  // cuerpo y cola
  c.ellipse(40, 27, 5, 10, "n"); c.poly([36, 34, 40, 44, 40, 34], "N")
  c.line(38, 36, 35, 42, "o"); c.px(34, 43, "O")         // garra de hueso colgando
  // collar de tubos (en lugar del plumón blanco)
  for (let i = 0; i < 4; i++) c.rect(34 + i, 15 + (i % 2), 1, 4, i % 2 ? "c" : "W")
  c.rect(37, 15, 3, 1, "w")
  // cabeza pelada con un ojo
  c.ellipse(40, 9, 4, 5, "r"); c.rect(37, 6, 2, 1, "P"); c.px(36, 9, "P"); c.rect(37, 11, 2, 1, "N") // piel pelada y arrugas
  c.rect(39, 11, 1, 4, "O"); c.px(39, 15, "o")                 // pico ganchudo hacia abajo
  c.rect(38, 7, 2, 3, "k"); c.rect(39, 8, 1, 1, "g"); c.px(38, 8, "G") // la cuenca y el ojo
  c.line(35, 17, 28, 21 + Math.round(-S(c, 0) * 3), "c"); c.line(35, 18, 30, 23, "b") // tubos que entran al ala
  glow("gG", { r: 5, strength: .6, bands: 3 })
})

// 2 · MANTA DE HUESO: raya plana de membrana negra con costillas que salen de una columna de vértebras;
// cráneo alargado con una ranura verde y cola segmentada con gancho. Ondula en vez de aletear.
anim("manta", { w: 84, h: 56, frames: 8, fps: 8, mx: true, outline: "k" }, (c) => {
  const pts = [42, 14]
  for (let i = 0; i <= 10; i++) { const t = i / 10, x = Math.round(42 - t * 40), y = Math.round(20 + t * 6 + S(c, t * 3) * 6 * t); pts.push(x, y) }
  for (let i = 10; i >= 0; i--) { const t = i / 10, x = Math.round(42 - t * 40), y = Math.round(26 + t * 4 + S(c, t * 3 + .6) * 6 * t + (1 - t) * 8); pts.push(x, y) }
  c.poly(pts, "B")
  for (let i = 1; i < 9; i++) { const t = i / 10, x = Math.round(42 - t * 40), y = Math.round(22 + t * 6 + S(c, t * 3 + .3) * 6 * t); c.line(41, 24, x, y, "b"); c.px(x, y, "c") }
  c.poly([2, 21 + Math.round(S(c, 3) * 6), 10, 23 + Math.round(S(c, 3) * 5), 6, 26 + Math.round(S(c, 3.3) * 6)], "b")
  for (let y = 16; y < 38; y += 2) { c.rect(40, y, 2, 1, "O"); c.rect(40, y + 1, 2, 1, "o") } // vértebras
  // cráneo alargado hacia arriba, con lóbulos que se enrulan
  c.ellipse(42, 10, 4, 7, "b"); c.rect(40, 5, 2, 9, "c"); c.px(40, 4, "w")
  c.line(37, 12, 33, 9, "b"); c.px(33, 8, "c"); c.px(34, 8, "c")
  c.rect(39, 13, 3, 1, "g"); c.px(41, 13, "G")
  // cola segmentada con gancho
  let px0 = 41, py0 = 37
  for (let i = 0; i < 9; i++) { const y = 38 + i * 2, x = 41 + Math.round(S(c, i * .6) * i * .25); c.line(px0, py0, x, y, i % 2 ? "o" : "O", 2); px0 = x; py0 = y }
  c.px(px0 - 2, py0 + 1, "O"); c.px(px0 - 3, py0, "O")
  glow("gG", { r: 6, strength: .7, bands: 3 })
})

// 3 · MEDUSA DEL VIENTO: campana color durazno con franjas, volados celestes, un ojo grande abajo y cintas
// larguísimas que flotan. Lenta, pero suelta hilos de baba que pegan en el parabrisas.
anim("medusa", { w: 60, h: 72, frames: 10, fps: 8, mx: true, outline: "k" }, (c) => {
  const pu = S(c, 0), ry = 11 + Math.round(pu * 2), rx = 21 - Math.round(pu * 2)
  for (let i = 0; i < 4; i++) { // cintas
    const x0 = 28 - i * 6, col = i % 2 ? "v" : "q"
    for (let y = 0; y < 40 - i * 4; y++) c.rect(x0 + Math.round(Math.sin(c.phase * Math.PI * 2 + y * .18 + i) * (2 + y * .08)), 26 + y, 1 + (y < 10 ? 1 : 0), 1, col)
  }
  const top = 24 - ry - 8
  for (let y = top; y <= 24; y++) { const t = (24 - y) / (24 - top), hw = Math.round(rx * Math.sqrt(1 - t * t)); c.rect(30 - hw, y, hw, 1, "p") }
  for (let y = top + 3; y <= 23; y++) { const t = (24 - y) / (24 - top), hw = Math.round(rx * Math.sqrt(1 - t * t)); c.rect(30 - hw, y, 2, 1, "P") } // sombra del borde
  c.ellipse(30, 24, rx, 3, "q")
  for (let x = 30 - rx; x < 30; x += 3) c.rect(x, 25 + ((x / 3 | 0) % 2), 2, 2, "Q") // volados
  for (let i = 1; i < 4; i++) c.line(30 - i * 5, 26 - ry - 6 + i * 2, 30 - i * 6, 22, "P") // franjas
  c.ellipse(23, 24 - ry - 3, 4, 2, "y"); c.px(20, 24 - ry - 3, "y")
  // el ojo, colgando debajo de la campana
  c.ellipse(30, 31, 5, 4, "y"); c.ellipse(30, 31, 3, 3, "V"); c.rect(29, 30, 2, 2, "g"); c.px(29, 30, "G")
  glow("gG", { r: 5, strength: .6, bands: 3 })
})

// 4 · RACIMO: un racimo de ojos con forma de uvas, colgado de un sarmiento, con dos pares de alas de
// libélula que zumban. Si le das, las uvas se desparraman y cada una sigue volando un rato.
anim("racimo", { w: 64, h: 60, frames: 6, fps: 12, mx: true, outline: "k" }, (c) => {
  const z = c.frame % 2, bl = c.frame === 3
  // alas de libélula (translúcidas: celeste con nervaduras)
  for (const [y0, len, a] of [[16, 28, -.25], [24, 24, .2]]) {
    const yy = y0 + (z ? -3 : 2) + Math.round(a * 10)
    c.poly([30, y0, 30 - len, yy - 3, 30 - len - 2, yy + 1, 30, y0 + 3], "q")
    c.line(30, y0 + 1, 30 - len, yy - 1, "Q"); for (let i = 6; i < len; i += 6) c.line(30 - i, y0 + 1 + Math.round((yy - y0) * i / len), 30 - i - 2, y0 + 3 + Math.round((yy - y0) * i / len), "Q")
  }
  // sarmiento
  c.line(31, 2, 30, 12, "o", 2); c.line(30, 4, 24, 1, "o"); c.circ(23, 1, 1, "O"); c.px(31, 3, "O")
  // uvas-ojo
  const grapes = [[28, 15, 4], [22, 19, 4], [29, 23, 4], [20, 27, 4], [27, 30, 4], [23, 36, 3], [29, 39, 3], [27, 45, 3], [30, 50, 2]]
  for (const [x, y, r] of grapes) { c.circ(x, y, r, "u"); c.circ(x - 1, y - 1, r - 1, "U"); c.px(x - r + 2, y - r + 2, "m") }
  for (const [x, y, r] of grapes) if (r > 2) { if (bl && (x + y) % 3 === 0) c.rect(x - 1, y, 2, 1, "d"); else { c.rect(x - 1, y - 1 + (r > 3 ? 1 : 0), 2, 2, "g"); c.px(x - 1, y - 1 + (r > 3 ? 1 : 0), "G") } }
  glow("gG", { r: 4, strength: .5, bands: 3 })
})
