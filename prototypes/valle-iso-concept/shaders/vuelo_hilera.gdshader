shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Las hileras de la viña: cajas largas de hojas, comidas por el ruido.
uniform sampler2D ruido : filter_nearest, repeat_enable;
varying vec3 mundo;
#include "luz.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(vec2(mundo.x + mundo.y * 0.7, mundo.z + mundo.y * 0.4) * 6.0);
	float n = texture(ruido, p / 256.0).r, g = texture(ruido, floor(mundo.xz * 0.6) / 256.0).r;
	if (n < 0.24) discard;
	float t = floor((n * 0.7 + g * 0.4) * 4.0) / 4.0;
	ALBEDO = mix(vec3(0.120, 0.170, 0.055), vec3(0.380, 0.430, 0.140), t) * (0.55 + 0.45 * smoothstep(0.2, 1.5, mundo.y));
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.35));
	ROUGHNESS = 1.0;
}
