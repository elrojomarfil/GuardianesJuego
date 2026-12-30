// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode skip_vertex_transform, specular_disabled, cull_disabled;
// Las copas de los árboles y la parra: puñados de hojas de cara a la cámara, con la luz del bulto entero (INSTANCE_CUSTOM.xyz es para dónde mira ese lado de la copa).
uniform sampler2D dibujo : filter_nearest, repeat_disable;
uniform float ppm = 26.0;
varying flat vec3 col;
varying flat vec3 lado;
#include "recorta.gdshaderinc"
void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz;
	vec2 q = VERTEX.xy;
	q += floor(vec2(sin(TIME * 1.2 + raiz.x * 0.4 + raiz.y * 0.8) * 1.3, sin(TIME * 1.9 + raiz.z) * 0.6) + 0.5);
	VERTEX = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + vec3(q / ppm, 0.0);
	lado = normalize(mat3(VIEW_MATRIX) * INSTANCE_CUSTOM.xyz);
	NORMAL = lado;
	UV = vec2((UV.x + floor(INSTANCE_CUSTOM.w + 0.5)) / 4.0, UV.y);
	col = COLOR.rgb;
}
void light() {
	float l = clamp(dot(lado, LIGHT) * 0.6 + 0.42, 0.0, 1.0);
	if (LIGHT_IS_DIRECTIONAL) l = floor(l * 5.0 + 0.5) / 5.0;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * l * mix(0.35, 1.0, ATTENUATION);
}
void fragment() {
	vec4 t = texture(dibujo, UV);
	if (t.a < 0.5) discard;
	if (tapa(VERTEX, VIEW_MATRIX, FRAGCOORD.xy)) discard;
	ALBEDO = col * (0.25 + t.r * 2.1);
	ROUGHNESS = 1.0;
}
