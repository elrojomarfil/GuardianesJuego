// El Tomero con el arma larga elegida en las manos mientras anda (pedido de Cris, 2026-12-28): antes solo se le veía al apuntar.
// Se pega atrás de personajes.px.js y pelea.px.js (ver tools/arte/armas.sh). Salen "tomero[cuero][sin]_" + "esc_", "rec_" o "fal_" + la pose:
// son las mismas poses de siempre (el tranco, la corrida, el salto), con los brazos llevados al arma. aim: el caño, para abajo si es negativo.
// El metal va dos tonos más claro que al apuntar: de noche, contra la calle, el negro del caño no se distinguía.
const METAL = { e: "E", E: "8" }, CLARO = (c) => new Proxy(c, { get: (t, k) => typeof t[k] !== "function" ? t[k] : (...a) => t[k](...a.map((v) => METAL[v] || v)) })
const DE_ARMAS = [], EN_MANO = (n, frames, fps, fn) => {
  for (const arma of ["esc_", "rec_", "fal_"]) for (const [pre, sin, cuero] of [["tomero_", false, false], ["tomerosin_", true, false], ["tomerocuero_", false, true], ["tomerocuerosin_", true, true]]) {
    const full = pre + arma + n; DE_ARMAS.push(full)
    anim(full, { w: 50, h: 50, outline: "k", frames, fps }, (c) => {
      SINMOCHILA = sin; CUERO = cuero; FAL = arma === "fal_"; REC = arma === "rec_"; ANIM = { name: "tomero_" + n, full, c }
      const p = fn(c.frame, c)
      try { return tomero(CLARO(c), { ...p, ox: 3 }) } finally { SINMOCHILA = CUERO = FAL = REC = false }
    })
  }
}
const DE_PELEA = (n, aim) => { const [frames, fps, fn] = MOVIDAS[n]; EN_MANO(n, frames, fps, (f) => { const { arms, crossFront, fist, fist2, ox, oy, ...p } = fn(f); return { ...p, aim: aim(f) } }) }
EN_MANO("quieto", 6, 5, (f, c) => { const b = Math.sin(c.phase * Math.PI * 2); return { hy: b > 0.3 ? 0 : 1, legs: [[0.1, 0.05], [-0.12, 0.05]], aim: -0.8, head: b > 0.3 ? 0 : 1 } })
EN_MANO("camina", 12, 14, (f) => ({ ...walkPose12(f), aim: -0.66 + 0.05 * Math.sin(f / 12 * Math.PI * 4) }))
EN_MANO("corre", 16, 20, (f) => ({ ...runPose16(f), aim: -0.34 + 0.1 * Math.sin(f / 16 * Math.PI * 4) }))
EN_MANO("salta", 6, 10, (f) => ({ hy: [5, -2, -3, -3, -1, 6][f], lean: [0.3, 0.15, 0.1, 0.05, 0, 0.35][f], aim: [-0.6, 0, 0.1, -0.1, -0.3, -0.6][f],
  legs: [[[0.9, 1.6], [0.5, 1.4]], [[0.3, 0.2], [-0.4, 0.3]], [[1.3, 2.2], [0.8, 2.0]], [[1.0, 1.6], [0.3, 1.3]], [[0.4, 0.4], [-0.2, 0.6]], [[1.0, 1.8], [0.6, 1.5]]][f] }))
EN_MANO("agachado", 1, 1, () => ({ lean: 0.35, legs: [[1.4, 2.4], [0.9, 2.2]], hy: 8, aim: -0.3 }))
DE_PELEA("atras", (f) => -0.5)
DE_PELEA("pgolpeado", (f) => [-0.4, 0.1, 0.2, 0.2, 0, -0.3, -0.6, -0.6, -0.5][f])
sheet("armas", DE_ARMAS, { pad: 1 })
