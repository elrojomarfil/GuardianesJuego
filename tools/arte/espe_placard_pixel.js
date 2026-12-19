// Paso 2: pasa a píxeles (usa core/pixel.js de la skill codixel). node espe_placard_pixel.js <pixel.js> <in> <out> 252 64 avg
const P = require(process.argv[2]);
const [src, out, w, n, mode] = process.argv.slice(3);
let b = P.load(src);
let r;
if (mode === 'mode') { const mid = P.resize(b, +w * 3); const q = P.quantize(mid, +n, { dither: false }); r = P.resize(q.buf, +w, { mode: true }); }
else { b = P.resize(b, +w); r = P.quantize(b, +n, { dither: true }).buf; }
r = P.cleanup(r, { tol: 20 });
P.save(r, out); console.log(r.w, r.h, P.colorCount(r).length);
