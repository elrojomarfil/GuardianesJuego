shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// La columna de luz.
uniform float fuerza = 0.0;
uniform vec3 color : source_color = vec3(0.72, 0.88, 1.0);
varying float alto;
void vertex() { alto = UV.y; }
void fragment() {
	float f = pow(abs(dot(normalize(NORMAL), VIEW)), 1.4); // más densa en el medio
	float r = 0.86 + 0.14 * sin(floor(UV.y * 46.0 + TIME * 9.0) * 1.7);
	ALBEDO = color * fuerza * f * r * (0.35 + 0.65 * alto);
}
