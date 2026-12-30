// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode skip_vertex_transform, specular_disabled, cull_disabled;
// Las copas de los árboles y la parra: puñados de hojas de cara a la cámara, con la luz del bulto entero (INSTANCE_CUSTOM.xyz es para dónde mira ese lado de la copa).
uniform sampler2D dibujo : filter_nearest, repeat_disable;
uniform float ppm = 26.0;
uniform sampler2D huellas : filter_nearest, repeat_enable;
uniform float reloj = 0.0;
uniform float ladom = 64.0;
#include "viento.gdshaderinc"
varying flat vec3 col;
varying flat vec3 lado;
#include "recorta.gdshaderinc"
void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz;
	vec2 q = VERTEX.xy;
	float f_ = racha(raiz.xz, reloj);
	float k = clamp(raiz.y / 6.0, 0.12, 1.25); // la punta va más que el pie
	float hacia = dot(vec3(VIENTO.x, 0.0, VIENTO.y), vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	q.x += floor(k * (hacia * 10.0 * f_ + sin(reloj * 1.9 + raiz.x * 0.21 + raiz.z * 0.17) * (1.6 + 2.6 * f_)) + sin(reloj * 6.5 + raiz.x * 5.0 + raiz.y * 3.0) * (0.5 + 1.4 * f_) + 0.5);
	q.y += floor(sin(reloj * 5.3 + raiz.z * 6.0 + raiz.y * 2.0) * (0.4 + 1.2 * f_) - k * 1.5 * f_ + 0.5);
	float hace = reloj - textureLod(huellas, raiz.xz / ladom, 0.0).r; // si alguien las roza, se sacuden
	if (hace < 1.6 && raiz.y < 3.0) q += floor(vec2(sin(hace * 26.0 + raiz.y * 5.0), cos(hace * 21.0 + raiz.x)) * 3.2 * exp(-hace * 2.4) + 0.5);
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
