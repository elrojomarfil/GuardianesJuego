shader_type spatial;
render_mode specular_disabled, cull_back, shadows_disabled;
// Pintura sobre una pared: toma la misma luz que las casas (luz.gdshaderinc de cada capítulo) y se abre con ellas alrededor del que juega (recorta.gdshaderinc).
// Está entero acá, sin incluir nada, porque lo de cada capítulo se baja aparte.
uniform sampler2D dibujo : source_color, filter_nearest, repeat_disable;
uniform vec3 jugador = vec3(0.0);
uniform float recorta = 1.0;
uniform float abre = 1.7; // metros
bool tapa(vec3 v, mat4 vista, vec2 px) {
	vec3 j = (vista * vec4(jugador, 1.0)).xyz;
	if (v.z < j.z + 0.55) return false;
	float d = length(v.xy - j.xy) / abre;
	vec2 q = floor(px);
	return d < (mod(q.x + q.y, 2.0) < 0.5 ? 1.0 - 0.22 / abre : 1.0);
}
void fragment() {
	if (recorta > 0.5 && tapa(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) discard;
	vec4 t = texture(dibujo, UV);
	if (t.a < 0.5) discard;
	ALBEDO = t.rgb;
	EMISSION = t.rgb * 0.035; // apenas, para que se lea donde no llega ningún farol
	ROUGHNESS = 1.0;
}
void light() {
	float l = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		l = clamp(l * 0.85 + 0.15, 0.0, 1.0);
		float e = floor(l * 4.0 + 0.5) / 4.0;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(l, e, 0.7) * ATTENUATION;
	} else DIFFUSE_LIGHT += LIGHT_COLOR / PI * clamp(l * 0.6 + 0.4, 0.0, 1.0) * ATTENUATION;
}
