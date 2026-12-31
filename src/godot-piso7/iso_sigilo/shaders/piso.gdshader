shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Lo que se dibuja sobre el piso. que: 0 el aro del ruido, 1 un charco de sangre, 2 donde cae la botella, 3 para dónde miran.
uniform int que = 0;
uniform float fuerte = 1.0;
uniform float radio = 1.0; // en metros, para que el píxel mida siempre lo mismo
uniform float azar = 0.0;
varying vec3 w;
float a1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a1(i), a1(i + vec2(1, 0)), f.x), mix(a1(i + vec2(0, 1)), a1(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float d = length(p);
	if (que == 0) { ALBEDO = vec3(0.85, 0.9, 1.0); float g = 0.07 / max(radio, 0.1); ALPHA = step(1.0 - g, d) * step(d, 1.0) * fuerte * 0.6; }
	else if (que == 1) { float b = 0.62 + 0.38 * suave(p * 2.6 + azar); ALBEDO = mix(vec3(0.13, 0.008, 0.01), vec3(0.2, 0.012, 0.012), step(d, b * 0.7)); ALPHA = step(d, b) * 0.85; }
	else if (que == 2) { ALBEDO = vec3(0.75, 0.95, 0.65); ALPHA = max(step(0.82, d) * step(d, 1.0), step(d, 0.16)) * 0.8; }
	else { float t = mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y), 2.0); ALBEDO = COLOR.rgb; ALPHA = COLOR.a * (0.7 + 0.6 * t); }
}
