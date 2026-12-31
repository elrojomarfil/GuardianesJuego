shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Todo lo que no es el suelo: el color va en los vértices y la nieve se junta arriba. El alfa del color dice qué es: 0.5, luz propia; 0.25, luz de freno; 0.8, vidrio.
instance uniform float nieve = 0.8;
instance uniform float prende = 1.0; // las luces propias
instance uniform float frena = 0.0;
uniform sampler2D nube : filter_linear_mipmap, repeat_enable;
uniform float noche = 0.0;
uniform vec3 relleno = vec3(0.2); // la luz que devuelve la nieve: sin esto, lo que está en sombra queda negro
varying vec3 mundo;
varying vec3 nor;
#include "luz.gdshaderinc"
#include "res://iso_cap5/shaders/recorta.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nor = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	if (tapa(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) discard;
	vec3 c = COLOR.rgb; float a = COLOR.a;
	bool luz = abs(a - 0.5) < 0.08, stop = abs(a - 0.25) < 0.08, vidrio = abs(a - 0.8) < 0.08;
	float g = texture(nube, mundo.xz * 0.35 + vec2(0.23, -0.31) * mundo.y).r;
	float arriba = normalize(nor).y * (FRONT_FACING ? 1.0 : -1.0);
	float s = smoothstep(0.50, 0.68, arriba * 0.85 + (g - 0.5) * 0.7 + (nieve - 0.8) * 0.6) * step(0.05, nieve);
	if (vidrio) { c = vec3(0.05, 0.07, 0.10); s *= 0.35; }
	if (luz || stop) s = 0.0;
	ALBEDO = mix(c * 1.25 + 0.012, vec3(0.88, 0.90, 0.95), s);
	EMISSION = ALBEDO * relleno * (1.0 - s * 0.7);
	if (luz) EMISSION = mix(c, vec3(1.0, 0.86, 0.6), 0.4) * prende * 1.3;
	if (stop) EMISSION = vec3(1.0, 0.05, 0.03) * prende * (0.35 + frena);
	ROUGHNESS = 1.0;
}
