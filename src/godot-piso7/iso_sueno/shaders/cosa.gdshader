shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Los lugares del sueño: el color va en los vértices y el alfa dice de qué es cada cosa (herramientas/lugares.py, DIBUJO). El dibujo se saca de la posición, a 26 píxeles por metro.
uniform float brillo = 1.0; // de lo que prende solo
uniform float trama = 0.0; // 0 a 1: cuánto se va a cuadritos
uniform vec3 corrido = vec3(0.0); // para que el dibujo no se repita igual
uniform vec4 tinte = vec4(1.0);
varying vec3 pos;
varying vec3 nor;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
float azar(vec2 p) { return fract(sin(dot(mod(p, 977.0), vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { pos = VERTEX + corrido; nor = NORMAL; }
void fragment() {
	vec2 f = floor(FRAGCOORD.xy);
	if (trama > 0.0 && mod(f.x + 2.0 * f.y, 4.0) / 4.0 + mod(floor(f.y / 2.0), 2.0) * 0.125 < trama) discard;
	vec3 n = abs(nor); vec2 p = n.y > 0.6 ? pos.xz : n.x > n.z ? pos.zy : pos.xy; vec2 q = floor(p * 26.0 + 0.01);
	vec3 c = pow(COLOR.rgb, vec3(1.0 / 2.2)); // este dibujo no vuelve a aclarar: el color va como se ve
	 float k = floor(COLOR.a * 10.0 + 0.0), r = azar(q), r3 = azar(floor(q / 3.0) + 7.0); float m = 1.0; vec3 e = vec3(0.0);
	if (k < 0.5) m = 0.96 + 0.08 * r;
	else if (k < 1.5) { vec2 v = n.y > 0.6 ? q.yx : q.yx; float t = floor(v.y / 6.0); m = 0.90 + 0.16 * azar(vec2(t, floor(v.x / 40.0 + azar(vec2(t, 3.0))))) + 0.06 * azar(vec2(v.y, floor(v.x / 9.0))); if (mod(v.y, 6.0) < 1.0) m *= 0.74; } // tablas
	else if (k < 2.5) { m = 0.84 + 0.12 * r + 0.18 * r3; float a = floor(q.y / 13.0); if (n.y < 0.6 && (mod(q.y, 13.0) < 1.0 || mod(q.x + a * 11.0, 24.0) < 1.0)) m *= 0.76; }
	else if (k < 3.5) { float a = floor(q.y / 4.0); m = 0.86 + 0.24 * azar(vec2(floor((q.x + a * 5.0) / 9.0), a)); if (mod(q.y, 4.0) < 1.0 || mod(q.x + a * 5.0, 9.0) < 1.0) m *= 0.70; }
	else if (k < 4.5) { m = 0.90 + 0.10 * r + 0.10 * r3; if (r > 0.94) m *= 0.78; if (r < 0.03) m *= 1.25; }
	else if (k < 5.5) m = 0.93 + 0.12 * mod(q.x + q.y, 2.0) * r3;
	else if (k < 6.5) { e = c * brillo; m = 0.6; }
	else if (k < 7.5) { float o = sin(q.x * 0.31 + TIME * 2.1 + 3.0 * sin(q.y * 0.07)) * sin(q.y * 0.23 - TIME * 1.3); m = 0.92 + 0.08 * r; if (o > 0.82) e = c * 0.7; }
	else if (k < 8.5) m = 0.95 + 0.07 * r + 0.05 * r3;
	else m = 0.92 + 0.08 * azar(vec2(q.x, 3.0)) + (r > 0.97 ? 0.25 : 0.0);
	ALBEDO = c * m * tinte.rgb; EMISSION = e; ROUGHNESS = 1.0;
}
