shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La bandera: dos franjas y el escudo, y la mueve el viento.
uniform vec3 arriba = vec3(0.0, 2.0, 0.0);
uniform vec3 abajo = vec3(0.0, 1.2, 0.0);
uniform vec3 viento = vec3(1.0, 0.0, 0.3);
uniform float largo = 1.35;
uniform float andes = 1.0; // 0: la del fuerte
uniform float reloj = 0.0;
varying vec2 u;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
void vertex() { u = UV; vec3 a = mix(arriba, abajo, UV.y); vec3 v = normalize(viento); vec3 l = normalize(cross(v, vec3(0.0, 1.0, 0.0))); float o = sin(UV.x * 7.0 - reloj * 9.0 + UV.y * 1.5) * 0.13 * UV.x + sin(UV.x * 12.0 - reloj * 13.0) * 0.04 * UV.x; VERTEX = a + v * UV.x * largo + l * o - vec3(0.0, 1.0, 0.0) * UV.x * UV.x * 0.28 + vec3(0.0, 1.0, 0.0) * o * 0.3; NORMAL = normalize(l + v * cos(UV.x * 7.0 - reloj * 9.0 + UV.y * 1.5) * 0.8); }
void fragment() {
	vec2 q = floor(u * vec2(35.0, 21.0)) + 0.5; vec3 c;
	if (andes > 0.5) {
		c = q.y < 10.5 ? vec3(0.90, 0.90, 0.86) : vec3(0.42, 0.66, 0.86); vec2 e = (q - vec2(17.5, 10.5)) / vec2(5.0, 6.6); float d = length(e);
		if (d < 1.35 && d > 1.0) c = vec3(0.22, 0.42, 0.22); else if (d <= 1.0) { c = e.y < 0.0 ? vec3(0.62, 0.80, 0.92) : vec3(0.92, 0.92, 0.88); if (abs(e.x) < 0.14 && e.y > -0.5) c = vec3(0.45, 0.28, 0.16); if (length(e - vec2(0.0, -0.45)) < 0.3) c = vec3(0.76, 0.16, 0.14); if (abs(e.y - 0.35) < 0.14 && abs(e.x) < 0.7) c = vec3(0.82, 0.60, 0.45); }
		if (length(vec2(q.x - 17.5, q.y - 2.0)) < 1.8) c = vec3(0.92, 0.74, 0.28);
	} else { c = vec3(0.88, 0.85, 0.76); vec2 e = q - vec2(17.5, 10.5); if (abs(abs(e.x) - abs(e.y) * 1.5) < 1.6 && mod(q.x, 4.0) < 3.0) c = vec3(0.66, 0.14, 0.14); }
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL; ALBEDO = c; ROUGHNESS = 1.0;
}
