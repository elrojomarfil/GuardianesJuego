shader_type spatial;
// La lluvia: cada gota cae una vez y vuelve a empezar en otro lugar (el azar cambia con cada caída), así que nunca se repite.
// El viento la ladea y la hace más o menos tupida por zonas. Cada gota es una hilera de píxeles del juego, con profundidad.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
uniform float uViento = .16; uniform float uPara = 0.; // uPara: cuánto estuvo quieta en el aire (Cap. 7)
uniform float uCuanta = 1.; // de 0, no llueve, a 1

varying vec3 vC; varying float vA;
float h1(vec2 p) { vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float r1(float x) { float i = floor(x), f = fract(x); f = f * f * (3. - 2. * f); return mix(h1(vec2(i, 7.)), h1(vec2(i + 1., 7.)), f); }
void vertex() { vec4 a = CUSTOM0; float z = a.z * a.z * 1000. - 230., w0 = 1. + z / DIST, an = uR.x * 1.7 * w0, al = uR.y * 1.5 * w0, v = 300. + a.w * 130.;
	float f = a.y * 7. + (uT - uPara) * v / al, k = floor(f), y = (f - k) * al; vec2 s = vec2(k, floor(a.x * 4096.)); // k: qué caída es
	float x = h1(s) * an, tupe = .35 + .65 * r1((uT - uPara) * .16 + x / an * 2.5 + w0), l = uViento * (r1((uT - uPara) * .11) * 1.5 - .25) + (h1(s + 3.) - .5) * .03;
	vec3 p = vec3(x - an * .5 + uR.x * .5 + (y - al * .5) * l, y - al * .5 + uR.y * .5, z);
	float largo = clamp((9. + a.w * 7.) / w0, 2., 20.); vec2 q = floor((p.xy - uEye.xy) / w0 + uEye.xy) + vec2(l * largo * VERTEX.y + VERTEX.x, largo * VERTEX.y); // la esquina, en píxeles de la pantalla
	vC = vec3(.115, .14, .19) * (.5 + a.w * .6) * (z < -90. ? .8 : 1.); for (int i = 0; i < 8; i++) { vec4 g = uLp[i]; if (g.w > 0.) { float e = max(0., 1. - length(p - g.xyz) / g.w); vC += uLc[i].rgb * e * e * .5; } }
	vA = VERTEX.y; vec4 c = PROJECTION_MATRIX * VIEW_MATRIX * vec4(uCamX + p.x, -p.y, -p.z, 1.);
	vec4 o = PROJECTION_MATRIX * VIEW_MATRIX * vec4(uCamX + uR.x * .5, -uR.y * .5, 0., 1.); // el centro de la pantalla: para saber para qué lado va la y
	c.xy = vec2(q.x / uR.x * 2. - 1., (q.y / uR.y * 2. - 1.) * -sign(PROJECTION_MATRIX[1][1])) * c.w + o.xy * 0.; POSITION = h1(s + 11.) >= tupe * uCuanta ? vec4(9., 9., 9., 1.) : c; }
void fragment() { ALBEDO = sale(vC * (.25 + .75 * vA)) * .8; }
