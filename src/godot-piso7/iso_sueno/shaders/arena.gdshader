shader_type spatial;
render_mode specular_disabled;
// El arenal del Callao, delante del Real Felipe: arena gris de costa, manchones húmedos y huellas.
varying vec3 pos;
varying vec3 nor;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p, float w) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 a = vec2(i.x, mod(i.y, w)), b = vec2(i.x, mod(i.y + 1.0, w)); return mix(mix(azar(a), azar(a + vec2(1, 0)), f.x), mix(azar(b), azar(b + vec2(1, 0)), f.x), f.y); }
void vertex() { pos = VERTEX; nor = NORMAL; }
void fragment() {
	vec3 q = floor(pos * 26.0) / 26.0; vec2 p = q.xz; float n = suave(p / 5.0, 400.0) * 0.6 + suave(p / 1.3, 1600.0) * 0.4, f = suave(p / vec2(0.5, 0.22), 9000.0), r = azar(floor(pos.xz * 26.0));
	vec3 c = mix(vec3(0.66, 0.59, 0.47), vec3(0.55, 0.49, 0.41), smoothstep(0.42, 0.58, n + (r - 0.5) * 0.12)); c = mix(c, vec3(0.46, 0.41, 0.36), smoothstep(0.66, 0.74, n + (r - 0.5) * 0.08)); c *= 0.90 + 0.12 * f + 0.06 * r; if (r > 0.9965) c *= 0.7;
	ALBEDO = c; ROUGHNESS = 1.0;
}
