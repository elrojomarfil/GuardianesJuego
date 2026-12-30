// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode specular_disabled, cull_disabled;
// Casas, cercos y cosas: textura a 26 píxeles por metro, con el pie apenas más oscuro.
uniform sampler2D dibujo : source_color, filter_nearest, repeat_enable;
uniform float recorta = 0.0;
uniform float saca = 0.0; // 0 a 1: se va a cuadritos (el techo, cuando uno entra)
uniform float brilla = 0.0;
varying vec3 mundo;
#include "luz.gdshaderinc"
#include "recorta.gdshaderinc"
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = floor(FRAGCOORD.xy);
	if (saca > 0.0) {
		float m = mod(q.x + 2.0 * q.y, 4.0) / 4.0 + mod(floor(q.y / 2.0), 2.0) * 0.125;
		if (m < saca * 1.2) discard;
	}
	if (recorta > 0.5 && tapa(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) discard;
	vec4 t = texture(dibujo, UV);
	if (t.a < 0.5) discard; // rejas y arcos calados
	vec3 c = t.rgb;
	ALBEDO = c;
	EMISSION = c * brilla;
	ROUGHNESS = 1.0;
}
