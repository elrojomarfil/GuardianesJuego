shader_type spatial;
render_mode specular_disabled, cull_disabled, skip_vertex_transform;
// Los árboles vistos desde el avión: carteles de cara a la cámara (y a la luz, para la sombra). El dibujo dice para dónde mira cada hoja.
uniform sampler2D dibujo : filter_nearest, repeat_disable;
varying flat vec2 celda;
varying flat vec3 tono;
#include "luz.gdshaderinc"
void vertex() {
	celda = INSTANCE_CUSTOM.xy; tono = COLOR.rgb;
	vec3 o = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	float s = INSTANCE_CUSTOM.z;
	VERTEX = o + vec3(VERTEX.xy * s, 0.0); NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec4 t = texture(dibujo, (celda + UV) / 4.0);
	if (t.a < 0.5) discard;
	vec2 n = t.rg * 2.0 - 1.0;
	NORMAL = normalize(vec3(n, sqrt(max(0.05, 1.0 - dot(n, n)))));
	ALBEDO = t.b < 0.20 ? vec3(0.09, 0.06, 0.04) : tono * mix(0.8, 2.2, floor(t.b * 5.0) / 4.0);
	ROUGHNESS = 1.0;
}
