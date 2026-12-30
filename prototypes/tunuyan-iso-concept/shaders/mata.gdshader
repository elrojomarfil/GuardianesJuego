// PROTOTYPE - NOT FOR PRODUCTION
shader_type spatial;
render_mode skip_vertex_transform, specular_disabled, cull_disabled, shadows_disabled;
// Las matas de pasto: carteles que miran a la cámara, un píxel de dibujo por píxel de pantalla. Las mueve el viento, y se abren cuando pasa alguien.
uniform sampler2D dibujo : filter_nearest, repeat_disable;
uniform float ppm = 26.0;
uniform vec4 pasa[10]; // los que andan por el pasto: x, z, radio, fuerza
uniform vec3 der = vec3(1, 0, 0);
uniform sampler2D huellas : filter_nearest, repeat_enable; // a qué hora pisaron y hacia dónde
uniform float reloj = 0.0;
uniform float ladom = 64.0;
#include "viento.gdshaderinc"
varying flat vec3 col;
varying flat float flor;
void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz;
	vec2 q = VERTEX.xy; // en píxeles: x de -10 a 10, y de 0 a 30
	float f_ = racha(raiz.xz, reloj); // se acuesta con la ráfaga y tiembla adentro de ella
	float hacia = dot(vec3(VIENTO.x, 0.0, VIENTO.y), der);
	float dx = hacia * (1.0 + 10.0 * f_) + sin(reloj * 5.2 - dot(raiz.xz, VIENTO) * 1.7 + raiz.x * 0.6) * (0.9 + 2.2 * f_);
	float baja = 1.0 - 0.16 * f_;
	for (int i = 0; i < 10; i++) {
		vec2 d = raiz.xz - pasa[i].xy;
		float l = length(d);
		if (l < pasa[i].z) {
			float f = (1.0 - l / pasa[i].z) * pasa[i].w;
			dx += sign(dot(vec3(d.x, 0.0, d.y), der) + 0.001) * f * 9.0;
			baja = min(baja, 1.0 - f * 0.55);
		}
	}
	vec2 h = textureLod(huellas, raiz.xz / ladom, 0.0).rg;
	float hace = reloj - h.r;
	float pisado = (1.0 - smoothstep(12.0, 55.0, hace + fract(raiz.x * 7.3) * 14.0)); // se va levantando, cada mata a su tiempo
	if (hace < 900.0 && pisado > 0.0) {
		float g = (h.g - 0.5) * 6.28318;
		dx += dot(vec3(cos(g), 0.0, sin(g)), der) * pisado * 13.0 + sin(hace * 16.0) * exp(-hace * 3.5) * 3.0; // y rebota
		baja = min(baja, 1.0 - 0.80 * pisado);
	}
	float arriba = step(1.0, q.y);
	q.x += floor(dx * arriba + 0.5); 
	q.y = floor(q.y * baja);
	VERTEX = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + vec3(q / ppm, 0.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	UV = vec2((UV.x + floor(INSTANCE_CUSTOM.x + 0.5)) / 8.0, UV.y);
	col = COLOR.rgb * (0.86 + 0.36 * f_); // el pasto acostado brilla: así se ve venir la ráfaga
	flor = INSTANCE_CUSTOM.y;
}
#include "luz.gdshaderinc"
void fragment() {
	vec4 t = texture(dibujo, UV);
	if (t.a < 0.5) discard;
	float l = t.r * 2.0;
	vec3 c = l > 1.9 ? (flor > 0.5 ? vec3(0.50, 0.16, 0.42) : vec3(0.78, 0.62, 0.18)) : col * (0.42 + 0.80 * l);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
