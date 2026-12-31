shader_type spatial;
render_mode specular_disabled;
// Los que se mueven, con el color en los vértices, como en los otros capítulos. trama: el reflejo, que se ve a cuadritos.
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float trama = 0.0;
instance uniform float prende = 0.0;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
void fragment() {
	vec2 f = floor(FRAGCOORD.xy);
	if (trama > 0.0 && mod(f.x + 2.0 * f.y, 4.0) / 4.0 + mod(floor(f.y / 2.0), 2.0) * 0.125 < trama) discard;
	vec3 c = pow(COLOR.rgb, vec3(1.0 / 2.2)) * tinte.rgb * 1.06 + 0.012;
	float borde = 1.0 - abs(dot(normalize(NORMAL), VIEW));
	ALBEDO = c * (1.0 - 0.35 * smoothstep(0.55, 0.95, borde));
	ROUGHNESS = 1.0;
	EMISSION = vec3(golpe * 0.35) + c * prende;
}
