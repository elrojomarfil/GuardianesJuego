shader_type spatial;
render_mode specular_disabled;
// El suelo hasta el horizonte: el color de cada 3 metros (herramientas/vuelo_lejos.py), con un poco de grano de cerca. Lo de al lado del avión lo dibuja vuelo_suelo.
uniform sampler2D mapa : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D ruido : filter_nearest, repeat_enable;
uniform vec4 cerca; // el rectángulo que ya está dibujado: x de menos a más, z de menos a más
varying vec3 mundo;
#include "luz.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = mundo.xz;
	if (p.x > cerca.x && p.x < cerca.y && p.y > cerca.z && p.y < cerca.w) discard;
	vec3 c = texture(mapa, UV).rgb;
	float l = smoothstep(500.0, 120.0, -VERTEX.z), n = texture(ruido, floor(p * 1.6) / 256.0).r, g = texture(ruido, floor(p * 0.27) / 256.0).r;
	c *= 1.0 + (n - 0.5) * 0.5 * l + (g - 0.5) * 0.3;
	ALBEDO = c * 0.82;
	ROUGHNESS = 1.0;
}
