shader_type spatial;
render_mode specular_disabled;
// El 5 A, con los dibujos del edificio (iso_edificio/arte/capas.png) y las luces de siempre: UV2.x dice qué dibujo, y con decimales, cuánto prende.
uniform sampler2DArray capas : source_color, filter_nearest, repeat_enable;
instance uniform float corta = 9.0; // hasta qué alto se ve la pared
varying vec3 pos;
varying vec3 nor;
varying flat float capa;
varying flat float prende;
#include "res://iso_cap6/shaders/luz.gdshaderinc"
float azar(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { if (UV2.y > corta - 0.03) VERTEX = vec3(0.0, -60.0, 0.0); else VERTEX.y = min(VERTEX.y, corta); nor = NORMAL; pos = VERTEX; capa = floor(UV2.x + 0.03); prende = max(0.0, UV2.x - capa); }
void fragment() {
	vec3 c = texture(capas, vec3(UV, capa)).rgb; if (capa < 0.5 || abs(capa - 19.0) < 0.5) { vec3 g = floor(pos * 26.0 + 0.01); c *= 0.94 + 0.12 * azar(g.xz + g.y * 7.3); }
	if (nor.y < 0.5 && pos.y < 0.5) c *= 0.8 + 0.4 * pos.y;
	ALBEDO = c; EMISSION = c * prende * 0.8; ROUGHNESS = 1.0;
}
