shader_type spatial;
// La avioneta: chapa pintada con textura de píxeles, pero redonda de verdad. La luz va en escalones, con un brillo donde la chapa mira a la luna o al sol.
render_mode unshaded, cull_disabled;
#include "luz.gdshaderinc"
#include "superficie.gdshaderinc"
uniform sampler2D uAt : filter_linear, repeat_disable; // alfa: los rincones
uniform float uCalor; // el capó al rojo
varying vec3 vP; varying vec3 vN; varying vec3 vL; varying flat float vB;
void vertex() { vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vP = vec3(w.x - uCamX, -w.y, -w.z); vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL); vN = vec3(n.x, -n.y, -n.z); vB = CUSTOM0.y; vL = VERTEX; }
vec4 pix(sampler2D s, vec2 u) { vec2 f = floor(u + .5), w = max(fwidth(u), vec2(1e-4)); vec2 q = mix(f + clamp((u - f) / w, -.5, .5), u, step(vec2(1.), w)); return texture(s, q / vec2(textureSize(s, 0))); }
void fragment() {
	vec2 d1 = dFdx(UV) * .25, d2 = dFdy(UV) * .25; vec4 t = (pix(uAt, UV + d1 + d2) + pix(uAt, UV - d1 + d2) + pix(uAt, UV + d1 - d2) + pix(uAt, UV - d1 - d2)) * .25; // cuatro muestras: de lejos los remaches no titilan
	 vec3 al = t.rgb; al *= al * .55 + .45; vec3 N = normalize(vN), V = normalize(uEye - vP); if (dot(N, V) < -.15) N = -N;
	float by = bay(floor(UV)), ao = mix(.35, 1., t.a); vec3 L = ilumina(vP, N, by) * ao; vec3 M = normalize(-uLunaD);
	float sp = pow(max(dot(N, normalize(M + V)), 0.), 36.) * 1.6 + pow(1. - max(dot(N, V), 0.), 4.) * .35 * step(.0, -N.y + .3);
	float c = uCalor * smoothstep(8., 34., vL.x) * smoothstep(-40., -18., vL.y) * step(vL.x, 38.);
	ALBEDO = sale(mix(al * L + uLunaC * floor(sp * vB * ao * 6. + by) / 6. * .8 + vec3(1.5, .32, .06) * c * c, uNieC, neblina(vP)));
}
