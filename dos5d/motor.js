// Mendoza Invadida en 2.5D: el motor. Pedido de Cris (2026-12-22): el mismo juego, los mismos niveles, enemigos y
// secuencias, pero con profundidad de verdad, tomando como referencia el trabajo por capas de Replaced. Ahí el mundo
// es 3D con textura de píxeles y lo único plano son los personajes; acá se hace igual:
//  · Las habitaciones son modelos 3D (cajas, prismas, paneles) pintados a mano en píxeles: dos5d/piso7.js.
//  · Los personajes siguen siendo los sprites de siempre, parados en el plano z = 0. En ese plano un píxel del arte es
//    un píxel del juego (216 de alto), así que toda la lógica (golpes, tiros, puntería, HUD) queda igual.
//  · La luz se calcula en 3D, texel por texel y en escalones tramados para que siga siendo pixel art: la linterna,
//    la luna que entra por las ventanas (con volumen) y los carteles.
// Con ?2d en la dirección, o si no hay WebGL2, el juego se dibuja plano. El juego de antes del 2.5D está entero en original/.
// Medidas: x como en el juego (del piso), y hacia abajo (FEET es el piso), z hacia el fondo (z < 0 es más cerca de la cámara).
'use strict';

/** Todo lo que se ajusta del 2.5D. */
CFG.d25 = {
  cam: { dist: 400, y: 84,         // distancia de la cámara al plano de los personajes y altura del ojo (px)
    sigue: .4, deriva: 5, mira: 14, suave: 2.2 }, // sigue: cuánto acompaña el punto de fuga a Josefa; deriva: vaivén de la cámara quieta; mira: se corre hacia donde ella mira
  fondo: 84, frente: -190, corte: -24, // z de la pared del fondo, hasta dónde sigue el piso hacia la cámara y dónde se cortan las medianeras
  ambiente: [.145, .16, .26], cielo: [.05, .058, .1], // luz de base y lo que suma lo que mira para arriba
  luna: { dir: [-34, 80, -150], color: [.72, .9, 1.42], volumen: .005, pasos: 14, sombra: .1 }, // hacia dónde cae (por cada 80 px de bajada), color, cuánto se ve en el aire
  linterna: { haciaFondo: .3, fuerza: 2.5, derrame: .3, derrameAng: .95, largo: 330, volumen: .0125, pasos: 12, pasosLuz: 9, rebote: .75 }, // haciaFondo: cuánto se inclina el haz hacia la pared; derrame: la luz suelta alrededor del haz
  tramado: 14,                     // escalones de la luz en las superficies
  relieve: 1.5,                    // cuánto sobresalen las líneas pintadas (juntas, molduras) con luz rasante
  reflejo: .5, bloom: .75, exposicion: 1.75, polvo: 170,
};

const D25 = { on: V25, ok: false, vivo: false, zonas: {}, mundos: {}, x0: 0, ey: 0, ps: 0 };
if (D25.on && !(gl instanceof WebGL2RenderingContext)) D25.on = false;

// ---------- modelado: atlas de texturas y mallas ----------
/** Un modelador por mundo (un piso, el valle, la escalera): cada uno tiene su atlas y su malla. */
let D25M = null;
function d25Modelador(TAM = 2048) {
  const [atC, at] = mk(TAM, TAM); let ax = 1, ay = 1, ah = 0;
  const V = [], grupos = []; let G = null, cuarto = null; const ANCHO = 12;
  /** Reserva un pedazo del atlas y lo pinta. fn(r, c): r(x, y, w, h, color) y el contexto, ya corrido a (ox, oy). */
  function tex(w, h, fn, ox = 0, oy = 0) {
    w = Math.max(1, Math.round(w)); h = Math.max(1, Math.round(h));
    if (ax + w + 2 > TAM) { ax = 1; ay += ah + 2; ah = 0; } if (ay + h + 2 > TAM) throw Error('atlas 2.5D lleno');
    const T = { x: ax, y: ay, w, h }; ax += w + 2; ah = Math.max(ah, h);
    at.save(); at.beginPath(); at.rect(T.x, T.y, w, h); at.clip(); at.translate(T.x - ox, T.y - oy);
    fn((x, y, w2, h2, k) => { at.fillStyle = Array.isArray(k) ? rgb(...k) : k; at.fillRect(x, y, w2, h2); }, at); at.restore(); return T; }
  /** Los bordes de cada pedazo se repiten un píxel hacia afuera: al filtrar no se cuela el vecino. */
  const usados = [];
  const LISO = {}; // un color solo: con una pizca de grano para que no quede plástico
  function liso(k) { const q = k.map(v => v | 0).join(); return LISO[q] ||= tex(16, 16, r => { const R = srnd(k[0] * 7 + k[1] * 3 + k[2] + 1); r(0, 0, 16, 16, k); for (let i = 0; i < 26; i++) { const d = R() < .5 ? .93 : 1.06; r(R() * 16 | 0, R() * 16 | 0, 1 + R() * 3 | 0, 1, k.map(v => Math.min(255, v * d))); } }); }
  const mat = m => [(m && m.emi) || 0, (m && m.brillo) || 0, m && m.liso ? 0 : 1, (m && m.relieve) ?? 1];
  /** Un panel: esquina de arriba a la izquierda p, lados u (derecha) y v (abajo), normal n, textura T (o un recorte de ella). */
  function panel(p, u, v, n, T, m, sub) {
    const M = mat(m), s = sub || [0, 0, T.w, T.h], q = (a, b) => [p[0] + u[0] * a + v[0] * b, p[1] + u[1] * a + v[1] * b, p[2] + u[2] * a + v[2] * b, T.x + s[0] + s[2] * a, T.y + s[1] + s[3] * b, ...n, ...M];
    const A = q(0, 0), B = q(1, 0), C = q(0, 1), D = q(1, 1); V.push(...A, ...B, ...C, ...B, ...D, ...C); }
  /** Un color liso sobre un panel de cualquier tamaño, sin estirar el grano. */
  function plano(p, u, v, n, k, m) { const T = liso(k), a = Math.hypot(...u), b = Math.hypot(...v); panel(p, u, v, n, T, m, [0, 0, Math.min(16, a), Math.min(16, b)]); }
  const osc = (k, f) => k.map(v => Math.max(0, Math.min(255, v * f)));
  /** Caja: x, y, ancho, alto, z cercano y z lejano. o.f: pintor del frente en coordenadas del piso (se pueden copiar los dibujos
   *  de costado tal cual); o.t / o.s: pintor o color de la tapa y de los costados; o.k: color; o.m: material. */
  function caja(x, y, w, h, z0, z1, o = {}) {
    const k = o.k || [120, 90, 60], d = z1 - z0, m = o.m;
    if (o.f) panel([x, y, z0], [w, 0, 0], [0, h, 0], [0, 0, -1], tex(w, h, o.f, x, y), o.mf || m); else plano([x, y, z0], [w, 0, 0], [0, h, 0], [0, 0, -1], k, m);
    const cara = (p, u, v, n, q, a, b, def) => { if (q === null) return; if (typeof q === 'function') panel(p, u, v, n, tex(a, b, q), o.mt || m); else plano(p, u, v, n, q || def, m); };
    if (y > CFG.d25.cam.y - 4 || o.tapa) cara([x, y, z1], [w, 0, 0], [0, 0, -d], [0, -1, 0], o.t, w, d, osc(k, 1.15)); // la tapa solo se ve si está más abajo que el ojo
    if (y + h < CFG.d25.cam.y + 4 || o.abajo) cara([x, y + h, z0], [w, 0, 0], [0, 0, d], [0, 1, 0], o.b, w, d, osc(k, .8));
    cara([x, y, z1], [0, 0, -d], [0, h, 0], [-1, 0, 0], o.s, d, h, osc(k, .92)); cara([x + w, y, z0], [0, 0, d], [0, h, 0], [1, 0, 0], o.s, d, h, osc(k, .92));
    if (o.atras) plano([x + w, y, z1], [-w, 0, 0], [0, h, 0], [0, 0, 1], k, m);
    if (cuarto && !o.sinSombra) { if (y + h >= FEET - 9) apoya(x, x + w, z0, z1); if (z1 >= CFG.d25.fondo - 1) arrima(x, x + w, y, y + h, d); } }
  /** Prisma de n lados (lámparas, macetas, botellas, caños): r0 arriba, r1 abajo. */
  function prisma(x, z, y0, y1, r0, r1, k, m, n = 8, tapa = true) {
    const P = (i, r) => [x + Math.cos(i / n * 2 * Math.PI) * r, z + Math.sin(i / n * 2 * Math.PI) * r], T = liso(k), M = mat(m);
    for (let i = 0; i < n; i++) { const a0 = P(i, r0), b0 = P(i + 1, r0), a1 = P(i, r1), b1 = P(i + 1, r1), c = Math.cos((i + .5) / n * 2 * Math.PI), s = Math.sin((i + .5) / n * 2 * Math.PI);
      const q = (p, y, u, v) => [p[0], y, p[1], T.x + u, T.y + v, c, 0, s, ...M], A = q(a0, y0, 0, 0), B = q(b0, y0, 4, 0), C = q(a1, y1, 0, 12), D = q(b1, y1, 4, 12); V.push(...A, ...B, ...C, ...B, ...D, ...C);
      if (tapa) { const t = (p, y) => [p[0], y, p[1], T.x + 4 + p[0] - x, T.y + 4 + p[1] - z, 0, -1, 0, ...M]; V.push(...t(a0, y0), ...t(b0, y0), ...t([x, z], y0)); } }
    if (cuarto && y1 >= FEET - 3) apoya(x - r1, x + r1, z - r1, z + r1); }
  /** Un recorte plano parado (hojas, telas, papeles): pintor con fondo transparente. giro: ángulo alrededor del eje vertical. */
  function recorte(x, y, w, h, z, fn, m, giro = 0) { const c = Math.cos(giro), s = Math.sin(giro), cx = x + w / 2; panel([cx - w / 2 * c, y, z - w / 2 * s], [w * c, 0, w * s], [0, h, 0], [s, 0, -c], tex(w, h, fn), m); }
  /** Follaje: varias capas de hojas a distinta profundidad. */
  function hojas(x, y, z, r, alto, n, k, capas = 3) { for (let q = 0; q < capas; q++) { const w = r * 2 + 6, h = alto; recorte(x - w / 2, y - h, w, h, z + (q - (capas - 1) / 2) * r * .8, (p, c) => { const R = srnd(n * 13 + q * 7 + (x | 0));
      for (let i = 0; i < n; i++) { const t = i / n, a = R() * 6.3, px = w / 2 + Math.cos(a) * r * (.35 + .65 * R()), py = h - 3 - t * (h - 7); c.fillStyle = rgb(...k.map(v => v * (.7 + R() * .6))); c.beginPath(); c.ellipse(px, py, 4, 1.8, a * .5 - .8, 0, 7); c.fill(); if (i % 3 === 0) { c.strokeStyle = rgb(...k.map(v => v * .5)); c.lineWidth = 1; c.beginPath(); c.moveTo(w / 2, h); c.lineTo(px, py); c.stroke(); } } }, { relieve: 0 }, (q - 1) * .35); } }
  // sombras de contacto: se pintan en la textura del piso y de la pared, así cada mueble queda apoyado
  function sombra(T, x, y, w, h, f, borde) { at.save(); at.beginPath(); at.rect(T.x, T.y, T.w, T.h); at.clip(); for (let i = borde; i >= 0; i--) { at.fillStyle = `rgba(4,4,12,${f / (borde + 1)})`; at.fillRect(T.x + x - i, T.y + y - i, w + i * 2, h + i * 2); } at.restore(); }
  function apoya(x0, x1, z0, z1, f = .8) { const p = cuarto.pisos.find(q => (x0 + x1) / 2 >= q.x0 && (x0 + x1) / 2 <= q.x1); if (p) sombra(p.T, x0 - p.x0, CFG.d25.fondo - z1, x1 - x0, z1 - z0, f, 5); }
  function arrima(x0, x1, y0, y1, d) { for (const p of cuarto.paredes) if (x1 > p.x0 && x0 < p.x1) sombra(p.T, x0 - p.x0, y0 - p.y0 + 2, x1 - x0, y1 - y0, .7, Math.min(6, 2 + d / 5 | 0)); }
  /** El piso de una habitación, desde la pared del fondo hasta delante de la cámara. fn pinta en (x del piso, distancia al fondo). */
  function piso(x0, x1, fn, m) { const Z = CFG.d25, d = Z.fondo - Z.frente, T = tex(x1 - x0, d, fn, x0, 0); panel([x0, FEET, Z.fondo], [x1 - x0, 0, 0], [0, 0, -d], [0, -1, 0], T, m); cuarto.pisos.push({ x0, x1, T }); }
  function cielo(x0, x1, y, fn, m) { const Z = CFG.d25, d = Z.fondo - Z.frente, T = tex(x1 - x0, d, fn, x0, 0); panel([x0, y, Z.fondo], [x1 - x0, 0, 0], [0, 0, -d], [0, 1, 0], T, m); }
  /** Pared del fondo con huecos (puertas y ventanas). fn pinta toda la pared en coordenadas del piso. */
  function pared(x0, x1, y0, y1, huecos, fn, m) { const z = CFG.d25.fondo, T = tex(x1 - x0, y1 - y0, fn, x0, y0); cuarto.paredes.push({ x0, x1, y0, T });
    const xs = [...new Set([x0, x1, ...huecos.flatMap(h => [h[0], h[0] + h[2]])])].sort((a, b) => a - b);
    for (let i = 0; i < xs.length - 1; i++) { const a = xs[i], b = xs[i + 1]; let ys = [[y0, y1]];
      for (const [hx, hy, hw, hh] of huecos) if (a >= hx && b <= hx + hw) ys = ys.flatMap(([p, q]) => [[p, Math.min(q, hy)], [Math.max(p, hy + hh), q]].filter(([s, t]) => t > s));
      for (const [p, q] of ys) panel([a, p, z], [b - a, 0, 0], [0, q - p, 0], [0, 0, -1], T, m, [a - x0, p - y0, b - a, q - p]); } }
  /** El hueco por dentro (el espesor de la pared). */
  function mocheta([x, y, w, h], d, k, piso = true) { const z = CFG.d25.fondo; plano([x, y, z], [0, 0, d], [0, h, 0], [1, 0, 0], k); plano([x + w, y, z + d], [0, 0, -d], [0, h, 0], [-1, 0, 0], k); plano([x, y, z], [w, 0, 0], [0, 0, d], [0, 1, 0], osc(k, .8)); if (piso) plano([x, y + h, z + d], [w, 0, 0], [0, 0, -d], [0, -1, 0], osc(k, 1.1)); }
  /** Pared que cruza de fondo a frente (se ve el costado). lado: 1 mira a la derecha, -1 a la izquierda. */
  function lateral(x, y0, y1, z0, z1, lado, fn, m) { const d = z1 - z0, T = typeof fn === 'function' ? tex(d, y1 - y0, fn, 0, y0) : null, p = lado > 0 ? [x, y0, z0] : [x, y0, z1], u = [0, 0, lado > 0 ? d : -d]; if (T) panel(p, u, [0, y1 - y0, 0], [lado, 0, 0], T, m); else plano(p, u, [0, y1 - y0, 0], [lado, 0, 0], fn, m); }
  /** Un grupo que se mueve (una puerta, las llaves): fn modela con el eje en (hx, hz); o.ang() gira, o.ver() lo muestra. */
  function grupo(hx, hz, o, fn) { cierra(); const c = cuarto; cuarto = null; fn(); cuarto = c; grupos.push({ i: G / ANCHO, n: (V.length - G) / ANCHO, hx, hz, ...o, a: null }); G = V.length; }
  function cierra() { if (G === null) G = 0; if (V.length > G) grupos.push({ i: G / ANCHO, n: (V.length - G) / ANCHO, hx: 0, hz: 0 }); G = V.length; }
  return { tex, liso, panel, plano, caja, prisma, recorte, hojas, apoya, arrima, piso, cielo, pared, mocheta, lateral, grupo, cierra, osc, sombra,
    cuarto: c => cuarto = c && { pisos: [], paredes: [], ...c }, atC, at, V, grupos, ANCHO, alto: () => ay + ah + 2 };
}

// ---------- shaders ----------
const D25S = {
  // cosas compartidas: luces, paredes que cortan la luz, siluetas
  luz: `
uniform vec3 uEye; uniform vec2 uR; uniform float uT;
uniform vec4 uLamp; uniform vec3 uLampC; uniform vec2 uLampK; // x, y, ángulo, fuerza · color · largo, hacia el fondo
uniform vec4 uMuro[2]; uniform vec4 uMuroP[2]; uniform vec2 uLim; // medianeras: x0, x1, abierta, y del dintel · z del hueco
uniform vec4 uVen[3]; uniform vec3 uLunaD, uLunaC; uniform float uNV, uZF, uDer, uDerA, uFlo;
uniform sampler2D uOcc, uOccA; uniform float uHayOcc;
uniform vec4 uSeg[10]; uniform float uNS; // losas y tramos que cortan la luz (la escalera): segmentos en x, y
uniform float uExt; uniform vec4 uNiebla; uniform vec3 uNieC; // al aire libre: luna pareja, y niebla (densidad, z donde empieza, altura, bruma baja)
float losas(vec2 a,vec2 b){for(int i=0;i<10;i++){if(float(i)>=uNS)break;vec4 s=uSeg[i];vec2 r=b-a,q=s.zw-s.xy,w=s.xy-a;float d=r.x*q.y-r.y*q.x;if(abs(d)<1e-4)continue;float t=(w.x*q.y-w.y*q.x)/d,u=(w.x*r.y-w.y*r.x)/d;if(t>.02&&t<.985&&u>=0.&&u<=1.)return 0.;}return 1.;}
float esc2(float I,float P,float b){float q=floor(sqrt(max(I,0.))*P+b)/P;return q*q;}
float bay(vec2 p){ivec2 i=ivec2(p)&3;int k=i.x+i.y*4;int b[16]=int[16](0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5);return (float(b[k])+.5)/16.;}
float silu(sampler2D s,vec2 p){vec2 q=p/uR;return q.x<0.||q.x>1.||q.y<0.||q.y>1.?0.:step(.3,texture(s,q).a);}
// las medianeras cortan la luz; por la puerta abierta pasa
float muro(vec3 a,vec3 b){float k=uNS>.5?losas(a.xy,b.xy):1.;
  for(int i=0;i<2;i++){vec4 m=uMuro[i];if(m.y<=m.x)continue;float xm=(m.x+m.y)*.5;if((a.x-xm)*(b.x-xm)>=0.)continue;
    if(b.x>m.x&&b.x<m.y)continue; float t=(xm-a.x)/(b.x-a.x);vec3 c=mix(a,b,t);
    k*=m.z>.5&&c.y>m.w?smoothstep(uMuroP[i].x-1.,uMuroP[i].x+1.,c.z)*(1.-smoothstep(uMuroP[i].y-1.,uMuroP[i].y+1.,c.z)):0.;}
  return k*step(uLim.x-1.,b.x)*step(b.x,uLim.y+1.);}
// cuánta luna llega a un punto: se vuelve hacia la ventana y se mira por dónde entra (con el parante del medio)
float luna(vec3 p,float s){if(uExt>.5)return 1.;float r=0.;float k=(uZF-p.z)/-uLunaD.z;if(k<0.)return 0.;vec2 q=p.xy-uLunaD.xy*k;float e=1.+k*.9*s;
  for(int i=0;i<3;i++){if(float(i)>=uNV)break;vec4 v=uVen[i];vec2 d=min(q-v.xy,v.xy+v.zw-q);if(min(d.x,d.y)<-e)continue;
    float m=smoothstep(0.,e,d.x)*smoothstep(0.,e,d.y);m*=smoothstep(.6,.6+e,abs(q.x-v.x-v.z*.5));if(uNS>.5&&m>0.)m*=muro(vec3(q,uZF),p);r+=m;}
  return r;}
// los que se cruzan delante de la ventana cortan la luna: la silueta está en z = 0
float lunaSombra(vec3 p,float f){if(p.z>=-1.)return 1.;float k=-p.z/-uLunaD.z;vec2 q=p.xy-uLunaD.xy*k;return 1.-silu(uOccA,q)*(1.-f);}
// el haz: núcleo, borde suave y la luz suelta de alrededor; I en función del ángulo y la distancia
float haz(vec3 p,out float th,out float d){vec3 v=p-vec3(uLamp.xy,0.);d=length(v);vec3 e=normalize(vec3(cos(uLamp.z),sin(uLamp.z),uLampK.y));th=acos(clamp(dot(v/max(d,.01),e),-1.,1.));
  float ha=.36,f=max(0.,1.-d/uLampK.x);float n=exp(-th*th/.0289)*.8+.2*max(0.,1.-th/ha);n*=smoothstep(ha,ha*.8,th);
  return n*f*f*(3.-2.*f)*(1.+1.6/(1.+d*.08));}
float derrame(float th,float d){float f=max(0.,1.-d/(uLampK.x*.8));return uDer*f*f*smoothstep(uDerA,.1,th);}
`,
  mundoV: `#version 300 es
precision highp float; layout(location=0) in vec3 aP; layout(location=1) in vec2 aU; layout(location=2) in vec3 aN; layout(location=3) in vec4 aM;
uniform vec3 uEye; uniform vec2 uR; uniform vec4 uCam; uniform vec4 uG; uniform float uGy; uniform vec3 uGz;
out vec3 vP; out vec2 vU; flat out vec3 vN; flat out vec4 vM;
void main(){ vec3 p=aP,n=aN; if(uG.w!=0.){float c=cos(uG.z),s=sin(uG.z);vec2 d=p.xz-uG.xy;p.xz=uG.xy+vec2(c*d.x-s*d.y,s*d.x+c*d.y);n.xz=vec2(c*n.x-s*n.z,s*n.x+c*n.z);} if(uGz.z!=0.){float c=cos(uGz.z),s=sin(uGz.z);vec2 d=p.xy-uGz.xy;p.xy=uGz.xy+vec2(c*d.x-s*d.y,s*d.x+c*d.y);n.xy=vec2(c*n.x-s*n.y,s*n.x+c*n.y);} p.y+=uGy;
  p.x-=uCam.x; p.y-=uCam.z; p.z-=uCam.w; vP=p; vU=aU; vN=n; vM=aM; float w=uCam.y+p.z; vec2 q=(p.xy-uEye.xy)*uCam.y+uEye.xy*w; // el plano z = 0 queda píxel a píxel
  float zn=-uCam.y+60.,zf=9000.; float ndc=(w-(uCam.y+zn))/(zf-zn)*(uCam.y+zf); gl_Position=vec4(q.x/uR.x*2.-w,w-q.y/uR.y*2.,ndc*2.-w,w); }`,
};
D25S.mundoF = `#version 300 es
precision highp float; in vec3 vP; in vec2 vU; flat in vec3 vN; flat in vec4 vM; out vec4 o;
uniform sampler2D uAt,uNm; uniform float uHN,uTch; uniform vec3 uAmb,uCie; uniform vec4 uLp[8]; uniform vec4 uLc[8]; uniform float uPasos,uRel,uAtl,uCamX,uFeet;
${D25S.luz}
// filtro de píxel gordo: cada píxel del arte se ve cuadrado y firme aunque la cámara lo corra medio píxel
vec4 pix(sampler2D s,vec2 u){vec2 f=floor(u+.5),w=max(fwidth(u),1e-4);vec2 q=mix(f+clamp((u-f)/w,-.5,.5),u,step(1.,w));return texture(s,q/uAtl);}
float lum(vec2 u){return dot(texelFetch(uAt,ivec2(u),0).rgb,vec3(.3,.6,.1));}
void main(){
  vec4 t=pix(uAt,vU); if(t.a<.5)discard; vec3 P0=vP; vec3 al=t.rgb/t.a; al*=al*.55+.45; // un poco más de contraste en los tonos medios
  float nb=uNiebla.x>0.?(1.-exp(-max(0.,P0.z-uNiebla.y)*uNiebla.x))*mix(1.,.55,smoothstep(0.,uNiebla.z,uFeet-P0.y)):0.;
  if(vM.x>0.&&vM.z<.5){o=vec4(mix(al*vM.x,uNieC,nb*step(vM.x,1.2)),0.);return;}
  // la luz se calcula en el centro de cada texel, no en cada píxel de pantalla: así los escalones son píxeles del arte
  vec2 c=floor(vU)+.5,du=c-vU,a=dFdx(vU),b=dFdy(vU);float det=a.x*b.y-a.y*b.x;vec3 P=vP;
  if(abs(det)>1e-6){vec2 k=vec2(du.x*b.y-du.y*b.x,a.x*du.y-a.y*du.x)/det;if(max(abs(k.x),abs(k.y))<8.)P+=dFdx(vP)*k.x+dFdy(vP)*k.y;}
  vec3 N=normalize(vN);
  if(vM.w>0.){float l=lum(c),gx=lum(c+vec2(1,0))-l,gy=lum(c+vec2(0,1))-l;vec3 tu=abs(N.y)>.5?vec3(1,0,0):vec3(-N.z,0,N.x)*(N.z>.5?1.:1.);vec3 tv=abs(N.y)>.5?vec3(0,0,-1):vec3(0,1,0);N=normalize(N-(tu*gx+tv*gy)*uRel*vM.w);}
  if(uHN>.5){vec4 q=texelFetch(uNm,ivec2(c),0);if(q.a>.5){vec2 m=q.xy*2.-1.;N=normalize(vec3(m,-sqrt(max(.04,1.-dot(m,m)))));}} // piezas en primera persona: el volumen viene pintado aparte
  float by=bay(c); vec3 L=uAmb+uCie*max(0.,-N.y)*1.; if(uExt<.5)L*=1.-.35*smoothstep(0.,uZF*1.6,P.z+40.);
  // esquinas: menos luz de base contra el piso, el techo y la pared del fondo
  float ao=1.; if(uExt<.5&&uNS<.5){if(abs(N.z)>.5&&P.z>uZF-2.)ao*=mix(.62,1.,smoothstep(0.,26.,uFeet-P.y))*mix(.6,1.,smoothstep(0.,30.,P.y-uTch)); if(N.y<-.5&&P.y>uFeet-1.)ao*=mix(.55,1.,smoothstep(0.,34.,uZF-P.z)); }L*=ao;
  // los pies: la sombra de contacto de los personajes en el piso
  if(N.y<-.5&&P.y>uFeet-1.&&abs(P.z)<13.){float s=0.;for(int i=-2;i<=2;i++)s+=silu(uOccA,vec2(P.x+float(i)*2.,uFeet-3.));float k=1.-abs(P.z+1.)/13.;L*=1.-.8*min(1.,s*.3)*k;}
  float lu=luna(P,1.); if(lu>0.){float nl=max(dot(N,normalize(-uLunaD)),0.)*.9+.1*step(0.,-N.z);if(P.z>uZF-1.5&&uExt<.5)nl=0.; if(uExt>.5)nl=nl*.85+.1; lu*=nl*lunaSombra(P,.08); L+=uLunaC*esc2(lu,uPasos,by);}
  // la linterna
  if(uLamp.w>0.){float th,d;float I=haz(P,th,d);I=(I+derrame(th,d));if(I>.002){vec3 l=normalize(vec3(uLamp.xy,0.)-P);float nl=max(dot(N,l),0.);I*=(nl*.8+.2*smoothstep(-.3,.2,dot(N,l)))*muro(vec3(uLamp.xy,0.),P)*uLamp.w; L+=uLampC*esc2(I,uPasos,by);}}
  for(int i=0;i<8;i++){vec4 q=uLp[i];if(q.w<=0.)continue;vec3 v=q.xyz-P;float d=length(v);if(d>q.w)continue;float f=1.-d/q.w;f*=f;float nl=max(dot(N,v/d),0.)*.8+.2;float I=f*nl*(uLc[i].w>.5?muro(q.xyz,P):1.);L+=uLc[i].rgb*esc2(I,uPasos*1.6,by);}
  vec3 col=mix(al*L+al*vM.x,uNieC,nb);
  o=vec4(col,vM.y); }`;
// los personajes: el lienzo de siempre, puesto como un panel en z = 0, con relieve sacado de su silueta
D25S.actorV = `#version 300 es
precision highp float; layout(location=0) in vec3 aP; uniform vec4 uCam,uCapa; uniform vec2 uR; uniform vec3 uEye; out vec2 vS; // uCapa: margen, _, z, escala: un lienzo de sprites puesto a cualquier distancia
void main(){ vS=(aP.xy*.5+.5)*(uR+vec2(uCapa.x*2.,0.)); vec2 p=vS-vec2(uCapa.x,0.); float zn=-uCam.y+60.,zf=9000.,w=uCam.y+uCapa.z; vec2 q=(p-uEye.xy)*uCam.y/w+uEye.xy; float ndc=(w-(uCam.y+zn))/(zf-zn)*(uCam.y+zf); gl_Position=vec4(q.x/uR.x*2.-1.,1.-q.y/uR.y*2.,(ndc*2.-w)/w,1.); }`;
D25S.actorF = `#version 300 es
precision highp float; in vec2 vS; out vec4 o; uniform vec4 uCapa; uniform float uEmi; uniform sampler2D uAc,uAe,uNa; uniform vec3 uAmb,uCie; uniform vec4 uLp[8]; uniform vec4 uLc[8]; uniform float uPasos;
${D25S.luz}
void main(){ vec2 c=floor(vS)+.5; vec2 uC=uR+vec2(uCapa.x*2.,0.); vec4 t=texture(uAc,c/uC); if(t.a<.02)discard; vec3 al=t.rgb/t.a; al*=al*.35+.65;
  vec2 g=vec2(0.); for(int i=1;i<=3;i++){float r=float(i)*1.5;g.x+=texture(uAc,(c+vec2(r,0))/uC).a-texture(uAc,(c-vec2(r,0))/uC).a;g.y+=texture(uAc,(c+vec2(0,r))/uC).a-texture(uAc,(c-vec2(0,r))/uC).a;}
  vec3 N=normalize(vec3(-g*.6,-1.)); vec4 nm=texture(uNa,c/uC); float bri=0.; if(nm.a>.6){vec2 m=nm.rg/nm.a*2.-1.;N=normalize(vec3(m*1.25,-sqrt(max(.05,1.-dot(m,m)))));bri=nm.b/nm.a;} vec3 P=vec3(c-vec2(uCapa.x,0.),uCapa.z); vec3 L=uAmb*(nm.a>.6?1.75+.85*(-N.y)+.35*N.x*-1.:2.1)+uCie*max(0.,-N.y); float by=bay(c);
  float lu=luna(P,1.); L+=uLunaC*lu*(.42+.5*max(dot(N,normalize(-uLunaD*vec3(1,1,-.6))),0.)); // la luna viene del fondo: borde claro del lado de la ventana
  if(nm.a>.6)L+=uLunaC*lu*1.1*pow(max(0.,dot(N,normalize(-uLunaD*vec3(1,1,-.1)))),3.)*(.5+bri);
  L+=uLunaC*lu*.9*smoothstep(.35,.9,length(g)*.35)*step(0.,g.x-g.y);
  if(uLamp.w>0.){float th,d;float I=haz(P,th,d)+derrame(th,d)*.8;vec3 l=normalize(vec3(uLamp.xy,-26.)-P);float occ=1.;
    if(uHayOcc>.5&&d>30.){vec2 a=uLamp.xy,b=c;float s=0.;for(int i=1;i<9;i++){vec2 q=mix(a,b,float(i)/9.*(1.-26./d));s+=silu(uOcc,q);}occ=s>0.?.25:1.;}
    I*=(max(dot(N,l),0.)*.85+.15)*muro(vec3(uLamp.xy,0.),P)*uLamp.w*occ;L+=uLampC*esc2(I,uPasos,by)*(1.+bri*pow(max(dot(N,normalize(l+vec3(0,0,-1))),0.),14.)*1.6);}
  for(int i=0;i<8;i++){vec4 q=uLp[i];if(q.w<=0.)continue;vec3 v=q.xyz-P;v.z=min(v.z,-16.);float d=length(v);if(d>q.w)continue;float f=1.-d/q.w;f*=f;L+=uLc[i].rgb*f*(max(dot(N,v/d),0.)*.85+.2)*(uLc[i].w>.5?muro(q.xyz,P):1.);}
  { float l=dot(L,vec3(.3,.55,.15)); L*=1./(1.+max(0.,l-.75)*.62); } // al lado de un farol no se queman
  if(uEmi>.5)L+=texture(uAe,c/uC).rgb*1.6; o=vec4(al*L*t.a,t.a); }`;
// manchas (sangre, baba): paneles de un color que se arman cada cuadro
D25S.manV = D25S.mundoV;
// el aire: la luna y la linterna vistas de costado, con las siluetas que las cortan
D25S.aireV = `#version 300 es
layout(location=0) in vec3 aP; out vec2 v; void main(){ v=aP.xy*.5+.5; gl_Position=vec4(aP.xy,0,1); }`;
D25S.aireF = `#version 300 es
precision highp float; in vec2 v; out vec4 o; uniform sampler2D uZ; uniform vec4 uCam; uniform vec4 uVol; uniform float uFeet,uTecho,uCamX,uFondo; uniform vec4 uLp[8]; uniform vec4 uLc[8];
${D25S.luz}
float h(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
void main(){ vec2 s=vec2(v.x,1.-v.y)*uR; float D=uCam.y,zn=-D+60.,zf=9000.; float nz=texture(uZ,v).r*2.-1.; 
  float A=2.*(D+zf)/(zf-zn),w=A*(D+zn)/(A-1.-nz); float zs=min(w-D,uZF); // la profundidad de lo que hay en este píxel
  vec2 dir=(s-uEye.xy)/D; // por cada unidad de fondo, cuánto se abre el rayo
  float by=bay(floor(s)); vec3 c=vec3(0.);
  if(uExt>.5){float z1=min(zs,uFondo),z0=-120.,st=(z1-z0)/9.,a=0.;for(float i=0.;i<9.;i++){float z=z0+(i+by)*st;vec3 p=vec3(s+dir*z,z);float hh=uFeet-p.y;if(hh<-2.)continue;
      float d=exp(-max(0.,hh)/uNiebla.z*2.2)*(.25+1.1*n3(vec3((p.x+uCamX)*.012+uT*.05,p.y*.03,p.z*.012-uT*.02)));a+=d*(p.z<0.?lunaSombra(p,.45):1.);}c+=uNieC*a*st*uNiebla.w;}
  else if(uNV>.5){float z0=-150.,st=(zs-z0)/uVol.z,a=0.;for(float i=0.;i<uVol.z;i++){float z=z0+(i+by)*st;vec3 p=vec3(s+dir*z,z);if(p.y>uFeet||p.y<uTecho)continue;float l=luna(p,1.6);if(l>0.)a+=l*lunaSombra(p,uVol.w)*(.55+.9*n3(vec3(p.x+uCamX,p.y,p.z)*.035+vec3(uT*.12,-uT*.05,0.)));}
    c+=uLunaC*a*st*uVol.x;}
  if(uLamp.w>0.){vec2 q=s-uLamp.xy;float d2=length(q);if(d2<uLampK.x*1.1){float zc=d2*uLampK.y,r=d2*.40+3.;float z0=zc-r,z1=min(zc+r,zs);if(z1>z0){float st=(z1-z0)/uVol.y,a=0.;
    for(float i=0.;i<uVol.y;i++){float z=z0+(i+by)*st;vec3 p=vec3(s+dir*z,z);if(p.y>uFeet||p.y<uTecho)continue;float th,d;float I=haz(p,th,d);if(I<.003)continue;
      I*=muro(vec3(uLamp.xy,0.),p)*(.6+.8*n3(vec3(p.x+uCamX,p.y,p.z)*.05+vec3(-uT*.2,uT*.06,uT*.1)));
      if(uHayOcc>.5){float tap=0.;for(int k=1;k<=8;k++){float t=(float(k)-.5+by*.6)/8.;vec3 m=mix(vec3(uLamp.xy,0.),p,t);if(d*t>6.)tap=max(tap,silu(uOcc,m.xy)*smoothstep(30.,8.,abs(m.z)));}I*=1.-tap*.92;}
      a+=I;} c+=uLampC*a*st*uFlo*uLamp.w*30./(r+9.);}}}
  // el resplandor de los carteles y del fogonazo en el aire
  for(int i=0;i<8;i++){vec4 q=uLp[i];if(q.w<=0.||uLc[i].w<.25)continue;float t=clamp(q.z,-120.,zs);vec3 p=vec3(s+dir*t,t);float d=length(p-q.xyz);if(d<q.w){float f=1.-d/q.w;c+=uLc[i].rgb*f*f*f*(uExt>.5?.13:.05)*muro(q.xyz,vec3(p.x,p.y,p.z));}}
  o=vec4(c,1.); }`;
D25S.copiaF = `#version 300 es
precision highp float; in vec2 v; out vec4 o; uniform sampler2D uA; uniform vec4 uK;
void main(){ vec3 c=vec3(0.); if(uK.w>.5){ for(int y=-1;y<=1;y+=2)for(int x=-1;x<=1;x+=2)c+=max(vec3(0.),min(texture(uA,v+vec2(x,y)*uK.xy).rgb,vec3(3.))-uK.z); c*=.25; }
  else { float w[5]=float[5](.227,.194,.121,.054,.016); c=texture(uA,v).rgb*w[0]; for(int i=1;i<5;i++)c+=(texture(uA,v+uK.xy*float(i)).rgb+texture(uA,v-uK.xy*float(i)).rgb)*w[i]; } o=vec4(c,1.); }`;
D25S.fondoF = `#version 300 es
precision highp float; in vec2 v; out vec4 o; uniform sampler2D uA; uniform vec2 uD; uniform float uExp,uK; void main(){ vec3 c=texture(uA,vec2(v.x-uD.x,1.-v.y-uD.y)).rgb; o=vec4(-log(1.-min(c,vec3(.96)))/uExp*uK,0.); }`; // se deshace el revelado, así el fondo queda con sus colores
// el armado final: escena + reflejos en el piso + aire + brillo + HUD
D25S.finF = `#version 300 es
precision highp float; in vec2 v; out vec4 o; uniform sampler2D uE,uA,uB1,uB2,uH,uG,uAc; uniform vec2 uR; uniform vec3 uEye; uniform vec4 uCam; uniform vec3 uTinte; uniform float uFeet,uZF,uRefl,uBl,uExp,uHurt,uFlash,uT,uGrain,uGl;
float hh(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
vec4 pixA(sampler2D s,vec2 u){vec2 f=floor(u+.5),w=max(fwidth(u),1e-4);return texture(s,(f+clamp((u-f)/w,-.5,.5))/uR);}
vec4 esc(vec2 s){return texture(uE,vec2(s.x/uR.x,1.-s.y/uR.y));}
void main(){ vec2 s=vec2(v.x,1.-v.y)*uR; vec4 e=texture(uE,v); vec3 c=e.rgb;
  if(e.a>.02&&s.y>uEye.y+4.){ // piso lustrado: se sigue el rayo por debajo del piso hasta los personajes y hasta la pared
    float D=uCam.y; vec2 dir=(s-uEye.xy)/D; float zp=(uFeet-s.y)/dir.y; float xp=s.x+dir.x*zp; vec3 r=vec3(0.); float hit=0.; float ag=step(.8,e.a); vec2 on=ag*vec2(sin(zp*.35+uT*1.6+xp*.05)*2.2+sin(xp*.21-uT*2.1+zp*.1)*1.3,cos(zp*.27-uT*1.9)*1.4);
    if(zp<(ag>.5?20.:-1.)){ float yv=s.y; vec2 q=vec2(s.x,2.*uFeet-yv)+on; q.x+=(hh(vec2(floor(xp+uCam.x),floor(zp)))-.5)*1.5; float a=texture(uAc,q/uR).a; if(a>.4){r=esc(q).rgb;hit=1.;} }
    if(hit<.5){ vec2 q=s+dir*uZF; q.y=2.*uFeet-q.y; vec2 p=uEye.xy+(q-uEye.xy)*D/(D+uZF); p+=on; p.x+=(hh(vec2(floor(xp+uCam.x),floor(zp)+7.))-.5)*2.; if(p.y>0.)r=esc(p).rgb*.8; }
    float fr=mix(.45,1.,smoothstep(-160.,uZF,zp)); c+=min(r,vec3(1.6))*min(e.a,1.)*uRefl*fr*(1.+ag*.7); }
  // el aire va en grano fino y se promedia de a 4x4: el tramado desaparece y queda bruma
  vec3 a=vec3(0.); vec2 ba=floor(v*uR); for(int y=0;y<2;y++)for(int x=0;x<2;x++)a+=texture(uA,(ba+vec2(x,y)*2.)/uR).rgb; c+=a*.25;
  vec3 gl=texture(uG,vec2(v.x,1.-v.y)).rgb; c+=(gl*gl*.5+gl*.35)*uGl;
  c+=(texture(uB1,v).rgb*.6+texture(uB2,v).rgb*.8)*uBl; c+=vec3(.9,.7,.45)*uFlash*.05; c*=uTinte;
  c=mix(c,vec3(.8,.05,.05),uHurt*.26*smoothstep(.35,1.,length(v-.5)*1.4));
  c=1.-exp(-c*uExp); float l=dot(c,vec3(.299,.587,.114)); c=mix(c,c*vec3(.86,.97,1.12)+vec3(0.,.006,.018),1.-smoothstep(0.,.5,l)); c=mix(c,c*c*(3.-2.*c),.35);
  c*=1.-smoothstep(.5,1.1,length((v-.5)*vec2(1.2,1.)))*.9; c+=(hh(gl_FragCoord.xy+fract(uT*7.)*91.)-.5)*uGrain*.6;
  vec4 t=pixA(uH,s); c=c*(1.-t.a)+t.rgb; o=vec4(c,1.); }`;
// el polvo en el aire: puntos con profundidad que solo se ven donde hay luz
D25S.polvoV = `#version 300 es
precision highp float; layout(location=0) in vec4 aQ; uniform vec4 uCam; uniform float uK,uFeet; out vec3 vC;
${'§'}
void main(){ float t=uT; float an=uR.x*1.5; vec3 p; p.z=aQ.z*230.-150.; p.x=mod(aQ.x*an+sin(t*.31+aQ.w*40.)*9.+t*(aQ.w-.5)*5.-uCam.x,an)-an*.17; p.y=mix(44.,uFeet-2.,fract(aQ.y+t*.006*(aQ.w+.4)))+sin(t*.5+aQ.w*30.)*4.;
  float th,d; float I=uLamp.w>0.?haz(p,th,d)*muro(vec3(uLamp.xy,0.),p)*uLamp.w:0.; vC=uLampC*I*.9+uLunaC*luna(p,1.6)*lunaSombra(p,.1)*.42; if(uExt>.5)vC*=step(.62,aQ.w)*.4; vC*=.55+.45*sin(t*1.7+aQ.w*60.);
  float w=uCam.y+p.z; vec2 q=(p.xy-uEye.xy)*uCam.y/w+uEye.xy; q=floor(q)+.5; float zn=-uCam.y+60.,zf=9000.; float ndc=(w-(uCam.y+zn))/(zf-zn)*(uCam.y+zf);
  gl_Position=dot(vC,vec3(1.))<.02?vec4(9.,9.,9.,1.):vec4(q.x/uR.x*2.-1.,1.-q.y/uR.y*2.,(ndc*2.-w)/w,1.); gl_PointSize=uK*(p.z<-70.?2.:1.); }`.replace('§', D25S.luz);
// la lluvia: cada gota cae una vez y vuelve a empezar en otro lugar (el azar cambia con cada caída), así que nunca se repite.
// El viento la ladea y la hace más o menos tupida por zonas. Se dibuja como una hilera de píxeles del juego, con profundidad.
D25S.lluviaV = `#version 300 es
precision highp float; layout(location=0) in vec4 aQ; uniform vec4 uCam; uniform float uK; uniform vec3 uLluvia; uniform vec4 uLp[8]; uniform vec4 uLc[8]; uniform vec3 uEye; uniform vec2 uR; uniform float uT; out vec3 vC;
float h1(vec2 p){vec3 a=fract(vec3(p.xyx)*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float r1(float x){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(h1(vec2(i,7.)),h1(vec2(i+1.,7.)),f);}
void main(){ float D=uCam.y,z=aQ.z*aQ.z*1000.-230.,w0=1.+z/D,an=uR.x*1.7*w0,al=uR.y*1.5*w0,v=300.+aQ.w*130.;
  float f=aQ.y*7.+uT*v/al,k=floor(f),y=(f-k)*al; vec2 s=vec2(k,floor(aQ.x*4096.)); // k: qué caída es
  float x=h1(s)*an,tupe=.35+.65*r1(uT*.16+x/an*2.5+w0); float l=uLluvia.y*(r1(uT*.11)*1.5-.25)+(h1(s+3.)-.5)*.03;
  vec3 p=vec3(x-an*.5+uR.x*.5+(y-al*.5)*l,y-al*.5+uR.y*.5,z); p.z=z;
  float n=float(gl_VertexID),w=D+p.z; vec2 q=(p.xy-uEye.xy)*D/w+uEye.xy; float largo=clamp((9.+aQ.w*7.)*D/w,2.,20.);
  q+=vec2(l,1.)*n; q=floor(q)+.5; float zn=-D+60.,zf=9000.; float ndc=(w-(D+zn))/(zf-zn)*(D+zf);
  vC=vec3(.115,.14,.19)*(.5+aQ.w*.6)*(z<-90.?.8:1.); for(int i=0;i<8;i++){vec4 g=uLp[i];if(g.w<=0.)continue;float e=max(0.,1.-length(p-g.xyz)/g.w);vC+=uLc[i].rgb*e*e*.5;} vC*=.25+.75*(n+1.)/largo;
  gl_Position=n>=largo||h1(s+11.)>tupe?vec4(9.,9.,9.,1.):vec4(q.x/uR.x*2.-1.,1.-q.y/uR.y*2.,(ndc*2.-w)/w,1.); gl_PointSize=uK; }`;
D25S.polvoF = `#version 300 es
precision highp float; in vec3 vC; out vec4 o; void main(){ o=vec4(vC,0.); }`;

// ---------- dibujo ----------
const D25R = { fbo: null, w: 0, h: 0 };
function d25Prog(vs, fs) { const p = gl.createProgram(); gl.attachShader(p, sh(gl.VERTEX_SHADER, vs)); gl.attachShader(p, sh(gl.FRAGMENT_SHADER, fs)); gl.linkProgram(p); if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw gl.getProgramInfoLog(p);
  const U = {}; for (let i = 0, n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); i < n; i++) { const k = gl.getActiveUniform(p, i).name.replace('[0]', ''); U[k] = gl.getUniformLocation(p, k); } return { p, U }; }
function d25Tex(w, h, lin, fmt) { const t = gl.createTexture(); gl.activeTexture(gl.TEXTURE15); gl.bindTexture(gl.TEXTURE_2D, t); const f = lin ? gl.LINEAR : gl.NEAREST;
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, f); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, f); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  if (w) { if (fmt === 'z') gl.texImage2D(gl.TEXTURE_2D, 0, gl.DEPTH_COMPONENT24, w, h, 0, gl.DEPTH_COMPONENT, gl.UNSIGNED_INT, null); else if (D25R.hf) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, w, h, 0, gl.RGBA, gl.HALF_FLOAT, null); else gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null); } return t; }
function d25Fbo(w, h, z) { const f = gl.createFramebuffer(), t = d25Tex(w, h, true); gl.bindFramebuffer(gl.FRAMEBUFFER, f); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0); const zt = z ? d25Tex(w, h, false, 'z') : null; if (z) gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, zt, 0); return { f, t, zt, w, h }; }
const D25ATR = () => { const W0 = 48; gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 3, gl.FLOAT, false, W0, 0); gl.enableVertexAttribArray(1); gl.vertexAttribPointer(1, 2, gl.FLOAT, false, W0, 12); gl.enableVertexAttribArray(2); gl.vertexAttribPointer(2, 3, gl.FLOAT, false, W0, 20); gl.enableVertexAttribArray(3); gl.vertexAttribPointer(3, 4, gl.FLOAT, false, W0, 32); };
/** Prepara una vez lo que es de todos: shaders, lienzos y el polvo. */
function d25Init() {
  const R = D25R; R.hf = !!gl.getExtension('EXT_color_buffer_float') || !!gl.getExtension('EXT_color_buffer_half_float'); gl.getExtension('OES_texture_half_float_linear');
  R.mundo = d25Prog(D25S.mundoV, D25S.mundoF); R.actor = d25Prog(D25S.actorV, D25S.actorF); R.aire = d25Prog(D25S.aireV, D25S.aireF); R.copia = d25Prog(D25S.aireV, D25S.copiaF); R.fondo = d25Prog(D25S.aireV, D25S.fondoF); R.fin = d25Prog(D25S.aireV, D25S.finF); R.polvo = d25Prog(D25S.polvoV, D25S.polvoF); R.lluvia = d25Prog(D25S.lluviaV, D25S.polvoF);
  R.dvao = gl.createVertexArray(); R.dbuf = gl.createBuffer(); gl.bindVertexArray(R.dvao); gl.bindBuffer(gl.ARRAY_BUFFER, R.dbuf); D25ATR();
  R.qvao = gl.createVertexArray(); gl.bindVertexArray(R.qvao); gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 0, 1, -1, 0, -1, 1, 0, 1, 1, 0]), gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 0, 0);
  const pv = new Float32Array(1500 * 4).map(() => Math.random()); R.pvao = gl.createVertexArray(); gl.bindVertexArray(R.pvao); gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, pv, gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 0, 0);
  const pb = gl.getParameter(gl.ARRAY_BUFFER_BINDING); R.lvao = gl.createVertexArray(); gl.bindVertexArray(R.lvao); gl.bindBuffer(gl.ARRAY_BUFFER, pb); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 0, 0); gl.vertexAttribDivisor(0, 1);
  gl.bindVertexArray(null);
  R.tAc = d25Tex(0, 0, false); R.tNa = d25Tex(0, 0, false); R.tHud = d25Tex(0, 0, true); R.tEmi = d25Tex(0, 0, true); R.tOcc = d25Tex(0, 0, false); R.tOccA = d25Tex(0, 0, false); R.tAtr = d25Tex(0, 0, false); R.tCie = d25Tex(0, 0, false);
  D25.ok = true;
}
/** Deja listo un mundo (modela, sube el atlas y la malla) y lo pone como el actual. Quedan armados los últimos tres. */
function d25Mundo(n) {
  const Q = D25.mundos[n]; Q.uso = performance.now(); if (Q.M) { D25M = Q.M; return Q; }
  const M = D25M = Q.M = d25Modelador(Q.atlas || 2048); M.cuarto({}); Q.modela(M); M.cuarto(null); M.cierra();
  Q.at = d25Tex(0, 0, true); d25Sube(Q.at, M.atC); if (Q.nmT) { gl.deleteTexture(Q.nmT); Q.nmT = null; } if (M.nmC) { Q.nmT = d25Tex(0, 0, false); d25Sube(Q.nmT, M.nmC); M.nmC.width = 1; M.nmC = null; } Q.vao = gl.createVertexArray(); Q.buf = gl.createBuffer(); gl.bindVertexArray(Q.vao); gl.bindBuffer(gl.ARRAY_BUFFER, Q.buf); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(M.V), gl.STATIC_DRAW); D25ATR(); gl.bindVertexArray(null); Q.tris = M.V.length / 36; M.V.length = 0;
  const vivos = Object.values(D25.mundos).filter(q => q.M).sort((a, b) => b.uso - a.uso); for (const v of vivos.slice(3)) d25Suelta(v);
  return Q;
}
/** Tira un mundo armado (se vuelve a modelar cuando haga falta). */
function d25Suelta(v) { if (!v || !v.M) return; { gl.deleteTexture(v.at); if (v.nmT) { gl.deleteTexture(v.nmT); v.nmT = null; } v.manT = 0; gl.deleteBuffer(v.buf); gl.deleteVertexArray(v.vao); v.M.atC.width = 1; v.M = null; } }
function d25Sube(t, cv) { gl.activeTexture(gl.TEXTURE15); gl.bindTexture(gl.TEXTURE_2D, t); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, cv); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false); }
function d25Pone(i, t, U, k) { gl.activeTexture(gl.TEXTURE0 + i); gl.bindTexture(gl.TEXTURE_2D, t); gl.uniform1i(U[k], i); }
/** ¿Esta zona ya está hecha en 2.5D? */
const d25Hay = () => D25.on && C3.on && !!D25.zonas[ESC.on ? 'escalera' : C3.zona];
/** Arranca un cuadro en 2.5D: Z es la zona, cam el mundo x del borde izquierdo de la pantalla. Devuelve false si algo falló (sigue el 2D). */
function d25Abre(Z, cam) {
  try { if (!D25.ok) d25Init(); D25.Q = d25Mundo(Z.mundo); } catch (e) { console.error('2.5D', e); D25.on = false; d25Restaura(); return false; }
  D25.vivo = true; D25.cam = Math.round(cam); D25.Z = Z; D25.ox = D25.cam - Z.base(); D25.oy = 0; D25.oz = 0; D25.lamp = null; D25.lampK = 0; D25.capas = []; D25.mutAtras = false; D25.hayOcc = false; D25.fondoC = null;
  if (occC.width !== W) { [occC, occ] = mk(W, H); [occAC, occA] = mk(W, H); [lunSC, lunS] = mk(W, H); [lunVC, lunV] = mk(W, H); }
  occ.clearRect(0, 0, W, H); occA.clearRect(0, 0, W, H); col.clearRect(0, 0, W, H); if (!D25.nC || D25.nC.width !== W) [D25.nC, D25.nP] = mk(W, H); D25.nx = D25.nP; D25.nx.clearRect(0, 0, W, H); return true;
}
/** Dibuja sprites en un lienzo aparte, puesto a otra distancia (z). fn(margen) usa col como siempre, corrido por el margen. */
function d25Atras(z, fn) { const m = Math.ceil(W * Math.max(.05, z / CFG.d25.cam.dist * .75)) + 24, i = D25.capas.length, w = W, A = (D25.lienzos ||= [])[i] ||= {};
  if (A.w !== W + m * 2) { A.w = W + m * 2; [A.c, A.x] = mk(A.w, H); [A.ec, A.e] = mk(A.w, H); [A.nc, A.n] = mk(A.w, H); } A.x.clearRect(0, 0, A.w, H); A.n.clearRect(0, 0, A.w, H); const nx = D25.nx; D25.nx = A.n; A.e.fillStyle = '#000'; A.e.fillRect(0, 0, A.w, H);
  const c = col, e = emi, cx = camX, o = OCC.on; col = A.x; emi = A.e; OCC.on = false; W = A.w; camX = D25.cam - m; try { fn(m); } finally { col = c; emi = e; OCC.on = o; W = w; camX = cx; D25.nx = nx; }
  const T = (D25R.tAtrs ||= [])[i] ||= d25Tex(0, 0, false), Te = (D25R.tAtrE ||= [])[i] ||= d25Tex(0, 0, false); const Tn = (D25R.tAtrN ||= [])[i] ||= d25Tex(0, 0, false); d25Sube(T, A.c); d25Sube(Te, A.ec); d25Sube(Tn, A.nc); D25.capas.push([z, m, T, Te, Tn]); }

/** Reemplaza a drawCap3: dibuja los personajes en su lienzo, sin fondo y sin la luz plana, y deja el HUD aparte. */
function d25Cap3(cam) {
  const Z = D25.zonas[ESC.on ? 'escalera' : C3.zona]; if (!d25Abre(Z, cam)) return drawCap3(cam); if (ESC.on) return Z.dibuja();
  if (Z.atras) Z.atras();
  OCC.on = true; OCC.t = time; if (!D25.mutAtras) mutDraw(); if (Z.antes) Z.antes(); if (!LU.grab) luDraw(); drawChars(); if (LU.grab) luDraw(); OCC.on = false; monDrawTents(); drawParts(); if (Z.despues) Z.despues();
  const g = MUT.zona === C3.zona ? MUT.gotas : []; for (const q of g) { col.fillStyle = rgb(...q.c); col.fillRect(q.x + C3X() - D25.cam | 0, q.y | 0, q.s, q.s); }
  D25.lamp = INV.linterna && C3.lamp && !UI.room ? C3.lamp : null; D25.lampK = D25.lamp ? c3LampK() : 0;
  d25Cierra(mutVivo() || ZS.some(z => z.alive && zAca(z)));
  drawHUD();
}
const [d25NC, d25NX] = mk(210, 160);
/** Copia el relieve de un sprite (su mapa de normales) en otro lienzo, espejado si hace falta: al darlo vuelta también se invierte la x. */
function d25NormalEn(ctx, n, fx, fy, w, h, x, y, flip) {
  if (!flip) return ctx.drawImage(n, fx, fy, w, h, x, y, w, h);
  const X = d25NX; X.globalCompositeOperation = 'copy'; X.save(); X.translate(w, 0); X.scale(-1, 1); X.drawImage(n, fx, fy, w, h, 0, 0, w, h); X.restore();
  X.globalCompositeOperation = 'difference'; X.fillStyle = '#f00'; X.fillRect(0, 0, w, h); X.globalCompositeOperation = 'destination-in'; X.save(); X.translate(w, 0); X.scale(-1, 1); X.drawImage(n, fx, fy, w, h, 0, 0, w, h); X.restore(); X.globalCompositeOperation = 'source-over';
  ctx.drawImage(d25NC, 0, 0, w, h, x, y, w, h); }
/** Lo llama drawLitSrc: anota el relieve de lo que acaba de dibujar en el lienzo de personajes (o en el de más al fondo). */
function d25Normal(src, fx, fy, w, h, x, y, flip) { const n = NORMALES.get(src); if (n && D25.nx) d25NormalEn(D25.nx, n, fx, fy, w, h, x, y, flip); }
/** Sube los lienzos de personajes y deja col limpio para el HUD. */
function d25Cierra(occ1) { d25Sube(D25R.tAc, colC); d25Sube(D25R.tNa, D25.nC); d25Sube(D25R.tOccA, occAC); D25.hayOcc = !!occ1; if (occ1) d25Sube(D25R.tOcc, occC); col.clearRect(0, 0, W, H); }
/** Las luces puntuales de este cuadro: [x, y, z, radio, r, g, b, corta en las paredes], en x de pantalla. */
function d25Luces(ox) {
  const Z = D25.Z, L = (Z.luces ? Z.luces(ox) : []).map(l => [l[0] - ox, l[1] - D25.oy, l[2] - (D25.oz || 0), ...l.slice(3)]), F = CFG.d25.linterna;
  if (muzzle > 0) { const [mx, my] = muzzleWorld(); L.unshift([mx - D25.cam, my, -12, 260, 5 * muzzle, 3.6 * muzzle, 2 * muzzle, 1]); }
  const l = D25.lamp;
  if (l) { const k = D25.lampK, a = -l[2], c = CFG.cap3.linterna.color.map(v => v / 255 * k); // lo que rebota: cerca de ella y donde pega el haz
    L.unshift([l[0], l[1] - 6, -20, 92, c[0] * F.rebote, c[1] * F.rebote, c[2] * F.rebote, 1]);
    const d = [Math.cos(a), Math.sin(a), F.haciaFondo], T = [d[1] > .01 ? (FEET - l[1]) / d[1] : 1e9, d[1] < -.01 ? (CFG.cap3.techo - l[1]) / d[1] : 1e9, CFG.d25.fondo / d[2], 240]; const t = Math.min(...T) * .92, f = Math.max(0, 1 - t / 330) * .9;
    if (f > .03) L.splice(1, 0, [l[0] + d[0] * t, l[1] + d[1] * t - 4, d[2] * t - 8, 130, c[0] * f * .55, c[1] * f * .5, c[2] * f * .42, 1]); }
  return L.slice(0, 8);
}
/** Las manchas de este cuadro, cada una pegada en su superficie (piso, techo, costados o la pared del fondo). */
function d25Manchas(ox) {
  const V = [], M = D25M, zf = CFG.d25.fondo - .6, Z = D25.Z;
  const q = (p, u, v, n, k, e, b) => { const c = M.liso(k), mk4 = (a, d) => V.push(p[0] + u[0] * a + v[0] * d, p[1] + u[1] * a + v[1] * d, p[2] + u[2] * a + v[2] * d, c.x + 3 + a * 2, c.y + 3 + d * 2, ...n, e, b, 1, 0); mk4(0, 0); mk4(1, 0); mk4(0, 1); mk4(1, 0); mk4(1, 1); mk4(0, 1); };
  const oz = Z.o || 0; ox += oz; if (Z.edificio && MUT.zona === C3.zona && !ESC.on) MUT.manchas.forEach((m, i) => { if (m.x - ox < -60 || m.x - ox > W + 60) return; const c = (m.k25 ||= m.c.map(v => (v / 24 | 0) * 24)), h = ((i * 73 + (m.x | 0) * 31) % 97) / 97, e = m.glow ? .9 : 0; // colores redondeados: usan pocos pedazos del atlas
    if (m.y >= FEET) { const z = (m.z25 ??= 34 - h * 110); q([m.x - oz, FEET - .4, z + 1 + m.w * .5], [m.w, 0, 0], [0, 0, -1 - m.w * .5], [0, -1, 0], c, e, .5); }
    else if (m.y <= CFG.cap3.techo + 1) { const z = (m.z25 ??= 60 - h * 110); q([m.x - oz, m.y + .5, z], [m.w, 0, 0], [0, m.h > 1 ? m.h : 0, m.h > 1 ? 0 : 2 + m.w * .4], m.h > 1 ? [0, 0, -1] : [0, 1, 0], c, e, .4); }
    else if (m.x <= MUT.w0 + 1 || m.x >= MUT.w1 - 1) { const z = (m.z25 ??= 70 - h * 110), s = m.x <= MUT.w0 + 1 ? 1 : -1; q([(s > 0 ? MUT.w0 + .6 : MUT.w1 - .6) - oz, m.y, z], [0, 0, 1 + m.h * .4], [0, m.h, 0], [s, 0, 0], c, e, .4); }
    else q([m.x - oz, m.y, zf], [m.w, 0, 0], [0, m.h, 0], [0, 0, -1], c, e, .4); });
  if (Z.manchas) Z.manchas(q);
  return V;
}
/** Dibuja la escena 3D, el aire y el brillo, y arma el cuadro final en la pantalla. Reemplaza al shader de siempre. */
function d25Compone() {
  D25.vivo = false; const R = D25R, C = CFG.d25, cw = gl.canvas.width, ch = gl.canvas.height, ox = D25.ox, oy = D25.oy, oz = D25.oz || 0, Q = D25.Q, Z = D25.Z, A = { ...C, ...Z.aj }, dt = Math.min(.05, Math.max(0, time - (D25.t || 0))); D25.t = time;
  d25Sube(R.tHud, colC); d25Sube(R.tEmi, emiC);
  if (R.w !== cw || R.h !== ch || R.W !== W) { for (const f of [R.esc, R.air, R.b1, R.b1b, R.b2, R.b2b]) if (f) { gl.deleteTexture(f.t); if (f.zt) gl.deleteTexture(f.zt); gl.deleteFramebuffer(f.f); }
    R.w = cw; R.h = ch; R.W = W; R.esc = d25Fbo(cw, ch, true); R.air = d25Fbo(W, H); const a = Math.ceil(W / 2), b = H / 2, c = Math.ceil(W / 6), d = H / 6; R.b1 = d25Fbo(a, b); R.b1b = d25Fbo(a, b); R.b2 = d25Fbo(c, d); R.b2b = d25Fbo(c, d); }
  // el punto de fuga se corre un poco: acompaña a Josefa y respira. El plano de los personajes no se mueve, el resto sí
  D25.eye = null; const fijo = D25.fijo || Z.foco, psx = fijo ? fijo() : P.x + 22 - D25.cam - W / 2, tx = psx * C.cam.sigue + (fijo ? 0 : P.face * C.cam.mira) + Math.sin(time * .35) * C.cam.deriva; D25.x0 += (tx - D25.x0) * Math.min(1, dt * (Z.suave || C.cam.suave)); if (Math.abs(tx - D25.x0) > 200) D25.x0 = tx;
  D25.ey += (((fijo ? 0 : -P.y) * .12) - D25.ey) * Math.min(1, dt * 5); const eye = [W / 2 + D25.x0, (Z.ojo ?? C.cam.y) + D25.ey + Math.sin(time * .27) * 1.2, -C.cam.dist];
  D25.eye = eye; const l = D25.lamp, prende = !!l, k = D25.lampK, B = CFG.cap3.linterna, LP = new Float32Array(32), LC = new Float32Array(32);
  d25Luces(ox).forEach((q, i) => { LP.set(q.slice(0, 4), i * 4); LC.set(q.slice(4, 8), i * 4); });
  const ven = (typeof Z.ventanas === 'function' ? Z.ventanas(oy) : Z.ventanas || []).filter(v => v[0] - ox > -260 && v[0] - ox < W + 320).slice(0, 3), mur = (Z.muros ? Z.muros() : []).slice(0, 2);
  const comun = (U, s) => { gl.uniform3f(U.uEye, ...eye); gl.uniform2f(U.uR, W, H); gl.uniform1f(U.uT, time); gl.uniform4f(U.uCam, ox, C.cam.dist, oy, oz); const sg = Z.losas ? Z.losas(ox, oy).slice(0, 10) : []; if (sg.length) gl.uniform4fv(U.uSeg, new Float32Array(sg.flat())); gl.uniform1f(U.uNS, sg.length); gl.uniform1f(U.uExt, Z.exterior ? 1 : 0); gl.uniform4f(U.uNiebla, ...(A.niebla || [0, 0, 60, 0])); gl.uniform3f(U.uNieC, ...(A.nieblaColor || [0, 0, 0]));
    gl.uniform4f(U.uLamp, prende ? l[0] : 0, prende ? l[1] : 0, prende ? -l[2] : 0, prende ? k * C.linterna.fuerza : 0); gl.uniform3f(U.uLampC, ...B.color.map(v => v / 255)); gl.uniform2f(U.uLampK, (s ? B.largo * 1.15 : C.linterna.largo) * (.6 + .4 * k), C.linterna.haciaFondo);
    const mv = new Float32Array(8), mp = new Float32Array(8); mur.forEach((m, i) => { mv.set([m[0] - ox, m[1] - ox, m[2] ? 1 : 0, m[3]], i * 4); mp.set([m[4], m[5], 0, 0], i * 4); }); gl.uniform4fv(U.uMuro, mv); gl.uniform4fv(U.uMuroP, mp); gl.uniform2f(U.uLim, Math.max(-1e4, Z.x0 - ox), Z.x1 - ox);
    const vv = new Float32Array(12); ven.forEach((v, i) => vv.set([v[0] - ox, v[1] - oy, v[2], v[3]], i * 4)); gl.uniform4fv(U.uVen, vv); gl.uniform1f(U.uNV, ven.length); gl.uniform3f(U.uLunaD, ...(A.lunaDir || C.luna.dir)); gl.uniform3f(U.uLunaC, ...(A.lunaColor || C.luna.color)); gl.uniform1f(U.uZF, A.fondo);
    gl.uniform1f(U.uDer, C.linterna.derrame); gl.uniform1f(U.uDerA, C.linterna.derrameAng); gl.uniform1f(U.uHayOcc, D25.hayOcc ? 1 : 0); gl.uniform1f(U.uFeet, (Z.feet ?? FEET) - oy * (Z.exterior ? 1 : 0)); if (U.uLp) { gl.uniform4fv(U.uLp, LP); gl.uniform4fv(U.uLc, LC); }
    if (U.uAmb) { gl.uniform3f(U.uAmb, ...A.ambiente); gl.uniform3f(U.uCie, ...A.cielo); gl.uniform1f(U.uPasos, C.tramado); }
    d25Pone(1, R.tOcc, U, 'uOcc'); d25Pone(2, R.tOccA, U, 'uOccA'); };
  // 1 · el mundo
  gl.bindFramebuffer(gl.FRAMEBUFFER, R.esc.f); gl.viewport(0, 0, cw, ch); gl.enable(gl.DEPTH_TEST); gl.depthMask(true); gl.depthFunc(gl.LEQUAL); gl.disable(gl.BLEND); gl.clearColor(.004, .004, .008, 0); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
  let p, U; // el fondo lejano (cielo, la Ciudad por la ventana): un lienzo 2D detrás de todo
  if (D25.fondoC) { ({ p, U } = R.fondo); gl.useProgram(p); d25Sube(R.tCie, D25.fondoC); d25Pone(0, R.tCie, U, 'uA'); const f = Z.fondoCorre ?? 0; gl.uniform2f(U.uD, D25.x0 * f / W, D25.ey * f / H); gl.uniform1f(U.uExp, A.exposicion); gl.uniform1f(U.uK, A.fondoLuz ?? 1); gl.disable(gl.DEPTH_TEST); gl.depthMask(false); gl.bindVertexArray(R.qvao); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4); gl.enable(gl.DEPTH_TEST); gl.depthMask(true); }
  ({ p, U } = R.mundo); gl.useProgram(p); comun(U); d25Pone(0, Q.at, U, 'uAt'); gl.uniform1f(U.uAtl, D25M.atC.width); gl.uniform1f(U.uTch, Z.techo ?? 38); gl.uniform1f(U.uHN, Q.nmT ? 1 : 0); d25Pone(4, Q.nmT || Q.at, U, 'uNm'); gl.uniform1f(U.uRel, C.relieve);
  gl.bindVertexArray(Q.vao);
  const repite = g => { const c = ox + W / 2; for (let k = Math.floor((c - g.lejos - g.x1) / g.rep); k * g.rep + g.x0 < c + g.lejos; k++) { const a = g.x0 + k * g.rep, b = g.x1 + k * g.rep; if (b < c - g.lejos || (Z.libre && g.salta && !Z.libre(a, b))) continue; gl.uniform4f(U.uCam, ox - k * g.rep, C.cam.dist, oy, oz); gl.drawArrays(gl.TRIANGLES, g.i, g.n); } gl.uniform4f(U.uCam, ox, C.cam.dist, oy, oz); }; // un pedazo de terreno que se repite (el vuelo)
  for (const g of D25M.grupos) { if (g.ver && !g.ver()) continue; if (g.rep) { gl.uniform4f(U.uG, 0, 0, 0, 0); gl.uniform1f(U.uGy, 0); gl.uniform3f(U.uGz, 0, 0, 0); repite(g); continue; } if (g.ang) { const t = g.ang(); g.a = g.a === null ? t : g.a + (t - g.a) * Math.min(1, dt * (g.vel || 5)); } gl.uniform4f(U.uG, g.hx, g.hz, g.a || 0, g.ang ? 1 : 0); gl.uniform1f(U.uGy, g.dy ? g.dy() : 0); gl.uniform3f(U.uGz, g.hx, g.hy || 0, g.az ? g.az() : 0); if (g.dx) { gl.uniform4f(U.uCam, ox - (g.dx ? g.dx() : 0), C.cam.dist, oy, oz); } gl.drawArrays(gl.TRIANGLES, g.i, g.n); if (g.dx) gl.uniform4f(U.uCam, ox, C.cam.dist, oy, oz); }
  const n0 = D25M.alto(), dv = d25Manchas(ox); if (dv.length) { if (D25M.alto() !== n0 || !Q.manT) { Q.manT = 1; d25Sube(Q.at, D25M.atC); d25Pone(0, Q.at, U, 'uAt'); } gl.uniform4f(U.uG, 0, 0, 0, 0); gl.uniform1f(U.uGy, 0); gl.uniform3f(U.uGz, 0, 0, 0); gl.bindVertexArray(R.dvao); gl.bindBuffer(gl.ARRAY_BUFFER, R.dbuf); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(dv), gl.DYNAMIC_DRAW); gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(-1, -2); gl.drawArrays(gl.TRIANGLES, 0, dv.length / D25M.ANCHO); gl.disable(gl.POLYGON_OFFSET_FILL); }
  // 2 · los personajes y las partículas
  ({ p, U } = R.actor); gl.useProgram(p); comun(U); if (A.actor) gl.uniform3f(U.uAmb, ...A.ambiente.map(v => v * A.actor)); gl.bindVertexArray(R.qvao); gl.enable(gl.BLEND); gl.blendFuncSeparate(gl.ONE, gl.ONE_MINUS_SRC_ALPHA, gl.ZERO, gl.ONE_MINUS_SRC_ALPHA);
  for (const [z, m, T, Te, Tn] of D25.capas) { d25Pone(4, Tn, U, 'uNa'); d25Pone(0, T, U, 'uAc'); d25Pone(3, Te, U, 'uAe'); gl.uniform1f(U.uEmi, 1); gl.uniform4f(U.uCapa, m, 0, z, 1); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4); } // los que están más al fondo
  d25Pone(0, R.tAc, U, 'uAc'); d25Pone(4, R.tNa, U, 'uNa'); gl.uniform1f(U.uEmi, 0); gl.uniform4f(U.uCapa, 0, 0, 0, 1); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  // 3 · el polvo
  ({ p, U } = A.lluvia ? R.lluvia : R.polvo); gl.useProgram(p); comun(U, 1); gl.uniform1f(U.uK, cw / W); gl.depthMask(false); gl.blendFuncSeparate(gl.ONE, gl.ONE, gl.ZERO, gl.ONE);
  if (A.lluvia) { gl.uniform3f(U.uLluvia, A.lluvia, A.viento || 0, 0); gl.bindVertexArray(R.lvao); gl.drawArraysInstanced(gl.POINTS, 0, 20, Math.min(1500, A.lluvia)); } else { gl.bindVertexArray(R.pvao); gl.drawArrays(gl.POINTS, 0, C.polvo); } gl.disable(gl.BLEND); gl.disable(gl.DEPTH_TEST);
  // 4 · el aire
  gl.bindVertexArray(R.qvao); gl.bindFramebuffer(gl.FRAMEBUFFER, R.air.f); gl.viewport(0, 0, W, H); ({ p, U } = R.aire); gl.useProgram(p); comun(U, 1); d25Pone(0, R.esc.zt, U, 'uZ'); gl.uniform4f(U.uVol, A.lunaVol ?? C.luna.volumen, C.linterna.pasos, C.luna.pasos, C.luna.sombra); gl.uniform1f(U.uFlo, C.linterna.volumen); gl.uniform1f(U.uTecho, Z.techo ?? CFG.cap3.techo); gl.uniform1f(U.uCamX, ox); gl.uniform1f(U.uFondo, A.nieblaLejos || 700); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  // 5 · el brillo
  ({ p, U } = R.copia); gl.useProgram(p); const pasa = (de, a, x, y, z, w) => { gl.bindFramebuffer(gl.FRAMEBUFFER, a.f); gl.viewport(0, 0, a.w, a.h); d25Pone(0, de.t, U, 'uA'); gl.uniform4f(U.uK, x, y, z, w); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4); };
  pasa(R.esc, R.b1, .5 / W, .5 / H, .55, 1); pasa(R.b1, R.b2, 1 / W, 1 / H, 0, 1); pasa(R.b1, R.b1b, 1 / R.b1.w, 0, 0, 0); pasa(R.b1b, R.b1, 0, 1 / R.b1.h, 0, 0); for (let i = 0; i < 2; i++) { pasa(R.b2, R.b2b, 1 / R.b2.w, 0, 0, 0); pasa(R.b2b, R.b2, 0, 1 / R.b2.h, 0, 0); }
  // 6 · a la pantalla
  gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.viewport(0, 0, cw, ch); ({ p, U } = R.fin); gl.useProgram(p); gl.uniform2f(U.uR, W, H); gl.uniform3f(U.uEye, ...eye); gl.uniform4f(U.uCam, ox, C.cam.dist, 0, 0); gl.uniform1f(U.uFeet, (Z.feet ?? FEET) - oy * (Z.exterior ? 1 : 0)); gl.uniform1f(U.uZF, Math.min(A.fondo, 400)); gl.uniform3f(U.uTinte, ...(A.tinte || [1, 1, 1])); gl.uniform1f(U.uT, time);
  gl.uniform1f(U.uRefl, C.reflejo); gl.uniform1f(U.uBl, C.bloom); gl.uniform1f(U.uExp, A.exposicion); gl.uniform1f(U.uGl, A.brillos ?? 1); gl.uniform1f(U.uHurt, P.inv > CFG.player.hurtTime ? (P.inv - CFG.player.hurtTime) / .6 : 0); gl.uniform1f(U.uFlash, muzzle); gl.uniform1f(U.uGrain, CFG.grano[QUAL.touch ? 'celu' : 'compu']);
  [[R.esc.t, 'uE'], [R.air.t, 'uA'], [R.b1.t, 'uB1'], [R.b2.t, 'uB2'], [R.tHud, 'uH'], [R.tEmi, 'uG'], [R.tAc, 'uAc']].forEach(([t, k], i) => d25Pone(i, t, U, k)); gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
  d25Restaura();
}
/** Deja WebGL como lo espera el shader de siempre (las escenas que todavía son planas). */
function d25Restaura() { gl.bindVertexArray(null); gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND); gl.viewport(0, 0, gl.canvas.width, gl.canvas.height); gl.useProgram(prog); }
/** Un punto del mundo a distancia z, en el píxel del lienzo donde se ve (para lo que se dibuja con col pero sale de la pared). */
function d25Pto(x, y, z) { const e = D25.eye || [W / 2, CFG.d25.cam.y], k = CFG.d25.cam.dist / (CFG.d25.cam.dist + z); return [e[0] + (x - e[0]) * k, e[1] + (y - e[1]) * k, k]; }
