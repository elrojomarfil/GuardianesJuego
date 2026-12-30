// PROTOTYPE - NOT FOR PRODUCTION
shader_type canvas_item;
render_mode unshaded;
// El plano de lo que ya vio: se va pintando y no se borra.
#include "luz.gdshaderinc"
uniform float todo = 0.0;
void fragment() {
	vec2 p = UV * TAMANIO; float l; vec3 h; float c = cono(vec3(p.x, 0.4, p.y), 0.0, l, h) * lin_f + cono(vec3(p.x, 1.2, p.y), 0.0, l, h) * lin_f;
	float m = ve(p) * max(max(todo, smoothstep(2.6, 0.8, distance(p, ojo))), smoothstep(0.05, 0.3, c));
	COLOR = vec4(1.0, 1.0, 1.0, clamp(m * 0.25, 0.0, 1.0));
}
