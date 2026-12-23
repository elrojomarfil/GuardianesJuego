shader_type spatial;
// El agua de la acequia: corre hasta donde se abrieron las compuertas (uHasta), con el brillo de la luna y la espuma adelante. uOla: x de la ola del final.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
uniform float uHasta; uniform float uOla = -9999.; uniform vec4 uAbiertas = vec4(-9999.); uniform vec3 uAmb;
varying vec3 vP; varying float vA;
float perfil(float d) { return d < 0. || d > 74. ? 0. : pow(max(0., sin(d / 74. * 3.1416)), .8) * (d < 12. ? 1.12 : 1.) * 36.; }
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; float h = perfil(uOla - w.x); vA = h; w.y += h * (.75 + .25 * sin(w.z * .3 + uT * 9.)) + (h > 0. ? sin(uT * 20. + w.x * .7) * 1.6 : 0.) + sin(w.x * .09 - uT * 3.) * .35; vP = vec3(w.x - uCamX, -w.y, -w.z); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.); }
void fragment() { float x = vP.x + uCamX, z = vP.z; if (x > uHasta + 3. * sin(z * .4 + uT * 14.) + 2. * sin(z * 1.1)) discard; vec2 c = floor(vec2(x, z)) + .5; float corre = uT * 46.;
	float a = n3(vec3((c.x - corre) * .06, c.y * .22, uT * .5)), b = n3(vec3((c.x - corre * 1.3) * .17, c.y * .5, uT * .9 + 7.)); float o = a * .6 + b * .4;
	vec3 k = mix(vec3(.05, .085, .12), vec3(.12, .19, .26), smoothstep(.3, .62, o)); float br = step(.66, o + (bay(c) - .5) * .06); k += vec3(.34, .46, .66) * br * .75; // la luna, en los lomitos
	for (int i = 0; i < 8; i++) { vec4 q = uLp[i]; if (q.w <= 0.) continue; float d = length(vec2(q.x - vP.x, (q.z - z) * .35)); k += uLc[i].rgb * max(0., 1. - d / (q.w * .55)) * (.05 + .22 * step(.56, o)); }
	float es = smoothstep(26., 0., uHasta - x) * step(.42, hh3(vec3(floor(c.x - corre), c.y, floor(uT * 12.)))); for (int i = 0; i < 4; i++) { float d = x - uAbiertas[i]; if (d > 6. && d < 46.) es = max(es, (1. - d / 46.) * step(.45, b)); }
	if (vA > 1.) { es = max(es, step(vA, 9.) * .8); es = max(es, step(29., vA) * step(.35, b)); k = mix(k, vec3(.2, .33, .46), .7) * (.7 + .5 * b); }
	k = mix(k, vec3(.72, .84, .95), es * .8); ALBEDO = sale(k); }
