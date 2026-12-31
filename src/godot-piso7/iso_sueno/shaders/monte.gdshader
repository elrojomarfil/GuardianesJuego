shader_type spatial;
render_mode specular_disabled;
// La cordillera del Trasandino: vetas de colores, acarreo y nieve que queda en lo tendido. El color sale del lugar, píxel por píxel.
varying vec3 pos;
varying vec3 nor;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p, float w) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 a = vec2(i.x, mod(i.y, w)), b = vec2(i.x, mod(i.y + 1.0, w)); return mix(mix(azar(a), azar(a + vec2(1, 0)), f.x), mix(azar(b), azar(b + vec2(1, 0)), f.x), f.y); }
void vertex() { pos = VERTEX; nor = NORMAL; }
void fragment() {
	vec3 q = floor(pos * 26.0) / 26.0; vec2 p = vec2(q.x, mod(q.z, 96.0)); float n = suave(p / 6.0, 16.0) * 0.6 + suave(p / 1.5, 64.0) * 0.3 + suave(p / 0.5, 192.0) * 0.1, r = azar(floor(pos.xz * 26.0)); // se repite cada 96 metros
	float v = fract((pos.y * 0.75 + pos.x * 0.12 + n * 3.4) / 6.5) * 6.0; int k = int(v);
	vec3 c = k == 0 ? vec3(0.62, 0.40, 0.31) : k == 1 ? vec3(0.54, 0.44, 0.39) : k == 2 ? vec3(0.68, 0.53, 0.36) : k == 3 ? vec3(0.47, 0.43, 0.44) : k == 4 ? vec3(0.56, 0.35, 0.33) : vec3(0.50, 0.48, 0.41);
	c = mix(c, vec3(0.55, 0.47, 0.41), smoothstep(0.80, 0.96, nor.y) * 0.65); c *= 0.80 + 0.26 * suave(p / 0.35, 274.0) + 0.10 * r;
	float nieve = smoothstep(0.50, 0.54, n + (nor.y - 0.80) * 0.9 + clamp(-pos.x - 9.0, -8.0, 14.0) * 0.022 + (r - 0.5) * 0.05); c = mix(c, vec3(0.70, 0.75, 0.86) * (0.95 + 0.06 * r), nieve);
	if (abs(pos.x) < 2.6 && pos.y > -2.0) c = mix(vec3(0.45, 0.42, 0.41), vec3(0.60, 0.56, 0.53), r) * 0.92; // el balasto
	if (pos.y < -9.2) { float o = sin(pos.z * 2.1 + TIME * 7.0 + 3.0 * n) * sin(pos.x * 3.0 + 6.0 * n); c = o > 0.55 ? vec3(0.80, 0.82, 0.80) : vec3(0.48, 0.42, 0.36); } // el río Mendoza, revuelto
	ALBEDO = c; ROUGHNESS = 1.0;
}
