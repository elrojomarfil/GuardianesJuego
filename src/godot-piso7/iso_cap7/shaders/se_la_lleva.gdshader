shader_type spatial;
render_mode specular_disabled, cull_disabled;
// La luz recorre a Josefa de abajo hacia arriba, y lo que ya tocó deja de estar. corte: hasta qué altura, en el mundo.
instance uniform float golpe = 0.0;
instance uniform vec4 tinte = vec4(1.0);
instance uniform float propio = 0.0;
uniform float corte = -10.0;
uniform float claro = 0.0; // cuánto la baña la luz antes de empezar
varying vec3 pos;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float g = fract(sin(dot(floor(pos.xz * 13.0), vec2(12.99, 78.23))) * 43758.5) * 0.16; // el borde sale a pedacitos
	float d = pos.y - corte - g;
	if (d < 0.0) discard;
	float b = smoothstep(0.20, 0.0, d);
	ALBEDO = COLOR.rgb * tinte.rgb * 1.12 + 0.012;
	ROUGHNESS = 1.0;
	EMISSION = vec3(0.75, 0.92, 1.0) * (b * 1.5 + claro * 0.16) + golpe * 0.35;
}
