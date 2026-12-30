// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled;
// Los que se mueven: el color va en los vértices.
instance uniform float golpe = 0.0; // se aclara un instante cuando le pegan
instance uniform vec4 tinte = vec4(1.0);
#include "luz.gdshaderinc"
void fragment() {
	vec3 c = COLOR.rgb * tinte.rgb * 1.12 + 0.012; // un poco más claro que el lugar, para que no se pierda
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = c * (1.0 - 0.35 * smoothstep(0.55, 0.95, borde)); // el contorno, apenas más oscuro
	ROUGHNESS = 1.0;
	EMISSION = vec3(golpe * 0.35);
}
