// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled, cull_disabled;
// El agua de la acequia, que corre. UV.x a lo ancho, UV.y en metros a lo largo.
uniform sampler2D ruido : filter_nearest, repeat_enable;
#include "luz.gdshaderinc"
void fragment() {
	vec2 p = floor(vec2(UV.x * 52.0, UV.y * 26.0));
	float a = texture(ruido, vec2(p.x / 256.0 * 2.0, p.y / 256.0 * 0.5 - floor(TIME * 13.0) / 256.0 * 0.5)).r;
	float b = texture(ruido, vec2(p.x / 256.0 + 0.3, p.y / 256.0 * 0.25 - floor(TIME * 19.0) / 256.0 * 0.25)).r;
	float s = a * 0.5 + b * 0.5;
	float orilla = abs(UV.x - 0.5) * 2.0;
	vec3 c = mix(vec3(0.13, 0.13, 0.10), vec3(0.18, 0.18, 0.14), step(0.5, s));
	c = mix(c, vec3(0.27, 0.30, 0.28), step(0.60, s));
	c = mix(c, vec3(0.62, 0.60, 0.50), step(0.71, s));
	if (orilla + (a - 0.5) * 0.4 > 0.90) c = vec3(0.17, 0.12, 0.08);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * 0.30;
}
