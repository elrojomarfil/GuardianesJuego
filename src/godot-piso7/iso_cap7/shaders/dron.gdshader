shader_type spatial;
render_mode specular_disabled;
// El dron: el color va en los vértices; el alfa dice qué tiene luz propia. rojo: cuando va a atacar.
instance uniform float golpe = 0.0;
instance uniform float rojo = 0.0;
instance uniform float apagado = 0.0;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
varying float arriba;
void vertex() { arriba = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y; }
void fragment() {
	float luz = 1.0 - step(0.75, COLOR.a);
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	float g = dot(COLOR.rgb, vec3(0.33));
	ALBEDO = COLOR.rgb * mix(0.5, 3.4, smoothstep(-0.4, 0.9, arriba)) * (1.0 - 0.6 * smoothstep(0.62, 0.95, borde)) + vec3(0.10, 0.13, 0.20) * smoothstep(0.55, 0.95, arriba) * step(0.02, g);
	ROUGHNESS = 1.0;
	EMISSION = luz * (1.0 - apagado) * mix(COLOR.rgb * 1.6 + vec3(0.25, 0.14, 0.02), vec3(1.6, 0.16, 0.06), rojo) + golpe * 0.5;
}
