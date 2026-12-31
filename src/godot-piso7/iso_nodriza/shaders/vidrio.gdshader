shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;
// El tubo: vidrio y líquido celeste, con burbujas que suben de a píxeles enteros.
#include "luz.gdshaderinc"
instance uniform float lleno = 1.0;
instance uniform float raja = 0.0; // cuánto se quebró
instance uniform float viva = 1.0; // la luz de abajo
varying vec3 pos; varying vec3 loc; varying vec3 nor;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; loc = VERTEX; nor = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	float v = ve(MODEL_MATRIX[3].xz); if (v < 0.05) discard;
	float an = atan(loc.z, loc.x) * 0.6; vec2 g = floor(vec2(an, loc.y) * 26.0); float agua = step(loc.y, 0.3 + 1.9 * lleno); float borde = pow(1.0 - abs(dot(normalize(nor), normalize(VIEW * mat3(VIEW_MATRIX)))), 2.0);
	float co = azar(vec2(g.x, 3.0)); float bur = step(0.90, co) * step(0.955, fract(g.y / 52.0 - TIME * (0.12 + 0.2 * azar(vec2(g.x, 9.0))) + co * 7.0)) * agua;
	vec2 r = vec2(an, loc.y - 1.45); float lr = length(r); float ga = atan(r.y, r.x) / 6.2832 * 7.0 + 0.5 * sin(floor(lr * 9.0) * 2.4) * 0.35; float gi = mod(floor(ga), 7.0); float ce = 0.3 + 0.4 * azar(vec2(gi, 5.0));
	float ra = raja <= 0.0 ? 0.0 : max(step(abs(fract(ga) - ce) * 0.9 * lr, 0.02) * step(lr, raja * (0.5 + 0.5 * azar(vec2(gi, 8.0)))), step(abs(lr - 0.20 - 0.07 * azar(vec2(gi, 2.0))), 0.018) * step(0.35, raja) * step(0.4, azar(vec2(gi, 4.0)))); // las rajaduras salen de donde pega
	float brillo = step(0.80, fract(an * 0.9 + 0.33)) * step(fract(an * 0.9 + 0.33), 0.86);
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) { ALBEDO = mix(vec3(0.44, 0.72, 0.86), vec3(0.92, 0.98, 1.0), max(max(bur, brillo * 0.6), ra)); ALPHA = clamp(agua * 0.34 + borde * 0.30 + bur * 0.5 + brillo * 0.22 + ra * 0.8, 0.0, 1.0); }
	else { ALBEDO = vec3(0.55, 0.78, 0.88) * (0.35 + 0.65 * viva) * v * (1.15 - 0.3 * loc.y / 2.2) + ra * 0.3; ALPHA = clamp(agua * (0.12 + 0.16 * viva) + borde * 0.3 + bur * 0.5 + ra * 0.6, 0.0, 1.0); }
}
