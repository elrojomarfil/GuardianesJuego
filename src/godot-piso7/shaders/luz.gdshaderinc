// La luz del 2.5D, traída de dos5d/motor.js: la linterna, la luna por la ventana y las luces sueltas, calculadas a mano.
// Todo en coordenadas del juego: x desde el borde izquierdo de la pantalla, y para abajo (el piso es 183), z hacia el fondo.
uniform vec3 uEye; uniform vec2 uR = vec2(384., 216.); uniform float uT; uniform float uCamX;
uniform vec4 uLamp; uniform float uLampZ; uniform float uLampA = 1.; // uLampZ y uLampA: desde dónde alumbra y cuán abierto, para las piezas en primera persona
 uniform vec3 uLampC; uniform vec2 uLampK;
uniform vec4 uMuro; uniform vec2 uMuroP; uniform vec2 uLim;
uniform vec4 uVen; uniform vec3 uVenR = vec3(0., 0., -1.); /* si la ventana se repite: cada cuánto, cuántas son y cuál falta */ uniform vec3 uLunaD; uniform vec3 uLunaC;
uniform float uZF = 84.; uniform float uDer; uniform float uDerA;
uniform sampler2D uSil : filter_nearest, repeat_disable; // siluetas: rojo = lo que tapa la linterna, verde = todos
uniform vec4 uLp[8]; uniform vec4 uLc[8];
uniform float uExt = 0.; // 1 al aire libre (el valle): la luna llega a todos lados y las sombras fijas las calculó Blender
uniform vec4 uNiebla = vec4(.0019, 60., 46., .00062); uniform vec3 uNieC = vec3(.052, .082, .135); // niebla: densidad, desde qué profundidad, altura de la bruma y cuánta
const float DIST = 400.; uniform float PISO = 183.; uniform float TECHO = 38.;

vec3 guarda(vec3 c) { return sqrt(clamp(c * .25, 0., 1.)); } // luz de 0 a 4 en 8 bits, con más detalle en lo oscuro
vec3 saca(vec3 s) { return s * s * 4.; }
uniform float uHdr; // 1 en los gráficos completos: la escena se guarda con todo su rango
vec3 sale(vec3 c) { return uHdr > .5 ? c : guarda(c); }
float esc2(float I, float P, float b) { float q = floor(sqrt(max(I, 0.)) * P + b) / P; return q * q; }
float bay(vec2 p) { ivec2 i = ivec2(p) & ivec2(3); const float b[16] = float[16](0., 8., 2., 10., 12., 4., 14., 6., 3., 11., 1., 9., 15., 7., 13., 5.); return (b[i.x + i.y * 4] + .5) / 16.; }
vec2 silu(vec2 p) { vec2 q = p / uR; if (q.x < 0. || q.x > 1. || q.y < 0. || q.y > 1.) return vec2(0.); return step(.3, textureLod(uSil, q, 0.).rg); }
// losas y tramos que cortan la luz (la escalera): segmentos en x, y
uniform vec4 uSeg[10]; uniform float uNS = 0.;
float losas(vec2 a, vec2 b) { for (int i = 0; i < 10; i++) { if (float(i) >= uNS) break; vec4 s = uSeg[i]; vec2 r = b - a, q = s.zw - s.xy, w = s.xy - a; float d = r.x * q.y - r.y * q.x; if (abs(d) < 1e-4) continue; float t = (w.x * q.y - w.y * q.x) / d, u = (w.x * r.y - w.y * r.x) / d; if (t > .02 && t < .985 && u >= 0. && u <= 1.) return 0.; } return 1.; }
// la medianera corta la luz; por la puerta abierta pasa
float muro(vec3 a, vec3 b) { float k = uNS > .5 ? losas(a.xy, b.xy) : 1.; vec4 m = uMuro;
	if (m.y > m.x) { float xm = (m.x + m.y) * .5; if ((a.x - xm) * (b.x - xm) < 0. && !(b.x > m.x && b.x < m.y)) { float t = (xm - a.x) / (b.x - a.x); vec3 c = mix(a, b, t);
		k *= m.z > .5 && c.y > m.w ? smoothstep(uMuroP.x - 1., uMuroP.x + 1., c.z) * (1. - smoothstep(uMuroP.y - 1., uMuroP.y + 1., c.z)) : 0.; } }
	return k * step(uLim.x - 1., b.x) * step(b.x, uLim.y + 1.); }
float luna(vec3 p, float s) { if (uExt > .5) return 1.; float k = (uZF - p.z) / -uLunaD.z; if (k < 0. || uVen.z <= 0. || (uNS > .5 && p.y > uVen.y + uVen.w + 15.)) return 0.; vec2 q = p.xy - uLunaD.xy * k; float e = 1. + k * .9 * s;
	if (uVenR.y > .5) { float i = clamp(floor((q.x - uVen.x + (uVenR.x - uVen.z) * .5) / uVenR.x), 0., uVenR.y - 1.); if (abs(i - uVenR.z) < .5) return 0.; q.x -= i * uVenR.x; }
	vec2 d = min(q - uVen.xy, uVen.xy + uVen.zw - q); if (min(d.x, d.y) < -e) return 0.;
	return smoothstep(0., e, d.x) * smoothstep(0., e, d.y) * smoothstep(.6, .6 + e, abs(q.x - uVen.x - uVen.z * .5)); }
#ifdef TECNICAS
uniform float uBlanda = 0.; // cuánto se abre el borde de la sombra de los personajes a medida que se aleja de los pies
float lunaSombra(vec3 p, float f) { if (p.z >= -1.) return 1.; float k = -p.z / -uLunaD.z; vec2 q = p.xy - uLunaD.xy * k; if (uBlanda <= 0.) return 1. - silu(q).g * (1. - f); float r = uBlanda * (.6 + -p.z * .075), s = silu(q).g * 2.; for (int i = 0; i < 8; i++) { float a = float(i) * .785; s += silu(q + vec2(cos(a), sin(a)) * r * (i % 2 == 0 ? 1. : .55)).g; } return 1. - s * .1 * (1. - f); }
#else
float lunaSombra(vec3 p, float f) { if (p.z >= -1.) return 1.; float k = -p.z / -uLunaD.z; return 1. - silu(p.xy - uLunaD.xy * k).g * (1. - f); }
#endif
float neblina(vec3 P) { return uExt < .5 ? 0. : (1. - exp(-max(0., P.z - uNiebla.y) * uNiebla.x)) * mix(1., .55, smoothstep(0., uNiebla.z, PISO - P.y)); }
uniform float uHondo = .5; // cuánto se achata el cono hacia el fondo: así la pared y los muebles de atrás entran en el haz
// El haz: núcleo fuerte, aureola y borde neto. cae: cuánto se inclina hacia el fondo; hondo: ver uHondo.
float haz_de(vec3 p, float cae, float hondo, out float th, out float d) { vec3 v = p - vec3(uLamp.xy, uLampZ); d = length(v); v.z *= hondo; vec3 e = normalize(vec3(cos(uLamp.z), sin(uLamp.z), cae * hondo)); th = acos(clamp(dot(v / max(length(v), .01), e), -1., 1.)) / uLampA;
	float ha = .36, f = max(0., 1. - d / uLampK.x); float n = exp(-th * th / .012) * .55 + exp(-th * th / .05) * .5; n *= smoothstep(ha, ha * .72, th);
	return n * f * f * (3. - 2. * f) * (1. + 1.6 / (1. + d * .08)); }
float haz(vec3 p, out float th, out float d) { return haz_de(p, uLampK.y, uHondo, th, d); }
float derrame(float th, float d) { float f = max(0., 1. - d / (uLampK.x * .8)); return uDer * f * f * smoothstep(uDerA, .1, th); }
float hh3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(mix(hh3(i), hh3(i + vec3(1, 0, 0)), f.x), mix(hh3(i + vec3(0, 1, 0)), hh3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hh3(i + vec3(0, 0, 1)), hh3(i + vec3(1, 0, 1)), f.x), mix(hh3(i + vec3(0, 1, 1)), hh3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
