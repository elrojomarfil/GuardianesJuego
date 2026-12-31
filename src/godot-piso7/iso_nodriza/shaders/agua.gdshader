shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
// El líquido de los tubos cuando se derrama: primero charcos, después todo el piso. El dibujo va en píxeles enteros.
#include "luz.gdshaderinc"
instance uniform float sube = 0.0; // 0 seco, 1 todo cubierto
varying vec3 pos;
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float suave(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y); }
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 g = (floor(pos.xz * 26.0) + 0.5) / 26.0; if (texture(planta, g / TAMANIO).r < 0.01) discard;
	float h = suave(g * 0.55) * 0.65 + suave(g * 1.7 + 4.0) * 0.35; float f = sube * 1.25 - h; if (f < 0.0) discard;
	float orilla = step(f, 0.035); vec2 w = g * 2.3; float on = suave(w + vec2(TIME * 0.35, TIME * 0.2)) + suave(w * 1.9 - vec2(TIME * 0.3, -TIME * 0.4)); float cresta = step(1.36, on);
	if ((CAMERA_VISIBLE_LAYERS & 2u) == 0u) { ALBEDO = mix(vec3(0.30, 0.52, 0.62), vec3(0.74, 0.92, 0.98), max(orilla, cresta)); ALPHA = max(0.52, max(orilla, cresta) * 0.8); }
	else { vec3 l = luz(pos, vec3(0.0, 1.0, 0.0), 0.0, 1.0); ALBEDO = (l * (1.0 + cresta) + vec3(0.06, 0.10, 0.13) * ve(pos.xz)) * 0.5; ALPHA = 0.85; }
}
