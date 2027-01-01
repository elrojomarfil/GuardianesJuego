shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Lo que se dibuja sobre el piso, igual que iso_sigilo/shaders/piso.gdshader, pero solo donde Josefa ve. que: 1 un charco de sangre (va en el color), 3 para dónde miran (va en la luz).
#include "luz.gdshaderinc"
uniform int que = 1;
uniform float fuerte = 1.0;
uniform float radio = 1.0;
uniform float azar = 0.0;
varying vec3 w;
float a1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a1(i), a1(i + vec2(1, 0)), f.x), mix(a1(i + vec2(0, 1)), a1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float v = ve(w.xz); if (v < 0.35) discard;
	if (que == 1) { vec2 p = UV * 2.0 - 1.0; float d = length(p), b = 0.62 + 0.38 * suave(p * 2.6 + azar); ALBEDO = mix(vec3(0.20, 0.015, 0.02), vec3(0.30, 0.02, 0.02), step(d, b * 0.7)); ALPHA = step(d, b) * 0.85; }
	else { ALBEDO = COLOR.rgb * 0.5; ALPHA = COLOR.a * fuerte * v; }
}
