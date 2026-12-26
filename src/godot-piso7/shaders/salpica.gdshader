shader_type spatial;
// La lluvia cuando pega en el piso: el chispazo, las gotitas que saltan y el anillo que se abre en el agua. Son píxeles del juego, quietos sobre el piso.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
#include "luz.gdshaderinc"
uniform float uPara = 0.; // mientras la lluvia está quieta en el aire (Cap. 7), nada pega en el piso
uniform float uFuerza = 1.;
uniform float uCuanta = 1.; // de 0, no llueve, a 1
const vec2 CAJA = vec2(13., 8.);

varying vec3 vC; varying float vF; varying float vG; varying vec2 vQ;
float h1(vec2 p) { vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
void vertex() { vec4 a = CUSTOM0; float dura = .34 + a.w * .16, f = a.y * 9. + uT / dura, k = floor(f); vec2 s = vec2(k, floor(a.x * 4096.)); // k: qué caída es
	float an = uR.x * 1.6, hz = h1(s + 5.), z = mix(-150., 132., hz), x = mod(h1(s) * an - uCamX, an) - uR.x * .3, w0 = 1. + z / DIST;
	vec3 p = vec3(floor(x) + .5, PISO - (z > 70. ? 3. : 0.), z); vF = f - k; vG = step(.45, h1(s + 9.)); vQ = VERTEX.xy * CAJA;
	vC = vec3(.085, .115, .175); for (int i = 0; i < 8; i++) { vec4 g = uLp[i]; if (g.w > 0.) { float e = max(0., 1. - length(p - g.xyz) / g.w); vC += uLc[i].rgb * e * e * .4; } }
	vec2 q = floor((p.xy - uEye.xy) / w0 + uEye.xy) + vec2(-floor(CAJA.x * .5) + VERTEX.x * CAJA.x, 2. - VERTEX.y * CAJA.y); // la esquina, en píxeles de la pantalla
	vec4 c = PROJECTION_MATRIX * VIEW_MATRIX * vec4(uCamX + p.x, -p.y + .6, -p.z + 1.5, 1.); c.xy = vec2(q.x / uR.x * 2. - 1., (q.y / uR.y * 2. - 1.) * -sign(PROJECTION_MATRIX[1][1])) * c.w; POSITION = uPara > .5 || h1(s + 13.) >= uCuanta ? vec4(9., 9., 9., 1.) : c; }
void fragment() { vec2 q = floor(vQ) - vec2(floor(CAJA.x * .5), 2.); float x = abs(q.x), I = 0.; // el piso está en la fila 0
	if (vF < .16) I = step(x, .5) * step(-.5, q.y) * step(q.y, 3.5) * 1.3; // la gota que llega
	else { float f = (vF - .16) / .84, r = 1.5 + f * 4.4, al = floor(4. * f * (1. - f) * (3.6 + vG * 1.6) + .5);
		if (f < .85 && abs(x - floor(1. + f * 3.6)) < .5 && abs(q.y - al) < .5) I = 1.5; // las gotitas que saltan para los costados
		if (vG > .5 && f < .6 && x < .5 && abs(q.y - floor(al * .8 + 1.)) < .5) I = 1.2;
		float aro = abs(q.y) < .5 ? step(abs(x - floor(r)), .5) : abs(q.y) < 1.5 ? step(x, r * .62) * .8 : 0.; I = max(I, aro * (1. - f) * .55); } // el anillo, achatado
	if (I <= 0.) discard; ALBEDO = sale(vC * I * uFuerza) * .8; }
