shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La carne del Ente: el color va en los vértices, y el alfa dice cuánta luz propia tiene.
uniform float golpe = 0.0;
#include "luz.gdshaderinc"
void fragment() {
	vec3 c = COLOR.rgb * 2.6 + vec3(0.016, 0.014, 0.040);
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = c * (1.0 - 0.45 * smoothstep(0.5, 0.95, borde));
	ROUGHNESS = 1.0;
	EMISSION = COLOR.rgb * COLOR.a * (1.0 + 0.4 * sin(TIME * 3.0)) + vec3(0.25, 0.42, 0.28) * golpe;
}
