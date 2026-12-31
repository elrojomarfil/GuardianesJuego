shader_type spatial;
render_mode specular_disabled;
// Los que se mueven, con la nieve que se les va juntando en los hombros y la cabeza.
uniform vec3 relleno = vec3(0.2);
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float propio = 0.0;
instance uniform float helado = 0.0; // 0 a 1
varying vec3 nor;
#include "luz.gdshaderinc"
void vertex() { nor = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() {
	vec3 c = COLOR.rgb * tinte.rgb * 1.35 + 0.015;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.5, 0.2))) * vec3(0.75, 0.95, 1.25) + vec3(0.02, 0.035, 0.06), helado * 0.75);
	c = mix(c, vec3(0.80, 0.85, 0.95), smoothstep(0.62, 0.85, normalize(nor).y) * (0.35 + 0.5 * helado));
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = c * (1.0 - 0.35 * smoothstep(0.55, 0.95, borde));
	ROUGHNESS = 1.0;
	EMISSION = vec3(golpe * 0.35) + ALBEDO * relleno;
}
