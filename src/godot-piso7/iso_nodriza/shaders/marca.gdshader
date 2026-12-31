shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
// Lo que el sigilo dibuja en el piso de la nave. que: 1 sangre, 3 para dónde miran. Igual que iso_sigilo/shaders/piso.gdshader, pero con el color por un lado y la luz por el otro.
#include "luz.gdshaderinc"
uniform int que = 1;
uniform float fuerte = 1.0;
uniform float radio = 1.0;
uniform float azar = 0.0;
varying vec3 pos;
float a1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a1(i), a1(i + vec2(1, 0)), f.x), mix(a1(i + vec2(0, 1)), a1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	bool es_luz = (CAMERA_VISIBLE_LAYERS & 2u) != 0u; vec2 p = UV * 2.0 - 1.0; float d = length(p); float v = ve(pos.xz);
	if (que == 1) { if (es_luz) discard; float b = 0.62 + 0.38 * suave(p * 2.6 + azar); ALBEDO = mix(vec3(0.30, 0.03, 0.035), vec3(0.42, 0.05, 0.045), step(d, b * 0.7)); ALPHA = step(d, b) * 0.85; }
	else { float t = mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0); ALBEDO = es_luz ? vec3(0.55) : COLOR.rgb * 0.8; ALPHA = COLOR.a * fuerte * (0.7 + 0.6 * t) * v; }
}
