shader_type spatial;
render_mode specular_disabled, cull_disabled;
// El agua de la acequia, que corre. UV.x a lo ancho, UV.y en metros a lo largo, contra la corriente (al exportar se da vuelta: por eso el ruido se suma).
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform float llega = 122.0; // hasta qué x llegó, y la crecida que viene adelante
uniform float ola = 0.0;
varying vec3 mundo;
#include "luz.gdshaderinc"
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = mundo.x - llega;
	VERTEX.y += ola * 0.75 * smoothstep(-0.4, 0.5, d) * (1.0 - smoothstep(2.0, 9.0, d)) + 0.02 * sin(mundo.x * 1.7 + TIME * 5.0);
}
void fragment() {
	float d = mundo.x - llega;
	float bn = texture(ruido, floor(mundo.xz * 26.0) / 256.0 - vec2(0.0, floor(TIME * 10.0) / 256.0)).r;
	if (d < (bn - 0.5) * 1.6) discard;
	vec2 p = floor(vec2(UV.x * 52.0, UV.y * 26.0));
	float a = texture(ruido, vec2(p.x / 256.0 * 2.0, p.y / 256.0 * 0.5 + floor(TIME * 15.0) * 3.0 / 256.0 * 0.5)).r;
	float b = texture(ruido, vec2(p.x / 256.0 + 0.3, p.y / 256.0 * 0.25 + floor(TIME * 15.0) * 4.0 / 256.0 * 0.25)).r;
	float s = a * 0.5 + b * 0.5;
	float orilla = abs(UV.x - 0.5) * 2.0;
	vec3 c = mix(vec3(0.13, 0.13, 0.10), vec3(0.18, 0.18, 0.14), step(0.5, s));
	c = mix(c, vec3(0.27, 0.30, 0.28), step(0.60, s));
	c = mix(c, vec3(0.62, 0.60, 0.50), step(0.71, s));
	if (d < 1.2 + 3.0 * ola && bn > 0.30 + d * mix(0.35, 0.12, ola)) c = vec3(0.72, 0.76, 0.72); // la espuma de adelante
	c = mix(c, vec3(0.55, 0.75, 0.86), step(0.78, s) * 0.6); // la luna
	if (orilla + (a - 0.5) * 0.4 > 0.90) c = vec3(0.17, 0.12, 0.08);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * 0.30;
}
